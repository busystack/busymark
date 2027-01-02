# Compiled and installed application checks

Use the official SDK from [Linux development](linux-development.md), a
production Linux release bundle, and a disposable desktop with isolated profiles. Install test builds in a dedicated
machine or VM. The [Linux workflow](../../.github/workflows/flutter-linux.yml)
and [native acceptance workflow](../../.github/workflows/flutter-linux-native.yml)
own build, test and stress matrix configuration. Run commands from the
repository root.

## Archived standalone Git

The standalone release job extracts the shipping archive and clears the
development Git executable and helper overrides before launching BusyMark.
On an isolated X11 desktop, the Git check opens a disposable repository in the
Commit sidebar and stages an edited Markdown file through its context menu.
It checks the index and records the app's Git subprocesses to verify that
the version probe and staging use the executable inside the archive.
The `standalone-git-acceptance` CI artifact includes the execution trace,
application log, and JSON result. For a local run, install `strace`,
`gir1.2-atspi-2.0`, and `python3-pil`, then pass the extracted
BusyMark executable and an empty evidence directory to
`tools/standalone_git_smoke.py` under Xvfb and a private D-Bus session with
`GDK_BACKEND=x11`.

## Bookmarks

Use a private profile. Add bookmarks from Home Recent, Files, the document
tab menu, the editor, Outline, a Writerside Table of Contents topic and
Nextcloud Notes. Inspect the sidebar at narrow and ordinary widths, including
the default check, tooltips, keyboard focus and context menus. Use
Ctrl+Shift+F9 then M, Shift+Down, F2, single-click, drag and Ctrl+drop.
Cancel an addition after changing lists. Restart and verify list order,
default, expansion and the last successfully used list. Change the language
and verify only the factory name follows it. Check one accent-colored marker
for multiple destinations sharing a line. In light and dark themes, check
the gutter, tab and sidebar ribbons. Confirm a transparent background at
rest, a subtle rounded fill on hover, a stronger fill while pressed and a
keyboard focus outline on Tab. Check that the line numbers and text stay
aligned throughout. Put two bookmarks on the same destination and click
the shared indicator. Give the bookmarks and their lists long names with
shared prefixes. At increased text size, check that the popover wraps both
labels and the distinguishing suffixes are readable. Check keyboard scrolling
and activation through the last row, Escape and outside-click dismissal, and
verify focus returns to the indicator. Open details and verify long names,
descriptions and lists wrap, dates use local time, and the title bar closes
the dialog. Click Edit, move the pointer into Description, click the field
and cancel with Escape. Repeat and confirm pointer input remains available.
Select one bookmark and edit its name and list together. Verify that the next addition
still selects the last list used for creation. Right-click the marker and
remove just one bookmark. Check the Copy to List icon on the GTK submenu
and compare Copy File Name and Copy path with Files. Change the target to
a heading, then cancel a second target change. Verify the Source gutter,
Editor margin and Outline after editing, undoing and redoing. Verify
unchanged copied text and export.

Run `tools/bookmarks_native_acceptance.py BINARY NEW_OUTPUT --matrix` with
system Python on an isolated X11 display. Set `BUSYSTACK_NATIVE_RECEIPT`
to the sealed source and payload receipt for the installed standalone
binary. The driver uses the shared Writerside fixture, GTK menus, isolated
profiles, native captures and unchanged-repository and shutdown checks.
Search across workspaces and open a heading after inserting text above it.
Cancel a dirty workspace departure and verify that the original tab remains.

With the sidebar visible, remove a disposable target, replace a different
file at the same path and disconnect the fixture account. Check the status
indicators and explicit relocation. Review missing-item cleanup and verify
that inaccessible accounts and ambiguous anchors survive. Reopen the profile
and check the retained metadata before running the shutdown matrix.

## Native shutdown

`tools/application_close_smoke.py` checks the native exit status, durable clean
shutdown and verified descendant retirement. It identifies only the launched
application's window and records failed prerequisites and native exits.
`--expected-engine` accepts the actual official `libflutter_linux_gtk.so` and
verifies its mapped inode, device and bytes through retained descriptors.
Release CI requires a clean exit with the pinned SDK. Inspect the matrix
summary, individual case receipts and app logs. A timeout, forced termination
or expected failure cannot qualify the current release.

