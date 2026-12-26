import 'dart:collection';

import 'package:path/path.dart' as p;

import '../core/path_utils.dart' show remapMovedPath;
import 'history_journal_changes.dart';
import 'local_history_models.dart';
import 'local_history_state.dart';

/// Ordered intents and tombstones for the workspace recovery journal.
/// The controller owns I/O, durability and notifications. This class decides
/// which intents survive a clear and which can safely advance together.
final class HistoryPathJournal {
  HistoryPathJournal({void Function()? onChanged}) : _onChanged = onChanged;

  final void Function()? _onChanged;
  final _pending = <HistoryPathOperation>[];
  final _retired = <String>{};
  late final pending = UnmodifiableListView(_pending);

  List<LocalHistoryPathReconciliation> get reconciliations =>
      List.unmodifiable(_pending.map((operation) => operation.reconciliation));

  List<String> get retiredIds => List.unmodifiable(_retired.toList()..sort());

  void dispose() {
    for (final operation in _pending) {
      operation._onChanged = null;
    }
    _pending.clear();
    _retired.clear();
  }

  void restoreRetired(Iterable<String> ids) => ids.forEach(retire);

  HistoryPathOperation? find(String id) =>
      _pending.where((operation) => operation.operationId == id).firstOrNull;

  HistoryPathOperation? restore(LocalHistoryPathReconciliation entry) {
    final id = entry.operationId;
    if (id.isNotEmpty) {
      if (_retired.contains(id)) return null;
      // The session store retires by durable ID. Equal paths and targets can
      // belong to independent operations from different windows.
      final prior = find(id);
      if (prior != null) {
        if (entry.phase.index <= prior.phase.index) return null;
        final advanced = HistoryPathOperation.fromReconciliation(entry);
        prior._onChanged = null;
        advanced._onChanged = _onChanged;
        _pending[_pending.indexOf(prior)] = advanced;
        _onChanged?.call();
        return advanced;
      }
    } else if (_pending.any((op) => op.matchesLegacy(entry))) {
      return null;
    }
    final operation = HistoryPathOperation.fromReconciliation(entry);
    add(operation);
    return operation;
  }

  void add(HistoryPathOperation operation) {
    operation._onChanged = _onChanged;
    _pending.add(operation);
    _onChanged?.call();
  }

  void _retire(HistoryPathOperation operation) {
    operation._onChanged = null;
    if (operation.operationId.isNotEmpty) _retired.add(operation.operationId);
    _onChanged?.call();
  }

  bool complete(HistoryPathOperation operation) {
    if (!_pending.remove(operation)) return false;
    _retire(operation);
    return true;
  }

  bool cancelPrepared(String id) {
    final operation = find(id);
    return operation != null &&
        operation.phase == LocalHistoryPathReconciliationPhase.prepared &&
        complete(operation);
  }

  void clearDocument(
    String id,
    Set<String> clearedOwners,
    bool Function(String) hasRetainedWork,
  ) {
    _pending.removeWhere((operation) {
      operation.targets.remove(id);
      operation
        ..retryable = true
        ..errorDetail = null;
      if (operation.needsOutcome) return false;
      operation.affectedOwners.removeAll(clearedOwners);
      if (operation.targets.isNotEmpty ||
          !operation.committed &&
              operation.affectedOwners.any(hasRetainedWork)) {
        return false;
      }
      _retire(operation);
      return true;
    });
  }

  void clearHistory() {
    _pending.removeWhere((operation) {
      if (!operation.needsOutcome) {
        _retire(operation);
        return true;
      }
      operation.targets.clear();
      operation
        ..retryable = true
        ..errorDetail = null;
      return false;
    });
  }

  /// Walk backwards to include the transitive prerequisites. Return them in
  /// journal order and recheck eligibility after every asynchronous write.
  List<HistoryPathOperation> candidates(HistoryPathScope? requiredBy) {
    if (requiredBy == null) return List.of(_pending);
    final scopes = [requiredBy];
    final required = <HistoryPathOperation>[];
    for (final operation in _pending.reversed) {
      if (operation.settled) continue;
      final scope = operation.scope;
      if (scopes.any(scope.conflictsWith)) {
        required.add(operation);
        scopes.add(scope);
      }
    }
    return required.reversed.toList(growable: false);
  }

