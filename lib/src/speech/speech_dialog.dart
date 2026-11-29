import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';

import '../ai/ai_secret_store.dart';
import '../app/busymark_design.dart';
import '../app/busymark_dialogs.dart';
import '../app/busymark_glyphs.dart';
import '../app/localization.dart';
import '../app/save_destination_picker.dart';
import '../core/atomic_file_writer.dart';
import '../core/save_destination.dart';
import '../editor/audio_playback.dart';
import '../editor/document_audio_view.dart';
import 'narration.dart';
import 'speech.dart';
import 'speech_usage.dart';

final _speechDialogs = <_SpeechNarrationDialogState>{};

Future<void> settleSpeechDialogsForWindowClose() async {
  await Future.wait([
    for (final dialog in _speechDialogs.toList()) dialog._retire(),
  ]);
}

String speechBackendLabel(BuildContext context, SpeechBackend backend) =>
    switch (backend) {
      SpeechBackend.system => context.l10n.speechSystem,
      SpeechBackend.espeak => 'eSpeak NG',
      SpeechBackend.piper => 'Piper',
      SpeechBackend.gemini => 'Gemini',
      SpeechBackend.openai => 'OpenAI',
      SpeechBackend.elevenLabs => 'ElevenLabs',
      SpeechBackend.ollama => 'Ollama',
    };

String speechErrorLabel(BuildContext context, AiException error) {
  if (error is! AiCredentialException) return error.message;
  final l10n = context.l10n;
  return switch (error.issue) {
    AiCredentialIssue.invalidKey => l10n.speechCredentialKeyInvalid,
    AiCredentialIssue.missingKey => l10n.speechCredentialKeyRequired,
    AiCredentialIssue.storeUnavailable => l10n.speechCredentialStoreUnavailable,
  };
}

String _scopeLabel(BuildContext context, NarrationScope scope) =>
    switch (scope) {
      NarrationScope.selection => context.l10n.speechSelection,
      NarrationScope.block => context.l10n.speechBlock,
      NarrationScope.section => context.l10n.speechSection,
      NarrationScope.document => context.l10n.speechDocument,
    };

Future<void> showSpeechNarrationDialog(
  BuildContext context, {
  required SpeechOptions options,
  required NarrationPlan Function(NarrationScope) planForScope,
  required NarrationScope initialScope,
  required List<NarrationScope> scopes,
  required String suggestedFilename,
  bool sample = false,
  bool insertAsAttachment = false,
  bool Function()? canInsert,
  Future<bool> Function(NarrationPlan, Uint8List, String? savedPath)? insert,
  SpeechService? service,
}) => showBusyMarkModalDialog<void>(
  context,
  builder: (_) => SpeechNarrationDialog(
    options: options,
    planForScope: planForScope,
    initialScope: initialScope,
    scopes: scopes,
    suggestedFilename: suggestedFilename,
    sample: sample,
    insertAsAttachment: insertAsAttachment,
    canInsert: canInsert,
    insert: insert,
    service: service,
  ),
);

class SpeechNarrationDialog extends StatefulWidget {
  const SpeechNarrationDialog({
    super.key,
    required this.options,
    required this.planForScope,
    required this.initialScope,
    required this.scopes,
    required this.suggestedFilename,
    this.sample = false,
    this.insertAsAttachment = false,
    this.canInsert,
    this.insert,
    this.service,
  });

  final SpeechOptions options;
  final NarrationPlan Function(NarrationScope scope) planForScope;
  final NarrationScope initialScope;
  final List<NarrationScope> scopes;
  final String suggestedFilename;
  final bool sample;
  final bool insertAsAttachment;
  final bool Function()? canInsert;
  final Future<bool> Function(
    NarrationPlan plan,
    Uint8List bytes,
    String? savedPath,
  )?
  insert;
  final SpeechService? service;

  @override
  State<SpeechNarrationDialog> createState() => _SpeechNarrationDialogState();
}

class _SpeechNarrationDialogState extends State<SpeechNarrationDialog> {
  final _audio = AudioPlayback.shared;
  late final _service = widget.service ?? SpeechService();
  late var _scope = widget.initialScope;
  late var _plan = widget.planForScope(_scope);
  AiCancellationToken? _job;
  SpeechResult? _result;
  final _savedRecordings = <SaveDestination>[];
  Directory? _temporary;
  String? _error;
  int _finished = 0;
  int _total = 0;
  bool _publishing = false;
  bool _systemPaused = false;
  bool _systemCompleted = false;
  bool _resumeChunks = false;
  bool _uncertainCloud = false;
  Future<void>? _synthesis;
  Future<void>? _openingPlayback;
  Future<void>? _stoppingPlayback;
  Future<void>? _retirement;

