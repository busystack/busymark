import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:busymark/src/app/busymark_design.dart';
import 'package:busymark/src/app/busymark_dialogs.dart';
import 'package:busymark/src/app/localization.dart';
import 'package:busymark/src/core/save_destination.dart';
import 'package:busymark/src/editor/document_audio_view.dart';
import 'package:busymark/src/speech/narration.dart';
import 'package:busymark/src/speech/speech.dart';
import 'package:busymark/src/assistance/speech_dialog.dart';
import 'package:busymark/src/speech/speech_pcm.dart';
import 'package:busymark/src/speech/speech_preferences.dart';
import 'package:flutter/services.dart'
    show
        EventChannel,
        LogicalKeyboardKey,
        MethodCall,
        MethodChannel,
        PlatformException,
        StandardMethodCodec;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const window = MethodChannel('yaru_window');
  const windowEvents = EventChannel('yaru_window/events');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  setUp(() {
    messenger.setMockMethodCallHandler(
      window,
      (call) async =>
          call.method == 'state' ? <String, Object?>{'active': true} : null,
    );
    messenger.setMockStreamHandler(
      windowEvents,
      MockStreamHandler.inline(onListen: (_, _) {}, onCancel: (_) {}),
    );
  });
  tearDown(() {
    messenger.setMockMethodCallHandler(window, null);
    messenger.setMockStreamHandler(windowEvents, null);
  });

  testWidgets('Russian speech review localizes credential failures offline', (
    tester,
  ) async {
    const channel = MethodChannel('com.busymark.app/secure_credentials');
    final messenger = tester.binding.defaultBinaryMessenger;
    var vaultAvailable = false;
    var requests = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'read');
      if (!vaultAvailable) throw PlatformException(code: 'unavailable');
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    for (final available in [false, true]) {
      vaultAvailable = available;
      await _mount(
        tester,
        service: _CloudConfigurationSpeechService(
          client: () => MockClient((_) async {
            requests++;
            throw StateError('No request is allowed without a credential');
          }),
        ),
        options: const SpeechOptions(backend: SpeechBackend.elevenLabs),
        onOpenSettings: () {},
        locale: const Locale('ru'),
      );
      final l10n = _l10n(tester);
      expect(_isEnabled(tester, l10n.audioPlay), isFalse);
      expect(
        find.text(
          available
              ? l10n.speechCredentialKeyRequired
              : l10n.speechCredentialStoreUnavailable,
        ),
        findsOneWidget,
      );
      expect(_action(l10n.openSpeechSettings), findsOneWidget);
      await tester.tap(_action(l10n.close));
      await tester.pumpAndSettle();
    }
    expect(requests, 0);
    expect(
      find.text('BusyMark could not access the secure credential service.'),
      findsNothing,
    );
  });

  testWidgets('Read Aloud filters provider choices as availability settles', (
    tester,
  ) async {
    final gemini = Completer<SpeechAvailability>();
    final service = _ControlledSpeechService(
      availability: {
        SpeechBackend.system: SpeechAvailability.unavailable,
        SpeechBackend.espeak: SpeechAvailability.ready,
        SpeechBackend.piper: SpeechAvailability.unavailable,
        SpeechBackend.gemini: gemini.future,
        SpeechBackend.openai: SpeechAvailability.credentialMissing,
        SpeechBackend.elevenLabs: SpeechAvailability.notConfigured,
        SpeechBackend.ollama: SpeechAvailability.unavailable,
      },
    );
    const preferences = SpeechPreferences(backend: SpeechBackend.piper);
    var settingsOpened = false;
    await _mount(
      tester,
      service: service,
      preferences: preferences,
      onOpenSettings: () => settingsOpened = true,
    );
    final l10n = _l10n(tester);
    final provider = find.byType(BusyMarkComboRow<SpeechBackend>);
    BusyMarkComboRow<SpeechBackend> row() => tester.widget(provider);
    expect(row().selected, SpeechBackend.piper);
    expect(row().subtitle, l10n.speechUnavailable);
    expect(row().values, [SpeechBackend.espeak, SpeechBackend.piper]);
    expect(_isEnabled(tester, l10n.audioPlay), isFalse);

    gemini.complete(SpeechAvailability.unverified);
    await tester.pumpAndSettle();
    expect(row().values, [
      SpeechBackend.espeak,
      SpeechBackend.piper,
      SpeechBackend.gemini,
    ]);
    await tester.tap(provider);
    await tester.pumpAndSettle();
    for (final label in [l10n.speechSystem, 'OpenAI', 'ElevenLabs', 'Ollama']) {
      expect(find.text(label), findsNothing);
    }
    await tester.tap(find.text('Gemini').last);
    await tester.pumpAndSettle();
    expect(row().selected, SpeechBackend.gemini);
    expect(row().subtitle, l10n.speechProviderUnverified);
    expect(_isEnabled(tester, l10n.audioPlay), isTrue);
    expect(_action(l10n.openSpeechSettings), findsOneWidget);
    await tester.tap(provider);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Piper · ${l10n.speechUnavailable}'));
    await tester.pumpAndSettle();
    expect(row().selected, SpeechBackend.piper);
    expect(row().subtitle, l10n.speechUnavailable);
    expect(_isEnabled(tester, l10n.audioPlay), isFalse);
    expect(service.requests, 0);
    expect(preferences.backend, SpeechBackend.piper);
    await tester.tap(_action(l10n.openSpeechSettings));
    await tester.pumpAndSettle();
    expect(settingsOpened, isTrue);
  });

  testWidgets(
    'operation-local provider retains its voice, model and language',
    (tester) async {
      final playback = _NativePlaybackFixture(tester);
      final service = _ControlledSpeechService();
      const gemini = SpeechOptions(
        backend: SpeechBackend.gemini,
        voice: 'Kore',
        model: 'gemini-3.8-flash-tts',
        language: 'ru',
      );
      const settings = SpeechPreferences(
        providers: {SpeechBackend.gemini: gemini},
      );
      final optionsUsed = <SpeechOptions>[];
      await _mount(
        tester,
        service: service,
        preferences: settings,
        planForProvider: (scope, options) {
          optionsUsed.add(options);
          return _plan(
            scope,
            text: options.language.isEmpty
                ? 'English fixture.'
                : 'Только выбранная фраза.',
          );
        },
      );
      final l10n = _l10n(tester);
      final provider = find.byType(BusyMarkComboRow<SpeechBackend>);
      final scope = find.byType(BusyMarkComboRow<NarrationScope>);
      expect(
        provider.evaluate().single.widget,
        isA<BusyMarkComboRow<SpeechBackend>>().having(
          (row) => row.selected,
          'provider',
          SpeechBackend.espeak,
        ),
      );
      expect(
        tester.widget<BusyMarkComboRow<SpeechBackend>>(provider).title,
        l10n.speechProvider,
      );
      expect(
        provider
            .evaluate()
            .single
            .findAncestorWidgetOfExactType<BusyMarkGroupedList>(),
        same(
          scope
              .evaluate()
              .single
              .findAncestorWidgetOfExactType<BusyMarkGroupedList>(),
        ),
      );
      expect(find.text(l10n.speechNarrationPreview), findsOneWidget);
      await tester.tap(provider);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gemini').last);
      await tester.pumpAndSettle();
      expect(find.text('Только выбранная фраза.'), findsOneWidget);
      expect(optionsUsed.last, same(gemini));
      expect(service.requests, 0);
      await _beginReadAloud(tester, service, playback, l10n);
      expect(service.requestedOptions, same(gemini));
      expect(service.segments.single.text, 'Только выбранная фраза.');
      expect(settings.backend, SpeechBackend.espeak);
      await _completeReadAloud(tester, service, playback, l10n, _result());
      expect(
        tester.widget<BusyMarkComboRow<SpeechBackend>>(provider).enabled,
        isFalse,
      );
      await tester.tap(_action(l10n.close));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('document scope, consent and result use the shared modal', (
    tester,
  ) async {
    final playback = _NativePlaybackFixture(tester);
    final service = _ControlledSpeechService();
    final result = _result();
    final publication = Completer<bool>();
    final plans = <NarrationScope>[];
    final inserted = <({NarrationPlan plan, Uint8List bytes, String? path})>[];
    await _mount(
      tester,
      service: service,
      options: const SpeechOptions(backend: SpeechBackend.openai),
      planForScope: (scope) {
        plans.add(scope);
        return _plan(scope);
      },
      insertAsAttachment: true,
      insert: (plan, bytes, path) {
        inserted.add((plan: plan, bytes: bytes, path: path));
        return publication.future;
      },
    );
    final l10n = _l10n(tester);
    final scope = find.byType(BusyMarkComboRow<NarrationScope>);
    expect(find.byType(BusyMarkDialogShell), findsOneWidget);
    expect(find.byType(BusyMarkDialogTitleBar), findsOneWidget);
    expect(find.byType(BusyMarkModalShortcutBoundary), findsOneWidget);
    expect(find.text(l10n.speechCloudConsent), findsOneWidget);
    expect(find.text('OpenAI'), findsOneWidget);
    expect(find.text(l10n.speechProviderPricing), findsOneWidget);
    expect(
      find.text(l10n.speechInputCharacters('Whole draft.'.runes.length)),
      findsOneWidget,
    );
    expect(find.widgetWithText(SelectableText, 'Whole draft.'), findsOneWidget);
    expect(service.requests, 0);

    await tester.tap(scope);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.speechSection).last);
    await tester.pumpAndSettle();
    expect(plans, [NarrationScope.document, NarrationScope.section]);
    expect(
      find.widgetWithText(SelectableText, 'Section only.'),
      findsOneWidget,
    );
    expect(service.requests, 0);

    final delayedSelection = tester
        .widget<BusyMarkComboRow<NarrationScope>>(scope)
        .onSelected;
    expect(_action(l10n.speechSaveAudio), findsNothing);
    expect(_action(l10n.insertAudio), findsNothing);
    await _beginReadAloud(tester, service, playback, l10n);
    expect(service.segments.single.text, 'Section only.');
    expect(
      tester.widget<BusyMarkComboRow<NarrationScope>>(scope).enabled,
      isFalse,
    );
    delayedSelection(NarrationScope.document);
    expect(plans, [NarrationScope.document, NarrationScope.section]);
    service.onProgress?.call(1, 2);
    await tester.pump();
    final progress = tester.widget<BusyMarkProgressIndicator>(
      find.byType(BusyMarkProgressIndicator),
    );
    expect(progress.value, 0.5);
    expect(progress.semanticsLabel, l10n.speechProgress);

    await _completeReadAloud(tester, service, playback, l10n, result);
    expect(find.byType(BusyMarkAudioTransport), findsOneWidget);
    expect(find.textContaining(l10n.speechInputTokens(4)), findsOneWidget);
    expect(find.textContaining(l10n.speechOutputTokens(8)), findsOneWidget);
    expect(
      find.widgetWithText(BusyMarkStatusBox, l10n.audioNoteAttachment),
      findsOneWidget,
    );
    expect(_action(l10n.speechSaveAudio), findsOneWidget);
    await tester.tap(_action(l10n.insertAudio));
    await tester.pump();
    expect(
      tester.widget<BusyMarkDialogButton>(_action(l10n.close)).onPressed,
      isNull,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.byType(SpeechNarrationDialog), findsOneWidget);
    expect(inserted.single.plan.scope, NarrationScope.section);
    expect(inserted.single.bytes, result.wavBytes);
    expect(inserted.single.path, isNull);
    publication.complete(false);
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(BusyMarkStatusBox, l10n.audioStaleTarget),
      findsOneWidget,
    );
    expect(service.requests, 1);
    await _runResultAction(tester, l10n.close);
    expect(find.byType(SpeechNarrationDialog), findsNothing);
    expect(playback.opened.single.parent.existsSync(), isFalse);
  });

  testWidgets('playback, repeated saves and insertion share one recording', (
    tester,
  ) async {
    final playback = _NativePlaybackFixture(tester);
    final service = _ControlledSpeechService();
    final output = _outputDirectory();
    final first = File('${output.path}/chosen one.wav');
    final second = File('${output.path}/chosen two.wav')
      ..writeAsStringSync('previous recording');
    var chooserCalls = 0;
    _mockSaveChooser(tester, () {
      final file = [first, second][chooserCalls++];
      return SaveDestination.inspect(file.path).chooserReview;
    });
    final inserted = <String?>[];
    await _mount(
      tester,
      service: service,
      insert: (plan, bytes, path) async {
        expect(plan.insertionOffset, 0);
        expect(File(path!).readAsBytesSync(), bytes);
        inserted.add(path);
        return true;
      },
    );
    final l10n = _l10n(tester);
    expect(service.requests, 0);
    expect(playback.calls, isEmpty);
    final result = await _startReadAloud(tester, service, playback, l10n);
    final temporary = playback.opened.single;
    expect(temporary.readAsBytesSync(), result.wavBytes);
    await tester.tap(_playbackButton(l10n.audioPause));
    await tester.pump();
    expect(_playbackButton(l10n.audioPlay), findsOneWidget);
    await tester.tap(_playbackButton(l10n.audioPlay));
    await tester.pump();
    await playback.emit('ended');
    await tester.pump();
    await tester.tap(_playbackButton(l10n.audioPlay));
    await tester.pump();
    expect(playback.calls.where((call) => call != 'position'), [
      'open',
      'pause',
      'play',
      'play',
    ]);
    final volume = tester.widget<BusyMarkRangeSlider>(
      find.byWidgetPredicate(
        (widget) =>
            widget is BusyMarkRangeSlider && widget.label == l10n.audioVolume,
      ),
    );
    volume.onChanged!(0.6);
    final rate = tester.widget<BusyMarkPopupSelector<double>>(
      find.byType(BusyMarkPopupSelector<double>),
    );
    rate.onSelected(1.25);
    await tester.pump();
    expect(playback.calls, containsAll(['audio', 'seek']));

    for (final file in [first, second]) {
      await _runResultAction(tester, l10n.speechSaveAudio);
      expect(_isEnabled(tester, l10n.speechSaveAudio), isTrue);
      expect(file.readAsBytesSync(), result.wavBytes);
      expect(inserted, isEmpty);
    }
    expect(chooserCalls, 2);
    await _runResultAction(tester, l10n.insertAudio);
    expect(find.byType(SpeechNarrationDialog), findsNothing);
    expect(inserted, [second.path]);
    expect(chooserCalls, 2);
    expect(
      output.listSync().map((entry) => entry.path),
      unorderedEquals([first.path, second.path]),
    );
    expect(service.requests, 1);
    expect(temporary.existsSync(), isFalse);
    expect(temporary.parent.existsSync(), isFalse);
    expect(playback.calls.last, 'close');
  });

  testWidgets(
    'cancelling and failing a native save preserve a read-only result',
    (tester) async {
      final playback = _NativePlaybackFixture(tester);
      final service = _ControlledSpeechService();
      final output = _outputDirectory();
      final recording = File('${output.path}/saved.wav');
      var chooserCalls = 0;
      _mockSaveChooser(
        tester,
        () => switch (chooserCalls++) {
          0 => null,
          1 => SaveDestination.inspect(
            playback.opened.single.path,
          ).chooserReview,
          2 => SaveDestination.inspect(
            '/proc/busymark-unwritable-fixture.wav',
          ).chooserReview,
          _ => SaveDestination.inspect(recording.path).chooserReview,
        },
      );
      await _mount(tester, service: service);
      final l10n = _l10n(tester);
      final result = await _startReadAloud(tester, service, playback, l10n);
      expect(_action(l10n.insertAudio), findsNothing);

      await _runResultAction(tester, l10n.speechSaveAudio);
      expect(_isEnabled(tester, l10n.speechSaveAudio), isTrue);
      expect(output.listSync(), isEmpty);
      expect(find.byType(BusyMarkAudioTransport), findsOneWidget);
      for (final calls in [2, 3]) {
        await _runResultAction(tester, l10n.speechSaveAudio);
        expect(chooserCalls, calls);
        expect(_isEnabled(tester, l10n.speechSaveAudio), isTrue);
        expect(find.text(l10n.documentSaveFailed), findsOneWidget);
        expect(find.byType(BusyMarkAudioTransport), findsOneWidget);
        expect(playback.opened.single.readAsBytesSync(), result.wavBytes);
        expect(service.requests, 1);
      }
      await _runResultAction(tester, l10n.speechSaveAudio);
      expect(_isEnabled(tester, l10n.speechSaveAudio), isTrue);
      expect(recording.readAsBytesSync(), result.wavBytes);
      expect(chooserCalls, 4);
      expect(service.requests, 1);
      await _runResultAction(tester, l10n.close);
      expect(find.byType(SpeechNarrationDialog), findsNothing);
    },
  );

  testWidgets(
    'insertion prompts again if the previously saved recording changes',
    (tester) async {
      final playback = _NativePlaybackFixture(tester);
      final service = _ControlledSpeechService();
      final output = _outputDirectory();
      final original = File('${output.path}/first.wav');
      final replacement = File('${output.path}/chosen.wav');
      var chooserCalls = 0;
      _mockSaveChooser(
        tester,
        () => switch (chooserCalls++) {
          0 => SaveDestination.inspect(original.path).chooserReview,
          1 => null,
          _ => SaveDestination.inspect(replacement.path).chooserReview,
        },
      );
      final inserted = <String>[];
      await _mount(
        tester,
        service: service,
        insert: (_, bytes, path) async {
          expect(File(path!).readAsBytesSync(), bytes);
          inserted.add(path);
          return true;
        },
      );
      final l10n = _l10n(tester);
      await _startReadAloud(tester, service, playback, l10n);
      await _runResultAction(tester, l10n.speechSaveAudio);
      expect(_isEnabled(tester, l10n.insertAudio), isTrue);
      expect(original.existsSync(), isTrue);
      original.writeAsStringSync('externally replaced recording');
      await _runResultAction(tester, l10n.insertAudio);
      expect(_isEnabled(tester, l10n.insertAudio), isTrue);
      expect(inserted, isEmpty);
      expect(chooserCalls, 2);
      expect(_isEnabled(tester, l10n.speechSaveAudio), isTrue);
      await _runResultAction(tester, l10n.insertAudio);
      expect(find.byType(SpeechNarrationDialog), findsNothing);
      expect(inserted, [replacement.path]);
      expect(original.readAsStringSync(), 'externally replaced recording');
      expect(chooserCalls, 3);
      expect(service.requests, 1);
    },
  );

  testWidgets(
    'a document retired during the chooser cannot receive narration',
    (tester) async {
      final playback = _NativePlaybackFixture(tester);
      final service = _ControlledSpeechService();
      final output = _outputDirectory();
      final stale = File('${output.path}/stale.wav');
      final independent = File('${output.path}/independent.wav');
      final offered = Completer<Map<String, String?>?>();
      var chooserCalls = 0;
      _mockSaveChooser(
        tester,
        () => chooserCalls++ == 0
            ? offered.future
            : SaveDestination.inspect(independent.path).chooserReview,
      );
      var current = true;
      await _mount(
        tester,
        service: service,
        canInsert: () => current,
        insert: (_, _, _) async => fail('The original document is stale'),
      );
      final l10n = _l10n(tester);
      final result = await _startReadAloud(tester, service, playback, l10n);
      await tester.tap(_action(l10n.insertAudio));
      await tester.pump();
      expect(chooserCalls, 1);
      current = false;
      offered.complete(SaveDestination.inspect(stale.path).chooserReview);
      await tester.pumpAndSettle();
      expect(find.text(l10n.audioStaleTarget), findsOneWidget);
      expect(stale.existsSync(), isFalse);
      expect(_isEnabled(tester, l10n.insertAudio), isFalse);
      await _runResultAction(tester, l10n.speechSaveAudio);
      expect(_isEnabled(tester, l10n.speechSaveAudio), isTrue);
      expect(independent.readAsBytesSync(), result.wavBytes);
      expect(service.requests, 1);
      await _runResultAction(tester, l10n.close);
      expect(find.byType(SpeechNarrationDialog), findsNothing);
    },
  );

  testWidgets('Escape waits for cancellation and restores the opening focus', (
    tester,
  ) async {
    final service = _ControlledSpeechService();
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await _mount(tester, service: service, focus: focus);
    final l10n = _l10n(tester);
    final generate = tester.widget<BusyMarkDialogButton>(
      _action(l10n.audioPlay),
    );
    generate.onPressed!();
    generate.onPressed!();
    await tester.pump();
    expect(service.requests, 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(service.cancellation?.isCancelled, isTrue);
    expect(find.byType(SpeechNarrationDialog), findsOneWidget);

    service.completion.complete(_result());
    await tester.pumpAndSettle();
    expect(find.byType(SpeechNarrationDialog), findsNothing);
    expect(find.byType(BusyMarkAudioTransport), findsNothing);
    expect(FocusManager.instance.primaryFocus, same(focus));
    expect(tester.takeException(), isNull);
  });

  testWidgets('all narration scopes update the transcript before synthesis', (
    tester,
  ) async {
    final service = _ControlledSpeechService();
    await _mount(
      tester,
      service: service,
      planForScope: (scope) =>
          _plan(scope, text: 'Transcript for ${scope.name}'),
    );
    final scope = find.byType(BusyMarkComboRow<NarrationScope>);
    final l10n = _l10n(tester);
    for (final (expected, label) in [
      (NarrationScope.selection, l10n.speechSelection),
      (NarrationScope.block, l10n.speechBlock),
      (NarrationScope.section, l10n.speechSection),
      (NarrationScope.document, l10n.speechDocument),
    ]) {
      await tester.tap(scope);
      await tester.pumpAndSettle();
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
      expect(
        tester.widget<BusyMarkComboRow<NarrationScope>>(scope).selected,
        expected,
      );
      expect(
        find.widgetWithText(SelectableText, 'Transcript for ${expected.name}'),
        findsOneWidget,
      );
      expect(service.requests, 0);
    }
    await tester.tap(_action(l10n.close));
    await tester.pumpAndSettle();
  });

  testWidgets('the sample stays usable in a narrow scaled RTL modal', (
    tester,
  ) async {
    final service = _ControlledSpeechService();
    await tester.binding.setSurfaceSize(const Size(360, 460));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _mount(
      tester,
      service: service,
      sample: true,
      locale: const Locale('ar'),
      textScaler: TextScaler.linear(1.6),
      planForScope: (scope) => _plan(
        scope,
        text: List.filled(40, 'A passage long enough to scroll.').join(' '),
      ),
    );
    final l10n = _l10n(tester);
    expect(
      Directionality.of(tester.element(find.byType(BusyMarkDialogShell))),
      TextDirection.rtl,
    );
    expect(find.byType(BusyMarkComboRow<NarrationScope>), findsNothing);
    expect(service.requests, 0);
    await tester.tap(_action(l10n.speechSample));
    await tester.pump();
    expect(service.requests, 1);
    service.completion.complete(_result());
    await tester.pumpAndSettle();
    final play = find.byWidgetPredicate(
      (widget) =>
          widget is BusyMarkCompactIconButton &&
          widget.semanticLabel == l10n.audioPlay,
    );
    expect(play.hitTestable(), findsOneWidget);
    expect(_action(l10n.speechSaveAudio), findsNothing);
    expect(_action(l10n.insertAudio), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(SpeechNarrationDialog), findsNothing);
  });

  testWidgets('system Read Aloud keeps its own pause, resume and stop', (
    tester,
  ) async {
    final service = _ControlledSystemSpeechService();
    await _mount(
      tester,
      service: service,
      options: const SpeechOptions(
        backend: SpeechBackend.system,
        model: 'unverified-module',
      ),
      insert: (_, _, _) async => fail('System Speech cannot insert files.'),
    );
    final l10n = _l10n(tester);
    expect(
      find.widgetWithText(BusyMarkStatusBox, l10n.speechUnknownLocality),
      findsOneWidget,
    );
    expect(service.cancellation, isNull);
    await tester.tap(_action(l10n.audioPlay));
    await tester.pump();
    expect(service.allowedUnverifiedModule, isTrue);
    await tester.tap(_action(l10n.audioPause));
    await tester.pump();
    await tester.tap(_action(l10n.audioPlay));
    await tester.pump();
    expect(service.controls, ['pause', 'resume']);
    await tester.tap(_action(l10n.speechStop));
    await tester.pump();
    expect(service.cancellation?.isCancelled, isTrue);
    service.completion.complete();
    await tester.pumpAndSettle();
    expect(_action(l10n.audioPlay), findsOneWidget);
    expect(_action(l10n.speechSaveAudio), findsNothing);
    expect(_action(l10n.insertAudio), findsNothing);
    expect(find.byType(BusyMarkAudioTransport), findsNothing);
    await tester.tap(_action(l10n.close));
    await tester.pumpAndSettle();
  });
}

