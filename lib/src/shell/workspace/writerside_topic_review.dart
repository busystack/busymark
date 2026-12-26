import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../app/busymark_design.dart';
import '../../app/busymark_dialogs.dart';
import '../../app/busymark_glyphs.dart';
import '../../app/localization.dart';
import '../../comparison/source_comparison.dart';
import '../../writerside/writerside_topic_file_editor.dart';
import '../../writerside/writerside_topic_removal_service.dart';
import '../history/local_history_comparison_view.dart';
import 'workspace_sidebar.dart';

class TopicRemovalDecision {
  const TopicRemovalDecision._({
    required this.reviewUsages,
    required this.updateUsagesAutomatically,
    required this.redirectTarget,
    required this.homePageReplacement,
  });

  const TopicRemovalDecision.review({
    required bool updateUsagesAutomatically,
    required WritersideTopicRedirectTarget? redirectTarget,
    WritersideHomePageReplacement? homePageReplacement,
  }) : this._(
         reviewUsages: true,
         updateUsagesAutomatically: updateUsagesAutomatically,
         redirectTarget: redirectTarget,
         homePageReplacement: homePageReplacement,
       );

  const TopicRemovalDecision.apply({
    required bool updateUsagesAutomatically,
    required WritersideTopicRedirectTarget? redirectTarget,
    WritersideHomePageReplacement? homePageReplacement,
  }) : this._(
         reviewUsages: false,
         updateUsagesAutomatically: updateUsagesAutomatically,
         redirectTarget: redirectTarget,
         homePageReplacement: homePageReplacement,
       );

  final bool reviewUsages;
  final bool updateUsagesAutomatically;
  final WritersideTopicRedirectTarget? redirectTarget;
  final WritersideHomePageReplacement? homePageReplacement;
}

class WritersideTopicRemovalDialog extends StatefulWidget {
  const WritersideTopicRemovalDialog({
    super.key,
    required this.analysis,
    required this.initialUpdateUsagesAutomatically,
    required this.initialRedirectTarget,
    required this.initialHomePageReplacement,
  });

  final WritersideTopicRemovalAnalysis analysis;
  final bool initialUpdateUsagesAutomatically;
  final WritersideTopicRedirectTarget? initialRedirectTarget;
  final WritersideHomePageReplacement? initialHomePageReplacement;

  @override
  State<WritersideTopicRemovalDialog> createState() =>
      _WritersideTopicRemovalDialogState();
}

