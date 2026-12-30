# Home screen

Choose **Home** (Alt+Home by default) to reach the Create and Open commands.
Use **Back** (Alt+Left) to return to the previous destination. The Home screen
sidebar offers **Recent**, **Clipboard History** and **Bookmarks**. Search
is also available for these categories and **Actions**.

The **Main menu** includes **Settings**, **Full Screen**, **Syntax Reference**,
**Report an issue** and **About BusyMark**. **Syntax Reference** includes
examples for Markdown, HTML, diagrams, mathematics and Writerside. **Report an issue** accepts a category, subject and message. Reply email and
technical details are optional. Technical details are off by default and
include the Linux version and the BusyMark language.

## Recent

Recent shows up to 12 documents and workspaces, newest successful opening first.
Open an entry to return to its resource. A Writerside topic opens in its project,
and a note opens in its originating account. Use **Remove from Recent** to remove the shortcut. Local entries
can also copy the path or open the location in Files. In **Settings → History**,
**Clear Recent Workspaces** clears the list.

## Bookmarks

On Home or in a workspace, press **Ctrl+Shift+F9**, then **M**. The same
lists are available everywhere. Click a bookmark once to open it. You can
also move between rows with the arrow keys and press Enter to open the
focused bookmark. BusyMark prompts you about unsaved changes when leaving
a workspace.

### Add a bookmark

Choose **Add Bookmark** from Recent, Files, a document tab, an Outline
heading, a Writerside Table of Contents topic or a Nextcloud note. The
actions menu in the Bookmarks header also lets you choose a destination,
including a project or module. To remember a spot in a document, place
the caret there and choose **Bookmark Position** in the editor context
menu or Actions. Save a new local document before bookmarking it.

Review the suggested name, add an optional description and choose a
bookmark list. Press Enter or choose **Add**. Escape or **Cancel** leaves
your lists and preferences unchanged. If the source changes during review,
check the destination again before adding it.

The first list is **General**. Its name follows the application language
until you rename it. If the translation matches a list you named **General**,
the original list appears as **BusyMark · General** in English. Your list
names stay as you entered them.

The check mark identifies the **Default bookmark list**.
Choosing **Set as Default** also selects that list for your next bookmark.
After a successful addition, BusyMark remembers the list you chose, even
after a restart or a rename. This leaves the default unchanged. Deleting
the remembered list restores the default choice.

### Organize and find destinations

- Use **New Bookmark List** (+) to organize destinations. Click a list to
  expand or collapse it. Press F2 to rename a list or edit a bookmark’s
  name and description. Deleting a list also removes its bookmarks after
  confirmation. At least one list remains.
- Use Ctrl+click to toggle a bookmark, Shift+click or Shift+Up/Down to
  extend the selection, and Ctrl+A to select all visible bookmarks. Drag
  onto a list to append or onto a bookmark to insert before it. Hold Ctrl
  while dropping to copy. Drag lists to reorder them. Row menus also offer
  move, copy and ordering actions.
- Choose **Search Bookmarks** in Actions or use the magnifier in Bookmarks.
  Search by list, name, description, path, note identity or heading. Enter
  opens a result. You can assign shortcuts to **Search Bookmarks** and
  **Bookmark Position** in Keyboard Shortcuts.

### Bookmark indicators

Look for the bookmark icon in Recent, Files, Table of Contents, Nextcloud
Notes, document tabs and Outline. Source and Dual show markers beside the
line numbers. Editor shows them beside the corresponding content block.
A small pointer above the text marks each exact position, even when
several bookmarks share one line. Adding or removing a bookmark keeps
the line numbers, text wrapping and scroll position in place.

Opening a position bookmark puts the caret at the saved boundary.
BusyMark opens Source for positions inside hidden markup or when viewing
only a preview. Markers follow resolved positions in the current text,
including unsaved edits. The Bookmarks sidebar also shows the line number.

Hover over a bookmark icon to see the associated names and lists. Activate
the icon to edit or remove a bookmark. If several bookmarks share the icon,
choose the one you want from its menu. Markers are view controls. They
stay out of the document, copied text, Git and exported PDFs.

### When a destination changes

BusyMark follows moves and renames made in the app. If a save or move is
interrupted, BusyMark checks the recorded file identities when it next loads
your bookmarks. The sidebar refreshes nearby rows as you scroll. BusyMark
also checks each destination when you open it. Choose **Refresh** from the
actions menu to retry.

| Appearance | Meaning and next step |
| --- | --- |
| Ordinary row | The target is available. Cached notes can open offline. |
| Unavailable | Check storage access or the Notes account and try again. |
| Missing | The original item is gone or a different item occupies its path. Use **Locate Target** to identify it explicitly. |
| Unresolved | The document exists, but the heading or surrounding text changed or became ambiguous. Use **Change Target** to choose another destination. |

After reconnecting a drive, Linux may assign a different device number.
If the original bookmark stays **Unavailable**, verify the drive and use
**Locate Target**. The same applies to older bookmarks that recorded only
a device and inode number. Linux can reuse an inode after a deletion.
BusyMark needs a file birth time or a persistent file handle to create a
local bookmark. Some filesystems provide neither.

**Locate Target** keeps an existing heading or position. **Change Target**
replaces the destination and keeps your name and description.
You can choose a heading in the active document or the current Source or Dual
caret. **Remove Bookmark** and Delete remove the selected records.
**Remove Missing Bookmarks** asks for confirmation and checks again before
removing missing records across lists. Unavailable and unresolved bookmarks
remain. These actions leave documents and notes intact.

Bookmarks are private application data on this device. They can include
paths, note names, heading text and short excerpts around saved positions.
They persist when you clear Recent, disconnect an account or remove a file.
Remove the bookmarks separately if you want to discard that information.
