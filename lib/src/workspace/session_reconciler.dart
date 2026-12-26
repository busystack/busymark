import 'dart:io';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:path/path.dart' as p;

import '../local_history/identity_promotion_journal.dart';
import '../local_history/local_history_controller.dart';
import '../local_history/local_history_models.dart';
import 'recovery_persistence.dart';
import 'session_persistence.dart';
import 'workspace_service.dart';

typedef RestoredJournal = ({
  List<DocumentSessionEntry> tabs,
  List<LocalHistoryPathReconciliation> paths,
  List<LocalHistoryPendingSaveAs> saveAs,
});

/// Replays the Local History journal before any tabs are opened. The caller
/// owns recovery adoption, publication of the session, and workspace lifetime.
class SessionReconciler {
  const SessionReconciler(this._localHistory, this._service);

  final LocalHistoryController _localHistory;
  final WorkspaceService _service;

  /// A null result leaves the previous session untouched for a later startup.
  Future<RestoredJournal?> restoreJournal(
    WorkspaceSessionSnapshot? session,
  ) async {
    // The controller's initial refresh is intentionally asynchronous. Load
    // an authoritative snapshot before consuming any durable journal: an
    // early failure must leave the persisted workspace and its obligations
    // untouched for the next startup.
    if (!await _localHistory.refresh()) {
      return null;
    }
    if (session?.pendingLocalHistoryReconciliations.any(
          (operation) => _localHistory.operationOwnerIsLiveOtherProcess(
            operation.operationId,
          ),
        ) ??
        false) {
      // The owner is still publishing the matching recovery and workspace
      // paths. Do not consume, mirror, or rewrite its shared session. A
      // later startup can reconcile the journal after that owner retires.
      return null;
    }
    _localHistory.restoreRetiredPathReconciliationIds(
      session?.retiredLocalHistoryReconciliationIds ?? const <String>[],
    );
    _localHistory.restoreRetiredDurableWorkOwnerIds(
      session?.retiredLocalHistoryWorkOwnerIds ?? const <String>[],
    );
    if (!await _localHistory.restorePendingClearOperations(
      session?.pendingLocalHistoryClears ?? const <LocalHistoryPendingClear>[],
    )) {
      return null;
    }
    _localHistory.restorePendingSaveAsOperations(
      session?.pendingLocalHistorySaveAs ?? const <LocalHistoryPendingSaveAs>[],
    );
    final restoredSaveAsOperations = await _resolveSaveAsOperations(
      session?.pendingLocalHistorySaveAs ?? const <LocalHistoryPendingSaveAs>[],
    );
    _localHistory.restoreRetainedDetachedCaptures(
      session?.retainedLocalHistoryCaptures ??
          const <LocalHistoryRetainedCapture>[],
    );
    final restoredPathReconciliations = await _resolvePathReconciliations(
      session?.pendingLocalHistoryReconciliations ??
          const <LocalHistoryPathReconciliation>[],
      restoredSaveAsOperations,
    );
    await _localHistory.restorePendingPathReconciliations(
      restoredPathReconciliations,
    );
    // A committed Save As to a new filesystem path can have a committed
    // cleanup operation for a stale destination history owner. Publish that
    // identity-targeted cleanup before resolving the Save As destination;
    // otherwise the stale owner makes every startup reject the recovery.
    final originalSessionEntries =
        session?.tabs ?? const <DocumentSessionEntry>[];
    for (final operation in restoredSaveAsOperations) {
      await _localHistory.recoverCommittedSaveAs(
        operation,
        sourceRetainsUntitledLineage: _saveAsSourceRetainsUntitledLineage(
          operation,
          originalSessionEntries,
        ),
      );
    }
    final sessionEntries = _reconcileSessionEntries(
      originalSessionEntries,
      restoredPathReconciliations,
      restoredSaveAsOperations,
    );
    for (final association
        in session?.pendingLocalHistoryAssociations ??
            const <PendingLocalHistoryAssociation>[]) {
      _localHistory.restorePendingIdentityPromotion(
        LocalHistoryPendingIdentityPromotion(
          bufferId: association.bufferId,
          documentId: association.documentId,
          destinationPath: association.destinationPath,
          displayName: association.displayName,
          acceptedClearEpoch: association.acceptedClearEpoch,
          operationOwnerId: association.operationOwnerId,
        ),
      );
    }
    await _localHistory.flushPendingIdentityPromotions();
    await _localHistory.flushAll(const []);
    for (final entry in sessionEntries) {
      if (entry.localHistoryDocumentId case final documentId?) {
        _localHistory.restoreBufferDocumentIdentity(
          bufferId: entry.id,
          documentId: documentId,
          path: entry.filePath,
        );
      }
    }

    return (
      tabs: sessionEntries,
      paths: restoredPathReconciliations,
      saveAs: restoredSaveAsOperations,
    );
  }

