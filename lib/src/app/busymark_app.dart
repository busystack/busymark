import '../workspace/workspace_resource_actions.dart';
import 'busymark_resource_menu.dart';
import '../git/application/shared_git_tabs.dart';
import '../search/welcome_notes_action.dart';
import '../nextcloud_notes/application/nextcloud_connection.dart';
import '../nextcloud_notes/application/notes_navigation.dart';
import '../nextcloud_notes/presentation/notes_workspace_ui.dart';
import '../nextcloud_notes/presentation/nextcloud_settings.dart';
import '../references/reference_controller.dart';
import '../editor/document_audio_view.dart';
import '../speech/speech_dialog.dart';
import 'dart:async';
import '../core/debug_log.dart';
import '../editor/editor_text_context_menu.dart';

import 'package:busystack_git_flutter/busystack_git_flutter.dart' as shared;
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'localization.dart';
import '../export/workspace_export_ui.dart';
import '../clipboard/clipboard_history_controller.dart';
import '../git/application/git_controller.dart';
import '../platform/gtk_animation_settings_service.dart';
import '../platform/gtk_header_icon_service.dart';
import '../local_history/local_history_controller.dart';
import '../workspace/workspace_controller.dart';
import '../workspace/workspace_model.dart';
import '../workspace/workspace_navigation.dart';
import '../workspace/workspace_safety.dart';
import '../workspace/workspace_tabs.dart';
import '../workspace/workspace_tab_actions.dart';
import 'app_router.dart';
import 'app_locale.dart';
import 'app_settings.dart';
import '../search/search_session.dart';
import 'command_registry.dart';
import 'command_shortcuts.dart';
import 'keymap_controller.dart';
import 'shortcut_capture.dart';
import 'app_theme.dart';
import 'busymark_dialogs.dart';
import 'busymark_design.dart';
import 'busymark_search_field.dart';
import 'busymark_glyphs.dart';
import 'busymark_toast.dart';
import 'system_accent.dart';
import 'native_close_frame_drain.dart';
import 'window_control_service.dart';
import 'git_dismissal.dart';
import 'document_view_availability.dart';
import 'linux/linux_window_host.dart';