  bool get _system => widget.options.backend == SpeechBackend.system;
  bool get _insertable =>
      widget.insert != null && (widget.canInsert?.call() ?? true);

  @override
  void initState() {
    super.initState();
    _speechDialogs.add(this);
  }

  @override
  void dispose() {
    unawaited(_retire());
    super.dispose();
  }

  Future<void> _retire() => _retirement ??= _finishWork();

  Future<void> _finishWork() async {
    _job?.cancel();
    try {
      await _synthesis;
    } finally {
      try {
        await _stopPlayback();
      } finally {
        _speechDialogs.remove(this);
      }
    }
  }

  Future<void> _dismiss() async {
    if (_publishing || _retirement != null) return;
    final retirement = _retire();
    setState(() {});
    await retirement;
    if (mounted && ModalRoute.of(context)?.isCurrent == true) {
      Navigator.pop(context);
    }
  }

  Future<void> _stopPlayback() =>
      _stoppingPlayback ??= _releasePlayback().whenComplete(() {
        _stoppingPlayback = null;
      });

  Future<void> _releasePlayback() async {
    await _openingPlayback;
    await _audio.close(this);
    final directory = _temporary;
    _temporary = null;
    if (directory == null) return;
    try {
      await directory.delete(recursive: true);
    } on FileSystemException {
      // The temporary directory may have already been removed.
    }
  }

  void _startGeneration() {
    if (_retirement != null ||
        _job != null ||
        _result != null ||
        _plan.passages.isEmpty) {
      return;
    }
    _synthesis = _generate();
    unawaited(_synthesis);
  }

  Future<void> _generate() async {
    final job = AiCancellationToken();
    final plan = _plan;
    SpeechResult? result;
    setState(() {
      _job = job;
      _error = null;
      _finished = _total = 0;
      _systemPaused = _systemCompleted = false;
    });
    try {
      await _audio.pause();
      if (_system) {
        await _service.readSystem(
          plan.segments,
          widget.options,
          cancellationToken: job,
          allowUnverifiedModule: true,
          onProgress: (finished, total) => _progress(job, finished, total),
        );
        if (mounted && identical(_job, job) && !job.isCancelled) {
          setState(() => _systemCompleted = true);
        }
        return;
      }
      result = await _service.generate(
        plan.segments,
        widget.options,
        cancellationToken: job,
        resumeCompletedChunks: _resumeChunks,
        onProgress: (finished, total) => _progress(job, finished, total),
      );
    } on AiException catch (error) {
      if (mounted) {
        setState(() {
          _resumeChunks = true;
          _uncertainCloud =
              _service.latestSynthesisWasSent &&
              (job.isCancelled ||
                  error.code == AiFailureCode.timeout ||
                  error.code == AiFailureCode.connection ||
                  error.code == AiFailureCode.malformedResponse);
          if (!job.isCancelled) _error = speechErrorLabel(context, error);
        });
      }
    } on IOException {
      if (mounted) {
        setState(() {
          _uncertainCloud = _service.latestSynthesisWasSent;
          _error = context.l10n.speechUnavailable;
        });
      }
    } finally {
      await job.dispose();
      if (mounted && identical(_job, job)) {
        setState(() {
          _job = null;
          if (!job.isCancelled) _result = result;
        });
      }
    }
    if (mounted && _result != null && !widget.sample) await _play();
  }

  void _selectScope(NarrationScope scope) {
    if (!mounted ||
        _retirement != null ||
        _job != null ||
        _result != null ||
        scope == _scope) {
      return;
    }
    setState(() {
      _scope = scope;
      _plan = widget.planForScope(scope);
      _error = null;
    });
  }

  void _progress(AiCancellationToken job, int finished, int total) {
    if (mounted && identical(_job, job) && !job.isCancelled) {
      setState(() {
        _finished = finished;
        _total = total;
      });
    }
  }

  Future<void> _toggleSystem() async {
    try {
      if (_systemPaused) {
        await _service.resumeSystem();
      } else {
        await _service.pauseSystem();
      }
      if (mounted) setState(() => _systemPaused = !_systemPaused);
    } on AiException catch (error) {
      if (mounted) setState(() => _error = speechErrorLabel(context, error));
    }
  }

  Future<void> _play() async {
    if (_retirement != null || _stoppingPlayback != null) return;
    await (_openingPlayback ??= _preparePlayback().whenComplete(() {
      _openingPlayback = null;
    }));
  }

