# Keyboard view selection

F9 shows or hides the sidebar. Ctrl+Shift+F9 opens **Sidebar view** and reveals
the sidebar when hidden, including in a narrow window. Ctrl+Shift+F10 opens
**Content view**. These commands can be reassigned in Keyboard Shortcuts;
the buttons' tooltips and accessible names follow the effective keymap.

While a selector is open, press its displayed letter to activate a view.
Arrow keys and Enter also select a view; Escape dismisses the menu and returns
focus. Letters belong to the open menu and never enter the document.

| Sidebar letter | View |
| --- | --- |
| F | Files (Notes in a Notes workspace) |
| T | Table of Contents (Writerside) |
| O | Outline |
| C | Commit |
| G | Git Log |
| L | Local History |
| B | Clipboard History |
| R | References |
| E | Recent |

On Home, the selector offers Recent (E) and Clipboard History (B).
BusyMark remembers the last sidebar choice separately for each row below,
even when **Reopen previous workspace on startup** is off.

| Context | Default sidebar |
| --- | --- |
| Home | Recent |
| Standalone Markdown files and untitled documents | Outline |
| Markdown folders | Files |
| Writerside workspaces | Files |
| Nextcloud Notes | Notes |

Each choice applies across all folders, projects or accounts of that type.
Switching tabs and hiding the sidebar keep the selection. Sidebar visibility
applies across all contexts. Search and temporary panels such as a history
result leave both the saved view and visibility intact. Press F9 to dismiss a
temporary panel, or select a view to keep the sidebar open. When a view is
unavailable, BusyMark shows an available panel until the selected view can
be displayed again.

| Content letter | View |
| --- | --- |
| E | Editor |
| S | Source |
| R | Reading |
| D | Dual |

Dual shows Source and Reading side by side. Each open document has its own
Content view. Choosing a view also sets the default for the next document
you open, even if you select the current view again. Closing and reopening
a document uses that default. Restoring a session brings back each tab's
saved view.

New documents and notes use the same default, except that Reading opens
a new document in Editor so you can type immediately. Opening a source-only
file or using **Show in Source** leaves the default unchanged.

![Editor view with formatting controls and the document outline](../screenshots/busymark-editor-view.png)

Table of Contents requires a Writerside workspace. Commit and Git Log are
available in Markdown folders and Writerside workspaces, where BusyMark
checks for a repository. Letters stay fixed when entries are missing or
disabled and across UI languages. Configuration files offer Source only,
with E/R/D displayed but disabled.

The buttons' tooltips show the effective shortcuts. Use Ctrl+Shift+P to open
the Command Palette, including while a Git control has focus. Use Shift+F10
or the Menu key for the focused item's context menu.

For shortcut changes, see [Keyboard shortcut settings](search-and-replace.md#keyboard-shortcut-settings).
