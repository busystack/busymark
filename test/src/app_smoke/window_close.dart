part of '../app_smoke_test.dart';

void _registerWindowClose(AppLocalizationsEn l10n) {
  testWidgets('window close still warns when active changes are unsaved', (
    tester,
  ) async {
    final menus = NativeMenuProbe(tester);
    final nativeWindow = _FakeNativeWindowController();
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(_MemorySettingsStore()),
          nativeWindowControllerProvider.overrideWithValue(nativeWindow),
        ],
        child: const BusyMarkApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(nativeWindow.listeners, hasLength(1));

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    menus.select(l10n.createMarkdownFile);
    await tester.pumpAndSettle();

    nativeWindow.listeners.single.onWindowClose();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text(l10n.closeUnsavedChangesTitle), findsOneWidget);
    expect(nativeWindow.closeCount, 0);
  });

  for (final editSecond in [false, true]) {
    testWidgets(
      'window close Save with two untitled documents (newer second edit: $editSecond)',
      (tester) async {
        final directory = Directory.systemTemp.createTempSync(
          'close-untitled-',
        );
        addTearDown(() => directory.deleteSync(recursive: true));
        final first = File('${directory.path}/first.md');
        final second = File('${directory.path}/second.md');
        const firstText = '# First draft\n';
        const secondText = '# Second draft\n';
        const newerText = '# Newer second draft\n';
        final firstSaveStaged = Completer<void>();
        final releaseFirstSave = Completer<void>();
        final service = WorkspaceService(
          beforeNewFilePublish: (path) async {
            if (path == first.path) {
              firstSaveStaged.complete();
              await releaseFirstSave.future;
            }
          },
        );
        const chooser = MethodChannel('busymark/save_chooser');
        final messenger = tester.binding.defaultBinaryMessenger;
        final destinations = [first.path, second.path];
        final chosenPaths = <String>[];
        final chooserMethods = <String>[];
        messenger.setMockMethodCallHandler(chooser, (call) async {
          chooserMethods.add(call.method);
          final destination = destinations[chosenPaths.length];
          chosenPaths.add(destination);
          return SaveDestination.inspect(destination).chooserReview;
        });
        addTearDown(() => messenger.setMockMethodCallHandler(chooser, null));
        final native = _FakeNativeWindowController();
        final settings = _MemorySettingsStore()
          ..value = AppSettings.defaults().copyWith(autoSave: false).toJson();
        final container = workspaceTestContainer(
          overrides: [
            ..._smokeAccentOverrides,
            localSettingsStoreProvider.overrideWithValue(settings),
            workspaceServiceProvider.overrideWithValue(service),
            nativeWindowControllerProvider.overrideWithValue(native),
            documentSessionStoreProvider.overrideWithValue(
              MemoryDocumentSessionStore(),
            ),
            documentRecoveryStoreProvider.overrideWithValue(
              MemoryDocumentRecoveryStore(),
            ),
            localHistoryStoreProvider.overrideWithValue(
              MemoryLocalHistoryStore(),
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
        await tester.tap(find.text(l10n.createMarkdownFile));
        final controller = container.read(workspaceControllerProvider.notifier);
        WorkspaceState workspace() =>
            container.read(workspaceControllerProvider);
        await pumpUntil(
          tester,
          () => workspace().activeBuffer?.isUntitled == true,
          operation: 'create first draft from Welcome',
        );
        controller.updateActiveText(firstText);
        bool? createdSecond;
        final creatingSecond = controller.createMarkdownFile();
        unawaited(creatingSecond.then((created) => createdSecond = created));
        await pumpUntil(
          tester,
          () => createdSecond != null,
          operation: 'create the second draft',
        );
        expect(createdSecond, isTrue);
        controller.updateActiveText(secondText);
        final secondDraft = workspace().activeBuffer!;
        expect(workspace().workspace?.kind, WorkspaceKind.untitledMarkdown);
        expect(workspace().dirtyBuffers.map((buffer) => buffer.text), [
          firstText,
          secondText,
        ]);

        native.listeners.single.onWindowClose();
        var closeSettled = false;
        final closing = container
            .read(windowControlServiceProvider)
            .requestClose()
            .whenComplete(() => closeSettled = true);
        await pumpUntil(
          tester,
          () => find.text(l10n.closeUnsavedChangesTitle).evaluate().isNotEmpty,
          operation: 'show the window close decision',
        );
        await tester.tap(find.text(l10n.closeUnsavedChangesSave));
        await pumpUntil(
          tester,
          () => firstSaveStaged.isCompleted || closeSettled,
          operation: 'stage the approved first draft',
          diagnostics: () =>
              'choosers=$chosenPaths, active=${workspace().activeBuffer?.id}, message=${workspace().message?.error}',
        );
        expect(
          firstSaveStaged.isCompleted,
          isTrue,
          reason:
              'choosers=$chosenPaths, message=${workspace().message?.error}',
        );
        expect(chosenPaths, [first.path]);
        expect(first.existsSync(), isFalse);
        expect(native.closeCount, 0);
        if (editSecond) {
          expect(
            controller.updateDocumentText(secondDraft.id, newerText),
            isTrue,
          );
        }
        releaseFirstSave.complete();
        await pumpUntil(
          tester,
          () => closeSettled,
          operation: 'settle the window close save request',
          timeout: const Duration(seconds: 30),
          diagnostics: () =>
              'choosers=$chosenPaths, message=${workspace().message?.error}',
        );
        await closing;

        expect(first.readAsStringSync(), firstText);
        expect(chooserMethods, everyElement('save'));
        expect(workspace().workspace?.kind, WorkspaceKind.singleMarkdown);
        if (editSecond) {
          expect(chosenPaths, [first.path]);
          expect(second.existsSync(), isFalse);
          expect(native.closeCount, 0);
          expect(native.preventCloseValues.last, isTrue);
          final remaining = workspace().documentBuffers.singleWhere(
            (buffer) => buffer.id == secondDraft.id,
          );
          expect(remaining.opening, same(secondDraft.opening));
          expect(remaining.text, newerText);
          expect(remaining.isUntitled, isTrue);
          expect(remaining.isDirty, isTrue);
        } else {
          expect(chosenPaths, destinations);
          expect(second.readAsStringSync(), secondText);
          expect(workspace().hasUnsavedChanges, isFalse);
          expect(native.closeCount, 1);
        }
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  for (final scenario in [
    'later edit',
    'valid property',
    'invalid property',
    'failed recovery',
  ]) {
    testWidgets('native window close protects $scenario', (tester) async {
      final native = _FakeNativeWindowController();
      final sessions = _WindowDiscardSessionGate();
      final recovery = _WindowCloseRecoveryStore();
      final history = MemoryLocalHistoryStore();
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(_MemorySettingsStore()),
          nativeWindowControllerProvider.overrideWithValue(native),
          workspaceServiceProvider.overrideWithValue(
            _StartupWorkspaceService(),
          ),
          documentSessionStoreProvider.overrideWithValue(sessions),
          documentRecoveryStoreProvider.overrideWithValue(recovery),
          localHistoryStoreProvider.overrideWithValue(history),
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
      await pumpUntil(tester, () {
        final state = container.read(workspaceControllerProvider);
        return state.activeBuffer != null &&
            !state.isLoading &&
            native.listeners.isNotEmpty;
      }, operation: 'open document');
      await container
          .read(appSettingsControllerProvider.notifier)
          .setAutoSave(false);
      final controller = container.read(workspaceControllerProvider.notifier);
      if (scenario == 'failed recovery') {
        await controller.flushPersistence();
        recovery.failWrites = true;
        native.listeners.single.onWindowClose();
        await tester.pumpAndSettle();
        expect(native.closeCount, 0);
        expect(find.text(l10n.workspaceRecoveryWriteFailed), findsOneWidget);
        recovery.failWrites = false;
        await tester.tap(find.text(l10n.workspaceRecoveryRetry));
        await tester.pumpAndSettle();
        expect(find.text(l10n.workspaceRecoveryWriteFailed), findsNothing);
        native.listeners.single.onWindowClose();
        await tester.pumpAndSettle();
        expect(native.closeCount, 1);
        expect(recovery.value.cleanShutdown, isTrue);
        await tester.pumpWidget(const SizedBox.shrink());
        return;
      }
      if (scenario == 'later edit') {
        controller.updateActiveText('# Approved edit\n');
        await controller.flushPersistence();
      } else {
        final session = controller.propertyEdits;
        final field = session.bind('title', 'Original', (value) {
          if (value.isEmpty) {
            return session.reject(WritersidePropertyRejection.invalid);
          }
          controller.updateActiveText('# $value\n');
          return true;
        });
        session.edit(
          field,
          scenario == 'valid property' ? 'Pending title' : '',
        );
        expect(container.read(workspaceControllerProvider).isDirty, isFalse);
      }
      native.listeners.single.onWindowClose();
      await tester.pumpAndSettle();
      if (scenario == 'invalid property') {
        expect(native.closeCount, 0);
        expect(
          controller.propertyEdits.feedback,
          WritersidePropertyRejection.invalid,
        );
        expect(controller.propertyEdits.hasPending, isTrue);
        expect(find.text(l10n.closeUnsavedChangesTitle), findsNothing);
      } else {
        expect(find.text(l10n.closeUnsavedChangesTitle), findsOneWidget);
        if (scenario == 'valid property') {
          expect(
            container.read(workspaceControllerProvider).activeText,
            '# Pending title\n',
          );
          recovery.afterCheckpoint = controller.flushPersistence;
          await tester.tap(find.text(l10n.closeUnsavedChangesSave));
          await pumpUntil(
            tester,
            () => native.closeCount != 0,
            operation: 'close after saving the pending property edit',
            frameStep: const Duration(milliseconds: 100),
          );
          expect(native.closeCount, 1);
          expect(recovery.value.cleanShutdown, isTrue);
        } else {
          sessions.arm = true;
          await tester.tap(find.text(l10n.closeUnsavedChangesDiscard));
          await pumpUntil(
            tester,
            () => sessions.started.isCompleted,
            operation: 'wait for discard persistence',
          );
          controller.updateActiveText('# Edit after consent\n');
          sessions.resume.complete();
          await tester.pumpAndSettle();
          expect(native.closeCount, 0);
          await controller.flushPersistence();
          final revisions = (await history.load()).revisions;
          expect(
            await Future.wait(
              revisions.map(
                (r) async => (await history.readRevision(r.id))!.source,
              ),
            ),
            contains('# Approved edit\n'),
          );
          expect(recovery.value.entries.single.text, '# Edit after consent\n');
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('window close flushes autosave for saved files', (tester) async {
    final nativeWindow = _FakeNativeWindowController();
    final service = _StartupWorkspaceService();
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(_MemorySettingsStore()),
        nativeWindowControllerProvider.overrideWithValue(nativeWindow),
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
    await pumpUntil(tester, () {
      final state = container.read(workspaceControllerProvider);
      return state.workspace != null &&
          !state.isLoading &&
          nativeWindow.listeners.isNotEmpty;
    }, operation: 'finish workspace startup');

    container
        .read(workspaceControllerProvider.notifier)
        .updateActiveText('# Closing\n');
    await tester.pump();

    nativeWindow.listeners.single.onWindowClose();
    await pumpUntil(
      tester,
      () => nativeWindow.closeCount != 0,
      operation: 'close after flushing autosave',
      frameStep: const Duration(milliseconds: 100),
    );

    expect(service.saveCount, 1);
    expect(service.savedPath, 'test/fixtures/markdown/basic.md');
    expect(service.savedText, '# Closing\n');
    expect(find.text(l10n.closeUnsavedChangesTitle), findsNothing);
    expect(nativeWindow.closeCount, 1);
  });
}