  bool canApply(HistoryPathOperation operation, {required bool automatic}) {
    if (!operation.committed ||
        automatic && !operation.retryable ||
        operation.settled && operation.needsOutcome) {
      return false;
    }
    final index = _pending.indexOf(operation);
    if (index < 0) return false;
    final scope = operation.scope;
    return !_pending
        .take(index)
        .any((prior) => !prior.settled && prior.scope.conflictsWith(scope));
  }

  bool get hasRetryableWork => _pending.any(
    (operation) => !operation.settled && canApply(operation, automatic: true),
  );

  bool blocksOwner(String owner, Set<String> retainedPaths) {
    var blocked = false;
    for (final operation in _pending) {
      if (operation.applied) continue;
      if (operation.affectedOwners.contains(owner) ||
          retainedPaths.any(operation.blocksPath)) {
        operation.affectedOwners.add(owner);
        blocked = true;
      }
    }
    return blocked;
  }

  List<LocalHistoryPathTarget> projectedTargets(
    String path,
    Iterable<LocalHistoryPathTarget> stored, {
    required bool recursive,
  }) {
    final normalized = p.normalize(path);
    final candidates = <String, LocalHistoryPathTarget>{
      for (final target in stored) target.documentId: target,
      for (final operation in _pending)
        for (final target in operation.targets.values)
          target.documentId: target,
    };
    final result = <String, LocalHistoryPathTarget>{};
    for (final target in candidates.values) {
      var projectedPath = target.expectedPath;
      var projectedDeleted = false;
      for (final operation in _pending) {
        if (!operation.targets.containsKey(target.documentId)) continue;
        switch (operation) {
          case HistoryPathRemap():
            projectedPath =
                remapMovedPath(
                  projectedPath,
                  operation.sourcePath,
                  operation.destinationPath,
                ) ??
                projectedPath;
          case HistoryPathDeletion():
            if (operation.blocksPath(projectedPath)) projectedDeleted = true;
        }
      }
      if (!projectedDeleted &&
          (p.equals(projectedPath, normalized) ||
              recursive && p.isWithin(normalized, projectedPath))) {
        result[target.documentId] = target.atPath(projectedPath);
      }
    }
    return List.unmodifiable(result.values);
  }

  void addIfNeeded(HistoryPathOperation operation) {
    if (operation.targets.isNotEmpty || operation.affectedOwners.isNotEmpty) {
      add(operation);
    }
  }

  void retire(String operationId) {
    if (operationId.isNotEmpty && _retired.add(operationId)) _onChanged?.call();
  }

  void rebaseAfter(
    HistoryPathOperation committed,
    LocalHistorySnapshot snapshot,
  ) {
    final index = _pending.indexOf(committed);
    if (index < 0 || index + 1 >= _pending.length) return;
    final documents = {
      for (final document in snapshot.documents) document.id: document,
    };
    for (final operation in _pending.skip(index + 1)) {
      for (final documentId in committed.documentIds) {
        final target = operation.targets[documentId];
        final document = documents[documentId];
        if (target == null ||
            document == null ||
            document.deleted ||
            document.currentPath == null ||
            !p.equals(document.currentPath!, target.expectedPath)) {
          continue;
        }
        operation.targets[documentId] = LocalHistoryPathTarget(
          documentId: documentId,
          expectedPath: target.expectedPath,
          versionToken: localHistoryDocumentVersionToken(
            document,
            snapshot.revisions,
          ),
        );
      }
    }
  }
}

/// The namespaces reserved by a reconciliation and the stable identities it
/// can change. Remaps always include descendants, regardless of the serialized
/// `recursive` flag (which is only used by deletions).
class HistoryPathScope {
  HistoryPathScope({
    required LocalHistoryPathReconciliationKind kind,
    required String sourcePath,
    String? destinationPath,
    required bool recursive,
    Iterable<LocalHistoryPathTarget> targets = const [],
    Set<String> documentIds = const {},
    this.ownerIds = const {},
  }) : documentIds = {
         ...documentIds,
         for (final target in targets) target.documentId,
       },
       namespaces = [
         (
           path: p.normalize(sourcePath),
           recursive:
               kind == LocalHistoryPathReconciliationKind.remap || recursive,
         ),
         if (destinationPath != null)
           (
             path: p.normalize(destinationPath),
             recursive: kind == LocalHistoryPathReconciliationKind.remap,
           ),
         for (final target in targets)
           (path: p.normalize(target.expectedPath), recursive: false),
       ];

