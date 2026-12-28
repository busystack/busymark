import 'dart:async';

import 'package:busymark/src/document/text_format_metadata.dart';
import 'package:busymark/src/local_history/history_journal_changes.dart';
import 'package:busymark/src/local_history/history_path_journal.dart';
import 'package:busymark/src/local_history/identity_promotion_journal.dart';
import 'package:busymark/src/local_history/local_history_models.dart';
import 'package:busymark/src/local_history/save_as_journal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late HistoryJournalChanges changes;
  late int writes;
  setUp(() {
    writes = 0;
    changes = HistoryJournalChanges()
      ..write = () async {
        writes++;
        return true;
      };
  });

  test(
    'ordinary writes coalesce but an explicit checkpoint always runs',
    () async {
      await changes.persist();
      expect(writes, 0);
      changes.changed();
      final first = changes.persist();
      expect(changes.persist(), same(first));
      expect(await first, isTrue);
      await changes.persist();
      expect(writes, 1);
      await changes.persist(force: true);
      expect(writes, 2);
      expect(changes.isDirty, isFalse);
    },
  );

  test(
    'replaying persisted data cannot acknowledge other dirty work',
    () async {
      final owners = JournalSet((_) => changes.changed());
      changes.restore(() => owners.add('restored'));
      expect(changes.isDirty, isFalse);
      owners.add('new');
      changes.restore(() => owners.add('other'));
      expect(changes.isDirty, isTrue);
      await changes.persist();
      expect(writes, 1);
    },
  );

  test('a successful write cannot acknowledge a later change', () async {
    final gate = Completer<bool>();
    changes.write = () => gate.future;
    changes.changed();
    final first = changes.persist();
    changes.changed();
    gate.complete(true);
    expect(await first, isTrue);
    expect(changes.isDirty, isTrue);
    await changes.persist();
    expect(changes.isDirty, isFalse);
  });

  test('a stale completion cannot undo a newer successful write', () async {
    final gate = Completer<bool>();
    final save = changes.write;
    changes.write = () => gate.future;
    final first = changes.persist(force: true);
    changes.write = save;
    changes.changed();
    expect(await changes.persist(), isTrue);
    gate.complete(false);
    expect(await first, isFalse);
    await changes.persist();
    expect(changes.isDirty, isFalse);
    expect(writes, 1);
  });

  test('declined and throwing writes leave a retryable revision', () async {
    final save = changes.write;
    changes.write = () async => false;
    expect(await changes.persist(force: true), isFalse);
    expect(changes.isDirty, isTrue);
    changes.write = () => throw StateError('unavailable');
    await expectLater(changes.persist(), throwsStateError);
    expect(changes.isDirty, isTrue);
    changes.write = save;
    expect(await changes.persist(), isTrue);
    expect(writes, 1);
    expect(changes.isDirty, isFalse);
  });

  const firstSave = LocalHistoryPendingSaveAs(
    operationId: 'save',
    bufferId: 'buffer',
    recoveryOwnerId: 'owner',
    sourceDocumentId: 'draft',
    destinationDocumentId: null,
    source: LocalHistoryRetainedSnapshot(
      displayName: 'Untitled',
      source: 'draft',
      revision: 2,
      format: TextFormatMetadata.utf8Lf,
      untitled: true,
    ),
    destination: LocalHistoryRetainedSnapshot(
      displayName: 'A',
      path: '/a.md',
      source: 'draft',
      revision: 2,
      format: TextFormatMetadata.utf8Lf,
    ),
    destinationExisted: false,
    phase: LocalHistoryPathReconciliationPhase.executing,
    firstSaveLineageTransition: true,
  );

  test(
    'a failed begin cannot undo a concurrent clear or accept stale work',
    () async {
      final journal = SaveAsJournal(changes, retiredOwners: {});
      final prepared = firstSave.withPhase(
        LocalHistoryPathReconciliationPhase.prepared,
      );
      journal.restore([prepared]);
      expect(changes.isDirty, isFalse);
      final barrier = Completer<bool>();
      changes.write = () => barrier.future;
      final begin = journal.begin('save');
      expect(journal.interrupted('buffer', 'draft'), isNotNull);
      journal.clearDocument('draft', {});
      barrier.completeError(StateError('checkpoint failed'));
      await expectLater(begin, throwsStateError);
      final current = journal.lookup('save')!;
      expect(current.recordSourceHistory, isFalse);
      expect(current.recordDestinationHistory, isFalse);
      expect(current.firstSaveLineageTransition, isFalse);
      expect(changes.isDirty, isTrue);
    },
  );

  test(
    'external Save As records stay durable until both sides are retired',
    () {
      final retired = <String>{};
      final journal = SaveAsJournal(changes, retiredOwners: retired);
      journal.restore([
        firstSave,
        firstSave.withPhase(LocalHistoryPathReconciliationPhase.prepared),
      ]);
      expect(journal.lookup('save'), same(firstSave));
      journal.transferToExternalOwner('save');
      expect(journal.hasPending, isFalse);
      expect(journal.lookup('save'), isNull);
      journal.clearDocument('destination', {'/a.md'});
      expect(journal.snapshot.single.recordSourceHistory, isTrue);
      expect(journal.snapshot.single.recordDestinationHistory, isFalse);
      expect(retired, isEmpty);
      journal.clearDocument('draft', {});
      expect(retired, {'save'});
      journal.restore([firstSave]);
      expect(journal.snapshot, isEmpty);
    },
  );

  test(
    'recording cancellation preserves a first save until its lineage commits',
    () async {
      final journal = SaveAsJournal(changes, retiredOwners: {});
      await journal.stage(
        firstSave.withPhase(LocalHistoryPathReconciliationPhase.prepared),
      );
      expect(await journal.begin('save'), isTrue);
      journal.cancelRecording();
      expect(await journal.commit('save'), isTrue);
      final current = journal.lookup('save')!;
      expect(current.firstSaveLineageTransition, isTrue);
      expect(current.recordSourceHistory, isFalse);
      expect(current.recordDestinationHistory, isFalse);
      expect(changes.isDirty, isFalse);
      expect(writes, 3);
    },
  );

  test(
    'Save As clear narrows only the affected lineage and preserves ownership',
    () {
      expect(firstSave.afterDocumentClear('other', {}), isNull);
      final destination = firstSave.afterDocumentClear('other', {'/a.md'})!;
      expect(destination.recordSourceHistory, isTrue);
      expect(destination.recordDestinationHistory, isFalse);
      expect(destination.firstSaveLineageTransition, isTrue);
      expect(
        destination.withRecordedSides(source: true, destination: true),
        same(destination),
      );
      final cleared = destination.afterDocumentClear('draft', {})!;
      expect(cleared.recordSourceHistory, isFalse);
      expect(cleared.recordDestinationHistory, isFalse);
      expect(cleared.firstSaveLineageTransition, isFalse);
      expect(cleared.recoveryOwnerId, firstSave.recoveryOwnerId);
      expect(cleared.phase, firstSave.phase);
      final cancelled = firstSave.cancelHistory();
      expect(cancelled.firstSaveLineageTransition, isTrue);
      expect(cancelled.cancelHistory(), same(cancelled));
    },
  );

  test('bulk capture edits track detached owners only', () async {
    final pending = JournalMap<int>(changes.detachedChanged);
    final vacant = JournalSet(changes.detachedChanged);
    const owner = 'history-capture:closed';
    pending['live'] = 1;
    vacant.add('live');
    expect(changes.isDirty, isFalse);
    pending.putIfAbsent(owner, () => 2);
    expect(changes.isDirty, isTrue);
    await changes.persist();
    pending[owner] = 2;
    pending.remove('missing');
    expect(changes.isDirty, isFalse);
    pending.updateAll((_, value) => value + 1);
    expect(changes.isDirty, isTrue);
    await changes.persist();
    pending.removeWhere((_, value) => value == 3);
    expect(changes.isDirty, isTrue);
    await changes.persist();
    vacant.addAll(['live', owner]);
    expect(changes.isDirty, isTrue);
    await changes.persist();
    vacant.add(owner);
    expect(changes.isDirty, isFalse);
    vacant.clear();
    expect(changes.isDirty, isTrue);
    await changes.persist();
    pending.clear();
    expect(changes.isDirty, isFalse);
  });

  test(
    'path phases, targets and owners are durable while retry flags are transient',
    () async {
      final paths = HistoryPathJournal(onChanged: changes.changed);
      final op = HistoryPathDeletion(
        operationId: 'delete',
        path: '/a',
        recursive: false,
        affectedOwners: {},
        targets: [],
        committed: false,
      );
      paths.add(op);
      expect(changes.isDirty, isTrue);
      await changes.persist();
      op
        ..retryable = false
        ..errorDetail = 'try later';
      expect(changes.isDirty, isFalse);
      op.phase = LocalHistoryPathReconciliationPhase.executing;
      expect(changes.isDirty, isTrue);
      await changes.persist();
      op.affectedOwners.add('owner');
      expect(changes.isDirty, isTrue);
      await changes.persist();
      op.targets['doc'] = const LocalHistoryPathTarget(
        documentId: 'doc',
        expectedPath: '/a',
        versionToken: '1',
      );
      expect(changes.isDirty, isTrue);
      await changes.persist();
      paths.clearHistory();
      expect(op.targets, isEmpty);
      expect(changes.isDirty, isTrue);
      await changes.persist();
      expect(paths.complete(op), isTrue);
      expect(changes.isDirty, isTrue);
      await changes.persist();
      op.affectedOwners.clear();
      paths.retire('delete');
      expect(changes.isDirty, isFalse);
    },
  );

  test(
    'first-save promotion changes include epoch updates and retirement',
    () async {
      final promotions = IdentityPromotionJournal(onChanged: changes.changed);
      promotions.stage(
        const LocalHistoryPendingIdentityPromotion(
          bufferId: 'tab',
          documentId: 'doc',
          destinationPath: '/a',
          displayName: 'a',
        ),
      );
      expect(changes.isDirty, isTrue);
      await changes.persist();
      promotions.advanceClearEpoch('epoch');
      expect(changes.isDirty, isTrue);
      await changes.persist();
      promotions.retireWhere((entry) => entry.bufferId == 'tab');
      expect(changes.isDirty, isTrue);
    },
  );
}
