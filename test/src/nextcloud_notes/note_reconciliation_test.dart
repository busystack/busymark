import 'package:busymark/src/nextcloud_notes/domain/note_reconciliation.dart';
import 'package:busymark/src/nextcloud_notes/domain/notes_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const remote = NoteState(
    id: 1,
    etag: 'new',
    content: 'server',
    title: 'server title',
    category: '',
    favorite: false,
    readonly: false,
    modified: 42,
  );
  const sent = NextcloudNote(
    localId: 'a',
    accountId: 'account',
    content: 'draft',
    title: 'old',
    serverId: 1,
    revision: 2,
  );
  test('response belongs to one account and one server binding', () {
    expect(ownsNoteResponse(sent, sent), isTrue);
    expect(ownsNoteResponse(sent.copyWith(serverId: 2), sent), isFalse);
    expect(
      ownsNoteResponse(noteFromRemote('a', 'other', remote), sent),
      isFalse,
    );
  });
  test('a newer edit keeps local title and text while advancing the base', () {
    final current = sent.copyWith(
      revision: 3,
      content: 'edit',
      title: 'new title',
    );
    final next = acknowledgeNoteWrite(
      current: current,
      sent: sent,
      remote: remote,
      staged: false,
    );
    expect(next.content, 'edit');
    expect(next.title, 'new title');
    expect(next.base, same(remote));
    expect(next.ackRevision, 2);
    expect(next.revision, 3);
    expect(next.syncState, NoteSyncState.pending);
  });
  test('a staged upload needs another publication after creation', () {
    final pending = sent.copyWith(serverId: null);
    final next = acknowledgeNoteWrite(
      current: pending,
      sent: pending,
      remote: remote,
      staged: true,
    );
    expect(next.content, 'draft');
    expect(next.revision, 3);
    expect(next.ackRevision, 2);
    expect(next.syncState, NoteSyncState.pending);
  });
}
