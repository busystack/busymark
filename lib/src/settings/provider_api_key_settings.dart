import 'dart:async';

import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ai/ai_models.dart';
import '../assistance/ai_providers.dart';
import '../speech/speech_credentials.dart';
import '../speech/speech_provider.dart';
import '../app/busymark_design.dart';
import '../app/busymark_glyphs.dart';
import '../app/localization.dart';

enum ProviderApiKey {
  openAi(AiProviderKind.openAi),
  gemini(AiProviderKind.gemini),
  elevenLabs(null);

  const ProviderApiKey(this.aiProvider);

  final AiProviderKind? aiProvider;

  SpeechBackend get speechBackend => switch (this) {
    openAi => SpeechBackend.openai,
    gemini => SpeechBackend.gemini,
    elevenLabs => SpeechBackend.elevenLabs,
  };
}

enum ApiKeyStatus { missing, configured, unavailable }

final _providerApiKeyVault = Provider<SpeechCredentials>(
  (ref) => SpeechCredentials(aiStore: ref.watch(aiSecretStoreProvider)),
);

final _pendingApiKeyUpdates = Provider(
  (ref) => <ProviderApiKey, Future<void>>{},
);

final providerApiKeyChangesProvider =
    NotifierProvider<_ProviderApiKeyChanges, (ProviderApiKey, int)?>(
      _ProviderApiKeyChanges.new,
    );

class _ProviderApiKeyChanges extends Notifier<(ProviderApiKey, int)?> {
  @override
  (ProviderApiKey, int)? build() => null;

  void notify(ProviderApiKey credential) {
    state = (credential, (state?.$2 ?? 0) + 1);
  }
}

final providerApiKeyStatusProvider = FutureProvider.autoDispose
    .family<ApiKeyStatus, ProviderApiKey>((ref, credential) async {
      final vault = ref.watch(_providerApiKeyVault);
      final pending = ref.watch(_pendingApiKeyUpdates)[credential];
      if (pending != null) {
        try {
          await pending;
        } on Exception {
          // The credential editor reports write failures. Read the current
          // vault state to distinguish a retained key from unavailable storage.
        }
      }
      try {
        final key = await vault.read(credential.speechBackend);
        return key == null || key.trim().isEmpty
            ? ApiKeyStatus.missing
            : ApiKeyStatus.configured;
      } on Exception {
        return ApiKeyStatus.unavailable;
      }
    });

final _updateProviderApiKey =
    Provider<Future<void> Function(ProviderApiKey, String?)>((ref) {
      final vault = ref.watch(_providerApiKeyVault);
      final updates = ref.watch(_pendingApiKeyUpdates);
      return (credential, key) async {
        if (updates.containsKey(credential)) {
          throw const AiException(
            AiFailureCode.invalidConfiguration,
            'The API key is already being updated.',
          );
        }
        final operation = key == null
            ? vault.delete(credential.speechBackend)
            : vault.write(credential.speechBackend, key);
        updates[credential] = operation;
        ref.read(providerApiKeyChangesProvider.notifier).notify(credential);
        ref.invalidate(providerApiKeyStatusProvider(credential));
        try {
          await operation;
        } finally {
          updates.remove(credential);
        }
      };
    });

class BusyMarkProviderApiKeySettings extends ConsumerStatefulWidget {
  const BusyMarkProviderApiKeySettings({
    super.key,
    required this.credential,
    this.enabled = true,
    this.title,
    this.description,
    this.filled = false,
  });

  final ProviderApiKey credential;
  final bool enabled;
  final String? title;
  final String? description;
  final bool filled;

  @override
  ConsumerState<BusyMarkProviderApiKeySettings> createState() =>
      _BusyMarkProviderApiKeySettingsState();
}

