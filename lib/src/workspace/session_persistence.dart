import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../core/private_state_file.dart';
import '../core/state_file_lock.dart';
import '../local_history/local_history_models.dart';
import 'document_buffer.dart';

class DocumentSessionEntry {
  const DocumentSessionEntry({
    required this.id,
    required this.filePath,
    required this.untitledName,
    required this.editorState,
    this.localHistoryDocumentId,
    this.pendingLocalHistorySaveAsOperationId,
    this.localHistoryPathReconciliationIds = const [],
    this.recoveryOwnerId,
    this.remoteNote,
  });

  final String id;
  final String? filePath;
  final String? untitledName;
  final DocumentEditorState editorState;
  final String? localHistoryDocumentId;
  final String? pendingLocalHistorySaveAsOperationId;
  final List<String> localHistoryPathReconciliationIds;
  final String? recoveryOwnerId;
  final NextcloudNoteReference? remoteNote;

  Map<String, Object?> toJson() => {
    'id': id,
    'filePath': filePath,
    'untitledName': untitledName,
    'editorState': editorState.toJson(),
    'localHistoryDocumentId': localHistoryDocumentId,
    'pendingLocalHistorySaveAsOperationId':
        pendingLocalHistorySaveAsOperationId,
    'localHistoryPathReconciliationIds': localHistoryPathReconciliationIds,
    'recoveryOwnerId': recoveryOwnerId,
    'origin': remoteNote != null
        ? DocumentOrigin.nextcloudNote.name
        : filePath != null
        ? DocumentOrigin.localFile.name
        : DocumentOrigin.untitled.name,
    'remoteNote': remoteNote?.toJson(),
  };

  factory DocumentSessionEntry.fromJson(Map<String, Object?> json) {
    return DocumentSessionEntry(
      id: json['id']?.toString() ?? '',
      filePath: json['filePath']?.toString(),
      untitledName: json['untitledName']?.toString(),
      editorState: DocumentEditorState.fromJson(
        (json['editorState'] as Map?)?.cast<String, Object?>() ?? const {},
      ),
      localHistoryDocumentId: json['localHistoryDocumentId']?.toString(),
      pendingLocalHistorySaveAsOperationId:
          json['pendingLocalHistorySaveAsOperationId']?.toString(),
      localHistoryPathReconciliationIds:
          (json['localHistoryPathReconciliationIds'] as List?)
              ?.map((value) => value.toString())
              .where((value) => value.isNotEmpty)
              .toList(growable: false) ??
          const [],
      recoveryOwnerId: json['recoveryOwnerId']?.toString(),
      remoteNote: NextcloudNoteReference.fromJson(json['remoteNote']),
    );
  }
}

class PendingLocalHistoryAssociation {
  const PendingLocalHistoryAssociation({
    required this.bufferId,
    required this.documentId,
    required this.destinationPath,
    required this.displayName,
    this.acceptedClearEpoch,
    this.operationOwnerId,
  });

  final String bufferId;
  final String documentId;
  final String destinationPath;
  final String displayName;
  final String? acceptedClearEpoch;
  final String? operationOwnerId;

  Map<String, Object?> toJson() => {
    'bufferId': bufferId,
    'documentId': documentId,
    'destinationPath': destinationPath,
    'displayName': displayName,
    'acceptedClearEpoch': acceptedClearEpoch,
    'operationOwnerId': operationOwnerId,
  };

  factory PendingLocalHistoryAssociation.fromJson(Map<String, Object?> json) {
    return PendingLocalHistoryAssociation(
      bufferId: json['bufferId']?.toString() ?? '',
      documentId: json['documentId']?.toString() ?? '',
      destinationPath: json['destinationPath']?.toString() ?? '',
      displayName: json['displayName']?.toString() ?? '',
      acceptedClearEpoch: json['acceptedClearEpoch']?.toString(),
      operationOwnerId: json['operationOwnerId']?.toString(),
    );
  }
}

