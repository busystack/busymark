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


class SpeechVaultFixtureStateTest(unittest.TestCase):
    def test_cli_accepts_shared_state_for_the_two_backend_output_directories(self):
        with tempfile.TemporaryDirectory() as temporary:
            fixture_home = Path(temporary)
            profile = fixture_home / 'snap/busymark/current/.local/share/io.busystack.busymark'
            profile.mkdir(parents=True)
            output = fixture_home / 'native-media-acceptance'
            output.mkdir(mode=0o700)
            state = output / 'vault-fixture-state.json'
            with (patch.object(Path, 'home', return_value=fixture_home),
                  patch('speech_vault_desktop_smoke.validate_desktop'),
                  patch('speech_vault_desktop_smoke.assert_offline'),
                  patch('speech_vault_desktop_smoke.verify_vault_link'),
                  patch('speech_vault_desktop_smoke.service_owner', return_value=None),
                  patch('speech_vault_desktop_smoke.pause_empty_fixture_service') as pause,
                  patch('speech_vault_desktop_smoke.exercise') as exercise,
                  patch('speech_vault_desktop_smoke.write_report', return_value=0)):
                for backend in ('x11', 'wayland'):
                    backend_output = output / f'vault-{backend}'
                    argv = ['vault', '--output', str(backend_output), '--backend', backend,
                            '--sink', 'fixture', '--profile', str(profile), '--fixture-state', str(state)]
                    with patch.object(sys, 'argv', argv):
                        self.assertEqual(vault_main(), 0)
                    report = exercise.call_args.args[-1]
                    self.assertTrue(report['testSessionServiceHeld'])
                    self.assertEqual(report['fixtureStateCreated'], backend == 'x11')
                self.assertEqual(restore_fixture_state(state), [])
            pause.assert_called_once()
            self.assertEqual(exercise.call_count, 2)
            self.assertFalse(state.exists())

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

    def test_reactivated_empty_service_is_paused_and_only_original_units_are_restored(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            state = root / 'vault-fixture-state.json'
            socket_unit = 'gnome-keyring-daemon.socket'
            daemon_unit = 'gnome-keyring-daemon.service'
            owner = None
            active = {socket_unit}

            def systemctl(*args, **kwargs):
                nonlocal owner
                action, *options = args[2:]
                if action == 'show':
                    return SimpleNamespace(stdout=str(owner).encode())
                if action == 'is-active':
                    return SimpleNamespace(returncode=int(options[-1] not in active))
                if action == 'stop':
                    active.difference_update(options)
                    owner = None
                elif action == 'start':
                    active.update(options)
                else:
                    self.fail(f'Unexpected systemctl invocation: {args}')
                return SimpleNamespace(returncode=0)

            with (patch.object(Path, 'home', return_value=root),
                  patch('speech_vault_desktop_smoke.service_owner', side_effect=lambda: owner),
                  patch('speech_vault_desktop_smoke.run', side_effect=systemctl)):
                self.assertTrue(acquire_fixture_state(state))
                owner = 1234
                active.update([socket_unit, daemon_unit])
                self.assertFalse(acquire_fixture_state(state))
                self.assertIsNone(owner)
                self.assertEqual(active, set())

                owner = 2345
                active.add(daemon_unit)
                self.assertEqual(restore_fixture_state(state), [socket_unit])
                self.assertIsNone(owner)
                self.assertEqual(active, {socket_unit})
            self.assertFalse(state.exists())

    def test_foreign_service_and_symlinked_state_are_rejected(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            state = root / 'vault-fixture-state.json'
            with patch('speech_vault_desktop_smoke.pause_empty_fixture_service'), \
                    patch('speech_vault_desktop_smoke.service_owner', return_value=None):
                acquire_fixture_state(state)
            with (patch('speech_vault_desktop_smoke.service_owner', return_value=4321),
                  patch('speech_vault_desktop_smoke.run', return_value=SimpleNamespace(stdout=b'1234')) as run):
                with self.assertRaisesRegex(RuntimeError, 'not an empty disposable GNOME fixture'):
                    acquire_fixture_state(state)
                with self.assertRaisesRegex(RuntimeError, 'not an empty disposable GNOME fixture'):
                    restore_fixture_state(state)
                self.assertTrue(all(call.args[2] == 'show' for call in run.call_args_list))
            self.assertTrue(state.exists())

            state.unlink()
            target = root / 'state-target.json'
            target.write_text('{"version": 1, "pausedUnits": []}\n')
            state.symlink_to(target)
            with self.assertRaisesRegex(RuntimeError, 'private regular file'):
                acquire_fixture_state(state)
