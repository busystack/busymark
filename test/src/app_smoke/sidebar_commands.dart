part of '../app_smoke_test.dart';

void _registerSidebarCommands(AppLocalizationsEn l10n) {
  testWidgets(
    'saved Outline survives Search, hiding, tab closure, other folders and restart',
    (tester) async {
      final menus = NativeMenuProbe(tester);
      final store = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(
              reopenPreviousWorkspaceOnStartup: false,
              shortcutOverrides: const {
                BusyMarkCommandIds.sidebarOutline: BusyMarkKeyBinding(
                  LogicalKeyboardKey.f6,
                ),
              },
            )
            .toJson();
      const root = '/tmp/outline-one';
      Future<ProviderContainer> launch() async {
        final window = workspaceTestContainer(
          overrides: [
            ..._smokeAccentOverrides,
            localSettingsStoreProvider.overrideWithValue(store),
            workspaceServiceProvider.overrideWithValue(
              _SwitchingTabbedWorkspaceService(root),
            ),
            startupPathProvider.overrideWithValue(root),
          ],
        );
        addTearDown(window.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: window,
            child: const BusyMarkApp(),
          ),
        );
        await tester.pumpAndSettle();
        return window;
      }

      Future<void> checkPanel(
        String expected, {
        bool hasDocument = true,
      }) async {
        await tester.tap(
          find.byKey(const ValueKey('workspace-sidebar-view-menu')),
        );
        await tester.pumpAndSettle();
        expect(
          menus.entries.singleWhere((row) => row['selected'] == true)['label'],
          expected,
        );
        expect(menus.enabled('Outline'), hasDocument);
        menus.close();
        await tester.pumpAndSettle();
      }

      final window = await launch();
      final controller = window.read(workspaceControllerProvider.notifier);
      final search = window.read(searchSessionProvider.notifier);
      await checkPanel('Files');
      await tester.sendKeyEvent(LogicalKeyboardKey.f6);
      await tester.pumpAndSettle();
      await checkPanel('Outline');
      expect(store.value['sidebarViews'], {'markdownFolder': 'outline'});
      await tester.sendKeyEvent(LogicalKeyboardKey.f9);
      await tester.pumpAndSettle();
      expect(store.value['sidebarVisible'], isFalse);
      search.open(category: SearchCategory.recent);
      await tester.pumpAndSettle();
      search.close();
      await tester.pumpAndSettle();
      expect(store.value['sidebarVisible'], isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.f9);
      await tester.pumpAndSettle();
      await checkPanel('Outline');
      expect(await controller.openActiveFile('$root/Second.md'), isTrue);
      await tester.pumpAndSettle();
      await checkPanel('Outline');
      expect(await controller.closeAllOpenFileTabs(), isTrue);
      await tester.pumpAndSettle();
      await checkPanel('Files', hasDocument: false);
      expect(store.value['sidebarViews'], {'markdownFolder': 'outline'});
      expect(await controller.openActiveFile('$root/Intro.md'), isTrue);
      await tester.pumpAndSettle();
      await checkPanel('Outline');
      window
          .read(localHistoryOpenRequestProvider.notifier)
          .request(temporary: true);
      await tester.pumpAndSettle();
      await checkPanel('Local History');
      expect(store.value['sidebarViews'], {'markdownFolder': 'outline'});
      await tester.sendKeyEvent(LogicalKeyboardKey.f9);
      await tester.pumpAndSettle();
      expect(store.value['sidebarVisible'], isFalse);
      final history = window.read(localHistoryOpenRequestProvider.notifier);
      history.request(temporary: true);
      await tester.pumpAndSettle();
      await checkPanel('Local History');
      expect(store.value['sidebarVisible'], isFalse);
      expect(store.value['sidebarViews'], {'markdownFolder': 'outline'});
      await tester.sendKeyEvent(LogicalKeyboardKey.f9);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Show sidebar (F9)'), findsOneWidget);
      expect(store.value['sidebarVisible'], isFalse);
      history.request(temporary: true);
      await tester.pumpAndSettle();
      await checkPanel('Local History');
      await controller.openPath('/tmp/outline-two');
      await tester.pumpAndSettle();
      expect(find.byTooltip('Show sidebar (F9)'), findsOneWidget);
      expect(store.value['sidebarVisible'], isFalse);
      history.request(temporary: true);
      await tester.pumpAndSettle();
      await checkPanel('Local History');
      await controller.flushPersistence();
      await tester.pumpWidget(const SizedBox.shrink());
      await launch();
      expect(find.byTooltip('Show sidebar (F9)'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.f9);
      await tester.pumpAndSettle();
      await checkPanel('Outline');
    },
  );

  testWidgets(
    'narrow workspace reveals panels selected by command or shortcut',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(650, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      const root = '/tmp/narrow-sidebar';
      final store = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(
              sidebarVisible: false,
              shortcutOverrides: const {
                BusyMarkCommandIds.references: BusyMarkKeyBinding(
                  LogicalKeyboardKey.f8,
                ),
              },
            )
            .toJson();
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(store),
          workspaceServiceProvider.overrideWithValue(
            _SwitchingTabbedWorkspaceService(root),
          ),
          startupPathProvider.overrideWithValue(root),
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
      final selector = find
          .byKey(const ValueKey('workspace-sidebar-view-menu'))
          .hitTestable();
      expect(selector, findsNothing);
      final commands = container.read(busyMarkCommandRegistryProvider);
      expect(await commands.execute(BusyMarkCommandIds.sidebarOutline), isTrue);
      await tester.pumpAndSettle();
      expect(selector, findsOneWidget);
      expect(store.value['sidebarViews'], {'markdownFolder': 'outline'});
      await tester.sendKeyEvent(LogicalKeyboardKey.f9);
      await tester.pumpAndSettle();
      expect(selector, findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.f8);
      await pumpUntil(
        tester,
        () => selector.evaluate().isNotEmpty,
        operation: 'show References over the narrow editor',
      );
      expect(find.text(l10n.references), findsOneWidget);
      expect(store.value['sidebarViews'], {'markdownFolder': 'references'});
    },
  );

  testWidgets('remounted sidebar allocates the displayed view at scaled text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1500, 1100);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final temp = Directory.systemTemp.createTempSync('busymark_sidebar_mount_');
    addTearDown(() => temp.deleteSync(recursive: true));
    final file = File('${temp.path}/Intro.md')..writeAsStringSync('# Intro\n');
    final service = _TabbedWorkspaceService(
      rootPath: temp.path,
      paths: [file.path],
    );
    final settings = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(
            localeTag: 'ja',
            autoSave: false,
            validateOnEdit: false,
            trustedGitWorkspacePaths: [temp.path],
          )
          .toJson();
    final container = workspaceTestContainer(
      overrides: [
        _smokeAccentOverrides.first,
        ..._smokeAccentOverrides.skip(2),
        localSettingsStoreProvider.overrideWithValue(settings),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue(temp.path),
        sharedGitClientFactoryProvider.overrideWithValue(
          ({required authorize, prompts}) =>
              _shellGitClient(_gitSidebarShortcutState(temp.path)),
        ),
      ],
    );
    addTearDown(container.dispose);
    Future<void> mount(String key) => tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: BusyMarkApp(key: ValueKey(key)),
      ),
    );
    await mount('initial');
    await pumpUntil(
      tester,
      () =>
          !container.read(workspaceControllerProvider).isLoading &&
          container.read(workspaceControllerProvider).activeBuffer != null,
      operation: 'open sidebar allocation fixture',
    );
    await tester.pumpAndSettle();
    await _executeViewCommand(tester, BusyMarkCommandIds.sidebarGit);
    await pumpUntil(
      tester,
      () => find.byType(shared.GitCommitView).evaluate().isNotEmpty,
      operation: 'open shared Commit',
    );
    await tester.pumpAndSettle();
    final frame = find.byKey(const ValueKey('workspace-page-frame'));
    expect(
      tester.widget<LinuxPageFrame>(frame).sidebarWidth,
      greaterThan(BusyMarkSizes.sidebarWidth),
    );
    final buffer = container.read(workspaceControllerProvider).activeBuffer!;
    final openedAt = container
        .read(workspaceControllerProvider)
        .workspace!
        .openedAt;
    final session = tester
        .widget<shared.GitCommitView>(find.byType(shared.GitCommitView))
        .session;
    service.openedAt = DateTime(2026, 2);
    expect(
      await tester.runAsync(
        container
            .read(workspaceControllerProvider.notifier)
            .refreshWorkspaceFromDiskPreservingOpenTabs,
      ),
      isTrue,
    );
    await tester.pumpAndSettle();
    expect(
      container.read(workspaceControllerProvider).workspace!.openedAt,
      openedAt,
    );
    expect(
      tester
          .widget<shared.GitCommitView>(find.byType(shared.GitCommitView))
          .session,
      same(session),
    );
    expect(
      tester.widget<LinuxPageFrame>(frame).sidebarWidth,
      busyMarkGitSidebarMinimumWidth(tester.element(frame)),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await mount('remounted');
    await pumpUntil(
      tester,
      () => find.byType(shared.GitCommitView).evaluate().isNotEmpty,
      operation: 'restore saved Commit after root discovery',
    );
    await tester.pumpAndSettle();
    expect(find.byType(shared.GitCommitView), findsOneWidget);
    expect(
      tester.widget<LinuxPageFrame>(frame).sidebarWidth,
      busyMarkGitSidebarMinimumWidth(tester.element(frame)),
    );
    final current = container.read(workspaceControllerProvider).activeBuffer!;
    expect(current.id, buffer.id);
    expect(current.text, buffer.text);
  });

  testWidgets('sidebar view commands select workspace sidebar tabs', (
    tester,
  ) async {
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
    final temp = Directory.systemTemp.createTempSync('busymark_sidebar_keys_');
    addTearDown(() {
      temp.deleteSync(recursive: true);
    });
    final first = File('${temp.path}/Intro.md')..writeAsStringSync('# Intro\n');
    final second = File('${temp.path}/Api.md')..writeAsStringSync('# API\n');
    final service = _TabbedWorkspaceService(
      rootPath: temp.path,
      paths: [first.path, second.path],
    );
    final gitClient = _shellGitClient(
      testGitSnapshot(testGitRepository(temp.path)),
    );
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(documentViewMode: DocumentViewModePreference.editor)
          .toJson();
    final container = workspaceTestContainer(
      overrides: [
        _smokeAccentOverrides.first,
        ..._smokeAccentOverrides.skip(2),
        sharedGitClientFactoryProvider.overrideWithValue(
          ({required authorize, prompts}) => gitClient,
        ),
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue(temp.path),
      ],
    );
    addTearDown(container.dispose);

    Future<void> selectSidebarCommand(LogicalKeyboardKey key) async {
      await _executeViewCommand(tester, switch (key) {
        LogicalKeyboardKey.digit1 => BusyMarkCommandIds.sidebarFiles,
        LogicalKeyboardKey.digit2 => BusyMarkCommandIds.sidebarToc,
        LogicalKeyboardKey.digit3 => BusyMarkCommandIds.sidebarOutline,
        LogicalKeyboardKey.digit4 => BusyMarkCommandIds.sidebarGit,
        LogicalKeyboardKey.digit5 => BusyMarkCommandIds.localHistory,
        _ => BusyMarkCommandIds.clipboardHistory,
      });
      if (key == LogicalKeyboardKey.digit4) {
        await pumpUntil(
          tester,
          () => find.byType(shared.GitCommitView).evaluate().isNotEmpty,
          operation: 'attach Commit after controlled root discovery',
        );
      }
      await tester.pumpAndSettle();
    }

    Future<void> setDocumentViewMode(
      DocumentViewModePreference expectedMode,
    ) async {
      expect(
        container
            .read(workspaceControllerProvider.notifier)
            .selectDocumentView(expectedMode),
        isTrue,
      );
      await tester.pumpAndSettle();
      expect(
        container
            .read(workspaceControllerProvider)
            .activeBuffer!
            .editorState
            .mode,
        expectedMode,
      );
      expect(
        container.read(appSettingsControllerProvider).documentViewMode,
        expectedMode,
      );
    }

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const BusyMarkApp(),
      ),
    );
    await tester.pump();
    await pumpUntil(tester, () {
      final state = container.read(workspaceControllerProvider);
      return state.workspace != null && !state.isLoading;
    }, operation: 'finish workspace startup');
    await tester.pumpAndSettle();

    expect(find.text('Api.md'), findsOneWidget);

    const sidebarKey = ValueKey('workspace-sidebar-view-menu');
    final sidebarState = tester.state(find.byKey(sidebarKey));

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
    _expectHeaderControlGap(
      tester,
      leftTooltip: l10n.hideSidebar,
      rightTooltip: l10n.home,
    );
    _expectHeaderControlGap(
      tester,
      leftTooltip: '${l10n.contentViewMenu} (Ctrl+Shift+F10)',
      rightTooltip: l10n.validate,
    );
    _expectHeaderControlGap(
      tester,
      leftTooltip: l10n.validate,
      rightTooltip: l10n.search,
    );
    final openMenu = '${l10n.open} (Ctrl+O)';
    final newMenu = '${l10n.newResource} (Ctrl+N)';
    for (final (left, right) in [
      (l10n.search, openMenu),
      (openMenu, newMenu),
      (newMenu, l10n.mainMenu),
    ]) {
      _expectHeaderControlGap(tester, leftTooltip: left, rightTooltip: right);
    }
    _expectHeaderGeometry(tester);
    for (final tooltip in [
      l10n.home,
      '${l10n.contentViewMenu} (Ctrl+Shift+F10)',
      l10n.validate,
      l10n.search,
      openMenu,
      newMenu,
      l10n.mainMenu,
    ]) {
      await _expectNeutralHeaderControl(tester, tooltip, selected: false);
    }
    expect(
      tester
          .widget<IconButton>(
            _headerIconButton('${l10n.contentViewMenu} (Ctrl+Shift+F10)'),
          )
          .tooltip,
      '${l10n.contentViewMenu} (Ctrl+Shift+F10)',
    );
    await tester.tap(
      _headerIconButton('${l10n.contentViewMenu} (Ctrl+Shift+F10)'),
    );
    await tester.pumpAndSettle();
    await _expectNeutralHeaderControl(
      tester,
      '${l10n.contentViewMenu} (Ctrl+Shift+F10)',
      selected: true,
    );
    final viewItems = tester
        .widgetList<BusyMarkPopupMenuItem<DocumentViewModePreference>>(
          find.byType(BusyMarkPopupMenuItem<DocumentViewModePreference>),
        )
        .toList();
    expect(viewItems, hasLength(4));
    expect(
      viewItems.every((item) => item.shortcut?.isNotEmpty == true),
      isTrue,
    );
    expect(
      viewItems.singleWhere((item) => item.label == l10n.reading).icon,
      BusyMarkGlyphs.previewView,
    );
    expect(
      viewItems.singleWhere((item) => item.label == l10n.split).icon,
      BusyMarkGlyphs.splitView,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await tester.tap(_headerIconButton(l10n.mainMenu));
    await tester.pumpAndSettle();
    await _expectNeutralHeaderControl(tester, l10n.mainMenu, selected: true);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.f9);
    await tester.pumpAndSettle();
    expect(
      find.byTooltip('${l10n.sidebarViewMenu} (Ctrl+Shift+F9)'),
      findsNothing,
    );
    expect(
      tester.state(find.byKey(sidebarKey, skipOffstage: false)),
      same(sidebarState),
    );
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
    await tester.pumpAndSettle();
    expect(
      find.byTooltip('${l10n.sidebarViewMenu} (Ctrl+Shift+F9)'),
      findsOneWidget,
    );
    expect(tester.state(find.byKey(sidebarKey)), same(sidebarState));
    await _expectNeutralSidebarToggle(
      tester,
      '${l10n.hideSidebar} (${BusyMarkAppShortcuts.toggleSidebar.label})',
      selected: true,
    );
    _expectHeaderGeometry(tester);

    final activeEditorField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField &&
          widget.controller?.text.contains('Intro.md') == true,
    );
    expect(activeEditorField, findsOneWidget);
    await tester.tap(activeEditorField);
    await tester.pump();
    expect(
      tester.widget<TextField>(activeEditorField).focusNode?.hasFocus,
      isTrue,
      reason: 'The shortcut must work while the document field owns focus.',
    );

    await setDocumentViewMode(DocumentViewModePreference.source);
    await selectSidebarCommand(LogicalKeyboardKey.digit1);
    expect(find.text('Api.md'), findsOneWidget);
    expect(
      find.byTooltip('${l10n.sidebarViewMenu} (Ctrl+Shift+F9)'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<BusyMarkHeaderPopupMenuButton>(
            find.byKey(const ValueKey('workspace-sidebar-view-menu')),
          )
          .icon,
      BusyMarkGlyphs.sidebarViews,
    );
    expect(find.byTooltip(temp.path), findsOneWidget);
    expect(find.byTooltip(l10n.gitActions), findsNothing);

    await selectSidebarCommand(LogicalKeyboardKey.digit5);
    expect(find.byType(LocalHistoryPanel), findsOneWidget);
    expect(
      tester
          .widget<BusyMarkHeaderPopupMenuButton>(
            find.byKey(const ValueKey('workspace-sidebar-view-menu')),
          )
          .icon,
      BusyMarkGlyphs.sidebarViews,
    );

    await selectSidebarCommand(LogicalKeyboardKey.digit6);
    expect(find.byType(ClipboardHistoryPanel), findsOneWidget);
    expect(
      tester
          .widget<BusyMarkHeaderPopupMenuButton>(
            find.byKey(const ValueKey('workspace-sidebar-view-menu')),
          )
          .icon,
      BusyMarkGlyphs.sidebarViews,
    );

    await container
        .read(appSettingsControllerProvider.notifier)
        .trustGitWorkspace(temp.path);
    await setDocumentViewMode(DocumentViewModePreference.preview);
    await selectSidebarCommand(LogicalKeyboardKey.digit4);
    expect(find.text(l10n.gitNoChanges), findsOneWidget);
    expect(find.byTooltip(temp.path), findsOneWidget);
    expect(
      find.byKey(const ValueKey('workspace-sidebar-view-menu')),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (w) => w is shared.GitTooltip && w.message == temp.path,
      ),
      findsNothing,
    );
    expect(find.byType(shared.GitCommitView), findsOneWidget);
    expect(find.text('Commit scope: entire repository'), findsNothing);
    expect(find.byTooltip('Actions'), findsOneWidget);
    final commitView = find.byType(shared.GitCommitView);
    final commitWidget = tester.widget<shared.GitCommitView>(commitView);
    expect(commitWidget.session.host.spacing, BusyMarkSpacing.sm);
    expect(commitWidget.session.host.actionShortcutsEnabled, isFalse);
    expect(commitWidget.session.repository.root, temp.path);
    expect(commitWidget.session.snapshot!.changes, isEmpty);
    expect(
      commitWidget.session.host.icons[shared.GitGlyph.branch],
      BusyMarkGlyphs.branch,
    );
    expect(
      commitWidget.session.host.icons[shared.GitGlyph.history],
      BusyMarkGlyphs.history,
    );
    expect(gitClient.watchSubscriptions, 1);
    final messageField = find.descendant(
      of: commitView,
      matching: find.byType(EditableText),
    );
    expect(messageField, findsOneWidget);
    expect(tester.widget<EditableText>(messageField).maxLines, isNull);
    expect(tester.widget<EditableText>(messageField).expands, isTrue);
    await tester.enterText(messageField, 'Preserved shell draft');
    await tester.pump();
    expect(commitWidget.session.draft, 'Preserved shell draft');
    for (final label in ['Commit', 'Commit and Push']) {
      expect(
        tester
            .widget<shared.GitButton>(
              find.descendant(
                of: commitView,
                matching: find.widgetWithText(shared.GitButton, label),
              ),
            )
            .onPressed,
        isNull,
      );
    }
    expect(find.byType(shared.NativeGitCheckbox), findsOneWidget);
    final logAction = find.descendant(
      of: commitView,
      matching: find.byTooltip('Log'),
    );
    expect(logAction, findsNothing);
    final sharedClient = commitWidget.session.client as SharedGitReadFixture;
    final statusReadsBeforeLog = sharedClient.statusReads;
    expect(sharedClient.watchSubscriptions, 1);
    await _chooseNativeSidebar(tester, l10n.gitHostGitLog);
    await _chooseInspectorCommit(tester, 'Sidebar history shortcut commit');
    await tester.pumpAndSettle();
    expect(find.byType(shared.GitLogView), findsOneWidget);
    final gitSidebar = find.byType(shared.GitFeatureSidebar);
    expect(
      tester.getSize(gitSidebar).width,
      busyMarkGitSidebarMinimumWidth(tester.element(gitSidebar)),
      reason: 'Commit and Log consume the same shared sidebar allocation.',
    );
    expect(
      tester.widget<shared.GitLogView>(find.byType(shared.GitLogView)).session,
      same(commitWidget.session),
      reason: 'Commit and Log must retain one worktree attachment and draft.',
    );
    expect(sharedClient.statusReads, statusReadsBeforeLog);
    expect(sharedClient.watchSubscriptions, 1);
    expect(
      find.textContaining('Sidebar history shortcut commit'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<shared.GitLogView>(find.byType(shared.GitLogView))
          .inspector,
      isTrue,
    );
    expect(find.text('Subject / references'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('git-selected-commit')));
    await tester.pumpAndSettle();
    expect(find.byType(shared.GitLogView), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('git-select-another-commit')));
    await tester.pumpAndSettle();
    expect(find.byType(shared.GitLogView), findsNWidgets(2));
    expect(find.text('Subject / references'), findsOneWidget);
    final navigationMenus = NativeMenuProbe(tester);
    final navigationAction = find.descendant(
      of: find.byKey(const ValueKey('git-history-toolbar')),
      matching: find.byType(shared.GitMenuButton),
    );
    expect(navigationAction, findsOneWidget);
    await tester.tap(navigationAction);
    await tester.pumpAndSettle();
    expect(navigationMenus.contains(shared.GitMessages.resetFilters), isTrue);
    await navigationMenus.choose(shared.GitMessages.goToCommitReference);
    final navigationField = find.descendant(
      of: find.byWidgetPredicate(
        (widget) =>
            widget is shared.NativeGitTextEntry &&
            widget.label.startsWith('Go to commit/reference'),
      ),
      matching: find.byType(EditableText),
    );
    expect(navigationField, findsOneWidget);
    expect(tester.widget<EditableText>(navigationField).readOnly, isFalse);
    await tester.enterText(navigationField, 'HEAD');
    await tester.tap(find.widgetWithText(shared.GitButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(navigationField, findsNothing);
    expect(find.byType(shared.GitLogView), findsNWidgets(2));
    expect(commitWidget.session.draft, 'Preserved shell draft');
    expect(
      navigationMenus.entries.any(
        (e) => e['label'] == shared.GitMessages.resetFilters,
      ),
      isTrue,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(shared.GitLogView), findsOneWidget);
    // The inspector is a logical keyboard group beside a live source editor.
    // Global reading-order geometry must not interleave the editor with metadata.
    await setDocumentViewMode(DocumentViewModePreference.source);
    await tester.pumpAndSettle();
    final sourceValue = tester
        .widget<TextField>(find.byType(TextField))
        .controller!
        .value;
    final actionsIcon = find.descendant(
      of: find.byKey(const ValueKey('git-commit-actions')),
      matching: find.byType(Icon),
    );
    expect(find.byKey(const ValueKey('git-copy-commit-id')), findsNothing);
    expect(find.byKey(const ValueKey('git-commit-details')), findsNothing);
    Focus.of(tester.element(actionsIcon)).requestFocus();
    await tester.pumpAndSettle();
    var selectedCommitFocused = false;
    for (var step = 0; step < 4 && !selectedCommitFocused; step++) {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      selectedCommitFocused =
          FocusManager.instance.primaryFocus?.context
              ?.findAncestorWidgetOfExactType<shared.GitIconButton>()
              ?.key ==
          const ValueKey('git-select-another-commit');
    }
    expect(selectedCommitFocused, isTrue);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.value,
      sourceValue,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(shared.GitLogView), findsNWidgets(2));
    expect(find.text('Subject / references'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(shared.GitLogView), findsOneWidget);
    expect(commitWidget.session.draft, 'Preserved shell draft');
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.value,
      sourceValue,
    );
    await setDocumentViewMode(DocumentViewModePreference.split);
    await selectSidebarCommand(LogicalKeyboardKey.digit4);
    expect(find.byType(shared.GitCommitView), findsOneWidget);
    expect(find.text('Preserved shell draft'), findsOneWidget);
    expect(find.byTooltip(temp.path), findsOneWidget);
    expect(
      find.byKey(const ValueKey('workspace-sidebar-view-menu')),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (w) => w is shared.GitTooltip && w.message == temp.path,
      ),
      findsNothing,
    );
    expect(find.text(l10n.gitReturnToDocument), findsNothing);
    expect(find.byType(shared.GitLogView), findsNothing);
    expect(find.byType(shared.GitCommitView), findsOneWidget);

    await setDocumentViewMode(DocumentViewModePreference.editor);
    await selectSidebarCommand(LogicalKeyboardKey.digit3);
    expect(find.text(l10n.gitNoChanges), findsNothing);
    expect(
      find.textContaining('Sidebar history shortcut commit'),
      findsNothing,
    );
    expect(find.text('Intro.md'), findsWidgets);
    expect(find.byTooltip(temp.path), findsNothing);
    expect(find.byTooltip(l10n.gitActions), findsNothing);
    expect(container.read(searchSessionProvider).active, isFalse);
    expect(find.byKey(const ValueKey('shared-search-query')), findsNothing);
    final outlineFileMenu = find.byKey(
      const ValueKey('workspace-sidebar-outline-file-menu'),
    );
    expect(outlineFileMenu, findsOneWidget);
    expect(find.byTooltip(first.path), findsOneWidget);
    final outlineFileActions = find.descendant(
      of: outlineFileMenu,
      matching: find.byTooltip(l10n.actions),
    );
    expect(outlineFileActions, findsOneWidget);

    final nativeMenus = NativeMenuProbe(tester);
    await tester.tap(outlineFileActions);
    await pumpUntil(
      tester,
      () => nativeMenus.matching(l10n.copyFileName).isNotEmpty,
      operation: 'open outline document actions after the native menu response',
    );
    await tester.pumpAndSettle();
    expect(nativeMenus.matching(l10n.copyFileName), hasLength(1));
    expect(nativeMenus.matching(l10n.copyPath), hasLength(1));
    expect(nativeMenus.matching(l10n.openInFiles), hasLength(1));
    expect(nativeMenus.matching(l10n.aiRefineWithAi), hasLength(1));
    expect(nativeMenus.matching(l10n.export), isEmpty);
    expect(find.byType(PopupMenuDivider), findsNothing);

    await nativeMenus.activate(l10n.copyFileName);
    await tester.pumpAndSettle();
    expect(clipboardText, 'Intro.md');

    await tester.tap(outlineFileActions);
    await pumpUntil(
      tester,
      () => nativeMenus.matching(l10n.copyFileName).isNotEmpty,
      operation: 'open outline document actions after the native menu response',
    );
    await tester.pumpAndSettle();
    await nativeMenus.activate(l10n.copyPath);
    await tester.pumpAndSettle();
    expect(clipboardText, first.path);

    nativeMenus.close();
    nativeMenus.close();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('${l10n.sidebarViewMenu} (Ctrl+Shift+F9)'));
    await pumpUntil(
      tester,
      () => nativeMenus.matching(l10n.gitCommit).isNotEmpty,
      operation: 'open sidebar view choices after the native menu response',
    );
    await tester.pumpAndSettle();

    for (final (label, shortcut) in <(String, String)>[
      (l10n.files, 'F'),
      (l10n.outline, 'O'),
      (l10n.gitCommit, 'C'),
      (l10n.localHistory, 'L'),
      (l10n.clipboardHistory, 'B'),
    ]) {
      expect(nativeMenus.matching(label), hasLength(1));
      expect(nativeMenus.matching(shortcut), hasLength(1));
      expect(find.byTooltip('$label ($shortcut)'), findsNothing);
    }
    expect(
      nativeMenus.entries.indexWhere((e) => e['label'] == l10n.localHistory),
      lessThan(
        nativeMenus.entries.indexWhere(
          (e) => e['label'] == l10n.clipboardHistory,
        ),
      ),
    );
    expect(nativeMenus.matching(l10n.gitHostGitLog), hasLength(1));
    expect(nativeMenus.matching(l10n.gitChanges), isEmpty);
    expect(nativeMenus.matching(l10n.gitFileHistory), isEmpty);
    expect(nativeMenus.matching(l10n.gitProjectHistory), isEmpty);
    expect(nativeMenus.matching(l10n.findLocalHistoryEllipsis), isEmpty);
    expect(nativeMenus.matching(l10n.export), isEmpty);
    final gitEntry = nativeMenus.entries.singleWhere(
      (e) => e['label'] == l10n.gitCommit,
    );
    expect(gitEntry['icon'], isNotNull);
    final localEntry = nativeMenus.entries.singleWhere(
      (e) => e['label'] == l10n.localHistory,
    );
    expect(localEntry['icon'], isNotNull);
  });

  testWidgets(
    'real Source edits reach the visible Local History list on the fixed deadline',
    (tester) async {
      const nativeMenuChannel = MethodChannel('busymark/native_menus');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        nativeMenuChannel,
        (call) async => call.method == 'dismiss' ? true : null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          nativeMenuChannel,
          null,
        ),
      );
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final temp = Directory.systemTemp.createTempSync(
        'busymark-editor-history-',
      );
      final file = File(p.join(temp.path, 'history.md'))
        ..writeAsStringSync('alpha beta\n');
      addTearDown(() {
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });
      final settingsStore = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(
              autoSave: false,
              validateOnEdit: false,
              documentViewMode: DocumentViewModePreference.source,
            )
            .toJson();
      var now = DateTime.utc(2026, 3, 4, 10);
      final timers = <_HistoryTestTimer>[];
      final historyStore = MemoryLocalHistoryStore();
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(settingsStore),
          workspaceServiceProvider.overrideWithValue(
            const _SearchWorkspaceService('alpha beta\n'),
          ),
          startupPathProvider.overrideWithValue(file.path),
          localHistoryStoreProvider.overrideWithValue(historyStore),
          localHistoryClockProvider.overrideWithValue(() => now),
          localHistoryTimerFactoryProvider.overrideWithValue((delay, callback) {
            final timer = _HistoryTestTimer(delay, callback);
            timers.add(timer);
            return timer;
          }),
        ],
      );
      addTearDown(container.dispose);
      Future<void> waitForHistory(
        bool Function(LocalHistoryState state) condition,
      ) async {
        await tester.runAsync(() async {
          final deadline = DateTime.now().add(const Duration(seconds: 3));
          while (!condition(container.read(localHistoryControllerProvider))) {
            if (DateTime.now().isAfter(deadline)) {
              throw StateError('Timed out waiting for Local History state');
            }
            await Future<void>.delayed(const Duration(milliseconds: 10));
          }
        });
        await tester.pump();
      }

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const BusyMarkApp(),
        ),
      );
      for (var index = 0; index < 40; index += 1) {
        await tester.pump(const Duration(milliseconds: 50));
        if (find.byType(BusyMarkSourceEditor).evaluate().isNotEmpty) break;
      }
      expect(find.byType(BusyMarkSourceEditor), findsOneWidget);

      await _executeViewCommand(tester, BusyMarkCommandIds.localHistory);
      await tester.pump(const Duration(milliseconds: 100));
      await waitForHistory((history) => history.selectedRevisions.length == 1);
      expect(find.byType(LocalHistoryPanel), findsOneWidget);
      expect(
        container.read(localHistoryControllerProvider).selectedRevisions,
        hasLength(1),
      );

      final sourceField = find.descendant(
        of: find.byType(BusyMarkSourceEditor),
        matching: find.byType(TextField),
      );
      await tester.tap(sourceField);
      await tester.enterText(sourceField, 'alpha beta gamma\n');
      await tester.pump();
      await tester.enterText(sourceField, 'alpha gamma\n');
      await tester.pump();
      await tester.enterText(sourceField, '**alpha** gamma\n');
      await tester.pump();

      const formatted = '**alpha** gamma\n';
      expect(container.read(workspaceControllerProvider).activeText, formatted);
      final editedBufferId = container
          .read(workspaceControllerProvider)
          .activeBuffer!
          .id;
      await waitForHistory(
        (_) =>
            container
                .read(localHistoryControllerProvider.notifier)
                .pendingSnapshotForBuffer(editedBufferId)
                ?.text ==
            formatted,
      );
      expect(timers, hasLength(1));
      expect(timers.single.duration, const Duration(seconds: 60));
      expect(
        container.read(localHistoryControllerProvider).selectedRevisions,
        hasLength(1),
        reason: 'Source operations update pending state, not one row per edit.',
      );

      now = now.add(const Duration(seconds: 60));
      timers.single.fire();
      await waitForHistory((history) => history.selectedRevisions.length == 2);
      var history = container.read(localHistoryControllerProvider);
      expect(history.selectedRevisions, hasLength(2));
      expect(
        find.descendant(
          of: find.byType(LocalHistoryPanel),
          matching: find.byWidgetPredicate(
            (widget) => widget is BusyMarkSidebarRecordRow,
          ),
        ),
        findsNWidgets(2),
      );
      final capturedSources = <String>[];
      await tester.runAsync(() async {
        for (final revision in history.selectedRevisions) {
          capturedSources.add(
            (await historyStore.readRevision(revision.id))!.source,
          );
        }
      });
      expect(capturedSources, contains(formatted));

      container
          .read(searchSessionProvider.notifier)
          .openHistory(documentId: history.selectedDocumentId);
      await tester.pump();
      final historySearch = find.descendant(
        of: find.byKey(const ValueKey('shared-search-query')),
        matching: find.byType(TextField),
      );
      await tester.enterText(historySearch, 'needle');
      await tester.pump();
      await tester.tap(sourceField);
      await tester.enterText(sourceField, '**alpha** needle\n');
      await tester.pump();
      now = now.add(const Duration(seconds: 60));
      expect(timers.where((timer) => timer.isActive), hasLength(1));
      timers.lastWhere((timer) => timer.isActive).fire();
      await _waitForSearchCondition(
        tester,
        () =>
            !container.read(searchSessionProvider).searching &&
            container
                    .read(searchSessionProvider)
                    .results
                    .whereType<HistorySearchResult>()
                    .length ==
                1,
      );

      history = container.read(localHistoryControllerProvider);
      expect(container.read(searchSessionProvider).query, 'needle');
      expect(
        container
            .read(searchSessionProvider)
            .results
            .whereType<HistorySearchResult>(),
        hasLength(1),
      );
      expect(
        tester.widget<TextField>(historySearch).controller!.text,
        'needle',
      );
      await tester.pump(BusyMarkMotion.search);
      expect(find.byType(LocalHistoryPanel), findsNothing);
      expect(
        history.selectedRevisions,
        hasLength(3),
        reason: 'Search never filters the ordinary timeline.',
      );

      await tester.tap(sourceField);
      await tester.enterText(sourceField, '**alpha** needle redo-state\n');
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(
        container.read(workspaceControllerProvider).activeText,
        '**alpha** needle\n',
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      const redone = '**alpha** needle redo-state\n';
      expect(container.read(workspaceControllerProvider).activeText, redone);
      final bufferId = container
          .read(workspaceControllerProvider)
          .activeBuffer!
          .id;
      await waitForHistory(
        (_) =>
            container
                .read(localHistoryControllerProvider.notifier)
                .pendingSnapshotForBuffer(bufferId)
                ?.text ==
            redone,
      );
      expect(
        container
            .read(localHistoryControllerProvider.notifier)
            .pendingSnapshotForBuffer(bufferId)
            ?.text,
        redone,
      );
      now = now.add(const Duration(seconds: 60));
      timers.lastWhere((timer) => timer.isActive).fire();
      await waitForHistory((history) => history.selectedRevisions.length == 4);
      history = container.read(localHistoryControllerProvider);
      final finalSources = <String>[];
      await tester.runAsync(() async {
        for (final revision in history.selectedRevisions) {
          finalSources.add(
            (await historyStore.readRevision(revision.id))!.source,
          );
        }
      });
      expect(finalSources, contains(redone));
      await _waitForSearchCondition(
        tester,
        () =>
            !container.read(searchSessionProvider).searching &&
            container.read(searchSessionProvider).results.length == 2,
        debugState: () {
          final search = container.read(searchSessionProvider);
          return 'query=${search.query}, searching=${search.searching}, '
              'results=${search.results.map((r) => r.identity).toList()}, '
              'sources=$finalSources';
        },
      );
      expect(container.read(searchSessionProvider).query, 'needle');
      expect(
        container
            .read(searchSessionProvider)
            .results
            .whereType<HistorySearchResult>(),
        hasLength(2),
      );
    },
  );

  testWidgets(
    'selected WYSIWYG formatting reaches Local History through workspace callbacks',
    (tester) async {
      const nativeMenuChannel = MethodChannel('busymark/native_menus');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        nativeMenuChannel,
        (call) async => call.method == 'dismiss' ? true : null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          nativeMenuChannel,
          null,
        ),
      );
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final temp = Directory.systemTemp.createTempSync(
        'busymark-wysiwyg-history-',
      );
      final file = File(p.join(temp.path, 'format.md'))
        ..writeAsStringSync('First\n\nSecond\n\nThird\n');
      addTearDown(() {
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });
      final settingsStore = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(
              autoSave: false,
              validateOnEdit: false,
              documentViewMode: DocumentViewModePreference.editor,
            )
            .toJson();
      var now = DateTime.utc(2026, 3, 4, 11);
      final timers = <_HistoryTestTimer>[];
      final historyStore = MemoryLocalHistoryStore();
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(settingsStore),
          workspaceServiceProvider.overrideWithValue(
            const _SearchWorkspaceService('First\n\nSecond\n\nThird\n'),
          ),
          startupPathProvider.overrideWithValue(file.path),
          localHistoryStoreProvider.overrideWithValue(historyStore),
          localHistoryClockProvider.overrideWithValue(() => now),
          localHistoryTimerFactoryProvider.overrideWithValue((delay, callback) {
            final timer = _HistoryTestTimer(delay, callback);
            timers.add(timer);
            return timer;
          }),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const BusyMarkApp(),
        ),
      );
      for (var index = 0; index < 40; index += 1) {
        await tester.pump(const Duration(milliseconds: 50));
        if (find
            .byKey(const ValueKey('wysiwyg-document-content'))
            .evaluate()
            .isNotEmpty) {
          break;
        }
      }
      await _executeViewCommand(tester, BusyMarkCommandIds.localHistory);
      await tester.pump(const Duration(milliseconds: 100));
      for (var index = 0; index < 40; index += 1) {
        await tester.pump(const Duration(milliseconds: 25));
        if (container
                .read(localHistoryControllerProvider)
                .selectedRevisions
                .length ==
            1) {
          break;
        }
      }

      final wysiwygFields = find.descendant(
        of: find.byKey(const ValueKey('wysiwyg-document-content')),
        matching: find.byType(TextField),
      );
      expect(wysiwygFields, findsWidgets);
      final firstField = tester.widget<TextField>(wysiwygFields.first);
      firstField.focusNode!.requestFocus();
      firstField.controller!.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 5,
      );
      await tester.tap(find.byIcon(BusyMarkGlyphs.bold));
      await tester.pump();

      const formatted = '**First**\n\nSecond\n\nThird\n';
      expect(container.read(workspaceControllerProvider).activeText, formatted);
      final bufferId = container
          .read(workspaceControllerProvider)
          .activeBuffer!
          .id;
      for (var index = 0; index < 40; index += 1) {
        await tester.pump(const Duration(milliseconds: 10));
        if (container
                .read(localHistoryControllerProvider.notifier)
                .pendingSnapshotForBuffer(bufferId)
                ?.text ==
            formatted) {
          break;
        }
      }
      expect(timers, hasLength(1));
      expect(timers.single.duration, const Duration(seconds: 60));
      expect(
        container.read(localHistoryControllerProvider).selectedRevisions,
        hasLength(1),
      );

      now = now.add(const Duration(seconds: 60));
      timers.single.fire();
      for (var index = 0; index < 80; index += 1) {
        await tester.pump(const Duration(milliseconds: 25));
        if (container
                .read(localHistoryControllerProvider)
                .selectedRevisions
                .length ==
            2) {
          break;
        }
      }
      final history = container.read(localHistoryControllerProvider);
      expect(history.selectedRevisions, hasLength(2));
      final sources = <String>[];
      for (final revision in history.selectedRevisions) {
        sources.add((await historyStore.readRevision(revision.id))!.source);
      }
      expect(sources, contains(formatted));
      expect(
        find.descendant(
          of: find.byType(LocalHistoryPanel),
          matching: find.byWidgetPredicate(
            (widget) => widget is BusyMarkSidebarRecordRow,
          ),
        ),
        findsNWidgets(2),
      );
    },
  );
}