class WorkspaceSessionSnapshot {
  const WorkspaceSessionSnapshot({
    required this.workspacePath,
    required this.tabs,
    required this.activeBufferId,
    this.pendingLocalHistoryAssociations = const [],
    this.pendingLocalHistoryReconciliations = const [],
    this.retiredLocalHistoryReconciliationIds = const [],
    this.retiredLocalHistoryWorkOwnerIds = const [],
    this.pendingLocalHistoryClears = const [],
    this.pendingLocalHistorySaveAs = const [],
    this.retainedLocalHistoryCaptures = const [],
    this.workspaceLocalHistoryReconciliationIds = const [],
    this.nextcloudAccountId,
  });

  final String? workspacePath;
  final List<DocumentSessionEntry> tabs;
  final String? activeBufferId;
  final List<PendingLocalHistoryAssociation> pendingLocalHistoryAssociations;
  final List<LocalHistoryPathReconciliation> pendingLocalHistoryReconciliations;
  final List<String> retiredLocalHistoryReconciliationIds;
  final List<String> retiredLocalHistoryWorkOwnerIds;
  final List<LocalHistoryPendingClear> pendingLocalHistoryClears;
  final List<LocalHistoryPendingSaveAs> pendingLocalHistorySaveAs;
  final List<LocalHistoryRetainedCapture> retainedLocalHistoryCaptures;
  final List<String> workspaceLocalHistoryReconciliationIds;
  final String? nextcloudAccountId;

  bool get hasJournal =>
      _sessionHasPendingLocalHistoryWork(this) ||
      retiredLocalHistoryReconciliationIds.isNotEmpty ||
      retiredLocalHistoryWorkOwnerIds.isNotEmpty;

  WorkspaceSessionSnapshot withWorkspace({
    required String? workspacePath,
    required List<DocumentSessionEntry> tabs,
    required String? activeBufferId,
    String? nextcloudAccountId,
    List<String> workspaceLocalHistoryReconciliationIds = const [],
  }) => WorkspaceSessionSnapshot(
    workspacePath: workspacePath,
    nextcloudAccountId: nextcloudAccountId,
    tabs: tabs,
    activeBufferId: activeBufferId,
    pendingLocalHistoryAssociations: pendingLocalHistoryAssociations,
    pendingLocalHistoryReconciliations: pendingLocalHistoryReconciliations,
    retiredLocalHistoryReconciliationIds: retiredLocalHistoryReconciliationIds,
    retiredLocalHistoryWorkOwnerIds: retiredLocalHistoryWorkOwnerIds,
    pendingLocalHistoryClears: pendingLocalHistoryClears,
    retainedLocalHistoryCaptures: retainedLocalHistoryCaptures,
    pendingLocalHistorySaveAs: pendingLocalHistorySaveAs,
    workspaceLocalHistoryReconciliationIds:
        workspaceLocalHistoryReconciliationIds,
  );

  Map<String, Object?> toJson() => {
    'version': 2,
    'workspacePath': workspacePath,
    'activeBufferId': activeBufferId,
    'workspaceOrigin': nextcloudAccountId == null ? 'local' : 'nextcloudNotes',
    'nextcloudAccountId': nextcloudAccountId,
    'tabs': tabs.map((entry) => entry.toJson()).toList(),
    'pendingLocalHistoryAssociations': pendingLocalHistoryAssociations
        .map((entry) => entry.toJson())
        .toList(),
    'pendingLocalHistoryReconciliations': pendingLocalHistoryReconciliations
        .map((entry) => entry.toJson())
        .toList(),
    'retiredLocalHistoryReconciliationIds':
        retiredLocalHistoryReconciliationIds,
    'retiredLocalHistoryWorkOwnerIds': retiredLocalHistoryWorkOwnerIds,
    'pendingLocalHistoryClears': pendingLocalHistoryClears
        .map((entry) => entry.toJson())
        .toList(),
    'pendingLocalHistorySaveAs': pendingLocalHistorySaveAs
        .map((entry) => entry.toJson())
        .toList(),
    'retainedLocalHistoryCaptures': retainedLocalHistoryCaptures
        .map((entry) => entry.toJson())
        .toList(),
    'workspaceLocalHistoryReconciliationIds':
        workspaceLocalHistoryReconciliationIds,
  };

