# Element Properties

In a Writerside document, hover a block in Editor and click **Element Properties**
in its leading margin. Use the **Element Properties** command to inspect the
current block or selected inline link, variable or shortcut. In Source and Dual,
the command uses the source selection. Reading shows values without allowing edits.

The pane stays on the explicitly inspected element while you edit or move the
caret. Select an ancestor or **Topic Properties** from **Element**. If the
inspected element is deleted or ambiguous, explicitly choose a new target.
Use **Show in Source** to see its authored markup, or press F1 on a property
for syntax help and the origin of its effective value.

Text edits commit on Enter, when leaving a field, or before Save. Escape
reverts a pending field edit. Invalid drafts explain the problem and must be
corrected or dismissed before you close the pane or switch documents. Property
edits use normal Undo/Redo. Drag the separator to resize the pane or use the
arrow keys while the separator has focus. On narrow windows the pane overlays
the editor.

## Common controls

Frequent options appear first. Open **Advanced** for less common attributes and
to see unsupported authored attributes. **Use default** removes an override.
Clear optional text to remove its attribute. Required fields must retain a valid
value. Valid variable expressions are preserved.

| Element | Properties and source mapping |
| --- | --- |
| Topic | Default XML `title` or Markdown H1 text first, followed by read-only **Topic ID** derived from the filename. **Rename topic file** uses the established reviewed refactoring. Topic navigation and Advanced start collapsed. XML Advanced offers root `help-id`, `switcher-label`, `ignore-vars`, `is-library`, and `last-modified`. Markdown document settings offer the confirmed front-matter `switcher-label` mapping separately from heading attributes. |
| Chapter | Default XML `title` or Markdown heading text, an optional element anchor, published collapsibility and applicable initial state. Advanced retains capitalization, switcher, conditions, context-help, literal-variable settings and the Markdown `title` override. |
| Paragraph | Optional element anchor first. Advanced retains `switcher-key`, `filter`, `instance`, `help-id` and `ignore-vars`. These fields can be left absent while writing content. |
| Procedures | Title, element ID, published collapse and initial state. Existing formatted or conditional XML `<title>` children are preserved. |
| Code | Language maps to XML `lang` or a native fence's language. An explicit Markdown `lang` override takes precedence; changing it preserves the original fence language, and resetting it restores that language. **Source file (src)** is one editable field with file selection and removal. Extraction, emphasis, collapse and collapsed title remain separate. The code-language command opens this block’s Language (`lang`) control in the workspace inspector. `include-lines` and `include-symbol` conflict; emphasis counts the displayed snippet after extraction. |
| Definition lists/items | Schema-supported list layouts, list collapse/state, item title and item state override. Literal `inherited` is an authored item override distinct from an absent attribute. |
| Tabs | Container `group` synchronizes tab sets; child `group-key` and title identify individual tabs. Topic switchers are separate. Existing code-block tab groups are preserved. |
| Lists and items | Every parsed list is inspectable before it has attributes. Hover an item, then select its enclosing list in **Element**; nested ancestors identify their content and level. List controls offer `type`, `start`, `columns`, `sorted`, and the whole-list anchor, with applicable conditions in Advanced. A Markdown attribute line after a blank line belongs to the whole list. An individual item's ID or condition uses semantic `<list>`/`<li>` markup; conversion preserves the other items, checked task states and ordered starts at every nested level and is one undoable edit. An authored list `start` overrides its first Markdown marker. |
| Images | Edit source, alternative text, dimensions, style, thumbnail and **Preview image (preview-src)** are available. The preview can be an image thumbnail or an animated GIF’s initial preview; it is separate from the main `src`. Link wrappers and reference syntax survive scalar property edits. Writerside documents a limitation on sizing external images; authored dimensions do not guarantee external-image builder sizing. |
| Includes/references | **Topic (from)**, **Included element (element-id)** and **Help module (origin)** identify the reference. **Element ID (id)** identifies the include itself. Topic, element and module selection use the current project index. Include selection publishes the reference tuple together. `use-filter` belongs to the include; `filter` belongs to source content. Unavailable resolution remains a diagnostic. |
| Links and shortcuts | **Link target (href)** names the destination; **Help module (origin)** selects its originating module. **Action ID (key)** references a keymap action without replacing literal shortcut content. **Keymap help instance (from-keymap-of)** names a help instance, not a file. |


