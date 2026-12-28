# BusyMark

Workspace for Markdown documents, Nextcloud Notes, and Writerside projects for Linux.

[![busymark](https://snapcraft.io/busymark/badge.svg)](https://snapcraft.io/busymark)

<a href="https://snapcraft.io/busymark">
  <img
    src="https://snapcraft.io/en/dark/install.svg"
    alt="Get it from the Snap Store"
    width="182"
  />
</a>
<p align="center">
  <img src="docs/screenshots/busymark-split-view.png" alt="BusyMark Dual source and reading view" width="900">
</p>

See the [keyboard view selection guide](docs/keyboard-views.md) for selector letters, configurable bindings, and standard context menus.

## Features

* **Markdown editing** — Source, Editor, Reading, and Dual views with formatting tools, syntax highlighting, code folding, tables, images, links, code blocks, callouts, collapsible content, and document diagnostics.
* **Writerside projects** — Open and create Writerside-compatible projects; edit Markdown and XML topics; manage instances, tables of contents, reusable TOC libraries, and project structure.
* **Nextcloud Notes** — Connect to a Nextcloud server, create and edit notes offline, synchronize changes, search and filter notes, manage categories and favorites, and work with attachments.
* **References and links** — Incoming/outgoing references, document/topic/heading target chooser, reviewed local Markdown rename/move, and portable Nextcloud note URLs. See [reference workflows](docs/references.md).
* **Navigation and search** — Files, Topics, and Outline views, tabbed documents, Actions search, configurable keyboard shortcuts, document search and replace, reviewed replacement across local workspaces, and Markdown TOC generation.
* **Technical documentation** — Local rendering of Mermaid, PlantUML, D2, fenced OpenAPI specifications, and MathJax mathematical expressions.
* **PDF and HTML publishing** — Export Markdown documents and Writerside instances to configurable PDF or portable offline HTML, with controls for layout, typography, tables of contents, heading numbering, and HTML styling.
* **Git integration for local workspaces** — Review changes and diffs, stage and unstage files, commit, create and switch branches, fetch, pull, push, inspect file and project history, compare historical versions, and restore earlier file versions.
* **Clipboard and Local History** — Reuse source, rich-text, and image fragments during the current session; compare and restore persistent on-device document revisions independently of Git.
* **AI-assisted editing** — Optional Ollama, OpenAI, and Gemini integration with explicit edit scope and shared context, proposal review before changes are applied, and AI-assisted Git commit-message drafting.
* **Workspace reliability** — Detect files changed outside BusyMark, recover unsaved documents, restore previous workspace sessions, manage remote-image permissions, and protect Git operations behind workspace trust.

## Installation

Install BusyMark from the Snap Store:

```bash
sudo snap install busymark --beta
```

The Snap uses strict confinement. See [Snap confinement](docs/snap-confinement.md)
for filesystem and Git-integration details.

## Run from source

Ubuntu 26.04 LTS (amd64) is the primary Linux build and verification
environment. BusyMark uses Flutter 3.50.1 with its bundled Dart 3.14.0. Install the Linux
packages required by Flutter and BusyMark's CMake configuration:

```bash
sudo apt-get install -y \
  clang \
  cmake \
  curl \
  fonts-noto-core \
  fonts-noto-mono \
  libgtk-3-dev \
  libgstreamer1.0-dev \
  libhandy-1-dev \
  libsecret-1-dev \
  libcurl4-openssl-dev \
  libexpat1-dev \
  libssl-dev \
  libwebkit2gtk-4.1-dev \
  make \
  ninja-build \
  pkg-config \
  python3 \
  xz-utils
sudo apt-get install -y zlib1g-dev
```

Node.js 22 or newer with npm is also required to build the bundled web
components.

For desktop audio decoding and offline speech on Ubuntu 26.04, install the
runtime packages:

```bash
sudo apt-get install -y \
  gstreamer1.0-plugins-base gstreamer1.0-plugins-good \
  gstreamer1.0-plugins-bad gstreamer1.0-plugins-ugly gstreamer1.0-libav \
  espeak-ng python3.14
```

The Ubuntu 26.04 standalone bundle includes the Piper runtime and uses the
distribution's Python 3.14. A source build can stage the same locked runtime
with `bash tools/install_piper_runtime.sh build/linux/x64/release/bundle`
after installing `python3-venv` and building the release. The strict Snap
supplies its own Python interpreter and eSpeak NG packages. Select a voice
separately in BusyMark.

Prepare and run the application:

```bash
flutter pub get --enforce-lockfile
flutter run -d linux
```

Pass a Markdown file or documentation directory as a Dart entrypoint argument
to open it at startup:

```bash
flutter run -d linux --dart-entrypoint-args=/absolute/path/to/document.md
flutter run -d linux --dart-entrypoint-args=/absolute/path/to/documentation
```

Build and run the standard checks with:

```bash
flutter build linux --no-pub
python3 tools/prepare_git_test_support.py
(cd tools/git_ui_audit && dart pub get --enforce-lockfile)
flutter analyze --no-pub
flutter test --no-pub
```

The build assembles BusyMark's runtime components, including Git 2.56.0 and its
native editor/credential helper. Packaged users do not need separate Git, Typst,
Java, Node.js, Chromium, Dart or Flutter installations for those components.
Configured SSH/signing/credential tools use the packaging permissions described
in [Snap confinement](docs/snap-confinement.md).

Pub resolves the released `busystack_git` and `busystack_git_flutter` packages
to the commits in `pubspec.lock`. Linux CMake and the Git audit tools read
`.dart_tool/package_config.json` to find those packages. For offline resolution,
prepare the Pub cache online first, then run
`flutter pub get --offline --enforce-lockfile`.

To develop both libraries alongside BusyMark, create a local
`pubspec_overrides.yaml` at the repository root and adjust the paths to your
working trees:

```yaml
dependency_overrides:
  busystack_git:
    path: /path/to/busystack_git
  busystack_git_flutter:
    path: /path/to/busystack_git_flutter
```

Run `flutter pub get` and refresh the test fixture links with
`python3 tools/prepare_git_test_support.py` after changing the overrides.
Remove the file and restore the committed lockfile before release verification.

BusyMark owns workspace association, trust, all affected dirty-document checks,
navigation, preferences and optional AI message drafting. The shared packages
own Git semantics and specialized views; BusyMark has no BusyFiles daemon
dependency. Repository-wide staged contents remain visible when a workspace is
only a subfolder, and history snapshots open read-only.

Choose **Commit** from **Sidebar view** (Ctrl+Shift+F9, then C) for working changes and commit
messages. **Git Log** is a separate sidebar: its selected-commit button opens
the graph/history selector, with commit information above Changed files.
Click a staged, unstaged or historical file to open an ordinary comparison tab;
documents and other comparisons retain their own content and state.
Stage files, hunks or changed lines explicitly; commits use the repository's
real index. Repository actions
and branch/commit menus provide network review, conflict resolution, rebase,
stash, worktree, submodule and reflog tools. Trusting Git execution is separate
from opening a folder, and operations that replace files protect open drafts.
Commit message drafts keep their original repository when switching workspaces;
failed saves remain available for review during normal window close.

Rebase targets come from searchable branches/tags or the Git Log; the configured
upstream is shown explicitly and object IDs are handled internally. Replaced
plans and stale reference tips require a fresh review. Git views use BusyMark's
existing ARB catalogs in every supported locale. Regenerate the adapter with the
same configuration used by `.github/workflows/flutter-linux.yml`:

```sh
ui=$(python3 tools/package_root.py busystack_git_flutter)
python3 "$ui/tool/sync_host_localizations.py" \
  --arb lib/l10n/app_en.arb \
  --adapter lib/src/git/application/shared_git_localizations.dart \
  --class-name AppLocalizations \
  --import-uri ../../../l10n/generated/app_localizations.dart
flutter gen-l10n
```

CI adds `--check` to the generator command and requires the generated relative
import to match exactly.
`test/src/git/shared_git_localization_test.dart`
checks catalog coverage and named values without translating repository data.

Linux development and packaging use the official Flutter SDK version pinned in
`pubspec.yaml` (currently 3.50.1).
See [Linux development](docs/development/linux-engine.md) for build modes and
[compiled application checks](docs/development/application-smoke-tests.md) for
native and document regression commands. A successful widget suite or build
does not establish native release acceptance.

The CI workflow installs additional packages for headless X11/Wayland, browser,
PDF, and sandbox verification. Those packages are not required for an ordinary
local build; see [native acceptance](.github/workflows/flutter-linux-native.yml) when
reproducing release verification.

## Snap release and security builds

Release, security-refresh, and packaging-change artifacts must be built from
the current `snap/snapcraft.yaml` in a clean Ubuntu 26.04 amd64 Snapcraft build
environment using official Snapcraft 9.2 or newer with the core26 GNOME
extension. The authoritative build sequence is:

```bash
export SNAPCRAFT_BUILD_INFO=1
snapcraft --version
snap list snapcraft
snapcraft expand-extensions
snapcraft clean
snapcraft pack
sha256sum ./busymark_*.snap
```

Inspect and test the exact file emitted by `snapcraft pack`. A
failed build must not fall back to an older `.snap`. The `snap` job in
[native acceptance](.github/workflows/flutter-linux-native.yml) follows this route,
installs that selected artifact, and runs the strict-confinement smoke checks.
Build information embeds the original recipe for the workflow's identity check.
The standalone archive targets Ubuntu 26.04 amd64 with the GTK 3, WebKitGTK
4.1 and media runtime packages listed above. Its artifact includes the observed
ELF version requirements and dependency resolutions. See the [core26 build
notes](docs/development/core26.md) for runtime ownership and verification.

`tools/build_install_snap_local.sh` is intentionally different: it replaces
the Flutter payload in an installed Snap scaffold for quick development and
may retain that scaffold's Ubuntu libraries and bundled tools. Even with
`--no-install`, its output is not a dependency refresh and must not be used for
a release, a security update, or validation of `stage-packages` changes.
It selects Flutter from PATH; `BUSYMARK_FLUTTER_BIN` can select an executable
by command name or path. The selected SDK must match the pinned version.
The scaffold must declare the same base as the current recipe.

## Screenshots

<table>
  <tr>
    <td width="50%">
      <img src="docs/screenshots/busymark-split-view.png" alt="BusyMark Dual source and reading view">
      <br>
      <sub><b>Dual view</b> with Markdown source and rendered document.</sub>
    </td>
    <td width="50%">
      <img src="docs/screenshots/busymark-editor-view.png" alt="BusyMark editor view">
      <br>
      <sub><b>Editor view</b> with formatting tools and document navigation.</sub>
    </td>
  </tr>
  <tr>
    <td width="50%">
      <img src="docs/screenshots/busymark-preview-view.png" alt="BusyMark reading view">
      <br>
      <sub><b>Reading view</b> for rendered documentation.</sub>
    </td>
    <td width="50%">
      <b>Keyboard Shortcuts</b> in Settings
      <br>
      Find actions or record a combination, assign shortcuts, resolve conflicts,
      and restore defaults. <a href="docs/search-and-replace.md#keyboard-shortcut-settings">Shortcut guide</a>.
    </td>
  </tr>
  <tr>
    <td width="50%">
      <img src="docs/screenshots/busymark-mermaid-plantuml.png" alt="Mermaid and PlantUML diagrams rendered in BusyMark">
      <br>
      <sub><b>Mermaid and PlantUML</b> diagrams rendered directly in the document.</sub>
    </td>
    <td width="50%">
      <img src="docs/screenshots/busymark-d2.png" alt="D2 diagram rendered in BusyMark">
      <br>
      <sub><b>D2</b> diagram rendering.</sub>
    </td>
  </tr>
  <tr>
    <td width="50%">
      <img src="docs/screenshots/busymark-openapi.png" alt="OpenAPI documentation rendered in BusyMark">
      <br>
      <sub><b>OpenAPI</b> documentation rendering.</sub>
    </td>
    <td width="50%">
      <img src="docs/screenshots/busymark-writerside-toc.png" alt="Writerside table of contents in BusyMark">
      <br>
      <sub><b>Writerside</b> project and table-of-contents editing.</sub>
    </td>
  </tr>
</table>

## Documentation

The [documentation index](docs/README.md) lists user guides and the separate
developer notes.

## Markdown and Writerside

BusyMark opens Markdown files using `.md` and `.markdown` extensions and can work with ordinary documentation folders.

Writerside-compatible projects are recognized through `writerside.cfg` and the older `project.ihp` format. BusyMark supports Markdown and XML topics, Writerside instances, tables of contents, reusable content, project configuration, and other commonly used Writerside documentation features.

More information:

* [Writerside support and limitations](docs/writerside-support.md)
* [Writerside instances](docs/writerside-instances.md)
* [Writerside videos](docs/videos.md)
* [Admonitions](docs/admonitions.md)
* [Collapsible elements](docs/collapsible-elements.md)

## Nextcloud Notes

BusyMark can open a **Nextcloud Notes** workspace alongside its local Markdown and Writerside workflows. Notes stay associated with your Nextcloud account rather than a folder on your computer.

### Connect your account

1. Ensure the **Notes** app is enabled on your Nextcloud server.
2. On BusyMark’s welcome screen, choose **Browse Notes** or **New note** (both Nextcloud actions). You can also open **Settings → Nextcloud Notes**.
3. Enter the full **HTTPS** address of your Nextcloud server and click **Connect**.
4. Complete authorization in your default web browser. BusyMark verifies Notes compatibility and opens the note workspace.

Once connected, select **Browse Notes** on Welcome to reopen normal Notes navigation, or **New note** to create and open one note. Individual notes also reopen through Recent or Documents search. Use **Settings → Nextcloud Notes** to open it, reconnect, or disconnect the account. **One Nextcloud account can be connected at a time.**

### Work with notes

* **Create and edit:** Create notes from the Notes sidebar and edit them using the normal Markdown editor. Use each note’s menu to change its title, category, or favorite status, save a separate local copy, or delete the note.
* **Find and organize:** Use All notes, Favorites, Uncategorized, Recovery, or a category and its descendants. Sort by activity or title. Ctrl-click toggles selection, Shift-click selects a range, and Ctrl+A selects the current list; the selected-notes action reviews batch favorite/category changes and reports partial outcomes.
* **Sidebar search:** Ctrl+Shift+D searches Documents by titles/categories, including unopened cached notes; Ctrl+Shift+P searches Actions. Ctrl+F searches only the current note’s buffer, while Ctrl+Shift+F searches the active account. Notes search combines terms with AND and supports quoted phrases, `title:` / `category:` restrictions, snippets, and navigation to the match. Unsaved open text is included without forcing a save.
* **Work offline:** Edits and new notes are saved locally before synchronization and survive restart. **Make available offline** retains a note or category/subtree's supported managed media. Its status lists available/missing bytes and offers deliberate retry/cancellation. Offline availability, freshness, and acknowledged synchronization are separate states; external dependencies remain identified.
* **Review conflicts:** If a note changes on the server while you have local edits, BusyMark preserves the competing versions for review instead of silently overwriting one. The comparison workflow supports choosing a version, merging changes, or recovering content as a separate note. Ambiguous note-creation results also require explicit review.
* **Use attachments:** Add files to notes, view supported images and media, and include managed resources when exporting Markdown or HTML. PDF export includes supported images but does not embed arbitrary file attachments. New uploads are limited to **100 MiB per file**.
* **Export and import:** Keep per-note **Save local copy**, PDF, and offline HTML exports, or export a category/subtree or account as ordinary Markdown with companion media and a versioned metadata manifest. Dirty buffers must save first; missing media is listed explicitly. Import Markdown files/folders or these snapshots through a review of categories, media, and collisions. Imports create distinct notes and resume successful local items after interruption.
* **Recover:** Recovery lists retained deleted notes and available Local History revisions, previews their content/media availability, and recovers as a new note. It uses local retention settings; Nextcloud server trash/history is unavailable.

See the [Notes workspace guide](docs/development/nextcloud-notes.md#everyday-notes-workspace) for search syntax, offline requirements, recovery, and the portable snapshot format.

### Requirements and limitations

* BusyMark requires a server advertising **Nextcloud Notes API 1.4 or later in API major version 1**. Notes 6.0.x and 6.1.x are supported baselines. **Deleting attachments** requires Notes 6.1.0 or newer.
* Connections require HTTPS and certificates trusted by the operating system. Authentication uses Nextcloud’s browser-based Login Flow; the resulting app password is stored in the Linux keyring (libsecret), not in the notes database.

## Search and replace

BusyMark supports active-document replacement and reviewed workspace-wide
replacement for local workspaces. Nextcloud Notes supports replacement within
individual notes, but not workspace-wide replacement. See [Search and replace](docs/search-and-replace.md) for search
matching, scopes, preview behavior, and stale-result handling.

## Diagrams and mathematics

BusyMark renders Mermaid, PlantUML, D2, and fenced OpenAPI content locally. Mathematical expressions are rendered with the bundled MathJax environment.

See:

* [Offline visualizations](docs/visualizations.md)
* [Mathematical expressions](docs/math.md)

## Export

BusyMark can export the current Markdown document (including a Nextcloud note) or a Writerside instance to PDF and portable offline HTML.

PDF export supports configurable paper size, orientation, margins, typography, headers and footers, page numbering, table of contents, and heading numbering.

See:

* [PDF export settings](docs/pdf-export.md)
* [Writerside PDF export](docs/writerside-pdf-export.md)
* [HTML export](docs/html-export.md)

## AI editing

AI-assisted editing is optional and disabled by default.

BusyMark supports Ollama, OpenAI, and Google Gemini. Proposed edits are presented for review before changes are applied.

See [AI editing](docs/local-ai.md) for configuration, privacy, provider behavior, and security information.

## History and recovery

See [Clipboard History and Local History](docs/history.md) for collection scope,
limits, retention, restoration, exclusions, and how these tools differ from
undo, crash recovery, and Git. Implementation and verification details are in
[the history implementation notes](docs/development/history.md).

## Contributing

Issues and focused pull requests are welcome.

Changes should remain consistent with BusyMark's scope as a Linux desktop editor for Markdown, Writerside documentation, and Nextcloud Notes.

Keep temporary execution reports, test-run screenshots, agent session notes, and
acceptance diaries outside the repository; keep reusable tests, fixtures, tools,
and maintained documentation in it.

## License

BusyMark is licensed under the Apache License 2.0. See [LICENSE](LICENSE).

Licenses and notices for bundled third-party components are distributed with the application.
