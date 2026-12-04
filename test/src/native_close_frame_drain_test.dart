import 'package:busymark/src/app/native_close_frame_drain.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('suspends submissions and waits for the last existing frame', () async {
    final source = _FakeFrameSource(producedFrameNumber: 10);
    final drain = NativeCloseFrameDrain(source: source)..start();
    final closing = drain.closeAfterDraining(() async {
      expect(source.submissionsSuspended, isTrue);
      source.closed = true;
      return true;
    });

    expect(source.submissionsSuspended, isTrue);
    source.rasterize(9);
    await Future<void>.delayed(Duration.zero);
    expect(source.closed, isFalse);

    // Frame numbers can still advance after submission is suspended.
    source.producedFrameNumber = 11;
    source.rasterize(10);
    await closing;
    expect(source.closed, isTrue);
    drain.dispose();
  });

  test('closes a quiet tree without waiting for a new frame', () async {
    final source = _FakeFrameSource(producedFrameNumber: 4);
    final drain = NativeCloseFrameDrain(
      source: source,
      timeout: const Duration(days: 1),
    )..start();
    source.rasterize(4);

    expect(drain.shouldMuteTickers, isFalse);
    await drain.closeAfterDraining(() async {
      expect(source.submissionsSuspended, isTrue);
      return true;
    });
    drain.dispose();
  });

  test('identifies a scheduled frame or ticker before muting', () {
    final source = _FakeFrameSource(producedFrameNumber: 4)
      ..hasScheduledFrame = true;
    final drain = NativeCloseFrameDrain(source: source)..start();
    source.rasterize(4);

    expect(drain.shouldMuteTickers, isTrue);
    source.hasScheduledFrame = false;
    source.transientCallbackCount = 1;
    expect(drain.shouldMuteTickers, isTrue);
    drain.dispose();
  });

  test('continues after a missing timing and unregisters once', () async {
    final source = _FakeFrameSource(producedFrameNumber: 2);
    final drain = NativeCloseFrameDrain(source: source, timeout: Duration.zero);

    await drain.closeAfterDraining(() async {
      expect(source.submissionsSuspended, isTrue);
      source.closed = true;
      return true;
    });
    expect(source.closed, isTrue);
    drain.dispose();
    drain.dispose();
    expect(source.waitingListeners, 0);
  });

  testWidgets('restores Flutter view submission when native close fails', (
    tester,
  ) async {
    await tester.pumpWidget(const SizedBox());
    final binding = RendererBinding.instance;
    final views = binding.renderViews.toList();
    expect(views, isNotEmpty);

    final drain = NativeCloseFrameDrain(
      source: FlutterNativeCloseFrameSource(),
      timeout: Duration.zero,
    );
    await tester.runAsync(() async {
      await expectLater(
        drain.closeAfterDraining(() async {
          expect(binding.renderViews, isEmpty);
          throw StateError('Close failed');
        }),
        throwsStateError,
      );
    });
    expect(binding.renderViews, views);
    drain.dispose();
  });
}

class _FakeFrameSource implements NativeCloseFrameSource {
  _FakeFrameSource({required this.producedFrameNumber});

  @override
  int producedFrameNumber;

  @override
  bool hasScheduledFrame = false;

  @override
  int transientCallbackCount = 0;

  bool submissionsSuspended = false;
  bool closed = false;

  final _listeners = <void Function(Iterable<int>)>{};

  int get waitingListeners => _listeners.length;

  @override
  VoidCallback suspendFrameSubmission() {
    submissionsSuspended = true;
    return () => submissionsSuspended = false;
  }

  @override
  void addRasterizedFramesListener(void Function(Iterable<int>) listener) {
    _listeners.add(listener);
  }

  @override
  void removeRasterizedFramesListener(void Function(Iterable<int>) listener) {
    _listeners.remove(listener);
  }

  void rasterize(int frameNumber) {
    for (final listener in _listeners.toList(growable: false)) {
      listener([frameNumber]);
    }
  }
}
