part of '../app_smoke_test.dart';

void _registerNewDocuments(AppLocalizationsEn l10n) {
  testWidgets(
    'New and Open pointer and held shortcuts share the header anchor',
    (tester) async {
      final menus = NativeMenuProbe(tester);
      final service = _StartupWorkspaceService();
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(_MemorySettingsStore()),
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

      final search = find.byTooltip(l10n.search);
      final open = find.byTooltip('Open (Ctrl+O)');
      final create = find.byTooltip('New (Ctrl+N)');
      final main = find.byTooltip(l10n.mainMenu);
      expect(tester.getCenter(search).dx, lessThan(tester.getCenter(open).dx));
      expect(tester.getCenter(open).dx, lessThan(tester.getCenter(create).dx));
      expect(tester.getCenter(create).dx, lessThan(tester.getCenter(main).dx));

      for (final (button, key, entries) in [
        (
          create,
          LogicalKeyboardKey.keyN,
          {
            'M': l10n.createMarkdownFile,
            'N': l10n.newNextcloudNote,
            'W': l10n.createWritersideProject,
          },
        ),
        (
          open,
          LogicalKeyboardKey.keyO,
          {
            'M': l10n.openMarkdownFile,
            'F': l10n.openFolderOrWritersideProject,
            'N': l10n.browseNotes,
          },
        ),
      ]) {
        await tester.tap(button);
        await tester.pumpAndSettle();
        final pointer = menus.packets.last;
        expect(pointer['focusFirst'], isFalse);
        expect({
          for (final row in menus.entries) row['mnemonic']: row['label'],
        }, entries);
        menus.close();
        await tester.pumpAndSettle();

        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyDownEvent(key);
        await tester.pumpAndSettle();
        final shortcut = menus.packets.last;
        expect(shortcut['focusFirst'], isTrue);
        expect(shortcut['anchor'], pointer['anchor']);
        expect(shortcut['entries'], pointer['entries']);
        final count = menus.packets.length;
        await tester.sendKeyRepeatEvent(key);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyRepeatEvent(key);
        await tester.sendKeyUpEvent(key);
        await tester.pumpAndSettle();
        expect(menus.packets, hasLength(count));
        expect(menus.isOpen, isTrue);
        menus.close();
        await tester.pumpAndSettle();
      }
      expect(service.untitledCount, 0);
      expect(find.byType(BusyMarkDialogShell), findsNothing);

      await container
          .read(appSettingsControllerProvider.notifier)
          .saveShortcutOverrides({
            BusyMarkCommandIds.newDocument: const BusyMarkKeyBinding(
              LogicalKeyboardKey.f6,
              alt: true,
            ),
          });
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.f6);
      await tester.pumpAndSettle();
      expect(menus.isOpen, isTrue);
      expect(menus.contains(l10n.newNextcloudNote), isTrue);
      expect(find.byTooltip('New (Alt+F6)'), findsOneWidget);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.f6);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      menus.close();
      await tester.pumpAndSettle();
    },
  );

  testWidgets('Welcome Markdown creation focuses the visual editor', (
    tester,
  ) async {
    final service = _StartupWorkspaceService();
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(_MemorySettingsStore()),
          workspaceServiceProvider.overrideWithValue(service),
        ],
        child: const BusyMarkApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.createMarkdownFile));
    await tester.pumpAndSettle();
    final fields = find.descendant(
      of: find.byType(BusyMarkWysiwygEditor),
      matching: find.byType(EditableText),
    );
    expect(
      tester
          .widgetList<EditableText>(fields)
          .where((field) => field.focusNode.hasPrimaryFocus),
      hasLength(1),
    );
    tester.testTextInput.enterText('Typed in Editor');
    await tester.pump();
    expect(service.untitledCount, 1);
    expect(find.text('Typed in Editor'), findsWidgets);
  });

  testWidgets('Ctrl+N keeps unsaved documents in independent tabs', (
    tester,
  ) async {
    final service = _StartupWorkspaceService();
    final menus = NativeMenuProbe(tester);
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(
          _MemorySettingsStore()
            ..value = AppSettings.defaults()
                .copyWith(
                  autoSave: false,
                  documentViewMode: DocumentViewModePreference.source,
                )
                .toJson(),
        ),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue(
          'test/fixtures/markdown/basic.md',
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const BusyMarkApp(),
      ),
    );
    await tester.pump();
    for (var i = 0; i < 10; i += 1) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    container
        .read(workspaceControllerProvider.notifier)
        .updateActiveText('# Dirty\n');
    await tester.pump();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    expect(menus.contains(l10n.createMarkdownFile), isTrue);
    expect(menus.contains(l10n.createWritersideProject), isTrue);
    expect(find.text(l10n.unsavedChanges), findsNothing);
    menus.select(l10n.createMarkdownFile);
    await tester.pumpAndSettle();

    final source = find.descendant(
      of: find.byType(BusyMarkSourceEditor),
      matching: find.byType(EditableText),
    );
    final field = tester.widget<EditableText>(source);
    expect(field.focusNode.hasPrimaryFocus, isTrue);
    expect(
      field.controller.selection,
      const TextSelection.collapsed(offset: 0),
    );
    expect(tester.testTextInput.hasAnyClients, isTrue);
    tester.testTextInput.enterText('Typed into new tab');
    await tester.pump();

    expect(find.text(l10n.unsavedChanges), findsNothing);
    expect(service.untitledCount, 1);
    expect(
      container.read(workspaceControllerProvider).activeText,
      'Typed into new tab',
    );
    expect(
      container.read(workspaceControllerProvider).documentBuffers,
      hasLength(2),
    );
    expect(
      container
          .read(workspaceControllerProvider)
          .documentBuffers
          .where((buffer) => buffer.isDirty),
      hasLength(2),
    );

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    menus.select(l10n.createMarkdownFile);
    await tester.pumpAndSettle();

    expect(find.text(l10n.unsavedChanges), findsNothing);
    expect(service.untitledCount, 2);
    final nextField = tester.widget<EditableText>(source);
    expect(nextField.focusNode, isNot(same(field.focusNode)));
    expect(nextField.focusNode.hasPrimaryFocus, isTrue);
    expect(
      nextField.controller.selection,
      const TextSelection.collapsed(offset: 0),
    );
    expect(tester.testTextInput.hasAnyClients, isTrue);
    tester.testTextInput.enterText('Second created tab');
    await tester.pump();
    expect(
      container.read(workspaceControllerProvider).activeText,
      'Second created tab',
    );
    expect(
      container
          .read(workspaceControllerProvider)
          .documentBuffers
          .map((b) => b.text),
      containsAll(['# Dirty\n', 'Typed into new tab']),
    );
    expect(
      container.read(workspaceControllerProvider).documentBuffers,
      hasLength(3),
    );
    await tester.pump(const Duration(milliseconds: 800));
  });

  testWidgets('Files New File opens the Dual Source field ready to type', (
    tester,
  ) async {
    final folder = Directory.systemTemp.createTempSync('busymark-files-new-');
    addTearDown(() => folder.deleteSync(recursive: true));
    final existing = File(p.join(folder.path, 'existing.md'))
      ..writeAsStringSync('# Existing\n');
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(
          _MemorySettingsStore()
            ..value = AppSettings.defaults()
                .copyWith(
                  autoSave: false,
                  documentViewMode: DocumentViewModePreference.split,
                )
                .toJson(),
        ),
        startupPathProvider.overrideWithValue(folder.path),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const BusyMarkApp(),
      ),
    );
    await pumpUntil(
      tester,
      () => find.byType(BusyMarkSourceEditor).evaluate().isNotEmpty,
      operation: 'Open a real Markdown folder',
    );
    final menus = NativeMenuProbe(tester);
    final viewSelector = find.byTooltip(
      '${l10n.sidebarViewMenu} (Ctrl+Shift+F9)',
    );
    await tester.tap(viewSelector);
    await tester.pumpAndSettle();
    await menus.activate(l10n.files);
    await tester.pumpAndSettle();
    Future<void> openNewFile() async {
      await tester.tap(
        find.widgetWithText(BusyMarkSidebarTreeRow, 'existing.md'),
        buttons: kSecondaryButton,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(
        menus.matching(l10n.newFile),
        hasLength(1),
        reason:
            'Native menu entries: ${menus.entries.map((entry) => entry['label'])}',
      );
      await menus.activate(l10n.newFile);
      await tester.pumpAndSettle();
      expect(find.text(l10n.newFile), findsOneWidget);
    }

    await openNewFile();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(File(p.join(folder.path, 'untitled.md')).existsSync(), isFalse);

    await openNewFile();
    final dialog = find.byType(BusyMarkModalEditorScaffold);
    await tester.tap(
      find.descendant(of: dialog, matching: find.text(l10n.create)),
    );
    await pumpUntil(
      tester,
      () =>
          container.read(workspaceControllerProvider).activeBuffer?.filePath ==
          p.join(folder.path, 'untitled.md'),
      operation: 'New File opens its new buffer',
    );
    await tester.pumpAndSettle();
    final source = tester.widget<EditableText>(
      find.descendant(
        of: find.byType(BusyMarkSourceEditor),
        matching: find.byType(EditableText),
      ),
    );
    expect(source.focusNode.hasPrimaryFocus, isTrue);
    expect(
      source.controller.selection,
      const TextSelection.collapsed(offset: 0),
    );
    expect(tester.testTextInput.hasAnyClients, isTrue);
    tester.testTextInput.enterText('Typed into Files-created Source');
    await tester.pump();
    final state = container.read(workspaceControllerProvider);
    expect(state.activeText, 'Typed into Files-created Source');
    expect(
      state.activeBuffer!.editorState.mode,
      DocumentViewModePreference.split,
    );
    expect(existing.readAsStringSync(), '# Existing\n');
    await tester.pumpWidget(const SizedBox());
    container.dispose();
  });

  testWidgets('Ctrl+N creates real CommonMark inside a Writerside workspace', (
    tester,
  ) async {
    final menus = NativeMenuProbe(tester);
    const yaruWindowChannel = MethodChannel('yaru_window');
    const yaruWindowEventsChannel = MethodChannel('yaru_window/events');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(yaruWindowChannel, (call) async {
          if (call.method == 'state') return <String, Object?>{};
          return null;
        });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(yaruWindowEventsChannel, (_) async => null);
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        ..setMockMethodCallHandler(yaruWindowChannel, null)
        ..setMockMethodCallHandler(yaruWindowEventsChannel, null);
    });
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.defaultRouteNameTestValue = '/workspace';
    addTearDown(() {
      binding.platformDispatcher.defaultRouteNameTestValue = '/';
    });
    final root = Directory('test/fixtures/writerside/basic_project').absolute;
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(
          _MemorySettingsStore()
            ..value = AppSettings.defaults().copyWith(autoSave: false).toJson(),
        ),
        startupPathProvider.overrideWithValue(null),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const BusyMarkApp(),
      ),
    );
    await tester.runAsync(
      () => container
          .read(workspaceControllerProvider.notifier)
          .openPath(root.path),
    );
    for (var index = 0; index < 30; index += 1) {
      await tester.pump(const Duration(milliseconds: 100));
      if (container.read(workspaceControllerProvider).workspace?.kind ==
          WorkspaceKind.writersideModule) {
        break;
      }
    }
    final before = container.read(workspaceControllerProvider);
    expect(before.workspace?.kind, WorkspaceKind.writersideModule);
    final topicId = before.activeBuffer!.id;

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    menus.select(l10n.createMarkdownFile);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    final controller = container.read(workspaceControllerProvider.notifier);
    const source = '''# Widget draft

Paragraph with *emphasis*.

- item

```text
code
    ```
''';
    await tester.runAsync(() async {
      controller.updateActiveText(source);
    });
    await tester.runAsync(() => controller.validateActive());
    for (var index = 0; index < 30; index += 1) {
      await tester.pump(const Duration(milliseconds: 100));
      if (container
              .read(workspaceControllerProvider)
              .preview
              ?.blocks
              .any((block) => block.text == 'Widget draft') ??
          false) {
        break;
      }
    }

    var state = container.read(workspaceControllerProvider);
    final untitledId = state.activeBuffer!.id;
    final resolved = resolveWorkspaceDocumentContext(
      state.workspace!,
      state.activeBuffer!,
    );
    expect(state.workspace?.kind, WorkspaceKind.writersideModule);
    expect(state.workspace?.activeFilePath, isNull);
    expect(resolved.kind, DocumentKind.markdown);
    expect(resolved.markdownMode, MarkdownMode.commonMark);
    expect(
      state.preview?.blocks.map((block) => block.kind),
      containsAll(<PreviewBlockKind>[
        PreviewBlockKind.heading,
        PreviewBlockKind.paragraph,
        PreviewBlockKind.list,
        PreviewBlockKind.code,
      ]),
    );

    controller.updateActiveEditorMode(DocumentViewModePreference.source);
    await tester.pump(const Duration(milliseconds: 500));
    final sourceEditor = tester.widget<BusyMarkSourceEditor>(
      find.byType(BusyMarkSourceEditor),
    );
    expect(sourceEditor.documentId, untitledId);
    expect(sourceEditor.language.name, 'markdown');
    expect(sourceEditor.documentFormat?.name, 'markdown');
    expect(sourceEditor.markdownMode, MarkdownMode.commonMark);

    controller.updateActiveEditorMode(DocumentViewModePreference.editor);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const ValueKey('document-wysiwyg-pane')), findsOneWidget);
    expect(find.byKey(const ValueKey('document-source-pane')), findsNothing);

    expect(
      await tester.runAsync(() => controller.activateDocumentBuffer(topicId)),
      isTrue,
    );
    expect(
      await tester.runAsync(
        () => controller.activateDocumentBuffer(untitledId),
      ),
      isTrue,
    );
    await tester.pump(const Duration(milliseconds: 500));
    state = container.read(workspaceControllerProvider);
    expect(state.activeBuffer?.id, untitledId);
    expect(
      resolveWorkspaceDocumentContext(
        state.workspace!,
        state.activeBuffer!,
      ).markdownMode,
      MarkdownMode.commonMark,
    );
    expect(find.byKey(const ValueKey('document-wysiwyg-pane')), findsOneWidget);
    expect(
      state.preview?.blocks.any((block) => block.text == 'Widget draft'),
      isTrue,
    );

    controller.updateActiveEditorMode(DocumentViewModePreference.source);
    await tester.pump(const Duration(milliseconds: 300));
    final staleSourceCallback = tester
        .widget<BusyMarkSourceEditor>(find.byType(BusyMarkSourceEditor))
        .onChanged;
    controller.updateActiveEditorMode(DocumentViewModePreference.editor);
    await tester.pump(const Duration(milliseconds: 300));
    final firstWysiwyg = tester.widget<BusyMarkWysiwygEditor>(
      find.byType(BusyMarkWysiwygEditor),
    );

    await tester.runAsync(controller.createMarkdownFile);
    await tester.runAsync(() async {
      controller.updateActiveText(source);
    });
    await tester.runAsync(() => controller.validateActive());
    await tester.pump(const Duration(milliseconds: 500));
    final secondState = container.read(workspaceControllerProvider);
    final secondWysiwyg = tester.widget<BusyMarkWysiwygEditor>(
      find.byType(BusyMarkWysiwygEditor),
    );
    expect(secondState.activeBuffer?.id, isNot(untitledId));
    expect(secondWysiwyg.documentId, secondState.activeBuffer?.id);
    expect(firstWysiwyg.documentId, untitledId);
    expect(identical(firstWysiwyg.document, secondWysiwyg.document), isFalse);

    staleSourceCallback('# stale callback\n', '');
    expect(container.read(workspaceControllerProvider).activeText, source);
  });
}
