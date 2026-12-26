# BusyMark architecture follow-up

Starting point `5c74be2`. The [previous inventory](architecture-plan.md) identified 35 directory pairs referring to each other and six areas of concentrated responsibility. Work from the public behavior inward. Keep Riverpod for state publication, existing disk and account formats, the pinned toolchain and shared Git presentation.

## Implementation plan

1. **Establish dependency direction.** Trace actual references. Keep startup and release checks at the composition boundary. Separate reusable view controls, document data and syntax contracts from the features that consume them. Give cross-feature adapters a home with their callers. Use the analyzer to reject new cycles and forbidden edges, including conditional imports. Exercise native ownership and existing source checks after moves.
2. **Reduce mutable coordination.** Separate monitor scheduling, path and buffer decisions from publication. Give Local History a dedicated owner for pending identity work. Use immutable inputs and explicit results. Retain the final generation, ownership and content checks at commit. Exercise out-of-order changes, close, Save As and crash recovery.
3. **Separate presentation.** Move Writerside review and rename UI into typed views. Pass callbacks and results across the boundary. Keep focus and dirty-buffer decisions in the host. Avoid rebuilding inactive content on unrelated changes. Check native navigation and zero, singular and plural usage messages.
4. **Isolate editing and sync policies.** Extract clipboard target validation and rich document operations from view state. Extract remote response decisions from Notes transport and storage. Keep selections, IME sessions, account generations and uncertain create acknowledgements intact. Verify stale operations and undo.
5. **Bound I/O.** Reconcile Linux watches by changed subtree when there is sufficient evidence. Preserve a full rebuild after ambiguous events. Keep expensive preparation asynchronous and reserve the publication path for checks that must be current. Verify listing counts and same-file ordering.
6. **Make regression boundaries sustainable.** Split application fixtures along behavior boundaries and retain the pre-change scenarios. Run analysis, the Flutter suite, shared and native tests and audits, and the real Linux app. Record the findings, measurements and limitations here.

Prefer plain immutable values and functions for policies. Use a stateful collaborator only where it owns a lifetime. Avoid compatibility proxies, duplicate stores and a second state management framework.

## Implementation record

| Concern | Ownership and regression boundary |
| --- | --- |
| Dependency cycles | Startup lives in `bootstrap`, release probes in `acceptance`, cross-feature presentation in `shell`. Reusable document, markup, publishing and text code sits below the features. Source and workspace replacement use a common text replacement service. The [graph test](../../test/src/dependency_graph_test.dart) parses imports, exports, parts and conditional targets. It checks both individual libraries and entire top-level modules. The generated locale classes are excluded from cycle detection. |
| Workspace lifetime | [FileEventQueue](../../lib/src/workspace/file_event_queue.dart) serializes watch transitions. Events retain their generation and place in the queue during a foreground write. [ReconciledFiles](../../lib/src/workspace/reconciled_files.dart) checks whether a completed refresh already covers the observed file endpoints. The controller owns publication and rejects obsolete workspace operations. |
| History recovery | [IdentityPromotionJournal](../../lib/src/local_history/identity_promotion_journal.dart) separates local retries from live external owners. It owns restoration, rebinding, epoch changes and retirement. An older completion must still own the pending operation after reading the store, including the read after a failed promotion. A legacy destination check streams at most the expected revision length plus one byte. |
| Writerside and the sidebar | [Topic review views](../../lib/src/shell/workspace/writerside_topic_review.dart) report explicit decisions and reuse the sidebar row controls. The host checks dirty documents and restores focus. A hidden Outline reuses the last tree so Search retains the focused row as a command origin. It detaches its viewport subscription and suspends keyboard focus and animations. English Safe Delete tests cover zero, one and multiple usages. |
| Editing and remote writes | The [selection model](../../lib/src/editor/wysiwyg/wysiwyg_selection.dart) orders block positions and checks clipboard and first-save targets. Writerside reference binding is separate. [Notes reconciliation](../../lib/src/nextcloud_notes/domain/note_reconciliation.dart) handles acknowledgements, creation adoption, newer local edits and read-only transitions. The repository retains transactions, attachment access and account lifetime checks. The transport rejects different note IDs in update responses and discards unrelated conflict bodies before the repository can adopt them. |
| Filesystem work | Linux startup enumerates the workspace once. Subsequent directory changes replace watches for the affected subtrees, including both sides of a rename. Root and out-of-scope events request a full scan. A real filesystem test counts listings and verifies writes through the moved and unaffected watches. [Markdown relocation](../../lib/src/workspace/markdown_save_relocation.dart) shares audio link planning between copies and Save As. It prepares existing references in a worker and maps selections and undo entries with the same edits. |
| Regression suite | [The smoke entry point](../../test/src/app_smoke_test.dart) registers 27 behavior groups and loads shared private fixtures as Dart library parts. The registration order, method-channel setup and single discovery entry point are preserved. There are 224 test declarations before and after the split, including parameterized registrations. |

