import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../shell/notes/notes_settings_departure.dart';
import '../shell/workspace/settings_screen.dart';
import '../shell/workspace/welcome_screen.dart';
import '../shell/workspace/workspace_screen.dart';
import '../app/app_routes.dart';
import '../app/window_routes.dart';

export '../app/app_routes.dart'
    hide SettingsPage, settingsPageFromRouteValue, settingsPageRouteValue;
export '../workspace/settings_navigation.dart';
export '../app/window_routes.dart' show rootNavigatorKey;

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (context, state) =>
            const NoTransitionPage<void>(child: WelcomeScreen()),
      ),
      GoRoute(
        path: '/workspace',
        pageBuilder: (context, state) =>
            const NoTransitionPage<void>(child: WorkspaceScreen()),
      ),
      GoRoute(
        path: settingsRoutePath,
        onExit: (context, state) => confirmNotesSettingsDeparture(context),
        pageBuilder: (context, state) => NoTransitionPage<void>(
          child: SettingsScreen(
            returnTarget: SettingsReturnTarget.fromSettingsUri(state.uri),
            initialPage: settingsPageFromRouteValue(
              state.uri.queryParameters['page'],
            ),
          ),
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  ref.read(windowRoutesProvider).attach(router);
  return router;
});
