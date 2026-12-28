part of '../app_smoke_test.dart';

void _registerOutline(AppLocalizationsEn l10n) {
  testWidgets('startup path opens a Markdown file workspace', (tester) async {
    const startupPath = 'test/fixtures/markdown/basic.md';
    final service = _StartupWorkspaceService();
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(_MemorySettingsStore()),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue(startupPath),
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

    expect(service.openedPath, startupPath);
    expect(find.text(l10n.openMarkdownFile), findsNothing);
    expect(find.textContaining('Basic Markdown'), findsWidgets);
    expect(find.byTooltip(startupPath), findsOneWidget);
    final outlineFileMenu = find.byKey(
      const ValueKey('workspace-sidebar-outline-file-menu'),
    );
    expect(outlineFileMenu, findsOneWidget);
    expect(
      find.descendant(
        of: outlineFileMenu,
        matching: find.byTooltip(l10n.actions),
      ),
      findsOneWidget,
    );
    final primarySidebarLabel = find.descendant(
      of: find.byKey(const ValueKey('workspace-sidebar-primary-label')),
      matching: find.byType(Text),
    );
    expect(primarySidebarLabel, findsOneWidget);
    expect(
      tester
          .getSize(find.byKey(const ValueKey('workspace-sidebar-primary-row')))
          .height,
      greaterThanOrEqualTo(BusyMarkSizes.iconButton),
    );
    expect(tester.widget<Text>(primarySidebarLabel).data, 'basic.md');
    final outlineTree = find.byKey(
      const ValueKey('workspace-sidebar-outline-tree'),
    );
    expect(outlineTree, findsOneWidget);
    expect(
      find.descendant(of: outlineTree, matching: find.text('Basic Markdown')),
      findsOneWidget,
    );
    expect(find.text(l10n.noOutline), findsNothing);

    expect(
      find.byTooltip('${l10n.sidebarViewMenu} (Ctrl+Shift+F9)'),
      findsOneWidget,
    );
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.digit4);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.digit4);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(outlineTree, findsOneWidget);
    expect(find.text(l10n.git), findsNothing);
    expect(find.text(l10n.gitChanges), findsNothing);
    expect(find.text(l10n.gitFileHistory), findsNothing);
    expect(find.text(l10n.gitProjectHistory), findsNothing);
  });

  testWidgets(
    'outline follows unsaved source headings without live validation',
    (tester) async {
      const startupPath = 'test/fixtures/markdown/basic.md';
      const unsaved = '''
# Unsaved title

Draft paragraph.

Another draft paragraph.

## Unsaved target

Body.
''';
      final service = _StartupWorkspaceService();
      final settingsStore = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(
              autoSave: false,
              validateOnEdit: false,
              documentViewMode: DocumentViewModePreference.source,
            )
            .toJson();
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(settingsStore),
          workspaceServiceProvider.overrideWithValue(service),
          startupPathProvider.overrideWithValue(startupPath),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const BusyMarkApp(),
        ),
      );
      for (var i = 0; i < 20; i += 1) {
        await tester.pump(const Duration(milliseconds: 100));
        if (find.byType(TextField).evaluate().isNotEmpty) {
          break;
        }
      }

      final sourceField = find.descendant(
        of: find.byType(BusyMarkSourceEditor),
        matching: find.byType(TextField),
      );
      expect(sourceField, findsOneWidget);
      await tester.enterText(sourceField, unsaved);
      await tester.pump();

      final state = container.read(workspaceControllerProvider);
      expect(state.isDirty, isTrue);
      expect(state.workspace?.markdown?.title, 'Basic Markdown');
      final outlineTree = find.byKey(
        const ValueKey('workspace-sidebar-outline-tree'),
      );
      expect(
        find.descendant(of: outlineTree, matching: find.text('Unsaved target')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: outlineTree, matching: find.text('Basic Markdown')),
        findsNothing,
      );

      await tester.tap(
        find.descendant(of: outlineTree, matching: find.text('Unsaved target')),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final controller = tester.widget<TextField>(sourceField).controller!;
      expect(
        controller.selection,
        TextSelection.collapsed(offset: unsaved.indexOf('## Unsaved target')),
      );
      expect(service.saveCount, 0);
    },
  );

  testWidgets('outline context menu edits complete heading sections', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    const startupPath = '/tmp/outline-section-actions.md';
    const source = '''
# Root

## Parent

Parent intro.

### Alpha

Alpha body.

#### Alpha child

Child body.

### Beta

Beta body.

### Gamma

Gamma body.
''';
    const alphaSection = '''### Alpha

Alpha body.

#### Alpha child

Child body.

''';
    const betaSection = '''### Beta

Beta body.

''';
    const gammaSection = '''### Gamma

Gamma body.
''';
    String? clipboardText;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          final arguments = call.arguments as Map<Object?, Object?>;
          clipboardText = arguments['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });

    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(
            autoSave: false,
            validateOnEdit: false,
            documentViewMode: DocumentViewModePreference.source,
          )
          .toJson();
    const service = _SearchWorkspaceService(source);
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue(startupPath),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const BusyMarkApp(),
      ),
    );
    final outlineTree = find.byKey(
      const ValueKey('workspace-sidebar-outline-tree'),
    );
    for (var index = 0; index < 30; index += 1) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find
          .descendant(of: outlineTree, matching: find.text('Alpha'))
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }
    expect(outlineTree, findsOneWidget);

    Finder headingRow(String heading) =>
        find.descendant(of: outlineTree, matching: find.text(heading));
    final nativeMenus = NativeMenuProbe(tester);
    Iterable<Object> menuItem(String label) => nativeMenus.matching(label);

    Future<void> openMenu(String heading) async {
      await tester.tap(headingRow(heading), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
    }

    Future<void> expectSource(String expected) async {
      for (var index = 0; index < 30; index += 1) {
        await tester.pump(const Duration(milliseconds: 100));
        if (container.read(workspaceControllerProvider).activeText ==
            expected) {
          break;
        }
      }
      expect(container.read(workspaceControllerProvider).activeText, expected);
    }

    Future<void> resetSource() async {
      container
          .read(workspaceControllerProvider.notifier)
          .updateActiveText(source, sourceFilePath: startupPath);
      await expectSource(source);
      for (var index = 0; index < 30; index += 1) {
        await tester.pump(const Duration(milliseconds: 100));
        if (headingRow('Beta').evaluate().isNotEmpty) {
          break;
        }
      }
    }

    await openMenu('Alpha');
    for (final label in [
      l10n.copy,
      l10n.cut,
      l10n.aiRefineWithAi,
      l10n.promoteSection,
      l10n.demoteSection,
      l10n.moveSectionUp,
      l10n.moveSectionDown,
      l10n.delete,
    ]) {
      expect(menuItem(label), hasLength(1));
    }
    expect(nativeMenus.enabled(l10n.promoteSection), isTrue);
    expect(nativeMenus.enabled(l10n.demoteSection), isTrue);
    expect(nativeMenus.enabled(l10n.moveSectionUp), isFalse);
    expect(nativeMenus.enabled(l10n.moveSectionDown), isTrue);

    await nativeMenus.choose(l10n.copy);
    await tester.pumpAndSettle();
    expect(clipboardText, alphaSection);
    expect(container.read(workspaceControllerProvider).activeText, source);

    await openMenu('Alpha');
    await nativeMenus.choose(l10n.promoteSection);
    final promoted = source
        .replaceFirst('### Alpha', '## Alpha')
        .replaceFirst('#### Alpha child', '### Alpha child');
    await expectSource(promoted);

    await resetSource();
    await openMenu('Alpha');
    await nativeMenus.choose(l10n.demoteSection);
    final demoted = source
        .replaceFirst('### Alpha', '#### Alpha')
        .replaceFirst('#### Alpha child', '##### Alpha child');
    await expectSource(demoted);

    await resetSource();
    await openMenu('Alpha');
    await nativeMenus.choose(l10n.moveSectionDown);
    final movedDown = source.replaceFirst(
      '$alphaSection$betaSection',
      '$betaSection$alphaSection',
    );
    await expectSource(movedDown);

    await resetSource();
    await openMenu('Beta');
    expect(nativeMenus.enabled(l10n.moveSectionUp), isTrue);
    expect(nativeMenus.enabled(l10n.moveSectionDown), isTrue);
    await nativeMenus.choose(l10n.cut);
    await expectSource(source.replaceFirst(betaSection, ''));
    expect(clipboardText, betaSection);

    await resetSource();
    await openMenu('Beta');
    await nativeMenus.choose(l10n.delete);
    await tester.pumpAndSettle();
    expect(find.text(l10n.confirmDeleteSectionTitle), findsOneWidget);
    expect(find.text(l10n.confirmDeleteSectionMessage('Beta')), findsOneWidget);
    await tester.tap(find.widgetWithText(BusyMarkDialogButton, l10n.delete));
    await expectSource(source.replaceFirst(betaSection, ''));

    await resetSource();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.tap(headingRow('Alpha'));
    await tester.tap(headingRow('Gamma'));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    await openMenu('Gamma');
    expect(menuItem(l10n.copy), hasLength(1));
    expect(menuItem(l10n.cut), hasLength(1));
    expect(menuItem(l10n.aiRefineWithAi), hasLength(1));
    expect(menuItem(l10n.delete), hasLength(1));
    expect(menuItem(l10n.promoteSection), isEmpty);
    await nativeMenus.choose(l10n.copy);
    await tester.pumpAndSettle();
    expect(clipboardText, '$alphaSection$gammaSection');

    await openMenu('Gamma');
    await nativeMenus.choose(l10n.cut);
    await expectSource(
      source.replaceFirst(alphaSection, '').replaceFirst(gammaSection, ''),
    );
    expect(clipboardText, '$alphaSection$gammaSection');

    await resetSource();
    await tester.tap(headingRow('Beta'));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.tap(headingRow('Gamma'));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    await openMenu('Gamma');
    await nativeMenus.choose(l10n.delete);
    await tester.pumpAndSettle();
    expect(find.text(l10n.confirmDeleteSectionTitle), findsOneWidget);
    await tester.tap(find.widgetWithText(BusyMarkDialogButton, l10n.delete));
    await expectSource(
      source.replaceFirst(betaSection, '').replaceFirst(gammaSection, ''),
    );
  });

  testWidgets(
    'tabbed Outline row delegates arrows, reveal and activation to Outline',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final source = [
        for (var i = 0; i < 60; i++)
          '# Heading ${i.toString().padLeft(2, '0')}\n\nParagraph $i.\n',
      ].join('\n');
      final settings = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(
              autoSave: false,
              documentViewMode: DocumentViewModePreference.preview,
            )
            .toJson();
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(settings),
          workspaceServiceProvider.overrideWithValue(
            _SearchWorkspaceService(source),
          ),
          startupPathProvider.overrideWithValue('/tmp/outline-row-keyboard.md'),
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
      final registry = container.read(busyMarkCommandRegistryProvider);
      await registry.execute(BusyMarkCommandIds.sidebarOutline);
      await tester.pumpAndSettle();
      BusyMarkSidebarTreeRow? focusedRow() => FocusManager
          .instance
          .primaryFocus
          ?.context
          ?.findAncestorWidgetOfExactType<BusyMarkSidebarTreeRow>();
      for (var i = 0; i < 100 && focusedRow()?.title != 'Heading 00'; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      expect(focusedRow()?.title, 'Heading 00');
      BusyMarkSidebarTreeRow row(int index) =>
          tester.widget<BusyMarkSidebarTreeRow>(
            find.descendant(
              of: find.byKey(ValueKey('workspace-sidebar-outline-row-$index')),
              matching: find.byType(BusyMarkSidebarTreeRow),
            ),
          );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(row(1).selected, isTrue);
      expect(row(0).selected, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(row(0).selected, isTrue);
      for (var i = 0; i < 40; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
      }
      expect(row(40).selected, isTrue);
      final outlineScroll = tester
          .widget<ListView>(
            find.byKey(const ValueKey('workspace-sidebar-outline-tree')),
          )
          .controller!;
      expect(outlineScroll.offset, greaterThan(0));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      final state = container.read(workspaceControllerProvider);
      final heading = state.preview!.outline[40];
      final blockIndex = state.preview!.blocks.indexWhere(
        (b) => b.attributes['id'] == heading.id,
      );
      final positions = tester
          .widget<ScrollablePositionedList>(
            find.byKey(const ValueKey('preview-document-scroll')),
          )
          .itemPositionsNotifier!
          .itemPositions
          .value;
      expect(
        positions.any(
          (p) => p.index == blockIndex && p.itemLeadingEdge.abs() < .01,
        ),
        isTrue,
      );
    },
  );

  testWidgets('outline highlights the heading at the document viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final source = [
      '# First section',
      '',
      for (var index = 0; index < 40; index += 1) ...[
        'First section paragraph $index.',
        '',
      ],
      '## Second section',
      '',
      for (var index = 0; index < 40; index += 1) ...[
        'Second section paragraph $index.',
        '',
      ],
      '## Third section',
      '',
      for (var index = 0; index < 40; index += 1) ...[
        'Third section paragraph $index.',
        '',
      ],
    ].join('\n');
    const startupPath = '/tmp/outline-scroll-position.md';
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(
            autoSave: false,
            documentViewMode: DocumentViewModePreference.preview,
          )
          .toJson();
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(
          _SearchWorkspaceService(source),
        ),
        startupPathProvider.overrideWithValue(startupPath),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const BusyMarkApp(),
      ),
    );
    final previewScroll = find.byKey(const ValueKey('preview-document-scroll'));
    for (var index = 0; index < 30; index += 1) {
      await tester.pump(const Duration(milliseconds: 100));
      if (previewScroll.evaluate().isNotEmpty &&
          find
              .byKey(const ValueKey('workspace-sidebar-outline-row-2'))
              .evaluate()
              .isNotEmpty) {
        break;
      }
    }

    Finder outlineRow(int index) =>
        find.byKey(ValueKey('workspace-sidebar-outline-row-$index'));
    Color outlineRowColor(int index) {
      final box = find
          .descendant(
            of: outlineRow(index),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is DecoratedBox &&
                  w.decoration is BoxDecoration &&
                  (w.decoration as BoxDecoration).border == null,
            ),
          )
          .first;
      final decoration =
          tester.widget<DecoratedBox>(box).decoration as BoxDecoration;
      return decoration.color ?? Colors.transparent;
    }

    void expectSelectedOutlineRow(int selectedIndex) {
      final selectedColor = busyMarkSelectedBackground(
        tester.element(outlineRow(selectedIndex)),
      );
      for (var index = 0; index < 3; index += 1) {
        expect(
          outlineRowColor(index),
          index == selectedIndex
              ? selectedColor
              : BusyMarkLinuxPalette.transparent,
          reason: 'Outline row $index',
        );
      }
    }

    final firstOutlineRowTop = tester.getTopLeft(outlineRow(0)).dy;
    Finder firstOutlineToggle() => find.descendant(
      of: outlineRow(0),
      matching: find.byIcon(
        BusyMarkGlyphs.collapsedTreeArrowFor(TextDirection.ltr),
      ),
    );
    expect(firstOutlineToggle(), findsOneWidget);
    await tester.tap(firstOutlineToggle());
    await tester.pump();
    await tester.pump(BusyMarkMotion.sidebarExpand);
    await tester.pump();
    expect(
      tester.getTopLeft(outlineRow(0)).dy,
      closeTo(firstOutlineRowTop, 1),
      reason: 'Collapsing the Outline must preserve its top anchor.',
    );
    await tester.tap(firstOutlineToggle());
    await tester.pump();
    await tester.pump(BusyMarkMotion.sidebarExpand);
    await tester.pump();

    final state = container.read(workspaceControllerProvider);
    final outline = state.preview!.outline;
    expect(outline.map((heading) => heading.text), [
      'First section',
      'Second section',
      'Third section',
    ]);
    final secondPreviewIndex = state.preview!.blocks.indexWhere(
      (block) => block.attributes['id'] == outline[1].id,
    );
    expect(secondPreviewIndex, isNonNegative);

    expectSelectedOutlineRow(0);
    tester
        .widget<ScrollablePositionedList>(previewScroll)
        .itemScrollController!
        .jumpTo(index: secondPreviewIndex);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expectSelectedOutlineRow(1);

    final thirdPreviewIndex = state.preview!.blocks.indexWhere(
      (block) => block.attributes['id'] == outline[2].id,
    );
    expect(thirdPreviewIndex, isNonNegative);
    await tester.tap(outlineRow(2));
    await tester.pump();
    await tester.pump(BusyMarkMotion.scroll);
    await tester.pump();
    await tester.pump(BusyMarkMotion.scroll);
    await tester.pump();
    final previewPositions = tester
        .widget<ScrollablePositionedList>(previewScroll)
        .itemPositionsNotifier!
        .itemPositions
        .value;
    final thirdPreviewPosition = previewPositions.singleWhere(
      (position) => position.index == thirdPreviewIndex,
    );
    expect(
      thirdPreviewPosition.itemLeadingEdge,
      closeTo(0, 0.005),
      reason: 'Preview Outline navigation must use the tracking anchor.',
    );
    expectSelectedOutlineRow(2);

    container
        .read(workspaceControllerProvider.notifier)
        .updateActiveEditorMode(DocumentViewModePreference.editor);
    await container
        .read(appSettingsControllerProvider.notifier)
        .setDocumentViewMode(DocumentViewModePreference.editor);
    await tester.pump(const Duration(milliseconds: 100));
    final editorScroll = find.byKey(const ValueKey('wysiwyg-document-scroll'));
    expect(editorScroll, findsOneWidget);
    final editorDocument = container
        .read(workspaceControllerProvider)
        .workspace!
        .markdown!
        .busyDocument;
    final thirdEditorIndex = editorDocument.blocks.indexWhere(
      (block) => block.attributes['id'] == outline[2].id,
    );
    expect(thirdEditorIndex, isNonNegative);
    tester
        .widget<ScrollablePositionedList>(editorScroll)
        .itemScrollController!
        .jumpTo(index: thirdEditorIndex);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expectSelectedOutlineRow(2);

    final secondEditorIndex = editorDocument.blocks.indexWhere(
      (block) => block.attributes['id'] == outline[1].id,
    );
    expect(secondEditorIndex, isNonNegative);
    await tester.tap(outlineRow(1));
    await tester.pump();
    await tester.pump(BusyMarkMotion.scroll);
    await tester.pump();
    final editorPositions = tester
        .widget<ScrollablePositionedList>(editorScroll)
        .itemPositionsNotifier!
        .itemPositions
        .value;
    final secondEditorPosition = editorPositions.singleWhere(
      (position) => position.index == secondEditorIndex,
    );
    expect(
      secondEditorPosition.itemLeadingEdge,
      closeTo(0, 0.005),
      reason: 'Outline navigation must use the viewport tracking anchor.',
    );
    expectSelectedOutlineRow(1);

    container
        .read(workspaceControllerProvider.notifier)
        .updateActiveEditorMode(DocumentViewModePreference.source);
    await container
        .read(appSettingsControllerProvider.notifier)
        .setDocumentViewMode(DocumentViewModePreference.source);
    await tester.pump(const Duration(milliseconds: 100));
    final sourceEditor = find.byType(BusyMarkSourceEditor);
    expect(sourceEditor, findsOneWidget);
    tester
        .state<BusyMarkSourceEditorState>(sourceEditor)
        .scrollToLine(outline[1].sourceStartLine!);
    await tester.pump();
    await tester.pump(BusyMarkMotion.scroll);
    await tester.pump(const Duration(milliseconds: 100));
    expectSelectedOutlineRow(1);
  });

  testWidgets('outline navigates to a renamed unsaved editor heading', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    const startupPath = '/tmp/unsaved-editor-outline.md';
    final source = [
      '# [Saved heading](https://example.com)',
      '',
      for (var index = 0; index < 60; index += 1) ...[
        'Paragraph $index keeps the editor scrollable.',
        '',
      ],
    ].join('\n');
    final service = _SearchWorkspaceService(source);
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(
            autoSave: false,
            validateOnEdit: false,
            documentViewMode: DocumentViewModePreference.editor,
          )
          .toJson();
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue(startupPath),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const BusyMarkApp(),
      ),
    );
    final editorScroll = find.byKey(const ValueKey('wysiwyg-document-scroll'));
    for (var i = 0; i < 30; i += 1) {
      await tester.pump(const Duration(milliseconds: 100));
      if (editorScroll.evaluate().isNotEmpty) {
        break;
      }
    }

    final editorFields = find.descendant(
      of: editorScroll,
      matching: find.byType(TextField),
    );
    expect(editorFields, findsWidgets);
    ScrollablePositionedList editorList() =>
        tester.widget<ScrollablePositionedList>(editorScroll);
    Finder editorFieldWithText(String text) => find.descendant(
      of: editorScroll,
      matching: find.byWidgetPredicate(
        (widget) => widget is TextField && widget.controller?.text == text,
      ),
    );
    final outlineTree = find.byKey(
      const ValueKey('workspace-sidebar-outline-tree'),
    );
    final formattedTarget = find.descendant(
      of: outlineTree,
      matching: find.text('Saved heading'),
    );
    expect(formattedTarget, findsOneWidget);

    editorList().itemScrollController!.jumpTo(
      index: editorList().itemCount - 1,
    );
    await tester.pump();
    expect(editorFieldWithText('Saved heading'), findsNothing);
    await tester.tap(formattedTarget);
    await tester.pumpAndSettle();
    expect(editorFieldWithText('Saved heading'), findsOneWidget);

    final previewBeforeEdit = container
        .read(workspaceControllerProvider)
        .preview;
    await tester.enterText(editorFields.first, 'Unsaved heading');
    await tester.pump();

    final state = container.read(workspaceControllerProvider);
    expect(
      state.activeText,
      startsWith('# [Unsaved heading](https://example.com)\n'),
    );
    expect(state.isDirty, isTrue);
    expect(identical(state.preview, previewBeforeEdit), isTrue);
    expect(state.liveOutline?.headings.map((heading) => heading.text), [
      'Unsaved heading',
    ]);
    final target = find.descendant(
      of: outlineTree,
      matching: find.text('Unsaved heading'),
    );
    expect(target, findsOneWidget);
    expect(
      find.descendant(of: outlineTree, matching: find.text('Saved heading')),
      findsNothing,
    );

    editorList().itemScrollController!.jumpTo(
      index: editorList().itemCount - 1,
    );
    await tester.pump();
    expect(editorFieldWithText('Unsaved heading'), findsNothing);

    await tester.tap(target);
    await tester.pumpAndSettle();

    expect(editorFieldWithText('Unsaved heading'), findsOneWidget);
    final viewportBounds = tester.getRect(editorScroll);
    final headingBounds = tester.getRect(editorFields.first);
    expect(headingBounds.bottom, greaterThan(viewportBounds.top));
    expect(headingBounds.top, lessThan(viewportBounds.bottom));
    final searchSession = container.read(searchSessionProvider.notifier);
    searchSession.open(category: SearchCategory.outline);
    searchSession.query('Unsaved');
    await _waitForSearchCondition(
      tester,
      () => !container.read(searchSessionProvider).searching,
    );
    final result =
        container.read(searchSessionProvider).results.single
            as OutlineSearchResult;
    expect(
      result.heading.editorBlockId,
      state.liveOutline!.headings.single.editorBlockId,
    );
    editorList().itemScrollController!.jumpTo(
      index: editorList().itemCount - 1,
    );
    await tester.pump();
    expect(editorFieldWithText('Unsaved heading'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await _waitForSearchCondition(
      tester,
      () => editorFieldWithText('Unsaved heading').evaluate().isNotEmpty,
    );
    expect(
      container.read(workspaceControllerProvider).activeText,
      state.activeText,
    );
    expect(
      container.read(searchSessionProvider).results.single.identity,
      result.identity,
    );
  });

  testWidgets('untitled outline navigates before the first save', (
    tester,
  ) async {
    const unsaved = '''
# New document

Draft paragraph.

## Unsaved target
''';
    final service = _StartupWorkspaceService();
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(
            autoSave: false,
            validateOnEdit: false,
            documentViewMode: DocumentViewModePreference.source,
          )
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
    final sourceField = find.descendant(
      of: find.byType(BusyMarkSourceEditor),
      matching: find.byType(TextField),
    );
    expect(sourceField, findsOneWidget);
    await tester.enterText(sourceField, unsaved);
    await tester.pump();

    expect(
      container.read(workspaceControllerProvider).workspace?.activeFilePath,
      isNull,
    );
    final outlineTree = find.byKey(
      const ValueKey('workspace-sidebar-outline-tree'),
    );
    final target = find.descendant(
      of: outlineTree,
      matching: find.text('Unsaved target'),
    );
    expect(target, findsOneWidget);

    await tester.tap(target);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final controller = tester.widget<TextField>(sourceField).controller!;
    expect(
      controller.selection,
      TextSelection.collapsed(offset: unsaved.indexOf('## Unsaved target')),
    );
    expect(service.saveCount, 0);
  });
}
