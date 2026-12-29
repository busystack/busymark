# Sidebar and content views

BusyMark provides two independent view selectors:
1. **Sidebar view** determines which navigation or tool panel is displayed beside the document. 
2. **Content view** determines how the active document is displayed and edited.

## Sidebar views

### Availability

The workspace type determines which entries appear in the Sidebar view selector.

| Sidebar view      | Key | Home Screen | Markdown document | Folder | Writerside project | Nextcloud Notes |
|-------------------|:---:|:-----------:|:-----------------:|:------:|:------------------:|:---------------:|
| Files             |  F  |      -      |         -         |   +    |         +          |        -        |
| Nextcloud Notes   |  F  |      -      |         -         |   -    |         -          |        +        |
| Table of Contents |  T  |      -      |         -         |   -    |         +          |        -        |
| Outline           |  O  |      -      |         +         |   +    |         +          |        +        |
| Commit            |  C  |      -      |         -         |   +    |         +          |        -        |
| Git Log           |  G  |      -      |         -         |   +    |         +          |        -        |
| Local History     |  L  |      -      |         +         |   +    |         +          |        +        |
| Clipboard History |  B  |      +      |         +         |   +    |         +          |        +        |
| References        |  R  |      -      |         +         |   +    |         +          |        +        |
| Recent            |  E  |      +      |         +         |   +    |         +          |        +        |
| Bookmarks         |  M  |      +      |         +         |   +    |         +          |        +        |

