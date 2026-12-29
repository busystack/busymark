# Tabs and session restoration

Open documents appear as tabs. Click a tab to activate it or use Ctrl+Tab and
Ctrl+Shift+Tab to cycle through available tabs. Each document retains its own
editing state and [content view](sidebar-and-content-views.md#content-view).
The modified indicator marks unsaved edits.

Use a tab’s close button or **Close tab**. The context menu offers **Close
other tabs** and **Close all tabs** when applicable. Ctrl+W closes the current
tab. Ctrl+Shift+W closes all tabs. Closing or leaving documents can prompt you
to save or discard edits. Cancel returns to the workspace. Document tab
menus also offer **Copy path**, **Add Bookmark** and **Local History…** where
applicable. Git comparisons
and Local History views can occupy tabs alongside documents. Selecting a Git
comparison leaves open documents in place. If the last editing tab closes,
BusyMark can activate a surviving Git comparison.

## Startup and recovery

Turn on **Settings → History → Reopen previous workspace on startup** to
restore the workspace and document tabs from the previous clean session. It is
off by default. The [sidebar and content defaults](sidebar-and-content-views.md)
are retained regardless of this setting.

After interruption, BusyMark may recover unsaved text independently of clean
session restoration. Review recovered content and any disk change before
saving it. Follow **Retry** if BusyMark reports that recovery data could not
be stored. **Confirm before closing with unsaved changes** is on by default
and controls the prompt when closing the application. See
[Saving](../editing/saving.md) and [Local History](../history/local-history.md)
for other recovery options.