  final Set<String> documentIds;
  final Set<String> ownerIds;
  final List<({String path, bool recursive})> namespaces;

  bool conflictsWith(HistoryPathScope other) =>
      documentIds.any(other.documentIds.contains) ||
      ownerIds.any(other.ownerIds.contains) ||
      namespaces.any(
        (left) => other.namespaces.any(
          (right) =>
              p.equals(left.path, right.path) ||
              left.recursive && p.isWithin(left.path, right.path) ||
              right.recursive && p.isWithin(right.path, left.path),
        ),
      );
}

sealed class HistoryPathOperation {
  HistoryPathOperation(
    Set<String> affectedOwners,
    Iterable<LocalHistoryPathTarget> targets, {
    required this.operationId,
    required LocalHistoryPathReconciliationPhase phase,
    this.retainUntilAcknowledged = false,
    this.commitEvidenceOperationId,
  }) : _phase = phase {
    this.affectedOwners.addAll(affectedOwners);
    for (final target in targets) {
      this.targets[target.documentId] = target;
    }
  }

  factory HistoryPathOperation.fromReconciliation(
    LocalHistoryPathReconciliation reconciliation,
  ) => switch (reconciliation.kind) {
    LocalHistoryPathReconciliationKind.remap => HistoryPathRemap(
      operationId: reconciliation.operationId,
      phase: reconciliation.phase,
      sourcePath: p.normalize(reconciliation.sourcePath),
      destinationPath: p.normalize(reconciliation.destinationPath!),
      affectedOwners: reconciliation.ownerIds.toSet(),
      targets: reconciliation.targets,
      commitEvidenceOperationId: reconciliation.commitEvidenceOperationId,
    ),
    LocalHistoryPathReconciliationKind.deletion => HistoryPathDeletion(
      operationId: reconciliation.operationId,
      phase: reconciliation.phase,
      path: p.normalize(reconciliation.sourcePath),
      recursive: reconciliation.recursive,
      affectedOwners: reconciliation.ownerIds.toSet(),
      targets: reconciliation.targets,
      commitEvidenceOperationId: reconciliation.commitEvidenceOperationId,
    ),
  };

  // Only fields published by reconciliation are durable. Retry and UI flags
  // below are local to this controller and must not schedule session writes.
  void Function()? _onChanged;
  late final Set<String> affectedOwners = JournalSet((_) => _onChanged?.call());
  late final Map<String, LocalHistoryPathTarget> targets = JournalMap(
    (_) => _onChanged?.call(),
  );
  final String operationId;
  LocalHistoryPathReconciliationPhase _phase;
  LocalHistoryPathReconciliationPhase get phase => _phase;
  set phase(LocalHistoryPathReconciliationPhase value) {
    if (_phase == value) return;
    _phase = value;
    _onChanged?.call();
  }

  bool get committed => phase == LocalHistoryPathReconciliationPhase.committed;
  set committed(bool value) => phase = value
      ? LocalHistoryPathReconciliationPhase.committed
      : LocalHistoryPathReconciliationPhase.prepared;
  final bool retainUntilAcknowledged;
  final String? commitEvidenceOperationId;
  bool applied = false;
  // These records are still evidence of an in-progress filesystem change
  // or a committed change that has not yet reached the workspace session.
  bool get needsOutcome =>
      phase == LocalHistoryPathReconciliationPhase.executing ||
      committed && retainUntilAcknowledged && !acknowledgementRequested;
  bool get settled => applied && errorDetail == null;
  bool acknowledgementRequested = false;
  Iterable<String> get documentIds => targets.keys;
  bool retryable = true;
  String? errorDetail;

  LocalHistoryWarningKind get warningKind;
  String get warningPath;
  LocalHistoryPathReconciliation get reconciliation;
  HistoryPathScope get scope {
    final value = reconciliation;
    return HistoryPathScope(
      kind: value.kind,
      sourcePath: value.sourcePath,
      destinationPath: value.destinationPath,
      recursive: value.recursive,
      targets: targets.values,
      ownerIds: affectedOwners,
    );
  }

  bool blocksPath(String path);

