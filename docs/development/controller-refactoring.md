# Workspace and Local History controller plan

The review starts at `ea3c3d4` with 9,775 lines in WorkspaceController's library and 6,443 in LocalHistoryController's. Existing callers rely on the Riverpod providers, overrideable commands, local history journal format and workspace publication order. Keep those contracts intact.

## Sequence and acceptance criteria

1. **Separate document preparation and validation scheduling.** Give a single coordinator ownership of bounded preparation, provenance and invalidation. Use one immutable input snapshot to compare the full set of sources independently of tab ordering. Keep manual validation ahead of coalesced automatic work. Reject obsolete work after navigation, disposal, disk changes and edits. Check real validation, tab and Writerside scenarios.
2. **Separate workspace transactions from the editor.** Move session buffer reconstruction and ordered recovery publication into storage collaborators. Keep ownership checks for live remote buffers at the caller. Move immutable close decisions and refresh reconciliation out of the notifier. Preserve recovery-before-session ordering, late edits, Save As publication, editor focus and document opening identity.
3. **Give history work a lifetime.** Encapsulate operation identity, per-buffer serialization, multi-buffer barriers, retries and cleanup. Failed work must release its queue and leave unrelated buffers free to progress. Keep durable checkpoint decisions inside the serialized operation. Test overlapping work, stale timers and owners from other sessions.
4. **Separate history policies.** Give path reconciliation a journal that owns pending operations, projected identities, conflicts and retirement. Separate retained-history search and capture failures from writes and state publication. Preserve stale-result suppression, clear epochs, warning priority, remapping and external ownership.
5. **Verify the boundaries.** Add focused tests against the extracted APIs plus dependency checks. Run the existing controller, session, validation, editor, navigation, native and localization regressions, static analysis, formatting and a Linux launch. Record the resulting ownership, measurements and limitations here.

Use ordinary Dart classes for stateful lifetimes and pure functions or immutable value objects for decisions. Dependencies flow from the notifier into the collaborators. Keep presentation and persistence formats stable. No extra state-management framework, forwarding libraries or controller fragments sharing private fields.

## Resulting ownership

| Responsibility | Owner | Boundary |
| --- | --- | --- |
| Parse admission and provenance | [DocumentPreparation](../../lib/src/workspace/document_preparation.dart) | Two background slots and the latest queued request. A manual validation can start immediately. Check all source identities and revisions, workspace, navigation and disk state before publication. |
| Derived content | [DocumentUpdateScheduler](../../lib/src/workspace/document_update_scheduler.dart) | Combine preview and outline requests while updates are running. Manual validation has one admission point, including failure cleanup. |
| Save and close | [DocumentAuthorizations](../../lib/src/workspace/document_authorizations.dart) and [DocumentSavePlan](../../lib/src/workspace/document_save_plan.dart) | Consent belongs to one opening. Derive the formatted payload, history entry and editor baseline from the same snapshot. Rebase intervening edits onto a moved Markdown destination. |
| Disk refresh | [WorkspaceRefreshPlan](../../lib/src/workspace/workspace_refresh_plan.dart) | Collect disk candidates once, drop stale candidates and reconcile with the surviving openings. The notifier makes one publication decision after a bounded retry. |
| Restore and persistence | [SessionBufferLoader](../../lib/src/workspace/session_buffer_loader.dart) and [WorkspaceCheckpoints](../../lib/src/workspace/workspace_session_checkpoint.dart) | Preserve tab order during bounded reads. Capture the history journal when a write is accepted. Publish recovery before the session. Keep recovery ownership per opening so a late write cannot claim a reopened tab. |
| Work ordering | [KeyedTaskQueue](../../lib/src/core/keyed_task_queue.dart) and [history barriers and timers](../../lib/src/local_history/history_work_queue.dart) | Workspace and history use separate queues with the same FIFO and error handling. History reserves all affected owners before a clear. Failed admission also releases reservations. |
| History durability | [HistoryJournalSnapshot](../../lib/src/local_history/history_journal_snapshot.dart) and [HistoryOperationOwner](../../lib/src/local_history/history_operation_owner.dart) | [HistoryJournalChanges](../../lib/src/local_history/history_journal_changes.dart) tracks mutations by revision. Live edits do not serialize unrelated drafts. Only a successful checkpoint acknowledges its captured revision. The session writer materializes a snapshot at write admission. The persisted owner token identifies the process and the controller lifetime. Save As reads its staged metadata using the operation ID. |
| Path changes | [HistoryPathJournal](../../lib/src/local_history/history_path_journal.dart) | Resolve projected identities and transitive prerequisites, then recheck membership after asynchronous writes. Clears preserve executing records and committed records awaiting acknowledgement. |
| Capture and browsing | [HistoryProtection](../../lib/src/local_history/local_history_state.dart), [HistoryCaptureFailures](../../lib/src/local_history/history_capture_failures.dart) and [retained search](../../lib/src/local_history/history_search.dart) | Preserve capture preconditions on reassignment. Clear warnings only for completed revisions. Bound search reads and stop on invalidation. |