### Measured structure and remaining tradeoffs

The first-party `lib/src` inventory has 428 Dart files across 34 top-level directories. The 35 mutually dependent directory pairs fell to zero. The graph check also rejects longer cycles. Ninety libraries changed location. There are no forwarding libraries at their former paths.

The workspace controller went from 10,172 to 9,775 lines and the Local History controller from 6,583 to 6,449. Both still own substantial mutable lifetimes. The shell still coordinates document actions and presentation across features. Further extractions should preserve the single publication point for each transaction. The same-file write queue remains local to the owning isolate. Background relocation workers receive strings and return computed edits, with no storage writes.

A watch start still checks that its root is a directory synchronously. Final alias and publication checks remain synchronous to avoid introducing a scheduling gap. If the first audio reference appears during a pending save, the new edit is rebased at publication. The scoped watch change limits filesystem enumeration. Filtering the existing watch table still costs CPU proportional to the number of registered directories. Native design ownership audits and some source-level UI checks remain alongside the behavioral suite.

### Linux editing measurement

[The profile entry point](../../tools/workspace_edit_profile.dart) creates 100 subdirectories of ten Markdown files each and one editable file. It opens the real application in Source view with the sidebar visible, disables automatic spelling and saving for the sample, and passes changes into the mounted Flutter editable text state. Each edit must reach the workspace by the end of the frame. The first ten edits warm up the editor and the remaining 40 are sampled at 80 ms intervals.

On the Linux profile build under Xvfb at 1600 × 1100 with software rendering, the median was 18.227 ms, the 95th percentile was 21.603 ms and the maximum was 23.316 ms. Other tests were running on this machine. The sample covers edit dispatch through the framework frame, excluding hardware, compositor and final raster latency. A single run provides a reference for future comparisons.

Run the probe from the repository with the pinned SDK and the normal Linux build prerequisites. Use a new private profile because the program changes preferences and leaves its fixture in the supplied temporary directory.

```sh
flutter build linux --profile --no-pub --target tools/workspace_edit_profile.dart
profile=$(mktemp -d)
mkdir -p "$profile"/{home,config,cache,data,state,tmp}
HOME="$profile/home" XDG_CONFIG_HOME="$profile/config" \
XDG_CACHE_HOME="$profile/cache" XDG_DATA_HOME="$profile/data" \
XDG_STATE_HOME="$profile/state" TMPDIR="$profile/tmp" \
BUSYMARK_EDIT_PROFILE=1 GDK_BACKEND=x11 LIBGL_ALWAYS_SOFTWARE=1 \
dbus-run-session -- xvfb-run -a -s '-screen 0 1600x1100x24' \
  build/linux/x64/profile/bundle/busymark
```

## Verification

- Flutter 3.50.1 and Dart 3.14.0 reported no analyzer issues. Formatting covered 429 changed first-party Dart files outside generated localization output. The project dependency locks did not change.
- The initial unfiltered application run passed 6,205 tests and failed three Outline and Search cases. Removing the focused Outline row invalidated Search's command context during a widget rebuild. The corrected view retains the row and reuses the tree while covered. All three cases passed individually. The regression test checks identity both on opening Search and after querying. The final complete smoke suite passed all 340 cases. Comparing the two standalone reports verified that all 340 scenario names and their order match the original suite.
- A separate rerun passed 834 tests covering the event queue, disk monitoring, save and history lifetimes, editor selection, Notes repository and API, and source and graph checks. That run included two new clipboard target tests and two new HTTP response tests that were absent from initial discovery. Counts overlap. Together the runs cover 6,212 distinct cases. There was no second unfiltered run after the focus correction.
- All 491 tests in the locked shared UI suite, both shared native GTK checks, six shortcut round trips and five rejection cases passed. The Git, design and sidebar audit tools passed their adversarial self-tests. All three resolved host audits passed again after the focus correction.
- The X11 Writerside harness ran 54 checks with accessibility active, including keyboard navigation, rename, usage review, template reuse and Safe Delete. The probe and harness ran before the final focus adjustment. The normal Linux entry point built and ran with disposable state and completed a hot restart after the adjustment.
- Xvfb emitted GTK menu trigger warnings and the desktop portal timed out connecting to the secret service. Tests used fixture storage. A live Nextcloud server, live keyring and Wayland were outside this run. The installed Snap reported v0.8.1 while the workspace is v0.8.2. This record does not qualify an installed application or a release artifact. See [native acceptance](../git-ui-acceptance.md) for the separate artifact checks.
