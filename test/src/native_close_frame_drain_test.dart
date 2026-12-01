import 'package:busymark/src/app/native_close_frame_drain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('waits for the frame produced after tickers are muted', () async {
    final source = _FakeFrameSource(producedFrameNumber: 9);
    final drain = NativeCloseFrameDrain(source: source);
    drain.start();
    source.rasterize(9);
    source.onEndOfFrame = () => source.producedFrameNumber = 10;

    final waiting = drain.drainAfterMuting(tickersWereMuted: true);
    source.rasterize(9);
    await Future<void>.delayed(Duration.zero);
    expect(source.waitingListeners, 1);
    source.rasterize(10);

    expect(await waiting, isTrue);
    drain.dispose();
  });

  test(
    'identifies a scheduled frame even after earlier raster work settled',
    () {
      final source = _FakeFrameSource(
        producedFrameNumber: 4,
        hasScheduledFrame: true,
      );
      final drain = NativeCloseFrameDrain(source: source);
      drain.start();
      source.rasterize(4);

      expect(drain.shouldMuteTickers, isTrue);
      source.hasScheduledFrame = false;
      source.transientCallbackCount = 1;
      expect(drain.shouldMuteTickers, isTrue);
      drain.dispose();
    },
  );

  test(
    'does not rebuild a quiet tree merely because an old frame is pending',
    () async {
      final source = _FakeFrameSource(producedFrameNumber: 4);
      final drain = NativeCloseFrameDrain(source: source);
      drain.start();

      expect(drain.shouldMuteTickers, isFalse);
      final waiting = drain.drainAfterMuting(tickersWereMuted: false);
      await Future<void>.delayed(Duration.zero);
      expect(source.endOfFrameRequests, 0);
      source.rasterize(4);
      expect(await waiting, isTrue);
      drain.dispose();
    },
  );

  test('does not let a stale raster timing acknowledge a new frame', () async {
    final source = _FakeFrameSource(producedFrameNumber: 6);
    final drain = NativeCloseFrameDrain(source: source);
    drain.start();
    source.rasterize(6);
    source.onEndOfFrame = () => source.producedFrameNumber = 7;

    final waiting = drain.drainAfterMuting(tickersWereMuted: true);
    source.rasterize(6);
    await Future<void>.delayed(Duration.zero);
    expect(source.waitingListeners, 1);
    source.rasterize(7);

    expect(await waiting, isTrue);
    drain.dispose();
  });

  test(
    'returns false after the bounded wait and unregisters exactly once',
    () async {
      final source = _FakeFrameSource(producedFrameNumber: 2);
      final drain = NativeCloseFrameDrain(
        source: source,
        timeout: Duration.zero,
      );
      drain.start();
      source.onEndOfFrame = () => source.producedFrameNumber = 3;

      expect(await drain.drainAfterMuting(tickersWereMuted: true), isFalse);
      drain.dispose();
      drain.dispose();

      expect(source.addedListeners, 1);
      expect(source.removedListeners, 1);
    },
  );
}

class _FakeFrameSource implements NativeCloseFrameSource {
  _FakeFrameSource({
    required this.producedFrameNumber,
    this.hasScheduledFrame = false,
  });

  @override
  int producedFrameNumber;

  @override
  bool hasScheduledFrame;

  @override
  int transientCallbackCount = 0;

  void Function()? onEndOfFrame;
  final _listeners = <void Function(Iterable<int>)>{};
  var addedListeners = 0;
  var removedListeners = 0;
  var endOfFrameRequests = 0;

  int get waitingListeners => _listeners.length;

  @override
  Future<void> get endOfFrame async {
    endOfFrameRequests++;
    onEndOfFrame?.call();
  }

  @override
  void addRasterizedFramesListener(void Function(Iterable<int>) listener) {
    addedListeners++;
    _listeners.add(listener);
  }

  @override
  void removeRasterizedFramesListener(void Function(Iterable<int>) listener) {
    removedListeners++;
    _listeners.remove(listener);
  }

  void rasterize(int frameNumber) {
    for (final listener in _listeners.toList(growable: false)) {
      listener([frameNumber]);
    }
  }
}