class _WritersideTopicRemovalDialogState
    extends State<WritersideTopicRemovalDialog> {
  late bool _updateUsagesAutomatically;
  WritersideTopicRedirectTarget? _redirectTarget;
  WritersideHomePageReplacement? _homePageReplacement;

  WritersideTopicRemovalAnalysis get _analysis => widget.analysis;

  bool get _canApply {
    final blocking = _analysis.unresolvedBlockingUsages(_homePageReplacement);
    return blocking.isEmpty ||
        (_updateUsagesAutomatically &&
            blocking.every((usage) => usage.canUpdateAutomatically));
  }

  @override
  void initState() {
    super.initState();
    _updateUsagesAutomatically =
        widget.initialUpdateUsagesAutomatically &&
        _analysis.canUpdateOtherUsagesAutomatically;
    _redirectTarget = widget.initialRedirectTarget;
    _homePageReplacement = widget.initialHomePageReplacement;
  }

  @override
  Widget build(BuildContext context) {
    final removeFromInstance =
        _analysis.mode == WritersideTopicRemovalMode.removeFromInstance;
    final relevantUsages = _analysis.relevantUsages;
    final title = removeFromInstance
        ? context.l10n.removeTocElement
        : context.l10n.delete;
    final topicLabel = _analysis.topicTitle?.trim().isNotEmpty == true
        ? _analysis.topicTitle!.trim()
        : _analysis.topicFileName;
    return BusyMarkDialogShell(
      title: title,
      maxWidth: BusyMarkSizes.dialogWide,
      actions: [
        BusyMarkDialogButton(
          label: context.l10n.cancel,
          onPressed: () => Navigator.pop(context),
        ),
        if (relevantUsages.isNotEmpty)
          BusyMarkDialogButton(
            label: context.l10n.reviewUsages,
            icon: BusyMarkGlyphs.search,
            onPressed: () => Navigator.pop(
              context,
              TopicRemovalDecision.review(
                updateUsagesAutomatically: _updateUsagesAutomatically,
                redirectTarget: _redirectTarget,
                homePageReplacement: _homePageReplacement,
              ),
            ),
          ),
        BusyMarkDialogButton(
          label: removeFromInstance
              ? context.l10n.removeAction
              : context.l10n.tocOk,
          icon: removeFromInstance
              ? BusyMarkGlyphs.outdentFor(Directionality.of(context))
              : BusyMarkGlyphs.delete,
          destructive: true,
          onPressed: _canApply
              ? () => Navigator.pop(
                  context,
                  TopicRemovalDecision.apply(
                    updateUsagesAutomatically: _updateUsagesAutomatically,
                    redirectTarget: _redirectTarget,
                    homePageReplacement: _homePageReplacement,
                  ),
                )
              : null,
        ),
      ],
      children: [
        Text(
          removeFromInstance
              ? context.l10n.topicRemovalSummary(topicLabel)
              : context.l10n.safeDeleteTopicSummary(topicLabel),
        ),
        if (_analysis.childCount > 0) ...[
          const SizedBox(height: BusyMarkSpacing.md),
          BusyMarkStatusBox(
            message: context.l10n.childTopicsPromoted(_analysis.childCount),
            kind: BusyMarkStatusKind.warning,
          ),
        ],
        if (_analysis.isStartPage) ...[
          const SizedBox(height: BusyMarkSpacing.md),
          BusyMarkStatusBox(
            message: removeFromInstance
                ? context.l10n.topicIsHomePageRemovalWarning
                : context.l10n.topicIsStartPageRemovalWarning,
            kind: BusyMarkStatusKind.warning,
          ),
        ],
        if (_analysis.requiresHomePageReplacement) ...[
          const SizedBox(height: BusyMarkSpacing.md),
          if (_analysis.homePageReplacements.isEmpty)
            BusyMarkStatusBox(
              message: context.l10n.noHomePageReplacement,
              kind: BusyMarkStatusKind.warning,
            )
          else
            Row(
              children: [
                Text(context.l10n.newHomePage),
                const SizedBox(width: BusyMarkSpacing.sm),
                Expanded(
                  child: BusyMarkPopupSelector<WritersideHomePageReplacement>(
                    value: _homePageReplacement,
                    label:
                        _homePageReplacement?.label ??
                        context.l10n.chooseHomePage,
                    tooltip: context.l10n.newHomePage,
                    options: [
                      for (final candidate in _analysis.homePageReplacements)
                        BusyMarkPopupSelectorOption(
                          value: candidate,
                          label: candidate.label,
                        ),
                    ],
                    onSelected: (value) =>
                        setState(() => _homePageReplacement = value),
                  ),
                ),
              ],
            ),
        ],
        if (removeFromInstance)
          Row(
            children: [
              BusyMarkCheckbox(
                value: _redirectTarget != null,
                onChanged: _analysis.redirectTargets.isEmpty
                    ? null
                    : (value) => setState(
                        () => _redirectTarget = value == true
                            ? _analysis.redirectTargets.first
                            : null,
                      ),
              ),
              Text(context.l10n.setRedirectTo),
              const SizedBox(width: BusyMarkSpacing.sm),
              Expanded(
                child: BusyMarkPopupSelector<WritersideTopicRedirectTarget>(
                  value: _redirectTarget,
                  label: _redirectTarget?.label ?? context.l10n.redirectTarget,
                  tooltip: context.l10n.redirectTarget,
                  options: [
                    for (final target in _analysis.redirectTargets)
                      BusyMarkPopupSelectorOption(
                        value: target,
                        label: target.label,
                      ),
                  ],
                  onSelected: (value) =>
                      setState(() => _redirectTarget = value),
                ),
              ),
            ],
          ),
        if (!removeFromInstance)
          BusyMarkActionRow(
            title: context.l10n.tocSafeDelete,
            enabled: false,
            leading: const BusyMarkCheckbox(value: true, onChanged: null),
          ),
        Row(
          children: [
            BusyMarkCheckbox(
              value: _updateUsagesAutomatically,
              onChanged: _analysis.canUpdateOtherUsagesAutomatically
                  ? (value) => setState(
                      () => _updateUsagesAutomatically = value ?? false,
                    )
                  : null,
            ),
            Flexible(child: Text(context.l10n.updateUsagesAutomatically)),
            const SizedBox(width: BusyMarkSpacing.md),
            Flexible(
              child: Text(
                context.l10n.topicUsagesCount(relevantUsages.length),
                style: TextStyle(
                  color: BusyMarkSurfaceColors.of(context).mutedForeground,
                ),
              ),
            ),
          ],
        ),
        if (!_canApply) ...[
          const SizedBox(height: BusyMarkSpacing.md),
          BusyMarkStatusBox(
            message: context.l10n.remainingUsagesBlockRemoval,
            kind: BusyMarkStatusKind.warning,
          ),
        ],
      ],
    );
  }
}

