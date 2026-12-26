part of '../app_smoke_test.dart';

void _registerTopicCreation(AppLocalizationsEn l10n) {
  testWidgets(
    'Writerside creation keeps the dirty editor on failure and focuses the new topic on success',
    (tester) async {
      final menus = NativeMenuProbe(tester);
      final root = Directory.systemTemp.createTempSync(
        'busymark-create-from-editor-',
      );
      addTearDown(() => root.deleteSync(recursive: true));
      final original = File(p.join(root.path, 'original.md'))
        ..writeAsStringSync('# Original');
      final occupied = Directory(p.join(root.path, 'occupied'))..createSync();
      final existing = File(p.join(occupied.path, 'keep.txt'))
        ..writeAsStringSync('Keep');
      const channel = MethodChannel('plugins.flutter.io/file_selector');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        (_) async => root.path,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );

      final container = await _historyApp(
        tester,
        DocumentViewModePreference.source,
        service: const WorkspaceService(),
        startupPath: original.path,
      );
      final editorFields = find.descendant(
        of: find.byType(BusyMarkSourceEditor),
        matching: find.byType(TextField),
      );
      await pumpUntil(
        tester,
        () =>
            !container.read(workspaceControllerProvider).isLoading &&
            editorFields.evaluate().isNotEmpty,
        operation: 'finish opening the original editor',
        frameStep: const Duration(milliseconds: 20),
      );
      final editor = editorFields.first;
      await tester.enterText(editor, '# Dirty original');
      await tester.pumpAndSettle();
      final oldFocus = tester.widget<TextField>(editor).focusNode!;
      final originalOpening = container
          .read(workspaceControllerProvider)
          .activeBuffer!
          .opening;

      Future<void> submit(String projectName) async {
        await tester.tap(find.byKey(const ValueKey('header-new-menu')));
        await tester.pump();
        await menus.choose(l10n.createWritersideProject);
        final dialog = find.byType(BusyMarkModalEditorScaffold);
        await tester.enterText(
          find
              .descendant(of: dialog, matching: find.byType(EditableText))
              .first,
          projectName,
        );
        await tester.pump();
        await tester.tap(
          find.descendant(of: dialog, matching: find.text(l10n.create)),
        );
      }

      await submit('Occupied');
      final error = find.descendant(
        of: find.byType(BusyMarkModalEditorScaffold),
        matching: find.textContaining(
          l10n.errorTargetDirectoryNotEmpty(occupied.path),
        ),
      );
      await pumpUntil(
        tester,
        () => error.evaluate().isNotEmpty,
        operation: 'show the creation failure in the live dialog',
        frameStep: const Duration(milliseconds: 20),
      );
      expect(
        find.textContaining(l10n.errorTargetDirectoryNotEmpty(occupied.path)),
        findsOneWidget,
      );
      expect(
        container.read(workspaceControllerProvider).activeText,
        '# Dirty original',
      );
      expect(existing.readAsStringSync(), 'Keep');
      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(oldFocus));
      expect(
        container.read(workspaceControllerProvider).activeBuffer!.opening,
        same(originalOpening),
      );

      await submit('New project');
      await pumpUntil(
        tester,
        () => find.text(l10n.discard).evaluate().isNotEmpty,
        operation: 'authorize replacing the dirty workspace',
        frameStep: const Duration(milliseconds: 20),
        diagnostics: () {
          final state = container.read(workspaceControllerProvider);
          return 'dirty=${state.hasUnsavedChanges}; '
              'loading=${state.isLoading}; message=${state.message?.error}';
        },
      );
      await tester.tap(find.text(l10n.discard));
      await pumpUntil(
        tester,
        () {
          final state = container.read(workspaceControllerProvider);
          return state.workspace?.kind == WorkspaceKind.writersideModule &&
              find.byType(BusyMarkModalEditorScaffold).evaluate().isEmpty;
        },
        operation: 'activate the generated topic',
        frameStep: const Duration(milliseconds: 20),
        diagnostics: () {
          final state = container.read(workspaceControllerProvider);
          return 'kind=${state.workspace?.kind}; message=${state.message?.error}; '
              'focus=${FocusManager.instance.primaryFocus?.debugLabel}';
        },
      );
      await pumpUntil(
        tester,
        () =>
            editorFields.evaluate().isNotEmpty &&
            tester.widget<TextField>(editor).focusNode?.hasFocus == true,
        operation: 'focus the generated topic',
        frameStep: const Duration(milliseconds: 20),
        diagnostics: () =>
            'focus=${FocusManager.instance.primaryFocus?.debugLabel}; '
            'view=${container.read(workspaceControllerProvider).activeBuffer?.editorState.mode}',
      );
      expect(
        container.read(workspaceControllerProvider).activeText,
        contains(l10n.defaultStartTopicTitle),
      );
      expect(original.readAsStringSync(), '# Original');
      expect(tester.takeException(), isNull);
    },
  );
}
