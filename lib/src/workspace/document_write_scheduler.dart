import 'dart:async';

/// Owns the window's idle deadlines and serializes writes. Document identity,
/// snapshot capture and failure reporting belong to the caller.
class DocumentWriteScheduler {
  static const autoSaveDelay = Duration(milliseconds: 1500);
  final _autoSaveDebounces = <String, Timer>{};
  final _bufferWriteQueues = <String, Future<void>>{};
  Timer? _persistenceDebounce;
  Future<void> _persistenceWrites = Future.value();

  bool get hasPendingWrites => _bufferWriteQueues.isNotEmpty;
  Future<void> get persistenceWrites => _persistenceWrites;

  void scheduleAutoSave(String bufferId, Future<void> Function() save) {
    cancelAutoSave(bufferId);
    late final Timer timer;
    timer = Timer(autoSaveDelay, () {
      unawaited(
        enqueueBufferWrite(bufferId, () async {
          // A newer edit or an explicit save may have superseded this timer
          // while it was waiting behind a write to the same buffer.
          if (!identical(_autoSaveDebounces[bufferId], timer)) return;
          _autoSaveDebounces.remove(bufferId);
          await save();
        }),
      );
    });
    _autoSaveDebounces[bufferId] = timer;
  }

  void cancelAutoSave(String bufferId) {
    _autoSaveDebounces.remove(bufferId)?.cancel();
  }

  void cancelAllAutoSaves() {
    for (final timer in _autoSaveDebounces.values) {
      timer.cancel();
    }
    _autoSaveDebounces.clear();
  }

  Future<T> enqueueBufferWrite<T>(String bufferId, Future<T> Function() write) {
    final prior = _bufferWriteQueues[bufferId] ?? Future<void>.value();
    final result = prior.then((_) => write());
    late final Future<void> tail;
    tail = result.then<void>((_) {}, onError: (_, _) {}).whenComplete(() {
      if (identical(_bufferWriteQueues[bufferId], tail)) {
        _bufferWriteQueues.remove(bufferId);
      }
    });
    _bufferWriteQueues[bufferId] = tail;
    return result;
  }

  Future<void> drainBufferWrites() async {
    while (_bufferWriteQueues.isNotEmpty) {
      await Future.wait(_bufferWriteQueues.values.toList(growable: false));
    }
  }

  void schedulePersistence(Duration delay, Future<void> Function() save) {
    cancelPersistence();
    if (delay == Duration.zero) {
      unawaited(save());
      return;
    }
    _persistenceDebounce = Timer(delay, () {
      _persistenceDebounce = null;
      unawaited(save());
    });
  }

  void cancelPersistence() {
    _persistenceDebounce?.cancel();
    _persistenceDebounce = null;
  }

  /// The close barrier must see the latest error. A later retry still runs
  /// after the previous attempt has finished, even if it failed.
  Future<void> enqueuePersistence(Future<void> Function() write) {
    final prior = _persistenceWrites.then<void>((_) {}, onError: (_, _) {});
    return _persistenceWrites = prior.then((_) => write());
  }

  void dispose() {
    cancelAllAutoSaves();
    cancelPersistence();
  }
}
