#!/usr/bin/python3
"""Verify a synthetic speech credential through strict Snap restarts and deletion."""

import argparse
from contextlib import contextmanager
import json
import os
from pathlib import Path
import re
import secrets
import shutil
import signal
import stat
import subprocess
import tempfile

from audio_desktop_smoke import DesktopApp, healthy_exit, run, until, validate_desktop, write_report
from owned_processes import identity, signal_owned
from speech_desktop_smoke import assert_offline


CREDENTIAL = 'busymark.speech.provider-key.elevenlabs'
OFFLINE = 'Model discovery failed: The provider is currently unavailable.'
_FIXTURE_STATE_VERSION = 1
_FIXTURE_UNITS = ('gnome-keyring-daemon.socket', 'gnome-keyring-daemon.service')


def service_owner():
    result = run('gdbus', 'call', '--session', '--dest', 'org.freedesktop.DBus',
                 '--object-path', '/org/freedesktop/DBus', '--method',
                 'org.freedesktop.DBus.GetConnectionUnixProcessID', 'org.freedesktop.secrets',
                 check=False)
    match = re.fullmatch(rb'\(uint32 (\d+),\)\n', result.stdout)
    return int(match[1]) if result.returncode == 0 and match else None


def stored_secret(vault_environment):
    observed = run('secret-tool', 'lookup', 'credential', CREDENTIAL, check=False, env=vault_environment)
    return observed.stdout.rstrip(b'\n') if observed.returncode == 0 else None


def verify_vault_link():
    links = run('snap', 'connections', 'busymark').stdout.decode().splitlines()
    if not any(line.split()[:3] == ['password-manager-service', 'busymark:password-manager-service',
                                     ':password-manager-service'] for line in links):
        raise RuntimeError('The installed Snap is missing its authorized password-manager connection')


@contextmanager
def vault_workspace():
    # Linux pathname sockets leave at most 107 bytes before the NUL. A long
    # report path can make GNOME Keyring fail to bind its control socket.
    runtime = Path(os.environ['XDG_RUNTIME_DIR']).resolve(strict=True)
    with tempfile.TemporaryDirectory(prefix='bm-vault-', dir=runtime) as temporary:
        root = Path(temporary)
        control = root / 'control'
        if len(os.fsencode(control / 'control')) > 107:
            raise RuntimeError('The disposable vault socket path exceeds the Linux pathname limit')
        control.mkdir(mode=0o700)
        yield root, control


def pause_empty_fixture_service(paused):
    owner = service_owner()
    if owner is None:
        return
    daemon = 'gnome-keyring-daemon.service'
    socket = 'gnome-keyring-daemon.socket'
    observed = run('systemctl', '--user', 'show', '--property=MainPID', '--value', daemon).stdout
    keyrings = Path(os.environ.get('XDG_DATA_HOME', Path.home() / '.local/share')) / 'keyrings'
    if observed.strip() != str(owner).encode() or (keyrings.exists() and any(keyrings.iterdir())):
        raise RuntimeError('The existing Secret Service is not an empty disposable GNOME fixture')
    for unit in (socket, daemon):
        if run('systemctl', '--user', 'is-active', '--quiet', unit, check=False).returncode == 0:
            paused.append(unit)
    run('systemctl', '--user', 'stop', socket, daemon)
    until(lambda: service_owner() is None, 5, 'The disposable desktop service did not release its bus name')


def _validated_fixture_units(units):
    if not isinstance(units, list) or len(units) > len(_FIXTURE_UNITS):
        raise RuntimeError('The held Secret Service fixture state is malformed')
    if any(not isinstance(unit, str) for unit in units) or len(set(units)) != len(units):
        raise RuntimeError('The held Secret Service fixture state is malformed')
    if any(unit not in _FIXTURE_UNITS for unit in units):
        raise RuntimeError('The held Secret Service fixture state is malformed')
    return units


def _fixture_state_parent(path):
    parent = path.parent
    try:
        metadata = parent.stat()
    except FileNotFoundError as error:
        raise RuntimeError('The held Secret Service fixture state directory is unavailable') from error
    if not stat.S_ISDIR(metadata.st_mode) or metadata.st_uid != os.geteuid() or metadata.st_mode & 0o077:
        raise RuntimeError('The held Secret Service fixture state directory is not private')
    return parent


