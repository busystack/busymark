# Topics

In **Table of Contents**, choose **Empty MD Topic** or **Empty XML Topic** from
the appropriate creation menu. Enter the topic title and filename. Markdown
topics use `.md`, and XML topics use `.topic`. Use Source for syntax and
Editor for supported visual editing. Reading and Dual show the content
resolved for the active instance.

- **Add Local Markdown Files** scans a chosen folder. Select which files to
  import as roots or siblings. The import preserves the Markdown and its
  relative directory structure, and can copy referenced local media.
- **Duplicate** creates a sibling from the topic body, with a new XML root ID
  when applicable. TOC descendants stay with the original.
- **Edit Title…** changes the base title, an instance title or a TOC-only
  title where supported. Clear an override to inherit its default. The
  Markdown base title edits the top-level heading and preserves front matter.
- **Topic from Template…** starts from [a topic template](templates.md).

## Rename and remove topics

Use the topic’s rename action or **Rename Topic File** in Files. Check the new
name, choose **Preview** to inspect affected references, and review the
proposed refactoring before applying it. Topic IDs must be unique across
configured topic roots.

**Remove TOC Element** removes an entry from the current tree. To remove the
underlying topic file, use **Refactor → Safe Delete**. If usages are found,
choose **Review Usages**, resolve references that require manual changes and
use **Do Refactor** when the review is ready. BusyMark rechecks the references
before writing changes.