  bool matchesLegacy(LocalHistoryPathReconciliation other) =>
      operationId.isEmpty &&
      phase == other.phase &&
      commitEvidenceOperationId == other.commitEvidenceOperationId &&
      affectedOwners.length == other.ownerIds.length &&
      affectedOwners.containsAll(other.ownerIds) &&
      reconciliation.kind == other.kind &&
      p.equals(reconciliation.sourcePath, other.sourcePath) &&
      sameHistoryPath(reconciliation.destinationPath, other.destinationPath) &&
      reconciliation.recursive == other.recursive &&
      targets.length == other.targets.length &&
      other.targets.every((target) {
        final existing = targets[target.documentId];
        return existing != null &&
            p.equals(existing.expectedPath, target.expectedPath) &&
            existing.versionToken == target.versionToken;
      });
}

class HistoryPathRemap extends HistoryPathOperation {
  HistoryPathRemap({
    String operationId = '',
    bool committed = true,
    LocalHistoryPathReconciliationPhase? phase,
    bool retainUntilAcknowledged = false,
    String? commitEvidenceOperationId,
    required this.sourcePath,
    required this.destinationPath,
    required Set<String> affectedOwners,
    required Iterable<LocalHistoryPathTarget> targets,
  }) : super(
         affectedOwners,
         targets,
         operationId: operationId,
         phase:
             phase ??
             (committed
                 ? LocalHistoryPathReconciliationPhase.committed
                 : LocalHistoryPathReconciliationPhase.prepared),
         retainUntilAcknowledged: retainUntilAcknowledged,
         commitEvidenceOperationId: commitEvidenceOperationId,
       );

  final String sourcePath;
  final String destinationPath;

  @override
  LocalHistoryWarningKind get warningKind => LocalHistoryWarningKind.pathChange;

  @override
  String get warningPath => destinationPath;

  @override
  LocalHistoryPathReconciliation get reconciliation =>
      LocalHistoryPathReconciliation.remap(
        operationId: operationId,
        sourcePath: sourcePath,
        destinationPath: destinationPath,
        targets: List.unmodifiable(targets.values),
        ownerIds: List.unmodifiable(affectedOwners),
        commitEvidenceOperationId: commitEvidenceOperationId,
        phase: phase,
      );

  @override
  bool blocksPath(String path) =>
      historyPathIsAtOrWithin(path, sourcePath) ||
      historyPathIsAtOrWithin(path, destinationPath);
}

class HistoryPathDeletion extends HistoryPathOperation {
  HistoryPathDeletion({
    String operationId = '',
    bool committed = true,
    LocalHistoryPathReconciliationPhase? phase,
    bool retainUntilAcknowledged = false,
    String? commitEvidenceOperationId,
    required this.path,
    required this.recursive,
    required Set<String> affectedOwners,
    required Iterable<LocalHistoryPathTarget> targets,
  }) : super(
         affectedOwners,
         targets,
         operationId: operationId,
         phase:
             phase ??
             (committed
                 ? LocalHistoryPathReconciliationPhase.committed
                 : LocalHistoryPathReconciliationPhase.prepared),
         retainUntilAcknowledged: retainUntilAcknowledged,
         commitEvidenceOperationId: commitEvidenceOperationId,
       );

  final String path;
  final bool recursive;

  @override
  LocalHistoryWarningKind get warningKind =>
      LocalHistoryWarningKind.deletedPath;

  @override
  String get warningPath => path;

  @override
  LocalHistoryPathReconciliation get reconciliation =>
      LocalHistoryPathReconciliation.deletion(
        operationId: operationId,
        sourcePath: path,
        recursive: recursive,
        targets: List.unmodifiable(targets.values),
        ownerIds: List.unmodifiable(affectedOwners),
        commitEvidenceOperationId: commitEvidenceOperationId,
        phase: phase,
      );

  @override
  bool blocksPath(String candidate) =>
      p.equals(p.normalize(candidate), path) ||
      recursive && p.isWithin(path, p.normalize(candidate));
}

bool sameHistoryPath(String? first, String? second) {
  if (first == null || second == null) return first == second;
  return p.equals(first, second);
}

bool historyPathIsAtOrWithin(String path, String root) {
  final normalizedPath = p.normalize(path);
  final normalizedRoot = p.normalize(root);
  return p.equals(normalizedPath, normalizedRoot) ||
      p.isWithin(normalizedRoot, normalizedPath);
}
