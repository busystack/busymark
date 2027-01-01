import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../ai/ai_http_transport.dart';
import '../ai/ai_models.dart';
import 'local_speech_process.dart';
import 'speech_http.dart';
import 'speech_pcm.dart';
import 'speech_provider.dart';

abstract final class PiperRuntime {
  static String executable() {
    final snap = Platform.environment['SNAP'];
    if (snap != null) return p.join(snap, 'bin', 'busymark-piper-python');
    final bundled = p.join(
      p.dirname(Platform.resolvedExecutable),
      'bin',
      'busymark-piper-python',
    );
    return File(bundled).existsSync() ? bundled : 'python3';
  }

  static Future<void> validateVoice(
    File model,
    AiCancellationToken token,
  ) async {
    final session = await open(executable(), model, 1, token);
    try {
      await session.synthesize('Test.', cancellationToken: token);
    } finally {
      await session.close();
    }
  }

  static Future<SpeechSession> open(
    String python,
    File model,
    double speed,
    AiCancellationToken token,
  ) async {
    final worker = _PiperSession(
      await startSpeechProcess(
        python,
        ['-u', '-c', _piperWorker, model.path],
        token,
        engine: 'Piper',
      ),
      speed,
    );
    try {
      await worker.ready(token);
      return worker;
    } on Object {
      await worker.close();
      rethrow;
    }
  }

  static const _piperWorker = r'''
import base64, io, json, sys, wave
from piper import PiperVoice, SynthesisConfig

voice = PiperVoice.load(sys.argv[1], use_cuda=False)
print('ready', flush=True)
for line in sys.stdin:
    payload = json.loads(line)
    out = io.BytesIO()
    with wave.open(out, 'wb') as wav:
        voice.synthesize_wav(
            payload['text'],
            wav,
            syn_config=SynthesisConfig(length_scale=1.0 / payload['speed']),
        )
    print(base64.b64encode(out.getbuffer()).decode('ascii'), flush=True)
''';
}

class _PiperSession implements SpeechSession {
  _PiperSession(this.process, this.speed)
    : _reader = StreamIterator(
        process.stdout
            .transform(utf8.decoder)
            .transform(const _BoundedSpeechLines(24 * 1024 * 1024)),
      ) {
    unawaited(process.stderr.drain<void>());
  }

  final Process process;
  final double speed;
  final StreamIterator<String> _reader;
  bool _closed = false;

  Future<String> _read(AiCancellationToken token, AiDeadline deadline) async {
    if (!await moveNextWithDeadline(
      _reader,
      token,
      deadline,
      timeoutMessage: 'Piper did not respond in time.',
    )) {
      throw const AiException(
        AiFailureCode.rejected,
        'Piper could not load the voice or synthesize the supplied text.',
      );
    }
    return _reader.current;
  }

  Future<void> ready(AiCancellationToken token) async {
    if (await _read(token, AiDeadline(const Duration(seconds: 40))) !=
        'ready') {
      invalidSpeechResponse();
    }
  }

  @override
  Future<SpeechChunk> synthesize(
    String text, {
    String? language,
    required AiCancellationToken cancellationToken,
    SpeechRequestUsage? requestUsage,
  }) async {
    cancellationToken.throwIfCancelled();
    final deadline = AiDeadline(const Duration(seconds: 95));
    process.stdin.writeln(jsonEncode({'text': text, 'speed': speed}));
    await deadline.wait(
      process.stdin.flush(),
      cancellationToken,
      timeoutMessage: 'Piper did not accept the speech request in time.',
    );
    final data = await _read(cancellationToken, deadline);
    return SpeechChunk(decodeSpeechWave(decodeSpeechBase64(data)));
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    process.kill();
    await _reader.cancel();
    await waitForSpeechProcess(process);
    try {
      await process.stdin.close();
    } on IOException {
      // Cancellation can close the pipe before the owner does.
    }
  }
}

class _BoundedSpeechLines extends StreamTransformerBase<String, String> {
  const _BoundedSpeechLines(this.maximum);
  final int maximum;

  @override
  Stream<String> bind(Stream<String> stream) async* {
    final line = StringBuffer();
    await for (final chunk in stream) {
      var start = 0;
      while (start < chunk.length) {
        final separator = chunk.indexOf('\n', start);
        final end = separator < 0 ? chunk.length : separator;
        if (line.length + end - start > maximum) invalidSpeechResponse();
        line.write(chunk.substring(start, end));
        if (separator < 0) break;
        yield line.toString();
        line.clear();
        start = separator + 1;
      }
    }
    if (line.isNotEmpty) invalidSpeechResponse();
  }
}