The dependency test keeps scheduling, checkpoint, journal and search code independent of Riverpod and the controllers. The existing startup reconciler invokes Local History replay commands.

The controllers still coordinate multi-step workflows, including Save As, clear, editor publication and post-write recovery. Keep one owner for transaction completion and cancellation. In particular, a successful disk publication can be followed by a failed history write. Recovery must retain the published destination and unfinished journal work in that case.

## Editor and transaction boundaries

| Operation | Extracted responsibility | Responsibility that stays with the caller |
| --- | --- | --- |
| Writerside navigation | [TocTreeNavigation](../../lib/src/shell/workspace/writerside_toc_navigation_state.dart) owns instance choice, expansion, range selection and cut entries. It reuses visible rows while the instance and expansion are unchanged. [Tree lookups](../../lib/src/shell/workspace/writerside_toc_tree.dart) distinguish the projected row path from the authored XML path. | The screen owns focus, scrolling, preferences and commands. It checks the identity of the selected topic again after a dialog. |
| Copy and cut | [OrderedDocumentSelection](../../lib/src/editor/wysiwyg/wysiwyg_selection.dart) orders the endpoints. [WysiwygClipboardSelection](../../lib/src/editor/wysiwyg/wysiwyg_clipboard_selection.dart) uses the same ranges for text, rich content and deletion. [Media capture](../../lib/src/editor/wysiwyg/wysiwyg_clipboard_media.dart) reports whether the clipboard can retain the selection. | The editor checks the live input, document generation and target before deleting anything. A successful rich copy with incomplete media leaves the source intact. |
| Save As publication | [SaveAsPublication](../../lib/src/workspace/save_as_publication.dart) records disk publication before waiting for the history journal. It can fall back to the session store and reload the published file after a later failure. | The workspace controller authorizes the write, checks live destination ownership and publishes the new buffer. It cancels recovery only before publication. |
| Save As history | [SaveAsJournal](../../lib/src/local_history/save_as_journal.dart) owns local and external records, phase changes, retirement and narrowing after clears or policy changes. Only local work can execute. | The history controller settles owners and resolves document identities. It rechecks the journal after asynchronous work before installing detached captures. |

The [tree](../../test/src/writerside_toc_workspace_test.dart), [clipboard](../../test/src/wysiwyg_clipboard_selection_test.dart), [publication](../../test/src/save_as_publication_test.dart) and [journal](../../test/src/history_journal_changes_test.dart) tests exercise these boundaries separately from the full editor and controller suites.

## Regression coverage

The [workspace tests](../../test/src/workspace_coordination_test.dart), [queue and ownership tests](../../test/src/history_coordination_test.dart) and [path tests](../../test/src/history_path_journal_test.dart) add 17 cases. They exercise independent policies with controlled futures and memory stores. The integration suites continue to exercise real controllers, disk-backed history, editor navigation and session replay. The first-save cancellation fixture drains the reopened editor's opening checkpoint before its temporary directory is removed.

## Initial controller verification on Linux

- The unfiltered BusyMark Flutter suite passed all 6,229 tests. Static analysis reported no issues. Formatting checked all 34 changed Dart files.
- The pinned shared Git UI suite passed 491 tests. Both native GTK tests passed. The shared and host Git presentation, design and sidebar audits passed with their adversarial fixtures. Shortcut metadata passed six round trips and five safe rejections.
- The desktop history probe passed 41 Markdown and 14 Writerside checks using its two-second checkpoint timer. Its separate lock-contention and startup repair run passed 20 checks. The Writerside table of contents probe passed 54 native checks.
- The normal Linux debug entry point launched and hot-restarted under Xvfb. The disposable desktop sessions logged GTK, OpenGL frame, Secret Service and shutdown warnings. The probes exited successfully. These runs did not exercise a live Nextcloud account or qualify an installed package. The installed BusyMark Snap was v0.8.1 and the checkout was v0.8.2.
