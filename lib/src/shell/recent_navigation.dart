import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';

import '../app/app_settings.dart';
import '../app/busymark_toast.dart';
import '../app/localization.dart';
import '../bookmarks/bookmark.dart';
import '../workspace/bookmark_resolution.dart';
import 'bookmark_actions.dart';
import 'workspace_navigation.dart';

Future<void> openRecentResource(WidgetRef ref, RecentResource resource) {
  final navigation = ref.read(workspaceNavigationProvider);
  return navigation.run(
    (recent: resource.identity),
    (_, currentRequest) =>
        navigateResource(navigation, resource, currentRequest),
  );
}

enum RecentNavigationAction {
  bookmark,
  openInFiles,
  copyPath,
  removeFromRecent,
}

Future<void> runRecentNavigationAction(
  BuildContext context,
  WidgetRef ref,
  RecentResource resource,
  RecentNavigationAction action,
) async {
  switch (action) {
    case RecentNavigationAction.bookmark:
      await addBookmark(
        ref,
        () => Bookmark(
          recentTarget(resource),
          resource.title?.trim().isNotEmpty == true
              ? resource.title!
              : resource.localId ?? p.basename(resource.path),
        ),
      );
    case RecentNavigationAction.removeFromRecent:
      await ref
          .read(appSettingsControllerProvider.notifier)
          .removeRecentWorkspace(resource.identity);
    case RecentNavigationAction.copyPath:
      await Clipboard.setData(ClipboardData(text: resource.path));
    case RecentNavigationAction.openInFiles:
      final type = await FileSystemEntity.type(resource.path);
      if (!context.mounted) return;
      if (type == FileSystemEntityType.notFound) {
        BusyMarkToastOverlay.show(
          context,
          message: context.l10n.searchResourceUnavailable,
        );
        return;
      }
      await launchUrl(
        Uri.directory(
          type == FileSystemEntityType.directory
              ? resource.path
              : p.dirname(resource.path),
        ),
      );
  }
}
