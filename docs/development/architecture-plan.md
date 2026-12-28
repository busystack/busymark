# BusyMark architecture review and implementation plan

The [follow-up plan and implementation record](architecture-follow-up.md) covers the changes after this inventory. File paths and measurements below describe the earlier revision.

Baseline `f77e3fa` on release/v0.8.2. This review covers the first-party Flutter application, GTK runner and their test boundaries. It excludes generated localizations and third-party internals. The inventory counts 407 Dart files under `lib/src`, 238,916 lines and 2,253 distinct internal import or export edges. The counts include checked-in schema data. The counts identify places to trace. The review measures success through observable behavior and enforced boundaries.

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

## Implementation record

| Area | New owner and evidence |
| --- | --- |
| Files and navigation | `WorkspaceFileTree` owns sorting, expansion, visible rows and lookup. The Files consumer selects identity, root, files, directories and active path. A projection test reuses the same rows across 100 edits. An application test reproduced a row rebuild before the subscription change and checks reuse across five edits. Search and Local History use narrower subscriptions. |
| Monitoring | `WorkspaceFileMonitor` reconciles external document parents separately from workspace watches. The Linux test counts two initial listings and zero additional listings across tab changes, external edits and private staging. Structural events still refresh directory watches. A stop supersedes a start waiting for old watches. |
| Storage | `workspace_session_checkpoint.dart` captures history intent before queuing. Buffer identities, recovery ownership and live remote revisions are resolved at publication. `withStateFileLock` serializes separate store instances for a normalized absolute path in the UI isolate, then acquires the process lock. `documentStateFile` propagates an unavailable support directory. Recovery and session writes share private atomic publication. |
| Local History | Version 2 JSON can include an optional Linux boot ID on a journal. A drained journal can discard retired IDs on a verified boot change. This assumes application state is local to one Linux installation. Missing or malformed evidence and pending work retain the IDs. The memory store keeps its retirement evidence for its lifetime. No time or size limit silently expires a stale writer's protection. |
| Editor | Image and table dialogs and image asset finalization are separate from selection handling. `SourceLineViewport` resolves the same geometry for the gutter, folded text and scroll reporting. Source and rich editors share paste shortcut selection, clipboard reads, stale checks and capture after insertion. Each editor still validates its own target and applies its own transaction. |
| Search | `CancellableMapWorker` owns one in-flight request and keeps exit and error notifications alive across sequential files. `cancellable_map_worker_test.dart` forces failure, exit and replacement during startup. Matching and replacement still encode different requests and prepare their own text. This revisits the lifetime decision in the earlier [simplification review](architecture-simplification.md). |
| Notes | `notes_write_policy.dart` owns retry intervals, server and client deadlines, and write eligibility. The repository rechecks eligibility immediately before dispatch. It retains account generations, database operations and mutation ordering. The coordinator owns timers. Regression cases cover account throttles, freshness, exhausted retries and stale acknowledgements. |
| Presentation | Settings and the workspace share dictionary size formatting, installation confirmation and recovery feedback. AI entry points share provider discovery and credential failure handling. Recent navigation rechecks file availability before discard and then checks live revisions. Move and comparison failures have messages in the 23 locale catalogs. Only debug logging receives failure type and stack. |
| Composition | Real providers have no `FLUTTER_TEST` branches. `test/support/workspace_providers.dart` supplies memory stores and timer defaults while preserving explicit overrides. The dependency test rejects feature imports from core and UI, I/O or application dependencies in the Notes domain. The diagnostic localization adapter now belongs to app presentation. |
| Platform | The GTK runner retains startup, shutdown and channel ownership. `native_menu_host.cc` handles menu lifetime and keyboard routing. `asset_input_host.cc` handles clipboard media and drops. The drag signal is scoped to the channel. Linux process start parsing has one owner. Notes keeps its strict handling of unreadable process state. |

### Structural results

The follow-up inventory counts 418 files, 238,697 lines and 2,290 local edges. New modules increase the number of explicit imports. The workspace screen still has 147 local dependencies. Core has no outbound first-party feature imports. The GTK application fell from 1,596 to 382 lines as channel implementations moved into their own compilation units.

A cross-file comparison under `lib/src` used 15 consecutive trimmed lines of more than four characters each, excluding line comments, with more than 350 characters per block. No identical blocks remained at that threshold. The comparison cannot detect semantically similar algorithms or short copies. Keep parser fallback defaults on `WritersideConfig.empty`, including the difference between a parser diagnostic and a module diagnostic.

