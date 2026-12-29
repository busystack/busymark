import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;

import '../app/app_routes.dart';
import '../app/app_settings.dart';
import '../nextcloud_notes/application/nextcloud_connection.dart';
import '../app/window_routes.dart';
import '../app/busymark_toast.dart';
import '../app/localization.dart';
import 'notes/notes_settings_departure.dart';
import '../search/search_session.dart';
import '../workspace/workspace_controller.dart';
import '../workspace/workspace_safety.dart';
import 'workspace_tab_actions.dart';

final workspaceNavigationProvider = Provider(WorkspaceNavigation.new);

/// Owns resource navigation for the lifetime of the window. Its dialogs use
/// the root navigator even when a header, search row or workspace disappears.
class WorkspaceNavigation {
  WorkspaceNavigation(this._ref) : _routes = _ref.read(windowRoutesProvider) {
    void routeChanged() {
      _intent = null;
      _revision++;
    }

    _routes.addListener(routeChanged);
    _ref.onDispose(() {
      _routes.removeListener(routeChanged);
    });
  }

  final Ref _ref;
  ProviderContainer get container => _ref.container;
  final WindowRoutes _routes;
  GoRouter get router => _routes.router;
  int _revision = 0;
  int _request = 0;
  // Revealing a workspace changes the route and retires the origin guard.
  // Retain the operation identity across that route change for range scrolling.
  bool Function() guardReveal() {
    final request = _request;
    return () =>
        _ref.mounted &&
        request == _request &&
        _routes.value.path == '/workspace';
  }

  Object? _intent;
  Future<void>? _finishing;

  BuildContext? get dialogContext =>
      router.routerDelegate.navigatorKey.currentContext;

  Future<void> run(
    Object intent,
    Future<void> Function(Uri origin, bool Function() isCurrent) navigate,
  ) async {
    if (_intent == intent) return;
    _intent = intent;
    _request++;
    final revision = ++_revision;
    final origin = _routes.value;
    final previous = _finishing;
    final finished = Completer<void>();
    _finishing = finished.future;
    bool current() => _ref.mounted && revision == _revision;
    try {
      // Let a superseded operation release any controller loading state
      // before the next intent starts against that workspace.
      if (previous != null) await previous;
      if (current()) await navigate(origin, current);
    } finally {
      if (identical(_finishing, finished.future)) _finishing = null;
      if (revision == _revision) _intent = null;
      finished.complete();
    }
  }

  Future<bool> confirmDeparture({
    required bool Function() canContinue,
    Future<bool> Function()? validateDestination,
    bool deferDiscard = false,
  }) async {
    final context = dialogContext;
    return context != null &&
        canContinue() &&
        await confirmWorkspaceDeparture(
          context,
          container,
          canContinue: canContinue,
          validateDestination: validateDestination,
          deferDiscard: deferDiscard,
        );
  }

  Future<void> goHome() => run(this, (origin, isCurrent) async {
    final context = dialogContext;
    if (origin.path == '/' ||
        context == null ||
        (router.routerDelegate.navigatorKey.currentState?.canPop() ?? false)) {
      return;
    }
    if (origin.path == settingsRoutePath &&
        !await confirmNotesSettingsDeparture(context)) {
      return;
    }
    if (!isCurrent()) return;
    if (settingsReturnTargetForUri(origin) == SettingsReturnTarget.workspace &&
        !await confirmDeparture(canContinue: isCurrent)) {
      return;
    }
    if (isCurrent()) router.go('/');
  });

  void reveal({bool focusNewDocument = false}) {
    _ref.read(revealOpenedDocumentProvider)();
    _ref.read(searchSessionProvider.notifier).close(restoreFocus: false);
    if (focusNewDocument) {
      final id = _ref.read(workspaceControllerProvider).activeBufferId;
      if (id != null) {
        _ref
            .read(workspaceControllerProvider.notifier)
            .focusNewlyCreatedDocument(id);
      }
    }
    router.go('/workspace');
  }

  void showUnavailable() {
    final context = dialogContext;
    if (context == null) return;
    BusyMarkToastOverlay.show(
      context,
      message: context.l10n.searchResourceUnavailable,
    );
  }
}

