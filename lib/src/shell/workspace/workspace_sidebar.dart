import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_settings.dart';
import '../../app/busymark_design.dart';
import '../../app/busymark_glyphs.dart';
import '../../app/command_registry.dart';
import '../../app/localization.dart';
import '../../core/debug_log.dart';
import '../../clipboard/clipboard_history_controller.dart';
import '../../search/search_session.dart';
import '../search/search_sidebar.dart';
import '../recent_navigation.dart';
import '../../workspace/workspace_controller.dart';
import '../../document/workspace_model.dart';

extension WorkspaceSidebarContext on WorkspaceKind {
  SidebarContext get sidebarContext => switch (this) {
    WorkspaceKind.singleMarkdown ||
    WorkspaceKind.untitledMarkdown => SidebarContext.standalone,
    WorkspaceKind.markdownFolder => SidebarContext.markdownFolder,
    WorkspaceKind.writersideModule => SidebarContext.writerside,
    WorkspaceKind.nextcloudNotes => SidebarContext.nextcloudNotes,
  };
}

const sidebarCommands = {
  BusyMarkCommandIds.sidebarFiles: SidebarView.files,
  BusyMarkCommandIds.sidebarToc: SidebarView.toc,
  BusyMarkCommandIds.sidebarOutline: SidebarView.outline,
  BusyMarkCommandIds.sidebarGit: SidebarView.git,
  BusyMarkCommandIds.references: SidebarView.references,
};

SidebarView sidebarCommandView(SidebarContext scope, SidebarView view) =>
    scope == SidebarContext.nextcloudNotes && view == SidebarView.files
    ? SidebarView.notes
    : view;

/// Only operational reveals live on the page. The saved choice drives both
/// the panel and its allocation, including while settings are loading.
mixin SidebarSelection<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  SidebarView? _temporarySidebarView;
  bool _sidebarRevealed = false;
  bool get sidebarRevealed => _sidebarRevealed || _temporarySidebarView != null;

  bool sidebarExpanded(AppSettings settings) =>
      settings.sidebarVisible || _temporarySidebarView != null;

  void toggleSidebar() {
    final settings = ref.read(appSettingsControllerProvider);
    if (_temporarySidebarView != null) {
      setState(() => _temporarySidebarView = null);
      // Dismissing a temporary reveal already restores the hidden sidebar.
      if (!settings.sidebarVisible) return;
    }
    unawaited(
      ref
          .read(appSettingsControllerProvider.notifier)
          .setSidebarVisible(!settings.sidebarVisible),
    );
  }

  void resetSidebar() {
    _temporarySidebarView = null;
    _sidebarRevealed = false;
  }

  void _revealSidebar({bool animate = true}) {
    if (!_sidebarRevealed) setState(() => _sidebarRevealed = true);
    if (!ref.read(appSettingsControllerProvider).sidebarVisible) {
      unawaited(
        ref
            .read(appSettingsControllerProvider.notifier)
            .setSidebarVisible(true, animate: animate),
      );
    }
  }

  SidebarView selectedSidebarView(
    SidebarContext scope,
    AppSettings settings, {
    required bool hasDocument,
  }) => scope.resolve(
    _temporarySidebarView ?? settings.sidebarViews[scope],
    hasDocument: hasDocument,
  );

  bool selectSidebarView(
    SidebarContext scope,
    SidebarView view, {
    bool temporary = false,
    bool reveal = false,
  }) {
    if (!scope.available(
      view,
      hasDocument: ref.read(workspaceControllerProvider).activeBuffer != null,
    )) {
      return false;
    }
    ref.read(searchSessionProvider.notifier).close(restoreFocus: false);
    if (!temporary && (reveal || _temporarySidebarView != null)) {
      _revealSidebar();
    }
    if (temporary || _temporarySidebarView != null) {
      setState(() => _temporarySidebarView = temporary ? view : null);
    }
    if (!temporary) {
      unawaited(
        ref
            .read(appSettingsControllerProvider.notifier)
            .setSidebarView(scope, view),
      );
    }
    return true;
  }

  void listenForSidebarCommands(SidebarContext scope) {
    ref.listen(workspaceNavigationCommandProvider, (_, request) {
      if (request?.$1 == BusyMarkCommandIds.toggleSidebar) {
        toggleSidebar();
        return;
      }
      if (request?.$1 != BusyMarkCommandIds.sidebarViewSelector) return;
      busyMarkViewSelectorTrace('workspace-received', {'command': request!.$1});
      final menu = ref.read(_sidebarViewMenuControllerProvider);
      ref.read(searchSessionProvider.notifier).close(restoreFocus: false);
      if (_temporarySidebarView == null) _revealSidebar(animate: false);
      // Lay out the expanded sidebar before reading the menu anchor.
      unawaited(() async {
        await WidgetsBinding.instance.endOfFrame;
        if (mounted) menu.open();
      }());
    });
    ref.listen(clipboardHistoryOpenRequestProvider, (_, _) {
      selectSidebarView(
        scope,
        SidebarView.clipboard,
        reveal: true,
        temporary: ref
            .read(clipboardHistoryOpenRequestProvider.notifier)
            .revealingItem,
      );
      if (scope != SidebarContext.home) {
        unawaited(
          ref
              .read(clipboardHistoryControllerProvider.notifier)
              .refreshCurrentClipboard(),
        );
      }
    });
  }
}