```sh
sdk=$(dirname "$(dirname "$(readlink -f "$(command -v flutter)")")")
engine="$sdk/bin/cache/artifacts/engine/linux-x64-release/libflutter_linux_gtk.so"
evidence=$(mktemp -d)
python3 tools/application_close_smoke.py \
  --output "$evidence/shipping-close" --cycles 3 --plain \
  --expected-engine "$engine" -- \
  build/linux/x64/release/bundle/busymark

flutter build linux --release -t tools/window_close_smoke.dart
python3 tools/application_close_smoke.py \
  --output "$evidence/document-close" --expected-engine "$engine" --cycles 1 --fresh-profile \
  --scenarios plain visualization pending-initialization \
    dirty-save dirty-discard dirty-cancel video \
  --video test/fixtures/media/close-testsrc.mp4 -- \
  build/linux/x64/release/bundle/busymark
flutter build linux --release -t lib/main.dart
```

The alternate entry point exercises the real application, editors and close
listener. It verifies Save/Discard/Cancel, saved-file reopening and rendered
content before closing. Frame callbacks confirm raster activity and video checks
require changing decoded frames. The pending-initialization case queues a real
render request in a harness that withholds readiness. It observes native
initialization before dispatching close and requires
`visualization-shutdown initPending=1` from the exiting process.

## Editor and navigation

The Save command and status regressions in `test/src/app_smoke_test.dart`
exercise the effective keymap, Main menu, Actions, destination authorization
and both Auto Save settings. The window-close cases hold the first publication
to verify that the same close attempt saves two untitled documents and that a
later edit to the second draft vetoes that attempt.

The `window-controls` scenario also tests Yaru maximize, restore, minimize, close
and titlebar dragging. It requires a window manager and the explicit
`--disposable-display` option because it injects pointer input.

Run the native focus, structural editing, selector, resource-menu and sidebar
probes when changing those paths. For selectors, execute the following against
a sealed production bundle as described below:

```sh
bundle=build/linux/x64/release/bundle
/usr/bin/python3 tools/view_selector_native_acceptance.py \
  "$bundle/busymark" "$evidence/view-selectors"
```

