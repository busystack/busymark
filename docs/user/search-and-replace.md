# Search and replace

Search uses one query field in the header and one results sidebar. Use the **Search** selector above the results to choose a category.
Normal Files, Topics, Notes and other browsing remain available when search
closes. At narrow window sizes the same sidebar temporarily overlays the leading
side of the document.

| Category | Scope | Shortcut |
| --- | --- | --- |
| Document Text | Active document’s current buffer | Ctrl+F |
| Workspace Text | Current local workspace or Notes account | Ctrl+Shift+F |
| Headings | Headings in the current document | Ctrl+Shift+H |
| Documents | Names, paths or Notes titles/categories in the active workspace | Ctrl+Shift+D |
| Topics | Topics across the current Writerside project, including outside the selected TOC | Ctrl+Shift+T |
| Recent | Chronological document and workspace history | Ctrl+Shift+R |
| Bookmarks | Saved destinations in every list, including collapsed lists | Unassigned |
| Clipboard History | Current clipboard and retained text, rich content and image names | Unassigned |
| Local History | Retained document names, historical paths and revision contents | Ctrl+Shift+L |
| Actions | Application commands, including commands without shortcuts | Ctrl+Shift+P |

Categories appear in that order when available. Home provides Recent, Bookmarks,
Clipboard History and Actions. Retained documents behind Welcome are not search
or action targets. **Settings → Keyboard Shortcuts** configures bindings. Its Actions command is
unassigned by default and opens the same Settings page, preserving the return
destination. It has no standalone main-menu entry or built-in shortcut. Explicit
user assignments remain available. The shortcuts listed here are defaults;
assignments can be changed.

The Search icon toggles search and restores the last applicable category.
A category shortcut always opens its designated category and focuses the query;
Ctrl+F always chooses the current document, even after using Actions or opening
a Nextcloud note. Queries remain separate for each category within the window
session. They are not saved to settings or recovery metadata.
The clear button clears the query. Escape closes an open popup first, then
closes search and restores valid editing/navigation focus. Closing search also
restores the previous sidebar destination and visibility for the current workspace.

Up and Down select a result without opening it. Enter activates the highlighted
result; Tab and Shift+Tab traverse controls. Unavailable actions are disabled. If the document or selection changes,
reopen the action from the intended target.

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

BusyMark follows moves and renames made in the app. It checks the destination
again when you open a bookmark. The sidebar refreshes while visible, and you
can choose **Refresh** from its actions menu.

| Appearance | Meaning and next step |
| --- | --- |
| Ordinary row | The target is available. Cached notes can open offline. |
| Unavailable | Check storage access or the Notes account and try again. |
| Missing | The original item is gone or a different item occupies its path. Use **Locate Target** to identify it explicitly. |
| Unresolved | The document exists, but the heading or surrounding text changed or became ambiguous. Use **Change Target** to choose another destination. |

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

## Clipboard search

Choose **Clipboard History** or run **Search Clipboard History** from Actions.
Search matches the full text of records even when the sidebar shows a one-line
preview. Press Enter to select the matching record in Clipboard History.
This leaves the document unchanged. On Home, open **View** to read the entire
record or use its menu to create or update a document. Searching the system
clipboard does not add it to the retained history.

## Document and workspace search

**Search in Document** searches the live buffer, including unsaved text,
untitled Markdown and individual Nextcloud notes. **Search in Workspace** explicitly
widens the scope to the known local file inventory or active Notes account. An
unrelated external tab does not enlarge the local workspace scope. Text results
are occurrences; filename discovery belongs to Documents.

For Nextcloud workspace text, the existing local Notes index includes cached,
unopened notes and dirty-buffer overlays. Terms use AND; quotes match phrases,
`title:` restricts a term to the title, and `category:` restricts the category.
For example, `"alpha beta" café category:"Work/子"` combines these restrictions.
The Notes workspace provider keeps its phrase and field query language.
Search in Document for Notes uses the normal buffer matching rules.
Documents searches note titles and categories, never note bodies.

Loading/indexing, empty results, errors, skipped files and incomplete results are
shown in the sidebar. **Show more results** retrieves more matches. A document
changed since the search requires a fresh result. A Notes result also has
an explicit source-location action for content without a rendered counterpart.
Recovery Search uses this same sidebar with an explicit **Recovery** context and
opens the existing recovery preview. Recovery records stay outside ordinary searches.

## Outline, Topics and Recent

Ctrl+Shift+F9 followed by O and the Outline sidebar button open ordinary Outline without a query or
remembered filter. Choosing Headings in the search category menu filters the same
outline model. Explicit browsing closes search and focuses the Outline tree.

Outline search waits for a query, then displays matching headings in document
order with their levels and ancestor context. It uses the same live model and
validated heading navigation, including unsaved headings. Ordinary Outline owns
its independent tree expansion, selection and section actions; search does not
filter or change that browsing state.
Topics searches source titles, topic IDs, filenames and project-relative paths
across modules. Rows distinguish module ownership and open the actual topic.

Recent shows up to twelve documents and workspaces by last successful opening.
A Writerside topic opens in its project, and a note opens in its originating
account. Removing an entry clears the shortcut without deleting the source.

## Local History search and browsing

