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

### List and focus design

Choose the list style by what a row does. The shared first-party definitions are
in [BusyMark's design system](../../lib/src/app/busymark_design.dart).

| List or control | Use in BusyMark | Interaction on Linux |
| --- | --- | --- |
| Navigation | Home Recent, Settings destinations, Nextcloud Notes scopes and folders, and master/detail dialog navigation | Rounded padded rows use neutral fills. A destination can show the current selection while a different row shows stronger keyboard focus. Home Recent opens a resource and has no persistent selected row. |
| Resource and content lists or trees | Files, Bookmarks, note records, Outline, Writerside Table of Contents, Clipboard History, Local History, Search and References | Selection stays visible as focus moves. A keyboard outline identifies the row that owns focus or the cursor row when the collection owns focus. Existing range and multiple selection belong to the collection. Expandable group headings are actions within the collection. |
| Grouped actions | Home Create and Open, Settings actions, and dialog groups | Boxed rows use Yaru hover and press feedback. Activation leaves no selection. Keyboard focus outlines the action row or the embedded control receiving input. |
| Data tables | Document tables and editor grids | Keep column alignment and use the editor's cell, range and text focus behavior. |
| Form controls | Text fields, buttons, selectors, switches and checkboxes | Each control owns its editing or keyboard focus treatment. A layout-only row avoids adding a second outline. A row operating a single switch or checkbox can provide the focus target for that control. |

Commit changes, Git Log and the Git inspectors follow the resource and
column-view patterns implemented by the locked Git UI package. The package
also owns the focus styling for its controls.

The navigation fill follows the compact rounded geometry and neutral state
layers of GTK's navigation sidebar. BusyMark uses a fill for keyboard focus
on those rows, including in Home Recent by design. Ubuntu's Yaru GTK
stylesheet can also draw a focus outline on a navigation row. BusyMark
blends the rounded keyboard-focus fill toward Yaru's inverse surface
only as far as needed to distinguish it from a selected row and keep
the on-inverse-surface labels legible. This keeps the highlight closer
to the surrounding sidebar tone. The fill meets the 3:1
[non-text contrast benchmark](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html)
against sidebar and dialog backgrounds in light, dark and high contrast,
with at least 4.5:1 for row labels. Pointer selection
can retain input focus. Keyboard input reveals the focus indicator.
On window deactivation the keyboard cue is hidden while the current
selection remains visible. A record's open context menu has transient
feedback independent of selection.

Resource rows, grouped actions, and form controls use Yaru's outline
geometry. BusyMark supplies its neutral theme foreground at 65% opacity
for a visible keyboard outline and at full opacity in high contrast.
The default Yaru primary-colored border follows the desktop accent, and
Ubuntu orange falls below 3:1 against a selected light sidebar row.
The neutral outline meets that benchmark on BusyMark's selected
resource rows and keeps focus legible across desktop accent choices.

See [GTK list styles](https://docs.gtk.org/gtk4/section-list-widget.html),
[Libadwaita sidebar styles](https://gnome.pages.gitlab.gnome.org/libadwaita/doc/main/style-classes.html#sidebars),
[GNOME boxed lists](https://developer.gnome.org/hig/patterns/containers/boxed-lists.html),
[GNOME keyboard navigation](https://developer.gnome.org/hig/guidelines/keyboard.html),
and [Yaru list tiles](https://pub.dev/documentation/yaru/latest/yaru/YaruListTile-class.html).

Standalone Linux bundles use system GTK 3, libhandy, WebKitGTK 4.1, libsecret,
GStreamer, and the system desktop and keyring services. Install GStreamer
base, good, bad, ugly and libav plugins for codec coverage. The eSpeak NG
speech option uses the host's `espeak-ng` and `espeak-ng-data` packages.
The strict Snap includes the eSpeak NG CLI and voice data. Standalone bundles
that include Piper use Ubuntu's Python 3.14 and the application-local wheel set. Install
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
The `core26` base supplies the OS runtime. The GNOME extension mounts
`gnome-core26` for GTK, WebKitGTK and its subprocesses, image loaders and
GStreamer. It mounts `mesa-2604` for EGL, GLX, GBM, and hardware and software
drivers. The GPU wrapper exports the provider's driver and vendor lookup paths
before the GNOME launcher configures desktop libraries and resources.
`gtk-common-themes` exports GTK 3 themes, icons and sounds at the extension's
`data-dir` mount points. BusyMark supplies the official Flutter engine, its
private runtime tools, speech, media plugins, branding, notices and fonts.
Verify actual library resolution, icon loading and the official mapped
Flutter engine in the installed environment.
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
and the standalone archive uses the host's Python 3.14. The strict Snap
stages Python 3.14 and its standard library. Both packages ship Piper's
private wheel set, including its phonemizer, eSpeak NG data and Arabic and
Hebrew preprocessing models. The separate eSpeak NG provider uses its own
executable and voice data. Downloadable Piper voice packs are acquired through
the [resource store](#optional-resource-storage).

Measure speech runtime changes against the complete package payload. Include
the interpreter where shipped, all transitive wheels or shared libraries,
phonemizer data, preprocessing models and notices. Record externally supplied
libraries and runtime requirements separately. Compare whole archives using
the same compression settings as well as unpacked file totals.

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

[The Snap graphics payload policy](../../tools/snap_graphics_payload.py) removes
the Ubuntu LLVM 22 and Z3 files from the application part before staging.
GStreamer GL pulls `libgbm1`, which brings in Ubuntu Mesa, LLVM and Z3.
The extension removes the staged Mesa driver stack. Mesa loads its own
LLVM ABI from the graphics content mount, and the remaining application
libraries have no dependency on Ubuntu LLVM 22 or its Z3. Keep both the
manifest and installed loader checks when changing the provider or codec
packages. The manifest retains resolved build inputs and records shipped
packages separately.

The Snap retains Resolute's GTK 3 Yaru styles and icon themes. Shared themes
provide additional choices, while their Yaru series uses different styles,
asset layouts and icons and omits newer accents such as Warty Brown and
Yellow. Keep the packaged cache and Yaru inheritance chain, the GNOME SVG
loader, the application hicolor icon and the deterministic Noto PDF fonts.
Only replace a private theme when the connected provider supplies the
required styles, variants, icons and fallback behavior. Flutter's Yaru
dependency is resolved through the Dart lockfile.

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
scaffold for development. It applies the same media and graphics exclusions
to the copied payload and drops the scaffold's embedded build recipe and manifest.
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

## Optional resource storage

BusyMark bundles the Piper and Hunspell runtimes. Piper voice packs and
Hunspell dictionary packs are acquired through explicit Settings actions.
Catalog entries bind stable IDs to the source revision, file URLs, sizes,
SHA-256 digests, license and engine. Dictionary locale aliases resolve to one
pack. The adapters own engine validation and language selection. A future
recognition engine can use the same pack storage and transfer code with its own
catalog and validator.

Standalone installations use the platform application-support directory.
Strict Snap keeps voices in `$SNAP_USER_COMMON/speech/piper-voices` and
spelling packs in `$SNAP_USER_COMMON/spelling/dictionaries`. The dictionary
`downloaded` and `imported` subdirectories and schema-1 manifests remain
compatible. Personal and project word lists and language preferences retain
their existing storage. The first local lookup of a legacy Snap voice copies
and verifies the pack before adopting it. Missing Piper provenance is
written after the native engine loads the model and synthesizes a sample.
It records sizes and SHA-256 checksums for the model, configuration, and
model card. Older packs already in managed storage receive the same check.
The revision-specific source remains readable during rollback. A migration
marker prevents a later revision from resurrecting a removed pack. If a copy
fails, a compatible voice can still be used from the original path.

Transfers have inactivity and file deadlines, enforce HTTPS source policy, and
stream into a private staging directory on the destination filesystem. Each
pack passes integrity and engine checks before publication. Per-pack locks
serialize transfers and publication across running instances. Cancellation
ends the lock wait while the current holder finishes its transaction. The
spelling worker holds the pack lock while opening the affix and dictionary
files from the same captured revision. Replacement keeps
the prior directory under a hidden recovery name until the new directory has
been published. A reader restores the backup after an interrupted publication.
Removal first renames the complete pack out of the inventory. The next storage
mutation reclaims abandoned staging areas after the owning process exits.
Release packages contain catalog and license metadata. Installed byte counts
include pack metadata and reflect local files.
