import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;

import '../editor/source/source_document.dart';
import '../editor/source/source_search.dart';
import '../workspace/text_format_metadata.dart';
import '../workspace/workspace_model.dart';
import '../workspace/workspace_service.dart';
import 'workspace_search_scope.dart';

class TextReplacementMatch {
  const TextReplacementMatch({
    required this.id,
    required this.start,
    required this.end,
    required this.original,
    required this.replacement,
  });

  final String id;
  final int start;
  final int end;
  final String original;
  final String replacement;
}

class TextReplacementPreview {
  const TextReplacementPreview({
    required this.source,
    required this.options,
    required this.replacement,
    required this.matches,
    this.truncated = false,
  });

  final String source;
  final SourceSearchOptions options;
  final String replacement;
  final List<TextReplacementMatch> matches;
  final bool truncated;

  String apply({Set<String>? selectedMatchIds}) {
    if (matches.isEmpty) {
      return source;
    }
    final output = StringBuffer();
    var sourceOffset = 0;
    for (final match in matches) {
      if (selectedMatchIds != null && !selectedMatchIds.contains(match.id)) {
        continue;
      }
      if (match.start < sourceOffset ||
          !sourceSearchRangeHasSafeBoundaries(source, match.start, match.end) ||
          source.substring(match.start, match.end) != match.original) {
        throw StateError('Replacement range no longer matches the source.');
      }
      output
        ..write(source.substring(sourceOffset, match.start))
        ..write(match.replacement);
      sourceOffset = match.end;
    }
    if (sourceOffset == 0) {
      return source;
    }
    output.write(source.substring(sourceOffset));
    return output.toString();
  }
}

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

class SearchReplacementService {
  const SearchReplacementService({
    this.maximumFileBytes = 1024 * 1024,
    this.maximumMatches = 5000,
  });

  final int maximumFileBytes;
  final int maximumMatches;

  TextReplacementPreview previewText({
    required String source,
    required SourceSearchOptions options,
    required String replacement,
    String idPrefix = 'match',
  }) {
    final matchLimit = maximumMatches.clamp(0, 0x7ffffffe).toInt();
    final search = searchSourceDocument(
      SourceDocument(fullText: source),
      options,
      maximumMatches: matchLimit + 1,
      stopAfterMaximumMatches: true,
    );
    final matches = <TextReplacementMatch>[];
    for (final (index, match) in search.matches.take(matchLimit).indexed) {
      final original = source.substring(match.fullStart, match.fullEnd);
      matches.add(
        TextReplacementMatch(
          id: '$idPrefix:$index:${match.fullStart}:${match.fullEnd}',
          start: match.fullStart,
          end: match.fullEnd,
          original: original,
          replacement: replacement,
        ),
      );
    }
    return TextReplacementPreview(
      source: source,
      options: options,
      replacement: replacement,
      matches: List.unmodifiable(matches),
      truncated: search.totalMatchCount > matchLimit,
    );
  }

