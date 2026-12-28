import 'dart:io';

import 'package:path/path.dart' as p;

import '../core/anchored_path_guard.dart';
import '../core/busymark_temporary_path.dart';
import '../document/document_buffer.dart';
import '../document/workspace_model.dart';
import '../writerside/writerside_model.dart';
import 'workspace_file_monitor.dart';
import 'workspace_service.dart';

Map<String, IncorporatedDiskState> captureDiskStates(
  Workspace workspace,
  Iterable<DocumentBuffer> buffers,
) {
  final result = <String, IncorporatedDiskState>{};
  for (final module
      in workspace.writersideProject?.modules ?? const <WritersideModule>[]) {
    final snapshot = module.inputSnapshot;
    if (snapshot == null ||
        !snapshot.consistent ||
        !snapshot.discoveryComplete) {
      continue;
    }
    for (final input in snapshot.reads.entries) {
      if (!input.value.override) {
        result[input.key] = (exists: true, hash: input.value.hash);
      }
    }
    for (final input in snapshot.types.entries) {
      if (input.value == FileSystemEntityType.notFound) {
        result[input.key] = (exists: false, hash: null);
      }
    }
  }
  for (final buffer in buffers) {
    final path = buffer.filePath;
    if (path != null &&
        !buffer.isDirty &&
        buffer.diskState == DocumentDiskState.present &&
        buffer.diskSnapshot != null) {
      result[path] = (exists: true, hash: buffer.diskSnapshot!.contentHash);
    }
  }
  return result;
}

typedef IncorporatedDiskState = ({bool exists, String? hash});

final class ReconciledFiles {
  const ReconciledFiles._(
    this.workspaceId,
    this.rootPath,
    this.modules,
    this.refreshRevision,
    this.states,
    this.expires,
  );
  final String workspaceId;
  final String rootPath;
  final List<WritersideModule> modules;
  final int refreshRevision;
  final Map<String, IncorporatedDiskState> states;
  final DateTime expires;
  static ReconciledFiles? afterRefresh(
    Workspace workspace,
    Iterable<DocumentBuffer> buffers,
    Map<String, IncorporatedDiskState> before,
    int revision,
  ) {
    final project = workspace.writersideProject!;
    final after = captureDiskStates(workspace, buffers);
    for (final path in before.keys.where((path) => !after.containsKey(path))) {
      // Absence is evidence only when a completed loader inventory contains
      // the parent directory and did not find this path.
      final inventories = project.modules.expand(
        (m) =>
            m.inputSnapshot?.directories.entries ??
            const <MapEntry<String, List<String>>>[],
      );
      if (inventories.any(
        (dir) =>
            p.equals(dir.key, p.dirname(path)) &&
            !dir.value.any((entry) => entry.startsWith('${p.basename(path)}:')),
      )) {
        after[path] = (exists: false, hash: null);
      }
    }
    final changed = <String, IncorporatedDiskState>{
      for (final entry in after.entries)
        if (before[entry.key] != entry.value) entry.key: entry.value,
    };
    if (changed.isEmpty || changed.length > 2048) return null;
    return ReconciledFiles._(
      workspace.id,
      workspace.rootPath,
      project.modules,
      revision,
      Map.unmodifiable(changed),
      DateTime.now().add(const Duration(seconds: 5)),
    );
  }

  bool appliesTo(Workspace workspace, int revision) =>
      workspace.id == workspaceId &&
      workspace.rootPath == rootPath &&
      revision == refreshRevision &&
      identical(modules, workspace.writersideProject?.modules) &&
      !DateTime.now().isAfter(expires);

  bool _matches(String path, WorkspaceState? state) {
    final incorporated = states[path];
    if (state == null || incorporated == null) return false;
    return state.documentBuffers
        .where((buffer) => buffer.filePath == path)
        .every(
          (b) =>
              !b.isDirty &&
              (incorporated.exists
                  ? b.diskState == DocumentDiskState.present &&
                        b.diskSnapshot?.contentHash == incorporated.hash
                  : b.diskState == DocumentDiskState.deleted),
        );
  }

  /// Suppress only notifications already reflected in the accepted inventory,
  /// the live buffers and the disk. Recheck every endpoint after the last await.
  Future<bool> acknowledges(
    WorkspaceFileMonitorEvent event,
    WorkspaceService service,
    WorkspaceState? Function() current,
  ) async {
    if (event.isDirectory) return false;
    final paths = {event.path, ?event.destinationPath}
      ..removeWhere(isBusyMarkTopicStagingPath);
    if (paths.isEmpty || !paths.every(states.containsKey)) return false;
    final CanonicalPathAnchor anchor;
    try {
      anchor = await captureCanonicalDirectoryAnchor(rootPath);
    } on Object {
      return false;
    }
    for (final path in paths) {
      if (!_matches(path, current())) return false;
      final incorporated = states[path]!;
      try {
        final resolution = await resolveAnchoredPath(
          anchor,
          path,
          allowRoot: false,
          allowMissingAncestors: true,
        );
        if (!incorporated.exists) {
          if (resolution.type != FileSystemEntityType.notFound) return false;
        } else {
          if (resolution.type != FileSystemEntityType.file) return false;
          final disk = await service.fileSnapshot(resolution.path);
          if (disk.contentHash != incorporated.hash ||
              await service.fileChangedSince(resolution.path, disk)) {
            return false;
          }
        }
      } on Object {
        return false;
      }
    }
    final live = current();
    return paths.every((path) => _matches(path, live));
  }
}
