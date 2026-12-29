# Synchronization and conflicts

Edit a cached note when offline. Save writes on the device, then eligible
pending changes synchronize when the server is reachable. Use the synchronize button
in the Nextcloud Notes sidebar or **Sync notes** in Actions to request
synchronization. **Saved locally · sync
pending** means durable local work awaits the server. **Synced** means the
server acknowledged the work. Locked, reconnect-required, rejected and
conflict states need separate attention. The last server check and offline
availability are shown separately.

## Keep notes available offline

Choose **Make available offline** on a note, or use the Notes sidebar actions
to retain a whole category or account. This keeps supported managed media
available alongside the cached note text. A category requirement covers its
descendants. Check for missing attachments and use the offered pause, resume,
retry or remove requirement actions. External resources still need access to
their own server.

## Review conflicting or interrupted changes

1. Open the note’s **Compare** action and review the current local and server
   versions. If the server changes during review, review the new version before
   submitting your retained edit.
2. Choose **Keep Mine**, **Take remote**, or **Merge** as available. For
   metadata conflicts, review the title, category and favorite choices as well
   as the text.
3. If creation is uncertain, review the suggested server candidate before
   selecting **Use this server note**. To preserve the local work separately,
   use **Create a separate note**, where offered.

**Recovery** shows locally retained deleted notes and available revisions.
Use **New note from retained text** to create a new note. Server trash and
server revision history are outside this view. See
[Local History](../history/local-history.md) for on-device retention.
