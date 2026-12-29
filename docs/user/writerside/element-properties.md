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
| Topic | Base title and read-only **Topic ID**. **Rename topic file** opens reviewed refactoring. Advanced includes XML topic attributes and supported Markdown front matter such as `switcher-label`. |
| Chapter | Title or heading text, anchor, collapse and initial state. Advanced includes capitalization, switcher, conditions, context-help and title override. |
| Paragraph | Optional anchor. Advanced includes `switcher-key`, `filter`, `instance`, `help-id` and `ignore-vars`. |
| Procedures | Title, element ID, published collapse and initial state. Existing formatted or conditional XML `<title>` children are preserved. |
| Code | Language, **Source file (src)**, extraction, emphasis, collapse and collapsed title. A Markdown `lang` override takes precedence over the native fence language. Reset it to use the fence again. |
| Definition lists/items | List layout, collapse and state, item title and state override. Literal `inherited` can differ from an omitted item state. |
| Tabs | Container `group` synchronizes tab sets. Child `group-key` and title identify the individual tabs. |
| Lists and items | Choose an enclosing list in **Element**. Edit `type`, `start`, `columns`, `sorted`, anchor and conditions. A list item’s anchor or condition can require semantic markup. |
| Images | Source, alternative text, dimensions, style, thumbnail and **Preview image (preview-src)**. The preview can be a thumbnail or animated GIF preview. |
| Includes and references | **Topic (from)**, **Included element (element-id)** and **Help module (origin)** select the source. **Element ID (id)** identifies the include itself. Use `use-filter` on the include and `filter` on its source. |
| Links and shortcuts | **Link target (href)** and **Help module (origin)** identify the destination. **Action ID (key)** selects a keymap action. **Keymap help instance (from-keymap-of)** selects the instance that supplies the action. |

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

See [Supported Writerside content](supported-content.md) for rendering and source assistance.
