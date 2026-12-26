import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../app/app_settings.dart';
import '../core/keyed_task_queue.dart';
import '../core/path_utils.dart' show remapMovedPath;
import '../document/document_buffer.dart';
import '../document/text_format_metadata.dart';
import 'history_capture_failures.dart';
import 'history_journal_snapshot.dart';
import 'history_operation_owner.dart';
import 'history_path_journal.dart';
import 'history_search.dart';
import 'history_work_queue.dart';
import 'identity_promotion_journal.dart';
import 'local_history_models.dart';
import 'local_history_state.dart';
import 'local_history_store.dart';

typedef LocalHistoryClock = DateTime Function();
typedef LocalHistoryTimerFactory =
    Timer Function(Duration delay, void Function() callback);

final localHistoryClockProvider = Provider<LocalHistoryClock>(
  (ref) => DateTime.now,
);

final localHistoryTimerFactoryProvider = Provider<LocalHistoryTimerFactory>(
  (ref) => Timer.new,
);

final localHistoryStoreProvider = Provider<LocalHistoryStore>(
  (ref) => FileLocalHistoryStore(),
);

final localHistoryControllerProvider =
    NotifierProvider<LocalHistoryController, LocalHistoryState>(
      LocalHistoryController.new,
    );

final localHistoryOpenRequestProvider =
    NotifierProvider<LocalHistoryOpenRequestController, int>(
      LocalHistoryOpenRequestController.new,
    );

class LocalHistoryOpenRequestController extends Notifier<int> {
  @override
  int build() => 0;

  void request() => state++;
}

enum LocalHistoryBufferPathTransitionKind { move, saveAs }

class LocalHistoryBufferPathTransition {
  const LocalHistoryBufferPathTransition._({
    required this.bufferId,
    required this.sourcePath,
    required this.destinationPath,
    required this.kind,
  });

  final String bufferId;
  final String? sourcePath;
  final String destinationPath;
  final LocalHistoryBufferPathTransitionKind kind;
}

class LocalHistoryController extends Notifier<LocalHistoryState> {
  static const _pathRemapOwner = 'history-path-remaps';
  late LocalHistoryStore _store;
  late LocalHistoryClock _clock;
  late KeyedTaskQueue<String> _work;
  late HistoryCheckpointTimers _timers;
  final _documentIdsByBuffer = <String, String>{};
  final _clearingDocumentIdsByBuffer = <String, String>{};
  final _pending = <String, LocalHistoryBufferSnapshot>{};
  // A baseline cannot coalesce with edited text: both snapshots are needed.
  final _baselines = <String, LocalHistoryBufferSnapshot>{};
  final _baselinesRequiringVacantPath = <String>{};
  final _baselineSaveDestinations = <String, LocalHistoryBufferSnapshot>{};
  final _protections = <String, HistoryProtection>{};
  final _pathTransitions = <String, LocalHistoryBufferPathTransition>{};
  final _paths = HistoryPathJournal();
  final _retiredDurableWorkOwnerIds = <String>{};
  final _pendingClearOperations = <String, LocalHistoryPendingClear>{};
  final _pendingSaveAsOperations = <String, LocalHistoryPendingSaveAs>{};
  final _externallyOwnedRetainedCaptures =
      <String, LocalHistoryRetainedCapture>{};
  final _promotions = IdentityPromotionJournal();
  final _externallyOwnedSaveAsOperations =
      <String, LocalHistoryPendingSaveAs>{};
  final _bufferGenerations = <String, int>{};
  final _failures = HistoryCaptureFailures();
  final _closedBuffers = <String>{};
  final _inFlightSnapshots = <String, LocalHistoryBufferSnapshot>{};
  var _settling = 0;
  LocalHistoryWarning? _storeWarning;
  LocalHistoryBufferSnapshot? _normalBrowsingScope;
  bool _clearEpochLoaded = false;
  var _historyGeneration = 0;
  var _snapshotGeneration = 0;
  var _loadGeneration = 0;
  var _scopeGeneration = 0;
  Future<bool> Function()? _persistDurableState;
  bool _durableStateDirty = false;
  late HistoryOperationOwner _owner;

  @override
  LocalHistoryState build() {
    _owner = HistoryOperationOwner();
    _store = ref.read(localHistoryStoreProvider);
    _clock = ref.read(localHistoryClockProvider);
    _work = KeyedTaskQueue(onIdle: _retireIfIdle);
    _timers = HistoryCheckpointTimers(
      ref.read(localHistoryTimerFactoryProvider),
    );
    ref.listen<AppSettings>(
      appSettingsControllerProvider,
      (previous, next) => unawaited(_applyRecordingPolicy(next)),
    );
    ref.onDispose(() {
      _owner.dispose();
      _historyGeneration++;
      _cancelCheckpoints();
      _promotions.clear();
      _paths.dispose();
      _pendingSaveAsOperations.clear();
      _pendingClearOperations.clear();
      _externallyOwnedRetainedCaptures.clear();
      _externallyOwnedSaveAsOperations.clear();
      _failures.clear();
      _documentIdsByBuffer.clear();
      _clearingDocumentIdsByBuffer.clear();
    });
    Future<void>.microtask(refresh);
    return const LocalHistoryState(loading: true);
  }

  LocalHistoryPolicy get policy {
    final settings = ref.read(appSettingsControllerProvider);
    return LocalHistoryPolicy(
      recordingEnabled: settings.localHistoryRecordingEnabled,
      checkpointInterval: Duration(
        seconds: settings.localHistoryCheckpointSeconds,
      ),
      retentionAge: Duration(days: settings.localHistoryRetentionDays),
      maximumBytes: settings.localHistoryMaximumStorageMiB * 1024 * 1024,
      excludedPaths: settings.localHistoryExcludedPaths,
    );
  }

  LocalHistoryBufferSnapshot _acceptAtCurrentClearEpoch(
    LocalHistoryBufferSnapshot snapshot,
  ) {
    if (snapshot.acceptedAt != null) return snapshot;
    final clearingDocumentId = _clearingDocumentIdsByBuffer[snapshot.bufferId];
    final pendingClear = _pendingClearOperations.values
        .where(
          (operation) =>
              operation.clearAll ||
              clearingDocumentId != null &&
                  operation.documentId == clearingDocumentId,
        )
        .lastOrNull;
    return snapshot.atClearAcceptance(
      pendingClear?.operationId ??
          (_clearEpochLoaded ? state.snapshot.clearEpoch : null),
      DateTime.now().toUtc(),
      pendingClear == null
          ? _documentIdsByBuffer[snapshot.bufferId] ?? clearingDocumentId
          : null,
    );
  }

  void setDurableStatePersistence(Future<bool> Function()? persist) {
    _persistDurableState = persist;
  }

  HistoryJournalSnapshot captureJournal() => HistoryJournalSnapshot(
    pendingIdentityPromotions: pendingIdentityPromotions,
    pendingPathReconciliations: pendingPathReconciliations,
    retiredPathReconciliationIds: retiredPathReconciliationIds,
    retiredDurableWorkOwnerIds: retiredDurableWorkOwnerIds,
    pendingSaveAsOperations: pendingSaveAsOperations,
    pendingClearOperations: pendingClearOperations,
    retainedDetachedCaptures: retainedDetachedCaptures,
  );

  Future<void> _persistDurableStateIfChanged(String before) async {
    if (before != captureJournal().fingerprint) _durableStateDirty = true;
    if (_durableStateDirty) await _persistDurableStateNow();
  }

  Future<bool> _persistDurableStateNow() async {
    _durableStateDirty = true;
    final persist = _persistDurableState;
    if (persist == null) return true;
    final intended = captureJournal().fingerprint;
    final persisted = await persist.call();
    _durableStateDirty = !persisted || captureJournal().fingerprint != intended;
    return persisted;
  }

  LocalHistoryBufferSnapshot? pendingSnapshotForBuffer(String bufferId) =>
      _pending[bufferId] ??
      _pending.entries
          .where((entry) => detachedClosedSourceId(entry.key) == bufferId)
          .map((entry) => entry.value)
          .firstOrNull;

  LocalHistoryCaptureReason? pendingProtectionReasonForBuffer(
    String bufferId,
  ) => _protections[bufferId]?.reason;

  bool canDiscardPristineDraft(DocumentBuffer buffer) =>
      buffer.isUntitled &&
      buffer.text.isEmpty &&
      buffer.lastSavedText.isEmpty &&
      buffer.revision == 0 &&
      !buffer.recovered &&
      buffer.diskSnapshot == null &&
      !_documentIdsByBuffer.containsKey(buffer.id) &&
      !_hasOutstandingWork(buffer.id);

  /// Workspace banners use the editor's actual buffer, independently of the
  /// retained document selected in the history browser.
  LocalHistoryWarning? warningForBuffer(String? bufferId) {
    final warning = _failures.warningFor(bufferId);
    if (warning != null) return warning;
    final pathWarning = _pathWarningForOwner(bufferId);
    if (pathWarning != null) return pathWarning;
    final documentWarning = _pathWarningForDocument(
      bufferId == null ? null : _documentIdsByBuffer[bufferId],
    );
    if (documentWarning != null) return documentWarning;
    if (bufferId != null) {
      final binding = _documentIdsByBuffer[bufferId];
      final unresolvedSaveAs = _pendingSaveAsOperations.values
          .where(
            (operation) =>
                operation.bufferId == bufferId &&
                operation.phase ==
                    LocalHistoryPathReconciliationPhase.executing &&
                (operation.sourceDocumentId == null ||
                    operation.sourceDocumentId == binding),
          )
          .firstOrNull;
      if (unresolvedSaveAs != null) {
        return LocalHistoryWarning(
          LocalHistoryWarningKind.pathChange,
          ownerDisplayName: unresolvedSaveAs.destination.path,
          detail: 'The interrupted Save As outcome needs resolution.',
        );
      }
    }
    return _storeWarning ??
        switch (state.warning?.kind) {
          LocalHistoryWarningKind.indexRebuilt ||
          LocalHistoryWarningKind.unsupportedFormat ||
          LocalHistoryWarningKind.unavailable ||
          LocalHistoryWarningKind.recordingDisabled => state.warning,
          _ => null,
        };
  }

  Future<bool> refresh() async {
    final generation = ++_loadGeneration;
    if (ref.mounted) {
      state = state.copyWith(
        loading: true,
        comparisonRevision: state.comparisonRevision + 1,
      );
    }
    try {
      // Defaults are presentation state while settings hydrate. In particular,
      // the default retention age must not delete history before a longer saved
      // policy is known. A newer authoritative refresh supersedes this one
      // before maintenance starts, rather than reusing its eventual snapshot.
      await ref.read(appSettingsControllerProvider.notifier).waitUntilLoaded();
      if (!ref.mounted || generation != _loadGeneration) return false;
      await _store.prune(policy, _clock());
      final snapshot = await _store.load();
      if (!ref.mounted || generation != _loadGeneration) return false;
      await _publishSnapshot(
        snapshot,
        warning: snapshot.warning == null
            ? null
            : const LocalHistoryWarning(LocalHistoryWarningKind.indexRebuilt),
      );
      return true;
    } on UnsupportedLocalHistoryFormat catch (error) {
      if (!ref.mounted || generation != _loadGeneration) return false;
      _storeWarning = LocalHistoryWarning(
        LocalHistoryWarningKind.unsupportedFormat,
        detail: error.version?.toString(),
      );
      state = state.copyWith(loading: false, warning: _presentationWarning());
      return false;
    } on Object catch (error) {
      if (!ref.mounted || generation != _loadGeneration) return false;
      _storeWarning = LocalHistoryWarning(
        LocalHistoryWarningKind.unavailable,
        detail: error.toString(),
      );
      state = state.copyWith(loading: false, warning: _presentationWarning());
      return false;
    }
  }

  Future<void> observeOpened(DocumentBuffer buffer) async {
    _closedBuffers.remove(buffer.id);
    final snapshot = _acceptAtCurrentClearEpoch(
      LocalHistoryBufferSnapshot.fromBuffer(buffer),
    );
    if (snapshot.untitled && snapshot.text.isEmpty) return;
    final adoptedPromotion = _adoptPendingPromotionForOpenedBuffer(snapshot);
    final historyGeneration = _historyGeneration;
    final bufferGeneration = _bufferGeneration(snapshot.bufferId);
    await _enqueue(snapshot.bufferId, () async {
      if (!_operationIsCurrent(
        snapshot.bufferId,
        historyGeneration,
        bufferGeneration,
      )) {
        return;
      }
      final promotion = _promotions.pending[snapshot.bufferId];
      if (promotion != null) {
        if (!sameHistoryPath(snapshot.path, promotion.destinationPath)) {
          _setWarning(
            LocalHistoryWarningKind.pathChange,
            promotion.destinationPath,
          );
          return;
        }
        if (!await _completePendingUntitledPromotion(
          snapshot.bufferId,
          acceptedHistoryGeneration: historyGeneration,
          acceptedBufferGeneration: bufferGeneration,
        )) {
          return;
        }
        if (!_operationIsCurrent(
          snapshot.bufferId,
          historyGeneration,
          bufferGeneration,
        )) {
          return;
        }
        final pending = _pending[snapshot.bufferId];
        _timers.cancel(snapshot.bufferId);
        if (pending != null) {
          await _capturePending(
            snapshot.bufferId,
            pending,
            acceptedHistoryGeneration: historyGeneration,
            acceptedBufferGeneration: bufferGeneration,
          );
        }
        if (!_operationIsCurrent(
          snapshot.bufferId,
          historyGeneration,
          bufferGeneration,
        )) {
          return;
        }
        await _captureBaseline(
          snapshot,
          LocalHistoryCaptureReason.baseline,
          acceptedHistoryGeneration: historyGeneration,
          acceptedBufferGeneration: bufferGeneration,
        );
        return;
      }
      if (adoptedPromotion != null) return;
      if (_documentIdsByBuffer.containsKey(snapshot.bufferId)) return;
      if (_baselines.containsKey(snapshot.bufferId)) {
        _scheduleCheckpoint(snapshot.bufferId);
        return;
      }
      await _captureBaseline(
        snapshot,
        LocalHistoryCaptureReason.baseline,
        acceptedHistoryGeneration: historyGeneration,
        acceptedBufferGeneration: bufferGeneration,
      );
    });
  }

  /// Traversal must not coalesce the source being left into the latest pending
  /// checkpoint. Stage a separate retained obligation before observing the new
  /// source. Every unresolved source has its own durable owner and retry state.
  void observeHistoryTraversal(
    DocumentBuffer previous,
    DocumentBuffer current,
  ) => _observeSourceReplacement(
    previous,
    current,
    LocalHistoryCaptureReason.beforeHistoryTraversal,
  );

  /// Retains each displaced remote version independently of the coalesced
  /// checkpoint for the incoming source, including rapid successive refreshes.
  void observeAuthoritativeReplacement(
    DocumentBuffer previous,
    DocumentBuffer current,
  ) => _observeSourceReplacement(
    previous,
    current,
    LocalHistoryCaptureReason.externalChange,
  );

  void _observeSourceReplacement(
    DocumentBuffer previous,
    DocumentBuffer current,
    LocalHistoryCaptureReason reason,
  ) {
    if (previous.text == current.text ||
        !policy.recordingEnabled ||
        policy.excludes(previous.filePath)) {
      return;
    }
    final previousSnapshot = _acceptAtCurrentClearEpoch(
      LocalHistoryBufferSnapshot.fromBuffer(previous),
    );
    // Only an unresolved owner still holding this source can discharge the
    // obligation here. Completed captures must be revalidated by the store:
    // normal retention may already have evicted their durable revision.
    final existingOwner = _protections.entries.where((entry) {
      final retained = entry.value.snapshot;
      return entry.value.reason == reason &&
          detachedClosedSourceId(entry.key) == previous.id &&
          retained.acceptedClearEpoch == previousSnapshot.acceptedClearEpoch &&
          sameHistoryPath(retained.path, previousSnapshot.path) &&
          retained.remoteNote == previousSnapshot.remoteNote &&
          _sameHistoryFormat(retained.format, previousSnapshot.format) &&
          retained.text == previousSnapshot.text;
    }).firstOrNull;
    if (existingOwner != null) {
      // Keep one source owner, but advance its accepted obligation. An older
      // in-flight completion must not release protection for this traversal.
      final owner = existingOwner.key;
      final protection = existingOwner.value;
      // Its previous capture identity may already be retention-tombstoned.
      // A fresh obligation must revalidate content without replaying that ID.
      final snapshot = previousSnapshot
          .forBuffer(owner)
          .withCaptureId(_owner.nextOperationId());
      _protections[owner] = HistoryProtection(
        snapshot: snapshot,
        reason: protection.reason,
        force: protection.force,
        ignoreBinding: protection.ignoreBinding,
        allowPathChange: protection.allowPathChange,
        bindResult: protection.bindResult,
        requireVacantPath: protection.requireVacantPath,
        expectedTarget: protection.expectedTarget,
        captureId: snapshot.captureId,
      );
      if (_inFlightSnapshots.containsKey(owner)) {
        unawaited(_enqueue(owner, () => _settleBufferWork(owner)));
      }
    } else {
      final owner = _owner.nextDetachedId(
        'history-capture:replacement:${previous.id}',
      );
      final snapshot = previousSnapshot
          .forBuffer(owner)
          .withCaptureId(_owner.nextOperationId());
      final historyGeneration = _historyGeneration;
      final bufferGeneration = _bufferGeneration(previous.id);
      final documentId = _documentIdsByBuffer[previous.id];
      if (documentId != null) _documentIdsByBuffer[owner] = documentId;
      _protections[owner] = HistoryProtection(
        snapshot: snapshot,
        reason: reason,
        captureId: snapshot.captureId,
      );
      _closedBuffers.add(owner);
      // Synchronous Undo remains responsive. Durability is established when
      // retained-work persistence or the revision write completes, not here.
      final persistence = _persistDurableStateNow();
      unawaited(
        _enqueue(previous.id, () async {
          await persistence;
          if (!_protections.containsKey(owner) ||
              !_operationIsCurrent(
                previous.id,
                historyGeneration,
                bufferGeneration,
              )) {
            return;
          }
          // The first edit of an empty untitled document has no baseline yet.
          // Establish its source lineage before the independent protection,
          // just as observeEdit would have done for the traversal itself.
          if (!_documentIdsByBuffer.containsKey(previous.id) &&
              !_baselines.containsKey(previous.id) &&
              !(previousSnapshot.untitled && previousSnapshot.text.isEmpty)) {
            await _captureBaseline(
              previousSnapshot,
              LocalHistoryCaptureReason.baseline,
              acceptedHistoryGeneration: historyGeneration,
              acceptedBufferGeneration: bufferGeneration,
            );
          }
          // Opening/baseline work may have established the lineage meanwhile.
          final binding = _documentIdsByBuffer[previous.id];
          if (binding != null && _protections.containsKey(owner)) {
            _documentIdsByBuffer[owner] = binding;
          }
          await _enqueue(owner, () => _settleBufferWork(owner));
        }),
      );
      _scheduleCheckpoint(owner);
    }
    observeEdit(previous, current);
  }

  void observeEdit(DocumentBuffer previous, DocumentBuffer current) {
    if (!policy.recordingEnabled || policy.excludes(current.filePath)) return;
    final previousSnapshot = _acceptAtCurrentClearEpoch(
      LocalHistoryBufferSnapshot.fromBuffer(previous),
    );
    final currentSnapshot = _acceptAtCurrentClearEpoch(
      LocalHistoryBufferSnapshot.fromBuffer(current),
    );
    final historyGeneration = _historyGeneration;
    final bufferGeneration = _bufferGeneration(current.id);
    unawaited(
      _enqueue(current.id, () async {
        if (!_operationIsCurrent(
          current.id,
          historyGeneration,
          bufferGeneration,
        )) {
          return;
        }
        if (!_documentIdsByBuffer.containsKey(current.id) &&
            !_baselines.containsKey(current.id) &&
            !(previousSnapshot.untitled && previousSnapshot.text.isEmpty)) {
          await _captureBaseline(
            previousSnapshot,
            LocalHistoryCaptureReason.baseline,
            acceptedHistoryGeneration: historyGeneration,
            acceptedBufferGeneration: bufferGeneration,
          );
        }
        if (!_operationIsCurrent(
          current.id,
          historyGeneration,
          bufferGeneration,
        )) {
          return;
        }
        if (!_pendingIsEligible(currentSnapshot)) return;
        _pending[current.id] = currentSnapshot;
        _scheduleCheckpoint(current.id);
      }),
    );
  }

  /// Suspends automatic captures while a workspace buffer and its stable
  /// history identity move between paths. Callers must finish the returned
  /// transition after publishing (or abandoning) the buffer path change.
  LocalHistoryBufferPathTransition beginBufferPathTransition({
    required String bufferId,
    required String? sourcePath,
    required String destinationPath,
    LocalHistoryBufferPathTransitionKind kind =
        LocalHistoryBufferPathTransitionKind.move,
  }) {
    final transition = LocalHistoryBufferPathTransition._(
      bufferId: bufferId,
      sourcePath: sourcePath,
      destinationPath: p.normalize(destinationPath),
      kind: kind,
    );
    _pathTransitions[bufferId] = transition;
    _timers.cancel(bufferId);
    return transition;
  }

  Future<void> finishBufferPathTransition(
    LocalHistoryBufferPathTransition transition, {
    required bool committed,
  }) async {
    while (identical(_pathTransitions[transition.bufferId], transition)) {
      final queued = _work.pending(transition.bufferId);
      if (queued == null) break;
      await queued;
    }
    if (!identical(_pathTransitions[transition.bufferId], transition)) return;
    _pathTransitions.remove(transition.bufferId);
    if (committed &&
        transition.kind == LocalHistoryBufferPathTransitionKind.move &&
        transition.sourcePath != null) {
      _remapRetainedAssociations(
        transition.sourcePath!,
        transition.destinationPath,
        owners: {transition.bufferId},
      );
    }
    final pending = _pending[transition.bufferId];
    if (committed &&
        transition.kind == LocalHistoryBufferPathTransitionKind.saveAs &&
        pending != null &&
        sameHistoryPath(pending.path, transition.sourcePath)) {
      _pending[transition.bufferId] = pending.atPath(
        transition.destinationPath,
      );
    }
    final promotion = _promotions.pending[transition.bufferId];
    if (committed &&
        transition.kind == LocalHistoryBufferPathTransitionKind.move &&
        promotion != null &&
        sameHistoryPath(promotion.destinationPath, transition.sourcePath)) {
      _promotions.stage(promotion.atPath(transition.destinationPath));
    }
    _scheduleCheckpoint(transition.bufferId);
  }

