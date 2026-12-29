# Clipboard History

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
Source. Markdown punctuation and whitespace in the plain-text clipboard
representation remain literal.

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

Each accepted paste is one undoable edit. If the destination changes during
paste, return to the intended document and try again.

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