Finder _action(String label) => find.byWidgetPredicate(
  (widget) => widget is BusyMarkDialogButton && widget.label == label,
);

Finder _playbackButton(String label) => find.byWidgetPredicate(
  (widget) =>
      widget is BusyMarkCompactIconButton && widget.semanticLabel == label,
);

bool _isEnabled(WidgetTester tester, String label) =>
    _action(label).evaluate().isNotEmpty &&
    tester.widget<BusyMarkDialogButton>(_action(label)).onPressed != null;

Directory _fixtureDirectory(String prefix) {
  // Widget tests exercise real WAV publication and cleanup. Isolate them from
  // unrelated host disk flush contention when a Linux tmpfs is available.
  final sharedMemory = Directory('/dev/shm');
  final parent = Platform.isLinux && sharedMemory.existsSync()
      ? sharedMemory
      : Directory.systemTemp;
  final directory = parent.createTempSync(prefix);
  addTearDown(() => directory.delete(recursive: true));
  return directory;
}

Directory _outputDirectory() => _fixtureDirectory('read-aloud-save-test-');

void _mockSaveChooser(
  WidgetTester tester,
  FutureOr<Map<String, String?>?> Function() review,
) {
  const chooser = MethodChannel('busymark/save_chooser');
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(chooser, (call) async {
    expect(call.method, 'save');
    expect(call.arguments['acceptLabel'], 'Save');
    expect(call.arguments['suggestedName'], 'fixture.wav');
    expect(call.arguments['patterns'], ['*.wav']);
    return await review();
  });
  addTearDown(() => messenger.setMockMethodCallHandler(chooser, null));
}

