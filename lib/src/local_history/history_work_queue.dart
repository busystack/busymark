import 'dart:async';

/// Coalesces retries without postponing a scheduled checkpoint on every edit.
final class HistoryCheckpointTimers {
  HistoryCheckpointTimers(this.createTimer);

  final Timer Function(Duration, void Function()) createTimer;
  final _timers = <String, Timer>{};

  void schedule(String owner, Duration delay, void Function() callback) {
    if (_timers.containsKey(owner)) return;
    late final Timer timer;
    timer = createTimer(delay, () {
      if (!identical(_timers[owner], timer)) return;
      _timers.remove(owner);
      callback();
    });
    _timers[owner] = timer;
  }

  void cancel(String owner) => _timers.remove(owner)?.cancel();

  void cancelTimers() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
  }
}

/// Reserve every owner before awaiting any one of them. All reservations run
/// through the controller's usual durable-write boundary. A failed admission
/// must also wake the waiter, so no other owner is left blocked.
Future<void> withHistoryBarrier(
  Iterable<String> owners,
  Future<void> Function() operation, {
  required Future<void> Function(String, Future<void> Function()) enqueue,
}) async {
  final release = Completer<void>();
  final entered = <Future<void>>[];
  final barriers = <Future<void>>[];
  try {
    for (final owner in owners.toSet()) {
      final ready = Completer<void>();
      entered.add(ready.future);
      barriers.add(
        enqueue(owner, () {
          ready.complete();
          return release.future;
        }).catchError((Object error, StackTrace stack) {
          if (ready.isCompleted) Error.throwWithStackTrace(error, stack);
          ready.completeError(error, stack);
        }),
      );
    }
    await Future.wait(entered, eagerError: true);
    await operation();
  } finally {
    release.complete();
    await Future.wait(barriers);
  }
}
