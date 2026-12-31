# Linux development and packaging

Ubuntu 26.04 LTS amd64 is BusyMark's build and native acceptance baseline.
Use the official Flutter release pinned in [pubspec.yaml](../../pubspec.yaml)
with its bundled Dart SDK. The manifest's Dart constraint sets the language
compatibility range. Use [pubspec.lock](../../pubspec.lock) for resolved versions.

## Build from source

Install the native build tools and headers on Ubuntu 26.04:

```sh
sudo apt-get update
sudo apt-get install binutils clang cmake curl git make ninja-build pkg-config python3 xz-utils \
  libgtk-3-dev libhandy-1-dev libsecret-1-dev libwebkit2gtk-4.1-dev \
  libgstreamer1.0-dev libcurl4-openssl-dev libexpat1-dev libssl-dev zlib1g-dev \
  fonts-noto-core fonts-noto-mono
```

Install Node.js 22 or newer with npm for the bundled web assets. The
[Linux CMake configuration](../../linux/CMakeLists.txt) can use the installed
nvm default when the IDE's PATH lacks a compatible Node.js. For Android Studio,
select the pinned Flutter SDK and the **BusyMark (Linux)** run configuration.

```sh
flutter pub get --enforce-lockfile
flutter run -d linux
flutter build linux --release --no-pub
```

Use `--debug` or `--profile` in place of `--release` for those build modes.
The Linux release bundle is at `build/linux/x64/release/bundle`. Open a file or
project at startup with `flutter run -d linux --dart-entrypoint-args="$path"`.
For offline dependency resolution, populate the Pub cache first and then use
`flutter pub get --offline --enforce-lockfile`.

CMake and the Git audit tools locate the locked Git releases through
`.dart_tool/package_config.json`. Temporary local dependency overrides are for
development only. Remove overrides and restore the committed resolution before
qualification. Use [application smoke tests](application-smoke-tests.md) for
native test setup and CI references.

The released busystack_git v0.1.2 builds Git 2.56.0 and uses GNU `objcopy`
and `readelf` to separate debug information. Keep symbol sidecars with
build evidence. The package includes Git's helpers, templates, license and
the BusyStack native process supervisor. BusyMark uses the bundle-relative
Git path for application operations. `BUSYSTACK_GIT_EXECUTABLE` explicitly
selects an executable for development and qualification.

## GTK and runtime ownership

The GTK 3 runner owns native windows, dialogs, desktop channels and shutdown.
GTK resolves the accent before UI startup and uses the portal fallback within
the startup deadline when necessary. The runner defaults to
`GDK_BACKEND=x11,wayland`, using X11 or XWayland first. When X11 is reachable
using `--display` or `DISPLAY`, it defaults `GDK_RENDERING` to `image`.
Explicit caller overrides are respected by the runner. Test Wayland directly
with `GDK_BACKEND=wayland` on a Wayland compositor.

Standalone Linux bundles use system GTK 3, libhandy, WebKitGTK 4.1, libsecret,
GStreamer, and the system desktop and keyring services. Install GStreamer
base, good, bad, ugly and libav plugins for codec coverage. Offline speech
uses the system eSpeak NG executable and data. Standalone bundles that include
Piper use Ubuntu's Python 3.14 and the application-local wheel set. Install
`python3-venv` and stage it in a source-built release as needed:

```sh
bash tools/install_piper_runtime.sh build/linux/x64/release/bundle
```

CMake assembles the released Git runtime and its native helper, bundled
renderers, Typst and D2, and uses the locked Flutter plugins. The installed
application needs no developer SDK, JVM, Node.js, or Chromium for these runtime
components. Chromium is used for separate export verification. The
[speech wheel lock](../../snap/speech-python/requirements-cp314-amd64.txt)
and the [Snap recipe](../../snap/snapcraft.yaml) own package and dependency pins.

## Standalone and Snap packages

Follow the standalone job in the [native acceptance workflow](../../.github/workflows/flutter-linux-native.yml)
to retain the complete bundle, licenses, payload receipt and ELF dependency
inventory. Install and check the resulting archive on the target distribution.
Other architectures, older standalone hosts and non-Linux targets have no
equivalent qualification here.