  Future<
    ({
      List<DocumentSessionEntry> sessionEntries,
      List<DocumentRecoveryEntry> recoverEntries,
      String? persistedWorkspacePath,
    })
  >
  reconcileRecovery(
    WorkspaceSessionSnapshot? session,
    RestoredJournal journal,
    Iterable<DocumentRecoveryAdoption> recoveryAdoptions,
  ) async {
    final sessionEntries = _adoptSessionRecoveryOwnership(
      journal.tabs,
      recoveryAdoptions,
    );
    final restoredSaveAsOperations = _adoptSaveAsRecoveryOwnership(
      journal.saveAs,
      recoveryAdoptions,
    );
    final recoverEntries = await _reconcileRecoveryEntries(
      recoveryAdoptions,
      session?.tabs ?? const <DocumentSessionEntry>[],
      journal.paths,
      restoredSaveAsOperations,
    );
    var persistedWorkspacePath = _reconcileSessionPath(
      session?.workspacePath,
      journal.paths,
      operationIds:
          session?.workspaceLocalHistoryReconciliationIds.toSet() ?? const {},
    );
    for (final operation in restoredSaveAsOperations) {
      final destination = operation.destination.path;
      if (destination == null) continue;
      final activeEntry = session?.tabs
          .where((entry) => entry.id == session.activeBufferId)
          .firstOrNull;
      final sessionOwnsOperation =
          activeEntry?.pendingLocalHistorySaveAsOperationId ==
          operation.operationId;
      if ((persistedWorkspacePath == null && sessionOwnsOperation) ||
          (persistedWorkspacePath != null &&
              sessionOwnsOperation &&
              operation.source.path != null &&
              p.equals(persistedWorkspacePath, operation.source.path!))) {
        persistedWorkspacePath = destination;
      }
    }

    return (
      sessionEntries: sessionEntries,
      recoverEntries: recoverEntries,
      persistedWorkspacePath: persistedWorkspacePath,
    );
  }

