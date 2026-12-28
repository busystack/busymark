import 'notes_models.dart';

/// An edit made while a request was in flight is still local work. A new
/// create attempt, on the other hand, owns a different server response.
bool ownsNoteResponse(NextcloudNote current, NextcloudNote sent) =>
    current.accountId == sent.accountId &&
    current.localId == sent.localId &&
    current.serverId == sent.serverId &&
    (sent.serverId != null ||
        current.creationAttempt?.id == sent.creationAttempt?.id);

NextcloudNote acknowledgeNoteWrite({
  required NextcloudNote current,
  required NextcloudNote sent,
  required NoteState remote,
  required bool staged,
}) {
  if (remote.error) {
    return current.copyWith(
      serverId: remote.id,
      remote: remote,
      readonly: true,
      error: true,
      syncState: NoteSyncState.unavailable,
      errorMessage:
          'Nextcloud could not read the saved note. Local content has been preserved.',
    );
  }

  final latest = current.revision == sent.revision;
  // Apply acknowledgments only to the captured revision, retain newer edits.
  var acknowledged = current.copyWith(
    serverId: remote.id,
    creationAttempt: null,
    etag: remote.etag,
    base: remote,
    remote: null,
    ackRevision: sent.revision,
    failureCode: null,
    failureScope: null,
    retryCount: 0,
    retryNotBefore: null,
    content: latest && !staged ? remote.content : current.content,
    title:
        current.metadataConflict == null &&
            (latest || current.title == sent.title)
        ? remote.title
        : current.title,
    category:
        current.metadataConflict == null &&
            (latest || current.category == sent.category)
        ? remote.category
        : current.category,
    favorite: latest && current.metadataConflict == null
        ? remote.favorite
        : current.favorite,
    readonly: remote.readonly,
    error: false,
    modified: remote.modified,
    revision: latest && staged ? current.revision + 1 : current.revision,
    syncState: _afterWrite(current, latest, staged),
    errorMessage: current.metadataConflict != null
        ? current.errorMessage
        : null,
  );
  if (acknowledged.hasPendingChanges &&
      readOnlyBlocksNoteWrite(acknowledged, remote)) {
    acknowledged = acknowledged.copyWith(
      syncState: NoteSyncState.forbidden,
      errorMessage:
          'Nextcloud became read-only during synchronization. Newer local changes are preserved; recover them as a new note.',
    );
  }

  return acknowledged;
}

NextcloudNote adoptNoteCreation(NextcloudNote current, NoteState remote) {
  final attempt = current.creationAttempt!;
  final wire = attempt.attributes;
  final latest = current.revision == attempt.revision;
  final staged = current.content != remote.content;
  final adopted = current.copyWith(
    serverId: remote.id,
    etag: remote.etag,
    base: remote,
    remote: null,
    content: current.content,
    title: current.metadataConflict == null && current.title == wire['title']
        ? remote.title
        : current.title,
    category:
        current.metadataConflict == null && current.category == wire['category']
        ? remote.category
        : current.category,
    favorite:
        current.metadataConflict == null && current.favorite == wire['favorite']
        ? remote.favorite
        : current.favorite,
    readonly: remote.readonly,
    modified: remote.modified,
    error: false,
    ackRevision: attempt.revision,
    revision: latest && staged ? current.revision + 1 : current.revision,
    syncState: _afterWrite(current, latest, staged),
    creationAttempt: null,
    errorMessage: current.metadataConflict != null
        ? current.errorMessage
        : null,
  );
  return readOnlyBlocksNoteWrite(adopted, remote)
      ? adopted.copyWith(
          syncState: NoteSyncState.forbidden,
          errorMessage:
              'Nextcloud became read-only. Local changes and staged attachments are preserved for recovery.',
        )
      : adopted;
}

bool readOnlyBlocksNoteWrite(NextcloudNote note, NoteState remote) =>
    remote.readonly &&
    (note.content != remote.content ||
        note.title != remote.title ||
        note.category != remote.category);

NextcloudNote noteFromRemote(
  String localId,
  String accountId,
  NoteState remote, {
  int revision = 1,
  NextcloudNote? previous,
}) => NextcloudNote(
  localId: localId,
  accountId: accountId,
  serverId: remote.id,
  content: remote.content,
  title: remote.title,
  category: remote.category,
  favorite: remote.favorite,
  readonly: remote.readonly,
  error: remote.error,
  modified: remote.modified,
  etag: remote.etag,
  base: remote,
  revision: revision,
  ackRevision: revision,
  localActivityMicros: previous?.localActivityMicros,
  editorRevision: previous?.editorRevision ?? 0,
  editorContentDigest: previous?.editorContentDigest,
  syncState: remote.error ? NoteSyncState.unavailable : NoteSyncState.synced,
);

NoteSyncState _afterWrite(NextcloudNote current, bool latest, bool staged) =>
    current.metadataConflict != null
    ? NoteSyncState.conflict
    : latest && !staged
    ? NoteSyncState.synced
    : NoteSyncState.pending;
