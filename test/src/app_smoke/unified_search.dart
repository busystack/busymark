part of '../app_smoke_test.dart';

void _registerUnifiedSearch(AppLocalizationsEn l10n) {
  testWidgets(
    'unified search scopes, query isolation and explicit shortcut destinations',
    (tester) async {
      final harness = await _pumpSearchRegression(tester, {
        'a.md': '# Alpha\nneedle alpha\n',
        'b.md': '# Beta\nneedle beta\n',
      });
      final container = harness.container;
      final session = container.read(searchSessionProvider.notifier);
      expect(session.categories, [
        SearchCategory.file,
        SearchCategory.workspace,
        SearchCategory.outline,
        SearchCategory.documents,
        SearchCategory.recent,
        SearchCategory.bookmarks,
        SearchCategory.clipboard,
        SearchCategory.localHistory,
        SearchCategory.actions,
      ]);
      Future<void> shortcut(
        LogicalKeyboardKey key, {
        bool shift = false,
        bool alt = false,
        bool search = true,
      }) async {
        final focusRequest = container.read(searchSessionProvider).focusRequest;
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        if (alt) await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
        await tester.sendKeyEvent(key);
        if (alt) await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
        if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pump();
        expect(
          container.read(searchSessionProvider).focusRequest,
          focusRequest + (search ? 1 : 0),
        );
      }

      final query = find.descendant(
        of: find.byKey(const ValueKey('shared-search-query')),
        matching: find.byType(TextField),
      );
      session.close();
      await tester.pump();
      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is TextField &&
              widget.controller is BusyMarkSourceEditingController,
        ),
      );
      await shortcut(LogicalKeyboardKey.keyF);
      expect(
        container.read(searchSessionProvider).category,
        SearchCategory.file,
      );
      await tester.enterText(query, 'needle');
      await _waitForSearchCondition(
        tester,
        () => !container.read(searchSessionProvider).searching,
      );
      expect(container.read(searchSessionProvider).results, hasLength(1));
      // Dropdown Enter and Escape belong to the popup before search dismissal.
      await tester.tap(find.byKey(const ValueKey('search-category')));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(container.read(searchSessionProvider).active, isTrue);
      tester
          .widget<TextButton>(
            find.descendant(
              of: find.byKey(const ValueKey('search-category')),
              matching: find.byType(TextButton),
            ),
          )
          .focusNode!
          .requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text(l10n.searchWorkspaceTextCategory), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text(l10n.searchWorkspaceTextCategory), findsNothing);
      expect(container.read(searchSessionProvider).active, isTrue);
      await shortcut(LogicalKeyboardKey.keyF, shift: true);
      expect(
        container.read(searchSessionProvider).category,
        SearchCategory.workspace,
      );
      expect(container.read(searchSessionProvider).query, '');
      await tester.enterText(query, 'needle');
      await _waitForSearchCondition(
        tester,
        () => !container.read(searchSessionProvider).searching,
      );
      expect(container.read(searchSessionProvider).results, hasLength(2));
      await shortcut(LogicalKeyboardKey.keyP, shift: true);
      expect(
        container.read(searchSessionProvider).category,
        SearchCategory.actions,
      );
      await tester.enterText(query, 'Bold');
      await _waitForSearchCondition(
        tester,
        () => !container.read(searchSessionProvider).searching,
      );
      expect(
        container
            .read(searchSessionProvider)
            .results
            .whereType<ActionSearchResult>()
            .any((r) => r.command.id == 'editor.bold'),
        isTrue,
      );
      expect(
        container
            .read(searchSessionProvider)
            .sourceSnapshot(
              container.read(workspaceControllerProvider).activeBuffer,
            )
            .result
            .options
            .query,
        '',
      );
      expect(
        container.read(workspaceControllerProvider).activeText,
        '# Alpha\nneedle alpha\n',
      );
      await shortcut(LogicalKeyboardKey.keyF);
      expect(
        container.read(searchSessionProvider).category,
        SearchCategory.file,
      );
      expect(
        container.read(searchSessionProvider).category,
        SearchCategory.file,
      );
      expect(container.read(searchSessionProvider).query, 'needle');
      await shortcut(LogicalKeyboardKey.keyD, shift: true);
      expect(
        container.read(searchSessionProvider).category,
        SearchCategory.documents,
      );
      await tester.enterText(query, 'b.md');
      await _waitForSearchCondition(
        tester,
        () => !container.read(searchSessionProvider).searching,
      );
      expect(container.read(searchSessionProvider).error, isNull);
      expect(
        (container.read(searchSessionProvider).results.single
                as DocumentSearchResult)
            .document
            .filePath,
        endsWith('/b.md'),
      );
      await _executeViewCommand(tester, BusyMarkCommandIds.sidebarOutline);
      await tester.pumpAndSettle();
      expect(container.read(searchSessionProvider).active, isFalse);
      expect(
        find.byKey(const ValueKey('workspace-sidebar-outline-tree')),
        findsOneWidget,
      );
      expect(
        FocusManager.instance.primaryFocus?.debugLabel,
        'Outline navigation',
      );
      session.open(category: SearchCategory.outline);
      await tester.pump();
      expect(
        container.read(searchSessionProvider).category,
        SearchCategory.outline,
      );
      await shortcut(LogicalKeyboardKey.keyR, shift: true);
      expect(
        container.read(searchSessionProvider).category,
        SearchCategory.recent,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(container.read(searchSessionProvider).active, isFalse);
      await tester.tap(find.byTooltip(l10n.search));
      await tester.pump();
      expect(
        container.read(searchSessionProvider).category,
        SearchCategory.recent,
      );
      session.close();
      container
          .read(workspaceControllerProvider.notifier)
          .updateActiveEditorMode(DocumentViewModePreference.editor);
      await container
          .read(appSettingsControllerProvider.notifier)
          .setDocumentViewMode(DocumentViewModePreference.editor);
      await tester.pumpAndSettle();
      await tester.tap(
        find
            .byWidgetPredicate(
              (widget) =>
                  widget is TextField &&
                  widget.controller is BusyMarkWysiwygTextController,
            )
            .first,
      );
      await shortcut(LogicalKeyboardKey.keyF);
      expect(
        container.read(searchSessionProvider).category,
        SearchCategory.file,
      );
      container.read(appRouterProvider).go('/');
      await tester.pumpAndSettle();
      expect(
        container.read(workspaceControllerProvider).activeBuffer,
        isNotNull,
      );
      expect(session.categories, [
        SearchCategory.recent,
        SearchCategory.bookmarks,
        SearchCategory.clipboard,
        SearchCategory.actions,
      ]);
      session.open(category: SearchCategory.actions);
      await tester.pump();
      expect(session.commandTarget, isNull);
      container.read(searchSessionProvider.notifier).close();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets(
    'unified Actions formats captured Source selection and rejects a later selection',
    (tester) async {
      final harness = await _pumpSearchRegression(tester, {
        'a.md': 'cat dog\n',
      });
      final container = harness.container;
      container.read(searchSessionProvider.notifier).close();
      await tester.pump();
      final source = _searchSourceController(tester);
      final editor = find.byWidgetPredicate(
        (widget) => widget is TextField && identical(widget.controller, source),
      );
      tester.widget<TextField>(editor).focusNode!.requestFocus();
      await tester.pump();
      source.selection = const TextSelection(baseOffset: 0, extentOffset: 3);
      await tester.pump();
      Future<void> actions() async {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pump();
        await tester.enterText(
          find.descendant(
            of: find.byKey(const ValueKey('shared-search-query')),
            matching: find.byType(TextField),
          ),
          'Bold',
        );
        await _waitForSearchCondition(
          tester,
          () => !container.read(searchSessionProvider).searching,
        );
      }

      await actions();
      final target = container
          .read(searchSessionProvider.notifier)
          .commandTarget;
      expect(target, isNotNull);
      expect(target!.context, isNotNull);
      expect(
        target.isCurrent(container.read(workspaceControllerProvider)),
        isTrue,
        reason: 'Captured Source target must remain valid after query editing',
      );
      expect(
        container.read(searchSessionProvider).results.map((r) => r.identity),
        ['editor.bold'],
      );
      expect(
        container
            .read(busyMarkCommandRegistryProvider)
            .canExecuteInContext('editor.bold', target.context),
        isTrue,
      );
      final original = container.read(workspaceControllerProvider).activeText;
      expect(original, 'cat dog\n');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _waitForSearchCondition(
        tester,
        () =>
            container.read(workspaceControllerProvider).activeText ==
            '**cat** dog\n',
      );
      expect(container.read(searchSessionProvider).active, isFalse);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await _waitForSearchCondition(
        tester,
        () =>
            container.read(workspaceControllerProvider).activeText == original,
      );
      source.selection = const TextSelection(baseOffset: 0, extentOffset: 3);
      await tester.pump();
      await actions();
      source.selection = const TextSelection(baseOffset: 4, extentOffset: 7);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(container.read(workspaceControllerProvider).activeText, original);
      expect(container.read(searchSessionProvider).active, isTrue);
      container.read(searchSessionProvider.notifier).close();
      await tester.pump();
      tester.widget<TextField>(editor).focusNode!.requestFocus();
      await tester.pump();
      await actions();
      final query = find.descendant(
        of: find.byKey(const ValueKey('shared-search-query')),
        matching: find.byType(TextField),
      );
      await tester.enterText(query, 'Save');
      final controller = container.read(workspaceControllerProvider.notifier);
      controller.updateDocumentText(
        container.read(workspaceControllerProvider).activeBufferId!,
        'later edit\n',
      );
      await _waitForSearchCondition(
        tester,
        () => !container.read(searchSessionProvider).searching,
      );
      final save = container
          .read(searchSessionProvider)
          .results
          .whereType<ActionSearchResult>()
          .singleWhere((r) => r.command.id == BusyMarkCommandIds.save);
      final saveRow = find.byKey(ValueKey(save.identity));
      container
          .read(searchSessionProvider.notifier)
          .select(
            container
                .read(searchSessionProvider)
                .results
                .indexWhere((r) => r.identity == save.identity),
          );
      await _waitForSearchCondition(
        tester,
        () =>
            saveRow.evaluate().isNotEmpty &&
            tester.widget<BusyMarkSidebarRecordRow>(saveRow).onTap == null,
      );
      expect(
        tester
                .widget<BusyMarkSidebarRecordRow>(
                  find.byKey(ValueKey(save.identity)),
                )
                .onTap !=
            null,
        isFalse,
      );
      tester.widget<TextField>(query).focusNode!.requestFocus();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(container.read(searchSessionProvider).active, isTrue);
      expect(
        container.read(workspaceControllerProvider).activeText,
        'later edit\n',
      );
      container.read(searchSessionProvider.notifier).close();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets(
    'unified search overlay retains source controller and initial hidden sidebar',
    (tester) async {
      final harness = await _pumpSearchRegression(tester, {'a.md': 'needle\n'});
      final container = harness.container;
      container.read(searchSessionProvider.notifier).close();
      await container
          .read(appSettingsControllerProvider.notifier)
          .setSidebarVisible(false);
      await tester.pump();
      final source = _searchSourceController(tester);
      source.selection = const TextSelection(baseOffset: 1, extentOffset: 4);
      tester.view.physicalSize = const Size(600, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      container
          .read(searchSessionProvider.notifier)
          .open(category: SearchCategory.file);
      await tester.pump();
      expect(identical(_searchSourceController(tester), source), isTrue);
      expect(
        source.fullSelection,
        const TextSelection(baseOffset: 1, extentOffset: 4),
      );
      expect(find.byKey(const ValueKey('search-category')), findsOneWidget);
      expect(
        container.read(appSettingsControllerProvider).sidebarVisible,
        isFalse,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(container.read(searchSessionProvider).active, isFalse);
      expect(
        container.read(appSettingsControllerProvider).sidebarVisible,
        isFalse,
      );
      container.read(searchSessionProvider.notifier).close();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets('header Search button toggles the expanded search field', (
    tester,
  ) async {
    final service = _StartupWorkspaceService();
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(_MemorySettingsStore()),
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
    for (var i = 0; i < 20; i += 1) {
      await tester.pumpAndSettle();
      if (find
          .byKey(const ValueKey('workspace-page-frame'))
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }
    expect(find.byKey(const ValueKey('workspace-page-frame')), findsWidgets);

    final initialTextFields = find.byType(TextField).evaluate().length;
    final editorFocus = tester
        .widget<EditableText>(find.byType(EditableText).first)
        .focusNode;
    editorFocus.requestFocus();
    await tester.pump();
    Finder headerButton(String tooltip) => find.byWidgetPredicate(
      (widget) =>
          widget is IconButton &&
          (widget.tooltip == tooltip ||
              widget.tooltip?.startsWith('$tooltip (') == true),
    );

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(find.byType(TextField).evaluate().length, initialTextFields + 1);
    expect(headerButton(l10n.home), findsOneWidget);
    expect(headerButton(l10n.back), findsNothing);
    expect(headerButton(l10n.validate), findsNothing);
    expect(
      headerButton('${l10n.contentViewMenu} (Ctrl+Shift+F10)'),
      findsNothing,
    );
    await _expectNeutralHeaderControl(tester, l10n.search, selected: true);

    await tester.tap(headerButton(l10n.search));
    await tester.pumpAndSettle();
    expect(find.byType(TextField).evaluate().length, initialTextFields);
    expect(headerButton(l10n.home), findsOneWidget);
    expect(headerButton(l10n.back), findsNothing);
    expect(editorFocus.hasFocus, isTrue);
    expect(headerButton(l10n.validate), findsOneWidget);
    expect(
      headerButton('${l10n.contentViewMenu} (Ctrl+Shift+F10)'),
      findsOneWidget,
    );

    await tester.tap(headerButton(l10n.search));
    await tester.pumpAndSettle();
    expect(find.byType(TextField).evaluate().length, initialTextFields + 1);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(find.byType(TextField).evaluate().length, initialTextFields + 1);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(TextField).evaluate().length, initialTextFields);
    expect(editorFocus.hasFocus, isTrue);
  });

  testWidgets(
    'workspace search awaits non-active file reads without blocking builds',
    (tester) async {
      final service = _DeferredWorkspaceSearchService();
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
          systemAccentColorProvider.overrideWith((ref) => const Stream.empty()),
          workspaceFileMonitorProvider.overrideWith(
            (ref) => _SearchTestFileMonitor(),
          ),
          localSettingsStoreProvider.overrideWithValue(settingsStore),
          workspaceServiceProvider.overrideWithValue(service),
          startupPathProvider.overrideWithValue(
            _DeferredWorkspaceSearchService.activePath,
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
      for (var i = 0; i < 20; i += 1) {
        await tester.pump(const Duration(milliseconds: 100));
        if (find
            .byKey(const ValueKey('workspace-page-frame'))
            .evaluate()
            .isNotEmpty) {
          break;
        }
      }

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'needle');
      await tester.pump(const Duration(milliseconds: 150));
      await _waitForSearchCondition(tester, () => service.searchReadCount == 1);
      expect(service.searchReadCount, 1);
      expect(
        find.byKey(const ValueKey('workspace-search-progress')),
        findsOneWidget,
      );

      service.completeSearchRead('Delayed needle result');
      await _waitForSearchCondition(
        tester,
        () => find.text('Delayed needle result').evaluate().isNotEmpty,
      );

      expect(
        find.byKey(const ValueKey('workspace-search-progress')),
        findsNothing,
      );
      expect(find.text('Delayed needle result'), findsOneWidget);

      final settings = container.read(appSettingsControllerProvider);
      await container
          .read(appSettingsControllerProvider.notifier)
          .setWordWrap(!settings.wordWrap);
      await tester.pump();

      expect(service.searchReadCount, 1);
      expect(find.text('Delayed needle result'), findsOneWidget);

      final activeBuffer = container
          .read(workspaceControllerProvider)
          .activeBuffer!;
      container
          .read(workspaceControllerProvider.notifier)
          .updateDocumentEditorState(
            activeBuffer.id,
            activeBuffer.editorState.copyWith(
              selection: const TextSelection.collapsed(offset: 3),
              scrollOffset: 24,
            ),
          );
      await tester.pump(const Duration(milliseconds: 150));

      expect(service.searchReadCount, 1);
      expect(find.text('Delayed needle result'), findsOneWidget);

      container
          .read(workspaceControllerProvider.notifier)
          .updateActiveText(
            '# Active needle document\n',
            sourceFilePath: _DeferredWorkspaceSearchService.activePath,
          );
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump();

      await _waitForSearchCondition(tester, () => service.searchReadCount == 2);
      expect(service.searchReadCount, 2);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets(
    'document text native submit uses exact payload and selected sidebar occurrence',
    (tester) async {
      final session = await _pumpSearchRegression(tester, {
        'a.md': 'cat\n cat \n cat \n',
      });
      session.container
          .read(searchSessionProvider.notifier)
          .open(category: SearchCategory.file);
      final queryField = find.descendant(
        of: find.byKey(const ValueKey('shared-search-query')),
        matching: find.byType(TextField),
      );
      await tester.enterText(queryField, ' cat ');
      await _waitForSearchCondition(
        tester,
        () => session.container.read(searchSessionProvider).results.isNotEmpty,
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _waitForSearchCondition(
        tester,
        () => _searchSourceController(tester).searchResult.totalMatchCount == 2,
      );
      await _waitForSearchCondition(
        tester,
        () => find.text(l10n.searchResultLine('a.md', 3)).evaluate().isNotEmpty,
      );
      expect(
        ProviderScope.containerOf(
          tester.element(find.byType(BusyMarkApp)),
        ).read(searchSessionProvider).query,
        ' cat ',
      );
      await tester.tap(find.text(l10n.searchResultLine('a.md', 3)));
      await _waitForSearchCondition(
        tester,
        () =>
            _searchSourceController(tester).searchResult.currentMatchIndex == 1,
      );
      expect(
        _searchSourceController(tester).fullSelection,
        const TextSelection(baseOffset: 10, extentOffset: 15),
      );
      await tester.enterText(
        find.byKey(const ValueKey('source-search-replacement')),
        ' dog ',
      );
      await tester.pump();
      await tester.tap(find.byTooltip(l10n.sourceSearchReplaceCurrent));
      await _waitForSearchCondition(
        tester,
        () =>
            session.container.read(workspaceControllerProvider).activeText ==
            'cat\n cat \n dog \n',
      );
      await tester.enterText(queryField, ' ');
      await _waitForSearchCondition(
        tester,
        () => session.container.read(searchSessionProvider).results.isNotEmpty,
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _waitForSearchCondition(
        tester,
        () =>
            _searchSourceController(tester).searchResult.options.query == ' ' &&
            _searchSourceController(tester).searchResult.totalMatchCount == 4,
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets(
    'workspace search preserves query and lands on unopened destination',
    (tester) async {
      final session = await _pumpSearchRegression(tester, {
        'a.md': 'First file\n',
        'b.md': 'Before\nsecond needle result\n',
      });
      session.container.read(searchSessionProvider.notifier).query('needle');
      await _waitForSearchCondition(
        tester,
        () => find.text('second needle result').evaluate().isNotEmpty,
      );
      await tester.tap(find.text('second needle result'));
      await _waitForSearchCondition(
        tester,
        () =>
            session.container
                .read(workspaceControllerProvider)
                .activeBuffer
                ?.filePath
                ?.endsWith('/b.md') ==
            true,
      );
      await _waitForSearchCondition(
        tester,
        () =>
            _searchSourceController(tester).fullSelection ==
            const TextSelection(baseOffset: 14, extentOffset: 20),
      );
      final source = _searchSourceController(tester);
      await _waitForSearchCondition(
        tester,
        () => source.searchResult.matches.any(
          (match) => match.fullStart == 14 && match.fullEnd == 20,
        ),
      );
      expect(
        source.fullSelection,
        const TextSelection(baseOffset: 14, extentOffset: 20),
      );
      expect(session.container.read(searchSessionProvider).query, 'needle');
      await _waitForSearchCondition(
        tester,
        () => find.text('second needle result').evaluate().isNotEmpty,
      );
      expect(
        ProviderScope.containerOf(
          tester.element(find.byType(BusyMarkApp)),
        ).read(searchSessionProvider).query,
        'needle',
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  for (final resourceChange in [
    'unchanged',
    'reopened',
    'changed',
    'deleted',
  ]) {
    testWidgets(
      'workspace result resolves a closed clean tab: $resourceChange',
      (tester) async {
        final sources = {
          'a.md': 'Before\noriginal needle result\n',
          'b.md': '# B\n',
        };
        final harness = await _pumpSearchRegression(tester, sources);
        final container = harness.container;
        final controller = container.read(workspaceControllerProvider.notifier);
        final original = container
            .read(workspaceControllerProvider)
            .activeBuffer!;
        await controller.openActiveFile(
          '${_SearchRegressionService.root}/b.md',
        );
        harness.container.read(searchSessionProvider.notifier).query('needle');
        await _waitForSearchCondition(
          tester,
          () =>
              !container.read(searchSessionProvider).searching &&
              container.read(searchSessionProvider).results.isNotEmpty,
        );
        final result =
            container.read(searchSessionProvider).results.single
                as TextSearchResult;
        expect(result.match.bufferId, original.id);
        final generation = container.read(searchSessionProvider).generation;
        expect(await controller.closeDocumentBuffer(original.id), isTrue);
        await tester.pump();
        expect(
          container
              .read(workspaceControllerProvider)
              .bufferForPath(original.filePath!),
          isNull,
        );
        if (resourceChange == 'changed') {
          sources['a.md'] = 'Changed needle content\n';
        }
        if (resourceChange == 'deleted') sources.remove('a.md');
        if (resourceChange == 'reopened') {
          expect(await controller.openActiveFile(original.filePath!), isTrue);
          await controller.openActiveFile(
            '${_SearchRegressionService.root}/b.md',
          );
        }
        await tester.pump(const Duration(milliseconds: 200));
        expect(container.read(searchSessionProvider).generation, generation);
        expect(
          identical(
            container.read(searchSessionProvider).results.single,
            result,
          ),
          isTrue,
        );
        await tester.tap(find.text('original needle result'));
        if (resourceChange == 'unchanged' || resourceChange == 'reopened') {
          await _waitForSearchCondition(
            tester,
            () =>
                container
                        .read(workspaceControllerProvider)
                        .activeBuffer
                        ?.filePath ==
                    original.filePath &&
                _searchSourceController(tester).fullSelection ==
                    const TextSelection(baseOffset: 16, extentOffset: 22),
          );
          expect(
            container.read(workspaceControllerProvider).activeText,
            sources['a.md'],
          );
          expect(
            container
                .read(workspaceControllerProvider)
                .documentBuffers
                .where((b) => b.filePath == original.filePath),
            hasLength(1),
          );
        } else {
          await _waitForSearchCondition(
            tester,
            () => find
                .text(l10n.commandUnavailableInContext)
                .evaluate()
                .isNotEmpty,
          );
          expect(
            _searchSourceController(tester).fullSelection,
            isNot(const TextSelection(baseOffset: 16, extentOffset: 22)),
          );
          expect(
            container.read(workspaceControllerProvider).activeText,
            resourceChange == 'changed' ? sources['a.md'] : sources['b.md'],
          );
        }
        expect(container.read(searchSessionProvider).query, 'needle');
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      },
    );
  }

  testWidgets(
    'cancelled closed-tab result cannot navigate or publish feedback',
    (tester) async {
      final harness = await _pumpSearchRegression(tester, {
        'a.md': 'original needle result\n',
        'b.md': '# B\n',
      });
      final container = harness.container;
      final controller = container.read(workspaceControllerProvider.notifier);
      final original = container
          .read(workspaceControllerProvider)
          .activeBuffer!;
      await controller.openActiveFile('${_SearchRegressionService.root}/b.md');
      final destination = container
          .read(workspaceControllerProvider)
          .activeBuffer!;
      harness.container.read(searchSessionProvider.notifier).query('needle');
      await _waitForSearchCondition(
        tester,
        () =>
            !container.read(searchSessionProvider).searching &&
            container.read(searchSessionProvider).results.isNotEmpty,
      );
      expect(await controller.closeDocumentBuffer(original.id), isTrue);
      final started = Completer<void>();
      final release = Completer<void>();
      addTearDown(() {
        if (!release.isCompleted) release.complete();
      });
      (container.read(workspaceServiceProvider) as _SearchRegressionService)
          .beforeLoad = (path) async {
        if (path == original.filePath) {
          started.complete();
          await release.future;
        }
      };
      await tester.tap(find.text('original needle result'));
      await _waitForSearchCondition(tester, () => started.isCompleted);
      container
          .read(searchSessionProvider.notifier)
          .open(category: SearchCategory.actions);
      release.complete();
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      expect(
        container.read(workspaceControllerProvider).activeBufferId,
        destination.id,
      );
      expect(
        container
            .read(workspaceControllerProvider)
            .bufferForPath(original.filePath!),
        isNull,
      );
      expect(
        container.read(searchSessionProvider).category,
        SearchCategory.actions,
      );
      expect(
        find.ancestor(
          of: find.text(l10n.commandUnavailableInContext),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Semantics && widget.properties.liveRegion == true,
          ),
        ),
        findsNothing,
      );
      expect(
        container.read(workspaceControllerProvider).activeText,
        destination.text,
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets('workspace search observes edits to inactive buffers', (
    tester,
  ) async {
    final session = await _pumpSearchRegression(tester, {
      'a.md': 'First file\n',
      'b.md': 'disk needle\n',
    });
    final controller = session.container.read(
      workspaceControllerProvider.notifier,
    );
    await controller.openActiveFile('${_SearchRegressionService.root}/b.md');
    await tester.pump();
    final buffer = session.container
        .read(workspaceControllerProvider)
        .activeBuffer!;
    controller.updateDocumentText(buffer.id, 'unsaved needle\n');
    await controller.openActiveFile('${_SearchRegressionService.root}/a.md');
    await tester.pump();
    session.container.read(searchSessionProvider.notifier).query('needle');
    await _waitForSearchCondition(
      tester,
      () => find.text('unsaved needle').evaluate().isNotEmpty,
    );
    expect(find.text('disk needle'), findsNothing);
    controller.updateDocumentText(buffer.id, 'removed\n');
    await _waitForSearchCondition(
      tester,
      () => find.text(l10n.noResults).evaluate().isNotEmpty,
    );
    controller.updateDocumentText(buffer.id, 'added needle\n');
    await _waitForSearchCondition(
      tester,
      () => find.text('added needle').evaluate().isNotEmpty,
    );
    await tester.tap(find.text('added needle'));
    await _waitForSearchCondition(
      tester,
      () =>
          _searchSourceController(tester).fullSelection ==
          const TextSelection(baseOffset: 6, extentOffset: 12),
    );
    expect(session.container.read(searchSessionProvider).query, 'needle');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets(
    'workspace search reports limits and continues into later files',
    (tester) async {
      final session = await _pumpSearchRegression(tester, {
        'a.md': List.generate(80, (i) => 'needle $i').join('\n'),
        'b.md': 'later needle\n',
      });
      session.container.read(searchSessionProvider.notifier).query('needle');
      await _waitForSearchCondition(
        tester,
        () => find.text(l10n.workspaceSearchShowMore).evaluate().isNotEmpty,
      );
      expect(find.text(l10n.workspaceSearchIncomplete), findsOneWidget);
      await tester.tap(find.text(l10n.workspaceSearchShowMore));
      await _waitForSearchCondition(
        tester,
        () => find
            .byKey(const ValueKey('workspace-search-progress'))
            .evaluate()
            .isEmpty,
      );
      expect(find.text(l10n.workspaceSearchIncomplete), findsNothing);
      final sidebarList = find.byKey(const ValueKey('sidebar-search-results'));
      final scrollable = find
          .descendant(of: sidebarList, matching: find.byType(Scrollable))
          .first;
      await tester.scrollUntilVisible(
        find.text('later needle'),
        400,
        scrollable: scrollable,
        maxScrolls: 60,
      );
      expect(find.text('later needle'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets(
    'workspace search keeps skipped-file feedback for literal punctuation',
    (tester) async {
      final session = await _pumpSearchRegression(
        tester,
        {
          'a.md': 'active\n',
          'large.md': 'large needle',
          'unreadable.md': 'needle',
        },
        oversized: {'large.md'},
        unreadable: {'unreadable.md'},
      );
      session.container.read(searchSessionProvider.notifier).query('needle');
      await _waitForSearchCondition(
        tester,
        () => find
            .textContaining(l10n.workspaceSearchSkippedFiles)
            .evaluate()
            .isNotEmpty,
      );
      expect(find.text(l10n.noResults), findsNothing);
      expect(find.textContaining('large.md\nunreadable.md'), findsOneWidget);
      session.container.read(searchSessionProvider.notifier).query('[');
      await _waitForSearchCondition(
        tester,
        () => !session.container.read(searchSessionProvider).searching,
      );
      expect(find.textContaining('large.md\nunreadable.md'), findsOneWidget);
      expect(session.container.read(searchSessionProvider).results, isEmpty);
      expect(find.text('Aa'), findsNothing);
      expect(find.text('W'), findsNothing);
      expect(find.text('.*'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets(
    'workspace search cancels rapid literal queries while UI keeps building',
    (tester) async {
      final session = await _pumpSearchRegression(tester, {
        'a.md': 'active\n',
        'b.md': '${'a' * 100}b\n',
      });
      session.container.read(searchSessionProvider.notifier).query('needle');
      await tester.pump();
      session.container.read(searchSessionProvider.notifier).query(r'^(a+)+$');
      await tester.pump(const Duration(milliseconds: 1));
      await session.container
          .read(appSettingsControllerProvider.notifier)
          .setWordWrap(false);
      await tester.pump();
      session.container.read(searchSessionProvider.notifier).query('active');
      await _waitForSearchCondition(
        tester,
        () =>
            !session.container.read(searchSessionProvider).searching &&
            find.text(l10n.searchResultLine('a.md', 1)).evaluate().isNotEmpty,
      );
      expect(
        find.byKey(const ValueKey('workspace-search-progress')),
        findsNothing,
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets(
    'workspace search replacement review loads an asynchronous plan',
    (tester) async {
      final session = await _pumpSearchRegression(tester, {
        'a.md': 'cat cat\n',
        'b.md': 'cat\n',
      });
      session.container.read(searchSessionProvider.notifier).query('cat');
      await _waitForSearchCondition(
        tester,
        () => find.text(l10n.workspaceReplace).evaluate().isNotEmpty,
      );
      await tester.tap(find.text(l10n.workspaceReplace));
      await tester.pumpAndSettle();
      final entry = find.descendant(
        of: find.byType(BusyMarkModalEditorScaffold),
        matching: find.byType(TextField),
      );
      await tester.enterText(entry, 'dog');
      await tester.tap(find.text(l10n.reviewReplacements));
      await _waitForSearchCondition(
        tester,
        () => find.text(l10n.applyReplacements).evaluate().isNotEmpty,
      );
      expect(find.text('cat → dog'), findsNWidgets(3));
      expect(find.byType(CheckboxListTile), findsNothing);
      final controls = find.byType(BusyMarkCheckbox);
      expect(controls, findsNWidgets(5));
      tester.widget<BusyMarkCheckbox>(controls.at(1)).onChanged!(false);
      await tester.pump();
      expect(tester.widget<BusyMarkCheckbox>(controls.first).value, isNull);
      tester.widget<BusyMarkCheckbox>(controls.first).onChanged!(false);
      tester.widget<BusyMarkCheckbox>(controls.at(3)).onChanged!(false);
      await tester.pump();
      final apply = find.byWidgetPredicate(
        (widget) =>
            widget is BusyMarkModalEditorScaffold &&
            widget.saveLabel == l10n.applyReplacements,
      );
      expect(tester.widget<BusyMarkModalEditorScaffold>(apply).onSave, isNull);
      tester.widget<BusyMarkCheckbox>(controls.at(2)).onChanged!(true);
      await tester.pump();
      expect(tester.widget<BusyMarkCheckbox>(controls.first).value, isNull);
      expect(tester.widget<BusyMarkCheckbox>(controls.at(1)).value, isFalse);
      expect(tester.widget<BusyMarkCheckbox>(controls.at(2)).value, isTrue);
      expect(
        tester.widget<BusyMarkModalEditorScaffold>(apply).onSave,
        isNotNull,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();
      expect(
        session.container.read(workspaceControllerProvider).activeText,
        'cat cat\n',
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets(
    'preview search highlights preserve Unicode offsets and literal case-insensitive matching',
    (tester) async {
      final harness = await _pumpSearchRegression(tester, {
        'a.md': 'İ needle Cat catalog .*\n',
      }, mode: DocumentViewModePreference.preview);
      bool hasHighlight(InlineSpan span, String text) =>
          span is TextSpan &&
          (span.text == text && span.style?.backgroundColor != null ||
              (span.children?.any((child) => hasHighlight(child, text)) ??
                  false));
      final session = harness.container.read(searchSessionProvider.notifier);
      for (final (query, highlighted) in [
        ('needle', ['needle']),
        ('cat', ['Cat', 'cat']),
        ('.*', ['.*']),
      ]) {
        session.query(query);
        await _waitForSearchCondition(
          tester,
          () => !harness.container.read(searchSessionProvider).searching,
        );
        await tester.pump();
        expect(
          harness.container.read(searchSessionProvider).results,
          hasLength(highlighted.length),
        );
        for (final text in highlighted) {
          expect(
            tester
                .widgetList<RichText>(find.byType(RichText))
                .any((rich) => hasHighlight(rich.text, text)),
            isTrue,
            reason:
                '$text must use the same literal, case-insensitive matching in Reading',
          );
        }
        expect(tester.takeException(), isNull);
      }
      expect(
        find.text('İ needle Cat catalog .*', findRichText: true),
        findsWidgets,
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets(
    'literal workspace search bounds malformed Markdown snippets around the match',
    (tester) async {
      final session = await _pumpSearchRegression(tester, {
        'a.md': 'Active document\n',
        'b.md': 'First line\n${'[' * 40000}needle\n',
      });
      session.container.read(searchSessionProvider.notifier).query('needle');
      await _waitForSearchCondition(
        tester,
        () => find.text(l10n.searchResultLine('b.md', 2)).evaluate().isNotEmpty,
      );
      final results = find.byKey(const ValueKey('sidebar-search-results'));
      final title = tester
          .widgetList<Text>(
            find.descendant(of: results, matching: find.byType(Text)),
          )
          .singleWhere((text) => text.data?.contains('needle') == true)
          .data!;
      expect(title.length, lessThanOrEqualTo(120));
      expect(title, startsWith('…'));
      expect(title, endsWith('needle'));
      expect(
        session.container.read(workspaceControllerProvider).documentBuffers,
        hasLength(1),
      );
      // Result titles are also formatted during unrelated workspace rebuilds.
      final rebuild = Stopwatch()..start();
      final settings = session.container.read(appSettingsControllerProvider);
      await session.container
          .read(appSettingsControllerProvider.notifier)
          .setWordWrap(!settings.wordWrap);
      await tester.pump();
      rebuild.stop();
      expect(rebuild.elapsed, lessThan(const Duration(seconds: 1)));
      expect(find.text(title), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets('preview search result clicks move preview scroll repeatedly', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(documentViewMode: DocumentViewModePreference.preview)
          .toJson();
    final service = _SearchWorkspaceService(
      [
        '# Search Scroll',
        '',
        '- **First [needle target](https://example.com)**',
        '',
        for (var index = 0; index < 60; index += 1) ...[
          'Filler paragraph $index keeps the preview tall enough to scroll.',
          '',
        ],
        '- `Second needle target`',
        '',
        for (var index = 0; index < 20; index += 1) ...[
          'Trailing paragraph $index keeps the second target away from the end.',
          '',
        ],
      ].join('\n'),
    );
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue('/tmp/search-scroll.md'),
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
      if (find
          .byKey(const ValueKey('workspace-page-frame'))
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'needle');
    await tester.pump(const Duration(milliseconds: 150));
    await _waitForSearchCondition(
      tester,
      () => find.text('Second needle target').evaluate().isNotEmpty,
    );

    expect(
      find.text('- **First [needle target](https://example.com)**'),
      findsNothing,
    );
    expect(find.text('- `Second needle target`'), findsNothing);
    expect(find.text('First needle target'), findsWidgets);
    expect(find.text('Second needle target'), findsWidgets);

    await _tapLeftmostText(tester, 'Second needle target');
    await tester.pump();
    await tester.pumpAndSettle();
    final secondRect = _previewTextRect(tester, 'Second needle target');
    expect(secondRect.top, greaterThan(40));
    expect(secondRect.bottom, lessThan(800));

    await _tapLeftmostText(tester, 'First needle target');
    await tester.pump();
    await tester.pumpAndSettle();
    final firstRect = _previewTextRect(tester, 'First needle target');
    expect(firstRect.top, greaterThan(40));
    expect(firstRect.bottom, lessThan(800));

    await _tapLeftmostText(tester, 'Second needle target');
    await _tapLeftmostText(tester, 'First needle target');
    await tester.pump();
    await tester.pumpAndSettle();
    final repeatedFirstRect = _previewTextRect(tester, 'First needle target');
    expect(repeatedFirstRect.top, greaterThan(40));
    expect(repeatedFirstRect.bottom, lessThan(800));
  });

  testWidgets('preview lazily builds large documents', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final source = List.generate(
      1200,
      (index) => 'Preview paragraph ${index + 1}',
    ).join('\n\n');
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(documentViewMode: DocumentViewModePreference.preview)
          .toJson();
    final service = _SearchWorkspaceService(source);
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue('/tmp/large-preview.md'),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const BusyMarkApp(),
      ),
    );
    for (var i = 0; i < 30; i += 1) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find
          .byKey(const ValueKey('preview-document-scroll'))
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }

    final previewList = tester.widget<ScrollablePositionedList>(
      find.byKey(const ValueKey('preview-document-scroll')),
    );
    expect(previewList.itemCount, 1200);
    expect(find.text('Preview paragraph 1200'), findsNothing);
    expect(
      find.textContaining('Preview paragraph').evaluate().length,
      lessThan(80),
    );

    previewList.itemScrollController!.jumpTo(index: 1199);
    await tester.pump();
    expect(find.text('Preview paragraph 1200'), findsOneWidget);
  });

  testWidgets('preview search result clicks scroll to code block matches', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(documentViewMode: DocumentViewModePreference.preview)
          .toJson();
    final service = _SearchWorkspaceService(
      [
        '# Code Search',
        '',
        '```dart',
        "print('first code needle target');",
        '```',
        '',
        for (var index = 0; index < 60; index += 1) ...[
          'Filler paragraph $index keeps the preview tall enough to scroll.',
          '',
        ],
        '```dart',
        "print('second code needle target');",
        '```',
        '',
        for (var index = 0; index < 20; index += 1) ...[
          'Trailing paragraph $index keeps the second target away from the end.',
          '',
        ],
      ].join('\n'),
    );
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue('/tmp/search-code-scroll.md'),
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
      if (find
          .byKey(const ValueKey('workspace-page-frame'))
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'code needle');
    await tester.pump(const Duration(milliseconds: 150));
    await _waitForSearchCondition(
      tester,
      () => find
          .textContaining('second code needle target')
          .hitTestable()
          .evaluate()
          .isNotEmpty,
    );

    await _tapLeftmostText(tester, 'second code needle target');
    await tester.pump();
    await tester.pumpAndSettle();
    final secondRect = _previewTextRect(tester, 'second code needle target');
    expect(secondRect.top, greaterThan(40));
    expect(secondRect.bottom, lessThan(800));

    await _tapLeftmostText(tester, 'first code needle target');
    await tester.pump();
    await tester.pumpAndSettle();
    final firstRect = _previewTextRect(tester, 'first code needle target');
    expect(firstRect.top, greaterThan(40));
    expect(firstRect.bottom, lessThan(800));
  });

  testWidgets('preview search result click lands on paragraph after lists', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    const target = 'An application factory is also available:';
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(documentViewMode: DocumentViewModePreference.preview)
          .toJson();
    final service = _SearchWorkspaceService(_technicalReadmeSearchSource());
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue('/tmp/search-readme-scroll.md'),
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
      if (find
          .byKey(const ValueKey('workspace-page-frame'))
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'ac');
    await tester.pump(const Duration(milliseconds: 150));
    await _waitForSearchCondition(
      tester,
      () => find.textContaining(target).hitTestable().evaluate().isNotEmpty,
    );

    await _tapLeftmostText(tester, target);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    final rect = _previewTextRect(tester, target);
    final offset = _largestScrollableOffset(tester);
    expect(rect.top, greaterThan(40));
    expect(rect.bottom, lessThan(800), reason: 'rect=$rect offset=$offset');
  });
}

// The sidebar repeats the matched text and remains visible even if Preview
// never moves. Only a rendered match inside the document proves navigation.
Rect _previewTextRect(WidgetTester tester, String text) {
  final viewport = find.byKey(const ValueKey('preview-document-scroll'));
  final rendered = find.descendant(
    of: viewport,
    matching: find.textContaining(text, findRichText: true),
  );
  expect(rendered, findsWidgets, reason: 'Preview did not reveal "$text"');
  final rect = tester.getRect(rendered.first);
  expect(tester.getRect(viewport).overlaps(rect), isTrue);
  return rect;
}
