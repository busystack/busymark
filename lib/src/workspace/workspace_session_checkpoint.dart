import '../local_history/local_history_controller.dart';
import 'session_persistence.dart';
import '../document/workspace_model.dart';

/// Capture pending operations when a flush is admitted to the write queue.
/// Document identities and recovery ownership are resolved at publication.
WorkspaceSessionSnapshot captureSessionJournal(
  LocalHistoryController history,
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
  required Map<String, String> recoveryOwners,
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
            : recoveryOwners[buffer.id] ?? ownerId,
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
