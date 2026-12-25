import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../workspace/workspace_controller.dart';
import 'app_routes.dart';

void openKeyboardShortcutsSettings(BuildContext context) =>
    openBusyMarkSettingsPage(context, SettingsPage.keyboardShortcuts);

void openBusyMarkSettingsPage(BuildContext context, SettingsPage page) {
  final router = GoRouter.of(context);
  final uri = router.routeInformationProvider.value.uri;
  if (uri.path == '/workspace') {
    final container = ProviderScope.containerOf(context, listen: false);
    if (!container
        .read(workspaceControllerProvider.notifier)
        .propertyEdits
        .flush()) {
      return;
    }
  }
  final settingsUri = Uri.parse(settingsLocationForUri(uri));
  final location = settingsUri
      .replace(
        queryParameters: {
          ...settingsUri.queryParameters,
          'page': settingsPageRouteValue(page),
        },
      )
      .toString();
  if (uri.path == settingsRoutePath) {
    router.replace(location);
  } else {
    router.go(location);
  }
}
