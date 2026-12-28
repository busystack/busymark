import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../core/busymark_temporary_path.dart';
import '../core/path_utils.dart' show WorkspaceDirectoryLister;

enum WorkspaceFileEventKind { changed, deleted, moved, workspaceChanged }

class WorkspaceFileMonitorEvent {
  const WorkspaceFileMonitorEvent({
    required this.kind,
    required this.path,
    this.destinationPath,
    this.isDirectory = false,
  });

  final WorkspaceFileEventKind kind;
  final String path;
  final String? destinationPath;
  final bool isDirectory;
}

class WorkspaceFileMonitor {
  WorkspaceFileMonitor({
    this.debounce = const Duration(milliseconds: 180),
    WorkspaceDirectoryLister? directoryLister,
  }) : _list = directoryLister ?? _listDirectory;

  static Stream<FileSystemEntity> _listDirectory(
    Directory directory, {
    required bool followLinks,
  }) => directory.list(followLinks: followLinks);

  final WorkspaceDirectoryLister _list;

  final Duration debounce;
  final _controller = StreamController<WorkspaceFileMonitorEvent>.broadcast();
  final _workspaceWatches = <String, StreamSubscription<FileSystemEvent>>{};
  final _externalWatches = <String, StreamSubscription<FileSystemEvent>>{};
  var _rescanWorkspace = false;
  final _changedDirectories = <String>{};
  Timer? _debounceTimer;
  final _pending = <String, WorkspaceFileMonitorEvent>{};
  Set<String> _openFilePaths = const {};
  String? _rootPath;
  var _disposed = false;
  var _generation = 0;
  Future<void>? _syncing;
  var _syncAgain = false;

  Stream<WorkspaceFileMonitorEvent> get events => _controller.stream;
  bool get isRunning => _rootPath != null;

  Future<void> start({
    required String rootPath,
    required Iterable<String> openFilePaths,
  }) async {
    if (_disposed) return;
    final stopping = stop();
    final generation = _generation;
    await stopping;
    if (_disposed || generation != _generation) return;
    // Reject file-only roots before starting any asynchronous watch work.
    if (!Directory(rootPath).existsSync()) return;
    _rootPath = p.normalize(p.absolute(rootPath));
    _openFilePaths = {
      for (final path in openFilePaths) p.normalize(p.absolute(path)),
    };
    await _syncSubscriptions();
  }

  void updateOpenFilePaths(Iterable<String> paths) {
    if (_disposed) return;
    final next = {for (final path in paths) p.normalize(p.absolute(path))};
    if (next.length == _openFilePaths.length &&
        next.containsAll(_openFilePaths)) {
      return;
    }
    _openFilePaths = next;
    // Workspace subscriptions already cover all files below the root.
    // Only parents of external documents need to be reconciled on tab edits.
    unawaited(_syncSubscriptions(rescanWorkspace: false));
  }

  Future<void> stop() async {
    _generation++;
    _rootPath = null;
    _openFilePaths = const {};
    _syncAgain = false;
    _changedDirectories.clear();
    _rescanWorkspace = false;
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _pending.clear();
    final subscriptions = [
      ..._workspaceWatches.values,
      ..._externalWatches.values,
    ];
    _workspaceWatches.clear();
    _externalWatches.clear();
    await Future.wait([
      for (final subscription in subscriptions) subscription.cancel(),
    ]);
    await _syncing;
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await stop();
    await _controller.close();
  }

  // Linux watches follow inodes across moves. Retire both endpoints before
  // attaching to the names now present. A root event has no smaller scope.
  void _directoriesChanged(Iterable<String> paths) {
    final root = _rootPath;
    if (root == null) return;
    for (final path in paths) {
      if (!p.isWithin(root, path)) {
        unawaited(_syncSubscriptions());
        return;
      }
      _changedDirectories.add(path);
    }
    unawaited(_syncSubscriptions(rescanWorkspace: false));
  }

  // A queued path can have acquired a symlink ancestor since notification.
  Future<bool> _directoryBelowRoot(String root, String path) async {
    var current = root;
    for (final part in p.split(p.relative(path, from: root))) {
      current = p.join(current, part);
      if (await FileSystemEntity.type(current, followLinks: false) !=
          FileSystemEntityType.directory) {
        return false;
      }
    }
    return true;
  }

  Future<void> _syncSubscriptions({bool rescanWorkspace = true}) {
    _rescanWorkspace |= rescanWorkspace;
    _syncAgain = true;
    return _syncing ??= () async {
      do {
        _syncAgain = false;
        if (_rescanWorkspace) {
          _rescanWorkspace = false;
          _changedDirectories.clear();
          await _updateSubscriptions(workspaceRoot: true);
        } else if (_changedDirectories.isNotEmpty) {
          final changes = Set.of(_changedDirectories);
          _changedDirectories.clear();
          await _updateSubscriptions(workspaceRoot: true, changes: changes);
        }
        await _updateSubscriptions(workspaceRoot: false);
      } while (_syncAgain && !_disposed);
    }().whenComplete(() => _syncing = null);
  }

