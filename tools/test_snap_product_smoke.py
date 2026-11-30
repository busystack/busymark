import os
from pathlib import Path
import shutil
import socket
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).parent))
from snap_product_smoke import file_identity, verify_installation
from speech_vault_desktop_smoke import vault_workspace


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