  Future<bool> captureSaved(LocalHistoryBufferSnapshot snapshot) async {
    snapshot = _acceptAtCurrentClearEpoch(snapshot);
    if (snapshot.captureId == null) {
      snapshot = snapshot.withCaptureId(_owner.nextOperationId());
    }
    final historyGeneration = _historyGeneration;
    final bufferGeneration = _bufferGeneration(snapshot.bufferId);
    return _enqueue(snapshot.bufferId, () async {
      if (!_operationIsCurrent(
        snapshot.bufferId,
        historyGeneration,
        bufferGeneration,
      )) {
        return true;
      }
      _retainPending(snapshot);
      await _persistDurableStateNow();
      final captured = await _capture(
        snapshot,
        LocalHistoryCaptureReason.saved,
        acceptedHistoryGeneration: historyGeneration,
        acceptedBufferGeneration: bufferGeneration,
      );
      if (!_operationIsCurrent(
        snapshot.bufferId,
        historyGeneration,
        bufferGeneration,
      )) {
        return true;
      }
      if (captured) {
        _acknowledgePending(snapshot.bufferId, snapshot.revision);
      } else {
        _retainPending(snapshot);
      }
      return captured;
    });
  }

  Future<bool> captureProtective(
    LocalHistoryBufferSnapshot snapshot,
    LocalHistoryCaptureReason reason,
  ) async {
    snapshot = _acceptAtCurrentClearEpoch(snapshot);
    if (!policy.recordingEnabled || policy.excludes(snapshot.path)) {
      _setWarning(LocalHistoryWarningKind.recordingDisabled);
      return false;
    }
    return _captureProtected(snapshot, reason);
  }

  /// Lifecycle replacements remain usable when recording was deliberately
  /// disabled or excluded. When recording applies, a failed protective write
  /// blocks the destructive replacement.
  Future<bool> captureBeforeLoss(
    LocalHistoryBufferSnapshot snapshot,
    LocalHistoryCaptureReason reason, {
    bool sourceAlreadyDurable = false,
  }) async {
    snapshot = _acceptAtCurrentClearEpoch(snapshot);
    if (!policy.recordingEnabled || policy.excludes(snapshot.path)) return true;
    return _captureProtected(
      snapshot,
      reason,
      sourceAlreadyDurable: sourceAlreadyDurable,
    );
  }

  Future<bool> _captureProtected(
    LocalHistoryBufferSnapshot snapshot,
    LocalHistoryCaptureReason reason, {
    bool force = true,
    bool ignoreBinding = false,
    bool sourceAlreadyDurable = false,
  }) async {
    snapshot = snapshot.withCaptureId(
      snapshot.captureId ?? _owner.nextOperationId(),
    );
    final historyGeneration = _historyGeneration;
    final bufferGeneration = _bufferGeneration(snapshot.bufferId);
    _protections[snapshot.bufferId] = HistoryProtection(
      snapshot: snapshot,
      reason: reason,
      force: force,
      ignoreBinding: ignoreBinding,
      captureId: snapshot.captureId,
    );
    // A durable Notes source already survives a crash before capture. Its
    // deletion still waits for this history write. A session flush would also
    // try to save unrelated dirty editors and could prevent this capture.
    if (!sourceAlreadyDurable) await _persistDurableStateNow();
    return _enqueue(
      snapshot.bufferId,
      () => _capture(
        snapshot,
        reason,
        force: force,
        ignoreBinding: ignoreBinding,
        requireProtection: true,
        retainedProtection: true,
        captureId: snapshot.captureId,
        acceptedHistoryGeneration: historyGeneration,
        acceptedBufferGeneration: bufferGeneration,
      ),
      persistDurableState: !sourceAlreadyDurable,
    );
  }

  Future<bool> captureSavedAs(
    LocalHistoryBufferSnapshot source,
    String destinationPath, {
    required bool destinationExisted,
    String? destinationText,
    TextFormatMetadata? destinationFormat,
    String? destinationDocumentId,
    LocalHistoryPathTarget? destinationTarget,
    String? destinationCaptureId,
    String? saveAsOperationId,
  }) async {
    // Read the staged pair once. A policy or clear while queued may narrow
    // these obligations, but cannot expand them or change their identities.
    final staged = pendingSaveAsOperation(saveAsOperationId);
    if (saveAsOperationId != null && staged == null) return true;
    final accepted = staged?.source;
    source =
        (accepted == null ||
                    accepted.acceptedClearEpoch == null &&
                        accepted.acceptedAt == null
                ? _acceptAtCurrentClearEpoch(source)
                : source.atClearAcceptance(
                    accepted.acceptedClearEpoch,
                    accepted.acceptedAt ??
                        source.acceptedAt ??
                        DateTime.now().toUtc(),
                    accepted.acceptedDocumentId ??
                        source.acceptedDocumentId ??
                        _documentIdsByBuffer[source.bufferId],
                  ))
            .withCaptureId(accepted?.captureId);
    final currentPolicy = policy;
    final recordSource =
        staged?.recordSourceHistory ??
        (currentPolicy.recordingEnabled &&
            !currentPolicy.excludes(source.path));
    final recordDestination =
        staged?.recordDestinationHistory ??
        (currentPolicy.recordingEnabled &&
            !currentPolicy.excludes(destinationPath));
    final historyGeneration = _historyGeneration;
    final bufferGeneration = _bufferGeneration(source.bufferId);
    destinationTarget = staged?.destinationTarget ?? destinationTarget;
    destinationDocumentId =
        staged?.destinationDocumentId ?? destinationDocumentId;
    final saved = staged?.destination;
    final destination = LocalHistoryBufferSnapshot(
      bufferId: source.bufferId,
      displayName: p.basename(destinationPath),
      text: destinationText ?? source.text,
      format: destinationFormat ?? source.format,
      revision: source.revision,
      path: destinationPath,
      captureId: saved?.captureId ?? destinationCaptureId,
      acceptedClearEpoch:
          saved?.acceptedClearEpoch ?? source.acceptedClearEpoch,
      acceptedAt: saved?.acceptedAt ?? source.acceptedAt,
      acceptedDocumentId:
          saved?.acceptedDocumentId ??
          (source.untitled && !destinationExisted
              ? source.acceptedDocumentId
              : null),
    );
    final preserveFirstSaveLineage =
        staged?.firstSaveLineageTransition ??
        source.untitled && !destinationExisted;
    bool sideRemainsEnabled({required bool sourceSide}) {
      final initiallyEnabled = sourceSide ? recordSource : recordDestination;
      final current = policy;
      if (!initiallyEnabled ||
          !current.recordingEnabled ||
          current.excludes(sourceSide ? source.path : destination.path)) {
        return false;
      }
      if (saveAsOperationId == null) return true;
      final operation = _pendingSaveAsOperations[saveAsOperationId];
      if (operation == null || operation.historyCancelled) return false;
      return sourceSide
          ? operation.recordSourceHistory
          : operation.recordDestinationHistory;
    }

    var promotionCompleted = false;
    var retainedSourcePromotion = false;
    var destinationCaptured = false;
    var sourceWorkDetached = false;
    _SaveAsDestinationBinding? destinationBinding;
    final captured = await _enqueue(source.bufferId, () async {
      final sourceDocumentIdAtStart = _documentIdsByBuffer[source.bufferId];
      var sourceDocumentIdForFork = sourceDocumentIdAtStart;
      try {
        if (!_operationIsCurrent(
          source.bufferId,
          historyGeneration,
          bufferGeneration,
        )) {
          return true;
        }
        if (source.untitled && !destinationExisted) {
          final existingSourceId = _documentIdsByBuffer[source.bufferId];
          // Save As freezes and retires any stale destination owner under the
          // shared store lock before writing the new file.
          if (!await _settlePromotionPathDependencies(
            source.bufferId,
            existingSourceId,
            destinationPath,
          )) {
            if (ref.mounted &&
                existingSourceId != null &&
                _documentIdsByBuffer[source.bufferId] == existingSourceId &&
                !_baselines.containsKey(source.bufferId)) {
              if (!_promotions.pending.containsKey(source.bufferId)) {
                _promotions.stage(
                  LocalHistoryPendingIdentityPromotion(
                    bufferId: source.bufferId,
                    documentId: existingSourceId,
                    destinationPath: p.normalize(destinationPath),
                    displayName: p.basename(destinationPath),
                    acceptedClearEpoch: source.acceptedClearEpoch,
                    operationOwnerId: _owner.nextDetachedId(
                      'history-promotion',
                    ),
                  ),
                );
              }
            }
            return false;
          }
          if (!_operationIsCurrent(
            source.bufferId,
            historyGeneration,
            bufferGeneration,
          )) {
            return true;
          }
        }
        final baseline = sideRemainsEnabled(sourceSide: true)
            ? _baselines[source.bufferId]
            : null;
        if (baseline != null &&
            !await _capture(
              baseline,
              LocalHistoryCaptureReason.baseline,
              acceptedHistoryGeneration: historyGeneration,
              acceptedBufferGeneration: bufferGeneration,
            )) {
          return false;
        }
        // Source settlement may have created the stable identity after this
        // Save As began. Remember it before any later source checkpoint can
        // stop the operation; the live binding will eventually belong to the
        // destination.
        sourceDocumentIdForFork = _documentIdsByBuffer[source.bufferId];
        if (sideRemainsEnabled(sourceSide: true) &&
            sourceDocumentIdForFork == null) {
          _baselines.putIfAbsent(source.bufferId, () => source);
          if (!await _capture(
            _baselines[source.bufferId]!,
            LocalHistoryCaptureReason.baseline,
            allowDuringPathTransition: true,
            acceptedHistoryGeneration: historyGeneration,
            acceptedBufferGeneration: bufferGeneration,
          )) {
            return false;
          }
          sourceDocumentIdForFork = _documentIdsByBuffer[source.bufferId];
        }
        // A named-file Save As is a fork. Resolve an earlier untitled-to-source
        // promotion before recording the destination. If storage is still
        // unavailable, detach that source association from the buffer so it can
        // be retried independently without being retargeted to the copy.
        if (!source.untitled &&
            _promotions.pending.containsKey(source.bufferId)) {
          final promotion = _promotions.pending[source.bufferId]!;
          if (sameHistoryPath(source.path, promotion.destinationPath)) {
            promotionCompleted = await _completePendingUntitledPromotion(
              source.bufferId,
              acceptedHistoryGeneration: historyGeneration,
              acceptedBufferGeneration: bufferGeneration,
            );
            if (!_operationIsCurrent(
              source.bufferId,
              historyGeneration,
              bufferGeneration,
            )) {
              return true;
            }
          }
          if (_promotions.pending.containsKey(source.bufferId)) {
            _detachPendingUntitledPromotion(source.bufferId);
            retainedSourcePromotion = true;
          }
        }

        // A checkpoint included in the Save As target belongs to the source
        // lineage. Newer edits remain suspended until the caller publishes the
        // destination path and finishes the path transition.
        final pending = sideRemainsEnabled(sourceSide: true)
            ? _pending[source.bufferId]
            : null;
        if (pending != null &&
            pending.revision <= source.revision &&
            sameHistoryPath(pending.path, source.path)) {
          _timers.cancel(source.bufferId);
          final transactionalPending = pending.withCaptureId(source.captureId);
          _pending[source.bufferId] = transactionalPending;
          await _persistDurableStateNow();
          final pendingCaptured = await _capture(
            transactionalPending,
            LocalHistoryCaptureReason.automaticCheckpoint,
            force: source.captureId != null,
            allowDuringPathTransition: true,
            acceptedHistoryGeneration: historyGeneration,
            acceptedBufferGeneration: bufferGeneration,
          );
          if (!_operationIsCurrent(
            source.bufferId,
            historyGeneration,
            bufferGeneration,
          )) {
            return true;
          }
          if (pendingCaptured) {
            _acknowledgePending(source.bufferId, pending.revision);
          } else {
            _retainPending(transactionalPending);
          }
          if (!pendingCaptured &&
              policy.recordingEnabled &&
              !policy.excludes(pending.path)) {
            if (!source.untitled || destinationExisted) {
              _detachFailedCapturesForFork(
                source,
                sourceDocumentId: sourceDocumentIdForFork,
              );
              sourceWorkDetached = true;
            }
          }
        }

        if ((!source.untitled || destinationExisted) && !sourceWorkDetached) {
          _detachFailedCapturesForFork(
            source,
            sourceDocumentId: sourceDocumentIdForFork,
          );
          sourceWorkDetached = true;
        }

        final sourceDocumentId = _documentIdsByBuffer[source.bufferId];
        if (source.untitled &&
            !destinationExisted &&
            (staged == null ||
                sideRemainsEnabled(sourceSide: true) &&
                    sideRemainsEnabled(sourceSide: false)) &&
            sourceDocumentId != null) {
          _promotions.stage(
            LocalHistoryPendingIdentityPromotion(
              bufferId: source.bufferId,
              documentId: sourceDocumentId,
              destinationPath: p.normalize(destinationPath),
              displayName: p.basename(destinationPath),
              acceptedClearEpoch: source.acceptedClearEpoch,
              operationOwnerId: _owner.nextDetachedId('history-promotion'),
            ),
          );
          promotionCompleted = await _completePendingUntitledPromotion(
            source.bufferId,
            acceptedHistoryGeneration: historyGeneration,
            acceptedBufferGeneration: bufferGeneration,
          );
          if (!_operationIsCurrent(
            source.bufferId,
            historyGeneration,
            bufferGeneration,
          )) {
            return true;
          }
          if (!promotionCompleted) {
            if (saveAsOperationId != null) {
              if (sideRemainsEnabled(sourceSide: false)) {
                _protections[source.bufferId] = HistoryProtection(
                  snapshot: destination,
                  reason: LocalHistoryCaptureReason.saved,
                  bindResult: true,
                  captureId: destination.captureId ?? _owner.nextOperationId(),
                );
              }
              _detachPendingUntitledPromotion(
                source.bufferId,
                retainLiveBinding: true,
              );
              retainedSourcePromotion = true;
            }
            return false;
          }
        }

        if (!sideRemainsEnabled(sourceSide: false)) {
          return true;
        }
        destinationBinding = await _resolveSaveAsDestinationBinding(
          destination,
          stagedTarget: destinationTarget,
          allowedDocumentId: _documentIdsByBuffer[source.bufferId],
        );
        if (destinationBinding!.documentId case final documentId?) {
          _documentIdsByBuffer[source.bufferId] = documentId;
        } else {
          _documentIdsByBuffer.remove(source.bufferId);
        }
        final savedCaptured = await _capture(
          destination,
          LocalHistoryCaptureReason.saved,
          force: destination.captureId != null,
          ignoreBinding: destinationBinding!.documentId == null,
          bindResult: true,
          requireVacantPath: destinationBinding!.requireVacantPath,
          expectedTarget: destinationBinding!.expectedTarget,
          acceptedHistoryGeneration: historyGeneration,
          acceptedBufferGeneration: bufferGeneration,
        );
        if (!_operationIsCurrent(
          source.bufferId,
          historyGeneration,
          bufferGeneration,
        )) {
          return true;
        }
        if (savedCaptured) {
          destinationCaptured = true;
          _acknowledgePending(destination.bufferId, destination.revision);
        }
        return savedCaptured;
      } on Object {
        // The filesystem Save As has already committed before this callback.
        // Source and destination work are handed to detached durable owners in
        // finally, so a transient target-resolution/store failure must not
        // strand the workspace Save As journal or retarget either lineage.
        return false;
      } finally {
        if (_operationIsCurrent(
          source.bufferId,
          historyGeneration,
          bufferGeneration,
        )) {
          final retainedBaseline = _baselines.containsKey(source.bufferId);
          if (source.untitled && !destinationExisted && retainedBaseline) {
            // The first save already succeeded on disk, but the original
            // baseline has no store identity yet. Promote that identity as
            // soon as its original source can be persisted.
            if (sideRemainsEnabled(sourceSide: false)) {
              _baselineSaveDestinations[source.bufferId] = destination;
            }
            _detachFailedCapturesForFork(
              source,
              sourceDocumentId: sourceDocumentIdForFork,
            );
            sourceWorkDetached = true;
          } else if ((!source.untitled || destinationExisted) &&
              !sourceWorkDetached) {
            _detachFailedCapturesForFork(
              source,
              sourceDocumentId: sourceDocumentIdForFork,
            );
          }
          // The filesystem copy already succeeded. If source settlement
          // stopped before the destination capture, keep that destination
          // checkpoint on the live buffer after source-owned work detaches.
          final destinationOwnedByPendingPromotion =
              source.untitled &&
              !destinationExisted &&
              (retainedSourcePromotion ||
                  _promotions.pending.containsKey(source.bufferId) ||
                  retainedBaseline);
          if (!destinationCaptured &&
              sideRemainsEnabled(sourceSide: false) &&
              !destinationOwnedByPendingPromotion) {
            _detachSaveAsDestination(
              destination,
              documentId:
                  destinationBinding?.documentId ?? destinationDocumentId,
              expectedTarget:
                  destinationBinding?.expectedTarget ?? destinationTarget,
            );
          }
        }
        // Save As has already changed the filesystem and buffer path. A named
        // copy (or an overwrite) must detach from its source even if recording
        // was cancelled. Do this inside the queue, before later edits can use
        // the old binding, without removing a newly established association.
        if ((!source.untitled || destinationExisted) &&
            sourceDocumentIdAtStart != null &&
            _documentIdsByBuffer[source.bufferId] == sourceDocumentIdAtStart) {
          if (_promotions.pending[source.bufferId]?.documentId ==
              sourceDocumentIdAtStart) {
            _detachPendingUntitledPromotion(source.bufferId);
            retainedSourcePromotion = true;
          } else {
            _documentIdsByBuffer.remove(source.bufferId);
          }
        } else if (ref.mounted &&
            source.untitled &&
            !destinationExisted &&
            !retainedSourcePromotion &&
            preserveFirstSaveLineage &&
            !policy.excludes(destination.path) &&
            !promotionCompleted &&
            sourceDocumentIdAtStart != null &&
            _documentIdsByBuffer[source.bufferId] == sourceDocumentIdAtStart) {
          // First save commits an identity transition even if optional source
          // capture was cancelled before promotion registration. Keep it for
          // the existing retry/session path. Unlike disabling recording, Clear
          // removes the binding, so it must never reinstall this association.
          if (!_promotions.pending.containsKey(source.bufferId)) {
            _promotions.stage(
              LocalHistoryPendingIdentityPromotion(
                bufferId: source.bufferId,
                documentId: sourceDocumentIdAtStart,
                destinationPath: p.normalize(destinationPath),
                displayName: p.basename(destinationPath),
                acceptedClearEpoch: source.acceptedClearEpoch,
                operationOwnerId: _owner.nextDetachedId('history-promotion'),
              ),
            );
          }
        }
      }
    });
    if (!_operationIsCurrent(
      source.bufferId,
      historyGeneration,
      bufferGeneration,
    )) {
      final operation = _pendingSaveAsOperations[saveAsOperationId];
      if (operation != null &&
          operation.phase == LocalHistoryPathReconciliationPhase.committed) {
        final promotion = _promotions.pending[source.bufferId];
        final livePromotionOwnsTransition =
            operation.firstSaveLineageTransition &&
            promotion != null &&
            promotion.documentId == operation.sourceDocumentId &&
            p.equals(promotion.destinationPath, destinationPath);
        if (livePromotionOwnsTransition) {
          // The live Save As path already installed the durable promotion.
          // A simultaneous policy generation change must not recover the same
          // journal into a second detached promotion owner.
          await completeSavedAsSourceRecovery(operation.operationId);
        } else {
          // A clear or policy change may cancel only one side while this
          // post-filesystem capture is waiting. Transfer the journal's current,
          // narrowed obligations before the workspace retires that journal.
          await recoverCommittedSaveAs(operation);
        }
      }
      return true;
    }
    if (destinationCaptured) {
      final document = state.snapshot.documents
          .where(
            (candidate) =>
                !candidate.deleted &&
                candidate.currentPath != null &&
                p.equals(candidate.currentPath!, destinationPath),
          )
          .firstOrNull;
      if (document != null) _documentIdsByBuffer[source.bufferId] = document.id;
    } else if (!source.untitled ||
        destinationExisted ||
        (!sideRemainsEnabled(sourceSide: false) &&
            !_promotions.pending.containsKey(source.bufferId))) {
      // The filesystem transition already succeeded. Do not let a later
      // checkpoint reuse the source document identity if history was disabled,
      // excluded, or temporarily unavailable during this Save As.
      _documentIdsByBuffer.remove(source.bufferId);
    }
    if (retainedSourcePromotion) {
      _setWarning(LocalHistoryWarningKind.pathChange, source.path);
    }
    return captured;
  }

  void _detachSaveAsDestination(
    LocalHistoryBufferSnapshot destination, {
    required String? documentId,
    required LocalHistoryPathTarget? expectedTarget,
  }) {
    final livePending = _pending[destination.bufferId];
    if (livePending != null &&
        livePending.revision <= destination.revision &&
        sameHistoryPath(livePending.path, destination.path)) {
      _pending.remove(destination.bufferId);
    }
    final owner = _owner.nextDetachedId('history-capture:save-as-destination');
    if (documentId != null) _documentIdsByBuffer[owner] = documentId;
    _protections[owner] = HistoryProtection(
      snapshot: destination.forBuffer(owner),
      reason: LocalHistoryCaptureReason.saved,
      ignoreBinding: documentId == null,
      bindResult: true,
      requireVacantPath: documentId == null,
      expectedTarget: expectedTarget,
      captureId: destination.captureId ?? _owner.nextOperationId(),
    );
    _closedBuffers.add(owner);
    _scheduleCheckpoint(owner);
  }

