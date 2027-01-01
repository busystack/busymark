import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;

import '../app/app_settings.dart';
import '../app/busymark_design.dart';
import '../app/busymark_glyphs.dart';
import '../app/localization.dart';
import 'provider_api_key_settings.dart';
import '../app/save_destination_picker.dart';
import '../speech/narration.dart';
import '../speech/speech.dart';
import '../assistance/speech_dialog.dart';
import '../speech/speech_preferences.dart';

class SpeechSettings extends ConsumerStatefulWidget {
  const SpeechSettings({super.key, this.createService = SpeechService.new});

  final SpeechService Function() createService;

  @override
  ConsumerState<SpeechSettings> createState() => _SpeechSettingsState();
}

class _SpeechSettingsState extends ConsumerState<SpeechSettings> {
  late final _service = widget.createService();
  SpeechBackend? _configurationBackend;
  final _catalogs = <SpeechBackend, SpeechCatalog>{};
  AiCancellationToken? _operation;
  String? _operationLabel;
  ({String message, BusyMarkStatusKind kind})? _status;
  double? _progress;
  Future<List<PiperVoiceInstallation>>? _piperInventory;
  bool _invalidSpeed = false;

  @override
  void dispose() {
    _operation?.cancel();
    super.dispose();
  }

  Future<void> _run(
    String label,
    Future<void> Function(AiCancellationToken) action,
  ) async {
    if (_operation != null) return;
    final token = AiCancellationToken();
    setState(() {
      _operation = token;
      _operationLabel = label;
      _status = null;
      _progress = null;
    });
    try {
      await action(token);
    } on AiException catch (error) {
      if (mounted && !token.isCancelled) {
        setState(() {
          _status = (
            message: speechErrorLabel(context, error),
            kind: BusyMarkStatusKind.error,
          );
        });
      }
    } on IOException {
      if (mounted && !token.isCancelled) {
        setState(() {
          _status = (
            message: context.l10n.speechUnavailable,
            kind: BusyMarkStatusKind.error,
          );
        });
      }
    } finally {
      await token.dispose();
      if (mounted) {
        setState(() {
          _operation = null;
          _operationLabel = null;
          if (_configurationBackend == SpeechBackend.piper) {
            _piperInventory = _readPiperInventory();
          }
        });
      }
    }
  }

  Future<void> _discover(SpeechOptions options) => _run(
    context.l10n.speechRefresh,
    (token) => _refreshCatalog(options, token),
  );

  Future<void> _refreshCatalog(
    SpeechOptions options,
    AiCancellationToken token,
  ) async {
    final catalog = await _service.discover(options, cancellationToken: token);
    if (!mounted || token.isCancelled) return;
    setState(() {
      final previous = _catalogs[options.backend];
      _catalogs[options.backend] = SpeechCatalog(
        models: _retainCatalogChoices(
          catalog.models,
          catalog.modelIssue,
          previous?.models,
        ),
        voices: _retainCatalogChoices(
          catalog.voices,
          catalog.voiceIssue,
          previous?.voices,
        ),
        modelIssue: catalog.modelIssue,
        voiceIssue: catalog.voiceIssue,
        unavailableReason: catalog.unavailableReason,
      );
    });
  }

  List<SpeechChoice> _retainCatalogChoices(
    List<SpeechChoice> choices,
    SpeechDiscoveryIssue? issue,
    List<SpeechChoice>? previous,
  ) => issue == null || issue.failure == SpeechDiscoveryFailure.empty
      ? choices
      : previous ?? const [];

  void _invalidateCredentialCatalog(SpeechBackend backend) {
    SpeechService.invalidateDiscovery(backend);
    if (_configurationBackend != backend) {
      _catalogs.remove(backend);
      return;
    }
    _operation?.cancel();
    setState(() {
      _catalogs.remove(backend);
      _status = null;
    });
  }

  String _discoveryIssue(SpeechDiscoveryIssue issue, {required bool model}) {
    final l10n = context.l10n;
    final String reason;
    if (issue.failure == SpeechDiscoveryFailure.empty) {
      return model
          ? l10n.speechDiscoveryNoModels
          : l10n.speechDiscoveryNoVoices;
    }
    reason = switch (issue.failure) {
      SpeechDiscoveryFailure.empty => throw StateError('Already localized.'),
      SpeechDiscoveryFailure.invalidResponse =>
        l10n.speechDiscoveryInvalidResponse,
      SpeechDiscoveryFailure.pagination => l10n.speechDiscoveryPagination,
      SpeechDiscoveryFailure.timeout => l10n.speechDiscoveryTimeout,
      SpeechDiscoveryFailure.credentialRejected =>
        l10n.speechDiscoveryCredentialRejected,
      SpeechDiscoveryFailure.rateLimited => l10n.speechDiscoveryRateLimit,
      SpeechDiscoveryFailure.unavailable => l10n.speechDiscoveryUnavailable,
      SpeechDiscoveryFailure.responseTooLarge =>
        l10n.speechDiscoveryResponseTooLarge,
    };
    final detail = issue.httpStatus == null
        ? reason
        : '$reason (HTTP ${issue.httpStatus})';
    return model
        ? l10n.speechModelDiscoveryIssue(detail)
        : l10n.speechVoiceDiscoveryIssue(detail);
  }

