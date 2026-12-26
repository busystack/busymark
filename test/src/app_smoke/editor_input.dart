part of '../app_smoke_test.dart';

void _registerEditorInput(AppLocalizationsEn l10n) {
  testWidgets('editor undo cannot restore saved text from previous tab', (
    tester,
  ) async {
    final temp = Directory.systemTemp.createTempSync('busymark_editor_undo_');
    addTearDown(() {
      temp.deleteSync(recursive: true);
    });
    final first = File('${temp.path}/Introduction.md')
      ..writeAsStringSync('# Introduction\n');
    final second = File('${temp.path}/System-Design.md')
      ..writeAsStringSync('# System Design\n');
    final service = _TabbedWorkspaceService(
      rootPath: temp.path,
      paths: [first.path, second.path],
    );
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(
            documentViewMode: DocumentViewModePreference.editor,
            editorToolbarPlacement: EditorToolbarPlacement.bottomLeft,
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
    expect(container.read(workspaceControllerProvider).workspace, isNotNull);
    container
        .read(workspaceControllerProvider.notifier)
        .updateActiveEditorMode(DocumentViewModePreference.editor);
    await container
        .read(appSettingsControllerProvider.notifier)
        .setDocumentViewMode(DocumentViewModePreference.editor);
    for (var i = 0; i < 10; i += 1) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find.byType(TextField).evaluate().isNotEmpty) {
        break;
      }
    }

    final editorField = find.byType(TextField).first;
    await tester.tap(editorField);
    await tester.enterText(editorField, 'Edited Introduction');
    await tester.pump();

    expect(
      container.read(workspaceControllerProvider).activeText,
      '# Edited Introduction\n',
    );

    final controller = container.read(workspaceControllerProvider.notifier);
    expect(await controller.saveActive(), isTrue);
    await tester.pump();

    expect(service.saveCount, 1);
    expect(service.savedPath, first.path);
    expect(service.savedText, '# Edited Introduction\n');

    await controller.openActiveFile(second.path);
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      container.read(workspaceControllerProvider).activeText,
      '# System-Design.md\n',
    );
    expect(
      tester.widget<TextField>(editorField).controller?.text,
      'System-Design.md',
    );

    await tester.tap(editorField);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      container.read(workspaceControllerProvider).activeText,
      '# System-Design.md\n',
    );
    expect(
      tester.widget<TextField>(editorField).controller?.text,
      'System-Design.md',
    );
    expect(service.savedPath, first.path);
    expect(service.savedText, '# Edited Introduction\n');
  });

  testWidgets('Tab inserts a tab character in editor view paragraphs', (
    tester,
  ) async {
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(
            documentViewMode: DocumentViewModePreference.editor,
            editorToolbarPlacement: EditorToolbarPlacement.bottomLeft,
          )
          .toJson();
    final service = _SearchWorkspaceService('Paragraph\n');
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue('/tmp/editor-tab.md'),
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

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('workspace-sidebar-primary-label')),
        matching: find.text('editor-tab.md'),
      ),
      findsOneWidget,
    );
    final editorField = find.byType(TextField).first;
    await tester.tap(editorField);
    final controller = tester.widget<TextField>(editorField).controller!;
    controller.selection = const TextSelection.collapsed(offset: 0);
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    expect(controller.text, '\tParagraph');
    expect(
      container.read(workspaceControllerProvider).activeText,
      '\tParagraph\n',
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
  });

  testWidgets(
    'close waits for adopted recovery and shortcut persistence before Cancel',
    (tester) async {
      final nativeWindow = _FakeNativeWindowController();
      final recovery = _GatedRecoveryAdoptionStore()
        ..value = RecoverySnapshot(
          cleanShutdown: false,
          entries: [
            DocumentRecoveryEntry.fromBuffer(
              DocumentBuffer.untitled(
                id: 'combined-recovery',
                name: 'Recovered draft',
                text: '# Retained edit\n',
              ),
              workspacePath: null,
            ),
          ],
        );
      final recent = RecentResource(
        path: '',
        kind: 'nextcloudNote',
        document: true,
        accountId: 'retained-account',
        localId: 'retained-note',
        title: 'Retained Recent',
        lastOpenedAt: DateTime.utc(2026, 10, 20),
      );
      final settings = _GatedRecentSettingsStore(fail: false)
        ..value = AppSettings.defaults()
            .copyWith(
              autoSave: false,
              reopenPreviousWorkspaceOnStartup: false,
              recentWorkspaces: [recent],
            )
            .toJson();
      addTearDown(() {
        if (!recovery.release.isCompleted) recovery.release.complete();
        if (!settings.release.isCompleted) settings.release.complete();
      });
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(settings),
          nativeWindowControllerProvider.overrideWithValue(nativeWindow),
          localHistoryStoreProvider.overrideWithValue(
            MemoryLocalHistoryStore(),
          ),
          documentSessionStoreProvider.overrideWithValue(
            MemoryDocumentSessionStore(),
          ),
          documentRecoveryStoreProvider.overrideWithValue(recovery),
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
      await pumpUntil(
        tester,
        () => recovery.adopted.isCompleted,
        operation: 'recovery ownership adoption',
      );
      expect(container.read(workspaceControllerProvider).workspace, isNull);
      expect(recovery.value.entries.single.ownerId, recovery.ownerId);
      final shortcutSave = container
          .read(appSettingsControllerProvider.notifier)
          .saveShortcutOverrides({
            'file.save': const BusyMarkKeyBinding(LogicalKeyboardKey.f8),
          });
      await tester.pump();
      expect(settings.entered.isCompleted, isTrue);
      nativeWindow.listeners.single.onWindowClose();
      await tester.pump();
      expect(find.text(l10n.closeUnsavedChangesTitle), findsNothing);
      expect(nativeWindow.closeCount, 0);
      recovery.release.complete();
      await pumpUntil(
        tester,
        () => container.read(workspaceControllerProvider).activeBuffer != null,
        operation: 'recovered editor publication',
      );
      expect(
        container.read(workspaceControllerProvider).activeBuffer!.text,
        '# Retained edit\n',
      );
      expect(
        find.text(l10n.closeUnsavedChangesTitle),
        findsNothing,
        reason:
            'A visible editor does not complete restoration while its settings write is pending',
      );
      expect(nativeWindow.closeCount, 0);
      settings.release.complete();
      await pumpUntil(
        tester,
        () => find.text(l10n.closeUnsavedChangesTitle).evaluate().isNotEmpty,
        operation: 'close confirmation after durable restoration',
      );
      expect(await shortcutSave, isTrue);
      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();
      expect(nativeWindow.closeCount, 0);
      expect(recovery.value.cleanShutdown, isFalse);
      expect(recovery.value.entries.single.text, '# Retained edit\n');
      final saved = AppSettings.fromJson(settings.value);
      expect(saved.shortcutOverrides.keys, ['file.save']);
      expect(saved.recentWorkspaces.single.toJson(), recent.toJson());
      expect(
        container.read(workspaceControllerProvider).hasUnsavedChanges,
        isTrue,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
    },
  );
}