final _sidebarViewMenuControllerProvider =
    Provider<BusyMarkHeaderMenuController>((ref) {
      final controller = BusyMarkHeaderMenuController(
        debugLabel: BusyMarkCommandIds.sidebarViewSelector,
      );
      ref.onDispose(controller.dispose);
      return controller;
    });

class WorkspaceSidebar<T> extends ConsumerWidget {
  const WorkspaceSidebar({
    super.key,
    required this.contextLabel,
    required this.items,
    required this.onSelected,
    required this.content,
    this.viewHeader,
    this.onReviewReplacement,
  });

  final Widget contextLabel;
  final List<PopupMenuEntry<T>> items;
  final ValueChanged<T> onSelected;
  final Widget? viewHeader;
  final Widget content;
  final Future<void> Function()? onReviewReplacement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searching = ref.watch(searchSessionProvider.select((s) => s.active));
    final commands =
        BusyMarkCommandRegistryScope.maybeOf(context) ??
        BusyMarkCommandCatalog.metadata;
    return BusyMarkSidebarSurface(
      showEndBorder: false,
      child: IndexedStack(
        index: searching ? 1 : 0,
        children: [
          ExcludeFocus(
            excluding: searching,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: BusyMarkInsets.sidebarHeader,
                  child: WorkspaceSidebarHeaderRow(
                    key: const ValueKey('workspace-sidebar-primary-row'),
                    child: Row(
                      children: [
                        Expanded(child: contextLabel),
                        const SizedBox(width: BusyMarkSpacing.sm),
                        BusyMarkHeaderPopupMenuButton<T>.native(
                          key: const ValueKey('workspace-sidebar-view-menu'),
                          controller: ref.watch(
                            _sidebarViewMenuControllerProvider,
                          ),
                          tooltip: context.l10n.sidebarViewMenu,
                          shortcut:
                              commands[BusyMarkCommandIds.sidebarViewSelector]
                                  ?.shortcut
                                  ?.label,
                          icon: BusyMarkGlyphs.sidebarViews,
                          transparent: true,
                          borderRadius: BusyMarkRadius.nativeHeaderButton,
                          highlightWhenOpen: false,
                          itemBuilder: (_) => items,
                          onSelected: onSelected,
                        ),
                      ],
                    ),
                  ),
                ),
                if (viewHeader != null) viewHeader!,
                Expanded(child: content),
              ],
            ),
          ),
          ExcludeFocus(
            excluding: !searching,
            child: SearchSidebar(onReviewReplacement: onReviewReplacement),
          ),
        ],
      ),
    );
  }
}

class WorkspaceSidebarHeaderRow extends StatelessWidget {
  const WorkspaceSidebarHeaderRow({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: BusyMarkSizes.iconButton),
    child: child,
  );
}

class RecentSidebarPanel extends ConsumerWidget {
  const RecentSidebarPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(
      appSettingsControllerProvider.select(
        (settings) => settings.recentWorkspaces,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BusyMarkSidebarHeader(
          key: const ValueKey('workspace-sidebar-first-content'),
          title: context.l10n.recent,
          leading: const Icon(BusyMarkGlyphs.history),
        ),
        Expanded(
          child: SearchResultList(
            recordDensity: BusyMarkRecordDensity.comfortable,
            recordRole: BusyMarkListRole.navigation,
            results: [
              for (final resource in recent) RecentSearchResult(resource),
            ],
            onActivate: (result) => openRecentResource(
              ref,
              (result as RecentSearchResult).resource,
            ),
          ),
        ),
      ],
    );
  }
}

class WorkspaceSidebarEmptyState extends StatelessWidget {
  const WorkspaceSidebarEmptyState({
    super.key,
    required this.icon,
    required this.title,
  });

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = BusyMarkSurfaceColors.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(BusyMarkSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: colors.mutedForeground),
            const SizedBox(height: BusyMarkSpacing.sm),
            Text(title, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