def _read_fixture_state(path):
    _fixture_state_parent(path)
    try:
        metadata = path.lstat()
    except FileNotFoundError:
        raise
    if not stat.S_ISREG(metadata.st_mode) or metadata.st_uid != os.geteuid() or metadata.st_mode & 0o077:
        raise RuntimeError('The held Secret Service fixture state is not a private regular file')
    flags = os.O_RDONLY | getattr(os, 'O_NOFOLLOW', 0)
    descriptor = os.open(path, flags)
    try:
        opened = os.fstat(descriptor)
        if not stat.S_ISREG(opened.st_mode) or opened.st_uid != os.geteuid() or opened.st_mode & 0o077:
            raise RuntimeError('The held Secret Service fixture state is not a private regular file')
        with os.fdopen(descriptor, 'rb', closefd=False) as stream:
            payload = stream.read(4097)
    finally:
        os.close(descriptor)
    if len(payload) > 4096:
        raise RuntimeError('The held Secret Service fixture state is malformed')
    try:
        record = json.loads(payload)
    except (TypeError, ValueError) as error:
        raise RuntimeError('The held Secret Service fixture state is malformed') from error
    if not isinstance(record, dict) or set(record) != {'version', 'pausedUnits'}:
        raise RuntimeError('The held Secret Service fixture state is malformed')
    if record['version'] != _FIXTURE_STATE_VERSION:
        raise RuntimeError('The held Secret Service fixture state has an unsupported version')
    return _validated_fixture_units(record['pausedUnits'])


def _write_fixture_state(path, paused):
    _fixture_state_parent(path)
    units = _validated_fixture_units(list(paused))
    flags = os.O_WRONLY | os.O_CREAT | os.O_EXCL | getattr(os, 'O_NOFOLLOW', 0)
    try:
        descriptor = os.open(path, flags, 0o600)
    except FileExistsError as error:
        raise RuntimeError('The held Secret Service fixture state already exists') from error
    try:
        with os.fdopen(descriptor, 'w', encoding='utf-8', closefd=False) as stream:
            json.dump({'version': _FIXTURE_STATE_VERSION, 'pausedUnits': units}, stream)
            stream.write('\n')
            stream.flush()
    finally:
        os.close(descriptor)


def _restore_paused_fixture_service(paused):
    if not paused:
        return
    restored = run('systemctl', '--user', 'start', *paused, check=False)
    if restored.returncode != 0:
        raise RuntimeError('The disposable desktop Secret Service could not be restored')


def acquire_fixture_state(path):
    """Keep one verified empty desktop service paused across two vault probes.

    The ordinary desktop test invocation restores the service in its own
    finally block.  The X11 and Wayland probes need to share that one paused
    interval so their isolated Secret Services cannot inherit a newly-created
    user collection from one another.
    """
    try:
        _read_fixture_state(path)
    except FileNotFoundError:
        paused = []
        pause_empty_fixture_service(paused)
        try:
            _write_fixture_state(path, paused)
        except Exception:
            _restore_paused_fixture_service(paused)
            raise
        return True
    if service_owner() is not None:
        raise RuntimeError('The held disposable Secret Service unexpectedly reacquired its bus name')
    return False


def restore_fixture_state(path):
    """Restore the one service held by :func:`acquire_fixture_state`."""
    paused = _read_fixture_state(path)
    if service_owner() is not None:
        raise RuntimeError('Refusing to replace a Secret Service during fixture restoration')
    _restore_paused_fixture_service(paused)
    path.unlink()
    return paused


def open_speech(app, document):
    app.launch(document)
    if app.backend == 'wayland':
        app.focus_wayland_seat()
        app.menu('Settings')
    else:
        app.key('ctrl+alt+s')
    app.accessibility('click', 'Speech', role='button')


def enter_synthetic_key(app, token):
    for _ in range(30):
        if app.accessibility('focused', role='password text', seconds=0, optional=True):
            app.type(token)
            return
        app.key('Tab')
    raise RuntimeError('Keyboard navigation did not focus the obscured credential field')