  Future<List<LocalHistoryPathReconciliation>> _resolvePathReconciliations(
    Iterable<LocalHistoryPathReconciliation> reconciliations,
    Iterable<LocalHistoryPendingSaveAs> committedSaveAsOperations,
  ) async {
    final resolved = <LocalHistoryPathReconciliation>[];
    for (final reconciliation in reconciliations) {
      // A live owner may already have committed the shared-store mutation but
      // still be publishing newer editor recovery and workspace paths. Leave
      // its journal in the session merge until that owner acknowledges it;
      // consuming it here would retire the only durable relationship between
      // the old recovery path and the committed filesystem operation.
      if (_localHistory.operationOwnerIsLiveOtherProcess(
        reconciliation.operationId,
      )) {
        // Startup normally returns before reaching this point. Retain a
        // conservative guard in case ownership changes during restoration.
        continue;
      }
      if (reconciliation.phase ==
          LocalHistoryPathReconciliationPhase.committed) {
        resolved.add(reconciliation);
        continue;
      }
      if (reconciliation.phase ==
          LocalHistoryPathReconciliationPhase.prepared) {
        // The execution phase is persisted before the filesystem call, so a
        // prepared operation from a dead owner is known not to have started.
        // A different live BusyMark process may still be between its prepared
        // and executing session writes, so never tombstone that operation.
        if (_localHistory.operationOwnerIsDefinitelyDead(
          reconciliation.operationId,
        )) {
          await _localHistory.retirePreparedPathReconciliation(
            reconciliation.operationId,
          );
        } else {
          resolved.add(reconciliation);
        }
        continue;
      }
      try {
        final sourceExists = await _service.pathExists(
          reconciliation.sourcePath,
        );
        final commitEvidence = reconciliation.commitEvidenceOperationId;
        final committedBySaveAs =
            commitEvidence != null &&
            committedSaveAsOperations.any(
              (operation) => operation.operationId == commitEvidence,
            );
        final committed = switch (reconciliation.kind) {
          LocalHistoryPathReconciliationKind.deletion =>
            committedBySaveAs || !sourceExists,
          LocalHistoryPathReconciliationKind.remap =>
            !sourceExists &&
                await _service.pathExists(reconciliation.destinationPath!),
        };
        if (committed) {
          resolved.add(
            reconciliation.withPhase(
              LocalHistoryPathReconciliationPhase.committed,
            ),
          );
        } else {
          // Evidence is ambiguous, including same-path replacements and
          // recreated files. Retain the namespace block for recovery.
          resolved.add(reconciliation);
        }
      } on Object {
        resolved.add(reconciliation);
      }
    }
    return List.unmodifiable(resolved);
  }

  Future<List<LocalHistoryPendingSaveAs>> _resolveSaveAsOperations(
    Iterable<LocalHistoryPendingSaveAs> operations,
  ) async {
    final committed = <LocalHistoryPendingSaveAs>[];
    for (final operation in operations) {
      if (_localHistory.operationOwnerIsLiveOtherProcess(
        operation.operationId,
      )) {
        _localHistory.leavePendingSaveAsOwnedExternally(operation.operationId);
        continue;
      }
      if (operation.phase == LocalHistoryPathReconciliationPhase.prepared) {
        if (_localHistory.operationOwnerIsDefinitelyDead(
          operation.operationId,
        )) {
          await _localHistory.discardPendingSaveAsRecovery(
            operation.operationId,
          );
        }
        continue;
      }
      if (operation.phase == LocalHistoryPathReconciliationPhase.committed) {
        committed.add(operation);
        continue;
      }
      // `executing` is deliberately retained. The process persisted it before
      // entering the filesystem call, so neither equal nor different current
      // destination bytes prove whether the call committed. Guessing here can
      // steal another process's in-flight journal or publish a false fork.
    }
    return List.unmodifiable(committed);
  }

  String? _reconcileSessionPath(
    String? path,
    Iterable<LocalHistoryPathReconciliation> reconciliations, {
    String? documentId,
    String? ownerId,
    Set<String>? operationIds,
  }) {
    if (path == null) return null;
    var result = p.normalize(path);
    for (final reconciliation in reconciliations) {
      if (reconciliation.phase !=
          LocalHistoryPathReconciliationPhase.committed) {
        continue;
      }
      final appliesByOperation =
          operationIds?.contains(reconciliation.operationId) ?? false;
      final appliesByDocument =
          documentId != null && reconciliation.documentIds.contains(documentId);
      final appliesByOwner =
          ownerId != null && reconciliation.ownerIds.contains(ownerId);
      if ((operationIds != null || documentId != null || ownerId != null) &&
          !appliesByOperation &&
          !appliesByDocument &&
          !appliesByOwner) {
        continue;
      }
      switch (reconciliation.kind) {
        case LocalHistoryPathReconciliationKind.remap:
          if (p.equals(result, reconciliation.sourcePath)) {
            result = reconciliation.destinationPath!;
          } else if (p.isWithin(reconciliation.sourcePath, result)) {
            result = p.join(
              reconciliation.destinationPath!,
              p.relative(result, from: reconciliation.sourcePath),
            );
          }
        case LocalHistoryPathReconciliationKind.deletion:
          if (p.equals(result, reconciliation.sourcePath) ||
              reconciliation.recursive &&
                  p.isWithin(reconciliation.sourcePath, result)) {
            return null;
          }
      }
    }
    return result;
  }