  factory WorkspaceSessionSnapshot.fromJson(Map<String, Object?> json) {
    return WorkspaceSessionSnapshot(
      workspacePath: json['workspacePath']?.toString(),
      nextcloudAccountId: json['nextcloudAccountId']?.toString(),
      tabs:
          (json['tabs'] as List?)
              ?.whereType<Map>()
              .map(
                (entry) => DocumentSessionEntry.fromJson(
                  entry.cast<String, Object?>(),
                ),
              )
              .where((entry) => entry.id.isNotEmpty)
              .toList() ??
          const [],
      activeBufferId: json['activeBufferId']?.toString(),
      pendingLocalHistoryAssociations:
          (json['pendingLocalHistoryAssociations'] as List?)
              ?.whereType<Map>()
              .map(
                (entry) => PendingLocalHistoryAssociation.fromJson(
                  entry.cast<String, Object?>(),
                ),
              )
              .where(
                (entry) =>
                    entry.bufferId.isNotEmpty &&
                    entry.documentId.isNotEmpty &&
                    entry.destinationPath.isNotEmpty,
              )
              .toList() ??
          const [],
      pendingLocalHistoryReconciliations:
          (json['pendingLocalHistoryReconciliations'] as List?)
              ?.whereType<Map>()
              .map(
                (entry) => LocalHistoryPathReconciliation.fromJson(
                  entry.cast<String, Object?>(),
                ),
              )
              .toList() ??
          const [],
      retiredLocalHistoryReconciliationIds:
          (json['retiredLocalHistoryReconciliationIds'] as List?)
              ?.map((entry) => entry.toString())
              .where((entry) => entry.isNotEmpty)
              .toList() ??
          const [],
      retiredLocalHistoryWorkOwnerIds:
          (json['retiredLocalHistoryWorkOwnerIds'] as List?)
              ?.map((entry) => entry.toString())
              .where((entry) => entry.isNotEmpty)
              .toList() ??
          const [],
      pendingLocalHistoryClears:
          (json['pendingLocalHistoryClears'] as List?)
              ?.whereType<Map>()
              .map(
                (entry) => LocalHistoryPendingClear.fromJson(
                  entry.cast<String, Object?>(),
                ),
              )
              .where((entry) => entry.operationId.isNotEmpty)
              .toList() ??
          const [],
      pendingLocalHistorySaveAs:
          (json['pendingLocalHistorySaveAs'] as List?)
              ?.whereType<Map>()
              .map(
                (entry) => LocalHistoryPendingSaveAs.fromJson(
                  entry.cast<String, Object?>(),
                ),
              )
              .toList() ??
          const [],
      retainedLocalHistoryCaptures:
          (json['retainedLocalHistoryCaptures'] as List?)
              ?.whereType<Map>()
              .map(
                (entry) => LocalHistoryRetainedCapture.fromJson(
                  entry.cast<String, Object?>(),
                ),
              )
              .toList() ??
          const [],
      workspaceLocalHistoryReconciliationIds:
          (json['workspaceLocalHistoryReconciliationIds'] as List?)
              ?.map((entry) => entry.toString())
              .where((entry) => entry.isNotEmpty)
              .toList() ??
          const [],
    );
  }
}

abstract interface class DocumentSessionStore {
  Future<WorkspaceSessionSnapshot?> load();

  Future<void> save(WorkspaceSessionSnapshot snapshot);

  Future<void> clear();

  Future<bool> markPendingLocalHistorySaveAsCommitted(String operationId);

  Future<bool> runIfNoPendingLocalHistoryWork(
    Future<void> Function() operation,
  );
}

class MemoryDocumentSessionStore implements DocumentSessionStore {
  WorkspaceSessionSnapshot? value;

  @override
  Future<WorkspaceSessionSnapshot?> load() async => value;

  @override
  Future<void> save(WorkspaceSessionSnapshot snapshot) async {
    value = _mergeLocalHistoryReconciliationJournal(value, snapshot);
  }

