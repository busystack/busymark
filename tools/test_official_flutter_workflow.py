"""Build-policy and CI topology controls, separate from GTK acceptance.

Uses PyYAML (a CI test prerequisite). Comments/documentation are not policy.
The Snap recipe pins the official archive; CI must select that same version.
"""
import json
import os
from pathlib import Path
import re
import shlex
import shutil
import subprocess
import sys
import tempfile
import unittest
from urllib.parse import urlparse

import yaml

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / 'tools'))
from native_shutdown import RELEASE_ENGINE_SHA256
from snap_graphics_payload import prune as prune_graphics
from snap_media_payload import prune


class OfficialFlutterWorkflowTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.workflow = yaml.safe_load((ROOT / '.github/workflows/flutter-linux.yml').read_text())
        cls.native = yaml.safe_load((ROOT / '.github/workflows/flutter-linux-native.yml').read_text())
        cls.recipe = yaml.safe_load((ROOT / 'snap/snapcraft.yaml').read_text())

    def test_ci_and_snap_select_the_same_official_archive(self):
        sdk = self.recipe['parts']['flutter-sdk']
        url = urlparse(sdk['source'])
        self.assertEqual((url.scheme, url.netloc), ('https', 'storage.googleapis.com'))
        match = re.fullmatch(r'/flutter_infra_release/releases/stable/linux/flutter_linux_(\d+\.\d+\.\d+)-stable.tar.xz', url.path)
        self.assertIsNotNone(match)
        project = yaml.safe_load((ROOT / 'pubspec.yaml').read_text())
        self.assertEqual(project['environment']['flutter'], match[1])
        lock = yaml.safe_load((ROOT / 'pubspec.lock').read_text())
        self.assertEqual(lock['sdks']['flutter'], match[1])
        self.assertRegex(sdk['source-checksum'], r'^sha256/[a-f0-9]{64}$')
        selections = [s['with'] for workflow in [self.workflow, self.native] for job in workflow['jobs'].values()
                      for s in job.get('steps', []) if s.get('uses', '').startswith('subosito/flutter-action@')]
        self.assertTrue(selections)
        for selection in selections:
            self.assertEqual(selection['flutter-version'], match[1])
            self.assertEqual(selection['channel'], 'stable')
        self.assertEqual(self.native['jobs']['development-modes']['strategy']['matrix']['mode'], ['debug', 'profile'])
        self.assertEqual(self.recipe['confinement'], 'strict')
        self.assertEqual(self.recipe['base'], 'core26')
        self.assertEqual(self.recipe['platforms'], {'amd64': {'build-on': ['amd64'], 'build-for': ['amd64']}})
        self.assertTrue(all('/' not in name for name in self.recipe['parts']))
        self.assertTrue(all(job['runs-on'] == 'ubuntu-26.04'
                            for workflow in [self.workflow, self.native]
                            for job in workflow['jobs'].values() if 'runs-on' in job))

    def test_snap_runtime_copies_unmodified_official_sdk_payload(self):
        script = self.recipe['parts']['flutter-runtime']['override-build']
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            stage, output = root / 'stage', root / 'install'
            library = stage / 'flutter-sdk/bin/cache/artifacts/engine/linux-x64-release/libflutter_linux_gtk.so'
            library.parent.mkdir(parents=True)
            library.write_bytes(b'\x7fELFowned official-payload control')
            subprocess.run(['bash', '-euc', script], check=True, env={**os.environ, 'CRAFT_STAGE': str(stage), 'CRAFT_PART_INSTALL': str(output)})
            self.assertEqual((output / 'lib/libflutter_linux_gtk.so').read_bytes(), library.read_bytes())

    def test_core26_inspection_checks_launcher_and_rejects_recipe_drift(self):
        for defect in (None, 'base', 'provider', 'playback', 'version', 'backend',
                       'missing-wrapper', 'wrapper', 'duplicate-git',
                       'inference-plugin', 'inference-package', 'missing-piper',
                       'graphics-library', 'graphics-package'):
            with self.subTest(defect=defect), tempfile.TemporaryDirectory() as temp:
                root = Path(temp)
                expected = {
                    'name': 'busymark',
                    'base': 'core26',
                    'confinement': 'strict',
                    'version': self.recipe['version'],
                    'apps': {'busymark': {
                        'command': 'bin/busymark-launch',
                        'plugs': ['gsettings', 'audio-playback'],
                        'environment': {'GDK_BACKEND': 'x11,wayland'},
                        'command-chain': [
                            'snap/command-chain/gpu-2604-wrapper',
                            'snap/command-chain/desktop-launch',
                        ],
                    }},
                    'plugs': {
                        name: {'interface': 'content', 'default-provider': provider}
                        for name, provider in [('gnome-core26', 'gnome-core26'), ('gpu-2604', 'mesa-2604')]
                    },
                }
                expanded = {
                    **expected,
                    'platforms': self.recipe['platforms'],
                    'layout': {'/usr/libexec/glycin-loaders': {
                        'bind': '$SNAP/gnome-platform/usr/libexec/glycin-loaders',
                    }},
                    'parts': {
                        'gnome/sdk': {'build-snaps': ['gnome-core26-sdk']},
                        'gnome/cleanup': {'override-prime': 'use gnome-core26-sdk'},
                        'gnome/gpu/cleanup': {'override-prime': 'use mesa-2604'},
                    },
                }
                source = root / 'expanded.yaml'
                source.write_text(yaml.safe_dump(expanded))
                package_listing = root / 'package-listing.txt'
                package_listing.write_text(
                    '-rwxr-xr-x 1 root root 128 Nov 30 00:00 squashfs-root/bin/busymark-launch\n'
                    '-rwxr-xr-x 1 root root 128 Nov 30 00:00 squashfs-root/libexec/git-runtime/bin/git\n'
                )
                if defect == 'duplicate-git':
                    with package_listing.open('a') as listing:
                        listing.write('-rwxr-xr-x 1 root root 128 Nov 30 00:00 squashfs-root/usr/bin/git\n')
                with package_listing.open('a') as listing:
                    if defect != 'missing-piper':
                        listing.write('-rwxr-xr-x 1 root root 128 Nov 30 00:00 '
                                      'squashfs-root/libexec/busymark/piper/onnxruntime/capi/'
                                      'libonnxruntime.so.1.32.0\n')
                    if defect == 'inference-plugin':
                        listing.write('-rwxr-xr-x 1 root root 128 Nov 30 00:00 '
                                      'squashfs-root/usr/lib/x86_64-linux-gnu/gstreamer-1.0/libgstonnx.so\n')
                    if defect == 'graphics-library':
                        listing.write('-rw-r--r-- 1 root root 128 Nov 30 00:00 '
                                      'squashfs-root/usr/lib/x86_64-linux-gnu/libLLVM.so.22.1\n')
                manifest = root / 'manifest.yaml'
                manifest.write_text(yaml.safe_dump({
                    'primed-stage-packages': ['gstreamer1.0-plugins-bad:amd64=1.28'],
                }))
                if defect == 'inference-package':
                    with manifest.open('a') as contents:
                        contents.write('- libonnxruntime1.23:amd64=1.23.2\n')
                if defect == 'graphics-package':
                    with manifest.open('a') as contents:
                        contents.write('- libz3-4:amd64=4.13.3-1build1\n')
                if defect == 'base':
                    expected['base'] = 'core24'
                if defect == 'provider':
                    expected['plugs']['gpu-2604']['default-provider'] = 'mesa-2404'
                if defect == 'playback':
                    expected['apps']['busymark']['plugs'].remove('audio-playback')
                if defect == 'version':
                    expected['version'] = 'v0.7.4'
                if defect == 'backend':
                    expected['apps']['busymark']['environment']['GDK_BACKEND'] = 'wayland,x11'
                if defect == 'wrapper':
                    package_listing.write_text(
                        '-rw-r--r-- 1 root root 128 Nov 30 00:00 squashfs-root/bin/busymark-launch\n'
                    )
                if defect == 'missing-wrapper':
                    package_listing.write_text('')
                metadata = root / 'meta.yaml'
                metadata.write_text(yaml.safe_dump(expected))
                result = subprocess.run(
                    [sys.executable, ROOT / 'tools/verify_core26_recipe.py',
                     source, metadata, package_listing, manifest],
                    capture_output=True, text=True, check=False)
                self.assertEqual(result.returncode == 0, defect is None, result.stderr)

    def test_media_prune_preserves_decoder_and_piper_payloads(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            library = root / 'usr/lib/x86_64-linux-gnu'
            piper = root / 'libexec/busymark/piper/onnxruntime/capi'
            removed = [
                library / 'gstreamer-1.0/libgsttflite.so',
                library / 'libonnxruntime.so.1.23.2',
                root / 'usr/share/doc/libonnxruntime1.23/copyright',
            ]
            retained = [
                library / 'gstreamer-1.0/libgstlibav.so',
                library / 'gstreamer-1.0/libgstvideoparsersbad.so',
                library / 'libcodec2.so.1.2',
                library / 'libflite.so.1',
                piper / 'libonnxruntime.so.1.32.0',
                piper / 'libonnxruntime_providers_shared.so',
                piper / 'libonnxruntime.so.1.23.2',
                root / 'libexec/other/gstreamer-1.0/libgsttflite.so',
            ]
            for path in removed + retained:
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_bytes(b'payload')
            alias = library / 'libonnxruntime.so.1.23'
            alias.symlink_to(removed[1].name)
            prune(root)
            prune(root)
            self.assertFalse(alias.is_symlink())
            self.assertTrue(all(not path.exists() for path in removed))
            self.assertTrue(all(path.read_bytes() == b'payload' for path in retained))

    def test_graphics_prune_preserves_provider_and_private_runtimes(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            library = root / 'usr/lib/x86_64-linux-gnu'
            removed = [
                library / 'libLLVM.so.22.1',
                library / 'libz3.so.4',
                root / 'usr/share/doc/libllvm22/copyright',
                root / 'usr/share/doc/libz3-4/copyright',
                root / 'usr/share/lintian/overrides/libllvm22',
            ]
            retained = [
                root / 'gpu-2604/mesa-2604/usr/lib/x86_64-linux-gnu/libLLVM.so.21.1',
                root / 'libexec/busymark/libz3.so.4',
                library / 'libgstvulkan-1.0.so.0',
            ]
            for path in removed + retained:
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_bytes(b'payload')
            alias = library / 'libLLVM-22.so'
            alias.symlink_to(removed[0].name)
            prune_graphics(root)
            prune_graphics(root)
            self.assertFalse(alias.is_symlink())
            self.assertTrue(all(not path.exists() for path in removed))
            self.assertTrue(all(path.read_bytes() == b'payload' for path in retained))

    def test_ci_runs_native_shutdown_checks_without_a_version_exception(self):
        jobs = [job for workflow in (self.workflow, self.native) for job in workflow['jobs'].values()]
        smoke_steps = [step for job in jobs for step in job.get('steps', [])
                       if any(tool in step.get('run', '') for tool in (
                           'tools/application_close_smoke.py', 'tools/git_native_smoke.py'))]
        self.assertTrue(smoke_steps)
        for step in smoke_steps:
            self.assertNotIn('--xfail-flutter-', step['run'])
            self.assertNotIn('continue-on-error', step)

    def test_snap_verifies_release_engine_bytes(self):
        step = next(step for job in self.native['jobs'].values()
                    for step in job.get('steps', []) if step.get('id') == 'snap-metadata')
        script = step['run']
        engine_hash = re.search(r'^expected_hash=([a-f0-9]{64})$', script, re.MULTILINE)
        self.assertIsNotNone(engine_hash)
        self.assertNotEqual(engine_hash[1], RELEASE_ENGINE_SHA256)
        self.assertIn('lib/libflutter_linux_gtk.so > "$evidence/engine.so"', script)
        self.assertIn('"$expected_hash" "$evidence/engine.so" | sha256sum --check', script)

    def test_snap_declares_both_packaged_pinentry_frontends(self):
        packages = set(self.recipe['parts']['busymark']['stage-packages'])
        self.assertTrue({'gnupg', 'pinentry-gnome3', 'pinentry-curses'}.issubset(packages))

    def test_snap_ubuntu_archives_use_https_and_the_official_signing_key(self):
        repositories = self.recipe['package-repositories']
        self.assertEqual(len(repositories), 2)
        expected = {
            'https://archive.ubuntu.com/ubuntu': {'resolute', 'resolute-updates', 'resolute-backports'},
            'https://security.ubuntu.com/ubuntu': {'resolute-security'},
        }
        fingerprint = 'F6ECB3762474EDA9D21B7022871920D1991BC93C'
        for repository in repositories:
            self.assertEqual(repository['type'], 'apt')
            self.assertEqual(set(repository['suites']), expected.pop(repository['url']))
            self.assertEqual(set(repository['components']), {'main', 'restricted', 'universe', 'multiverse'})
            self.assertEqual(repository['architectures'], ['amd64'])
            self.assertEqual(repository['key-id'], fingerprint)
            self.assertNotIn('priority', repository)
        self.assertFalse(expected)
        with tempfile.TemporaryDirectory() as home:
            result = subprocess.run(
                ['gpg', '--homedir', home, '--batch', '--show-keys', '--with-colons',
                 str(ROOT / 'snap/keys/991BC93C.asc')],
                check=True, capture_output=True, text=True)
        fingerprints = [line.split(':')[9] for line in result.stdout.splitlines()
                        if line.startswith('fpr:')]
        self.assertEqual(fingerprints, [fingerprint])

    def test_tooling_job_installs_its_python_test_dependencies(self):
        script = next(s for s in self.workflow['jobs']['verify']['steps'] if s.get('id') == 'linux-dependencies')['run']
        # Parse executed command tokens, not a comment mentioning the packages.
        commands = [shlex.split(line, comments=True) for line in script.replace('\\\n', '').splitlines()]
        packages = {arg for command in commands if command[:3] == ['sudo', 'apt-get', 'install']
                    for arg in command[3:]}
        self.assertTrue({'clang', 'cmake', 'python3-yaml', 'gnome-keyring',
                         'x11-xserver-utils', 'xdg-desktop-portal-gtk'}.issubset(packages))

    def test_snap_build_invokes_selected_sdk_with_locked_inputs(self):
        # Execute the real build preamble in a disposable tree. The SDK spy
        # stops at build admission, before compilation or staging. Documentation
        # and comments cannot affect these assertions about actual argv.
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            stage = root / 'stage'
            sdk = stage / 'flutter-sdk'
            (sdk / 'bin').mkdir(parents=True)
            spy = sdk / 'bin/flutter'
            spy.write_text('''#!/usr/bin/python3
import json, os, sys
with open(os.environ['BUILD_CALLS'], 'a') as output:
    output.write(json.dumps(sys.argv) + '\\n')
raise SystemExit(77 if sys.argv[1:2] == ['build'] else 0)
''')
            spy.chmod(0o700)
            pkg_config = sdk / 'bin/pkg-config'
            pkg_config.write_text('#!/bin/sh\nexit 0\n')
            pkg_config.chmod(0o700)
            calls = root / 'calls.jsonl'
            application = root / 'busymark'
            application.mkdir()
            result = subprocess.run(['bash', '-euc', self.recipe['parts']['busymark']['override-build']],
                                    cwd=application, env={**os.environ, 'CRAFT_STAGE': str(stage),
                                                   'CRAFT_PART_BUILD': str(root / 'build'),
                                                   'CRAFT_PART_INSTALL': str(root / 'install'),
                                                   'BUILD_CALLS': str(calls)}, capture_output=True, text=True)
            self.assertEqual(result.returncode, 77, result.stdout + result.stderr)
            invocations = [json.loads(line) for line in calls.read_text().splitlines()]
            self.assertEqual(invocations[0], [str(spy), 'pub', 'get', '--enforce-lockfile'])
            self.assertEqual(invocations[1], [str(spy), 'build', 'linux', '--release', '--no-pub',
                                               '--verbose', '--target', 'lib/main.dart'])

    def test_local_repack_resolves_sdk_names_and_paths_before_building(self):
        # Run the helper, stopping at dependency resolution. No scaffold is
        # consumed, compiled payload staged, or installed application touched.
        flutter_version = yaml.safe_load((ROOT / 'pubspec.yaml').read_text())['environment']['flutter']
        cases = ['default', 'command', 'absolute', 'relative', 'missing',
                 'nonexecutable', 'wrong-version', 'wrong-base']
        for case in cases:
            with self.subTest(selection=case), tempfile.TemporaryDirectory() as temp:
                root = Path(temp)
                (root / 'tools').mkdir()
                (root / 'linux').mkdir()
                for name in ['tools/build_install_snap_local.sh', 'pubspec.yaml',
                             'linux/CMakeLists.txt']:
                    shutil.copyfile(ROOT / name, root / name)
                (root / 'snap').mkdir()
                (root / 'snap/snapcraft.yaml').write_text('base: core26\n')
                scaffold = root / 'scaffold'
                (scaffold / 'meta').mkdir(parents=True)
                version = 'core24' if case == 'wrong-base' else 'core26'
                (scaffold / 'meta/snap.yaml').write_text(f'base: {version}\n')
                (root / 'bin').mkdir()
                spy = root / 'bin/flutter'
                spy.write_text('''#!/usr/bin/python3
import json, os, sys
with open(os.environ['BUILD_CALLS'], 'a') as output:
    output.write(json.dumps(sys.argv[1:]) + '\\n')
if sys.argv[1:] == ['--version', '--machine']:
    print(json.dumps({'frameworkVersion': os.environ['SPY_VERSION']}))
    raise SystemExit(0)
raise SystemExit(77 if sys.argv[1:] == ['pub', 'get', '--enforce-lockfile'] else 99)
''')
                spy.chmod(0o600 if case == 'nonexecutable' else 0o700)
                calls = root / 'calls.jsonl'
                protected = root / 'snap-root'
                protected.mkdir()
                (protected / 'sentinel').write_text('preserve')
                env = {key: value for key, value in os.environ.items()
                       if not key.startswith('BUSYMARK_')}
                env.update(PATH=str(spy.parent) + ':/usr/bin:/bin', HOME=str(root),
                           BUILD_CALLS=str(calls), SPY_VERSION='0.0.0' if case == 'wrong-version' else flutter_version,
                           BUSYMARK_BUILD_TMP_ROOT=str(root / 'tmp'))
                if case != 'default':
                    env['BUSYMARK_FLUTTER_BIN'] = {
                        'command': 'flutter', 'relative': './bin/flutter',
                        'missing': 'no-such-owned-sdk',
                    }.get(case, str(spy))
                result = subprocess.run(
                    ['bash', str(root / 'tools/build_install_snap_local.sh'),
                     '--no-install', '--no-run', '--skip-tests', '--skip-bundled-git',
                     '--root', str(protected), '--scaffold', str(scaffold),
                     '--output', str(root / 'unused.snap')],
                    cwd=root, env=env, capture_output=True, text=True, timeout=15)
                observed = [json.loads(line) for line in calls.read_text().splitlines()] if calls.exists() else []
                if case in ['missing', 'nonexecutable', 'wrong-version']:
                    self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
                    self.assertEqual(observed, [['--version', '--machine']] if case == 'wrong-version' else [])
                    self.assertIn(f'official Flutter {flutter_version}', result.stderr)
                elif case == 'wrong-base':
                    self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
                    self.assertEqual(observed, [['--version', '--machine']])
                    self.assertIn('expected a core26 scaffold', result.stderr)
                    self.assertIn('found core24', result.stderr)
                else:
                    self.assertEqual(result.returncode, 77, result.stdout + result.stderr)
                    self.assertEqual(observed, [['--version', '--machine'], ['pub', 'get', '--enforce-lockfile']])
                self.assertEqual((protected / 'sentinel').read_text(), 'preserve')
                self.assertFalse((root / 'unused.snap').exists())

    def test_pull_requests_cover_the_integrated_release_and_main(self):
        triggers = self.workflow.get('on', self.workflow.get(True))
        for event in ['pull_request', 'push']:
            self.assertTrue({'main', 'release/v0.9.0'}.issubset(triggers[event]['branches']))
        for event in ['pull_request', 'push']:
            self.assertNotIn('paths', triggers[event])
            self.assertNotIn('paths-ignore', triggers[event])
        self.assertNotIn('pull_request_target', triggers)
        self.assertEqual(self.workflow['permissions'], {'contents': 'read'})
        native_triggers = self.native.get('on', self.native.get(True))
        self.assertIn('workflow_dispatch', native_triggers)

    def _automatic_product_jobs(self):
        callers = [job for job in self.workflow['jobs'].values()
                   if job.get('uses') == './.github/workflows/flutter-linux-native.yml']
        self.assertEqual(len(callers), 1)
        caller = callers[0]
        self.assertNotIn('if', caller)
        self.assertNotIn('needs', caller)
        self.assertNotIn('continue-on-error', caller)
        self.assertEqual(caller['with']['run-stress'],
                         "${{ github.ref == 'refs/heads/release/v0.9.0' }}")
        triggers = self.native.get('on', self.native.get(True))
        setting = triggers['workflow_call']['inputs']['run-stress']
        self.assertEqual(setting['type'], 'boolean')
        self.assertIs(setting['default'], False)
        self.assertNotIn('if', self.workflow['jobs']['verify'])
        self.assertNotIn('needs', self.workflow['jobs']['verify'])
        self.assertNotIn('if', self.native['jobs']['snap'])
        self.assertNotIn('needs', self.native['jobs']['snap'])
        return {'verify': self.workflow['jobs']['verify'],
                'snap': self.native['jobs']['snap']}

    def test_automatic_native_checks_reach_packages_dictionaries_and_wayland(self):
        jobs = self._automatic_product_jobs()
        required = {
            'verify': [
                ('test -s "$spelling_root/dictionaries.json"', ['release-build']),
                ('dictionaryInstalledDuringRun', ['release-build']),
                ('GDK_BACKEND=wayland', ['release-build', 'web-sandbox']),
            ],
            'snap': [
                ('sudo snap install --dangerous "${{ steps.snap-artifact.outputs.snap }}"',
                 ['snap-artifact', 'snap-metadata', 'strict-desktop']),
                ('gtk-encode-symbolic-svg', ['strict-install', 'strict-session']),
                ('tools/verify_audio_decoders.sh snap', ['strict-install', 'strict-session']),
                ('inspect_dependencies()', ['strict-install', 'strict-session']),
                ('before_revision=', ['strict-install', 'strict-session']),
                ('visualization-release-x11.json', ['strict-install', 'strict-session']),
                ('GDK_BACKEND=wayland', ['strict-install', 'strict-session']),
            ],
        }
        for job_name, checks in required.items():
            steps = jobs[job_name]['steps']
            by_id = {s['id']: s for s in steps if 'id' in s}
            for invocation, prerequisites in checks:
                with self.subTest(job=job_name, invocation=invocation):
                    matches = [s for s in steps if invocation in s.get('run', '')]
                    self.assertEqual(len(matches), 1)
                    step = matches[0]
                    gates = [f"steps.{name}.outcome == 'success'" for name in prerequisites]
                    self.assertEqual(step['if'], '${{ !cancelled() && ' + ' && '.join(gates) + ' }}')
                    self.assertNotIn('continue-on-error', step)
                    for prerequisite in prerequisites:
                        self.assertLess(steps.index(by_id[prerequisite]), steps.index(step))
                        self.assertIn(f"steps.{prerequisite}.outcome == 'success'", step['if'])
            dictionary = next(s for s in steps if 'dictionaryInstalledDuringRun' in s.get('run', ''))
            for assertion in ['dictionaryInstalledDuringRun', 'personalWordPresentBeforeRun', 'report["ok"]']:
                self.assertIn(assertion, dictionary['run'])
            self.assertIn('xvfb-run', dictionary['run'])
            self.assertIn('GDK_BACKEND=x11', dictionary['run'])
            offline = 'unshare --net' if job_name == 'verify' else 'sudo snap disconnect busymark:network'
            self.assertIn(offline, dictionary['run'])

    def test_automatic_wayland_checks_prepare_a_compositor_and_shipping_binary(self):
        jobs = self._automatic_product_jobs()
        for name in ['verify', 'snap']:
            steps = jobs[name]['steps']
            step = next(s for s in steps if 'GDK_BACKEND=wayland' in s.get('run', ''))
            dependencies = next(s for s in steps if s.get('id') ==
                                ('linux-dependencies' if name == 'verify' else 'strict-desktop'))
            commands = [shlex.split(line, comments=True) for line in
                        dependencies['run'].replace('\\\n', '').splitlines()]
            installed = {arg for command in commands
                         if command[:3] == ['sudo', 'apt-get', 'install']
                         for arg in command[3:]}
            self.assertTrue({'weston', 'xvfb'}.issubset(installed))
            self.assertLess(steps.index(dependencies), steps.index(step))
            for prerequisite in ['weston --backend=headless-backend.so',
                                 'test -S "$runtime_dir/wayland-99"',
                                 'WAYLAND_DISPLAY=wayland-99', '--spelling-release-smoke=',
                                 '--visualization-release-smoke=', 'report["ok"]', 'test -s']:
                self.assertIn(prerequisite, step['run'])
            if name == 'verify':
                self.assertIn('build/linux/x64/release/bundle/busymark', step['run'])
                self.assertIn('tools/visualization_smoke.py', step['run'])
            else:
                self.assertIn('snap run --shell busymark', step['run'])
                self.assertIn('GDK_BACKEND=wayland', step['run'])
                self.assertIn('"$SNAP/busymark"', step['run'])
                self.assertRegex(
                    step['run'],
                    r'timeout --signal=TERM 300s \\\n\s+snap run --shell busymark',
                )
                self.assertNotIn('exec timeout', step['run'])
                self.assertNotIn('strict-parallel', step['if'])
                self.assertNotIn('busymark_close', step['run'])

    def test_stress_campaigns_remain_explicit(self):
        self._automatic_product_jobs()
        jobs = self.native['jobs']
        triggers = self.native.get('on', self.native.get(True))
        self.assertIs(triggers['workflow_dispatch']['inputs']['run-stress']['default'], True)
        self.assertEqual(jobs['verify']['if'], '${{ inputs.run-stress }}')
        self.assertEqual(jobs['development-modes']['if'], '${{ inputs.run-stress }}')
        gated_ids = {'release-fixture', 'strict-parallel',
                     'strict-close-install', 'strict-fixture-source',
                     'close-fixture-snap', 'strict-fixture-install'}
        found = set()
        for name in ['verify', 'snap']:
            for step in jobs[name]['steps']:
                script = step.get('run', '')
                if step.get('id') in gated_ids:
                    found.add(step['id'])
                if (step.get('id') in gated_ids or '--cycles 100' in script or
                        '--cycles 3 --fresh-profile' in script):
                    if name == 'snap':
                        self.assertIn('inputs.run-stress &&', step['if'])
        self.assertEqual(found, gated_ids)

    def test_strict_media_suite_is_required_by_release_acceptance(self):
        steps = self.native['jobs']['snap']['steps']
        positions = {step['id']: index for index, step in enumerate(steps) if 'id' in step}
        stage = steps[positions['strict-media']]
        self.assertNotIn('continue-on-error', stage)
        self.assertIn('inputs.run-stress &&', stage['if'])
        for prerequisite in ('strict-media-dependencies', 'strict-install', 'strict-session'):
            self.assertLess(positions[prerequisite], positions['strict-media'])
            self.assertIn(f"steps.{prerequisite}.outcome == 'success'", stage['if'])
        self.assertEqual(stage['env']['SNAP_PATH'], '${{ steps.snap-artifact.outputs.snap }}')
        self.assertIn('tools/run_installed_media_acceptance.sh', stage['run'])
        evidence = next(step for step in steps
                        if step.get('with', {}).get('name') == 'strict-installed-media-acceptance')
        self.assertEqual(evidence['if'], '${{ always() && inputs.run-stress }}')

    def test_standalone_archive_receipt_includes_staged_speech_launcher(self):
        steps = self.native['jobs']['verify']['steps']
        script = next(step for step in steps if step.get('id') == 'release-bundle')['run']
        commands = ['git_native_build_receipt.py capture', 'flutter build linux',
                    'install_piper_runtime.sh', 'git_native_build_receipt.py seal', 'tar -C']
        positions = [script.index(command) for command in commands]
        self.assertEqual(positions, sorted(positions))

    def test_standalone_archive_checks_git_without_development_overrides(self):
        steps = self.native['jobs']['verify']['steps']
        for step_id in ('release-bundle-smoke', 'release-bundle-git'):
            script = next(step['run'] for step in steps if step.get('id') == step_id)
            self.assertIn('tar -xf "$evidence"/busymark-*-ubuntu26.04-amd64.tar.gz', script)
            for variable in ('BUSYSTACK_GIT_EXECUTABLE', 'BUSYSTACK_GIT_HELPER_PATH'):
                self.assertIn(f'-u {variable}', script)
        self.assertIn('tools/standalone_git_smoke.py "$unpacked/busymark"', script)
        upload = next(step for step in steps
                      if step.get('with', {}).get('name') == 'busymark-ubuntu-26.04-amd64')
        self.assertIn("steps.release-bundle-git.outcome == 'success'", upload['if'])

    def test_standalone_desktop_sessions_are_scoped(self):
        steps = self._automatic_product_jobs()['verify']['steps']
        dependencies = next(s for s in steps if s.get('id') == 'linux-dependencies')
        commands = [shlex.split(line, comments=True) for line in
                    dependencies['run'].replace('\\\n', '').splitlines()]
        installed = {arg for command in commands
                     if command[:3] == ['sudo', 'apt-get', 'install']
                     for arg in command[3:]}
        self.assertIn('dbus-daemon', installed)
        for selector, count in [('dictionaryInstalledDuringRun', 2),
                                ('GDK_BACKEND=wayland', 3)]:
            step = next(s for s in steps if selector in s.get('run', ''))
            command = step['run'].replace('\\\n', '')
            self.assertEqual(len(re.findall(r'dbus-run-session\s+--\s+env\b', command)), count)
            self.assertNotIn('dbus-launch', command)

    def test_wayland_checks_run_independently_and_preserve_failures(self):
        jobs = self._automatic_product_jobs()
        block = re.compile(
            r"(?P<start>bash -euo pipefail <<'(?P<tag>\w+)' \|\| checks_failed=1\n)"
            r"(?P<body>.*?)(?P<end>\n(?P=tag)\n)", re.DOTALL)
        for job, expected in [('verify', ['spelling', 'renderers', 'compiled']),
                              ('snap', ['spelling', 'compiled'])]:
            script = next(s['run'] for s in jobs[job]['steps']
                          if 'GDK_BACKEND=wayland' in s.get('run', ''))
            self.assertRegex(script, r'(?m)^export runtime_dir$')
            orchestration = script[script.index('checks_failed=0'):]

            def product(match):
                tokens = shlex.split(match['body'].replace('\\\n', ''), comments=True)
                for index, token in enumerate(tokens[:-1]):
                    if token == '-c':
                        tokens.extend(shlex.split(tokens[index + 1], comments=True))
                if any(token.startswith('--spelling-release-smoke=') for token in tokens):
                    return 'spelling'
                if 'tools/visualization_smoke.py' in tokens:
                    return 'renderers'
                if any(token.startswith('--visualization-release-smoke=') for token in tokens):
                    return 'compiled'
                self.fail('Wayland child has no required product invocation')

            self.assertEqual([product(match) for match in block.finditer(orchestration)], expected)
            # Execute the maintained parent shell with controlled child outcomes.
            # A failed spelling, renderer or compiled check must not hide a later
            # result, and every failure must still fail the overall step.
            for failed in [None, *expected]:
                with self.subTest(job=job, failed=failed), tempfile.TemporaryDirectory() as temp:
                    calls = Path(temp) / 'calls'

                    def controlled_child(match):
                        name = product(match)
                        return (match['start'] +
                                f"printf '%s\\n' {shlex.quote(name)} >> \"$CALLS\"\n"
                                f"exit {int(name == failed)}" + match['end'])

                    result = subprocess.run(
                        ['bash', '-euo', 'pipefail', '-c',
                         block.sub(controlled_child, orchestration)],
                        env={**os.environ, 'CALLS': str(calls)},
                        capture_output=True, text=True)
                    self.assertEqual(result.returncode, int(failed is not None),
                                     result.stdout + result.stderr)
                    self.assertEqual(calls.read_text().splitlines(), expected)

    def test_focus_probe_requires_hidden_before_restore(self):
        from focus_restoration_native import wait_for_hidden

        with tempfile.TemporaryDirectory() as directory:
            state = Path(directory) / "lifecycle"
            for value in ("inactive", "resumed"):
                with self.subTest(value=value):
                    state.write_text(value)
                    with self.assertRaisesRegex(RuntimeError, "Minimization unverified"):
                        wait_for_hidden(state, timeout=0)
            state.write_text("hidden")
            wait_for_hidden(state, timeout=0)

    def test_installed_wayland_probes_override_the_snap_wrapper_inside_confinement(self):
        product = (ROOT / 'tools/snap_product_smoke.py').read_text()
        audio = (ROOT / 'tools/audio_desktop_smoke.py').read_text()
        media = (ROOT / 'tools/run_installed_media_acceptance.sh').read_text()
        focus = (ROOT / 'tools/focus_restoration_native.py').read_text()

        self.assertIn("env.pop('GDK_BACKEND', None)", product)
        self.assertIn("['snap', 'run', '--shell', args.instance, '-c', confined_command]", product)
        self.assertIn('export GDK_BACKEND=wayland BUSYMARK_RELEASE_SMOKE=1', product)
        self.assertIn('exec "$SNAP/busymark"', product)
        self.assertIn("command[:3] == ['snap', 'run', 'busymark']", audio)
        self.assertIn('snap run --shell busymark -c', media)
        self.assertIn('export GDK_BACKEND=wayland; exec "$SNAP/busymark" "$@"', media)
        self.assertIn('--output "$output" --backend both', media)
        self.assertRegex(media, r'(?m)^run_vault\nmedia_wayland_display=')
        self.assertIn('env["GDK_BACKEND"] = backend', focus)
        self.assertIn('env.pop("DISPLAY", None)', focus)
        self.assertIn('launch([str(Path(binary).resolve()), str(fixture), str(probe), mode]', focus)
        self.assertNotIn('snap run busymark', focus)

    def test_automatic_product_checks_use_a_prepared_release_and_desktop(self):
        steps = self.workflow['jobs']['verify']['steps']
        build = next(s for s in steps if s.get('id') == 'release-build')
        dependencies = next(s for s in steps if s.get('id') == 'linux-dependencies')
        node = next(s for s in steps if s.get('id') == 'node')
        packages = next(s for s in steps if s.get('id') == 'flutter-packages')
        sandbox = next(s for s in steps if s.get('id') == 'web-sandbox')
        self.assertIn('flutter build linux --release', build['run'])
        self.assertIn('flutter pub get --enforce-lockfile', packages['run'])
        for prerequisite in [dependencies, node, packages]:
            self.assertLess(steps.index(prerequisite), steps.index(build))
            self.assertIn(f"steps.{prerequisite['id']}.outcome == 'success'", build['if'])
        scripts = '\n'.join(step.get('run', '') for step in steps)
        self.assertIn('flutter test --concurrency=2', scripts)
        for invocation in ['tools/test_gtk_accent_host.sh', 'tools/test_web_render_host.sh',
                           'tools/visualization_smoke.py', '--visualization-release-smoke=']:
            matching = [s for s in steps if invocation in s.get('run', '')]
            expected = 1 if invocation.endswith('.sh') else 2
            self.assertEqual(len(matching), expected, invocation)
            for step in matching:
                self.assertLess(steps.index(build), steps.index(step))
                self.assertIn("steps.release-build.outcome == 'success'", step['if'])
                self.assertIn('!cancelled()', step['if'])
                self.assertNotIn('continue-on-error', step)
                if 'GDK_BACKEND=wayland' in step['run']:
                    self.assertIn('weston --backend=headless-backend.so', step['run'])
                    self.assertIn('test -S "$runtime_dir/wayland-99"', step['run'])
                else:
                    self.assertIn('xvfb-run', step['run'])

                    self.assertIn('GDK_BACKEND=x11', step['run'])
                    self.assertNotIn('|| true', step['run'])
                if invocation != 'tools/test_gtk_accent_host.sh':
                    self.assertLess(steps.index(sandbox), steps.index(step))
                    self.assertIn("steps.web-sandbox.outcome == 'success'", step['if'])
                if invocation == 'tools/visualization_smoke.py':
                    for resource in ['/share/busymark/visualization', '/libexec/busymark/d2']:
                        self.assertIn('build/linux/x64/release/bundle' + resource, step['run'])
                if invocation == '--visualization-release-smoke=':
                    self.assertIn('build/linux/x64/release/bundle/busymark', step['run'])
                    self.assertIn('report["ok"]', step['run'])
                    self.assertIn('test -s', step['run'])

    def test_full_corpus_has_real_gtk_and_spelling_inputs_and_preserves_failures(self):
        steps = self.workflow['jobs']['verify']['steps']
        corpus = next(s for s in steps if s.get('name') ==
                      'Test including bundled D2 and Typst paths')
        resources = next(s for s in steps if s.get('id') == 'spelling-resources')
        self.assertLess(steps.index(resources), steps.index(corpus))
        self.assertNotIn('continue-on-error', corpus)
        browser = 'test/src/html_export_options_test.dart'
        other_files = ['test/src/nested/file with a space_test.dart', 'test/top_test.dart']
        for scenario in ['ready', 'failed-browser', 'failed-test',
                         'missing-browser', 'missing-dictionaries']:
            with self.subTest(scenario=scenario), tempfile.TemporaryDirectory() as temp:
                root = Path(temp)
                spelling = root / shlex.split(resources['run'])[-1]
                spelling.mkdir(parents=True)
                if scenario != 'missing-dictionaries':
                    (spelling / 'dictionaries.json').write_text('{}')
                for relative in [browser, *other_files, 'test/src/support.dart']:
                    path = root / relative
                    path.parent.mkdir(parents=True, exist_ok=True)
                    if relative != browser or scenario != 'missing-browser':
                        path.touch()
                binary = root / 'bin'
                binary.mkdir()
                flutter = binary / 'flutter'
                flutter.write_text(r'''#!/usr/bin/python3
import json, os, sys
from pathlib import Path
display = os.environ['DISPLAY']
number = display.removeprefix(':').split('.')[0]
with Path(os.environ['CONTROLLED_CALLS']).open('a') as calls:
    calls.write(json.dumps({
        'argv': sys.argv[1:], 'display': display,
        'nativeDisplay': os.environ.get('BUSYMARK_NATIVE_DIALOG_TEST_DISPLAY'),
        'spellingRoot': os.environ.get('BUSYMARK_TEST_SPELLING_ROOT'),
        'liveXSocket': Path('/tmp/.X11-unix/X' + number).is_socket(),
    }) + '\n')
variable = 'CONTROLLED_BROWSER_EXIT' if len(sys.argv) == 4 else 'CONTROLLED_FLUTTER_EXIT'
raise SystemExit(int(os.environ[variable]))
''')
                flutter.chmod(0o700)
                calls = root / 'calls.json'
                environment = {key: value.replace('${{ github.workspace }}', str(root))
                               for key, value in corpus['env'].items()}
                result = subprocess.run(
                    ['bash', '-euo', 'pipefail', '-c', corpus['run']], cwd=root,
                    env={**os.environ, **environment,
                         'PATH': str(binary) + ':' + os.environ['PATH'],
                         'DISPLAY': ':inherited-display-must-not-be-used',
                         'CONTROLLED_CALLS': str(calls),
                         'CONTROLLED_BROWSER_EXIT': '72' if scenario == 'failed-browser' else '0',
                         'CONTROLLED_FLUTTER_EXIT': '73' if scenario == 'failed-test' else '0'},
                    capture_output=True, text=True, timeout=20)
                if scenario in ['missing-browser', 'missing-dictionaries']:
                    self.assertNotEqual(result.returncode, 0)
                    self.assertFalse(calls.exists())
                    continue
                self.assertEqual(result.returncode, {'failed-browser': 72, 'failed-test': 73}.get(scenario, 0),
                                 result.stdout + result.stderr)
                first, remaining = map(json.loads, calls.read_text().splitlines())
                self.assertEqual(first['argv'], ['test', '--concurrency=2', browser])
                self.assertEqual(remaining['argv'][:2], ['test', '--concurrency=2'])
                self.assertCountEqual(remaining['argv'][2:], other_files)
                for observed in [first, remaining]:
                    self.assertEqual(observed['nativeDisplay'], observed['display'])
                    self.assertNotEqual(observed['display'], ':inherited-display-must-not-be-used')
                    self.assertTrue(observed['liveXSocket'])
                    self.assertEqual(observed['spellingRoot'], str(spelling))

    def test_ordinary_standalone_checks_share_one_shipping_build(self):
        self._automatic_product_jobs()
        steps = self.workflow['jobs']['verify']['steps']
        builds = [s for s in steps if any(line.startswith('flutter build linux ')
                  for line in s.get('run', '').splitlines())]
        self.assertEqual(len(builds), 1)
        commands = [shlex.split(line) for line in builds[0]['run'].splitlines() if line.strip()]
        self.assertEqual(commands[1], ['flutter', 'build', 'linux', '--release'])
        self.assertEqual(commands[0], ['python3', 'tools/git_native_build_receipt.py', 'capture',
                                     'build/linux/x64/release/git-native-source.json'])
        self.assertEqual(commands[2], ['python3', 'tools/git_native_build_receipt.py', 'seal',
                                     'build/linux/x64/release/git-native-source.json',
                                     'build/linux/x64/release/bundle/busymark'])
        self.assertEqual(builds[0]['id'], 'release-build')
        for step in steps:
            if any(command in step.get('run', '') for command in
                   ['--spelling-release-smoke=', '--visualization-release-smoke=',
                    'tools/visualization_smoke.py']):
                self.assertLess(steps.index(builds[0]), steps.index(step))
                self.assertIn("steps.release-build.outcome == 'success'", step['if'])
                self.assertIn('build/linux/x64/release/bundle', step['run'])
        # Static tooling needs its compiler/Python prerequisites, not a passing
        # application build or another check's outcome.
        tooling = next(s for s in steps if 'tools/test_owned_processes.py' in s.get('run', ''))
        self.assertEqual(tooling['if'], "${{ !cancelled() && steps.linux-dependencies.outcome == 'success' }}")

    def test_native_shortcut_metadata_runs_with_compiler_and_display_prerequisites(self):
        steps = self.workflow['jobs']['verify']['steps']
        step = next(s for s in steps if 'tools/test_native_shortcut_metadata.sh' in s.get('run', ''))
        dependencies = next(s for s in steps if s.get('id') == 'linux-dependencies')
        self.assertLess(steps.index(dependencies), steps.index(step))
        self.assertIn("steps.linux-dependencies.outcome == 'success'", step['if'])
        self.assertIn('!cancelled()', step['if'])
        self.assertNotIn('continue-on-error', step)
        commands = [shlex.split(line, comments=True) for line in
                    dependencies['run'].replace('\\\n', '').splitlines()]
        installed = {arg for command in commands
                     if command[:3] == ['sudo', 'apt-get', 'install']
                     for arg in command[3:]}
        self.assertTrue({'clang', 'pkg-config', 'libgtk-3-dev', 'xvfb'}.issubset(installed))
        self.assertEqual(shlex.split(step['run']), [
            'xvfb-run', '-a', 'env', 'GDK_BACKEND=x11',
            'bash', 'tools/test_native_shortcut_metadata.sh',
        ])

    def test_automatic_gtk_probes_have_display_and_build_prerequisites(self):
        steps = self.workflow['jobs']['verify']['steps']
        for script, prerequisite in [
                ('tools/test_gtk_accent.sh', 'linux-dependencies'),
                ('tools/test_native_shortcut_metadata.sh', 'linux-dependencies'),
                ('tools/test_gtk_accent_host.sh', 'release-build')]:
            with self.subTest(script=script):
                matches = [s for s in steps if script in s.get('run', '')]
                self.assertEqual(len(matches), 1)
                step = matches[0]
                self.assertEqual(shlex.split(step['run']),
                                 ['xvfb-run', '-a', 'env', 'GDK_BACKEND=x11', 'bash', script])
                preparation = next(s for s in steps if s.get('id') == prerequisite)
                self.assertLess(steps.index(preparation), steps.index(step))
                self.assertIn(f"steps.{prerequisite}.outcome == 'success'", step['if'])
                self.assertIn('!cancelled()', step['if'])
                self.assertNotIn('continue-on-error', step)

    def test_native_failures_remain_required_and_independent(self):
        ordinary_counts = {}
        for job_name, job in self.native['jobs'].items():
            steps = job['steps']
            ids = {step['id'] for step in steps if 'id' in step}
            for step in steps:
                script = step.get('run', '')
                condition = step.get('if', '')
                for prerequisite in re.findall(r"steps.([\w-]+).outcome == 'success'", condition):
                    self.assertIn(prerequisite, ids)
                    self.assertIn('!cancelled()', condition)
                if 'tools/application_close_smoke.py' in script:
                    self.assertNotIn('continue-on-error', step)
                    self.assertNotIn('|| true', script)
                    # Preserve stress counts, provenance and ordinary closure.
                    if '--plain' in script or '--snap-instance busymark_close' in script:
                        ordinary_counts[job_name] = int(re.search(r'--cycles (\d+)', script)[1])
                        self.assertIn('--expected-engine', script)
        self.assertEqual(ordinary_counts, {'verify': 100, 'snap': 100, 'development-modes': 10})

    def test_development_modes_prepare_locked_dependencies(self):
        steps = self.native['jobs']['development-modes']['steps']
        preparation = [step for step in steps
                       if 'flutter pub get --enforce-lockfile' in
                       step.get('run', '').splitlines()]
        self.assertEqual(len(preparation), 1)
        commands = preparation[0]['run'].splitlines()
        self.assertLess(commands.index('flutter pub get --enforce-lockfile'),
                        commands.index('engine=$(python3 tools/package_root.py busystack_git)'))
        self.assertIn('python3 "$engine/tool/build_runtime.py" --build-dir "$RUNNER_TEMP/git-native"',
                      commands)
        # Clean jobs need dependency resolution before each --no-pub build.
        self.assertIn("steps.flutter-sdk.outcome == 'success'", preparation[0]['if'])
        self.assertIn('!cancelled()', preparation[0]['if'])
        self.assertNotIn('continue-on-error', preparation[0])
        builds = [step for step in steps
                  if step.get('run', '').startswith('flutter build linux ')]
        self.assertEqual(len(builds), 3)
        self.assertIn('--target lib/main.dart', builds[-1]['run'])
        for build in builds:
            with self.subTest(build=build['name']):
                self.assertIn('--no-pub', shlex.split(build['run']))
                self.assertLess(steps.index(preparation[0]), steps.index(build))

    def test_native_runners_prepare_webkit_without_blocking_plain_closes(self):
        for job_name, build_id in [('verify', 'release-build'),
                                   ('development-modes', 'mode-build')]:
            with self.subTest(job=job_name):
                steps = self.native['jobs'][job_name]['steps']
                by_id = {step['id']: step for step in steps if 'id' in step}
                dependencies = by_id['linux-dependencies']
                commands = [shlex.split(line) for line in
                            dependencies['run'].replace('\\\n', '').splitlines()]
                installed = {arg for command in commands
                             if command[:3] == ['sudo', 'apt-get', 'install']
                             for arg in command[3:]}
                self.assertTrue({'apparmor-profiles', 'bubblewrap'}.issubset(installed))
                sandbox = by_id['web-sandbox']
                self.assertLess(steps.index(dependencies), steps.index(sandbox))
                self.assertIn("steps.linux-dependencies.outcome == 'success'", sandbox['if'])
                self.assertIn('bwrap --ro-bind / / --unshare-user --unshare-pid', sandbox['run'])
                self.assertIn('/usr/share/apparmor/extra-profiles/bwrap-userns-restrict', sandbox['run'])
                self.assertNotIn('continue-on-error', sandbox)
                build = by_id[build_id]
                for prerequisite in ['linux-dependencies', 'node', 'flutter-packages']:
                    self.assertLess(steps.index(by_id[prerequisite]), steps.index(build))
                    self.assertIn(f"steps.{prerequisite}.outcome == 'success'", build['if'])
                self.assertNotIn('steps.web-sandbox', build['if'])
                for step in steps:
                    script = step.get('run', '')
                    if 'tools/application_close_smoke.py' in script and '--plain' in script:
                        self.assertNotIn('steps.web-sandbox', step['if'])
                    if '--video ' in script or 'tools/visualization_smoke.py' in script:
                        self.assertLess(steps.index(sandbox), steps.index(step))
                        self.assertIn("steps.web-sandbox.outcome == 'success'", step['if'])

    def test_snap_desktop_types_and_session_dependencies_precede_install(self):
        steps = self.native['jobs']['snap']['steps']
        desktop = next(s for s in steps if s.get('id') == 'strict-desktop')
        commands = [shlex.split(line) for line in
                    desktop['run'].replace('\\\n', '').splitlines()]
        installed = {arg for command in commands
                     if command[:3] == ['sudo', 'apt-get', 'install']
                     for arg in command[3:]}
        self.assertTrue({'xvfb', 'python3-gi', 'gir1.2-gtk-3.0',
                         'dbus-user-session', 'at-spi2-core',
                         'xdg-desktop-portal-gtk'}.issubset(installed))
        self.assertIn("steps.snap-artifact.outcome == 'success'", desktop['if'])
        install = next(s for s in steps if s.get('id') == 'strict-install')
        self.assertLess(steps.index(desktop), steps.index(install))
        for prerequisite in ['snap-artifact', 'strict-desktop']:
            self.assertIn(f"steps.{prerequisite}.outcome == 'success'", install['if'])

    def test_snap_artifact_selection_requires_inspection_and_a_successful_build(self):
        steps = self.native['jobs']['snap']['steps']
        selection = next(s for s in steps if s.get('id') == 'snap-artifact')
        inspection = next(s for s in steps if s.get('id') == 'snap-inspection')
        self.assertLess(steps.index(inspection), steps.index(selection))
        self.assertIn('apt-get install -y squashfs-tools', inspection['run'])
        self.assertIn("steps.snap-inspection.outcome == 'success'", selection['if'])
        self.assertIn("steps.snapcraft.outcome == 'success'", selection['if'])
        self.assertIn("steps.snapcraft-retry.outcome == 'success'", selection['if'])
        for scenario in ['primary', 'retry', 'stale', 'foreign', 'wrong-recipe',
                         'missing-recipe', 'missing', 'failed']:
            with self.subTest(scenario=scenario), tempfile.TemporaryDirectory() as temp:
                root = Path(temp)
                workspace, run_temp = root / 'workspace', root / 'runner'
                workspace.mkdir()
                run_temp.mkdir()
                (workspace / 'snap').mkdir()
                recipe = workspace / 'snap/snapcraft.yaml'
                recipe.write_text('name: owned-control\nconfinement: strict\n')
                marker = run_temp / 'busymark-snap-build-start'
                marker.touch()
                os.utime(marker, (1, 1))
                artifact = (root if scenario == 'foreign' else workspace) / 'candidate.snap'
                artifact.write_bytes(b'controlled artifact')
                if scenario == 'stale':
                    os.utime(artifact, (0, 0))
                if scenario == 'missing':
                    artifact.unlink()
                bin_dir = root / 'bin'
                bin_dir.mkdir()
                unsquashfs = bin_dir / 'unsquashfs'
                unsquashfs.write_text('#!/bin/sh\ncat "$CONTROL_RECIPE"\n')
                unsquashfs.chmod(0o700)
                wrong = root / 'wrong.yaml'
                wrong.write_text('name: different-control\n')
                embedded = {'wrong-recipe': wrong, 'missing-recipe': root / 'absent.yaml'}
                env = {**os.environ, 'PATH': str(bin_dir) + ':' + os.environ['PATH'],
                       'GITHUB_WORKSPACE': str(workspace), 'RUNNER_TEMP': str(run_temp),
                       'GITHUB_OUTPUT': str(root / 'output'), 'PRIMARY_SNAP': str(artifact),
                       'PRIMARY_OUTCOME': 'failure' if scenario in ['retry', 'failed'] else 'success',
                       'RETRY_SNAP': str(artifact), 'RETRY_OUTCOME': 'success' if scenario == 'retry' else 'failure',
                       'CONTROL_RECIPE': str(embedded.get(scenario, recipe))}
                result = subprocess.run(['bash', '-euc', selection['run']], cwd=workspace,
                                        env=env, capture_output=True, text=True, timeout=10)
                self.assertEqual(result.returncode == 0, scenario in ['primary', 'retry'],
                                 result.stdout + result.stderr)
                output = root / 'output'
                if result.returncode == 0:
                    self.assertEqual(output.read_text(), f'snap={artifact.resolve()}\n')
                    self.assertEqual((run_temp / 'core26-build/snapcraft.yaml').read_bytes(),
                                     recipe.read_bytes())
                else:
                    self.assertFalse(output.exists())

    def test_all_ci_snap_builds_provide_build_info_after_sudo(self):
        steps = {step['id']: step for step in self.native['jobs']['snap']['steps']
                 if 'id' in step}
        for name in ['snapcraft', 'snapcraft-retry', 'close-fixture-snap']:
            self.assertEqual(steps[name]['run'], 'bash tools/pack_core26_ci_snap.sh')
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            sudo = root / 'sudo'
            sudo.write_text('''#!/usr/bin/env bash
                set -eu
                if [[ "$*" == *' -- /snap/bin/snapcraft clean --use-lxd' ]]; then
                    touch "$PWD/cleaned"
                    exit 0
                fi
                [[ -f "$PWD/cleaned" && ! -f "$PWD/busymark_stale.snap" ]]
                [[ "$*" == *' -- env SNAPCRAFT_BUILD_INFO=1 /snap/bin/snapcraft pack --use-lxd --verbosity=debug' ]]
                touch "$PWD/busymark_fresh.snap"
            ''')
            sudo.chmod(0o700)
            (root / 'busymark_stale.snap').touch()
            output = root / 'output'
            env = {**os.environ, 'PATH': str(root) + ':' + os.environ['PATH'],
                   'GITHUB_OUTPUT': str(output)}
            subprocess.run(['bash', ROOT / 'tools/pack_core26_ci_snap.sh'], cwd=root,
                           env=env, check=True, capture_output=True, timeout=10)
            self.assertEqual(output.read_text(), f'snap={root / "busymark_fresh.snap"}\n')

    def test_parallel_snap_setup_is_shared_and_required_by_every_named_install(self):
        steps = self.native['jobs']['snap']['steps']
        setup = [step for step in steps
                 if step.get('run', '').strip() ==
                 'sudo snap set system experimental.parallel-instances=true']
        self.assertEqual(len(setup), 1, 'Parallel-instance setup must be a shared step')
        setup = setup[0]
        self.assertNotIn('continue-on-error', setup)
        fixture_build = next(step for step in steps if step.get('id') == 'close-fixture-snap')
        self.assertLess(steps.index(fixture_build), steps.index(setup))
        self.assertEqual(fixture_build['working-directory'],
                         '${{ runner.temp }}/strict-compiled-close-source')
        ordinary = [
            step for step in steps
            if re.search(r'\bsnap run (?:--shell )?busymark\b(?!_)', step.get('run', ''))
        ]
        self.assertTrue(ordinary)
        for step in ordinary:
            self.assertLess(steps.index(step), steps.index(setup), step['name'])
        prerequisite = f"steps.{setup['id']}.outcome == 'success'"
        installs = [step for step in steps
                    if re.search(r'\bsnap install\b[^\n]*--name=', step.get('run', ''))]
        self.assertEqual(len(installs), 2)
        for install in installs:
            with self.subTest(install=install['name']):
                self.assertLess(steps.index(setup), steps.index(install))
                self.assertIn(prerequisite, install.get('if', ''))
                self.assertIn('!cancelled()', install['if'])

    def test_snap_launches_keep_the_systemd_user_session_bus(self):
        steps = self.native['jobs']['snap']['steps']
        sessions = [step for step in steps if step.get('id') == 'strict-session']
        self.assertEqual(len(sessions), 1)
        session = sessions[0]
        dependencies = next(step for step in steps
                            if 'apt-get install' in step.get('run', '') and 'dbus-user-session' in step['run'])
        packages = [shlex.split(line) for line in dependencies['run'].splitlines()]
        self.assertTrue(any(command[:3] == ['sudo', 'apt-get', 'install'] and
                            'dbus-user-session' in command[3:] for command in packages))
        self.assertLess(steps.index(dependencies), steps.index(session))
        self.assertIn('sudo systemctl start "user@${session_uid}.service"', session['run'])
        self.assertIn('test -S "$runtime_dir/bus"', session['run'])
        self.assertIn('DBUS_SESSION_BUS_ADDRESS=unix:path=$runtime_dir/bus', session['run'])
        self.assertIn('XDG_RUNTIME_DIR=$runtime_dir', session['run'])
        self.assertIn('"$GITHUB_ENV"', session['run'])
        self.assertIn('Xvfb -displayfd 3', session['run'])
        self.assertIn('systemctl --user import-environment DISPLAY', session['run'])
        self.assertIn('systemctl --user start at-spi-dbus-bus.service', session['run'])
        self.assertIn('xdg-desktop-portal-gtk.service xdg-desktop-portal.service', session['run'])
        self.assertIn('--method org.a11y.atspi.Registry.GetRegisteredEvents', session['run'])
        self.assertNotIn('continue-on-error', session)
        cleanup = next(step for step in steps if step.get('name') == 'Stop strict-Snap desktop session')
        self.assertEqual(cleanup['if'], 'always()')
        self.assertGreater(steps.index(cleanup), steps.index(session))
        self.assertIn('kill "$display_pid"', cleanup['run'])
        launches = [step for step in steps if 'snap run' in step.get('run', '') or
                    'tools/application_close_smoke.py' in step.get('run', '')]
        self.assertTrue(launches)
        for launch in launches:
            with self.subTest(launch=launch['name']):
                self.assertLess(steps.index(session), steps.index(launch))
                self.assertIn("steps.strict-session.outcome == 'success'", launch['if'])
                self.assertNotIn('dbus-run-session', launch['run'])

    def test_shell_steps_parse(self):
        for workflow in [self.workflow, self.native]:
            for job in workflow['jobs'].values():
                for step in job.get('steps', []):
                    if 'run' in step:
                        script = re.sub(r'\$\{\{.*?\}\}', 'owned-placeholder', step['run'])
                        subprocess.run(['bash', '-n'], input=script, text=True, check=True)


class BundleInstallTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.source = self.root / 'source'
        self.source.mkdir()
        self.build = self.root / 'build'
        self.bundle = self.build / 'bundle'
        (self.source / 'payload').write_text('installed')
        # Exercise the maintained module without needing Flutter or plugins.
        (self.source / 'CMakeLists.txt').write_text(f'''
cmake_minimum_required(VERSION 3.13)
project(bundle_control NONE)
include("{ROOT / 'linux/cmake/BundleInstall.cmake'}")
if(FAIL_AFTER_DEFAULT)
  message(FATAL_ERROR "Controlled dependency failure")
endif()
busymark_clean_default_bundle()
install(FILES payload DESTINATION "${{CMAKE_INSTALL_PREFIX}}/data" COMPONENT Runtime)
''')
        self.env = dict(os.environ)
        self.env.pop('CMAKE_INSTALL_PREFIX', None)

    def cmake(self, *args, success=True, environment=None):
        result = subprocess.run(['cmake', *map(str, args)], env=environment or self.env,
                                capture_output=True, text=True, timeout=20)
        self.assertEqual(result.returncode == 0, success, result.stdout + result.stderr)

    def sentinel(self, directory):
        directory.mkdir(parents=True, exist_ok=True)
        target = directory / 'preserve'
        target.write_text('unrelated')
        return target

    def test_default_bundle_cleanup_preserves_siblings(self):
        self.cmake('-S', self.source, '-B', self.build)
        stale = self.sentinel(self.bundle)
        sibling = self.sentinel(self.build / 'unrelated')
        self.cmake('--install', self.build)
        self.assertFalse(stale.exists())
        self.assertEqual(sibling.read_text(), 'unrelated')
        self.assertEqual((self.bundle / 'data/payload').read_text(), 'installed')

    def test_explicit_prefix_does_not_clean_either_destination(self):
        custom = self.root / 'custom-stage'
        self.cmake('-S', self.source, '-B', self.build, f'-DCMAKE_INSTALL_PREFIX={custom}')
        original = self.sentinel(self.bundle)
        existing = self.sentinel(custom)
        self.cmake('--install', self.build)
        self.assertEqual(original.read_text(), 'unrelated')
        self.assertEqual(existing.read_text(), 'unrelated')
        self.assertEqual((custom / 'data/payload').read_text(), 'installed')

    def test_destdir_does_not_clean_the_real_bundle_or_staged_files(self):
        self.cmake('-S', self.source, '-B', self.build)
        destdir = self.root / 'destdir'
        staged = destdir / self.bundle.relative_to(self.bundle.anchor)
        original = self.sentinel(self.bundle)
        existing = self.sentinel(staged)
        self.cmake('--install', self.build, environment={**self.env, 'DESTDIR': str(destdir)})
        self.assertEqual(original.read_text(), 'unrelated')
        self.assertEqual(existing.read_text(), 'unrelated')
        self.assertEqual((staged / 'data/payload').read_text(), 'installed')

    def test_failed_first_configure_retains_the_safe_default(self):
        self.cmake('-S', self.source, '-B', self.build, '-DFAIL_AFTER_DEFAULT=ON', success=False)
        self.assertIn(f'CMAKE_INSTALL_PREFIX:PATH={self.bundle}',
                      (self.build / 'CMakeCache.txt').read_text())
        self.cmake('-S', self.source, '-B', self.build, '-DFAIL_AFTER_DEFAULT=OFF')
        self.cmake('--install', self.build)
        self.assertEqual((self.bundle / 'data/payload').read_text(), 'installed')


if __name__ == '__main__':
    unittest.main()
