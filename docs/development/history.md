# History and recovery contracts

[History workflows](../user/history/local-history.md) describe what users can recover and
how to manage retention.

## Bookmark persistence and navigation

`BookmarkStore` owns the versioned `bookmarks.json` in application support.
On first use a missing file represents a single localized default list.
List and bookmark identifiers are stable across edits. The ordered list and
entry arrays encode membership and order. Version 2 stores expansion,
descriptions, typed references, `defaultId` and `lastUsedId` in the same
atomic snapshot. A confirmed addition writes the selected list ID with its
entry. Setting the default resets this preference. When a list disappears,
the selector falls back to the current default.

The optional entry fields `createdAt` and `updatedAt` are UTC ISO 8601
timestamps. Set them together on confirmed creation and copying. Preserve
creation time across edits and update the edit time on metadata, destination
or list changes. Reordering, ordinary saves and reconciliation preserve both.
For existing records leave absent dates unknown. A later edit can establish
an update time without manufacturing a creation time.

The reserved factory list has ID `default`. Its `systemNamed` flag controls
localized presentation of General independently of its ID and default
status. An explicit rename clears the flag. Version 1 migration requires
both the reserved identity and a known factory label. Version 1 recorded
no rename history, so an explicit rename back to a factory label is
indistinguishable from the original name. `Bookmarks.listLabel` qualifies
only a colliding system label for display. Neither the prefix nor any
disambiguating number becomes part of the stored name. Preserve user-created
lists with matching names and custom labels on the original list. Migration
ignores obsolete assignment fields and writes the new format on the next
successful mutation. A pending journal replays only verified target changes
against the authoritative catalog, preserving both list preferences and
naming provenance.
Unknown versions, malformed data, duplicate identities and invalid defaults
fail closed. Preserve the file on read errors and migrate explicitly before
accepting a new format.

An edit takes the shared state-file lock, reloads the latest snapshot, applies
one immutable transform and validates its serialized representation. The
private state writer flushes a staged file and renames it over the destination.
Interrupted staging leaves the previous snapshot authoritative. Reviewed UI
edits reject changed snapshots. The catalog has no retention relationship to
Recent, recovery sessions, Local History, Git or the Notes sync queue.

The workspace publication guard runs inside the existing file operation.
It covers conditional replacements, batch exchange and rollback, workspace
renames, Markdown move recovery and Writerside topic rewrites. When a
bookmark is affected, the guard flushes a private `bookmarks.json.pending`
intent before publication. The state-file lock spans preparation, publication
and reconciliation so another process cannot act on a tentative batch.
Take the lock even before the first catalog exists. If the first add wins,
publication must see that bookmark. If publication wins, the add must check
its captured target under the lock against the resulting filesystem state.
An external move can only be recorded after the file monitor reports it.

Writerside reference edits pin the reviewed inode and use the same staged
replacement protocol as document saves. Verify the destination before
exchange and the displaced entry after exchange. Keep the displaced file
until bookmark reconciliation has run. On filesystems without exchange,
the recoverable replacement protocol verifies the original before installing
the candidate. Matching text alone cannot establish identity continuity.

The journal binds bookmark IDs to the original and proposed file identities.
A later operation can retain a verified intermediate identity if the catalog
is still unwritable. Recovery checks the actual source, destination, owner
and any surviving displaced entry. A failed catalog write leaves the intent
intact and does not reverse a published file operation. The next read or
mutation retries reconciliation. The panel also retries pending work while
visible. Retire an intent only after the catalog is durable or the transition
is no longer applicable. Replay must preserve edits, removals and explicit
retargeting. If preparation cannot be recorded, fail before publication.

`BookmarkResolver` belongs to the workspace layer. Long-lived local references
require device and inode numbers plus birth time or an opaque Linux file
handle. A legacy bare inode, different device number or lost identity
capability means Unavailable. Do not infer continuity from the path or bytes.
Change Target captures a new identity and replaces the complete reference,
including any anchor. Notes use account and local
note identifiers and the repository's eligibility checks.

Offsets are UTF-16 source coordinates bound to a digest. Changed revisions
require an explicit heading ID, a unique parsed heading or unambiguous
surrounding context. Up to 40 code units on either side can persist even
after a source is removed. Resolve against live buffers first. Availability
is derived, never persisted. Search and the sidebar use the same guarded
resource navigation as Recent, then verify the destination opening and
revision before publishing a document match.

The Add Bookmark action captures the target, opening, document revision
and account-qualified note revision before displaying the shared dialog.
The catalog transform revalidates them under the publication lock. Use the
same resource naming dialog as Files for lists and the standard grouped
editor fields and combo row for both Add and Edit. Edit selects the current
parent list. Check the reviewed record and parent at publication, then
commit the fields and any move in one catalog update. Keep same-list edits
in place and preserve both the default and last-used IDs.

