# Attachments and transfer

## Attachments

Use **Add attachment…** in a note’s menu or properties to attach a file up
to 100 MiB. BusyMark shows pending uploads, available local copies and
attachment failures. Cached supported recordings and images can play or
display offline. Review deletion before confirming it. Managed attachment
deletion requires Notes 6.1.0 or later. A retry after an uncertain upload can
create another server attachment, so check the reported state first.

## Save a local copy or export a collection

Choose **Save local copy…** for standalone Markdown and available companion
attachments. For a collection, choose **Export Category…** or **Export All
Notes…** in the Notes sidebar actions. A category export includes descendants.
Save pending editor changes in scope first.

Collection export writes a new directory containing Markdown, available media,
and a `busymark-notes.json` manifest that preserves note metadata. Review the
reported omissions for unavailable resources. Exporting a conflict captures the
local version and leaves it available for review in the account.

## Import

Choose **Import notes** in the Notes sidebar actions and select a Markdown
file, a folder or a BusyMark Notes export. Review categories, detected media,
omissions and collisions, then confirm. Imported items become new notes.
After interruption, choose **Resume interrupted import** to continue the
same import, or **Start a new import** to create a separate set.

For publication formats, see [Export](../export/README.md). For links between
notes, see [Portable Nextcloud note links](../editing/references-and-links.md#portable-nextcloud-note-links).