def app_phase(args, root, document, service, phase, action):
    report = {'phase': phase}
    try:
        with DesktopApp(['snap', 'run', 'busymark'], root, args.sink, args.backend, True, report,
                        desktop_service=service.pid) as app:
            open_speech(app, document)
            action(app)
            report['actionsCompleted'] = True
            app.close()
    except Exception as error:
        report['error'] = repr(error)
    report['ok'] = healthy_exit(report) and report.get('actionsCompleted') is True
    return report


def exercise(args, root, document, keyring_directory, report):
    if service_owner() is not None:
        raise RuntimeError('Refusing to replace an existing Secret Service')
    token = secrets.token_hex(24)
    replacement = secrets.token_hex(24)
    with vault_workspace() as (temporary, control):
        environment = dict(os.environ, GNOME_KEYRING_CONTROL=str(control), XDG_DATA_HOME=str(temporary))
        with (root / 'keyring.log').open('wb') as log:
            service = subprocess.Popen(
                ['gnome-keyring-daemon', '--login', '--foreground', '--components=secrets',
                 '--control-directory', str(control)], env=environment, stdin=subprocess.PIPE,
                stdout=subprocess.DEVNULL, stderr=log)
        service_stamp = identity(service.pid)
        try:
            with service.stdin as unlock:
                unlock.write(secrets.token_hex(24).encode())
            until(lambda: (control / 'control').is_socket(), 15, 'Secret Service control socket is unavailable')
            run('gnome-keyring-daemon', '--start', '--components=secrets', '--control-directory',
                str(control), env=environment)
            until(lambda: service_owner() == service.pid, 15, 'Owned daemon did not acquire the normal user bus')
            if stored_secret(environment) is not None:
                raise RuntimeError('The disposable vault is not empty')
            report['fixtureReady'] = True
            encrypted = keyring_directory / 'default.keyring'

            def store(app):
                app.accessibility('wait', 'API key not configured')
                enter_synthetic_key(app, token)
                app.accessibility('click', 'Add API key', role='button')
                app.accessibility('wait', 'API key configured')
                if encrypted.is_file():
                    if encrypted.stat().st_mode & 0o777 != 0o600 or token.encode() in encrypted.read_bytes():
                        raise RuntimeError('Secret portal output is not protected')
                    report['storage'] = 'Secret portal encrypted file'
                elif stored_secret(environment) == token.encode():
                    report['storage'] = 'desktop Secret Service'
                else:
                    raise RuntimeError('Stored credential did not reach an observed secure backend')
                enter_synthetic_key(app, replacement)
                app.accessibility('click', 'Replace API key', role='button')
                app.accessibility('wait', 'API key saved in the system credential store.')
                app.accessibility('wait', 'API key configured')
                if report['storage'] == 'desktop Secret Service' and stored_secret(environment) != replacement.encode():
                    raise RuntimeError('The disposable credential was not replaced')
                report['replaced'] = True

            def restart_and_delete(app):
                app.accessibility('wait', 'API key configured')
                app.accessibility('click', 'Discover engines and voices', role='button')
                # With the network disconnected, this response proves that
                # the new process loaded the credential without a paid call.
                app.accessibility('wait', OFFLINE, seconds=20)
                if report['storage'] == 'desktop Secret Service' and stored_secret(environment) != replacement.encode():
                    raise RuntimeError('Credential changed between application launches')
                report['readAfterRestart'] = True
                app.accessibility('click', 'Remove API key', role='button')
                app.accessibility('wait', 'API key not configured')
                report['deleted'] = stored_secret(environment) is None
                if not report['deleted']:
                    raise RuntimeError('The isolated vault still contains the credential')

            stored = app_phase(args, root, document, service, 'store', store)
            report['launches'] = [stored]
            if stored.get('actionsCompleted') and not stored.get('unresolvedSurvivors'):
                report['launches'].append(app_phase(args, root, document, service, 'restart-delete', restart_and_delete))
            for file in [*keyring_directory.glob('*.keyring'), *root.glob('*.log'),
                         args.profile / 'settings.json']:
                if file.is_file():
                    content = file.read_bytes()
                    if any(candidate.encode() in content for candidate in (token, replacement)):
                        raise RuntimeError('The synthetic credential appeared in plaintext evidence')
            report['noPlaintext'] = True
        finally:
            if service_owner() == service.pid:
                run('secret-tool', 'clear', 'credential', CREDENTIAL, check=False, env=environment)
            if service.poll() is None and service_stamp is not None:
                report['keyringStop'] = signal_owned(service.pid, service_stamp, signal.SIGTERM)
                try:
                    service.wait(timeout=8)
                except subprocess.TimeoutExpired:
                    report['keyringForcedCleanup'] = signal_owned(service.pid, service_stamp, signal.SIGKILL)
                    service.wait(timeout=4)
            report['ownedKeyringExited'] = service.poll() is not None
            if keyring_directory.exists():
                shutil.rmtree(keyring_directory)
            report['privateVaultFilesRemoved'] = not keyring_directory.exists()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path)
    parser.add_argument('--profile', type=Path)
    parser.add_argument('--sink')
    parser.add_argument('--backend', choices=['x11', 'wayland'])
    parser.add_argument('--fixture-state', type=Path,
                        help='Hold the verified empty desktop fixture for a paired probe')
    parser.add_argument('--restore-fixture-state', type=Path,
                        help='Restore a fixture held by --fixture-state')
    args = parser.parse_args()

    if args.restore_fixture_state is not None:
        if any(value is not None for value in (args.output, args.profile, args.sink, args.backend,
                                               args.fixture_state)):
            parser.error('--restore-fixture-state cannot be combined with a vault probe')
        try:
            restored = restore_fixture_state(args.restore_fixture_state)
        except Exception as error:
            print(json.dumps({'ok': False, 'error': repr(error)}), flush=True)
            return 1
        print(json.dumps({'ok': True, 'restoredUnits': restored}), flush=True)
        return 0

    for option in ('output', 'profile', 'sink', 'backend'):
        if getattr(args, option) is None:
            parser.error(f'--{option.replace("_", "-")} is required for a vault probe')
    args.output.mkdir(mode=0o700)
    root = args.output.resolve()
    fixture_state = args.fixture_state.absolute() if args.fixture_state is not None else None
    if fixture_state is not None and fixture_state.parent.resolve() not in (root, root.parent):
        parser.error('--fixture-state must be in the vault output directory or its shared parent')
    document = root / 'probe.md'
    document.write_text('# Isolated credential qualification\n', encoding='utf-8')
    report = {'backend': args.backend}
    paused = []
    try:
        validate_desktop(args.backend, args.sink)
        assert_offline()
        verify_vault_link()
        report['strictNetworkDisconnected'] = True
        profile = args.profile.resolve(strict=True)
        expected = (Path.home() / 'snap/busymark/current/.local/share/io.busystack.busymark')
        if profile != expected.resolve(strict=True):
            raise RuntimeError('Expected the disposable installed Snap application profile')
        keyring_directory = args.profile.parent / 'keyrings'
        if keyring_directory.exists() or keyring_directory.is_symlink():
            raise RuntimeError('Refusing to overwrite an existing application keyring')
        if fixture_state is None:
            pause_empty_fixture_service(paused)
        else:
            report['fixtureStateCreated'] = acquire_fixture_state(fixture_state)
            report['testSessionServiceHeld'] = True
        exercise(args, root, document, keyring_directory, report)
    except Exception as error:
        report['error'] = repr(error)
    finally:
        if paused:
            try:
                _restore_paused_fixture_service(paused)
                report['testSessionServiceRestored'] = True
            except Exception as error:
                report['serviceRestoreError'] = repr(error)
                report['testSessionServiceRestored'] = False
    launches = report.get('launches', [])
    report['ok'] = (not report.get('error') and not report.get('keyringForcedCleanup') and len(launches) == 2
                    and (report.get('testSessionServiceHeld') is True
                         or report.get('testSessionServiceRestored', True))
                    and all(launch['ok'] for launch in launches)
                    and all(report.get(check) is True for check in ('replaced', 'readAfterRestart', 'deleted', 'noPlaintext',
                                                                   'ownedKeyringExited', 'privateVaultFilesRemoved')))
    return write_report(root / 'report.json', report)


if __name__ == '__main__':
    raise SystemExit(main())
