import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../ai/ai_models.dart';
import 'local_speech_process.dart';
import 'piper_runtime.dart';
import 'piper_voice_store.dart';
import 'speech_pcm.dart';
import 'speech_provider.dart';

class EspeakSpeechProvider implements SpeechProvider, SpeechSession {
  EspeakSpeechProvider(this.options, {String? executable})
    : executable =
          executable ??
          (Platform.environment['SNAP'] == null
              ? 'espeak-ng'
              : p.join(
                  Platform.environment['SNAP']!,
                  'usr',
                  'bin',
                  'espeak-ng',
                ));

  final SpeechOptions options;
  final String executable;

  @override
  int get maximumInputBytes => 5000;

  @override
  Future<SpeechCatalog> discover(AiCancellationToken cancellationToken) async {
    try {
      final result = await runSpeechProcess(
        executable,
        ['--voices'],
        '',
        cancellationToken,
        limit: 512 * 1024,
      );
      final voices = <String, SpeechChoice>{};
      for (final line
          in const LineSplitter().convert(utf8.decode(result)).skip(1)) {
        final fields = line.trim().split(RegExp(r'\s+'));
        if (fields.length < 5 || int.tryParse(fields.first) == null) continue;
        final id = fields[1];
        voices.putIfAbsent(
          id,
          () => SpeechChoice(
            id,
            fields[3].replaceAll('_', ' '),
            language: id,
            locality: SpeechLocality.offline,
          ),
        );
      }
      return SpeechCatalog(voices: List.unmodifiable(voices.values));
    } on AiException catch (error) {
      if (error.code == AiFailureCode.cancelled) rethrow;
      return SpeechCatalog(unavailableReason: error.message);
    }
  }

  @override
  Future<SpeechSession> open(AiCancellationToken cancellationToken) async {
    cancellationToken.throwIfCancelled();
    return this;
  }

  @override
  Future<SpeechChunk> synthesize(
    String text, {
    String? language,
    required AiCancellationToken cancellationToken,
    SpeechRequestUsage? requestUsage,
  }) async {
    final voice =
        nonBlankSpeechSetting(options.voice) ??
        nonBlankSpeechSetting(language) ??
        'en';
    if (!RegExp(r'^[a-zA-Z0-9_-]{1,64}$').hasMatch(voice)) {
      throw const AiException(
        AiFailureCode.invalidConfiguration,
        'Choose a valid eSpeak NG voice.',
      );
    }
    final bytes = await runSpeechProcess(
      executable,
      [
        '-b',
        '1',
        '-v',
        voice,
        '-s',
        (175 * options.speed).round().toString(),
        '-p',
        options.pitch.toString(),
        '--stdin',
        '--stdout',
      ],
      text,
      cancellationToken,
    );
    return SpeechChunk(decodeSpeechWave(bytes, allowPipeHeader: true));
  }

  @override
  Future<void> close() async {}
}

class PiperSpeechProvider implements SpeechProvider {
  PiperSpeechProvider(this.options, this.voices, {String? python})
    : python = python ?? PiperRuntime.executable();

  final SpeechOptions options;
  final PiperVoiceStore voices;
  final String python;

  @override
  int get maximumInputBytes => 5000;

  @override
  Future<SpeechCatalog> discover(AiCancellationToken cancellationToken) async {
    try {
      await runSpeechProcess(
        python,
        ['-c', 'import piper'],
        '',
        cancellationToken,
        limit: 16 * 1024,
      );
      return SpeechCatalog(
        voices: await voices.list(cancellationToken: cancellationToken),
      );
    } on AiException catch (error) {
      if (error.code == AiFailureCode.cancelled) rethrow;
      return SpeechCatalog(unavailableReason: error.message);
    }
  }

  @override
  Future<SpeechSession> open(AiCancellationToken cancellationToken) =>
      voices.withVoice(
        options.voice,
        (model) =>
            PiperRuntime.open(python, model, options.speed, cancellationToken),
        cancellationToken: cancellationToken,
      );
}
