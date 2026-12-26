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
