import '../support/workspace_providers.dart';
import 'dart:async';

import 'package:busymark/src/app/localization.dart';
import 'package:busymark/src/assistance/ai_edit_ui.dart';
import 'package:busymark/src/ai/ai_models.dart';
import 'package:busymark/src/ai/ai_provider.dart';
import 'package:busymark/src/ai/ai_provider_registry.dart';
import 'package:busymark/src/assistance/ai_providers.dart';
import 'package:busymark/src/ai/ai_secret_store.dart';
import 'package:busymark/src/bootstrap/app_router.dart';
import 'package:busymark/src/app/app_settings.dart';
import 'package:busymark/src/app/app_theme.dart';
import 'package:busymark/src/app/busymark_design.dart';
import 'package:busymark/src/editor/source/source_editor.dart';
import 'package:busymark/src/text/source_search.dart';
import 'package:busymark/src/editor/source_language.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_editor.dart';
import 'package:busymark/src/markdown/markdown_parser.dart';
import 'package:busymark/src/document/document_buffer.dart';
import 'package:busymark/src/workspace/workspace_controller.dart';
import 'package:busymark/src/document/workspace_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets(
    'missing AI configuration opens Settings and preserves the document',
    (tester) async {
      final settings = AppSettings.defaults();
      final container = workspaceTestContainer(
        overrides: [
          localSettingsStoreProvider.overrideWithValue(
            _MemorySettingsStore(settings.toJson()),
          ),
          workspaceControllerProvider.overrideWith(_RemoteWorkspace.new),
        ],
      );
      addTearDown(container.dispose);
      final initial = container.read(workspaceControllerProvider);
      final workspace =
          container.read(workspaceControllerProvider.notifier)
              as _RemoteWorkspace;
      final document = initial.activeBuffer!.copyWith(
        text: 'My unsaved changes',
      );
      workspace.restore(initial.copyWith(documentBuffers: [document]));
      final router = GoRouter(
        initialLocation: '/workspace',
        routes: [
          GoRoute(
            path: '/workspace',
            builder: (context, _) => Scaffold(
              body: Consumer(
                builder: (context, ref, _) => Column(
                  children: [
                    Text(ref.watch(workspaceControllerProvider).activeText),
                    ElevatedButton(
                      onPressed: () =>
                          unawaited(chooseBusyMarkAiProvider(context, ref)),
                      child: const Text('Open AI'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          GoRoute(
            path: settingsRoutePath,
            builder: (context, state) => Scaffold(
              body: ElevatedButton(
                onPressed: () => context.go(
                  SettingsReturnTarget.fromSettingsUri(state.uri).location,
                ),
                child: const Text('Return from Settings'),
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: busyMarkLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open AI'));
      await tester.pumpAndSettle();
      expect(find.text('Close'), findsOneWidget);
      await tester.tap(find.text('Open AI Settings'));
      await tester.pumpAndSettle();
      expect(router.state.uri.queryParameters, {
        'returnTo': 'workspace',
        'page': 'ai',
      });
      await tester.tap(find.text('Return from Settings'));
      await tester.pumpAndSettle();
      expect(find.text('My unsaved changes'), findsOneWidget);
      expect(find.byType(BusyMarkDialogShell), findsNothing);
    },
  );

  for (final rich in [false, true]) {
    testWidgets(
      'remote ${rich ? "WYSIWYG" : "source"} AI proposal applies with logical identity',
      (tester) async {
        final container = _aiContainer(remote: true);
        addTearDown(container.dispose);
        final state = container.read(workspaceControllerProvider);
        final buffer = state.activeBuffer!;
        final parserPath = state.workspace!.markdown!.filePath;
        AiEditorSnapshot? captured;
        String? changed;
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              localizationsDelegates: busyMarkLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: Consumer(
                  builder: (context, ref, _) {
                    Future<AiEditApplication?> edit(AiEditorSnapshot snapshot) {
                      captured = snapshot;
                      return showBusyMarkAiEdit(context, ref, snapshot);
                    }

                    return rich
                        ? BusyMarkWysiwygEditor(
                            document: state.workspace!.markdown!.busyDocument,
                            documentId: buffer.id,
                            visualizationRevision: 5,
                            onSourceChanged: (_, text) => changed = text,
                            onAiEdit: edit,
                          )
                        : BusyMarkSourceEditor(
                            text: buffer.text,
                            filePath: parserPath,
                            documentId: buffer.id,
                            editRevision: 5,
                            language: SourceSyntaxLanguage.markdown,
                            diagnostics: const [],
                            editorFontSize: 16,
                            wordWrap: true,
                            searchActive: false,
                            searchOptions: const SourceSearchOptions(),
                            onChanged: (text, _) => changed = text,
                            onOpenSearch: () {},
                            onCloseSearch: () {},
                            onAiEdit: edit,
                          );
                  },
                ),
              ),
            ),
          ),
        );
        await _pumpSettings(tester, container);
        await tester.pumpAndSettle();
        final field = find.byType(TextField).first;
        await tester.tap(field);
        tester.widget<TextField>(field).controller!.selection =
            const TextSelection(baseOffset: 0, extentOffset: 15);
        await tester.pump();
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyG);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pumpAndSettle();
        expect(captured!.targetId, buffer.id);
        expect(captured!.documentPath, parserPath);
        await tester.enterText(
          find.byKey(const ValueKey('ai-edit-instruction')),
          'Improve this',
        );
        tester
            .widget<BusyMarkComboRow<String>>(
              find.byKey(const ValueKey('ai-edit-model')),
            )
            .onSelected('test-model');
        await tester.pump();
        await tester.tap(find.text('Generate proposal'));
        await tester.pumpAndSettle();
        final apply = find.widgetWithText(
          BusyMarkDialogButton,
          'Apply proposal',
        );
        expect(tester.widget<BusyMarkDialogButton>(apply).onPressed, isNotNull);
        // A different remote tab with the same revision must still be stale.
        final controller =
            container.read(workspaceControllerProvider.notifier)
                as _RemoteWorkspace;
        controller.selectOther();
        await tester.pump();
        expect(tester.widget<BusyMarkDialogButton>(apply).onPressed, isNull);
        controller.restore(state);
        await tester.pump();
        await tester.tap(find.text('Apply proposal'));
        await tester.pumpAndSettle();
        expect(changed, contains('Improve documentation'));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('document-only AI snapshot opens a usable configuration', (
    tester,
  ) async {
    final container = _aiContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildBusyMarkTheme(
            brightness: Brightness.dark,
            accentColor: BusyMarkLinuxPalette.blueAccent,
          ),
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, child) => ElevatedButton(
                onPressed: () => unawaited(
                  showBusyMarkAiEdit(
                    context,
                    ref,
                    const AiEditorSnapshot(
                      documentSource: '',
                      selectionStart: 0,
                      selectionEnd: 0,
                      anchorOffset: 0,
                      sourceRevision: 0,
                      targetId: 'empty.md',
                      documentPath: 'empty.md',
                      blockTargetAvailable: false,
                    ),
                  ),
                ),
                child: const Text('Open AI'),
              ),
            ),
          ),
        ),
      ),
    );
    await _pumpSettings(tester, container);

    await tester.tap(find.text('Open AI'));
    await tester.pumpAndSettle();

    expect(find.text('Refine with AI'), findsOneWidget);
    expect(find.text('Complete document'), findsOneWidget);
    expect(find.text('No document context'), findsOneWidget);
    expect(find.text('Generate proposal'), findsOneWidget);
    expect(find.textContaining('cannot map'), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.text('Refine with AI'), findsNothing);
  });

  testWidgets('AI configuration uses native rows without duplicate choices', (
    tester,
  ) async {
    const source = '# Guide\n\nText to refine.\n';
    final selectionStart = source.indexOf('Text');
    final container = _aiContainer(
      secrets: {AiProviderKind.gemini: 'gemini-key'},
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildBusyMarkTheme(
            brightness: Brightness.dark,
            accentColor: BusyMarkLinuxPalette.blueAccent,
          ),
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, child) => ElevatedButton(
                onPressed: () => unawaited(
                  showBusyMarkAiEdit(
                    context,
                    ref,
                    AiEditorSnapshot(
                      documentSource: source,
                      selectionStart: selectionStart,
                      selectionEnd: selectionStart + 'Text to refine.'.length,
                      anchorOffset: selectionStart,
                      sourceRevision: 1,
                      targetId: 'guide.md',
                      documentPath: 'guide.md',
                    ),
                  ),
                ),
                child: const Text('Open AI'),
              ),
            ),
          ),
        ),
      ),
    );
    await _pumpSettings(tester, container);

    await tester.tap(find.text('Open AI'));
    await tester.pumpAndSettle();

    final dialog = tester.widget<BusyMarkDialogShell>(
      find.byType(BusyMarkDialogShell),
    );
    expect(dialog.actions, hasLength(2));
    final generate = find.widgetWithText(
      BusyMarkDialogButton,
      'Generate proposal',
    );
    expect(tester.widget<BusyMarkDialogButton>(generate).onPressed, isNull);
    final instruction = find.byKey(const ValueKey('ai-edit-instruction'));
    final instructionField = find.descendant(
      of: instruction,
      matching: find.byType(EditableText),
    );
    expect(
      tester.widget<EditableText>(instructionField).focusNode.hasFocus,
      isTrue,
    );
    expect(
      tester.getTopLeft(instruction).dy,
      lessThan(
        tester.getTopLeft(find.byKey(const ValueKey('ai-edit-provider'))).dy,
      ),
    );
    final providerSelector = tester.widget<BusyMarkComboRow<AiProviderKind>>(
      find.byKey(const ValueKey('ai-edit-provider')),
    );
    expect(providerSelector.values, [
      AiProviderKind.ollamaLocal,
      AiProviderKind.gemini,
    ]);
    expect(providerSelector.selected, AiProviderKind.ollamaLocal);
    final localModelSelector = tester.widget<BusyMarkComboRow<String>>(
      find.byKey(const ValueKey('ai-edit-model')),
    );
    expect(localModelSelector.values, ['', 'test-model']);
    expect(localModelSelector.selected, '');
    providerSelector.onSelected(AiProviderKind.gemini);
    await tester.pump();
    expect(
      tester
          .widget<BusyMarkComboRow<AiProviderKind>>(
            find.byKey(const ValueKey('ai-edit-provider')),
          )
          .selected,
      AiProviderKind.gemini,
    );
    final geminiModelSelector = tester.widget<BusyMarkComboRow<String>>(
      find.byKey(const ValueKey('ai-edit-model')),
    );
    expect(geminiModelSelector.values, [
      '',
      'gemini-3.6-flash',
      'gemini-3.5-flash-lite',
      'gemini-3.5-flash',
    ]);
    geminiModelSelector.onSelected('gemini-3.5-flash');
    await tester.pump();
    expect(
      tester
          .widget<BusyMarkComboRow<String>>(
            find.byKey(const ValueKey('ai-edit-model')),
          )
          .selected,
      'gemini-3.5-flash',
    );
    expect(find.byType(BusyMarkComboRow<AiEditTargetKind>), findsOneWidget);
    expect(find.byType(BusyMarkComboRow<AiEditContextKind>), findsOneWidget);
    expect(find.byType(DropdownButtonFormField), findsNothing);
    expect(find.byType(ExpansionTile), findsNothing);
    expect(find.text('Review exact content'), findsNothing);
    expect(
      find.byKey(const ValueKey('ai-shared-content-preview')),
      findsOneWidget,
    );
    expect(find.text('Text to refine.'), findsOneWidget);
    expect(find.text(source), findsNothing);

    final contextSelector = find.byKey(const ValueKey('ai-edit-context'));
    tester
        .widget<BusyMarkComboRow<AiEditContextKind>>(contextSelector)
        .onSelected(AiEditContextKind.document);
    await tester.pump();
    expect(
      find.byKey(const ValueKey('ai-shared-content-preview')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('ai-content-to-change')), findsOneWidget);
    expect(find.byKey(const ValueKey('ai-content-sent-to-ai')), findsOneWidget);
    expect(find.text('Text to refine.'), findsOneWidget);
    expect(find.text(source), findsOneWidget);
    expect(
      find.textContaining('will receive ${source.length} characters'),
      findsOneWidget,
    );
    expect(
      container.read(appSettingsControllerProvider).aiProviderPreference,
      AiProviderPreference.ollamaLocal,
    );
    await tester.enterText(instruction, 'Improve clarity');
    await tester.pump();
    expect(
      tester.getBottomLeft(generate).dy,
      greaterThan(tester.getBottomLeft(contextSelector).dy),
    );
    expect(tester.widget<BusyMarkDialogButton>(generate).onPressed, isNotNull);

    await tester.binding.setSurfaceSize(const Size(510, 390));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpAndSettle();
    expect(generate.hitTestable(), findsOneWidget);
    final disclosure = find.textContaining(
      'will receive ${source.length} characters',
    );
    expect(
      tester.getBottomLeft(disclosure).dy,
      lessThan(tester.getTopLeft(generate).dy),
    );
    expect(tester.getBottomLeft(disclosure).dy, lessThan(390));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Refine with AI sends the explicitly selected model', (
    tester,
  ) async {
    const source = 'Text to refine.\n';
    final settings = AppSettings.defaults().copyWith(
      aiProviderPreference: AiProviderPreference.ollamaLocal,
      aiOllamaModel: 'preferred-model',
      aiModelRoutingPreference: AiModelRoutingPreference.automatic,
    );
    final provider = _ImmediateAiProvider(model: 'alternate-model');
    final container = workspaceTestContainer(
      overrides: [
        localSettingsStoreProvider.overrideWithValue(
          _MemorySettingsStore(settings.toJson()),
        ),
        aiSecretStoreProvider.overrideWithValue(_MemoryAiSecretStore()),
        aiProviderRegistryProvider.overrideWithValue(
          AiProviderRegistry([provider]),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(appSettingsControllerProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, child) => ElevatedButton(
                onPressed: () => unawaited(
                  showBusyMarkAiEdit(
                    context,
                    ref,
                    const AiEditorSnapshot(
                      documentSource: source,
                      selectionStart: 0,
                      selectionEnd: 15,
                      anchorOffset: 0,
                      sourceRevision: 1,
                      targetId: 'guide.md',
                      documentPath: 'guide.md',
                    ),
                  ),
                ),
                child: const Text('Open AI'),
              ),
            ),
          ),
        ),
      ),
    );
    await _pumpSettings(tester, container);

    await tester.tap(find.text('Open AI'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('ai-edit-instruction')),
      'Improve this text.',
    );
    final modelSelector = tester.widget<BusyMarkComboRow<String>>(
      find.byKey(const ValueKey('ai-edit-model')),
    );
    expect(modelSelector.values, ['', 'preferred-model', 'alternate-model']);
    modelSelector.onSelected('alternate-model');
    await tester.pump();
    await tester.tap(find.text('Generate proposal'));
    await tester.pumpAndSettle();

    expect(provider.requests, hasLength(1));
    expect(provider.requests.single.modelCandidates, ['alternate-model']);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
  });

  testWidgets('AI proposal uses an explicitly selected provider', (
    tester,
  ) async {
    final settings = AppSettings.defaults().copyWith(
      aiProviderPreference: AiProviderPreference.ollamaLocal,
      aiOllamaModel: 'local-model',
      aiGeminiModel: 'gemini-model',
      aiModelRoutingPreference: AiModelRoutingPreference.fixed,
      aiCloudProviderConsentIds: [AiProviderKind.gemini.id],
    );
    final local = _ImmediateAiProvider(
      kind: AiProviderKind.ollamaLocal,
      model: 'local-model',
    );
    final gemini = _ImmediateAiProvider(
      kind: AiProviderKind.gemini,
      model: 'gemini-model',
    );
    final container = workspaceTestContainer(
      overrides: [
        localSettingsStoreProvider.overrideWithValue(
          _MemorySettingsStore(settings.toJson()),
        ),
        aiProviderRegistryProvider.overrideWithValue(
          AiProviderRegistry([local, gemini]),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(appSettingsControllerProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, child) => ElevatedButton(
                onPressed: () => unawaited(
                  showBusyMarkAiProposal(
                    context,
                    ref,
                    const AiEditInvocation(
                      feature: AiFeature.draftCommitMessage,
                      scope: AiScope.gitDiff,
                      input: 'diff --git a/guide.md b/guide.md',
                      replacementOriginal: '',
                      sourceRevision: 0,
                      targetId: 'git-commit:/repo',
                      documentPath: null,
                      contentFormat: AiContentFormat.plainText,
                      enforceDocumentRevision: false,
                    ),
                    providerKind: AiProviderKind.gemini,
                  ),
                ),
                child: const Text('Generate'),
              ),
            ),
          ),
        ),
      ),
    );
    await _pumpSettings(tester, container);

    await tester.tap(find.text('Generate'));
    await tester.pumpAndSettle();

    expect(local.requests, isEmpty);
    expect(gemini.requests, hasLength(1));
    expect(gemini.requests.single.provider, AiProviderKind.gemini);
    expect(find.textContaining('Google Gemini'), findsWidgets);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
  });

  testWidgets('provider chooser exposes only configured providers', (
    tester,
  ) async {
    final settings = AppSettings.defaults().copyWith(
      aiProviderPreference: AiProviderPreference.ollamaLocal,
      aiOllamaModel: 'local-model',
    );
    final container = workspaceTestContainer(
      overrides: [
        localSettingsStoreProvider.overrideWithValue(
          _MemorySettingsStore(settings.toJson()),
        ),
        aiSecretStoreProvider.overrideWithValue(
          _MemoryAiSecretStore({AiProviderKind.gemini: 'gemini-key'}),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(appSettingsControllerProvider);
    AiProviderKind? selected;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, child) => ElevatedButton(
                onPressed: () async {
                  selected = await chooseBusyMarkAiProvider(context, ref);
                },
                child: const Text('Choose provider'),
              ),
            ),
          ),
        ),
      ),
    );
    await _pumpSettings(tester, container);

    await tester.tap(find.text('Choose provider'));
    await tester.pumpAndSettle();
    final selector = tester.widget<BusyMarkComboRow<AiProviderKind>>(
      find.byKey(const ValueKey('ai-provider-choice')),
    );
    expect(selector.values, [
      AiProviderKind.ollamaLocal,
      AiProviderKind.gemini,
    ]);
    expect(selector.selected, AiProviderKind.ollamaLocal);
    selector.onSelected(AiProviderKind.gemini);
    await tester.pump();
    await tester.tap(find.text('Generate proposal'));
    await tester.pumpAndSettle();

    expect(selected, AiProviderKind.gemini);
  });

  testWidgets(
    'configured local provider remains available when Gemini is default',
    (tester) async {
      final settings = AppSettings.defaults().copyWith(
        aiProviderPreference: AiProviderPreference.gemini,
        aiOllamaModel: 'local-model',
        aiCloudProviderConsentIds: [AiProviderKind.gemini.id],
      );
      final container = workspaceTestContainer(
        overrides: [
          localSettingsStoreProvider.overrideWithValue(
            _MemorySettingsStore(settings.toJson()),
          ),
          aiSecretStoreProvider.overrideWithValue(
            _MemoryAiSecretStore({AiProviderKind.gemini: 'gemini-key'}),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.read(appSettingsControllerProvider);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: busyMarkLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, child) => ElevatedButton(
                  onPressed: () =>
                      unawaited(chooseBusyMarkAiProvider(context, ref)),
                  child: const Text('Choose provider'),
                ),
              ),
            ),
          ),
        ),
      );
      await _pumpSettings(tester, container);

      await tester.tap(find.text('Choose provider'));
      await tester.pumpAndSettle();
      final selector = tester.widget<BusyMarkComboRow<AiProviderKind>>(
        find.byKey(const ValueKey('ai-provider-choice')),
      );
      expect(selector.values, [
        AiProviderKind.gemini,
        AiProviderKind.ollamaLocal,
      ]);
      expect(selector.selected, AiProviderKind.gemini);
    },
  );

  testWidgets('fixed AI target cannot widen a sidebar selection', (
    tester,
  ) async {
    const source = '# First\n\nSelected section.\n\n# Last\n';
    final start = source.indexOf('# First');
    final end = source.indexOf('# Last');
    final container = _aiContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, child) => ElevatedButton(
                onPressed: () => unawaited(
                  showBusyMarkAiEdit(
                    context,
                    ref,
                    AiEditorSnapshot(
                      documentSource: source,
                      selectionStart: start,
                      selectionEnd: end,
                      anchorOffset: start,
                      sourceRevision: 1,
                      targetId: 'outline.md',
                      documentPath: 'outline.md',
                      blockTargetAvailable: false,
                    ),
                    fixedTarget: AiEditTargetKind.selection,
                  ),
                ),
                child: const Text('Open fixed AI'),
              ),
            ),
          ),
        ),
      ),
    );
    await _pumpSettings(tester, container);

    await tester.tap(find.text('Open fixed AI'));
    await tester.pumpAndSettle();

    final selector = tester.widget<BusyMarkComboRow<AiEditTargetKind>>(
      find.byType(BusyMarkComboRow<AiEditTargetKind>),
    );
    expect(selector.values, [AiEditTargetKind.selection]);
    expect(selector.selected, AiEditTargetKind.selection);
    expect(find.textContaining('Selected section.'), findsOneWidget);
  });

  testWidgets('proposal Apply refuses stale external source content', (
    tester,
  ) async {
    final settings = AppSettings.defaults().copyWith(
      aiProviderPreference: AiProviderPreference.ollamaLocal,
      aiOllamaModel: 'test-model',
      aiModelRoutingPreference: AiModelRoutingPreference.fixed,
    );
    final store = _MemorySettingsStore(settings.toJson());
    final provider = _ImmediateAiProvider();
    final container = workspaceTestContainer(
      overrides: [
        localSettingsStoreProvider.overrideWithValue(store),
        aiProviderRegistryProvider.overrideWithValue(
          AiProviderRegistry([provider]),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(appSettingsControllerProvider);

    var freshnessChecks = 0;
    String? accepted;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildBusyMarkTheme(
            brightness: Brightness.dark,
            accentColor: BusyMarkLinuxPalette.blueAccent,
          ),
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, child) => ElevatedButton(
                onPressed: () async {
                  accepted = await showBusyMarkAiProposal(
                    context,
                    ref,
                    const AiEditInvocation(
                      feature: AiFeature.draftCommitMessage,
                      scope: AiScope.gitDiff,
                      input: 'diff --git a/guide.md b/guide.md',
                      replacementOriginal: '',
                      sourceRevision: 0,
                      targetId: 'git-commit:/repo',
                      documentPath: null,
                      contentFormat: AiContentFormat.plainText,
                      enforceDocumentRevision: false,
                    ),
                    validateBeforeApply: () async {
                      freshnessChecks += 1;
                      return false;
                    },
                    staleMessage:
                        'The staged changes changed while this commit message was generated. Run the action again.',
                  );
                },
                child: const Text('Generate'),
              ),
            ),
          ),
        ),
      ),
    );
    for (var index = 0; index < 20; index += 1) {
      await tester.pump();
      if (container.read(appSettingsControllerProvider).aiOllamaModel ==
          'test-model') {
        break;
      }
    }

    await tester.tap(find.text('Generate'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Improve documentation'), findsWidgets);

    await tester.tap(find.text('Apply proposal'));
    await tester.pumpAndSettle();

    expect(freshnessChecks, 1);
    expect(accepted, isNull);
    expect(
      find.text(
        'The staged changes changed while this commit message was generated. Run the action again.',
      ),
      findsOneWidget,
    );
    expect(find.text('Apply proposal'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(accepted, isNull);
  });
}

Future<void> _pumpSettings(
  WidgetTester tester,
  ProviderContainer container,
) async {
  for (var index = 0; index < 20; index += 1) {
    await tester.pump();
    if (container.read(appSettingsControllerProvider).aiProviderPreference !=
        AiProviderPreference.disabled) {
      return;
    }
  }
  fail('App settings did not finish loading.');
}

class _ImmediateAiProvider implements AiProvider {
  _ImmediateAiProvider({
    this.kind = AiProviderKind.ollamaLocal,
    this.model = 'test-model',
  });

  final AiProviderKind kind;
  final String model;
  final List<AiRequest> requests = [];

  @override
  String get id => kind.id;

  @override
  AiProviderCapabilities get capabilities => AiProviderCapabilities(
    kind: kind,
    streaming: true,
    modelDiscovery: kind == AiProviderKind.ollamaLocal,
    maximumConcurrentRequests: 1,
    recommendedModels: switch (kind) {
      AiProviderKind.ollamaLocal => {},
      AiProviderKind.openAi => const {
        AiModelClass.fast: ['gpt-5.6-luna'],
        AiModelClass.balanced: ['gpt-5.6-terra'],
        AiModelClass.strong: ['gpt-5.6-sol'],
      },
      AiProviderKind.gemini => const {
        AiModelClass.fast: ['gemini-3.5-flash-lite'],
        AiModelClass.balanced: ['gemini-3.6-flash'],
        AiModelClass.strong: ['gemini-3.5-flash'],
      },
    },
  );

  @override
  Stream<AiStreamEvent> stream(
    AiRequest request, {
    required AiCancellationToken cancellationToken,
  }) async* {
    requests.add(request);
    yield AiStarted(providerId: kind.id, model: model);
    yield const AiTextDelta('Improve documentation');
    yield const AiCompleted();
  }

  @override
  Future<List<AiModelInfo>> listModels({
    AiCancellationToken? cancellationToken,
  }) async => [AiModelInfo(name: model)];

  @override
  Future<AiHealthResult> checkHealth({
    required String model,
    required AiCancellationToken cancellationToken,
  }) => throw UnimplementedError();
}

class _MemorySettingsStore implements LocalSettingsStore {
  _MemorySettingsStore(this.value);

  Map<String, Object?> value;

  @override
  Future<Map<String, Object?>> load() async => value;

  @override
  Future<void> save(Map<String, Object?> json) async {
    value = json;
  }
}

class _MemoryAiSecretStore implements AiSecretStore {
  _MemoryAiSecretStore([Map<AiProviderKind, String>? values])
    : _values = {...?values};

  final Map<AiProviderKind, String> _values;

  @override
  Future<void> delete(AiProviderKind provider) async {
    _values.remove(provider);
  }

  @override
  Future<String?> read(AiProviderKind provider) async => _values[provider];

  @override
  Future<void> write(AiProviderKind provider, String secret) async {
    _values[provider] = secret;
  }
}

ProviderContainer _aiContainer({
  Map<AiProviderKind, String>? secrets,
  bool remote = false,
}) {
  final settings = AppSettings.defaults().copyWith(
    aiProviderPreference: AiProviderPreference.ollamaLocal,
  );
  final container = workspaceTestContainer(
    overrides: [
      if (remote)
        workspaceControllerProvider.overrideWith(_RemoteWorkspace.new),
      localSettingsStoreProvider.overrideWithValue(
        _MemorySettingsStore(settings.toJson()),
      ),
      aiSecretStoreProvider.overrideWithValue(_MemoryAiSecretStore(secrets)),
      aiProviderRegistryProvider.overrideWithValue(
        AiProviderRegistry([
          _ImmediateAiProvider(),
          _ImmediateAiProvider(
            kind: AiProviderKind.openAi,
            model: 'gpt-5.6-terra',
          ),
          _ImmediateAiProvider(
            kind: AiProviderKind.gemini,
            model: 'gemini-3.6-flash',
          ),
        ]),
      ),
    ],
  );
  container.read(appSettingsControllerProvider);
  return container;
}

class _RemoteWorkspace extends WorkspaceController {
  @override
  int get editRevision => 5;
  @override
  WorkspaceState build() {
    final buffer = DocumentBuffer.nextcloud(
      reference: const NextcloudNoteReference(
        accountId: 'account',
        localId: 'note',
      ),
      title: 'Note',
      content: 'Text to refine.\n',
      revision: 5,
    );
    return WorkspaceState(
      workspace: Workspace.nextcloudNotes('account').copyWith(
        markdown: const MarkdownParser().parse(
          filePath: '${buffer.identity}.md',
          source: buffer.text,
          validateLocalReferences: false,
        ),
      ),
      documentBuffers: [buffer],
      activeBufferId: buffer.id,
    );
  }

  void selectOther() {
    final other = DocumentBuffer.nextcloud(
      reference: const NextcloudNoteReference(
        accountId: 'account',
        localId: 'other',
      ),
      title: 'Other',
      content: state.activeText,
      revision: 5,
    );
    state = state.copyWith(documentBuffers: [other], activeBufferId: other.id);
  }

  void restore(WorkspaceState value) => state = value;
}
