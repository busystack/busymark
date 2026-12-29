# BusyMark

BusyMark is a Linux workspace for Markdown documents, Nextcloud Notes, and
Writerside documentation projects. Edit formatted content or work directly in
source, with a reading view alongside it when you need one.

![Markdown source and rendered document side by side in BusyMark](docs/screenshots/busymark-split-view.png)

## Features

- Edit Markdown with Source, Editor, Reading, and Dual views, configurable
  shortcuts, document navigation, and reviewed search and replace.
- Organize [bookmarks](docs/user/search-and-replace.md#bookmarks) across
  workspaces and jump to a document, note, heading or saved position.
- Create and maintain Writerside Markdown and XML topics, instances, and
  tables of contents.
- Edit Nextcloud Notes offline, synchronize changes, and manage categories, favorites,
  and attachments.
- Review Git changes and history, stage changes, commit, and manage branches
  in a trusted local workspace.
- Reuse copied content through Clipboard History and compare or recover on-device
  document revisions through Local History.
- Render math, Mermaid, PlantUML, D2, and OpenAPI locally. Export Markdown and
  Writerside instances as PDF or portable HTML.
- Add playable audio, read documents aloud, and optionally review AI-generated
  Markdown edits or Git commit-message drafts.

![Writerside table of contents and an open topic](docs/screenshots/busymark-writerside-toc.png)

## Install on Linux

Install the amd64 package from the [Snap Store](https://snapcraft.io/busymark):

```sh
sudo snap install busymark --beta
```

See [Snap confinement](docs/user/snap-confinement.md) for file access and desktop
integration. Ubuntu 26.04 LTS amd64 is the build and verification baseline and
the target for standalone Linux bundles.

## Build from source

Install the pinned official Flutter SDK and the
[Linux build prerequisites](docs/development/linux-development.md#build-from-source).
Run from the repository root:

```sh
flutter pub get --enforce-lockfile
flutter run -d linux
```

## Documentation and license

- [User guides and developer documentation](docs/README.md)
- [Changelog](CHANGELOG.md)
- [Apache License 2.0](LICENSE)

The distribution includes licenses and notices for bundled third-party components.
