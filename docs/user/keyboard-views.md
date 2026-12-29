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

On Home, the selector offers Recent (E) and Clipboard History (B).

| Content letter | View |
| --- | --- |
| E | Editor |
| S | Source |
| R | Reading |
| D | Dual |

Dual shows Source and Reading side by side.

![Editor view with formatting controls and the document outline](../screenshots/busymark-editor-view.png)

Table of Contents requires a Writerside workspace. Commit and Git Log require
an attached repository. Letters
stay fixed when entries are missing or disabled and across UI languages.
Content choices also follow the document type: configuration files offer Source
only, with E/R/D displayed but disabled.

The buttons' tooltips show the effective shortcuts. Use Ctrl+Shift+P to open
the Command Palette, including while a Git control has focus. Use Shift+F10
or the Menu key for the focused item's context menu.

For shortcut changes, see [Keyboard shortcut settings](search-and-replace.md#keyboard-shortcut-settings).