### Where features still depend on one another

Grouping direct source references by the first directory under `lib/src` gives 35 pairs with traffic in both directions. A pair can involve several independent libraries. The [library graph test](../../test/src/dependency_graph_test.dart) checks actual cycles, conditional imports and the stricter core and Notes domain rules. The table lists each directory pair once. Counts in parentheses give distinct source-to-target file references in each direction, starting with the left column.

| Directory | Counterparts | Proposed boundary |
| --- | --- | --- |
| app | workspace (14/122), editor (3/73), search (2/25), export (2/18), nextcloud_notes (6/17), speech (4/11), references (1/10), local_history (1/9), ai (2/9), git (2/7), clipboard (1/5), spellcheck (1/3), platform (7/1) | Move reusable controls, localization access and glyphs into presentation libraries with no startup or routing dependencies. Keep application wiring in app. Check native focus, shortcuts and every locale. |
| workspace | nextcloud_notes (22/7), search (13/20), local_history (10/9), spellcheck (10/8), references (4/9), git (5/7), export (2/10), ai (7/1), comparison (3/1) | Supply immutable document identity, revision and source to operations. Return typed outcomes to the workspace for validation and publication. Keep the Git host adapter responsible for document lifetime. |
| editor | search (1/7), spellcheck (7/6) | Share source ranges and replacement inputs. Let editors own composing ranges, selections, transaction boundaries and undo. |
| nextcloud_notes | search (1/11), references (1/7), local_history (3/2) | Put navigation and history actions at the workspace boundary. Keep remote resource identity and account generations in Notes. Exercise offline edits, reconnect and account switches. |
| export | writerside (26/4), visualization (17/5), nextcloud_notes (5/1) | Keep format mappers and release probes outside source loaders. Pass already resolved media into renderers. Compare generated documents and offline resources against fixtures. |
| writerside | markdown (31/15), visualization (6/1) | Separate syntax and schema data from authoring commands. Pass diagram source resolution into the renderer. Check malformed input and source round trips. |
| visualization | math (3/5) | Separate web host lifetime from math and diagram request models. Verify cancellation and fallback output when a view closes. |
| comparison | local_history (1/1) | Keep the source comparison model independent of the view that opens a historical revision. Check selection and restore after tab changes. |
| clipboard | platform (1/1) | Keep clipboard payloads independent of the native channel and history controller. Exercise unsupported formats, delayed reads and paste target changes. |

## Remaining structural risks and next changes

| Priority | Current coupling | Next change and regression boundary |
| --- | --- | --- |
| High | `workspace_controller.dart` still coordinates 10,172 lines of document opening, monitoring, history, save, recovery and remote state. `local_history_controller.dart` combines 6,583 lines of lifecycle and journal operations. | Separate file event reconciliation from state publication first. Exercise rename, deletion, external change, Save As, close and undo with queued and out-of-order events. Move identity promotion behind a journal API only when stale owner and crash tests can run against it. |
| High | `workspace_screen.dart` still contains Writerside usage reviews, dialogs, sidebar actions and editor hosting. Whole-workspace subscriptions remain outside Files. | Extract the topic review widgets with typed results. Keep focus restoration, dismissal and unsaved-document authority at the workspace boundary. Add rebuild counts for inactive panels and measure input latency on large projects with a profile build. |
| High | The 11,027-line rich editor and 7,906-line document controller both participate in input, selection and history. Notes still combines attachment lifetimes, creation attempts and reconciliation in its repository. | Extract one operation at a time. Start with conversion of a selection into a clipboard target and classification of a remote response. Preserve IME ownership, document revisions, uncertain creation, account changes and exactly-once acknowledgement tests. |
| Medium | App composition and common UI coexist. Workspace and app import each other at the directory level. Markdown imports Writerside schema and editing adapters, while Writerside parses Markdown. Export and visualization are linked by release probes. | Keep the acyclic library check. Separate reusable presentation from routing and startup. Move shared markup contracts toward the document layer and test byte-preserving round trips for embedded XML. Keep release-only imports at the entry point when separating export probes. |
| Medium | One workspace monitor per root still traverses the tree on structural directory changes. Some file identity and Save As checks remain synchronous. The same-file write queue is isolate-local. | Measure event bursts and indexed directory changes before changing inotify registration. Keep install-before-list ordering, symlink exclusions and full recovery after a missed event. Move slow preparation away from UI dispatch while retaining final validation next to publication. Route new isolate writers through the existing owning isolate. |
| Medium | `app_smoke_test.dart` exceeds 26,000 lines. Some audits still rely on source text. | Split fixtures by behavior using the explicit provider helpers. Keep executable checks for lifecycle, navigation, typing and keyboard actions. Use resolved imports for dependency rules and retain the shared native audits. Compare discovered cases before and after splitting. |
| Low | The English Safe Delete dialog rendered “1 usages found.” The `topicUsagesCount` catalog entry interpolates a number into a fixed plural. | Review count messages for ICU plural rules, starting with the topic review dialog. Test zero, one and many in the generated locale classes. |

