# Sidebar and content views

Use **Sidebar view** to choose a navigation or tool panel. Use **Content view**
to change how the active document appears.

## Sidebar view

| View | Shortcut letter | Home | Markdown document | Folder | Writerside project | Nextcloud Notes |
| --- | :---: | :---: | :---: | :---: | :---: | :---: |
| Recent | E | Default | Yes | Yes | Yes | Yes |
| Clipboard History | B | Yes | Yes | Yes | Yes | Yes |
| Bookmarks | M | Yes | Yes | Yes | Yes | Yes |
| Outline | O | — | Default | Yes | Yes | Yes |
| Files | F | — | — | Default | Default | — |
| Table of Contents | T | — | — | — | Yes | — |
| Nextcloud Notes | F | — | — | — | — | Default |
| Commit | C | — | — | Yes | Yes | — |
| Git Log | G | — | — | Yes | Yes | — |
| Local History | L | — | Yes | Yes | Yes | Yes |
| References | R | — | Yes | Yes | Yes | Yes |

Outline needs an active document. [Commit and Git Log](../git/README.md) are
selectable before repository discovery.

The sidebar is shown by default, and visibility is saved across workspaces and
restarts. Toggle it with F9 or the header button. Ctrl+Shift+F9 opens the selector
and reveals the sidebar when needed. In a narrow window the sidebar overlays
the content.

BusyMark remembers one sidebar view for each column in the table. When a
remembered view is unavailable, BusyMark shows the context default or Recent
until the remembered view becomes available. Choosing another view updates
the preference. Search and actions that reveal a specific history record
temporarily show their panel. Closing Search restores the underlying sidebar.
F9 dismisses a temporary reveal. Choosing a view explicitly keeps the sidebar
shown.

On Linux, Home Recent highlights the row reached with the keyboard. Opening
an item leaves Recent without a selected row. In resource views such as
Files, Bookmarks and Clipboard History, selected items keep their background
when focus moves. A keyboard outline shows which item receives keyboard
input, even when several items are selected. Settings destinations can
show the current page and the keyboard-focused destination at the same
time. Boxed actions such as Home Create and Open show a keyboard outline.

## Content view

| Active document | Editor (E) | Source (S) | Reading (R) | Dual (D) |
| --- | :---: | :---: | :---: | :---: |
| Markdown document | Yes | Yes | Yes | Yes |
| Writerside Markdown or XML topic | Yes | Yes | Yes | Yes |
| Nextcloud note | Yes | Yes | Yes | Yes |
| Other supported text files | — | Yes | — | — |

**Editor** offers visual editing and formatting controls. **Source** shows the
underlying text. **Reading** displays rendered content. **Dual** shows Source
and the rendered document side by side. Trees, configuration, variable and
category lists, and `.gitignore` open in Source. Editor can fall back to
source when it cannot display a visual representation. An unavailable
choice remains visible and disabled in the selector.

Open the selector with Ctrl+Shift+F10 or its header button. The selector is
hidden without an active document and while Search or a loaded comparison
occupies the document view. In either selector, press the displayed letter or
use arrow keys and Enter. Escape closes the menu.

Each open tab has its own current view. Selecting a view on a document that
supports all four also sets the application-wide default, initially Editor.
If Reading is the default, new documents start in Editor. **Show in Source**
and opening a source-only file leave the default in place. Restored tabs use
their saved compatible view. An unapplied property edit can block a switch.
