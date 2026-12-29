# Nextcloud Notes integration

BusyMark integrates the Notes API for a single connected account. See the
[API matrix](nextcloud-notes-api-coverage.md) for endpoints and compatibility
and the [user guide](../user/nextcloud-notes/README.md) for workflows.

## Authentication and ownership

Browser Login Flow v2 uses the returned canonical server URL, installation
prefix and exact login name. Allow HTTPS only, including for existing accounts
and loopback. Use normal OS trust validation and reject unsafe URI components
and credentialed redirects. Login polling supports cancellation, expiry and
the documented pending response. Keep credentials and note content out of errors.
[Nextcloud Login Flow v2](https://docs.nextcloud.com/server/stable/developer_manual/client_apis/LoginFlow/index.html)

Store app passwords in Linux libsecret with the separate
`busymark.nextcloud.account-password.<UUID>` namespace. SQLite retains account
identity and nonsecret settings only. Missing or locked keyrings have no
plaintext fallback. On disconnect, fence outstanding work, attempt server
revocation, and remove the local secret and account state. Report failed
revocation. Local History retains its own policy.

SQLite is the local authority for note content and pending operations. A stable
logical UUID identifies an editor tab, history lineage and attachment owner
independently of its eventual server ID. Use one transaction for content and
pending state, or for a complete collection checkpoint and its cache updates.
SQLite uses WAL, full synchronization and foreign keys, with private directory
and database modes. The database is unencrypted. Reject newer schemas and
retain ambiguous creation histories during migration. Sessions restore remote
identity and UI state, with Notes content and pending work owned by the repository.

## Synchronization and conflict handling

Serialize local mutations and admit one synchronization pass per account.
The coordinator coalesces follow-up work, refresh and lifecycle requests.
Visible active workspaces poll, and focus/resume coalesce recently completed
checks. Fence results by account activation, request ownership and the relevant
base. Local save acknowledges the SQLite commit. Server acknowledgment belongs
only to the revision sent. Newer edits stay pending. Auto Save controls idle
saves and their immediate sync request. Session persistence can still save
locally with Auto Save off.

Full-account retrieval uses the previous server timestamp, collection
validator and opaque cursor. Commit membership only after the final inventory.
Partial retrieval and projection never infer deletions. A 304 preserves
pending edits and conflicts. Maintain durable per-note retry budgets and
deadlines, including server `Retry-After`. Healthy reads do not reset exhausted
write budgets. Account settings, collection or attachment failures cannot
establish an individual note's deletion. Keep the cached good content when a
note response reports an application error.

PUT uses the quoted acknowledged raw ETag. On rejected preconditions or when a
dirty editor's base is superseded, retain local, base and remote values. Normal
merge resolves content, title, category and favorite against the base. Recheck
local revision, the reviewed remote observation and permissions at publication.
Only favorites can change on read-only notes. Compare the remote state before
explicit DELETE and preserve content on failure. The API has no atomic
conditional DELETE contract, so another client can write between GET and DELETE.
Do not enqueue destructive offline server deletes for blind replay.

Before POST, persist the immutable attempt, exact wire body, local revision and
pre-request server IDs. An ambiguous reply or interrupted in-flight POST blocks
automatic retries, updates and attachment publication. Reconciliation can
identify possible candidates. Reuse a server identity only after explicit
review, a fresh authenticated read, and checks for open or dirty duplicates
and pending attachment work. Adoption preserves the draft lineage. Creating a
separate note copies recoverable work atomically, reuses the decision on retry
and retains the original uncertain draft. It never deletes suspected duplicates.
Uncertain uploads likewise require deliberate review.

## Media, offline data and portability

Durably stage managed attachment bytes before upload. Create an offline draft's
remote note before sending its attachments. Persist the server's returned
filename before changing source. Accept the supported flat and per-note paths,
and replace only parsed destinations, preserving authored query and fragment
suffixes. Encode API path segments once. Reads may resolve category-relative
assets throughout the Notes root. Write and delete operations require the owning
note and applicable capabilities.

Bound uploaded and downloaded assets to 100 MiB per file. Stream authenticated
downloads to private temporary files, verify the advertised length when
present and clean up partial data on failure. Commit only after revalidating
account, note, current ownership and media generation. Coalesce downloads and
refresh cached media when stale or when remote changes are observed. Retain
old usable bytes after a failed refresh. Deleted bytes retained for recovery
remain outside current media contexts and offline availability.

Remote references and cached materializations stay account-scoped. Guard
against traversal, symlinks, host file paths, and reuse of authenticated
headers for public URLs. Source, Editor, Reading and exports share the media
boundary. Never persist cache paths in Markdown. Offline retention schedules only
supported managed content requested by note or category. Freshness, pending
synchronization and retained bytes are independent states. Search indexes are
derived from SQLite and dirty buffer overlays.

Portable exports stage a new directory from a coherent captured working set.
The version-1 `busymark-notes.json` manifest maps safe relative paths to original
metadata and omissions. It contains no credentials or server IDs. Abort if
account or materialized bytes change before publication. Imports revalidate
reviewed file digests, access boundaries and collision choices. Commit each
new note, its attachments, pending state and source-item association together.
Resuming a reviewed operation keeps completed identities. Restoring deleted
content creates a new note with independently owned attachments.

## Server settings and limitations

Manage `notesPath` and `fileSuffix` as server-wide Notes settings. Fence
collection-affecting changes against pending note or attachment work. Reconcile
a lost settings response with an authenticated read before retrying, then restart
collection retrieval from a full snapshot if needed. These settings do not
migrate files. Refresh capability metadata on initial use, reconnect, manual
Refresh and periodically during active use. A verified unsupported API
advertisement blocks remote operations while preserving local work.

The integration covers Notes, with per-note replacement. Nextcloud Files,
WebDAV, server history, workspace-wide replacement and live collaboration are
outside its scope.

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

For native sidebar search, build `tools/sidebar_search_smoke.dart` as an
alternate release entry point. Run under X11 with a disposable output directory.
Use `--large` to include the larger local and offline Notes fixture. The
connected desktop target's `--unified-search` mode requires a second disposable
account with `secondaryLoginName` and `secondaryAppPassword` in the private
credentials JSON. Check account isolation, stable reopening and cancellation.
