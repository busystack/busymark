# Edit documents

Choose **Editor** for formatted editing or **Source** to work directly with
Markdown or XML. **Dual** pairs Source with a rendered view. See
[Content view](../workspace/sidebar-and-content-views.md#content-view) for
document support.

## Formatting and structure

Select text or put the caret where you want to edit, then use the editing
buttons or the editor’s context menu. Available actions depend on the document
type and selection.

| Task | Controls |
| --- | --- |
| Style text | Bold, Italic, Underline, Strikethrough and Inline code. |
| Structure content | Paragraph and heading levels, ordered and unordered lists, task lists, indentation, block quotes, code blocks and thematic breaks. |
| Add objects | Insert links, images and tables. Use the table actions to edit rows, columns and alignment where available. |
| Change spacing | Shift+Enter inserts a hard line break where supported. **Insert blank line** in Editor preserves an intentional gap as explicit line breaks. Repeated empty Markdown source lines are block separators. |
| Work with sections | Navigate or edit eligible sections from [Outline](../workspace/files-and-folders.md#outline). In Writerside use [Element Properties](../writerside/element-properties.md) for semantic attributes. |

![Editor with formatting buttons above the document and Outline on the left](../../screenshots/busymark-editor-view.png)

Use **Main menu → Syntax Reference** for examples. Markdown supports headings,
lists, tables, fenced code, footnotes, links, images and supported HTML. BusyMark
renders a restricted set of HTML and preserves source for unsupported markup.
Scripts and unsafe content are suppressed. Use Source to edit markup the visual
controls cannot represent.

## Source editing

Source highlights syntax and offers folding and context-dependent completions.
Use folding controls beside the source to collapse or expand sections.
Select All includes folded text. In Writerside Source, declaration navigation,
usage search, completion and refactoring work with supported project syntax.
See [Writerside content](../writerside/supported-content.md#source-assistance).

## Clipboard and undo

Use **Cut**, **Copy** and **Paste** for text and supported rich content. Normal
paste can convert supported HTML to document markup. **Paste as Plain Text**
(Ctrl+Shift+V) uses only the clipboard’s text representation.
**Copy Plain Text** is available in the editor context where supported.
Use [Clipboard History](../history/clipboard-history.md) to reuse earlier
entries. Use Ctrl+Z to undo and Ctrl+Shift+Z to redo. A paste is one undoable edit.
Undo and redo operate on the current open document’s edit history.

## Images

Insert an image from the editor or paste supported image content. A saved
document or project can store local assets, and a Nextcloud note can store
managed attachments. Save an untitled Markdown document first if you need to
copy media into its assets. Set alternative text and check that relative paths
resolve before sharing.

Remote images are blocked by default. Click a blocked image and choose
**Load this image**, **Load images in this document**, or **Always allow
in this workspace**. Document permission lasts until you close it. Loading
contacts the image server. Use **Settings → Privacy** to allow images globally
or **Clear workspace image permissions**.
