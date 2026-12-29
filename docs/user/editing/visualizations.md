# Offline visualizations

BusyMark renders Mermaid, PlantUML, D2, and fenced OpenAPI content locally.
Edit the original fence in Source. Use Reading or Editor to view the result.

## Supported fences

| Content | Fence identifiers | Reading and Editor views | PDF export |
| --- | --- | --- | --- |
| Mermaid | `mermaid` | Sanitized SVG or PNG | SVG or high-resolution PNG |
| PlantUML | `plantuml`, `puml` | Sanitized SVG or PNG | SVG or high-resolution PNG |
| D2 | `d2` | Sanitized SVG or PNG | SVG or high-resolution PNG |
| OpenAPI | `openapi`, `oas`, `swagger` | Summary with a BusyMark-owned reference window | Static, selectable API reference |

Fence identifiers are case-insensitive. Put OpenAPI YAML or JSON in a
recognized fence to enable rendering.

## Diagram examples

````markdown
```mermaid
flowchart LR
  Source --> Preview
```

```plantuml
@startuml
Alice -> Bob: Hello
@enduml
```

```d2
source -> preview
```
````

BusyMark renders common Mermaid diagram families and the PlantUML families
supported by BusyMark’s bundled renderer. D2 imports and icon or image assets
inside a D2 fence are not supported. The bundled D2 executable is currently
available only for Linux amd64.

## OpenAPI

Use YAML or JSON inside an `openapi`, `oas`, or `swagger` fence.

````markdown
```openapi
openapi: 3.1.0
info:
  title: Example API
  version: 1.0.0
paths: {}
```
````

BusyMark accepts OpenAPI 3.2, 3.1, and 3.0 and Swagger 2.0. The interactive
reference is for reading the supplied specification. It cannot issue API
requests. Relative specification references must remain inside the open
workspace. Remote references, absolute paths, traversal, symlink escapes,
oversized files, and excessive or circular dependency graphs are rejected.

PDF and HTML include a static API reference with inline schema details.

## Writerside diagram forms

Writerside Markdown and XML topics can use semantic code blocks.

```xml
<code-block lang="mermaid">flowchart LR
  A --&gt; B</code-block>

<code-block lang="plantuml"><![CDATA[
@startuml
A -> B
@enduml
]]></code-block>

<code-block lang="d2">a -> b</code-block>
```

Writerside's referenced-source forms are supported for all three diagram
renderers. Paths are relative to the topic and must remain inside the open
Writerside project.

````markdown
<code-block lang="D2" src="../codeSnippets/graph.d2"/>

```mermaid
```
{ src="../codeSnippets/flow.mmd" }
````

Referenced files must be valid UTF-8 and stay within the configured size limit.
Absolute paths, URI schemes, traversal, and symlink escapes are rejected.
Use these semantic tags and `src` attributes in Writerside projects.

## Export and failures

Generated diagrams and API references are included in PDF and offline HTML
exports. When a renderer fails, BusyMark keeps the original fenced source as a
readable fallback and reports a warning instead of aborting the document export.

Rendering works offline with the bundled tools. Some diagram styles are
exported as images when they cannot be preserved as vector graphics.

## Syntax references

- [Writerside D2 diagrams](https://www.jetbrains.com/help/writerside/d2-diagrams.html)
- [Writerside PlantUML diagrams](https://www.jetbrains.com/help/writerside/plantuml-diagrams.html)
- [Writerside Mermaid diagrams](https://www.jetbrains.com/help/writerside/mermaid-diagrams.html)
