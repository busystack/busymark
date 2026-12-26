import 'package:path/path.dart' as p;

import '../document/document_buffer.dart';
import '../document/text_format_metadata.dart';
import 'local_history_models.dart';

class LocalHistoryState {
  const LocalHistoryState({
    this.snapshot = const LocalHistorySnapshot(),
    this.searchRevision = 0,
    this.comparisonRevision = 0,
    this.loading = false,
    this.selectedDocumentId,
    this.selectedRevisionId,
    this.selectedRevision,
    this.inspectingRetainedDocument = false,
    this.warning,
  });

  final LocalHistorySnapshot snapshot;
  final int searchRevision;
  final int comparisonRevision;
  final bool loading;
  final String? selectedDocumentId;
  final String? selectedRevisionId;
  final LocalHistoryRevision? selectedRevision;

  final bool inspectingRetainedDocument;
  final LocalHistoryWarning? warning;

  LocalHistoryDocument? get selectedDocument => snapshot.documents
      .where((document) => document.id == selectedDocumentId)
      .firstOrNull;

  List<LocalHistoryRevisionSummary> get selectedRevisions =>
      selectedDocumentId == null
      ? const []
      : snapshot.revisionsFor(selectedDocumentId!);

  LocalHistoryState copyWith({
    LocalHistorySnapshot? snapshot,
    int? searchRevision,
    int? comparisonRevision,
    bool? loading,
    Object? selectedDocumentId = _unset,
    Object? selectedRevisionId = _unset,
    Object? selectedRevision = _unset,
    bool? inspectingRetainedDocument,
    Object? warning = _unset,
  }) => LocalHistoryState(
    snapshot: snapshot ?? this.snapshot,
    searchRevision: searchRevision ?? this.searchRevision,
    comparisonRevision: comparisonRevision ?? this.comparisonRevision,
    loading: loading ?? this.loading,
    selectedDocumentId: identical(selectedDocumentId, _unset)
        ? this.selectedDocumentId
        : selectedDocumentId as String?,
    selectedRevisionId: identical(selectedRevisionId, _unset)
        ? this.selectedRevisionId
        : selectedRevisionId as String?,
    selectedRevision: identical(selectedRevision, _unset)
        ? this.selectedRevision
        : selectedRevision as LocalHistoryRevision?,
    inspectingRetainedDocument:
        inspectingRetainedDocument ?? this.inspectingRetainedDocument,
    warning: identical(warning, _unset)
        ? this.warning
        : warning as LocalHistoryWarning?,
  );
}

enum LocalHistoryWarningKind {
  indexRebuilt,
  unsupportedFormat,
  unavailable,
  recordingDisabled,
  pathChange,
  deletedPath,
  revisionMissing,
  revisionRead,
  capture,
}

class LocalHistoryWarning {
  const LocalHistoryWarning(
    this.kind, {
    this.detail,
    this.ownerBufferId,
    this.ownerDisplayName,
  });

  final LocalHistoryWarningKind kind;
  final String? detail;
  final String? ownerBufferId;
  final String? ownerDisplayName;
}

const Object _unset = Object();

class LocalHistoryBufferSnapshot {
  const LocalHistoryBufferSnapshot({
    required this.bufferId,
    required this.displayName,
    required this.text,
    required this.format,
    required this.revision,
    this.path,
    this.untitled = false,
    this.captureId,
    this.acceptedClearEpoch,
    this.acceptedAt,
    this.acceptedDocumentId,
    this.remoteNote,
  });

  factory LocalHistoryBufferSnapshot.fromBuffer(DocumentBuffer buffer) =>
      LocalHistoryBufferSnapshot(
        bufferId: buffer.id,
        displayName: buffer.displayName,
        text: buffer.text,
        format: buffer.format,
        revision: buffer.revision,
        path: buffer.filePath,
        untitled: buffer.isUntitled,
        remoteNote: buffer.remoteNote,
      );

  factory LocalHistoryBufferSnapshot.fromRetained(
    String owner,
    LocalHistoryRetainedSnapshot snapshot,
  ) => LocalHistoryBufferSnapshot(
    bufferId: owner,
    displayName: snapshot.displayName,
    text: snapshot.source,
    format: snapshot.format,
    revision: snapshot.revision,
    path: snapshot.path,
    untitled: snapshot.untitled,
    captureId: snapshot.captureId,
    acceptedClearEpoch: snapshot.acceptedClearEpoch,
    acceptedAt: snapshot.acceptedAt,
    acceptedDocumentId: snapshot.acceptedDocumentId,
    remoteNote: snapshot.remoteNote,
  );