final _busyMarkDefaultCommandRegistryProvider =
    Provider<BusyMarkCommandRegistry>((ref) {
      bool saveCommandAvailable({required bool saveAs}) {
        if (!ref.read(searchSessionProvider.notifier).workspaceVisible) {
          return false;
        }
        final state = ref.read(workspaceControllerProvider);
        final workspace = state.workspace;
        final buffer = state.activeBuffer;
        if (workspace == null ||
            buffer == null ||
            ref.read(localHistoryControllerProvider).selectedRevision != null ||
            ref.read(sharedGitReviewProvider)[workspace.id]?.activeId != null) {
          return false;
        }
        return saveAs ? canSaveMarkdownAs(buffer) : !buffer.readonly;
      }

      final commandIntents = <String, Intent>{
        for (final id in BusyMarkCommandCatalog.notesWorkspaceCommandIds)
          id: _NotesWorkspaceActionIntent(id),
        BusyMarkCommandIds.newNote: const _NotesActionIntent(
          WelcomeNotesAction.create,
        ),
        BusyMarkCommandIds.browseNotes: const _NotesActionIntent(
          WelcomeNotesAction.browse,
        ),
        BusyMarkCommandIds.export: const _ExportIntent(),
        BusyMarkCommandIds.fullScreen: const _ToggleFullScreenIntent(),
        BusyMarkCommandIds.keyboardShortcuts: const _KeyboardShortcutsIntent(),
        BusyMarkCommandIds.syntaxReference: const _SyntaxReferenceIntent(),
        BusyMarkCommandIds.settings: const _SettingsIntent(),
        BusyMarkCommandIds.nextTab: const _NextTabIntent(),
        BusyMarkCommandIds.previousTab: const _PreviousTabIntent(),
        BusyMarkCommandIds.closeTab: const _CloseTabIntent(),
        BusyMarkCommandIds.closeAllTabs: const _CloseAllTabsIntent(),
        BusyMarkCommandIds.toggleSidebar: const _ToggleSidebarIntent(),
        BusyMarkCommandIds.clipboardHistory:
            const _OpenClipboardHistoryIntent(),
        BusyMarkCommandIds.localHistory: const _OpenLocalHistoryIntent(),
        BusyMarkCommandIds.viewEditor: const _DocumentViewModeIntent(
          DocumentViewModePreference.editor,
        ),
        BusyMarkCommandIds.viewSource: const _DocumentViewModeIntent(
          DocumentViewModePreference.source,
        ),
        BusyMarkCommandIds.viewReading: const _DocumentViewModeIntent(
          DocumentViewModePreference.preview,
        ),
        BusyMarkCommandIds.viewSplit: const _DocumentViewModeIntent(
          DocumentViewModePreference.split,
        ),
      };
      final defaults = BusyMarkCommandCatalog.create(
        executions: {
          for (final (id, saveAs) in [
            (BusyMarkCommandIds.save, false),
            (BusyMarkCommandIds.saveAs, true),
          ])
            id: () async {
              final context = rootNavigatorKey.currentContext;
              if (context == null ||
                  (rootNavigatorKey.currentState?.canPop() ?? false)) {
                return;
              }
              bool current() =>
                  ref.mounted && saveCommandAvailable(saveAs: saveAs);
              await saveDocumentFromCommand(
                context,
                ref.container,
                saveAs: saveAs,
                isInScope: current,
              );
            },
          for (final id in BusyMarkResourceMenuButton.commandIds)
            id: () {
              if (!(rootNavigatorKey.currentState?.canPop() ?? false)) {
                ref
                    .read(resourceMenuControllerProvider(id))
                    .open(allowPending: false);
              }
            },
          for (final id in [
            BusyMarkCommandIds.sidebarViewSelector,
            BusyMarkCommandIds.contentViewSelector,
            BusyMarkCommandIds.sidebarFiles,
            BusyMarkCommandIds.sidebarToc,
            BusyMarkCommandIds.sidebarOutline,
            BusyMarkCommandIds.sidebarGit,
            BusyMarkCommandIds.insertAudio,
            BusyMarkCommandIds.readAloud,
          ])
            id: () => ref
                .read(workspaceNavigationCommandProvider.notifier)
                .request(id),
          for (final entry in searchCommandDestinations.entries)
            entry.key: () {
              final search = ref.read(searchSessionProvider.notifier);
              search.openCategory(entry.value);
            },
          BusyMarkCommandIds.home: () {
            unawaited(ref.read(workspaceNavigationProvider).goHome());
          },
          BusyMarkCommandIds.back: () {
            final router = ref.read(appRouterProvider);
            final uri = router.routeInformationProvider.value.uri;
            if (uri.path == settingsRoutePath &&
                !(rootNavigatorKey.currentState?.canPop() ?? false)) {
              router.go(SettingsReturnTarget.fromSettingsUri(uri).location);
            }
          },
          BusyMarkCommandIds.elementProperties: () => ref
              .read(workspaceControllerProvider.notifier)
              .toggleElementProperties
              ?.call(),
          BusyMarkCommandIds.references: () =>
              ref.read(referencePanelRequestProvider.notifier).request(),
          for (final entry in commandIntents.entries)
            entry.key: () {
              final target = rootNavigatorKey.currentContext;
              if (target != null) {
                Actions.maybeInvoke(target, entry.value);
              }
            },
        },
        enabled: {
          BusyMarkCommandIds.home: () =>
              ref
                  .read(appRouterProvider)
                  .routeInformationProvider
                  .value
                  .uri
                  .path !=
              '/',
          BusyMarkCommandIds.back: () =>
              ref
                  .read(appRouterProvider)
                  .routeInformationProvider
                  .value
                  .uri
                  .path ==
              settingsRoutePath,
          for (final (id, mode) in [
            (BusyMarkCommandIds.viewEditor, DocumentViewModePreference.editor),
            (BusyMarkCommandIds.viewSource, DocumentViewModePreference.source),
            (
              BusyMarkCommandIds.viewReading,
              DocumentViewModePreference.preview,
            ),
            (BusyMarkCommandIds.viewSplit, DocumentViewModePreference.split),
          ])
            id: () {
              final state = ref.read(workspaceControllerProvider);
              return ref
                      .read(searchSessionProvider.notifier)
                      .workspaceVisible &&
                  busyMarkDocumentViewAvailable(
                    state.workspace,
                    state.activeBuffer,
                    mode,
                  );
            },
          for (final id in BusyMarkCommandCatalog.notesWorkspaceCommandIds)
            id: () =>
                ref.read(searchSessionProvider.notifier).workspaceVisible &&
                ref.read(workspaceControllerProvider).workspace?.isRemote ==
                    true,
          BusyMarkCommandIds.sidebarViewSelector: () => switch (ref
              .read(appRouterProvider)
              .routeInformationProvider
              .value
              .uri
              .path) {
            '/' || '/workspace' => true,
            _ => false,
          },
          BusyMarkCommandIds.contentViewSelector: () =>
              ref.read(searchSessionProvider.notifier).workspaceVisible &&
              ref.read(workspaceControllerProvider).activeBuffer != null &&
              ref.read(localHistoryControllerProvider).selectedRevision ==
                  null &&
              ref
                      .read(sharedGitReviewProvider)[ref
                          .read(workspaceControllerProvider)
                          .workspace
                          ?.id]
                      ?.activeId ==
                  null,
          BusyMarkCommandIds.sidebarFiles: () =>
              ref.read(searchSessionProvider.notifier).workspaceVisible &&
              ref.read(workspaceControllerProvider).workspace != null,
          BusyMarkCommandIds.sidebarToc: () =>
              ref.read(searchSessionProvider.notifier).workspaceVisible &&
              ref
                      .read(workspaceControllerProvider)
                      .workspace
                      ?.writersideProject !=
                  null,
          BusyMarkCommandIds.sidebarOutline: () =>
              ref.read(searchSessionProvider.notifier).workspaceVisible &&
              ref.read(workspaceControllerProvider).activeBuffer != null,
          BusyMarkCommandIds.sidebarGit: () =>
              ref.read(searchSessionProvider.notifier).workspaceVisible &&
              ref.read(gitControllerProvider).repositoryInfo != null,
          for (final id in [
            BusyMarkCommandIds.elementProperties,
            BusyMarkCommandIds.references,
            BusyMarkCommandIds.nextTab,
            BusyMarkCommandIds.previousTab,
            BusyMarkCommandIds.closeTab,
            BusyMarkCommandIds.closeAllTabs,
          ])
            id: () =>
                ref.read(searchSessionProvider.notifier).workspaceVisible &&
                ref.read(workspaceControllerProvider).workspace != null,
          for (final entry in searchCommandDestinations.entries)
            entry.key: () => ref
                .read(searchSessionProvider.notifier)
                .categories
                .contains(entry.value),
          BusyMarkCommandIds.save: () => saveCommandAvailable(saveAs: false),
          BusyMarkCommandIds.saveAs: () => saveCommandAvailable(saveAs: true),
          for (final id in [
            BusyMarkCommandIds.insertAudio,
            BusyMarkCommandIds.readAloud,
          ])
            id: () {
              final state = ref.read(workspaceControllerProvider);
              return ref
                      .read(searchSessionProvider.notifier)
                      .workspaceVisible &&
                  ref.read(localHistoryControllerProvider).selectedRevision ==
                      null &&
                  ref
                          .read(sharedGitReviewProvider)[state.workspace?.id]
                          ?.activeId ==
                      null &&
                  busyMarkCanUseDocumentSpeech(
                    state,
                    inserting: id == BusyMarkCommandIds.insertAudio,
                  );
            },
          BusyMarkCommandIds.export: () =>
              ref.read(searchSessionProvider.notifier).workspaceVisible &&
              canExportWorkspace(ref.read(workspaceControllerProvider)),
          BusyMarkCommandIds.clipboardHistory: () =>
              ref.read(searchSessionProvider.notifier).workspaceVisible &&
              ref.read(workspaceControllerProvider).workspace != null,
          BusyMarkCommandIds.localHistory: () =>
              ref.read(searchSessionProvider.notifier).workspaceVisible &&
              ref.read(workspaceControllerProvider).workspace != null,
          BusyMarkCommandIds.findLocalHistory: () =>
              ref.read(searchSessionProvider.notifier).workspaceVisible &&
              ref.read(workspaceControllerProvider).workspace != null,
        },
      );
      return defaults;
    });

