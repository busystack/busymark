part of '../app_smoke_test.dart';

void _registerSettings(AppLocalizationsEn l10n) {
  testWidgets('settings screen opens', (tester) async {
    final l10n = AppLocalizationsEn();
    final settingsStore = _MemorySettingsStore();
    final nativeWindow = _FakeNativeWindowController();
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(settingsStore),
          nativeWindowControllerProvider.overrideWithValue(nativeWindow),
        ],
        child: const BusyMarkApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(l10n.mainMenu));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.settings));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('settings-page-selector')),
      findsOneWidget,
    );
    expect(find.text(l10n.appLanguage), findsOneWidget);
    expect(find.text(l10n.systemLanguage), findsWidgets);
    expect(find.byType(DropdownButton<String>), findsNothing);

    await tester.tap(find.byTooltip(l10n.appLanguage));
    await tester.pumpAndSettle();

    expect(find.text('Deutsch'), findsOneWidget);
    expect(find.text('Eesti'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
    expect(find.text('हिन्दी'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.text('Deutsch'), findsNothing);
    expect(find.text('Eesti'), findsNothing);
    expect(find.text('العربية'), findsNothing);
    expect(find.text('हिन्दी'), findsNothing);

    await tester.tap(find.byTooltip(l10n.appLanguage));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.systemLanguage).last);
    await tester.pumpAndSettle();

    expect(
      find.byType(BusyMarkPopupSelector<BusyMarkThemeModePreference>),
      findsOneWidget,
    );
    expect(
      find.byType(SegmentedButton<BusyMarkThemeModePreference>),
      findsNothing,
    );
    await tester.tap(find.byTooltip(l10n.theme));
    await tester.pumpAndSettle();

    expect(find.text(l10n.systemTheme), findsWidgets);
    expect(find.text(l10n.lightTheme), findsOneWidget);
    expect(find.text(l10n.darkTheme), findsOneWidget);
    await tester.tap(find.text(l10n.darkTheme));
    await tester.pumpAndSettle();

    expect(settingsStore.value['themeModePreference'], 'dark');

    await tester.tap(find.byKey(const ValueKey('settings-page-selector')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.editor));
    await tester.pumpAndSettle();

    Finder groupedSection(String title) => find.byWidgetPredicate(
      (widget) => widget is BusyMarkGroupedList && widget.title == title,
    );
    void expectControlInSection(String sectionTitle, String controlTitle) {
      expect(
        find.descendant(
          of: groupedSection(sectionTitle),
          matching: find.text(controlTitle),
        ),
        findsOneWidget,
      );
    }

    expect(
      tester
          .widgetList<BusyMarkGroupedList>(find.byType(BusyMarkGroupedList))
          .map((section) => section.title),
      [
        l10n.editor,
        l10n.settingsEditingButtonsSectionTitle,
        l10n.spelling,
        l10n.settingsDictionariesSectionTitle,
      ],
    );
    expectControlInSection(l10n.editor, l10n.autoSave);
    expectControlInSection(l10n.editor, l10n.editorFontSize);
    expectControlInSection(
      l10n.settingsEditingButtonsSectionTitle,
      l10n.editingButtonsPosition,
    );
    expectControlInSection(
      l10n.settingsEditingButtonsSectionTitle,
      l10n.editingButtonsDirection,
    );
    expectControlInSection(l10n.spelling, l10n.automaticSpelling);
    expectControlInSection(l10n.spelling, l10n.defaultSpellingLanguage);
    expectControlInSection(l10n.spelling, l10n.projectSpellingLanguage);
    expectControlInSection(
      l10n.settingsDictionariesSectionTitle,
      l10n.spellingDictionaries,
    );
    expectControlInSection(
      l10n.settingsDictionariesSectionTitle,
      l10n.personalSpellingDictionary,
    );
    expectControlInSection(
      l10n.settingsDictionariesSectionTitle,
      l10n.projectSpellingDictionary,
    );
    final dictionariesSection = tester.widget<BusyMarkGroupedList>(
      groupedSection(l10n.settingsDictionariesSectionTitle),
    );
    expect(dictionariesSection.children, hasLength(3));
    expect(find.text(l10n.importSpellingDictionary), findsNothing);
    expect(
      tester.widget<BusyMarkClamp>(find.byType(BusyMarkClamp)).scrollable,
      isTrue,
    );

    expect(
      find.byWidgetPredicate((widget) => widget is SegmentedButton),
      findsNothing,
    );
    expect(
      find.byType(BusyMarkPopupSelector<EditorToolbarPlacement>),
      findsOneWidget,
    );
    expect(
      find.byType(BusyMarkPopupSelector<EditorToolbarDirection>),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip(l10n.editingButtonsPosition));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.bottomRight));
    await tester.pumpAndSettle();

    expect(settingsStore.value['editorToolbarPlacement'], 'bottomRight');

    await tester.tap(find.byTooltip(l10n.editingButtonsDirection));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.vertical));
    await tester.pumpAndSettle();

    expect(settingsStore.value['editorToolbarDirection'], 'vertical');

    expect(find.text(l10n.autoSave), findsOneWidget);
    expect(find.text(l10n.autoSaveDescription), findsOneWidget);
    expect(find.text(l10n.wordWrapDescription), findsOneWidget);
    final autoSaveRow = find.byWidgetPredicate(
      (widget) => widget is BusyMarkSwitchRow && widget.title == l10n.autoSave,
    );
    expect(autoSaveRow, findsOneWidget);
    expect(
      tester.widget<BusyMarkSwitchRow>(autoSaveRow).value,
      AppSettings.defaults().autoSave,
    );

    await tester.tap(
      find.descendant(of: autoSaveRow, matching: find.byType(BusyMarkSwitch)),
    );
    await tester.pumpAndSettle();
    expect(settingsStore.value['autoSave'], isFalse);
    expect(tester.widget<BusyMarkSwitchRow>(autoSaveRow).value, isFalse);

    await tester.tap(find.text(l10n.autoSave));
    await tester.pumpAndSettle();
    expect(settingsStore.value['autoSave'], isTrue);
    expect(tester.widget<BusyMarkSwitchRow>(autoSaveRow).value, isTrue);

    expect(find.text(l10n.editor), findsWidgets);
    expect(
      tester
          .widget<LinuxPageFrame>(find.byType(LinuxPageFrame))
          .sidebarAvailable,
      isFalse,
    );
    expect(
      find.byKey(const ValueKey('settings-page-selector')),
      findsOneWidget,
    );
    expect(find.byType(BusyMarkGroupedList), findsNWidgets(4));
    expect(find.text(l10n.autoSave), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('settings-page-selector')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.validation));
    await tester.pumpAndSettle();

    expect(find.text(l10n.validateOnEdit), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('settings-page-selector')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.settingsHistory));
    await tester.pumpAndSettle();

    final historySection = find.byWidgetPredicate(
      (widget) =>
          widget is BusyMarkGroupedList && widget.title == l10n.settingsHistory,
    );
    expect(historySection, findsOneWidget);
    expect(
      find.descendant(
        of: historySection,
        matching: find.byType(BusyMarkComboRow<int>),
      ),
      findsNWidgets(3),
    );
    expect(
      find.descendant(
        of: historySection,
        matching: find.byType(DropdownButton<int>),
      ),
      findsNothing,
    );

    BusyMarkComboRow<int> historyRow(String title) =>
        tester.widget<BusyMarkComboRow<int>>(
          find.byWidgetPredicate(
            (widget) =>
                widget is BusyMarkComboRow<int> && widget.title == title,
          ),
        );
    expect(historyRow(l10n.settingsHistoryCheckpoint).values, [
      30,
      60,
      120,
      300,
      600,
    ]);
    expect(historyRow(l10n.settingsHistoryCheckpoint).selected, 60);
    expect(
      historyRow(l10n.settingsHistoryCheckpoint).labelFor(60),
      l10n.settingsSecondsValue(60),
    );
    expect(historyRow(l10n.settingsHistoryRetention).values, [7, 30, 90, 365]);
    expect(historyRow(l10n.settingsHistoryRetention).selected, 30);
    expect(
      historyRow(l10n.settingsHistoryRetention).labelFor(30),
      l10n.settingsDaysValue(30),
    );
    expect(historyRow(l10n.settingsHistoryStorage).values, [
      128,
      256,
      512,
      1024,
      2048,
      4096,
    ]);
    expect(historyRow(l10n.settingsHistoryStorage).selected, 512);
    expect(
      historyRow(l10n.settingsHistoryStorage).labelFor(512),
      l10n.settingsMebibytesValue(512),
    );

    await tester.tap(_findExcludedTooltip(l10n.settingsHistoryCheckpoint));
    await tester.pumpAndSettle();
    for (final choice in [30, 60, 120, 300, 600]) {
      expect(find.text(l10n.settingsSecondsValue(choice)), findsWidgets);
    }
    expect(find.byType(Radio<int>), findsNothing);
    expect(find.byType(RadioListTile<int>), findsNothing);
    await tester.tap(find.text(l10n.settingsSecondsValue(120)).last);
    await tester.pumpAndSettle();
    expect(settingsStore.value['localHistoryCheckpointSeconds'], 120);
    expect(historyRow(l10n.settingsHistoryCheckpoint).selected, 120);

    historyRow(l10n.settingsHistoryRetention).onSelected(90);
    await tester.pumpAndSettle();
    expect(settingsStore.value['localHistoryRetentionDays'], 90);
    expect(historyRow(l10n.settingsHistoryRetention).selected, 90);

    historyRow(l10n.settingsHistoryStorage).onSelected(1024);
    await tester.pumpAndSettle();
    expect(settingsStore.value['localHistoryMaximumStorageMiB'], 1024);
    expect(historyRow(l10n.settingsHistoryStorage).selected, 1024);

    Future<void> openExcludedPaths() async {
      final row = find.byWidgetPredicate(
        (widget) =>
            widget is BusyMarkActionRow &&
            widget.title == l10n.settingsHistoryExcludedPaths,
      );
      await tester.ensureVisible(row);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(BusyMarkDialogShell), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
    }

    await openExcludedPaths();
    final excludedEntry = find.byType(BusyMarkGroupedTextEntry);
    final excluded = tester.widget<BusyMarkGroupedTextEntry>(excludedEntry);
    expect(excluded.controller!.text, '');
    expect(excluded.maxLines, 12);
    expect(excluded.onSubmitted, isNull);
    await tester.enterText(excludedEntry, '/tmp/build');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.testTextInput.receiveAction(TextInputAction.newline);
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(text: '/tmp/build\n'),
    );
    await tester.pump();
    expect(find.byType(BusyMarkDialogShell), findsOneWidget);
    expect(excluded.controller!.text, contains('\n'));
    await tester.enterText(excludedEntry, '/tmp/build\r\n/tmp/cache');
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(settingsStore.value['localHistoryExcludedPaths'], [
      '/tmp/build',
      '/tmp/cache',
    ]);
    await openExcludedPaths();
    expect(
      tester.widget<BusyMarkGroupedTextEntry>(excludedEntry).controller!.text,
      '/tmp/build\n/tmp/cache',
    );
    await tester.enterText(excludedEntry, 'discard');
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(settingsStore.value['localHistoryExcludedPaths'], [
      '/tmp/build',
      '/tmp/cache',
    ]);

    await tester.ensureVisible(find.text(l10n.settingsLocalHistoryTitle));
    await tester.tap(find.text(l10n.settingsLocalHistoryTitle));
    await tester.pumpAndSettle();
    expect(settingsStore.value['localHistoryRecordingEnabled'], isFalse);
    expect(
      tester
          .widgetList<BusyMarkComboRow<int>>(
            find.descendant(
              of: historySection,
              matching: find.byType(BusyMarkComboRow<int>),
            ),
          )
          .every((row) => !row.enabled),
      isTrue,
    );

    final clearRecentRow = tester.widget<BusyMarkActionRow>(
      find.byWidgetPredicate(
        (widget) =>
            widget is BusyMarkActionRow &&
            widget.title == l10n.clearRecentWorkspaces,
      ),
    );
    expect(clearRecentRow.destructive, isTrue);
    expect(clearRecentRow.onTap, isNotNull);
    final clearRecentTitle = find.text(l10n.clearRecentWorkspaces);
    final clearRecentContext = tester.element(clearRecentTitle);
    expect(
      tester.widget<Text>(clearRecentTitle).style?.color,
      busyMarkDestructiveForeground(clearRecentContext),
    );
    expect(Theme.of(clearRecentContext).brightness, Brightness.dark);
    expect(
      busyMarkDestructiveForeground(clearRecentContext),
      isNot(Theme.of(clearRecentContext).colorScheme.error),
    );

    expect(
      find.text(l10n.settingsReopenWorkspaceOnStartupTitle),
      findsOneWidget,
    );
    expect(
      find.text(l10n.settingsReopenWorkspaceOnStartupDescription),
      findsOneWidget,
    );
    await tester.ensureVisible(
      find.text(l10n.settingsReopenWorkspaceOnStartupTitle),
    );
    await tester.tap(find.text(l10n.settingsReopenWorkspaceOnStartupTitle));
    await tester.pumpAndSettle();

    expect(settingsStore.value['reopenPreviousWorkspaceOnStartup'], isTrue);

    expect(
      find.text(l10n.settingsConfirmCloseWithUnsavedChangesTitle),
      findsOneWidget,
    );
    expect(
      find.text(l10n.settingsConfirmCloseWithUnsavedChangesDescription),
      findsOneWidget,
    );
    await tester.ensureVisible(
      find.text(l10n.settingsConfirmCloseWithUnsavedChangesTitle),
    );
    await tester.tap(
      find.text(l10n.settingsConfirmCloseWithUnsavedChangesTitle),
    );
    await tester.pumpAndSettle();

    expect(settingsStore.value['confirmCloseWithUnsavedChanges'], isFalse);

    await tester.tap(
      find.byTooltip('${l10n.back} (${BusyMarkAppShortcuts.back.label})'),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.createMarkdownFile), findsOneWidget);
  });

  testWidgets('settings uses the regular split sidebar at desktop width', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 760);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [..._smokeAccentOverrides],
        child: const BusyMarkApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(l10n.mainMenu));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.settings));
    await tester.pumpAndSettle();

    expect(find.byType(BusyMarkSidebarSurface), findsOneWidget);
    expect(find.byType(BusyMarkSidebarNavigation), findsOneWidget);
    expect(
      find.byType(BusyMarkSidebarNavigationTile),
      findsNWidgets(SettingsPage.values.length - 1),
    );
    expect(
      tester.getSize(find.byType(BusyMarkSidebarSurface)).width,
      BusyMarkSizes.sidebarWidth,
    );
    expect(find.byKey(const ValueKey('settings-page-selector')), findsNothing);

    final appearanceTile = tester.widget<BusyMarkSidebarNavigationTile>(
      find.byKey(const ValueKey('settings-navigation-appearance')),
    );
    final editorTile = tester.widget<BusyMarkSidebarNavigationTile>(
      find.byKey(const ValueKey('settings-navigation-editor')),
    );
    expect(appearanceTile.selected, isTrue);
    expect(editorTile.selected, isFalse);

    expect(
      tester
          .widget<LinuxPageFrame>(find.byType(LinuxPageFrame))
          .sidebarExpanded,
      isTrue,
    );
    expect(find.byTooltip(l10n.showSidebar), findsNothing);
    expect(find.byTooltip(l10n.hideSidebar), findsNothing);
    expect(find.text(l10n.appearance), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('settings-navigation-editor')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<BusyMarkSidebarNavigationTile>(
            find.byKey(const ValueKey('settings-navigation-editor')),
          )
          .selected,
      isTrue,
    );
    expect(
      tester
          .widgetList<BusyMarkGroupedList>(find.byType(BusyMarkGroupedList))
          .map((section) => section.title),
      [
        l10n.editor,
        l10n.settingsEditingButtonsSectionTitle,
        l10n.spelling,
        l10n.settingsDictionariesSectionTitle,
      ],
    );
    expect(find.text(l10n.autoSave), findsOneWidget);
    expect(
      tester
          .widget<LinuxPageFrame>(find.byType(LinuxPageFrame))
          .sidebarExpanded,
      isTrue,
    );
    expect(find.text(l10n.editor), findsWidgets);

    expect(find.text(l10n.spellingDictionaries), findsOneWidget);
    expect(find.byType(BusyMarkSidebarSurface), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-page-selector')), findsNothing);
    expect(find.byType(Scrollable), findsWidgets);
    expect(
      tester.widget<BusyMarkClamp>(find.byType(BusyMarkClamp)).scrollable,
      isTrue,
    );
    expect(
      tester
          .widget<LinuxPageFrame>(find.byType(LinuxPageFrame))
          .sidebarExpanded,
      isTrue,
    );
    expect(find.text(l10n.editor), findsWidgets);
    expect(
      tester
          .widget<BusyMarkSidebarNavigationTile>(
            find.byKey(const ValueKey('settings-navigation-editor')),
          )
          .selected,
      isTrue,
    );
    expect(
      tester
          .widget<LinuxPageFrame>(find.byType(LinuxPageFrame))
          .sidebarExpanded,
      isTrue,
    );
    expect(find.text(l10n.editor), findsWidgets);

    final dictionariesNavigation = find.byKey(
      const ValueKey('settings-spelling-dictionaries'),
    );
    await tester.ensureVisible(dictionariesNavigation);
    await tester.tap(dictionariesNavigation);
    await tester.pumpAndSettle();

    expect(find.byType(BusyMarkSidebarSurface), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-page-selector')), findsNothing);
    expect(
      tester
          .widget<BusyMarkSidebarNavigationTile>(
            find.byKey(const ValueKey('settings-navigation-editor')),
          )
          .selected,
      isTrue,
    );
    expect(find.text(l10n.spellingDictionaries), findsWidgets);
    expect(find.text(l10n.importSpellingDictionary), findsOneWidget);
    expect(find.text(l10n.spellingDictionaryProblems), findsNothing);

    await tester.tap(
      find.byTooltip('${l10n.back} (${BusyMarkAppShortcuts.back.label})'),
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.editor), findsWidgets);
    expect(find.text(l10n.autoSave), findsOneWidget);
  });
}
