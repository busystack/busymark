part of '../app_smoke_test.dart';

void _registerSave(AppLocalizationsEn l10n) {
  testWidgets('Ctrl+S runs Save for the active workspace', (tester) async {
    final service = _StartupWorkspaceService();
    final settings = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(
            autoSave: false,
            documentViewMode: DocumentViewModePreference.source,
          )
          .toJson();
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(settings),
          workspaceServiceProvider.overrideWithValue(service),
          startupPathProvider.overrideWithValue(
            'test/fixtures/markdown/basic.md',
          ),
        ],
        child: const BusyMarkApp(),
      ),
    );
    await tester.pump();
    for (var i = 0; i < 10; i += 1) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    const editedText = '# Edited Markdown\n';
    await tester.enterText(
      _historyField(DocumentViewModePreference.source),
      editedText,
    );
    await tester.pump();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyS);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyS);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    expect(service.saveCount, 1);
    expect(service.savedPath, 'test/fixtures/markdown/basic.md');
    expect(service.savedText, editedText);
  });

  testWidgets('Ctrl+S saves source edits from an untitled Markdown document', (
    tester,
  ) async {
    final temp = Directory.systemTemp.createTempSync('busymark_untitled_save_');
    final saveFile = File('${temp.path}/created.md');
    const editedText = '# Created\n\nDraft text.';
    const fileSelectorChannel = MethodChannel('busymark/save_chooser');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      fileSelectorChannel,
      (call) async {
        expect(call.method, 'save');
        return SaveDestination.inspect(saveFile.path).chooserReview;
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        fileSelectorChannel,
        null,
      );
      if (temp.existsSync()) {
        temp.deleteSync(recursive: true);
      }
    });

    final service = _StartupWorkspaceService();
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(documentViewMode: DocumentViewModePreference.source)
          .toJson();
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const BusyMarkApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.createMarkdownFile));
    await tester.pumpAndSettle();
    for (var i = 0; i < 10; i += 1) {
      if (find.byType(TextField).evaluate().isNotEmpty) {
        break;
      }
      await tester.pump(const Duration(milliseconds: 100));
    }

    final sourceField = find.byType(TextField).last;
    final editable = tester.widget<EditableText>(
      find.descendant(of: sourceField, matching: find.byType(EditableText)),
    );
    expect(editable.focusNode.hasPrimaryFocus, isTrue);
    expect(
      editable.controller.selection,
      const TextSelection.collapsed(offset: 0),
    );
    expect(tester.testTextInput.hasAnyClients, isTrue);
    tester.testTextInput.enterText(editedText);
    await tester.pump();

    expect(container.read(workspaceControllerProvider).activeText, editedText);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyS);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyS);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await pumpUntil(
      tester,
      () => service.saveCount == 1,
      operation: 'Publish untitled Markdown after native destination review',
    );

    expect(service.saveCount, 1);
    expect(service.savedPath, saveFile.path);
    expect(service.savedText, editedText);
    expect(container.read(workspaceControllerProvider).activeText, editedText);
    expect(
      tester.widget<TextField>(find.byType(TextField).last).controller?.text,
      editedText,
    );
  });
}
