import 'dart:async';

import 'package:busymark/src/document/document_buffer.dart';
import 'package:busymark/src/document/workspace_model.dart';
import 'package:busymark/src/local_history/history_journal_snapshot.dart';
import 'package:busymark/src/workspace/document_authorizations.dart';
import 'package:busymark/src/workspace/document_preparation.dart';
import 'package:busymark/src/workspace/document_save_plan.dart';
import 'package:busymark/src/workspace/document_update_scheduler.dart';
import 'package:busymark/src/workspace/recovery_persistence.dart';
import 'package:busymark/src/workspace/session_persistence.dart';
import 'package:busymark/src/workspace/workspace_refresh_plan.dart';
import 'package:busymark/src/workspace/workspace_service.dart';
import 'package:busymark/src/workspace/workspace_session_checkpoint.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final workspace = Workspace(
    id: 'workspace',
    rootPath: '/project',
    kind: WorkspaceKind.markdownFolder,
    openedAt: DateTime.utc(2026),
    files: const [],
    diagnostics: const [],
  );
  DocumentBuffer buffer(String id) => DocumentBuffer(
    id: id,
    filePath: '/project/$id.md',
    text: 'one',
    lastSavedText: 'one',
    dirty: false,
  );
  final a = buffer('a'), b = buffer('b');
  final initial = WorkspaceState(
    workspace: workspace,
    documentBuffers: [a, b],
    activeBufferId: a.id,
  );

  test(
    'prepared sources ignore tab order but reject changed text and paths',
    () {
      final sources = DocumentSources([a, b]);
      expect(sources.matches([b, a]), isTrue);
      expect(sources.matches([a, b.copyWith(text: 'two')]), isFalse);
      expect(sources.matches([a, b.copyWith(filePath: '/other.md')]), isFalse);
      expect(sources.matches([b]), isFalse);
      expect(sources.matches([a, a]), isFalse);
    },
  );

  test(
    'only the newest queued parse runs and stale disk inputs cannot publish',
    () async {
      final service = _GatedPreparation();
      var disk = 1;
      final preparation = DocumentPreparation(
        service,
        () => (state: initial, navigation: 1, disk: disk),
      );
      addTearDown(preparation.dispose);
      final first = preparation.prepare(workspace, a);
      final second = preparation.prepare(workspace, b);
      final skipped = preparation.prepare(workspace, a);
      final latest = preparation.prepare(workspace, b);
      expect(service.requests, hasLength(2));
      expect(preparation.isCurrent(await skipped, [a, b]), isFalse);
      service.requests.first.complete();
      expect(preparation.isCurrent(await first, [b, a]), isTrue);
      expect(service.requests, hasLength(3));
      disk++;
      service.requests[1].complete();
      service.requests[2].complete();
      for (final result in await Future.wait([second, latest])) {
        expect(preparation.isCurrent(result, [a, b]), isFalse);
      }
    },
  );

  test(
    'manual validation consumes earlier work and releases merged follow-up edits after failure',
    () async {
      final updates = <DocumentUpdate>[];
      final running = Completer<void>();
      final manual = Completer<void>();
      final scheduler = DocumentUpdateScheduler(
        validateOnEdit: () => true,
        refresh: (request) async {
          updates.add(request);
          await running.future;
        },
      );
      addTearDown(scheduler.dispose);
      scheduler.request(rebuildPreview: false);
      scheduler.request(rebuildPreview: true);
      final result = scheduler.validateNow(() async {
        await manual.future;
        return true;
      }, busy: false);
      expect(
        await scheduler.validateNow(() async => true, busy: false),
        isFalse,
      );
      running.complete();
      await Future<void>.delayed(Duration.zero);
      scheduler.request(rebuildPreview: false, refreshOutline: true);
      scheduler.request(rebuildPreview: false);
      expect(updates, [DocumentUpdate.diagnostics]);
      manual.completeError(StateError('manual failure'));
      await expectLater(result, throwsStateError);
      expect(updates, [DocumentUpdate.diagnostics, DocumentUpdate.diagnostics]);
    },
  );

  test(
    'an identical reopened tab cannot inherit save, refresh or close authorization',
    () {
      var live = initial;
      final consent = DocumentAuthorizations(
        () => (state: live, generation: 1, revision: 0),
      );
      final save = consent.captureSave(workspace, a);
      final close = consent.captureWindowCloseAuthorization();
      expect(consent.saveCurrent(save), isTrue);
      expect(consent.allCurrent(close), isTrue);
      final reopened = buffer('a');
      live = initial.copyWith(documentBuffers: [reopened, b]);
      expect(consent.boundBuffer(save), isNull);
      expect(consent.allCurrent(close), isFalse);
      expect(consent.documentCurrent(close, b.id), isTrue);
      expect(matchesRefreshRequest(reopened, a), isFalse);
    },
  );

  test('save plans preserve edits and reject a different opening', () {
    final authorizations = DocumentAuthorizations(
      () => (state: initial, generation: 1, revision: 0),
    );
    final plan = DocumentSavePlan(
      authorizations.captureSave(workspace, a),
      '/project/c.md',
      null,
    );
    final latest = a.edited('two');
    final result = plan.apply(latest, null, dirty: true);
    expect(result.filePath, '/project/c.md');
    expect(result.text, 'two');
    expect(result.lastSavedText, 'one');
    expect(result.isDirty, isTrue);
    expect(plan.historyEntry().text, result.lastSavedText);
    expect(() => plan.apply(buffer('a'), null, dirty: false), throwsStateError);
  });

  test('an outstanding recovery write only claims its own opening', () async {
    final recovery = _GatedRecovery();
    final sessions = MemoryDocumentSessionStore();
    final checkpoints = WorkspaceCheckpoints(
      recovery: recovery,
      sessions: sessions,
      documentIdForBuffer: (_) => null,
      captureHistory: () => const HistoryJournalSnapshot(
        pendingIdentityPromotions: [],
        pendingPathReconciliations: [],
        retiredPathReconciliationIds: [],
        retiredDurableWorkOwnerIds: [],
        pendingSaveAsOperations: [],
        pendingClearOperations: [],
        retainedDetachedCaptures: [],
      ),
    );
    Future<void> persist(DocumentBuffer value) => checkpoints.persist(
      initial.copyWith(documentBuffers: [value]),
      checkpoints.captureJournal(),
      persistRemote: (_) async {},
    );
    final first = persist(a.edited('late'));
    await recovery.started.future;
    expect(sessions.value, isNull);
    final reopened = buffer('a');
    checkpoints.restoreOwners(
      [
        DocumentSessionEntry(
          id: reopened.id,
          filePath: reopened.filePath,
          untitledName: null,
          editorState: reopened.editorState,
          recoveryOwnerId: 'adopted',
        ),
      ],
      [reopened],
    );
    recovery.release.complete();
    await first;
    expect(sessions.value!.tabs.single.recoveryOwnerId, recovery.ownerId);
    await persist(reopened);
    expect(sessions.value!.tabs.single.recoveryOwnerId, 'adopted');
    await persist(reopened.edited('new'));
    expect(sessions.value!.tabs.single.recoveryOwnerId, recovery.ownerId);
  });
}

class _GatedRecovery extends MemoryDocumentRecoveryStore {
  final started = Completer<void>();
  final release = Completer<void>();
  @override
  Future<void> writeEntries(List<DocumentRecoveryEntry> entries) async {
    if (!started.isCompleted) started.complete();
    await release.future;
    await super.writeEntries(entries);
  }
}

class _GatedPreparation extends WorkspaceService {
  final requests = <Completer<void>>[];
  @override
  Future<Workspace> prepareDocument(
    Workspace workspace,
    DocumentBuffer buffer,
    Map<String, String> sources,
  ) async {
    final request = Completer<void>();
    requests.add(request);
    await request.future;
    return workspace.copyWith();
  }
}
