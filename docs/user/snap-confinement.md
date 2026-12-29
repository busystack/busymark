# Snap confinement

BusyMark runs with strict Snap confinement. Open projects from ordinary
locations in your home directory. For mounted drives, connect the
`removable-media` interface and open the project from the mounted location:

```sh
sudo snap connect busymark:removable-media
```

Hidden files, paths outside the granted directories, and desktop service
sockets can be restricted. If an operation fails on a path the desktop can
open, check the Snap's connections with `snap connections busymark`.

## Desktop keyring

BusyMark uses the system keyring for AI and speech provider keys and for the
Nextcloud Notes app password. On a trusted installation, allow access to the
session's password manager:

```sh
sudo snap connect busymark:password-manager-service
```

Unlock your desktop keyring before adding, using or removing a stored key.
Piper voice data is installed separately in [Speech settings](speech.md).

## Git credentials and signing

When Git needs a commit author name or email, enter it in the identity form.
BusyMark saves it in the repository's configuration and keeps your draft so
you can review and commit it. The Snap's private home can limit access to
host-level Git settings.

Connect only the key access your configured Git workflow needs:

```sh
sudo snap connect busymark:ssh-keys
sudo snap connect busymark:gpg-keys
```

SSH with configured key files and HTTPS with an available credential helper
can work inside the Snap. The SSH interface grants file access. It does not
grant access to the host desktop's SSH-agent socket, including GNOME GCR.
The packaged GnuPG uses a confined agent and pinentry. External helpers,
custom transports, signing programs, hooks and diff tools remain subject to
confinement. [Snap SSH-agent interface discussion](https://forum.snapcraft.io/t/ssh-agent-plug-request/1250)