  @override
  Future<void> clear() async {
    value = _journalOnlySnapshot(value);
  }

  @override
  Future<bool> markPendingLocalHistorySaveAsCommitted(
    String operationId,
  ) async {
    final current = value;
    if (current == null) return false;
    final updated = _markSaveAsCommitted(current, operationId);
    value = updated.$1;
    return updated.$2;
  }

  @override
  Future<bool> runIfNoPendingLocalHistoryWork(
    Future<void> Function() operation,
  ) async {
    if (_sessionHasPendingLocalHistoryWork(value)) return false;
    await operation();
    return true;
  }
}

// Session data is local to this Linux installation. No in-memory writer
// survives a kernel boot. Missing or malformed evidence must retain every ID.
Future<String?> _linuxBootId() async {
  if (!Platform.isLinux) return null;
  try {
    return (await File(
      '/proc/sys/kernel/random/boot_id',
    ).readAsString()).trim();
  } on FileSystemException {
    return null;
  }
}

bool _validBootId(Object? id) =>
    id is String &&
    RegExp(r'^[a-f0-9]{8}-(?:[a-f0-9]{4}-){3}[a-f0-9]{12}$').hasMatch(id);

class JsonDocumentSessionStore implements DocumentSessionStore {
  JsonDocumentSessionStore({
    this.filePathOverride,
    Future<String?> Function() bootId = _linuxBootId,
    Duration lockBudget = const Duration(seconds: 30),
    Duration lockRetryDelay = const Duration(milliseconds: 25),
  }) : _readBootId = bootId,
       _lockBudget = lockBudget,
       _lockRetryDelay = lockRetryDelay,
       _fallbackDirectory = Directory(
         p.join(
           Directory.systemTemp.path,
           'busymark-test-$pid-${DateTime.now().microsecondsSinceEpoch}',
         ),
       );

  final String? filePathOverride;
  final Future<String?> Function() _readBootId;
  late final Future<String?> _bootId = _readBootId();
  final Duration _lockBudget;
  final Duration _lockRetryDelay;
  final Directory _fallbackDirectory;
  Future<T> _locked<T>(
    Future<T> Function(File file, WorkspaceSessionSnapshot? current) action,
  ) async {
    final file = await _file();
    return withStateFileLock(
      file,
      () async => action(file, await _readSession(file, await _bootId)),
      budget: _lockBudget,
      retryDelay: _lockRetryDelay,
      privateDirectory: true,
    );
  }

  Future<void> _publish(File file, WorkspaceSessionSnapshot snapshot) async {
    final boot = await _bootId;
    await writeAtomicJson(file, {
      ...snapshot.toJson(),
      if (_validBootId(boot) && snapshot.hasJournal) 'journalBootId': boot,
    });
  }

  @override
  Future<WorkspaceSessionSnapshot?> load() =>
      _locked((_, current) async => current);

  @override
  Future<void> save(WorkspaceSessionSnapshot snapshot) => _locked((
    file,
    current,
  ) async {
    final merged = _mergeLocalHistoryReconciliationJournal(current, snapshot);
    await _publish(file, merged);
  });

  @override
  Future<void> clear() => _locked((file, current) async {
    if (current == null) return;
    final retained = _journalOnlySnapshot(current);
    if (retained != null) {
      await _publish(file, retained);
    } else if (await file.exists()) {
      await file.delete();
    }
  });

  @override
  Future<bool> markPendingLocalHistorySaveAsCommitted(String operationId) =>
      _locked((file, current) async {
        if (current == null) return false;
        final (updated, changed) = _markSaveAsCommitted(current, operationId);
        if (changed) await _publish(file, updated);
        return changed;
      });

  @override
  Future<bool> runIfNoPendingLocalHistoryWork(
    Future<void> Function() operation,
  ) => _locked((_, current) async {
    if (_sessionHasPendingLocalHistoryWork(current)) return false;
    await operation();
    return true;
  });

  Future<File> _file() async {
    if (filePathOverride case final path?) {
      return File(path);
    }
    late final Directory directory;
    try {
      directory = await getApplicationSupportDirectory();
    } on Object {
      directory = _fallbackDirectory;
    }
    return File(p.join(directory.path, 'session.json'));
  }
}