final busyMarkCommandRegistryProvider = Provider<BusyMarkCommandRegistry>((
  ref,
) {
  final defaults = ref.watch(_busyMarkDefaultCommandRegistryProvider);
  final overrides = ref.watch(
    appSettingsControllerProvider.select((s) => s.shortcutOverrides),
  );
  final effective = effectiveCommandRegistry(defaults, overrides);
  if (debugBusyMarkLogging) {
    for (final id in [
      BusyMarkCommandIds.sidebarViewSelector,
      BusyMarkCommandIds.contentViewSelector,
    ]) {
      busyMarkViewSelectorTrace('registry', {
        'command': id,
        'default': defaults[id]?.shortcut?.label,
        'overridePresent': overrides.containsKey(id),
        'override': overrides[id]?.label,
        'effective': effective[id]?.shortcut?.label,
      });
    }
  }
  return effective;
});

class BusyMarkApp extends ConsumerWidget {
  const BusyMarkApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final settings = ref.watch(appSettingsControllerProvider);
    final windowControls = ref.watch(windowControlServiceProvider);
    final gtkAnimationsEnabled =
        ref.watch(gtkAnimationsEnabledProvider).asData?.value ??
        ref.watch(initialGtkAnimationsEnabledProvider) ??
        true;
    final fallbackAccent = ref.watch(initialSystemAccentColorProvider);
    final accent = ref
        .watch(systemAccentColorProvider)
        .when(
          data: (color) => color,
          error: (_, _) => fallbackAccent,
          loading: () => fallbackAccent,
        );
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildBusyMarkTheme(
        brightness: Brightness.light,
        accentColor: accent,
      ),
      darkTheme: buildBusyMarkTheme(
        brightness: Brightness.dark,
        accentColor: accent,
      ),
      highContrastTheme: buildBusyMarkTheme(
        brightness: Brightness.light,
        accentColor: accent,
        highContrast: true,
      ),
      highContrastDarkTheme: buildBusyMarkTheme(
        brightness: Brightness.dark,
        accentColor: accent,
        highContrast: true,
      ),
      themeMode: settings.themeMode,
      locale: settings.locale,
      localeListResolutionCallback: resolveBusyMarkLocales,
      localizationsDelegates: busyMarkLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        final commandRegistry = ref.watch(busyMarkCommandRegistryProvider);
        final appContent = _BusyMarkWindowLifecycle(
          child: BusyMarkCommandShortcuts(
            shortcuts: commandRegistry.shortcutIntents(
              excludedIds: searchCommandDestinations.keys.toSet(),
              scopes: const {
                BusyMarkCommandScope.application,
                BusyMarkCommandScope.documentView,
              },
              intentFor: BusyMarkCommandIntent.new,
            ),
            child: Actions(
              actions: {
                _NotesWorkspaceActionIntent:
                    CallbackAction<_NotesWorkspaceActionIntent>(
                      onInvoke: (intent) {
                        final target = rootNavigatorKey.currentContext;
                        final workspace = ref
                            .read(workspaceControllerProvider)
                            .workspace;
                        if (target == null ||
                            !ref
                                .read(searchSessionProvider.notifier)
                                .workspaceVisible ||
                            workspace?.isRemote != true) {
                          return null;
                        }
                        switch (intent.commandId) {
                          case BusyMarkCommandIds.syncNotes:
                            unawaited(
                              ref
                                  .read(workspaceControllerProvider.notifier)
                                  .refreshNextcloudNotes(),
                            );
                          case BusyMarkCommandIds.exportNotes:
                            final repository = ref
                                .read(nextcloudNotesRepositoryProvider)
                                .value;
                            if (repository == null) return null;
                            unawaited(
                              showNotesExport(target, ref, [
                                for (final note in repository.notes)
                                  if (note.accountId ==
                                          workspace!.nextcloudAccountId &&
                                      !isNotesRecovery(note))
                                    note.localId,
                              ]),
                            );
                          case BusyMarkCommandIds.importNotesFolder:
                            unawaited(showNotesImport(target, ref));
                          case BusyMarkCommandIds.importNotesFile:
                            unawaited(
                              showNotesImport(target, ref, folder: false),
                            );
                        }
                        return null;
                      },
                    ),
                BusyMarkCommandIntent: CallbackAction<BusyMarkCommandIntent>(
                  onInvoke: (intent) {
                    if (searchCommandDestinations.containsKey(
                          intent.commandId,
                        ) &&
                        (rootNavigatorKey.currentState?.canPop() ?? false)) {
                      return null;
                    }
                    unawaited(commandRegistry.execute(intent.commandId));
                    return null;
                  },
                ),
                _NotesActionIntent: CallbackAction<_NotesActionIntent>(
                  onInvoke: (intent) {
                    final target = rootNavigatorKey.currentContext;
                    if (target != null) {
                      unawaited(
                        performWorkspaceResourceAction(
                          ref,
                          WorkspaceResourceAction.forNotes(intent.action),
                        ),
                      );
                    }
                    return null;
                  },
                ),
                _ExportIntent: CallbackAction<_ExportIntent>(
                  onInvoke: (intent) {
                    final state = ref.read(workspaceControllerProvider);
                    final navigatorContext = rootNavigatorKey.currentContext;
                    if (navigatorContext != null && canExportWorkspace(state)) {
                      unawaited(exportWorkspace(navigatorContext, ref));
                    }
                    return null;
                  },
                ),
                _ToggleFullScreenIntent:
                    CallbackAction<_ToggleFullScreenIntent>(
                      onInvoke: (intent) {
                        unawaited(windowControls.toggleFullScreen());
                        return null;
                      },
                    ),
                _KeyboardShortcutsIntent:
                    CallbackAction<_KeyboardShortcutsIntent>(
                      onInvoke: (intent) {
                        final navigatorContext =
                            rootNavigatorKey.currentContext;
                        if (navigatorContext != null) {
                          openKeyboardShortcutsSettings(navigatorContext);
                        }
                        return null;
                      },
                    ),
                _SettingsIntent: CallbackAction<_SettingsIntent>(
                  onInvoke: (intent) {
                    final navigatorContext = rootNavigatorKey.currentContext;
                    if (navigatorContext != null) {
                      GoRouter.of(navigatorContext).go(
                        settingsLocationForUri(
                          router.routeInformationProvider.value.uri,
                        ),
                      );
                    }
                    return null;
                  },
                ),
                _SyntaxReferenceIntent: CallbackAction<_SyntaxReferenceIntent>(
                  onInvoke: (intent) {
                    final navigatorContext = rootNavigatorKey.currentContext;
                    if (navigatorContext != null) {
                      showBusyMarkSyntaxReferenceDialog(navigatorContext);
                    }
                    return null;
                  },
                ),
                _OpenClipboardHistoryIntent:
                    CallbackAction<_OpenClipboardHistoryIntent>(
                      onInvoke: (intent) {
                        ref
                            .read(clipboardHistoryOpenRequestProvider.notifier)
                            .request();
                        return null;
                      },
                    ),
                _OpenLocalHistoryIntent:
                    CallbackAction<_OpenLocalHistoryIntent>(
                      onInvoke: (intent) {
                        ref
                            .read(localHistoryOpenRequestProvider.notifier)
                            .request();
                        return null;
                      },
                    ),
                _NextTabIntent: CallbackAction<_NextTabIntent>(
                  onInvoke: (intent) {
                    final navigatorContext = rootNavigatorKey.currentContext;
                    if (navigatorContext != null) {
                      unawaited(
                        _activateOpenFileTab(navigatorContext, ref, next: true),
                      );
                    }
                    return null;
                  },
                ),
                _PreviousTabIntent: CallbackAction<_PreviousTabIntent>(
                  onInvoke: (intent) {
                    final navigatorContext = rootNavigatorKey.currentContext;
                    if (navigatorContext != null) {
                      unawaited(
                        _activateOpenFileTab(
                          navigatorContext,
                          ref,
                          next: false,
                        ),
                      );
                    }
                    return null;
                  },
                ),
                _CloseTabIntent: CallbackAction<_CloseTabIntent>(
                  onInvoke: (intent) {
                    final navigatorContext = rootNavigatorKey.currentContext;
                    if (navigatorContext != null) {
                      unawaited(_closeActiveOpenFileTab(navigatorContext, ref));
                    }
                    return null;
                  },
                ),
                _CloseAllTabsIntent: CallbackAction<_CloseAllTabsIntent>(
                  onInvoke: (intent) {
                    final navigatorContext = rootNavigatorKey.currentContext;
                    if (navigatorContext != null) {
                      unawaited(_closeAllOpenFileTabs(navigatorContext, ref));
                    }
                    return null;
                  },
                ),
                _ToggleSidebarIntent: CallbackAction<_ToggleSidebarIntent>(
                  onInvoke: (intent) {
                    _toggleSidebar(
                      ref,
                      allowWithoutWorkspace:
                          router.routeInformationProvider.value.uri.path == '/',
                    );
                    return null;
                  },
                ),
                _DocumentViewModeIntent:
                    CallbackAction<_DocumentViewModeIntent>(
                      onInvoke: (intent) {
                        ref
                            .read(workspaceControllerProvider.notifier)
                            .updateActiveEditorMode(intent.mode);
                        unawaited(
                          ref
                              .read(appSettingsControllerProvider.notifier)
                              .setDocumentViewMode(intent.mode),
                        );
                        return null;
                      },
                    ),
              },
              child: _BusyMarkSearchShortcutHandler(
                child: ColoredBox(
                  color: BusyMarkSurfaceColors.of(context).window,
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        );
        return BusyMarkCommandRegistryScope(
          registry: commandRegistry,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations:
                  MediaQuery.disableAnimationsOf(context) ||
                  !gtkAnimationsEnabled,
            ),
            child: GtkHeaderIconScope(
              service: ref.watch(gtkHeaderIconServiceProvider),
              child: LinuxWindowHost(
                child: BusyMarkToastOverlay(child: appContent),
              ),
            ),
          ),
        );
      },
      routerConfig: router,
    );
  }

  Future<void> _activateOpenFileTab(
    BuildContext context,
    WidgetRef ref, {
    required bool next,
  }) async {
    final workspaceState = ref.read(workspaceControllerProvider);
    final workspace = workspaceState.workspace;
    if (workspace == null) {
      return;
    }
    final tabs = workspaceTabEntries(
      gitTabs:
          ref.read(sharedGitReviewProvider)[workspace.id] ??
          const SharedGitTabs(),
      documentBuffers: workspaceState.documentBuffers,
      activeBufferId: workspaceState.activeBufferId,
      localHistoryRevisionId: ref
          .read(localHistoryControllerProvider)
          .selectedRevisionId,
      localHistoryDocumentName: ref
          .read(localHistoryControllerProvider)
          .selectedDocument
          ?.displayName,
    );
    if (tabs.length < 2) {
      return;
    }
    final activeIndex = activeWorkspaceTabIndex(tabs);
    final nextIndex = activeIndex < 0
        ? 0
        : (activeIndex + (next ? 1 : -1)) % tabs.length;
    final normalizedIndex = nextIndex < 0 ? nextIndex + tabs.length : nextIndex;
    await _activateWorkspaceTab(ref, tabs[normalizedIndex]);
  }

  Future<void> _closeActiveOpenFileTab(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final workspaceState = ref.read(workspaceControllerProvider);
    final workspace = workspaceState.workspace;
    if (workspace == null) {
      return;
    }
    final tabs = workspaceTabEntries(
      gitTabs:
          ref.read(sharedGitReviewProvider)[workspace.id] ??
          const SharedGitTabs(),
      documentBuffers: workspaceState.documentBuffers,
      activeBufferId: workspaceState.activeBufferId,
      localHistoryRevisionId: ref
          .read(localHistoryControllerProvider)
          .selectedRevisionId,
      localHistoryDocumentName: ref
          .read(localHistoryControllerProvider)
          .selectedDocument
          ?.displayName,
    );
    final activeIndex = activeWorkspaceTabIndex(tabs);
    if (activeIndex < 0) {
      return;
    }
    final activeTab = tabs[activeIndex];
    await closeWorkspaceTab(context, ref, workspace: workspace, tab: activeTab);
  }

  Future<void> _closeAllOpenFileTabs(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final workspace = ref.read(workspaceControllerProvider).workspace;
    if (workspace == null) return;
    await closeAllWorkspaceTabs(context, ref, workspace: workspace);
  }

  Future<void> _activateWorkspaceTab(
    WidgetRef ref,
    WorkspaceTabEntry tab,
  ) async {
    switch (tab.kind) {
      case WorkspaceTabKind.file:
        ref
            .read(sharedGitReviewProvider.notifier)
            .deactivate(ref.read(workspaceControllerProvider).workspace!.id);
        ref.read(localHistoryControllerProvider.notifier).clearComparison();
        await ref
            .read(workspaceControllerProvider.notifier)
            .activateDocumentBuffer(tab.bufferId!);
      case WorkspaceTabKind.gitDiff:
        ref
            .read(sharedGitReviewProvider.notifier)
            .activate(
              ref.read(workspaceControllerProvider).workspace!.id,
              tab.comparisonId!,
            );
      case WorkspaceTabKind.localHistory:
        ref
            .read(sharedGitReviewProvider.notifier)
            .deactivate(ref.read(workspaceControllerProvider).workspace!.id);
    }
  }

  void _toggleSidebar(WidgetRef ref, {required bool allowWithoutWorkspace}) {
    final workspace = ref.read(workspaceControllerProvider).workspace;
    if (workspace == null && !allowWithoutWorkspace) {
      return;
    }
    if (workspace != null && !_hasWorkspaceSidebar(workspace.kind)) {
      return;
    }
    final settings = ref.read(appSettingsControllerProvider);
    final visible = !settings.sidebarVisible;
    unawaited(
      ref
          .read(appSettingsControllerProvider.notifier)
          .setSidebarVisible(visible),
    );
  }

  bool _hasWorkspaceSidebar(WorkspaceKind kind) {
    return switch (kind) {
      WorkspaceKind.untitledMarkdown ||
      WorkspaceKind.singleMarkdown ||
      WorkspaceKind.markdownFolder ||
      WorkspaceKind.nextcloudNotes ||
      WorkspaceKind.writersideModule => true,
    };
  }
}

