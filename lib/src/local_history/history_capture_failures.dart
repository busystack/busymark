import 'dart:io';

import '../core/path_utils.dart' show remapMovedPath;
import 'history_operation_owner.dart';
import 'local_history_models.dart';
import 'local_history_state.dart';
import 'local_history_store.dart';

/// Retains independent failures for each stage. A successful write clears
/// only the work it supersedes, even after a buffer has closed or moved.
final class HistoryCaptureFailures {
  final _captureFailures =
      <String, Map<HistoryFailureStage, HistoryCaptureFailure>>{};

  bool contains(String owner) => _captureFailures.containsKey(owner);
  void remove(String owner) => _captureFailures.remove(owner);
  void clear() => _captureFailures.clear();

  void transfer(String from, String to, {Set<HistoryFailureStage>? stages}) {
    final existing = _captureFailures[from];
    if (existing == null || from == to) return;
    for (final stage in stages ?? existing.keys.toSet()) {
      final failure = existing.remove(stage);
      if (failure != null) record(to, failure);
    }
    if (existing.isEmpty) remove(from);
  }

  void remap(String owner, String sourcePath, String destinationPath) {
    _captureFailures[owner]?.updateAll((stage, failure) {
      final path = remapMovedPath(
        failure.displayName,
        sourcePath,
        destinationPath,
      );
      return path == null ? failure : failure.copyWithDisplayName(path);
    });
  }

  LocalHistoryWarning? get firstWarning =>
      warningFor(_captureFailures.keys.firstOrNull);

  LocalHistoryWarning? warningFor(String? owner) {
    if (owner == null) return null;
    final failure = _ownerFailure(owner);
    return failure == null ? null : _failureWarning(owner, failure);
  }

  HistoryCaptureFailure? getFailure(String id, HistoryFailureStage stage) =>
      _captureFailures[id]?[stage];

  HistoryCaptureFailure? _ownerFailure(String? id) {
    if (id == null) return null;
    final failures =
        _captureFailures[id] ??
        _captureFailures.entries
            .where((entry) => detachedClosedSourceId(entry.key) == id)
            .map((entry) => entry.value)
            .firstOrNull;
    // Prefer the operation preventing an explicit protective action, followed
    // by identity and original-source obligations, then coalesced checkpoints.
    return failures?[HistoryFailureStage.protection] ??
        failures?[HistoryFailureStage.promotion] ??
        failures?[HistoryFailureStage.baseline] ??
        failures?[HistoryFailureStage.checkpoint];
  }

  void record(String id, HistoryCaptureFailure failure) {
    (_captureFailures[id] ??= {})[failure.stage] = failure;
  }

  void clearStage(String id, HistoryFailureStage stage, [int? revision]) {
    final failure = getFailure(id, stage);
    if (failure != null &&
        (revision == null ||
            (stage == HistoryFailureStage.protection
                ? failure.revision == revision
                : (failure.revision ?? -1) <= revision))) {
      _captureFailures[id]?.remove(stage);
      if (_captureFailures[id]?.isEmpty == true) _captureFailures.remove(id);
    }
  }

  LocalHistoryWarning _failureWarning(
    String id,
    HistoryCaptureFailure failure,
  ) => LocalHistoryWarning(
    failure.warningKind,
    ownerBufferId: detachedClosedSourceId(id) ?? id,
    ownerDisplayName: failure.displayName ?? id,
    detail: failure.detail,
  );
}

class HistoryCaptureFailure {
  const HistoryCaptureFailure({
    this.detail,
    this.displayName,
    this.revision,
    required this.retryable,
    required this.stage,
  });

  final String? detail;
  final String? displayName;
  final int? revision;
  final bool retryable;
  final HistoryFailureStage stage;

  HistoryCaptureFailure copyWithDisplayName(String value) =>
      HistoryCaptureFailure(
        detail: detail,
        displayName: value,
        revision: revision,
        retryable: retryable,
        stage: stage,
      );

  LocalHistoryWarningKind get warningKind => switch (stage) {
    HistoryFailureStage.baseline ||
    HistoryFailureStage.checkpoint ||
    HistoryFailureStage.protection => LocalHistoryWarningKind.capture,
    HistoryFailureStage.promotion => LocalHistoryWarningKind.pathChange,
  };
}

enum HistoryFailureStage { baseline, checkpoint, protection, promotion }

HistoryFailureStage stageForReason(LocalHistoryCaptureReason reason) =>
    switch (reason) {
      LocalHistoryCaptureReason.baseline => HistoryFailureStage.baseline,
      LocalHistoryCaptureReason.saved ||
      LocalHistoryCaptureReason.automaticCheckpoint =>
        HistoryFailureStage.checkpoint,
      _ => HistoryFailureStage.protection,
    };

bool captureErrorIsRetryable(Object error) {
  if (error is LocalHistoryLockTimeout) return true;
  if (error is UnsupportedLocalHistoryFormat) return false;
  if (error is LocalHistoryReconciliationConflict) return false;
  if (error is LocalHistoryStorageException &&
      error.message.contains('larger than the Local History storage limit')) {
    return false;
  }
  if (error is FileSystemException) {
    final code = error.osError?.errorCode;
    if (Platform.isLinux && (code == 1 || code == 13 || code == 20)) {
      return false;
    }
    if (Platform.isWindows && (code == 5 || code == 3 || code == 267)) {
      return false;
    }
  }
  return true;
}
