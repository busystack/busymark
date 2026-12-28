import 'history_journal_changes.dart';
import 'history_path_journal.dart';
import 'local_history_models.dart';

/// Owns both sides of a Save As until the controller installs their captures.
/// External operations stay in checkpoints but cannot be executed locally.
final class SaveAsJournal {
  SaveAsJournal(this._changes, {required Set<String> retiredOwners})
    : _retired = retiredOwners;

  final HistoryJournalChanges _changes;
  final Set<String> _retired;
  late final _pending = JournalMap<LocalHistoryPendingSaveAs>(
    (_) => _changes.changed(),
  );
  late final _external = JournalMap<LocalHistoryPendingSaveAs>(
    (_) => _changes.changed(),
  );

  bool get hasPending => _pending.isNotEmpty;
  LocalHistoryPendingSaveAs? lookup(String? id) => _pending[id];

  List<LocalHistoryPendingSaveAs> get snapshot =>
      List.unmodifiable([..._pending.values, ..._external.values]);

  void reset() {
    _pending.clear();
    _external.clear();
  }

  void restore(Iterable<LocalHistoryPendingSaveAs> operations) =>
      _changes.restore(() {
        for (final operation in operations) {
          final id = operation.operationId;
          if (_retired.contains(id)) continue;
          final prior = _pending[id];
          if (prior == null || operation.phase.index >= prior.phase.index) {
            _pending[id] = operation;
          }
        }
      });

  void transferToExternalOwner(String id) {
    final operation = _pending.remove(id);
    if (operation != null) _external[id] = operation;
  }

  LocalHistoryPendingSaveAs? interrupted(String bufferId, String? binding) =>
      _pending.values
          .where(
            (operation) =>
                operation.bufferId == bufferId &&
                operation.phase ==
                    LocalHistoryPathReconciliationPhase.executing &&
                (operation.sourceDocumentId == null ||
                    operation.sourceDocumentId == binding),
          )
          .firstOrNull;

  void checkAvailable({
    required String bufferId,
    required String? sourcePath,
    required String? destinationPath,
    required String? sourceDocumentId,
    required bool Function(String) isDefinitelyDead,
  }) {
    final prior = _pending.values
        .where(
          (operation) =>
              operation.bufferId == bufferId &&
              sameHistoryPath(operation.source.path, sourcePath) &&
              sameHistoryPath(operation.destination.path, destinationPath) &&
              operation.sourceDocumentId == sourceDocumentId,
        )
        .firstOrNull;
    if (prior != null) {
      if (prior.phase == LocalHistoryPathReconciliationPhase.executing &&
          isDefinitelyDead(prior.operationId)) {
        retire(prior.operationId);
      } else {
        throw const LocalHistoryStorageException(
          'A Local History Save As reconciliation is still pending.',
        );
      }
    }
  }

  Future<void> stage(LocalHistoryPendingSaveAs operation) async {
    final id = operation.operationId;
    _pending[id] = operation;
    try {
      await _changes.persist(force: true);
    } on Object {
      _pending.remove(id);
      rethrow;
    }
  }

  Future<bool> begin(String? operationId) async {
    final operation = _pending[operationId];
    if (operation == null) return false;
    final executing = operation.withPhase(
      LocalHistoryPathReconciliationPhase.executing,
    );
    _pending[operation.operationId] = executing;
    try {
      await _changes.persist(force: true);
    } on Object {
      if (identical(_pending[operation.operationId], executing)) {
        _pending[operation.operationId] = operation;
      }
      rethrow;
    }
    return identical(_pending[operation.operationId], executing);
  }

  Future<bool> commit(String? operationId) async {
    final operation = _pending[operationId];
    if (operation == null) return false;
    _pending[operation.operationId] = operation.withPhase(
      LocalHistoryPathReconciliationPhase.committed,
    );
    final persisted = await _changes.persist(force: true);
    final current = _pending[operation.operationId];
    return persisted &&
        current?.phase == LocalHistoryPathReconciliationPhase.committed &&
        (current!.firstSaveLineageTransition ||
            !current.historyCancelled &&
                (current.recordSourceHistory ||
                    current.recordDestinationHistory));
  }

  bool retire(String id) {
    if (_pending.remove(id) == null) return false;
    _retired.add(id);
    return true;
  }

  /// Return true when the caller must checkpoint and re-read the operation
  /// before it can assign any detached recovery owners.
  bool narrowForRecovery(
    LocalHistoryPendingSaveAs operation,
    LocalHistoryPolicy policy,
  ) {
    final destinationPath = operation.destination.path;
    if (operation.firstSaveLineageTransition &&
        destinationPath != null &&
        policy.excludes(destinationPath)) {
      final narrowed = operation
          .withRecordedSides(
            source: operation.recordSourceHistory,
            destination: false,
          )
          .withoutFirstSaveLineageTransition();
      _pending[operation.operationId] = narrowed;
      return true;
    }
    if (!operation.firstSaveLineageTransition &&
        (operation.historyCancelled ||
            !operation.recordSourceHistory &&
                !operation.recordDestinationHistory)) {
      return retire(operation.operationId);
    }
    return false;
  }

  void clearDocument(String documentId, Set<String> currentDocumentPaths) {
    for (final entry in _external.entries.toList()) {
      final operation = entry.value;
      final narrowed = operation.afterDocumentClear(
        documentId,
        currentDocumentPaths,
      );
      if (narrowed == null) continue;
      if (!narrowed.firstSaveLineageTransition &&
          !narrowed.recordSourceHistory &&
          !narrowed.recordDestinationHistory) {
        _external.remove(entry.key);
        _retired.add(entry.key);
      } else {
        _external[entry.key] = narrowed;
      }
    }
    _pending.updateAll(
      (_, operation) =>
          operation.afterDocumentClear(documentId, currentDocumentPaths) ??
          operation,
    );
  }

  void clearAll() {
    _retired.addAll(_external.keys);
    _external.clear();
    _pending.updateAll(
      (_, operation) => operation.cancelHistory(cancelLineageTransition: true),
    );
  }

  void cancelRecording() {
    _pending.updateAll((_, operation) => operation.cancelHistory());
  }

  void applyExclusions(LocalHistoryPolicy policy) {
    _pending.updateAll((_, operation) {
      final destinationAllowed = !policy.excludes(operation.destination.path);
      final narrowed = operation.withRecordedSides(
        source: !policy.excludes(operation.source.path),
        destination: destinationAllowed,
      );
      return destinationAllowed
          ? narrowed
          : narrowed.withoutFirstSaveLineageTransition();
    });
  }
}