**Find in Local History…** finds retained documents by name, path or revision
content. Clear the removable document context to search all retained documents.
The [Local History guide](history.md#local-history) explains comparison and
restoration.

## Literal matching and initial lists

Document and local-workspace text search use case-insensitive literal substring
matching. `cat` finds `Cat` and `catalog`; `.*` finds those literal characters.
Whitespace is searchable. Replacement text is literal too: `$1` inserts `$1`, without capture-group
substitution. There are no case, whole-word or regex toggles in the sidebar or
Source/Dual controls.

Document Text, Workspace Text, Headings, Documents, Topics, Recent, Bookmarks and Local
History initially show **Enter text to search**. Empty queries do not start
matching, scan the workspace, enumerate topic/document inventories or read History
revision contents. Clearing cancels outstanding work and removes its results and
selection. **No results** appears only after a nonempty query completes without
matches; loading, errors and unavailable resources have distinct feedback.

Welcome displays its ordinary chronological Recent list. Recent search waits for
input and filters that collection without changing its order. Actions initially
displays the command catalog grouped in the same categories as Keyboard Shortcuts
Settings.
Within each group, available commands come first, then localized names. Group
headings are not selectable. With text entered, Actions shows one flat list ranked
by exact name, name prefix/token matches, then weaker name or metadata matches.
Commands without shortcuts remain visible. Selection follows command identity
when metadata changes; unavailable actions cannot execute or redirect Enter.
Each category selector option shows its current effective shortcut, including
custom assignments. Unassigned categories show no shortcut.

## Active document

In Source or Dual view, the search panel shows the full document match count.
Previous and next navigate every occurrence, including folded and off-screen
content, and wrap only at the document boundaries. Previous without a selected
match selects the final occurrence. The sidebar automatically loads and reveals
the selected result; **Show more results** is not required for this navigation.
Its replacement field supports:

- replacing the current match;
- replacing the current match and moving to the next one; and
- replacing every match in the active document.

These commands edit the current in-memory document. They do not save it
immediately unless autosave is enabled, and they participate in normal undo and
save behavior.

Replace and find next waits for matches in the modified document before moving
the caret. Changing the category, query, document or selection cancels
that pending navigation.

Editor and Reading views show sidebar search results and navigate to matching
content, but the active-document replacement controls are available in Source
or Dual view.

## Workspace search

The sidebar shows occurrences with their file and line. Selecting a result opens
that document and navigates to the matching source. Workspace search covers supported text files
already known to the open workspace, including Markdown, Writerside Markdown
and XML topics, trees, configuration, variables, categories, `.gitignore`, and
text resources. Images and unknown file types are excluded.

For open documents, search uses the current editor buffer, including unsaved
changes. For unopened documents, it reads the saved file. Unopened files larger
than 1 MiB or files that cannot be read are listed as skipped. BusyMark
initially limits the displayed results; choose **Show more results** or narrow
the query when the result list is incomplete.

## Replace in the workspace

Workspace replacement applies to supported local workspaces and is always reviewed.
It is unavailable for Notes workspaces and recovery content.

1. Run a workspace search and choose **Replace in Workspace**.
2. Enter the replacement text and choose **Review replacements**.
3. Review matches grouped by file. Clear individual matches or a whole file to
   exclude them.
4. Choose **Apply replacements**.

BusyMark rechecks every selected file and open buffer against the reviewed
preview before changing it. Replacements in open documents update their editor
buffers and follow normal save or autosave behavior. Replacements in unopened
documents are written to disk while preserving their encoding and line-ending
format; mixed line endings require you to choose LF or CRLF first.

## Skipped and stale results

A skipped result means BusyMark could not safely apply the reviewed change. A
file may have changed on disk, an open buffer may have changed or closed, the
file may be unreadable or invalid UTF-8, or the preview may have reached its
match limit. Resolve the reported cause and run the search again.

BusyMark does not apply an incomplete preview. If a concurrent change prevents
a safe file transaction, the result identifies the affected path and, when
necessary, the preserved displaced content. Always read the final replacement
summary before continuing.

## Keyboard shortcut settings

Use **Settings → Keyboard Shortcuts** to browse the complete action catalog by
category. The page has no search or shortcut filter. Scroll to an action and
select it to record and assign a shortcut,
remove its assignment, or restore its default. **Restore all defaults** asks for
confirmation. Local text input and traversal operations remain local controls.
While typing in a search field, Select All, Cut, Copy, Paste and Undo keep editing
that field, including when those combinations are assigned to application actions.

A custom assignment replaces the default and its aliases, including numeric-keypad
variants and Ctrl+Insert / Shift+Insert / Shift+Delete for Copy / Paste / Cut.
The Settings context line identifies default aliases. Removing
an assignment leaves the action available from its UI and Actions search. Changes
update editor dispatch, Actions badges, menus and header metadata together.
Writerside Source retains its existing Ctrl+B Go to Declaration precedence over
formatting. The declaration, usages and rename bindings are configurable too.
Select All uses the full source document, including folded content, in Source
and Dual. Modified Enter combinations reach their assigned commands; ordinary
Enter and autocomplete retain their local editing behavior.

Settings stores only overrides keyed by command identity. Logical keys respect
keyboard layout; display text is not used to identify a key.

Conflicts name actions whose receiving contexts overlap, including commands that
are currently unavailable. Reassignment explicitly removes those conflicting
bindings in the same update. Resetting one action also checks for conflicts.
Changed search defaults yield to conflicting saved assignments;
Settings identifies the conflict and supports explicit reassignment or reset.
Separate Editor-only and Source-only operations can share a combination; each
keeps its own action and context in the list.
Capture ignores modifier-only presses and repeats. Escape cancels; held keys must
be released before normal command dispatch resumes. A desktop may reserve some
combinations that BusyMark cannot override.

If saving fails, the current bindings remain active and Settings reports that
failure. Retry saving before relying on those assignments after restarting.
