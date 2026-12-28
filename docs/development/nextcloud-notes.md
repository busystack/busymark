# Nextcloud Notes on Linux

BusyMark treats a Nextcloud Notes workspace as the notes in one Nextcloud
account. The SQLite database and managed attachment files are implementation
details for offline editing, recovery and synchronization; they are not another
workspace. Existing local Markdown and Writerside storage paths remain separate.

## Supported API contract

The implementation targets **Notes API 1.4** in major version 1, including
Notes **6.0.x** and **6.1.x**. Attachment deletion additionally requires Notes
**6.1.0** or later. Server compatibility depends on the installed Notes app and
its advertised capabilities.

Upstream contract references:

- [App Store](https://apps.nextcloud.com/apps/notes) and
  [stable release](https://github.com/nextcloud/notes/releases/tag/v6.1.0).
- Stable-tag [API overview](https://github.com/nextcloud/notes/blob/v6.1.0/docs/api/README.md),
  [API v1](https://github.com/nextcloud/notes/blob/v6.1.0/docs/api/v1.md),
  [routes](https://github.com/nextcloud/notes/blob/v6.1.0/appinfo/routes.php),
  `NotesApiController`, `Helper`, `Note`, `NotesService`, `NoteUtil`, `Util`,
  `MetaService`, `Application` and `Capabilities`, API tests and
  `playwright/e2e/attachment-api.spec.ts`.
- [Login Flow v2 and password revocation](https://docs.nextcloud.com/server/stable/developer_manual/client_apis/LoginFlow/index.html),
  [OCS authentication/capabilities](https://docs.nextcloud.com/server/stable/developer_manual/client_apis/OCS/ocs-api-overview.html).
- Notes issues [1940](https://github.com/nextcloud/notes/issues/1940),
  [2037](https://github.com/nextcloud/notes/issues/2037),
  [1955](https://github.com/nextcloud/notes/issues/1955),
  [1999](https://github.com/nextcloud/notes/issues/1999),
  [1990](https://github.com/nextcloud/notes/issues/1990),
  [2046](https://github.com/nextcloud/notes/issues/2046) and
  [2056](https://github.com/nextcloud/notes/issues/2056).

Compatibility is capability-driven: **Notes API major 1, advertised minor >=4**.
There is no Notes application-version minimum for connection. Missing or malformed
`notes.version` does not prevent an API 1.4 account from connecting. Unknown
capability fields are ignored. No API <1.4, deprecated 0.2, or other protocol is
implemented.

The tagged `lib/AppInfo/Capabilities.php` and `appinfo/routes.php` establish
the supported baseline alongside `docs/api/README.md` and `docs/api/v1.md`:

| Tag | Commit | API capability | Attachment endpoints |
| --- | --- | --- | --- |
| v6.0.0 | `91912ec40b05705f5fa714c2f6ef857480e5e91e` | 0.2, 1.3, 1.4 | GET, POST |
| v6.0.1 | `6cb67c3645acad9c5757b47ffc819a6f158646c5` | 0.2, 1.3, 1.4 | GET, POST |
| v6.0.2 | `d2916b499c3c72e323b1a0db6191661178d683a6` | 0.2, 1.3, 1.4 | GET, POST |
| v6.1.0 | `0c3dd46dbd781b780c1ea60a13873198609bb98d` | 0.2, 1.3, 1.4 | GET, POST, DELETE |
| v6.1.1 | `8394754a00590c1de486c7514855653066bce667` | 0.2, 1.3, 1.4 | GET, POST, DELETE |

Notes 6.0.x is a supported baseline. The documentation's claim that API 1.4
arrived in 6.1 conflicts with the tagged 6.0.x implementation; the advertised
capability and routes establish the contract. Version numbers gate only the
exceptional DELETE feature, whose unversioned addition is recorded in
[upstream #2037](https://github.com/nextcloud/notes/issues/2037).

CRUD uses `index.php/apps/notes/api/v1/notes[/ID]`. Attachments use
`index.php/apps/notes/api/v1.4/attachment/ID`; do not change all CRUD to `v1.4`.
The response `X-Notes-API-Versions` header is understood without selecting legacy
implementations. Attachment deletion requires the Notes 6.1.0 application
baseline as well as API 1.4: deletion was added without an API version bump.
Unknown/malformed/prerelease app versions conservatively disable DELETE. An
unsupported cleanup attempt explains the limitation before queuing any operation;
notes and attachment upload/download remain available.

## Retrieval coverage

[API coverage](nextcloud-notes-api-coverage.md) records the supported request
scopes. Single-note conditional retrieval returns a distinct not-modified result
with its complete cached server representation. Linked-note opening benefits
from this path; it does not add a synchronization poller. A 304 does not
acknowledge pending writes, clear conflicts, or replace dirty content. Cached
notes open offline and an uncached linked ID uses the existing authenticated
repository boundary. Account and base generations fence asynchronous replies.

Optional category/projection queries retain their immutable request scope and
all pagination parameters. Missing fields remain absent, including an explicitly
excluded ID; reduced payloads never become complete NoteState objects. These
reads use no collection validator/checkpoint and never infer account deletions.
Full-account synchronization takes membership from the completed final page.
It publishes only earlier full representations whose IDs still occur in that
inventory. Portable note URLs and reference workflows are described in [the
user guide](../references.md).

## Authentication and credential boundary

Anonymous Login Flow v2 opens the returned URL with `url_launcher` in the default
external browser, polls the returned endpoint, accepts documented `404` pending
responses, and supports cancellation/expiry. The returned canonical server URL
and exact `loginName` are used. URI construction preserves an installation
prefix such as `/nextcloud`; unsafe userinfo, query, fragment and malformed URLs
are rejected. HTTPS is required, including for loopback and LAN addresses. HTTP is rejected
before Login Flow or authenticated requests, including persisted HTTP accounts.
Private certificate authorities must be installed in the OS trust configuration;
there is no verification bypass or insecure-setting switch. Redirect following is disabled for credentialed
requests. Neither credentials nor note contents appear in diagnostic errors.

App passwords are stored only in Linux libsecret through BusyMark's existing
native bridge. A separate Nextcloud schema and strict
`busymark.nextcloud.account-password.<UUID>` key
policy preserve the existing AI credential schema/whitelist. The stable random
account UUID, server, login name and nonsecret capability/checkpoint metadata live
in SQLite. A missing/locked keyring fails safely; there is no plaintext fallback.

Disconnect tries the documented `DELETE ocs/v2.php/core/apppassword` with
`OCS-APIRequest: true`, then removes the local keyring entry and account/cache
state. Failed server revocation is reported; the user can revoke the app password
in Nextcloud's security settings. Removal fences active synchronization before
deleting account state. This is ordinary local deletion, not a cryptographic
secure-erasure claim. The confirmation explains that unsynchronized work is
removed. Local history follows the existing retention policy.

## Document and persistence model

`DocumentOrigin` distinguishes untitled, local-file and Nextcloud documents.
`NextcloudNoteReference(accountId, localId)` provides stable logical identity
independent of title, category, server ID or cache location. Remote buffers have
no `filePath`, are not untitled, and remote workspaces have no filesystem root.
Parser labels are logical identifiers only. Remote workspaces install no disk
watchers, discover no Git repository and expose no path/file-manager actions.

`NotesStore` uses direct `sqlite3` 3.7.0 in a dedicated isolate under application
support storage. Schema version 8 stores accounts, authoritative note records
and attachment metadata and bytes. The note record owns the editor content,
revision, acknowledged base, pending synchronization state, retry evidence
and uncertain creation attempt. The migration removes the retired `outbox`
table. The schema also maintains request ownership and store generations,
offline requirements and import records. Search data is a derived index.
Migrations and startup recovery run in a transaction and reject newer
unsupported schemas. An interrupted unowned creation remains uncertain.
An interrupted update with a server identity returns to pending. Ambiguous
legacy creation histories still require explicit recovery. Missing historical
edit times fall back to server modified time for ordering.

SQLite uses WAL, `synchronous=FULL`, foreign keys and a busy timeout. Each
local note mutation stores the content and its pending state together.
A complete server listing commits the resulting cache changes and checkpoint
together. The Notes directory is mode 0700 and database
0600 on Linux. Managed attachment paths reject traversal and symbolic links.
The database is not encrypted. This is a dedicated Notes integration, with no
general account-provider framework.

An editor revision is saved when its local SQLite transaction succeeds.
**Saved locally · sync pending** means that Nextcloud acknowledgment is still
outstanding. **Auto Save** controls the idle save and its immediate sync
request. Session persistence can still store Notes editor revisions locally
when Auto Save is off. Manual Refresh, opening or focusing a workspace, and
scheduled synchronization can later send that durable work. The document tab
tracks unsaved editor changes independently of the Notes synchronization
status.

Session version 2 persists tabs, remote identifiers and editor UI state.
Existing path-based version 1 sessions remain readable. SQLite owns remote
content and pending work across shutdown. Session/recovery JSON tracks the
remote tab identity and stores recovery content for local documents.

## Synchronization and conflicts

`NotesApiClient` takes an injectable HTTP client. `NotesRepository` serializes
local mutations and runs at most one synchronization pass per account. The
`NotesSyncCoordinator` routes opening, committed edits, manual Refresh and desktop
lifecycle events through that same mechanism. It coalesces one follow-up when
local work arrives during a pass; manual Refresh is awaitable. Visible active
workspaces check every 60 seconds, including authenticated read-side connectivity
recovery. Inactive-but-visible windows keep polling; hidden/minimized windows and
other screens suspend healthy polling. Focus/resume coalesces checks completed
within ten seconds. Returning to the same account starts a new activation. A
Refresh requested during the previous activation's last pass waits for that pass
to finish and then runs for the new activation.

Transient writes receive six delayed retries (5, 10, 20, 40, 80, 160 seconds).
SQLite records each note's next automatic retry time. The coordinator wakes
for the earliest eligible write. Editing another note does not consume or delay
these retries. A relevant edit or the note's Retry button resets that note's
budget. Manual Refresh resets transient write budgets for the account. Healthy
reads and focus never replenish exhausted budgets. Successful read-side
connectivity recovery releases only network failures. Server Retry-After
deadlines survive restarts and take precedence even on manual retries.

Conflicts, uncertain outcomes, authentication, permissions, quota and permanent
rejection require correction. A relevant edit or deliberate Retry can release
a rejected operation. The last successful server check records a completed GET
or 304 response. Writes and media can still be pending. Local activity uses an
injectable microsecond clock and the API's modified field uses Unix seconds.
Internal attachment publication retains the human edit time. Read-only favorite
writes still contain only favorite.

List synchronization sends `If-None-Match`, the **previous server
Last-Modified** as `pruneBefore`, `chunkSize` and the opaque chunk cursor. Header
names are case insensitive. Unchanged/pruned note IDs remain in the complete
set. Only completion of the final chunk permits deletion inference and a new
checkpoint transaction. An interrupted sequence does neither. The workstation
clock is never substituted for the server checkpoint.

Each note retains the complete acknowledged base, raw JSON ETag, current local
state, local revision, acknowledged revision and any conflicting remote state.
PUT sends **a quoted raw ETag**, exactly as stable `Helper.php` expects. A `412`
retains base/local/remote and blocks automatic overwrite. The comparison UI
offers taking remote, deliberately keeping local against a freshly fetched
server state, recovering as a new note, and manual merge. Merge compares content,
title, category and favorite independently against the acknowledged base. It
preserves remote-only and local-only changes and accepts identical changes.
Divergent title/category/favorite values require explicit local/remote choices;
the Merge action remains disabled until they are supplied. Content uses the
existing comparison/editor. A boolean favorite cannot have two different changes
from one known boolean base; a missing base still requires a choice when values
differ. IDs, ETags and read-only flags are never user-merged. Acknowledgment applies
to the revision actually sent; newer local edits stay pending. Canonical
server-returned titles/categories are adopted without overwriting newer edits.
Editor revisions and their content digests are tracked independently of storage
revisions so delayed recovery snapshots cannot undo later saves. Conflict
resolution checks the displayed local revision, the freshly fetched remote
version, and intervening repository observations before committing. A newer
remote alternative or deletion requires renewed review.

When the refreshed note is read-only, conflict resolution may still retain or
choose `favorite`, provided resolved content, title and category exactly match
the refreshed server state. Any resolution that would write a protected
attribute remains forbidden.

Each open editor also retains its acknowledged server base and the repository's
server-observation generation. A list response received before the persistence
debounce cannot advance an unsaved editor's base. Saving that editor after an
external change atomically retains its original base, local content and the
downloaded remote state as a conflict. Acknowledgments of BusyMark's own writes
do not advance that generation, so a newer edit made during upload can continue
from the acknowledged write without a false conflict. This provenance is
ephemeral editor state; the resulting durable conflict lives in SQLite.

New notes commit locally before POST. Immediately before the request, one
transaction persists its random attempt ID, captured local revision/content,
**exact JSON wire body** (transformed content, title, category, favorite, explicit
writable `modified` timestamp), and the complete pre-request server ID set.
Staged attachment references remain in local editor content but are stripped
from the recorded wire content. There is no hidden Markdown marker.

There is no documented create idempotency key. A transport failure, malformed
response or 5xx after creation enters `creationUncertain`; restart after an
in-flight create does the same. Reconciliation requests an unpruned collection.
A plausible candidate has an unseen ID and equal wire content, favorite and
modified. Exact and sanitized payload matches only rank possible candidates;
they never establish identity. Every uncertain outcome remains blocked across
refresh, reconnect, autosave and restart, including a single identical nonempty
candidate and an empty result. Discovery persists candidates without binding,
acknowledgment, clearing the attempt or permitting PUT, DELETE or publication.
An independently created identical note cannot be distinguished by its payload.

The comparison presents the selected server ID, title, category, modification
time and content. **Use this server note** explicitly links the draft and then
synchronizes retained local edits. Confirmation supplies an immutable review
containing the draft revision, account, attempt identity and selected state.
The repository fetches that ID through the authenticated account and compares
all state fields, including permissions. Changed, unavailable, missing or
read-only candidates stay unresolved and need another review. Account removal,
new local revisions and repeated confirmation invalidate the decision.

Binding preserves the draft's logical identity and history. The fresh server
ID, base, ETag, and pending work commit with removal of a clean downloaded duplicate in
one SQLite transaction. Durable duplicate edits and pending attachment
operations block consolidation. Every workspace controller also registers an
open-tab guard; candidate tabs must be closed after preserving their work.
Reserved candidates cannot be opened during confirmation. The same commit-time
editor guard rejects unsaved draft edits that arrived during the confirmation
GET, requiring another review. Newer draft edits and staged bytes remain
pending through the existing ordered attachment/update pipeline, and subsequent PUTs retain If-Match protection.

**Create a separate note** warns that the first request may already have created
a server note. The explicit decision durably records one replacement identity
and copies recoverable work and attachment bytes atomically. Concurrent clicks
are rejected and repeated confirmation reuses that replacement. The original
uncertain draft remains recoverable and blocked. Cancel and dismissal leave it
untouched. No suspected server duplicate is automatically deleted. Legacy
uncertain records without creation evidence cannot be adopted by guessing;
schema migration and startup recovery preserve their uncertainty and work.

Read-only notes block content/title/category editing while favorite remains
writable under the documented contract. A note becoming read-only does not
discard edits already captured locally. `error: true` responses carry unavailable
state; their exception-text content never replaces known-good cached content.

Errors carry operation scope as well as rejection/transient/uncertain classification.
Only individual-note absence or a completed authoritative ID set establishes note
deletion. Collection/settings/capability and attachment 404s preserve notes,
bases, revisions, pending work and bytes. Legacy poisoned server edits reconcile against
remote ETags, using the existing conflict workflow for divergence. Positive durable
never-sent evidence permits draft recovery; ambiguous old creation histories retain
work and require deliberate separate-note recovery. A 429 preserves a not-before
deadline; rejected 4xx operations do not loop. Lock/network/5xx/invalid write
responses remain conservative uncertain create/upload outcomes. A locked
note retains its content and pending work and does not prevent unrelated notes from
synchronizing. Issue 1940 describes locks retained by Notes/Text editing sessions;
the client cannot remove those server locks or claim live collaboration.

## Deletion and recovery

Notes DELETE has **no atomic If-Match contract**. Explicit deletion first obtains
fresh remote state and compares it to the acknowledged state; changed notes
require conflict resolution. Failed deletion preserves content. Local history
is captured before loss and tombstones remain recoverable. There is an
unavoidable **refresh → DELETE race** if another actor changes the note between
those requests; BusyMark does not claim a guarantee the server cannot provide.
Destructive offline server deletes are not queued for blind replay.
The selected-notes action runs the same checks for each reviewed note and shows
each outcome. A failed local save or history capture blocks that note. An
unconfirmed server deletion requires a refresh and renewed review before retry.

Remote disappearance without pending work can be reconciled normally. Local
pending work plus remote deletion stays visible for explicit recovery/discard.
History uses the stable logical UUID identity, and restoring a revision is a new
local edit. Deleted-note history can create a new note under the original
account. Discarding an unsaved editor revision adopts the cached text and its
current edit base together. Protective Local History remains available.
Save As/export creates a separate local copy without converting or
detaching the live remote note.

## Attachments, media and export

Selected bytes and operations are durable before upload. An offline new note is
created first; uploads then use its acknowledged server ID. The authoritative
multipart response `filename` is retained, including deduplication/renaming.
Publication conditionally replaces namespaced `busymark-attachment:` references
with the returned filename, using the current ETag. API 1.4 on Notes 6.0.x
returns flat randomized filenames; Notes 6.1.x returns `.attachments.ID/filename`.
Upload results accept those two forms under the uploading note's ownership. Each significant stage
survives restart. Uncertain upload outcomes require deliberate retry/adoption
and may leave a server orphan; they are not silently repeated. Attachment
deletion operations retain their durable ordering and version gate.
Only actual Markdown/HTML destinations are rewritten; namespace text in prose or
code remains literal. History restoration can restage deleted attachment bytes,
and recovery as a new note clones managed bytes under the new logical identity.
Neither operation reuses another note's attachment ownership.
API paths/filenames are raw strings. Markdown destinations are decoded exactly
once and raw segments encoded exactly once; literal percent sequences remain
filename characters. Upload response paths commit durably before reference
replacement, so later local failures cannot cause a second upload.

Reads resolve from the server's note category. They can reach sibling folders
and another note's attachments within the configured Notes root. Downloads
remain on the authenticated Notes endpoint and cached reads are bound to the
note, account, and server category. Remote deletion requires the current note's
own managed folder.

Attachment downloads have a dedicated streaming path and share the existing local
asset ingestion limit, `maximumManagedAssetBytes` (**100 MiB**). Advertised
Content-Length is checked before consuming the body; actual streamed bytes are
also counted. Missing lengths are supported, mismatched lengths fail, and
zero-byte attachments are allowed. Data goes into a private temporary file,
flushed and atomically renamed only after successful completion. Cancellation,
network failures and oversized responses cancel the stream and remove partials.
No attachment uses the generic buffered JSON response path. Completed bounded
files are imported into SQLite on its worker isolate; materialization likewise
runs there, with streaming hashing outside the UI isolate's synchronous work.
Recovery may read a completed, bounded file into the existing blob model.

Media requests coalesce at the repository boundary by account, note and canonical
destination. The final cache insertion rechecks ownership and tombstones inside
the local mutation queue, after the network request. Successful deletion removes
materialized media files and invalidates existing editor/export contexts; retained
database bytes are available only for explicit recovery. An acknowledged new
upload may reuse a deleted filename. Existing duplicate cache rows are handled
by deletion without issuing multiple remote deletes.

`DocumentMediaContext` and provider ingestion/resolution are shared by source,
WYSIWYG, preview and export. A remote note cannot use local absolute paths,
`file:` URLs or traversal to read Linux files. Provider references resolve only
within account/note-managed storage. External HTTPS images use existing image
privacy policy and receive no Nextcloud authorization. Stored Markdown never
contains private cache paths. Markdown copy exports stage companion attachments;
destination replacements use exact parsed ranges, including reference definitions,
so prefix-sharing filenames remain distinct and literal examples stay unchanged.
HTML packages managed downloadable files as well as images. PDF embeds supported
images and prints downloadable attachment labels; it does not embed binary file
attachments. OpenAPI permits inline/internal references in remote notes;
external filesystem references are rejected before any local file read.
Diagram source attachments use bounded provider-resolved UTF-8 text. Preview,
WYSIWYG, HTML and PDF share this resource boundary. Filesystem/Writerside project exports and
workspace-wide search/replace are explicitly unavailable for Notes; per-note
search/replace uses the normal editor and save pipeline.

## Settings and maintained capabilities

The account settings screen loads the server Notes application's notesPath and
fileSuffix, with explicit Save/Cancel, partial updates, custom suffixes and returned
normalization. These preferences affect other clients; path changes do not migrate
files and suffix changes do not rename existing notes. Dirty buffers save through
the normal boundary before transitions. Pending notes/conflicts/attachment work
block collection-affecting settings changes; synchronization is serialized and
mutations fenced. A durable exact settings attempt survives a lost PUT response
and is reconciled by GET before success/retry. Relevant changes reset the old
checkpoint and perform a full authoritative read.

Capabilities refresh on first connected use per process, explicit Refresh,
reconnect and hourly active use. OCS and case-insensitive X-Notes-API-Versions
headers share version parsing. API advertisement is separate from application
version evidence; a header never independently enables attachment deletion.
Verified unsupported advertisements block remote operations while retaining local
editing/recovery. Transient refresh failure retains verified metadata. Updates
merge onto current account/checkpoint state and pre-reconnect responses are fenced.

Managed media validates after observed remote note changes, on explicit Refresh
for cached attachments used by the active note (including 304), and becomes stale
after five minutes while displayed. Both repository bytes and document contexts
refresh. Failed refresh retains usable old bytes without advancing validation.
Requests coalesce; late downloads are fenced by account/ownership/deletion/media
generation. Materializations use content identity and remove superseded files.
No whole-library uncached media prefetch is performed.

## Verification

Focused tests cover authentication/URI/capabilities/keyring failures, mocked
protocol errors, incremental chunk/checkpoint invariants, optimistic conflicts,
revision races, uncertain creation, recovery of pending transactions on restart,
attachment stages/media security and BusyMark save/session/history/export/UI
integration. Native probes cover the credential whitelist and actual libsecret
create/read/delete in an isolated keyring.

Run the existing automated coverage from the repository root:

```bash
flutter test --no-pub test/src/nextcloud_notes test/src/nextcloud*_test.dart
bash tools/test_secure_credential_policy.sh
bash tools/test_nextcloud_libsecret.sh
```

The libsecret probe requires development headers, `pkg-config`, a C++ compiler,
D-Bus, and `gnome-keyring-daemon`; it creates an isolated temporary keyring.
Run `flutter test --no-pub` for the shared editor, session, history, export and
packaging regressions as well.

For live acceptance, use an isolated HTTPS test account and keep credentials
and reports outside the repository. The browser harness requires Python
`requests`, Playwright and Chrome. Its account JSON contains `server`, `user`
and `password`; it writes private app credentials containing `server`,
`loginName` and `appPassword` for the Dart harness:

```bash
acceptance_dir="$(mktemp -d)"
python3 tools/nextcloud_login_live_acceptance.py \
  /path/to/private-test-account.json "$acceptance_dir/app-credentials.json" \
  "$acceptance_dir/login.json"
BUSYMARK_NOTES_LIVE_CREDENTIALS="$acceptance_dir/app-credentials.json" \
BUSYMARK_NOTES_LIVE_REPORT="$acceptance_dir/notes.json" \
flutter test --no-pub tools/nextcloud_notes_live_acceptance_test.dart
```

Set `BUSYMARK_NOTES_LIVE_CA` to the path to a private test CA if needed.
Set `BUSYMARK_NOTES_LIVE_ATTACHMENT_READS=1` with the CA to run the focused
category-relative attachment checks, including offline reopening.

Set `BUSYMARK_NOTES_LIVE_AUDIO=1` with the CA to run the WAV scenario. Run it
against disposable official Nextcloud containers using Notes 6.0.2 and 6.1.1.
The scenario creates an owned recording, verifies byte-exact API download
and reference suffix preservation, reopens offline, and exports Markdown
and self-contained HTML. It exercises cross-note copying, conflict and merge,
element removal, note deletion, attachment deletion and restoration where
supported, and durable upload state after restart. It injects an HTTP 413
before publication and drops a real successful upload response to exercise
both outcomes. The recording checks qualify BusyMark's attachment workflow
and exported HTML.
See the tagged API declarations reviewed on 2026-11-27. [Notes 6.0.2 routes](https://github.com/nextcloud/notes/blob/v6.0.2/appinfo/routes.php) · [Notes 6.1.1 routes](https://github.com/nextcloud/notes/blob/v6.1.1/appinfo/routes.php)

The general live scenario covers conflicts, offline saves, restart and
explicit adoption after uncertain note creation. Repeat against both supported
Notes baselines when changing the API contract. Remove the isolated accounts,
credentials and temporary fixtures when finished.

For repeatable performance measurements, build the existing real-SQLite corpus
harness with the pinned Dart SDK and dependency lock. Use an empty corpus
directory outside the checkout:

```bash
performance_dir="$(mktemp -d)"
dart build cli -t tools/nextcloud_notes_performance.dart \
  -o "$performance_dir/build"
"$performance_dir/build/bundle/bin/nextcloud_notes_performance" \
  "$performance_dir/corpus"
```

The harness measures index rebuilding, warm queries, concurrent saves/imports
and reference indexing with durable notes and cached attachments. Compare its
`report.json` under equivalent machine/load conditions; it is a benchmark,
not a timing assertion in the regression suite.

### Native desktop integration

Build the reusable native target with:

```sh
flutter build linux --release -t tools/nextcloud_notes_desktop_acceptance.dart
GDK_BACKEND=x11 build/linux/x64/release/bundle/busymark \
  /private/app-credentials.json /private/test-ca.pem /private/desktop-output \
  disposable-nextcloud-container --full
```

Use a disposable XDG profile/display and an isolated HTTPS account. The target
runs production UI/controllers with connectivity loss injected around real
requests. `--full` additionally replaces an owned image inside the named Docker
container to verify refresh without a changed note ETag.

| Scenario | Coverage |
| --- | --- |
| `--full` (default) | Metadata races, authentication/retry, settings, idle/focus polling, media refresh, and workspace workflows. |
| `--workspace` | Category creation, Quick Open/search, batch review, offline media, recovery, and export/import. |
| `--batch-delete` | Native multi-selection, cancellation, confirmation, per-note results, remote-change protection and Local History. |
| `--offline-start`, then `--offline-resume` | Pending text/media, category retention, history and search across a real process restart, native shortcuts, and switching to local Markdown/Writerside. |
| `--references`, then `--references-resume` | Portable note links, reviewed rename/category changes, missing targets, and cached ID navigation after restart. |
| `--local-references`, then `--local-references-resume` | Local Markdown link creation, reviewed moves, and media/link navigation after restart. |
| `--writerside-references` | Native Writerside link creation, reference discovery, and reviewed refactoring. |
| `--recovery-start`, then `--recovery-resume` | Search pagination, reviewed/repaired imports, interrupted-import resume, deleted-media isolation, and recovery across restart. |
| `--performance` | Quick Open during reference indexing and durable edits during search in an existing profile with at least 10,000 notes. |

Use a fresh output directory for each scenario or start/resume pair. Resume with
the same credentials, CA and output directory; start modes retain only the
resources needed for their second process. The performance mode requires a
prepopulated `notes.sqlite3` with an account matching the private credentials;
use the standalone corpus benchmark above for reproducible SQLite measurements.
Each run exits nonzero on failure and writes `report-SCENARIO.json`, plus
captures and journey state, outside the repository. Unknown scenarios fail
before reading credentials or creating output. Rebuild the default application
entry point after running a custom target, and remove the isolated account,
container, profile and output after inspection.

## Explicit non-goals

No Nextcloud Files, WebDAV, automatic protocol fallback, file browsing, embedded
Text/Direct Editing, private Text session/Yjs endpoints or live collaboration.
The current [Text source](https://github.com/nextcloud/text) and
[Direct Editing documentation](https://docs.nextcloud.com/server/stable/developer_manual/digging_deeper/direct_editing.html)
describe web-editor ownership and internal collaborative machinery, not a
documented supported external native collaboration API. A future official
native API would require a separate product decision.

## Everyday Notes workspace

The existing sidebar offers All notes, Favorites, Uncategorized, Recovery and a
collapsible category tree. Category counts and selections include descendants;
New note creates directly in the selected category. Categories come from notes,
so there are no persistent empty server folders. Sort by local editing activity
(newest or oldest), or by title. Click selects and opens; Ctrl-click toggles,
Shift-click extends a range, and Ctrl+A selects the current list. The checkbox
marks selection, the edge marks focus, and the document icon marks the open note.
The Selected action and a row's context menu review the exact target titles
before setting/removing favorites, moving notes, or deleting them. A move can introduce a category.
Read-only notes support favorite changes. Partial results retain successes and
identify skipped, conflicting or failed notes; resolve conflicts through the
existing review workflow.

Ctrl+Shift+D opens Documents in the shared search sidebar for the active workspace.
Cached unopened Notes titles and categories participate within their originating
account; document search never matches note bodies. Exact and prefix title
matches rank first. Arrow keys select, Enter opens, and Escape closes search.
Ctrl+Shift+P opens Actions in the same sidebar. Ctrl+Shift+R searches the shared
Recent documents and workspaces, including individual offline-created notes.

Ctrl+F searches the current note's in-memory text. Ctrl+Shift+F and the Notes
sidebar Search button explicitly choose Workspace Text and use the
existing indexed Notes search. Terms combine with AND; quote a phrase, use `title:meeting` or
`category:"Work/Team"`. Ordinary punctuation,
SQL/FTS operators and wildcard characters are literal. Partial terms, short
queries, Unicode and decomposed accents are supported. Results include local
unsynchronized text and overlay dirty open buffers without saving. Results show
context, individual occurrences, loading/indexing/errors and Show more when
truncated. Opening a result rechecks its identity and content digest before
navigating to the exact occurrence; changed sources require fresh results.
The Source location button explicitly selects source for
syntax that the rendered view cannot represent. Remote workspace replacement
remains disabled. Rebuilding a missing derived index leaves authoritative note
records and pending work intact.

Welcome offers Nextcloud **New note** and **Browse Notes**. New note creates one
individual note through the existing offline creation workflow; Browse Notes
opens ordinary Notes navigation. Without an account, connection settings retain
the requested operation only until a successful connection or cancellation.
Opening settings alone does not create a note.

Make available offline retains an individual note or a category and descendants.
Individual and category requirements are independent and survive restart. Moving
notes into a retained category or adding supported managed references schedules
those bytes through the existing download machinery. Status shows text, required
media counts, missing items and failures. Cancel stops that requirement (a note
cancellation also stops category-derived work for that note); Retry deliberately
resumes. Completed downloads remain retained. Removing a requirement removes no
notes, remote attachments or pending sole copies. External URLs are identified
but never downloaded automatically. Available offline describes local bytes;
last server check describes freshness; Saved locally / sync pending describes
unacknowledged changes. These states can coexist.

Recovery lists fully deleted local records for the current account. Deletion
conflicts with pending work stay in the normal list and conflict workflow.
Recovery previews retained text and Local History revisions, checks actual media
availability and recovers as a new identity. It never overwrites an existing
note. History settings/retention still apply; unavailable history is explained.
This is local recovery, not Nextcloud server trash or server history.

## Portable Notes snapshots and import

The sidebar destination menu exports the current category/subtree or whole
account. The existing per-note Save local copy remains available. Dirty buffers
in scope must save successfully through the normal save workflow before export.
A cancelled/failed save produces no completed export. Documents represent the
captured local working version, including saved unsynchronized changes; exporting
a conflict does not resolve it. Choose a parent directory: BusyMark stages then
publishes a new unique `BusyMark-notes-…` directory, without overwriting existing
files. Cancelling or a filesystem failure removes unpublished staging. Missing
managed bytes and unsupported/external dependencies are listed as omissions.
If attachment bytes refresh or the account is removed during capture/copying,
publication stops and asks for a fresh snapshot; a mixed snapshot is not published.

Each snapshot contains ordinary `.md` documents in category directories and
companion media. Only recognized attachment destinations are rewritten; prose,
code, external URLs and unrelated document links remain unchanged. Sanitized,
UTF-8-bounded, collision-safe names are mapped to exact original metadata in
`busymark-notes.json`. The manifest has `format: "busymark-notes"`, `version: 1`,
`capturedAt`, `complete` and a `documents` array. Each document records `file`
(relative Markdown path), exact `title`, `category`, `favorite`, `activityMicros`
(local editing time), `serverModified` (server seconds), `workingVersion`,
`unresolvedConflict` and `omissions`. It contains no credentials, local/server
identities, pending synchronization metadata or full history. No proprietary front matter is inserted.
Markdown and media remain usable without BusyMark.

Import accepts a Markdown file, a folder, or a version-1 snapshot directory. The
review shows selected documents, editable target categories, recognized media,
missing/unsafe references and collisions. Uncheck an item to skip it; a collision
imports a distinct new note. Existing notes are never overwritten. Source paths,
symlinks, versions, size limits and reviewed file digests are validated. Companion
files must remain inside the selected source directory (the document's containing
directory for a single-file import); external URLs are not fetched. Unsafe or
missing media remains an explicit incomplete item for review.

Imports commit each new local identity, attachment bytes, pending note state and source-item
association together. Resuming a specific interrupted operation after
cancellation/restart does not duplicate successful items. A new reviewed import
creates distinct notes even when the source content is unchanged.
Imported locally means durable local content; waiting to synchronize means
publication has not been acknowledged. The existing uncertain-create/upload
workflow applies to interrupted publication. One failed item retains the others.

### Import operations and Recovery search

Each confirmed import is a separate operation. Selecting the same source again
creates distinct notes and uses the newly reviewed categories and media. When
an interrupted operation exists for that source, choose **Start a new import**
or **Resume interrupted import** explicitly. Resume reloads the persisted review
and identifies completed items as **Already imported in this operation**; it
does not repeat their creation or publication. Successful items keep their
original identities even when another item fails. Safe relative images such as
`./images/photo.png` and `../images/photo.png` are imported when their resolved
files stay inside the selected source folder; symlinks and outside references
remain excluded.

Search in **Recovery** searches retained deleted records for the current account
and opens their recovery preview. Ordinary Notes search excludes these records.
The preview continues to offer retained Local History revisions and recovery
as a new note; it does not access server history or trash. Deleted attachments
retained for recovery do not count as live offline availability.

## Native sidebar search checks

Build the maintained native probe with
`flutter build linux --release --no-pub -t tools/sidebar_search_smoke.dart`.
Run the resulting executable on an isolated X11 display, passing an absolute,
disposable output directory outside the checkout. Add `--large` to exercise 202
local documents, 10,001 cached notes in the active account and a second offline
account. The probe uses the application UI, native shortcut delivery and existing
repository workflows; unexpected Flutter or Dart errors fail the run.

The output directory contains temporary screenshots and timings, including rapid
query changes, account switching and repeated search opening/closing. It contains
only generated fixture data. Rebuild the normal Linux release afterward to
restore the production entry point.

The desktop target also accepts `--unified-search` for a fresh, disposable
connected profile. Its private credentials JSON includes `secondaryLoginName`
and `secondaryAppPassword` for a second authorized disposable user on the same
server. Supply the test CA through the existing argument. This scenario checks
file/workspace/Documents scope, offline creation followed by synchronization,
stable Recent-note identity, direct reopening across accounts, and removal of the
originating account. It never uses production accounts or embeds credentials.

The sidebar probe’s application timings observe search-session events, excluding
key injection and polling sleeps while including debounce. They distinguish first
useful results from completion, count file/revision reads, cancel active scans,
and compare file descriptors and RSS across repeated opening/closing. Local
search rereads eligible unopened files for each query; it retains eight-file
read-ahead and worker reuse and publishes bounded progress. Local History reads
revision bodies sequentially through the existing store and retains only result
metadata. Neither probe creates a persistent search cache or index.