For release, security refresh or packaging changes, run a clean build from
the current recipe with official Snapcraft 9.2 or newer and the core26 GNOME
extension in a disposable Ubuntu 26.04 amd64 build environment. Record the
builder and content revisions and retain the embedded recipe and build manifest.

```sh
export SNAPCRAFT_BUILD_INFO=1
snapcraft --version
snapcraft expand-extensions
snapcraft clean
snapcraft pack
```

Hash and test the exact artifact emitted by the successful pack, including its
embedded source recipe. Use the CI Snap job for the LXD invocation and checks.
The base and GNOME/Mesa content snaps supply platform libraries, WebKit helpers
and graphics support. The app stages private runtime tools, speech, notices and
fonts as defined by the recipe. Keep explicit font packages and inspect
their payloads. Verify actual library resolution, private media plugins, icon
loading and the official mapped Flutter engine in the installed environment.
The packaged GnuPG configuration keeps agent sockets under the confined runtime
directory and uses the packaged pinentry. Keep Git’s configured credential
helpers and normal TLS and SSH host verification.

BusyMark's GTK audio host uses GStreamer `playbin` for local playback and
`appsrc` for direct HTTPS audio. WebKitGTK brokers local Writerside video files
to its sandboxed WebProcess, where GStreamer selects demuxers, parsers and
decoders. The GNOME content snap supplies GStreamer core, the base and good
plugins, and the plugin scanner. The app stages libav, bad and ugly for
decoders and parsers such as AAC, H.264 and MPEG-2. Keep Flite and Codec2 for
the linked FFmpeg libraries. The same audio host plays narration WAVs.
Piper synthesizes through the separately pinned ONNX Runtime 1.32.0 wheel
and eSpeak NG uses its executable and voice data.

[The Snap media payload policy](../../tools/snap_media_payload.py) excludes the
ONNX, TFLite, tensor decoder and analytics overlay plugins and their exclusive
Ubuntu libraries. Snapcraft applies it to the part install tree before staging.
The build manifest still records APT's resolved inputs. Its
`primed-stage-packages` list and the packed file listing describe the shipped
payload. Keep the Ubuntu copyright notices for retained packages, including
the shared GStreamer packages, and retain the speech wheel notices.
Check both inventories and rerun confined plugin discovery and media acceptance
after a change to the Ubuntu archive or content snap dependencies. The
standalone archive uses the host's GStreamer packages and already ships only
its private Piper inference runtime.

Keep Ubuntu Git available for building the Snap and resolving the locked
Git tags. The Snap ships the controlled distribution under
`libexec/git-runtime`. OpenSSH supplies SSH transport and SSH signing.
GnuPG and pinentry handle OpenPGP signing. Git's HTTPS helper links to
OpenSSL libcurl and uses the base's CA trust. The GNOME content snap supplies
libcurl and libsecret. Standalone bundles use the corresponding Ubuntu
runtime libraries and tools. The recipe, packed filesystem and installed
checks enforce this layout and exercise dependency resolution.
[Snapcraft GNOME extension](https://ubuntu.com/docs/snapcraft/9/reference/extensions/gnome-extension/)

`tools/build_install_snap_local.sh` can repack a matching installed Snap
scaffold for development. It applies the same media exclusions to the copied
payload and drops the scaffold's embedded build recipe and manifest.
Use a clean Snapcraft build to qualify a release or refresh staged dependencies.
Select the pinned SDK from PATH or set `BUSYMARK_FLUTTER_BIN`.

The strict Snap launch wrapper clears the command chain's backend choice so
the runner reaches its X11-first default. For an explicit Wayland installed
probe, set the override inside the confined shell after the command chain:

```sh
snap run --shell busymark -c '
  export GDK_BACKEND=wayland
  exec "$SNAP/busymark" "$@"
' busymark "$path"
```

See [Snap confinement](../user/getting-started/snap-confinement.md) for user-visible access
limits and [application smoke tests](application-smoke-tests.md) for installed
payload, backend, confinement and native shutdown gates.
