import '../document/document_buffer.dart';
import '../document/workspace_model.dart';
import '../local_history/history_journal_snapshot.dart';
import 'recovery_persistence.dart';
import 'session_persistence.dart';

/// Capture pending operations when a flush is admitted to the write queue.
/// Document identities and recovery ownership are resolved at publication.
WorkspaceSessionSnapshot captureSessionJournal(
  HistoryJournalSnapshot history,
) => WorkspaceSessionSnapshot(
  workspacePath: null,
  tabs: const [],
  activeBufferId: null,
  pendingLocalHistoryAssociations: [
    for (final promotion in history.pendingIdentityPromotions)
      PendingLocalHistoryAssociation(
        bufferId: promotion.bufferId,
        documentId: promotion.documentId,
        destinationPath: promotion.destinationPath,
        displayName: promotion.displayName,
        acceptedClearEpoch: promotion.acceptedClearEpoch,
        operationOwnerId: promotion.operationOwnerId,
      ),
  ],
  pendingLocalHistoryReconciliations: history.pendingPathReconciliations,
  retiredLocalHistoryReconciliationIds: history.retiredPathReconciliationIds,
  retiredLocalHistoryWorkOwnerIds: history.retiredDurableWorkOwnerIds,
  pendingLocalHistoryClears: history.pendingClearOperations,
  pendingLocalHistorySaveAs: history.pendingSaveAsOperations,
  retainedLocalHistoryCaptures: history.retainedDetachedCaptures,
);

String? sessionWorkspacePath(WorkspaceState snapshot) =>
    switch (snapshot.workspace?.kind) {
      null ||
      WorkspaceKind.untitledMarkdown ||
      WorkspaceKind.nextcloudNotes => null,
      WorkspaceKind.singleMarkdown =>
        snapshot.documentBuffers
            .map((buffer) => buffer.filePath)
            .whereType<String>()
            .firstOrNull,
      WorkspaceKind.markdownFolder ||
      WorkspaceKind.writersideModule => snapshot.workspace!.rootPath,
    };

WorkspaceSessionSnapshot buildDocumentSession(
  WorkspaceState snapshot, {
  required String? workspacePath,
  required WorkspaceSessionSnapshot journal,
  required String? Function(String) documentIdForBuffer,
  required Map<String, ({String operationId, String workspaceId})>
  saveAsBindings,
  required String? Function(DocumentBuffer) recoveryOwner,
  required String ownerId,
}) {
  final workspace = snapshot.workspace!;
  final tabs = <DocumentSessionEntry>[];
  final included = <String>{};
  for (final buffer in snapshot.documentBuffers) {
    final documentId = documentIdForBuffer(buffer.id);
    final binding = saveAsBindings[buffer.id];
    final ids = [
      for (final operation in journal.pendingLocalHistoryReconciliations)
        if (operation.operationId.isNotEmpty &&
            (operation.ownerIds.contains(buffer.id) ||
                documentId != null &&
                    operation.documentIds.contains(documentId)))
          operation.operationId,
    ];
    included.addAll(ids);
    tabs.add(
      DocumentSessionEntry(
        id: buffer.id,
        filePath: buffer.filePath,
        untitledName: buffer.untitledName,
        editorState: buffer.editorState,
        localHistoryDocumentId: documentId,
        pendingLocalHistorySaveAsOperationId:
            binding?.workspaceId == workspace.id ? binding!.operationId : null,
        localHistoryPathReconciliationIds: ids,
        recoveryOwnerId: buffer.isRemote
            ? null
            : recoveryOwner(buffer) ?? ownerId,
        remoteNote: buffer.remoteNote,
      ),
    );
  }
  return journal.withWorkspace(
    workspacePath: workspacePath,
    nextcloudAccountId: workspace.nextcloudAccountId,
    activeBufferId: snapshot.activeBufferId,
    workspaceLocalHistoryReconciliationIds: [
      for (final operation in journal.pendingLocalHistoryReconciliations)
        if (included.contains(operation.operationId)) operation.operationId,
    ],
    tabs: tabs,
  );
}

/// Owns the recovery/session write order and the bindings carried from one
/// checkpoint to the next. The write scheduler serializes calls to persist.
final class WorkspaceCheckpoints {
  WorkspaceCheckpoints({
    required DocumentRecoveryStore recovery,
    required DocumentSessionStore sessions,
    required this.documentIdForBuffer,
    required this.captureHistory,
  }) : _recoveryStore = recovery,
       _sessionStore = sessions,
       startup = recovery.beginRun();

  final DocumentRecoveryStore _recoveryStore;
  final DocumentSessionStore _sessionStore;
  final String? Function(String) documentIdForBuffer;
  final Future<RecoverySnapshot> startup;
  final HistoryJournalSnapshot Function() captureHistory;

  // A close and reopen can reuse a buffer ID during an outstanding write.
  // A recovery adoption belongs only to the original document opening.
  final _owners = Expando<String>();
  final _saveAsSessionBindings =
      <String, ({String operationId, String workspaceId})>{};

  // Until the session becomes live, its adopted drafts are provisional.
  // A competing workspace must release them before replacing this window's
  // recovery file. All adoption and persistence I/O runs on the write queue.
  List<DocumentRecoveryAdoption> _provisional = const [];

