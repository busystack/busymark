#!/usr/bin/env python3
"""Stage a file through the archived BusyMark UI and record its Git subprocess."""

import argparse
import ctypes
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile
import time

import gi

gi.require_version('Atspi', '2.0')
from gi.repository import Atspi, GLib

from application_close_smoke import Desktop
from git_native_desktop import owned_accessible_nodes


def wait_for(probe, description, seconds=30):
    deadline = time.monotonic() + seconds
    while time.monotonic() < deadline:
        result = probe()
        if result:
            return result
        time.sleep(.2)
    raise RuntimeError(f'Timed out waiting for {description}')


def visible_control(pid, name, role):
    try:
        nodes = owned_accessible_nodes(Atspi.get_desktop(0), pid)
        return next((node for node in nodes if node.get_name() == name
                     and (role is None or node.get_role_name() == role)
                     and node.get_state_set().contains(Atspi.StateType.SHOWING)), None)
    except (GLib.Error, RuntimeError):
        # The application can replace rows while refreshing Git status.
        return None


class DesktopInput:
    def __init__(self, desktop, window):
        self.x, self.display = desktop.x, desktop.display
        self.xtest = ctypes.CDLL('libXtst.so.6')
        self.x.XSetInputFocus.argtypes = [ctypes.c_void_p, ctypes.c_ulong, ctypes.c_int, ctypes.c_ulong]
        self.x.XResizeWindow.argtypes = [ctypes.c_void_p, ctypes.c_ulong, ctypes.c_uint, ctypes.c_uint]
        self.x.XKeysymToKeycode.argtypes = [ctypes.c_void_p, ctypes.c_ulong]
        self.x.XStringToKeysym.argtypes = [ctypes.c_char_p]
        self.x.XStringToKeysym.restype = ctypes.c_ulong
        self.xtest.XTestFakeKeyEvent.argtypes = [ctypes.c_void_p, ctypes.c_uint, ctypes.c_int, ctypes.c_ulong]
        self.xtest.XTestFakeMotionEvent.argtypes = [
            ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_ulong]
        self.xtest.XTestFakeButtonEvent.argtypes = [ctypes.c_void_p, ctypes.c_uint, ctypes.c_int, ctypes.c_ulong]
        self.x.XResizeWindow(self.display, window.get_xid(), 1520, 940)
        self.x.XSetInputFocus(self.display, window.get_xid(), 1, 0)
        self.x.XFlush(self.display)

    def key(self, *symbols):
        codes = [self.x.XKeysymToKeycode(self.display, self.x.XStringToKeysym(symbol.encode()))
                 for symbol in symbols]
        if not all(codes):
            raise RuntimeError(f'Unable to map X11 keys {symbols}')
        for code in codes:
            self.xtest.XTestFakeKeyEvent(self.display, code, 1, 0)
        for code in reversed(codes):
            self.xtest.XTestFakeKeyEvent(self.display, code, 0, 0)
        self.x.XFlush(self.display)

    def click_at(self, control, button):
        bounds = control.get_component_iface().get_extents(Atspi.CoordType.SCREEN)
        if bounds.width <= 0 or bounds.height <= 0:
            raise RuntimeError('Git control has no visible screen bounds')
        self.xtest.XTestFakeMotionEvent(self.display, 0, bounds.x + bounds.width // 2,
                                      bounds.y + bounds.height // 2, 0)
        self.xtest.XTestFakeButtonEvent(self.display, button, 1, 30)
        self.xtest.XTestFakeButtonEvent(self.display, button, 0, 80)
        self.x.XFlush(self.display)


def verify_trace(evidence, packaged_git):
    git_core = packaged_git.parents[1] / 'libexec/git-core/git'
    processes = []
    for trace in evidence.glob('standalone-git-exec.*'):
        for line in trace.read_text().splitlines():
            match = re.search(r'^execve\("([^"]+)", (\[.*\]), .* = 0$', line)
            if match and Path(match[1]).name == 'git':
                executable = Path(match[1])
                # Git can re-exec itself via its packaged git-core hardlink.
                if executable != packaged_git and not (
                        executable == git_core and git_core.samefile(packaged_git)):
                    raise RuntimeError(f'BusyMark launched Git outside its archive: {match[1]}')
                if executable == packaged_git:
                    processes.append(match[2])
    for argument in ['--version', 'add']:
        if not any(f'"{argument}"' in arguments for arguments in processes):
            raise RuntimeError(f'BusyMark did not run packaged Git with {argument!r}')
    return len(processes)


def exercise(binary, evidence, profile):
    repository = profile / 'workspace'
    repository.mkdir()
    packaged_git = binary.parent / 'libexec/git-runtime/bin/git'
    env = dict(os.environ, GDK_BACKEND='x11', NO_AT_BRIDGE='0',
               GTK_MODULES='gail:atk-bridge', GSETTINGS_BACKEND='keyfile',
               LIBGL_ALWAYS_SOFTWARE='1', GIT_CONFIG_NOSYSTEM='1')
    for key in ('BUSYSTACK_GIT_EXECUTABLE', 'BUSYSTACK_GIT_HELPER_PATH',
                'BUSYSTACK_TEST_GIT', 'BUSYSTACK_TEST_GIT_256',
                'BUSYMARK_RELEASE_SMOKE', 'WAYLAND_DISPLAY'):
        env.pop(key, None)
    for key in ('XDG_CONFIG_HOME', 'XDG_DATA_HOME', 'XDG_CACHE_HOME',
                'XDG_STATE_HOME', 'XDG_RUNTIME_DIR'):
        path = profile / key.lower()
        path.mkdir(mode=0o700)
        env[key] = str(path)
    env['GIT_CONFIG_GLOBAL'] = os.devnull
    settings = Path(env['XDG_DATA_HOME']) / 'io.busystack.busymark/settings.json'
    settings.parent.mkdir()
    settings.write_text(json.dumps({
        'localeTag': 'en', 'autoSave': False, 'sidebarVisible': True,
        'documentViewMode': 'source', 'trustedGitWorkspacePaths': [str(repository)],
    }))

    def git(*args):
        return subprocess.check_output([str(packaged_git), '-C', str(repository), *args],
                                       env=env, text=True, timeout=10).strip()

    version = git('--version')
    git('init', '-b', 'main')
    document = repository / 'notes.md'
    document.write_text('# Standalone Git fixture\n')
    git('add', document.name)
    git('-c', 'user.name=Release fixture', '-c', 'user.email=fixture@example.invalid',
        'commit', '--no-gpg-sign', '-m', 'Initial fixture')
    document.write_text('# Standalone Git fixture\n\nStage this change through BusyMark.\n')

    trace = evidence / 'standalone-git-exec'
    Atspi.init()
    Atspi.set_timeout(3000, 5000)
    with (evidence / 'standalone-git-app.log').open('w') as log:
        # Detached tracing keeps the launched application's PID available to
        # AT-SPI. Only its subprocesses enter the trace, including Git.
        app = subprocess.Popen(
            ['strace', '-D', '-ff', '-e', 'trace=execve', '-s', '1024', '-o',
             str(trace), str(binary), str(repository)], env=env, stdout=log, stderr=log)
        try:
            def control(name, role=None):
                return wait_for(lambda: visible_control(app.pid, name, role), name)

            desktop = Desktop()
            desktop.Gdk.init([])
            window = wait_for(lambda: desktop.window(app.pid, require_normal=True), 'app window')
            inputs = DesktopInput(desktop, window)
            control('Sidebar view (Ctrl+Shift+F9)', 'button')
            # Let the native shortcut registration finish as the first frame
            # maps and the window receives focus.
            time.sleep(2)
            inputs.key('Control_L', 'Shift_L', 'F9')
            control('Commit', 'check menu item')
            inputs.key('c')
            control('Unstaged')
            inputs.click_at(control(document.name, 'table cell'), 3)
            stage = control('Stage file', 'menu item')
            if not stage.get_action_iface().do_action(0):
                inputs.click_at(stage, 1)
            staged = wait_for(lambda: git('diff', '--cached', '--name-only'), 'a staged file')
            if staged != document.name or git('diff', '--name-only'):
                raise RuntimeError(f'Unexpected index or worktree state after staging: {staged!r}')
            desktop.close(window)
            if app.wait(timeout=20) != 0:
                raise RuntimeError('Archived BusyMark exited with an error')
        finally:
            if app.poll() is None:
                app.kill()
                app.wait(timeout=10)

    executions = verify_trace(evidence, packaged_git)
    report = {'git': str(packaged_git), 'version': version,
              'gitExecutions': executions, 'stagedFile': staged}
    (evidence / 'standalone-git.json').write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps(report), flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('binary', type=Path)
    parser.add_argument('evidence', type=Path)
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix='busymark-archived-git-') as profile:
        exercise(args.binary.resolve(strict=True), args.evidence.resolve(strict=True), Path(profile))


if __name__ == '__main__':
    main()
