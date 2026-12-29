# Clipboard History and Local History

BusyMark provides two independent history tools. Clipboard History keeps copied
material for reuse during the current application session. Local History keeps
document revisions on this device for comparison and recovery.

## Clipboard History

On Home, open the sidebar view selector (`Ctrl+Shift+F9`) and choose
**Clipboard History** (`B`). Choose **Recent** (`E`) to return. The current
clipboard appears first, followed by the entries BusyMark has retained. Each
row shows a preview and timestamp. Hover over a record to see its origin when
available. Use **View** for full content on Home.
In Search, choose **Clipboard History** to find record contents. Activating a
match reveals it in the sidebar.

### Reuse records from Home

Click a record to select it. Use `Ctrl+Click` to toggle individual records,
`Shift+Click` to extend a range and `Ctrl+A` to select all. BusyMark combines
records from top to bottom, with a blank line between Markdown records.
Right-click the selection or press `Shift+F10` to open its menu.

* **View** (`Enter`) opens one record in a read-only dialog. Scroll or select
  the full text, or inspect an image. Press `Esc` to return to Home.
* **Create** opens an untitled Markdown file, a Nextcloud note, a Writerside
  topic or a new Writerside project. Choose a recent project or browse for
  a project folder to create a topic. Select the instance if prompted, then
  choose the title, filename, format and table of contents position. A new
  project starts with the selected content under its first topic heading.
* **Add to Existing** lets you pick a Markdown file, a connected Nextcloud
  note or a Writerside topic. Change **Settings → History → Insertion position**
  from **End** to **Beginning** to put new content before the body. BusyMark
  keeps front matter and Writerside titles in place. Undo reverses the entire
  insertion. Saving and synchronization work as for other editor changes.
* **Copy to Clipboard** copies one record. **Remove from History** removes
  selected entries. A selection that includes the current system clipboard
  cannot be removed. The sidebar actions also include Refresh and Clear
  Clipboard History.

Images need a destination that can store media. Choose a saved document, a
Writerside project or a note for those records. Untitled Markdown files have
no asset folder yet. Nextcloud actions offer account setup if needed.
Cancelling setup cancels the requested action.

For Writerside XML topics, BusyMark inserts text as paragraphs and escapes
XML characters. An image record becomes an image reference. If a rich-text
record contains embedded media, choose a Markdown topic to keep the media
and formatting together. BusyMark reports this combination as unsupported
for XML and leaves the topic unchanged.

### Paste in the editor

Open **Clipboard History** from the sidebar, Actions search, or an editor
context menu. Select an item and use **Paste** or **Paste as Plain Text**.
Enter and double-click also insert the selected item at the latest editable
selection.

`Ctrl+Shift+V` invokes that same **Paste as Plain Text** operation in Editor and
Source. It uses only the clipboard's interoperable plain-text representation;
Markdown punctuation and whitespace in that representation remain literal.

BusyMark collects successful copy and cut operations from its editors. Supported
content copied in another application is added after it is successfully pasted
into BusyMark. Refresh can inspect the current system clipboard without adding
it to the retained list.

Entries can contain Source selections, BusyMark rich fragments, supported HTML,
plain-text alternatives, and images. Rich content retains Markdown structure
for insertion between BusyMark editors. Supported external HTML goes through
the same safe conversion as an ordinary paste. Image bytes are retained and are
added to a document's assets only when you paste them. A retained local-image
paste therefore keeps working if the original file is later changed or removed.
Cancelling image insertion leaves the document, Undo history, assets, and
Clipboard History unchanged.

Every accepted paste is one discrete Undo operation, separate from typing just
before and after it. If the destination changes or starts an input-method
composition while clipboard or image work is in progress, BusyMark rejects the
paste instead of redirecting it to the new target.

Clipboard History is memory-only and disappears when BusyMark exits. It keeps
up to 100 entries and 64 MiB in total, evicting the oldest entries first. An
oversized item can still be copied or pasted but is not retained. Clearing
Clipboard History does not clear the operating-system clipboard. Collection can
be disabled under **Settings → History** without removing existing session
entries.

Clipboard persistence after the source application exits depends on the Linux
desktop's clipboard manager. External applications decide whether to consume
HTML or plain text, and Writerside-specific structures use readable HTML or
plain-text fallbacks outside BusyMark.

## Local History

Open **Local History** from the sidebar (Ctrl+Shift+F9, then L by default), Actions search, an
editor or document-tab context menu, or a file-tree context menu. The revision
list normally follows the active document.

Use **Find in Local History…** (Ctrl+Shift+L by default) to search retained closed,
renamed, deleted and previously untitled documents by name, current or historical
path, or revision content. The shared header owns the query and results appear
in the search sidebar. Scoped history results retain removable document context;
clear that context to search retained history generally. The ordinary History
panel has no Search or Find action; its management menu provides Refresh and
confirmed clearing operations.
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
policy. It records:

- a baseline when an eligible existing document is first tracked;
- successful explicit saves;
- automatic checkpoints, every 60 seconds by default; and
- protective revisions before reload, discard, restore, delete, Undo/Redo, or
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
checkpoint interval, age and storage limits, and excluded paths. Each exclusion
must be an absolute file or directory path; a directory excludes its descendants.
Blank and relative entries are ignored.

When a history write fails, BusyMark reports the failure and may retry the latest
pending source during the current session. The document itself can still save,
but an operation that requires a protective revision remains blocked until that
revision is safely stored.

Clearing one document or all Local History permanently removes only stored
revisions. It does not delete project files, Git data, crash-recovery data, or
clipboard content. New edits after a clear begin a new checkpoint window.

## Choosing the right recovery tool

- **Undo/redo** is the current document's bounded in-memory edit sequence.
- **Crash recovery** protects recent unsaved buffers after an interrupted
  session; it is not a revision timeline.
- **Local History** is a timestamped, on-device source timeline. It is not
  encrypted, a backup, or an audit log.
- **Git history** is repository history. Local History never creates commits,
  refs, or sidecar repositories.

Clipboard and Local History content is not sent to AI providers, telemetry, or
diagnostic logs by these features. Contributor-facing storage and transaction
details are in [History implementation notes](../development/history.md).