  LocalHistoryPathReconciliation? _committedDeletion(
    String path,
    Iterable<LocalHistoryPathReconciliation> reconciliations, {
    String? documentId,
    String? ownerId,
    Set<String>? operationIds,
  }) => reconciliations
      .where(
        (reconciliation) =>
            reconciliation.phase ==
                LocalHistoryPathReconciliationPhase.committed &&
            reconciliation.kind ==
                LocalHistoryPathReconciliationKind.deletion &&
            ((operationIds?.contains(reconciliation.operationId) ?? false) ||
                documentId != null &&
                    reconciliation.documentIds.contains(documentId) ||
                ownerId != null && reconciliation.ownerIds.contains(ownerId)) &&
            (p.equals(path, reconciliation.sourcePath) ||
                reconciliation.recursive &&
                    p.isWithin(reconciliation.sourcePath, path)),
      )
      .lastOrNull;

  List<DocumentSessionEntry> _reconcileSessionEntries(
    Iterable<DocumentSessionEntry> entries,
    Iterable<LocalHistoryPathReconciliation> reconciliations,
    Iterable<LocalHistoryPendingSaveAs> saveAsOperations,
  ) {
    final original = entries.toList(growable: false);
    final saveAs = saveAsOperations.toList(growable: false);
    return List.unmodifiable([
      for (final entry in original)
        if (entry.filePath == null ||
            _reconcileSessionPath(
                  entry.filePath,
                  reconciliations,
                  documentId: entry.localHistoryDocumentId,
                  ownerId: entry.id,
                  operationIds: entry.localHistoryPathReconciliationIds.toSet(),
                ) !=
                null)
          (() {
            final operation = saveAs
                .where(
                  (operation) =>
                      operation.operationId ==
                      entry.pendingLocalHistorySaveAsOperationId,
                )
                .lastOrNull;
            final sourceKeepsUntitled =
                operation != null &&
                _saveAsSourceRetainsUntitledLineage(operation, original);
            return DocumentSessionEntry(
              id: entry.id,
              filePath:
                  (!sourceKeepsUntitled ? operation?.destination.path : null) ??
                  _reconcileSessionPath(
                    entry.filePath,
                    reconciliations,
                    documentId: entry.localHistoryDocumentId,
                    ownerId: entry.id,
                    operationIds: entry.localHistoryPathReconciliationIds
                        .toSet(),
                  ),
              untitledName: operation != null && !sourceKeepsUntitled
                  ? null
                  : entry.untitledName,
              editorState: entry.editorState,
              localHistoryDocumentId: entry.localHistoryDocumentId,
              pendingLocalHistorySaveAsOperationId: sourceKeepsUntitled
                  ? null
                  : entry.pendingLocalHistorySaveAsOperationId,
              localHistoryPathReconciliationIds:
                  entry.localHistoryPathReconciliationIds,
              recoveryOwnerId: entry.recoveryOwnerId,
              remoteNote: entry.remoteNote,
            );
          })(),
    ]);
  }

  bool _saveAsSourceRetainsUntitledLineage(
    LocalHistoryPendingSaveAs operation,
    Iterable<DocumentSessionEntry> entries,
  ) {
    final destinationPath = operation.destination.path;
    if (!operation.firstSaveLineageTransition ||
        !operation.source.untitled ||
        destinationPath == null) {
      return false;
    }
    final sourceEntry = entries
        .where(
          (entry) =>
              entry.id == operation.bufferId &&
              entry.pendingLocalHistorySaveAsOperationId ==
                  operation.operationId,
        )
        .firstOrNull;
    if (sourceEntry == null || sourceEntry.filePath != null) return false;
    return entries.any(
      (entry) =>
          !identical(entry, sourceEntry) &&
          entry.filePath != null &&
          p.equals(entry.filePath!, destinationPath),
    );
  }

