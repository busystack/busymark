# Home Clipboard History verification

These checks use BusyMark 0.9.0 on Linux x64, the official Flutter 3.50.4
and Dart 3.14.4 SDKs, and the checked-in dependency resolution. The Home
implementation is in `2744c7c`. The follow-up in `4ae08bc` honors explicit
search focus requests when the header field is mounted again.

## Source and test inputs

Flutter analysis reported no issues. The full Flutter suite passed **6,319
tests in 285 files** with zero skipped cases. The Chromium-backed HTML
export file ran separately, followed by eight batches of complete files on
an owned X11 display. The unfiltered run in `batches/receipt.json` passed
`tools/verify_flutter_test_corpus.py`. Its input checks cover the source,
test files, resolved shared packages and output logs. An earlier single
invocation of the application tests stopped before completion and contributes
no results to this receipt.

The release build receipt in `final-release.json` covers 558 BusyMark
production files. The source digest is
`647275bdadf1b045fe874959e1d8f72f3236ee558ecfd38d9d3f05d7430fee8d`.
The locked revisions are `24467ba0911ae2dacf5004e8634ecc5bb5804d75` for
`busystack_git` and `e3d115018737ed689eb16f077a48f9b5c2c6a1d3` for
`busystack_git_flutter`. The official Linux x64 release engine SHA-256 is
`9f9c5d3be95c1a87b8cea862867022bcd09e278a6fafce263ffc52aeef205124`.

The shared Git UI suite passed 491 tests and two Linux native checks
(`shared-rerun.log`). The resolved Git presentation, design dependency and
sidebar audits and adversarial checks passed (`host-audits.log`). The
receipt checks passed 19 tests (`receipts.log`). The native clipboard
transport passed plain text, cross-process HTML and rich round trips
(`clipboard-native/`). Three normal release launches and shutdowns passed
with the mapped engine checked against the SDK (`final-close/summary.json`).
All 128 tooling tests for process ownership, native shutdown, Flutter CI,
Snap product checks and geometry passed (`native-self-tests.log`).

The five release selector cases covered plain and Git-backed Writerside
projects, an overridden shortcut map and ordinary folders with and without
Git (`selectors/matrix-result.json`). The default sidebar run passed with
all nine views, including Recent (`final-sidebar/matrix-result.json`).
It selected the fixture commit in the shared history dialog before checking
the Git Log header.

The editor selection driver passed 82 cases with real Linux clipboard data
(`editor2/selection/report.json`). The Markdown and Writerside history drivers
both passed with the visual probe's two-second timer. They verified external
HTML paste and reuse, filtered history and restoring an exact fragment.
The Markdown driver also recovered a deleted file in Editor and Reading
views (`editor2/markdown/markdown-report.json` and
`editor2/writerside/writerside-report.json`). The restored `lib/main.dart`
debug build completed a hot restart. Flutter logged Xvfb graphics warnings
and an implicit-view removal warning in some debug probes. The independent
release shutdown runs exited normally.

## Desktop observations

The checks used private X11 displays, temporary profiles, a private clipboard
and disposable documents. The local evidence directory is
`build/home-clipboard/`. Generated captures and fixture databases stay out of
version control.

| Interaction | Observed result | Local evidence |
| --- | --- | --- |
| Open Home, select Clipboard History and switch back | The native selector offers Recent and Clipboard History. The Create and Open sections stay in place with the default and reassigned shortcuts in light and dark themes. | `final-menus/` |
| View text and images | A 25,000-line record scrolled to its final marker. Escape returned to Home. An image opened in the image viewer. | `writerside/preview-end.png`, `native/image-view.png` |
| Toggle, extend, select all and right-click | The native menu used the selection. View and Copy were disabled for multiple records. Three text records opened in display order in one dirty untitled Markdown document. Closing showed the unsaved-changes dialog. | `writerside/range.png`, `writerside/ordered-untitled.png`, `native/multi.png` |
| Copy and remove | GTK read back the chosen text and image. Removing a range of other records left the clipboard image available. | `writerside/copy-back.png`, `writerside/remove-range.png` |
| Add to a recent Markdown file | End inserted the image and text after the body. Undo restored the previous text. Beginning inserted below the YAML block. Saving preserved the original body. | `native/multi-media.png`, `native/undo.png`, `writerside/beginning.md` |
| Create a Writerside topic or project | The Markdown topic kept its heading. The XML topic appeared under the selected parent and contained escaped text. The new project's first Markdown topic referenced a real image in the project's images directory. | `writerside/contents.json`, `writerside/created-project.png` |
| Add to a Writerside topic | Selecting a recent project and an XML topic placed the new paragraph before the old paragraph. The topic attributes and trailing seealso element survived. | `writerside/xml-beginning.png`, `writerside/contents.json` |
| Create and extend Nextcloud notes | Native menus selected the connected fixture account, created exactly one note and added text to another note. Undo restored the original. A disconnected profile opened account setup and could return to Home. | `final-notes/result.txt`, `final-notes/clipboard-note-picker-native.png` |
| Search from Home | Actions opened Search Clipboard History. A query matched text beyond the row preview. Enter revealed the record and a second Enter opened View. | `search8/welcome-clipboard-match.png`, `search8/welcome-clipboard-view.png` |

