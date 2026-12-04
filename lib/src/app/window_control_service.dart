import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:window_manager/window_manager.dart';

import 'native_close_frame_drain.dart';

enum WindowCloseAction { cancel, discard, save }

abstract interface class NativeWindowController {
  Future<void> setPreventClose(bool value);

  Future<bool> isFullScreen();

  Future<void> setFullScreen(bool value);

  Future<void> close();

  void addListener(WindowListener listener);

  void removeListener(WindowListener listener);
}

class WindowManagerNativeWindowController implements NativeWindowController {
  const WindowManagerNativeWindowController();

  @override
  Future<void> setPreventClose(bool value) {
    return _ignoreMissingPlugin(() => windowManager.setPreventClose(value));
  }

  @override
  Future<bool> isFullScreen() async {
    try {
      return await windowManager.isFullScreen();
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<void> setFullScreen(bool value) {
    return _ignoreMissingPlugin(() => windowManager.setFullScreen(value));
  }

  @override
  Future<void> close() {
    // The Linux platform handler releases the GtkApplication/window ownership
    // before ending its main loop. Going back through window_manager here
    // dispatches a second GTK close event after the close guard has already
    // authorized shutdown.
    if (defaultTargetPlatform == TargetPlatform.linux) {
      return SystemNavigator.pop();
    }
    return _ignoreMissingPlugin(windowManager.close);
  }

  @override
  void addListener(WindowListener listener) {
    windowManager.addListener(listener);
  }

  @override
  void removeListener(WindowListener listener) {
    windowManager.removeListener(listener);
  }

  Future<void> _ignoreMissingPlugin(Future<void> Function() action) async {
    try {
      await action();
    } on MissingPluginException {
      // Widget tests do not have the native window_manager plugin attached.
    }
  }
}

class WindowControlService extends ChangeNotifier {
  WindowControlService({
    required NativeWindowController nativeWindow,
    NativeCloseFrameDrain? frameDrain,
  }) : _nativeWindow = nativeWindow,
       _frameDrain = frameDrain;

  final NativeWindowController _nativeWindow;
  final NativeCloseFrameDrain? _frameDrain;
  WindowListener? _listener;
  Future<void> Function()? _onCloseRequest;
  Future<void>? _pendingCloseRequest;
  var _closeInProgress = false;
  var _initialized = false;
  var _disposed = false;
  var _fullScreen = false;
  var _fullScreenChangeInProgress = false;

  bool get isFullScreen => _fullScreen;
  bool get isClosing => _closeInProgress;

  Future<void> initialize() async {
    if (_initialized || _disposed) {
      return;
    }
    _initialized = true;
    final listener = _BusyMarkWindowListener(
      onCloseRequest: _handleNativeCloseRequest,
      onFullScreenChanged: _setFullScreen,
    );
    _listener = listener;
    _nativeWindow.addListener(listener);
    await _nativeWindow.setPreventClose(true);
    final fullScreen = await _nativeWindow.isFullScreen();
    if (!_disposed) {
      _setFullScreen(fullScreen);
    }
  }

  void registerCloseHandler(Future<void> Function() onCloseRequest) {
    _onCloseRequest = onCloseRequest;
  }

  void unregisterCloseHandler() {
    _onCloseRequest = null;
  }

  Future<void> toggleFullScreen() async {
    if (_disposed || _fullScreenChangeInProgress) {
      return;
    }
    _fullScreenChangeInProgress = true;
    try {
      final next = !await _nativeWindow.isFullScreen();
      await _nativeWindow.setFullScreen(next);
      if (!_disposed) {
        _setFullScreen(next);
      }
    } finally {
      _fullScreenChangeInProgress = false;
    }
  }

  Future<void> handleCloseRequest({
    required bool hasUnsavedChanges,
    required bool confirmCloseWithUnsavedChanges,
    required Future<WindowCloseAction?> Function() showCloseDialog,
    required Future<bool> Function() saveChanges,
    Future<void> Function()? beforeClose,
    Future<bool> Function()? discardChanges,
    Future<bool> Function()? finalCloseGuard,
    bool Function()? revalidateClose,
  }) async {
    Future<void> finish() async {
      if (_disposed) return;
      if (finalCloseGuard != null && !await finalCloseGuard()) {
        await _nativeWindow.setPreventClose(true);
        return;
      }
      await closeWindow(revalidateClose: revalidateClose);
    }

    if (_disposed || _closeInProgress) {
      return;
    }
    if (!hasUnsavedChanges || !confirmCloseWithUnsavedChanges) {
      await beforeClose?.call();
      await finish();
      return;
    }

    final action = await showCloseDialog();
    switch (action) {
      case WindowCloseAction.discard:
        if (await discardChanges?.call() != false) {
          await finish();
        } else {
          await _nativeWindow.setPreventClose(true);
        }
      case WindowCloseAction.save:
        if (await saveChanges()) {
          await beforeClose?.call();
          await finish();
        } else {
          await _nativeWindow.setPreventClose(true);
        }
      case WindowCloseAction.cancel:
      case null:
        await _nativeWindow.setPreventClose(true);
    }
  }

  Future<void> closeWindow({bool Function()? revalidateClose}) async {
    if (_disposed || _closeInProgress) {
      return;
    }
    _closeInProgress = true;

    Future<bool> closeIfAuthorized() async {
      if (_disposed || revalidateClose?.call() == false) return false;
      await _nativeWindow.setPreventClose(false);
      if (_disposed) return false;
      await _nativeWindow.close();
      return true;
    }

    try {
      final drain = _frameDrain;
      _closeInProgress = drain == null
          ? await closeIfAuthorized()
          : await drain.closeAfterDraining(closeIfAuthorized);
    } on Object {
      _closeInProgress = false;
      if (!_disposed) await _nativeWindow.setPreventClose(true);
      rethrow;
    }
  }

  Future<void> requestClose() {
    if (_disposed) return Future<void>.value();
    final pending = _pendingCloseRequest;
    if (pending != null) return pending;
    final handler = _onCloseRequest;
    if (handler == null) return Future<void>.value();
    late final Future<void> request;
    request = Future<void>.sync(handler).whenComplete(() {
      if (identical(_pendingCloseRequest, request)) _pendingCloseRequest = null;
    });
    _pendingCloseRequest = request;
    return request;
  }

  void _handleNativeCloseRequest() => unawaited(requestClose());

  void _setFullScreen(bool value) {
    if (_disposed || _fullScreen == value) {
      return;
    }
    _fullScreen = value;
    notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    _onCloseRequest = null;
    final listener = _listener;
    if (listener != null) {
      _nativeWindow.removeListener(listener);
      _listener = null;
    }
    super.dispose();
  }
}

class _BusyMarkWindowListener with WindowListener {
  const _BusyMarkWindowListener({
    required this.onCloseRequest,
    required this.onFullScreenChanged,
  });

  final VoidCallback onCloseRequest;
  final ValueChanged<bool> onFullScreenChanged;

  @override
  void onWindowClose() {
    onCloseRequest();
  }

  @override
  void onWindowEnterFullScreen() {
    onFullScreenChanged(true);
  }

  @override
  void onWindowLeaveFullScreen() {
    onFullScreenChanged(false);
  }
}

final nativeCloseFrameDrainProvider = Provider<NativeCloseFrameDrain>((ref) {
  final drain = NativeCloseFrameDrain(source: FlutterNativeCloseFrameSource())
    ..start();
  ref.onDispose(drain.dispose);
  return drain;
});

final nativeWindowControllerProvider = Provider<NativeWindowController>(
  (ref) => const WindowManagerNativeWindowController(),
);

final windowControlServiceProvider =
    ChangeNotifierProvider<WindowControlService>((ref) {
      final nativeWindow = ref.watch(nativeWindowControllerProvider);
      final service = WindowControlService(
        nativeWindow: nativeWindow,
        frameDrain:
            defaultTargetPlatform == TargetPlatform.linux &&
                nativeWindow is WindowManagerNativeWindowController
            ? ref.watch(nativeCloseFrameDrainProvider)
            : null,
      );
      return service;
    });