The [Bookmarks](search-and-replace.md#bookmarks) view shows the same lists
on Home and in every workspace. Press Enter on a bookmark to open its destination.

Commit and Git Log are selectable in Markdown folders and Writerside
workspaces even before BusyMark has discovered a Git repository. Selecting
one starts repository discovery. To use an existing repository, open its
working-tree root as the workspace, not a subdirectory or a containing
folder. If no repository is found, the panel offers repository initialization
and cloning. If the workspace is not the repository root, BusyMark asks you
to open the root. A discovery failure is displayed in the panel. Repository
trust and other Git operation requirements are separate from selector
availability.

### Default views and remembered selections

BusyMark remembers one selected sidebar view for each of the five contexts.
When no selection has been saved, it uses the following defaults.

| Context                   | Default view    |
|---------------------------|-----------------|
| Home                      | Recent          |
| Standalone document       | Outline         |
| Markdown folder           | Files           |
| Writerside workspace      | Files           |
| Nextcloud Notes workspace | Nextcloud Notes |

An explicit selection replaces the remembered view for that context. It
applies to all workspaces of the same type, not separately to individual
folders, projects, accounts or documents. Switching to another context uses
that context's own remembered selection. Switching tabs within a workspace
does not change the remembered selection.

Selections are retained when the sidebar is hidden and across application
restarts, independently of **Reopen previous workspace on startup**.

### Unavailable views and fallback behavior

If the remembered view is temporarily unavailable, BusyMark displays the
context's default view without overwriting the remembered selection. If the
default is also unavailable, it displays Recent.

For example, closing the last document while Outline is selected in a Markdown
folder displays Files. Outline remains the remembered view and is displayed
again when a document becomes active. In a standalone document context without
an active document, Recent is the fallback. In the other workspace contexts,
the respective default remains available.

Explicitly choosing another available view replaces the remembered selection;
the previous view will no longer be restored automatically.

### Visibility

Sidebar visibility is an application-wide preference, independent of the
selected view. It is enabled by default and is retained across context
changes and application restarts.

Use the headerbar's sidebar toggle or F9 to change visibility. When the
sidebar is hidden, Ctrl+Shift+F9 opens the Sidebar view selector and reveals
the sidebar, including in a narrow window. Opening the selector normally
sets the visibility preference to shown. In a narrow window, the revealed
sidebar overlays the main content rather than reducing its width.

Hiding the sidebar does not reset the remembered view.

### Temporary panels and Search

Some operations display a sidebar panel without changing the remembered
view or visibility preference. These include revealing a Local History
result, revealing a particular Clipboard History item, opening Git file
history from the workspace file navigation, and revealing the sidebar for a
Writerside topic rename from the inspector.

An operational reveal can display the sidebar even when the saved visibility
preference is hidden. Opening the Sidebar view selector while a temporary
panel is displayed does not itself make that reveal permanent.

| Action while a temporary panel is displayed                              | Result                                                                                                       |
|--------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------|
| Press F9 or activate the sidebar toggle, when saved visibility is hidden | Dismisses the temporary panel; the sidebar returns to hidden.                                                |
| Press F9 or activate the sidebar toggle, when saved visibility is shown  | Dismisses the temporary panel and changes the saved visibility to hidden.                                    |
| Select an available view explicitly                                      | Dismisses the temporary panel, saves the selected view and keeps the sidebar shown.                          |
| Open a different workspace                                               | Discards the temporary reveal and uses the new workspace context's remembered view and the saved visibility. |
| Restart BusyMark                                                         | Temporary reveals are not restored; the saved preferences are retained.                                      |

Opening a history panel directly as a normal view is distinct from revealing
a particular history result temporarily.

Search temporarily replaces the displayed sidebar content and can make the
sidebar visible without changing either saved preference. Closing Search
returns to the underlying view and visibility. Opening a view selector or
explicitly selecting a sidebar view closes Search.

## Content views

### Available views

Use the **Content view** selector in the document headerbar to select how
the active document is presented.

| Content view | Key | Description                                           |
|--------------|:---:|-------------------------------------------------------|
| Editor       |  E  | Visual editing with formatting controls.              |
| Source       |  S  | The document's underlying text, markup or XML.        |
| Reading      |  R  | The rendered document without the source editor.      |
| Dual         |  D  | The source editor and rendered document side by side. |

![Editor view with formatting controls and the document outline](../screenshots/busymark-editor-view.png)

### Document compatibility

Content view availability depends on the active document type, not on the
workspace type alone.

| Active document type                        | Editor (E) | Source (S) | Reading (R) | Dual (D) |
|---------------------------------------------|:----------:|:----------:|:-----------:|:--------:|
| Markdown file or untitled Markdown document |     +      |     +      |      +      |    +     |
| Writerside Markdown topic                   |     +      |     +      |      +      |    +     |
| Writerside XML topic (`.topic`)             |     +      |     +      |      +      |    +     |
| Nextcloud note                              |     +      |     +      |      +      |    +     |
| Other open document types                   |     -      |     +      |      -      |    -     |

Here, **+** means the view is selectable and **-** means it is disabled.
Source-only documents include Writerside tree and configuration files,
variable and category lists, `.gitignore`, and other non-topic text resources.
The disabled choices remain in the Content view selector with their usual
letters. The table describes view availability, not write permissions or the
ability to render every individual markup construct. If the visual editor
cannot construct a visual representation of the document, it displays the
source instead.

The document Content view selector is not displayed on Home, without an
active document, while Search is active, or while a Git comparison or a
loaded Local History comparison is being displayed.

### Current view and default view

BusyMark stores the current content view independently for each open document
and also remembers an application-wide default for subsequent document
openings. The initial application-wide default is Editor.

An explicit, successful view selection on a document that supports all four
views changes both that document's current view and the application-wide
default. Selecting the already active view also sets the default. Selecting
Source on a source-only document does not change the default.

Switching tabs preserves each open document's current view. It does not
change the default or the view of other open documents.

### Opening, creating and restoring documents

| Saved default | Open an existing compatible document | Create a compatible document or note |
|---------------|--------------------------------------|--------------------------------------|
| Editor        | Editor                               | Editor                               |
| Source        | Source                               | Source                               |
| Reading       | Reading                              | Editor                               |
| Dual          | Dual                                 | Dual                                 |

Reading is replaced by Editor for new documents so that you can start typing.
This exception does not change the saved default.

| Action                                                  | Content view behavior                                                                                                               |
|---------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------|
| Activate an already open document                       | Uses that document's current view.                                                                                                  |
| Close a document and open it again                      | Uses the current application-wide default, subject to document compatibility.                                                       |
| Open a source-only document                             | Uses Source without changing the default.                                                                                           |
| Use **Show in Source**                                  | Changes the active document to Source without changing the default.                                                                 |
| Rename or save a document under a source-only file type | Changes its view to Source if necessary without changing the default.                                                               |
| Restore a saved workspace session                       | Restores each tab's saved view, subject to its current document compatibility. The application-wide default is retained separately. |

With **Reopen previous workspace on startup** disabled, BusyMark does not
restore a clean previous session automatically. Recovery can still require
session restoration after an unclean shutdown or when recovery entries exist.
The application-wide content default is retained whether or not a session is
restored.

A pending property edit that cannot be applied can prevent a requested
content view change. In this case neither the current view nor the default
is changed.

## Keyboard navigation

### Default shortcuts

| Shortcut              | Action                                                                           |
|-----------------------|----------------------------------------------------------------------------------|
| F9                    | Show or hide the sidebar; dismiss a temporary sidebar reveal as described above. |
| Ctrl+Shift+F9         | Open the Sidebar view selector, revealing the sidebar when necessary.            |
| Ctrl+Shift+F10        | Open the Content view selector.                                                  |
| Ctrl+Shift+P          | Open the Command Palette, including when a Git control has focus.                |
| Shift+F10 or Menu key | Open the context menu of the focused item.                                       |

The application shortcuts can be reassigned in Keyboard Shortcuts. The
selector and sidebar toggle tooltips and accessible names reflect the
configured shortcuts. See [Keyboard shortcut settings](search-and-replace.md#keyboard-shortcut-settings).

### Selector mnemonics

While a selector is open, press the letter shown beside an available view to
select it. Alternatively, use the arrow keys to navigate and Enter to select.
Escape dismisses the selector and returns focus. Mnemonics belong to the
open selector; they do not insert text into the document.

The letters are fixed across workspace types and UI languages, even when
some entries are absent or disabled. A mnemonic assigned to an unavailable
view cannot activate it. Sidebar and content mnemonics are independent, so
the same letter can select different views in the two menus.
