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
import 'package:busymark/src/speech/speech_dialog.dart';
import 'package:busymark/src/speech/speech_pcm.dart';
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
    await _mount(
      tester,
      service: SpeechService(
        client: () => MockClient((_) async {
          requests++;
          throw StateError('No request is allowed without a credential');
        }),
      ),
      options: const SpeechOptions(backend: SpeechBackend.elevenLabs),
      sample: true,
      locale: const Locale('ru'),
    );
    final l10n = _l10n(tester);
    for (final (available, label) in [
      (false, l10n.speechCredentialStoreUnavailable),
      (true, l10n.speechCredentialKeyRequired),
    ]) {
      vaultAvailable = available;
      await tester.tap(_action(l10n.speechSample));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(BusyMarkStatusBox, label), findsOneWidget);
    }
    expect(requests, 0);
    expect(
      find.text('BusyMark could not access the secure credential service.'),
      findsNothing,
    );
  });

  testWidgets('document scope, consent and result use the shared modal', (
    tester,
  ) async {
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
    expect(
      find.widgetWithText(BusyMarkStatusBox, l10n.speechCloudConsent),
      findsOneWidget,
    );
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
    await tester.tap(_action(l10n.audioPlay));
    await tester.pump();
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

    service.completion.complete(result);
    await _waitFor(
      tester,
      () => _action(l10n.speechSaveAudio).evaluate().isNotEmpty,
    );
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
    await tester.tap(_action(l10n.close));
    await _waitFor(
      tester,
      () => find.byType(SpeechNarrationDialog).evaluate().isEmpty,
    );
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
      await tester.tap(_action(l10n.speechSaveAudio));
      await _waitFor(tester, () => _isEnabled(tester, l10n.speechSaveAudio));
      expect(file.readAsBytesSync(), result.wavBytes);
      expect(inserted, isEmpty);
    }
    expect(chooserCalls, 2);
    await tester.tap(_action(l10n.insertAudio));
    await _waitFor(
      tester,
      () => find.byType(SpeechNarrationDialog).evaluate().isEmpty,
    );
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

      await tester.tap(_action(l10n.speechSaveAudio));
      await _waitFor(tester, () => _isEnabled(tester, l10n.speechSaveAudio));
      expect(output.listSync(), isEmpty);
      expect(find.byType(BusyMarkAudioTransport), findsOneWidget);
      for (final calls in [2, 3]) {
        await tester.tap(_action(l10n.speechSaveAudio));
        await _waitFor(
          tester,
          () =>
              chooserCalls == calls &&
              _isEnabled(tester, l10n.speechSaveAudio) &&
              find.text(l10n.documentSaveFailed).evaluate().isNotEmpty,
        );
        expect(find.byType(BusyMarkAudioTransport), findsOneWidget);
        expect(playback.opened.single.readAsBytesSync(), result.wavBytes);
        expect(service.requests, 1);
      }
      await tester.tap(_action(l10n.speechSaveAudio));
      await _waitFor(tester, () => _isEnabled(tester, l10n.speechSaveAudio));
      expect(recording.readAsBytesSync(), result.wavBytes);
      expect(chooserCalls, 4);
      expect(service.requests, 1);
      await tester.tap(_action(l10n.close));
      await _waitFor(
        tester,
        () => find.byType(SpeechNarrationDialog).evaluate().isEmpty,
      );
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
      await tester.tap(_action(l10n.speechSaveAudio));
      await _waitFor(tester, () => _isEnabled(tester, l10n.insertAudio));
      expect(original.existsSync(), isTrue);
      original.writeAsStringSync('externally replaced recording');
      await tester.tap(_action(l10n.insertAudio));
      await _waitFor(tester, () => _isEnabled(tester, l10n.insertAudio));
      expect(inserted, isEmpty);
      expect(chooserCalls, 2);
      expect(_isEnabled(tester, l10n.speechSaveAudio), isTrue);
      await tester.tap(_action(l10n.insertAudio));
      await _waitFor(
        tester,
        () => find.byType(SpeechNarrationDialog).evaluate().isEmpty,
      );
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
      await _waitFor(tester, () => chooserCalls == 1);
      current = false;
      offered.complete(SaveDestination.inspect(stale.path).chooserReview);
      await _waitFor(
        tester,
        () => find.text(l10n.audioStaleTarget).evaluate().isNotEmpty,
      );
      expect(stale.existsSync(), isFalse);
      expect(_isEnabled(tester, l10n.insertAudio), isFalse);
      await tester.tap(_action(l10n.speechSaveAudio));
      await _waitFor(tester, () => _isEnabled(tester, l10n.speechSaveAudio));
      expect(independent.readAsBytesSync(), result.wavBytes);
      expect(service.requests, 1);
      await tester.tap(_action(l10n.close));
      await _waitFor(
        tester,
        () => find.byType(SpeechNarrationDialog).evaluate().isEmpty,
      );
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
      options: const SpeechOptions(backend: SpeechBackend.system),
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

Directory _outputDirectory() {
  final directory = Directory.systemTemp.createTempSync(
    'read-aloud-save-test-',
  );
  addTearDown(() => directory.delete(recursive: true));
  return directory;
}

void _mockSaveChooser(
  WidgetTester tester,
  FutureOr<Map<String, String?>?> Function() review,
) {
  const chooser = MethodChannel('busymark/save_chooser');
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(chooser, (call) async {
    expect(call.method, 'save');
    expect(call.arguments['suggestedName'], 'fixture.wav');
    expect(call.arguments['patterns'], ['*.wav']);
    return await review();
  });
  addTearDown(() => messenger.setMockMethodCallHandler(chooser, null));
}

Future<void> _waitFor(WidgetTester tester, bool Function() ready) async {
  await tester.pump();
  for (var attempts = 0; attempts < 150 && !ready(); attempts++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 20));
  }
  expect(ready(), isTrue);
}

