import 'history_journal_changes.dart';
import 'history_work_queue.dart';
import 'local_history_models.dart';
import 'local_history_store.dart';

/// Tracks replacement epochs from admission through durable retirement.
/// Captures accepted during a clear belong to the newest applicable epoch.
final class HistoryClearJournal {
  HistoryClearJournal(this._changes, {required Set<String> retiredOwners})
    : _retired = retiredOwners;

  final HistoryJournalChanges _changes;
  final Set<String> _retired;
  late final _pending = JournalMap<LocalHistoryPendingClear>(
    (_) => _changes.changed(),
  );

  bool get hasPending => _pending.isNotEmpty;
  List<LocalHistoryPendingClear> get snapshot =>
      List.unmodifiable(_pending.values);

  void reset() => _pending.clear();

  String? pendingEpoch(String? documentId) => _pending.values
      .where(
        (operation) => operation.clearAll || operation.documentId == documentId,
      )
      .lastOrNull
      ?.operationId;

  void restore(Iterable<LocalHistoryPendingClear> operations) {
    for (final operation in operations) {
      if (!_retired.contains(operation.operationId)) {
        _pending[operation.operationId] = operation;
      }
    }
  }

  Future<void> execute(
    LocalHistoryPendingClear operation, {
    required LocalHistoryStore store,
    required Iterable<String> owners,
    required Future<void> Function(String, Future<void> Function()) enqueue,
  }) async {
    _pending[operation.operationId] = operation;
    // Install every reservation before the first durable await. A capture
    // in the replacement epoch must wait until the store knows that epoch.
    await withHistoryBarrier(owners, enqueue: enqueue, () async {
      await _changes.persist(force: true);
      await applyOnce(store, operation);
    });
    await retire(operation);
  }

  /// Replay uses the same ID as the live clear. The store can acknowledge an
  /// already applied operation without deleting newer revisions.
  Future<void> applyOnce(
    LocalHistoryStore store,
    LocalHistoryPendingClear operation,
  ) {
    final id = operation.operationId;
    final document = operation.documentId;
    return document == null
        ? store.clearAllOnce(operationId: id)
        : store.clearDocumentOnce(operationId: id, documentId: document);
  }

  Future<void> retire(LocalHistoryPendingClear operation) async {
    _pending.remove(operation.operationId);
    _retired.add(operation.operationId);
    await _changes.persist(force: true);
  }
}
