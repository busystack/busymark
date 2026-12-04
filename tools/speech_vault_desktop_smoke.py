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
import subprocess
import tempfile

from audio_desktop_smoke import DesktopApp, healthy_exit, run, until, validate_desktop, write_report
from owned_processes import identity, signal_owned
from speech_desktop_smoke import assert_offline


CREDENTIAL = 'busymark.speech.provider-key.elevenlabs'
OFFLINE = 'Model discovery failed: The provider is currently unavailable.'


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
    daemon = 'gnome-keyring-daemon.service'
    socket = 'gnome-keyring-daemon.socket'
    if owner is not None:
        observed = run('systemctl', '--user', 'show', '--property=MainPID', '--value', daemon).stdout
        keyrings = Path(os.environ.get('XDG_DATA_HOME', Path.home() / '.local/share')) / 'keyrings'
        if observed.strip() != str(owner).encode() or (keyrings.exists() and any(keyrings.iterdir())):
            raise RuntimeError('The existing Secret Service is not an empty disposable GNOME fixture')
    for unit in (socket, daemon):
        if run('systemctl', '--user', 'is-active', '--quiet', unit, check=False).returncode == 0:
            paused.append(unit)
    if owner is None:
        return
    run('systemctl', '--user', 'stop', socket, daemon)
    until(lambda: service_owner() is None, 5, 'The disposable desktop service did not release its bus name')


def _restore_paused_fixture_service(paused):
    if not paused:
        return
    restored = run('systemctl', '--user', 'start', *paused, check=False)
    if restored.returncode != 0:
        raise RuntimeError('The disposable desktop Secret Service could not be restored')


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


@contextmanager
def owned_vault(output, cleanup):
    paused = []
    try:
        pause_empty_fixture_service(paused)
        with vault_workspace() as (temporary, control):
            environment = dict(os.environ, GNOME_KEYRING_CONTROL=str(control), XDG_DATA_HOME=str(temporary))
            with (output / 'keyring.log').open('xb') as log:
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
                yield service, environment
            finally:
                if service.poll() is None and service_stamp is not None:
                    cleanup['keyringStop'] = signal_owned(service.pid, service_stamp, signal.SIGTERM)
                    try:
                        service.wait(timeout=8)
                    except subprocess.TimeoutExpired:
                        cleanup['keyringForcedCleanup'] = signal_owned(service.pid, service_stamp, signal.SIGKILL)
                        service.wait(timeout=4)
                cleanup['ownedKeyringExited'] = service.poll() is not None
    finally:
        _restore_paused_fixture_service(paused)
        cleanup['testSessionServiceRestored'] = True


@contextmanager
def vault_desktop(backend, paired):
    if not paired:
        yield
        return
    environment = dict(os.environ)
    try:
        os.environ['GDK_BACKEND'] = backend
        excluded = ('DISPLAY', 'XAUTHORITY') if backend == 'wayland' else ('WAYLAND_DISPLAY',)
        for variable in excluded:
            os.environ.pop(variable, None)
        yield
    finally:
        os.environ.clear()
        os.environ.update(environment)


def exercise(args, root, document, keyring_directory, report, service, environment):
    token = secrets.token_hex(24)
    replacement = secrets.token_hex(24)
    try:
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
                     args.output / 'keyring.log', args.profile / 'settings.json']:
            if file.is_file():
                content = file.read_bytes()
                if any(candidate.encode() in content for candidate in (token, replacement)):
                    raise RuntimeError('The synthetic credential appeared in plaintext evidence')
        report['noPlaintext'] = True
    finally:
        try:
            if service_owner() == service.pid and stored_secret(environment) is not None:
                run('secret-tool', 'clear', 'credential', CREDENTIAL, env=environment)
        finally:
            if keyring_directory.exists():
                shutil.rmtree(keyring_directory)
            report['privateVaultFilesRemoved'] = not keyring_directory.exists()


def run_probe(args, root, keyring_directory, report, service, environment):
    root.mkdir(mode=0o700, exist_ok=args.output == root)
    document = root / 'probe.md'
    document.write_text('# Isolated credential qualification\n', encoding='utf-8')
    validate_desktop(args.backend, args.sink)
    if keyring_directory.exists() or keyring_directory.is_symlink():
        raise RuntimeError('Refusing to overwrite an existing application keyring')
    if service_owner() != service.pid:
        raise RuntimeError('The owned daemon lost its Secret Service bus name')
    exercise(args, root, document, keyring_directory, report, service, environment)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--profile', type=Path, required=True)
    parser.add_argument('--sink', required=True)
    parser.add_argument('--backend', choices=['x11', 'wayland', 'both'], required=True)
    args = parser.parse_args()
    args.output.mkdir(mode=0o700, exist_ok=args.backend == 'both')
    args.output = args.output.resolve()

    paired = args.backend == 'both'
    backends = ('x11', 'wayland') if paired else (args.backend,)
    roots = {backend: args.output / f'vault-{backend}' if paired else args.output
             for backend in backends}
    reports = {backend: {'backend': backend} for backend in backends}
    cleanup = {}
    try:
        assert_offline()
        verify_vault_link()
        profile = args.profile.resolve(strict=True)
        expected = Path.home() / 'snap/busymark/current/.local/share/io.busystack.busymark'
        if profile != expected.resolve(strict=True):
            raise RuntimeError('Expected the disposable installed Snap application profile')
        keyring_directory = args.profile.parent / 'keyrings'
        # Keep the owned bus name across both probes. An unrelated desktop launch
        # can otherwise activate a second daemon before the next probe.
        with owned_vault(args.output, cleanup) as (service, environment):
            for backend, report in reports.items():
                args.backend = backend
                report['strictNetworkDisconnected'] = True
                with vault_desktop(backend, paired):
                    try:
                        run_probe(args, roots[backend], keyring_directory, report, service, environment)
                    except Exception as error:
                        report['error'] = repr(error)
    except Exception as error:
        cleanup['fixtureError'] = repr(error)

    failed = False
    for backend, report in reports.items():
        report.update(cleanup)
        launches = report.get('launches', [])
        report['ok'] = (not report.get('error') and not report.get('fixtureError')
                        and not report.get('keyringForcedCleanup') and len(launches) == 2
                        and all(launch['ok'] for launch in launches)
                        and all(report.get(check) is True for check in (
                            'replaced', 'readAfterRestart', 'deleted', 'noPlaintext',
                            'ownedKeyringExited', 'privateVaultFilesRemoved', 'testSessionServiceRestored')))
        roots[backend].mkdir(mode=0o700, exist_ok=True)
        if write_report(roots[backend] / 'report.json', report):
            failed = True
    return int(failed)


if __name__ == '__main__':
    raise SystemExit(main())
