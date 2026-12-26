part of '../app_smoke_test.dart';

void _registerStartupAndCommands(AppLocalizationsEn l10n) {
  testWidgets('app wires generated localization delegates and locales', (
    tester,
  ) async {
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [..._smokeAccentOverrides],
        child: const BusyMarkApp(),
      ),
    );
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.localizationsDelegates, contains(AppLocalizations.delegate));
    expect(app.supportedLocales, AppLocalizations.supportedLocales);
    expect(app.supportedLocales, contains(const Locale('de')));
    expect(app.supportedLocales, contains(const Locale('et')));
    expect(app.supportedLocales, contains(const Locale('it')));
    expect(app.supportedLocales, contains(const Locale('nb')));
    expect(app.supportedLocales, isNot(contains(const Locale('no'))));
    expect(app.supportedLocales, contains(const Locale('fr')));
    expect(app.supportedLocales, contains(const Locale('ru')));
    expect(app.supportedLocales, contains(const Locale('uk')));
    expect(app.supportedLocales, contains(const Locale('pl')));
    expect(app.supportedLocales, contains(const Locale('es')));
    expect(
      app.supportedLocales,
      contains(Locale.fromSubtags(languageCode: 'pt', countryCode: 'BR')),
    );
    expect(app.supportedLocales, contains(const Locale('ar')));
    expect(app.supportedLocales, contains(const Locale('fa')));
    expect(app.supportedLocales, contains(const Locale('hi')));
    expect(app.supportedLocales, contains(const Locale('id')));
    expect(app.supportedLocales, contains(const Locale('ja')));
    expect(app.supportedLocales, contains(const Locale('ko')));
    expect(app.supportedLocales, contains(const Locale('nl')));
    expect(app.supportedLocales, contains(const Locale('tr')));
    expect(app.supportedLocales, contains(const Locale('vi')));
    expect(
      app.supportedLocales,
      contains(const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN')),
    );
    expect(app.onGenerateTitle, isNotNull);
    expect(find.text(l10n.appTitle), findsWidgets);
  });

  testWidgets('app boots to BusyMark welcome screen without login UI', (
    tester,
  ) async {
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [..._smokeAccentOverrides],
        child: const BusyMarkApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.appTitle), findsWidgets);
    expect(find.text(l10n.createMarkdownFile), findsOneWidget);
    expect(find.text(l10n.createWritersideProject), findsOneWidget);
    expect(find.text(l10n.openMarkdownFile), findsOneWidget);
    expect(find.text(l10n.markdownFolderOrWritersideProject), findsOneWidget);
    expect(find.text(l10n.browseNotes), findsOneWidget);
    expect(find.text(l10n.newNextcloudNote), findsOneWidget);
    expect(
      tester.getTopLeft(find.text(l10n.markdownFolderOrWritersideProject)).dy,
      lessThan(tester.getTopLeft(find.text(l10n.browseNotes)).dy),
    );
    expect(find.text('File or folder path'), findsNothing);
    expect(find.textContaining('sign in'), findsNothing);
    expect(
      find.byTooltip(
        '${l10n.hideSidebar} (${BusyMarkAppShortcuts.toggleSidebar.label})',
      ),
      findsOneWidget,
    );
    await _expectNeutralSidebarToggle(
      tester,
      '${l10n.hideSidebar} (${BusyMarkAppShortcuts.toggleSidebar.label})',
      selected: true,
    );
    _expectHeaderGeometry(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.f9);
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.byTooltip(
        '${l10n.showSidebar} (${BusyMarkAppShortcuts.toggleSidebar.label})',
      ),
      findsOneWidget,
    );
    await _expectNeutralSidebarToggle(
      tester,
      '${l10n.showSidebar} (${BusyMarkAppShortcuts.toggleSidebar.label})',
      selected: false,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.f9);
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.byTooltip(
        '${l10n.hideSidebar} (${BusyMarkAppShortcuts.toggleSidebar.label})',
      ),
      findsOneWidget,
    );
    await _expectNeutralSidebarToggle(
      tester,
      '${l10n.hideSidebar} (${BusyMarkAppShortcuts.toggleSidebar.label})',
      selected: true,
    );
  });

  testWidgets('recovery warning retries the current draft without saving it', (
    tester,
  ) async {
    final recovery = _WindowCloseRecoveryStore();
    final session = await _pumpSearchRegression(tester, {
      'a.md': 'original',
    }, recoveryStore: recovery);
    final controller = session.container.read(
      workspaceControllerProvider.notifier,
    );
    await controller.flushPersistence();
    recovery.failWrites = true;
    controller.updateActiveText('first edit');
    await tester.pumpAndSettle();
    expect(find.text(l10n.workspaceRecoveryWriteFailed), findsOneWidget);
    controller.updateActiveText('latest edit');
    await tester.pumpAndSettle();
    recovery.failWrites = false;
    await tester.tap(find.text(l10n.workspaceRecoveryRetry));
    await tester.pumpAndSettle();
    expect(find.text(l10n.workspaceRecoveryWriteFailed), findsNothing);
    expect(recovery.value.entries.single.text, 'latest edit');
    expect(session.container.read(workspaceControllerProvider).isDirty, isTrue);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  for (final readErrors in [0, 1]) {
    testWidgets(
      'recovery shows one actionable notice and preserves damage warnings ($readErrors)',
      (tester) async {
        final recoveryStore = MemoryDocumentRecoveryStore()
          ..value = RecoverySnapshot(
            cleanShutdown: false,
            readErrors: readErrors,
            entries: [
              DocumentRecoveryEntry.fromBuffer(
                DocumentBuffer.untitled(
                  id: 'recovered-draft',
                  name: 'Recovered draft',
                  text: '# Recovered draft\n',
                ),
                workspacePath: null,
              ),
            ],
          );
        final container = workspaceTestContainer(
          overrides: [
            ..._smokeAccentOverrides,
            localSettingsStoreProvider.overrideWithValue(
              _MemorySettingsStore(),
            ),
            localHistoryStoreProvider.overrideWithValue(
              MemoryLocalHistoryStore(),
            ),
            documentSessionStoreProvider.overrideWithValue(
              MemoryDocumentSessionStore(),
            ),
            documentRecoveryStoreProvider.overrideWithValue(recoveryStore),
            startupPathProvider.overrideWithValue(null),
          ],
        );
        addTearDown(container.dispose);
        await tester.runAsync(() async {
          await container
              .read(appSettingsControllerProvider.notifier)
              .waitUntilLoaded();
          expect(
            await container
                .read(workspaceControllerProvider.notifier)
                .restorePreviousSession(),
            isTrue,
          );
        });
        container.read(appRouterProvider).go('/workspace');
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const BusyMarkApp(),
          ),
        );
        await tester.pumpAndSettle();

        final buffer = container
            .read(workspaceControllerProvider)
            .activeBuffer!;
        expect(buffer.recovered, isTrue);
        expect(buffer.text, '# Recovered draft\n');
        expect(find.text(l10n.workspaceRecoveryRestored(1)), findsNothing);
        final review = find.text(
          l10n.recoveredDocumentReview(buffer.displayName),
        );
        expect(review, findsOneWidget);
        final actions = find
            .ancestor(of: review, matching: find.byType(Row))
            .first;
        for (final label in [l10n.save, l10n.saveAs, l10n.discard]) {
          final button = find.ancestor(
            of: find.descendant(of: actions, matching: find.text(label)),
            matching: find.byWidgetPredicate(
              (widget) => widget is ButtonStyleButton,
            ),
          );
          expect(button, findsOneWidget);
          expect(tester.widget<ButtonStyleButton>(button).onPressed, isNotNull);
        }
        expect(
          find.text(l10n.workspaceRecoveryDamaged(1)),
          readErrors > 0 ? findsOneWidget : findsNothing,
        );
      },
    );
  }

  for (final closeTabFirst in [false, true]) {
    testWidgets(
      'Welcome creates a fresh Markdown workspace after leaving basic.md (close tab: $closeTabFirst)',
      (tester) async {
        final container = workspaceTestContainer(
          overrides: [
            ..._smokeAccentOverrides,
            localSettingsStoreProvider.overrideWithValue(
              _MemorySettingsStore(),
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
        await tester.pumpAndSettle();
        final controller = container.read(workspaceControllerProvider.notifier);
        await tester.pump();
        await tester.runAsync(
          () => controller.openPath('test/fixtures/markdown/basic.md'),
        );
        container.read(appRouterProvider).go('/workspace');
        await tester.pumpAndSettle();
        final oldId = container
            .read(workspaceControllerProvider)
            .activeBufferId!;
        if (closeTabFirst) {
          await tester.runAsync(() => controller.closeDocumentBuffer(oldId));
          await tester.pumpAndSettle();
        }
        await tester.tap(
          find.byTooltip('${l10n.home} (${BusyMarkAppShortcuts.home.label})'),
        );
        await tester.pumpAndSettle();
        expect(find.text(l10n.createMarkdownFile), findsOneWidget);
        await tester.tap(find.text(l10n.createMarkdownFile));
        await pumpUntil(tester, () {
          final state = container.read(workspaceControllerProvider);
          return state.documentBuffers.length == 1 &&
              state.activeBuffer?.filePath == null &&
              state.activeBufferId != oldId &&
              !state.isLoading;
        }, operation: 'Fresh Markdown workspace from Welcome');
        await tester.pumpAndSettle();
        final state = container.read(workspaceControllerProvider);
        expect(state.documentBuffers, hasLength(1));
        expect(state.activeBuffer!.filePath, isNull);
        expect(state.activeBufferId, isNot(oldId));
        expect(state.workspace!.kind, WorkspaceKind.untitledMarkdown);
        expect(state.workspace!.openFilePaths, isEmpty);
      },
    );
  }

  testWidgets('main menu and F11 toggle full-screen mode', (tester) async {
    final nativeWindow = _FakeNativeWindowController();
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [
          ..._smokeAccentOverrides,
          nativeWindowControllerProvider.overrideWithValue(nativeWindow),
        ],
        child: const BusyMarkApp(),
      ),
    );
    await tester.pumpAndSettle();

    Finder fullScreenMenuItem() => find.byWidgetPredicate(
      (widget) =>
          widget is BusyMarkPopupMenuItem<Object?> &&
          widget.label == l10n.fullScreen,
    );

    await tester.tap(find.byTooltip(l10n.mainMenu));
    await tester.pumpAndSettle();
    expect(find.text(l10n.fullScreen), findsOneWidget);
    expect(find.text(BusyMarkAppShortcuts.fullScreen.label), findsOneWidget);
    final exportMenuItem = find.byWidgetPredicate(
      (widget) =>
          widget is BusyMarkPopupMenuItem<Object?> &&
          widget.label == l10n.export,
    );
    expect(exportMenuItem, findsOneWidget);
    expect(
      tester.widget<BusyMarkPopupMenuItem<Object?>>(exportMenuItem).enabled,
      isFalse,
    );
    expect(find.text(BusyMarkAppShortcuts.export.label), findsOneWidget);
    for (final label in [l10n.save, l10n.saveAsEllipsis]) {
      final item = tester.widget<BusyMarkPopupMenuItem<Object?>>(
        find.byWidgetPredicate(
          (widget) =>
              widget is BusyMarkPopupMenuItem<Object?> && widget.label == label,
        ),
      );
      expect(item.enabled, isFalse);
    }
    for (final documentCommand in <String>{
      l10n.clipboardHistory,
      l10n.localHistory,
      l10n.findLocalHistoryEllipsis,
    }) {
      expect(find.text(documentCommand), findsNothing);
    }
    expect(
      tester
          .widget<BusyMarkPopupMenuItem<Object?>>(fullScreenMenuItem())
          .checked,
      isFalse,
    );

    await tester.tap(find.text(l10n.fullScreen));
    await tester.pumpAndSettle();
    expect(nativeWindow.fullScreenValues, [true]);

    await tester.tap(find.byTooltip(l10n.mainMenu));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<BusyMarkPopupMenuItem<Object?>>(fullScreenMenuItem())
          .checked,
      isTrue,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.f11);
    await tester.pumpAndSettle();
    expect(nativeWindow.fullScreenValues, [true, false]);
  });

  testWidgets('Alt+Left activates the header Back command', (tester) async {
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
    expect(
      find.byTooltip('${l10n.back} (${BusyMarkAppShortcuts.back.label})'),
      findsOneWidget,
    );
    final backButton = tester.widget<BusyMarkLinuxHeaderIconButton>(
      find.byWidgetPredicate(
        (widget) =>
            widget is BusyMarkLinuxHeaderIconButton &&
            widget.tooltip == l10n.back,
      ),
    );
    expect(backButton.nativeIcon, BusyMarkLinuxHeaderIcon.back);
    expect(backButton.icon, BusyMarkGlyphs.headerBackFor(TextDirection.ltr));
    _expectHeaderGeometry(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await tester.pumpAndSettle();

    expect(find.text(l10n.createMarkdownFile), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-page-selector')), findsNothing);
  });

  testWidgets('Home and Settings Back have distinct customizable routes', (
    tester,
  ) async {
    final fixture = Directory.systemTemp.createTempSync('busymark-home-');
    addTearDown(() => fixture.deleteSync(recursive: true));
    final file = File(p.join(fixture.path, 'original.md'))
      ..writeAsStringSync('# Original');
    final settings = _MemorySettingsStore()
      ..value = AppSettings.defaults().copyWith(autoSave: false).toJson();
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        startupPathProvider.overrideWithValue(file.path),
        localSettingsStoreProvider.overrideWithValue(settings),
        localHistoryStoreProvider.overrideWithValue(MemoryLocalHistoryStore()),
        documentSessionStoreProvider.overrideWithValue(
          MemoryDocumentSessionStore(),
        ),
        documentRecoveryStoreProvider.overrideWithValue(
          MemoryDocumentRecoveryStore(),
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
    final router = container.read(appRouterProvider);
    final controller = container.read(workspaceControllerProvider.notifier);
    String path() => router.routeInformationProvider.value.uri.path;
    Finder home() => find.byKey(const ValueKey('workspace-home'));
    Finder back() => find.byWidgetPredicate(
      (widget) =>
          widget is BusyMarkLinuxHeaderIconButton &&
          widget.tooltip == l10n.back,
    );
    Future<void> alt(LogicalKeyboardKey key) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(key);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();
    }

    await pumpUntil(
      tester,
      () => home().evaluate().isNotEmpty,
      operation: 'open the initial workspace',
    );
    expect(
      tester.widget<BusyMarkHeaderIconButton>(home()).nativeIcon,
      BusyMarkLinuxHeaderIcon.home,
    );
    expect(
      tester.widget<BusyMarkHeaderIconButton>(home()).icon,
      BusyMarkGlyphs.home,
    );
    expect(find.byTooltip('${l10n.home} (Alt+Home)'), findsOneWidget);
    final iconButton = tester.widget<IconButton>(
      find.descendant(of: home(), matching: find.byType(IconButton)),
    );
    final foreground = iconButton.style!.foregroundColor!.resolve({})!;
    expect(
      iconButton.style!.backgroundColor!.resolve({WidgetState.hovered}),
      foreground.withValues(
        alpha: foreground.a * BusyMarkLinuxHeaderStyle.hoverBackgroundStrength,
      ),
    );
    expect(
      iconButton.style!.backgroundColor!.resolve({WidgetState.pressed}),
      foreground.withValues(
        alpha:
            foreground.a * BusyMarkLinuxHeaderStyle.pressedBackgroundStrength,
      ),
    );

    expect(back(), findsNothing);
    _expectHeaderGeometry(tester);
    await alt(LogicalKeyboardKey.arrowLeft);
    expect(path(), '/workspace');

    router.go(settingsLocation(SettingsReturnTarget.workspace));
    await tester.pumpAndSettle();
    expect(back(), findsOneWidget);
    expect(home(), findsNothing);
    await alt(LogicalKeyboardKey.arrowLeft);
    expect(path(), '/workspace');

    controller.updateActiveText('# Dirty');
    await tester.pumpAndSettle();
    await tester.tap(home());
    await tester.pumpAndSettle();
    expect(find.text(l10n.unsavedChanges), findsOneWidget);
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    expect(path(), '/workspace');
    expect(container.read(workspaceControllerProvider).activeText, '# Dirty');

    router.go(settingsLocation(SettingsReturnTarget.workspace));
    await tester.pumpAndSettle();
    await alt(LogicalKeyboardKey.home);
    expect(find.text(l10n.unsavedChanges), findsOneWidget);
    await tester.tap(find.text(l10n.discard));
    await pumpUntil(
      tester,
      () => path() == '/',
      operation: 'finish Home from Settings after Discard',
    );
    expect(home(), findsNothing);
    expect(back(), findsNothing);
    expect(file.readAsStringSync(), '# Original');

    final changed = await container
        .read(keymapControllerProvider.notifier)
        .update(
          BusyMarkCommandIds.home,
          const BusyMarkKeyBinding(LogicalKeyboardKey.f6),
          expected: const {},
        );
    expect(changed.status, KeymapUpdateStatus.saved);
    router.go('/workspace');
    await tester.pumpAndSettle();
    expect(find.byTooltip('${l10n.home} (F6)'), findsOneWidget);
    await alt(LogicalKeyboardKey.home);
    expect(path(), '/workspace');
    await tester.sendKeyEvent(LogicalKeyboardKey.f6);
    await tester.pumpAndSettle();
    expect(path(), '/');
  });

  testWidgets(
    'restored capture failure stays owned across Home create discard create',
    (tester) async {
      final root = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('busymark-history-navigation-'),
      ))!;
      addTearDown(() => root.delete(recursive: true));
      final path = p.join(root.path, 'Restored.md');
      await tester.runAsync(
        () => File(path).writeAsString('original restored source'),
      );
      final store = _NavigationHistoryStore();
      final sessions = MemoryDocumentSessionStore()
        ..value = WorkspaceSessionSnapshot(
          workspacePath: root.path,
          tabs: [
            DocumentSessionEntry(
              id: 'restored',
              filePath: path,
              untitledName: null,
              editorState: const DocumentEditorState(),
            ),
          ],
          activeBufferId: 'restored',
        );
      final settings = _MemorySettingsStore()
        ..value = AppSettings.defaults().copyWith(autoSave: false).toJson();
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(settings),
          localHistoryStoreProvider.overrideWithValue(store),
          localHistoryTimerFactoryProvider.overrideWithValue(
            (delay, callback) => _HistoryTestTimer(delay, callback),
          ),
          documentSessionStoreProvider.overrideWithValue(sessions),
          documentRecoveryStoreProvider.overrideWithValue(
            MemoryDocumentRecoveryStore(),
          ),
          startupPathProvider.overrideWithValue(null),
        ],
      );
      addTearDown(container.dispose);
      await tester.runAsync(() async {
        await container
            .read(appSettingsControllerProvider.notifier)
            .waitUntilLoaded();
        expect(
          await container
              .read(workspaceControllerProvider.notifier)
              .restorePreviousSession(),
          isTrue,
        );
        await container
            .read(localHistoryControllerProvider.notifier)
            .flushAll(
              container.read(workspaceControllerProvider).documentBuffers,
            );
      });
      final history = container.read(localHistoryControllerProvider.notifier);
      final originalId = container
          .read(workspaceControllerProvider)
          .activeBuffer!
          .id;
      expect(
        history.warningForBuffer(originalId)?.kind,
        LocalHistoryWarningKind.capture,
      );
      container.read(appRouterProvider).go('/workspace');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const BusyMarkApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('could not capture'), findsOneWidget);
      Future<void> goHome() async {
        await container
            .read(busyMarkCommandRegistryProvider)
            .execute(BusyMarkCommandIds.home);
        await tester.pumpAndSettle();
      }

      await goHome();
      expect(find.text(l10n.createMarkdownFile), findsOneWidget);
      await tester.tap(find.text(l10n.createMarkdownFile));
      await _pumpUntilCondition(
        tester,
        () =>
            container
                .read(appRouterProvider)
                .routeInformationProvider
                .value
                .uri
                .path ==
            '/workspace',
      );
      await tester.pumpAndSettle();
      final firstDraft = container
          .read(workspaceControllerProvider)
          .activeBuffer!;
      expect(firstDraft.id, isNot(originalId));
      expect(history.warningForBuffer(firstDraft.id), isNull);
      expect(find.textContaining('could not capture'), findsNothing);
      await goHome();
      expect(find.text(l10n.discard), findsOneWidget);
      await tester.tap(find.text(l10n.discard));
      await tester.pumpAndSettle();
      expect(find.text(l10n.createMarkdownFile), findsOneWidget);
      await tester.tap(find.text(l10n.createMarkdownFile));
      await tester.pumpAndSettle();
      await _pumpUntilCondition(
        tester,
        () =>
            container
                .read(appRouterProvider)
                .routeInformationProvider
                .value
                .uri
                .path ==
            '/workspace',
      );
      expect(
        history.warningForBuffer(
          container.read(workspaceControllerProvider).activeBuffer!.id,
        ),
        isNull,
      );
      expect(find.textContaining('could not capture'), findsNothing);
      expect(store.protectiveAttempts, 0);
      expect(
        container.read(localHistoryControllerProvider).warning?.ownerBufferId,
        originalId,
      );
      store.available = true;
      // Drain UI-zone persistence before runAsync waits on a Local History
      // retry that durably chains another session write behind it.
      var persistenceDrained = false;
      final persistence = container
          .read(workspaceControllerProvider.notifier)
          .flushPersistence()
          .whenComplete(() => persistenceDrained = true);
      await _pumpUntilCondition(tester, () => persistenceDrained);
      await persistence;
      var historyFlushed = false;
      var historySettled = false;
      final flush = history
          .flushAll(container.read(workspaceControllerProvider).documentBuffers)
          .then((settled) {
            historySettled = settled;
            historyFlushed = true;
          });
      await _pumpUntilCondition(tester, () => historyFlushed);
      await flush;
      expect(historySettled, isTrue);
      final snapshot = await store.load();
      expect(snapshot.revisions, hasLength(1));
      expect(
        (await store.readRevision(snapshot.revisions.single.id))!.source,
        'original restored source',
      );
      expect(container.read(localHistoryControllerProvider).warning, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Escape closes header popup menus', (tester) async {
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [..._smokeAccentOverrides],
        child: const BusyMarkApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(l10n.mainMenu));
    await tester.pumpAndSettle();

    expect(find.text(l10n.settings), findsOneWidget);
    expect(find.text(BusyMarkAppShortcuts.settings.label), findsOneWidget);
    expect(
      find.byTooltip(
        '${l10n.settings} (${BusyMarkAppShortcuts.settings.label})',
      ),
      findsNothing,
    );
    expect(find.text(l10n.keyboardShortcuts), findsNothing);
    expect(find.text('Ctrl+Alt+K'), findsNothing);
    expect(find.text(l10n.syntaxReference), findsOneWidget);
    expect(
      find.text(BusyMarkAppShortcuts.syntaxReference.label),
      findsOneWidget,
    );
    expect(
      find.byTooltip(
        '${l10n.syntaxReference} '
        '(${BusyMarkAppShortcuts.syntaxReference.label})',
      ),
      findsNothing,
    );
    expect(find.text(l10n.reportIssue), findsOneWidget);
    expect(find.text(l10n.aboutBusyMark), findsOneWidget);
    expect(
      tester.getTopLeft(find.text(l10n.reportIssue)).dy,
      lessThan(tester.getTopLeft(find.text(l10n.aboutBusyMark)).dy),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.text(l10n.settings), findsNothing);
  });

  testWidgets('report issue is in the shared main menu, not Settings content', (
    tester,
  ) async {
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

    expect(
      find.byKey(const ValueKey('settings-page-selector')),
      findsOneWidget,
    );
    expect(find.text(l10n.reportIssue), findsNothing);

    await tester.tap(find.byTooltip(l10n.mainMenu));
    await tester.pumpAndSettle();
    expect(find.text(l10n.reportIssue), findsOneWidget);
    expect(
      tester.getTopLeft(find.text(l10n.reportIssue)).dy,
      lessThan(tester.getTopLeft(find.text(l10n.aboutBusyMark)).dy),
    );
    await tester.tap(find.text(l10n.reportIssue));
    await tester.pumpAndSettle();

    expect(find.text(l10n.reportIssue), findsOneWidget);
    expect(find.text(l10n.feedbackCategory), findsOneWidget);
    expect(find.byKey(BusyMarkFeedbackKeys.cancel), findsOneWidget);
  });

  testWidgets('global reference and settings shortcuts open targets', (
    tester,
  ) async {
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [..._smokeAccentOverrides],
        child: const BusyMarkApp(),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> pressShortcut(
      LogicalKeyboardKey key, {
      bool control = false,
      bool shift = false,
      bool alt = false,
    }) async {
      if (control) {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      }
      if (shift) {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      }
      if (alt) {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      }
      await tester.sendKeyDownEvent(key);
      await tester.sendKeyUpEvent(key);
      if (alt) {
        await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      }
      if (shift) {
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      }
      if (control) {
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      }
      await tester.pumpAndSettle();
    }

    await pressShortcut(LogicalKeyboardKey.keyK, control: true, alt: true);
    expect(find.byType(KeyboardShortcutsSettings), findsNothing);
    await pressShortcut(LogicalKeyboardKey.keyS, control: true, alt: true);
    await _selectShortcutSettingsPage(tester);
    expect(find.byType(KeyboardShortcutsSettings), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(KeyboardShortcutsSettings), findsOneWidget);
    await pressShortcut(LogicalKeyboardKey.arrowLeft, alt: true);
    expect(find.byType(KeyboardShortcutsSettings), findsNothing);

    await pressShortcut(LogicalKeyboardKey.keyM, control: true, alt: true);
    expect(
      find.byKey(const ValueKey('syntax-reference-dialog')),
      findsOneWidget,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    await pressShortcut(LogicalKeyboardKey.keyS, control: true, alt: true);
    expect(
      find.byKey(const ValueKey('settings-page-selector')),
      findsOneWidget,
    );
  });
}