class WritersideTopicUsagesSidebar extends StatelessWidget {
  const WritersideTopicUsagesSidebar({
    super.key,
    required this.analysis,
    required this.onBack,
    required this.onOpenUsage,
    required this.onDoRefactor,
  });

  final WritersideTopicRemovalAnalysis analysis;
  final VoidCallback onBack;
  final Future<void> Function(WritersideTopicUsage usage) onOpenUsage;
  final VoidCallback onDoRefactor;

  @override
  Widget build(BuildContext context) {
    final colors = BusyMarkSurfaceColors.of(context);
    final groups = <WritersideTopicUsageKind, List<WritersideTopicUsage>>{
      for (final kind in WritersideTopicUsageKind.values)
        kind: [
          for (final usage in analysis.usages)
            if (usage.kind == kind) usage,
        ],
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.sidebar,
            border: Border(bottom: BorderSide(color: colors.subtleBorder)),
          ),
          child: SizedBox(
            height: BusyMarkSizes.paneHeaderHeight,
            child: Row(
              children: [
                const SizedBox(width: BusyMarkSpacing.xs),
                BusyMarkHeaderIconButton(
                  tooltip: context.l10n.back,
                  icon: BusyMarkGlyphs.backFor(Directionality.of(context)),
                  transparent: true,
                  onPressed: onBack,
                ),
                const SizedBox(width: BusyMarkSpacing.xs),
                Icon(
                  BusyMarkGlyphs.search,
                  size: BusyMarkSizes.iconSm,
                  color: colors.mutedForeground,
                ),
                const SizedBox(width: BusyMarkSpacing.sm),
                Expanded(
                  child: Text(
                    context.l10n.tocFindUsages,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: BusyMarkSpacing.sm),
              ],
            ),
          ),
        ),
        Expanded(
          child: analysis.usages.isEmpty
              ? WorkspaceSidebarEmptyState(
                  icon: BusyMarkGlyphs.check,
                  title: context.l10n.noUsagesFound,
                )
              : ListView(
                  padding: BusyMarkInsets.sidebarList,
                  children: [
                    for (final kind in WritersideTopicUsageKind.values)
                      if (groups[kind]!.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            BusyMarkSpacing.sm,
                            BusyMarkSpacing.sm,
                            BusyMarkSpacing.sm,
                            BusyMarkSpacing.xxs,
                          ),
                          child: Text(
                            '${_writersideTopicUsageKindLabel(context, kind)} '
                            '(${groups[kind]!.length})',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: colors.mutedForeground,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0,
                                ),
                          ),
                        ),
                        for (final usage in groups[kind]!) ...[
                          BusyMarkSidebarRecordRow(
                            compact: true,
                            title: usage.reference,
                            subtitle:
                                '${busyMarkLtrIsolateFor(context, '${p.relative(usage.filePath, from: analysis.projectRoot)}:${usage.line}:${usage.column}')}'
                                '${usage.relevant ? '' : ' · ${context.l10n.outsideSelectedInstance}'}',
                            icon: _writersideTopicUsageKindIcon(kind),
                            onTap: () => unawaited(onOpenUsage(usage)),
                            trailing: Icon(
                              BusyMarkGlyphs.forwardFor(
                                Directionality.of(context),
                              ),
                              size: BusyMarkSizes.iconSm,
                              color: colors.mutedForeground,
                            ),
                          ),
                          Divider(
                            height: BusyMarkStroke.hairline,
                            color: colors.subtleBorder,
                          ),
                        ],
                      ],
                  ],
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(BusyMarkSpacing.sm),
          child: BusyMarkPushButton.standardIcon(
            onPressed: onDoRefactor,
            icon: const Icon(BusyMarkGlyphs.edit),
            label: Text(context.l10n.doRefactor),
          ),
        ),
      ],
    );
  }
}

