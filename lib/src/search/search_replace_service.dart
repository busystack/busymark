import 'dart:io';

import '../text/text_replacement.dart';
import '../text/source_search.dart';
import '../document/text_format_metadata.dart';
import '../document/workspace_model.dart';
import '../workspace/workspace_service.dart';
import 'workspace_search_scope.dart';

enum WorkspaceReplacementSourceKind { disk, dirtyBuffer }

enum WorkspaceReplacementIssueKind {
  remoteWorkspaceUnsupported,
  cancelled,
  oversized,
  unreadable,
  invalidUtf8,
  truncated,
  changedSincePreview,
  bufferRevisionChanged,
  normalizationRequired,
  partialApplicationConflict,
  applyFailed,
}

class WorkspaceReplacementIssue {
  const WorkspaceReplacementIssue({
    required this.kind,
    required this.filePath,
    this.preservedPath,
  });

  final WorkspaceReplacementIssueKind kind;
  final String filePath;
  final String? preservedPath;
}

class WorkspaceReplacementFilePreview {
  const WorkspaceReplacementFilePreview({
    required this.filePath,
    required this.relativePath,
    required this.sourceKind,
    required this.originalText,
    required this.matches,
    required this.format,
    this.bufferId,
    this.bufferRevision,
    this.bufferOpening,
    this.diskSnapshot,
  });

  final String filePath;
  final String relativePath;
  final WorkspaceReplacementSourceKind sourceKind;
  final String originalText;
  final List<TextReplacementMatch> matches;
  final TextFormatMetadata format;
  final String? bufferId;
  final int? bufferRevision;
  final Object? bufferOpening;
  final WorkspaceFileSnapshot? diskSnapshot;
}

class WorkspaceReplacementPreview {
  const WorkspaceReplacementPreview({
    required this.options,
    required this.replacement,
    required this.files,
    required this.issues,
    required this.workspace,
  });

  final SourceSearchOptions options;
  final String replacement;
  final Workspace? workspace;
  final List<WorkspaceReplacementFilePreview> files;
  final List<WorkspaceReplacementIssue> issues;

  bool belongsTo(Workspace? current) =>
      current != null &&
      current.id == workspace?.id &&
      current.openedAt == workspace?.openedAt &&
      current.kind == workspace?.kind &&
      current.filesystemRootPath == workspace?.filesystemRootPath;

  int get matchCount =>
      files.fold(0, (total, file) => total + file.matches.length);

  bool get isComplete => !issues.any(
    (issue) =>
        issue.kind == WorkspaceReplacementIssueKind.truncated ||
        issue.kind == WorkspaceReplacementIssueKind.cancelled,
  );
}

class WorkspaceReplacementApplyResult {
  const WorkspaceReplacementApplyResult({
    required this.appliedFiles,
    required this.appliedMatches,
    required this.issues,
  });

  final int appliedFiles;
  final int appliedMatches;
  final List<WorkspaceReplacementIssue> issues;
}

class SearchReplacementService extends TextReplacementService {
  const SearchReplacementService({
    this.maximumFileBytes = maxWorkspaceSearchFileBytes,
    super.maximumMatches,
  });

  final int maximumFileBytes;

