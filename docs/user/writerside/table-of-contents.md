# Table of contents

The **Table of Contents** sidebar shows the active instance. Expand entries
to browse their children and open a topic. Use the header to add a root
entry. Use the row menu’s **New Topic** menu for a sibling or **New Child
Topic** for a child.

| Action | Result |
| --- | --- |
| **Link Topic Files to TOC…** | Add an existing topic without copying its source. |
| **Empty Group**, **Group** | Create a titled group, or group selected siblings in their current order with their subtrees. |
| **Sort Child Topics Alphabetically** | Sort immediate children by their resolved titles. Mixed XML children can prevent a sort. |
| **Set as Home Page** | Set the instance start page to the eligible selected topic. |
| **Remove TOC Element** | Remove the entry and promote its direct children. The source file stays in the project. |
| **Synchronize TOC and Editor** | From the tree, open the topic or TOC source. From a topic editor, reveal the first matching entry. From tree source, a matching explicit element ID is required. |

Use **Copy Special** on a topic to copy its filename, path, title or TOC
element ID when available.

## Included and conditional entries

BusyMark resolves reusable local TOC sections, instance and group conditions,
filters and cross-instance references where the source is available. Hidden,
work-in-progress, external and redirect entries keep their authored meaning.
Edit included children in their owning tree. Structural commands are limited
for entries inherited from another tree. Cross-module source that is outside
the open project and invalid, missing or circular includes can produce
diagnostics. Structural edits may reformat the tree XML.

[Conditional content](https://www.jetbrains.com/help/writerside/conditional-content.html)
and [reuse topics and sections](https://www.jetbrains.com/help/writerside/reuse-topics.html)