`bookmark_indicators.dart` indexes candidates once per catalog by path or
account and local note ID. Mounted destinations share availability checks.
Primary activation opens read-only details in the shared Yaru dialog shell.
Wait for dismissal of that route and its barrier before presenting the
editor or removal confirmation. Secondary activation opens the context
menu. Both use the same edit and removal flows. A sidebar row
continues to navigate on primary activation.
The active revision uses `BookmarkResolver.resolveAnchors` to share the
digest, line index and parsed headings across Source, Editor and Outline.
Discard stale results when an opening or revision changes. Editor projects
verified offsets onto authored block spans. Position markers and caret
navigation share the Markdown and XML character ranges for each field.
Only authored boundaries with a corresponding editable caret are drawn.
For hidden syntax, navigation reveals the exact offset in Source. Source
reserves a fixed gutter lane and paints visible positions using its
rendered paragraph. Editor paints over editable fields and positions
nested buttons in the outer margin. Decorations stay outside text layout,
serialized content, clipboard and export paths.

The sidebar builds rows lazily and resolves mounted destinations in groups.
Share reads, digests and parsed outlines within one refresh only. Cleanup
checks availability across all lists, including collapsed ones, and rechecks
the reviewed candidates without parsing anchors. Run
`flutter test test/src/bookmarks_scale_test.dart` to check bounded row
construction and document work. Compare timings on the same host and SDK.
The tests assert work counts independently of host speed.

## Document transactions

`DocumentBuffer` owns Undo/Redo across Source, Editor and Dual, including table
cells. Consume a document Undo/Redo action even when its stack is empty. Keep
auxiliary input history independent. A transaction captures source, text format
and selection. Whole-source replacement uses the same undoable boundary and
retires the displaced redo branch. Same-content publication and derived
rendering preserve existing history.

`DocumentUndoGrouping` groups compatible typing and same-direction deletion
using a monotonic clock. Consecutive edits must be less than two seconds apart,
the group must remain under ten seconds, and its changes must fit 64 UTF-16 code
units. Selection replacements, caret relocation, line/paragraph changes and
explicit commands end the group. Structural edits, formatting, paste, cut,
spelling, replace and inspector edits are discrete transactions.

Editors publish against their live accepted source and revision. Reconcile a
rejected edit against authoritative content, including when intervening Undo/Redo
returns to the same text. Preserve text format on traversal and restore the
selection immediately. Deferred focus, selection, and scroll restoration must
verify the same document opening, selection generation and editable surface.
Retire asynchronous paste/link origins when content, selection, composition or
the owning editor changes. Same-content save metadata does not retire them.

## Clipboard transactions

`RichClipboardService` serializes native operations independently of the
history controller. Linux publication supplies one in-process rich token,
interoperable HTML and standard GTK text targets. An unknown or stale token
cannot establish ownership. The GTK host owns immutable bytes, bounds
individual transfers and rejects reads across ownership changes. The fallback
clipboard is plain text.

Editor and Source share candidate resolution and preserve representable
structure in the format of the destination. Plain-text paste reads only the
interoperable text representation. Validate structured fragment schema,
regenerate block IDs, rebase links and ingest media for the destination.
External HTML goes through safe semantic conversion. Source planning uses
immutable text, exact replacement bounds and shared serialization. Retain the
provenance of existing hard breaks and inline media when editing the enclosing
structure.

Cut removes the captured selection only after a successful write and a fresh
ownership check. Paste validates the destination and selection before and
after asynchronous preparation, checking active composition before mutation.
Cancellation or a stale destination stops candidate processing and rolls back
new assets. A successful paste publishes one undoable edit.

`ClipboardHistoryController` keeps successful app copies and cuts and external
content from successful pastes or Home reuse in memory. It deduplicates all
meaningful representations and accounts for payload and thumbnail bytes
separately. The defaults are 100 records, 64 MiB payload, and 8 MiB decoded
thumbnails. Retained media uses captured bytes. The adapter that completes
insertion owns retention. Refresh, search and view can expose the current
system clipboard without retaining it. Clearing history leaves the current
clipboard owner and payload intact.

Home and editor use the same panel. Home actions capture visible selection
order, revalidate record IDs after destination dialogs, and check the buffer
opening and revision at commit. Home and Writerside destination pickers share
resource rows, search by display title and file location, and scroll with
keyboard selection. Existing documents receive one edit. Preserve front
matter, topic titles and trailing XML `seealso` elements. Reject unsupported
embedded media in rich XML before publication. Stage new Writerside project
assets privately and create new Notes content with its attachment operation.
Failures retire provisional assets.

## Local History capture and identity

`LocalHistoryController` treats each `DocumentBuffer` as the source authority.
Capture events are baseline, explicit save, automatic checkpoint, before reload,
before discard, before restore, before delete, before Undo/Redo, and observed
external change. Autosave writes do not create their own history reason.

Observation is serialized per buffer. The first edit starts a fixed checkpoint
window; later edits replace the one pending full-source snapshot without moving
the deadline. A flush is a queue barrier. Retryable ordinary checkpoint failures retain the latest pending source for
that buffer. Independent protective sources also remain retained; retries use
the configured checkpoint cadence. Unsupported or over-limit content fails visibly without a retry loop.

