part of '../app_smoke_test.dart';

void _registerFileHistory(AppLocalizationsEn l10n) {
  testWidgets(
    'File History native actions retain parent/current endpoints and match navigation',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      final temp = Directory.systemTemp.createTempSync(
        'busymark_git_history_selector_',
      );
      addTearDown(() {
        temp.deleteSync(recursive: true);
      });
      final readme = File('${temp.path}/README.md')
        ..writeAsStringSync('# Current\n');
      final service = _TabbedWorkspaceService(
        rootPath: temp.path,
        paths: [readme.path],
      );
      final historyState = _gitFileHistoryDiffState(temp.path);
      final client = _HistoryComparisonReadFixture(historyState);
      final settingsStore = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(documentViewMode: DocumentViewModePreference.split)
            .toJson();
      final container = workspaceTestContainer(
        overrides: [
          sharedGitDraftStoreProvider.overrideWithValue(
            shared.MemoryGitDraftStore(),
          ),
          sharedGitClientFactoryProvider.overrideWithValue(
            ({required authorize, prompts}) => client,
          ),
          ..._smokeAccentOverrides.skip(2),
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
      }, operation: 'open history workspace');
      await container
          .read(appSettingsControllerProvider.notifier)
          .trustGitWorkspace(
            container.read(workspaceControllerProvider).workspace!.rootPath,
          );
      await _executeViewCommand(tester, BusyMarkCommandIds.sidebarGit);
      await pumpUntil(
        tester,
        () => find.byType(shared.GitCommitView).evaluate().isNotEmpty,
        operation: 'attach repository',
      );
      await tester.pumpAndSettle();
      await _chooseNativeSidebar(tester, l10n.files);
      await tester.pumpAndSettle();
      final fileRow = find.descendant(
        of: find.byType(BusyMarkSidebarTreeRow),
        matching: find.text('README.md'),
      );
      await _chooseNativeGitMenu(
        tester,
        fileRow,
        l10n.fileHistory,
        buttons: kSecondaryButton,
      );
      await pumpUntil(
        tester,
        () => find.byType(shared.GitFileHistoryView).evaluate().isNotEmpty,
        operation: 'open parent-aware file history',
      );
      await tester.tap(
        find.widgetWithText(
          shared.GitButton,
          shared.GitMessages.compareToParent,
        ),
      );
      await pumpUntil(
        tester,
        () => _comparisonTabs(container).entries.length == 1,
        operation: 'open parent comparison in an ordinary content tab',
      );
      final parentReview = _comparisonTabs(container).active!;
      final parentComparison = parentReview.comparison;
      expect(find.byType(shared.GitFileHistoryView), findsNothing);
      final entry = _historyCommit;
      expect(parentComparison.left.revision!.value, entry.parents.single.value);
      expect(parentComparison.right.revision!.value, entry.oid.value);
      expect(parentComparison.leftPath!.utf8Path, 'README.md');
      await tester.pump();
      await pumpUntil(
        tester,
        () => find
            .descendant(
              of: find.byType(shared.GitDiffView, skipOffstage: false),
              matching: find.byType(shared.GitLoading, skipOffstage: false),
              skipOffstage: false,
            )
            .evaluate()
            .isEmpty,
        operation:
            'finish captured parent comparison before the next native navigation',
      );
      await _chooseNativeSidebar(tester, l10n.files);
      await pumpUntil(
        tester,
        () =>
            fileRow.evaluate().isNotEmpty &&
            find
                .descendant(
                  of: find.byType(shared.GitDiffView),
                  matching: find.byType(shared.GitLoading),
                )
                .evaluate()
                .isEmpty,
        operation: 'retain the comparison while restoring Files navigation',
      );
      await _chooseNativeGitMenu(
        tester,
        fileRow,
        l10n.fileHistory,
        buttons: kSecondaryButton,
      );
      await pumpUntil(
        tester,
        () => find.byType(shared.GitFileHistoryView).evaluate().isNotEmpty,
        operation:
            'reopen historical selection without retargeting the first tab',
      );
      final row = find.ancestor(
        of: find.text(entry.subject),
        matching: find.byType(shared.GitActionRow),
      );
      await _chooseNativeGitMenu(
        tester,
        row,
        shared.GitMessages.compareToCurrentFile,
        buttons: kSecondaryButton,
      );
      await pumpUntil(
        tester,
        () => _comparisonTabs(container).entries.length == 2,
        operation:
            'compare selected historical revision to saved current content',
      );
      final currentReview = _comparisonTabs(container).active!;
      final currentComparison = currentReview.comparison;
      expect(currentReview.id, isNot(parentReview.id));
      expect(_comparisonTabs(container).entries.first, same(parentReview));
      expect(find.byType(shared.GitFileHistoryView), findsNothing);
      expect(currentComparison.left.revision!.value, entry.oid.value);
      expect(currentComparison.leftPath!.utf8Path, 'README.md');
      expect(currentComparison.right.kind, shared.ContentKind.workingTree);
      await tester.pump();
      await pumpUntil(
        tester,
        () => find
            .descendant(
              of: find.byType(shared.GitDiffView, skipOffstage: false),
              matching: find.byType(shared.GitLoading, skipOffstage: false),
              skipOffstage: false,
            )
            .evaluate()
            .isEmpty,
        operation: 'finish both captured historical comparisons',
      );
      await tester.tap(find.byKey(ValueKey('gitDiff:${parentReview.id}')));
      await tester.pumpAndSettle();
      expect(_comparisonTabs(container).active, same(parentReview));
      expect(
        tester
            .widget<shared.GitDiffView>(find.byType(shared.GitDiffView))
            .comparison
            .toJson(),
        parentComparison.toJson(),
      );
      // Comparison search remains inside the real renderer and keeps native
      // match navigation available after returning from current-file review.
      final diff = find.byType(shared.GitDiffView);
      await tester.tap(
        find.descendant(
          of: diff,
          matching: find.byTooltip(shared.GitMessages.searchComparison),
        ),
      );
      await tester.pump();
      expect(
        find.descendant(of: diff, matching: find.byType(shared.GitTextField)),
        findsOneWidget,
      );
      await tester.enterText(
        find.descendant(of: diff, matching: find.byType(EditableText)),
        'needle',
      );
      await pumpUntil(
        tester,
        () => find.text('1 of 1 matches').evaluate().isNotEmpty,
        operation: 'find historical comparison match',
      );
      final previous = find.byTooltip(shared.GitMessages.previousSearchMatch);
      final next = find.byTooltip(shared.GitMessages.nextSearchMatch);
      expect(previous, findsOneWidget);
      expect(next, findsOneWidget);
      expect(
        (tester.getCenter(previous).dy - tester.getCenter(next).dy).abs(),
        lessThan(1),
      );
      expect(container.read(searchSessionProvider).active, isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('file tree disables Git file actions without a repository', (
    tester,
  ) async {
    final temp = Directory.systemTemp.createTempSync(
      'busymark_no_git_file_menu_',
    );
    addTearDown(() {
      temp.deleteSync(recursive: true);
    });
    final readme = File('${temp.path}/README.md')..writeAsStringSync('# A\n');
    final service = _TabbedWorkspaceService(
      rootPath: temp.path,
      paths: [readme.path],
    );
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(_MemorySettingsStore()),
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
    await tester.pump();
    await pumpUntil(tester, () {
      final state = container.read(workspaceControllerProvider);
      return state.workspace != null && !state.isLoading;
    }, operation: 'finish workspace startup');
    await tester.pumpAndSettle();

    final nativeMenus = NativeMenuProbe(tester);
    await tester.tap(
      find.text('README.md').first,
      buttons: kSecondaryMouseButton,
    );
    await tester.pumpAndSettle();

    expect(nativeMenus.contains(l10n.addToGit), isTrue);
    expect(nativeMenus.enabled(l10n.addToGit), isFalse);
    expect(nativeMenus.contains(l10n.fileHistory), isTrue);
    expect(nativeMenus.enabled(l10n.fileHistory), isFalse);

    nativeMenus.close();
    await tester.pumpAndSettle();

    expect(nativeMenus.isOpen, isFalse);

    final treeRow = find.widgetWithText(BusyMarkSidebarTreeRow, 'README.md');
    final row = tester.widget<BusyMarkSidebarTreeRow>(treeRow);
    final controller = container.read(workspaceControllerProvider.notifier);
    for (var edit = 0; edit < 5; edit++) {
      controller.updateActiveText('# Edit $edit\n');
      await tester.pump();
      expect(tester.widget<BusyMarkSidebarTreeRow>(treeRow), same(row));
    }
    expect(
      container.read(workspaceControllerProvider).activeBuffer?.text,
      '# Edit 4\n',
    );
    await tester.pumpAndSettle();
  });

  for (final hiddenState in ['Log', 'collapsed']) {
    testWidgets(
      'actual window close protects failed message after $hiddenState',
      (tester) async {
        final temp = Directory.systemTemp.createTempSync(
          'busymark_hidden_draft_',
        );
        addTearDown(() => temp.deleteSync(recursive: true));
        final document = File('${temp.path}/Intro.md')
          ..writeAsStringSync('# Intro\n');
        final service = _TabbedWorkspaceService(
          rootPath: temp.path,
          paths: [document.path],
        );
        final gitClient = _shellGitClient(
          testGitSnapshot(testGitRepository(temp.path)),
        );
        final directory = Directory('${temp.path}/drafts');
        Completer<Directory>? finalWriteDirectory;
        final store = BusyMarkGitDraftStore(
          directory: () =>
              finalWriteDirectory?.future ?? Future.value(directory),
        );
        final workspaceController = _DraftDuringShutdownController();
        final other = BusyMarkGitDraftStore(directory: () async => directory);
        final native = _FakeNativeWindowController();
        final container = workspaceTestContainer(
          overrides: [
            ..._smokeAccentOverrides.skip(2),
            sharedGitClientFactoryProvider.overrideWithValue(
              ({required authorize, prompts}) => gitClient,
            ),
            sharedGitDraftStoreProvider.overrideWithValue(store),
            localSettingsStoreProvider.overrideWithValue(
              _MemorySettingsStore(),
            ),
            workspaceServiceProvider.overrideWithValue(service),
            workspaceControllerProvider.overrideWith(() => workspaceController),
            startupPathProvider.overrideWithValue(temp.path),
            nativeWindowControllerProvider.overrideWithValue(native),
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
        }, operation: 'open authoring workspace');
        await tester.pumpAndSettle();
        await container
            .read(appSettingsControllerProvider.notifier)
            .trustGitWorkspace(
              container.read(workspaceControllerProvider).workspace!.rootPath,
            );
        await _executeViewCommand(tester, BusyMarkCommandIds.sidebarGit);
        await pumpUntil(
          tester,
          () => find.byType(shared.GitCommitView).evaluate().isNotEmpty,
          operation: 'open actual Commit tool area',
        );
        final commit = tester.widget<shared.GitCommitView>(
          find.byType(shared.GitCommitView),
        );
        expect(commit.protectMessageDrafts, isFalse);
        final session = commit.session;
        var observed = false;
        unawaited(
          session
              .readMessageDraft(session.repository.presentationKey)
              .then((_) => observed = true),
        );
        await pumpUntil(
          tester,
          () => observed,
          operation: 'observe initial durable message',
        );
        await tester.runAsync(
          () => other.write(session.repository.presentationKey, 'saved C'),
        );
        final input = find.descendant(
          of: find.byType(shared.GitCommitView),
          matching: find.byType(EditableText),
        );
        await tester.enterText(input, 'local unsaved B');
        var saved = false;
        unawaited(session.flushMessageDrafts().then((_) => saved = true));
        await pumpUntil(
          tester,
          () => saved,
          operation: 'observe explicit message persistence conflict',
        );
        await tester.pump();
        expect(session.hasUnpersistedMessageDrafts, isTrue);
        if (hiddenState == 'Log') {
          final labels = AppLocalizations.of(
            tester.element(find.byType(shared.GitCommitView)),
          );
          await _chooseNativeSidebar(tester, labels.gitHostGitLog);
          await pumpUntil(
            tester,
            () => find.byType(shared.GitLogView).evaluate().isNotEmpty,
            operation: 'enter Log with failed commit draft',
          );
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.f9);
          await tester.pumpAndSettle();
          expect(find.byType(shared.GitCommitView), findsNothing);
        }
        expect(
          container.read(busyMarkGitDraftFlushProvider).liveSessions(),
          contains(session),
        );
        final window = container.read(windowControlServiceProvider);
        final closing = window.requestClose();
        await pumpUntil(
          tester,
          () => find
              .text(l10n.gitUiDiscardUnsavedCommitMessages)
              .evaluate()
              .isNotEmpty,
          operation: 'actual app close message guard',
        );
        native.listeners.single.onWindowClose();
        await tester.pump();
        expect(
          find.text(l10n.gitUiDiscardUnsavedCommitMessages),
          findsOneWidget,
        );
        await tester.tap(find.text(l10n.gitUiCancel).last);
        await tester.pumpAndSettle();
        await closing;
        expect(native.closeCount, 0);
        expect(session.draft, 'local unsaved B');
        await tester.runAsync(() async {
          expect(
            await other.read(session.repository.presentationKey),
            'saved C',
          );
        });
        Future<void>? finalWriting;
        workspaceController.onBeforeCloseFreeze = () {
          finalWriteDirectory = Completer<Directory>();
          if (hiddenState == 'collapsed') {
            session.setDraft('late unsaved D during document metadata');
            finalWriting = session.flushMessageDrafts();
          } else {
            finalWriting = store.write(
              'shutdown-checkpoint',
              'draft queued after asynchronous document metadata',
            );
          }
        };
        addTearDown(() {
          if (finalWriteDirectory?.isCompleted == false) {
            finalWriteDirectory!.complete(directory);
          }
        });
        final discard = window.requestClose();
        await pumpUntil(
          tester,
          () => find
              .text(l10n.gitUiDiscardUnsavedCommitMessages)
              .evaluate()
              .isNotEmpty,
          operation: 'repeat actual app close message guard',
        );
        await tester.tap(find.text(l10n.gitUiDiscardCommitMessages));
        await pumpUntil(
          tester,
          () => finalWriteDirectory != null,
          operation: 'queue draft during final document metadata',
        );
        await tester.pump();
        expect(
          native.closeCount,
          0,
          reason: 'Final storage flush follows awaited document metadata.',
        );
        finalWriteDirectory!.complete(directory);
        var completed = false;
        unawaited(discard.then((_) => completed = true));
        await pumpUntil(
          tester,
          () => completed,
          operation: 'finish final persistence and exact-revision close check',
        );
        await discard;
        await finalWriting;
        if (hiddenState == 'collapsed') {
          expect(
            native.closeCount,
            0,
            reason: 'Consent for B cannot discard later failed D.',
          );
          expect(session.draft, 'late unsaved D during document metadata');
          expect(session.hasUnpersistedMessageDrafts, isTrue);
          workspaceController.onBeforeCloseFreeze = null;
          final renewed = window.requestClose();
          await pumpUntil(
            tester,
            () => find
                .text(l10n.gitUiDiscardUnsavedCommitMessages)
                .evaluate()
                .isNotEmpty,
            operation: 'review newly unsaved message after veto',
          );
          await tester.tap(find.text(l10n.gitUiDiscardCommitMessages));
          await pumpUntil(
            tester,
            () => native.closeCount == 1,
            operation: 'complete newly reviewed draft discard',
          );
          await renewed;
        }
        expect(native.closeCount, 1);
        await tester.runAsync(() async {
          expect(
            await other.read(session.repository.presentationKey),
            'saved C',
          );
        });
        await tester.pumpWidget(const SizedBox.shrink());
        // The test owns this container independently of the widget tree. Stop
        // its live filesystem monitors before Flutter verifies pending timers.
        container.dispose();
      },
    );
  }

  for (final fail in [false, true]) {
    testWidgets(
      'workspace replacement before a frame retains the old Git draft failure=$fail',
      (tester) async {
        final temp = Directory.systemTemp.createTempSync(
          'busymark_replaced_draft_',
        );
        addTearDown(() => temp.deleteSync(recursive: true));
        final first = Directory('${temp.path}/first')..createSync();
        final second = Directory('${temp.path}/second')..createSync();
        for (final root in [first, second]) {
          File('${root.path}/Intro.md').writeAsStringSync('# Intro\n');
        }
        final directory = Directory.systemTemp.createTempSync(
          'busymark_replaced_messages_',
        );
        addTearDown(() => directory.deleteSync(recursive: true));
        Completer<Directory>? gate;
        final entered = Completer<void>();
        final store = BusyMarkGitDraftStore(
          directory: () {
            if (gate != null) {
              if (!entered.isCompleted) entered.complete();
              return gate.future;
            }
            return Future.value(directory);
          },
        );
        final other = BusyMarkGitDraftStore(directory: () async => directory);
        final native = _FakeNativeWindowController();
        final container = workspaceTestContainer(
          overrides: [
            ..._smokeAccentOverrides.skip(2),
            sharedGitClientFactoryProvider.overrideWithValue(
              ({required authorize, prompts}) =>
                  _SwitchingSharedGitReadFixture(first.path),
            ),
            sharedGitDraftStoreProvider.overrideWithValue(store),
            localSettingsStoreProvider.overrideWithValue(
              _MemorySettingsStore(),
            ),
            workspaceServiceProvider.overrideWithValue(
              _SwitchingTabbedWorkspaceService(first.path),
            ),
            startupPathProvider.overrideWithValue(first.path),
            nativeWindowControllerProvider.overrideWithValue(native),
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
        }, operation: 'open first workspace before replacement');
        await tester.pumpAndSettle();
        await container
            .read(appSettingsControllerProvider.notifier)
            .trustGitWorkspace(
              container.read(workspaceControllerProvider).workspace!.rootPath,
            );
        await _executeViewCommand(tester, BusyMarkCommandIds.sidebarGit);
        await pumpUntil(
          tester,
          () => find.byType(shared.GitCommitView).evaluate().isNotEmpty,
          operation: 'attach first actual scope and host',
        );
        final scope = tester.state(find.byType(BusyMarkGitWorkspaceScope));
        final old = tester
            .widget<shared.GitCommitView>(find.byType(shared.GitCommitView))
            .session;
        expect(old.repository.root, first.path);
        gate = Completer<Directory>();
        addTearDown(() {
          final pending = gate;
          if (pending != null && !pending.isCompleted) {
            pending.complete(directory);
          }
        });
        await tester.enterText(
          find.descendant(
            of: find.byType(shared.GitCommitView),
            matching: find.byType(EditableText),
          ),
          'pending local B',
        );
        await pumpUntil(
          tester,
          () => entered.isCompleted,
          operation: 'hold actual old-owner draft write before file resolution',
        );
        if (fail) {
          await tester.runAsync(
            () => other.write(
              old.repository.presentationKey,
              'other window saved C',
            ),
          );
        }
        final registry = container.read(busyMarkGitDraftFlushProvider);
        // Complete navigation before rendering the next frame so the old
        // workspace can only retire when the new attachment replaces it.
        await container
            .read(appSettingsControllerProvider.notifier)
            .trustGitWorkspace(second.path);
        await _replaceWorkspaceWithoutFrame(tester, container, second.path);
        expect(
          container.read(workspaceControllerProvider).workspace?.rootPath,
          second.path,
        );
        expect(
          tester
              .widget<BusyMarkGitWorkspaceScope>(
                find.byType(BusyMarkGitWorkspaceScope),
              )
              .workspace
              .rootPath,
          first.path,
        );
        await tester.pump();
        expect(
          tester.state(find.byType(BusyMarkGitWorkspaceScope)),
          same(scope),
        );
        expect(
          tester
              .widget<BusyMarkGitWorkspaceScope>(
                find.byType(BusyMarkGitWorkspaceScope),
              )
              .workspace
              .rootPath,
          second.path,
        );
        if (!fail) {
          expect(
            registry.liveSessions(),
            contains(old),
            reason: 'Workspace replacement must retain the pending old owner',
          );
        }
        var flushed = false;
        unawaited(registry.flush().then((_) => flushed = true));
        await tester.pump();
        expect(flushed, isFalse);
        gate.complete(directory);
        await pumpUntil(
          tester,
          () => flushed,
          operation: 'drain writes after workspace replacement',
        );
        expect(old.hasUnpersistedMessageDrafts, fail);
        expect(
          registry.liveSessions().contains(old),
          fail,
          reason: 'Workspace replacement must retain a failed old owner',
        );
        await tester.runAsync(() async {
          expect(
            await other.read(old.repository.presentationKey),
            fail ? 'other window saved C' : 'pending local B',
          );
        });
        await container
            .read(appSettingsControllerProvider.notifier)
            .trustGitWorkspace(
              container.read(workspaceControllerProvider).workspace!.rootPath,
            );
        await _executeViewCommand(tester, BusyMarkCommandIds.sidebarGit);
        await pumpUntil(
          tester,
          () => find.byType(shared.GitCommitView).evaluate().isNotEmpty,
          operation:
              'attach replacement repository without retargeting old draft',
        );
        final replacement = tester
            .widget<shared.GitCommitView>(find.byType(shared.GitCommitView))
            .session;
        expect(replacement.repository.root, second.path);
        expect(replacement.draft, isEmpty);
        if (fail) {
          final close = container
              .read(windowControlServiceProvider)
              .requestClose();
          await pumpUntil(
            tester,
            () => find
                .text(l10n.gitUiDiscardUnsavedCommitMessages)
                .evaluate()
                .isNotEmpty,
            operation:
                'actual close protects failed owner from prior workspace',
          );
          await tester.tap(find.text(l10n.gitUiCancel).last);
          await tester.pumpAndSettle();
          await close;
          expect(native.closeCount, 0);
        }
        await _replaceWorkspaceWithoutFrame(tester, container, first.path);
        await tester.pump();
        expect(
          tester.state(find.byType(BusyMarkGitWorkspaceScope)),
          same(scope),
        );
        await container
            .read(appSettingsControllerProvider.notifier)
            .trustGitWorkspace(
              container.read(workspaceControllerProvider).workspace!.rootPath,
            );
        await _executeViewCommand(tester, BusyMarkCommandIds.sidebarGit);
        await pumpUntil(
          tester,
          () => find.byType(shared.GitCommitView).evaluate().isNotEmpty,
          operation:
              'recover old-owner text after actual A to B to A navigation',
        );
        final reopened = tester
            .widget<shared.GitCommitView>(find.byType(shared.GitCommitView))
            .session;
        expect(reopened.repository.root, first.path);
        expect(reopened, isNot(same(old)));
        expect(reopened.draft, 'pending local B');
        expect(reopened.hasUnpersistedMessageDrafts, fail);
        expect(find.text('pending local B'), findsOneWidget);
        await tester.runAsync(() async {
          expect(
            await other.read(old.repository.presentationKey),
            fail ? 'other window saved C' : 'pending local B',
          );
          expect(
            await other.read(replacement.repository.presentationKey),
            isNull,
          );
        });
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  for (final fail in [false, true]) {
    testWidgets(
      'actual workspace retirement preserves pending draft failure=$fail',
      (tester) async {
        final temp = Directory.systemTemp.createTempSync(
          'busymark_retired_draft_',
        );
        addTearDown(() => temp.deleteSync(recursive: true));
        final document = File('${temp.path}/Intro.md')
          ..writeAsStringSync('# Intro\n');
        final directory = Directory.systemTemp.createTempSync(
          'busymark_retired_messages_',
        );
        addTearDown(() => directory.deleteSync(recursive: true));
        Completer<Directory>? gate;
        final entered = Completer<void>();
        final store = BusyMarkGitDraftStore(
          directory: () {
            if (gate != null) {
              if (!entered.isCompleted) entered.complete();
              return gate.future;
            }
            return Future.value(directory);
          },
        );
        final other = BusyMarkGitDraftStore(directory: () async => directory);
        final native = _FakeNativeWindowController();
        final container = workspaceTestContainer(
          overrides: [
            ..._smokeAccentOverrides.skip(2),
            sharedGitDraftStoreProvider.overrideWithValue(store),
            localSettingsStoreProvider.overrideWithValue(
              _MemorySettingsStore()
                ..value = AppSettings.defaults()
                    .copyWith(localeTag: fail ? 'de' : 'en')
                    .toJson(),
            ),
            workspaceServiceProvider.overrideWithValue(
              _TabbedWorkspaceService(
                rootPath: temp.path,
                paths: [document.path],
              ),
            ),
            startupPathProvider.overrideWithValue(temp.path),
            sharedGitClientFactoryProvider.overrideWithValue(
              ({required authorize, prompts}) =>
                  _shellGitClient(_gitSidebarShortcutState(temp.path)),
            ),
            nativeWindowControllerProvider.overrideWithValue(native),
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
        }, operation: 'open workspace for retirement');
        await tester.pumpAndSettle();
        await container
            .read(appSettingsControllerProvider.notifier)
            .trustGitWorkspace(
              container.read(workspaceControllerProvider).workspace!.rootPath,
            );
        await _executeViewCommand(tester, BusyMarkCommandIds.sidebarGit);
        await pumpUntil(
          tester,
          () => find.byType(shared.GitCommitView).evaluate().isNotEmpty,
          operation: 'attach actual workspace Git session',
        );
        final old = tester
            .widget<shared.GitCommitView>(find.byType(shared.GitCommitView))
            .session;
        gate = Completer<Directory>();
        addTearDown(() {
          final pending = gate;
          if (pending != null && !pending.isCompleted) {
            pending.complete(directory);
          }
        });
        await tester.enterText(
          find.descendant(
            of: find.byType(shared.GitCommitView),
            matching: find.byType(EditableText),
          ),
          'pending local B',
        );
        await pumpUntil(
          tester,
          () => entered.isCompleted,
          operation: 'hold concrete draft before file resolution',
        );
        if (fail) {
          await tester.runAsync(
            () => other.write(
              old.repository.presentationKey,
              'other window saved C',
            ),
          );
        }
        final registry = container.read(busyMarkGitDraftFlushProvider);
        await tester.pumpWidget(const SizedBox.shrink());
        expect(registry.liveSessions(), contains(old));
        var flushed = false;
        unawaited(registry.flush().then((_) => flushed = true));
        await tester.pump();
        expect(flushed, isFalse);
        gate.complete(directory);
        await pumpUntil(
          tester,
          () => flushed,
          operation: 'drain retired workspace message/store jobs',
        );
        expect(registry.liveSessions().contains(old), fail);
        await tester.runAsync(() async {
          expect(
            await other.read(old.repository.presentationKey),
            fail ? 'other window saved C' : 'pending local B',
          );
        });
        if (fail) {
          // The owner is retired, its original widget/localization context gone.
          // A current application context must still show a localized guard.
          container.read(appRouterProvider).go('/');
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: const BusyMarkApp(),
            ),
          );
          await tester.pumpAndSettle();
          final close = container
              .read(windowControlServiceProvider)
              .requestClose();
          final german = AppLocalizationsDe();
          await pumpUntil(
            tester,
            () => find
                .text(german.gitUiDiscardUnsavedCommitMessages)
                .evaluate()
                .isNotEmpty,
            operation: 'localized retired-owner close confirmation',
          );
          await tester.tap(find.text(german.gitUiCancel).last);
          await tester.pumpAndSettle();
          await close;
          expect(native.closeCount, 0);
          container.read(appRouterProvider).go('/workspace');
          await tester.pumpAndSettle();
          await container
              .read(appSettingsControllerProvider.notifier)
              .trustGitWorkspace(
                container.read(workspaceControllerProvider).workspace!.rootPath,
              );
          await _executeViewCommand(tester, BusyMarkCommandIds.sidebarGit);
          await pumpUntil(
            tester,
            () => find.byType(shared.GitCommitView).evaluate().isNotEmpty,
            operation: 'reopen original worktree with retained local draft',
          );
          final reopened = tester
              .widget<shared.GitCommitView>(find.byType(shared.GitCommitView))
              .session;
          expect(reopened, isNot(same(old)));
          expect(reopened.draft, 'pending local B');
          expect(reopened.hasUnpersistedMessageDrafts, isTrue);
          expect(find.text('pending local B'), findsOneWidget);
          await tester.pumpWidget(const SizedBox.shrink());
        }
      },
    );
  }
}