  Future<void> releaseUnpublished() async {
    if (_provisional.isEmpty) return;
    await _recoveryStore.releaseAdoptions(_provisional);
    _provisional = const [];
  }

  void restoreOwners(
    Iterable<DocumentSessionEntry> tabs,
    Iterable<DocumentBuffer> buffers,
  ) {
    _provisional = const [];
    final byId = {for (final buffer in buffers) buffer.id: buffer};
    for (final tab in tabs) {
      final buffer = byId[tab.id];
      if (buffer != null) _owners[buffer.opening] = tab.recoveryOwnerId;
    }
  }

  WorkspaceSessionSnapshot captureJournal() =>
      captureSessionJournal(captureHistory());

  Future<void> markCleanIfSettled() async {
    await _sessionStore.runIfNoPendingLocalHistoryWork(
      _recoveryStore.markCleanShutdown,
    );
  }

  void bindSaveAs(
    String bufferId, {
    required String operationId,
    required String workspaceId,
  }) {
    _saveAsSessionBindings[bufferId] = (
      operationId: operationId,
      workspaceId: workspaceId,
    );
  }

  bool releaseSaveAs(String bufferId, String? operationId) {
    if (operationId == null ||
        _saveAsSessionBindings[bufferId]?.operationId != operationId) {
      return false;
    }
    _saveAsSessionBindings.remove(bufferId);
    return true;
  }

  Future<List<DocumentRecoveryAdoption>> adopt(
    RecoverySnapshot recovery,
    WorkspaceSessionSnapshot? session,
  ) async {
    // Prefer a matching session owner when two crashed windows had the same
    // buffer ID. Never take a live process's recovery.
    final anyOwner = <String>{};
    final specificOwners = <(String, String?)>{};
    for (final tab in session?.tabs ?? const <DocumentSessionEntry>[]) {
      if (tab.recoveryOwnerId == null) {
        anyOwner.add(tab.id);
      } else {
        specificOwners.add((tab.id, tab.recoveryOwnerId));
      }
    }
    final preferred = <DocumentRecoveryEntry>[];
    final others = <DocumentRecoveryEntry>[];
    for (final entry in recovery.entries) {
      if (_recoveryStore.ownerIsLiveOtherProcess(entry.ownerId)) continue;
      final owned =
          anyOwner.contains(entry.id) ||
          specificOwners.contains((entry.id, entry.ownerId));
      (owned ? preferred : others).add(entry);
    }
    _provisional = await _recoveryStore.adoptEntries([...preferred, ...others]);
    return _provisional;
  }

  Future<void> persistRestoredJournal(
    WorkspaceSessionSnapshot original, {
    required String? workspacePath,
    required List<DocumentSessionEntry> tabs,
    required List<DocumentRecoveryEntry> recoveryEntries,
    bool persistRecovery = true,
  }) async {
    // Publish reconciled recovery paths before retiring the journal that made
    // them authoritative. A crash can replay an old journal over new paths;
    // it cannot reconstruct new paths after the only journal is retired.
    if (persistRecovery) {
      await _recoveryStore.writeEntries(recoveryEntries);
    }
    await _sessionStore.save(
      captureJournal().withWorkspace(
        workspacePath: workspacePath,
        nextcloudAccountId: original.nextcloudAccountId,
        tabs: tabs,
        activeBufferId: original.activeBufferId,
        workspaceLocalHistoryReconciliationIds:
            original.workspaceLocalHistoryReconciliationIds,
      ),
    );
  }

  Future<void> persist(
    WorkspaceState snapshot,
    WorkspaceSessionSnapshot journal, {
    required Future<void> Function(WorkspaceState) persistRemote,
  }) async {
    await startup;
    await releaseUnpublished();
    final workspace = snapshot.workspace;
    if (workspace == null) {
      await _recoveryStore.writeEntries(const []);
      if (journal.hasJournal) {
        await _sessionStore.save(journal);
      } else {
        await _sessionStore.clear();
      }
      return;
    }
    final workspacePath = sessionWorkspacePath(snapshot);
    await persistRemote(snapshot);
    // Recovery content is the data side of the session transaction. Publish
    // it before a session can retire a Save As/path journal; after a crash an
    // older session may safely coexist with newer recovery, while the reverse
    // ordering could resurrect stale untitled/source content with no journal.
    final recoverable = snapshot.documentBuffers
        .where(
          (buffer) => !buffer.isRemote && (buffer.isDirty || buffer.isUntitled),
        )
        .toList(growable: false);
    final entries = [
      for (final buffer in recoverable)
        DocumentRecoveryEntry.fromBuffer(
          buffer,
          workspacePath: workspacePath,
          ownerId: _recoveryStore.ownerId,
        ),
    ];
    await _recoveryStore.writeEntries(entries);
    for (final buffer in recoverable) {
      _owners[buffer.opening] = _recoveryStore.ownerId;
    }
    await _sessionStore.save(
      buildDocumentSession(
        snapshot,
        workspacePath: workspacePath,
        journal: journal,
        documentIdForBuffer: documentIdForBuffer,
        saveAsBindings: _saveAsSessionBindings,
        recoveryOwner: (buffer) => _owners[buffer.opening],
        ownerId: _recoveryStore.ownerId,
      ),
    );
  }
}
