# BusyMark engineering policy

## Toolchain and dependencies

Follow the applicable parent BusyStack policy. Use the official, unmodified
Flutter SDK pinned in `pubspec.yaml` with its bundled Dart SDK. Preserve locked
third-party versions unless a dependency change is authorized. Use official
upstream sources and preserve licenses, notices, and corresponding source where
required. Keep compatibility fixes in BusyMark and use public integration APIs.
Build and qualify release artifacts from the committed manifests and lockfiles.

## Native application design

Use the shared `NativeSidebarHeader` through `BusyMarkSidebarHeader`. Use a
body-medium view title, body-small secondary context, common directional insets,
and shared action geometry. Files paths and Git branch or commit identifiers
are informational. Keep the Writerside instance selector, omit empty Clipboard
context, and preserve the native actions for each view.

Use shared `NativeFocusIndicator` and `NativeFocusStyle` through existing
controls. Pointer selection retains focus without keyboard emphasis. Keyboard
interaction reveals the semantic focus outline. Keep the global highlight
strategy and accent roles intact. Use comfortable record density for Home
Recent and compact density for history and active search.

## Git integration ownership

Consume released [busystack_git](https://github.com/busystack/busystack_git) and
[busystack_git_flutter](https://github.com/busystack/busystack_git_flutter)
versions locked in BusyMark. Those independent projects own their public
contracts and qualification procedures. Coordinate updates to locked shared
releases across consumers and require installed verification for each affected
consumer on a coordinated update. Verify BusyMark against the resolved releases.

Mount the shared `GitFeatureSidebar`, `GitReview`/`GitReviewTabs`,
`GitReviewSurface`, and `YaruGitPresentation`. Forward localized notices and
lifetime guards through `GitHost.notify` to `showGitNotification`. Keep Git
presentation and notification rendering in the shared package. Preserve the
ordinary workspace header, Files VCS decorations and contextual actions, and
the document-versus-disk comparison used for external-change recovery.

BusyMark owns workspace trust and canonical worktree-root attachment, native
services, localization, independent document and Local History tabs, comparison
lifetimes, and durable commit drafts. Keep untrusted Commit limited to the
exclusive trust notice and allow restricted read-only inspection. A Git view
or tab change must never save or replace a document. Protect affected dirty
buffers before authorized operations that can replace or remove files.

When closing the last authoring document, activate a surviving captured Git
comparison if no document, Local History view, or comparison is active.
Revalidate the captured comparison identity after confirmation. Never select or
retarget a comparison created during the close confirmation.

## Data integrity and recovery

Bind asynchronous edits, navigation and publication to the originating
account, document opening, revision and destination as applicable. Preserve
dirty buffers, durable drafts and pending work when an operation fails or is
cancelled. Check identity and write preconditions at publication. Keep storage
compatible with existing data and preserve authoritative records when rebuilding
derived data. Follow the [history and recovery contracts](docs/development/history.md).

## Verification and delivery

Run the applicable repository, actual-host native, editor, navigation and
localization regressions. For Git integration and release qualification, also
run the resolved shared suite, native audits and their adversarial self-tests.
The BusyMark notification ownership audit must follow `GitHost.notify` into
helpers and stateful rendering. Keep all native and packaging gates in
[application smoke tests](docs/development/application-smoke-tests.md) and CI.
Verify the actual installed application with clean native shutdown and artifact
identity. A source revision, widget-suite pass or screenshot alone cannot
qualify an installed artifact.

Completed full-corpus receipts may be used only through the packaging helper's
verification of unchanged inputs and logs, complete unfiltered invocations, and
zero failed or skipped cases. All independent native gates still apply.
Commit authorized first-party changes locally. Do not push, tag or publish
without explicit authorization.

## Documentation maintenance

Repository documentation describes the current product, architecture,
engineering contracts and reproducible procedures. Do not commit AI-agent
completion reports, completed implementation plans, historical code reviews,
resolved defect investigations, historical test counts, temporary artifact
references or duplicated documentation owned by independent projects. Update
existing authoritative documentation instead of creating redundant documents.
Remove superseded documentation when its replacement is established. Preserve
release qualification evidence separately from maintained documentation.
