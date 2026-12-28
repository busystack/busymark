import 'notes_models.dart';

const notesRetryIntervals = [5, 10, 20, 40, 80, 160];

DateTime? laterNotesDeadline(DateTime? a, DateTime? b) =>
    a == null || (b != null && b.isAfter(a)) ? b : a;

DateTime? automaticWriteRetryAt(int retryCount, DateTime now) =>
    retryCount < notesRetryIntervals.length
    ? now.toUtc().add(Duration(seconds: notesRetryIntervals[retryCount]))
    : null;

DateTime? _writeDeadline(NextcloudNote note) =>
    laterNotesDeadline(note.automaticRetryAt, note.retryNotBefore);

bool noteWriteEligible(
  NextcloudNote note,
  DateTime now, {
  bool onlyFresh = false,
}) =>
    note.hasPendingChanges &&
    !noteWriteBlocked(note) &&
    (!onlyFresh || (note.retryCount == 0 && note.failureCode == null)) &&
    note.retryCount <= notesRetryIntervals.length &&
    _writeDeadline(note)?.isAfter(now) != true;

/// Fresh changes follow the ordinary edit debounce. Only failed writes and
/// explicit server throttles should cause an automatic retry timer.
DateTime? nextNotesWriteRetry({
  required Iterable<NextcloudNote> notes,
  required String accountId,
  required Set<String> deleting,
  required DateTime now,
  required DateTime? accountDeadline,
}) {
  DateTime? earliest;
  for (final note in notes) {
    if (note.accountId != accountId ||
        !note.hasPendingChanges ||
        noteWriteBlocked(note) ||
        deleting.contains(note.localId) ||
        note.retryCount > notesRetryIntervals.length ||
        (note.retryCount == 0 && note.retryNotBefore == null)) {
      continue;
    }
    // Older records may have a retry count but no stored client deadline.
    final due = _writeDeadline(note) ?? now;
    if (earliest == null || due.isBefore(earliest)) earliest = due;
  }
  return earliest == null
      ? null
      : laterNotesDeadline(earliest, accountDeadline);
}

bool noteWriteBlocked(NextcloudNote note) =>
    note.metadataConflict != null ||
    (note.serverId == null && note.creationAttempt != null) ||
    note.error ||
    (note.readonly &&
        (note.base == null ||
            note.content != note.base!.content ||
            note.title != note.base!.title ||
            note.category != note.base!.category)) ||
    {
      NoteSyncState.conflict,
      NoteSyncState.creationUncertain,
      NoteSyncState.deletedRemotely,
      NoteSyncState.unavailable,
      NoteSyncState.rejected,
      NoteSyncState.forbidden,
      NoteSyncState.reconnectRequired,
      NoteSyncState.storageFull,
      NoteSyncState.recoveryRequired,
    }.contains(note.syncState);
