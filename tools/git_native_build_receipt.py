#!/usr/bin/env python3
"""Bind native acceptance captures to the source compiled by official Flutter.

Capture before building; seal after building. A seal refuses changed source.
This records evidence outside the shipping bundle, never modifies the toolchain.
"""
import hashlib
import json
from pathlib import Path
import subprocess
import sys

if __package__:
    from .git_package_inputs import locked_packages, verify_resolved_packages
else:
    from git_package_inputs import locked_packages, verify_resolved_packages


HASH_VERSION = 3
GIT_PACKAGES = ('busystack_git', 'busystack_git_flutter')


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def sources(workspace=None, host="busymark"):
    if host not in {'busymark', 'busyfiles'}:
        raise ValueError('Unsupported native acceptance host')
    workspace = Path(workspace) if workspace is not None else Path(__file__).resolve().parents[2]
    app = workspace / host
    locked = locked_packages(app / 'pubspec.lock', GIT_PACKAGES)
    dependencies = verify_resolved_packages(app, locked)
    result = {}
    for name, root in {host: app, **dependencies}.items():
        digest = hashlib.sha256()
        files = set()
        production_files = set()
        components = [root]
        if name == 'busyfiles':
            components.extend(p for folder in ['apps', 'packages']
                              for p in (root / folder).iterdir() if p.is_dir())
        for component in components:
            for folder in ['lib', 'bin', 'linux', 'native']:
                production_files.update(p for p in (component / folder).rglob('*') if p.is_file()
                             and not any(x in p.relative_to(component).parts for x in ['.git', '.dart_tool', 'build', '.symlinks', 'ephemeral', '__pycache__']))
            files.update(p for p in [component / 'pubspec.yaml', component / 'pubspec.lock'] if p.exists())
        if not production_files:
            raise RuntimeError('No production source found for ' + name)
        files.update(production_files)
        for path in sorted(files):
            digest.update(str(path.relative_to(root)).encode() + b'\0' + path.read_bytes())
        identity = {'sha256': digest.hexdigest(), 'hashVersion': HASH_VERSION,
                    'productionFileCount': len(production_files), 'revision': '', 'state': ''}
        if name in locked:
            identity.update(locked[name])
        elif (root / '.git').exists():
            command = ['git', '--no-optional-locks', '-C', str(root)]
            revision = subprocess.check_output([*command, 'rev-parse', 'HEAD'], text=True)
            state = subprocess.check_output([*command, 'status', '--short'], text=True)
            identity.update(revision=revision.strip(), state=state)
        result[name] = identity
    return result


def verify_sources(expected, current):
    if set(expected) != set(current):
        raise RuntimeError('Source binding is incomplete')
    for name, source in expected.items():
        if source.get('hashVersion') != HASH_VERSION:
            raise RuntimeError('Obsolete source hash format; capture and build again: ' + name)
        keys = ['sha256', 'revision'] if name in GIT_PACKAGES else ['sha256']
        if any(source.get(key) != current[name][key] for key in keys):
            raise RuntimeError(f'{name} source changed since the recorded build')


def payloads(binary):
    candidates = {binary}
    for folder in ['bin', 'data', 'lib', 'libexec', 'share']:
        candidates.update(p for p in (binary.parent/folder).rglob('*') if p.is_file())
    return {str(p.relative_to(binary.parent)): sha(p) for p in sorted(candidates) if p.is_file()}


def engine_artifact(binary):
    # The pinned public FlDartProject contract identifies AOT applications by
    # lib/libapp.so. A release asset directory may also contain kernel_blob.bin;
    # its presence does not turn the AOT application into a JIT application.
    # The caller still hashes the mapped engine against this exact SDK flavor.
    if (binary.parent/'lib/libapp.so').is_file():
        return 'linux-x64-release'
    if (binary.parent/'data/flutter_assets/kernel_blob.bin').is_file():
        return 'linux-x64'
    raise RuntimeError('Missing producer-bound Flutter application artifacts')


def verify(receipt, binary, workspace=None):
    if not receipt.get('sealed') or receipt['payloads'] != payloads(binary):
        raise RuntimeError('Binary payload differs from the sealed build receipt')
    for name, expected in receipt.get('externalPayloads', {}).items():
        path = Path(name)
        if not path.is_absolute() or not path.is_file() or sha(path) != expected:
            raise RuntimeError('External package payload differs: ' + name)
    current = sources(workspace or receipt.get('workspace'), receipt.get("host", "busymark"))
    verify_sources(receipt['sources'], current)


def main():
    command, target = sys.argv[1], Path(sys.argv[2])
    host = 'busyfiles' if '--host=busyfiles' in sys.argv else 'busymark'
    workspace = next((Path(arg.split('=', 1)[1]).resolve() for arg in sys.argv if arg.startswith('--workspace=')), Path(__file__).resolve().parents[2])
    if command == 'capture':
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(json.dumps({'host': host, 'workspace': str(workspace), 'sources': sources(workspace, host=host), 'sealed': False}, indent=2))
    elif command == 'seal':
        receipt = json.loads(target.read_text())
        current = sources(receipt.get('workspace'), host=receipt.get('host', 'busymark'))
        verify_sources(receipt['sources'], current)
        receipt.update(sealed=True, payloads=payloads(Path(sys.argv[3]).resolve()))
        target.write_text(json.dumps(receipt, indent=2))
    else:
        raise ValueError('Expected capture or seal')


if __name__ == '__main__':
    main()
