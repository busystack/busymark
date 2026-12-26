import 'dart:async';
import 'dart:collection';

import 'package:path/path.dart' as p;

import '../core/debug_log.dart';
import 'workspace_file_monitor.dart';

class _QueuedFileMonitorEvent {
  const _QueuedFileMonitorEvent(this.event, this.workspaceGeneration);

  final WorkspaceFileMonitorEvent event;
  final int workspaceGeneration;
}

/// Serializes watch transitions and delivers notifications in source order.
/// Keep the generation captured at admission through asynchronous file work.
final class FileEventQueue {
  FileEventQueue({
    required this.isCurrent,
    required this.blocked,
    required this.handle,
  });

  final bool Function(int generation) isCurrent;
  final bool Function() blocked;
  final Future<void> Function(WorkspaceFileMonitorEvent event, int generation)
  handle;
  final _pending = ListQueue<_QueuedFileMonitorEvent>();
  Future<void>? _lifecycle;
  Timer? _timer;
  bool _running = false;

  void add(WorkspaceFileMonitorEvent event, int generation) {
    if (!isCurrent(generation)) return;
    _pending.add(_QueuedFileMonitorEvent(event, generation));
    _schedule();
  }

  void _schedule() {
    if (_running || _timer != null || _pending.isEmpty || blocked()) return;
    _timer = Timer(Duration.zero, () {
      _timer = null;
      unawaited(_drain());
    });
  }

  // Leave queued work in place while a foreground write owns the workspace.
  // Moving it to a second queue could let a later notification overtake it.
  void resume() => _schedule();

  void clear() {
    _timer?.cancel();
    _timer = null;
    _pending.clear();
  }

  Future<void> _drain() async {
    _running = true;
    try {
      while (_pending.isNotEmpty && !blocked()) {
        final queued = _pending.removeFirst();
        if (!isCurrent(queued.workspaceGeneration)) continue;
        final event = _followMove(queued);
        await handle(event, queued.workspaceGeneration);
      }
    } finally {
      _running = false;
      _schedule();
    }
  }

  WorkspaceFileMonitorEvent _followMove(_QueuedFileMonitorEvent queued) {
    var event = queued.event;
    while (event.kind == WorkspaceFileEventKind.moved &&
        event.destinationPath != null &&
        _pending.isNotEmpty) {
      // WorkspaceFileMonitor preserves insertion order by source path, so
      // an event in another namespace may sit between two legs of one
      // already-committed move chain. Follow the first queued event whose
      // source is the current destination without consuming unrelated
      // work; otherwise A -> B can be treated as a deletion after the
      // filesystem has already advanced B -> C.
      final candidate = _pending
          .where(
            (candidate) =>
                candidate.workspaceGeneration == queued.workspaceGeneration &&
                candidate.event.isDirectory == event.isDirectory &&
                p.equals(candidate.event.path, event.destinationPath!) &&
                (candidate.event.kind == WorkspaceFileEventKind.moved ||
                    candidate.event.kind == WorkspaceFileEventKind.deleted),
          )
          .firstOrNull;
      if (candidate == null) break;
      final next = candidate.event;
      if (next.kind == WorkspaceFileEventKind.moved &&
          next.destinationPath != null) {
        _pending.remove(candidate);
        event = WorkspaceFileMonitorEvent(
          kind: WorkspaceFileEventKind.moved,
          path: event.path,
          destinationPath: next.destinationPath,
          isDirectory: event.isDirectory,
        );
      } else if (next.kind == WorkspaceFileEventKind.deleted) {
        _pending.remove(candidate);
        event = WorkspaceFileMonitorEvent(
          kind: WorkspaceFileEventKind.deleted,
          path: event.path,
          isDirectory: event.isDirectory,
        );
      } else {
        break;
      }
    }

    return event;
  }

  Future<void> transition(Future<void> Function() operation) {
    final prior = _lifecycle;
    // Start the first operation in the caller's zone. A synthetic
    // Future.value() created while a widget-test fake clock is active cannot
    // complete for a caller awaiting from runAsync, which would deadlock the
    // first monitor transition. Later transitions still serialize on the
    // real operation tail.
    final result = prior == null
        ? Future.sync(operation)
        : prior.then((_) => operation());
    // A monitor backend failure belongs to the transition that observed it.
    // Keep the serialized tail usable so a later workspace can stop/restart
    // monitoring instead of inheriting one permanently failed Future.
    _lifecycle = result.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {
        busyMarkDebugLogError(
          '[BusyMark] File monitor lifecycle failed',
          error,
          stackTrace,
        );
      },
    );
    return result;
  }
}