  Future<_SaveAsDestinationBinding> _resolveSaveAsDestinationBinding(
    LocalHistoryBufferSnapshot destination, {
    required LocalHistoryPathTarget? stagedTarget,
    String? allowedDocumentId,
  }) async {
    final path = destination.path!;
    final targets = await _store.resolvePathTargets(path, recursive: false);
    if (targets.isEmpty) {
      return const _SaveAsDestinationBinding(requireVacantPath: true);
    }
    if (targets.length != 1) {
      throw const LocalHistoryReconciliationConflict();
    }
    final target = targets.single;
    if (target.documentId == allowedDocumentId ||
        (stagedTarget != null &&
            target.documentId == stagedTarget.documentId &&
            p.equals(target.expectedPath, stagedTarget.expectedPath))) {
      return _SaveAsDestinationBinding(
        documentId: target.documentId,
        expectedTarget: target,
      );
    }
    final captureId = destination.captureId;
    final revision = captureId == null
        ? null
        : await _store.readRevision(captureId);
    if (revision == null ||
        revision.summary.documentId != target.documentId ||
        revision.source != destination.text ||
        !_sameHistoryFormat(revision.format, destination.format)) {
      throw const LocalHistoryReconciliationConflict();
    }
    return _SaveAsDestinationBinding(
      documentId: target.documentId,
      expectedTarget: target,
    );
  }

  Future<String?> stageSavedAsSourceRecovery(
    LocalHistoryBufferSnapshot source, {
    required bool destinationExisted,
    LocalHistoryBufferSnapshot? destination,
    String? recoveryOwnerId,
  }) async {
    source = _acceptAtCurrentClearEpoch(source);
    destination = destination == null
        ? null
        : _acceptAtCurrentClearEpoch(destination);
    final acceptedHistoryGeneration = _historyGeneration;
    final acceptedBufferGeneration = _bufferGeneration(source.bufferId);
    if (destination == null) {
      // Compatibility for focused controller tests that only exercise source
      // partitioning. Workspace Save As always supplies the destination.
      if (source.untitled && !destinationExisted) return null;
      final owner = _owner.nextDetachedId('history-capture:save-as');
      _pending[owner] = source.forBuffer(owner);
      if (_documentIdsByBuffer[source.bufferId] case final documentId?) {
        _documentIdsByBuffer[owner] = documentId;
      }
      _closedBuffers.add(owner);
      await _persistDurableStateNow();
      return owner;
    }
    final currentPolicy = policy;
    var recordSource =
        currentPolicy.recordingEnabled && !currentPolicy.excludes(source.path);
    var recordDestination =
        currentPolicy.recordingEnabled &&
        !currentPolicy.excludes(destination.path);
    final currentSourceDocumentId = _documentIdsByBuffer[source.bufferId];
    final prior = _pendingSaveAsOperations.values
        .where(
          (operation) =>
              operation.bufferId == source.bufferId &&
              sameHistoryPath(operation.source.path, source.path) &&
              sameHistoryPath(operation.destination.path, destination!.path) &&
              operation.sourceDocumentId == currentSourceDocumentId,
        )
        .firstOrNull;
    if (prior != null) {
      if (prior.phase == LocalHistoryPathReconciliationPhase.executing &&
          operationOwnerIsDefinitelyDead(prior.operationId)) {
        _pendingSaveAsOperations.remove(prior.operationId);
        _retiredDurableWorkOwnerIds.add(prior.operationId);
      } else {
        throw const LocalHistoryStorageException(
          'A Local History Save As reconciliation is still pending.',
        );
      }
    }
    // Freeze the source lineage before the durable fork journal is written.
    // A path-only retained capture could otherwise bind to a replacement
    // document after a restart.
    await _work.pending(source.bufferId);
    if (!_documentIdsByBuffer.containsKey(source.bufferId) &&
        (source.path != null || source.text.isNotEmpty)) {
      await _enqueue(
        source.bufferId,
        () =>
            _settleBufferWork(source.bufferId, allowDuringPathTransition: true),
      );
      await _work.pending(source.bufferId);
    }
    final settledSourceDocumentId = _documentIdsByBuffer[source.bufferId];
    if (settledSourceDocumentId != null) {
      source = source.withAcceptedDocumentId(
        source.acceptedDocumentId ?? settledSourceDocumentId,
      );
    }
    String? destinationDocumentId;
    LocalHistoryPathTarget? destinationTarget;
    if (destinationExisted && recordDestination) {
      final targets = await _store.resolvePathTargets(
        destination.path!,
        recursive: false,
      );
      if (targets.length != 1) {
        throw const LocalHistoryReconciliationConflict();
      }
      destinationTarget = targets.single;
      destinationDocumentId = destinationTarget.documentId;
    }
    destination = destination.withAcceptedDocumentId(
      source.untitled && !destinationExisted
          ? settledSourceDocumentId
          : destinationDocumentId,
    );
    final latestPolicy = policy;
    recordSource =
        recordSource &&
        latestPolicy.recordingEnabled &&
        !latestPolicy.excludes(source.path);
    recordDestination =
        recordDestination &&
        latestPolicy.recordingEnabled &&
        !latestPolicy.excludes(destination.path);
    final cancelledWhileStaging = !_operationIsCurrent(
      source.bufferId,
      acceptedHistoryGeneration,
      acceptedBufferGeneration,
    );
    if (cancelledWhileStaging) {
      recordSource = false;
      recordDestination = false;
    }
    final operationId = _owner.nextDetachedId('history-save-as');
    final sourceCaptureId = recordSource ? _owner.nextOperationId() : null;
    final destinationCaptureId = recordDestination
        ? _owner.nextOperationId()
        : null;
    _pendingSaveAsOperations[operationId] = LocalHistoryPendingSaveAs(
      operationId: operationId,
      bufferId: source.bufferId,
      sourceDocumentId: _documentIdsByBuffer[source.bufferId],
      source: source.withCaptureId(sourceCaptureId).toRetained(),
      destination: destination.withCaptureId(destinationCaptureId).toRetained(),
      destinationExisted: destinationExisted,
      destinationDocumentId: destinationDocumentId,
      destinationTarget: destinationTarget,
      phase: LocalHistoryPathReconciliationPhase.prepared,
      recoveryOwnerId: recoveryOwnerId,
      recordSourceHistory: recordSource,
      recordDestinationHistory: recordDestination,
      historyCancelled: cancelledWhileStaging,
      firstSaveLineageTransition:
          source.untitled &&
          !destinationExisted &&
          !latestPolicy.excludes(destination.path),
    );
    try {
      await _persistDurableStateNow();
    } on Object {
      _pendingSaveAsOperations.remove(operationId);
      rethrow;
    }
    return operationId;
  }

  Future<bool> beginSavedAsSourceRecovery(String? operationId) async {
    final operation = _pendingSaveAsOperations[operationId];
    if (operation == null) return false;
    final executing = operation.withPhase(
      LocalHistoryPathReconciliationPhase.executing,
    );
    _pendingSaveAsOperations[operation.operationId] = executing;
    try {
      await _persistDurableStateNow();
    } on Object {
      if (identical(
        _pendingSaveAsOperations[operation.operationId],
        executing,
      )) {
        _pendingSaveAsOperations[operation.operationId] = operation;
      }
      rethrow;
    }
    return identical(
      _pendingSaveAsOperations[operation.operationId],
      executing,
    );
  }

  Future<bool> commitSavedAsSourceRecovery(String? operationId) async {
    final operation = _pendingSaveAsOperations[operationId];
    if (operation == null) return false;
    _pendingSaveAsOperations[operation.operationId] = operation.withPhase(
      LocalHistoryPathReconciliationPhase.committed,
    );
    final persisted = await _persistDurableStateNow();
    final current = _pendingSaveAsOperations[operation.operationId];
    return persisted &&
        current?.phase == LocalHistoryPathReconciliationPhase.committed &&
        (current!.firstSaveLineageTransition ||
            !current.historyCancelled &&
                (current.recordSourceHistory ||
                    current.recordDestinationHistory));
  }

  LocalHistoryPendingSaveAs? pendingSaveAsOperation(String? operationId) =>
      operationId == null ? null : _pendingSaveAsOperations[operationId];

  Future<void> cancelSavedAsSourceRecovery(String? owner) async {
    if (owner == null) return;
    final saveAs = _pendingSaveAsOperations[owner];
    if (saveAs != null) {
      if (saveAs.phase == LocalHistoryPathReconciliationPhase.committed &&
          !saveAs.historyCancelled) {
        return;
      }
      _pendingSaveAsOperations.remove(owner);
      _retiredDurableWorkOwnerIds.add(owner);
      await _persistDurableStateNow();
      return;
    }
    _timers.cancel(owner);
    _pending.remove(owner);
    _baselines.remove(owner);
    _baselinesRequiringVacantPath.remove(owner);
    _baselineSaveDestinations.remove(owner);
    _protections.remove(owner);
    _failures.remove(owner);
    _documentIdsByBuffer.remove(owner);
    _closedBuffers.remove(owner);
    _retiredDurableWorkOwnerIds.add(owner);
    await _persistDurableStateNow();
  }

  Future<void> completeSavedAsSourceRecovery(String? operationId) async {
    if (operationId == null) return;
    if (_pendingSaveAsOperations.remove(operationId) != null) {
      _retiredDurableWorkOwnerIds.add(operationId);
      await _persistDurableStateNow();
      return;
    }
    await cancelSavedAsSourceRecovery(operationId);
  }

  Future<void> discardPendingSaveAsRecovery(String operationId) async {
    if (_pendingSaveAsOperations.remove(operationId) != null) {
      _retiredDurableWorkOwnerIds.add(operationId);
      await _persistDurableStateNow();
    }
  }

  Future<bool> capturePath({
    required String path,
    required String text,
    required TextFormatMetadata format,
    required LocalHistoryCaptureReason reason,
    bool force = true,
    bool requireProtection = false,
  }) async {
    final snapshot = _acceptAtCurrentClearEpoch(
      LocalHistoryBufferSnapshot(
        bufferId: 'path:${p.normalize(path)}',
        displayName: p.basename(path),
        text: text,
        format: format,
        revision: 0,
        path: path,
      ),
    );
    if (requireProtection) {
      return _captureProtected(
        snapshot,
        reason,
        force: force,
        ignoreBinding: true,
      );
    }
    final historyGeneration = _historyGeneration;
    final bufferGeneration = _bufferGeneration(snapshot.bufferId);
    return _enqueue(
      snapshot.bufferId,
      () => _capture(
        snapshot,
        reason,
        force: force,
        ignoreBinding: true,
        captureId: snapshot.captureId,
        acceptedHistoryGeneration: historyGeneration,
        acceptedBufferGeneration: bufferGeneration,
      ),
    );
  }

  Future<bool> capturePathBeforeLoss({
    required String path,
    required String text,
    required TextFormatMetadata format,
    required LocalHistoryCaptureReason reason,
  }) {
    if (!policy.recordingEnabled || policy.excludes(path)) {
      return Future.value(true);
    }
    return capturePath(
      path: path,
      text: text,
      format: format,
      reason: reason,
      force: true,
      requireProtection: true,
    );
  }

  List<LocalHistoryPendingIdentityPromotion> get pendingIdentityPromotions =>
      List.unmodifiable(_promotions.pending.values);

  List<LocalHistoryPathReconciliation> get pendingPathReconciliations =>
      _paths.reconciliations;
  List<String> get retiredPathReconciliationIds => _paths.retiredIds;

  List<String> get retiredDurableWorkOwnerIds =>
      List.unmodifiable(_retiredDurableWorkOwnerIds.toList()..sort());

  List<LocalHistoryPendingSaveAs> get pendingSaveAsOperations =>
      List.unmodifiable([
        ..._pendingSaveAsOperations.values,
        ..._externallyOwnedSaveAsOperations.values,
      ]);

  List<LocalHistoryPendingClear> get pendingClearOperations =>
      List.unmodifiable(_pendingClearOperations.values);

  void restoreRetiredPathReconciliationIds(Iterable<String> operationIds) {
    _paths.restoreRetired(operationIds);
  }

  Future<void> retirePreparedPathReconciliation(String operationId) async {
    if (operationId.isEmpty) return;
    _paths.retire(operationId);
    await _persistDurableStateNow();
  }

  void restoreRetiredDurableWorkOwnerIds(Iterable<String> ownerIds) {
    _retiredDurableWorkOwnerIds.addAll(ownerIds.where((id) => id.isNotEmpty));
  }

  Future<bool> restorePendingClearOperations(
    Iterable<LocalHistoryPendingClear> operations,
  ) async {
    for (final operation in operations) {
      if (!_retiredDurableWorkOwnerIds.contains(operation.operationId)) {
        _pendingClearOperations[operation.operationId] = operation;
      }
    }
    return _settlePendingClearOperations();
  }

  Future<bool> _settlePendingClearOperations() async {
    for (final operation in _pendingClearOperations.values.toList()) {
      try {
        if (operation.clearAll) {
          await _store.clearAllOnce(operationId: operation.operationId);
        } else {
          await _store.clearDocumentOnce(
            operationId: operation.operationId,
            documentId: operation.documentId!,
          );
        }
        _publishCommittedClearEpoch(operation.operationId);
        if (!ref.mounted || !await refresh()) return false;
        _pendingClearOperations.remove(operation.operationId);
        _retiredDurableWorkOwnerIds.add(operation.operationId);
        await _persistDurableStateNow();
      } on Object catch (error) {
        _storeWarning = LocalHistoryWarning(
          LocalHistoryWarningKind.unavailable,
          detail: error.toString(),
        );
        _showCaptureFailure();
        return false;
      }
    }
    return true;
  }

  void restorePendingSaveAsOperations(
    Iterable<LocalHistoryPendingSaveAs> operations,
  ) {
    for (final operation in operations) {
      if (!_retiredDurableWorkOwnerIds.contains(operation.operationId)) {
        final prior = _pendingSaveAsOperations[operation.operationId];
        if (prior == null || operation.phase.index >= prior.phase.index) {
          _pendingSaveAsOperations[operation.operationId] = operation;
        }
      }
    }
  }

  void leavePendingSaveAsOwnedExternally(String operationId) {
    final operation = _pendingSaveAsOperations.remove(operationId);
    if (operation != null) {
      _externallyOwnedSaveAsOperations[operationId] = operation;
    }
  }