  Future<List<PiperVoiceInstallation>> _readPiperInventory() async {
    try {
      return await _service.piperVoices.inventory();
    } on MissingPluginException {
      return const [];
    }
  }

  Future<void> _removePiper(
    SpeechOptions options,
    PiperVoiceInstallation voice,
  ) => _run(context.l10n.removeAction, (token) async {
    await _service.piperVoices.remove(voice, cancellationToken: token);
    await _refreshCatalog(options, token);
  });

  Future<void> _installPiper(
    SpeechOptions options,
    PiperDownload voice,
    ValueChanged<String> selectVoice, {
    PiperVoiceInstallation? replacing,
  }) => _run(context.l10n.speechPiperInstall, (token) async {
    await _service.piperVoices.install(
      voice,
      cancellationToken: token,
      replacing: replacing,
      onProgress: (received, total) {
        if (mounted && !token.isCancelled && total > 0) {
          setState(() => _progress = (received / total).clamp(0, 1));
        }
      },
    );
    if (!mounted || token.isCancelled) return;
    await _refreshCatalog(options, token);
    if (mounted && !token.isCancelled && replacing == null) {
      selectVoice(voice.id);
    }
  });

  Future<void> _importPiper(SpeechOptions options) =>
      _run(context.l10n.speechPiperImport, (token) async {
        final model = await pickLocalReferenceFile(
          context,
          filterLabel: context.l10n.speechPiperModel,
          patterns: const ['*.onnx'],
        );
        if (model == null || !mounted || token.isCancelled) return;
        await _service.piperVoices.importVoice(
          File(model),
          File('$model.json'),
          File(p.join(p.dirname(model), 'MODEL_CARD')),
          cancellationToken: token,
        );
        await _refreshCatalog(options, token);
      });

