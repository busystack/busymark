import 'dart:async';

import 'ai_models.dart';

/// The generation check has the same expected reply for every provider.
abstract final class AiGenerationTest {
  static const _expected = 'BUSYMARK_OK';
  static const systemPrompt = 'Return exactly $_expected and nothing else.';
  static const input = 'Connection test.';
  static const maxOutputTokens = 16;

  static void verify(String provider, String? reply) {
    if (reply?.trim() != _expected) {
      throw AiException(
        AiFailureCode.validation,
        'The selected $provider model did not pass the editing-generation test.',
      );
    }
  }
}

abstract interface class AiProvider {
  String get id;
  AiProviderCapabilities get capabilities;

  Stream<AiStreamEvent> stream(
    AiRequest request, {
    required AiCancellationToken cancellationToken,
  });

  Future<List<AiModelInfo>> listModels({
    AiCancellationToken? cancellationToken,
  });

  Future<AiHealthResult> checkHealth({
    required String model,
    required AiCancellationToken cancellationToken,
  });
}
