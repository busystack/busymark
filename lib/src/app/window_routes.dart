import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'BusyMark root navigator',
);

/// Search and pending actions can observe a window before its first page
/// is mounted. Only the app composition layer constructs the pages.
final windowRoutesProvider = Provider<WindowRoutes>((ref) {
  final routes = WindowRoutes();
  ref.onDispose(routes.dispose);
  return routes;
});

class WindowRoutes extends ValueNotifier<Uri> {
  WindowRoutes() : super(Uri(path: '/'));

  GoRouter? _router;
  GoRouter get router =>
      _router ?? (throw StateError('No router attached to this window'));

  void attach(GoRouter router) {
    if (identical(_router, router)) return;
    _router?.routeInformationProvider.removeListener(_update);
    _router = router;
    router.routeInformationProvider.addListener(_update);
    _update();
  }

  void _update() => value = router.routeInformationProvider.value.uri;

  @override
  void dispose() {
    _router?.routeInformationProvider.removeListener(_update);
    super.dispose();
  }
}