  Future<void> recoverCommittedSaveAs(
    LocalHistoryPendingSaveAs operation, {
    bool sourceRetainsUntitledLineage = false,
  }) async {
    while (true) {
      final current = _pendingSaveAsOperations[operation.operationId];
      if (current == null) return;
      operation = current;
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
        _pendingSaveAsOperations[operation.operationId] = narrowed;
        await _persistDurableStateNow();
        continue;
      }
      if (!operation.firstSaveLineageTransition &&
          (operation.historyCancelled ||
              !operation.recordSourceHistory &&
                  !operation.recordDestinationHistory)) {
        _pendingSaveAsOperations.remove(operation.operationId);
        _retiredDurableWorkOwnerIds.add(operation.operationId);
        await _persistDurableStateNow();
        return;
      }
      final source = LocalHistoryBufferSnapshot.fromRetained(
        operation.bufferId,
        operation.source,
      );
      final destination = LocalHistoryBufferSnapshot.fromRetained(
        operation.bufferId,
        operation.destination,
      );
      final firstSave = source.untitled && !operation.destinationExisted;
      final continueFirstSaveLineage =
          firstSave &&
          operation.firstSaveLineageTransition &&
          !sourceRetainsUntitledLineage;
      final promotableDocumentId = continueFirstSaveLineage
          ? operation.sourceDocumentId
          : null;
      final liveDestinationOwners = sourceRetainsUntitledLineage
          ? _ownersAssociatedWithPath(
              destination.path!,
            ).where((owner) => owner != operation.bufferId).toSet()
          : const <String>{};
      // A destination tab is published before observeOpened necessarily binds
      // its history identity. Drain that owner's accepted baseline first so
      // Save As recovery cannot race it with a stale vacant-path decision.
      for (final owner in liveDestinationOwners) {
        _timers.cancel(owner);
        await _enqueue(owner, () => _settleBufferWork(owner));
        await _work.pending(owner);
      }
      final liveDestinationDocumentIds = liveDestinationOwners
          .map((owner) => _documentIdsByBuffer[owner])
          .whereType<String>()
          .where((documentId) => documentId != operation.sourceDocumentId)
          .toSet();
      final liveDestinationDocumentId = liveDestinationDocumentIds.length == 1
          ? liveDestinationDocumentIds.single
          : null;
      final pendingLiveDestinationOwner =
          liveDestinationOwners.length == 1 &&
              liveDestinationDocumentIds.isEmpty
          ? liveDestinationOwners.single
          : null;
      _SaveAsDestinationBinding? resolvedDestination;
      if (operation.recordDestinationHistory) {
        resolvedDestination = pendingLiveDestinationOwner != null
            ? null
            : promotableDocumentId != null
            ? _SaveAsDestinationBinding(documentId: promotableDocumentId)
            : await _resolveSaveAsDestinationBinding(
                destination,
                stagedTarget: operation.destinationTarget,
                allowedDocumentId:
                    operation.destinationDocumentId ??
                    liveDestinationDocumentId,
              );
      }
      // A clear or policy change may narrow the durable journal while path
      // resolution is awaiting the shared store. Resolve again from that
      // narrowed operation before installing any detached owners.
      if (!identical(
        _pendingSaveAsOperations[operation.operationId],
        operation,
      )) {
        continue;
      }

      if (continueFirstSaveLineage) {
        final owner = _owner.nextDetachedId('history-promotion:save-as');
        if (promotableDocumentId case final documentId?) {
          // The filesystem first save committed, but the editor did not adopt
          // the destination (for example, another tab claimed it while the
          // workspace open was awaiting). Recovery now transfers this lineage
          // to a detached promotion owner. Keep a still-untitled live buffer
          // from appending later edits to the document being promoted to B.
          if (_documentIdsByBuffer[operation.bufferId] == documentId) {
            _documentIdsByBuffer.remove(operation.bufferId);
          }
          _documentIdsByBuffer[owner] = documentId;
          _promotions.stage(
            LocalHistoryPendingIdentityPromotion(
              bufferId: owner,
              documentId: documentId,
              destinationPath: destination.path!,
              displayName: destination.displayName,
              acceptedClearEpoch: source.acceptedClearEpoch,
              operationOwnerId: owner,
            ),
          );
        } else if (operation.recordSourceHistory && source.text.isNotEmpty) {
          _baselines[owner] = source.forBuffer(owner);
          if (operation.recordDestinationHistory) {
            _baselineSaveDestinations[owner] = destination.forBuffer(owner);
          }
        }
        if (resolvedDestination != null) {
          if (resolvedDestination.documentId case final destinationId?) {
            _documentIdsByBuffer[owner] = destinationId;
          }
          _protections[owner] = HistoryProtection(
            snapshot: destination.forBuffer(owner),
            reason: LocalHistoryCaptureReason.saved,
            ignoreBinding: resolvedDestination.documentId == null,
            allowPathChange: operation.recordSourceHistory,
            bindResult: true,
            requireVacantPath: resolvedDestination.requireVacantPath,
            expectedTarget: resolvedDestination.expectedTarget,
            captureId: destination.captureId ?? _owner.nextOperationId(),
          );
        }
        if (_ownerHasRetainedCaptureWork(owner)) {
          _closedBuffers.add(owner);
          _scheduleCheckpoint(owner);
        }
      } else {
        if (operation.recordSourceHistory) {
          final sourceOwner = _owner.nextDetachedId(
            'history-capture:save-as-source',
          );
          _pending[sourceOwner] = source.forBuffer(sourceOwner);
          if (operation.sourceDocumentId case final documentId?) {
            _documentIdsByBuffer[sourceOwner] = documentId;
          }
          _closedBuffers.add(sourceOwner);
          _scheduleCheckpoint(sourceOwner);
        }
        if (pendingLiveDestinationOwner != null) {
          final destinationOwner = _owner.nextDetachedId(
            'history-capture:save-as-destination',
          );
          _protections[destinationOwner] = HistoryProtection(
            snapshot: destination.forBuffer(destinationOwner),
            reason: LocalHistoryCaptureReason.saved,
            ignoreBinding: true,
            bindResult: true,
            captureId: destination.captureId ?? _owner.nextOperationId(),
          );
          _closedBuffers.add(destinationOwner);
          _scheduleCheckpoint(destinationOwner);
        } else if (resolvedDestination != null) {
          final destinationOwner = _owner.nextDetachedId(
            'history-capture:save-as-destination',
          );
          if (resolvedDestination.documentId case final destinationId?) {
            _documentIdsByBuffer[destinationOwner] = destinationId;
          }
          _protections[destinationOwner] = HistoryProtection(
            snapshot: destination.forBuffer(destinationOwner),
            reason: LocalHistoryCaptureReason.saved,
            ignoreBinding: resolvedDestination.documentId == null,
            bindResult: true,
            requireVacantPath: resolvedDestination.requireVacantPath,
            expectedTarget: resolvedDestination.expectedTarget,
            captureId: destination.captureId ?? _owner.nextOperationId(),
          );
          _closedBuffers.add(destinationOwner);
          _scheduleCheckpoint(destinationOwner);
        }
      }
      _pendingSaveAsOperations.remove(operation.operationId);
      _retiredDurableWorkOwnerIds.add(operation.operationId);
      await _persistDurableStateNow();
      return;
    }
  }

  List<LocalHistoryRetainedCapture> get retainedDetachedCaptures =>
      List.unmodifiable([
        for (final owner in _workOwners)
          if (owner.startsWith('history-capture:') ||
              owner.startsWith('history-promotion:'))
            LocalHistoryRetainedCapture(
              ownerId: owner,
              documentId: _documentIdsByBuffer[owner],
              baseline: _baselines[owner]?.toRetained(),
              pending: _pending[owner]?.toRetained(),
              baselineSaveDestination: _baselineSaveDestinations[owner]
                  ?.toRetained(),
              protection: _protections[owner]?.toRetained(),
              baselineRequiresVacantPath: _baselinesRequiringVacantPath
                  .contains(owner),
            ),
      ]);

  void restoreRetainedDetachedCaptures(
    Iterable<LocalHistoryRetainedCapture> captures,
  ) {
    final currentPolicy = policy;
    for (final capture in captures) {
      final owner = capture.ownerId;
      if (_retiredDurableWorkOwnerIds.contains(owner)) continue;
      if (operationOwnerIsLiveOtherProcess(owner)) {
        _externallyOwnedRetainedCaptures[owner] = capture;
        continue;
      }
      if (!currentPolicy.recordingEnabled) {
        _retiredDurableWorkOwnerIds.add(owner);
        continue;
      }
      if (_hasOutstandingWork(owner)) continue;
      if (capture.documentId case final documentId?) {
        _documentIdsByBuffer[owner] = documentId;
      }
      if (capture.baseline case final snapshot?) {
        _baselines[owner] = LocalHistoryBufferSnapshot.fromRetained(
          owner,
          snapshot,
        );
        if (capture.baselineRequiresVacantPath) {
          _baselinesRequiringVacantPath.add(owner);
        }
      }
      if (capture.pending case final snapshot?) {
        _pending[owner] = LocalHistoryBufferSnapshot.fromRetained(
          owner,
          snapshot,
        );
      }
      if (capture.baselineSaveDestination case final snapshot?) {
        _baselineSaveDestinations[owner] =
            LocalHistoryBufferSnapshot.fromRetained(owner, snapshot);
      }
      if (capture.protection case final protection?) {
        _protections[owner] = HistoryProtection.fromRetained(owner, protection);
      }
      _removeExcludedCaptureSides(owner);
      if (_hasOutstandingWork(owner)) {
        _closedBuffers.add(owner);
        _scheduleCheckpoint(owner);
      }
    }
  }

  bool hasPendingIdentityPromotion(String bufferId) =>
      _promotions.pending.containsKey(bufferId);

  void restorePendingIdentityPromotion(
    LocalHistoryPendingIdentityPromotion promotion,
  ) {
    final restored = _promotions.restore(
      promotion,
      retired: _retiredDurableWorkOwnerIds,
      liveElsewhere: operationOwnerIsLiveOtherProcess,
    );
    if (restored != null) {
      _documentIdsByBuffer[restored.bufferId] = restored.documentId;
    }
  }

  Future<bool> restorePendingPathReconciliations(
    Iterable<LocalHistoryPathReconciliation> reconciliations,
  ) async {
    for (final reconciliation in reconciliations) {
      final operation = _paths.restore(reconciliation);
      if (operation != null && operation.committed) {
        if (operation case final HistoryPathRemap remap) {
          final owners = _ownersAssociatedWithPath(remap.sourcePath);
          operation.affectedOwners.addAll(owners);
          _remapRetainedAssociations(
            remap.sourcePath,
            remap.destinationPath,
            owners: owners,
          );
        }
      }
    }
    if (_paths.pending.isEmpty) return true;
    for (final operation in _paths.pending.where((op) => !op.committed)) {
      operation
        ..retryable = false
        ..errorDetail = 'Filesystem outcome requires reconciliation.';
    }
    _showCaptureFailure();
    final settled = await _enqueue(
      _pathRemapOwner,
      _settlePendingPathOperations,
    );
    if (!settled) _scheduleCheckpoint(_pathRemapOwner);
    return settled;
  }

  Future<bool> flushBuffer(DocumentBuffer buffer) async {
    _settling++;
    try {
      _timers.cancel(buffer.id);
      await _enqueue(buffer.id, () => _settleBufferWork(buffer.id));
      // Include work accepted while settlement was awaiting storage. It is
      // owned by the queue even before observeEdit installs its checkpoint.
      await _work.pending(buffer.id);
      return !_hasOutstandingWork(buffer.id);
    } finally {
      _settling--;
      for (final id in _workOwners) {
        _scheduleCheckpoint(id);
      }
    }
  }

  Future<bool> flushPendingIdentityPromotions() async {
    _settling++;
    try {
      await _work.drain(whileCurrent: () => ref.mounted);
      final owners = {
        ..._promotions.pending.keys,
        ..._baselineSaveDestinations.keys,
      };
      for (final bufferId in owners) {
        _timers.cancel(bufferId);
        await _enqueue(bufferId, () => _settleBufferWork(bufferId));
        await _work.pending(bufferId);
      }
      await _work.drain(whileCurrent: () => ref.mounted);
      return owners.every((id) => !_hasOutstandingWork(id)) &&
          _promotions.pending.isEmpty &&
          _baselineSaveDestinations.isEmpty;
    } finally {
      _settling--;
      for (final id in _workOwners) {
        _scheduleCheckpoint(id);
      }
    }
  }

  Future<bool> flushAll(Iterable<DocumentBuffer> buffers) async {
    _settling++;
    try {
      _timers.cancelTimers();
      if (!await _settlePendingClearOperations()) return false;
      // Drain accepted work once; timers are suspended for the entire flush.
      await _work.drain(whileCurrent: () => ref.mounted);
      final owners = {...buffers.map((b) => b.id), ..._workOwners};
      for (final id in owners) {
        await _enqueue(id, () => _settleBufferWork(id));
      }
      await _work.drain(whileCurrent: () => ref.mounted);
      return _workOwners.isEmpty &&
          _pendingSaveAsOperations.isEmpty &&
          _pendingClearOperations.isEmpty;
    } finally {
      _settling--;
      for (final id in _workOwners) {
        _scheduleCheckpoint(id);
      }
    }
  }

  Set<String> get _workOwners => {
    ..._baselines.keys,
    ..._baselineSaveDestinations.keys,
    ..._pending.keys,
    ..._protections.keys,
    ..._promotions.pending.keys,
    ..._work.keys,
    if (_paths.pending.isNotEmpty) _pathRemapOwner,
    for (final operation in _paths.pending) ...operation.affectedOwners,
  };

  bool _hasOutstandingWork(String id) => _workOwners.contains(id);

  Future<void> _settleBufferWork(
    String id, {
    bool automatic = false,
    bool allowDuringPathTransition = false,
  }) async {
    if (id == _pathRemapOwner) {
      if (!automatic || _hasRetryableWork(id)) {
        await _settlePendingPathOperations(automatic: automatic);
      }
      return;
    }
    if (_pathOperationBlocksOwner(id) &&
        !await _enqueue(_pathRemapOwner, _settlePendingPathOperations)) {
      return;
    }
    final historyGeneration = _historyGeneration;
    final bufferGeneration = _bufferGeneration(id);
    bool current() =>
        _operationIsCurrent(id, historyGeneration, bufferGeneration);
    final baseline = _baselines[id];
    if (automatic && !_hasRetryableWork(id)) return;
    if (baseline != null &&
        !await _capture(
          baseline,
          LocalHistoryCaptureReason.baseline,
          acceptedHistoryGeneration: historyGeneration,
          acceptedBufferGeneration: bufferGeneration,
        )) {
      return;
    }
    if (!current()) return;
    if (!await _completePendingUntitledPromotion(
      id,
      acceptedHistoryGeneration: historyGeneration,
      acceptedBufferGeneration: bufferGeneration,
    )) {
      return;
    }
    if (!current()) return;
    var protection = _protections[id];
    if (protection != null &&
        protection.reason == LocalHistoryCaptureReason.saved &&
        id.startsWith('history-capture:save-as-destination')) {
      try {
        final binding = await _resolveSaveAsDestinationBinding(
          protection.snapshot,
          stagedTarget: protection.expectedTarget,
          allowedDocumentId: _documentIdsByBuffer[id],
        );
        if (binding.documentId case final documentId?) {
          _documentIdsByBuffer[id] = documentId;
        } else {
          _documentIdsByBuffer.remove(id);
        }
        protection = HistoryProtection(
          snapshot: protection.snapshot,
          reason: protection.reason,
          force: protection.force,
          ignoreBinding: binding.documentId == null,
          allowPathChange: protection.allowPathChange,
          bindResult: protection.bindResult,
          requireVacantPath: binding.requireVacantPath,
          expectedTarget: binding.expectedTarget,
          captureId: protection.captureId,
        );
        _protections[id] = protection;
      } on Object {
        // The normal capture path records and owns the reconciliation warning.
      }
    }
    if (protection != null &&
        (!automatic ||
            _failures
                    .getFailure(id, HistoryFailureStage.protection)
                    ?.retryable !=
                false) &&
        !await _capture(
          protection.snapshot,
          protection.reason,
          force: protection.force,
          ignoreBinding: protection.ignoreBinding,
          allowPathChange: protection.allowPathChange,
          bindResult: protection.bindResult,
          requireVacantPath: protection.requireVacantPath,
          expectedTarget: protection.expectedTarget,
          retainedProtection: true,
          captureId: protection.captureId,
          acceptedHistoryGeneration: historyGeneration,
          acceptedBufferGeneration: bufferGeneration,
        )) {
      return;
    }
    if (!current()) return;
    final pending = _pending[id];
    if (pending != null &&
        (!automatic ||
            _failures
                    .getFailure(id, HistoryFailureStage.checkpoint)
                    ?.retryable !=
                false)) {
      await _capturePending(
        id,
        pending,
        allowDuringPathTransition: allowDuringPathTransition,
        acceptedHistoryGeneration: historyGeneration,
        acceptedBufferGeneration: bufferGeneration,
      );
    }
  }

  /// Keeps unresolved history work owned by this session after its editor tab
  /// closes. Retryable work continues on the checkpoint cadence; all pending
  /// work remains part of [flushAll] shutdown settlement.
  Future<void> handleBufferClosed(
    String bufferId, {
    required bool historySettled,
  }) async {
    final durableBefore = captureJournal().fingerprint;
    _closedBuffers.add(bufferId);
    // The caller's result describes an earlier instant. Accepted work may
    // have arrived since then, so retirement uses the actual owned work.
    if (!_hasOutstandingWork(bufferId)) {
      _retireClosedBuffer(bufferId);
    } else {
      final detached = _detachClosedBufferWork(bufferId);
      _scheduleCheckpoint(detached);
    }
    _showCaptureFailure();
    await _persistDurableStateIfChanged(durableBefore);
  }

  String _detachClosedBufferWork(String bufferId) {
    final detached = _owner.nextDetachedId('history-capture:closed:$bufferId');
    void moveSnapshot(Map<String, LocalHistoryBufferSnapshot> values) {
      final snapshot = values.remove(bufferId);
      if (snapshot != null) values[detached] = snapshot.forBuffer(detached);
    }

    moveSnapshot(_pending);
    moveSnapshot(_baselines);
    if (_baselinesRequiringVacantPath.remove(bufferId)) {
      _baselinesRequiringVacantPath.add(detached);
    }
    moveSnapshot(_baselineSaveDestinations);
    final protection = _protections.remove(bufferId);
    if (protection != null) {
      _protections[detached] = protection.withSnapshot(
        protection.snapshot.forBuffer(detached),
      );
    }
    final promotion = _promotions.take(bufferId);
    if (promotion != null) {
      _promotions.stage(promotion.forBuffer(detached));
      _retiredDurableWorkOwnerIds.add(bufferId);
    }
    _failures.transfer(bufferId, detached);
    final documentId = _documentIdsByBuffer.remove(bufferId);
    if (documentId != null) _documentIdsByBuffer[detached] = documentId;
    _transferPathOperationOwner(bufferId, detached);
    _timers.cancel(bufferId);
    _closedBuffers
      ..remove(bufferId)
      ..add(detached);
    return detached;
  }

  /// Transfers already-accepted work away from a live editor owner after the
  /// filesystem path has disappeared. The detached owner is session-durable,
  /// so a crash between path reconciliation and retry cannot discard the only
  /// protective copy.
  void retainBufferWorkAfterCommittedPathLoss(String bufferId) {
    if (_ownerHasRetainedCaptureWork(bufferId)) {
      final documentId = _documentIdsByBuffer[bufferId];
      _detachClosedBufferWork(bufferId);
      // The retained protection needs an independent retry owner, but the
      // still-open recovery editor continues to represent the same deleted
      // lineage. Keep that stable identity in its session entry so a restart
      // cannot create a second live history owner for the missing pathname.
      if (documentId != null) _documentIdsByBuffer[bufferId] = documentId;
    }
  }

  void _retireClosedBuffer(String id) {
    _invalidateBufferWork(id);
    _documentIdsByBuffer.remove(id);
    _closedBuffers.remove(id);
    if (id.startsWith('history-capture:') ||
        id.startsWith('history-promotion:')) {
      _retiredDurableWorkOwnerIds.add(id);
    }
  }

  Future<List<LocalHistoryPathTarget>> preparePathReconciliation(
    String path, {
    required bool recursive,
  }) async {
    await _settlePathSourceWork(path, allowDuringPathTransition: true);
    return _targetsAtProjectedPath(path, recursive: recursive);
  }

  bool operationOwnerIsDefinitelyDead(String id) => _owner.isDefinitelyDead(id);
  bool operationOwnerIsLiveOtherProcess(String id) =>
      _owner.isLiveOtherProcess(id);

  Future<T> runStagedPathRemap<T>({
    required String sourcePath,
    required String destinationPath,
    Iterable<LocalHistoryPathTarget>? preparedTargets,
    String? boundBufferId,
    required Future<T> Function() filesystemOperation,
    required bool Function(T result) didCommit,
    Future<bool> Function()? committedAfterError,
    void Function(String? operationId)? onOperationStaged,
    bool filesystemAlreadyCommitted = false,
  }) => _runStagedPathOperation(
    kind: LocalHistoryPathReconciliationKind.remap,
    sourcePath: sourcePath,
    destinationPath: destinationPath,
    recursive: true,
    preparedTargets: preparedTargets,
    boundBufferId: boundBufferId,
    filesystemOperation: filesystemOperation,
    didCommit: didCommit,
    committedAfterError: committedAfterError,
    onOperationStaged: onOperationStaged,
    filesystemAlreadyCommitted: filesystemAlreadyCommitted,
  );

  Future<T> runStagedPathDeletion<T>({
    required String path,
    required bool recursive,
    Iterable<LocalHistoryPathTarget>? preparedTargets,
    String? boundBufferId,
    required Future<T> Function() filesystemOperation,
    required bool Function(T result) didCommit,
    Future<bool> Function()? committedAfterError,
    String? commitEvidenceOperationId,
    void Function(String? operationId)? onOperationStaged,
    bool filesystemAlreadyCommitted = false,
  }) => _runStagedPathOperation(
    kind: LocalHistoryPathReconciliationKind.deletion,
    sourcePath: path,
    recursive: recursive,
    preparedTargets: preparedTargets,
    boundBufferId: boundBufferId,
    filesystemOperation: filesystemOperation,
    didCommit: didCommit,
    committedAfterError: committedAfterError,
    commitEvidenceOperationId: commitEvidenceOperationId,
    onOperationStaged: onOperationStaged,
    filesystemAlreadyCommitted: filesystemAlreadyCommitted,
  );

  Future<T> _runStagedPathOperation<T>({
    required LocalHistoryPathReconciliationKind kind,
    required String sourcePath,
    String? destinationPath,
    required bool recursive,
    Iterable<LocalHistoryPathTarget>? preparedTargets,
    String? boundBufferId,
    required Future<T> Function() filesystemOperation,
    required bool Function(T result) didCommit,
    Future<bool> Function()? committedAfterError,
    String? commitEvidenceOperationId,
    void Function(String? operationId)? onOperationStaged,
    bool filesystemAlreadyCommitted = false,
    bool retryAfterPreflightRefresh = true,
  }) async {
    final normalizedSource = p.normalize(sourcePath);
    final normalizedDestination = destinationPath == null
        ? null
        : p.normalize(destinationPath);
    final frozenPreparedTargets = preparedTargets?.toList(growable: false);
    // Settle namespace and explicitly frozen identity dependencies before
    // resolving current path owners. Those predecessors can move an identity
    // away from this path, making a later operation on it independent.
    if (!await _settlePathOperationDependencies(
      HistoryPathScope(
        kind: kind,
        sourcePath: normalizedSource,
        destinationPath: normalizedDestination,
        recursive: recursive,
        targets: frozenPreparedTargets ?? const [],
        documentIds: {
          if (boundBufferId != null)
            if (_documentIdsByBuffer[boundBufferId] case final documentId?)
              documentId,
        },
        ownerIds: {if (boundBufferId != null) boundBufferId},
      ),
    )) {
      throw const LocalHistoryStorageException(
        'An earlier Local History path reconciliation is still pending.',
      );
    }
    final dependencyOwners = <String>{
      ..._ownersAssociatedWithPath(normalizedSource),
      if (normalizedDestination != null)
        ..._ownersAssociatedWithPath(normalizedDestination),
      if (boundBufferId != null) boundBufferId,
    };
    final dependencyTargets = <LocalHistoryPathTarget>[
      ...?frozenPreparedTargets,
      ...await _store.resolvePathTargets(
        normalizedSource,
        recursive: recursive,
      ),
      if (normalizedDestination != null)
        ...await _store.resolvePathTargets(
          normalizedDestination,
          recursive: recursive,
        ),
    ];
    final dependencyScope = HistoryPathScope(
      kind: kind,
      sourcePath: normalizedSource,
      destinationPath: normalizedDestination,
      recursive: recursive,
      targets: dependencyTargets,
      documentIds: {
        for (final owner in dependencyOwners)
          if (_documentIdsByBuffer[owner] case final documentId?) documentId,
      },
      ownerIds: dependencyOwners,
    );
    if (!await _settlePathOperationDependencies(dependencyScope)) {
      throw const LocalHistoryStorageException(
        'An earlier Local History path reconciliation is still pending.',
      );
    }
    final boundDocumentIdAtEntry = boundBufferId == null
        ? null
        : _documentIdsByBuffer[boundBufferId];
    final settlementOwners = <String>{
      ..._ownersAssociatedWithPath(normalizedSource),
      if (boundBufferId != null) boundBufferId,
    };
    final ownerBindingsAtEntry = {
      for (final owner in settlementOwners) owner: _documentIdsByBuffer[owner],
    };
    await _settlePathSourceWork(
      normalizedSource,
      allowDuringPathTransition: true,
    );
    final newlyBoundDocumentIds = <String>{};
    for (final owner in settlementOwners) {
      final documentId = _documentIdsByBuffer[owner];
      if (ownerBindingsAtEntry[owner] == null && documentId != null) {
        newlyBoundDocumentIds.add(documentId);
      }
    }
    final boundDocumentIdAfterSettlement = boundBufferId == null
        ? null
        : _documentIdsByBuffer[boundBufferId];
    final boundTargetsAfterSettlement = boundBufferId == null
        ? null
        : boundDocumentIdAtEntry == null &&
              boundDocumentIdAfterSettlement == null &&
              filesystemAlreadyCommitted
        ? const <LocalHistoryPathTarget>[]
        : boundDocumentIdAtEntry == null &&
              boundDocumentIdAfterSettlement == null
        ? null
        : boundPathReconciliationTargets(
                boundBufferId,
                normalizedSource,
                recursive: recursive,
              )
              .where(
                (target) =>
                    target.documentId ==
                    (boundDocumentIdAtEntry ?? boundDocumentIdAfterSettlement),
              )
              .toList(growable: false);
    var effectiveTargets = boundTargetsAfterSettlement ?? frozenPreparedTargets;
    if (frozenPreparedTargets != null &&
        (boundBufferId == null || boundDocumentIdAtEntry == null)) {
      final prepared = frozenPreparedTargets;
      final current = await _store.resolvePathTargets(
        normalizedSource,
        recursive: recursive,
      );
      final preparedById = {
        for (final target in prepared) target.documentId: target,
      };
      if (current.every((target) {
        final prior = preparedById[target.documentId];
        return (prior != null &&
                p.equals(prior.expectedPath, target.expectedPath)) ||
            newlyBoundDocumentIds.contains(target.documentId);
      })) {
        // Source settlement may advance the exact lineage that was frozen at
        // the filesystem event boundary. Rebase those same IDs and paths,
        // retaining absent targets so an operation already applied by another
        // process remains idempotent. A replacement has a different ID and
        // therefore still conflicts atomically in the store.
        final currentById = {
          for (final target in current) target.documentId: target,
        };
        effectiveTargets = [
          for (final prior in prepared) currentById[prior.documentId] ?? prior,
          for (final target in current)
            if (!preparedById.containsKey(target.documentId) &&
                newlyBoundDocumentIds.contains(target.documentId))
              target,
        ];
      }
    }
    HistoryPathOperation? staged;
    var filesystemCallStarted = false;
    var filesystemCommitted = false;
    late T result;
    try {
      result = await _store.runPathReconciliation<T>(
        kind: kind,
        sourcePath: normalizedSource,
        destinationPath: normalizedDestination,
        recursive: recursive,
        preparedTargets: effectiveTargets,
        operation: (targets) async {
          final owners = _ownersAssociatedWithPath(normalizedSource);
          // Source settlement can bind a previously unknown identity, and
          // another caller can queue work while the store lock is awaited.
          // Recheck the actual frozen targets before publishing filesystem
          // changes; reconciliation cannot be retried inside the store lock.
          final actualScope = HistoryPathScope(
            kind: kind,
            sourcePath: normalizedSource,
            destinationPath: normalizedDestination,
            recursive: recursive,
            targets: [...dependencyTargets, ...targets],
            documentIds: {
              ...dependencyScope.documentIds,
              if (boundBufferId != null)
                if (_documentIdsByBuffer[boundBufferId] case final documentId?)
                  documentId,
            },
            ownerIds: {...dependencyOwners, ...owners},
          );
          if (_paths.pending.any(
            (operation) =>
                !operation.settled &&
                operation.scope.conflictsWith(actualScope),
          )) {
            throw const LocalHistoryStorageException(
              'An earlier Local History path reconciliation is still pending.',
            );
          }
          staged = switch (kind) {
            LocalHistoryPathReconciliationKind.remap => HistoryPathRemap(
              operationId: _owner.nextOperationId(),
              committed: false,
              retainUntilAcknowledged: true,
              sourcePath: normalizedSource,
              destinationPath: normalizedDestination!,
              affectedOwners: owners,
              targets: targets,
            ),
            LocalHistoryPathReconciliationKind.deletion => HistoryPathDeletion(
              operationId: _owner.nextOperationId(),
              committed: false,
              retainUntilAcknowledged: true,
              path: normalizedSource,
              recursive: recursive,
              affectedOwners: owners,
              targets: targets,
              commitEvidenceOperationId: commitEvidenceOperationId,
            ),
          };
          if (staged!.targets.isEmpty && owners.isEmpty) {
            staged = null;
          } else {
            _paths.add(staged!);
            final preparedPersisted = await _persistDurableStateNow();
            final operation = staged!;
            final stillPrepared =
                _paths.pending.contains(operation) &&
                operation.phase == LocalHistoryPathReconciliationPhase.prepared;
            if (!preparedPersisted || !stillPrepared) {
              throw const LocalHistoryStorageException(
                'Local History path reconciliation could not be journaled.',
              );
            }
          }
          onOperationStaged?.call(staged?.operationId);
          if (staged case final operation?) {
            operation.phase = LocalHistoryPathReconciliationPhase.executing;
            final executingPersisted = await _persistDurableStateNow();
            final stillExecuting =
                _paths.pending.contains(operation) &&
                operation.phase ==
                    LocalHistoryPathReconciliationPhase.executing;
            if (!executingPersisted || !stillExecuting) {
              throw const LocalHistoryStorageException(
                'Local History path operation did not start because its '
                'execution journal could not be persisted.',
              );
            }
          }
          filesystemCallStarted = true;
          final value = await filesystemOperation();
          result = value;
          filesystemCommitted = didCommit(value);
          if (filesystemCommitted) {
            final operation = staged;
            if (operation == null) return value;
            if (operation case final HistoryPathRemap remap) {
              final currentOwners = _ownersAssociatedWithPath(remap.sourcePath);
              operation.affectedOwners.addAll(currentOwners);
              _remapRetainedAssociations(
                remap.sourcePath,
                remap.destinationPath,
                owners: currentOwners,
              );
            }
            operation
              ..phase = LocalHistoryPathReconciliationPhase.committed
              ..retryable = true
              ..errorDetail = null;
            await _persistDurableStateNow();
          }
          return value;
        },
        didCommit: didCommit,
      );
      final operation = staged;
      if (didCommit(result)) {
        if (operation != null) {
          operation.applied = true;
          if (!await refresh()) {
            operation
              ..retryable = true
              ..errorDetail =
                  'Committed Local History reconciliation refresh pending.';
            await _persistDurableStateNow();
            _scheduleCheckpoint(_pathRemapOwner);
            _showCaptureFailure();
          }
        }
      } else if (operation != null) {
        if (_paths.complete(operation)) {
          await _persistDurableStateNow();
        }
      }
      return result;
    } on Object catch (error) {
      final operation = staged;
      if (operation != null) {
        var confirmedCommit = filesystemCommitted;
        if (!confirmedCommit && filesystemCallStarted) {
          try {
            confirmedCommit = await committedAfterError?.call() ?? false;
          } on Object {
            confirmedCommit = false;
          }
        }
        final ambiguousRecursiveDeletion =
            !confirmedCommit &&
            filesystemCallStarted &&
            kind == LocalHistoryPathReconciliationKind.deletion &&
            recursive;
        if (confirmedCommit) {
          operation
            ..phase = LocalHistoryPathReconciliationPhase.committed
            ..retryable = true
            ..errorDetail = 'Committed Local History reconciliation pending.';
          try {
            await _persistDurableStateNow();
          } on Object {
            // The earlier prepared/executing journal still preserves recovery.
          }
          final settled = await _enqueue(
            _pathRemapOwner,
            _settlePendingPathOperations,
          );
          if (!settled) _scheduleCheckpoint(_pathRemapOwner);
        } else if (ambiguousRecursiveDeletion) {
          operation
            ..phase = LocalHistoryPathReconciliationPhase.executing
            ..retryable = false
            ..errorDetail =
                'A recursive filesystem deletion stopped before its outcome '
                'could be established.';
          try {
            await _persistDurableStateNow();
          } on Object {
            // The already-persisted executing record retains the ambiguity.
          }
        } else {
          _paths.complete(operation);
          try {
            await _persistDurableStateNow();
          } on Object {
            // A persisted prepared record is harmless and cancels on restart.
          }
        }
        if (confirmedCommit || ambiguousRecursiveDeletion) {
          _scheduleCheckpoint(_pathRemapOwner);
          _showCaptureFailure();
        }
        if (confirmedCommit) return result;
      }
      if (operation == null &&
          error is LocalHistoryReconciliationConflict &&
          filesystemAlreadyCommitted) {
        final value = await filesystemOperation();
        if (!didCommit(value)) return value;
        final owners = _ownersAssociatedWithPath(normalizedSource);
        final targets = List<LocalHistoryPathTarget>.unmodifiable(
          effectiveTargets ?? const <LocalHistoryPathTarget>[],
        );
        final retained = switch (kind) {
          LocalHistoryPathReconciliationKind.remap => HistoryPathRemap(
            operationId: _owner.nextOperationId(),
            committed: true,
            retainUntilAcknowledged: true,
            sourcePath: normalizedSource,
            destinationPath: normalizedDestination!,
            affectedOwners: owners,
            targets: targets,
          ),
          LocalHistoryPathReconciliationKind.deletion => HistoryPathDeletion(
            operationId: _owner.nextOperationId(),
            committed: true,
            retainUntilAcknowledged: true,
            path: normalizedSource,
            recursive: recursive,
            affectedOwners: owners,
            targets: targets,
            commitEvidenceOperationId: commitEvidenceOperationId,
          ),
        };
        retained
          ..phase = LocalHistoryPathReconciliationPhase.committed
          ..retryable = false
          ..errorDetail =
              'Committed Local History reconciliation conflicts with newer '
              'history at the original path.';
        if (retained case final HistoryPathRemap remap) {
          _remapRetainedAssociations(
            remap.sourcePath,
            remap.destinationPath,
            owners: owners,
          );
        }
        _paths.add(retained);
        onOperationStaged?.call(retained.operationId);
        await _persistDurableStateNow();
        _showCaptureFailure();
        return value;
      }
      if (operation == null &&
          error is LocalHistoryReconciliationConflict &&
          retryAfterPreflightRefresh &&
          boundBufferId != null &&
          preparedTargets == null) {
        await refresh();
        return _runStagedPathOperation(
          kind: kind,
          sourcePath: sourcePath,
          destinationPath: destinationPath,
          recursive: recursive,
          preparedTargets: effectiveTargets,
          boundBufferId: boundBufferId,
          filesystemOperation: filesystemOperation,
          didCommit: didCommit,
          committedAfterError: committedAfterError,
          commitEvidenceOperationId: commitEvidenceOperationId,
          onOperationStaged: onOperationStaged,
          filesystemAlreadyCommitted: filesystemAlreadyCommitted,
          retryAfterPreflightRefresh: false,
        );
      }
      rethrow;
    }
  }

  Future<String?> stagePathRemap(
    String sourcePath,
    String destinationPath, {
    required Iterable<LocalHistoryPathTarget> targets,
  }) async {
    final owners = _ownersAssociatedWithPath(sourcePath);
    final operation = HistoryPathRemap(
      operationId: _owner.nextOperationId(),
      committed: false,
      retainUntilAcknowledged: true,
      sourcePath: p.normalize(sourcePath),
      destinationPath: p.normalize(destinationPath),
      affectedOwners: owners,
      targets: targets,
    );
    if (operation.targets.isEmpty && owners.isEmpty) return null;
    _paths.add(operation);
    await _persistDurableStateNow();
    return operation.operationId;
  }

  Future<String?> stagePathDeletion(
    String path, {
    required bool recursive,
    required Iterable<LocalHistoryPathTarget> targets,
  }) async {
    final normalized = p.normalize(path);
    final owners = _ownersAssociatedWithPath(normalized);
    final operation = HistoryPathDeletion(
      operationId: _owner.nextOperationId(),
      committed: false,
      retainUntilAcknowledged: true,
      path: normalized,
      recursive: recursive,
      affectedOwners: owners,
      targets: targets,
    );
    if (operation.targets.isEmpty && owners.isEmpty) return null;
    _paths.add(operation);
    await _persistDurableStateNow();
    return operation.operationId;
  }

  Future<void> commitStagedPathOperation(String? operationId) async {
    if (operationId == null) return;
    final operation = _paths.find(operationId);
    if (operation == null || operation.committed) return;
    if (operation case final HistoryPathRemap remap) {
      final owners = _ownersAssociatedWithPath(remap.sourcePath);
      operation.affectedOwners.addAll(owners);
      _remapRetainedAssociations(
        remap.sourcePath,
        remap.destinationPath,
        owners: owners,
      );
    }
    operation
      ..phase = LocalHistoryPathReconciliationPhase.committed
      ..retryable = true
      ..errorDetail = null;
    // The committed intent reaches the session before store reconciliation.
    await _persistDurableStateNow();
    final settled = await _enqueue(
      _pathRemapOwner,
      _settlePendingPathOperations,
    );
    if (!settled) _scheduleCheckpoint(_pathRemapOwner);
  }

  Future<void> acknowledgeStagedPathOperation(String? operationId) async {
    if (operationId == null) return;
    final operation = _paths.find(operationId);
    if (operation == null) return;
    operation.acknowledgementRequested = true;
    if (!operation.applied || operation.errorDetail != null) {
      await _persistDurableStateNow();
      if (operation.retryable) _scheduleCheckpoint(_pathRemapOwner);
      return;
    }
    _paths.complete(operation);
    for (final owner in operation.affectedOwners) {
      if (_closedBuffers.contains(owner) && !_hasOutstandingWork(owner)) {
        _retireClosedBuffer(owner);
      } else {
        _scheduleCheckpoint(owner);
      }
    }
    _showCaptureFailure();
    await _persistDurableStateNow();
  }

  Future<void> cancelStagedPathOperation(String? operationId) async {
    if (operationId == null) return;
    if (_paths.cancelPrepared(operationId)) {
      _showCaptureFailure();
      await _persistDurableStateNow();
    }
  }

  List<LocalHistoryPathTarget> boundPathReconciliationTargets(
    String bufferId,
    String path, {
    required bool recursive,
  }) {
    final documentId = _documentIdsByBuffer[bufferId];
    if (documentId == null) return const [];
    final document = state.snapshot.documents
        .where((candidate) => candidate.id == documentId)
        .firstOrNull;
    final currentPath = document?.currentPath;
    if (document == null ||
        document.deleted ||
        currentPath == null ||
        !(p.equals(currentPath, path) ||
            recursive && p.isWithin(path, currentPath))) {
      return const [];
    }
    return [
      LocalHistoryPathTarget(
        documentId: document.id,
        expectedPath: currentPath,
        versionToken: localHistoryDocumentVersionToken(
          document,
          state.snapshot.revisions,
        ),
      ),
    ];
  }

  List<LocalHistoryPathTarget> snapshotPathReconciliationTargets(
    String path, {
    required bool recursive,
  }) => List.unmodifiable([
    for (final document in state.snapshot.documents)
      if (!document.deleted &&
          document.currentPath != null &&
          (p.equals(document.currentPath!, path) ||
              recursive && p.isWithin(path, document.currentPath!)))
        LocalHistoryPathTarget(
          documentId: document.id,
          expectedPath: document.currentPath!,
          versionToken: localHistoryDocumentVersionToken(
            document,
            state.snapshot.revisions,
          ),
        ),
  ]);

  Future<void> _settlePathSourceWork(
    String sourcePath, {
    required bool allowDuringPathTransition,
  }) async {
    await _work.drain();
    final affected = <MapEntry<String, LocalHistoryBufferSnapshot>>[];
    for (final entry in _pending.entries) {
      if (!allowDuringPathTransition &&
          _pathTransitions.containsKey(entry.key)) {
        continue;
      }
      final path = entry.value.path;
      if (path != null &&
          (p.equals(path, sourcePath) || p.isWithin(sourcePath, path))) {
        affected.add(entry);
      }
    }
    for (final entry in affected) {
      _timers.cancel(entry.key);
      final captured = await _enqueue(
        entry.key,
        () => _capture(
          entry.value,
          LocalHistoryCaptureReason.automaticCheckpoint,
          allowDuringPathTransition: allowDuringPathTransition,
        ),
      );
      if (captured) _acknowledgePending(entry.key, entry.value.revision);
    }
    final affectedPromotions = _promotions.pending.entries
        .where(
          (entry) =>
              p.equals(entry.value.destinationPath, sourcePath) ||
              p.isWithin(sourcePath, entry.value.destinationPath),
        )
        .toList(growable: false);
    for (final entry in affectedPromotions) {
      if (_pathOperationBlocksOwner(entry.key)) continue;
      await _enqueue(
        entry.key,
        () => _completePendingUntitledPromotion(entry.key),
      );
    }
  }

  Future<void> remapPath(
    String sourcePath,
    String destinationPath, {
    Iterable<LocalHistoryPathTarget>? preparedTargets,
    Future<void> Function()? onQueued,
  }) async {
    try {
      // Observe-edit callbacks are queued per buffer. Drain them, then capture
      // pending source-path snapshots before the store remaps their stable
      // document identities. New edits already see the remapped workspace
      // buffer path and remain pending for the destination.
      if (preparedTargets == null) {
        await _settlePathSourceWork(
          sourcePath,
          allowDuringPathTransition: false,
        );
      }
      final affectedOwners = _ownersAssociatedWithPath(sourcePath);
      _remapRetainedAssociations(
        sourcePath,
        destinationPath,
        owners: affectedOwners,
      );
      // Prepared targets describe the exact store owners at the filesystem
      // commit boundary. Never refresh their version tokens afterwards: a
      // replacement capture must conflict instead of being folded into this
      // older move.
      final operationTargets = preparedTargets == null
          ? {
              for (final target in await _targetsAtProjectedPath(
                sourcePath,
                recursive: true,
              ))
                target.documentId: target,
            }
          : {for (final target in preparedTargets) target.documentId: target};
      _paths.addIfNeeded(
        HistoryPathRemap(
          sourcePath: p.normalize(sourcePath),
          destinationPath: p.normalize(destinationPath),
          affectedOwners: affectedOwners,
          targets: operationTargets.values,
        ),
      );
      await onQueued?.call();
      final settled = await _enqueue(
        _pathRemapOwner,
        _settlePendingPathOperations,
      );
      if (!settled) _scheduleCheckpoint(_pathRemapOwner);
    } on Object catch (error) {
      _setWarning(LocalHistoryWarningKind.pathChange, error.toString());
    }
  }

  Set<String> _ownersAssociatedWithPath(String sourcePath) {
    final owners = <String>{};
    void include(String owner, String? path) {
      if (path != null && historyPathIsAtOrWithin(path, sourcePath)) {
        owners.add(owner);
      }
    }

    for (final entry in _pending.entries) {
      include(entry.key, entry.value.path);
    }
    for (final entry in _baselines.entries) {
      include(entry.key, entry.value.path);
    }
    for (final entry in _baselineSaveDestinations.entries) {
      include(entry.key, entry.value.path);
    }
    for (final entry in _protections.entries) {
      include(entry.key, entry.value.snapshot.path);
    }
    for (final entry in _promotions.pending.entries) {
      include(entry.key, entry.value.destinationPath);
    }
    for (final entry in _inFlightSnapshots.entries) {
      include(entry.key, entry.value.path);
    }
    for (final entry in _pathTransitions.entries) {
      include(entry.key, entry.value.sourcePath);
    }
    for (final entry in _documentIdsByBuffer.entries) {
      final document = state.snapshot.documents
          .where((candidate) => candidate.id == entry.value)
          .firstOrNull;
      include(entry.key, document?.currentPath);
    }
    final scope = _normalBrowsingScope;
    if (scope != null) include(scope.bufferId, scope.path);
    return owners;
  }

  void _remapRetainedAssociations(
    String sourcePath,
    String destinationPath, {
    required Set<String> owners,
  }) {
    LocalHistoryBufferSnapshot? remapSnapshot(
      String owner,
      LocalHistoryBufferSnapshot? snapshot, {
      bool preserveUntitled = false,
    }) {
      if (snapshot == null || !owners.contains(owner)) return snapshot;
      if (preserveUntitled && snapshot.untitled) return snapshot;
      final path = snapshot.path;
      if (path == null) return snapshot;
      final remapped = remapMovedPath(path, sourcePath, destinationPath);
      return remapped == null ? snapshot : snapshot.atPath(remapped);
    }

    for (final owner in owners) {
      final pending = remapSnapshot(owner, _pending[owner]);
      if (pending != null) _pending[owner] = pending;
      final baseline = remapSnapshot(
        owner,
        _baselines[owner],
        preserveUntitled: true,
      );
      if (baseline != null) _baselines[owner] = baseline;
      final destination = remapSnapshot(
        owner,
        _baselineSaveDestinations[owner],
      );
      if (destination != null) {
        _baselineSaveDestinations[owner] = destination;
      }
      final protection = _protections[owner];
      final protectedSnapshot = remapSnapshot(
        owner,
        protection?.snapshot,
        preserveUntitled: true,
      );
      if (protection != null && protectedSnapshot != null) {
        _protections[owner] = protection.withSnapshot(protectedSnapshot);
      }
      final promotion = _promotions.pending[owner];
      if (promotion != null) {
        final remapped = remapMovedPath(
          promotion.destinationPath,
          sourcePath,
          destinationPath,
        );
        if (remapped != null) {
          _promotions.stage(promotion.atPath(remapped));
        }
      }
      _failures.remap(owner, sourcePath, destinationPath);
    }
    final scope = _normalBrowsingScope;
    if (scope != null && owners.contains(scope.bufferId) && !scope.untitled) {
      final remapped = scope.path == null
          ? null
          : remapMovedPath(scope.path!, sourcePath, destinationPath);
      if (remapped != null) _normalBrowsingScope = scope.atPath(remapped);
    }
  }

  bool _pathOperationBlocksOwner(String owner, [String? path]) {
    final retainedPaths = <String>{
      if (path != null) path,
      if (_pending[owner]?.path case final value?) value,
      if (_baselines[owner]?.path case final value?) value,
      if (_baselineSaveDestinations[owner]?.path case final value?) value,
      if (_protections[owner]?.snapshot.path case final value?) value,
      if (_promotions.pending[owner]?.destinationPath case final value?) value,
      if (_inFlightSnapshots[owner]?.path case final value?) value,
    };
    return _paths.blocksOwner(owner, retainedPaths);
  }

  Future<List<LocalHistoryPathTarget>> _targetsAtProjectedPath(
    String path, {
    required bool recursive,
  }) async {
    final normalized = p.normalize(path);
    final stored = await _store.resolvePathTargets(
      normalized,
      recursive: recursive,
    );
    return _paths.projectedTargets(normalized, stored, recursive: recursive);
  }

  Future<bool> _settlePathOperationDependencies(HistoryPathScope scope) {
    if (_paths.pending.isEmpty) return Future.value(true);
    return _enqueue(
      _pathRemapOwner,
      () => _settlePendingPathOperations(requiredBy: scope),
    );
  }

  Future<bool> _settlePromotionPathDependencies(
    String bufferId,
    String? documentId,
    String destinationPath,
  ) async {
    if (_paths.pending.isEmpty) return true;
    if (!await _settlePathOperationDependencies(
      HistoryPathScope(
        kind: LocalHistoryPathReconciliationKind.deletion,
        sourcePath: destinationPath,
        recursive: false,
        documentIds: {if (documentId != null) documentId},
        ownerIds: {bufferId},
      ),
    )) {
      return false;
    }
    if (_paths.pending.isEmpty) return true;
    return _settlePathOperationDependencies(
      HistoryPathScope(
        kind: LocalHistoryPathReconciliationKind.deletion,
        sourcePath: destinationPath,
        recursive: false,
        targets: await _store.resolvePathTargets(
          destinationPath,
          recursive: false,
        ),
        documentIds: {if (documentId != null) documentId},
        ownerIds: {bufferId},
      ),
    );
  }

  Future<bool> _settlePendingPathOperations({
    HistoryPathScope? requiredBy,
    bool automatic = false,
  }) async {
    final candidates = _paths.candidates(requiredBy);
    for (final operation in candidates) {
      if (!_paths.canApply(operation, automatic: automatic)) continue;
      if (!operation.applied) {
        try {
          await _store.reconcilePath(operation.reconciliation);
        } on Object catch (error) {
          if (_paths.pending.contains(operation)) {
            operation.retryable = captureErrorIsRetryable(error);
            operation.errorDetail = error.toString();
            _showCaptureFailure();
            if (operation.retryable) _scheduleCheckpoint(_pathRemapOwner);
          }
          continue;
        }
      }
      if (!_paths.pending.contains(operation)) continue;
      operation
        ..applied = true
        ..retryable = true
        ..errorDetail = null;
      _showCaptureFailure();
      if (!await refresh()) {
        if (_paths.pending.contains(operation)) {
          operation.errorDetail =
              'Committed Local History reconciliation refresh pending.';
          _scheduleCheckpoint(_pathRemapOwner);
        }
        continue;
      }
      if (!_paths.pending.contains(operation)) continue;
      _paths.rebaseAfter(operation, state.snapshot);
      if (operation is HistoryPathDeletion) {
        for (final owner in operation.affectedOwners.toList(growable: false)) {
          if (_documentIdsByBuffer[owner] == null &&
              _ownerHasRetainedCaptureWork(owner)) {
            _detachClosedBufferWork(owner);
          }
        }
      }
      if (operation.retainUntilAcknowledged &&
          !operation.acknowledgementRequested) {
        continue;
      }
      _paths.complete(operation);
      for (final owner in operation.affectedOwners) {
        if (_closedBuffers.contains(owner) && !_hasOutstandingWork(owner)) {
          _retireClosedBuffer(owner);
        } else {
          _scheduleCheckpoint(owner);
        }
      }
    }
    return (requiredBy == null ? _paths.pending : candidates).every(
      (operation) => !_paths.pending.contains(operation) || operation.settled,
    );
  }

  Future<void> markDeleted(
    String path, {
    required bool recursive,
    Iterable<LocalHistoryPathTarget>? preparedTargets,
    Future<void> Function()? onQueued,
  }) async {
    final normalized = p.normalize(path);
    _paths.addIfNeeded(
      HistoryPathDeletion(
        path: normalized,
        recursive: recursive,
        affectedOwners: _ownersAssociatedWithPath(normalized),
        targets:
            preparedTargets ??
            await _targetsAtProjectedPath(normalized, recursive: recursive),
      ),
    );
    await onQueued?.call();
    final settled = await _enqueue(
      _pathRemapOwner,
      _settlePendingPathOperations,
    );
    if (!settled) _scheduleCheckpoint(_pathRemapOwner);
  }

  Future<void> selectDocumentForBuffer(DocumentBuffer buffer) async {
    final generation = ++_scopeGeneration;
    _normalBrowsingScope = LocalHistoryBufferSnapshot.fromBuffer(buffer);
    _loadGeneration++;
    state = state.copyWith(
      loading: true,
      selectedDocumentId: null,
      selectedRevisionId: null,
      selectedRevision: null,
      inspectingRetainedDocument: false,
    );
    _showCaptureFailure();
    await observeOpened(buffer);
    if (!ref.mounted || generation != _scopeGeneration) return;
    final documentId = _documentIdsByBuffer[buffer.id];
    if (documentId == null) {
      await refresh();
      if (!ref.mounted || generation != _scopeGeneration) return;
      final byPath = state.snapshot.documents
          .where(
            (document) =>
                !document.deleted &&
                buffer.filePath != null &&
                document.currentPath != null &&
                p.equals(document.currentPath!, buffer.filePath!),
          )
          .firstOrNull;
      if (byPath != null) {
        _selectDocument(byPath.id, inspectingRetainedDocument: false);
      } else {
        state = state.copyWith(
          loading: false,
          inspectingRetainedDocument: false,
        );
      }
    } else {
      if (!state.snapshot.documents.any(
        (document) => document.id == documentId,
      )) {
        await refresh();
        if (!ref.mounted || generation != _scopeGeneration) return;
      }
      _selectDocument(documentId, inspectingRetainedDocument: false);
    }
  }

  void selectDocument(String documentId) {
    _selectDocument(documentId, inspectingRetainedDocument: false);
  }

  void clearDocumentScope() {
    _scopeGeneration++;
    _normalBrowsingScope = null;
    _loadGeneration++;
    state = state.copyWith(
      loading: false,
      selectedDocumentId: null,
      selectedRevisionId: null,
      selectedRevision: null,
      inspectingRetainedDocument: false,
    );
    _showCaptureFailure();
  }

  void inspectRetainedDocument(String documentId) {
    _scopeGeneration++;
    _selectDocument(documentId, inspectingRetainedDocument: true);
  }

  void _selectDocument(
    String documentId, {
    required bool inspectingRetainedDocument,
  }) {
    if (!state.snapshot.documents.any(
      (document) => document.id == documentId,
    )) {
      return;
    }
    _loadGeneration++;
    state = state.copyWith(
      loading: false,
      selectedDocumentId: documentId,
      selectedRevisionId: null,
      selectedRevision: null,
      inspectingRetainedDocument: inspectingRetainedDocument,
    );
    _showCaptureFailure();
  }

  Future<LocalHistorySnapshot> readRecoveryHistory() => _store.load();

  /// Reads recovery content without changing History or editor navigation.
  Future<LocalHistoryRevision?> readRecoveryRevision(
    String documentId,
    String revisionId,
  ) async {
    final revision = await _store.readRevision(revisionId);
    return revision?.summary.documentId == documentId ? revision : null;
  }

  Future<void> selectRevision(
    String revisionId, {
    bool Function()? acceptSelection,
  }) async {
    if (acceptSelection?.call() == false) return;
    final documentId = state.selectedDocumentId;
    final summary = state.snapshot.revisions
        .where((revision) => revision.id == revisionId)
        .firstOrNull;
    if (documentId == null || summary?.documentId != documentId) return;
    final generation = ++_loadGeneration;
    state = state.copyWith(
      selectedRevisionId: revisionId,
      selectedRevision: null,
      loading: true,
    );
    try {
      final revision = await _store.readRevision(revisionId);
      if (!ref.mounted ||
          generation != _loadGeneration ||
          state.selectedDocumentId != documentId ||
          state.selectedRevisionId != revisionId ||
          (revision != null && revision.summary.documentId != documentId)) {
        return;
      }
      if (acceptSelection?.call() == false) {
        state = state.copyWith(
          loading: false,
          selectedRevisionId: null,
          selectedRevision: null,
        );
        return;
      }
      state = state.copyWith(
        selectedRevision: revision,
        loading: false,
        warning: revision == null
            ? const LocalHistoryWarning(LocalHistoryWarningKind.revisionMissing)
            : null,
      );
    } on Object catch (error) {
      if (!ref.mounted ||
          generation != _loadGeneration ||
          state.selectedDocumentId != documentId ||
          state.selectedRevisionId != revisionId) {
        return;
      }
      if (acceptSelection?.call() == false) {
        state = state.copyWith(
          loading: false,
          selectedRevisionId: null,
          selectedRevision: null,
        );
        return;
      }
      state = state.copyWith(
        loading: false,
        warning: LocalHistoryWarning(
          LocalHistoryWarningKind.revisionRead,
          detail: error.toString(),
        ),
      );
    }
  }

  void clearComparison() {
    _loadGeneration++;
    state = state.copyWith(
      loading: false,
      selectedRevisionId: null,
      selectedRevision: null,
    );
  }

  String? bufferIdForDocument(String documentId) => _documentIdsByBuffer.entries
      .where((entry) => entry.value == documentId)
      .map((entry) => entry.key)
      .firstOrNull;

  String? documentIdForBuffer(String bufferId) =>
      _documentIdsByBuffer[bufferId];

  /// Invalidates closed-file comparisons after filesystem notifications.
  void invalidateCurrentSourceComparisons() {
    state = state.copyWith(comparisonRevision: state.comparisonRevision + 1);
  }

  /// Restores the stable history identity recorded with an editor session.
  ///
  /// The store snapshot is authoritative: stale session metadata cannot bind
  /// a buffer to a cleared or path-incompatible replacement document. Deleted
  /// documents remain valid bindings for recovery editors whose file vanished.
  bool restoreBufferDocumentIdentity({
    required String bufferId,
    required String documentId,
    required String? path,
  }) {
    final document = state.snapshot.documents
        .where((candidate) => candidate.id == documentId)
        .firstOrNull;
    if (document == null) return false;
    final normalizedPath = path == null ? null : p.normalize(path);
    final compatible = normalizedPath == null
        ? document.currentPath == null || document.untitled
        : document.currentPath != null &&
                  p.equals(document.currentPath!, normalizedPath) ||
              document.deleted &&
                  document.historicalPaths.any(
                    (historical) => p.equals(historical, normalizedPath),
                  );
    if (!compatible) return false;
    _documentIdsByBuffer[bufferId] = documentId;
    return true;
  }

  /// Confirms that a crash-recovery payload is already represented by one of
  /// the stable lineages targeted by a committed path operation.
  ///
  /// Startup uses this before dropping recovery for a committed deletion. A
  /// newer editor revision accepted while deletion was in flight must remain
  /// recoverable unless its exact source and text format reached the store.
  Future<bool> hasExactStoredRevision({
    required Iterable<String> documentIds,
    required String source,
    required TextFormatMetadata format,
  }) async {
    final ids = documentIds.toSet();
    if (ids.isEmpty) return false;
    try {
      final snapshot = await _store.load();
      final checksum = sourceChecksum(source);
      for (final summary in snapshot.revisions) {
        if (!ids.contains(summary.documentId) || summary.checksum != checksum) {
          continue;
        }
        final revision = await _store.readRevision(summary.id);
        if (revision != null &&
            revision.source == source &&
            _sameHistoryFormat(revision.format, format)) {
          return true;
        }
      }
    } on Object {
      // Recovery is the conservative authority while storage is unavailable.
    }
    return false;
  }

  Future<void> clearDocument(String documentId) async {
    _invalidateFindRequests();
    final durableBeforeClear = captureJournal().fingerprint;
    final document = state.snapshot.documents
        .where((candidate) => candidate.id == documentId)
        .firstOrNull;
    final currentDocumentPaths = <String>{
      if (document?.currentPath case final path?
          when !state.snapshot.documents.any(
            (candidate) =>
                candidate.id != documentId &&
                !candidate.deleted &&
                candidate.currentPath != null &&
                p.equals(candidate.currentPath!, path),
          ))
        p.normalize(path),
    };
    final externalCaptureOwners = _externallyOwnedRetainedCaptures.entries
        .where(
          (entry) =>
              entry.value.documentId == documentId ||
              <String?>[
                entry.value.baseline?.path,
                entry.value.pending?.path,
                entry.value.baselineSaveDestination?.path,
                entry.value.protection?.snapshot.path,
              ].whereType<String>().any(
                (path) => currentDocumentPaths.any(
                  (current) => p.equals(current, path),
                ),
              ),
        )
        .map((entry) => entry.key)
        .toSet();
    final externalPromotionOwners = _promotions.external.entries
        .where(
          (entry) =>
              entry.value.documentId == documentId ||
              currentDocumentPaths.any(
                (path) => p.equals(path, entry.value.destinationPath),
              ),
        )
        .map((entry) => entry.key)
        .toSet();
    final retiredExternalSaveAsOwners = <String>{};
    for (final entry in _externallyOwnedSaveAsOperations.entries.toList()) {
      final operation = entry.value;
      final sourceMatches =
          operation.sourceDocumentId == documentId ||
          (operation.source.path != null &&
              currentDocumentPaths.any(
                (path) => p.equals(path, operation.source.path!),
              ));
      final destinationMatches =
          operation.destinationDocumentId == documentId ||
          (operation.destination.path != null &&
              currentDocumentPaths.any(
                (path) => p.equals(path, operation.destination.path!),
              ));
      if (!sourceMatches && !destinationMatches) continue;
      final firstSaveLineage =
          operation.source.untitled && !operation.destinationExisted;
      var narrowed = operation.withRecordedSides(
        source: !sourceMatches,
        destination: !(destinationMatches || firstSaveLineage && sourceMatches),
      );
      if (firstSaveLineage && sourceMatches) {
        narrowed = narrowed.withoutFirstSaveLineageTransition();
      }
      if (!narrowed.firstSaveLineageTransition &&
          !narrowed.recordSourceHistory &&
          !narrowed.recordDestinationHistory) {
        _externallyOwnedSaveAsOperations.remove(entry.key);
        retiredExternalSaveAsOwners.add(entry.key);
      } else {
        _externallyOwnedSaveAsOperations[entry.key] = narrowed;
      }
    }
    final affectedBuffers = <String>{
      ..._documentIdsByBuffer.entries
          .where((entry) => entry.value == documentId)
          .map((entry) => entry.key),
      ...{
            ..._pending,
            ..._baselines,
            ..._inFlightSnapshots,
            for (final entry in _protections.entries)
              entry.key: entry.value.snapshot,
          }.entries
          .where((entry) {
            final boundDocumentId = _documentIdsByBuffer[entry.key];
            if (boundDocumentId != null) {
              return boundDocumentId == documentId;
            }
            return entry.value.path != null &&
                currentDocumentPaths.any(
                  (path) => p.equals(path, entry.value.path!),
                );
          })
          .map((entry) => entry.key),
      for (final path in currentDocumentPaths)
        if (_work.pending('path:$path') != null) 'path:$path',
      if (_normalBrowsingScope case final scope?
          when _documentIdsByBuffer[scope.bufferId] == documentId ||
              (_documentIdsByBuffer[scope.bufferId] == null &&
                  scope.path != null &&
                  currentDocumentPaths.any(
                    (path) => p.equals(path, scope.path!),
                  )))
        scope.bufferId,
      for (final operation in _paths.pending)
        if (operation.documentIds.contains(documentId))
          ...operation.affectedOwners,
      if (_paths.pending.any(
        (operation) => operation.documentIds.contains(documentId),
      ))
        _pathRemapOwner,
    }.toList(growable: false);
    final clearedOwners = _documentIdsByBuffer.entries
        .where((entry) => entry.value == documentId)
        .map((entry) => entry.key)
        .toSet();
    for (final owner in affectedBuffers) {
      if (owner != _pathRemapOwner) {
        _clearingDocumentIdsByBuffer[owner] = documentId;
      }
    }
    _retiredDurableWorkOwnerIds.addAll(
      affectedBuffers.where(
        (owner) =>
            owner.startsWith('history-capture:') ||
            owner.startsWith('history-promotion:'),
      ),
    );
    _retiredDurableWorkOwnerIds.addAll(externalCaptureOwners);
    _retiredDurableWorkOwnerIds.addAll(externalPromotionOwners);
    _retiredDurableWorkOwnerIds.addAll(retiredExternalSaveAsOwners);
    _externallyOwnedRetainedCaptures.removeWhere(
      (owner, _) => externalCaptureOwners.contains(owner),
    );
    _promotions.forgetExternal(externalPromotionOwners);
    for (final bufferId in affectedBuffers.where(
      (bufferId) => bufferId != _pathRemapOwner,
    )) {
      _invalidateBufferWork(bufferId);
    }
    _timers.cancel(_pathRemapOwner);
    _loadGeneration++;
    _documentIdsByBuffer.removeWhere((_, value) => value == documentId);
    _retiredDurableWorkOwnerIds.addAll(
      _promotions.retireWhere(
        (promotion) => promotion.documentId == documentId,
      ),
    );
    final affectedSaveAs = _pendingSaveAsOperations.values
        .where(
          (operation) =>
              operation.sourceDocumentId == documentId ||
              operation.destinationDocumentId == documentId ||
              <String?>[
                operation.source.path,
                operation.destination.path,
              ].whereType<String>().any(
                (path) => currentDocumentPaths.any(
                  (current) => p.equals(current, path),
                ),
              ),
        )
        .toList(growable: false);
    for (final operation in affectedSaveAs) {
      final sourceMatches =
          operation.sourceDocumentId == documentId ||
          (operation.source.path != null &&
              currentDocumentPaths.any(
                (path) => p.equals(path, operation.source.path!),
              ));
      final destinationMatches =
          operation.destinationDocumentId == documentId ||
          (operation.destination.path != null &&
              currentDocumentPaths.any(
                (path) => p.equals(path, operation.destination.path!),
              ));
      final firstSaveLineage =
          operation.source.untitled && !operation.destinationExisted;
      var narrowed = operation.withRecordedSides(
        source: !sourceMatches,
        destination: !(destinationMatches || firstSaveLineage && sourceMatches),
      );
      if (firstSaveLineage && sourceMatches) {
        narrowed = narrowed.withoutFirstSaveLineageTransition();
      }
      _pendingSaveAsOperations[operation.operationId] = narrowed;
    }
    _paths.clearDocument(
      documentId,
      clearedOwners,
      _ownerHasRetainedCaptureWork,
    );
    _showCaptureFailure();
    final clearOperation = LocalHistoryPendingClear(
      operationId: _owner.nextDetachedId('history-clear'),
      documentId: documentId,
    );
    _pendingClearOperations[clearOperation.operationId] = clearOperation;
    await withHistoryBarrier(
      affectedBuffers,
      enqueue: _enqueue<void>,
      () async {
        // Install the queue barriers before the first durable await. Edits are
        // accepted into the replacement clear epoch while its journal is
        // being written, but their captures must remain behind the clear that
        // establishes that epoch in the store.
        await _persistDurableStateNow();
        await _store.clearDocumentOnce(
          operationId: clearOperation.operationId,
          documentId: documentId,
        );
      },
    );
    _pendingClearOperations.remove(clearOperation.operationId);
    _retiredDurableWorkOwnerIds.add(clearOperation.operationId);
    await _persistDurableStateNow();
    if (!ref.mounted) return;
    final snapshot = await _store.load();
    if (!ref.mounted) return;
    await _publishSnapshot(snapshot, explicitlyClearedDocumentId: documentId);
    _clearingDocumentIdsByBuffer.removeWhere((_, value) => value == documentId);
    if (_paths.pending.isNotEmpty) {
      _scheduleCheckpoint(_pathRemapOwner);
    }
    await _persistDurableStateIfChanged(durableBeforeClear);
  }

  Future<void> clearAll() async {
    _invalidateFindRequests();
    final durableBeforeClear = captureJournal().fingerprint;
    final affectedBuffers = <String>{
      ..._documentIdsByBuffer.keys,
      ..._workOwners,
    };
    _historyGeneration++;
    _loadGeneration++;
    _cancelCheckpoints(clearTransitions: false);
    _failures.clear();
    _documentIdsByBuffer.clear();
    _retiredDurableWorkOwnerIds.addAll(
      _promotions.pending.values.map((promotion) => promotion.durableOwner),
    );
    _retiredDurableWorkOwnerIds.addAll(
      affectedBuffers.where(
        (owner) =>
            owner.startsWith('history-capture:') ||
            owner.startsWith('history-promotion:'),
      ),
    );
    _retiredDurableWorkOwnerIds.addAll(_externallyOwnedRetainedCaptures.keys);
    _retiredDurableWorkOwnerIds.addAll(_promotions.external.keys);
    _retiredDurableWorkOwnerIds.addAll(_externallyOwnedSaveAsOperations.keys);
    _externallyOwnedRetainedCaptures.clear();
    _externallyOwnedSaveAsOperations.clear();
    _promotions.clear();
    for (final operation in _pendingSaveAsOperations.values.toList()) {
      _pendingSaveAsOperations[operation.operationId] = operation.cancelHistory(
        cancelLineageTransition: true,
      );
    }
    _paths.clearHistory();
    final clearOperation = LocalHistoryPendingClear(
      operationId: _owner.nextDetachedId('history-clear-all'),
    );
    _pendingClearOperations[clearOperation.operationId] = clearOperation;
    await withHistoryBarrier(
      affectedBuffers,
      enqueue: _enqueue<void>,
      () async {
        // Keep replacement-epoch captures behind both journal persistence and
        // the store mutation, matching the document-clear ordering above.
        await _persistDurableStateNow();
        await _store.clearAllOnce(operationId: clearOperation.operationId);
      },
    );
    _pendingClearOperations.remove(clearOperation.operationId);
    _retiredDurableWorkOwnerIds.add(clearOperation.operationId);
    await _persistDurableStateNow();
    if (!ref.mounted) return;
    final snapshot = await _store.load();
    if (!ref.mounted) return;
    await _publishSnapshot(snapshot, clearAllComparisons: true);
    await _persistDurableStateIfChanged(durableBeforeClear);
  }

  bool _ownerHasRetainedCaptureWork(String owner) =>
      _pending.containsKey(owner) ||
      _baselines.containsKey(owner) ||
      _baselineSaveDestinations.containsKey(owner) ||
      _protections.containsKey(owner) ||
      _promotions.pending.containsKey(owner) ||
      _inFlightSnapshots.containsKey(owner);

  LocalHistoryPendingIdentityPromotion? _adoptPendingPromotionForOpenedBuffer(
    LocalHistoryBufferSnapshot snapshot,
  ) {
    final path = snapshot.path;
    if (path == null) return null;
    final match = _promotions.pending.entries
        .where((entry) => p.equals(entry.value.destinationPath, path))
        .firstOrNull;
    if (match == null) return null;
    if (match.key == snapshot.bufferId) {
      _documentIdsByBuffer[snapshot.bufferId] = match.value.documentId;
      return match.value;
    }

    // Re-key synchronously, before the first await in observeOpened(). This
    // prevents a fast edit from scheduling a baseline under a competing file
    // identity while the promotion retry is still in progress.
    _promotions.take(match.key);
    _retiredDurableWorkOwnerIds.add(match.key);
    _failures.transfer(match.key, snapshot.bufferId);
    final adopted = match.value.forBuffer(snapshot.bufferId);
    _promotions.stage(adopted);
    final pending = _pending.remove(match.key);
    _timers.cancel(match.key);
    if (pending != null) {
      _pending[snapshot.bufferId] = pending.forBuffer(snapshot.bufferId);
    }
    final baseline = _baselines.remove(match.key);
    if (baseline != null) {
      _baselines[snapshot.bufferId] = baseline.forBuffer(snapshot.bufferId);
    }
    if (_baselinesRequiringVacantPath.remove(match.key)) {
      _baselinesRequiringVacantPath.add(snapshot.bufferId);
    }
    final destination = _baselineSaveDestinations.remove(match.key);
    if (destination != null) {
      _baselineSaveDestinations[snapshot.bufferId] = destination.forBuffer(
        snapshot.bufferId,
      );
    }
    final protection = _protections.remove(match.key);
    if (protection != null) {
      _protections[snapshot.bufferId] = protection.withSnapshot(
        protection.snapshot.forBuffer(snapshot.bufferId),
      );
    }
    _documentIdsByBuffer.remove(match.key);
    _documentIdsByBuffer[snapshot.bufferId] = adopted.documentId;
    _transferPathOperationOwner(match.key, snapshot.bufferId);
    return adopted;
  }

  void _detachPendingUntitledPromotion(
    String bufferId, {
    bool retainLiveBinding = false,
  }) {
    final promotion = _promotions.take(bufferId);
    if (promotion == null) return;
    _retiredDurableWorkOwnerIds.add(bufferId);
    final detachedBufferId = _owner.nextDetachedId(
      'history-promotion:${promotion.documentId}',
    );
    _failures.transfer(bufferId, detachedBufferId);
    _promotions.stage(promotion.forBuffer(detachedBufferId));
    final pending = _pending.remove(bufferId);
    _timers.cancel(bufferId);
    if (pending != null) {
      _pending[detachedBufferId] = pending.forBuffer(detachedBufferId);
    }
    if (!retainLiveBinding) _documentIdsByBuffer.remove(bufferId);
    _documentIdsByBuffer[detachedBufferId] = promotion.documentId;
    final baseline = _baselines.remove(bufferId);
    if (baseline != null) {
      _baselines[detachedBufferId] = baseline.forBuffer(detachedBufferId);
    }
    if (_baselinesRequiringVacantPath.remove(bufferId)) {
      _baselinesRequiringVacantPath.add(detachedBufferId);
    }
    final destination = _baselineSaveDestinations.remove(bufferId);
    if (destination != null) {
      _baselineSaveDestinations[detachedBufferId] = destination.forBuffer(
        detachedBufferId,
      );
    }
    final protection = _protections.remove(bufferId);
    if (protection != null) {
      _protections[detachedBufferId] = protection.withSnapshot(
        protection.snapshot.forBuffer(detachedBufferId),
      );
    }
    _transferPathOperationOwner(bufferId, detachedBufferId);
    _scheduleCheckpoint(detachedBufferId);
  }

  void _detachFailedCapturesForFork(
    LocalHistoryBufferSnapshot source, {
    required String? sourceDocumentId,
  }) {
    final bufferId = source.bufferId;
    final pending = _pending[bufferId];
    final sourcePending =
        pending != null &&
        pending.revision <= source.revision &&
        sameHistoryPath(pending.path, source.path);
    if (!_baselines.containsKey(bufferId) &&
        !_protections.containsKey(bufferId) &&
        !sourcePending) {
      _transferPathOperationOwner(bufferId, null);
      return;
    }
    late String detached;
    do {
      detached = _owner.nextDetachedId('history-capture:$bufferId');
    } while (_hasOutstandingWork(detached) ||
        _documentIdsByBuffer.containsKey(detached));
    _timers.cancel(bufferId);
    final baseline = _baselines.remove(bufferId);
    LocalHistoryBufferSnapshot detachedSource(
      LocalHistoryBufferSnapshot snapshot,
    ) => snapshot.forBuffer(detached);
    if (baseline != null) _baselines[detached] = detachedSource(baseline);
    if (_baselinesRequiringVacantPath.remove(bufferId)) {
      _baselinesRequiringVacantPath.add(detached);
    }
    if (baseline != null && sourceDocumentId == null && baseline.path != null) {
      _baselinesRequiringVacantPath.add(detached);
    }
    final destination = _baselineSaveDestinations.remove(bufferId);
    if (destination != null) {
      _baselineSaveDestinations[detached] = destination.forBuffer(detached);
    }
    final protection = _protections.remove(bufferId);
    if (protection != null) {
      _protections[detached] = protection.withSnapshot(
        detachedSource(protection.snapshot),
      );
    }
    if (sourcePending) {
      _pending.remove(bufferId);
      _pending[detached] = detachedSource(pending);
    }
    final transferredStages = <HistoryFailureStage>{
      if (baseline != null) HistoryFailureStage.baseline,
      if (protection != null) HistoryFailureStage.protection,
      if (sourcePending) HistoryFailureStage.checkpoint,
    };
    _failures.transfer(bufferId, detached, stages: transferredStages);
    if (sourceDocumentId != null) {
      _documentIdsByBuffer[detached] = sourceDocumentId;
    }
    _transferPathOperationOwner(bufferId, detached);
    _closedBuffers.add(detached);
    _scheduleCheckpoint(detached);
    _scheduleCheckpoint(bufferId);
  }

  void _transferPathOperationOwner(String source, String? destination) {
    for (final operation in _paths.pending) {
      if (operation.affectedOwners.remove(source) && destination != null) {
        operation.affectedOwners.add(destination);
      }
    }
  }

  Future<bool> _captureBaseline(
    LocalHistoryBufferSnapshot snapshot,
    LocalHistoryCaptureReason reason, {
    required int acceptedHistoryGeneration,
    required int acceptedBufferGeneration,
  }) async {
    if (!_operationIsCurrent(
          snapshot.bufferId,
          acceptedHistoryGeneration,
          acceptedBufferGeneration,
        ) ||
        !_pendingIsEligible(snapshot)) {
      return true;
    }
    var original = _baselines.putIfAbsent(snapshot.bufferId, () => snapshot);
    if (original.captureId == null) {
      original = original.withCaptureId(_owner.nextOperationId());
      _baselines[snapshot.bufferId] = original;
    }
    if (_failures
            .getFailure(snapshot.bufferId, HistoryFailureStage.baseline)
            ?.retryable ==
        false) {
      return false;
    }
    return _capture(
      original,
      reason,
      acceptedHistoryGeneration: acceptedHistoryGeneration,
      acceptedBufferGeneration: acceptedBufferGeneration,
    );
  }

  Future<bool> _capture(
    LocalHistoryBufferSnapshot snapshot,
    LocalHistoryCaptureReason reason, {
    bool force = false,
    bool ignoreBinding = false,
    bool bindResult = false,
    bool requireVacantPath = false,
    bool allowPathChange = false,
    bool allowDuringPathTransition = false,
    bool requireProtection = false,
    LocalHistoryPathTarget? expectedTarget,
    bool retainedProtection = false,
    String? captureId,
    int? acceptedHistoryGeneration,
    int? acceptedBufferGeneration,
  }) async {
    final captureHistoryGeneration =
        acceptedHistoryGeneration ?? _historyGeneration;
    final captureBufferGeneration =
        acceptedBufferGeneration ?? _bufferGeneration(snapshot.bufferId);
    final effectiveCaptureId =
        captureId ??
        snapshot.captureId ??
        (requireProtection || retainedProtection
            ? _owner.nextOperationId()
            : null);
    // Keep the accepted generations across hydration: disabling recording or
    // clearing history while settings load must cancel this queued capture.
    if (!_operationIsCurrent(
      snapshot.bufferId,
      captureHistoryGeneration,
      captureBufferGeneration,
    )) {
      return !requireProtection;
    }
    await ref.read(appSettingsControllerProvider.notifier).waitUntilLoaded();
    if (!_operationIsCurrent(
      snapshot.bufferId,
      captureHistoryGeneration,
      captureBufferGeneration,
    )) {
      return !requireProtection;
    }
    if (_pendingClearOperations.isNotEmpty) {
      if (!await _settlePendingClearOperations()) return false;
      if (!_operationIsCurrent(
        snapshot.bufferId,
        captureHistoryGeneration,
        captureBufferGeneration,
      )) {
        return !requireProtection;
      }
      // Work accepted after the user initiated Clear belongs to the new
      // lineage. The failed clear still exposed the prior store epoch when the
      // edit was queued, so adopt the epoch published by the successful replay
      // before capturing it.
      snapshot = _rebaseCaptureWorkAfterClear(snapshot);
    }
    if (_pathOperationBlocksOwner(snapshot.bufferId, snapshot.path)) {
      final remapped = await _enqueue(
        _pathRemapOwner,
        _settlePendingPathOperations,
      );
      if (!remapped) {
        if (_operationIsCurrent(
          snapshot.bufferId,
          captureHistoryGeneration,
          captureBufferGeneration,
        )) {
          final stage = retainedProtection
              ? HistoryFailureStage.protection
              : stageForReason(reason);
          if (stage == HistoryFailureStage.baseline) {
            _baselines.putIfAbsent(snapshot.bufferId, () => snapshot);
          } else if (stage == HistoryFailureStage.protection) {
            _protections[snapshot.bufferId] = HistoryProtection(
              snapshot: snapshot,
              reason: reason,
              force: force,
              ignoreBinding: ignoreBinding,
              allowPathChange: allowPathChange,
              bindResult: bindResult,
              requireVacantPath: requireVacantPath,
              expectedTarget: expectedTarget,
              captureId: effectiveCaptureId,
            );
          }
          _scheduleCheckpoint(_pathRemapOwner);
        }
        return false;
      }
      if (!_operationIsCurrent(
        snapshot.bufferId,
        captureHistoryGeneration,
        captureBufferGeneration,
      )) {
        return !requireProtection;
      }
    }
    if (reason == LocalHistoryCaptureReason.automaticCheckpoint &&
        !allowDuringPathTransition &&
        _pathTransitions.containsKey(snapshot.bufferId)) {
      final pending = _pending[snapshot.bufferId];
      if (pending == null || pending.revision <= snapshot.revision) {
        _pending[snapshot.bufferId] = snapshot;
      }
      return !requireProtection;
    }
    final promotion = _promotions.pending[snapshot.bufferId];
    if (promotion != null) {
      if (!sameHistoryPath(snapshot.path, promotion.destinationPath)) {
        _setWarning(
          LocalHistoryWarningKind.pathChange,
          promotion.destinationPath,
        );
        return false;
      }
      if (!await _completePendingUntitledPromotion(
        snapshot.bufferId,
        acceptedHistoryGeneration: captureHistoryGeneration,
        acceptedBufferGeneration: captureBufferGeneration,
      )) {
        return false;
      }
      if (!_operationIsCurrent(
        snapshot.bufferId,
        captureHistoryGeneration,
        captureBufferGeneration,
      )) {
        return !requireProtection;
      }
    }
    final currentPolicy = policy;
    if (!currentPolicy.recordingEnabled ||
        currentPolicy.excludes(snapshot.path)) {
      return false;
    }
    if (snapshot.untitled &&
        snapshot.text.isEmpty &&
        reason == LocalHistoryCaptureReason.baseline) {
      return !requireProtection;
    }
    final stage = retainedProtection
        ? HistoryFailureStage.protection
        : stageForReason(reason);
    final captureRequiresVacantPath =
        requireVacantPath ||
        (stage == HistoryFailureStage.baseline &&
            _baselinesRequiringVacantPath.contains(snapshot.bufferId));
    _inFlightSnapshots[snapshot.bufferId] = snapshot;
    try {
      LocalHistoryCaptureResult result;
      try {
        result = await _store.capture(
          LocalHistoryCaptureRequest(
            documentId: ignoreBinding
                ? null
                : _documentIdsByBuffer[snapshot.bufferId],
            remoteNote: snapshot.remoteNote,
            path: snapshot.path,
            displayName: snapshot.displayName,
            source: snapshot.text,
            format: snapshot.format,
            capturedAt: _clock().toUtc(),
            reason: reason,
            untitled: snapshot.untitled,
            force: force,
            allowPathChange: allowPathChange,
            requireVacantPath: captureRequiresVacantPath,
            expectedTarget: expectedTarget,
            captureId: effectiveCaptureId,
            acceptedClearEpoch: snapshot.acceptedClearEpoch,
            acceptedAt: snapshot.acceptedAt,
            acceptedDocumentId: snapshot.acceptedDocumentId,
            commitGuard: () =>
                _operationIsCurrent(
                  snapshot.bufferId,
                  captureHistoryGeneration,
                  captureBufferGeneration,
                ) &&
                policy.recordingEnabled &&
                !policy.excludes(snapshot.path),
            createDetachedLineage:
                !ignoreBinding &&
                _documentIdsByBuffer[snapshot.bufferId] == null &&
                snapshot.path != null &&
                !_baselinesRequiringVacantPath.contains(snapshot.bufferId) &&
                (snapshot.bufferId.startsWith('history-capture:') ||
                    snapshot.bufferId.startsWith('history-promotion:')),
          ),
          currentPolicy,
        );
      } on Object catch (error) {
        final rejectedDocumentId = ignoreBinding
            ? null
            : _documentIdsByBuffer[snapshot.bufferId];
        if (error is LocalHistoryCaptureCancelled) {
          if (_sameCapturedSnapshot(_baselines[snapshot.bufferId], snapshot)) {
            _baselines.remove(snapshot.bufferId);
            _baselinesRequiringVacantPath.remove(snapshot.bufferId);
            _baselineSaveDestinations.remove(snapshot.bufferId);
          }
          if (_sameCapturedSnapshot(_pending[snapshot.bufferId], snapshot)) {
            _pending.remove(snapshot.bufferId);
          }
          final protection = _protections[snapshot.bufferId];
          if (_sameCapturedSnapshot(protection?.snapshot, snapshot)) {
            _protections.remove(snapshot.bufferId);
          }
          _failures.clearStage(snapshot.bufferId, stage, snapshot.revision);
          _showCaptureFailure();
          return !requireProtection;
        }
        if (error is LocalHistoryClearConflict) {
          final baseline = _baselines[snapshot.bufferId];
          if (_sameCapturedSnapshot(baseline, snapshot)) {
            _baselines.remove(snapshot.bufferId);
            _baselinesRequiringVacantPath.remove(snapshot.bufferId);
            _baselineSaveDestinations.remove(snapshot.bufferId);
          }
          final pending = _pending[snapshot.bufferId];
          if (_sameCapturedSnapshot(pending, snapshot)) {
            _pending.remove(snapshot.bufferId);
          }
          final protection = _protections[snapshot.bufferId];
          if (_sameCapturedSnapshot(protection?.snapshot, snapshot)) {
            _protections.remove(snapshot.bufferId);
          }
          _failures.clearStage(snapshot.bufferId, stage, snapshot.revision);
          _showCaptureFailure();
          return !requireProtection;
        }
        if (error is LocalHistoryReconciliationConflict &&
            rejectedDocumentId != null) {
          try {
            final loaded = await _store.load();
            if (!loaded.documents.any(
              (document) => document.id == rejectedDocumentId,
            )) {
              if (_documentIdsByBuffer[snapshot.bufferId] ==
                  rejectedDocumentId) {
                _documentIdsByBuffer.remove(snapshot.bufferId);
              }
              if (!ignoreBinding &&
                  expectedTarget == null &&
                  !requireVacantPath) {
                await _publishSnapshot(loaded);
                // The snapshot was accepted after the shared clear (an older
                // accepted snapshot is rejected by the clear barrier before
                // identity resolution). Retry this current edit against the
                // now-unbound path so the first post-clear edit establishes
                // the replacement lineage instead of being acknowledged and
                // dropped with the stale controller binding.
                return await _capture(
                  snapshot,
                  reason,
                  force: force,
                  allowPathChange: allowPathChange,
                  allowDuringPathTransition: allowDuringPathTransition,
                  requireProtection: requireProtection,
                  retainedProtection: retainedProtection,
                  captureId: effectiveCaptureId,
                  acceptedHistoryGeneration: captureHistoryGeneration,
                  acceptedBufferGeneration: captureBufferGeneration,
                );
              }
              if (identical(_baselines[snapshot.bufferId], snapshot)) {
                _baselines.remove(snapshot.bufferId);
                _baselinesRequiringVacantPath.remove(snapshot.bufferId);
                _baselineSaveDestinations.remove(snapshot.bufferId);
              }
              if (identical(_pending[snapshot.bufferId], snapshot)) {
                _pending.remove(snapshot.bufferId);
              }
              final protection = _protections[snapshot.bufferId];
              if (identical(protection?.snapshot, snapshot)) {
                _protections.remove(snapshot.bufferId);
              }
              _failures.clearStage(snapshot.bufferId, stage, snapshot.revision);
              await _publishSnapshot(loaded);
              _showCaptureFailure();
              return !requireProtection;
            }
          } on Object {
            // Preserve the original conflict when current identity cannot be
            // established safely.
          }
        }
        if (_operationIsCurrent(
          snapshot.bufferId,
          captureHistoryGeneration,
          captureBufferGeneration,
        )) {
          if (stage == HistoryFailureStage.baseline) {
            _baselines.putIfAbsent(snapshot.bufferId, () => snapshot);
          } else if (stage == HistoryFailureStage.protection) {
            // An older in-flight failure cannot replace accepted protection
            // for a later traversal, including its fresh capture identity.
            _protections.putIfAbsent(
              snapshot.bufferId,
              () => HistoryProtection(
                snapshot: snapshot,
                reason: reason,
                force: force,
                ignoreBinding: ignoreBinding,
                allowPathChange: allowPathChange,
                bindResult: bindResult,
                requireVacantPath: requireVacantPath,
                expectedTarget: expectedTarget,
                captureId: effectiveCaptureId,
              ),
            );
          }
          _recordFailure(
            snapshot.bufferId,
            HistoryCaptureFailure(
              detail: error.toString(),
              displayName: snapshot.path ?? snapshot.displayName,
              revision: snapshot.revision,
              retryable:
                  error is LocalHistoryReconciliationConflict &&
                      snapshot.bufferId.startsWith(
                        'history-capture:save-as-destination',
                      )
                  ? true
                  : captureErrorIsRetryable(error),
              stage: stage,
            ),
          );
          _scheduleCheckpoint(snapshot.bufferId);
        }
        return false;
      }
      if (!_operationIsCurrent(
        snapshot.bufferId,
        captureHistoryGeneration,
        captureBufferGeneration,
      )) {
        return !requireProtection;
      }
      if (!ignoreBinding || bindResult) {
        _documentIdsByBuffer[snapshot.bufferId] = result.document.id;
      }
      _failures.clearStage(snapshot.bufferId, stage, snapshot.revision);
      if (stage == HistoryFailureStage.baseline &&
          identical(_baselines[snapshot.bufferId], snapshot)) {
        _baselines.remove(snapshot.bufferId);
        _baselinesRequiringVacantPath.remove(snapshot.bufferId);
        final destination = _baselineSaveDestinations.remove(snapshot.bufferId);
        if (destination != null) {
          _promotions.stage(
            LocalHistoryPendingIdentityPromotion(
              bufferId: snapshot.bufferId,
              documentId: result.document.id,
              destinationPath: destination.path!,
              displayName: destination.displayName,
              acceptedClearEpoch: snapshot.acceptedClearEpoch,
              operationOwnerId: snapshot.bufferId.startsWith('history-')
                  ? snapshot.bufferId
                  : _owner.nextDetachedId('history-promotion'),
            ),
          );
          _protections.putIfAbsent(
            snapshot.bufferId,
            () => HistoryProtection(
              snapshot: destination,
              reason: LocalHistoryCaptureReason.saved,
              force: false,
              ignoreBinding: false,
              allowPathChange: false,
              bindResult: true,
              requireVacantPath: false,
              expectedTarget: null,
              captureId: destination.captureId ?? _owner.nextOperationId(),
            ),
          );
        }
      }
      final protection = _protections[snapshot.bufferId];
      if (stage == HistoryFailureStage.protection &&
          protection?.snapshot.revision == snapshot.revision &&
          protection?.snapshot.text == snapshot.text) {
        _protections.remove(snapshot.bufferId);
      }
      if (stage != HistoryFailureStage.baseline &&
          !_pathTransitions.containsKey(snapshot.bufferId)) {
        _acknowledgePending(snapshot.bufferId, snapshot.revision);
      }
      _showCaptureFailure();
      await _refreshAfterCommit(
        snapshot.bufferId,
        captureHistoryGeneration,
        captureBufferGeneration,
        capturedSnapshot: ignoreBinding && !bindResult ? null : snapshot,
        publishBinding: !ignoreBinding || bindResult,
      );
      // Optional recording may settle by cancellation; protection must still
      // be valid after storage, snapshot loading, and any scoped search await.
      return !requireProtection ||
          _operationIsCurrent(
            snapshot.bufferId,
            captureHistoryGeneration,
            captureBufferGeneration,
          );
    } finally {
      if (identical(_inFlightSnapshots[snapshot.bufferId], snapshot)) {
        _inFlightSnapshots.remove(snapshot.bufferId);
      }
    }
  }

  LocalHistoryBufferSnapshot _rebaseCaptureWorkAfterClear(
    LocalHistoryBufferSnapshot current,
  ) {
    LocalHistoryBufferSnapshot rebase(LocalHistoryBufferSnapshot snapshot) =>
        snapshot.atClearAcceptance(
          state.snapshot.clearEpoch,
          snapshot.acceptedAt ?? _clock().toUtc(),
          null,
        );

    final rebasedCurrent = rebase(current);
    bool isCurrentWork(LocalHistoryBufferSnapshot snapshot) =>
        snapshot.revision == current.revision &&
        snapshot.text == current.text &&
        sameHistoryPath(snapshot.path, current.path) &&
        _sameHistoryFormat(snapshot.format, current.format) &&
        snapshot.captureId == current.captureId;
    LocalHistoryBufferSnapshot rebaseRetained(
      LocalHistoryBufferSnapshot snapshot,
    ) => isCurrentWork(snapshot) ? rebasedCurrent : rebase(snapshot);

    final owner = current.bufferId;
    if (_baselines[owner] case final snapshot?) {
      _baselines[owner] = rebaseRetained(snapshot);
    }
    if (_pending[owner] case final snapshot?) {
      _pending[owner] = rebaseRetained(snapshot);
    }
    if (_protections[owner] case final protection?) {
      _protections[owner] = protection.withSnapshot(
        rebaseRetained(protection.snapshot),
      );
    }
    return rebasedCurrent;
  }

  void _publishCommittedClearEpoch(String epoch) {
    LocalHistoryBufferSnapshot rebase(LocalHistoryBufferSnapshot snapshot) =>
        snapshot.atClearAcceptance(
          epoch,
          snapshot.acceptedAt ?? _clock().toUtc(),
          null,
        );

    _baselines.updateAll((_, snapshot) => rebase(snapshot));
    _pending.updateAll((_, snapshot) => rebase(snapshot));
    _baselineSaveDestinations.updateAll((_, snapshot) => rebase(snapshot));
    _protections.updateAll(
      (_, protection) => protection.withSnapshot(rebase(protection.snapshot)),
    );
    _promotions.advanceClearEpoch(epoch);
    final current = state.snapshot;
    state = state.copyWith(
      snapshot: LocalHistorySnapshot(
        documents: current.documents,
        revisions: current.revisions,
        warning: current.warning,
        clearEpoch: epoch,
      ),
    );
  }

  Future<void> _refreshAfterCommit(
    String bufferId,
    int historyGeneration,
    int bufferGeneration, {
    LocalHistoryBufferSnapshot? capturedSnapshot,
    bool publishBinding = true,
  }) async {
    final generation = ++_loadGeneration;
    bool current() =>
        generation == _loadGeneration &&
        _operationIsCurrent(bufferId, historyGeneration, bufferGeneration);
    try {
      final loaded = await _store.load();
      if (!current()) return;
      await _publishSnapshot(
        loaded,
        capturedBufferId: publishBinding ? bufferId : null,
        capturedSnapshot: capturedSnapshot,
      );
    } on Object catch (error) {
      if (!current()) return;
      _storeWarning = LocalHistoryWarning(
        error is UnsupportedLocalHistoryFormat
            ? LocalHistoryWarningKind.unsupportedFormat
            : LocalHistoryWarningKind.unavailable,
        detail: error is UnsupportedLocalHistoryFormat
            ? error.version?.toString()
            : error.toString(),
      );
      state = state.copyWith(loading: false, warning: _presentationWarning());
    }
  }

  Future<bool> _completePendingUntitledPromotion(
    String bufferId, {
    int? acceptedHistoryGeneration,
    int? acceptedBufferGeneration,
  }) async {
    final promotion = _promotions.pending[bufferId];
    if (promotion == null) return true;
    final promotionHistoryGeneration =
        acceptedHistoryGeneration ?? _historyGeneration;
    final promotionBufferGeneration =
        acceptedBufferGeneration ?? _bufferGeneration(bufferId);
    LocalHistoryPendingIdentityPromotion? expected = promotion;
    bool stillCurrent() =>
        _operationIsCurrent(
          bufferId,
          promotionHistoryGeneration,
          promotionBufferGeneration,
        ) &&
        identical(_promotions.pending[bufferId], expected);
    if (!stillCurrent()) return true;
    _pathOperationBlocksOwner(bufferId, promotion.destinationPath);
    if (!await _settlePromotionPathDependencies(
      bufferId,
      promotion.documentId,
      promotion.destinationPath,
    )) {
      return false;
    }
    if (!stillCurrent()) return true;
    try {
      final staleOwner = await stalePromotionOwner(_store, promotion);
      if (!stillCurrent()) return true;
      final document = await _store.promoteUntitledDocument(
        documentId: promotion.documentId,
        destinationPath: promotion.destinationPath,
        displayName: promotion.displayName,
        updatedAt: _clock().toUtc(),
        staleDestinationOwner: staleOwner,
      );
      if (!stillCurrent()) return true;
      if (document == null) {
        final current = await _store.load();
        if (!stillCurrent()) return true;
        if (promotion.acceptedClearEpoch case final accepted?
            when accepted != current.clearEpoch) {
          _promotions.take(bufferId);
          expected = null;
          if (_documentIdsByBuffer[bufferId] == promotion.documentId) {
            _documentIdsByBuffer.remove(bufferId);
          }
          _failures.clearStage(bufferId, HistoryFailureStage.promotion);
          _retiredDurableWorkOwnerIds.add(promotion.durableOwner);
          await _publishSnapshot(current);
          _showCaptureFailure();
          return true;
        }
        _recordFailure(
          bufferId,
          HistoryCaptureFailure(
            detail: promotion.destinationPath,
            displayName: promotion.displayName,
            retryable: false,
            stage: HistoryFailureStage.promotion,
          ),
        );
        return false;
      }
      _documentIdsByBuffer[bufferId] = document.id;
      _promotions.take(bufferId);
      expected = null;
      final protection = _protections[bufferId];
      if (protection != null &&
          protection.reason == LocalHistoryCaptureReason.saved &&
          protection.snapshot.path != null &&
          p.equals(protection.snapshot.path!, promotion.destinationPath)) {
        // The first-save promotion now owns the destination. A protection
        // staged while that path was vacant must bind to this identity rather
        // than repeating its obsolete vacancy check against itself.
        _protections[bufferId] = HistoryProtection(
          snapshot: protection.snapshot,
          reason: protection.reason,
          force: protection.force,
          bindResult: true,
          captureId: protection.captureId,
        );
      }
      if (!_ownerHasRetainedCaptureWork(bufferId)) {
        _retiredDurableWorkOwnerIds.add(promotion.durableOwner);
      }
      _failures.clearStage(bufferId, HistoryFailureStage.promotion);
      _showCaptureFailure();
      await _refreshAfterCommit(
        bufferId,
        promotionHistoryGeneration,
        promotionBufferGeneration,
      );
      return true;
    } on Object catch (error) {
      if (!stillCurrent()) return true;
      _recordFailure(
        bufferId,
        HistoryCaptureFailure(
          detail: error.toString(),
          displayName: promotion.destinationPath,
          retryable: captureErrorIsRetryable(error),
          stage: HistoryFailureStage.promotion,
        ),
      );
      _scheduleCheckpoint(bufferId);
      return false;
    }
  }

  Future<T> _enqueue<T>(
    String bufferId,
    Future<T> Function() operation, {
    bool persistDurableState = true,
  }) {
    return _work.enqueue(bufferId, () async {
      final durableBefore = captureJournal().fingerprint;
      try {
        return await operation();
      } finally {
        if (_closedBuffers.contains(bufferId) &&
            (bufferId.startsWith('history-capture:') ||
                bufferId.startsWith('history-promotion:')) &&
            !_ownerHasRetainedCaptureWork(bufferId) &&
            !_paths.pending.any(
              (pathOperation) =>
                  pathOperation.affectedOwners.contains(bufferId),
            )) {
          _retiredDurableWorkOwnerIds.add(bufferId);
        }
        if (persistDurableState) {
          await _persistDurableStateIfChanged(durableBefore);
        } else if (durableBefore != captureJournal().fingerprint) {
          _durableStateDirty = true;
        }
      }
    });
  }

  void _retireIfIdle(String bufferId) {
    if (ref.mounted &&
        _closedBuffers.contains(bufferId) &&
        !_hasOutstandingWork(bufferId)) {
      _retireClosedBuffer(bufferId);
      _showCaptureFailure();
    }
  }

  void _cancelCheckpoints({bool clearTransitions = true}) {
    _timers.cancelTimers();
    _pending.clear();
    _baselines.clear();
    _baselinesRequiringVacantPath.clear();
    _baselineSaveDestinations.clear();
    _protections.clear();
    if (clearTransitions) _pathTransitions.clear();
  }

  void _scheduleCheckpoint(String bufferId) {
    if (bufferId != _pathRemapOwner && _pathOperationBlocksOwner(bufferId)) {
      _scheduleCheckpoint(_pathRemapOwner);
      return;
    }
    if (!ref.mounted ||
        _settling > 0 ||
        _pathTransitions.containsKey(bufferId) ||
        !_hasRetryableWork(bufferId)) {
      return;
    }
    _timers.schedule(bufferId, policy.checkpointInterval, () {
      if (!ref.mounted || _pathTransitions.containsKey(bufferId)) return;
      final historyGeneration = _historyGeneration;
      final bufferGeneration = _bufferGeneration(bufferId);
      unawaited(
        _enqueue(bufferId, () async {
          if (!_operationIsCurrent(
            bufferId,
            historyGeneration,
            bufferGeneration,
          )) {
            return;
          }
          await _settleBufferWork(bufferId, automatic: true);
          _scheduleCheckpoint(bufferId);
        }),
      );
    });
  }

  Future<bool> _capturePending(
    String bufferId,
    LocalHistoryBufferSnapshot snapshot, {
    bool allowDuringPathTransition = false,
    int? acceptedHistoryGeneration,
    int? acceptedBufferGeneration,
  }) async {
    final captureHistoryGeneration =
        acceptedHistoryGeneration ?? _historyGeneration;
    final captureBufferGeneration =
        acceptedBufferGeneration ?? _bufferGeneration(bufferId);
    if (!_operationIsCurrent(
      bufferId,
      captureHistoryGeneration,
      captureBufferGeneration,
    )) {
      return true;
    }
    if (!_pendingIsEligible(snapshot)) {
      _pending.remove(bufferId);
      _timers.cancel(bufferId);
      _failures.clearStage(bufferId, HistoryFailureStage.checkpoint);
      _showCaptureFailure();
      return true;
    }
    if (snapshot.captureId == null) {
      snapshot = snapshot.withCaptureId(_owner.nextOperationId());
      if (_pending[bufferId]?.revision == snapshot.revision) {
        _pending[bufferId] = snapshot;
      }
      await _persistDurableStateNow();
    }
    final captured = await _capture(
      snapshot,
      LocalHistoryCaptureReason.automaticCheckpoint,
      allowDuringPathTransition: allowDuringPathTransition,
      acceptedHistoryGeneration: captureHistoryGeneration,
      acceptedBufferGeneration: captureBufferGeneration,
    );
    if (!_operationIsCurrent(
      bufferId,
      captureHistoryGeneration,
      captureBufferGeneration,
    )) {
      return true;
    }
    if (captured && !_pathTransitions.containsKey(bufferId)) {
      _acknowledgePending(bufferId, snapshot.revision);
    }
    final remaining = _pending[bufferId];
    if (remaining != null) {
      final failure = _failures.getFailure(
        bufferId,
        HistoryFailureStage.checkpoint,
      );
      if (captured || failure?.retryable == true) {
        _scheduleCheckpoint(bufferId);
      }
    }
    return captured && !_pending.containsKey(bufferId);
  }

  void _retainPending(LocalHistoryBufferSnapshot snapshot) {
    if (!_pendingIsEligible(snapshot)) return;
    final current = _pending[snapshot.bufferId];
    if (current != null &&
        current.revision == snapshot.revision &&
        current.captureId != null &&
        snapshot.captureId == null) {
      snapshot = snapshot.withCaptureId(current.captureId);
    }
    if (current == null || current.revision <= snapshot.revision) {
      _pending[snapshot.bufferId] = snapshot;
    }
    if (_failures
            .getFailure(snapshot.bufferId, HistoryFailureStage.checkpoint)
            ?.retryable !=
        false) {
      _scheduleCheckpoint(snapshot.bufferId);
    }
  }

  void _acknowledgePending(String bufferId, int capturedRevision) {
    final pending = _pending[bufferId];
    if (pending != null && pending.revision <= capturedRevision) {
      _pending.remove(bufferId);
      _timers.cancel(bufferId);
      _failures.clearStage(
        bufferId,
        HistoryFailureStage.checkpoint,
        capturedRevision,
      );
      _scheduleCheckpoint(bufferId);
    }
  }

  bool _pendingIsEligible(LocalHistoryBufferSnapshot snapshot) {
    final currentPolicy = policy;
    return currentPolicy.recordingEnabled &&
        !currentPolicy.excludes(snapshot.path);
  }

  int _bufferGeneration(String bufferId) => _bufferGenerations[bufferId] ?? 0;

  bool _operationIsCurrent(
    String bufferId,
    int historyGeneration,
    int bufferGeneration,
  ) =>
      ref.mounted &&
      historyGeneration == _historyGeneration &&
      bufferGeneration == _bufferGeneration(bufferId);

  void _invalidateBufferWork(String bufferId) {
    _bufferGenerations[bufferId] = _bufferGeneration(bufferId) + 1;
    _timers.cancel(bufferId);
    _pending.remove(bufferId);
    _baselines.remove(bufferId);
    _baselinesRequiringVacantPath.remove(bufferId);
    _baselineSaveDestinations.remove(bufferId);
    _protections.remove(bufferId);
    _failures.remove(bufferId);
  }

  void _removeExcludedCaptureSides(String owner) {
    final excludedPending = policy.excludes(_pending[owner]?.path);
    final excludedBaseline = policy.excludes(_baselines[owner]?.path);
    final excludedDestination = policy.excludes(
      _baselineSaveDestinations[owner]?.path,
    );
    final excludedProtection = policy.excludes(
      _protections[owner]?.snapshot.path,
    );
    final excludedInFlight = policy.excludes(_inFlightSnapshots[owner]?.path);
    if (!excludedPending &&
        !excludedBaseline &&
        !excludedDestination &&
        !excludedProtection &&
        !excludedInFlight) {
      return;
    }

    // Reject an async completion accepted under the previous policy, then
    // remove only the excluded side. A first-save recovery can intentionally
    // carry an untitled source baseline and a named destination obligation on
    // one owner until the source identity is established.
    _bufferGenerations[owner] = _bufferGeneration(owner) + 1;
    _timers.cancel(owner);
    if (excludedPending) {
      _pending.remove(owner);
      _failures.clearStage(owner, HistoryFailureStage.checkpoint);
    }
    if (excludedBaseline) {
      _baselines.remove(owner);
      _baselinesRequiringVacantPath.remove(owner);
      _baselineSaveDestinations.remove(owner);
      _failures.clearStage(owner, HistoryFailureStage.baseline);
    } else if (excludedDestination) {
      _baselineSaveDestinations.remove(owner);
    }
    if (excludedProtection) {
      _protections.remove(owner);
      _failures.clearStage(owner, HistoryFailureStage.protection);
    }
    if (_ownerHasRetainedCaptureWork(owner)) {
      _scheduleCheckpoint(owner);
    } else if (owner.startsWith('history-capture:') ||
        owner.startsWith('history-promotion:')) {
      _retiredDurableWorkOwnerIds.add(owner);
    }
  }

  Future<void> _applyRecordingPolicy(AppSettings settings) async {
    final durableBefore = captureJournal().fingerprint;
    if (!settings.localHistoryRecordingEnabled) {
      final cancelledDetachedOwners = _workOwners.where(
        (owner) =>
            (owner.startsWith('history-capture:') ||
                owner.startsWith('history-promotion:')) &&
            !_promotions.pending.containsKey(owner),
      );
      _historyGeneration++;
      _cancelCheckpoints(clearTransitions: false);
      _failures.clear();
      _retiredDurableWorkOwnerIds.addAll(cancelledDetachedOwners);
      for (final operation in _pendingSaveAsOperations.values.toList()) {
        _pendingSaveAsOperations[operation.operationId] = operation
            .cancelHistory();
      }
      _showCaptureFailure();
      _scheduleCheckpoint(_pathRemapOwner);
      await _persistPolicyCancellation(durableBefore);
      return;
    }
    final captureOwners = <String>{
      ..._pending.keys,
      ..._baselines.keys,
      ..._baselineSaveDestinations.keys,
      ..._protections.keys,
      ..._inFlightSnapshots.keys,
    };
    for (final owner in captureOwners) {
      _removeExcludedCaptureSides(owner);
    }
    _retiredDurableWorkOwnerIds.addAll(
      _promotions.retireWhere(
        (promotion) => policy.excludes(promotion.destinationPath),
      ),
    );
    for (final operation in _pendingSaveAsOperations.values.toList()) {
      var narrowed = operation.withRecordedSides(
        source: !policy.excludes(operation.source.path),
        destination: !policy.excludes(operation.destination.path),
      );
      if (policy.excludes(operation.destination.path)) {
        narrowed = narrowed.withoutFirstSaveLineageTransition();
      }
      _pendingSaveAsOperations[operation.operationId] = narrowed;
    }
    _showCaptureFailure();
    await _persistPolicyCancellation(durableBefore);
  }

  Future<void> _persistPolicyCancellation(String durableBefore) async {
    try {
      await _persistDurableStateIfChanged(durableBefore);
    } on Object catch (error) {
      _storeWarning = LocalHistoryWarning(
        LocalHistoryWarningKind.unavailable,
        detail: error.toString(),
      );
      _showCaptureFailure();
    }
  }

  bool _sameCapturedSnapshot(
    LocalHistoryBufferSnapshot? left,
    LocalHistoryBufferSnapshot right,
  ) =>
      left != null &&
      left.revision == right.revision &&
      left.text == right.text &&
      sameHistoryPath(left.path, right.path) &&
      _sameHistoryFormat(left.format, right.format) &&
      left.captureId == right.captureId &&
      left.acceptedClearEpoch == right.acceptedClearEpoch &&
      left.acceptedAt == right.acceptedAt &&
      left.acceptedDocumentId == right.acceptedDocumentId &&
      left.remoteNote == right.remoteNote;

  bool _hasRetryableWork(String id) {
    if (id == _pathRemapOwner) {
      return _paths.hasRetryableWork;
    }
    bool retryable(HistoryFailureStage stage) =>
        _failures.getFailure(id, stage)?.retryable != false;
    // A failed prerequisite prevents later automatic work from cycling on it.
    if (_baselines.containsKey(id) &&
        !retryable(HistoryFailureStage.baseline)) {
      return false;
    }
    if (_promotions.pending.containsKey(id) &&
        !retryable(HistoryFailureStage.promotion)) {
      return false;
    }
    return (_baselines.containsKey(id) &&
            retryable(HistoryFailureStage.baseline)) ||
        (_pending.containsKey(id) &&
            retryable(HistoryFailureStage.checkpoint)) ||
        (_protections.containsKey(id) &&
            retryable(HistoryFailureStage.protection)) ||
        (_promotions.pending.containsKey(id) &&
            retryable(HistoryFailureStage.promotion));
  }

  void _recordFailure(String owner, HistoryCaptureFailure failure) {
    _failures.record(owner, failure);
    _showCaptureFailure();
  }

  LocalHistoryWarning? _pathWarningForOwner(String? owner) {
    if (owner == null) return null;
    final operation = _paths.pending
        .where(
          (candidate) =>
              candidate.errorDetail != null &&
              candidate.affectedOwners.contains(owner),
        )
        .firstOrNull;
    if (operation == null) return null;
    return LocalHistoryWarning(
      operation.warningKind,
      ownerBufferId: owner,
      ownerDisplayName: operation.warningPath,
      detail: operation.errorDetail,
    );
  }

  LocalHistoryWarning? _pathWarningForDocument(String? documentId) {
    if (documentId == null) return null;
    final operation = _paths.pending
        .where(
          (candidate) =>
              candidate.errorDetail != null &&
              candidate.documentIds.contains(documentId),
        )
        .firstOrNull;
    if (operation == null) return null;
    return LocalHistoryWarning(
      operation.warningKind,
      ownerDisplayName: operation.warningPath,
      detail: operation.errorDetail,
    );
  }

  LocalHistoryWarning? _presentationWarning() {
    final selectedId = state.selectedDocumentId;
    final selectedOwner = _documentIdsByBuffer.entries
        .where(
          (entry) => entry.value == selectedId && _failures.contains(entry.key),
        )
        .firstOrNull
        ?.key;
    final scopedOwner = selectedOwner ?? _normalBrowsingScope?.bufferId;
    final warning = _failures.warningFor(scopedOwner);
    if (warning != null) return warning;
    final pathWarning =
        _pathWarningForOwner(scopedOwner) ??
        _pathWarningForDocument(state.selectedDocumentId);
    if (pathWarning != null) return pathWarning;
    if (_storeWarning != null) return _storeWarning;
    final retainedPathOperation = _paths.pending
        .where((operation) => operation.errorDetail != null)
        .firstOrNull;
    if (retainedPathOperation != null) {
      return LocalHistoryWarning(
        retainedPathOperation.warningKind,
        ownerDisplayName: retainedPathOperation.warningPath,
        detail: retainedPathOperation.errorDetail,
      );
    }
    return _failures.firstWarning;
  }

  void _showCaptureFailure() {
    if (ref.mounted) state = state.copyWith(warning: _presentationWarning());
  }

  Future<void> _publishSnapshot(
    LocalHistorySnapshot snapshot, {
    String? capturedBufferId,
    LocalHistoryBufferSnapshot? capturedSnapshot,
    LocalHistoryWarning? warning,
    String? explicitlyClearedDocumentId,
    bool clearAllComparisons = false,
  }) async {
    if (!ref.mounted) return;
    _clearEpochLoaded = true;
    _storeWarning = warning;
    _snapshotGeneration++;
    if (capturedBufferId != null &&
        _normalBrowsingScope?.bufferId == capturedBufferId &&
        capturedSnapshot != null &&
        capturedSnapshot.revision >= _normalBrowsingScope!.revision) {
      _normalBrowsingScope = capturedSnapshot;
    }

    var selectedDocumentId = state.selectedDocumentId;
    if (!state.inspectingRetainedDocument) {
      final scope = _normalBrowsingScope;
      if (scope != null) {
        selectedDocumentId = _documentIdsByBuffer[scope.bufferId];
        if (selectedDocumentId != null &&
            !snapshot.documents.any(
              (document) => document.id == selectedDocumentId,
            )) {
          selectedDocumentId = null;
        }
        if (selectedDocumentId == null && scope.path != null) {
          final byPath = snapshot.documents
              .where(
                (document) =>
                    !document.deleted &&
                    document.currentPath != null &&
                    p.equals(document.currentPath!, scope.path!),
              )
              .firstOrNull;
          if (byPath != null) {
            selectedDocumentId = byPath.id;
            _documentIdsByBuffer[scope.bufferId] = byPath.id;
          }
        }
      }
    }
    if (selectedDocumentId != null &&
        !snapshot.documents.any(
          (document) => document.id == selectedDocumentId,
        )) {
      selectedDocumentId = null;
    }

    var selectedRevisionId = state.selectedRevisionId;
    var selectedRevision = state.selectedRevision;
    var effectiveWarning = _presentationWarning();
    final selectedSummary = selectedRevisionId == null
        ? null
        : snapshot.revisions
              .where((revision) => revision.id == selectedRevisionId)
              .firstOrNull;
    final comparisonWasExplicitlyCleared =
        clearAllComparisons ||
        (explicitlyClearedDocumentId != null &&
            ((state.selectedDocumentId == explicitlyClearedDocumentId &&
                    selectedRevisionId != null) ||
                selectedRevision?.summary.documentId ==
                    explicitlyClearedDocumentId ||
                selectedSummary?.documentId == explicitlyClearedDocumentId));
    if (selectedRevisionId != null &&
        (selectedSummary == null ||
            selectedSummary.documentId != selectedDocumentId)) {
      selectedRevisionId = null;
      selectedRevision = null;
      if (!comparisonWasExplicitlyCleared && effectiveWarning == null) {
        effectiveWarning = const LocalHistoryWarning(
          LocalHistoryWarningKind.revisionMissing,
        );
      }
    }
    if (comparisonWasExplicitlyCleared) {
      selectedRevisionId = null;
      selectedRevision = null;
    }

    state = state.copyWith(
      snapshot: snapshot,
      searchRevision: state.searchRevision + 1,
      loading: false,
      selectedDocumentId: selectedDocumentId,
      selectedRevisionId: selectedRevisionId,
      selectedRevision: selectedRevision,
      warning: effectiveWarning,
    );
  }

  void _invalidateFindRequests() {
    _snapshotGeneration++;
    state = state.copyWith(searchRevision: state.searchRevision + 1);
  }

  /// Searches a retained snapshot without binding an editor, capturing a
  /// revision, selecting a timeline or replacing an existing comparison.
  Future<LocalHistorySearchPage?> findRetained({
    required String query,
    String? documentId,
    int maximumResults = 80,
    bool Function()? isCancelled,
    void Function(LocalHistorySearchPage page)? onProgress,
  }) async {
    final snapshot = state.snapshot;
    final version = _snapshotGeneration;
    bool current() =>
        ref.mounted &&
        version == _snapshotGeneration &&
        !(isCancelled?.call() ?? false);
    return searchRetainedHistory(
      store: _store,
      snapshot: snapshot,
      current: current,
      query: query,
      documentId: documentId,
      maximumResults: maximumResults,
      onProgress: onProgress,
    );
  }

  void _setWarning(LocalHistoryWarningKind kind, [String? detail]) {
    if (ref.mounted) {
      state = state.copyWith(
        warning: LocalHistoryWarning(kind, detail: detail),
      );
    }
  }
}

class _SaveAsDestinationBinding {
  const _SaveAsDestinationBinding({
    this.documentId,
    this.expectedTarget,
    this.requireVacantPath = false,
  });

  final String? documentId;
  final LocalHistoryPathTarget? expectedTarget;
  final bool requireVacantPath;
}

bool _sameHistoryFormat(TextFormatMetadata left, TextFormatMetadata right) =>
    left.hasUtf8Bom == right.hasUtf8Bom &&
    left.lineEnding == right.lineEnding &&
    left.hasFinalNewline == right.hasFinalNewline &&
    left.lfCount == right.lfCount &&
    left.crlfCount == right.crlfCount &&
    left.crCount == right.crCount;
