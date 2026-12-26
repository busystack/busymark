part of '../app_smoke_test.dart';

void _registerKeyboardShortcuts(AppLocalizationsEn l10n) {
  testWidgets(
    'configuration content selector preserves letters and rejects unavailable view responses',
    (tester) async {
      const source = '<settings/>\n';
      final harness = await _pumpSearchRegression(tester, {
        'a.md': '# Document\n',
        'settings.cfg': source,
      });
      final container = harness.container;
      container.read(searchSessionProvider.notifier).close(restoreFocus: false);
      expect(
        await container
            .read(workspaceControllerProvider.notifier)
            .openActiveFile('${_SearchRegressionService.root}/settings.cfg'),
        isTrue,
      );
      await tester.pumpAndSettle();
      final packets = <Map>[];
      var rejectedIndex = 0;
      const channel = MethodChannel('busymark/native_menus');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        if (call.method == 'dismiss') return true;
        packets.add(call.arguments as Map);
        // A stale or invalid native response must also respect availability.
        return rejectedIndex;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      for (final index in [0, 2, 3]) {
        rejectedIndex = index;
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.f10);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pumpAndSettle();
        final entries = (packets.last['entries'] as List).cast<Map>();
        expect(entries.map((e) => e['mnemonic']), ['E', 'S', 'R', 'D']);
        expect(entries.map((e) => e['enabled']), [false, true, false, false]);
        expect(
          container
              .read(workspaceControllerProvider)
              .activeBuffer!
              .editorState
              .mode,
          DocumentViewModePreference.source,
        );
        expect(container.read(workspaceControllerProvider).activeText, source);
      }
      final commands = container.read(busyMarkCommandRegistryProvider);
      for (final id in [
        BusyMarkCommandIds.viewEditor,
        BusyMarkCommandIds.viewReading,
        BusyMarkCommandIds.viewSplit,
      ]) {
        expect(await commands.execute(id), isFalse, reason: id);
      }
      expect(packets, hasLength(3));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'focused Source opens its context menu with Shift+F10 and Menu, excluding Ctrl+Shift+F10',
    (tester) async {
      final harness = await _pumpSearchRegression(tester, {
        'a.md': '# Keyboard context\n',
      });
      final container = harness.container;
      container.read(searchSessionProvider.notifier).close(restoreFocus: false);
      await tester.pumpAndSettle();
      final source = tester
          .widgetList<TextField>(find.byType(TextField))
          .singleWhere(
            (field) => field.controller is BusyMarkSourceEditingController,
          );
      // Do not tap: keyboard-only focus must also create the text toolbar.
      source.focusNode!.requestFocus();
      await tester.pumpAndSettle();
      expect(source.focusNode!.hasFocus, isTrue);
      final menus = NativeMenuProbe(tester);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.f10);
      await pumpUntil(
        tester,
        () => menus.isOpen,
        operation: 'open the focused Source context menu on keydown',
      );
      await tester.sendKeyUpEvent(LogicalKeyboardKey.f10);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      expect(menus.contains(l10n.selectAll), isTrue);
      expect(menus.contains(l10n.source), isFalse);
      menus.close();
      await tester.pumpAndSettle();
      expect(source.focusNode!.hasFocus, isTrue);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.f10);
      await pumpUntil(
        tester,
        () => menus.isOpen,
        operation: 'open Content View without opening a text context menu',
      );
      expect(menus.entries.map((entry) => entry['mnemonic']), [
        'E',
        'S',
        'R',
        'D',
      ]);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.f10);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(menus.isOpen, isTrue);
      expect(menus.packets, hasLength(2));
      menus.close();
      await tester.pumpAndSettle();
      expect(source.focusNode!.hasFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
      await pumpUntil(
        tester,
        () => menus.isOpen,
        operation: 'open the focused Source context menu with Menu',
      );
      expect(menus.contains(l10n.selectAll), isTrue);
      expect(menus.packets, hasLength(3));
      menus.close();
      await tester.pumpAndSettle();
      expect(source.focusNode!.hasFocus, isTrue);
      expect(
        container.read(workspaceControllerProvider).activeText,
        '# Keyboard context\n',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'selector Settings show effective opener bindings and preserve unrelated overrides',
    (tester) async {
      final harness = await _pumpSearchRegression(tester, {
        'a.md': '# Document\n',
      });
      final container = harness.container;
      container.read(searchSessionProvider.notifier).close(restoreFocus: false);
      await tester.pumpAndSettle();
      openKeyboardShortcutsSettings(
        tester.element(find.byType(WorkspaceScreen)),
      );
      await tester.pumpAndSettle();
      Future<void> badge(String id, String expected) async {
        await _revealShortcutRow(tester, id);
        final row = find.byKey(ValueKey('shortcut-edit-$id'));
        final value = tester.widget<BusyMarkKeyboardShortcutBadge>(
          find.descendant(
            of: row,
            matching: find.byType(BusyMarkKeyboardShortcutBadge),
          ),
        );
        expect(value.label, expected, reason: id);
      }

      await badge(BusyMarkCommandIds.sidebarViewSelector, 'Ctrl+Shift+F9');
      await badge(BusyMarkCommandIds.contentViewSelector, 'Ctrl+Shift+F10');
      await badge(BusyMarkCommandIds.sidebarFiles, 'Unassigned');
      await badge(BusyMarkCommandIds.viewEditor, 'Unassigned');
      final keymap = container.read(keymapControllerProvider.notifier);
      for (final assignment in [
        (
          BusyMarkCommandIds.save,
          const BusyMarkKeyBinding(LogicalKeyboardKey.f12),
        ),
        (
          BusyMarkCommandIds.sidebarViewSelector,
          const BusyMarkKeyBinding(LogicalKeyboardKey.f6),
        ),
        (
          BusyMarkCommandIds.contentViewSelector,
          const BusyMarkKeyBinding(LogicalKeyboardKey.f8),
        ),
      ]) {
        expect(
          (await keymap.update(
            assignment.$1,
            assignment.$2,
            expected: container
                .read(appSettingsControllerProvider)
                .shortcutOverrides,
          )).status,
          KeymapUpdateStatus.saved,
        );
      }
      await tester.pumpAndSettle();
      await badge(BusyMarkCommandIds.sidebarViewSelector, 'F6');
      await badge(BusyMarkCommandIds.contentViewSelector, 'F8');
      expect(
        (await keymap.update(
          BusyMarkCommandIds.contentViewSelector,
          null,
          expected: container
              .read(appSettingsControllerProvider)
              .shortcutOverrides,
        )).status,
        KeymapUpdateStatus.saved,
      );
      await tester.pumpAndSettle();
      await badge(BusyMarkCommandIds.contentViewSelector, 'Unassigned');
      await badge(BusyMarkCommandIds.sidebarViewSelector, 'F6');
      await badge(BusyMarkCommandIds.save, 'F12');
    },
  );

  for (final fail in [false, true]) {
    testWidgets(
      'prepared editor is visible during recent persistence failure=$fail',
      (tester) async {
        final settings = _GatedRecentSettingsStore(fail: fail);
        addTearDown(() {
          if (!settings.release.isCompleted) settings.release.complete();
        });
        final container = workspaceTestContainer(
          overrides: [
            ..._smokeAccentOverrides,
            localSettingsStoreProvider.overrideWithValue(settings),
            workspaceServiceProvider.overrideWithValue(
              _StartupWorkspaceService(),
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
        await _pumpUntilFound(
          tester,
          find.byKey(const ValueKey('workspace-page-frame')),
        );
        expect(settings.entered.isCompleted, isTrue);
        expect(settings.release.isCompleted, isFalse);
        expect(container.read(workspaceControllerProvider).isLoading, isFalse);
        expect(
          container.read(workspaceControllerProvider).activeText,
          '# Basic Markdown\n',
        );
        final search = container.read(searchSessionProvider.notifier);
        search.open(category: SearchCategory.file);
        search.query('Basic');
        await tester.runAsync(search.submit);
        await tester.pumpAndSettle();
        expect(
          container
              .read(searchSessionProvider)
              .results
              .whereType<TextSearchResult>(),
          isNotEmpty,
        );
        expect(
          find.byKey(const ValueKey('shared-search-query')),
          findsOneWidget,
        );
        search.close(restoreFocus: false);
        await tester.pumpAndSettle();
        var shutdownComplete = false;
        final shutdown = container
            .read(workspaceControllerProvider.notifier)
            .markCleanShutdown()
            .then((_) => shutdownComplete = true);
        await tester.pump();
        expect(shutdownComplete, isFalse);
        settings.release.complete();
        await tester.pump();
        if (fail) {
          expect(
            container.read(workspaceControllerProvider).message?.code,
            WorkspaceMessageCode.recentWorkspaceUpdateFailed,
          );
        } else {
          expect(settings.value['recentWorkspaces'], isNotEmpty);
        }
        await pumpUntil(
          tester,
          () => shutdownComplete,
          operation: 'settings shutdown barrier',
        );
        expect(shutdownComplete, isTrue);
        await shutdown;
        expect(
          container.read(workspaceControllerProvider).activeText,
          '# Basic Markdown\n',
        );
        expect(
          container.read(workspaceControllerProvider).message?.code,
          isNot(WorkspaceMessageCode.openFailed),
        );
        if (fail) {
          final message = container.read(workspaceControllerProvider).message!;
          final warning = 'Could not update Recent items: ${message.error}.';
          expect(find.text(warning), findsOneWidget);
          expect(
            busyMarkWorkspaceMessageStatusKind(message.code),
            BusyMarkStatusKind.warning,
          );
        }
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  for (final mode in [
    DocumentViewModePreference.source,
    DocumentViewModePreference.split,
  ]) {
    testWidgets(
      'effective Select All and Alt+Enter edit the full document in ${mode.name}',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final root = Directory.systemTemp.createTempSync(
          'busymark-effective-source-',
        );
        addTearDown(() => root.deleteSync(recursive: true));
        const original =
            '## Fold\nfirst hidden\nsecond hidden\n\n## Next\nbefore target after\n';
        final file = File('${root.path}/document.md')
          ..writeAsStringSync(original);
        final store = _MemorySettingsStore()
          ..value = AppSettings.defaults()
              .copyWith(autoSave: false, documentViewMode: mode)
              .toJson();
        final container = workspaceTestContainer(
          overrides: [
            ..._smokeAccentOverrides,
            localSettingsStoreProvider.overrideWithValue(store),
            localHistoryStoreProvider.overrideWithValue(
              MemoryLocalHistoryStore(),
            ),
            documentSessionStoreProvider.overrideWithValue(
              MemoryDocumentSessionStore(),
            ),
            documentRecoveryStoreProvider.overrideWithValue(
              MemoryDocumentRecoveryStore(),
            ),
            startupPathProvider.overrideWithValue(file.path),
          ],
        );
        addTearDown(container.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const BusyMarkApp(),
          ),
        );
        await _waitForSearchCondition(
          tester,
          () => find.byType(BusyMarkSourceEditor).evaluate().isNotEmpty,
        );
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<BusyMarkSourceEditor>(find.byType(BusyMarkSourceEditor))
              .searchSnapshot,
          isNotNull,
        );
        final source = _searchSourceController(tester);
        final field = tester.widget<TextField>(
          find.byWidgetPredicate(
            (w) => w is TextField && identical(w.controller, source),
          ),
        );
        final keymap = container.read(keymapControllerProvider.notifier);
        Map<String, BusyMarkKeyBinding?> current() =>
            container.read(appSettingsControllerProvider).shortcutOverrides;
        Future<void> press(
          LogicalKeyboardKey key, {
          bool control = false,
          bool alt = false,
          bool shift = false,
        }) async {
          field.focusNode!.requestFocus();
          await tester.pump();
          if (control) {
            await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
          }
          if (alt) await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
          if (shift) {
            await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          }
          await tester.sendKeyEvent(key);
          if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
          if (alt) await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
          if (control) {
            await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
          }
          await tester.pumpAndSettle();
        }

        expect(
          (await keymap.update(
            'text.selectAll',
            const BusyMarkKeyBinding(LogicalKeyboardKey.f8),
            expected: current(),
          )).status,
          KeymapUpdateStatus.saved,
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find
              .descendant(
                of: find.byType(BusyMarkSourceEditor),
                matching: find.byTooltip(
                  l10n.collapseKind(l10n.foldKindSection),
                ),
              )
              .first,
        );
        await tester.pumpAndSettle();
        expect(source.document.hiddenRanges.ranges, isNotEmpty);
        await press(LogicalKeyboardKey.f8);
        expect(
          source.fullSelection,
          const TextSelection(baseOffset: 0, extentOffset: original.length),
        );
        expect(source.fullText, original);
        await keymap.update('text.selectAll', null, expected: current());
        await tester.pumpAndSettle();
        source.fullSelection = const TextSelection.collapsed(offset: 0);
        await press(LogicalKeyboardKey.f8);
        expect(source.fullSelection, const TextSelection.collapsed(offset: 0));
        await press(LogicalKeyboardKey.keyA, control: true);
        expect(
          source.fullSelection,
          const TextSelection.collapsed(offset: 0),
          reason: 'No hidden platform default after unassignment',
        );
        await keymap.update(
          'text.selectAll',
          null,
          reset: true,
          expected: current(),
        );
        await tester.pumpAndSettle();
        await press(LogicalKeyboardKey.keyA, control: true);
        expect(
          source.fullSelection,
          const TextSelection(baseOffset: 0, extentOffset: original.length),
        );
        await tester.tap(
          find
              .descendant(
                of: find.byType(BusyMarkSourceEditor),
                matching: find.byTooltip(l10n.expandKind(l10n.foldKindSection)),
              )
              .first,
        );
        await tester.pumpAndSettle();
        expect(
          (await keymap.update(
            'editor.bold',
            const BusyMarkKeyBinding(LogicalKeyboardKey.enter, alt: true),
            expected: current(),
          )).status,
          KeymapUpdateStatus.saved,
        );
        await tester.pumpAndSettle();
        final start = original.indexOf('target');
        source.fullSelection = TextSelection(
          baseOffset: start,
          extentOffset: start + 6,
        );
        await press(LogicalKeyboardKey.enter, alt: true);
        final modified = original.replaceFirst('target', '**target**');
        expect(source.fullText, modified);
        expect(
          container.read(workspaceControllerProvider).activeText,
          modified,
        );
        await press(LogicalKeyboardKey.keyZ, control: true);
        expect(
          source.fullText,
          original,
          reason: 'Exactly one undo restores the complete document',
        );
        await press(LogicalKeyboardKey.keyZ, control: true, shift: true);
        expect(source.fullText, modified);
        // Plain Enter retains its existing input behavior and its own undo unit.
        source.fullSelection = TextSelection.collapsed(offset: modified.length);
        await press(LogicalKeyboardKey.enter);
        expect(source.fullText, '$modified\n');
        await press(LogicalKeyboardKey.keyZ, control: true);
        expect(source.fullText, modified);
        final workspace = container.read(workspaceControllerProvider.notifier);
        bool? saved;
        unawaited(workspace.saveActive().then((value) => saved = value));
        await _waitForSearchCondition(tester, () => saved != null);
        expect(saved, isTrue);
        await tester.pumpAndSettle();
        expect(file.readAsStringSync(), modified);
        final id = container.read(workspaceControllerProvider).activeBufferId!;
        bool? closed;
        unawaited(
          workspace.closeDocumentBuffer(id).then((value) => closed = value),
        );
        await _waitForSearchCondition(tester, () => closed != null);
        expect(closed, isTrue);
        unawaited(workspace.openPath(file.path));
        await _waitForSearchCondition(
          tester,
          () =>
              container.read(workspaceControllerProvider).activeText ==
              modified,
        );
        expect(file.readAsStringSync(), modified);
        expect(
          container.read(workspaceControllerProvider).activeText,
          modified,
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        container.dispose();
        await tester.pump(const Duration(seconds: 1));
      },
    );
  }

  testWidgets(
    'effective keymap changes Source execution, disables defaults and updates native metadata',
    (tester) async {
      final (:container) = await _pumpSearchRegression(tester, {
        'a.md': 'needle other',
      });
      final saveHandler = container
          .read(busyMarkCommandRegistryProvider)['file.save']!
          .execute;
      final keymap = container.read(keymapControllerProvider.notifier);
      Map<String, BusyMarkKeyBinding?> overrides() =>
          container.read(appSettingsControllerProvider).shortcutOverrides;
      expect(
        (await keymap.update(
          'editor.bold',
          const BusyMarkKeyBinding(
            LogicalKeyboardKey.keyB,
            control: true,
            alt: true,
          ),
          expected: overrides(),
        )).status,
        KeymapUpdateStatus.saved,
      );
      expect(
        container.read(busyMarkCommandRegistryProvider)['file.save']!.execute,
        same(saveHandler),
      );
      container.read(searchSessionProvider.notifier).close(restoreFocus: false);
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(
        find
            .descendant(
              of: find.byType(BusyMarkSourceEditor),
              matching: find.byType(TextField),
            )
            .first,
      );
      final source = _searchSourceController(tester);
      field.focusNode!.requestFocus();
      source.selection = const TextSelection(baseOffset: 0, extentOffset: 6);
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyB);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(
        container.read(workspaceControllerProvider).activeText,
        'needle other',
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyB);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(
        container.read(workspaceControllerProvider).activeText,
        '**needle** other',
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(
        container.read(workspaceControllerProvider).activeText,
        'needle other',
      );
      expect(
        (await keymap.update(
          'text.selectAll',
          null,
          expected: overrides(),
        )).status,
        KeymapUpdateStatus.saved,
      );
      await tester.pumpAndSettle();
      source.selection = const TextSelection.collapsed(offset: 2);
      field.focusNode!.requestFocus();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(
        source.fullSelection,
        const TextSelection.collapsed(offset: 2),
        reason: 'No fallthrough to DefaultTextEditingShortcuts',
      );
      await keymap.update('text.paste', null, expected: overrides());
      await tester.pumpAndSettle();
      var clipboardReads = 0;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.getData') {
            clipboardReads++;
          }
          if (call.method == 'Clipboard.getData') {
            return {'text': 'unexpected paste'};
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      field.focusNode!.requestFocus();
      final beforePaste = source.fullText;
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.insert);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(
        source.fullText,
        beforePaste,
        reason: 'Removing Paste also removes the platform Shift+Insert alias',
      );
      expect(clipboardReads, 0);
      expect(
        (await keymap.update(
          'view.source',
          null,
          expected: overrides(),
        )).status,
        KeymapUpdateStatus.saved,
      );
      expect(
        (await keymap.update(
          'search.find',
          const BusyMarkKeyBinding(LogicalKeyboardKey.f12),
          expected: overrides(),
        )).status,
        KeymapUpdateStatus.saved,
      );
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(container.read(searchSessionProvider).active, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.f12);
      await tester.pumpAndSettle();
      expect(
        container.read(searchSessionProvider).category,
        SearchCategory.file,
      );
      expect(container.read(searchSessionProvider).active, isTrue);
      BusyMarkPopupSelectorOption<SearchCategory> documentOption() => tester
          .widget<BusyMarkPopupSelector<SearchCategory>>(
            find.byKey(const ValueKey('search-category')),
          )
          .options
          .singleWhere((o) => o.value == SearchCategory.file);
      expect(documentOption().shortcut, 'F12');
      expect(documentOption().gtkAccelerator, 'F12');
      await tester.tap(find.byKey(const ValueKey('search-category')));
      await tester.pumpAndSettle();
      expect(find.text('F12'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(container.read(searchSessionProvider).active, isTrue);
      await keymap.update('search.find', null, expected: overrides());
      await tester.pumpAndSettle();
      expect(documentOption().shortcut, isNull);
      expect(documentOption().gtkAccelerator, isNull);
      final unchangedRequest = container
          .read(searchSessionProvider)
          .focusRequest;
      await tester.sendKeyEvent(LogicalKeyboardKey.f12);
      await tester.pump();
      expect(
        container.read(searchSessionProvider).focusRequest,
        unchangedRequest,
      );
      await keymap.update(
        'search.find',
        null,
        reset: true,
        expected: overrides(),
      );
      await tester.pumpAndSettle();
      expect(documentOption().shortcut, 'Ctrl+F');
      expect(documentOption().gtkAccelerator, '<Primary>f');
      expect(
        container
            .read(busyMarkCommandRegistryProvider)['view.source']!
            .shortcut,
        isNull,
      );
      await keymap.update(
        'file.newDocument',
        const BusyMarkKeyBinding(LogicalKeyboardKey.keyA, control: true),
        expected: overrides(),
      );
      await tester.pumpAndSettle();
      final queryField = tester.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey('shared-search-query')),
          matching: find.byType(TextField),
        ),
      );
      queryField.controller!.text = 'local query';
      queryField.focusNode!.requestFocus();
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(
        queryField.controller!.selection,
        const TextSelection(baseOffset: 0, extentOffset: 11),
      );
      expect(find.byType(Dialog), findsNothing);
      await keymap.update('file.newDocument', null, expected: overrides());
      expect(
        (await keymap.update(
          BusyMarkCommandIds.quickOpen,
          const BusyMarkKeyBinding(LogicalKeyboardKey.keyA, control: true),
          expected: overrides(),
        )).status,
        KeymapUpdateStatus.saved,
      );
      await tester.pumpAndSettle();
      queryField.controller!.selection = const TextSelection.collapsed(
        offset: 3,
      );
      final request = container.read(searchSessionProvider).focusRequest;
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(
        queryField.controller!.selection,
        const TextSelection(baseOffset: 0, extentOffset: 11),
      );
      expect(container.read(searchSessionProvider).focusRequest, request);
      expect(
        container.read(searchSessionProvider).category,
        SearchCategory.file,
      );
      final replacement = tester.widget<TextField>(
        find.byKey(const ValueKey('source-search-replacement')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('source-search-replacement')),
        'replacement',
      );
      replacement.controller!.selection = const TextSelection.collapsed(
        offset: 3,
      );
      final beforeReplacementInput = container
          .read(workspaceControllerProvider)
          .activeText;
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(
        replacement.controller!.selection,
        const TextSelection(baseOffset: 0, extentOffset: 11),
      );
      expect(container.read(searchSessionProvider).focusRequest, request);
      expect(
        container.read(workspaceControllerProvider).activeText,
        beforeReplacementInput,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'capture releases dispatch even when native key-up skips focus delivery',
    (tester) async {
      final harness = await _pumpSearchRegression(tester, {
        'a.md': 'unchanged',
      });
      final owner = Object();
      var candidates = 0;
      BusyMarkShortcutCapture.begin(
        owner,
        onCandidate: (_) {
          candidates++;
          BusyMarkShortcutCapture.end(owner);
        },
        onCancel: () {},
      );
      addTearDown(() => BusyMarkShortcutCapture.end(owner));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.f8);
      expect(candidates, 1);
      expect(BusyMarkShortcutCapture.suppressing, isTrue);
      // Reproduce the native hardware-only release, without a subsequent
      // FocusManager key message. The candidate must remain consumed while the
      // key is held, then dispatch must become available after release.
      HardwareKeyboard.instance.handleKeyEvent(
        const KeyUpEvent(
          physicalKey: PhysicalKeyboardKey.f8,
          logicalKey: LogicalKeyboardKey.f8,
          timeStamp: Duration.zero,
        ),
      );
      await tester.pump();
      expect(BusyMarkShortcutCapture.suppressing, isFalse);
      expect(
        harness.container.read(workspaceControllerProvider).activeText,
        'unchanged',
      );
    },
  );

  testWidgets(
    'capture suppresses the real workspace search route until key release',
    (tester) async {
      final harness = await _pumpSearchRegression(tester, {
        'a.md': 'selected text',
      });
      final container = harness.container;
      final session = container.read(searchSessionProvider.notifier);
      session.close(restoreFocus: false);
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(
        find
            .descendant(
              of: find.byType(BusyMarkSourceEditor),
              matching: find.byType(TextField),
            )
            .first,
      );
      field.focusNode!.requestFocus();
      field.controller!.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 8,
      );
      await tester.pump();
      final request = container.read(searchSessionProvider).focusRequest;
      final owner = Object();
      final candidates = <BusyMarkKeyBinding>[];
      addTearDown(() async {
        for (final key
            in HardwareKeyboard.instance.logicalKeysPressed.toList()) {
          await tester.sendKeyUpEvent(key);
        }
        BusyMarkShortcutCapture.end(owner);
      });
      BusyMarkShortcutCapture.begin(
        owner,
        onCandidate: candidates.add,
        onCancel: () => BusyMarkShortcutCapture.end(owner),
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyF);
      await tester.pump();
      expect(container.read(searchSessionProvider).active, isFalse);
      expect(candidates, [
        const BusyMarkKeyBinding(LogicalKeyboardKey.keyF, control: true),
      ]);
      BusyMarkShortcutCapture.end(owner);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(container.read(searchSessionProvider).focusRequest, request);
      expect(
        container.read(workspaceControllerProvider).activeText,
        'selected text',
      );
      expect(
        field.controller!.selection,
        const TextSelection(baseOffset: 0, extentOffset: 8),
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(container.read(searchSessionProvider).active, isTrue);
      expect(
        container.read(searchSessionProvider).category,
        SearchCategory.file,
      );
      expect(container.read(searchSessionProvider).focusRequest, request + 1);
    },
  );

  testWidgets(
    'shortcut Settings respects pending property edits before leaving the workspace',
    (tester) async {
      final harness = await _pumpSearchRegression(tester, {
        'a.md': 'Original text',
      });
      final container = harness.container;
      container.read(searchSessionProvider.notifier).close(restoreFocus: false);
      await tester.pumpAndSettle();
      final workspace = container.read(workspaceControllerProvider.notifier);
      var attempted = 0;
      final draft = workspace.propertyEdits.bind(
        'shortcut-settings-guard',
        '',
        (_) {
          attempted++;
          return false;
        },
      );
      workspace.propertyEdits.edit(draft, 'pending');
      await container
          .read(keymapControllerProvider.notifier)
          .update(
            BusyMarkCommandIds.keyboardShortcuts,
            const BusyMarkKeyBinding(
              LogicalKeyboardKey.keyK,
              control: true,
              alt: true,
            ),
            expected: container
                .read(appSettingsControllerProvider)
                .shortcutOverrides,
          );

      await tester.pumpAndSettle();
      expect(
        container
            .read(
              busyMarkCommandRegistryProvider,
            )[BusyMarkCommandIds.keyboardShortcuts]!
            .shortcut!
            .label,
        'Ctrl+Alt+K',
      );
      Future<void> openSettings() async {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pumpAndSettle();
      }

      await openSettings();
      expect(attempted, 1);
      expect(find.byType(KeyboardShortcutsSettings), findsNothing);
      expect(workspace.propertyEdits.hasPending, isTrue);
      expect(
        container.read(workspaceControllerProvider).activeText,
        'Original text',
      );
      workspace.propertyEdits.revert(draft);
      await openSettings();
      expect(find.byType(KeyboardShortcutsSettings), findsOneWidget);
      expect(
        container
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .queryParameters['returnTo'],
        'workspace',
      );
    },
  );

  testWidgets(
    'Actions keeps its captured target and selected command when a binding changes',
    (tester) async {
      final harness = await _pumpSearchRegression(tester, {
        'a.md': 'selected text',
      });
      final container = harness.container;
      final session = container.read(searchSessionProvider.notifier);
      session.close(restoreFocus: false);
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(
        find
            .descendant(
              of: find.byType(BusyMarkSourceEditor),
              matching: find.byType(TextField),
            )
            .first,
      );
      field.focusNode!.requestFocus();
      field.controller!.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 8,
      );
      await tester.pump();
      session.open(category: SearchCategory.actions);
      session.query('Bold');
      await tester.runAsync(session.submit);
      await tester.pumpAndSettle();
      final query = tester.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey('shared-search-query')),
          matching: find.byType(TextField),
        ),
      );
      query.focusNode!.requestFocus();
      await tester.pump();
      final focus = FocusManager.instance.primaryFocus;
      expect(focus, same(query.focusNode));
      final target = session.commandTarget;
      await container
          .read(keymapControllerProvider.notifier)
          .update(
            'editor.bold',
            const BusyMarkKeyBinding(
              LogicalKeyboardKey.keyB,
              control: true,
              alt: true,
            ),
            expected: {},
          );
      await tester.pumpAndSettle();
      expect(session.commandTarget, same(target));
      expect(
        target!.isCurrent(container.read(workspaceControllerProvider)),
        isTrue,
      );
      expect(FocusManager.instance.primaryFocus, same(focus));
      final state = container.read(searchSessionProvider);
      expect(state.results[state.selected].identity, 'editor.bold');
      expect(
        (state.results[state.selected] as ActionSearchResult).enabled,
        isTrue,
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is BusyMarkKeyboardShortcutBadge && w.label == 'Ctrl+Alt+B',
        ),
        findsOneWidget,
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _waitForSearchCondition(
        tester,
        () =>
            container.read(workspaceControllerProvider).activeText ==
            '**selected** text',
      );
      expect(
        container.read(workspaceControllerProvider).activeText,
        '**selected** text',
      );
    },
  );

  testWidgets('application reassignment receives a retired editor combination', (
    tester,
  ) async {
    final harness = await _pumpSearchRegression(tester, {'a.md': 'Text'});
    final container = harness.container;
    final keymap = container.read(keymapControllerProvider.notifier);
    container.read(searchSessionProvider.notifier).close(restoreFocus: false);
    Map<String, BusyMarkKeyBinding?> current() =>
        container.read(appSettingsControllerProvider).shortcutOverrides;
    await keymap.update('text.paste', null, expected: current());
    expect(
      (await keymap.update(
        'help.keyboardShortcuts',
        const BusyMarkKeyBinding(LogicalKeyboardKey.keyV, control: true),
        expected: current(),
      )).status,
      KeymapUpdateStatus.saved,
    );
    await tester.pumpAndSettle();
    tester
        .widget<TextField>(
          find
              .descendant(
                of: find.byType(BusyMarkSourceEditor),
                matching: find.byType(TextField),
              )
              .first,
        )
        .focusNode!
        .requestFocus();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(find.byType(KeyboardShortcutsSettings), findsOneWidget);
    expect(
      container
          .read(appRouterProvider)
          .routeInformationProvider
          .value
          .uri
          .queryParameters['returnTo'],
      'workspace',
    );
    expect(container.read(workspaceControllerProvider).activeText, 'Text');
    await keymap.update('help.keyboardShortcuts', null, expected: current());
    expect(
      (await keymap.update(
        'notes.sync',
        const BusyMarkKeyBinding(LogicalKeyboardKey.keyV, control: true),
        expected: current(),
      )).status,
      KeymapUpdateStatus.saved,
    );
    container.read(appRouterProvider).go('/workspace');
    await tester.pumpAndSettle();
    expect(
      container.read(busyMarkCommandRegistryProvider)['notes.sync']!.canExecute,
      isFalse,
    );
    var clipboardReads = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.getData') {
          clipboardReads++;
          return {'text': 'unexpected fallback'};
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final source = tester.widget<TextField>(
      find
          .descendant(
            of: find.byType(BusyMarkSourceEditor),
            matching: find.byType(TextField),
          )
          .first,
    );
    source.focusNode!.requestFocus();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(
      clipboardReads,
      0,
      reason:
          'A disabled replacement command must not fall through to unassigned Paste.',
    );
    expect(container.read(workspaceControllerProvider).activeText, 'Text');
  });

  testWidgets(
    'effective keymap replaces sidebar keypad aliases and tree deletion keys',
    (tester) async {
      final harness = await _pumpSearchRegression(tester, {
        'a.md': '# Heading\nText',
        'b.md': 'Other',
      });
      final container = harness.container;
      final keymap = container.read(keymapControllerProvider.notifier);
      Map<String, BusyMarkKeyBinding?> current() =>
          container.read(appSettingsControllerProvider).shortcutOverrides;
      await keymap.update(
        'sidebar.files',
        const BusyMarkKeyBinding(LogicalKeyboardKey.f8),
        expected: current(),
      );
      await keymap.update(
        'tree.deleteSelection',
        const BusyMarkKeyBinding(
          LogicalKeyboardKey.keyD,
          control: true,
          alt: true,
        ),
        expected: current(),
      );
      await tester.pumpAndSettle();
      await _executeViewCommand(tester, BusyMarkCommandIds.sidebarOutline);
      await tester.pumpAndSettle();
      expect(container.read(searchSessionProvider).active, isFalse);
      expect(
        FocusManager.instance.primaryFocus?.debugLabel,
        'Outline navigation',
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.numpad1);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(
        FocusManager.instance.primaryFocus?.debugLabel,
        'Outline navigation',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.f8);
      await tester.pumpAndSettle();
      final tree = find.byWidgetPredicate(
        (w) => w is Focus && w.focusNode?.debugLabel == 'BusyMark files tree',
      );
      expect(
        tree,
        findsOneWidget,
        reason: 'The reassigned navigation key reveals Files',
      );
      tester.widget<Focus>(tree).focusNode!.requestFocus();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyD);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text(l10n.confirmDeleteFileTitle), findsOneWidget);
      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();
      expect(
        container.read(workspaceControllerProvider).workspace!.files,
        hasLength(2),
      );
      expect(
        container.read(workspaceControllerProvider).activeText,
        '# Heading\nText',
      );
      expect(tester.takeException(), isNull);
    },
  );
  test('editor shortcuts use documented cross-editor defaults', () {
    expect(
      {
        for (final entry in BusyMarkEditorShortcuts.definitions.entries)
          entry.key: entry.value.label,
      },
      {
        BusyMarkEditorShortcutAction.refineWithAi: 'Ctrl+G',
        BusyMarkEditorShortcutAction.copyPlainText: 'Ctrl+Shift+C',
        BusyMarkEditorShortcutAction.bold: 'Ctrl+B',
        BusyMarkEditorShortcutAction.italic: 'Ctrl+I',
        BusyMarkEditorShortcutAction.underline: 'Ctrl+U',
        BusyMarkEditorShortcutAction.strikethrough: 'Alt+Shift+5',
        BusyMarkEditorShortcutAction.inlineCode: 'Ctrl+Shift+`',
        BusyMarkEditorShortcutAction.link: 'Ctrl+K',
        BusyMarkEditorShortcutAction.paragraph: 'Ctrl+Alt+0',
        BusyMarkEditorShortcutAction.heading1: 'Ctrl+Alt+1',
        BusyMarkEditorShortcutAction.heading2: 'Ctrl+Alt+2',
        BusyMarkEditorShortcutAction.heading3: 'Ctrl+Alt+3',
        BusyMarkEditorShortcutAction.heading4: 'Ctrl+Alt+4',
        BusyMarkEditorShortcutAction.heading5: 'Ctrl+Alt+5',
        BusyMarkEditorShortcutAction.heading6: 'Ctrl+Alt+6',
        BusyMarkEditorShortcutAction.orderedList: 'Ctrl+Shift+7',
        BusyMarkEditorShortcutAction.unorderedList: 'Ctrl+Shift+8',
        BusyMarkEditorShortcutAction.taskList: 'Ctrl+Shift+9',
        BusyMarkEditorShortcutAction.indent: 'Ctrl+]',
        BusyMarkEditorShortcutAction.outdent: 'Ctrl+[',
        BusyMarkEditorShortcutAction.blockquote: 'Ctrl+Shift+Q',
        BusyMarkEditorShortcutAction.codeBlock: 'Ctrl+Shift+K',
        BusyMarkEditorShortcutAction.image: 'Ctrl+Shift+I',
        BusyMarkEditorShortcutAction.thematicBreak: 'Ctrl+Shift+-',
        BusyMarkEditorShortcutAction.hardLineBreak: 'Shift+Enter',
      },
    );
    final pastePlainText = BusyMarkTextEditingShortcuts
        .definitions[BusyMarkTextEditingShortcutAction.pastePlainText]!;
    expect(pastePlainText.label, 'Ctrl+Shift+V');
    final activator = pastePlainText.activator as SingleActivator;
    expect(activator.trigger, LogicalKeyboardKey.keyV);
    expect(activator.control, isTrue);
    expect(activator.shift, isTrue);
    expect(
      BusyMarkTextEditingShortcuts.definitions.values.where(
        (definition) => definition.activator == activator,
      ),
      hasLength(1),
    );
  });

  testWidgets(
    'workspace resize retains the sidebar and leaves room for header controls',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1280, 720);
      addTearDown(tester.view.reset);
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(_MemorySettingsStore()),
          workspaceServiceProvider.overrideWithValue(
            _StartupWorkspaceService(),
          ),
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
      await _pumpUntilFound(
        tester,
        find.byKey(const ValueKey('workspace-page-frame')),
      );
      await tester.pumpAndSettle();
      final sidebarKey = ValueKey(
        container.read(workspaceControllerProvider).workspace!.id,
      );
      final sidebarState = tester.state(find.byKey(sidebarKey));
      final generation = container.read(sidebarTransitionGenerationProvider);
      final viewport = find.byKey(const ValueKey('linux-sidebar-viewport'));
      expect(tester.getSize(viewport).width, BusyMarkSizes.sidebarWidth);

      tester.view.physicalSize = const Size(700, 720);
      await tester.pump();
      expect(tester.getSize(viewport).width, 0);
      expect(
        tester.state(find.byKey(sidebarKey, skipOffstage: false)),
        same(sidebarState),
      );
      expect(
        container.read(appSettingsControllerProvider).sidebarVisible,
        isTrue,
      );
      expect(container.read(sidebarTransitionGenerationProvider), generation);

      tester.view.physicalSize = const Size(1280, 720);
      await tester.pump();
      expect(tester.getSize(viewport).width, BusyMarkSizes.sidebarWidth);
      expect(tester.state(find.byKey(sidebarKey)), same(sidebarState));
      expect(container.read(sidebarTransitionGenerationProvider), generation);
    },
  );

  test('view selectors replace all numeric view defaults', () {
    final registry = BusyMarkCommandCatalog.metadata;
    for (final id in [
      'view.editor',
      'view.source',
      'view.reading',
      'view.split',
      'sidebar.files',
      'sidebar.toc',
      'sidebar.outline',
      'sidebar.git',
      'history.local',
      'sidebar.clipboardHistory',
    ]) {
      expect(registry.activators(id), isEmpty, reason: id);
    }
    expect(
      registry[BusyMarkCommandIds.sidebarViewSelector]!.shortcut!.label,
      'Ctrl+Shift+F9',
    );
    expect(
      registry[BusyMarkCommandIds.contentViewSelector]!.shortcut!.label,
      'Ctrl+Shift+F10',
    );
  });

  testWidgets(
    'heading boundary survives workspace undo, view switching, save and reopen',
    (tester) async {
      final root = Directory.systemTemp.createTempSync(
        'busymark-heading-boundary-',
      );
      addTearDown(() => root.deleteSync(recursive: true));
      const original = '## About the job\n';
      final file = File('${root.path}/header_test_text.md')
        ..writeAsStringSync(original);
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(
            _MemorySettingsStore()
              ..value = AppSettings.defaults()
                  .copyWith(
                    autoSave: false,
                    documentViewMode: DocumentViewModePreference.editor,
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
          startupPathProvider.overrideWithValue(file.path),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const BusyMarkApp(),
        ),
      );
      await _waitForSearchCondition(
        tester,
        () => find.byType(BusyMarkWysiwygEditor).evaluate().isNotEmpty,
      );
      await tester.pumpAndSettle();
      final workspace = container.read(workspaceControllerProvider.notifier);
      final field = tester.widget<TextField>(
        find.widgetWithText(TextField, 'About the job'),
      );
      field.focusNode!.requestFocus();
      field.controller!.selection = const TextSelection.collapsed(offset: 0);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      final edited = container.read(workspaceControllerProvider).activeBuffer!;
      final savedSource = edited.text;
      expect(edited.editorState.undoState.undo, hasLength(1));
      expect(edited.isDirty, isTrue);
      expect(savedSource, contains('## About the job'));
      expect(savedSource, isNot(contains('## \n')));
      final kept = tester.widget<TextField>(
        find.widgetWithText(TextField, 'About the job'),
      );
      expect(kept.focusNode!.hasFocus, isTrue);
      expect(
        kept.controller!.selection,
        const TextSelection.collapsed(offset: 0),
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(container.read(workspaceControllerProvider).activeText, original);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(
        container.read(workspaceControllerProvider).activeText,
        savedSource,
      );
      // External history restores source through the production parser. Blank
      // paragraphs remain transient; redo must preserve the heading, not invent
      // a semantic paragraph that save/reopen intentionally does not retain.
      expect(
        find.descendant(
          of: find.byType(BusyMarkWysiwygEditor),
          matching: find.byWidgetPredicate(
            (w) => w is TextField && w.controller?.text.isEmpty == true,
          ),
        ),
        findsNothing,
      );
      for (final mode in [
        DocumentViewModePreference.source,
        DocumentViewModePreference.preview,
        DocumentViewModePreference.split,
        DocumentViewModePreference.editor,
      ]) {
        workspace.updateActiveEditorMode(mode);
        await container
            .read(appSettingsControllerProvider.notifier)
            .setDocumentViewMode(mode);
        await tester.pumpAndSettle();
        expect(
          container.read(workspaceControllerProvider).activeText,
          savedSource,
        );
        final parsed = const MarkdownParser()
            .parse(filePath: file.path, source: savedSource)
            .busyDocument;
        expect(parsed.blocks.single.kind, BusyBlockKind.heading);
        expect(parsed.blocks.single.attributes['level'], '2');
        expect(parsed.blocks.single.plainText, 'About the job');
      }
      final saving = workspace.saveActive();
      final saved = await tester.runAsync(() async {
        // Save crosses real file I/O and callbacks queued on the widget clock.
        // Drive both until the controller reports the transaction result.
        var finished = false;
        final result = saving.whenComplete(() => finished = true);
        Future<void> flushFramesUntilSaved() async {
          while (!finished) {
            await tester.pump();
            if (!finished) await Future<void>.delayed(Duration.zero);
          }
        }

        final (value, _) = await (result, flushFramesUntilSaved()).wait;
        return value;
      });
      expect(saved, isTrue);
      await tester.pumpAndSettle();
      expect(file.readAsStringSync(), savedSource);
      bool? closed;
      unawaited(
        workspace.closeActiveOpenFileTab().then((value) => closed = value),
      );
      await _waitForSearchCondition(tester, () => closed != null);
      expect(closed, isTrue);
      unawaited(workspace.openPath(file.path));
      await _waitForSearchCondition(
        tester,
        () => find
            .widgetWithText(TextField, 'About the job')
            .evaluate()
            .isNotEmpty,
      );
      await tester.pumpAndSettle();
      final reopened = container
          .read(workspaceControllerProvider)
          .activeBuffer!;
      expect(reopened.text, savedSource);
      expect(reopened.isDirty, isFalse);
      expect(
        tester
            .widget<BusyMarkWysiwygEditor>(find.byType(BusyMarkWysiwygEditor))
            .document
            .blocks
            .single
            .kind,
        BusyBlockKind.heading,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      await tester.pump();
    },
  );

  for (final count in [1, 2]) {
    testWidgets(
      'inline break anchors survive workspace history, save and reopen count=$count',
      (tester) async {
        final root = Directory.systemTemp.createTempSync(
          'busymark-inline-break-anchors-',
        );
        addTearDown(() => root.deleteSync(recursive: true));
        const original =
            '**a![](first.png)![](second.png)  \n![](third.png)![](fourth.png)b**\n';
        final file = File('${root.path}/breaks.md')
          ..writeAsStringSync(original);
        const parser = MarkdownParser();
        BusyBlock parsed(String source) => parser
            .parse(filePath: file.path, source: source)
            .busyDocument
            .blocks
            .single;
        final before = parsed(original);
        expect(before.plainText, 'a\nb');
        final expected = [
          for (final anchor in busyInlineSemanticAnchors(before.inlines))
            [
              anchor.offset <= 1 ? anchor.offset : anchor.offset + count,
              _inlineAnchorTree(anchor.inline),
            ],
        ];
        final container = workspaceTestContainer(
          overrides: [
            ..._smokeAccentOverrides,
            localSettingsStoreProvider.overrideWithValue(
              _MemorySettingsStore()
                ..value = AppSettings.defaults()
                    .copyWith(
                      autoSave: false,
                      automaticSpelling: false,
                      documentViewMode: DocumentViewModePreference.editor,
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
            startupPathProvider.overrideWithValue(file.path),
          ],
        );
        addTearDown(container.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const BusyMarkApp(),
          ),
        );
        await _waitForSearchCondition(
          tester,
          () => find.byType(BusyMarkWysiwygEditor).evaluate().isNotEmpty,
        );
        await tester.pumpAndSettle();
        final workspace = container.read(workspaceControllerProvider.notifier);
        final field = tester.widget<TextField>(
          find.widgetWithText(TextField, 'a\nb'),
        );
        field.focusNode!.requestFocus();
        field.controller!.selection = const TextSelection.collapsed(offset: 1);
        await tester.pump();
        if (count == 1) {
          await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        } else {
          final button = find.byWidgetPredicate(
            (w) =>
                w is BusyMarkHeaderIconButton &&
                w.icon == BusyMarkGlyphs.blankLine,
          );
          await tester.ensureVisible(button);
          await tester.tap(button);
        }
        await tester.pumpAndSettle();
        final edited = container
            .read(workspaceControllerProvider)
            .activeBuffer!;
        final savedSource = edited.text;
        expect(edited.editorState.undoState.undo, hasLength(1));
        expect(_inlineAnchorPositions(parsed(savedSource)), expected);
        expect(field.controller!.text, 'a${'\n' * (count + 1)}b');
        expect(field.focusNode!.hasFocus, isTrue);
        expect(
          field.controller!.selection,
          TextSelection.collapsed(offset: 1 + count),
        );
        expect(workspace.undoActiveBuffer(), isTrue);
        await tester.pumpAndSettle();
        expect(
          container.read(workspaceControllerProvider).activeText,
          original,
        );
        expect(
          _inlineAnchorPositions(
            tester
                .widget<BusyMarkWysiwygEditor>(
                  find.byType(BusyMarkWysiwygEditor),
                )
                .document
                .blocks
                .single,
          ),
          _inlineAnchorPositions(before),
        );
        expect(workspace.redoActiveBuffer(), isTrue);
        await tester.pumpAndSettle();
        expect(
          container.read(workspaceControllerProvider).activeText,
          savedSource,
        );
        expect(
          _inlineAnchorPositions(
            tester
                .widget<BusyMarkWysiwygEditor>(
                  find.byType(BusyMarkWysiwygEditor),
                )
                .document
                .blocks
                .single,
          ),
          expected,
        );
        for (final mode in [
          DocumentViewModePreference.source,
          DocumentViewModePreference.preview,
          DocumentViewModePreference.split,
          DocumentViewModePreference.editor,
        ]) {
          workspace.updateActiveEditorMode(mode);
          await container
              .read(appSettingsControllerProvider.notifier)
              .setDocumentViewMode(mode);
          await tester.pumpAndSettle();
          expect(
            container.read(workspaceControllerProvider).activeText,
            savedSource,
          );
          expect(_inlineAnchorPositions(parsed(savedSource)), expected);
        }
        bool? saved;
        unawaited(workspace.saveActive().then((value) => saved = value));
        await _waitForSearchCondition(tester, () => saved != null);
        expect(saved, isTrue);
        expect(file.readAsStringSync(), savedSource);
        bool? closed;
        unawaited(
          workspace.closeActiveOpenFileTab().then((value) => closed = value),
        );
        await _waitForSearchCondition(tester, () => closed != null);
        expect(closed, isTrue);
        unawaited(workspace.openPath(file.path));
        await _waitForSearchCondition(
          tester,
          () => find
              .widgetWithText(TextField, 'a${'\n' * (count + 1)}b')
              .evaluate()
              .isNotEmpty,
        );
        await tester.pumpAndSettle();
        final reopened = container
            .read(workspaceControllerProvider)
            .activeBuffer!;
        expect(reopened.text, savedSource);
        expect(reopened.isDirty, isFalse);
        expect(_inlineAnchorPositions(parsed(reopened.text)), expected);
        expect(
          _inlineAnchorPositions(
            tester
                .widget<BusyMarkWysiwygEditor>(
                  find.byType(BusyMarkWysiwygEditor),
                )
                .document
                .blocks
                .single,
          ),
          expected,
        );
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await tester.pump();
      },
    );
  }

  testWidgets('workspace coalesces pixel viewport sessions without edits', (
    tester,
  ) async {
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(
          _MemorySettingsStore()
            ..value = AppSettings.defaults()
                .copyWith(
                  autoSave: false,
                  documentViewMode: DocumentViewModePreference.editor,
                )
                .toJson(),
        ),
        workspaceServiceProvider.overrideWithValue(
          const _SearchWorkspaceService('Reading target.'),
        ),
        startupPathProvider.overrideWithValue('/tmp/viewport-session.md'),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const BusyMarkApp(),
      ),
    );
    await _pumpUntilFound(tester, find.byType(BusyMarkWysiwygEditor));
    await tester.pumpAndSettle();
    final editor = tester.widget<BusyMarkWysiwygEditor>(
      find.byType(BusyMarkWysiwygEditor),
    );
    final before = container.read(workspaceControllerProvider).activeBuffer!;
    final saved = before.editorState.wysiwygState;
    WysiwygEditorSessionState pixels(double offset) =>
        WysiwygEditorSessionState(
          activeBlockId: saved.activeBlockId,
          activeCellId: saved.activeCellId,
          anchorBlockId: saved.anchorBlockId,
          anchorOffset: saved.anchorOffset,
          extentBlockId: saved.extentBlockId,
          extentOffset: saved.extentOffset,
          viewportBlockId: saved.viewportBlockId,
          viewportAlignment: saved.viewportAlignment,
          viewportOffset: offset,
          viewportEditingOffset: -offset,
          viewportLayoutSignature: saved.viewportLayoutSignature,
          sourceSignature: saved.sourceSignature,
          sourceBindings: saved.sourceBindings,
        );
    final first = pixels(2300.25);
    editor.onSessionChanged!(editor.documentId!, first);
    expect(
      container
          .read(workspaceControllerProvider)
          .activeBuffer!
          .editorState
          .wysiwygState,
      same(first),
    );
    editor.onSessionChanged!(editor.documentId!, pixels(2300.26));
    expect(
      container
          .read(workspaceControllerProvider)
          .activeBuffer!
          .editorState
          .wysiwygState,
      same(first),
    );
    final second = pixels(2300.5);
    editor.onSessionChanged!(editor.documentId!, second);
    final after = container.read(workspaceControllerProvider).activeBuffer!;
    expect(after.editorState.wysiwygState, same(second));
    expect(after.text, before.text);
    expect(after.dirty, before.dirty);
    expect(after.editorState.undoState, same(before.editorState.undoState));
  });

  testWidgets(
    'workspace routes paste shortcuts only to editable document views',
    (tester) async {
      var generation = 0;
      var clipboardText = '';
      var readCount = 0;
      const clipboardChannel = MethodChannel(richClipboardChannelName);
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        clipboardChannel,
        (call) async {
          if (call.method != 'read') return null;
          readCount += 1;
          return <String, Object?>{
            'text': clipboardText,
            'generation': generation,
          };
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          clipboardChannel,
          null,
        ),
      );

      final settingsStore = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(
              autoSave: false,
              documentViewMode: DocumentViewModePreference.editor,
            )
            .toJson();
      const service = _SearchWorkspaceService('start');
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(settingsStore),
          workspaceServiceProvider.overrideWithValue(service),
          startupPathProvider.overrideWithValue('/tmp/workspace-paste.md'),
        ],
      );
      addTearDown(container.dispose);

      Future<void> pressPaste(BusyMarkPasteMode mode) async {
        final useShift = mode == BusyMarkPasteMode.plainText;
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        if (useShift) {
          await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
        if (useShift) {
          await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        }
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pump(const Duration(milliseconds: 100));
      }

      Future<void> selectView(DocumentViewModePreference mode) async {
        container
            .read(workspaceControllerProvider.notifier)
            .updateActiveEditorMode(mode);
        await container
            .read(appSettingsControllerProvider.notifier)
            .setDocumentViewMode(mode);
        for (var index = 0; index < 10; index += 1) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      Future<void> focusLastEditableTextField() async {
        final field = find.byType(TextField).last;
        await tester.tap(field);
        await tester.showKeyboard(field);
        final controller = tester.widget<TextField>(field).controller!;
        controller.selection = TextSelection.collapsed(
          offset: controller.text.length,
        );
        await tester.pump();
      }

      Future<void> typeSuffix(String suffix) async {
        final field = find.byType(TextField).last;
        final controller = tester.widget<TextField>(field).controller!;
        await tester.enterText(field, '${controller.text}$suffix');
        await tester.pump(const Duration(milliseconds: 100));
      }

      Future<void> expectUndoRedoSequence({
        required BusyMarkPasteMode mode,
        BusyMarkClipboardPayload? historyPayload,
        String pasteText = 'b',
        bool replaceTypedCharacter = false,
      }) async {
        final workspace = container.read(workspaceControllerProvider.notifier);
        final original = container.read(workspaceControllerProvider).activeText;
        await typeSuffix('a');
        final afterTyping = container
            .read(workspaceControllerProvider)
            .activeText;
        if (replaceTypedCharacter) {
          final field = find.byType(TextField).last;
          final controller = tester.widget<TextField>(field).controller!;
          controller.selection = TextSelection(
            baseOffset: controller.text.length - 1,
            extentOffset: controller.text.length,
          );
          await tester.pump();
        }
        if (historyPayload == null) {
          clipboardText = pasteText;
          generation += 1;
          await pressPaste(mode);
        } else {
          expect(
            await container
                .read(clipboardInsertionRegistryProvider)
                .paste(historyPayload, mode: mode),
            ClipboardPasteResult.inserted,
          );
          await tester.pump(const Duration(milliseconds: 100));
        }
        final afterPaste = container
            .read(workspaceControllerProvider)
            .activeText;
        await typeSuffix('c');
        final afterFollowingTyping = container
            .read(workspaceControllerProvider)
            .activeText;

        workspace.undoActiveBuffer();
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          container.read(workspaceControllerProvider).activeText,
          afterPaste,
        );
        workspace.undoActiveBuffer();
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          container.read(workspaceControllerProvider).activeText,
          afterTyping,
        );
        workspace.undoActiveBuffer();
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          container.read(workspaceControllerProvider).activeText,
          original,
        );

        workspace.redoActiveBuffer();
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          container.read(workspaceControllerProvider).activeText,
          afterTyping,
        );
        workspace.redoActiveBuffer();
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          container.read(workspaceControllerProvider).activeText,
          afterPaste,
        );
        workspace.redoActiveBuffer();
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          container.read(workspaceControllerProvider).activeText,
          afterFollowingTyping,
        );
      }

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const BusyMarkApp(),
        ),
      );
      for (var index = 0; index < 30; index += 1) {
        await tester.pump(const Duration(milliseconds: 100));
        if (find
            .byKey(const ValueKey('document-wysiwyg-pane'))
            .evaluate()
            .isNotEmpty) {
          break;
        }
      }

      await focusLastEditableTextField();
      await expectUndoRedoSequence(mode: BusyMarkPasteMode.normal);
      await focusLastEditableTextField();
      await expectUndoRedoSequence(mode: BusyMarkPasteMode.plainText);
      await focusLastEditableTextField();
      await expectUndoRedoSequence(
        mode: BusyMarkPasteMode.normal,
        historyPayload: BusyMarkClipboardPayload(
          id: 'workspace-history-paste',
          acquiredAt: DateTime.utc(2026),
          kind: BusyMarkClipboardContentKind.text,
          text: 'b',
          external: true,
        ),
      );
      await focusLastEditableTextField();
      await expectUndoRedoSequence(
        mode: BusyMarkPasteMode.normal,
        replaceTypedCharacter: true,
      );
      await focusLastEditableTextField();
      await expectUndoRedoSequence(
        mode: BusyMarkPasteMode.normal,
        pasteText: 'b\nline',
      );
      await focusLastEditableTextField();
      clipboardText = ' editor-normal';
      generation += 1;
      await pressPaste(BusyMarkPasteMode.normal);
      clipboardText = ' editor-plain';
      generation += 1;
      await pressPaste(BusyMarkPasteMode.plainText);
      expect(
        container.read(workspaceControllerProvider).activeText,
        contains('editor-normal editor-plain'),
      );

      await selectView(DocumentViewModePreference.source);
      expect(find.byType(BusyMarkSourceEditor), findsOneWidget);
      await focusLastEditableTextField();
      await expectUndoRedoSequence(mode: BusyMarkPasteMode.normal);
      await focusLastEditableTextField();
      await expectUndoRedoSequence(mode: BusyMarkPasteMode.plainText);
      await focusLastEditableTextField();
      clipboardText = ' source-normal';
      generation += 1;
      await pressPaste(BusyMarkPasteMode.normal);
      clipboardText = ' source-plain';
      generation += 1;
      await pressPaste(BusyMarkPasteMode.plainText);
      expect(
        container.read(workspaceControllerProvider).activeText,
        contains('source-normal source-plain'),
      );

      await selectView(DocumentViewModePreference.split);
      expect(find.byType(BusyMarkSourceEditor), findsOneWidget);
      await focusLastEditableTextField();
      clipboardText = ' split-source';
      generation += 1;
      await pressPaste(BusyMarkPasteMode.plainText);
      expect(
        container.read(workspaceControllerProvider).activeText,
        endsWith(' split-source'),
      );

      await selectView(DocumentViewModePreference.preview);
      expect(find.byType(BusyMarkSourceEditor), findsNothing);
      expect(container.read(clipboardInsertionRegistryProvider).target, isNull);
      final readingText = container
          .read(workspaceControllerProvider)
          .activeText;
      final readingReadCount = readCount;
      clipboardText = ' must-not-insert';
      generation += 1;
      await pressPaste(BusyMarkPasteMode.normal);
      await pressPaste(BusyMarkPasteMode.plainText);
      expect(
        container.read(workspaceControllerProvider).activeText,
        readingText,
      );
      expect(readCount, readingReadCount);
    },
  );

  testWidgets(
    'workspace source history restores a pasted URL suffix through undo and redo',
    (tester) async {
      const url = 'https://example.com';
      const text = '$url*';
      const clipboardChannel = MethodChannel(richClipboardChannelName);
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        clipboardChannel,
        (call) async => call.method == 'read'
            ? <String, Object?>{'text': text, 'generation': 1}
            : null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          clipboardChannel,
          null,
        ),
      );
      final settings = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(
              autoSave: false,
              documentViewMode: DocumentViewModePreference.editor,
            )
            .toJson();
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(settings),
          workspaceServiceProvider.overrideWithValue(
            const _SearchWorkspaceService(''),
          ),
          startupPathProvider.overrideWithValue('/tmp/workspace-url-undo.md'),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const BusyMarkApp(),
        ),
      );
      for (var index = 0; index < 30; index++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (find.byType(BusyMarkWysiwygEditor).evaluate().isNotEmpty) break;
      }
      Future<void> shortcut(
        LogicalKeyboardKey key, {
        bool shift = false,
      }) async {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(key);
        if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pump(const Duration(milliseconds: 100));
      }

      BusyDocument live() => tester
          .widget<BusyMarkWysiwygEditor>(find.byType(BusyMarkWysiwygEditor))
          .document;
      TextField first() => tester.widget<TextField>(
        find
            .descendant(
              of: find.byType(BusyMarkWysiwygEditor),
              matching: find.byType(TextField),
            )
            .first,
      );
      String source() => container.read(workspaceControllerProvider).activeText;
      void check({required bool recognized}) {
        expect(first().controller!.text, text);
        expect(first().controller!.text, isNot(contains(r'\')));
        expect(live().blocks.first.plainText, text);
        final ranges = busyInlineStyleRanges(live().blocks.first.inlines);
        if (recognized) {
          final link = ranges.single;
          expect(
            (link.kind, link.start, link.end, link.destination),
            (BusyInlineKind.link, 0, url.length, url),
          );
          expect(link.attributes[busyMarkBareUrlAttribute], 'true');
        } else {
          expect(ranges, isEmpty);
        }
      }

      first().focusNode!.requestFocus();
      first().controller!.selection = const TextSelection.collapsed(offset: 0);
      await tester.pump();
      await shortcut(LogicalKeyboardKey.keyV);
      check(recognized: false);
      final beforeEnter = source();
      expect(beforeEnter, r'&#104;ttps://example.com\*');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump(const Duration(milliseconds: 100));
      check(recognized: true);
      final afterEnter = source();
      // This workspace fixture has no final newline, so the buffer strips
      // trailing document separators while retaining the live new paragraph.
      expect(afterEnter, text);
      final fields = tester
          .widgetList<TextField>(
            find.descendant(
              of: find.byType(BusyMarkWysiwygEditor),
              matching: find.byType(TextField),
            ),
          )
          .toList();
      expect(fields.last.focusNode!.hasFocus, isTrue);
      expect(
        fields.last.controller!.selection,
        const TextSelection.collapsed(offset: 0),
      );
      await shortcut(LogicalKeyboardKey.keyZ);
      expect(source(), beforeEnter);
      check(recognized: false);
      await shortcut(LogicalKeyboardKey.keyZ, shift: true);
      expect(source(), afterEnter);
      check(recognized: true);
      await shortcut(LogicalKeyboardKey.keyZ);
      check(recognized: false);
      await shortcut(LogicalKeyboardKey.keyZ);
      expect(first().controller!.text, '');
      await shortcut(LogicalKeyboardKey.keyZ, shift: true);
      expect(source(), beforeEnter);
      check(recognized: false);
      await shortcut(LogicalKeyboardKey.keyZ, shift: true);
      expect(source(), afterEnter);
      check(recognized: true);
    },
  );
}