const _ioFixtureBudget = Duration(seconds: 3);

Future<void> _runResultAction(WidgetTester tester, String label) async {
  final callback = tester
      .widget<BusyMarkDialogButton>(_action(label))
      .onPressed;
  expect(callback, isA<Future<void> Function()>(), reason: label);
  // The button dispatches a void callback. Await the actual action so frames
  // do not have to race native replies and publication or cleanup on disk.
  await tester.runAsync(() async {
    await (callback as Future<void> Function())().timeout(
      _ioFixtureBudget,
      onTimeout: () => fail('$label did not finish'),
    );
  });
  await tester.pumpAndSettle();
}

Future<void> _beginReadAloud(
  WidgetTester tester,
  _ControlledSpeechService service,
  _NativePlaybackFixture playback,
  AppLocalizations l10n,
) async {
  await tester.runAsync(
    () => IOOverrides.runZoned(() async {
      await tester.tap(_action(l10n.audioPlay));
      await service.requestStarted.future.timeout(
        _ioFixtureBudget,
        onTimeout: () => fail('Play did not start synthesis'),
      );
    }, getSystemTempDirectory: playback.requestTemporaryRoot),
  );
  await tester.pump();
}

Future<void> _completeReadAloud(
  WidgetTester tester,
  _ControlledSpeechService service,
  _NativePlaybackFixture playback,
  AppLocalizations l10n,
  SpeechResult result,
) async {
  // Synthesis completion hands off to real temporary-file I/O. Share its
  // real async zone and use the mocked native open signal as the barrier.
  await tester.runAsync(() async {
    service.completion.complete(result);
    await playback.firstOpen.future.timeout(
      _ioFixtureBudget,
      onTimeout: () => fail(
        'Native playback did not open. '
        'Temporary directory requested: ${playback.temporaryRootRequested}. '
        'Native calls: ${playback.calls}',
      ),
    );
  });
  await tester.pumpAndSettle();
  expect(playback.opened, hasLength(1));
  expect(
    playback.opened.single.parent.parent.path,
    playback.temporaryRoot.path,
  );
  expect(_playbackButton(l10n.audioPause), findsOneWidget);
  expect(_isEnabled(tester, l10n.speechSaveAudio), isTrue);
}