  Future<List<DocumentRecoveryEntry>> _reconcileRecoveryEntries(
    Iterable<DocumentRecoveryAdoption> adoptions,
    Iterable<DocumentSessionEntry> originalSessionEntries,
    Iterable<LocalHistoryPathReconciliation> reconciliations,
    Iterable<LocalHistoryPendingSaveAs> saveAsOperations,
  ) async {
    final result = <DocumentRecoveryEntry>[];
    for (final adoption in adoptions) {
      final entry = adoption.entry;
      final sessionEntry = originalSessionEntries
          .where(
            (candidate) =>
                candidate.id == adoption.sourceId &&
                (candidate.recoveryOwnerId == null ||
                    adoption.sourceOwnerId == null ||
                    candidate.recoveryOwnerId == adoption.sourceOwnerId),
          )
          .firstOrNull;
      final operationIds =
          sessionEntry?.localHistoryPathReconciliationIds.toSet() ?? const {};
      var detachUncapturedDeletionRecovery = false;
      if (entry.filePath case final recoveryPath?) {
        final deletion = _committedDeletion(
          recoveryPath,
          reconciliations,
          documentId: sessionEntry?.localHistoryDocumentId,
          ownerId: adoption.sourceId,
          operationIds: operationIds,
        );
        if (deletion != null) {
          final sessionDocumentId = sessionEntry?.localHistoryDocumentId;
          final evidenceDocumentIds =
              sessionDocumentId != null &&
                  deletion.documentIds.contains(sessionDocumentId)
              ? <String>[sessionDocumentId]
              : <String>[
                  for (final target in deletion.targets)
                    if (p.equals(target.expectedPath, recoveryPath))
                      target.documentId,
                ];
          final safelyCaptured = await _localHistory.hasExactStoredRevision(
            documentIds: evidenceDocumentIds,
            source: entry.text,
            format: entry.format,
          );
          if (safelyCaptured) {
            // The exact recovery payload is already in the deleted lineage.
            continue;
          }
          // The filesystem deletion committed before this newer editor state
          // reached history. Preserve it as a detached recovery document so
          // startup cannot discard it or recreate a live owner at the deleted
          // pathname.
          detachUncapturedDeletionRecovery = true;
        }
      }
      var workspacePath = _reconcileRecoveryPath(
        entry.workspacePath,
        reconciliations,
        documentId: sessionEntry?.localHistoryDocumentId,
        ownerId: adoption.sourceId,
        operationIds: operationIds,
      );
      var filePath = _reconcileRecoveryPath(
        entry.filePath,
        reconciliations,
        documentId: sessionEntry?.localHistoryDocumentId,
        ownerId: adoption.sourceId,
        operationIds: operationIds,
      );
      var untitledName = entry.untitledName;
      var lastSavedText = entry.lastSavedText;
      var diskSnapshot = entry.diskSnapshot;
      if (detachUncapturedDeletionRecovery) {
        filePath = null;
        untitledName = entry.filePath == null
            ? entry.untitledName
            : '${p.basename(entry.filePath!)} (Recovered)';
        diskSnapshot = null;
      }
      final saveAs = saveAsOperations
          .where(
            (operation) =>
                operation.operationId ==
                    sessionEntry?.pendingLocalHistorySaveAsOperationId ||
                operation.recoveryOwnerId != null &&
                    operation.recoveryOwnerId == entry.ownerId &&
                    operation.bufferId == entry.id,
          )
          .lastOrNull;
      final destination = saveAs?.destination.path;
      final sourceKeepsUntitled =
          saveAs != null &&
          _saveAsSourceRetainsUntitledLineage(saveAs, originalSessionEntries);
      if (saveAs != null && destination != null && !sourceKeepsUntitled) {
        filePath = destination;
        workspacePath ??= destination;
        untitledName = null;
        lastSavedText = saveAs.destination.source;
        try {
          final bytes = await File(destination).readAsBytes();
          final disk = await _service.loadTextWithSnapshot(destination);
          final exactDestination = listEquals(
            bytes,
            saveAs.destination.format.encode(saveAs.destination.source),
          );
          if (exactDestination && entry.text == saveAs.destination.source) {
            // The committed Save As made this formerly dirty/untitled entry
            // clean. Let the reconciled session tab load B normally.
            continue;
          }
          diskSnapshot = exactDestination ? disk.snapshot : null;
        } on Object {
          diskSnapshot = null;
        }
      }
      result.add(
        DocumentRecoveryEntry(
          id: entry.id,
          workspacePath: workspacePath,
          filePath: filePath,
          untitledName: untitledName,
          text: entry.text,
          lastSavedText: lastSavedText,
          diskSnapshot: diskSnapshot,
          format: entry.format,
          editorState: entry.editorState,
          revision: entry.revision,
          ownerId: entry.ownerId,
        ),
      );
    }
    return List.unmodifiable(result);
  }

