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
from speech_vault_desktop_smoke import acquire_fixture_state, restore_fixture_state, vault_workspace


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


class SpeechVaultFixtureStateTest(unittest.TestCase):
    def test_one_empty_service_is_held_across_the_x11_and_wayland_probes(self):
        with tempfile.TemporaryDirectory() as temporary:
            state = Path(temporary) / 'vault-fixture-state.json'

            def pause(paused):
                paused.extend(['gnome-keyring-daemon.socket', 'gnome-keyring-daemon.service'])

            with patch('speech_vault_desktop_smoke.pause_empty_fixture_service', side_effect=pause) as held, \
                    patch('speech_vault_desktop_smoke.service_owner', return_value=None):
                self.assertTrue(acquire_fixture_state(state))
                self.assertFalse(acquire_fixture_state(state))

            self.assertEqual(held.call_count, 1)
            self.assertEqual(state.stat().st_mode & 0o777, 0o600)
            self.assertEqual(state.read_text(),
                             '{"version": 1, "pausedUnits": ["gnome-keyring-daemon.socket", '
                             '"gnome-keyring-daemon.service"]}\n')

            with patch('speech_vault_desktop_smoke.service_owner', return_value=None), \
                    patch('speech_vault_desktop_smoke.run', return_value=SimpleNamespace(returncode=0)) as run:
                self.assertEqual(restore_fixture_state(state),
                                 ['gnome-keyring-daemon.socket', 'gnome-keyring-daemon.service'])

            run.assert_called_once_with('systemctl', '--user', 'start',
                                        'gnome-keyring-daemon.socket', 'gnome-keyring-daemon.service',
                                        check=False)
            self.assertFalse(state.exists())

    def test_resurrected_service_and_symlinked_state_are_rejected(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            state = root / 'vault-fixture-state.json'
            with patch('speech_vault_desktop_smoke.pause_empty_fixture_service'), \
                    patch('speech_vault_desktop_smoke.service_owner', return_value=None):
                acquire_fixture_state(state)
            with patch('speech_vault_desktop_smoke.service_owner', return_value=4321):
                with self.assertRaisesRegex(RuntimeError, 'unexpectedly reacquired'):
                    acquire_fixture_state(state)
            self.assertTrue(state.exists())

            state.unlink()
            target = root / 'state-target.json'
            target.write_text('{"version": 1, "pausedUnits": []}\n')
            state.symlink_to(target)
            with self.assertRaisesRegex(RuntimeError, 'private regular file'):
                acquire_fixture_state(state)