  Future<WorkspaceReplacementPreview> previewWorkspace({
    required WorkspaceState state,
    required WorkspaceService workspaceService,
    required SourceSearchOptions options,
    required String replacement,
    WorkspaceReplacementCancellation? cancellation,
  }) async {
    final operation = cancellation ?? WorkspaceReplacementCancellation();
    try {
      final workspace = state.workspace;
      if (workspace?.kind == WorkspaceKind.nextcloudNotes) {
        return WorkspaceReplacementPreview(
          workspace: workspace,
          options: options,
          replacement: replacement,
          files: const [],
          issues: const [
            WorkspaceReplacementIssue(
              kind: WorkspaceReplacementIssueKind.remoteWorkspaceUnsupported,
              filePath: '',
            ),
          ],
        );
      }
      if (workspace == null || options.query.isEmpty) {
        return WorkspaceReplacementPreview(
          workspace: workspace,
          options: options,
          replacement: replacement,
          files: const [],
          issues: const [],
        );
      }
      final files = <WorkspaceReplacementFilePreview>[];
      final issues = <WorkspaceReplacementIssue>[];
      final buffers = searchBuffersByPath(state);
      final candidates = <String, DocumentFile>{
        for (final file in workspace.files)
          if (isSearchableWorkspaceDocument(file)) file.absolutePath: file,
      };
      var remaining = maximumMatches.clamp(0, 0x7ffffffe).toInt();
      final sortedPaths = candidates.keys.toList()..sort();
      for (final path in sortedPaths) {
        if (operation.isCancelled) {
          issues.add(
            WorkspaceReplacementIssue(
              kind: WorkspaceReplacementIssueKind.cancelled,
              filePath: path,
            ),
          );
          break;
        }
        final buffer = buffers[path];
        late final String text;
        late final TextFormatMetadata format;
        WorkspaceFileSnapshot? snapshot;
        if (buffer != null) {
          text = buffer.text;
          format = buffer.format;
          snapshot = buffer.diskSnapshot;
        } else {
          try {
            final loaded = await workspaceService.loadTextWithSnapshot(
              path,
              maximumBytes: maximumFileBytes,
            );
            text = loaded.text;
            format = loaded.format;
            snapshot = loaded.snapshot;
          } on WorkspaceFileTooLarge {
            issues.add(
              WorkspaceReplacementIssue(
                kind: WorkspaceReplacementIssueKind.oversized,
                filePath: path,
              ),
            );
            continue;
          } on FormatException {
            issues.add(
              WorkspaceReplacementIssue(
                kind: WorkspaceReplacementIssueKind.invalidUtf8,
                filePath: path,
              ),
            );
            continue;
          } on FileSystemException {
            issues.add(
              WorkspaceReplacementIssue(
                kind: WorkspaceReplacementIssueKind.unreadable,
                filePath: path,
              ),
            );
            continue;
          }
        }
        if (operation.isCancelled) {
          issues.add(
            WorkspaceReplacementIssue(
              kind: WorkspaceReplacementIssueKind.cancelled,
              filePath: path,
            ),
          );
          break;
        }
        final preview = await operation.worker.previewText(
          source: text,
          options: options,
          replacement: replacement,
          maximumMatches: remaining,
          reuseWorker: true,
        );
        if (preview == null || operation.isCancelled) {
          issues.add(
            WorkspaceReplacementIssue(
              kind: WorkspaceReplacementIssueKind.cancelled,
              filePath: path,
            ),
          );
          break;
        }
        if (preview.matches.isEmpty && !preview.truncated) {
          continue;
        }
        final retained = [
          for (final match in preview.matches)
            TextReplacementMatch(
              id: '$path:${match.id}',
              start: match.start,
              end: match.end,
              original: match.original,
              replacement: match.replacement,
            ),
        ];
        if (retained.isNotEmpty) {
          files.add(
            WorkspaceReplacementFilePreview(
              filePath: path,
              relativePath: candidates[path]!.relativePath,
              sourceKind: buffer?.isDirty == true
                  ? WorkspaceReplacementSourceKind.dirtyBuffer
                  : WorkspaceReplacementSourceKind.disk,
              originalText: text,
              matches: retained,
              format: format,
              bufferId: buffer?.id,
              bufferRevision: buffer?.revision,
              bufferOpening: buffer?.opening,
              diskSnapshot: snapshot,
            ),
          );
        }
        remaining -= retained.length;
        if (preview.truncated) {
          issues.add(
            WorkspaceReplacementIssue(
              kind: WorkspaceReplacementIssueKind.truncated,
              filePath: path,
            ),
          );
          break;
        }
      }
      return WorkspaceReplacementPreview(
        workspace: workspace,
        options: options,
        replacement: replacement,
        files: List.unmodifiable(files),
        issues: List.unmodifiable(issues),
      );
    } finally {
      operation.worker.dispose();
    }
  }