  void _sample(SpeechOptions options) {
    final l10n = context.l10n;
    final plan = NarrationPlan(
      documentId: 'voice-sample',
      providerId: options.backend.name,
      revision: 0,
      scope: NarrationScope.document,
      insertionOffset: 0,
      passages: [
        (
          speech: SpeechSegment(
            l10n.speechSampleText,
            language: nonBlankSpeechSetting(options.language),
          ),
          source: null,
        ),
      ],
      omissions: const [],
    );
    final service = widget.createService();
    unawaited(
      showSpeechNarrationDialog(
        context,
        preferences: SpeechPreferences(
          backend: options.backend,
        ).copyWith(options: options),
        planForScope: (_, _) => plan,
        initialScope: NarrationScope.document,
        scopes: const [NarrationScope.document],
        suggestedFilename: 'busymark-sample.wav',
        sample: true,
        service: service,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = ref.watch(
      appSettingsControllerProvider.select((value) => value.speech),
    );
    final save = ref
        .read(appSettingsControllerProvider.notifier)
        .setSpeechPreferences;
    final engine = _configurationBackend ??= settings.backend;
    final options = settings.optionsFor(engine);
    final rules = settings.narration;
    final busy = _operation != null;
    if (engine == SpeechBackend.piper) {
      _piperInventory ??= _readPiperInventory();
    }
    final catalog = _catalogs[engine];
    final credential = ProviderApiKey.values
        .where((key) => key.speechBackend == engine)
        .firstOrNull;
    final credentialStatus = credential == null
        ? null
        : ref.watch(providerApiKeyStatusProvider(credential));
    ref.listen(providerApiKeyChangesProvider, (_, change) {
      if (change != null) _invalidateCredentialCatalog(change.$1.speechBackend);
    });
    final hasCredential =
        credentialStatus == null ||
        !credentialStatus.isLoading &&
            credentialStatus.value == ApiKeyStatus.configured;
    final speedRange = engine.synthesisSpeed;
    final speedInvalid =
        speedRange != null &&
        (_invalidSpeed || !speedRange.allows(options.speed));
    void update({
      String? model,
      String? voice,
      String? language,
      double? speed,
      int? pitch,
      String? style,
    }) {
      final latest = ref.read(appSettingsControllerProvider).speech;
      if (_configurationBackend != engine) return;
      final current = latest.optionsFor(engine);
      unawaited(
        save(
          latest.copyWith(
            options: SpeechOptions(
              backend: engine,
              model: model ?? current.model,
              voice: voice ?? current.voice,
              language: language ?? current.language,
              speed: speed ?? current.speed,
              pitch: pitch ?? current.pitch,
              style: style ?? current.style,
            ),
          ),
        ),
      );
    }

    void updateNarration(String field, Object? value) {
      final latest = ref.read(appSettingsControllerProvider).speech;
      unawaited(
        save(
          latest.copyWith(
            narration: NarrationRules.fromJson({
              ...latest.narration.toJson(),
              field: value,
            }),
          ),
        ),
      );
    }

    final voices = [
      for (final voice in catalog?.voices ?? const <SpeechChoice>[])
        if (voice.model == null ||
            options.model.isEmpty ||
            voice.model == options.model)
          voice,
    ];
    final models = catalog?.models ?? const <SpeechChoice>[];
    final speedBounds = speedRange == null
        ? null
        : '${speedRange.minimum}–${speedRange.maximum}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BusyMarkGroupedList(
          title: l10n.speech,
          filled: true,
          children: [
            BusyMarkComboRow<SpeechBackend>(
              title: l10n.aiDefaultProvider,
              values: SpeechBackend.values,
              selected: settings.backend,
              labelFor: (backend) => speechBackendLabel(context, backend),
              leading: const Icon(BusyMarkGlyphs.speaker),
              enabled: !busy,
              onSelected: (backend) {
                final latest = ref.read(appSettingsControllerProvider).speech;
                unawaited(save(latest.copyWith(backend: backend)));
              },
            ),
          ],
        ),
        BusyMarkGroupedList(
          filled: true,
          children: [
            BusyMarkComboRow<SpeechBackend>(
              title: l10n.aiConfigureProvider,
              values: SpeechBackend.values,
              selected: engine,
              labelFor: (backend) => speechBackendLabel(context, backend),
              subtitle:
                  catalog == null && hasCredential ||
                      engine == SpeechBackend.openai && hasCredential
                  ? l10n.speechProviderUnverified
                  : null,
              enabled: !busy,
              onSelected: (backend) => setState(() {
                _configurationBackend = backend;
                _status = null;
                _invalidSpeed = false;
              }),
            ),
            if (models.isNotEmpty)
              _SpeechChoiceRow(
                title: l10n.speechModel,
                choices: models,
                selected: options.model,
                enabled: !busy,
                onSelected: (value) => update(model: value),
              ),
            if (engine == SpeechBackend.piper)
              FutureBuilder<List<PiperVoiceInstallation>>(
                future: _piperInventory,
                builder: (context, snapshot) {
                  final voices = [
                    for (final voice
                        in snapshot.data ?? const <PiperVoiceInstallation>[])
                      if (voice.state != PiperVoiceState.incompatible)
                        SpeechChoice(
                          voice.id,
                          voice.label,
                          language: voice.download?.language,
                          locality: SpeechLocality.offline,
                        ),
                  ];
                  if (voices.isEmpty) return const SizedBox.shrink();
                  return _SpeechChoiceRow(
                    title: l10n.speechVoice,
                    choices: voices,
                    selected: options.voice,
                    enabled: !busy,
                    onSelected: (value) => update(voice: value),
                  );
                },
              ),
            if (engine != SpeechBackend.piper && voices.isNotEmpty)
              _SpeechChoiceRow(
                title: l10n.speechVoice,
                choices: voices,
                selected: options.voice,
                enabled: !busy,
                onSelected: (value) => update(voice: value),
              ),
            if (engine.supportsLanguage)
              BusyMarkGroupedTextEntry(
                key: ValueKey((engine, 'language')),
                label: l10n.speechLanguage,
                initialValue: options.language,
                enabled: !busy,
                onChanged: (value) => update(language: value.trim()),
              ),
            if (engine == SpeechBackend.gemini)
              BusyMarkGroupedTextEntry(
                key: ValueKey((engine, 'style')),
                label: l10n.speechStyle,
                initialValue: options.style,
                enabled: !busy,
                onChanged: (value) => update(style: value.trim()),
              ),
            if (speedRange != null)
              BusyMarkGroupedTextEntry(
                key: ValueKey((engine, 'speed')),
                label: l10n.speechSpeed,
                initialValue: options.speed.toString(),
                errorText: speedInvalid ? speedBounds : null,
                trailing: speedInvalid
                    ? null
                    : Text(speedBounds!, textDirection: TextDirection.ltr),
                enabled: !busy,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (value) {
                  final speed = double.tryParse(value.trim());
                  final valid = speedRange.allows(speed);
                  setState(() => _invalidSpeed = !valid);
                  if (valid) update(speed: speed);
                },
              ),
            if (engine.supportsPitch)
              BusyMarkGroupedTextEntry(
                key: ValueKey((engine, 'pitch')),
                label: l10n.speechPitch,
                initialValue: options.pitch.toString(),
                enabled: !busy,
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  if (int.tryParse(value.trim()) case final pitch?) {
                    update(pitch: pitch.clamp(0, 99));
                  }
                },
              ),
          ],
        ),
        if (credential != null)
          BusyMarkProviderApiKeySettings(
            key: ValueKey(credential),
            credential: credential,
            enabled: !busy,
            filled: true,
            title: l10n.speechCloud,
            description: l10n.speechCloudConsent,
          ),
        if (engine == SpeechBackend.piper)
          FutureBuilder<List<PiperVoiceInstallation>>(
            future: _piperInventory,
            builder: (context, snapshot) {
              final inventory = {
                for (final entry
                    in snapshot.data ?? const <PiperVoiceInstallation>[])
                  entry.id: entry,
              };
              String size(int bytes) =>
                  l10n.settingsMebibytesValue((bytes / 1048576).ceil());
              Widget installedRow(PiperVoiceInstallation entry) =>
                  BusyMarkActionRow(
                    title: entry.label,
                    subtitle: entry.state == PiperVoiceState.incompatible
                        ? l10n.resourceIncompatible
                        : l10n.resourceInstalledSize(size(entry.bytes)),
                    leading: const Icon(BusyMarkGlyphs.speaker),
                    trailing: BusyMarkCompactIconButton(
                      tooltip: l10n.removeAction,
                      semanticLabel: l10n.removeAction,
                      icon: BusyMarkGlyphs.delete,
                      onPressed: busy
                          ? null
                          : () => unawaited(_removePiper(options, entry)),
                    ),
                  );
              return BusyMarkGroupedList(
                title: l10n.speechPiperModel,
                filled: true,
                children: [
                  if (snapshot.hasError)
                    BusyMarkActionRow(
                      title: l10n.speechUnavailable,
                      leading: const Icon(BusyMarkGlyphs.warning),
                    ),
                  BusyMarkActionRow(
                    title: l10n.speechPiperImport,
                    leading: const Icon(BusyMarkGlyphs.folderOpen),
                    enabled: !busy,
                    onTap: () => unawaited(_importPiper(options)),
                  ),
                  for (final entry in inventory.values) installedRow(entry),
                  for (final voice in PiperVoiceStore.downloads)
                    if (inventory[voice.id]?.state != PiperVoiceState.installed)
                      BusyMarkActionRow(
                        title:
                            '${switch (inventory[voice.id]?.state) {
                              PiperVoiceState.updateAvailable => l10n.resourceUpdate,
                              PiperVoiceState.incompatible => l10n.resourceRepair,
                              _ => l10n.speechPiperInstall,
                            }} · ${voice.label}',
                        subtitleWidget: Text(
                          '${size(voice.size)} · ${voice.license}',
                        ),
                        leading: const Icon(BusyMarkGlyphs.pull),
                        enabled: !busy && !snapshot.hasError,
                        onTap: () => unawaited(
                          _installPiper(
                            options,
                            voice,
                            (id) => update(voice: id),
                            replacing: inventory[voice.id],
                          ),
                        ),
                      ),
                ],
              );
            },
          ),
        BusyMarkGroupedList(
          filled: true,
          children: [
            BusyMarkActionRow(
              title: l10n.speechRefresh,
              leading: const Icon(BusyMarkGlyphs.refresh),
              enabled: !busy && hasCredential,
              onTap: () => unawaited(_discover(options)),
            ),
            BusyMarkActionRow(
              title: l10n.speechSample,
              leading: const Icon(BusyMarkGlyphs.play),
              enabled:
                  !busy &&
                  !speedInvalid &&
                  hasCredential &&
                  catalog?.unavailableReason == null,
              onTap: () => _sample(options),
            ),
            if (_operation case final operation?) ...[
              Padding(
                padding: const EdgeInsets.all(BusyMarkSpacing.md),
                child: BusyMarkProgressIndicator(
                  value: _progress,
                  semanticsLabel: _operationLabel,
                ),
              ),
              BusyMarkActionRow(
                title: l10n.cancel,
                enabled: !operation.isCancelled,
                onTap: () => setState(operation.cancel),
              ),
            ],
          ],
        ),
        if (_status == null && !busy && catalog != null) ...[
          if (catalog.unavailableReason case final reason?)
            Padding(
              padding: const EdgeInsets.only(top: BusyMarkSpacing.md),
              child: BusyMarkStatusBox(
                message: reason,
                kind: BusyMarkStatusKind.warning,
              ),
            )
          else if (catalog.modelIssue == null &&
              catalog.voiceIssue == null &&
              engine != SpeechBackend.openai)
            Padding(
              padding: const EdgeInsets.only(top: BusyMarkSpacing.md),
              child: BusyMarkStatusBox(
                message: l10n.speechDiscoveryComplete,
                kind: BusyMarkStatusKind.success,
              ),
            ),
          for (final (issue, isModel) in [
            (catalog.modelIssue, true),
            (catalog.voiceIssue, false),
          ])
            if (issue != null)
              Padding(
                padding: const EdgeInsets.only(top: BusyMarkSpacing.md),
                child: BusyMarkStatusBox(
                  message: _discoveryIssue(issue, model: isModel),
                  kind: BusyMarkStatusKind.warning,
                ),
              ),
        ],
        if (_status case final status?)
          Padding(
            padding: const EdgeInsets.only(top: BusyMarkSpacing.md),
            child: BusyMarkStatusBox(
              message: status.message,
              kind: status.kind,
            ),
          ),
        BusyMarkGroupedList(
          title: l10n.readAloud,
          filled: true,
          children: [
            for (final (name, label, enabled) in [
              ('headings', l10n.speechHeadings, rules.headings),
              ('codeBlocks', l10n.speechCodeBlocks, rules.codeBlocks),
              ('inlineCode', l10n.speechInlineCode, rules.inlineCode),
              ('tables', l10n.speechTables, rules.tables),
              ('quotes', l10n.speechQuotes, rules.quotes),
              ('images', l10n.speechImages, rules.images),
              ('footnotes', l10n.speechFootnotes, rules.footnotes),
            ])
              BusyMarkSwitchRow(
                title: label,
                value: enabled,
                onChanged: (value) => updateNarration(name, value),
              ),
            BusyMarkComboRow<NarrationLinks>(
              title: l10n.speechLinks,
              values: NarrationLinks.values,
              selected: rules.links,
              labelFor: (value) => switch (value) {
                NarrationLinks.label => l10n.speechLinksLabel,
                NarrationLinks.labelAndUrl => l10n.speechLinksUrl,
                NarrationLinks.skip => l10n.speechLinksSkip,
              },
              onSelected: (value) => updateNarration('links', value.name),
            ),
            for (final (name, label, duration) in [
              ('blockPause', l10n.speechBlockPause, rules.blockPause),
              ('sectionPause', l10n.speechSectionPause, rules.sectionPause),
            ])
              BusyMarkGroupedTextEntry(
                key: ValueKey(name),
                label: label,
                initialValue: duration.inMilliseconds.toString(),
                keyboardType: TextInputType.number,
                onChanged: (value) =>
                    updateNarration(name, int.tryParse(value.trim())),
              ),
          ],
        ),
        if (engine.supportsFiles)
          BusyMarkGroupedList(
            title: l10n.speechSaveAudio,
            filled: true,
            children: [
              BusyMarkActionRow(
                title: l10n.speechWav,
                leading: const Icon(BusyMarkGlyphs.audioFile),
              ),
              BusyMarkGroupedTextEntry(
                label: l10n.speechFilename,
                initialValue: settings.outputName,
                onChanged: (value) => unawaited(
                  save(settings.copyWith(outputName: value.trim())),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _SpeechChoiceRow extends StatelessWidget {
  const _SpeechChoiceRow({
    required this.title,
    required this.choices,
    required this.selected,
    required this.enabled,
    required this.onSelected,
  });

  final String title;
  final List<SpeechChoice> choices;
  final String selected;
  final bool enabled;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final available = {for (final choice in choices) choice.id: choice.label};
    return BusyMarkComboRow<String>(
      title: title,
      values: [
        if (!available.containsKey(selected)) selected,
        ...available.keys,
      ],
      selected: selected,
      labelFor: (id) =>
          available[id] ??
          (id.isEmpty ? '—' : '$id · ${context.l10n.speechUnavailable}'),
      enabled: enabled,
      onSelected: onSelected,
    );
  }
}