When changing list styling, compare Home Recent and Settings destinations
with Nautilus places, resource trees with the Nautilus file list, and Home
Create/Open with boxed controls in GNOME Settings. In light, dark and high
contrast, use pointer hover and press, Tab, arrows, and Enter. Leave a
resource selection in place while moving focus into content. Check Ctrl and
Shift selections where supported. Open a context menu with both pointer and
keyboard, dismiss it, and check focus after switching windows. Record native
captures of navigation fill, resource outlines, action outlines, and a row
whose embedded control has focus. See the
[list and focus design](linux-development.md#list-and-focus-design) for the
expected state of each category.

Check menu letters and disabled views, configured shortcuts,
focus restoration on dismissal, and document typing, Save and Undo. The
[widget diagnostic](../../tools/diagnostics/view_selector_dispatch_probe.dart)
can also be built as an alternate Flutter entry point. Run it on a disposable
display with an isolated `XDG_DATA_HOME` whose path contains `selector-dispatch`.
The `BUSYMARK_DEBUG_LOGGING=true` Dart define enables selector dispatch traces.
Use the native probe to qualify real GTK shortcut delivery, and retain
the widget regressions for Num Lock and unrelated held keys.

For focus restoration, build `tools/focus_restoration_smoke.dart` as the
alternate Linux entry point and follow the
[native probe instructions](../../tools/focus_restoration_native.py). Use a
short, fresh output path for each private GNOME desktop. Run `full` for
`editor`, `source`, `split` (Dual) and `table` on X11 and Wayland.
The probe checks that native typing returns to the original selection after
switching windows. On both backends, `full` requires Flutter to report
`hidden` after the minimize request and before restoration. X11 also requires
an unmapped window or the window manager's iconic state. If the compositor
leaves the restored window inactive, `actions.json` records reactivation
through the desktop switcher. The separate `minimize` scenario requires
a hidden lifecycle frame. A Wayland minimize request on Mutter can produce
only Flutter's `inactive` state. Record minimization as unverified when
`hidden` is absent. Run `alt-tab` separately to verify window switching and
restoration of the editor focus and selection.

## Installed payload and confinement

`--snap-instance busymark_close` tests an owned parallel instance in a disposable
machine through its ordinary strict launcher and enforced AppArmor label. Use
the normal systemd user-session bus. Standalone checks can use a private D-Bus
session. Keep WebKit sandboxing and ordinary graphics settings enabled.

Complete ordinary strict Snap product checks before enabling experimental
parallel installations. If the setting was changed after a snap ran, restart
the disposable machine to recreate the mount namespaces.
Verify the selected Snap checksum, embedded recipe and all payload files.
Install that exact artifact with `sudo snap install --dangerous "$package"`
in the disposable desktop. For both `spelling` and `visualization` under X11
and Wayland, run the product smoke check using a fresh result directory
inside the test user's Snap common data:

```sh
snap_evidence=$(mktemp -d ~/snap/busymark/common/qualification.XXXXXX)
/usr/bin/python3 tools/snap_product_smoke.py busymark visualization wayland \
  "$snap_evidence/visualization-wayland" --expected-engine "$engine"
```

The receipt binds the runner, `libapp.so` and mapped engine to the installed
instance, including snapd's path remapping. Preserve strict confinement and
the ordinary command chain. Run the workflow's installed media, runtime
resolution, credential namespace, portal and shutdown checks independently.
Inspect offline dictionary restart and actual visual and media output.
The codec probes verify eight audio and seven video fixtures across the
supported local container extensions and check the `appsrc` streaming handler.
The installed video probe creates a fresh GStreamer registry with the normal
command chain and fails on blacklisted plugins, loader errors or discovery
of the excluded inference plugins. Keep the in-app playback and transport
checks as separate acceptance gates.
The speech check closes Read Aloud with Escape through the Wayland compositor's
seat and uses the Close button on X11. It verifies dialog dismissal, temporary
audio cleanup, and natural application shutdown on both backends.

For desktop dependency changes, capture the four connected providers'
revisions, artifact sizes, and hashes. Compare the same release source and
SquashFS settings when attributing compressed savings to a staged fileset.
Check ELF dependencies of the retained payload and the Mesa vendor objects,
then use `LD_DEBUG=libs` and process maps from isolated installed launches to
verify the actual graphics library paths. Run X11 and Wayland on usable hardware
and with `LIBGL_ALWAYS_SOFTWARE=1`. Record the renderer on each backend and
check actual visualization and media output. Report any device or backend
that could only be exercised in software.

When changing desktop themes, compare the mounted exports to the packed
stylesheets, assets, icon indexes and caches. Exercise light, dark, each
supported Yaru accent, multiple scale factors and theme changes across
restarts. Observe native dialogs, menus, symbolic icons and headerbars with
the existing GNOME launch chain and an ordinary user profile.

The installed media probe seeds a pinned Piper pack in revision-specific
storage, disconnects the network plug, and exercises Piper narration and
cancellation through the application. It verifies the pack migrated to
`$SNAP_USER_COMMON` with its original checksums and that the original revision
can still read it. The spelling release probe explicitly installs a pinned
Hunspell pack into the profile and exercises it through Source and WYSIWYG.
Use a disposable profile and keep the resulting evidence with the artifact
identity. Run `test/src/resource_management_test.dart` for process-termination,
restart, corruption, migration and transfer-cancellation regressions.

## Process ownership checks

`tools/owned_processes.py` and `tools/run_owned_fixture.py` are also used by
History and browser regressions. Each supervisor owns a dedicated child tree;
PID/start-time checks and held descriptors prevent signalling reused or unrelated
processes. Incomplete observation or unresolved cleanup fails verification and
prevents another case. History fixtures compile once per test file before their
operation deadlines, preserving interprocess lock and cancellation checks.

```sh
python3 -m unittest tools/test_owned_processes.py \
  tools/test_application_close_smoke.py tools/test_run_owned_fixture.py \
  tools/test_official_flutter_workflow.py
```

These tooling tests require Clang and PyYAML in addition to system Python.
Automatic CI runs bounded native, X11/Wayland, dictionary/offline restart and
strict-Snap product checks. Hundred-close and debug/profile campaigns remain
explicitly selected release checks; see the existing workflows.

## BusyMark Git integration

Prepare fixture links from the committed dependency resolution, run the shared
suite and resolved audit self-tests, and exercise BusyMark's Git, localization,
editor and navigation integration:

Build the release bundle before running these tests. Set the Git executable and
helper to the corresponding bundled files:

```sh
bundle="$PWD/build/linux/x64/release/bundle"
export BUSYSTACK_GIT_EXECUTABLE="$bundle/libexec/git-runtime/bin/git"
export BUSYSTACK_GIT_HELPER_PATH="$bundle/libexec/busymark/busystack-git-helper"
flutter pub get --enforce-lockfile
python3 tools/prepare_git_test_support.py
(cd tools/git_ui_audit && dart pub get --enforce-lockfile)
tools/check_git_presentation.sh --shared-suite
flutter test --no-pub test/src/git test/src/app_smoke_test.dart \
  test/src/localization_audit_test.dart
```

Follow the [workflow's audit and shared-suite commands](../../.github/workflows/flutter-linux.yml)
with the resolved runtime available. Use its localization generator and exact
relative import configuration when changing the host adapter. Include the
adversarial native receipt, audit and full-corpus tests.

Capture and seal a production build as the workflow does. Run the native
Git smoke matrix with that bundle and Flutter SDK on PATH:

```sh
bundle=build/linux/x64/release/bundle
python3 tools/git_native_build_receipt.py capture "$bundle/../git-native-source.json"
flutter build linux --release --no-pub
python3 tools/git_native_build_receipt.py seal "$bundle/../git-native-source.json" "$bundle/busymark"
/usr/bin/python3 tools/git_native_smoke.py "$bundle/busymark" "$evidence/git-native"
/usr/bin/python3 tools/git_log_navigation_native_smoke.py "$bundle/busymark" "$evidence/git-log"
/usr/bin/python3 tools/git_sidebar_discovery_native.py "$bundle/busymark" "$evidence/git-discovery"
```

Use disposable Markdown and Writerside workspaces to verify attachment at the
canonical worktree root, the exclusive untrusted Commit notice and restricted
inspection. Exercise Commit, Git Log, file history, and independent comparison
tabs alongside authoring and Local History tabs. Check last-document close
with a surviving comparison, dirty Save/Discard/Cancel, draft ownership across
workspace changes, staged and working bytes, index isolation, and return to
the original document search and focus. Review localized layout, keyboard focus
and menus on the actual app. Check fixture status, refs, index and file bytes
before and after the scenario, allowing only the reviewed changes.

For a development Snap repack, use `tools/git_native_snap_receipt.py bind` to
bind the sealed Flutter bundle, complete staged tree and packed SquashFS.
Use its `installed` command to verify the matching installed mount and produce
the receipt for `BUSYSTACK_NATIVE_RECEIPT`. Run installed discovery with
`--installed` and use the session wrapper for native captures:

```sh
BUSYSTACK_NATIVE_RECEIPT="$installed_receipt" \
  /usr/bin/python3 tools/git_native_snap_session.py \
  /snap/busymark/current/busymark "$evidence/git-installed" "$fixture"
```

Use a disposable Git fixture visible inside confinement and run the capture
driver against its own repository. The installed receipt must name the same
installed binary and sealed payload used by the driver. The normal desktop session
launches the Snap, then the harness uses a private profile and session bus for
the application. Verify the actual executable, enforced AppArmor profile,
official mapped engine, installed payload and natural exit. Inspect real
captures and restrict accessibility observation to the owned app. Testing the
companion signed, network and credential scenarios requires isolated test
identities and normal policy. Preserve each platform's results independently.
See the [SSH-agent access limits](../user/getting-started/snap-confinement.md#git-credentials-and-signing).
Verify system-keyring persistence across restart when qualifying credential
helpers. A successful helper exit alone cannot establish persistence.

### Full test corpus and release evidence

Discover all Flutter test files and run complete files in bounded batches for
qualification. Include the native GTK conditional case on an owned Xvfb. For a
local development Snap, `--test-corpus-receipt FILE` on the packaging helper
accepts a completed corpus only after it checks current inputs, imported
fixtures, exact unfiltered invocations, zero skipped or failed cases and log
hashes. The helper still runs analysis and cannot combine the receipt with
`--skip-tests`. Run affected audit and adversarial tests after tooling changes.

Retain source and resolved release revisions, artifact checksums, build and
installed-payload receipts, complete test logs, native observations and
failure evidence with CI or the release under qualification. Keep local
evidence outside maintained documentation. The installed artifact, native
shutdown, compositor, and confinement gates remain independent.

Run Wayland lifecycle checks independently of X11, including multiple Flutter
engines when the release path exercises them. Retain the result of the
independent SDK reproduction and run unaffected tail checks after a failure.
Use the official engine and normal disposal. Relevant upstream tracking includes
the [Wayland multi-engine fix](https://github.com/flutter/flutter/issues/194399)
and [Linux exit crash](https://github.com/flutter/flutter/issues/189379).
