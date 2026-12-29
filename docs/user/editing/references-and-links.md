# References and links

Open **References** from the sidebar menu or Search Actions. The panel follows
the current document and shows its workspace/account scope. Switch between
Incoming and Outgoing, or choose a parsed heading, topic element, or reusable
fragment. Rows show the authored context, destination, and resolution status.
Writerside rows show their module and origin. **Unavailable in this context**
can indicate an instance condition. **Show more results**
continues through the complete result set.

Select a row to follow its reference. The row menu also provides **Source
location** and **Target location**. These actions check the current source
revision and refresh stale positions. The
normal navigation keeps your view where it can show the target. Use Source
location for syntax that Editor or Reading cannot represent.

References can include unopened workspace documents and unsaved edits. Unreadable files, unsafe paths, and documents larger than 2 MiB
are unavailable for inspection. Code examples and escaped link syntax do not
create references. External destinations without a supported internal target
are marked **Unsupported** in the panel. You can still open external links.

## Insert or edit a link

Select text in Source or Editor and use the existing Link action (Ctrl+K).
Search the target chooser for a document/topic or an actual parsed heading ID.
Unicode heading and explicit IDs use percent-encoded URL fragments.
Enter a URL directly if needed. In XML topics, BusyMark inserts Writerside
link markup with the relevant module origin.
Use Reading to follow a link. If your editing selection changes before you
insert the link, reopen the chooser from the intended text.

## Rename and move local Markdown

Use the ordinary Files sidebar **Rename**, or **Cut** and **Paste** to move a
file or folder. Resolve unsaved affected buffers through the save review first.
BusyMark then shows the files and exact destination edits before Apply.
Incoming document links and outgoing relative links/media are reviewed together.
BusyMark updates reference definitions and preserves labels, titles, queries,
fragments, encoding and line endings. Code and prose
are not globally replaced. Use [topic refactoring](../writerside/topics.md#rename-and-remove-topics) for Writerside topics.

If files, folder membership, filesystem identity or the destination change
between review and Apply, prepare and review the operation again. Unsafe paths,
uninspectable Markdown, mixed line endings and unavailable Local History
protection block the operation with an explanation. Cancellation before Apply
makes no refactoring changes. After an interrupted publication, References
offers **Recovery**. Review the pending recovery before applying it. Newer
external content can prevent automatic restoration.
If someone recreated the original path or replaced the destination after the
move, review the recovery manually.

## Portable Nextcloud note links

Choose a synchronized note to insert its ordinary HTTPS Notes web URL.
BusyMark first observes the installation's public routing configuration and uses
`https://server/installation/index.php/apps/notes/note/123` or its configured
pretty form, `https://server/installation/apps/notes/note/123`. This observation
is cached for offline authoring. If the route cannot be confirmed, the chooser
explains the failure and manual URL entry remains available. The real server ID
survives title/category changes. Both forms are recognized when pasted from a
browser. BusyMark intercepts only the exact connected
installation. Other URLs open externally. Account removal disables
that account's internal link resolution.

Cached targets open offline, including after a process restart. An uncached
recognized target uses authenticated individual-note retrieval. Deleted,
forbidden, unavailable and offline targets produce explicit errors. Recovery or
import creates a new identity and does not redirect an old note ID to it.

A never-synchronized note has no confirmed server ID and cannot supply a
portable target URL. The chooser explains this rather than creating another
note. Note heading targets are disabled: the verified Notes browser view does
not expose BusyMark's parsed Markdown heading IDs. BusyMark does not
invent a persistent link syntax for this limitation.
