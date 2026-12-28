# Linux development with official Flutter

Use the official Flutter 3.50.4 SDK with Dart 3.14.4, as pinned in
`pubspec.yaml`, on `PATH`. The framework revision is
`fd84ba6db81a704a5cc59ea539c3ecc244c930b3` and the engine revision is
`9cd60c2018612c4602571f959abc20236181c996`.
The Flutter pin selects the bundled Dart toolchain. The minimum Dart constraint
in `pubspec.yaml` preserves BusyMark's Dart 3.12 language version.
BusyMark does not build or select a custom engine or GTK runtime.

Linux startup defaults `GDK_BACKEND` to `x11,wayland` when the caller has not
set it. GTK uses X11 or XWayland first and falls back to native Wayland when
the X server cannot be reached. Before GTK initializes, BusyMark checks the
display selected by GTK's `--display` option or `DISPLAY`. A reachable X11
display sets `GDK_RENDERING=image` unless the caller already set
`GDK_RENDERING`. A Wayland-first launch keeps GTK's normal rendering mode.

The Snap desktop command runs `bin/busymark-launch` after the GNOME command
chain. This launcher clears the chain's `GDK_BACKEND` so the Snap app default
`x11,wayland` reaches BusyMark's startup check. The runner controls the default
`GDK_RENDERING` choice. To test native Wayland explicitly, set the override
inside the confined shell and run the installed executable directly:

```sh
snap run --shell busymark -c '
  export GDK_BACKEND=wayland
  exec "$SNAP/busymark" "$@"
' busymark /path/to/document.md
```

This applies to installed-Snap probes too. An environment assignment before
`snap run busymark` is reset by the normal desktop launcher.

```sh
flutter pub get --enforce-lockfile
flutter run -d linux
flutter run -d linux --profile
flutter run -d linux --release
flutter build linux --debug
flutter build linux --profile
flutter build linux --release
flutter analyze
flutter test
```

In Android Studio, open the repository root, configure the official Flutter SDK
pinned above, select the shared **BusyMark (Linux)** run configuration, and select
the **Linux (desktop)** device. The configuration runs `lib/main.dart` with
`--device-id=linux`. BusyMark has no Android application module; Android entries
in Flutter's transitive plugin dependencies do not add an Android target.

The Linux build needs Node.js 22 or newer with npm to bundle the offline
visualization engines. If Android Studio's PATH lacks a supported version, the
build checks the installed nvm default. Set the default to your installed
version with `nvm alias default <version>`.

If Flutter imports produce many missing-type errors after using a temporary SDK,
run `flutter pub get --enforce-lockfile` with the configured SDK, then reload the
project so the IDE refreshes its package roots. Generated `.dart_tool` and IDE
package metadata can otherwise retain paths to an SDK that has been removed.

Ubuntu 26.04 amd64 is the primary build and acceptance environment.
CI selects the same official Flutter version. Snapcraft downloads the checksum-pinned
SDK and packages its unmodified release engine. Follow the README's clean
Snapcraft procedure in a disposable supported environment; do not replace an
installed application for acceptance. The local scaffold repack helper is not
release or confinement validation. Strict-Snap checks use the normal systemd
user-session bus for launcher cgroup tracking, not a private D-Bus session.
Standalone smoke checks use disposable D-Bus sessions to retire desktop helpers.

`Flutter Linux` automatically runs bounded GTK/WebKit, compiled visualization/PDF,
dictionary installation/offline restart, Wayland and strict-Snap build/install
checks for PRs and pushes to `main` and `release/v0.9.0`. A push to the
release branch also runs the full `Linux native acceptance` stress campaign
for the exact pushed commit. The workflow can be dispatched with stress
enabled for hundred-close, compiled document/media and debug/profile campaigns.
See [compiled application checks](application-smoke-tests.md).
A widget-suite pass does not validate the GTK embedder.

Yaru uses the unmodified dependencies in `pubspec.lock` through Flutter's
generated plugin build. No local plugin source preparation is required.
Compiled window, document and media checks exercise the actual application;
the native runners report PASS, XFAIL and FAIL separately.

The v0.7.4 release investigation reproduced
`g_mutex_clear() called on uninitialised or locked mutex` on the official
Flutter 3.50.1 Linux release engine under X11. The debugger captured `SIGABRT`
from the engine's call to `g_mutex_clear()`. The mapped engine SHA-256 was
`8fc5c4ee6a20215f54c332c7b8910c482434247e451f24cfd7d3225f0a28066b`.
See the [related Linux shutdown report in Flutter issue #189379](https://github.com/flutter/flutter/issues/189379).

On Ubuntu 26.04.1, a disposable, animated Flutter debug application reproduced
the diagnostic in 5 of 30 X11 closes. It used the official 3.50.1 SDK and
unmodified `window_manager` 0.5.2 with the prevent-close and close sequence.
The official empty template closed normally in 30 X11 and 12 Wayland runs.
BusyMark also tried the public Flutter application exit API after its save and
resource guards. That experiment recorded 8 PASS and 4 `SIGSEGV` failures in
the shipping debug close probe, so the established close path was restored.
[Tagged OpenGL renderer](https://raw.githubusercontent.com/flutter/flutter/3.50.1/engine/src/flutter/shell/platform/linux/fl_view_renderer_opengl.cc) ·
[Flutter application exit API](https://api.flutter.dev/flutter/services/ServicesBinding/exitApplication.html)

Historical BusyMark Linux x64 artifacts can be checked locally with
`--xfail-flutter-3.50.1-shutdown` for that release engine. XFAIL requires a
verified BusyMark process, all scenario assertions, a normal close request,
a fresh durable clean-shutdown checkpoint, and the exact diagnostic in the
case's application log. The process must report SIGABRT with wait status
`-6`. Integrity, confinement where applicable, process observation, and
cleanup must all succeed without a timeout or forced termination. The receipt
preserves the exit status and sets `naturalExit` to false. The matrix continues,
including required document-reopen runs. Missing evidence, other signals, and
other diagnostics fail the gate.

CI runs the affected native shutdown cases with strict exit checks on
Flutter 3.50.4. The [Flutter 3.50 changelog](https://github.com/flutter/flutter/blob/3.50.4/CHANGELOG.md#flutter-350-changes)
lists Linux rendering and Wayland scaling fixes. The compiled BusyMark cases
are required to establish shutdown behavior. CI checks the version pin and
the exact engine hash. Any exception for a new engine requires separate
evidence and review.

Startup resolves the GTK accent or its portal fallback before building the UI,
using the existing readiness deadline. A valid GTK accent does not wait for the
portal. Saved preferences are read once before `runApp()` and handed to the
settings controller; failed reads use defaults without acknowledging them as a
persisted snapshot.