  Future<void> _updateSubscriptions({
    required bool workspaceRoot,
    Set<String>? changes,
  }) async {
    final subscriptions = workspaceRoot ? _workspaceWatches : _externalWatches;
    final rootPath = _rootPath, generation = _generation;
    if (rootPath == null || _disposed) return;
    bool current() => !_disposed && generation == _generation;
    final desired = <String>{};

    void watch(String path) {
      desired.add(path);
      if (subscriptions.containsKey(path)) return;
      try {
        // Linux inotify does not support Dart's recursive flag. Install each
        // directory watch before listing its children so structural events can
        // request another scan if the tree changes during this scan.
        var failed = false;
        late final StreamSubscription<FileSystemEvent> subscription;
        subscription = Directory(path)
            .watch(recursive: workspaceRoot && !Platform.isLinux)
            .listen(
              (event) {
                if (current() && identical(subscriptions[path], subscription)) {
                  _receive(event, workspaceRoot: workspaceRoot);
                }
              },
              onError: (_) => failed = true,
              onDone: () {
                if (!current() ||
                    !identical(subscriptions[path], subscription)) {
                  return;
                }
                subscriptions.remove(path);
                // An inaccessible path must not create an immediate retry loop.
                if (failed) return;
                if (workspaceRoot && Platform.isLinux) {
                  _directoriesChanged([path]);
                } else {
                  unawaited(_syncSubscriptions(rescanWorkspace: workspaceRoot));
                }
              },
            );
        subscriptions[path] = subscription;
      } on FileSystemException {
        // Directories can disappear between enumeration and subscription.
      }
    }

    if (workspaceRoot) {
      final pending = <String>[];
      if (changes == null) {
        pending.add(rootPath);
      } else {
        bool hasChangedAncestor(String path) {
          while (!p.equals(path, rootPath)) {
            final parent = p.dirname(path);
            if (parent == path) break;
            if (changes.contains(parent)) return true;
            path = parent;
          }
          return false;
        }

        for (final path in subscriptions.keys.toList(growable: false)) {
          if (changes.contains(path) || hasChangedAncestor(path)) {
            await subscriptions.remove(path)?.cancel();
            if (!current()) return;
          }
        }
        for (final path in changes) {
          if (!hasChangedAncestor(path) &&
              await _directoryBelowRoot(rootPath, path)) {
            pending.add(path);
          }
          if (!current()) return;
        }
      }
      while (pending.isNotEmpty && current()) {
        final path = pending.removeLast();
        watch(path);
        if (!Platform.isLinux) continue;
        try {
          await for (final entry in _list(
            Directory(path),
            followLinks: false,
          )) {
            if (!current()) return;
            // Never follow a workspace symlink into another filesystem tree.
            if (entry is Directory && !_isBusyMarkTemporaryPath(entry.path)) {
              pending.add(entry.path);
            }
          }
        } on FileSystemException {
          // An unreadable or removed directory must not prevent other watches.
        }
      }
      if (!current() || changes != null) return;
    } else {
      for (final path in _openFilePaths) {
        if (!p.equals(p.dirname(path), rootPath) &&
            !p.isWithin(rootPath, path)) {
          watch(p.dirname(path));
        }
      }
    }
    for (final path in subscriptions.keys.toList(growable: false)) {
      if (!desired.contains(path)) {
        await subscriptions.remove(path)?.cancel();
        if (!current()) return;
      }
    }
  }

  void _receive(FileSystemEvent event, {required bool workspaceRoot}) {
    final classified = classifyWorkspaceFileMonitorEvent(
      event,
      openFilePaths: _openFilePaths,
      workspaceRoot: workspaceRoot,
    );
    if (classified == null) return;
    if (workspaceRoot &&
        Platform.isLinux &&
        event.isDirectory &&
        event is! FileSystemModifyEvent) {
      _directoriesChanged([classified.path, ?classified.destinationPath]);
    }
    _pending[classified.path] = classified;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, _flush);
  }

  void _flush() {
    final events = _pending.values.toList(growable: false);
    _pending.clear();
    for (final event in events) {
      if (!_controller.isClosed) {
        _controller.add(event);
      }
    }
  }
}

WorkspaceFileMonitorEvent? classifyWorkspaceFileMonitorEvent(
  FileSystemEvent event, {
  required Set<String> openFilePaths,
  required bool workspaceRoot,
}) {
  var path = p.normalize(p.absolute(event.path));
  var destination = event is FileSystemMoveEvent && event.destination != null
      ? p.normalize(p.absolute(event.destination!))
      : null;
  final sourceTemporary = _isBusyMarkTemporaryPath(path);
  final destinationTemporary =
      destination != null && _isBusyMarkTemporaryPath(destination);
  WorkspaceFileEventKind? endpointKind;
  if (sourceTemporary) {
    if (destination == null || destinationTemporary) return null;
    // The real destination was published by an internal staging rename.
    path = destination;
    destination = null;
    endpointKind = openFilePaths.contains(path)
        ? WorkspaceFileEventKind.changed
        : WorkspaceFileEventKind.workspaceChanged;
  } else if (destinationTemporary) {
    // Quarantine removes the real source. Do not expose the private name as
    // an external rename target for an editor buffer.
    destination = null;
    endpointKind = WorkspaceFileEventKind.deleted;
  }
  final openPath =
      openFilePaths.contains(path) ||
      (destination != null && openFilePaths.contains(destination));
  if (!workspaceRoot && !openPath) return null;
  final kind =
      endpointKind ??
      (event is FileSystemDeleteEvent
          ? WorkspaceFileEventKind.deleted
          : event is FileSystemMoveEvent
          ? WorkspaceFileEventKind.moved
          : openPath
          ? WorkspaceFileEventKind.changed
          : WorkspaceFileEventKind.workspaceChanged);
  return WorkspaceFileMonitorEvent(
    kind: kind,
    path: path,
    destinationPath: destination,
    isDirectory: event.isDirectory,
  );
}

bool _isBusyMarkTemporaryPath(String path) {
  final basename = p.basename(path);
  return isBusyMarkTopicStagingPath(path) ||
      basename.contains('.busymark-save-') ||
      path
          .split(p.separator)
          .any(
            (part) =>
                part.startsWith('.busymark-save-') ||
                part.startsWith('.busymark-recovery-') ||
                part.startsWith('.busymark-state-') ||
                part.startsWith('.busymark-settings-') ||
                part.startsWith('.busymark-export-'),
          );
}
