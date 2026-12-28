/// Runs operations in order for each key while unrelated keys progress
/// independently. A failure reaches its caller without poisoning later work.
final class KeyedTaskQueue<K> {
  KeyedTaskQueue({this.onIdle});

  final void Function(K key)? onIdle;
  final _tails = <K, Future<void>>{};

  Iterable<K> get keys => _tails.keys;
  Future<void>? pending(K owner) => _tails[owner];

  Future<T> enqueue<T>(K owner, Future<T> Function() operation) {
    final prior = _tails[owner] ?? Future<void>.value();
    final result = prior.then<T>((_) => operation());
    late final Future<void> tail;
    tail = result.then<void>((_) {}, onError: (_, _) {}).whenComplete(() {
      if (identical(_tails[owner], tail)) {
        _tails.remove(owner);
        onIdle?.call(owner);
      }
    });
    _tails[owner] = tail;
    return result;
  }

  /// Include work accepted while the current batch was completing.
  Future<void> drain({bool Function()? whileCurrent}) async {
    while (_tails.isNotEmpty && (whileCurrent?.call() ?? true)) {
      await Future.wait(_tails.values.toList(growable: false));
    }
  }
}