## Verification record

- Flutter analysis reported no issues. Formatting covered all 91 changed first-party Dart files outside generated localizations. The normal `lib/main.dart` Linux debug app opened with a disposable profile under Xvfb, completed a hot restart and exited successfully.
- The unfiltered Flutter run reported 6,197 passes and one failure. The Save As test tried to type after its fixture silently stopped waiting for the editor. The fix uses an explicit deadline and keeps real I/O ahead of frame pumping. A trial with frame pumping first failed the separate dictionary continuation assertion. That assertion and the Save As checks are unchanged.
- The final rerun of the complete `test/src/app_smoke_test.dart` file passed all 340 cases with exit status 0, including Save As and dictionary import. The combined runs cover 6,198 cases. There was no further unfiltered run after the fixture correction.
- The resolved workspace Git, design and sidebar audits passed, as did their adversarial self-tests. The locked shared UI suite passed 491 tests. Both shared GTK tests passed. The native shortcut metadata check passed six round trips and five rejection cases.
- The native X11 Writerside harness passed 54 checks with accessibility enabled, including two-level keyboard navigation in both directions, stale rename protection, template creation and reuse, and Safe Delete. The harness keeps one AT-SPI client connected across commands. A separate simulated screenshot failure preserved the original error in `result.json` and exited with status 1.
- The isolated desktop logged GTK menu trigger warnings and a secret service timeout. The final Writerside run had no GTK or ATK critical messages. This run used fixture storage and did not exercise a live keyring or Nextcloud server.
- The installed BusyMark Snap was v0.8.1. The checkout is v0.8.2. Installed package qualification, Wayland and release performance remain unverified for these changes. The shared packages and dependency locks were left at their existing revisions.

## Reproducing verification

Use the Flutter SDK pinned in `pubspec.yaml` with its bundled Dart SDK and locked packages. The [Linux workflow](../../.github/workflows/flutter-linux.yml) describes the bundled Git runtime, helper, D2, Typst and verified spelling fixture variables. Use a fresh temporary directory outside the checkout for test files. Set the native dialog display inside the Xvfb session.

```sh
flutter analyze --no-pub
xvfb-run -a -s '-screen 0 1600x1100x24' bash -c '
  export BUSYMARK_NATIVE_DIALOG_TEST_DISPLAY="$DISPLAY"
  flutter test --no-pub --reporter expanded --concurrency=3
'
```

Run the three resolved host audits under `tools/git_ui_audit` with and without `--self-test`. Follow [shared Git UI acceptance](../git-ui-acceptance.md) for the locked shared suite and native GTK tests. Use the [Writerside interaction harness](writerside-verification.md) with isolated profiles and restore the normal application entry point after a harness build.

## Constraints and continuing review

- Move independent responsibilities before splitting mutable lifetimes. The workspace controller, Local History controller, WYSIWYG document controller and Notes repository coordinate multiple asynchronous operations. Further splits should expose their state transitions to tests first. Preserve generation, account and buffer identity checks throughout.
- Keep storage data compatible. Unknown journal owners and pending work require conservative handling. A clean close of a single window does not establish that every other writer has exited.
- Keep export, diagram rendering, image indexing, spelling and Writerside discovery isolated from UI rebuilding. Profile expensive conversions with representative projects. File counts and debug timings alone do not establish frame latency.
- Native and installed-package acceptance remain separate. Follow `docs/git-ui-acceptance.md` for artifact-specific requirements. No dependency upgrades or shared Git presentation changes are part of this work.