Future<SpeechResult> _startReadAloud(
  WidgetTester tester,
  _ControlledSpeechService service,
  _NativePlaybackFixture playback,
  AppLocalizations l10n,
) async {
  expect(service.requests, 0);
  await _beginReadAloud(tester, service, playback, l10n);
  expect(service.requests, 1);
  final result = _result();
  await _completeReadAloud(tester, service, playback, l10n, result);
  return result;
}

class _NativePlaybackFixture {
  _NativePlaybackFixture(WidgetTester tester)
    : _messenger = tester.binding.defaultBinaryMessenger,
      temporaryRoot = _fixtureDirectory('read-aloud-playback-test-') {
    _messenger.setMockMethodCallHandler(_channel, (call) async {
      final arguments = call.arguments as Map;
      calls.add(call.method);
      switch (call.method) {
        case 'open':
          opened.add(File(arguments['path'] as String));
          _session = arguments['id'] as int;
          await emit('playing');
          if (!firstOpen.isCompleted) firstOpen.complete();
        case 'play':
          await emit('playing');
        case 'pause':
          await emit('paused');
        case 'position':
          return {'position': 0.0, 'duration': 0.1, 'seekable': true};
      }
      return true;
    });
    addTearDown(() => _messenger.setMockMethodCallHandler(_channel, null));
  }

