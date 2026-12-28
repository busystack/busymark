import '../core/atomic_file_exceptions.dart';
import '../core/save_destination.dart';
import '../document/workspace_file_snapshot.dart';
import 'workspace_service.dart';

/// The subset of staged path deletion needed to clear a vacant destination's
/// previous history when a new file is published there.
typedef StageSaveAsCreation =
    Future<WorkspaceFileSnapshot> Function({
      required String path,
      required bool recursive,
      required Future<WorkspaceFileSnapshot> Function() filesystemOperation,
      required bool Function(WorkspaceFileSnapshot) didCommit,
      required Future<bool> Function() committedAfterError,
      required String? commitEvidenceOperationId,
      required void Function(String?) onOperationStaged,
    });

/// Tracks one disk publication independently of editor and journal completion.
/// The caller must be able to see the commit even if reloading the file fails.
final class SaveAsPublication {
  SaveAsPublication({
    required this.operationId,
    required this.commitHistory,
    required this.commitSession,
  });

  final String? operationId;
  final Future<bool> Function(String) commitHistory;
  final Future<bool> Function(String) commitSession;

  bool _published = false;
  bool _historyCommitted = false;
  String? _cleanupOperationId;

  bool get published => _published;
  bool get historyCommitted => _historyCommitted;
  String? get cleanupOperationId => _cleanupOperationId;

  Future<void> _onPublished() async {
    _published = true;
    await recordCommit();
  }

  Future<bool> recordCommit() async {
    final id = operationId;
    if (!_published || id == null) return false;
    if (_historyCommitted) return true;
    try {
      _historyCommitted = await commitHistory(id);
      if (_historyCommitted) return true;
    } on Object {
      // The session journal is an independent fallback if the live history
      // owner has gone away or could not persist its commit.
    }
    _historyCommitted = await commitSession(id);
    return _historyCommitted;
  }

  Future<WorkspaceFileSnapshot> write({
    required WorkspaceService service,
    required StageSaveAsCreation stageCreation,
    required String path,
    required String text,
    required bool overwriteExisting,
    required WorkspaceFileSnapshot? protectedDestinationSnapshot,
    required SaveDestination? authorization,
    required bool Function() stillCurrent,
  }) async {
    WorkspaceFileSnapshot savedSnapshot;
    try {
      if (overwriteExisting) {
        final expected = protectedDestinationSnapshot;
        if (expected == null) throw AtomicFileChangedException(path);
        savedSnapshot = authorization == null
            ? await service.saveTextReplacingPathIfUnchanged(
                path,
                text,
                expectedSnapshot: expected,
                onPublished: _onPublished,
              )
            : await service.saveFormattedTextReplacingPath(
                path,
                text,
                expectedSnapshot: expected,
                authorization: authorization,
                stillCurrent: stillCurrent,
                onPublished: _onPublished,
              );
      } else {
        savedSnapshot = await stageCreation(
          path: path,
          recursive: false,
          filesystemOperation: () => authorization == null
              ? service.saveNewText(path, text, onPublished: _onPublished)
              : service.saveNewFormattedText(
                  path,
                  text,
                  authorization: authorization,
                  stillCurrent: stillCurrent,
                  onPublished: _onPublished,
                ),
          didCommit: (_) => true,
          committedAfterError: () async => _published,
          commitEvidenceOperationId: operationId,
          onOperationStaged: (value) => _cleanupOperationId = value,
        );
      }
    } on Object {
      if (!_published) rethrow;
      // The atomic file publication is the Save As commit boundary. A
      // failing journal callback or trailing stat must not leave the editor
      // bound to the old path. Reload the file and retain the journal for retry.
      savedSnapshot = (await service.loadTextWithSnapshot(path)).snapshot;
    }
    _published = true;
    return savedSnapshot;
  }
}