  Future<void> _preparePlayback() async {
    final result = _result;
    if (result == null) return;
    try {
      final existing = _temporary;
      final directory =
          existing ?? await Directory.systemTemp.createTemp('busymark-speech-');
      if (!mounted) {
        await directory.delete(recursive: true);
        return;
      }
      _temporary = directory;
      final file = File(p.join(directory.path, 'narration.wav'));
      if (!await file.exists()) {
        await file.writeAsBytes(result.wavBytes, flush: true);
      }
      if (mounted && _retirement == null && _stoppingPlayback == null) {
        await _audio.open(this, file);
      }
    } on FileSystemException {
      if (mounted) setState(() => _error = context.l10n.audioPlaybackFailure);
    }
  }

  Future<SaveDestination?> _saveRecording(
    SpeechResult result, {
    bool forInsertion = false,
  }) async {
    final l10n = context.l10n;
    void requireCurrent() {
      if (_retirement != null || (forInsertion && !_insertable)) {
        throw AssetPublicationUiException(l10n.audioStaleTarget);
      }
    }

    final selected = await pickSaveDestination(
      context,
      suggestedName: widget.suggestedFilename,
      actionLabel: l10n.speechSaveAudio,
      acceptLabel: l10n.save,
      filterLabel: l10n.speechWav,
      patterns: const ['*.wav'],
      suffix: '.wav',
      isCurrent: () => _retirement == null && (!forInsertion || _insertable),
    );
    if (!mounted || _retirement != null) return null;
    requireCurrent();
    if (selected == null) return null;
    final destination = selected.withResolvedParent();
    if (_temporary case final playbackDirectory?
        when p.isWithin(
          playbackDirectory.resolveSymbolicLinksSync(),
          destination.path,
        )) {
      throw AssetPublicationUiException(l10n.documentSaveFailed);
    }

    await const AtomicFileWriter().writeBytes(
      destination.path,
      result.wavBytes,
      overwrite: destination.replacesExisting,
      authorization: destination,
      beforePublish: requireCurrent,
      checkBeforeCommit: requireCurrent,
    );

    // The user can save more than once. Keep each confirmed recording eligible
    // for reuse until that file or its containing directory changes.
    final saved = SaveDestination.inspect(destination.path);
    if (!saved.replacesRegularFile ||
        await sha256.bind(File(saved.path).openRead()).first !=
            sha256.convert(result.wavBytes)) {
      throw FileSystemException('The published recording changed', saved.path);
    }
    saved.requireCurrent(saved.path);
    _savedRecordings.removeWhere((recording) => recording.path == saved.path);
    _savedRecordings.add(saved);
    return saved;
  }

  Future<SaveDestination?> _recordingForInsertion() async {
    for (final recording in _savedRecordings.reversed) {
      try {
        // Verify readability and check that the reviewed version remains at
        // this pathname throughout the check.
        recording.requireCurrent(recording.path);
        final file = await File(recording.path).open();
        await file.close();
        recording.requireCurrent(recording.path);
        return recording;
      } on Exception {
        // An inaccessible or modified copy can still be independently saved
        // at a destination the user chooses during insertion.
      }
    }
    return null;
  }

  Future<void> _save() => _publish((result) async {
    await _saveRecording(result);
    return false;
  });

  Future<void> _insert() => _publish((result) async {
    final l10n = context.l10n;
    if (!_insertable) {
      throw AssetPublicationUiException(l10n.audioStaleTarget);
    }
    SaveDestination? recording;
    if (!widget.insertAsAttachment) {
      recording = await _recordingForInsertion();
      if (!mounted || _retirement != null) return false;
      if (!_insertable) {
        throw AssetPublicationUiException(l10n.audioStaleTarget);
      }
      recording ??= await _saveRecording(result, forInsertion: true);
      if (recording == null || !mounted || _retirement != null) return false;
      recording.requireCurrent(recording.path);
    }
    if (!_insertable) {
      throw AssetPublicationUiException(l10n.audioStaleTarget);
    }
    final inserted = await widget.insert!(
      _plan,
      result.wavBytes,
      recording?.path,
    );
    if (!mounted || _retirement != null) return false;
    if (!inserted) {
      throw AssetPublicationUiException(l10n.audioStaleTarget);
    }
    return true;
  });

