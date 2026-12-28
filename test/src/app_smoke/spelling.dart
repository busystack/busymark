part of '../app_smoke_test.dart';

void _registerSpelling(AppLocalizationsEn l10n) {
  testWidgets(
    'Spelling Dictionaries page groups downloadable and custom data',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 900);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      late Directory temporary;
      late ({String bundle, String storage}) fixture;
      late SpellingSessionController spelling;
      await tester.runAsync(() async {
        temporary = await Directory.systemTemp.createTemp(
          'busymark-settings-dictionaries-',
        );
        fixture = await _createSettingsSpellingFixture(temporary);
        spelling = SpellingSessionController(
          bundledRoot: fixture.bundle,
          applicationSupportRoot: p.join(temporary.path, 'support'),
          dictionaryStorageRoot: fixture.storage,
          verifyDictionaryChecksums: false,
        );
        await spelling.prepareSettings(null);
      });
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(_MemorySettingsStore()),
          spellingSessionControllerProvider.overrideWith((ref) => spelling),
        ],
      );
      addTearDown(() async {
        container.dispose();
        if (await temporary.exists()) {
          await temporary.delete(recursive: true);
        }
      });
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const BusyMarkApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(l10n.mainMenu));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.settings));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('settings-page-selector')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.editor));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('settings-spelling-dictionaries')),
      );
      await tester.pumpAndSettle();

      final availableGroup = find.byWidgetPredicate(
        (widget) =>
            widget is BusyMarkGroupedList &&
            widget.title == l10n.availableSpellingDictionaries,
      );
      final customGroup = find.byWidgetPredicate(
        (widget) =>
            widget is BusyMarkGroupedList &&
            widget.title == l10n.customSpellingDictionaries,
      );
      final problemsGroup = find.byWidgetPredicate(
        (widget) =>
            widget is BusyMarkGroupedList &&
            widget.title == l10n.spellingDictionaryProblems,
      );
      expect(availableGroup, findsOneWidget);
      expect(customGroup, findsOneWidget);
      expect(problemsGroup, findsOneWidget);
      expect(
        find.byKey(const ValueKey('settings-page-selector')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('settings-page-selector')),
          matching: find.text(l10n.editor),
        ),
        findsOneWidget,
      );
      expect(
        container
            .read(appRouterProvider)
            .routerDelegate
            .currentConfiguration
            .uri
            .queryParameters['page'],
        'spellingDictionaries',
      );
      expect(find.byType(Scrollable), findsOneWidget);
      expect(
        tester.widget<BusyMarkClamp>(find.byType(BusyMarkClamp)).scrollable,
        isTrue,
      );
      expect(find.text(l10n.importSpellingDictionary), findsOneWidget);
      expect(find.text('Test English'), findsOneWidget);
      expect(find.text('Test French'), findsOneWidget);
      expect(find.text(l10n.spellingDictionaryInstalled), findsOneWidget);
      expect(find.textContaining('Not installed ·'), findsAtLeastNWidgets(1));
      expect(find.text('Local Test English'), findsOneWidget);
      expect(find.text('xx-Test'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Test English')).dy,
        lessThan(tester.getTopLeft(find.text('Test French')).dy),
      );
      expect(
        tester.getTopLeft(find.text('Test French')).dy,
        lessThan(
          tester.getTopLeft(find.text(l10n.importSpellingDictionary)).dy,
        ),
      );
      expect(
        tester.getTopLeft(find.text(l10n.importSpellingDictionary)).dy,
        lessThan(tester.getTopLeft(find.text('Local Test English')).dy),
      );
      expect(
        tester.getTopLeft(find.text('Local Test English')).dy,
        lessThan(tester.getTopLeft(find.text('xx-Test')).dy),
      );
      for (final resourceTitle in ['Test English', 'Test French']) {
        final row = find.byWidgetPredicate(
          (widget) =>
              widget is BusyMarkActionRow && widget.title == resourceTitle,
        );
        expect(
          find.descendant(
            of: row,
            matching: find.byType(BusyMarkCompactIconButton),
          ),
          findsOneWidget,
        );
        final actionRow = tester.widget<BusyMarkActionRow>(row);
        expect(actionRow.onTap, isNull);
        expect(actionRow.destructive, isFalse);
      }

      final importRow = tester.widget<BusyMarkActionRow>(
        find.byKey(const ValueKey('import-spelling-dictionary')),
      );
      expect(importRow.onTap, isNotNull);
      final importedRow = tester.widget<BusyMarkActionRow>(
        find.byWidgetPredicate(
          (widget) =>
              widget is BusyMarkActionRow &&
              widget.title == 'Local Test English',
        ),
      );
      expect(importedRow.destructive, isFalse);
      expect(importedRow.onTap, isNull);
      final importedRemove = importedRow.trailing! as BusyMarkCompactIconButton;
      expect(importedRemove.onPressed, isNotNull);
      expect(
        importedRemove.foregroundColor,
        Theme.of(tester.element(customGroup)).colorScheme.error,
      );
      final invalidRow = tester.widget<BusyMarkActionRow>(
        find.byWidgetPredicate(
          (widget) => widget is BusyMarkActionRow && widget.title == 'xx-Test',
        ),
      );
      expect(invalidRow.destructive, isFalse);
      expect(invalidRow.onTap, isNull);
      final invalidRemove = invalidRow.trailing! as BusyMarkCompactIconButton;
      expect(invalidRemove.onPressed, isNotNull);
      expect(
        invalidRemove.foregroundColor,
        Theme.of(tester.element(problemsGroup)).colorScheme.error,
      );

      await tester.ensureVisible(find.text('Local Test English'));
      await tester.tap(find.text('Local Test English'));
      await tester.pumpAndSettle();
      expect(
        spelling.catalog?.installations.any(
          (entry) => entry.id == 'local-Test' && entry.imported,
        ),
        isTrue,
      );
    },
  );

  testWidgets('dictionary import continues real I/O without another frame', (
    tester,
  ) async {
    var gateNextCatalog = false;
    final catalogEntered = Completer<void>();
    final releaseCatalog = Completer<void>();
    var catalogResumed = false;
    final harness = await _pumpSettingsSpellingHarness(
      tester,
      settingsStore: _MemorySettingsStore(),
      downloadFile: _copySettingsDictionaryDownload,
      catalogLoader:
          ({
            required bundledRoot,
            required downloadedRoot,
            required importedRoot,
            required verifyChecksums,
          }) async {
            if (gateNextCatalog && !catalogEntered.isCompleted) {
              catalogEntered.complete();
              await releaseCatalog.future;
              // Model a cooperative retry/yield in a real-I/O provider.
              await Future<void>.delayed(Duration.zero);
              catalogResumed = true;
            }
            return SpellingDictionaryCatalog.load(
              bundledRoot: bundledRoot,
              downloadedRoot: downloadedRoot,
              importedRoot: importedRoot,
              verifyChecksums: verifyChecksums,
            );
          },
    );
    addTearDown(harness.dispose);
    const channel = MethodChannel('plugins.flutter.io/file_selector');
    final fixtures = p.join(
      Directory.current.path,
      'packages',
      'busymark_spellcheck_native',
      'test',
      'fixtures',
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (_) async => [p.join(fixtures, 'test.aff'), p.join(fixtures, 'test.dic')],
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    await _openImportDictionaryPrompt(tester);
    gateNextCatalog = true;
    await tester.enterText(find.byType(TextFormField), ' en-GB ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    // Keep the original import assertion's fifteen-second wall budget, including
    // the controlled scheduling check. There is no additional allowance.
    final deadline = DateTime.now().add(const Duration(seconds: 15));
    await _pumpUntilCondition(
      tester,
      () => catalogEntered.isCompleted,
      timeout: deadline.difference(DateTime.now()),
    );
    var resumedWithoutFrame = false;
    await tester.runAsync(() async {
      releaseCatalog.complete();
      // Drain real microtask and zero-timer turns without a fake frame.
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      resumedWithoutFrame = catalogResumed;
    });
    await _pumpUntilCondition(
      tester,
      () => harness.spelling.catalog?.installedById('en-GB') != null,
      timeout: deadline.difference(DateTime.now()),
    );
    expect(find.byType(BusyMarkDialogShell), findsNothing);
    expect(harness.spelling.catalog?.installedById('en-GB'), isNotNull);
    expect(
      resumedWithoutFrame,
      isTrue,
      reason: 'The real-I/O continuation must not require a fake widget frame.',
    );
  });

  testWidgets(
    'import dictionary prompt uses native controls and submits a trimmed ID',
    (tester) async {
      final harness = await _pumpSettingsSpellingHarness(
        tester,
        settingsStore: _MemorySettingsStore(),
        downloadFile: _copySettingsDictionaryDownload,
      );
      addTearDown(harness.dispose);
      const fileSelectorChannel = MethodChannel(
        'plugins.flutter.io/file_selector',
      );
      final dictionaryFixture = p.join(
        Directory.current.path,
        'packages',
        'busymark_spellcheck_native',
        'test',
        'fixtures',
      );
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        fileSelectorChannel,
        (call) async {
          expect(call.method, 'openFile');
          expect((call.arguments as Map<Object?, Object?>)['multiple'], isTrue);
          return <String>[
            p.join(dictionaryFixture, 'test.aff'),
            p.join(dictionaryFixture, 'test.dic'),
          ];
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          fileSelectorChannel,
          null,
        ),
      );

      await _openImportDictionaryPrompt(tester);

      final dialog = find.byType(BusyMarkDialogShell);
      expect(dialog, findsOneWidget);
      final shell = tester.widget<BusyMarkDialogShell>(dialog);
      expect(shell.title, l10n.importSpellingDictionary);
      expect(shell.closable, isFalse);
      final entryFinder = find.descendant(
        of: dialog,
        matching: find.byType(BusyMarkFloatingTextEntry),
      );
      expect(entryFinder, findsOneWidget);
      final entry = tester.widget<BusyMarkFloatingTextEntry>(entryFinder);
      expect(entry.label, l10n.language);
      expect(entry.hintText, 'en-US');
      expect(entry.autofocus, isTrue);
      expect(entry.textInputAction, TextInputAction.done);
      expect(entry.minLines, 1);
      expect(entry.maxLines, 1);
      final actions = tester
          .widgetList<BusyMarkDialogButton>(
            find.descendant(
              of: dialog,
              matching: find.byType(BusyMarkDialogButton),
            ),
          )
          .toList(growable: false);
      expect(actions, hasLength(2));
      expect(actions.map((action) => action.label), [l10n.cancel, l10n.save]);
      expect(actions.first.suggested, isFalse);
      expect(actions.last.suggested, isTrue);
      expect(find.byType(AlertDialog), findsNothing);

      await tester.enterText(find.byType(TextFormField), '   ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await _pumpSettingsUi(tester);
      expect(dialog, findsOneWidget);

      await tester.enterText(find.byType(TextFormField), ' en-GB ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump(kThemeAnimationDuration);
      await _pumpUntilCondition(
        tester,
        () => harness.spelling.catalog?.installedById('en-GB') != null,
        timeout: const Duration(seconds: 15),
        diagnostics: () {
          final imported = Directory(
            p.join(
              harness.temporary.path,
              'dictionary-storage',
              'imported',
              'en-GB',
            ),
          );
          return 'imported directory=${imported.existsSync()}, '
              'installed=${harness.spelling.catalog?.installedById('en-GB')}, '
              'invalid=${harness.spelling.catalog?.invalidInstallations}, '
              'dialog visible=${dialog.evaluate().isNotEmpty}';
        },
      );

      expect(dialog, findsNothing);
      expect(harness.spelling.catalog?.installedById('en-GB'), isNotNull);
    },
  );

  testWidgets('import dictionary prompt cancels and saves without redesign', (
    tester,
  ) async {
    final harness = await _pumpSettingsSpellingHarness(
      tester,
      settingsStore: _MemorySettingsStore(),
      downloadFile: _copySettingsDictionaryDownload,
    );
    addTearDown(harness.dispose);
    const fileSelectorChannel = MethodChannel(
      'plugins.flutter.io/file_selector',
    );
    final dictionaryFixture = p.join(
      Directory.current.path,
      'packages',
      'busymark_spellcheck_native',
      'test',
      'fixtures',
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      fileSelectorChannel,
      (call) async => <String>[
        p.join(dictionaryFixture, 'test.aff'),
        p.join(dictionaryFixture, 'test.dic'),
      ],
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        fileSelectorChannel,
        null,
      ),
    );

    await _openImportDictionaryPrompt(tester);
    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is BusyMarkDialogButton && widget.label == l10n.cancel,
      ),
    );
    await _pumpSettingsUi(tester);

    expect(find.byType(BusyMarkDialogShell), findsNothing);
    expect(harness.spelling.catalog?.installedById('en-GB'), isNull);

    await tester.tap(find.byKey(const ValueKey('import-spelling-dictionary')));
    await _pumpUntilFound(tester, find.byType(BusyMarkDialogShell));
    await tester.enterText(find.byType(TextFormField), ' en-GB ');
    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is BusyMarkDialogButton && widget.label == l10n.save,
      ),
    );
    await tester.pump(kThemeAnimationDuration);
    await _pumpUntilCondition(
      tester,
      () => harness.spelling.catalog?.installedById('en-GB') != null,
      timeout: const Duration(seconds: 15),
      diagnostics: () {
        final imported = Directory(
          p.join(
            harness.temporary.path,
            'dictionary-storage',
            'imported',
            'en-GB',
          ),
        );
        return 'imported directory=${imported.existsSync()}, '
            'catalog unavailable=${harness.spelling.catalog == null}, '
            'installed=${harness.spelling.catalog?.installedById('en-GB')}';
      },
    );

    expect(find.byType(BusyMarkDialogShell), findsNothing);
    expect(harness.spelling.catalog?.installedById('en-GB'), isNotNull);
  });

  testWidgets(
    'cancelling a default-language install keeps the previous selection',
    (tester) async {
      var downloadCount = 0;
      final settingsStore = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(defaultSpellingLanguage: 'en-Test')
            .toJson();
      final harness = await _pumpSettingsSpellingHarness(
        tester,
        settingsStore: settingsStore,
        downloadFile:
            ({
              required source,
              required destination,
              required expectedBytes,
              required cancellation,
              required onProgress,
            }) async {
              downloadCount += 1;
              await _copySettingsDictionaryDownload(
                source: source,
                destination: destination,
                expectedBytes: expectedBytes,
                cancellation: cancellation,
                onProgress: onProgress,
              );
            },
      );
      addTearDown(harness.dispose);

      await _selectSpellingLanguage(
        tester,
        selectorTooltip: l10n.defaultSpellingLanguage,
        languageLabel: 'Test French',
      );

      expect(find.text(l10n.spellingDictionaryNotInstalled), findsOneWidget);
      expect(find.byType(BusyMarkDialogShell), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      expect(settingsStore.value['defaultSpellingLanguage'], 'en-Test');
      await tester.tap(find.text(l10n.cancel));
      await _pumpSettingsUi(tester);

      expect(settingsStore.value['defaultSpellingLanguage'], 'en-Test');
      expect(
        _spellingLanguageSelector(tester, l10n.defaultSpellingLanguage).label,
        'Test English',
      );
      expect(downloadCount, 0);
    },
  );

  testWidgets('settings readiness advances UI timers after real I/O', (
    tester,
  ) async {
    var ioReady = false;
    var uiReady = false;
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1));
      ioReady = true;
    });
    Timer(const Duration(milliseconds: 75), () => uiReady = true);
    await _pumpUntilCondition(
      tester,
      () => ioReady && uiReady,
      timeout: const Duration(seconds: 1),
    );
  });

  testWidgets(
    'default language persists only after dictionary installation succeeds',
    (tester) async {
      var downloadCount = 0;
      final allowDownload = Completer<void>();
      final settingsStore = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(defaultSpellingLanguage: 'en-Test')
            .toJson();
      final harness = await _pumpSettingsSpellingHarness(
        tester,
        settingsStore: settingsStore,
        downloadFile:
            ({
              required source,
              required destination,
              required expectedBytes,
              required cancellation,
              required onProgress,
            }) async {
              downloadCount += 1;
              await allowDownload.future;
              await _copySettingsDictionaryDownload(
                source: source,
                destination: destination,
                expectedBytes: expectedBytes,
                cancellation: cancellation,
                onProgress: onProgress,
              );
            },
      );
      addTearDown(harness.dispose);

      await _selectSpellingLanguage(
        tester,
        selectorTooltip: l10n.defaultSpellingLanguage,
        languageLabel: 'Test French',
      );
      await tester.tap(find.text(l10n.installSpellingDictionary));
      await _pumpUntilCondition(tester, () => downloadCount > 0);

      expect(settingsStore.value['defaultSpellingLanguage'], 'en-Test');
      expect(
        _spellingLanguageSelector(tester, l10n.defaultSpellingLanguage).label,
        'Test English',
      );

      allowDownload.complete();
      await _pumpUntilCondition(
        tester,
        () => settingsStore.value['defaultSpellingLanguage'] == 'fr-Test',
        timeout: const Duration(seconds: 15),
        diagnostics: () =>
            'downloads=$downloadCount, '
            'installed=${harness.spelling.catalog?.installedById('fr-Test')}, '
            'catalog unavailable=${harness.spelling.catalog == null}, '
            'phase=${harness.spelling.dictionaryInstallStatus?.phase}, '
            'install error=${harness.spelling.dictionaryInstallStatus?.error}, '
            'invalid=${harness.spelling.catalog?.invalidInstallations}, '
            'persisted=${settingsStore.value['defaultSpellingLanguage']}',
      );

      expect(harness.spelling.catalog?.installedById('fr-Test'), isNotNull);
      expect(settingsStore.value['defaultSpellingLanguage'], 'fr-Test');
      expect(
        _spellingLanguageSelector(tester, l10n.defaultSpellingLanguage).label,
        'Test French',
      );
      expect(downloadCount, 2);
    },
  );

  testWidgets('failed dictionary install keeps the default language', (
    tester,
  ) async {
    var downloadCount = 0;
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(defaultSpellingLanguage: 'en-Test')
          .toJson();
    final harness = await _pumpSettingsSpellingHarness(
      tester,
      settingsStore: settingsStore,
      downloadFile:
          ({
            required source,
            required destination,
            required expectedBytes,
            required cancellation,
            required onProgress,
          }) async {
            downloadCount += 1;
            throw const SocketException('test dictionary download failure');
          },
    );
    addTearDown(harness.dispose);

    await _selectSpellingLanguage(
      tester,
      selectorTooltip: l10n.defaultSpellingLanguage,
      languageLabel: 'Test French',
    );
    await tester.tap(find.text(l10n.installSpellingDictionary));
    await _pumpUntilCondition(
      tester,
      () =>
          harness.spelling.dictionaryInstallStatus?.phase ==
          SpellingDictionaryInstallPhase.failed,
    );

    expect(downloadCount, 1);
    expect(settingsStore.value['defaultSpellingLanguage'], 'en-Test');
    expect(
      _spellingLanguageSelector(tester, l10n.defaultSpellingLanguage).label,
      'Test English',
    );
    expect(find.text(l10n.commandUnavailableInContext), findsOneWidget);
  });

  testWidgets(
    'cancelling a project-language install keeps the previous selection',
    (tester) async {
      var downloadCount = 0;
      final harness = await _pumpSettingsSpellingHarness(
        tester,
        settingsStore: _MemorySettingsStore(),
        projectLanguage: 'en-Test',
        downloadFile:
            ({
              required source,
              required destination,
              required expectedBytes,
              required cancellation,
              required onProgress,
            }) async {
              downloadCount += 1;
              await _copySettingsDictionaryDownload(
                source: source,
                destination: destination,
                expectedBytes: expectedBytes,
                cancellation: cancellation,
                onProgress: onProgress,
              );
            },
      );
      addTearDown(harness.dispose);

      await _selectSpellingLanguage(
        tester,
        selectorTooltip: l10n.projectSpellingLanguage,
        languageLabel: 'Test French',
      );

      expect(find.text(l10n.spellingDictionaryNotInstalled), findsOneWidget);
      expect(harness.spelling.projectWords.projectLanguage, 'en-Test');
      await tester.tap(find.text(l10n.cancel));
      await _pumpSettingsUi(tester);

      expect(harness.spelling.projectWords.projectLanguage, 'en-Test');
      expect(
        _spellingLanguageSelector(tester, l10n.projectSpellingLanguage).label,
        'Test English',
      );
      expect(downloadCount, 0);
      final persistedSource = await tester.runAsync(
        () => File(harness.projectSpellingPath!).readAsString(),
      );
      final persisted = jsonDecode(persistedSource!);
      expect((persisted as Map<String, Object?>)['projectLanguage'], 'en-Test');
    },
  );
}
