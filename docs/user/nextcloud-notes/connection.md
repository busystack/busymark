# Connect Nextcloud Notes

BusyMark connects to one Nextcloud account at a time. Use an HTTPS server with
the Notes app enabled and Notes API 1.4 or a later 1.x version. BusyMark
supports Notes 6.0.x and 6.1.x. Deleting managed attachments requires Notes
6.1.0 or later.

1. Open **Settings → Nextcloud Notes**, or choose **Browse Notes** or **New
   Nextcloud Note** on the Home screen.
2. Enter the full **Server URL**, including any installation subpath.
3. Choose **Connect** and approve access in your browser.

The app password is stored in your desktop keyring. Unlock the keyring and
check [Snap access](../getting-started/snap-confinement.md#desktop-keyring)
if BusyMark cannot retrieve it. For a server with a private certificate
authority, install it in the operating system’s trust store.

Use **Reconnect** when the account needs authorization again. **Disconnect**
removes cached notes and pending local work for the account. Synchronize
or [save a local copy](attachments-and-transfer.md) of important work first.
If server revocation fails, revoke the app password in Nextcloud’s security
settings.

## Server Notes settings

The connected account can expose **Notes folder path** and **New-note file
suffix** under **Server Notes settings**. These affect other clients on
the same account. A path change leaves existing files in place. A suffix
change applies to new notes. Save or resolve pending note and attachment
work before changing the collection. Use **Reload Server Settings…** to
retrieve current settings if they changed elsewhere.