  Future<WorkspaceReplacementApplyResult> applyWorkspace({
    required WorkspaceReplacementPreview preview,
    required Set<String> selectedMatchIds,
    required WorkspaceState Function() currentState,
    required void Function(String bufferId, String text) updateBuffer,
    required WorkspaceService workspaceService,
    Map<String, LineEndingNormalization> mixedLineEndingNormalizations =
        const {},
  }) async {
    final issues = <WorkspaceReplacementIssue>[];
    if (!preview.isComplete) {
      return WorkspaceReplacementApplyResult(
        appliedFiles: 0,
        appliedMatches: 0,
        issues: List.unmodifiable([for (final issue in preview.issues) issue]),
      );
    }
    final state = currentState();
    if (state.workspace?.kind == WorkspaceKind.nextcloudNotes) {
      return const WorkspaceReplacementApplyResult(
        appliedFiles: 0,
        appliedMatches: 0,
        issues: [
          WorkspaceReplacementIssue(
            kind: WorkspaceReplacementIssueKind.remoteWorkspaceUnsupported,
            filePath: '',
          ),
        ],
      );
    }
    final operations = <_WorkspaceReplacementOperation>[];
    for (final file in preview.files) {
      final selected = {
        for (final match in file.matches)
          if (selectedMatchIds.contains(match.id)) match.id,
      };
      if (selected.isEmpty) {
        continue;
      }
      if (file.bufferId == null &&
          await workspaceService.fileChangedSince(
            file.filePath,
            file.diskSnapshot,
          )) {
        issues.add(
          WorkspaceReplacementIssue(
            kind: WorkspaceReplacementIssueKind.changedSincePreview,
            filePath: file.filePath,
          ),
        );
        continue;
      }
      final normalization = mixedLineEndingNormalizations[file.filePath];
      if (file.bufferId == null &&
          file.format.hasMixedLineEndings &&
          normalization == null) {
        issues.add(
          WorkspaceReplacementIssue(
            kind: WorkspaceReplacementIssueKind.normalizationRequired,
            filePath: file.filePath,
          ),
        );
        continue;
      }
      final textPreview = TextReplacementPreview(
        source: file.originalText,
        options: preview.options,
        replacement: preview.replacement,
        matches: file.matches,
      );
      final nextText = textPreview.apply(selectedMatchIds: selected);
      operations.add(
        _WorkspaceReplacementOperation(
          file: file,
          nextText: nextText,
          selectedMatchCount: selected.length,
          normalization: normalization,
        ),
      );
    }
    if (issues.isNotEmpty) {
      return WorkspaceReplacementApplyResult(
        appliedFiles: 0,
        appliedMatches: 0,
        issues: List.unmodifiable(issues),
      );
    }
    final diskOperations = operations
        .where((op) => op.file.bufferId == null)
        .toList();
    final openOperations = operations
        .where((op) => op.file.bufferId != null)
        .toList();
    final diskPaths = {for (final op in diskOperations) op.file.filePath};

    // A disk snapshot cannot tell us that a file has since been opened.
    // Check the live owners throughout staging, exchange and final publication.
    void validateOwners() {
      final live = currentState();
      if (!preview.belongsTo(live.workspace)) {
        throw WorkspaceBatchWriteConflict(operations.first.file.filePath);
      }
      for (final buffer in live.documentBuffers) {
        if (diskPaths.contains(buffer.filePath)) {
          throw WorkspaceBatchWriteConflict(buffer.filePath!);
        }
      }
      if (openOperations.isEmpty) return;
      final liveBuffers = searchBuffersByPath(live);
      for (final op in openOperations) {
        final file = op.file;
        final buffer = liveBuffers[file.filePath];
        if (buffer == null ||
            buffer.id != file.bufferId ||
            !identical(buffer.opening, file.bufferOpening) ||
            buffer.revision != file.bufferRevision ||
            buffer.text != file.originalText) {
          throw WorkspaceBatchWriteConflict(file.filePath);
        }
      }
    }

    void publishBuffers() {
      for (final op in openOperations) {
        updateBuffer(op.file.bufferId!, op.nextText);
      }
    }

    try {
      if (operations.isNotEmpty) validateOwners();
      if (diskOperations.isEmpty) {
        publishBuffers();
      } else {
        await workspaceService.saveFormattedTextBatch(
          [
            for (final op in diskOperations)
              WorkspaceBatchTextWrite(
                path: op.file.filePath,
                text: op.nextText,
                expectedSnapshot: op.file.diskSnapshot!,
                format: op.file.format,
                mixedNormalization: op.normalization,
              ),
          ],
          validateBeforeCommit: validateOwners,
          // Publish synchronously after the last validation, before the
          // batch yields to asynchronous cleanup.
          onCommitted: (_) => publishBuffers(),
        );
      }
    } on WorkspaceBatchWriteConflict catch (error) {
      return WorkspaceReplacementApplyResult(
        appliedFiles: 0,
        appliedMatches: 0,
        issues: [
          WorkspaceReplacementIssue(
            kind: diskPaths.contains(error.path)
                ? WorkspaceReplacementIssueKind.changedSincePreview
                : WorkspaceReplacementIssueKind.bufferRevisionChanged,
            filePath: error.path,
          ),
        ],
      );
    } on WorkspaceBatchPartialApplicationConflict catch (error) {
      return WorkspaceReplacementApplyResult(
        appliedFiles: 0,
        appliedMatches: 0,
        issues: [
          for (final file in error.files)
            WorkspaceReplacementIssue(
              kind: WorkspaceReplacementIssueKind.partialApplicationConflict,
              filePath: file.targetPath,
              preservedPath: file.preservedPath,
            ),
        ],
      );
    } on Object {
      return WorkspaceReplacementApplyResult(
        appliedFiles: 0,
        appliedMatches: 0,
        issues: [
          for (final operation in operations)
            WorkspaceReplacementIssue(
              kind: WorkspaceReplacementIssueKind.applyFailed,
              filePath: operation.file.filePath,
            ),
        ],
      );
    }
    return WorkspaceReplacementApplyResult(
      appliedFiles: operations.length,
      appliedMatches: operations.fold(
        0,
        (total, operation) => total + operation.selectedMatchCount,
      ),
      issues: List.unmodifiable(issues),
    );
  }
}

class WorkspaceReplacementCancellation {
  final worker = SearchReplacementWorker();
  bool isCancelled = false;

  void cancel() {
    isCancelled = true;
    worker.cancel();
  }
}

class _WorkspaceReplacementOperation {
  const _WorkspaceReplacementOperation({
    required this.file,
    required this.nextText,
    required this.selectedMatchCount,
    required this.normalization,
  });

  final WorkspaceReplacementFilePreview file;
  final String nextText;
  final int selectedMatchCount;
  final LineEndingNormalization? normalization;
}
