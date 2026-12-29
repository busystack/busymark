# Local History

Open **Local History** from the sidebar (Ctrl+Shift+F9, then L by default), Actions search, an
editor or document-tab context menu, or a file-tree context menu. The revision
list normally follows the active document.

Use **Find in Local History…** (Ctrl+Shift+L by default) to search retained closed,
renamed, deleted and previously untitled documents by name, current or historical
path, or revision content. The shared header owns the query and results appear
in the search sidebar. Scoped history results retain removable document context.
Clear that context to search retained history generally. The ordinary History
panel menu offers refresh and confirmed clearing operations.
An empty query waits for input and does not enumerate retained documents or read
revision contents. Clearing the query cancels matching and removes its results.

A document result opens its retained timeline. A content result opens that exact
revision for comparison and leaves the search sidebar available. Inspection never
restores content or opens a current file merely because it has the same path.
Missing revisions produce feedback rather than selecting another revision.

Opening ordinary Local History shows its full timeline, with no private search
field or remembered filter. Search retains its own query and selection for return
through the Search button. Both views use the same retained identities and
comparison operations. Use Back to return from retained inspection to the active
document. History matching is literal and case-insensitive, without regex options.

BusyMark stores complete source text together with its encoding and line-ending
policy. BusyMark records these events.

- A baseline when an eligible existing document is first tracked
- Successful explicit saves
- Automatic checkpoints, every 60 seconds by default
- Protective revisions before reload, discard, restore, delete, Undo/Redo, or
  a known external change.

Continued typing does not postpone an active checkpoint window, and ordinary
autosave does not create a revision for every write. Adjacent revisions with
identical content are deduplicated.

Select a revision to compare it with the current unsaved editor buffer, or with
a fresh disk snapshot when the document is not open. You can copy source,
restore the complete revision, or restore an exact changed region when the
comparison is current and precise. A restore is one normal undoable edit and
follows the current autosave setting.

Before restoring content, BusyMark must save a protective revision of the
current document. If Local History recording is disabled, the path is excluded,
or storage fails, BusyMark leaves the document unchanged.

For a deleted file, use **Restore to Original Location** or **Restore to New
Location…**. An existing destination uses the normal overwrite confirmation and
is protected before the retained source is applied. With autosave disabled, the
disk file remains unchanged until you save.

## Retention, failures, and clearing

Local History defaults to 30 days and 512 MiB. Either limit can remove older
entries sooner. Under **Settings → History**, you can change recording, the
checkpoint interval (30 seconds to 10 minutes), retention age (7 to 365 days),
storage limit (128 to 4096 MiB) and excluded paths. Enter one absolute file
or directory path per line. A directory exclusion covers its descendants.
Blank and relative entries are ignored.

When a history write fails, BusyMark reports the failure and may retry the latest
pending source during the current session. The document itself can still save,
but an operation that requires a protective revision remains blocked until that
revision is safely stored.

Use **Clear This Document’s History** or **Clear All Local History** in the
panel menu to permanently delete the selected stored revisions. Confirm
the scope in the dialog. New edits begin a new checkpoint window.

## Local storage

Local History keeps source and file format on this device in unencrypted
application storage. Media files and the repository are outside the revision
timeline. Use [Git Log](../git/history-and-comparisons.md) for committed history
and [session recovery](../workspace/tabs.md#startup-and-recovery) for interrupted
editing sessions.