class WritersideTopicRenameSidebar extends StatefulWidget {
  const WritersideTopicRenameSidebar({
    super.key,
    required this.plan,
    required this.onBack,
    required this.onDoRefactor,
  });

  final WritersideTopicRenamePlan plan;
  final VoidCallback onBack;
  final VoidCallback onDoRefactor;

  @override
  State<WritersideTopicRenameSidebar> createState() =>
      _WritersideTopicRenameSidebarState();
}

class _WritersideTopicRenameSidebarState
    extends State<WritersideTopicRenameSidebar> {
  var _selected = 0;

  late var _files = _affectedFiles();
  SourceComparison? _comparison;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _comparison = null;
  }

  List<({String path, String before, String after})> _affectedFiles() => [
    (
      path: widget.plan.newTopicPath,
      before: widget.plan.originalTargetSource,
      after: widget.plan.resultingTargetSource,
    ),
    for (final change in widget.plan.changedFiles)
      (
        path: change.path,
        before: change.originalSource,
        after: change.resultingSource,
      ),
  ];

  @override
  void didUpdateWidget(covariant WritersideTopicRenameSidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.plan, widget.plan)) {
      _files = _affectedFiles();
      _selected = 0;
      _comparison = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = BusyMarkSurfaceColors.of(context);
    final files = _files;
    final selected = files[_selected.clamp(0, files.length - 1)];
    final comparison = _comparison ??= compareSource(
      SourceComparisonInput(
        id: '${selected.path}:before',
        version: 0,
        label: context.l10n.localHistorySelectedRevision,
        source: selected.before,
      ),
      SourceComparisonInput(
        id: '${selected.path}:after',
        version: 1,
        label: context.l10n.localHistoryCurrentDisk,
        source: selected.after,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.sidebar,
            border: Border(bottom: BorderSide(color: colors.subtleBorder)),
          ),
          child: SizedBox(
            height: BusyMarkSizes.paneHeaderHeight,
            child: Row(
              children: [
                const SizedBox(width: BusyMarkSpacing.xs),
                BusyMarkHeaderIconButton(
                  tooltip: context.l10n.back,
                  icon: BusyMarkGlyphs.backFor(Directionality.of(context)),
                  transparent: true,
                  onPressed: widget.onBack,
                ),
                const SizedBox(width: BusyMarkSpacing.xs),
                const Icon(BusyMarkGlyphs.edit, size: BusyMarkSizes.iconSm),
                const SizedBox(width: BusyMarkSpacing.sm),
                Expanded(
                  child: Text(
                    context.l10n.topicRenamePreviewTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: CustomScrollView(
            key: const ValueKey('topic-rename-preview-scroll'),
            primary: false,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(BusyMarkSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.topicRenamePathChange(
                          widget.plan.oldTopicPath,
                          widget.plan.newTopicPath,
                        ),
                        key: const ValueKey('topic-rename-path-change'),
                      ),
                      if (widget.plan.updatesXmlTopicId)
                        Text(
                          context.l10n.topicRenameIdChange(
                            widget.plan.oldTopicId,
                            widget.plan.newTopicId,
                          ),
                          key: const ValueKey('topic-rename-id-change'),
                        ),
                      for (final change in widget.plan.webFileNameChanges)
                        if (change.changed)
                          Text(
                            context.l10n.topicRenameUrlChange(
                              change.instanceId,
                              change.oldWebFileName,
                              change.newWebFileName,
                            ),
                          ),
                      const SizedBox(height: BusyMarkSpacing.sm),
                      Text(
                        context.l10n.topicRenameAffectedFiles,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 180),
                  child: ListView.builder(
                    key: const ValueKey('topic-rename-affected-files'),
                    primary: false,
                    itemCount: files.length,
                    itemBuilder: (context, index) => BusyMarkSidebarRecordRow(
                      compact: true,
                      selected: index == _selected,
                      icon: index == 0
                          ? BusyMarkGlyphs.edit
                          : BusyMarkGlyphs.document,
                      title: index == 0
                          ? '${p.basename(widget.plan.oldTopicPath)} → ${p.basename(widget.plan.newTopicPath)}'
                          : p.basename(files[index].path),
                      subtitle: files[index].path,
                      onTap: () => setState(() {
                        if (_selected != index) _comparison = null;
                        _selected = index;
                      }),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Divider(height: 1, color: colors.subtleBorder),
              ),
              SourceComparisonView.sliver(comparison: comparison),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(BusyMarkSpacing.sm),
          child: BusyMarkPushButton.standardIcon(
            key: const ValueKey('topic-rename-do-refactor'),
            onPressed: widget.onDoRefactor,
            icon: const Icon(BusyMarkGlyphs.edit),
            label: Text(context.l10n.doRefactor),
          ),
        ),
      ],
    );
  }
}

String _writersideTopicUsageKindLabel(
  BuildContext context,
  WritersideTopicUsageKind kind,
) {
  return switch (kind) {
    WritersideTopicUsageKind.tocElement => context.l10n.topicUsageTocElements,
    WritersideTopicUsageKind.startPage => context.l10n.topicUsageStartPages,
    WritersideTopicUsageKind.topicLink => context.l10n.topicUsageTopicLinks,
    WritersideTopicUsageKind.include => context.l10n.topicUsageIncludes,
    WritersideTopicUsageKind.otherTopicReference =>
      context.l10n.topicUsageTopicLinks,
  };
}

IconData _writersideTopicUsageKindIcon(WritersideTopicUsageKind kind) {
  return switch (kind) {
    WritersideTopicUsageKind.tocElement => BusyMarkGlyphs.tree,
    WritersideTopicUsageKind.startPage => BusyMarkGlyphs.startTopic,
    WritersideTopicUsageKind.topicLink => BusyMarkGlyphs.link,
    WritersideTopicUsageKind.include => BusyMarkGlyphs.insertObject,
    WritersideTopicUsageKind.otherTopicReference => BusyMarkGlyphs.link,
  };
}

Future<bool> confirmDeleteOrphanTopicFile(
  BuildContext context,
  String topicFileName,
) async {
  final confirmed = await showBusyMarkModalDialog<bool>(
    context,
    barrierDismissible: false,
    builder: (dialogContext) => BusyMarkDialogShell(
      title: context.l10n.orphanTopicTitle,
      maxWidth: BusyMarkSizes.dialog,
      actions: [
        BusyMarkDialogButton(
          label: context.l10n.keepTopicFile,
          onPressed: () => Navigator.pop(dialogContext, false),
        ),
        BusyMarkDialogButton(
          label: context.l10n.deleteTopicFile,
          icon: BusyMarkGlyphs.delete,
          destructive: true,
          onPressed: () => Navigator.pop(dialogContext, true),
        ),
      ],
      children: [Text(context.l10n.orphanTopicMessage(topicFileName))],
    ),
  );
  return confirmed ?? false;
}
