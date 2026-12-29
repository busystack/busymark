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

On Home or in any workspace, press **Ctrl+Shift+F9**, then **M**. The same
lists are available everywhere. Double-click a bookmark, press Enter on its
row, or choose **Open** to go to the destination. BusyMark prompts you about
unsaved changes when leaving a workspace.

- Choose **Add Bookmark** from Recent, Files, a document tab, a Writerside
  topic in Table of Contents, or a Nextcloud note. In the Bookmarks header,
  the actions menu also lets you choose a file, folder, project, module,
  open document or available note.
- Choose **Add Bookmark** on an Outline heading. To remember a precise spot,
  put the caret there and choose **Bookmark Position** in the editor context
  menu or Actions. Save a new local document before bookmarking it.
- Use **New List** (+) to organize destinations. Click a list to expand or
  collapse it. Left and Right close and open the focused list. **Set as
  Default** makes a list the destination for new bookmarks. A check marks
  the default. Deleting a list also removes its bookmarks after confirmation.
  At least one list remains.
- Click to select a bookmark. Use Ctrl+click to toggle, Shift+click or
  Shift+Up/Down to extend, and Ctrl+A to select all visible bookmarks.
  Drag onto a list to append or onto a bookmark to insert before it. Hold
  Ctrl while dropping to copy. You can drag lists to reorder them. The row
  menus also offer move, copy and ordering actions.
- Press F2 to rename a list or edit a bookmark's name, description and
  optional mnemonic. Each letter A–Z or digit 0–9 can be assigned once.
  Press it while a Bookmarks row has focus to jump directly, even if the
  destination list is collapsed. Copies start without a mnemonic.

Choose **Search Bookmarks** in Actions or use the magnifier in Bookmarks.
Search by list, name, description, path, note identity, heading or mnemonic.
Enter opens a result. You can assign shortcuts to **Search Bookmarks** and
**Bookmark Position** in Keyboard Shortcuts.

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
replaces the destination and keeps your name, description and mnemonic.
You can choose a heading in the active document or the current Source or Dual
caret. **Remove Bookmark** and Delete remove the selected records.
**Remove Missing Bookmarks** asks for confirmation and checks again before
removing missing records across lists. Unavailable and unresolved bookmarks
remain. These actions leave documents and notes intact.

Bookmarks are private application data on this device. They can include
paths, note names, heading text and short excerpts around saved positions.
They persist when you clear Recent, disconnect an account or remove a file.
Remove the bookmarks separately if you want to discard that information.
