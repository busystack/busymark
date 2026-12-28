import 'package:busymark/src/local_history/identity_promotion_journal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late IdentityPromotionJournal journal;
  setUp(() => journal = IdentityPromotionJournal());

  LocalHistoryPendingIdentityPromotion restore(String owner) =>
      LocalHistoryPendingIdentityPromotion(
        bufferId: 'editor',
        documentId: owner,
        operationOwnerId: owner,
        destinationPath: '/project/topic.md',
        displayName: 'topic.md',
      );

  test('a reused editor id cannot displace another recovery owner', () {
    final first = restore('first');
    journal.stage(first);
    final second = journal.restore(
      restore('second'),
      retired: {},
      liveElsewhere: (_) => false,
    );
    expect(journal.pending['editor'], same(first));
    expect(second!.bufferId, 'second');
    expect(journal.pending['second'], same(second));
    journal.advanceClearEpoch('next');
    expect(journal.pending.values.map((p) => p.acceptedClearEpoch), [
      'next',
      'next',
    ]);
    expect(journal.retireWhere((p) => p.documentId == 'first'), {'first'});
    expect(journal.pending.keys, ['second']);
  });

  test('only abandoned work is adopted and rebased', () {
    for (final owner in ['live', 'retired', 'orphan']) {
      journal.restore(
        restore(owner),
        retired: {'retired'},
        liveElsewhere: (id) => id == 'live',
      );
    }
    journal.advanceClearEpoch('new');
    expect(journal.external.keys, ['live']);
    expect(journal.external['live']!.acceptedClearEpoch, isNull);
    expect(journal.pending.values.single.durableOwner, 'orphan');
    expect(journal.take('editor')!.acceptedClearEpoch, 'new');
    journal.forgetExternal({'live'});
    expect(journal.external, isEmpty);
    expect(journal.pending, isEmpty);
  });
}
