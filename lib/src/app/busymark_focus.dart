// BusyMark-owned focus presentation. Git retains its own feature primitives.
// Flutter's traditional highlight mode includes mouse input. Track modality
// separately without changing focus ownership, traversal, or global strategy.
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart';
import 'package:yaru/yaru.dart';

abstract final class BusyMarkFocusStyle {
  /// Blend toward Yaru's inverse surface only until focus and text are legible.
  static Color navigationFill(
    ColorScheme scheme, {
    required Color sidebar,
    required Color selected,
  }) {
    final inverse = scheme.inverseSurface;
    final selectedLuminance = selected.computeLuminance() + .05;
    final labelLuminance = scheme.onInverseSurface.computeLuminance() + .05;
    final darkening = inverse.computeLuminance() < sidebar.computeLuminance();
    // Leave room for rounding when the colors are painted into 8-bit pixels.
    final target = darkening
        ? math.min(selectedLuminance / 3.1, labelLuminance / 4.6)
        : math.max(selectedLuminance * 3.1, labelLuminance * 4.6);
    var low = 0.0;
    var high = 1.0;
    for (var step = 0; step < 8; step++) {
      final mix = (low + high) / 2;
      final luminance =
          Color.lerp(sidebar, inverse, mix)!.computeLuminance() + .05;
      if (darkening ? luminance <= target : luminance >= target) {
        high = mix;
      } else {
        low = mix;
      }
    }
    return Color.lerp(sidebar, inverse, high)!;
  }

  // Keep the keyboard outline neutral across desktop accents. For example,
  // Yaru's default orange primary border falls below 3:1 on a selected light
  // sidebar row. High contrast uses the same foreground at full opacity.
  static Color color(ColorScheme scheme, {bool highContrast = false}) =>
      scheme.onSurface.withValues(alpha: highContrast ? 1 : .65);

  static InputDecorationThemeData inputs(
    InputDecorationThemeData base,
    ColorScheme scheme, {
    bool highContrast = false,
  }) => base.copyWith(
    focusedBorder: base.focusedBorder?.copyWith(
      borderSide: BorderSide(
        color: color(scheme, highContrast: highContrast),
        width: kYaruFocusBorderWidth,
      ),
    ),
  );
}

class _InputModality extends ChangeNotifier
    with WidgetsBindingObserver, WindowListener {
  static final instance = _InputModality();
  bool keyboard = true;
  bool? _nativeWindowFocused;

  bool get windowActive {
    final state = WidgetsBinding.instance.lifecycleState;
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      return false;
    }
    // On X11 the lifecycle signal depends on the window manager's focused
    // state bit. The GTK focus-in/out events also cover managers without it.
    return _nativeWindowFocused ??
        (state == null || state == AppLifecycleState.resumed);
  }

  int _users = 0;
  void attach() {
    if (_users++ != 0) return;
    GestureBinding.instance.pointerRouter.addGlobalRoute(_pointer);
    HardwareKeyboard.instance.addHandler(_key);
    WidgetsBinding.instance.addObserver(this);
    windowManager.addListener(this);
  }

  void detach() {
    if (--_users != 0) return;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_pointer);
    HardwareKeyboard.instance.removeHandler(_key);
    WidgetsBinding.instance.removeObserver(this);
    windowManager.removeListener(this);
    keyboard = true;
    _nativeWindowFocused = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => notifyListeners();

  @override
  void onWindowFocus() => _setWindowFocus(true);

  @override
  void onWindowBlur() => _setWindowFocus(false);

  void _setWindowFocus(bool focused) {
    if (_nativeWindowFocused == focused) return;
    _nativeWindowFocused = focused;
    notifyListeners();
  }

  void _set(bool value) {
    if (keyboard == value) return;
    keyboard = value;
    notifyListeners();
  }

  void _pointer(PointerEvent event) {
    if (event is PointerDownEvent) _set(false);
  }

  bool _key(KeyEvent event) {
    if (event is KeyDownEvent || event is KeyRepeatEvent) _set(true);
    return false;
  }
}

/// Input focus and visual focus are independent. A mouse-selected row keeps
/// its focus node; the next keyboard event immediately reveals its indicator.
class BusyMarkFocusIndicator extends StatefulWidget {
  const BusyMarkFocusIndicator({
    super.key,
    required this.child,
    this.borderRadius,
    this.borderStrokeAlign = BorderSide.strokeAlignInside,
    this.enabled = true,
    this.editing = false,
    this.focusNode,
    this.collectionFocusNode,
  }) : builder = null;

  /// Shares the keyboard focus policy with navigation rows that paint a fill.
  const BusyMarkFocusIndicator.fill({
    super.key,
    required this.child,
    required this.focusNode,
    required this.builder,
    this.enabled = true,
  }) : borderRadius = null,
       borderStrokeAlign = BorderSide.strokeAlignInside,
       editing = false,
       collectionFocusNode = null;

  final Widget child;
  final BorderRadiusGeometry? borderRadius;
  final double borderStrokeAlign;
  final bool enabled, editing;
  final FocusNode? focusNode;
  final FocusNode? collectionFocusNode;
  final Widget Function(BuildContext context, bool visible, Widget child)?
  builder;
  @override
  State<BusyMarkFocusIndicator> createState() => _BusyMarkFocusIndicatorState();
}

class _BusyMarkFocusIndicatorState extends State<BusyMarkFocusIndicator> {
  bool _focused = false;
  final _modality = _InputModality.instance;
  @override
  void initState() {
    super.initState();
    _modality.attach();
    _modality.addListener(_changed);
    FocusManager.instance.addListener(_primaryFocusChanged);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  bool get _hasPrimaryFocus =>
      widget.focusNode?.hasPrimaryFocus == true ||
      widget.collectionFocusNode?.hasPrimaryFocus == true;

  void _primaryFocusChanged() {
    if (widget.focusNode != null && _focused != _hasPrimaryFocus) {
      setState(() => _focused = _hasPrimaryFocus);
    }
  }

  @override
  void dispose() {
    _modality.removeListener(_changed);
    _modality.detach();
    FocusManager.instance.removeListener(_primaryFocusChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.focusNode != null) _focused = _hasPrimaryFocus;
    final visible =
        widget.enabled &&
        _focused &&
        (Theme.of(context).platform != TargetPlatform.linux ||
            _modality.windowActive) &&
        (widget.editing || _modality.keyboard);
    if (widget.builder case final builder?) {
      return builder(context, visible, widget.child);
    }
    final color = BusyMarkFocusStyle.color(
      Theme.of(context).colorScheme,
      highContrast: MediaQuery.highContrastOf(context),
    );
    final outline = YaruFocusBorder.primary(
      focused: true,
      onFocusChange: (_) {},
      borderColor: visible ? color : color.withValues(alpha: 0),
      borderRadius: widget.borderRadius,
      borderStrokeAlign: widget.borderStrokeAlign,
      child: widget.child,
    );
    return widget.focusNode != null
        ? outline
        : Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onFocusChange: (focused) => setState(() => _focused = focused),
            child: outline,
          );
  }
}
