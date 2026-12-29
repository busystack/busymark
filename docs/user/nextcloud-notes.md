# Nextcloud Notes

BusyMark connects to one Nextcloud account at a time. Use an HTTPS server with
the Notes app enabled and Notes API 1.4 or a later 1.x version. Notes 6.0.x and
6.1.x are supported baselines. Deleting managed attachments requires Notes
6.1.0 or later.

## Connect and open notes

1. On Home, choose **Browse Notes** or **New note**, or open **Settings →
   Nextcloud Notes**.
2. Enter the full HTTPS server address, including any installation subpath.
3. Choose **Connect** and approve access in your default browser.

BusyMark stores the app password in your desktop keyring. For Snap access, see
[Snap confinement](snap-confinement.md). If your server uses a private certificate
authority, install it in the operating system's trust store.

**Browse Notes** opens the workspace. **New note** creates and opens one note.
Reopen individual notes through Recent or Documents search. To reconnect or
disconnect, use **Settings → Nextcloud Notes**. Disconnecting removes cached
notes and pending local work for the account. Save a local copy or finish
synchronizing important changes first. If server revocation fails, revoke the
app password in Nextcloud's security settings.

## Organize and search

Use **All notes**, **Favorites**, **Uncategorized**, **Recovery** or a category.
Category views include descendants, and a new note inherits the selected
category. Use a note's context menu for title, category, favorite, deletion,
and **Save local copy**. Ctrl-click toggles selection, Shift-click extends a
range and Ctrl+A selects the displayed list. Review the selected titles before
applying a batch action. The result identifies which notes changed and which
need attention.

Use Ctrl+Shift+D to find titles and categories or Ctrl+Shift+F to search note
text throughout the account, including unsaved text in open notes. Search
combines terms with AND. Quote phrases or use `title:meeting` and
`category:"Work/Team"`. Ctrl+F searches and replaces within the active note.
See [Search and replace](search-and-replace.md) for search scopes.

## Work offline and resolve conflicts

Edit notes normally while offline. **Saved locally · sync pending** means
the edit is durable on your device and still awaits server acknowledgment.
**Make available offline** retains supported managed media for a note or a
category and its descendants. Check the offline status for missing media, and
cancel or retry as needed. External links and recordings still require a
connection. Offline availability and the time of the last server check are
separate from sync status.

If server and local versions diverge, review the comparison before choosing
one, merging content, or recovering as a separate note. An interrupted
creation can also require review. Choose the corresponding server note only
after verifying its content and identity. **Recovery** opens locally retained
deleted notes and available [Local History](history.md) revisions. Recovery
creates a new note. Server trash and server revision history are unavailable.

## Attachments, export and import

Attach files up to 100 MiB each. Cached recordings and images supported by
BusyMark can be used offline. **Save local copy** writes standalone Markdown
with companion attachments where available. HTML export can include managed
files, and PDF export can embed supported images and show attachment labels.

Export a category and its descendants or the entire account from the Notes
sidebar. Save pending editor changes in scope first. The export creates a new
folder of ordinary Markdown, companion media and a `busymark-notes.json`
manifest that preserves note metadata. Review reported omissions for missing
media and external resources. Exporting a conflict preserves the local version
and leaves the conflict available for review.

Import a Markdown file, a folder or a BusyMark Notes export. Review categories,
detected media, omissions and collisions before importing. Each import creates
new notes. If interrupted, choose **Resume interrupted import** to keep the
already imported items and continue with the rest, or **Start a new import**
to create a separate set.

Use the [References guide](references.md#portable-nextcloud-note-links) for
links that open the intended note on the server.
