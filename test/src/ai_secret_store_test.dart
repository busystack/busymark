import 'dart:async';

import 'package:busymark/src/ai/ai_models.dart';
import 'package:busymark/src/ai/ai_secret_store.dart';
import 'package:busymark/src/app/busymark_design.dart';
import 'package:busymark/src/app/localization.dart';
import 'package:busymark/src/settings/provider_api_key_settings.dart';
import 'package:busymark/src/speech/speech_credentials.dart';
import 'package:busymark/src/speech/speech_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('busymark.test/secure_credentials');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return call.method == 'read' ? '  stored-secret  ' : null;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  test(
    'reads the provider key through the native credential channel',
    () async {
      const store = FlutterAiSecretStore(channel: channel);

      expect(await store.read(AiProviderKind.gemini), 'stored-secret');
      expect(calls, hasLength(1));
      expect(calls.single.method, 'read');
      expect(calls.single.arguments, {
        'key': 'busymark.ai.provider-key.gemini',
      });
    },
  );

  test('trims a key before securely storing it', () async {
    const store = FlutterAiSecretStore(channel: channel);

    await store.write(AiProviderKind.openAi, '  api-key  ');

    expect(calls.single.method, 'write');
    expect(calls.single.arguments, {
      'key': 'busymark.ai.provider-key.openai',
      'value': 'api-key',
    });
  });

  test('deletes only the selected provider key', () async {
    const store = FlutterAiSecretStore(channel: channel);

    await store.delete(AiProviderKind.gemini);

    expect(calls.single.method, 'delete');
    expect(calls.single.arguments, {'key': 'busymark.ai.provider-key.gemini'});
  });

  test('surfaces the native credential-service failure', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(
        code: 'credential-store-unavailable',
        message: 'The Secret Portal is unavailable.',
      );
    });
    const store = FlutterAiSecretStore(channel: channel);

    await expectLater(
      store.write(AiProviderKind.gemini, 'api-key'),
      throwsA(
        isA<AiException>()
            .having(
              (error) => error.code,
              'code',
              AiFailureCode.invalidConfiguration,
            )
            .having(
              (error) => error.message,
              'message',
              contains('The Secret Portal is unavailable.'),
            ),
      ),
    );
  });

  const keyChannel = MethodChannel('com.busymark.app/secure_credentials');
  const credentials = {
    ProviderApiKey.openAi: (
      SpeechBackend.openai,
      'busymark.ai.provider-key.openai',
    ),
    ProviderApiKey.gemini: (
      SpeechBackend.gemini,
      'busymark.ai.provider-key.gemini',
    ),
    ProviderApiKey.elevenLabs: (
      SpeechBackend.elevenLabs,
      'busymark.speech.provider-key.elevenlabs',
    ),
  };
  for (final entry in credentials.entries) {
    testWidgets(
      '${entry.key.name} status and actions use its secure namespace',
      (tester) async {
        final key = entry.key;
        final (backend, namespace) = entry.value;
        final lookup = Completer<Object?>();
        String? stored;
        var holdRead = true;
        messenger.setMockMethodCallHandler(keyChannel, (call) async {
          expect(call.arguments['key'], namespace);
          switch (call.method) {
            case 'read':
              return holdRead ? lookup.future : stored;
            case 'write':
              stored = call.arguments['value'] as String;
              return null;
            case 'delete':
              stored = null;
              return null;
            default:
              fail('Unexpected secure credential operation.');
          }
        });
        addTearDown(() => messenger.setMockMethodCallHandler(keyChannel, null));
        await tester.pumpWidget(
          _settingsApp(BusyMarkProviderApiKeySettings(credential: key)),
        );
        expect(find.text('Checking API key…'), findsOneWidget);
        expect(find.byType(BusyMarkGroupedTextEntry), findsNothing);
        holdRead = false;
        lookup.complete();
        await tester.pumpAndSettle();

        Finder action(String label) =>
            find.widgetWithText(BusyMarkActionRow, label);
        final add = action('Add API key');
        final replace = action('Replace API key');
        final remove = action('Remove API key');
        final field = find.byKey(ValueKey(('provider-api-key', key)));
        expect(find.text('API key not configured'), findsOneWidget);
        expect(replace, findsNothing);
        expect(remove, findsNothing);
        expect(tester.widget<BusyMarkActionRow>(add).onTap, isNull);
        expect(tester.widget<BusyMarkActionRow>(add).enabled, isFalse);
        expect(
          tester.widget<BusyMarkGroupedTextEntry>(field).obscureText,
          isTrue,
        );

        await tester.enterText(field, 'two fields');
        await tester.pump();
        expect(tester.widget<BusyMarkActionRow>(add).onTap, isNull);
        await tester.enterText(field, '  fixture-key  ');
        await tester.pump();
        expect(tester.widget<BusyMarkActionRow>(add).enabled, isTrue);
        await tester.tap(add);
        await tester.pumpAndSettle();
        expect(find.text('API key configured'), findsOneWidget);
        expect(add, findsNothing);
        expect(
          tester.widget<BusyMarkGroupedTextEntry>(field).controller!.text,
          isEmpty,
        );
        expect(await const SpeechCredentials().read(backend), 'fixture-key');
        if (key.aiProvider case final provider?) {
          expect(
            await const FlutterAiSecretStore().read(provider),
            'fixture-key',
          );
          expect(
            find.text('AI and Speech use this same API key.'),
            findsOneWidget,
          );
        }

        expect(tester.widget<BusyMarkActionRow>(replace).onTap, isNull);
        expect(tester.widget<BusyMarkActionRow>(replace).enabled, isFalse);
        await tester.enterText(field, 'replacement-key');
        await tester.pump();
        await tester.tap(replace);
        await tester.pumpAndSettle();
        expect(stored, 'replacement-key');
        await tester.tap(remove);
        await tester.pumpAndSettle();
        expect(stored, isNull);
        expect(find.text('API key not configured'), findsOneWidget);
        expect(replace, findsNothing);
        expect(remove, findsNothing);
      },
    );
  }

  testWidgets('late credential lookup cannot change the new provider status', (
    tester,
  ) async {
    final oldLookup = Completer<Object?>();
    var geminiAvailable = false;
    messenger.setMockMethodCallHandler(keyChannel, (call) async {
      if ((call.arguments['key'] as String).endsWith('.openai')) {
        return oldLookup.future;
      }
      if (geminiAvailable) return 'gemini-fixture-key';
      throw PlatformException(code: 'credential-store-unavailable');
    });
    addTearDown(() => messenger.setMockMethodCallHandler(keyChannel, null));
    final provider = ValueNotifier(ProviderApiKey.openAi);
    addTearDown(provider.dispose);
    await tester.pumpWidget(
      _settingsApp(
        ValueListenableBuilder(
          valueListenable: provider,
          builder: (_, value, _) =>
              BusyMarkProviderApiKeySettings(credential: value),
        ),
      ),
    );
    expect(find.text('Checking API key…'), findsOneWidget);
    provider.value = ProviderApiKey.gemini;
    await tester.pumpAndSettle();
    expect(find.text('Unable to access saved API key'), findsOneWidget);
    expect(find.byType(BusyMarkGroupedTextEntry), findsNothing);
    expect(find.text('Add API key'), findsNothing);
    expect(find.text('Replace API key'), findsNothing);
    expect(find.text('Remove API key'), findsNothing);
    oldLookup.complete('late-openai-fixture-key');
    await tester.pumpAndSettle();
    expect(find.text('Unable to access saved API key'), findsOneWidget);
    expect(find.text('API key configured'), findsNothing);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(BusyMarkProviderApiKeySettings)),
    );
    geminiAvailable = true;
    container.invalidate(providerApiKeyStatusProvider(ProviderApiKey.gemini));
    await tester.pumpAndSettle();
    expect(find.text('API key configured'), findsOneWidget);
  });

  testWidgets('switching providers cannot retarget an in-flight key write', (
    tester,
  ) async {
    final writeAcknowledged = Completer<void>();
    final stored = <String, String>{};
    messenger.setMockMethodCallHandler(keyChannel, (call) async {
      final namespace = call.arguments['key'] as String;
      if (call.method == 'read') return stored[namespace];
      expect(call.method, 'write');
      expect(namespace, credentials[ProviderApiKey.openAi]!.$2);
      final value = call.arguments['value'] as String;
      await writeAcknowledged.future;
      stored[namespace] = value;
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(keyChannel, null));

    final provider = ValueNotifier(ProviderApiKey.openAi);
    addTearDown(provider.dispose);
    await tester.pumpWidget(
      _settingsApp(
        ValueListenableBuilder(
          valueListenable: provider,
          builder: (_, value, _) => BusyMarkProviderApiKeySettings(
            key: ValueKey(value),
            credential: value,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(BusyMarkGroupedTextEntry),
      'test-openai-key',
    );
    await tester.pump();
    await tester.tap(find.text('Add API key'));
    await tester.pump();
    expect(find.text('Checking API key…'), findsOneWidget);

    provider.value = ProviderApiKey.gemini;
    await tester.pumpAndSettle();
    expect(find.text('API key not configured'), findsOneWidget);
    expect(
      tester
          .widget<BusyMarkGroupedTextEntry>(
            find.byType(BusyMarkGroupedTextEntry),
          )
          .controller!
          .text,
      isEmpty,
    );
    expect(stored, isEmpty);

    provider.value = ProviderApiKey.openAi;
    await tester.pump();
    expect(find.text('Checking API key…'), findsOneWidget);
    expect(find.text('Add API key'), findsNothing);
    writeAcknowledged.complete();
    await tester.pumpAndSettle();
    expect(find.text('API key configured'), findsOneWidget);
    expect(stored, {credentials[ProviderApiKey.openAi]!.$2: 'test-openai-key'});
  });
}

Widget _settingsApp(Widget child) => ProviderScope(
  child: MaterialApp(
    localizationsDelegates: busyMarkLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);