(WorkspaceSessionSnapshot, bool) _markSaveAsCommitted(
  WorkspaceSessionSnapshot snapshot,
  String operationId,
) {
  var changed = false;
  final operations = [
    for (final operation in snapshot.pendingLocalHistorySaveAs)
      if (operation.operationId == operationId &&
          (operation.firstSaveLineageTransition ||
              !operation.historyCancelled &&
                  (operation.recordSourceHistory ||
                      operation.recordDestinationHistory)))
        (() {
          changed = true;
          return operation.withPhase(
            LocalHistoryPathReconciliationPhase.committed,
          );
        })()
      else
        operation,
  ];
  if (!changed) return (snapshot, false);
  return (
    WorkspaceSessionSnapshot(
      workspacePath: snapshot.workspacePath,
      nextcloudAccountId: snapshot.nextcloudAccountId,
      tabs: snapshot.tabs,
      activeBufferId: snapshot.activeBufferId,
      pendingLocalHistoryAssociations: snapshot.pendingLocalHistoryAssociations,
      pendingLocalHistoryReconciliations:
          snapshot.pendingLocalHistoryReconciliations,
      retiredLocalHistoryReconciliationIds:
          snapshot.retiredLocalHistoryReconciliationIds,
      retiredLocalHistoryWorkOwnerIds: snapshot.retiredLocalHistoryWorkOwnerIds,
      pendingLocalHistoryClears: snapshot.pendingLocalHistoryClears,
      pendingLocalHistorySaveAs: List.unmodifiable(operations),
      retainedLocalHistoryCaptures: snapshot.retainedLocalHistoryCaptures,
      workspaceLocalHistoryReconciliationIds:
          snapshot.workspaceLocalHistoryReconciliationIds,
    ),
    true,
  );
}

WorkspaceSessionSnapshot _mergeLocalHistoryReconciliationJournal(
  WorkspaceSessionSnapshot? existing,
  WorkspaceSessionSnapshot incoming,
) {
  final retired = <String>{
    ...?existing?.retiredLocalHistoryReconciliationIds,
    ...incoming.retiredLocalHistoryReconciliationIds,
  };
  final retiredWork = <String>{
    ...?existing?.retiredLocalHistoryWorkOwnerIds,
    ...incoming.retiredLocalHistoryWorkOwnerIds,
  };
  final operations = <String, LocalHistoryPathReconciliation>{};
  var legacySerial = 0;
  for (final operation in [
    ...?existing?.pendingLocalHistoryReconciliations,
    ...incoming.pendingLocalHistoryReconciliations,
  ]) {
    final key = operation.operationId.isEmpty
        ? 'legacy-${legacySerial++}-${operation.kind.name}-${operation.sourcePath}'
        : operation.operationId;
    if (retired.contains(operation.operationId)) continue;
    final prior = operations[key];
    if (prior == null || operation.phase.index >= prior.phase.index) {
      operations[key] = operation;
    }
  }
  final associations = <String, PendingLocalHistoryAssociation>{
    for (final association in [
      ...?existing?.pendingLocalHistoryAssociations,
      ...incoming.pendingLocalHistoryAssociations,
    ])
      if (!retiredWork.contains(
        association.operationOwnerId ?? association.bufferId,
      ))
        association.operationOwnerId ?? association.bufferId: association,
  };
  final captures = <String, LocalHistoryRetainedCapture>{
    for (final capture in [
      ...?existing?.retainedLocalHistoryCaptures,
      ...incoming.retainedLocalHistoryCaptures,
    ])
      if (!retiredWork.contains(capture.ownerId)) capture.ownerId: capture,
  };
  final saveAsOperations = <String, LocalHistoryPendingSaveAs>{};
  for (final operation in [
    ...?existing?.pendingLocalHistorySaveAs,
    ...incoming.pendingLocalHistorySaveAs,
  ]) {
    if (retiredWork.contains(operation.operationId)) continue;
    final prior = saveAsOperations[operation.operationId];
    if (prior == null) {
      saveAsOperations[operation.operationId] = operation;
      continue;
    }
    final newest = operation.phase.index >= prior.phase.index
        ? operation
        : prior;
    final preserveFirstSaveLineage =
        operation.firstSaveLineageTransition &&
        prior.firstSaveLineageTransition;
    saveAsOperations[operation.operationId] =
        (operation.historyCancelled || prior.historyCancelled)
        ? newest.cancelHistory(
            cancelLineageTransition: !preserveFirstSaveLineage,
          )
        : newest
              .withRecordedSides(
                source:
                    operation.recordSourceHistory && prior.recordSourceHistory,
                destination:
                    operation.recordDestinationHistory &&
                    prior.recordDestinationHistory,
              )
              .withFirstSaveLineageTransition(preserveFirstSaveLineage);
  }
  final clearOperations = <String, LocalHistoryPendingClear>{
    for (final operation in [
      ...?existing?.pendingLocalHistoryClears,
      ...incoming.pendingLocalHistoryClears,
    ])
      if (!retiredWork.contains(operation.operationId))
        operation.operationId: operation,
  };
  return WorkspaceSessionSnapshot(
    workspacePath: incoming.workspacePath,
    nextcloudAccountId: incoming.nextcloudAccountId,
    tabs: incoming.tabs,
    activeBufferId: incoming.activeBufferId,
    pendingLocalHistoryAssociations: List.unmodifiable(associations.values),
    pendingLocalHistoryReconciliations: List.unmodifiable(operations.values),
    retiredLocalHistoryReconciliationIds: List.unmodifiable(retired),
    retiredLocalHistoryWorkOwnerIds: List.unmodifiable(retiredWork),
    pendingLocalHistoryClears: List.unmodifiable(clearOperations.values),
    pendingLocalHistorySaveAs: List.unmodifiable(saveAsOperations.values),
    retainedLocalHistoryCaptures: List.unmodifiable(captures.values),
    workspaceLocalHistoryReconciliationIds:
        incoming.workspaceLocalHistoryReconciliationIds,
  );
}

