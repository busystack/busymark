import 'package:busymark/src/nextcloud_notes/domain/notes_models.dart';
import 'package:busymark/src/nextcloud_notes/domain/notes_write_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 1, 1);
  const fresh = NextcloudNote(
    localId: 'note',
    accountId: 'account',
    content: 'body',
    title: 'title',
  );
  final server = now.add(const Duration(minutes: 2));
  final retry = fresh.copyWith(
    retryCount: 1,
    retryNotBefore: server,
    automaticRetryAt: automaticWriteRetryAt(0, now),
  );

  DateTime? next(
    NextcloudNote note, {
    DateTime? throttle,
    Set<String> deleting = const {},
  }) => nextNotesWriteRetry(
    notes: [note],
    accountId: 'account',
    deleting: deleting,
    now: now,
    accountDeadline: throttle,
  );

  test('server deadline and account throttle bound client backoff', () {
    expect(next(retry), server);
    final later = server.add(const Duration(seconds: 1));
    expect(next(retry, throttle: later), later);
    expect(noteWriteEligible(retry, now), isFalse);
    expect(noteWriteEligible(retry, server), isTrue);
    expect(noteWriteEligible(retry, server, onlyFresh: true), isFalse);
    expect(next(fresh.copyWith(retryCount: 1)), now);
  });

  test(
    'ordinary edits, blocked and exhausted writes do not schedule retries',
    () {
      expect(next(fresh), isNull);
      expect(noteWriteEligible(fresh, now, onlyFresh: true), isTrue);
      expect(next(retry, deleting: {'note'}), isNull);
      expect(next(retry.copyWith(syncState: NoteSyncState.conflict)), isNull);
      expect(
        next(retry.copyWith(retryCount: notesRetryIntervals.length + 1)),
        isNull,
      );
      expect(automaticWriteRetryAt(notesRetryIntervals.length, now), isNull);
      expect(
        noteWriteEligible(retry.copyWith(serverId: 1, ackRevision: 1), server),
        isFalse,
      );
    },
  );
}
