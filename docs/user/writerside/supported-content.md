# Supported Writerside content

BusyMark resolves supported semantic markup in Writerside Markdown and XML
topics for Reading, Dual and export.

## Resolved content

- Includes accept XML IDs and Markdown block IDs. A Markdown heading identifies
  its chapter through the next heading of the same or higher level. Snippets
  render at their declaration site in ordinary topics as well as at include sites.
- Blank-line-delimited Markdown inside semantic containers retains formatting
  and original source positions. Fenced code and CDATA remain literal.
- Instance-conditioned globals, local scopes, snippet defaults and include
  arguments resolve before rendering. Include arguments override defaults.
  Dependent variable values use the final scope. Escaped percentages and
  `ignore-vars` remain supported.
- Links resolve topic/element titles, separate anchors, summaries and selected
  instance availability. Missing nullable targets render as text.
- Code, diagrams and API samples share guarded source loading. Configured
  directories and paths relative to the originating topic work through includes.
  Referenced code supports line lists/ranges and language-aware symbol selection.
  Unsupported or ambiguous symbol selections produce diagnostics.
- Configured glossary terms, keymap actions and resources produce visible,
  meaningful references. Resource links are checked again before opening.
- Unsaved open dependency buffers participate in preview and reference indexing.

## Presentation and export

| Content | Reading | PDF |
| --- | --- | --- |
| Tabs | Selectable panels, synchronized `group`/`group-key`, arrow/Home/End/Tab navigation | Every panel, with its label |
| Topic switchers | Separate topic-wide `switcher-key` selection | Every variant, with its label |
| Tables | Default first-row headers, header styles, spans, widths, nested content, sticky headers and natural numeric sorting | Structural tables with spans, widths and nested content |
| Shortcuts | Configured action combinations and selectable layouts | Labeled combinations for configured layouts |
| Glossary | Term description tooltip | Term and description footnote |
| Starting pages | Section/card/link groups, titles and descriptions, with unrelated body content hidden | Same resolved sections and cards in reading order |
| Summaries | Link/card/web metadata stays out of body text | Metadata stays out of body text |
| API elements | Selects tags, operations, schemas and webhooks, with inherited specification references, nested schemas and sample overrides | Same resolved reference and all sample panels |
| Unsupported content | Visible source fallback and source-linked diagnostic | Visible fallback with a warning, or an explicit resolution failure |

Native export resolves local topic links to unique PDF destinations, including
non-heading IDs. Resolve unsaved project changes before export.

OpenAPI schema depth controls inline expansion. Downloadable resources in PDF
remain local links. [Export formats and resource handling](../export/README.md)

## Source assistance

Source-editor menus and shortcuts provide **Go to Declaration** (`Ctrl+B`),
**Find Usages** (`Alt+F7`) and **Rename** (`Shift+F6`). Find Usages searches topics across the project, including those outside the
selected instance. Rename applies reviewed, undoable source edits in document
tabs. See [Topics](topics.md) for renaming or removing files.

Completion suggests supported syntax names and targets for the current location.
Some offered syntax can still produce a source fallback in Reading.

## Official references

- [Content reuse](https://www.jetbrains.com/help/writerside/reuse-pieces-of-content.html), [variables](https://www.jetbrains.com/help/writerside/variables.html), [links](https://www.jetbrains.com/help/writerside/links-and-references.html), [code](https://www.jetbrains.com/help/writerside/code.html)
- [Tabs](https://www.jetbrains.com/help/writerside/tabs.html), [tables](https://www.jetbrains.com/help/writerside/tables.html), [shortcuts](https://www.jetbrains.com/help/writerside/shortcuts.html), [tooltips](https://www.jetbrains.com/help/writerside/tooltips.html), [resources](https://www.jetbrains.com/help/writerside/downloadable-resources.html)
- [Summaries](https://www.jetbrains.com/help/writerside/summary-elements.html), [starting pages](https://www.jetbrains.com/help/writerside/section-starting-page.html), [API reference](https://www.jetbrains.com/help/writerside/generate-api-reference.html), [API sample overrides](https://www.jetbrains.com/help/writerside/generate-a-single-api-endpoint-reference.html)
