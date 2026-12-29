# PDF export

Choose **PDF** in the [Export dialog](README.md). Set the options, choose
**Export**, then select a destination. BusyMark asks before replacing a file.
Cancellation or export failure preserves the existing PDF.

| Settings | Choices and defaults |
| --- | --- |
| Content | Optional linked table of contents with heading depth 1–6, and heading numbering. Both off by default. |
| Title page | Off by default. Enable it to set Title, Subtitle, Author, Organization, Version and Date. Title is required. |
| Page | A4 portrait and normal margins by default. US Letter, US Legal, custom 50–1200 mm dimensions, landscape and independent margins are available. Leave at least 20 mm of content width and height. |
| Typography | Serif or sans-serif body text, 8–24 pt body size and 6–20 pt code size. Defaults are serif 10.5 pt and 8.4 pt code. |
| Header & Footer | Optional document title in either area. Page numbers can be off or at the bottom left, center or right. Default is bottom center on all pages. |
| Appearance | Accent and link color from the palette or a `#RRGGBB` value. Default is blue. |

## Title page and pagination

Title-page defaults come from document metadata and title or filename. For
Writerside, BusyMark uses the instance name and available version. Change any
field for the current export. A change of instance refreshes untouched fields.
Empty optional fields are omitted. Confirmed options are remembered globally.
Title-page text is specific to the export.

The optional cover and optional generated contents start on separate pages,
followed by the document body. A long contents list can span pages. The cover
counts toward pagination and always hides running text and its page number.
**Show on first page** applies to physical page one. If a cover cannot fit,
shorten its text or enlarge the content area.

## Resources

PDF generation uses BusyMark’s bundled tools. It includes supported local
images, equations, diagrams, and static API content. Remote images remain
unfetched, and remote media use links. Missing content can produce a warning
with a readable fallback. Playable audio becomes a reference in PDF.

## Writerside instances

The resolved instance TOC determines topic order. Hidden topics can appear
in the body but are omitted from the generated contents. Work-in-progress
entries are omitted unless the configured home page needs one. Reused TOC
sections and supported variables are resolved before export.

PDF presents every supported tab and topic variant in reading order.
Unsupported markup can produce a visible fallback or warning. Malformed XML
or unresolved required content can stop export. Configure PDF layout in BusyMark.
Writerside’s `cfg/PDF.xml` and external build scripts are outside native export.
[Supported Writerside content](../writerside/supported-content.md)