History identity is independent of widgets and temporary buffer IDs. Known file
and directory moves remap paths while preserving earlier paths. The first save
of an untitled document continues its lineage. Save As keeps the source lineage
separate and starts or appends to the destination lineage, protecting an
existing destination before publication.

## Store and retention

Production revisions live under `local_history` in the platform application
support directory. Store format 1 uses an index, independently recoverable and
checksummed full-source JSON records, and a tombstone journal. Record identifiers
and paths are validated beneath the history root.

Writes are serialized in process and protected by an exclusive cross-process
file lock. A complete record is published on the same filesystem before its
index entry. Recovery scans intact records and observes tombstones so retention
and explicit clearing cannot resurrect removed content. Unknown future store
versions fail explicitly. Retention runs after successful capture and protects
the newly written or protective record.

## Comparison and restore safety

Local History scopes ordinary browsing to the active buffer. Scope, snapshot,
and query generations prevent a delayed read or search from publishing into a
new document scope. Shared Local History search discovers retained identities independently of
ordinary browsing, including identities that no longer have an open file.

`SourceComparisonInput` identifies immutable source versions. Comparison uses
patience anchors, bounded local LCS, and intraline refinement in Dart UTF-16
offsets. When an unanchored region exceeds the work bound, the comparison is
marked simplified and exact region restore is disabled.

A restore request owns the history document, revision, current buffer, source
revision, source text, and selected range. It first persists a protective
snapshot, then revalidates those values after every await and applies one
`DocumentBuffer.edited` transaction. Cancellation of a required protective
capture is a failed restore, not successful protection.

Lifecycle operations flush accepted history work before close, workspace
replacement, or shutdown. Clear invalidates affected queued work when the clear
is accepted, so an older checkpoint cannot recreate erased revisions.

## Protection before Undo/Redo

Each displaced source version owns independent retained work. Reuse requires
the same document, source, format and recording epoch. An older completion,
failed capture or tombstone cannot release a newer obligation. The locked
store rechecks retained bytes before reusing a revision, publishes its renewed
`protectedAt` before updating the index, and uses the later of capture and
protection for pruning. Timeline identity and order remain unchanged.

Undo/Redo completes synchronously. Crash durability begins at publication of a
session recovery journal or a Local History record. Close and shutdown settle
pending work and retain failures. Clear preserves durable operation ownership
and tombstones across retries and restart. Retired operation IDs can be pruned
only after a drained journal and verified Linux boot change, with no possibility
of a stale writer reintroducing deleted work. Missing evidence retains them.

## Save publication and session recovery

Conditional replacement verifies the displaced file before acknowledging
success. Failed rollback retains recoverable displaced content when possible.
Save As uses atomic no-replace publication for a new destination. Batch saves
publish one file at a time with reverse rollback on failure. Intermediate files
can be visible and a process crash can interrupt a batch.

Flushed bytes plus completed filesystem publication protect an acknowledged
save against an application crash while the OS remains running. Normal
replacement and batch paths do not guarantee directory-entry persistence
across OS crash or power loss. The recoverable exchange fallback flushes
directories around displacement and publication.
[Linux rename semantics](https://man7.org/linux/man-pages/man2/rename.2.html) ·
[Linux file and directory flush semantics](https://man7.org/linux/man-pages/man2/fsync.2.html)

Session and recovery publication protect staged inodes before atomic rename.
Pin configured directory link targets, reject links at the final state file,
and fail if private permissions, inspection, or lock ownership cannot be
verified. Startup capture and pruning wait for policy hydration. Restore
in session order and keep adopted recovery until required persistence finishes.
A failed Recent metadata update after a successful open or save is a separate
warning. Settings writes retain order and settle at shutdown.

## Verification

Run the history, session, clipboard and application regression suites with the
pinned SDK. Include the tests for deferred selection and preview navigation,
actual file publication, concurrency, Undo/Redo and restart. The interprocess
store fixtures compile before operation deadlines apply. Use the
[compiled application checks](application-smoke-tests.md) for close behavior.

The native clipboard probe verifies same-process rich tokens and cross-process
HTML/plain-text interoperability. Use a private profile and disposable display:

```sh
output=$(mktemp -d)
flutter build linux --debug --no-pub -t tools/clipboard_smoke.dart
GDK_BACKEND=x11 build/linux/x64/debug/bundle/busymark roundtrip "$output"
```

Run `write` and `read` in separate processes on the same display with a fresh
output directory. Create `stop` in that directory to close the writer. Use
`plain` to check that an external plain-text owner does not inherit rich
formats. Use `tools/history_visual_smoke.dart` for an isolated timeline and
restore probe, and `tools/notes_interface_smoke.dart --home-clipboard` through
the Linux runner for creation, insertion and Undo in Home. The latter is a
Flutter entry point, so launch the built binary with a fresh private output
directory followed by `--home-clipboard`. Test Wayland clipboard behavior with
real compositor focus. Rebuild the normal `lib/main.dart` entry point after
using probes.