  static const _channel = MethodChannel('com.busymark.app/audio_player');
  final TestDefaultBinaryMessenger _messenger;
  final Directory temporaryRoot;
  bool temporaryRootRequested = false;
  final calls = <String>[];
  final opened = <File>[];
  final firstOpen = Completer<void>.sync();
  int? _session;

  Directory requestTemporaryRoot() {
    temporaryRootRequested = true;
    return temporaryRoot;
  }

  Future<void> emit(String state) => _messenger.handlePlatformMessage(
    _channel.name,
    const StandardMethodCodec().encodeMethodCall(
      MethodCall('state', {'id': _session, 'state': state}),
    ),
    (_) {},
  );
}

AppLocalizations _l10n(WidgetTester tester) =>
    tester.element(find.byType(SpeechNarrationDialog)).l10n;

Future<void> _mount(
  WidgetTester tester, {
  required SpeechService service,
  SpeechOptions options = const SpeechOptions(backend: SpeechBackend.espeak),
  NarrationPlan Function(NarrationScope) planForScope = _plan,
  NarrationPlan Function(NarrationScope, SpeechOptions)? planForProvider,
  SpeechPreferences? preferences,
  VoidCallback? onOpenSettings,
  Future<bool> Function(NarrationPlan, Uint8List, String?)? insert,
  bool Function()? canInsert,
  FocusNode? focus,
  bool sample = false,
  bool insertAsAttachment = false,
  Locale locale = const Locale('en'),
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: busyMarkLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: textScaler),
        child: child!,
      ),
      home: Scaffold(
        body: Builder(
          builder: (context) => BusyMarkPushButton.standard(
            focusNode: focus,
            onPressed: () => unawaited(
              showSpeechNarrationDialog(
                context,
                preferences:
                    preferences ??
                    SpeechPreferences(
                      backend: options.backend,
                    ).copyWith(options: options),
                planForScope:
                    planForProvider ?? (scope, _) => planForScope(scope),
                onOpenSettings: onOpenSettings,
                initialScope: NarrationScope.document,
                scopes: NarrationScope.values,
                suggestedFilename: 'fixture.wav',
                sample: sample,
                insertAsAttachment: insertAsAttachment,
                canInsert: canInsert,
                insert: insert,
                service: service,
              ),
            ),
            child: const Text('Open fixture'),
          ),
        ),
      ),
    ),
  );
  focus?.requestFocus();
  await tester.pump();
  await tester.tap(find.text('Open fixture'));
  await tester.pumpAndSettle();
}