  LocalHistoryRetainedSnapshot toRetained() => LocalHistoryRetainedSnapshot(
    displayName: displayName,
    source: text,
    format: format,
    revision: revision,
    path: path,
    untitled: untitled,
    captureId: captureId,
    acceptedClearEpoch: acceptedClearEpoch,
    acceptedAt: acceptedAt,
    acceptedDocumentId: acceptedDocumentId,
    remoteNote: remoteNote,
  );

  final String bufferId;
  final String displayName;
  final String text;
  final TextFormatMetadata format;
  final int revision;
  final String? path;
  final bool untitled;
  final String? captureId;
  final String? acceptedClearEpoch;
  final DateTime? acceptedAt;
  final String? acceptedDocumentId;
  final NextcloudNoteReference? remoteNote;

  LocalHistoryBufferSnapshot atPath(String destinationPath) =>
      _copyWith(path: destinationPath);

  LocalHistoryBufferSnapshot forBuffer(String id) => _copyWith(bufferId: id);

  LocalHistoryBufferSnapshot withCaptureId(String? id) =>
      _copyWith(captureId: id);

  LocalHistoryBufferSnapshot withAcceptedDocumentId(String? id) =>
      _copyWith(acceptedDocumentId: id);

  LocalHistoryBufferSnapshot atClearAcceptance(
    String? epoch,
    DateTime accepted,
    String? documentId,
  ) => _copyWith(
    acceptedClearEpoch: epoch,
    acceptedAt: accepted.toUtc(),
    acceptedDocumentId: documentId,
  );

  LocalHistoryBufferSnapshot _copyWith({
    String? bufferId,
    String? path,
    Object? captureId = _unset,
    Object? acceptedClearEpoch = _unset,
    DateTime? acceptedAt,
    Object? acceptedDocumentId = _unset,
  }) => LocalHistoryBufferSnapshot(
    bufferId: bufferId ?? this.bufferId,
    displayName: path == null ? displayName : p.basename(path),
    text: text,
    format: format,
    revision: revision,
    path: path ?? this.path,
    untitled: path == null && untitled,
    captureId: identical(captureId, _unset)
        ? this.captureId
        : captureId as String?,
    acceptedClearEpoch: identical(acceptedClearEpoch, _unset)
        ? this.acceptedClearEpoch
        : acceptedClearEpoch as String?,
    acceptedAt: acceptedAt ?? this.acceptedAt,
    acceptedDocumentId: identical(acceptedDocumentId, _unset)
        ? this.acceptedDocumentId
        : acceptedDocumentId as String?,
    remoteNote: remoteNote,
  );
}

/// A protective write may outlive its original editor. Reassigning a snapshot
/// must preserve its capture ID and destination preconditions across retries.
final class HistoryProtection {
  const HistoryProtection({
    required this.snapshot,
    required this.reason,
    required this.captureId,
    this.force = false,
    this.ignoreBinding = false,
    this.allowPathChange = false,
    this.bindResult = false,
    this.requireVacantPath = false,
    this.expectedTarget,
  });

  final LocalHistoryBufferSnapshot snapshot;
  final LocalHistoryCaptureReason reason;
  final String? captureId;
  final bool force;
  final bool ignoreBinding;
  final bool allowPathChange;
  final bool bindResult;
  final bool requireVacantPath;
  final LocalHistoryPathTarget? expectedTarget;

  HistoryProtection withSnapshot(LocalHistoryBufferSnapshot value) =>
      HistoryProtection(
        snapshot: value,
        reason: reason,
        force: force,
        ignoreBinding: ignoreBinding,
        allowPathChange: allowPathChange,
        bindResult: bindResult,
        requireVacantPath: requireVacantPath,
        expectedTarget: expectedTarget,
        captureId: captureId,
      );

  factory HistoryProtection.fromRetained(
    String owner,
    LocalHistoryRetainedProtection protection,
  ) => HistoryProtection(
    snapshot: LocalHistoryBufferSnapshot.fromRetained(
      owner,
      protection.snapshot,
    ),
    reason: protection.reason,
    force: protection.force,
    ignoreBinding: protection.ignoreBinding,
    allowPathChange: protection.allowPathChange,
    bindResult: protection.bindResult,
    requireVacantPath: protection.requireVacantPath,
    expectedTarget: protection.expectedTarget,
    captureId: protection.captureId,
  );

  LocalHistoryRetainedProtection toRetained() => LocalHistoryRetainedProtection(
    snapshot: snapshot.toRetained(),
    reason: reason,
    force: force,
    ignoreBinding: ignoreBinding,
    allowPathChange: allowPathChange,
    bindResult: bindResult,
    requireVacantPath: requireVacantPath,
    expectedTarget: expectedTarget,
    captureId: captureId,
  );
}
