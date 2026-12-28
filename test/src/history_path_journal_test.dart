import 'package:busymark/src/local_history/history_path_journal.dart';
import 'package:busymark/src/local_history/local_history_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const source = LocalHistoryPathTarget(
    documentId: 'document',
    expectedPath: '/a/file.md',
    versionToken: '1',
  );
  HistoryPathRemap move(String from, String to, {bool retain = false}) =>
      HistoryPathRemap(
        operationId: from,
        sourcePath: from,
        destinationPath: to,
        affectedOwners: {'owner'},
        targets: [source.atPath('$from/file.md')],
        retainUntilAcknowledged: retain,
      );

  test('transitive conflicts cannot be overtaken by automatic retries', () {
    final journal = HistoryPathJournal();
    final first = move('/a', '/b')..retryable = false;
    final second = move('/b', '/c');
    // Only the overlapping namespaces link these operations.
    first.affectedOwners.clear();
    first.targets.clear();
    final unrelated = move('/d', '/e');
    unrelated.affectedOwners.clear();
    unrelated.targets.clear();
    journal
      ..add(first)
      ..add(unrelated)
      ..add(second);
    final scope = HistoryPathScope(
      kind: LocalHistoryPathReconciliationKind.deletion,
      sourcePath: '/c/file.md',
      recursive: false,
    );
    expect(journal.candidates(scope), [first, second]);
    expect(journal.canApply(first, automatic: true), isFalse);
    expect(journal.canApply(first, automatic: false), isTrue);
    expect(journal.canApply(unrelated, automatic: true), isTrue);
    expect(journal.canApply(second, automatic: true), isFalse);
    journal.complete(first);
    expect(journal.canApply(first, automatic: false), isFalse);
    expect(journal.canApply(second, automatic: true), isTrue);
  });

  test('projection follows chained moves and a later deletion', () {
    final journal = HistoryPathJournal()
      ..add(move('/a', '/b'))
      ..add(move('/b', '/c'));
    final projected = journal.projectedTargets('/c', const [], recursive: true);
    expect(projected.single.expectedPath, '/c/file.md');
    expect(projected.single.documentId, source.documentId);
    expect(journal.projectedTargets('/a', [source], recursive: true), isEmpty);
    journal.add(
      HistoryPathDeletion(
        path: '/c',
        recursive: true,
        affectedOwners: {},
        targets: projected,
      ),
    );
    expect(journal.projectedTargets('/c', projected, recursive: true), isEmpty);
  });

  test('a clear preserves executing and unacknowledged intents only', () {
    final executing = move('/a', '/b')
      ..phase = LocalHistoryPathReconciliationPhase.executing;
    final waiting = move('/b', '/c', retain: true)..applied = true;
    final done = move('/d', '/e');
    final journal = HistoryPathJournal()
      ..add(executing)
      ..add(waiting)
      ..add(done)
      ..clearHistory();
    expect(journal.pending, [executing, waiting]);
    expect(journal.retiredIds, ['/d']);
    expect(journal.restore(done.reconciliation), isNull);
    expect(journal.restore(waiting.reconciliation), isNull);
    expect(journal.pending.every((entry) => entry.targets.isEmpty), isTrue);
    expect(journal.cancelPrepared('/a'), isFalse);
    expect(journal.canApply(waiting, automatic: false), isFalse);
    expect(journal.hasRetryableWork, isFalse);
  });

  test(
    'replay advances the same ID in place without reviving older phases',
    () {
      final committed = move('/a', '/b').reconciliation;
      final executing = committed.withPhase(
        LocalHistoryPathReconciliationPhase.executing,
      );
      final journal = HistoryPathJournal()
        ..restore(executing)
        ..add(move('/b', '/c'));
      expect(journal.restore(committed)!.committed, isTrue);
      expect(journal.restore(executing), isNull);
      expect(journal.restore(committed), isNull);
      expect(journal.pending.first.committed, isTrue);
      expect(journal.pending.map((entry) => entry.operationId), ['/a', '/b']);
    },
  );

  test(
    'legacy replay cannot hide an identified operation or another owner',
    () {
      final journal = HistoryPathJournal();
      LocalHistoryPathReconciliation item(String owner, {String id = ''}) =>
          LocalHistoryPathReconciliation.deletion(
            operationId: id,
            sourcePath: '/a',
            recursive: false,
            targets: const [],
            ownerIds: [owner],
          );
      expect(journal.restore(item('first')), isNotNull);
      expect(journal.restore(item('first')), isNull);
      expect(journal.restore(item('second')), isNotNull);
      expect(journal.restore(item('first', id: 'durable')), isNotNull);
      expect(journal.pending, hasLength(3));
    },
  );

  test('recovery ignores cancelled operations across sessions', () {
    final prepared = move('/a', '/b')
      ..phase = LocalHistoryPathReconciliationPhase.prepared;
    final journal = HistoryPathJournal()..add(prepared);
    expect(journal.cancelPrepared('/a'), isTrue);
    final restored = HistoryPathJournal()..restoreRetired(journal.retiredIds);
    expect(restored.restore(prepared.reconciliation), isNull);
    expect(restored.restore(move('/b', '/c').reconciliation), isNotNull);
    expect(restored.pending.single.operationId, '/b');
  });
}