## Topic identity and titles

The first top-level Markdown H1 supplies the topic title. An XML topic uses
its default `title` attribute. **Rename topic file** is a separate reviewed
operation that updates file identity and references. For a chapter, editing
the heading updates its generated anchor unless you authored an explicit ID.
Clear that ID to use the generated anchor again. In Markdown, **Title override
(title)** affects the published chapter title independently of the heading text.

**Instance and TOC titles…** applies to a uniquely identified entry. When a
topic is listed more than once, use the chosen entry's TOC action. Writerside
publishes instance-specific topic titles for XML topics. In Markdown, use a
TOC title override. The supported builder does not publish attributes on a
topic H1. Use Source to inspect any existing unsupported markup.

## Files and references

For a code snippet, select or enter a **Source file (src)** inside the help
module. Move or clear inline code before adding the file reference.
`include-lines` and `include-symbol` are alternatives. Emphasis uses the line
numbers of the extracted snippet. Selecting a file leaves that file intact.

Changing a reference-style link destination converts just that occurrence into
a direct link. Editing an image's alternative text or source can preserve its
reference definition and link wrapper. External images have Writerside sizing
limits. For include and link targets, select the original help module when the
element requires an origin.

## Defaults and folding

**Use default** shows the module, parent or built-in value that applies when
an attribute is omitted. A **Resolved** subtitle can show the result of an
authored variable or inherited value. Opening the pane and folding content in
Editor leave authored settings unchanged.

Published chapters, procedures, code and definition lists require effective
`collapsible="true"` to fold in the supported builder. Explicit false disables
collapse, including with a module default of true. Definition items inherit
collapse from their list. With a module item-state default, an absent item
state uses that default and literal `inherited` uses the list state. See
[Collapsible elements](collapsible-elements.md) for syntax.

## Lists and capitalization

Inspect any list from an item and choose the enclosing list. Use **List type
(type)**, **Starting number (start)**, **Columns (columns)** or **Sorting
(sorted)** for whole-list settings. An explicit start overrides the native
marker. A non-one ordered marker can take precedence over a module default.
Sorting applies at publication and preserves authored order.

Item-specific attributes may convert the list to semantic XML. Use Source for
item attributes when the native list mixes tasks and ordinary markers. Reset
whole-list properties before converting its last item to ordinary content.
The supported builder publishes XML `li@checked`. Native Markdown task states
remain in source and may not appear checked in builder HTML.

Chapter **Advanced** offers capitalization through `caps`. A local value
overrides the applicable chapter `default-property`. Use one of these for
published capitalization. Module-wide `<caps>` rules are preserved and identified
when the supported builder does not publish their effect.

## Topic navigation

**Use default** removes the unscoped navigation declaration. **All elements with
title** writes `<show-structure/>`, and **No navigation** writes `for="none"`.
Choose **Custom navigation** to set `for` and `depth` together. Supported element
types are `chapter`, `procedure`, `tab` and `def`. Depth can be used by
itself. Edit multiple or conditional navigation declarations in Source.

## Writerside commands

Use **Writerside** in the Editor toolbar to insert procedures, tabs, definition
lists, reusable content, variables, videos, and TLDR blocks, or convert lists
to procedures. Its admonition commands change the current block style.
**UI Control**, **File / Path**, **UI Path**, and **Keyboard Shortcuts** wrap
selected text or prompt for text at the caret. A literal shortcut and a keymap
Action ID are separate properties.

See [Writerside support](writerside-support.md) for supported markup and
[Writerside verification](../development/writerside-verification.md#official-builder-conformance)
for the builder baseline.