  TextReplacementPreview previewMatch({
    required String source,
    required SourceSearchOptions options,
    required String replacement,
    required int start,
    required int end,
  }) {
    if (end <= start ||
        !sourceSearchRangeHasSafeBoundaries(source, start, end) ||
        options.query.isEmpty) {
      return TextReplacementPreview(
        source: source,
        options: options,
        replacement: replacement,
        matches: const [],
      );
    }
    final match = RegExp(
      RegExp.escape(options.query),
      caseSensitive: false,
      unicode: true,
    ).matchAsPrefix(source, start);
    if (match == null || match.end != end) {
      return TextReplacementPreview(
        source: source,
        options: options,
        replacement: replacement,
        matches: const [],
      );
    }
    return TextReplacementPreview(
      source: source,
      options: options,
      replacement: replacement,
      matches: [
        TextReplacementMatch(
          id: 'match:0:$start:$end',
          start: start,
          end: end,
          original: source.substring(start, end),
          replacement: replacement,
        ),
      ],
    );
  }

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
      final candidates = <String, String>{
        for (final file in workspace.files)
          if (isSearchableWorkspaceDocument(file))
            file.absolutePath: file.relativePath,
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
        final buffer = state.bufferForPath(path);
        late final String text;
        late final TextFormatMetadata format;
        WorkspaceFileSnapshot? snapshot;
        if (buffer != null) {
          text = buffer.text;
          format = buffer.format;
          snapshot = buffer.diskSnapshot;
        } else {
          final metadata = workspace.files
              .where((file) => p.equals(file.absolutePath, path))
              .firstOrNull;
          if (metadata != null && metadata.size > maximumFileBytes) {
            issues.add(
              WorkspaceReplacementIssue(
                kind: WorkspaceReplacementIssueKind.oversized,
                filePath: path,
              ),
            );
            continue;
          }
          try {
            final loaded = await workspaceService.loadTextWithSnapshot(path);
            text = loaded.text;
            format = loaded.format;
            snapshot = loaded.snapshot;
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
              relativePath: candidates[path]!,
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
      for (final op in openOperations) {
        final file = op.file;
        final buffer = live.bufferForPath(file.filePath);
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

/// Plans Source-view replacements away from Flutter's UI isolate.
///
/// A newer request immediately invalidates and terminates the preceding one,
/// matching the cancellation contract used by interactive Source search.
class SearchReplacementWorker {
  Isolate? _isolate;
  ReceivePort? _receivePort;
  Completer<TextReplacementPreview?>? _completer;
  var _generation = 0;

  Future<TextReplacementPreview?> previewText({
    required String source,
    required SourceSearchOptions options,
    required String replacement,
    int maximumMatches = 5000,
    int? targetStart,
    int? targetEnd,
  }) {
    cancel();
    final generation = ++_generation;
    final receivePort = ReceivePort();
    final completer = Completer<TextReplacementPreview?>();
    _receivePort = receivePort;
    _completer = completer;
    receivePort.listen((message) {
      if (generation != _generation || completer.isCompleted) {
        return;
      }
      if (message is Map<Object?, Object?>) {
        completer.complete(
          _decodeReplacementPreview(
            message,
            source: source,
            options: options,
            replacement: replacement,
          ),
        );
      } else {
        completer.complete(null);
      }
      _releaseWorker(kill: true);
    });
    final request = <String, Object?>{
      'source': source,
      'query': options.query,
      'replacement': replacement,
      'maximumMatches': maximumMatches,
      'targetStart': targetStart,
      'targetEnd': targetEnd,
    };
    Isolate.spawn<List<Object?>>(
          _replacementWorkerMain,
          <Object?>[receivePort.sendPort, request],
          debugName: 'BusyMark source replacement',
          onError: receivePort.sendPort,
          onExit: receivePort.sendPort,
        )
        .then((isolate) {
          if (generation != _generation || completer.isCompleted) {
            isolate.kill(priority: Isolate.immediate);
          } else {
            _isolate = isolate;
          }
        })
        .catchError((Object _) {
          if (generation == _generation && !completer.isCompleted) {
            completer.complete(null);
            _releaseWorker(kill: false);
          }
        });
    return completer.future;
  }

  void cancel() {
    _generation++;
    final completer = _completer;
    if (completer != null && !completer.isCompleted) {
      completer.complete(null);
    }
    _releaseWorker(kill: true);
  }

  void dispose() => cancel();

  void _releaseWorker({required bool kill}) {
    if (kill) {
      _isolate?.kill(priority: Isolate.immediate);
    }
    _isolate = null;
    _receivePort?.close();
    _receivePort = null;
    _completer = null;
  }
}

void _replacementWorkerMain(List<Object?> payload) {
  final sendPort = payload[0] as SendPort;
  final request = payload[1] as Map<Object?, Object?>;
  final options = SourceSearchOptions(query: request['query']! as String);
  final service = SearchReplacementService(
    maximumMatches: request['maximumMatches']! as int,
  );
  final source = request['source']! as String;
  final replacement = request['replacement']! as String;
  final targetStart = request['targetStart'] as int?;
  final targetEnd = request['targetEnd'] as int?;
  final preview = targetStart != null && targetEnd != null
      ? service.previewMatch(
          source: source,
          options: options,
          replacement: replacement,
          start: targetStart,
          end: targetEnd,
        )
      : service.previewText(
          source: source,
          options: options,
          replacement: replacement,
        );
  sendPort.send(<Object?, Object?>{
    'truncated': preview.truncated,
    'matches': [
      for (final match in preview.matches)
        <Object?>[
          match.id,
          match.start,
          match.end,
          match.original,
          match.replacement,
        ],
    ],
  });
}

TextReplacementPreview _decodeReplacementPreview(
  Map<Object?, Object?> payload, {
  required String source,
  required SourceSearchOptions options,
  required String replacement,
}) {
  final encodedMatches = payload['matches']! as List<Object?>;
  return TextReplacementPreview(
    source: source,
    options: options,
    replacement: replacement,
    matches: List.unmodifiable([
      for (final item in encodedMatches.cast<List<Object?>>())
        TextReplacementMatch(
          id: item[0]! as String,
          start: item[1]! as int,
          end: item[2]! as int,
          original: item[3]! as String,
          replacement: item[4]! as String,
        ),
    ]),
    truncated: payload['truncated']! as bool,
  );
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