Future<SpeechResult> _startReadAloud(
  WidgetTester tester,
  _ControlledSpeechService service,
  _NativePlaybackFixture playback,
  AppLocalizations l10n,
) async {
  expect(service.requests, 0);
  await tester.tap(_action(l10n.audioPlay));
  await tester.pump();
  expect(service.requests, 1);
  final result = _result();
  service.completion.complete(result);
  await _waitFor(
    tester,
    () =>
        playback.opened.length == 1 &&
        _playbackButton(l10n.audioPause).evaluate().isNotEmpty &&
        _isEnabled(tester, l10n.speechSaveAudio),
  );
  return result;
}

class _NativePlaybackFixture {
  _NativePlaybackFixture(WidgetTester tester)
    : _messenger = tester.binding.defaultBinaryMessenger {
    _messenger.setMockMethodCallHandler(_channel, (call) async {
      final arguments = call.arguments as Map;
      calls.add(call.method);
      switch (call.method) {
        case 'open':
          opened.add(File(arguments['path'] as String));
          _session = arguments['id'] as int;
          await emit('playing');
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
  final calls = <String>[];
  final opened = <File>[];
  int? _session;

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
                options: options,
                planForScope: planForScope,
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

class _ControlledSpeechService extends SpeechService {
  final completion = Completer<SpeechResult>();
  List<SpeechSegment> segments = const [];
  AiCancellationToken? cancellation;
  void Function(int, int)? onProgress;
  int requests = 0;

  @override
  Future<SpeechResult> generate(
    List<SpeechSegment> segments,
    SpeechOptions options, {
    required AiCancellationToken cancellationToken,
    void Function(int completed, int total)? onProgress,
    bool resumeCompletedChunks = false,
  }) {
    requests++;
    this.segments = segments;
    cancellation = cancellationToken;
    this.onProgress = onProgress;
    return completion.future;
  }
}

class _ControlledSystemSpeechService extends SpeechService {
  final completion = Completer<void>();
  final controls = <String>[];
  AiCancellationToken? cancellation;
  bool? allowedUnverifiedModule;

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
