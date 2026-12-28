import 'package:flutter/widgets.dart';

/// Controls how a toast is ordered when another toast is already visible.
enum BusyMarkToastPriority { normal, high }

/// Lets controls request feedback without importing the overlay's controls.
class BusyMarkToastScope extends InheritedWidget {
  const BusyMarkToastScope({
    super.key,
    required this.present,
    required super.child,
  });

  final void Function({
    required String message,
    required String? actionLabel,
    required VoidCallback? onAction,
    required FocusScopeNode? actionScope,
    required Duration duration,
    required BusyMarkToastPriority priority,
  })
  present;

  static bool maybeShow(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 5),
    BusyMarkToastPriority priority = BusyMarkToastPriority.normal,
  }) {
    final host = context
        .dependOnInheritedWidgetOfExactType<BusyMarkToastScope>()
        ?.present;
    if (host == null) {
      return false;
    }
    host(
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
      actionScope: onAction == null ? null : FocusScope.of(context),
      duration: duration,
      priority: priority,
    );
    return true;
  }

  @override
  bool updateShouldNotify(BusyMarkToastScope oldWidget) =>
      oldWidget.present != present;
}