class _BusyMarkWindowLifecycle extends ConsumerStatefulWidget {
  const _BusyMarkWindowLifecycle({required this.child});

  final Widget child;

  @override
  ConsumerState<_BusyMarkWindowLifecycle> createState() =>
      _BusyMarkWindowLifecycleState();
}

class _BusyMarkWindowLifecycleState
    extends ConsumerState<_BusyMarkWindowLifecycle> {
  late final WindowControlService _windowControlService;
  late final AppLifecycleListener _notesLifecycle;
  late final GoRouter _notesRouter;
  late final VoidCallback _unregisterMessageGuard;
  late final NativeCloseFrameDrain _closeFrameDrain;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _windowControlService = ref.read(windowControlServiceProvider);
    _unregisterMessageGuard = ref
        .read(busyMarkGitDismissalProvider)
        .register(_mayDismissMessageDrafts);
    _notesRouter = ref.read(appRouterProvider);
    _notesRouter.routeInformationProvider.addListener(_notesRouteChanged);
    _closeFrameDrain = NativeCloseFrameDrain(
      source: FlutterNativeCloseFrameSource(),
    )..start();
    _notesLifecycle = AppLifecycleListener(
      onStateChange: (state) {
        final controller = ref.read(workspaceControllerProvider.notifier);
        controller.setNotesApplicationVisible(
          state == AppLifecycleState.resumed ||
              state == AppLifecycleState.inactive,
        );
        if (state == AppLifecycleState.resumed) {
          controller.refreshNotesOnFocus();
        }
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _windowControlService.registerCloseHandler(_handleWindowClose);
      unawaited(_windowControlService.initialize());
    });
  }

  @override
  void dispose() {
    _notesRouter.routeInformationProvider.removeListener(_notesRouteChanged);
    _notesLifecycle.dispose();
    _closeFrameDrain.dispose();
    _windowControlService.unregisterCloseHandler();
    _unregisterMessageGuard();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TickerMode(
      enabled: !_closing,
      child: AbsorbPointer(
        absorbing: _closing,
        child: ExcludeFocus(excluding: _closing, child: widget.child),
      ),
    );
  }

  void _notesRouteChanged() {
    if (!mounted) return;
    ref
        .read(workspaceControllerProvider.notifier)
        .setNotesWorkspaceActive(
          _notesRouter.routeInformationProvider.value.uri.path.startsWith(
            '/workspace',
          ),
        );
  }

  Future<bool> _mayDismissMessageDrafts() async {
    final context = rootNavigatorKey.currentContext ?? this.context;
    if (!mounted || !context.mounted) return false;
    return shared.gitMayDismissMessageDrafts(
      context,
      ref.read(busyMarkGitDraftFlushProvider).liveSessions,
    );
  }

  Future<void> _handleWindowClose() async {
    final context = rootNavigatorKey.currentContext ?? this.context;
    if (!context.mounted || _windowControlService.isClosing) {
      return;
    }
    final drafts = ref.read(busyMarkGitDraftFlushProvider);
    await drafts.flush();
    if (!mounted || !context.mounted) return;
    if (!await ref.read(busyMarkGitDismissalProvider).mayDismiss() ||
        !mounted ||
        !context.mounted) {
      return;
    }
    final reviewedMessages = <(shared.GitDraftStore, String), Map<String, int>>{
      for (final session in drafts.liveSessions())
        (session.host.drafts, session.repository.presentationKey): Map.of(
          session.messageDraftRevisions,
        ),
    };
    final controller = ref.read(workspaceControllerProvider.notifier);
    await controller.waitForWorkspaceOpening();
    if (!mounted || !context.mounted) return;
    final dialogDismissals = <Future<void>>[];
    if (!await confirmNotesSettingsDeparture(
          context,
          captureDismissal: dialogDismissals.add,
        ) ||
        !mounted ||
        !context.mounted) {
      return;
    }
    // The focused property often has not submitted on a native close event.
    if (!controller.propertyEdits.flush()) return;
    final settings = ref.read(appSettingsControllerProvider);
    var workspace = ref.read(workspaceControllerProvider);
    if (settings.autoSave && workspace.hasUnsavedChanges) {
      await ref.read(workspaceControllerProvider.notifier).saveAll();
      if (!mounted || !context.mounted || !controller.propertyEdits.flush()) {
        return;
      }
      workspace = ref.read(workspaceControllerProvider);
    }
    var reviewedDocuments = controller.captureWindowCloseAuthorization();
    var settling = false;
    var workspaceFrozen = false;

    bool messagesAreCurrent() {
      for (final session in drafts.liveSessions()) {
        if (!session.hasUnpersistedMessageDrafts) continue;
        final reviewed =
            reviewedMessages[(
              session.host.drafts,
              session.repository.presentationKey,
            )];
        if (reviewed == null ||
            !mapEquals(reviewed, session.messageDraftRevisions)) {
          return false;
        }
      }
      return true;
    }

    Future<bool> beginClose() async {
      // Navigator.pop delivers consent before the route's exit animation.
      // Wait for the close dialogs to leave before muting their tickers.
      await Future.wait(dialogDismissals);
      // Metadata can await I/O after consent. Veto newly unsaved message
      // revisions as well as changes to the reviewed document openings.
      await drafts.flush();
      if (!mounted ||
          !context.mounted ||
          !messagesAreCurrent() ||
          !controller.isWindowCloseAuthorizationCurrent(reviewedDocuments)) {
        return false;
      }
      // The pinned Linux engine can race process teardown with an Impeller
      // raster task. Only mute when tickers actually have work pending: a
      // rebuild of an already quiet tree would manufacture the very raster
      // task that the close needs to avoid. The bounded drain then confirms
      // every produced frame before native teardown. A timeout can never turn
      // a native close request into an unclosable window.
      final mutedTickers = _closeFrameDrain.shouldMuteTickers;
      if (mutedTickers) setState(() => _closing = true);
      await _closeFrameDrain.drainAfterMuting(tickersWereMuted: mutedTickers);
      workspaceFrozen =
          mounted &&
          context.mounted &&
          messagesAreCurrent() &&
          controller.freezeWindowClose(reviewedDocuments);
      return workspaceFrozen;
    }

    try {
      await _windowControlService.handleCloseRequest(
        hasUnsavedChanges: workspace.hasUnsavedChanges,
        confirmCloseWithUnsavedChanges: settings.confirmCloseWithUnsavedChanges,
        showCloseDialog: () =>
            _showWindowCloseDialog(context, dialogDismissals.add),
        saveChanges: () async {
          if (!mounted ||
              !controller.isWindowCloseAuthorizationCurrent(
                reviewedDocuments,
              )) {
            return false;
          }
          final saved = await _saveAllDirtyDocuments(
            context,
            reviewedDocuments,
          );
          if (saved == null) return false;
          reviewedDocuments = saved;
          return true;
        },
        beforeClose: () async {
          settling = true;
          await controller.markCleanShutdown(beginClose: beginClose);
        },
        discardChanges: () {
          settling = true;
          return controller.discardRecoveryForShutdown(
            reviewedDocuments,
            beginClose: beginClose,
          );
        },
        finalCloseGuard: () async {
          if (!workspaceFrozen) return false;
          await Future.wait([
            settleDocumentAudioForWindowClose(),
            settleSpeechDialogsForWindowClose(),
          ]);
          return mounted &&
              context.mounted &&
              messagesAreCurrent() &&
              controller.isWindowCloseAuthorizationCurrent(reviewedDocuments);
        },
      );
    } finally {
      if (mounted && !_windowControlService.isClosing && settling) {
        if (_closing) setState(() => _closing = false);
        controller.resumeAfterCancelledWindowClose();
        await controller.flushPersistence();
      }
    }
  }

  Future<WindowCloseAuthorization?> _saveAllDirtyDocuments(
    BuildContext context,
    WindowCloseAuthorization reviewed,
  ) async {
    final controller = ref.read(workspaceControllerProvider.notifier);
    final dirtyIds = [
      for (final buffer
          in ref.read(workspaceControllerProvider).documentBuffers)
        if (buffer.isDirty) buffer.id,
    ];
    var authorization = reviewed;
    for (final bufferId in dirtyIds) {
      if (!controller.isWindowCloseDocumentCurrent(authorization, bufferId) ||
          !await controller.activateDocumentBuffer(bufferId) ||
          !context.mounted ||
          !controller.isWindowCloseDocumentCurrent(authorization, bufferId)) {
        return null;
      }
      if (!ref.read(workspaceControllerProvider).isDirty) continue;
      final target = controller.captureActiveDocumentSaveTarget();
      if (target == null ||
          target.bufferId != bufferId ||
          !await saveActiveWithOverwriteConfirmation(
            context,
            ref,
            target: target,
          )) {
        return null;
      }
      final continued = controller.windowCloseAuthorizationAfterSave(
        authorization,
        target,
      );
      if (continued == null || !context.mounted) return null;
      authorization = continued;
    }
    return !ref.read(workspaceControllerProvider).hasUnsavedChanges &&
            controller.isWindowCloseAuthorizationCurrent(authorization)
        ? authorization
        : null;
  }

  Future<WindowCloseAction?> _showWindowCloseDialog(
    BuildContext context,
    ValueChanged<Future<void>> captureDismissal,
  ) {
    final l10n = AppLocalizations.of(context);
    final dirtyBuffers = ref.read(workspaceControllerProvider).dirtyBuffers;
    return showBusyMarkModalDialog<WindowCloseAction>(
      context,
      captureDismissal: captureDismissal,
      builder: (context) => BusyMarkDialogShell(
        title: l10n.closeUnsavedChangesTitle,
        maxWidth: BusyMarkSizes.dialog,
        actions: [
          BusyMarkDialogButton(
            label: l10n.closeUnsavedChangesCancel,
            icon: BusyMarkGlyphs.clear,
            onPressed: () => Navigator.pop(context, WindowCloseAction.cancel),
          ),
          BusyMarkDialogButton(
            label: l10n.closeUnsavedChangesDiscard,
            icon: BusyMarkGlyphs.delete,
            destructive: true,
            onPressed: () => Navigator.pop(context, WindowCloseAction.discard),
          ),
          BusyMarkDialogButton(
            label: l10n.closeUnsavedChangesSave,
            icon: BusyMarkGlyphs.save,
            suggested: true,
            onPressed: () => Navigator.pop(context, WindowCloseAction.save),
          ),
        ],
        children: [
          Text(_closeUnsavedChangesMessage(context)),
          const SizedBox(height: BusyMarkSpacing.md),
          BusyMarkGroupedList(
            filled: true,
            children: [
              for (final buffer in dirtyBuffers)
                BusyMarkActionRow(
                  title: buffer.displayName,
                  subtitle: buffer.filePath,
                  leading: const Icon(BusyMarkGlyphs.document),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _closeUnsavedChangesMessage(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.read(workspaceControllerProvider);
    final count = state.dirtyBuffers.length;
    if (count != 1) {
      return l10n.closeUnsavedChangesMultipleMessage(count);
    }
    return l10n.closeUnsavedChangesSingleMessage;
  }
}

class _BusyMarkSearchShortcutHandler extends ConsumerStatefulWidget {
  const _BusyMarkSearchShortcutHandler({required this.child});

  final Widget child;

  @override
  ConsumerState<_BusyMarkSearchShortcutHandler> createState() =>
      _BusyMarkSearchShortcutHandlerState();
}

class _BusyMarkSearchShortcutHandlerState
    extends ConsumerState<_BusyMarkSearchShortcutHandler> {
  BusyMarkMenuSession? _editorContextMenuSession;
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
  }

  @override
  void dispose() {
    unawaited(_editorContextMenuSession?.dismiss());
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    super.dispose();
  }

  KeyEventResult _handleEditorContextMenu(FocusNode node, KeyEvent event) {
    final editable = FocusManager.instance.primaryFocus?.context
        ?.findAncestorStateOfType<EditableTextState>();
    if (BusyMarkShortcutCapture.suppressing ||
        editable?.textEditingValue.composing.isValid == true) {
      return KeyEventResult.ignored;
    }
    return handleBusyMarkContextMenuKey(
          event,
          editable == null
              ? null
              : () {
                  if (editable.mounted && editable.widget.focusNode.hasFocus) {
                    busyMarkViewSelectorTrace('editable-context-menu', {});
                    unawaited(_editorContextMenuSession?.dismiss());
                    final session = BusyMarkMenuSession();
                    _editorContextMenuSession = session;
                    unawaited(
                      showBusyMarkEditableContextMenu(
                        editable,
                        session: session,
                      ).whenComplete(() {
                        if (identical(_editorContextMenuSession, session)) {
                          _editorContextMenuSession = null;
                        }
                      }),
                    );
                  }
                },
        )
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (debugBusyMarkLogging &&
        (event.logicalKey == LogicalKeyboardKey.f9 ||
            event.logicalKey == LogicalKeyboardKey.f10)) {
      final keyboard = HardwareKeyboard.instance;
      busyMarkViewSelectorTrace('key-received', {
        'key': event.logicalKey.keyLabel,
        'type': event.runtimeType.toString(),
        'control': keyboard.isControlPressed,
        'shift': keyboard.isShiftPressed,
        'captured': BusyMarkShortcutCapture.suppressing,
      });
    }
    // Capture owns the event in FocusManager's early handler, including the
    // release that ends suppression. Yield here so native key delivery can
    // reach that handler instead of treating it as an application command.
    if (BusyMarkShortcutCapture.suppressing) return false;
    if (event is! KeyDownEvent) {
      return false;
    }
    if (rootNavigatorKey.currentState?.canPop() ?? false) return false;
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused != null) {
      final editable = focused.findAncestorStateOfType<EditableTextState>();
      if (editable?.widget.controller.value.composing.isValid == true) {
        return false;
      }
    }
    if (event.logicalKey == LogicalKeyboardKey.escape &&
        ref.read(searchSessionProvider).active) {
      ref.read(searchSessionProvider.notifier).close();
      return true;
    }
    final keyboard = HardwareKeyboard.instance;
    // Search delivery precedes Flutter's focus hierarchy. Let the query's
    // DefaultTextEditingShortcuts consume local editing before any reassigned
    // application search command, just as it does for other application actions.
    if (FocusManager.instance.primaryFocus is BusyMarkSearchFocusNode &&
        BusyMarkLocalTextEditingShortcuts.bindings.keys.any(
          (a) => a.accepts(event, keyboard),
        )) {
      return false;
    }
    if (ref.read(searchSessionProvider.notifier).categories.isEmpty) {
      return false;
    }
    final commands = ref.read(busyMarkCommandRegistryProvider);
    if (commands.shortcutAccepts(
      BusyMarkCommandIds.sidebarOutline,
      event,
      keyboard,
    )) {
      unawaited(commands.execute(BusyMarkCommandIds.sidebarOutline));
      return true;
    }
    for (final entry in searchCommandDestinations.entries) {
      if (commands.shortcutAccepts(entry.key, event, keyboard)) {
        unawaited(commands.execute(entry.key));
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _handleEditorContextMenu,
      child: widget.child,
    );
  }
}

class _ExportIntent extends Intent {
  const _ExportIntent();
}

class _ToggleFullScreenIntent extends Intent {
  const _ToggleFullScreenIntent();
}

class _KeyboardShortcutsIntent extends Intent {
  const _KeyboardShortcutsIntent();
}

class _SettingsIntent extends Intent {
  const _SettingsIntent();
}

class _SyntaxReferenceIntent extends Intent {
  const _SyntaxReferenceIntent();
}

class _NextTabIntent extends Intent {
  const _NextTabIntent();
}

class _PreviousTabIntent extends Intent {
  const _PreviousTabIntent();
}

class _CloseTabIntent extends Intent {
  const _CloseTabIntent();
}

class _CloseAllTabsIntent extends Intent {
  const _CloseAllTabsIntent();
}

class _OpenClipboardHistoryIntent extends Intent {
  const _OpenClipboardHistoryIntent();
}

class _OpenLocalHistoryIntent extends Intent {
  const _OpenLocalHistoryIntent();
}

class _ToggleSidebarIntent extends Intent {
  const _ToggleSidebarIntent();
}

class _DocumentViewModeIntent extends Intent {
  const _DocumentViewModeIntent(this.mode);

  final DocumentViewModePreference mode;
}

class _NotesActionIntent extends Intent {
  const _NotesActionIntent(this.action);
  final WelcomeNotesAction action;
}

class _NotesWorkspaceActionIntent extends Intent {
  const _NotesWorkspaceActionIntent(this.commandId);
  final String commandId;
}