  List<DocumentSessionEntry> _adoptSessionRecoveryOwnership(
    Iterable<DocumentSessionEntry> entries,
    Iterable<DocumentRecoveryAdoption> adoptions,
  ) => List.unmodifiable([
    for (final entry in entries)
      if (adoptions
              .where(
                (adoption) =>
                    adoption.sourceId == entry.id &&
                    (entry.recoveryOwnerId == null ||
                        adoption.sourceOwnerId == entry.recoveryOwnerId),
              )
              .firstOrNull
          case final adoption?)
        DocumentSessionEntry(
          id: adoption.entry.id,
          filePath: entry.filePath,
          untitledName: entry.untitledName,
          editorState: entry.editorState,
          localHistoryDocumentId: entry.localHistoryDocumentId,
          pendingLocalHistorySaveAsOperationId:
              entry.pendingLocalHistorySaveAsOperationId,
          localHistoryPathReconciliationIds:
              entry.localHistoryPathReconciliationIds,
          recoveryOwnerId: adoption.entry.ownerId,
          remoteNote: entry.remoteNote,
        )
      else
        entry,
  ]);

  List<LocalHistoryPendingSaveAs> _adoptSaveAsRecoveryOwnership(
    Iterable<LocalHistoryPendingSaveAs> operations,
    Iterable<DocumentRecoveryAdoption> adoptions,
  ) => List.unmodifiable([
    for (final operation in operations)
      if (adoptions
              .where(
                (adoption) =>
                    adoption.sourceId == operation.bufferId &&
                    operation.recoveryOwnerId != null &&
                    adoption.sourceOwnerId == operation.recoveryOwnerId,
              )
              .firstOrNull
          case final adoption?)
        operation.withRecoveryIdentity(
          recoveryOwnerId: adoption.entry.ownerId!,
          bufferId: adoption.entry.id,
        )
      else
        operation,
  ]);

  String? _reconcileRecoveryPath(
    String? path,
    Iterable<LocalHistoryPathReconciliation> reconciliations, {
    String? documentId,
    String? ownerId,
    Set<String>? operationIds,
  }) {
    if (path == null) return null;
    var result = p.normalize(path);
    for (final reconciliation in reconciliations) {
      if (reconciliation.phase !=
              LocalHistoryPathReconciliationPhase.committed ||
          reconciliation.kind != LocalHistoryPathReconciliationKind.remap ||
          !((operationIds?.contains(reconciliation.operationId) ?? false) ||
              documentId != null &&
                  reconciliation.documentIds.contains(documentId) ||
              ownerId != null && reconciliation.ownerIds.contains(ownerId))) {
        continue;
      }
      if (p.equals(result, reconciliation.sourcePath)) {
        result = reconciliation.destinationPath!;
      } else if (p.isWithin(reconciliation.sourcePath, result)) {
        result = p.join(
          reconciliation.destinationPath!,
          p.relative(result, from: reconciliation.sourcePath),
        );
      }
    }
    return result;
  }
}
