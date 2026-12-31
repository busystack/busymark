#!/usr/bin/python3
"""Verify offline speech and cancellation through an ordinary strict Snap launch."""
import argparse
from html.parser import HTMLParser
import hashlib
import os
from pathlib import Path
from urllib.parse import unquote, urlsplit

from audio_desktop_smoke import (
    DesktopApp, healthy_exit, measure, run, until, validate_desktop, write_report,
)
from owned_processes import ProcessHandle, process_state


NARRATION = ('Maya Chen counted forty-two pages in the notebook. She folded the last page '
             'carefully before taking the notebook across the footbridge.')


class AudioElements(HTMLParser):
    def __init__(self):
        super().__init__()
        self.elements = []

    def handle_starttag(self, tag, attributes):
        if tag == 'audio':
            self.elements.append(dict(attributes))


def installed_audio(document):
    elements = AudioElements()
    elements.feed(document.read_text(encoding='utf-8'))
    if not elements.elements:
        return None
    if len(elements.elements) != 1:
        raise ValueError('Generating once did not insert exactly one audio element')
    attributes = elements.elements[0]
    src = urlsplit(attributes.get('src', ''))
    if ('controls' not in attributes or attributes.get('preload') != 'none'
            or src.scheme or src.netloc or not src.path or src.path.startswith('/')):
        raise ValueError('Generated audio markup is not portable HTML')
    attached = (document.parent / unquote(src.path)).resolve(strict=True)
    if not attached.is_relative_to(document.parent) or attached.suffix != '.wav':
        raise ValueError('Generation published audio outside its fixture or without WAV output')
    return attached


def assert_offline():
    connections = run('snap', 'connections', 'busymark').stdout.decode().splitlines()
    if not any(line.split()[:3] == ['network', 'busymark:network', '-'] for line in connections):
        raise RuntimeError('Offline speech requires the test Snap network plug disconnected')


def speech_temps():
    result = run('snap', 'run', '--shell', 'busymark', '-c',
                 'find "${TMPDIR:-/tmp}" -maxdepth 1 -type d -name "busymark-speech-*" -print')
    return set(result.stdout.decode().splitlines())


def observe_piper_worker(app):
    children = app.tracker.outstanding(children_only=True)
    for state in children:
        try:
            with ProcessHandle(state['pid']) as process:
                if process.state(state['identity'])['status'] != 'running':
                    continue
                args = process.read('cmdline').split(b'\0')
                if len(args) >= 4 and b'PiperVoice.load' in args[-3] and args[-2].endswith(b'.onnx'):
                    return state
        except (FileNotFoundError, ProcessLookupError):
            continue
    return None


def verify_signal(path):
    signal = measure(path)
    if signal['rms'] < 100 or signal['nonzero'] < 8000:
        raise ValueError('The speech signal is absent or unusable')
    with path.open('rb') as audio:
        signal['sha256'] = hashlib.file_digest(audio, 'sha256').hexdigest()
    return signal


def open_read_aloud(app, *, palette=False):
    if palette:
        app.palette('Read aloud')
    else:
        app.accessibility('click', 'Main menu', role='button')
        app.accessibility('wait', 'Read aloud', role='menu item')
        app.accessibility('gone', 'Insert audio', role='menu item')
        app.accessibility('gone', 'Generate audio', role='menu item')
        app.accessibility('click', 'Read aloud', role='menu item')
    app.accessibility('wait', 'Read aloud', role='panel')
    app.accessibility('wait', 'Play', role='button')
    app.accessibility('gone', 'Save audio', role='button')
    app.accessibility('gone', 'Cancel synthesis', role='button')
    if app.streams():
        raise RuntimeError('Opening Read Aloud started playback without an explicit action')


def select_speech_engine(app, engine):
    # The provider selector exposes its value separately from its accessible
    # name. Exercise the actual menu before asking BusyMark to play.
    app.accessibility('click', 'Speech provider', role='button', seconds=12)
    app.accessibility('click', {'espeak': 'eSpeak NG', 'piper': 'Piper'}[engine])


def open_save_chooser(app):
    app.accessibility('click', 'Save audio', role='button')
    app.accessibility('wait', 'Save audio', role='file chooser')


def choose_recording(app, destination):
    open_save_chooser(app)
    app.accessibility('focused', role='text')
    app.chooser_input('key', '--clearmodifiers', 'ctrl+a')
    app.chooser_input('type', '--clearmodifiers', '--delay', '20', '--file', '/dev/stdin',
                      input=os.fsencode(destination))
    app.chooser_input('key', 'Return')
    app.accessibility('gone', 'Save audio', role='file chooser')
    until(destination.is_file, 12, 'The selected WAV was not saved')


def close_read_aloud(app):
    if app.backend == 'wayland':
        # Use the compositor seat to dismiss the focused Flutter dialog.
        # Stopping playback can replace its accessible button subtree.
        app.key('Escape')
    else:
        app.accessibility('click', 'Close', role='button')
    app.accessibility('gone', 'Read aloud', role='panel')


