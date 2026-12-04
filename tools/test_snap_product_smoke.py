from contextlib import contextmanager
import json
import os
from pathlib import Path
import shutil
import socket
import sys
import tempfile
from types import SimpleNamespace
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).parent))
from snap_product_smoke import file_identity, verify_installation
from speech_vault_desktop_smoke import pause_empty_fixture_service, vault_workspace
from speech_vault_desktop_smoke import main as vault_main


class SnapInstallationIdentityTest(unittest.TestCase):
    def test_parallel_namespace_path_uses_instance_files(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            runner = root / 'runner'
            engine = root / 'engine'
            runner.write_bytes(b'app')
            engine.write_bytes(b'engine')
            ordinary_runner = shutil.copyfile(runner, root / 'other-runner')
            ordinary_engine = shutil.copyfile(engine, root / 'other-engine')
            record = {
                'executable': '/snap/busymark/x1/busymark',
                'executableIdentity': file_identity(runner.stat()),
                'loadedEngine': {**file_identity(engine.stat()),
                                 'confinement': 'snap.busymark_close.busymark (enforce)'},
            }
            errors = []
            verify_installation(record, runner.stat(), engine.stat(), 'busymark_close', errors)
            self.assertEqual(errors, [])

            # The reported path and identical bytes cannot identify a mount.
            verify_installation(record, ordinary_runner.stat(), ordinary_engine.stat(),
                                'busymark', errors)
            self.assertEqual(errors, [
                'Running executable is not the installed instance payload',
                'Mapped engine is not from the installed instance',
                'Enforced BusyMark Snap label was not verified',
            ])

    def test_other_device_and_unobserved_process_fail(self):
        runner = Path(__file__).stat()
        identity = file_identity(runner)
        record = {'executableIdentity': {**identity, 'device': identity['device'] + 1}}
        errors = []
        verify_installation(record, runner, runner, 'busymark', errors)
        self.assertEqual(len(errors), 3)


class SpeechVaultWorkspaceTest(unittest.TestCase):
    def test_keyring_control_socket_binds_outside_long_receipt_path(self):
        with tempfile.TemporaryDirectory(dir='/tmp') as temporary:
            runtime = Path(temporary) / 'runtime'
            runtime.mkdir(mode=0o700)
            receipt = Path(temporary) / ('receipt-' + 'x' * 100) / 'vault-wayland'
            receipt.mkdir(parents=True)
            previous_socket = receipt / 'vault-abcdefgh' / 'control' / 'control'
            previous_socket.parent.mkdir(parents=True)
            with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as endpoint:
                with self.assertRaises(OSError):
                    endpoint.bind(str(previous_socket))
            with patch.dict(os.environ, XDG_RUNTIME_DIR=str(runtime)), vault_workspace() as (root, control):
                self.assertEqual(root.parent, runtime.resolve())
                self.assertEqual(root.stat().st_mode & 0o777, 0o700)
                with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as endpoint:
                    endpoint.bind(str(control / 'control'))
                    self.assertTrue((control / 'control').is_socket())
            self.assertFalse(root.exists())

    def test_socket_limit_counts_bytes_and_cleans_failed_workspace(self):
        with tempfile.TemporaryDirectory() as temporary:
            runtime = Path(temporary) / ('é' * 48)
            runtime.mkdir(mode=0o700)
            with patch.dict(os.environ, XDG_RUNTIME_DIR=str(runtime)):
                with self.assertRaisesRegex(RuntimeError, 'exceeds the Linux pathname limit'):
                    with vault_workspace():
                        self.fail('An overlong control socket workspace was accepted')
            self.assertEqual(list(runtime.iterdir()), [])


class SpeechVaultFixtureTest(unittest.TestCase):
    def test_both_probes_share_one_service_and_keep_independent_results(self):
        for x11_failed in (False, True):
            with self.subTest(x11_failed=x11_failed), tempfile.TemporaryDirectory() as temporary:
                home = Path(temporary)
                profile = home / 'snap/busymark/current/.local/share/io.busystack.busymark'
                profile.mkdir(parents=True)
                output = home / 'native-media-acceptance'
                output.mkdir(mode=0o700)
                events = []
                private_service = SimpleNamespace(pid=1234)

                @contextmanager
                def owned_vault(root, cleanup):
                    self.assertEqual(root, output)
                    events.append('start')
                    try:
                        yield private_service, {}
                    finally:
                        events.append('restore')
                        cleanup.update(ownedKeyringExited=True, testSessionServiceRestored=True)

                def probe(args, root, keyring_directory, report, service, environment):
                    events.append(args.backend)
                    self.assertIs(service, private_service)
                    self.assertEqual(os.environ['GDK_BACKEND'], args.backend)
                    if args.backend == 'x11':
                        self.assertNotIn('WAYLAND_DISPLAY', os.environ)
                        self.assertEqual(os.environ['DISPLAY'], ':43')
                        if x11_failed:
                            raise RuntimeError('failed to write credential')
                    else:
                        self.assertNotIn('DISPLAY', os.environ)
                        self.assertNotIn('XAUTHORITY', os.environ)
                        self.assertEqual(os.environ['WAYLAND_DISPLAY'], 'wayland-1')
                    report.update(launches=[{'ok': True}, {'ok': True}], replaced=True,
                                  readAfterRestart=True, deleted=True, noPlaintext=True,
                                  privateVaultFilesRemoved=True)

                argv = ['vault', '--output', str(output), '--backend', 'both',
                        '--sink', 'fixture', '--profile', str(profile)]
                with (patch.object(Path, 'home', return_value=home),
                      patch('speech_vault_desktop_smoke.assert_offline'),
                      patch('speech_vault_desktop_smoke.verify_vault_link'),
                      patch('speech_vault_desktop_smoke.owned_vault', side_effect=owned_vault),
                      patch('speech_vault_desktop_smoke.run_probe', side_effect=probe),
                      patch('builtins.print'),
                      patch.object(sys, 'argv', argv),
                      patch.dict(os.environ, DISPLAY=':43', WAYLAND_DISPLAY='wayland-1',
                                 XAUTHORITY='/fixture', GDK_BACKEND='x11')):
                    self.assertEqual(vault_main(), int(x11_failed))
                    self.assertEqual(os.environ['DISPLAY'], ':43')
                    self.assertEqual(os.environ['WAYLAND_DISPLAY'], 'wayland-1')

                self.assertEqual(events, ['start', 'x11', 'wayland', 'restore'])
                for backend in ('x11', 'wayland'):
                    report = json.loads((output / f'vault-{backend}' / 'report.json').read_bytes())
                    self.assertEqual(report['ok'], backend == 'wayland' or not x11_failed)
                    self.assertTrue(report['testSessionServiceRestored'])

    def test_refuses_to_stop_a_foreign_service_or_nonempty_keyring(self):
        for owner, existing_keyring in ((4321, False), (1234, True)):
            with self.subTest(owner=owner), tempfile.TemporaryDirectory() as temporary:
                data_home = Path(temporary)
                if existing_keyring:
                    keyrings = data_home / 'keyrings'
                    keyrings.mkdir()
                    (keyrings / 'existing.keyring').touch()
                paused = []
                with (patch.dict(os.environ, XDG_DATA_HOME=str(data_home)),
                      patch('speech_vault_desktop_smoke.service_owner', return_value=owner),
                      patch('speech_vault_desktop_smoke.run', return_value=SimpleNamespace(stdout=b'1234')) as run):
                    with self.assertRaisesRegex(RuntimeError, 'not an empty disposable GNOME fixture'):
                        pause_empty_fixture_service(paused)
                    self.assertTrue(all(call.args[2] == 'show' for call in run.call_args_list))
                    self.assertEqual(paused, [])