/// Follow a resource using the same departure checks from Recent and Bookmarks.
Future<void> navigateResource(
  WorkspaceNavigation navigation,
  RecentResource resource,
  bool Function() currentNavigation, {
  bool Function()? validateIdentity,
  Future<void> Function()? onRevealed,
  bool markdownFolder = false,
}) async {
  final container = navigation.container;
  final controller = container.read(workspaceControllerProvider.notifier);
  final search = container.read(searchSessionProvider);
  bool currentRequest() {
    if (!currentNavigation() || validateIdentity?.call() == false) return false;
    final live = container.read(searchSessionProvider);
    return live.requestRevision == search.requestRevision &&
        (!search.active ||
            live.active &&
                live.focusRequest == search.focusRequest &&
                live.category == search.category &&
                live.query == search.query);
  }

  final current = container.read(workspaceControllerProvider).workspace;
  void unavailable() {
    if (currentRequest()) {
      navigation.showUnavailable();
    }
  }

  late final bool opened;
  if (resource.accountId case final accountId?) {
    final repository = await container.read(
      nextcloudNotesRepositoryProvider.future,
    );
    if (!currentRequest()) return;
    bool available() {
      if (repository.accountById(accountId) == null) return false;
      if (!resource.isDocument) return true;
      final localId = resource.localId;
      return localId != null &&
          repository.availableRecentNote(accountId, localId) != null;
    }

    if (!available()) {
      unavailable();
      return;
    }
    if (current?.nextcloudAccountId == accountId) {
      opened =
          resource.localId == null ||
          await controller.openNextcloudNote(
            resource.localId!,
            acceptNavigation: () => currentRequest() && available(),
          );
    } else {
      if (!await navigation.confirmDeparture(
            canContinue: () => currentRequest() && available(),
          ) ||
          !currentRequest()) {
        if (!available()) unavailable();
        return;
      }
      opened = await controller.openNextcloudWorkspace(
        accountId,
        noteLocalId: resource.localId,
        acceptNavigation: currentRequest,
      );
    }
  } else {
    Future<bool> available() async {
      final type = await FileSystemEntity.type(resource.path);
      if (type != FileSystemEntityType.file &&
          (resource.isDocument || type != FileSystemEntityType.directory)) {
        return false;
      }
      final root = resource.ownerRoot;
      return (root == null || await Directory(root).exists()) &&
          validateIdentity?.call() != false;
    }

    if (!await available()) {
      unavailable();
      return;
    }
    if (!currentRequest()) return;
    final currentRoot = current?.filesystemRootPath;
    final sameOwner =
        currentRoot != null &&
        (resource.ownerRoot != null
            ? (markdownFolder ||
                      current!.writersideProject != null ||
                      current.writersideModule != null) &&
                  p.equals(currentRoot, resource.ownerRoot!)
            : current!.fileByPath(resource.path) != null);
    if (resource.isDocument && sameOwner) {
      opened = await controller.openActiveFile(
        resource.path,
        acceptNavigation: currentRequest,
      );
    } else {
      if (!await navigation.confirmDeparture(
            canContinue: currentRequest,
            validateDestination: available,
          ) ||
          !currentRequest()) {
        if (currentRequest() && !await available()) unavailable();
        return;
      }
      var published = false;
      await controller.openPath(
        resource.ownerRoot ?? resource.path,
        markdownFolder: markdownFolder,
        documentPath: resource.ownerRoot == null ? null : resource.path,
        acceptNavigation: currentRequest,
        onOpened: () => published = true,
      );
      opened = published;
    }
  }
  if (!opened) {
    unavailable();
    return;
  }
  if (currentRequest()) {
    navigation.reveal();
    await onRevealed?.call();
    await controller.recordRecentResource(
      RecentResource(
        path: resource.path,
        kind: resource.kind,
        accountId: resource.accountId,
        accountLabel: resource.accountLabel,
        localId: resource.localId,
        title: resource.title,
        ownerRoot: markdownFolder ? null : resource.ownerRoot,
        document: resource.isDocument,
        lastOpenedAt: DateTime.now(),
      ),
    );
  }
}
