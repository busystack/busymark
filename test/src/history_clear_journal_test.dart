import 'dart:async';

import 'package:busymark/src/core/keyed_task_queue.dart';
import 'package:busymark/src/document/text_format_metadata.dart';
import 'package:busymark/src/local_history/history_clear_journal.dart';
import 'package:busymark/src/local_history/history_journal_changes.dart';
import 'package:busymark/src/local_history/local_history_models.dart';
import 'package:busymark/src/local_history/local_history_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const clear = LocalHistoryPendingClear(operationId: 'doc', documentId: 'x');
  const all = LocalHistoryPendingClear(operationId: 'all');
  late KeyedTaskQueue<String> queue;
  late HistoryJournalChanges changes;
  late HistoryClearJournal journal;
  late MemoryLocalHistoryStore store;
  setUp(() {
    queue = KeyedTaskQueue();
    changes = HistoryJournalChanges();
    journal = HistoryClearJournal(changes, retiredOwners: {});
    store = MemoryLocalHistoryStore();
  });

  test(
    'only the latest applicable non-retired clear determines the epoch',
    () async {
      journal.restore([all, clear]);
      expect(journal.pendingEpoch('x'), 'doc');
      expect(journal.pendingEpoch('y'), 'all');
      expect(journal.pendingEpoch(null), 'all');
      await journal.retire(clear);
      journal.restore([clear]);
      expect(journal.pendingEpoch('x'), 'all');
      expect(journal.snapshot, [all]);
    },
  );

  test(
    'all reservations precede persistence and hold until the store is cleared',
    () async {
      final admitted = Completer<void>();
      final release = Completer<void>();
      final writes = <List<LocalHistoryPendingClear>>[];
      changes.write = () async {
        writes.add(journal.snapshot);
        if (!admitted.isCompleted) {
          admitted.complete();
          await release.future;
        }
        return true;
      };
      final clearing = journal.execute(
        clear,
        store: store,
        owners: ['a', 'b'],
        enqueue: queue.enqueue<void>,
      );
      final seen = <String>[];
      final captures = [
        for (final id in ['a', 'b'])
          queue.enqueue(
            id,
            () async => seen.add((await store.load()).clearEpoch),
          ),
      ];
      await admitted.future;
      expect(journal.pendingEpoch('x'), clear.operationId);
      expect(seen, isEmpty);
      release.complete();
      await clearing;
      await Future.wait(captures);
      expect(seen, ['doc', 'doc']);
      expect(writes, [
        [clear],
        isEmpty,
      ]);
      expect(journal.hasPending, isFalse);
    },
  );

  test(
    'a failed admission write leaves the store intact and releases owners',
    () async {
      changes.write = () async => throw StateError('write failed');
      await expectLater(
        journal.execute(
          clear,
          store: store,
          owners: ['a'],
          enqueue: queue.enqueue<void>,
        ),
        throwsStateError,
      );
      await queue.drain();
      expect(queue.keys, isEmpty);
      expect(journal.snapshot, [clear]);
      expect((await store.load()).clearEpoch, isEmpty);
      expect(changes.isDirty, isTrue);
    },
  );

  test(
    'replaying an applied clear after a lost acknowledgement preserves new revisions',
    () async {
      final durable = <LocalHistoryPendingClear>[];
      changes.write = () async {
        if (!journal.hasPending) throw StateError('lost acknowledgement');
        durable.addAll(journal.snapshot);
        return true;
      };
      await expectLater(
        journal.execute(
          all,
          store: store,
          owners: ['a'],
          enqueue: queue.enqueue<void>,
        ),
        throwsStateError,
      );
      expect(durable, [all]);
      final newer = await store.capture(
        LocalHistoryCaptureRequest(
          displayName: 'Note',
          path: '/docs/note.md',
          source: 'after clear',
          format: TextFormatMetadata.utf8Lf,
          capturedAt: DateTime.now().toUtc(),
          reason: LocalHistoryCaptureReason.saved,
          acceptedClearEpoch: all.operationId,
        ),
        const LocalHistoryPolicy(),
      );
      final restored = HistoryClearJournal(
        HistoryJournalChanges(),
        retiredOwners: {},
      )..restore(durable);
      final pending = restored.snapshot.single;
      await restored.applyOnce(store, pending);
      await restored.retire(pending);
      expect(restored.hasPending, isFalse);
      expect((await store.load()).revisions.single.id, newer.revision!.id);
    },
  );
}