The initial Linux checks exposed a focus problem after keyboard traversal of
the category popup. The focused widget regression and the desktop search
probe repeat that sequence before invoking Clipboard History. The complete
probe passed, including reopening both same-named Recent documents, switching
accounts, the French layout, RTL presentation and thirty open/close cycles
(`search8/measurements.json`). The driver now runs Recent before the keymap
edits and checks that both files were recorded before searching. Earlier
attempts to open them after the keymap checks missed the first fixture. The Notes
fixture exercises the real local repository and editor with network
synchronization disabled. The Flutter suites also cover the Notes outbox,
attachments, connection cancellation and synchronization behavior.

## Reproduction

Run `tools/resource_menu_native_acceptance.py`,
`tools/view_selector_native_acceptance.py` and
`tools/sidebar_native_acceptance.py` with the release binary and separate
new output directories. Set `BUSYSTACK_NATIVE_RECEIPT` to the receipt captured
before and sealed after the release build. Use the system Python with GTK,
AT-SPI and Pillow. Build the alternate debug targets one at a time.
`tools/notes_interface_smoke.dart` takes a fresh output directory followed by
`--home-clipboard`. `tools/sidebar_search_smoke.dart` takes a fresh output
directory. Use private XDG paths and an isolated X11 display for both. See
[clipboard transport checks](history.md#clipboard-publication-and-ownership)
and [application shutdown checks](application-smoke-tests.md).

## Installed development Snap

The local packaging helper verified the full corpus and analysis again
with `--no-install`. The host's v0.8.1 installation was left in place.
The development Snap SHA-256 is
`86a0c429336c60620d6d97f58c86fdfec8aa7326e66d3ba254a6a929a8499cc4`.
`package-build.json` seals this build separately from `final-release.json`.
The runner, AOT application and engine match across the builds. The
packaging build includes `data/flutter_assets/kernel_blob.bin` and the
earlier bundle includes `lib/native_assets.json`. The packaging check uses
the exact packaging build for every file.

The full staged tree matched the packed SquashFS (`binding.json`). A
disposable Ubuntu 26.04.1 VM with parallel installations already enabled
installed v0.9.0 as `busymark_clipboard`. The VM checked the package hash,
all 40,640 mounted entries and all 1,473 bundle files against the binding
using the repository's tree and bundle checks on the parallel instance
mount `/snap/busymark_clipboard/x1` (`installed-files.json`).

An interrupted VM run left an unsaved untitled document. The next launch
restored its exact clipboard text and displayed the recovery notice. The
probe expected Home and invoked the editor's Paste actions on that restored
document, so its single-record comparison failed. The captures in
`clipboard-workflow3/` show the recovery notice, the editor menu and the
return to Home after discarding the disposable draft. This run is excluded
from the Home creation result.

The complete repeat started on Home and used the normal
`snap run busymark_clipboard` launcher and the VM's user session bus.
The captures in `clipboard-workflow4/` show Recent, the selector,
Clipboard History, the native menu, View, Create, the new untitled Markdown
document, the unsaved-changes dialog and Home again. After replacing the
system clipboard with unrelated text, selecting and copying the editor
contents returned exactly `Installed Clipboard History 4ae08bc`.
`clipboard-workflow4/result.json` records an exit code of zero, matching
executable and engine identities and the enforced
`snap.busymark_clipboard.busymark` label. The VM logged graphics and input
method warnings. The observed input, clipboard and shutdown checks passed.

Three additional launches through `tools/application_close_smoke.py`
with `--snap-instance busymark_clipboard` passed. Each process exited
normally under the enforced label with the official release engine mapped.
The following hashes identify the local receipts retained after the VM run.

| Receipt | SHA-256 |
| --- | --- |
| `batches/receipt.json` | `07583a5765dd02efe3d082273cea9bb48ac02b877b95ffb33f87fcc3d7350b2b` |
| `installed-files.json` | `a975732176021b7420b0e18a7e34ae1bdbbd65ad3af1d24848a953fb1cf73543` |
| `clipboard-workflow4/result.json` | `a520f5e504a3537a01923353b94ea5b7185bb2d0f201ef96f6864ff31654215d` |
| `clipboard-close/summary.json` | `6661ef85acb51d7fb76788f13ee5fbac4d988c8970733dae8f46bbed6cfe9201` |

## Scope

The checks used an offline Notes fixture and X11. Live Nextcloud and Wayland
were outside these runs. The development repack reuses the installed core26
scaffold. Clean Snapcraft release qualification and the separate cross-host
[Git UI acceptance campaign](../git-ui-acceptance.md) remain independent.

## Destination picker correction

Commit `096c353` replaces the Writerside topic picker's fixed-height
highlight with the shared BusyMark resource row. The picker displays the
topic title and file location, filters on either and scrolls by row as
selection moves. Both Clipboard History and the Writerside TOC use it.
The Home project, document and Notes pickers use the shared record row as
well. New-topic placement uses the names displayed in the TOC and includes
the parent names for nested targets.

Evidence for this correction is in `build/clipboard-picker/`. The focused
tests covered identical filenames in different directories, pointer
activation, keyboard selection on a long list at 200% text size, and Escape.
The Home integration tests exercised recent Markdown and Writerside
destinations and the Notes picker. The X11 release-app probe recorded the
project picker, topic list, keyboard scrolling and filtered rows in
`native/`. It saved an XML topic with escaped clipboard text before the
existing paragraph and preserved the trailing `seealso` element. The
application exited normally. The Android Studio Linux app hot-reloaded
the change.

The locked shared Git suite passed 491 tests and two native checks
(`shared-rerun.log`). The first shared invocation lacked the built Git
supervisor. The repeat used the bundled executable and supervisor.
BusyMark's resolved Git, design and sidebar audits passed
(`host-audits.log`). The source audit now checks the shared display label
helper and both callers while still checking that copy uses the raw label
(`4309a07`). The entire batch containing that audit was rerun. Earlier
passing batches were retained after checking their source and fixture
inputs and log hashes against the final inputs.

The nine-view native sidebar check passed (`sidebar/matrix-result.json`).
Light and dark resource menus passed with clean exits
(`resource-menus/light/receipt.json` and `dark-remapped/receipt.json`).
An earlier dark run finished its menu checks and exited with signal 15.
Its separate receipt remains in `resource-menus/dark/receipt.json`.

All five native view selector cases passed (`selectors/matrix-result.json`).
Static analysis was clean. The final receipt in
`batches-final/receipt.json` verifies 6,320 passing tests across all 285
files with zero skips. The corrected production digest is
`5857f4d95719aaf0a43f2e7a6fdc846517bb6ae36db073e402825a28bdcfcf6b`.

The development Snap qualified with SHA-256
`c24d2c28253749ba6cfb1f01adacfdd3e47c682ad3ddb5fd021836700208298a`.
The release and packaging bundles have identical hashes for all 1,473
files. The staged and packed trees match across all 40,640 entries in
`binding.json`.

The disposable Ubuntu 26.04.1 VM mounted the matching package at
`/snap/busymark_clipboard/x1` (`installed-files.json`). The installed
app opened the project and topic pickers, scrolled to the selected record,
filtered to the requested title and saved escaped text in the intended XML
topic. The existing paragraph and `seealso` element remained in place.
The app exited with code zero. The receipt verifies the installed executable,
mapped official engine and enforced Snap label. See the inspected captures
and `result.xml` in `clipboard-topic/`.

| Receipt | SHA-256 |
| --- | --- |
| `batches-final/receipt.json` | `144ee76e85b30cc42c228f384a6c77de07564e744bd8d4a3663aabdc986652a1` |
| `binding.json` | `75e1376fedff47960392f5c3cdde1f20477ce461575c2d613224eb01c84fa9b3` |
| `installed-files.json` | `8e625f6ceb52548fd6f58bf2fc8f0bfdd59e97ce60cbe0901af3a34d84fbf8b5` |
| `clipboard-topic/result.json` | `d829d638a1861c081e3354bfcf5a1310fdaeea1d2e271541f9e11d76b21389b1` |
