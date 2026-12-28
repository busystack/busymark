import 'ai_models.dart';
import 'ai_policy.dart';
import 'ai_provider.dart';

/// Cloud adapters use fixed model catalogs and exercise their normal
/// streaming path for the Settings connection test.
abstract class CloudAiProvider implements AiProvider {
  const CloudAiProvider(this._name, this._models);

  final String _name;
  final List<AiModelInfo> _models;

  @override
  String get id => capabilities.kind.id;

  @override
  Future<List<AiModelInfo>> listModels({
    AiCancellationToken? cancellationToken,
  }) async {
    cancellationToken?.throwIfCancelled();
    return _models;
  }

  @override
  Future<AiHealthResult> checkHealth({
    required String model,
    required AiCancellationToken cancellationToken,
  }) async {
    const feature = AiFeature.editDocument;
    final request = AiRequest(
      id: '$id-health',
      targetId: 'settings:$id-health',
      provider: capabilities.kind,
      feature: feature,
      scope: AiScope.markdownEdit,
      input: AiGenerationTest.input,
      modelCandidates: [model],
      sourceRevision: 0,
      contentFormat: AiContentFormat.plainText,
      editTarget: AiEditTargetKind.selection,
      editContext: AiEditContextKind.selection,
      systemPrompt: AiGenerationTest.systemPrompt,
      userPrompt: AiGenerationTest.input,
      maxInputTokens: feature.spec.maxDirectInputTokens,
      maxTotalInputTokens: feature.spec.totalInputTokenBudget,
      maxOutputTokens: AiGenerationTest.maxOutputTokens,
      deadline: const Duration(seconds: 45),
      maxRetries: 0,
    );
    final output = StringBuffer();
    await for (final event in stream(
      request,
      cancellationToken: cancellationToken,
    )) {
      if (event is AiTextDelta) {
        output.write(event.text);
      }
    }
    AiGenerationTest.verify(_name, output.toString());
    return AiHealthResult(
      model: _requireSupportedModel(model),
      models: _models,
      generationVerified: true,
    );
  }

  AiModelInfo _requireSupportedModel(String model) {
    for (final candidate in _models) {
      if (candidate.name == model) {
        return candidate;
      }
    }
    throw AiException(
      AiFailureCode.invalidConfiguration,
      'Choose a supported $_name text model in Settings.',
    );
  }

  void validateRequest(AiRequest request) {
    AiPolicy.validateRequest(request);
    final model = _requireSupportedModel(request.model);
    final contextLimit = model.inputTokenLimit;
    final outputLimit = model.outputTokenLimit;
    if (contextLimit != null &&
        request.estimatedPromptTokens + request.maxOutputTokens >
            contextLimit) {
      throw AiException(
        AiFailureCode.validation,
        'The AI request exceeds the selected $_name model context limit.',
      );
    }
    if (outputLimit != null && request.maxOutputTokens > outputLimit) {
      throw AiException(
        AiFailureCode.validation,
        'The AI request exceeds the selected $_name model output limit.',
      );
    }
  }
}