bool _sessionHasPendingLocalHistoryWork(WorkspaceSessionSnapshot? session) =>
    session != null &&
    (session.pendingLocalHistoryAssociations.isNotEmpty ||
        session.pendingLocalHistoryReconciliations.isNotEmpty ||
        session.pendingLocalHistoryClears.isNotEmpty ||
        session.pendingLocalHistorySaveAs.isNotEmpty ||
        session.retainedLocalHistoryCaptures.isNotEmpty);

WorkspaceSessionSnapshot? _journalOnlySnapshot(
  WorkspaceSessionSnapshot? existing,
) {
  if (existing == null || !existing.hasJournal) return null;
  return existing.withWorkspace(
    workspacePath: null,
    tabs: const [],
    activeBufferId: null,
  );
}

Future<WorkspaceSessionSnapshot?> _readSession(
  File file,
  String? bootId,
) async {
  if (!await file.exists()) return null;
  final source = await file.readAsString();
  if (source.trim().isEmpty) return null;
  final json = (jsonDecode(source) as Map).cast<String, Object?>();
  final previous = json['journalBootId'];
  final snapshot = WorkspaceSessionSnapshot.fromJson(json);
  // Retire tombstones only between boots, under the session lock, and only
  // after the journal has drained. In particular, a clear in another window
  // during the same boot cannot cause a stale operation to be replayed.
  if (_validBootId(bootId) &&
      _validBootId(previous) &&
      bootId != previous &&
      !_sessionHasPendingLocalHistoryWork(snapshot)) {
    return WorkspaceSessionSnapshot(
      workspacePath: snapshot.workspacePath,
      nextcloudAccountId: snapshot.nextcloudAccountId,
      tabs: snapshot.tabs,
      activeBufferId: snapshot.activeBufferId,
      workspaceLocalHistoryReconciliationIds:
          snapshot.workspaceLocalHistoryReconciliationIds,
    );
  }
  return snapshot;
}
