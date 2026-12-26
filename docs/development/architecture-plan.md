# BusyMark architecture review and implementation plan

Baseline `f77e3fa` on release/v0.8.2. This review covers the first-party Flutter application, GTK runner and their test boundaries. It excludes generated localizations and third-party internals. The inventory counts 407 Dart files under `lib/src`, 238,916 lines and 2,253 distinct internal import or export edges. The counts include checked-in schema data. They identify places to trace, not a target for deleting lines.

## Assessment

The existing document buffer is the authoritative edit history owner. The write scheduler, recovery store, Nextcloud outbox, Local History journal and Git comparison lifetimes protect different resources. Combining them would make race conditions harder to reason about. Keep their current concurrency and durability guarantees. Keep Riverpod and the shared Git UI. Use narrow, independently testable operations behind the existing entry points.

The Dart library graph has a cycle test. The feature graph still has dependencies in both directions. In particular, the app directory contains both reusable UI and application composition. Workspace imports editor and search, while those features import app services. Markdown parses Writerside extensions and Writerside loads Markdown. Some cross-feature edges are deliberate integrations. Restrict dependencies at the lower-level boundaries first.

## Work sequence

| Priority | Evidence and impact | Change and acceptance check |
| --- | --- | --- |
| 1. Workspace rendering | The 16,832-line workspace screen references 146 local libraries. Files rebuilds its tree in both build and path lookup. Search progress and history state invalidate unrelated UI. | Own the sorted tree, expansion and lookup in a pure projection. Reuse it for stable inventories and rebuild on changes. Narrow subscriptions and count projection and view rebuilds under repeated edits. Preserve keyboard navigation, VCS decorations and tab focus. |
| 2. Persistence and identity | The 10,325-line controller assembles history work repeatedly. Memory and JSON stores duplicate retention checks. Retired operations accumulate across clears. Pruning by age or count can resurrect pending work from a stale writer. | Give one owner the journal snapshot, clear policy and merge rules. Establish a safe retirement boundary. Test stale writers, pending work, failed writes, restarts and both stores. Keep the last-moment dirty remote revision check and explicit flush barriers. |
| 3. Editor and sync responsibilities | The 11,698-line rich editor owns dialogs alongside selection and input. The Notes repository owns both deadline arithmetic and I/O. Search and replacement duplicate isolate lifetime code despite different reuse needs. | Extract independent dialog and retry policy code. Separate worker lifetime from message formats while preserving session reuse and cancellation. Verify with editor, worker and account-generation tests. |
| 4. Shared orchestration and failures | AI provider discovery, selection and failure handling are repeated. Recent navigation does synchronous disk checks. Move and comparison views expose raw exceptions. A Flutter localization adapter introduces an app dependency into core. | Consolidate selection, use asynchronous checks with navigation lifetime guards, present localized errors, and move presentation adapters out of core. Verify stale actions and localized feedback. |
| 5. Test and platform boundaries | Production providers select simulated history, recovery, timers and spelling paths using an environment variable. The 1,596-line GTK application also owns menu sessions and asset input. | Make test resources explicit at composition boundaries. Separate native channel ownership and teardown. Keep public channel contracts, native menu handling and application lifecycle behavior under test. |
| 6. Enforcement and verification | Several source tests depend on private helper spelling. Large smoke tests share expensive fixture setup. Local and CI test prerequisites differ. | Check dependency direction, prefer behavioral regressions for moved logic, document reproducible checks, and run analysis, full tests, native audits, shared tests and Linux launch verification. |

## Constraints and continuing review

- Move independent responsibilities before splitting mutable lifetimes. The workspace controller, Local History controller, WYSIWYG document controller and Notes repository coordinate multiple asynchronous operations. Further splits should expose their state transitions to tests first. Preserve generation, account and buffer identity checks throughout.
- Keep storage data compatible. Unknown journal owners and pending work require conservative handling. A clean close of a single window does not establish that every other writer has exited.
- Keep export, diagram rendering, image indexing, spelling and Writerside discovery isolated from UI rebuilding. Profile expensive conversions with representative projects. File counts and debug timings alone do not establish frame latency.
- Native and installed-package acceptance remain separate. Follow `docs/git-ui-acceptance.md` for artifact-specific requirements. No dependency upgrades or shared Git presentation changes are part of this work.