NarrationPlan _plan(NarrationScope scope, {String? text}) => NarrationPlan(
  documentId: 'fixture-document',
  providerId: 'fixture-provider',
  revision: 1,
  scope: scope,
  insertionOffset: 0,
  passages: [
    (
      speech: SpeechSegment(
        text ??
            (scope == NarrationScope.section
                ? 'Section only.'
                : 'Whole draft.'),
      ),
      source: null,
    ),
  ],
  omissions: const [NarrationOmission.media],
);

SpeechResult _result() => SpeechResult(
  wavBytes: encodeSpeechWave(SpeechPcm(Uint8List(1600), sampleRate: 8000)),
  duration: const Duration(milliseconds: 100),
  usage: const [SpeechUsage(inputTokens: 4, outputTokens: 8)],
  segmentOffsets: const [Duration.zero],
);

class _CloudConfigurationSpeechService extends SpeechService {
  _CloudConfigurationSpeechService({required super.client});

  @override
  Future<SpeechAvailability> checkAvailability(
    SpeechOptions options, {
    required AiCancellationToken cancellationToken,
  }) async => options.backend.isCloud
      ? super.checkAvailability(options, cancellationToken: cancellationToken)
      : SpeechAvailability.unavailable;
}

class _ControlledSpeechService extends SpeechService {
  _ControlledSpeechService({this.availability = const {}});