def exercise(app, document, report):
    original = document.read_bytes()
    open_read_aloud(app, palette=app.backend == 'x11')
    select_speech_engine(app, report['engine'])
    app.accessibility('click', 'Play', role='button')
    app.accessibility('wait', 'Save audio', seconds=50)
    until(app.playing, 8, 'Generated audio did not play')
    monitor = document.parent / 'monitor.wav'
    app.record(monitor, 2)
    report['generatedPlayback'] = verify_signal(monitor)

    open_save_chooser(app)
    report['openedNativeSaveBeforeCancel'] = True
    app.chooser_input('key', 'Escape')
    app.accessibility('gone', 'Save audio', role='file chooser')
    app.accessibility('wait', 'Save audio', role='button')
    if document.read_bytes() != original or set(document.parent.rglob('*.wav')) != {monitor}:
        raise RuntimeError('Cancelling the save changed the document or published audio')
    report['cancelledNativeSaveKeptResult'] = True

    selected = document.parent / 'recordings' / 'chosen narration.wav'
    selected.parent.mkdir()
    choose_recording(app, selected)
    report['explicitSave'] = verify_signal(selected)
    if document.read_bytes() != original:
        raise RuntimeError('Saving audio changed the document')

    app.accessibility('click', 'Insert audio', role='button')
    app.accessibility('gone', 'Save audio', seconds=20)
    if app.backend == 'wayland':
        app.menu('Save')
    else:
        app.key('ctrl+s')
    recording = until(lambda: installed_audio(document), 12, 'The inserted reference was not saved')
    if recording != selected or set(document.parent.rglob('*.wav')) != {monitor, selected}:
        raise RuntimeError('Inserting audio did not reuse just the explicitly saved recording')
    report['reusedRecording'] = str(recording.relative_to(document.parent))
    report['insertedAudio'] = verify_signal(recording)
    if report['insertedAudio']['sha256'] != report['explicitSave']['sha256']:
        raise RuntimeError('Inserting audio changed the selected recording')
    if report['insertedAudio']['sampleRate'] != 24000:
        raise RuntimeError('The recording does not use the shared WAV format')
    saved = document.read_text(encoding='utf-8')
    if NARRATION not in saved:
        raise RuntimeError('Audio insertion did not preserve its text equivalent')
    until(lambda: not app.streams(), 8, 'Inserting audio did not close its preview stream')
    if app.streams():
        raise RuntimeError('A stream remained before explicit narration')
    open_read_aloud(app)
    app.accessibility('click', 'Play', role='button')
    until(app.playing, 30, 'Narration never began playing')
    report['readAloudPlayed'] = True
    app.accessibility('click', 'Stop narration', role='button')
    until(lambda: not app.streams(), 8, 'Stop narration did not release playback')
    report['readAloudStopped'] = True
    close_read_aloud(app)
    report['readAloudPreservedDocument'] = document.read_text(encoding='utf-8') == saved
    if not report['readAloudPreservedDocument']:
        raise RuntimeError('Read aloud changed the saved document')


def exercise_cancellation(app, document, report):
    source_before = document.read_bytes()
    open_read_aloud(app, palette=app.backend == 'x11')
    select_speech_engine(app, report['engine'])
    app.accessibility('click', 'Play', role='button')
    worker = until(lambda: observe_piper_worker(app), 15, 'No owned Piper synthesis worker was observed')
    app.accessibility('click', 'Cancel synthesis', role='button')
    app.accessibility('gone', 'Cancel synthesis', seconds=20)
    app.accessibility('wait', 'Play', role='button')
    until(lambda: process_state(worker['pid'], worker['identity'])['status'] in ('gone', 'reused'),
          8, 'Piper worker remained after synthesis cancellation')
    app.accessibility('gone', 'Save audio')
    if app.streams() or document.read_bytes() != source_before or list(document.parent.rglob('*.wav')):
        raise RuntimeError('Cancelled synthesis retained playback, modified the document or published audio')
    report['cancelledOwnedPiperWorker'] = worker
    close_read_aloud(app)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', required=True, type=Path)
    parser.add_argument('--sink', required=True)
    parser.add_argument('--engine', required=True, choices=['espeak', 'piper'])
    parser.add_argument('--backend', required=True, choices=['x11', 'wayland'])
    parser.add_argument('--cancel-synthesis', action='store_true')
    args = parser.parse_args()
    if args.cancel_synthesis and args.engine != 'piper':
        parser.error('The active synthesis cancellation fixture uses Piper')
    args.output.mkdir()
    root = args.output.resolve()
    # Enter a readable location before the native GTK chooser opens. A test
    # invocation can inherit /root after changing to its disposable user.
    os.chdir(root)
    report = {'engine': args.engine, 'cancelSynthesis': args.cancel_synthesis, 'backend': args.backend}
    document = root / 'probe.md'
    text = '\n\n'.join([NARRATION] * 32) if args.cancel_synthesis else NARRATION
    document.write_text(f'# Speech qualification\n\n{text}\n', encoding='utf-8')
    try:
        validate_desktop(args.backend, args.sink)
        assert_offline()
        report['strictNetworkDisconnected'] = True
        baseline = speech_temps()
        with DesktopApp(['snap', 'run', 'busymark'], root, args.sink, args.backend, True, report) as app:
            try:
                app.launch(document)
                if app.backend == 'wayland':
                    app.focus_wayland_seat()
                if args.cancel_synthesis:
                    exercise_cancellation(app, document, report)
                else:
                    exercise(app, document, report)
                until(lambda: not speech_temps() - baseline, 8, 'Speech left temporary audio after dialog close')
                report['noSpeechTempsAfterDialogClose'] = True
                app.close()
            except Exception:
                if app.pid is not None and app.process.poll() is None:
                    try:
                        app.accessibility('dump', seconds=1)
                    except Exception as observation_error:
                        report['accessibilityObservationError'] = repr(observation_error)
                raise
        report['remainingSpeechTemps'] = sorted(speech_temps() - baseline)
    except Exception as error:
        report['error'] = repr(error)
    report['ok'] = healthy_exit(report) and report.get('remainingSpeechTemps') == []
    return write_report(root / 'report.json', report)


if __name__ == '__main__':
    raise SystemExit(main())