  Future<void> _publish(Future<bool> Function(SpeechResult) action) async {
    final result = _result;
    if (result == null || _publishing || _retirement != null || _job != null) {
      return;
    }
    setState(() {
      _publishing = true;
      _error = null;
    });
    var dismiss = false;
    try {
      dismiss = await action(result);
    } on AssetPublicationUiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on Exception {
      if (mounted) setState(() => _error = context.l10n.documentSaveFailed);
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
    if (dismiss && mounted) await _dismiss();
  }

  String _usageLabel(List<SpeechUsage> usage) {
    int? total(int? Function(SpeechUsage) unit) {
      final values = usage.map(unit).whereType<int>().toList();
      return values.length == usage.length && values.isNotEmpty
          ? values.reduce((a, b) => a + b)
          : null;
    }

    final values = [
      if (total((part) => part.inputTokens) case final input?)
        context.l10n.speechInputTokens(input),
      if (total((part) => part.outputTokens) case final output?)
        context.l10n.speechOutputTokens(output),
      if (total((part) => part.characters) case final chars?)
        context.l10n.speechInputCharacters(chars),
    ];
    return values.isEmpty
        ? context.l10n.speechNoUsage
        : '${context.l10n.speechReportedUsage} · ${values.join(' · ')}';
  }

  String _omission(NarrationOmission omission) => switch (omission) {
    NarrationOmission.headings => context.l10n.speechHeadings,
    NarrationOmission.code => context.l10n.speechCodeBlocks,
    NarrationOmission.tables => context.l10n.speechTables,
    NarrationOmission.quotes => context.l10n.speechQuotes,
    NarrationOmission.images => context.l10n.speechImages,
    NarrationOmission.footnotes => context.l10n.speechFootnotes,
    NarrationOmission.math => context.l10n.speechMathOmitted,
    NarrationOmission.media => context.l10n.speechMediaOmitted,
    NarrationOmission.hidden => context.l10n.speechHiddenOmitted,
    NarrationOmission.unmappedSelection => context.l10n.speechSelectionUnmapped,
  };

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) unawaited(_dismiss());
    },
    child: _buildDialog(context),
  );

  Widget _buildDialog(BuildContext context) {
    final l10n = context.l10n;
    final result = _result;
    final job = _job;
    final idle = !_publishing && _retirement == null;
    final title = widget.sample ? l10n.speechSample : l10n.readAloud;
    final insertionOffered =
        !widget.sample && widget.options.backend.supportsFiles && _insertable;
    return BusyMarkDialogShell(
      title: title,
      maxWidth: BusyMarkSizes.dialogWide,
      closable: idle,
      footer: result != null
          ? BusyMarkGroupedSurface(
              child: Padding(
                padding: const EdgeInsets.all(BusyMarkSpacing.sm),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: BusyMarkSpacing.xs,
                  children: [
                    Text(
                      l10n.speechGenerated,
                      style: busyMarkSectionHeaderStyle(context),
                    ),
                    _buildPlayback(context, result),
                  ],
                ),
              ),
            )
          : job != null
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: BusyMarkSpacing.xs,
              children: [
                BusyMarkProgressIndicator(
                  value: _total == 0
                      ? null
                      : (_finished / _total).clamp(0.0, 1.0),
                  semanticsLabel: l10n.speechProgress,
                ),
                Semantics(
                  liveRegion: true,
                  child: Text(l10n.speechSynthesizing),
                ),
              ],
            )
          : null,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: BusyMarkSpacing.md,
        children: [
          if (!widget.sample)
            BusyMarkGroupedList(
              filled: true,
              children: [
                BusyMarkComboRow<NarrationScope>(
                  title: l10n.speechScope,
                  values: widget.scopes,
                  selected: _scope,
                  labelFor: (scope) => _scopeLabel(context, scope),
                  enabled: idle && job == null && result == null,
                  onSelected: _selectScope,
                ),
              ],
            ),
          Text(
            speechBackendLabel(context, widget.options.backend),
            style: busyMarkSectionHeaderStyle(context),
          ),
          if (widget.options.backend.isCloud && result == null) ...[
            BusyMarkStatusBox(message: l10n.speechCloudConsent),
            Text(l10n.speechInputCharacters(_plan.text.runes.length)),
            if (speechPricingPage(widget.options.backend) case final uri?)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: BusyMarkPushButton.flat(
                  context: context,
                  onPressed: idle ? () => unawaited(launchUrl(uri)) : null,
                  child: Text(l10n.speechProviderPricing),
                ),
              ),
            if (_uncertainCloud)
              BusyMarkStatusBox(
                message: l10n.speechBillingUncertain,
                kind: BusyMarkStatusKind.warning,
              ),
          ],
          if (result != null && widget.options.backend.isCloud)
            Text(_usageLabel(result.usage)),
          if (_system && job == null)
            BusyMarkStatusBox(
              message: l10n.speechUnknownLocality,
              kind: BusyMarkStatusKind.warning,
            ),
          if (widget.insertAsAttachment && insertionOffered && result != null)
            BusyMarkStatusBox(message: l10n.audioNoteAttachment),
          if (_systemCompleted)
            BusyMarkStatusBox(
              message: l10n.speechReadComplete,
              kind: BusyMarkStatusKind.success,
            ),
          if (_error case final error?)
            Semantics(
              liveRegion: true,
              child: BusyMarkStatusBox(
                message: error,
                kind: BusyMarkStatusKind.error,
              ),
            ),
          BusyMarkGroupedSurface(
            child: Padding(
              padding: const EdgeInsets.all(BusyMarkSpacing.md),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 230),
                child: SingleChildScrollView(
                  primary: false,
                  child: SelectableText(
                    _plan.text.isEmpty ? l10n.speechNoText : _plan.text,
                  ),
                ),
              ),
            ),
          ),
          if (_plan.omissions.isNotEmpty)
            BusyMarkGroupedList(
              title: l10n.speechOmissions,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: BusyMarkSpacing.xs,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(_plan.omissions.map(_omission).join(' · ')),
                  ),
                ),
              ],
            ),
        ],
      ),
      actions: [
        BusyMarkDialogButton(
          label: l10n.close,
          onPressed: idle ? _dismiss : null,
        ),
        if (job != null) ...[
          if (_system && _total > 0)
            BusyMarkDialogButton(
              label: _systemPaused ? l10n.audioPlay : l10n.audioPause,
              onPressed: idle && !job.isCancelled ? _toggleSystem : null,
            ),
          BusyMarkDialogButton(
            label: _system ? l10n.speechStop : l10n.speechCancelJob,
            onPressed: !idle || job.isCancelled
                ? null
                : () => setState(job.cancel),
          ),
        ] else if (result == null)
          BusyMarkDialogButton(
            label: widget.sample ? title : l10n.audioPlay,
            suggested: true,
            onPressed: idle && _plan.passages.isNotEmpty
                ? _startGeneration
                : null,
          )
        else if (!widget.sample && widget.options.backend.supportsFiles) ...[
          BusyMarkDialogButton(
            label: l10n.speechSaveAudio,
            suggested: !insertionOffered,
            onPressed: idle ? _save : null,
          ),
          if (widget.insert != null)
            BusyMarkDialogButton(
              label: l10n.insertAudio,
              suggested: true,
              onPressed: idle && insertionOffered ? _insert : null,
            ),
        ],
      ],
    );
  }

  Widget _buildPlayback(BuildContext context, SpeechResult result) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: _audio,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BusyMarkAudioTransport(
            owner: this,
            label: l10n.speechGenerated,
            start: _play,
          ),
          if (!widget.sample && _audio.owns(this))
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                BusyMarkPushButton.flat(
                  context: context,
                  onPressed: () => unawaited(_stopPlayback()),
                  child: Text(l10n.speechStop),
                ),
                if (_audio.seekable) ...[
                  BusyMarkCompactIconButton(
                    tooltip: l10n.speechPreviousSegment,
                    semanticLabel: l10n.speechPreviousSegment,
                    icon: BusyMarkGlyphs.previousSegment,
                    onPressed: () {
                      final target =
                          result.segmentOffsets
                              .where(
                                (offset) =>
                                    offset.inMilliseconds / 1000 <
                                    _audio.position - 0.35,
                              )
                              .lastOrNull ??
                          Duration.zero;
                      unawaited(
                        _audio.seek(this, target.inMilliseconds / 1000),
                      );
                    },
                  ),
                  BusyMarkCompactIconButton(
                    tooltip: l10n.speechNextSegment,
                    semanticLabel: l10n.speechNextSegment,
                    icon: BusyMarkGlyphs.nextSegment,
                    onPressed: () {
                      final target = result.segmentOffsets
                          .where(
                            (offset) =>
                                offset.inMilliseconds / 1000 >
                                _audio.position + 0.1,
                          )
                          .firstOrNull;
                      if (target != null) {
                        unawaited(
                          _audio.seek(this, target.inMilliseconds / 1000),
                        );
                      }
                    },
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class AssetPublicationUiException implements Exception {
  const AssetPublicationUiException(this.message);
  final String message;
}
