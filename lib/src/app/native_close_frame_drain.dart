import 'dart:async';
import 'dart:ui' show FrameTiming, PlatformDispatcher;

import 'package:flutter/scheduler.dart';

/// The frame information needed to settle graphics work before a native exit.
///
/// Keeping this boundary small makes the shutdown policy independently
/// testable.  In particular, a stale timing callback must not acknowledge a
/// frame that was produced while the window was being closed.
abstract interface class NativeCloseFrameSource {
  int get producedFrameNumber;

  bool get hasScheduledFrame;

  int get transientCallbackCount;

  Future<void> get endOfFrame;

  void addRasterizedFramesListener(void Function(Iterable<int>) listener);

  void removeRasterizedFramesListener(void Function(Iterable<int>) listener);
}

class FlutterNativeCloseFrameSource implements NativeCloseFrameSource {
  final _timingCallbacks =
      <void Function(Iterable<int>), void Function(List<FrameTiming>)>{};

  @override
  int get producedFrameNumber =>
      PlatformDispatcher.instance.frameData.frameNumber;

  @override
  bool get hasScheduledFrame => SchedulerBinding.instance.hasScheduledFrame;

  @override
  int get transientCallbackCount =>
      SchedulerBinding.instance.transientCallbackCount;

  @override
  Future<void> get endOfFrame => SchedulerBinding.instance.endOfFrame;

  @override
  void addRasterizedFramesListener(void Function(Iterable<int>) listener) {
    if (_timingCallbacks.containsKey(listener)) return;
    void callback(List<FrameTiming> timings) {
      listener(timings.map((timing) => timing.frameNumber));
    }

    _timingCallbacks[listener] = callback;
    SchedulerBinding.instance.addTimingsCallback(callback);
  }

  @override
  void removeRasterizedFramesListener(void Function(Iterable<int>) listener) {
    final callback = _timingCallbacks.remove(listener);
    if (callback != null) {
      SchedulerBinding.instance.removeTimingsCallback(callback);
    }
  }
}

/// Waits, with a bounded budget, for the raster thread to finish the last
/// frame emitted before a native window is destroyed.
///
/// Flutter 3.50.1 can otherwise let Linux process teardown race an active
/// Impeller raster task. A timeout deliberately permits closing: trapping a
/// user in an exit request would be worse than retaining the upstream
/// diagnostic, and callers keep all normal close checks in place.
class NativeCloseFrameDrain {
  NativeCloseFrameDrain({
    required NativeCloseFrameSource source,
    this.timeout = const Duration(milliseconds: 1200),
  }) : _source = source;

  final NativeCloseFrameSource _source;
  final Duration timeout;

  var _lastRasterizedFrame = -1;
  var _started = false;
  var _disposed = false;
  int? _waitingForFrame;
  Completer<void>? _waiter;

  late final void Function(Iterable<int>) _onRasterizedFrames =
      _recordRasterizedFrames;

  /// Whether muting tickers requires a new Flutter frame before close.
  ///
  /// Do not rebuild a quiescent widget tree merely to make it look closed.
  /// Flutter's Linux embedder can otherwise be handed a brand-new Impeller
  /// raster task at the exact point the process starts exiting.
  bool get shouldMuteTickers =>
      _source.hasScheduledFrame || _source.transientCallbackCount > 0;

  void start() {
    if (_started || _disposed) return;
    _started = true;
    _source.addRasterizedFramesListener(_onRasterizedFrames);
  }

  /// Waits for all frames produced before the native window is destroyed.
  ///
  /// [tickersWereMuted] is true only when the caller rebuilt to turn off
  /// tickers.  A quiet tree must not be rebuilt on its way out: it may have no
  /// work to settle, while that rebuild would manufacture new raster work.
  ///
  /// Returns false only when the bounded graphics wait could not be confirmed.
  /// The caller still closes normally in that case.
  Future<bool> drainAfterMuting({required bool tickersWereMuted}) async {
    if (_disposed) return false;
    if (!_started) start();
    final watch = Stopwatch()..start();
    if (tickersWereMuted) {
      try {
        await _source.endOfFrame.timeout(timeout);
      } on TimeoutException {
        return false;
      }
    }
    while (!_disposed && _source.producedFrameNumber > _lastRasterizedFrame) {
      final remaining = timeout - watch.elapsed;
      if (remaining <= Duration.zero) return false;
      final waiter = Completer<void>();
      _waitingForFrame = _source.producedFrameNumber;
      _waiter = waiter;
      _completeWaiterIfReady();
      try {
        if (!waiter.isCompleted) {
          await waiter.future.timeout(remaining);
        }
      } on TimeoutException {
        return false;
      } finally {
        if (identical(_waiter, waiter)) {
          _waiter = null;
          _waitingForFrame = null;
        }
      }
    }
    return !_disposed;
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    if (_started) {
      _source.removeRasterizedFramesListener(_onRasterizedFrames);
      _started = false;
    }
    _waiter?.complete();
    _waiter = null;
    _waitingForFrame = null;
  }

  void _recordRasterizedFrames(Iterable<int> frameNumbers) {
    for (final frameNumber in frameNumbers) {
      if (frameNumber > _lastRasterizedFrame) {
        _lastRasterizedFrame = frameNumber;
      }
    }
    _completeWaiterIfReady();
  }

  void _completeWaiterIfReady() {
    final target = _waitingForFrame;
    final waiter = _waiter;
    if (target != null &&
        waiter != null &&
        !waiter.isCompleted &&
        _lastRasterizedFrame >= target) {
      waiter.complete();
    }
  }
}
