# Search and replace

Choose **Search** in the header to open the shared query field and results
sidebar. Use **Search category** above the results. The Search button resumes
the last applicable category. A category shortcut opens that category directly.
BusyMark keeps a separate query for each category until the window closes.

| Category | Availability and scope | Default shortcut |
| --- | --- | --- |
| **Document Text** | Active document’s live text, including unsaved changes | Ctrl+F |
| **Workspace Text** | Open workspace’s known text files or cached Notes account | Ctrl+Shift+F |
| **Headings** | Active document’s headings, in document order with ancestor context | Ctrl+Shift+H |
| **Documents** | Names and paths in the open workspace, or Notes titles and categories | Ctrl+Shift+D |
| **Topics** | Titles, IDs, filenames and paths across the open Writerside project | Ctrl+Shift+T |
| **Recent** | Recent resources, including on the Home screen | Ctrl+Shift+R |
| **Bookmarks** | Saved destinations in all lists, including on the Home screen | Unassigned |
| **Clipboard History** | Current clipboard and retained records, including on the Home screen | Unassigned |
| **Local History** | Retained names, paths and revision contents from an open workspace | Ctrl+Shift+L |
| **Actions** | Command catalog, including on the Home screen | Ctrl+Shift+P |

Use Up and Down to select a result, Enter to open or run it, and Tab or Shift+Tab
to traverse controls. Escape closes the current popup or exits Search and
restores the underlying sidebar. **Show more results** loads additional
matches when offered. Repeat the search if a result became stale after an edit.

An empty query usually shows **Enter text to search**. Actions shows the
grouped command catalog until you enter a query, then ranks results by
the command name and related terms. Disabled commands show when they are
unavailable. Commands can be run from Actions even when they have no shortcut.
[Keyboard Shortcuts](../settings/keyboard-shortcuts.md) shows current assignments.

## Matching and scope

- **Document Text** and local **Workspace Text** use a case-insensitive
  literal substring. `cat` finds `Cat` and `catalog`. `.*` and whitespace
  are literal. Replacement text is also literal, including `$1`.
- **Workspace Text** uses unsaved edits in open documents and disk content
  in supported unopened files. This includes Markdown, Writerside topics
  and text configuration and resources. Unreadable unopened files or files
  larger than 1 MiB are skipped. An unrelated external tab does not expand
  the workspace scope.
- **Workspace Text** in Nextcloud Notes combines terms with AND, accepts
  quoted phrases and supports `title:` and `category:` qualifiers. For
  example, `"release plan" category:"Work/Team"` finds the phrase within
  the category scope. **Document Text** within a note uses literal matching.
  Recovery has a separate search context for retained content.
- **Recent** preserves its chronological order when filtered. **Bookmarks**
  can match names, descriptions, lists, paths, note identities or headings.
  **Clipboard History** searches full record text and reveals the selected
  item without pasting it. **Local History** can be scoped to a document.
  Clear the document context to find other retained revisions.

## Replace in one document

In Source or Dual, search **Document Text** and use the previous and next
controls to navigate every match, including folded text. Navigation wraps
at the document boundaries. Enter replacement text and choose to replace the
current match, replace it and find the next match, or replace all matches.
These are undoable changes to the live buffer and follow its save settings.
Editor and Reading can navigate search results. Switch to Source or Dual to
use the replacement controls.

## Review replacements across files

1. Run **Workspace Text** search in the local workspace and choose
   **Replace in Workspace**.
2. Enter the new text and choose **Review replacements**.
3. Review the matched lines grouped by file. Clear any match or file you
   want to exclude. For mixed line endings, choose LF or CRLF if prompted.
4. Choose **Apply replacements** and read the result.

Open documents receive edits in their buffers. BusyMark writes unopened
documents to disk using the reviewed text format. BusyMark rechecks the
selected content before writing and blocks incomplete previews. Refresh and
review again if files or buffers changed. A partial conflict report identifies
affected files and any displaced content preserved for recovery. To replace
text in Nextcloud Notes, work one note at a time.
