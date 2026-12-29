part of '../app_smoke_test.dart';

void _registerImagesAndDocumentSwitching(AppLocalizationsEn l10n) {
  testWidgets(
    'remote image grants follow unsaved document and occurrence lifetimes',
    (tester) async {
      final menus = NativeMenuProbe(tester);
      await _withControlledImageClient((http) async {
        final binding = TestWidgetsFlutterBinding.ensureInitialized();
        binding.platformDispatcher.defaultRouteNameTestValue = '/workspace';
        addTearDown(
          () => binding.platformDispatcher.defaultRouteNameTestValue = '/',
        );
        final root = Directory.systemTemp.createTempSync(
          'busymark-image-scopes-',
        );
        addTearDown(() => root.deleteSync(recursive: true));
        final settingsStore = _MemorySettingsStore()
          ..value = AppSettings.defaults()
              .copyWith(
                autoSave: false,
                validateOnEdit: false,
                automaticSpelling: false,
              )
              .toJson();
        final container = workspaceTestContainer(
          overrides: [
            ..._smokeAccentOverrides,
            startupPathProvider.overrideWithValue(null),
            localSettingsStoreProvider.overrideWithValue(settingsStore),
            localHistoryStoreProvider.overrideWithValue(
              MemoryLocalHistoryStore(),
            ),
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
        final controller = container.read(workspaceControllerProvider.notifier);
        DocumentBuffer buffer() =>
            container.read(workspaceControllerProvider).activeBuffer!;
        await _tabOperation(tester, controller.createMarkdownFile);
        const url = 'HTTPS://example.com/lifetime.png';
        const markup = '![Same]($url)';
        const source = 'Introduction\n\n$markup\n\n$markup\n';
        controller.updateActiveText(source);
        await tester.pumpAndSettle();

        final blocked = find.text(l10n.remoteImageBlocked);
        final network = find.byWidgetPredicate(
          (widget) => widget is Image && widget.image is NetworkImage,
        );
        expect(blocked, findsNWidgets(2));
        expect(http.requests, isEmpty);
        final beforePermission = buffer();
        await tester.tap(blocked.first);
        await tester.pump();
        await menus.choose(l10n.loadThisRemoteImage);
        expect(network, findsOneWidget);
        expect(blocked, findsOneWidget);
        expect(http.requests, [Uri.parse(url)]);
        expect(buffer().text, beforePermission.text);
        expect(buffer().dirty, beforePermission.dirty);
        expect(
          buffer().editorState.undoState.undo,
          same(beforePermission.editorState.undoState.undo),
        );
        await tester.tap(blocked);
        await tester.pump();
        expect(menus.isOpen, isTrue);
        menus.close();
        await tester.pumpAndSettle();
        expect(buffer().text, beforePermission.text);
        expect(http.requests, [Uri.parse(url)]);
        final opening = buffer().opening;

        await tester.enterText(
          _historyField(DocumentViewModePreference.editor),
          'Edited introduction',
        );
        await tester.pumpAndSettle();
        expect(blocked, findsOneWidget);
        expect(network, findsOneWidget);

        Future<void> show(DocumentViewModePreference mode) async {
          controller.updateActiveEditorMode(mode);
          await _tabOperation(tester, controller.validateActive);
          await tester.pumpAndSettle();
        }

        for (final mode in [
          DocumentViewModePreference.preview,
          DocumentViewModePreference.split,
          DocumentViewModePreference.editor,
        ]) {
          await show(mode);
          expect(blocked, findsOneWidget, reason: mode.name);
          expect(network, findsOneWidget, reason: mode.name);
        }

        final firstId = buffer().id;
        final edited = buffer().text;
        await _tabOperation(tester, controller.createMarkdownFile);
        controller.updateActiveText(source);
        await tester.pumpAndSettle();
        expect(blocked, findsNWidgets(2));
        expect(network, findsNothing);
        await tester.tap(blocked.first);
        await tester.pump();
        await menus.choose(l10n.loadRemoteImagesInDocument);
        expect(network, findsNWidgets(2));
        expect(buffer().isUntitled, isTrue);
        expect(
          container.read(appSettingsControllerProvider).allowRemoteImages,
          isFalse,
        );
        await _tabOperation(
          tester,
          () => controller.activateDocumentBuffer(firstId),
        );
        await tester.pumpAndSettle();
        expect(network, findsOneWidget);

        final path = p.join(root.path, 'saved.md');
        expect(
          await _tabOperation(tester, () => controller.saveActiveAs(path)),
          isTrue,
        );
        await tester.pumpAndSettle();
        expect(buffer().opening, same(opening));
        expect(buffer().id, firstId);
        expect(buffer().filePath, path);
        expect(network, findsOneWidget);
        expect(blocked, findsOneWidget);

        await tester.tap(blocked);
        await tester.pump();
        expect(menus.contains(l10n.loadRemoteImagesForWorkspace), isFalse);
        controller.updateActiveText(
          edited.replaceAll(url, 'https://example.com/changed.png'),
        );
        await menus.choose(l10n.alwaysLoadRemoteImages);
        expect(
          container.read(appSettingsControllerProvider).allowRemoteImages,
          isFalse,
        );
        expect(network, findsNothing);
        expect(blocked, findsNWidgets(2));
        expect(http.requests, [Uri.parse(url)]);

        await tester.tap(blocked.first);
        await tester.pump();
        await menus.choose(l10n.loadRemoteImagesInDocument);
        expect(network, findsNWidgets(2));
        controller.updateActiveText(
          '${buffer().text}\n![New](https://example.com/after-grant.png)\n',
        );
        await tester.pumpAndSettle();
        expect(blocked, findsNothing);
        expect(http.requests.map((url) => url.path), [
          '/lifetime.png',
          '/changed.png',
          '/after-grant.png',
        ]);
        expect(settingsStore.value['allowRemoteImages'], false);
        expect(settingsStore.value['remoteImageAllowedWorkspaceIds'], isEmpty);

        expect(
          await _tabOperation(
            tester,
            () => controller.closeDocumentBuffer(firstId, discard: true),
          ),
          isTrue,
        );
        await _tabOperation(tester, () => controller.openPath(path));
        await tester.pumpAndSettle();
        final firstFileOpening = buffer().opening;
        final fileId = buffer().id;
        expect(blocked, findsNWidgets(2));
        await tester.tap(blocked.first);
        await tester.pump();
        await menus.choose(l10n.loadThisRemoteImage);
        expect(network, findsOneWidget);
        expect(
          await _tabOperation(
            tester,
            () => controller.closeDocumentBuffer(fileId),
          ),
          isTrue,
        );
        await _tabOperation(tester, () => controller.openPath(path));
        await tester.pumpAndSettle();
        expect(buffer().id, fileId);
        expect(buffer().opening, isNot(same(firstFileOpening)));
        expect(blocked, findsNWidgets(2));
        expect(network, findsNothing);
      });
    },
  );

  testWidgets(
    'remote image workspace grant includes drafts and revokes immediately',
    (tester) async {
      final menus = NativeMenuProbe(tester);
      await _withControlledImageClient((http) async {
        final root = Directory.systemTemp.createTempSync(
          'busymark-image-workspace-',
        );
        addTearDown(() => root.deleteSync(recursive: true));
        final other = Directory(p.join(root.path, 'other'))..createSync();
        const source = '![First](https://example.com/workspace.png)\n';
        final standalone = File(p.join(root.path, 'standalone.md'))
          ..writeAsStringSync(source);
        File(p.join(other.path, 'other.md')).writeAsStringSync(source);

        final container = workspaceTestContainer(
          overrides: [
            ..._smokeAccentOverrides,
            startupPathProvider.overrideWithValue(null),
            localSettingsStoreProvider.overrideWithValue(
              _MemorySettingsStore()
                ..value = AppSettings.defaults()
                    .copyWith(
                      autoSave: false,
                      validateOnEdit: false,
                      automaticSpelling: false,
                    )
                    .toJson(),
            ),
            localHistoryStoreProvider.overrideWithValue(
              MemoryLocalHistoryStore(),
            ),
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
        await tester.pumpAndSettle();
        final controller = container.read(workspaceControllerProvider.notifier);
        final settings = container.read(appSettingsControllerProvider.notifier);
        final blocked = find.text(l10n.remoteImageBlocked);
        await _tabOperation(tester, () => controller.openPath(root.path));
        container.read(appRouterProvider).go('/workspace');
        await tester.pumpAndSettle();
        expect(
          container.read(workspaceControllerProvider).workspace?.kind,
          WorkspaceKind.markdownFolder,
        );
        await _tabOperation(tester, controller.createMarkdownFile);
        controller.updateActiveText(source);
        expect(container.read(workspaceControllerProvider).activeText, source);
        container.read(appRouterProvider).go('/workspace');
        await tester.pumpAndSettle();
        expect(blocked, findsOneWidget);

        await tester.tap(blocked);
        await tester.pump();
        expect(menus.contains(l10n.loadRemoteImagesForWorkspace), isTrue);
        await menus.choose(l10n.loadRemoteImagesForWorkspace);
        expect(blocked, findsNothing);
        expect(http.requests, [Uri.parse('https://example.com/workspace.png')]);

        await _tabOperation(tester, () => controller.openPath(standalone.path));
        await tester.pumpAndSettle();
        await tester.tap(blocked);
        await tester.pump();
        expect(menus.contains(l10n.loadRemoteImagesForWorkspace), isFalse);
        await menus.choose(l10n.alwaysLoadRemoteImages);
        expect(
          container.read(appSettingsControllerProvider).allowRemoteImages,
          isTrue,
        );
        expect(blocked, findsNothing);
        await settings.setAllowRemoteImages(false);
        await tester.pumpAndSettle();
        expect(blocked, findsOneWidget);
        for (final path in [other.path, standalone.path]) {
          await _tabOperation(tester, () => controller.openPath(path));
          container.read(appRouterProvider).go('/workspace');
          await tester.pumpAndSettle();
          expect(blocked, findsOneWidget);
        }
        await _tabOperation(tester, () => controller.openPath(root.path));
        container.read(appRouterProvider).go('/workspace');
        await tester.pumpAndSettle();
        expect(blocked, findsNothing);
        await settings.clearRemoteImageWorkspacePermissions();
        await tester.pumpAndSettle();
        expect(blocked, findsOneWidget);
        expect(http.requests, hasLength(1));
      });
    },
  );

  testWidgets(
    'nested HTML uses the same remote image occurrence in all views',
    (tester) async {
      final menus = NativeMenuProbe(tester);
      await _withControlledImageClient((http) async {
        const source = '''
<div>
  <p>One <img src="https://example.com/html-occurrence.png" alt="first"> inline.</p>
  <figure><img src="https://example.com/html-occurrence.png" alt="second"></figure>
</div>
''';
        final container = await _historyApp(
          tester,
          DocumentViewModePreference.editor,
          initialSource: source,
        );
        final controller = container.read(workspaceControllerProvider.notifier);
        final blocked = find.text(l10n.remoteImageBlocked);
        expect(blocked, findsNWidgets(2));
        expect(http.requests, isEmpty);
        await tester.tap(blocked.first);
        await tester.pump();
        await menus.choose(l10n.loadThisRemoteImage);
        expect(blocked, findsOneWidget);
        for (final mode in [
          DocumentViewModePreference.preview,
          DocumentViewModePreference.split,
        ]) {
          controller.updateActiveEditorMode(mode);
          await _tabOperation(tester, controller.validateActive);
          await tester.pumpAndSettle();
          expect(blocked, findsOneWidget);
          expect(
            find.text('second\nhttps://example.com/html-occurrence.png'),
            findsNothing,
          );
        }
        expect(http.requests, [
          Uri.parse('https://example.com/html-occurrence.png'),
        ]);
      });
    },
  );

  testWidgets('Open completes after Discard disposes the initiating header', (
    tester,
  ) async {
    final menus = NativeMenuProbe(tester);
    final service = _GatedResourceService('picked.md');
    const picker = MethodChannel('plugins.flutter.io/file_selector');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      picker,
      (_) async => ['picked.md'],
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        picker,
        null,
      );
      if (!service.release.isCompleted) service.release.complete();
    });
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        startupPathProvider.overrideWithValue(null),
        workspaceServiceProvider.overrideWithValue(service),
        workspaceFileMonitorProvider.overrideWithValue(
          _SearchTestFileMonitor(),
        ),
        localSettingsStoreProvider.overrideWithValue(_MemorySettingsStore()),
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
    final controller = container.read(workspaceControllerProvider.notifier);
    await _tabOperation(tester, controller.createMarkdownFile);
    controller.updateActiveText('# Discardable draft');
    container.read(appRouterProvider).go('/workspace');
    await tester.pumpAndSettle();
    final button = find.byKey(const ValueKey('header-open-menu'));
    final initiatingHeader = tester.element(button);
    await tester.tap(button);
    await tester.pump();
    menus.select(l10n.openMarkdownFile);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.discard));
    await pumpUntil(
      tester,
      () => service.entered.isCompleted && !initiatingHeader.mounted,
      operation: 'dispose the dirty document header during Open',
    );
    expect(container.read(workspaceControllerProvider).workspace, isNull);
    service.release.complete();
    await pumpUntil(tester, () {
      final live = container.read(workspaceControllerProvider);
      return !live.isLoading && live.activeBuffer?.filePath == 'picked.md';
    }, operation: 'finish the authorized Open');
    expect(find.byKey(const ValueKey('workspace-page-frame')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Recent reveals the new workspace after its row is disposed behind Local History',
    (tester) async {
      NativeMenuProbe(tester);
      final fixture = Directory.systemTemp.createTempSync(
        'busymark-recent-retained-',
      );
      addTearDown(() => fixture.deleteSync(recursive: true));
      final destination = File(p.join(fixture.path, 'replacement.md'))
        ..writeAsStringSync('# Replacement');
      final service = _GatedResourceService(destination.path);
      addTearDown(() {
        if (!service.release.isCompleted) service.release.complete();
      });
      final historyStore = MemoryLocalHistoryStore();
      await historyStore.capture(
        LocalHistoryCaptureRequest(
          path: p.join(fixture.path, 'deleted.md'),
          displayName: 'Deleted document',
          source: 'retained needle',
          format: TextFormatMetadata.utf8Lf,
          capturedAt: DateTime.now().toUtc(),
          reason: LocalHistoryCaptureReason.saved,
        ),
        const LocalHistoryPolicy(),
      );
      await historyStore.markDeleted(
        p.join(fixture.path, 'deleted.md'),
        recursive: false,
      );
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          startupPathProvider.overrideWithValue('first.md'),
          workspaceServiceProvider.overrideWithValue(service),
          workspaceFileMonitorProvider.overrideWithValue(
            _SearchTestFileMonitor(),
          ),
          localSettingsStoreProvider.overrideWithValue(_MemorySettingsStore()),
          localHistoryStoreProvider.overrideWithValue(historyStore),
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
      await pumpUntil(
        tester,
        () => find
            .byKey(const ValueKey('workspace-page-frame'))
            .evaluate()
            .isNotEmpty,
        operation: 'open the starting document',
      );
      await container.read(localHistoryControllerProvider.notifier).refresh();
      final session = container.read(searchSessionProvider.notifier);
      session.openHistory();
      session.query('retained needle');
      await _waitForSearchCondition(
        tester,
        () => container.read(searchSessionProvider).results.isNotEmpty,
      );
      final result = container.read(searchSessionProvider).results.single;
      final resultRow = find.byKey(ValueKey(result.identity));
      await tester.tap(resultRow);
      await tester.pump(kDoubleTapMinTime + const Duration(milliseconds: 1));
      await tester.tap(resultRow);
      await _waitForSearchCondition(
        tester,
        () => find.byType(LocalHistoryComparisonView).evaluate().isNotEmpty,
      );
      expect(
        find.byKey(const ValueKey('local-history-panel-header')),
        findsNothing,
      );
      session.close(restoreFocus: false);

      final recent = RecentResource(
        path: destination.path,
        kind: 'singleMarkdown',
        lastOpenedAt: DateTime.now(),
      );
      final controller = container.read(workspaceControllerProvider.notifier);
      await controller.recordRecentResource(recent);
      await tester.pumpAndSettle();
      await _chooseNativeSidebar(tester, l10n.recent);
      final recentRow = find.byKey(
        ValueKey(RecentSearchResult(recent).identity),
      );
      final initiatingRow = tester.element(recentRow);
      await tester.tap(recentRow);
      await pumpUntil(
        tester,
        () => service.entered.isCompleted,
        operation: 'start opening from Recent',
      );
      await container
          .read(appSettingsControllerProvider.notifier)
          .removeRecentWorkspace(recent.identity);
      await tester.pumpAndSettle();
      expect(initiatingRow.mounted, isFalse);
      expect(find.byType(LocalHistoryComparisonView), findsOneWidget);

      service.release.complete();
      await pumpUntil(tester, () {
        final live = container.read(workspaceControllerProvider);
        return !live.isLoading &&
            live.activeBuffer?.filePath == destination.path &&
            container.read(localHistoryControllerProvider).selectedRevisionId ==
                null;
      }, operation: 'reveal the Recent document and retire the comparison');
      expect(find.byType(LocalHistoryComparisonView), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Open uses the native Markdown and folder choosers', (
    tester,
  ) async {
    final fixture = Directory.systemTemp.createTempSync('busymark-open-menu-');
    addTearDown(() => fixture.deleteSync(recursive: true));
    final document = File(p.join(fixture.path, 'picked.md'))
      ..writeAsStringSync('# Picked');
    final service = _StartupWorkspaceService();
    final menus = NativeMenuProbe(tester);
    final calls = <String>[];
    const picker = MethodChannel('plugins.flutter.io/file_selector');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(picker, (
      call,
    ) async {
      calls.add(call.method);
      return switch (call.method) {
        'openFile' => [document.path],
        'getDirectoryPath' => fixture.path,
        _ => throw StateError(call.method),
      };
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        picker,
        null,
      ),
    );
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
    for (final (label, expectedPath) in [
      (l10n.openMarkdownFile, document.path),
      (l10n.openFolderOrWritersideProject, fixture.path),
    ]) {
      await tester.tap(find.byKey(const ValueKey('header-open-menu')));
      await tester.pumpAndSettle();
      menus.select(label);
      await _waitForSearchCondition(
        tester,
        () => service.openedPath == expectedPath,
      );
      await tester.pumpAndSettle();
    }
    expect(calls, ['openFile', 'getDirectoryPath']);
    expect(find.byKey(const ValueKey('workspace-page-frame')), findsOneWidget);
  });

  testWidgets('Welcome reveals its remapped Sidebar View in a narrow window', (
    tester,
  ) async {
    final menus = NativeMenuProbe(tester);
    await tester.binding.setSurfaceSize(const Size(530, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final settings = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(
            sidebarVisible: false,
            shortcutOverrides: {
              BusyMarkCommandIds.sidebarViewSelector: const BusyMarkKeyBinding(
                LogicalKeyboardKey.f6,
              ),
            },
          )
          .toJson();
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(settings),
        ],
        child: const BusyMarkApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.f6);
    await pumpUntil(
      tester,
      () => menus.isOpen,
      operation: 'reveal Welcome sidebar on keydown',
    );
    expect(menus.entries.map((row) => row['label']), [
      l10n.recent,
      l10n.clipboardHistory,
      l10n.bookmarks,
    ]);
    expect(menus.entries.first['selected'], isTrue);
    expect(menus.entries.last['selected'], isNot(true));
    expect(menus.entries.map((row) => row['mnemonic']), ['E', 'B', 'M']);
    expect(find.text(l10n.home), findsOneWidget);
    expect(find.byTooltip('${l10n.sidebarViewMenu} (F6)'), findsOneWidget);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.f6);
    menus.close();
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('workspace-content-view-menu')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Recent is a separate global sidebar view', (tester) async {
    final menus = NativeMenuProbe(tester);
    const startupPath = 'test/fixtures/markdown/basic.md';
    final recentDirectory = Directory.systemTemp.createTempSync(
      'busymark-recent-docs-',
    );
    final recentPath = recentDirectory.path;
    addTearDown(() => recentDirectory.deleteSync(recursive: true));
    final service = _StartupWorkspaceService();
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(
            recentWorkspaces: [
              RecentResource(
                path: recentPath,
                kind: 'markdownFolder',
                lastOpenedAt: DateTime(2026, 1, 2),
              ),
            ],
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
    await tester.pump();
    for (var i = 0; i < 10; i += 1) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(service.openedPath, startupPath);
    expect(find.text(l10n.openMarkdownFile), findsNothing);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyO);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyO);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    expect(menus.contains(l10n.openMarkdownFile), isTrue);
    expect(menus.contains(l10n.recent), isFalse);
    expect(menus.contains(p.basename(recentPath)), isFalse);
    menus.close();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('workspace-sidebar-view-menu')));
    await tester.pumpAndSettle();
    expect(
      menus.entries.singleWhere((entry) => entry['selected'] == true)['label'],
      l10n.outline,
    );
    expect(
      menus.entries.singleWhere(
        (entry) => entry['label'] == l10n.recent,
      )['mnemonic'],
      'E',
    );
    menus.select(l10n.recent);
    await tester.pumpAndSettle();
    expect(find.text(p.basename(recentPath)), findsOneWidget);
    expect(service.openedPath, startupPath);
    final search = container.read(searchSessionProvider.notifier);
    search.open(category: SearchCategory.recent);
    await tester.pumpAndSettle();
    search.close();
    await tester.pumpAndSettle();
    expect(find.text(p.basename(recentPath)), findsOneWidget);

    await tester.tap(find.text(p.basename(recentPath)));
    await _waitForSearchCondition(
      tester,
      () => service.openedPath == recentPath,
    );
    await tester.pumpAndSettle();

    expect(service.openedPath, recentPath);
    expect(find.text(l10n.openMarkdownFile), findsNothing);
  });

  testWidgets('recent workspace menus support pointer and keyboard actions', (
    tester,
  ) async {
    const recentPath = '/tmp/busymark-recent-actions';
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
            recentWorkspaces: [
              RecentResource(
                path: recentPath,
                kind: 'markdownFolder',
                lastOpenedAt: DateTime(2026, 1, 2),
              ),
            ],
          )
          .toJson();
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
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
    await container
        .read(appSettingsControllerProvider.notifier)
        .waitUntilLoaded();
    await tester.pumpAndSettle();

    final recentLabel = find.text('busymark-recent-actions');
    expect(recentLabel, findsOneWidget);
    final recentRow = find
        .ancestor(
          of: recentLabel,
          matching: find.byWidgetPredicate(
            (w) => w is BusyMarkSidebarRecordRow,
          ),
        )
        .first;
    final nativeMenus = NativeMenuProbe(tester);
    expect(
      find.descendant(of: recentRow, matching: find.byTooltip(l10n.actions)),
      findsNothing,
    );
    await tester.tap(recentRow, buttons: kSecondaryMouseButton);
    await tester.pumpAndSettle();
    expect(nativeMenus.matching(l10n.openInFiles), hasLength(1));
    expect(nativeMenus.matching(l10n.copyPath), hasLength(1));
    expect(nativeMenus.matching(l10n.removeFromRecent), hasLength(1));

    await nativeMenus.activate(l10n.copyPath);
    await tester.pumpAndSettle();
    expect(clipboardText, recentPath);

    await tester.tap(recentRow, buttons: kSecondaryMouseButton);
    await tester.pumpAndSettle();
    expect(nativeMenus.matching(l10n.removeFromRecent), hasLength(1));
    nativeMenus.close();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.f10);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.f10);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    expect(nativeMenus.matching(l10n.removeFromRecent), hasLength(1));
    nativeMenus.close();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    await tester.tap(recentRow, buttons: kSecondaryMouseButton);
    await tester.pumpAndSettle();
    await nativeMenus.activate(l10n.removeFromRecent);
    await tester.pumpAndSettle();

    expect(recentLabel, findsNothing);
    expect(
      container.read(appSettingsControllerProvider).recentWorkspaces,
      isEmpty,
    );
    expect(AppSettings.fromJson(settingsStore.value).recentWorkspaces, isEmpty);
  });

  testWidgets('shared Markdown image renderer resolves local images', (
    tester,
  ) async {
    final temp = Directory.systemTemp.createTempSync('busymark_preview_image_');
    try {
      File('${temp.path}/logo.png').writeAsBytesSync(
        base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAFgwJ/l8Kz3wAAAABJRU5ErkJggg==',
        ),
      );
      final markdown = File('${temp.path}/image.md')
        ..writeAsStringSync('# Image\n\n![Logo](logo.png)\n');

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MarkdownImageView(
              source: 'logo.png',
              alt: 'Logo',
              activeFilePath: markdown.path,
              workspaceRoot: temp.path,
              writersideRoot: null,
              imagesDir: 'images',
              allowRemoteImages: true,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(Image), findsOneWidget);
      expect(find.text('logo.png'), findsNothing);
    } finally {
      temp.deleteSync(recursive: true);
    }
  });

  testWidgets('blocked remote image keeps compact accessible details', (
    tester,
  ) async {
    final source =
        'https://example.com/images/${'featured-article-photograph-' * 12}.png';
    const alt = 'Portrait of W. S. Gilbert';
    final semantics = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: MarkdownImagePermissionScope(
                resolve: (_, _, _) => MarkdownImageActions(
                  allowed: false,
                  openMenu: (_, _, _) async {},
                ),
                child: MarkdownImageView(
                  source: source,
                  alt: alt,
                  activeFilePath: 'doc.md',
                  workspaceRoot: null,
                  writersideRoot: null,
                  imagesDir: 'images',
                  maxHeight: 120,
                  preferredHeight: 96,
                ),
              ),
            ),
          ),
        ),
      );
      final image = find.byType(MarkdownImageView);
      expect(find.text(l10n.remoteImageBlocked), findsOneWidget);
      expect(find.byIcon(BusyMarkGlyphs.imageBlocked), findsOneWidget);
      expect(find.byIcon(BusyMarkGlyphs.imageMissing), findsNothing);
      expect(find.byType(Image), findsNothing);
      expect(find.byType(Scrollable), findsNothing);
      expect(find.textContaining(source), findsNothing);
      expect(tester.getSize(image).height, lessThan(60));
      expect(find.byIcon(BusyMarkGlyphs.downArrow), findsNothing);
      expect(
        _findExcludedTooltip(l10n.remoteImageBlockedTooltip),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('${l10n.remoteImageBlocked}\n$alt\n$source'),
        findsOneWidget,
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: tester.getCenter(image));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Text>(find.text(l10n.remoteImageBlocked))
            .style
            ?.decoration,
        TextDecoration.underline,
      );
      expect(find.text(l10n.remoteImageBlockedTooltip), findsOneWidget);
      expect(find.textContaining(source), findsNothing);
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets(
    'shared Markdown image renderer resolves absolute paths with spaces',
    (tester) async {
      final temp = Directory.systemTemp.createTempSync(
        'busymark_preview_image_space_',
      );
      try {
        final image = File('${temp.path}/Screenshot From 2026.png')
          ..writeAsBytesSync(
            base64Decode(
              'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAFgwJ/l8Kz3wAAAABJRU5ErkJggg==',
            ),
          );
        final markdown = File('${temp.path}/image.md')
          ..writeAsStringSync('# Image\n\n![Screenshot](${image.path})\n');

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: busyMarkLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: MarkdownImageView(
                source: image.path,
                alt: 'Screenshot',
                activeFilePath: markdown.path,
                workspaceRoot: temp.path,
                writersideRoot: null,
                imagesDir: 'images',
                allowRemoteImages: true,
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(Image), findsOneWidget);
        expect(find.text(image.path), findsNothing);
      } finally {
        temp.deleteSync(recursive: true);
      }
    },
  );

  testWidgets(
    'shared Markdown image renderer resolves absolute paths outside workspace',
    (tester) async {
      final workspace = Directory.systemTemp.createTempSync(
        'busymark_preview_image_workspace_',
      );
      final outside = Directory.systemTemp.createTempSync(
        'busymark_preview_image_outside_',
      );
      try {
        final image = File('${outside.path}/outside.png')
          ..writeAsBytesSync(
            base64Decode(
              'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAFgwJ/l8Kz3wAAAABJRU5ErkJggg==',
            ),
          );
        final markdown = File('${workspace.path}/image.md')
          ..writeAsStringSync('# Image\n\n![Outside](${image.path})\n');

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: busyMarkLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: MarkdownImageView(
                source: image.path,
                alt: 'Outside',
                activeFilePath: markdown.path,
                workspaceRoot: workspace.path,
                writersideRoot: null,
                imagesDir: 'images',
                allowRemoteImages: true,
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(Image), findsOneWidget);
        expect(find.textContaining(image.path), findsNothing);
      } finally {
        workspace.deleteSync(recursive: true);
        outside.deleteSync(recursive: true);
      }
    },
  );

  testWidgets('shared Markdown image renderer resolves Snap real-home paths', (
    tester,
  ) async {
    final root = Directory.systemTemp.createTempSync(
      'busymark_preview_image_snap_home_',
    );
    try {
      final realHome = Directory(p.join(root.path, 'real-home'))..createSync();
      final snapHome = Directory(p.join(root.path, 'snap-home'))..createSync();
      final downloads = Directory(p.join(realHome.path, 'Downloads'))
        ..createSync();
      File(p.join(downloads.path, 'example.jpg')).writeAsBytesSync(
        base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAFgwJ/l8Kz3wAAAABJRU5ErkJggg==',
        ),
      );
      debugLocalImageEnvironmentOverride = {
        'SNAP_REAL_HOME': realHome.path,
        'HOME': snapHome.path,
      };
      addTearDown(() {
        debugLocalImageEnvironmentOverride = null;
      });

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: MarkdownImageView(
              source: '~/Downloads/example.jpg',
              alt: 'Example',
              activeFilePath: 'Untitled.md',
              workspaceRoot: null,
              writersideRoot: null,
              imagesDir: 'images',
              allowRemoteImages: true,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(Image), findsOneWidget);
      expect(find.textContaining('~/Downloads/example.jpg'), findsNothing);
    } finally {
      debugLocalImageEnvironmentOverride = null;
      root.deleteSync(recursive: true);
    }
  });

  testWidgets('shared Markdown image renderer resolves local SVG images', (
    tester,
  ) async {
    final temp = Directory.systemTemp.createTempSync('busymark_preview_svg_');
    try {
      File('${temp.path}/logo.svg').writeAsStringSync(
        '<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16">'
        '<rect width="16" height="16" fill="#3584e4"/>'
        '</svg>',
      );
      final markdown = File('${temp.path}/image.md')
        ..writeAsStringSync('# Image\n\n![Logo](logo.svg)\n');

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MarkdownImageView(
              source: 'logo.svg',
              alt: 'Logo',
              activeFilePath: markdown.path,
              workspaceRoot: temp.path,
              writersideRoot: null,
              imagesDir: 'images',
              allowRemoteImages: true,
            ),
          ),
        ),
      );

      expect(find.byType(SvgPicture), findsNothing);
      await _pumpUntilFound(tester, find.byType(SvgPicture));

      expect(find.textContaining('logo.svg'), findsNothing);
      expect(find.byType(SvgPicture), findsOneWidget);
    } finally {
      temp.deleteSync(recursive: true);
    }
  });

  testWidgets('shared Markdown image renderer rejects oversized local SVGs', (
    tester,
  ) async {
    final temp = Directory.systemTemp.createTempSync(
      'busymark_preview_svg_oversized_',
    );
    try {
      final padding = ''.padRight(1024 * 1024, 'x');
      File('${temp.path}/oversized.svg').writeAsStringSync(
        '<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16">'
        '<!--$padding--><rect width="16" height="16" fill="#3584e4"/>'
        '</svg>',
      );
      final markdown = File('${temp.path}/image.md')
        ..writeAsStringSync('# Image\n\n![Large](oversized.svg)\n');

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MarkdownImageView(
              source: 'oversized.svg',
              alt: 'Large',
              activeFilePath: markdown.path,
              workspaceRoot: temp.path,
              writersideRoot: null,
              imagesDir: 'images',
              allowRemoteImages: true,
            ),
          ),
        ),
      );
      await _pumpUntilFound(tester, find.textContaining('oversized.svg'));

      expect(find.byType(SvgPicture), findsNothing);
      expect(find.textContaining('oversized.svg'), findsOneWidget);
    } finally {
      temp.deleteSync(recursive: true);
    }
  });

  testWidgets(
    'shared Markdown image renderer sanitizes embedded SVG image data',
    (tester) async {
      final temp = Directory.systemTemp.createTempSync(
        'busymark_preview_svg_data_',
      );
      try {
        final embeddedSvg = Uri.encodeComponent(
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 8 8">'
          '<rect width="8" height="8" fill="#ffffff"/>'
          '</svg>',
        );
        File('${temp.path}/badge.svg').writeAsStringSync(
          '<svg xmlns="http://www.w3.org/2000/svg" '
          'xmlns:xlink="http://www.w3.org/1999/xlink" '
          'width="20" height="20">'
          '<rect width="20" height="20" fill="#0e8420"/>'
          '<image x="2" y="2" width="16" height="16" '
          'xlink:href="data:image/svg+xml,$embeddedSvg"/>'
          '</svg>',
        );
        final markdown = File('${temp.path}/image.md')
          ..writeAsStringSync('# Image\n\n![Badge](badge.svg)\n');

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: busyMarkLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: MarkdownImageView(
                source: 'badge.svg',
                alt: 'Badge',
                activeFilePath: markdown.path,
                workspaceRoot: temp.path,
                writersideRoot: null,
                imagesDir: 'images',
                allowRemoteImages: true,
              ),
            ),
          ),
        );
        await _pumpUntilFound(tester, find.byType(SvgPicture));

        expect(tester.takeException(), isNull);
        expect(find.byType(SvgPicture), findsOneWidget);
        expect(find.textContaining('badge.svg'), findsNothing);
      } finally {
        temp.deleteSync(recursive: true);
      }
    },
  );

  testWidgets('shared Markdown image renderer renders generated SVG badges', (
    tester,
  ) async {
    final temp = Directory.systemTemp.createTempSync(
      'busymark_preview_svg_badge_',
    );
    try {
      final embeddedIcon = Uri.encodeComponent(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">'
        '<defs><style>.cls-1{fill:#fff}</style></defs>'
        '<path class="cls-1" d="M18.03 18.03l5.95-5.95-5.95-2.65v8.6z"/>'
        '</svg>',
      );
      File('${temp.path}/badge.svg').writeAsStringSync(
        '<svg xmlns="http://www.w3.org/2000/svg" '
        'xmlns:xlink="http://www.w3.org/1999/xlink" '
        'width="197.9" height="20">'
        '<clipPath id="round">'
        '<rect width="197.9" height="20" rx="3" fill="#fff"/>'
        '</clipPath>'
        '<g clip-path="url(#round)">'
        '<rect width="80.8" height="20" fill="#555"/>'
        '<rect x="80.8" width="117.1" height="20" fill="#0e8420"/>'
        '</g>'
        '<g fill="#fff" text-anchor="middle" font-size="110">'
        '<image x="5" y="3" width="14" height="14" '
        'xlink:href="data:image/svg+xml,$embeddedIcon"/>'
        '<text x="499" y="150" fill="#010101" fill-opacity=".3" '
        'transform="scale(0.1)" textLength="538" lengthAdjust="spacing">'
        'BusyMark'
        '</text>'
        '<text x="499" y="140" transform="scale(0.1)" '
        'textLength="538" lengthAdjust="spacing">'
        'BusyMark'
        '</text>'
        '<text x="1383.5" y="150" fill="#010101" fill-opacity=".3" '
        'transform="scale(0.1)" textLength="1071" lengthAdjust="spacing">'
        'latest/beta 0.1.1+1'
        '</text>'
        '<text x="1383.5" y="140" transform="scale(0.1)" '
        'textLength="1071" lengthAdjust="spacing">'
        'latest/beta 0.1.1+1'
        '</text>'
        '</g>'
        '</svg>',
      );
      final markdown = File('${temp.path}/image.md')
        ..writeAsStringSync('# Image\n\n![Badge](badge.svg)\n');

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: DefaultTextStyle.merge(
              style: const TextStyle(
                decoration: TextDecoration.underline,
                fontStyle: FontStyle.italic,
              ),
              child: MarkdownImageView(
                source: 'badge.svg',
                alt: 'Badge',
                activeFilePath: markdown.path,
                workspaceRoot: temp.path,
                writersideRoot: null,
                imagesDir: 'images',
                allowRemoteImages: true,
              ),
            ),
          ),
        ),
      );
      await _pumpUntilFound(tester, find.byType(SvgPicture));

      expect(tester.takeException(), isNull);
      expect(find.byType(SvgPicture), findsOneWidget);
      expect(find.text('BusyMark'), findsOneWidget);
      expect(find.text('latest/beta 0.1.1+1'), findsOneWidget);
      expect(find.textContaining('badge.svg'), findsNothing);
      final badgeText = tester.widget<Text>(find.text('BusyMark'));
      expect(badgeText.style?.fontStyle, FontStyle.normal);
      expect(badgeText.style?.decoration, isNot(TextDecoration.underline));
      final iconRight = tester.getTopRight(find.byType(SvgPicture)).dx;
      final textLeft = tester.getTopLeft(find.text('BusyMark')).dx;
      expect(textLeft, greaterThan(iconRight + 2));
    } finally {
      temp.deleteSync(recursive: true);
    }
  });
}