  final Map<SpeechBackend, FutureOr<SpeechAvailability>> availability;
  late final completion = Completer<SpeechResult>();
  final requestStarted = Completer<void>.sync();
  List<SpeechSegment> segments = const [];
  AiCancellationToken? cancellation;
  void Function(int, int)? onProgress;
  int requests = 0;
  SpeechOptions? requestedOptions;

  @override
  Future<SpeechAvailability> checkAvailability(
    SpeechOptions options, {
    required AiCancellationToken cancellationToken,
  }) async =>
      availability[options.backend] ??
      (options.backend.isCloud
          ? SpeechAvailability.unverified
          : SpeechAvailability.ready);

  @override
  Future<SpeechResult> generate(
    List<SpeechSegment> segments,
    SpeechOptions options, {
    required AiCancellationToken cancellationToken,
    void Function(int completed, int total)? onProgress,
    bool resumeCompletedChunks = false,
  }) {
    requests++;
    requestedOptions = options;
    this.segments = segments;
    cancellation = cancellationToken;
    this.onProgress = onProgress;
    if (!requestStarted.isCompleted) requestStarted.complete();
    return completion.future;
  }
}

class _ControlledSystemSpeechService extends SpeechService {
  final completion = Completer<void>();
  final controls = <String>[];
  AiCancellationToken? cancellation;
  bool? allowedUnverifiedModule;

  @override
  Future<SpeechAvailability> checkAvailability(
    SpeechOptions options, {
    required AiCancellationToken cancellationToken,
  }) async => SpeechAvailability.ready;

  @override
  Future<void> readSystem(
    List<SpeechSegment> segments,
    SpeechOptions options, {
    required AiCancellationToken cancellationToken,
    bool allowUnverifiedModule = false,
    void Function(int completed, int total)? onProgress,
  }) {
    cancellation = cancellationToken;
    allowedUnverifiedModule = allowUnverifiedModule;
    onProgress?.call(0, segments.length);
    return completion.future;
  }

  @override
  Future<void> pauseSystem() async => controls.add('pause');

  @override
  Future<void> resumeSystem() async => controls.add('resume');
}
