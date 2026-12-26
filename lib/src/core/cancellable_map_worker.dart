import 'dart:async';
import 'dart:isolate';

typedef WorkerMessage = Map<Object?, Object?>;
typedef _Handler = WorkerMessage Function(WorkerMessage);

/// One in-flight request. Only an idle session may process a second request.
/// The receiving port stays alive for the lifetime of the isolate so crashes
/// and exits still complete the current request after session reuse.
class CancellableMapWorker {
  CancellableMapWorker(this._handle, {required this.debugName});

  final _Handler _handle;
  final String debugName;
  Isolate? _isolate;
  ReceivePort? _replies;
  SendPort? _requests;
  Completer<WorkerMessage?>? _pending;

  Future<WorkerMessage?> run(WorkerMessage request, {bool reuse = false}) {
    final pending = Completer<WorkerMessage?>();
    final requests = _requests;
    if (reuse && requests != null && _pending == null) {
      _pending = pending;
      requests.send(request);
    } else {
      cancel();
      _pending = pending;
      final replies = _replies = ReceivePort();
      replies.listen((message) {
        if (!identical(replies, _replies)) return;
        if (message is SendPort) {
          _requests = message;
        } else if (message is WorkerMessage) {
          _pending?.complete(message);
          _pending = null;
          if (!reuse) cancel();
        } else {
          // Isolate errors arrive as a pair of strings, exits as null.
          cancel();
        }
      });
      unawaited(_spawn(replies, request, reuse));
    }
    return pending.future;
  }

  Future<void> _spawn(
    ReceivePort replies,
    WorkerMessage request,
    bool reuse,
  ) async {
    final port = replies.sendPort;
    try {
      final isolate = await Isolate.spawn(
        _main,
        (port, _handle, request, reuse),
        debugName: debugName,
        onExit: port,
        onError: port,
      );
      if (identical(replies, _replies)) {
        _isolate = isolate;
      } else {
        isolate.kill(priority: Isolate.immediate);
      }
    } on Object {
      if (identical(replies, _replies)) cancel();
    }
  }

  void cancel() {
    _pending?.complete(null);
    _pending = null;
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
    _requests = null;
    _replies?.close();
    _replies = null;
  }

  static void _main((SendPort, _Handler, WorkerMessage, bool) payload) {
    final (replies, handle, request, reuse) = payload;
    if (reuse) {
      final requests = ReceivePort();
      replies.send(requests.sendPort);
      requests.listen(
        (message) => replies.send(handle(message as WorkerMessage)),
      );
    }
    replies.send(handle(request));
  }
}
