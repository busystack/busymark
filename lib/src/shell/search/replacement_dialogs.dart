import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/busymark_design.dart';
import '../../app/busymark_dialogs.dart';
import '../../app/busymark_glyphs.dart';
import '../../app/localization.dart';
import '../../search/search_replace_service.dart';

class WorkspaceReplacementProgress extends StatefulWidget {
  const WorkspaceReplacementProgress({
    super.key,
    required this.future,
    required this.cancellation,
  });

  final Future<AsyncValue<WorkspaceReplacementPreview>> future;
  final WorkspaceReplacementCancellation cancellation;

  @override
  State<WorkspaceReplacementProgress> createState() =>
      _WorkspaceReplacementProgressState();
}

class _WorkspaceReplacementProgressState
    extends State<WorkspaceReplacementProgress> {
  @override
  void initState() {
    super.initState();
    widget.future.then((outcome) {
      if (mounted) completeBusyMarkDialog(context, outcome);
    });
  }

  @override
  void dispose() {
    widget.cancellation.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BusyMarkModalEditorScaffold(
    title: context.l10n.reviewReplacements,
    cancelLabel: context.l10n.cancel,
    saveLabel: context.l10n.reviewReplacements,
    onSave: null,
    onCancel: () {
      widget.cancellation.cancel();
      Navigator.pop(context);
    },
    children: const [BusyMarkProgressIndicator()],
  );
}

class WorkspaceReplacementReviewDialog extends StatefulWidget {
  const WorkspaceReplacementReviewDialog({super.key, required this.preview});

  final WorkspaceReplacementPreview preview;

  @override
  State<WorkspaceReplacementReviewDialog> createState() =>
      _WorkspaceReplacementReviewDialogState();
}

class _WorkspaceReplacementReviewDialogState
    extends State<WorkspaceReplacementReviewDialog> {
  late final Set<String> _selected = {
    for (final file in widget.preview.files)
      for (final match in file.matches) match.id,
  };

  @override
  Widget build(BuildContext context) {
    return BusyMarkModalEditorScaffold(
      title: context.l10n.reviewReplacements,
      cancelLabel: context.l10n.cancel,
      saveLabel: context.l10n.applyReplacements,
      onCancel: () => Navigator.pop(context),
      onSave: _selected.isEmpty || !widget.preview.isComplete
          ? null
          : () => Navigator.pop(context, Set.unmodifiable(_selected)),
      children: [
        for (final file in widget.preview.files)
          _replacementFileGroup(context, file),
        if (widget.preview.issues.isNotEmpty)
          BusyMarkGroupedList(
            title: context.l10n.skippedFiles,
            filled: true,
            children: [
              for (final issue in widget.preview.issues)
                BusyMarkActionRow(
                  title: busyMarkLtrIsolateFor(context, issue.filePath),
                  subtitle: workspaceReplacementIssueLabel(context, issue),
                  leading: const Icon(BusyMarkGlyphs.warning),
                ),
            ],
          ),
        const SizedBox(height: BusyMarkSpacing.lg),
      ],
    );
  }

  Widget _replacementFileGroup(
    BuildContext context,
    WorkspaceReplacementFilePreview file,
  ) {
    final ids = file.matches.map((match) => match.id).toSet();
    final selectedCount = ids.intersection(_selected).length;
    final bool? allSelected = selectedCount == 0
        ? false
        : selectedCount == ids.length
        ? true
        : null;
    void selectFile(bool? selected) => setState(() {
      if (selected == true) {
        _selected.addAll(ids);
      } else {
        _selected.removeAll(ids);
      }
    });
    void selectMatch(String id, bool? selected) => setState(() {
      if (selected == true) {
        _selected.add(id);
      } else {
        _selected.remove(id);
      }
    });
    return BusyMarkGroupedList(
      title: busyMarkLtrIsolateFor(context, file.relativePath),
      description: file.sourceKind == WorkspaceReplacementSourceKind.dirtyBuffer
          ? context.l10n.workspaceReplaceDirtyBuffer
          : context.l10n.workspaceReplaceDiskContent,
      filled: true,
      children: [
        BusyMarkActionRow(
          title: context.l10n.selectFileMatches(file.matches.length),
          leading: BusyMarkCheckbox(
            value: allSelected,
            tristate: true,
            onChanged: selectFile,
          ),
          onTap: () => selectFile(allSelected == false ? true : false),
        ),
        for (final match in file.matches)
          BusyMarkActionRow(
            title: '${match.original} → ${match.replacement}',
            titleWidget: Text(
              '${match.original} → ${match.replacement}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            leading: BusyMarkCheckbox(
              value: _selected.contains(match.id),
              onChanged: (value) => selectMatch(match.id, value),
            ),
            onTap: () => selectMatch(match.id, !_selected.contains(match.id)),
          ),
      ],
    );
  }
}

String workspaceReplacementIssueLabel(
  BuildContext context,
  WorkspaceReplacementIssue issue,
) {
  return switch (issue.kind) {
    WorkspaceReplacementIssueKind.remoteWorkspaceUnsupported =>
      context.l10n.nextcloudWorkspaceReplaceUnavailable,
    WorkspaceReplacementIssueKind.cancelled => context.l10n.cancel,
    WorkspaceReplacementIssueKind.oversized =>
      context.l10n.workspaceReplaceIssueOversized,
    WorkspaceReplacementIssueKind.unreadable =>
      context.l10n.workspaceReplaceIssueUnreadable,
    WorkspaceReplacementIssueKind.invalidUtf8 =>
      context.l10n.workspaceReplaceIssueInvalidUtf8,
    WorkspaceReplacementIssueKind.truncated =>
      context.l10n.workspaceReplaceIssueTruncated,
    WorkspaceReplacementIssueKind.changedSincePreview =>
      context.l10n.workspaceReplaceIssueFileChanged,
    WorkspaceReplacementIssueKind.bufferRevisionChanged =>
      context.l10n.workspaceReplaceIssueBufferChanged,
    WorkspaceReplacementIssueKind.normalizationRequired =>
      context.l10n.workspaceReplaceIssueNormalizationRequired,
    WorkspaceReplacementIssueKind.partialApplicationConflict =>
      '${context.l10n.workspaceReplaceIssuePartialConflict}'
          '${issue.preservedPath == null ? '' : '\n${busyMarkLtrIsolateFor(context, issue.preservedPath!)}'}',
    WorkspaceReplacementIssueKind.applyFailed =>
      context.l10n.workspaceReplaceIssueApplyFailed,
  };
}
