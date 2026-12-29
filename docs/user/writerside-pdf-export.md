# Writerside PDF export

BusyMark exports a selected Writerside instance directly with its bundled PDF
toolchain. Docker, Podman, a Writerside installation, and a network connection
are not required.

## Export

Open a Writerside module and select **Main menu → Export** or
**Topics → Actions → Export**, use the command palette, or press <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>E</kbd>.
Resolve unsaved project changes, then choose a non-library Writerside instance.
Use the [PDF settings](pdf-export.md) to configure the optional title page,
generated table of contents, typography and page layout. Confirmed PDF
settings are remembered globally. Instance selection is workspace-specific.

The instance's resolved TOC determines topic order. Hidden topics remain in the
PDF but do not appear in its generated table of contents. Work-in-progress TOC
entries are omitted unless a work-in-progress topic is the configured start
page. Reused TOC sections already resolved by BusyMark participate in the same
ordering. The export resolves supported project variables.

Writerside Markdown is parsed in Writerside mode, so supported semantic markup,
admonitions, collapsible content, videos, math, Mermaid, PlantUML, and D2 use the
same export semantics as BusyMark's editor and preview. `.topic` XML content is
converted into the corresponding native PDF blocks for headings, paragraphs,
procedures, steps, admonitions, code, lists, images, videos, links, and math.
XML chapters retain
nested content, and links use unique PDF anchors. Every tab and topic variant is
included as a labeled section. Tables preserve header styles, spans, column
widths and nested cell content. Configured shortcuts, glossary descriptions,
resources and API references participate in the same resolution.

Unsupported markup produces a visible fallback and warning. Malformed XML or
unresolved required content stops export with an explicit error.

## Offline and security behavior

Export includes only topics reachable from the selected instance. Store local
images and video posters inside the Writerside module. Cancelling or a failed
export preserves an existing PDF.

Remote video URLs remain links in PDF output. Remote images are not downloaded.
When a local asset cannot be staged, the PDF contains a readable fallback and
the export reports a warning.

## Scope

PDF output is per Writerside instance. Library instances are reusable TOC
sources and are not standalone export choices. BusyMark does not execute
arbitrary Writerside build scripts or fetch remote project dependencies during
native export.

BusyMark is not the JetBrains Writerside publication builder. The native export
targets a reliable offline PDF of the syntax BusyMark understands; teams that
need byte-for-byte parity with JetBrains website artifacts can still run
JetBrains' separate CI tooling outside BusyMark. BusyMark does not import
`cfg/PDF.xml`; configure the page layout, optional title page, generated table of contents,
running text, and page numbers in BusyMark's export dialog.
