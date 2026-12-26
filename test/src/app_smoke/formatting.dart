part of '../app_smoke_test.dart';

void _registerFormatting(AppLocalizationsEn l10n) {
  testWidgets('source view supports editor formatting shortcuts', (
    tester,
  ) async {
    final temp = Directory.systemTemp.createTempSync('busymark_source_keys_');
    addTearDown(() {
      temp.deleteSync(recursive: true);
    });
    final file = File('${temp.path}/Intro.md')..writeAsStringSync('alpha');
    final service = _TabbedWorkspaceService(
      rootPath: temp.path,
      paths: [file.path],
    );
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(
            documentViewMode: DocumentViewModePreference.source,
            localeTag: 'de',
            automaticSpelling: false,
          )
          .toJson();
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue(temp.path),
      ],
    );
    addTearDown(container.dispose);

    Future<void> pressShortcut(
      LogicalKeyboardKey key, {
      bool control = false,
      bool alt = false,
      bool shift = false,
    }) async {
      if (control) {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      }
      if (alt) {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      }
      if (shift) {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      }
      await tester.sendKeyDownEvent(key);
      await tester.sendKeyUpEvent(key);
      if (shift) {
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      }
      if (alt) {
        await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      }
      if (control) {
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      }
      await tester.pump(const Duration(milliseconds: 100));
    }

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const BusyMarkApp(),
      ),
    );
    await pumpUntil(tester, () {
      final state = container.read(workspaceControllerProvider);
      return state.workspace != null && !state.isLoading;
    }, operation: 'finish workspace startup');
    await container
        .read(appSettingsControllerProvider.notifier)
        .setDocumentViewMode(DocumentViewModePreference.source);
    for (var i = 0; i < 10; i += 1) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find.byType(TextField).evaluate().isNotEmpty) {
        break;
      }
    }

    final sourceField = find.byType(TextField).last;
    await tester.tap(sourceField);
    await tester.enterText(sourceField, 'alpha');
    await tester.pump();

    await pressShortcut(LogicalKeyboardKey.keyQ, control: true, shift: true);
    expect(container.read(workspaceControllerProvider).activeText, '> alpha');

    await tester.enterText(sourceField, 'snippet');
    final controller = tester.widget<TextField>(sourceField).controller!;
    controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: controller.text.length,
    );
    await tester.pump();

    await pressShortcut(LogicalKeyboardKey.keyK, control: true, shift: true);
    expect(
      container.read(workspaceControllerProvider).activeText,
      '```\nsnippet\n```',
    );

    await tester.enterText(sourceField, 'line');
    await tester.pump();

    await pressShortcut(LogicalKeyboardKey.minus, control: true, shift: true);
    expect(
      container.read(workspaceControllerProvider).activeText,
      'line\n---\n',
    );

    await tester.enterText(sourceField, 'line');
    await tester.pump();

    await pressShortcut(LogicalKeyboardKey.enter, shift: true);
    expect(container.read(workspaceControllerProvider).activeText, 'line  \n');
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
  });

  testWidgets('Tab and Shift+Tab update indentation in source view', (
    tester,
  ) async {
    final temp = Directory.systemTemp.createTempSync('busymark_source_tab_');
    addTearDown(() {
      temp.deleteSync(recursive: true);
    });
    final file = File('${temp.path}/Intro.md')..writeAsStringSync('- Parent\n');
    final service = _TabbedWorkspaceService(
      rootPath: temp.path,
      paths: [file.path],
    );
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(documentViewMode: DocumentViewModePreference.source)
          .toJson();
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue(temp.path),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const BusyMarkApp(),
      ),
    );
    await pumpUntil(tester, () {
      final state = container.read(workspaceControllerProvider);
      return state.workspace != null && !state.isLoading;
    }, operation: 'finish workspace startup');
    await container
        .read(appSettingsControllerProvider.notifier)
        .setDocumentViewMode(DocumentViewModePreference.source);
    for (var i = 0; i < 10; i += 1) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find.byType(TextField).evaluate().isNotEmpty) {
        break;
      }
    }

    final sourceField = find.byType(TextField).last;
    await tester.tap(sourceField);
    await tester.enterText(sourceField, '- Parent\n- Child\n');
    final controller = tester.widget<TextField>(sourceField).controller!;
    controller.selection = const TextSelection.collapsed(offset: 9);
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    expect(
      container.read(workspaceControllerProvider).activeText,
      '- Parent\n  - Child\n',
    );
    expect(controller.text, '- Parent\n  - Child\n');

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();

    expect(
      container.read(workspaceControllerProvider).activeText,
      '- Parent\n- Child\n',
    );
    expect(controller.text, '- Parent\n- Child\n');
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
  });

  testWidgets(
    'editing toolbar context menu changes persisted layout without toggling',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final settingsStore = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(documentViewMode: DocumentViewModePreference.editor)
            .toJson();
      const service = _SearchWorkspaceService('# Editing toolbar\n');
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(settingsStore),
          workspaceServiceProvider.overrideWithValue(service),
          startupPathProvider.overrideWithValue('/tmp/editing-toolbar-menu.md'),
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
        if (find.byTooltip(l10n.hideEditingButtons).evaluate().isNotEmpty) {
          break;
        }
      }
      await tester.pump();

      Finder menuItem(String label) => find.byWidgetPredicate(
        (widget) =>
            widget is BusyMarkPopupMenuItem<Object?> && widget.label == label,
      );

      BusyMarkPopupMenuItem<Object?> popupItem(String label) {
        return tester.widget<BusyMarkPopupMenuItem<Object?>>(menuItem(label));
      }

      void expectChecked(String label, {required bool checked}) {
        final item = popupItem(label);
        expect(item.trailingCheck, isTrue);
        expect(item.checked, checked);
      }

      final hideButton = find.byTooltip(l10n.hideEditingButtons);
      final showButton = find.byTooltip(l10n.showEditingButtons);
      expect(hideButton, findsOneWidget);
      expect(showButton, findsNothing);
      expect(
        container.read(appSettingsControllerProvider).editorToolbarPlacement,
        EditorToolbarPlacement.topLeft,
      );
      expect(
        container.read(appSettingsControllerProvider).editorToolbarDirection,
        EditorToolbarDirection.horizontal,
      );

      final initialToggleRect = tester.getRect(hideButton);
      final unorderedTooltip =
          '${l10n.unorderedList} '
          '(${BusyMarkEditorShortcuts.unorderedList.label})';
      final orderedTooltip =
          '${l10n.orderedList} '
          '(${BusyMarkEditorShortcuts.orderedList.label})';
      final horizontalUnorderedRect = tester.getRect(
        find.byTooltip(unorderedTooltip),
      );
      final horizontalOrderedRect = tester.getRect(
        find.byTooltip(orderedTooltip),
      );
      expect(
        horizontalUnorderedRect.center.dy,
        closeTo(horizontalOrderedRect.center.dy, 0.1),
      );
      expect(
        (horizontalUnorderedRect.center.dx - horizontalOrderedRect.center.dx)
            .abs(),
        greaterThan(1),
      );

      await tester.tap(hideButton, buttons: kSecondaryMouseButton);
      await tester.pumpAndSettle();

      expect(hideButton, findsOneWidget);
      expect(showButton, findsNothing);
      for (final label in [
        l10n.topLeft,
        l10n.topRight,
        l10n.bottomLeft,
        l10n.bottomRight,
        l10n.horizontal,
        l10n.vertical,
      ]) {
        expect(menuItem(label), findsOneWidget);
      }
      expectChecked(l10n.topLeft, checked: true);
      expectChecked(l10n.bottomRight, checked: false);
      expectChecked(l10n.horizontal, checked: true);
      expectChecked(l10n.vertical, checked: false);

      await tester.tap(find.text(l10n.bottomRight));
      await tester.pumpAndSettle();

      expect(hideButton, findsOneWidget);
      expect(showButton, findsNothing);
      expect(
        container.read(appSettingsControllerProvider).editorToolbarPlacement,
        EditorToolbarPlacement.bottomRight,
      );
      expect(settingsStore.value['editorToolbarPlacement'], 'bottomRight');
      final bottomRightToggleRect = tester.getRect(hideButton);
      expect(
        bottomRightToggleRect.center.dx,
        greaterThan(initialToggleRect.center.dx),
      );
      expect(
        bottomRightToggleRect.center.dy,
        greaterThan(initialToggleRect.center.dy),
      );

      await tester.tap(hideButton);
      await tester.pump();

      expect(hideButton, findsNothing);
      expect(showButton, findsOneWidget);
      await tester.tap(showButton, buttons: kSecondaryMouseButton);
      await tester.pumpAndSettle();

      expect(hideButton, findsNothing);
      expect(showButton, findsOneWidget);
      expectChecked(l10n.topLeft, checked: false);
      expectChecked(l10n.bottomRight, checked: true);
      expectChecked(l10n.horizontal, checked: true);
      expectChecked(l10n.vertical, checked: false);

      await tester.tap(find.text(l10n.vertical));
      await tester.pumpAndSettle();

      expect(hideButton, findsNothing);
      expect(showButton, findsOneWidget);
      expect(
        container.read(appSettingsControllerProvider).editorToolbarDirection,
        EditorToolbarDirection.vertical,
      );
      expect(settingsStore.value['editorToolbarDirection'], 'vertical');

      await tester.tap(showButton);
      await tester.pump();

      expect(hideButton, findsOneWidget);
      expect(showButton, findsNothing);
      final verticalToggleRect = tester.getRect(hideButton);
      final verticalUnorderedRect = tester.getRect(
        find.byTooltip(unorderedTooltip),
      );
      final verticalOrderedRect = tester.getRect(
        find.byTooltip(orderedTooltip),
      );
      expect(
        verticalUnorderedRect.center.dx,
        closeTo(verticalOrderedRect.center.dx, 0.1),
      );
      expect(
        (verticalUnorderedRect.center.dy - verticalOrderedRect.center.dy).abs(),
        greaterThan(1),
      );
      expect(
        verticalToggleRect.center.dx,
        closeTo(verticalUnorderedRect.center.dx, BusyMarkSpacing.sm),
      );
      expect(
        verticalToggleRect.center.dy,
        greaterThan(verticalUnorderedRect.center.dy),
      );
      expect(tester.takeException(), isNull);
    },
  );
}
