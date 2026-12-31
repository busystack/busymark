part of '../app_smoke_test.dart';

void _registerLocalesAndDialogs(AppLocalizationsEn l10n) {
  testWidgets('settings main surface matches the headerbar in light and dark', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 760);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    for (final preference in [
      BusyMarkThemeModePreference.light,
      BusyMarkThemeModePreference.dark,
    ]) {
      final settingsStore = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(themeModePreference: preference)
            .toJson();

      await tester.pumpWidget(
        workspaceTestScope(
          overrides: [
            ..._smokeAccentOverrides,
            localSettingsStoreProvider.overrideWithValue(settingsStore),
          ],
          child: const BusyMarkApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(l10n.mainMenu));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.settings));
      await tester.pumpAndSettle();

      final surfaceFinder = find.byKey(
        const ValueKey('settings-content-surface'),
      );
      expect(surfaceFinder, findsOneWidget);
      final surface = tester.widget<ColoredBox>(surfaceFinder);
      final surfaceContext = tester.element(surfaceFinder);
      final colors = BusyMarkSurfaceColors.of(surfaceContext);

      expect(
        Theme.of(surfaceContext).brightness,
        preference == BusyMarkThemeModePreference.dark
            ? Brightness.dark
            : Brightness.light,
      );
      expect(surface.color, colors.view);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }
  });

  testWidgets('stored language override localizes app text', (tester) async {
    final de = AppLocalizationsDe();
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults().copyWith(localeTag: 'de').toJson();

    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(settingsStore),
        ],
        child: const BusyMarkApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(de.mainMenu));
    await tester.pumpAndSettle();
    await tester.tap(find.text(de.settings));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('settings-page-selector')),
      findsOneWidget,
    );
    expect(find.text(de.appLanguage), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('settings-page-selector')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(de.validation));
    await tester.pumpAndSettle();

    expect(find.text(de.validateOnEdit), findsOneWidget);
  });

  for (final localeCase in <({String name, Locale requested, Locale expected})>[
    (
      name: 'European Portuguese',
      requested: const Locale('pt', 'PT'),
      expected: const Locale('pt'),
    ),
    (
      name: 'language-only Chinese',
      requested: const Locale('zh'),
      expected: const Locale('zh'),
    ),
  ]) {
    testWidgets(
      '${localeCase.name} system locale renders the completed base catalog',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 800);
        tester.view.devicePixelRatio = 1;
        tester.binding.platformDispatcher.localesTestValue = <Locale>[
          localeCase.requested,
        ];
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
          tester.binding.platformDispatcher.clearLocalesTestValue();
        });
        final translated = lookupAppLocalizations(localeCase.expected);
        final settingsStore = _MemorySettingsStore();

        await tester.pumpWidget(
          workspaceTestScope(
            overrides: [
              ..._smokeAccentOverrides,
              localSettingsStoreProvider.overrideWithValue(settingsStore),
            ],
            child: const BusyMarkApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(translated.createMarkdownFile), findsOneWidget);
        expect(find.text(l10n.createMarkdownFile), findsNothing);
        await tester.tap(find.byTooltip(translated.mainMenu));
        await tester.pumpAndSettle();
        await tester.tap(find.text(translated.settings));
        await tester.pumpAndSettle();

        expect(find.text(translated.appLanguage), findsOneWidget);
        expect(find.text(l10n.appLanguage), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Writerside project dialog syncs generated fields until edited', (
    tester,
  ) async {
    final menus = NativeMenuProbe(tester);
    final temp = Directory.systemTemp.createTempSync('busymark-create-dialog-');
    const fileSelectorChannel = MethodChannel(
      'plugins.flutter.io/file_selector',
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      fileSelectorChannel,
      (call) async {
        expect(call.method, 'getDirectoryPath');
        return temp.path;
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

    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [..._smokeAccentOverrides],
        child: const BusyMarkApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    menus.select(l10n.createWritersideProject);
    await tester.pumpAndSettle();

    expect(find.text(l10n.createWritersideProject), findsWidgets);
    expect(find.byType(BusyMarkModalEditorScaffold), findsOneWidget);
    expect(find.byType(BusyMarkEditorHeader), findsOneWidget);
    expect(find.byType(BusyMarkGroupedTextEntry), findsNWidgets(5));
    expect(find.byType(BusyMarkDialogShell), findsNothing);
    expect(find.byType(BusyMarkDialogButton), findsNothing);

    final entries = find.byWidgetPredicate(
      (widget) => widget is EditableText && !widget.readOnly,
    );
    expect(entries, findsNWidgets(5));
    final projectNameEntry = entries.at(0);
    final directoryNameEntry = entries.at(1);
    final instanceNameEntry = entries.at(2);
    final instanceIdEntry = entries.at(3);

    await tester.enterText(projectNameEntry, 'API Reference');
    await tester.pump();

    expect(
      tester.widget<EditableText>(directoryNameEntry).controller.text,
      'api-reference',
    );

    await tester.enterText(projectNameEntry, 'Developer Portal');
    await tester.pump();

    expect(
      tester.widget<EditableText>(directoryNameEntry).controller.text,
      'developer-portal',
    );

    await tester.enterText(projectNameEntry, 'Документация API');
    await tester.pump();

    expect(
      tester.widget<EditableText>(directoryNameEntry).controller.text,
      'документация-api',
    );

    await tester.enterText(projectNameEntry, 'دليل المستخدم');
    await tester.pump();

    expect(
      tester.widget<EditableText>(directoryNameEntry).controller.text,
      'دليل-المستخدم',
    );

    await tester.enterText(projectNameEntry, 'Café Études');
    await tester.pump();

    expect(
      tester.widget<EditableText>(directoryNameEntry).controller.text,
      'café-études',
    );

    await tester.enterText(directoryNameEntry, 'custom-directory');
    await tester.pump();
    await tester.enterText(projectNameEntry, 'Operator Portal');
    await tester.pump();

    expect(
      tester.widget<EditableText>(directoryNameEntry).controller.text,
      'custom-directory',
    );

    await tester.enterText(instanceNameEntry, 'Admin Handbook');
    await tester.pump();

    expect(
      tester.widget<EditableText>(instanceIdEntry).controller.text,
      'admin-handbook',
    );

    await tester.enterText(instanceNameEntry, 'Reviewer Handbook');
    await tester.pump();

    expect(
      tester.widget<EditableText>(instanceIdEntry).controller.text,
      'reviewer-handbook',
    );

    await tester.enterText(instanceNameEntry, 'Руководство администратора');
    await tester.pump();

    expect(
      tester.widget<EditableText>(instanceIdEntry).controller.text,
      'руководство-администратора',
    );

    await tester.enterText(instanceNameEntry, 'دليل الإدارة');
    await tester.pump();

    expect(
      tester.widget<EditableText>(instanceIdEntry).controller.text,
      'دليل-الإدارة',
    );

    await tester.enterText(instanceNameEntry, 'Café Études');
    await tester.pump();

    expect(
      tester.widget<EditableText>(instanceIdEntry).controller.text,
      'café-études',
    );

    await tester.enterText(instanceIdEntry, 'custom-instance');
    await tester.pump();
    await tester.enterText(instanceNameEntry, 'Operator Guide');
    await tester.pump();

    expect(
      tester.widget<EditableText>(instanceIdEntry).controller.text,
      'custom-instance',
    );
  });

  testWidgets(
    'Keyboard Shortcuts opens its categorized Settings page and safely records assignments',
    (tester) async {
      final store = _MemorySettingsStore();
      await tester.pumpWidget(
        workspaceTestScope(
          overrides: [
            ..._smokeAccentOverrides,
            localSettingsStoreProvider.overrideWithValue(store),
          ],
          child: const BusyMarkApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(l10n.mainMenu));
      await tester.pumpAndSettle();
      expect(find.text(l10n.searchDocumentsCommand), findsNothing);
      expect(find.text(l10n.searchActionsCommand), findsNothing);
      expect(find.text(l10n.keyboardShortcuts), findsNothing);
      await tester.tap(find.text(l10n.settings));
      await tester.pumpAndSettle();
      await _selectShortcutSettingsPage(tester);
      expect(find.byType(KeyboardShortcutsSettings), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(KeyboardShortcutsSettings)),
      );
      final router = container.read(appRouterProvider);
      expect(
        router.routeInformationProvider.value.uri.queryParameters,
        containsPair('returnTo', 'welcome'),
      );
      await _browseShortcutRow(tester, 'file.save');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('record-shortcut')));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyO);
      await tester.pump();
      expect(
        find.descendant(
          of: find.byWidgetPredicate(
            (w) =>
                w is BusyMarkActionRow &&
                w.title == l10n.shortcutProposedBinding,
          ),
          matching: find.byWidgetPredicate(
            (w) => w is BusyMarkKeyboardShortcutBadge && w.label == 'Ctrl+O',
          ),
        ),
        findsOneWidget,
      );
      expect(find.text(l10n.shortcutConflicts), findsOneWidget);
      expect(
        find.byType(Dialog),
        findsOneWidget,
        reason: 'Capturing Ctrl+O must not open the application chooser',
      );
      expect(
        container.read(appSettingsControllerProvider).shortcutOverrides,
        isEmpty,
      );
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyO);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.tap(find.text(l10n.cancel).last);
      await tester.pumpAndSettle();
      expect(
        container.read(appSettingsControllerProvider).shortcutOverrides,
        isEmpty,
      );
      await tester.tap(find.byKey(const ValueKey('shortcut-edit-file.save')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('record-shortcut')));
      await tester.sendKeyEvent(LogicalKeyboardKey.f12);
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('assign-shortcut')));
      await tester.pumpAndSettle();
      expect(
        container
            .read(busyMarkCommandRegistryProvider)['file.save']!
            .shortcut!
            .label,
        'F12',
      );
      expect(find.text('F12'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('settings-shortcut-search')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('find-by-shortcut')), findsNothing);
      await _browseShortcutRow(tester, 'view.source');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('remove-shortcut')));
      await tester.pumpAndSettle();
      expect(
        container
            .read(busyMarkCommandRegistryProvider)['view.source']!
            .shortcut,
        isNull,
      );
      expect(find.byType(Dialog), findsNothing);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();
      expect(find.byType(WelcomeScreen), findsOneWidget);
    },
  );

  testWidgets('syntax reference categories expose supported authoring forms', (
    tester,
  ) async {
    final l10n = AppLocalizationsEn();
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [..._smokeAccentOverrides],
        child: const BusyMarkApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(l10n.mainMenu));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.syntaxReference));
    await tester.pumpAndSettle();

    expect(find.text(l10n.syntaxReference), findsWidgets);
    expect(find.text('Markdown and HTML'), findsNothing);
    expect(
      find.byKey(const ValueKey('syntax-reference-category-selector')),
      findsOneWidget,
    );
    final sidebarSurface = tester.widget<Material>(
      find.byKey(const ValueKey('syntax-reference-sidebar-surface')),
    );
    final referenceDialog = tester.widget<Dialog>(
      find.descendant(
        of: find.byKey(const ValueKey('syntax-reference-dialog')),
        matching: find.byType(Dialog),
      ),
    );
    expect(sidebarSurface.color, referenceDialog.backgroundColor);
    Finder scopeHeading(String scope) =>
        find.byKey(ValueKey('syntax-reference-scope-heading-$scope'));
    Finder topicNavigation(String category, int index) => find.byKey(
      ValueKey('syntax-reference-topic-navigation-$category-$index'),
    );
    Finder categoryText(String categoryName, String text) => find.descendant(
      of: find.byKey(ValueKey('syntax-reference-category-$categoryName')),
      matching: find.text(text),
    );
    expect(find.text(l10n.markdown), findsWidgets);
    expect(
      categoryText('markdown', l10n.syntaxReferenceInlineFormatting),
      findsOneWidget,
    );
    expect(
      categoryText('markdown', l10n.syntaxReferenceMarkdownBlocks),
      findsOneWidget,
    );
    expect(categoryText('markdown', l10n.bold), findsOneWidget);
    expect(categoryText('markdown', l10n.italic), findsOneWidget);
    expect(categoryText('markdown', l10n.underline), findsOneWidget);
    expect(find.text('<u>underlined</u>'), findsOneWidget);
    expect(categoryText('markdown', l10n.strikethrough), findsOneWidget);
    expect(categoryText('markdown', l10n.inlineCode), findsOneWidget);
    expect(topicNavigation('markdown', 0), findsOneWidget);
    expect(topicNavigation('markdown', 1), findsOneWidget);
    expect(topicNavigation('markdown', 2), findsNothing);
    expect(find.text(l10n.syntaxReferenceScope), findsNothing);
    expect(scopeHeading(l10n.markdown), findsNothing);

    Future<void> selectCategory(
      String categoryName,
      String fallbackLabel,
    ) async {
      final navigationTile = find.byKey(
        ValueKey('syntax-reference-category-navigation-$categoryName'),
      );
      if (navigationTile.evaluate().isNotEmpty) {
        await tester.tap(navigationTile);
      } else {
        await tester.tap(
          find.byKey(const ValueKey('syntax-reference-category-selector')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(fallbackLabel).last);
      }
      await tester.pumpAndSettle();
    }

    Future<List<BusyMarkPopupMenuItem<Uri>>> openDocumentationMenu(
      String featureTitle,
    ) async {
      final documentationAction = find.byKey(
        ValueKey('syntax-reference-documentation-$featureTitle'),
      );
      await tester.ensureVisible(documentationAction);
      await tester.pumpAndSettle();
      await tester.tap(documentationAction);
      await tester.pumpAndSettle();
      return tester
          .widgetList<BusyMarkPopupMenuItem<Uri>>(
            find.byType(BusyMarkPopupMenuItem<Uri>),
          )
          .toList();
    }

    expect(find.text(l10n.markdown), findsWidgets);
    expect(find.text(l10n.syntaxReferenceCategoryHtml), findsOneWidget);
    expect(
      find.text(l10n.syntaxReferenceCategoryDiagramsAndApi),
      findsOneWidget,
    );
    expect(find.text(l10n.syntaxReferenceCategoryMathematics), findsOneWidget);
    expect(find.text(l10n.writerside), findsOneWidget);
    await selectCategory(
      'diagramsAndApi',
      l10n.syntaxReferenceCategoryDiagramsAndApi,
    );
    expect(find.text('mermaid'), findsOneWidget);
    expect(find.text('plantuml, puml'), findsOneWidget);
    expect(find.text('d2'), findsOneWidget);
    expect(find.text('openapi, oas, swagger'), findsOneWidget);
    expect(find.textContaining('@startuml'), findsOneWidget);
    expect(find.textContaining('openapi: 3.0.3'), findsOneWidget);
    expect(
      find.text(l10n.syntaxReferenceSemanticDiagramLimitation),
      findsOneWidget,
    );
    expect(
      find.text(l10n.syntaxReferenceReferencedDiagramLimitation),
      findsOneWidget,
    );
    final diagramDocumentation = await openDocumentationMenu(
      l10n.syntaxReferenceSemanticDiagramBlocks,
    );
    expect(diagramDocumentation.map((item) => item.label), [
      l10n.syntaxReferenceMermaid,
      l10n.syntaxReferencePlantUml,
      l10n.syntaxReferenceD2,
    ]);
    expect(diagramDocumentation.map((item) => item.menuValue.toString()), [
      'https://www.jetbrains.com/help/writerside/mermaid-diagrams.html',
      'https://www.jetbrains.com/help/writerside/plantuml-diagrams.html',
      'https://www.jetbrains.com/help/writerside/d2-diagrams.html',
    ]);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    final writersideDiagramsTopic = find.byKey(
      const ValueKey('syntax-reference-topic-navigation-diagramsAndApi-1'),
    );
    expect(writersideDiagramsTopic, findsOneWidget);
    await tester.tap(writersideDiagramsTopic);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<BusyMarkSidebarNavigationTile>(writersideDiagramsTopic)
          .selected,
      isTrue,
    );
    expect(tester.takeException(), isNull);
    expect(topicNavigation('diagramsAndApi', 2), findsNothing);

    await selectCategory(
      'mathematics',
      l10n.syntaxReferenceCategoryMathematics,
    );
    expect(scopeHeading(l10n.markdown), findsNothing);
    expect(
      scopeHeading(l10n.syntaxReferenceScopeWritersideMarkdown),
      findsOneWidget,
    );
    expect(
      scopeHeading(l10n.syntaxReferenceScopeWritersideMarkdownAndXml),
      findsOneWidget,
    );
    expect(find.text(l10n.syntaxReferenceTexFenceLimitation), findsOneWidget);
    expect(
      find.text(l10n.syntaxReferenceMathDelimitersLimitation),
      findsOneWidget,
    );
    expect(
      find.text(l10n.syntaxReferenceWritersideMathElementLimitation),
      findsOneWidget,
    );
    expect(topicNavigation('mathematics', 2), findsOneWidget);
    expect(topicNavigation('mathematics', 3), findsNothing);

    await selectCategory('writerside', l10n.writerside);
    expect(
      find.text(l10n.syntaxReferenceSemanticMarkupLimitation),
      findsOneWidget,
    );
    expect(
      categoryText('writerside', l10n.syntaxReferenceSemanticCodeBlocks),
      findsOneWidget,
    );
    expect(
      categoryText('writerside', l10n.syntaxReferenceVideo),
      findsOneWidget,
    );
    final semanticCodeDocumentation = await openDocumentationMenu(
      l10n.syntaxReferenceSemanticCodeBlocks,
    );
    expect(semanticCodeDocumentation.map((item) => item.label), [
      l10n.syntaxReferenceCategoryMathematics,
      l10n.syntaxReferenceMermaid,
      l10n.syntaxReferencePlantUml,
      l10n.syntaxReferenceD2,
    ]);
    expect(semanticCodeDocumentation.map((item) => item.menuValue.toString()), [
      'https://www.jetbrains.com/help/writerside/math-support.html',
      'https://www.jetbrains.com/help/writerside/mermaid-diagrams.html',
      'https://www.jetbrains.com/help/writerside/plantuml-diagrams.html',
      'https://www.jetbrains.com/help/writerside/d2-diagrams.html',
    ]);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    final referencedDiagramDocumentation = await openDocumentationMenu(
      l10n.syntaxReferenceReferencedDiagramSource,
    );
    expect(
      referencedDiagramDocumentation.map((item) => item.menuValue.toString()),
      [
        'https://www.jetbrains.com/help/writerside/mermaid-diagrams.html',
        'https://www.jetbrains.com/help/writerside/plantuml-diagrams.html',
        'https://www.jetbrains.com/help/writerside/d2-diagrams.html',
      ],
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(topicNavigation('writerside', 3), findsOneWidget);
    expect(topicNavigation('writerside', 4), findsNothing);

    await selectCategory('html', l10n.syntaxReferenceCategoryHtml);
    expect(
      categoryText('html', l10n.syntaxReferenceRawHtmlBlocks),
      findsOneWidget,
    );
    expect(
      categoryText('html', l10n.syntaxReferenceRawHtmlInline),
      findsOneWidget,
    );
    expect(find.text('Safety Rules'), findsNothing);
    expect(
      categoryText('html', l10n.syntaxReferenceHtmlContainers),
      findsOneWidget,
    );
    expect(
      categoryText('html', l10n.syntaxReferenceHtmlTextBlocks),
      findsOneWidget,
    );
    expect(categoryText('html', l10n.syntaxReferenceLists), findsOneWidget);
    expect(categoryText('html', l10n.table), findsOneWidget);
    expect(
      categoryText('html', l10n.syntaxReferenceHtmlFigures),
      findsOneWidget,
    );
    expect(
      categoryText('html', l10n.syntaxReferenceHtmlPreformatted),
      findsOneWidget,
    );
    expect(
      categoryText('html', l10n.syntaxReferenceHtmlDisclosure),
      findsOneWidget,
    );
    expect(
      categoryText('html', l10n.syntaxReferenceHtmlDescriptionLists),
      findsOneWidget,
    );
    expect(
      categoryText('html', l10n.syntaxReferenceHtmlFormattingTags),
      findsOneWidget,
    );
    expect(
      categoryText('html', l10n.syntaxReferenceHtmlInlineCodeTags),
      findsOneWidget,
    );
    expect(categoryText('html', l10n.link), findsOneWidget);
    expect(categoryText('html', l10n.inlineImage), findsOneWidget);
    expect(
      categoryText('html', l10n.syntaxReferenceHtmlNeutralInlineTags),
      findsOneWidget,
    );
    expect(categoryText('html', l10n.hardLineBreak), findsOneWidget);
    expect(categoryText('html', l10n.insertBlankLine), findsOneWidget);
    expect(topicNavigation('html', 1), findsOneWidget);
    expect(topicNavigation('html', 2), findsNothing);
    expect(find.textContaining('article, aside, div, section'), findsOneWidget);
    expect(find.textContaining('strong, em, b, i, u'), findsOneWidget);
    expect(find.textContaining('span, abbr, cite, q'), findsOneWidget);
    expect(
      find.text(l10n.syntaxReferenceMarkdownInsideHtmlDescription),
      findsWidgets,
    );
    expect(
      find.textContaining(l10n.syntaxReferenceBlockedContentDescription),
      findsOneWidget,
    );
    expect(
      find.textContaining(l10n.syntaxReferenceSourcePreservedDescription),
      findsOneWidget,
    );
    expect(find.text(l10n.syntaxReferenceSafeUrlsDescription), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('syntax-reference-dialog')), findsNothing);
  });

  testWidgets('Ctrl+Alt+M opens and Escape closes the syntax reference', (
    tester,
  ) async {
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [..._smokeAccentOverrides],
        child: const BusyMarkApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyM);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    expect(BusyMarkAppShortcuts.syntaxReference.label, 'Ctrl+Alt+M');
    expect(
      find.byKey(const ValueKey('syntax-reference-dialog')),
      findsOneWidget,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('syntax-reference-dialog')), findsNothing);
  });

  testWidgets('syntax reference remains usable in constrained RTL layout', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(560, 420);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final ar = AppLocalizationsAr();
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults().copyWith(localeTag: 'ar').toJson();

    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(settingsStore),
        ],
        child: const BusyMarkApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyM);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    final dialog = find.byKey(const ValueKey('syntax-reference-dialog'));
    expect(dialog, findsOneWidget);
    expect(Directionality.of(tester.element(dialog)), TextDirection.rtl);
    expect(find.text(ar.syntaxReference), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(
      find.byKey(const ValueKey('syntax-reference-category-selector')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(ar.syntaxReferenceCategoryMathematics).last);
    await tester.pumpAndSettle();
    expect(find.text(ar.syntaxReferenceMathematicsDescription), findsOneWidget);
    expect(
      find.byKey(const ValueKey('syntax-reference-topic-selector')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey('syntax-reference-topic-selector')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(ar.syntaxReferenceTexFence).last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.drag(
      find.byKey(const ValueKey('syntax-reference-category-mathematics')),
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('syntax-reference-category-selector')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
  });

  testWidgets(
    'ordinary preference failure stays visible until retry succeeds',
    (tester) async {
      final store = _MemorySettingsStore();
      await tester.pumpWidget(
        workspaceTestScope(
          overrides: [
            ..._smokeAccentOverrides,
            localSettingsStoreProvider.overrideWithValue(store),
          ],
          child: const BusyMarkApp(),
        ),
      );
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(BusyMarkApp)),
      );
      final settings = container.read(appSettingsControllerProvider.notifier);
      store.failSaves = true;
      await settings.setWordWrap(false);
      await tester.pumpAndSettle();
      expect(find.text(l10n.settingsSaveFailed), findsOneWidget);
      await tester.tap(find.text(l10n.shortcutRetry));
      await tester.pumpAndSettle();
      expect(find.text(l10n.settingsSaveFailed), findsOneWidget);
      store.failSaves = false;
      await tester.tap(find.text(l10n.shortcutRetry));
      await tester.pumpAndSettle();
      expect(find.text(l10n.settingsSaveFailed), findsNothing);
      expect(store.value['wordWrap'], isFalse);
    },
  );

  testWidgets(
    'shortcut Settings keeps persistence failure visible and retries the current assignment',
    (tester) async {
      final store = _MemorySettingsStore();
      await tester.pumpWidget(
        workspaceTestScope(
          overrides: [
            ..._smokeAccentOverrides,
            localSettingsStoreProvider.overrideWithValue(store),
          ],
          child: const BusyMarkApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      await _selectShortcutSettingsPage(tester);
      await _browseShortcutRow(tester, 'file.save');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('record-shortcut')));
      await tester.sendKeyEvent(LogicalKeyboardKey.f8);
      await tester.pump();
      final previous = Map<String, Object?>.of(store.value);
      store.failSaves = true;
      await tester.tap(find.byKey(const ValueKey('assign-shortcut')));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.byKey(const ValueKey('shortcut-feedback')), findsOneWidget);
      expect(find.text(l10n.shortcutSaveFailed), findsWidgets);
      expect(
        store.value,
        previous,
        reason: 'Failed publication leaves persisted preferences intact',
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(KeyboardShortcutsSettings)),
      );
      expect(
        container
            .read(busyMarkCommandRegistryProvider)['file.save']!
            .shortcut!
            .label,
        'F8',
      );
      expect(
        container.read(keymapControllerProvider),
        KeymapUpdateStatus.failed,
      );
      store.failSaves = false;
      await tester.tap(find.byKey(const ValueKey('assign-shortcut')));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(find.text(l10n.shortcutSaveFailed), findsNothing);
      expect(
        container.read(keymapControllerProvider),
        KeymapUpdateStatus.saved,
      );
      expect(
        AppSettings.fromJson(store.value).shortcutOverrides['file.save']!.key,
        LogicalKeyboardKey.f8,
      );
      expect(
        AppSettings.fromJson(store.value).autoSave,
        AppSettings.fromJson(previous).autoSave,
      );
    },
  );

  testWidgets('keyboard shortcuts tabs section title is localized', (
    tester,
  ) async {
    final fr = AppLocalizationsFr();
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults().copyWith(localeTag: 'fr').toJson();

    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(settingsStore),
        ],
        child: const BusyMarkApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(fr.mainMenu));
    await tester.pumpAndSettle();
    expect(find.text(fr.keyboardShortcuts), findsNothing);
    await tester.tap(find.text(fr.settings));
    await tester.pumpAndSettle();
    await _selectShortcutSettingsPage(tester);

    await _revealShortcutRow(tester, 'tabs.next');
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            w.properties.header == true &&
            w.child is Text &&
            (w.child as Text).data == fr.tabs,
      ),
      findsOneWidget,
    );
    expect(find.text('Tabs'), findsNothing);
    await _revealShortcutRow(tester, 'view.toggleSidebar');
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            w.properties.header == true &&
            w.child is Text &&
            (w.child as Text).data == fr.shortcutGroupSidebar,
      ),
      findsOneWidget,
    );
    expect(find.text('Sidebar'), findsNothing);
  });

  testWidgets('about dialog shows the BusyMark logo and description', (
    tester,
  ) async {
    final lockfile =
        loadYaml(File('pubspec.lock').readAsStringSync()) as YamlMap;
    final lockedLibraries = (lockfile['packages'] as YamlMap).entries.where(
      (entry) => (entry.key as String).startsWith('busystack_'),
    );
    expect(lockedLibraries, isNotEmpty);
    final expectedLibraries = [
      for (final library in lockedLibraries)
        (
          '${library.key} · v${(library.value as YamlMap)['version']}',
          'https://github.com/busystack/${library.key}',
        ),
    ];
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [..._smokeAccentOverrides],
        child: const BusyMarkApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(l10n.mainMenu));
    await tester.pumpAndSettle();
    await tester.runAsync(() => tester.tap(find.text(l10n.aboutBusyMark)));
    await _pumpUntilFound(tester, find.text(expectedLibraries.first.$1));
    await tester.pumpAndSettle();

    expect(find.text(l10n.appTitle), findsWidgets);
    expect(
      find.text(
        'Workspace for Markdown documents, Nextcloud Notes, and Writerside projects.',
      ),
      findsOneWidget,
    );
    expect(find.text(busyMarkAppVersion), findsOneWidget);
    expect(find.textContaining('Version'), findsNothing);
    final versionTag = find.byKey(const ValueKey('about-version-tag'));
    expect(versionTag, findsOneWidget);
    final versionTagTheme = Theme.of(tester.element(versionTag));
    final versionTagDecoration =
        tester.widget<DecoratedBox>(versionTag).decoration as BoxDecoration;
    expect(versionTagDecoration.color, versionTagTheme.colorScheme.primary);
    expect(
      tester.widget<Text>(find.text(busyMarkAppVersion)).style?.color,
      versionTagTheme.colorScheme.onPrimary,
    );
    expect(
      find.ancestor(
        of: find.text(busyMarkAppVersion),
        matching: find.byType(DecoratedBox),
      ),
      findsWidgets,
    );
    expect(find.text(l10n.aboutLicenseLabel), findsOneWidget);
    expect(find.text(l10n.aboutLicenseName), findsOneWidget);
    expect(find.text(l10n.aboutWebsite), findsOneWidget);
    expect(find.text('https://busystack.org'), findsOneWidget);
    expect(find.text(l10n.aboutSourceCode), findsOneWidget);
    final groups = tester
        .widgetList<BusyMarkGroupedList>(
          find.descendant(
            of: find.byType(BusyMarkInformationalDialog),
            matching: find.byType(BusyMarkGroupedList),
          ),
        )
        .toList();
    expect(groups.map((group) => group.title), [
      'App information',
      'Source Code',
    ]);
    expect(groups.every((group) => group.filled), isTrue);
    expect(
      groups.first.children.cast<BusyMarkActionRow>().map((row) => row.title),
      [l10n.aboutLicenseLabel, l10n.aboutWebsite],
    );
    final sourceRows = groups.last.children.cast<BusyMarkActionRow>();
    final appRow = sourceRows.first;
    expect(appRow.title, 'busymark · $busyMarkAppVersion');
    expect(appRow.subtitle, 'https://github.com/busystack/busymark');
    expect(
      sourceRows.skip(1).map((row) => (row.title, row.subtitle)),
      expectedLibraries,
    );
    expect(
      find.descendant(
        of: find.byWidget(appRow),
        matching: find.byIcon(BusyMarkGlyphs.code),
      ),
      findsOneWidget,
    );
    final logo = find.byType(SvgPicture);
    expect(logo, findsOneWidget);
    final logoSize = tester.getSize(logo);
    expect(logoSize.width, lessThanOrEqualTo(BusyMarkSizes.aboutLogoViewport));
    expect(logoSize.height, lessThanOrEqualTo(BusyMarkSizes.aboutLogoViewport));
  });
}