class _BusyMarkProviderApiKeySettingsState
    extends ConsumerState<BusyMarkProviderApiKeySettings> {
  final _entry = TextEditingController();
  var _updating = false;
  int _editorGeneration = 0;
  ({String message, BusyMarkStatusKind kind})? _feedback;

  @override
  void didUpdateWidget(covariant BusyMarkProviderApiKeySettings oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.credential != widget.credential) {
      _editorGeneration++;
      _entry.clear();
      _feedback = null;
    }
  }

  @override
  void dispose() {
    _entry.dispose();
    super.dispose();
  }

  bool get _validEntry =>
      _entry.text.trim().isNotEmpty &&
      !_entry.text.trim().contains(RegExp(r'[\x00-\x20\x7f]'));

  Future<void> _update({required bool remove}) async {
    final credential = widget.credential;
    final status = ref.read(providerApiKeyStatusProvider(credential));
    if (!widget.enabled ||
        _updating ||
        status.isLoading ||
        (remove ? status.value != ApiKeyStatus.configured : !_validEntry) ||
        (status.value != ApiKeyStatus.missing &&
            status.value != ApiKeyStatus.configured)) {
      return;
    }
    final editorGeneration = _editorGeneration;
    final key = remove ? null : _entry.text.trim();
    setState(() {
      _updating = true;
      _feedback = null;
    });
    try {
      await ref.read(_updateProviderApiKey)(credential, key);
      if (!mounted || _editorGeneration != editorGeneration) return;
      _entry.clear();
      setState(() {
        _feedback = (
          message: remove
              ? context.l10n.aiCredentialRemoved
              : context.l10n.aiCredentialSaved,
          kind: BusyMarkStatusKind.success,
        );
      });
    } on Exception {
      if (!mounted || _editorGeneration != editorGeneration) return;
      setState(() {
        _feedback = (
          message: remove
              ? context.l10n.apiKeyRemoveFailed
              : context.l10n.apiKeySaveFailed,
          kind: BusyMarkStatusKind.error,
        );
      });
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final credential = widget.credential;
    final result = ref.watch(providerApiKeyStatusProvider(credential));
    final status = _updating || result.isLoading
        ? null
        : result.value ?? ApiKeyStatus.unavailable;
    final configured = status == ApiKeyStatus.configured;
    final editable = status == ApiKeyStatus.missing || configured;
    final canSave = widget.enabled && _validEntry;
    final l10n = context.l10n;
    return BusyMarkGroupedList(
      title: widget.title,
      description: widget.description,
      filled: widget.filled,
      children: [
        BusyMarkActionRow(
          title: switch (status) {
            null => l10n.apiKeyChecking,
            ApiKeyStatus.missing => l10n.apiKeyNotConfigured,
            ApiKeyStatus.configured => l10n.apiKeyConfigured,
            ApiKeyStatus.unavailable => l10n.apiKeyUnavailable,
          },
          subtitle: credential.aiProvider == null ? null : l10n.apiKeyShared,
          leading: status == null
              ? const BusyMarkProgressIndicator(compact: true)
              : Icon(configured ? BusyMarkGlyphs.check : BusyMarkGlyphs.info),
        ),
        if (editable) ...[
          BusyMarkGroupedTextEntry(
            key: ValueKey(('provider-api-key', credential)),
            label: l10n.aiApiKey,
            hintText: l10n.aiApiKeyEnterHint,
            controller: _entry,
            enabled: widget.enabled,
            obscureText: true,
            enableSuggestions: false,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => unawaited(_update(remove: false)),
          ),
          BusyMarkActionRow(
            title: configured ? l10n.aiReplaceApiKey : l10n.aiSaveApiKey,
            leading: const Icon(BusyMarkGlyphs.check),
            enabled: canSave,
            onTap: canSave ? () => unawaited(_update(remove: false)) : null,
          ),
          if (configured)
            BusyMarkActionRow(
              title: l10n.aiRemoveApiKey,
              leading: const Icon(BusyMarkGlyphs.delete),
              destructive: true,
              enabled: widget.enabled,
              onTap: widget.enabled
                  ? () => unawaited(_update(remove: true))
                  : null,
            ),
        ],
        if (_feedback case final feedback?)
          Padding(
            padding: const EdgeInsets.all(BusyMarkSpacing.md),
            child: BusyMarkStatusBox(
              message: feedback.message,
              kind: feedback.kind,
            ),
          ),
      ],
    );
  }
}
