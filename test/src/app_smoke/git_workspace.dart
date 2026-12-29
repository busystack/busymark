part of '../app_smoke_test.dart';

void _registerGitWorkspace(AppLocalizationsEn l10n) {
  for (final kind in [
    WorkspaceKind.markdownFolder,
    WorkspaceKind.writersideModule,
  ]) {
    for (final view in ['Commit', 'Git Log']) {
      testWidgets(
        '${kind.name} Sidebar selector opens $view before discovery and confirms trust explicitly',
        (tester) async {
          tester.view.physicalSize = const Size(1440, 1000);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final fixture = await _tabWorkspace(
            tester,
            git: true,
            openGitComparisons: false,
            trustGit: false,
            delayDiscovery: true,
            kind: kind,
          );
          final container = fixture.container;
          final workspace = container
              .read(workspaceControllerProvider)
              .workspace!;
          final buffer = container
              .read(workspaceControllerProvider)
              .activeBuffer;
          expect(container.read(gitWorkspaceSnapshotProvider), isNull);
          expect(fixture.sharedClient.discoveryEntered.isCompleted, isTrue);
          final menus = NativeMenuProbe(tester);
          await tester.tap(
            find.byKey(const ValueKey('workspace-sidebar-view-menu')),
          );
          await tester.pumpAndSettle();
          expect(menus.enabled('Commit'), isTrue);
          expect(menus.enabled('Git Log'), isTrue);
          await menus.choose(view, settle: false);
          await pumpUntil(
            tester,
            () => fixture.sharedClient.discoveryEntered.isCompleted,
            operation: 'start $view discovery through the Sidebar selector',
          );
          expect(container.read(gitWorkspaceSnapshotProvider), isNull);
          expect(find.byType(shared.GitFeatureSidebar), findsNothing);
          fixture.sharedClient.discoveryGate!.complete();
          await pumpUntil(
            tester,
            () => find.byType(shared.GitFeatureSidebar).evaluate().isNotEmpty,
            operation: 'discover the authoring workspace root',
          );
          final sidebar = tester.widget<shared.GitFeatureSidebar>(
            find.byType(shared.GitFeatureSidebar),
          );
          expect(
            sidebar.view,
            view == 'Git Log'
                ? shared.GitSidebarView.log
                : shared.GitSidebarView.commit,
          );
          expect(
            sidebar.controller.session.repository.root,
            workspace.rootPath,
          );
          expect(fixture.sharedClient.statusReads, greaterThan(0));
          expect(sidebar.trusted, isFalse);
          expect(
            container
                .read(appSettingsControllerProvider)
                .trustsGitWorkspace(workspace.rootPath),
            isFalse,
          );
          if (view == 'Git Log') {
            expect(find.byType(shared.GitLogView), findsOneWidget);
            await tester.tap(
              find.byKey(const ValueKey('workspace-sidebar-view-menu')),
            );
            await tester.pumpAndSettle();
            await menus.choose('Commit');
          }
          expect(find.text(l10n.gitOperationsRequireTrust), findsOneWidget);
          expect(find.byType(shared.GitCommitView), findsNothing);
          await tester.tap(find.text(l10n.gitTrustWorkspace));
          await pumpUntil(
            tester,
            () => find.byType(shared.GitNativeDialog).evaluate().isNotEmpty,
            operation: 'show explicit trust confirmation',
          );
          expect(
            container
                .read(appSettingsControllerProvider)
                .trustsGitWorkspace(workspace.rootPath),
            isFalse,
          );
          expect(find.textContaining(workspace.rootPath), findsOneWidget);
          await tester.tap(
            find.byKey(const ValueKey('busy-mark-git-trust-confirm')),
          );
          await pumpUntil(
            tester,
            () => find.byType(shared.GitCommitView).evaluate().isNotEmpty,
            operation: 'show authorized Commit after confirmation',
          );
          expect(
            container
                .read(appSettingsControllerProvider)
                .trustsGitWorkspace(workspace.rootPath),
            isTrue,
          );
          expect(
            container.read(workspaceControllerProvider).activeBuffer,
            same(buffer),
          );
          expect(fixture.service.saveCount, 0);
          expect(_comparisonTabs(container).entries, isEmpty);
          expect(tester.takeException(), isNull);
        },
      );

      for (final outcome in ['non-Git', 'failure', 'ancestor', 'nested']) {
        testWidgets(
          '${kind.name} Sidebar selector opens $view with $outcome discovery UI',
          (tester) async {
            tester.view.physicalSize = const Size(1440, 1000);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);
            final fixture = await _tabWorkspace(
              tester,
              git: true,
              openGitComparisons: false,
              trustGit: false,
              hasRepository: outcome != 'non-Git',
              discoveryError: outcome == 'failure'
                  ? const shared.GitException(shared.GitErrorCode.disconnected)
                  : null,
              descendantWorkspace: outcome == 'ancestor',
              nestedRepository: outcome == 'nested',
              kind: kind,
            );
            expect(
              fixture.container.read(gitWorkspaceSnapshotProvider),
              isNull,
            );
            if (outcome == 'failure') {
              fixture.sharedClient.discoveryError = const shared.GitException(
                shared.GitErrorCode.disconnected,
              );
            }
            await _chooseNativeSidebar(tester, view);
            await pumpUntil(
              tester,
              () => switch (outcome) {
                'non-Git' =>
                  find.text(l10n.gitNotRepositoryMessage).evaluate().isNotEmpty,
                'failure' =>
                  find.byType(shared.GitFailurePanel).evaluate().isNotEmpty,
                _ =>
                  find
                      .text(l10n.gitWorkspaceRootRequired)
                      .evaluate()
                      .isNotEmpty,
              },
              operation: 'retain the existing $outcome discovery UI',
            );
            expect(fixture.sharedClient.discoveryEntered.isCompleted, isTrue);
            expect(fixture.sharedClient.statusReads, 0);
            expect(find.byType(shared.GitCommitView), findsNothing);
            expect(find.byType(shared.GitLogView), findsNothing);
            expect(find.text(l10n.gitTrustWorkspace), findsNothing);
            expect(
              find.text(l10n.gitHostInitializeHere),
              outcome == 'non-Git' ? findsOneWidget : findsNothing,
            );
            expect(
              find.text(l10n.gitHostCloneRepository2),
              outcome == 'non-Git' ? findsOneWidget : findsNothing,
            );
            expect(fixture.service.saveCount, 0);
            expect(_comparisonTabs(fixture.container).entries, isEmpty);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }

  testWidgets(
    'a discovery retry leaves its failure state and reaches exclusive trust',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final fixture = await _tabWorkspace(
        tester,
        git: true,
        openGitComparisons: false,
        trustGit: false,
        hasRepository: false,
      );
      fixture.sharedClient.state = _gitDiffState(fixture.service.rootPath);
      fixture.sharedClient.discoveryError = const shared.GitException(
        shared.GitErrorCode.disconnected,
      );
      await _chooseNativeSidebar(tester, l10n.gitCommit);
      await pumpUntil(
        tester,
        () => find.byType(shared.GitFailurePanel).evaluate().isNotEmpty,
        operation: 'show discovery failure',
      );
      await tester.tap(
        find.descendant(
          of: find.byType(shared.GitFailurePanel),
          matching: find.text(l10n.gitUiRefresh),
        ),
      );
      await pumpUntil(
        tester,
        () => find.text(l10n.gitTrustWorkspace).evaluate().isNotEmpty,
        operation: 'retry eligible root discovery',
      );
      expect(find.byType(shared.GitFailurePanel), findsNothing);
      expect(find.byType(shared.GitCommitView), findsNothing);
      expect(fixture.service.saveCount, 0);
    },
  );

  testWidgets(
    'descendant workspace rejects ancestor Git at the actual host boundary',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final fixture = await _tabWorkspace(
        tester,
        git: true,
        openGitComparisons: false,
        descendantWorkspace: true,
      );
      await _chooseNativeSidebar(tester, l10n.gitCommit);
      await pumpUntil(
        tester,
        () => find.text(l10n.gitWorkspaceRootRequired).evaluate().isNotEmpty,
        operation: 'explain root-only workspace eligibility',
      );
      expect(find.byType(shared.GitCommitView), findsNothing);
      expect(find.text(l10n.gitHostInitializeHere), findsNothing);
      expect(find.text(l10n.gitTrustWorkspace), findsNothing);
      expect(fixture.sharedClient.statusReads, 0);
      expect(_comparisonTabs(fixture.container).entries, isEmpty);
      final workspace = fixture.container
          .read(workspaceControllerProvider)
          .workspace!;
      final retained = SharedGitReview(
        fixture.sharedClient.repository!,
        reviewToken: 'retained-parent-review',
        comparison: shared.GitComparison(
          shared.RepoPath.text('README.md'),
          const shared.ContentVersion.index(),
          const shared.ContentVersion.working(),
        ),
      );
      fixture.container
          .read(sharedGitReviewProvider.notifier)
          .open(workspace.id, retained);
      await pumpUntil(
        tester,
        () => find.text(l10n.gitWorkspaceRootRequired).evaluate().length == 2,
        operation: 'retained ineligible comparison reports its original owner',
      );
      expect(_comparisonTabs(fixture.container).entries.single, same(retained));
      expect(fixture.sharedClient.statusReads, 0);
      expect(tester.takeException(), isNull);
      expect(fixture.service.saveCount, 0);
      expect(File('${fixture.service.rootPath}/.git').existsSync(), isFalse);
    },
  );

  for (final pendingTrust in [false, true]) {
    testWidgets(
      'workspace switch rejects late ${pendingTrust ? 'trust authorization' : 'root discovery'}',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final fixture = await _tabWorkspace(
          tester,
          git: true,
          openGitComparisons: false,
          trustGit: false,
          switchingWorkspace: true,
          delayDiscovery: !pendingTrust,
        );
        final container = fixture.container;
        final oldRoot = container
            .read(workspaceControllerProvider)
            .workspace!
            .rootPath;
        final next = Directory.systemTemp.createTempSync(
          'busymark_root_switch_',
        );
        addTearDown(() => next.deleteSync(recursive: true));
        File('${next.path}/Intro.md').writeAsStringSync('# Next\n');
        await _chooseNativeSidebar(tester, l10n.gitCommit);
        await pumpUntil(
          tester,
          () => fixture.sharedClient.discoveryEntered.isCompleted,
          operation: 'hold discovered root before attachment',
        );
        if (pendingTrust) {
          await pumpUntil(
            tester,
            () => find.text(l10n.gitTrustWorkspace).evaluate().isNotEmpty,
            operation: 'first workspace trust screen',
          );
          await tester.tap(find.text(l10n.gitTrustWorkspace));
          await pumpUntil(
            tester,
            () => find.byType(shared.GitNativeDialog).evaluate().isNotEmpty,
            operation: 'hold explicit trust confirmation',
          );
          await tester.pumpAndSettle();
        }
        await _replaceWorkspaceWithoutFrame(tester, container, next.path);
        await tester.pump();
        if (pendingTrust) {
          await tester.tap(find.text(l10n.gitTrustWorkspace).last);
        } else {
          fixture.sharedClient.discoveryGate!.complete();
        }
        // Commit stays selected and the fixture still reports the old root.
        await pumpUntil(
          tester,
          () => find.text(l10n.gitWorkspaceRootRequired).evaluate().isNotEmpty,
          operation: 'reject the previous root in the new workspace',
        );
        await tester.pumpAndSettle();
        expect(
          container.read(workspaceControllerProvider).workspace!.rootPath,
          next.path,
        );
        expect(
          container
              .read(appSettingsControllerProvider)
              .trustsGitWorkspace(oldRoot),
          isFalse,
        );
        expect(
          container
              .read(appSettingsControllerProvider)
              .trustsGitWorkspace(next.path),
          isFalse,
        );
        expect(find.byType(shared.GitCommitView), findsNothing);
        expect(_comparisonTabs(container).entries, isEmpty);
        if (!pendingTrust) expect(fixture.sharedClient.statusReads, 0);
        expect(fixture.service.saveCount, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'Commit trust is exclusive, cancel is safe, and revocation retains its draft',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final fixture = await _tabWorkspace(
        tester,
        git: true,
        openGitComparisons: false,
        trustGit: false,
      );
      final container = fixture.container;
      final root = container
          .read(workspaceControllerProvider)
          .workspace!
          .rootPath;
      await _executeViewCommand(tester, BusyMarkCommandIds.sidebarGit);
      await pumpUntil(
        tester,
        () => find.text(l10n.gitOperationsRequireTrust).evaluate().isNotEmpty,
        operation: 'exclusive Commit trust screen',
      );
      expect(find.byType(shared.GitCommitView), findsNothing);
      expect(find.byTooltip('Actions'), findsNothing);
      expect(find.text(l10n.gitTrustRequiredMessage), findsNothing);
      expect(find.text('Commit and Push'), findsNothing);
      final trustFocus = tester
          .widget<FocusableActionDetector>(
            find
                .ancestor(
                  of: find.text(l10n.gitTrustWorkspace),
                  matching: find.byType(FocusableActionDetector),
                )
                .first,
          )
          .focusNode!;
      trustFocus.requestFocus();
      await tester.pump();
      expect(trustFocus.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await pumpUntil(
        tester,
        () => find.byType(shared.GitNativeDialog).evaluate().isNotEmpty,
        operation: 'native trust confirmation',
      );
      await tester.pumpAndSettle();
      final dialog = find.byType(shared.GitNativeDialog);
      expect(
        find.descendant(of: dialog, matching: find.textContaining(root)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: dialog,
          matching: find.textContaining(l10n.gitTrustRequiredMessage),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: dialog,
          matching: find.text(l10n.gitOperationsRequireTrust),
        ),
        findsNothing,
      );
      await tester.tap(find.text(l10n.cancel).last);
      await tester.pumpAndSettle();
      expect(
        container.read(appSettingsControllerProvider).trustsGitWorkspace(root),
        isFalse,
      );
      expect(find.byType(shared.GitCommitView), findsNothing);
      await tester.tap(find.text(l10n.gitTrustWorkspace));
      await pumpUntil(
        tester,
        () => find.byType(shared.GitNativeDialog).evaluate().isNotEmpty,
        operation: 'native trust confirmation',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.gitTrustWorkspace).last);
      await pumpUntil(
        tester,
        () => find.byType(shared.GitCommitView).evaluate().isNotEmpty,
        operation: 'authorized Commit form',
      );
      final commit = find.byType(shared.GitCommitView);
      final session = tester.widget<shared.GitCommitView>(commit).session;
      await tester.enterText(
        find.descendant(of: commit, matching: find.byType(EditableText)),
        'Retained trust draft',
      );
      await tester.pump();
      final settings = container.read(appSettingsControllerProvider);
      expect(
        AppSettings.fromJson(settings.toJson()).trustsGitWorkspace(root),
        isTrue,
      );
      await container
          .read(appSettingsControllerProvider.notifier)
          .revokeGitWorkspaceTrust(root);
      await tester.pumpAndSettle();
      expect(find.byType(shared.GitCommitView), findsNothing);
      expect(find.text('Commit and Push'), findsNothing);
      final mutations = fixture.sharedClient.statusReads;
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(fixture.sharedClient.statusReads, mutations);
      expect(session.draft, 'Retained trust draft');
      await container
          .read(appSettingsControllerProvider.notifier)
          .trustGitWorkspace(root);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<shared.GitCommitView>(find.byType(shared.GitCommitView))
            .session,
        same(session),
      );
      expect(find.text('Retained trust draft'), findsOneWidget);
      expect(_comparisonTabs(container).entries, isEmpty);
    },
  );

  testWidgets(
    'Git sidebar files open ordinary independent tabs and preserve unsaved authoring state',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final temp = Directory.systemTemp.createTempSync('busymark_git_find_');
      addTearDown(() => temp.deleteSync(recursive: true));
      final file = File('${temp.path}/Intro.md')
        ..writeAsStringSync('# Intro.md\n');
      final gitState = testGitSnapshot(testGitRepository(temp.path), [
        testGitChange('README.md', index: 'M'),
      ]);
      final client = _ComparisonTabReadFixture(gitState);
      final container = workspaceTestContainer(
        overrides: [
          sharedGitDraftStoreProvider.overrideWithValue(
            shared.MemoryGitDraftStore(),
          ),
          sharedGitClientFactoryProvider.overrideWithValue(
            ({required authorize, prompts}) => client,
          ),
          ..._smokeAccentOverrides.skip(2),
          localSettingsStoreProvider.overrideWithValue(
            _MemorySettingsStore()
              ..value = AppSettings.defaults()
                  .copyWith(
                    autoSave: false,
                    validateOnEdit: false,
                    documentViewMode: DocumentViewModePreference.source,
                  )
                  .toJson(),
          ),
          workspaceServiceProvider.overrideWithValue(
            _TabbedWorkspaceService(rootPath: temp.path, paths: [file.path]),
          ),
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
      }, operation: 'open authoring workspace');
      final workspace = container.read(workspaceControllerProvider).workspace!;
      final source = find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.controller?.text == '# Intro.md\n',
      );
      final document = tester.widget<TextField>(source).controller!;
      await tester.enterText(source, '# Unsaved authoring text\n');
      document.selection = const TextSelection.collapsed(offset: 7);
      await tester.pump();
      final originalValue = document.value;
      await container
          .read(appSettingsControllerProvider.notifier)
          .trustGitWorkspace(
            container.read(workspaceControllerProvider).workspace!.rootPath,
          );
      await _executeViewCommand(tester, BusyMarkCommandIds.sidebarGit);
      await pumpUntil(
        tester,
        () => find.byType(shared.GitCommitView).evaluate().isNotEmpty,
        operation: 'attach Commit sidebar',
      );
      await tester.pumpAndSettle();
      final commit = find.byType(shared.GitCommitView);
      await tester.enterText(
        find.descendant(of: commit, matching: find.byType(EditableText)),
        'Independent commit draft',
      );
      final commitSession = tester.widget<shared.GitCommitView>(commit).session;
      final rows = find.descendant(
        of: commit,
        matching: find.text('README.md'),
      );
      expect(rows, findsNWidgets(2));
      await tester.tap(rows.first);
      await tester.pump(const Duration(milliseconds: 350));
      await pumpUntil(
        tester,
        () => find
            .descendant(
              of: find.byType(shared.GitDiffView),
              matching: find.byType(SelectableRegion),
            )
            .evaluate()
            .isNotEmpty,
        operation: 'load staged comparison',
      );
      await tester.pumpAndSettle();
      var tabs = container.read(sharedGitReviewProvider)[workspace.id]!;
      expect(tabs.entries, hasLength(1));
      final staged = tabs.active!;
      expect(staged.comparison.right.kind, shared.ContentKind.indexVersion);
      final comparisonTitle = tester
          .widget<BusyMarkLinuxHeaderTitle>(
            find.byType(BusyMarkLinuxHeaderTitle),
          )
          .text;
      expect(comparisonTitle, contains('README.md'));
      expect(comparisonTitle, contains('Index'));
      final commands = container.read(busyMarkCommandRegistryProvider);
      expect(await commands.execute(BusyMarkCommandIds.viewReading), isFalse);
      expect(
        container
            .read(workspaceControllerProvider)
            .activeBuffer!
            .editorState
            .mode,
        DocumentViewModePreference.source,
      );
      expect(
        container.read(appSettingsControllerProvider).documentViewMode,
        DocumentViewModePreference.source,
      );
      await tester.tap(rows.last);
      await tester.pump(const Duration(milliseconds: 350));
      await pumpUntil(
        tester,
        () => find
            .descendant(
              of: find.byType(shared.GitDiffView),
              matching: find.byType(SelectableRegion),
            )
            .evaluate()
            .isNotEmpty,
        operation: 'load independently captured comparison',
      );
      await tester.pumpAndSettle();
      tabs = container.read(sharedGitReviewProvider)[workspace.id]!;
      expect(tabs.entries, hasLength(2));
      final unstaged = tabs.active!;
      expect(unstaged.comparison.left.kind, shared.ContentKind.indexVersion);
      expect(unstaged.id, isNot(staged.id));
      expect(document.value, originalValue);
      expect(find.byKey(ValueKey('gitDiff:${staged.id}')), findsOneWidget);
      expect(find.byKey(ValueKey('gitDiff:${unstaged.id}')), findsOneWidget);
      await tester.tap(find.byKey(ValueKey('gitDiff:${staged.id}')));
      await tester.pumpAndSettle();
      expect(
        container.read(sharedGitReviewProvider)[workspace.id]!.active,
        same(staged),
      );
      await _chooseNativeSidebar(tester, l10n.gitHostGitLog);
      await _chooseInspectorCommit(tester, _sidebarCommit.subject);
      await pumpUntil(
        tester,
        () => find
            .byKey(const ValueKey('git-changed-files'))
            .evaluate()
            .isNotEmpty,
        operation: 'load historical inspector',
      );
      await tester.pumpAndSettle();
      expect(
        container.read(sharedGitReviewProvider)[workspace.id]!.active,
        same(staged),
      );
      expect(commitSession.draft, 'Independent commit draft');
      final inspector = find.byWidgetPredicate(
        (widget) => widget is shared.GitLogView && widget.inspector,
      );
      expect(inspector, findsOneWidget);
      await tester.tap(
        find.descendant(of: inspector, matching: find.text('README.md')),
      );
      await tester.pump();
      await pumpUntil(
        tester,
        () => find
            .descendant(
              of: find.byType(shared.GitDiffView),
              matching: find.byType(SelectableRegion),
            )
            .evaluate()
            .isNotEmpty,
        operation: 'load independently captured comparison',
      );
      await tester.pumpAndSettle();
      tabs = container.read(sharedGitReviewProvider)[workspace.id]!;
      expect(tabs.entries, hasLength(3));
      expect(tabs.active!.historical, isTrue);
      expect(document.value, originalValue);
      expect(
        container.read(workspaceControllerProvider).activeBuffer!.isDirty,
        isTrue,
      );
      expect(find.text(l10n.gitReturnToDocument), findsNothing);
      expect(find.byKey(const ValueKey('editor-tab-strip')), findsOneWidget);
      await _chooseNativeSidebar(tester, l10n.gitCommit);
      await tester.pumpAndSettle();
      expect(commitSession.draft, 'Independent commit draft');
      expect(
        container.read(sharedGitReviewProvider)[workspace.id]!.entries,
        hasLength(3),
      );
      expect(document.value, originalValue);
      final nativeTabMenus = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('busymark/native_menus'),
        (call) async {
          nativeTabMenus.add(call);
          return call.method == 'show' ? 0 : true;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('busymark/native_menus'),
          null,
        ),
      );
      final historical = _comparisonTabs(container).active!;
      await tester.tap(
        find.byKey(ValueKey('gitDiff:${historical.id}')),
        buttons: kSecondaryMouseButton,
      );
      await tester.pumpAndSettle();
      expect(
        nativeTabMenus.where((call) => call.method == 'show'),
        hasLength(1),
      );
      final nativeItems =
          (nativeTabMenus.first.arguments as Map)['entries'] as List;
      expect(nativeItems.map((item) => (item as Map)['label']), [
        l10n.close,
        l10n.closeOtherTabs,
        l10n.shortcutCloseAllTabs,
      ]);
      expect(_comparisonTabs(container).entries, hasLength(2));
      expect(
        _comparisonTabs(
          container,
        ).entries.any((entry) => entry.id == historical.id),
        isFalse,
      );
      expect(document.value, originalValue);
      expect(
        container.read(workspaceControllerProvider).activeBuffer!.isDirty,
        isTrue,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Git comparison retains its search action while Ctrl+F reaches application search',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final temp = Directory.systemTemp.createTempSync('busymark_git_find_');
      addTearDown(() => temp.deleteSync(recursive: true));
      final file = File('${temp.path}/Intro.md')
        ..writeAsStringSync('# Intro.md\n');
      final gitState = _gitSidebarShortcutState(temp.path);
      final client = _SearchableGitReadFixture(gitState);
      final container = workspaceTestContainer(
        overrides: [
          sharedGitDraftStoreProvider.overrideWithValue(
            shared.MemoryGitDraftStore(),
          ),
          sharedGitClientFactoryProvider.overrideWithValue(
            ({required authorize, prompts}) => client,
          ),
          ..._smokeAccentOverrides.skip(2),
          localSettingsStoreProvider.overrideWithValue(
            _MemorySettingsStore()
              ..value = AppSettings.defaults()
                  .copyWith(
                    autoSave: false,
                    validateOnEdit: false,
                    documentViewMode: DocumentViewModePreference.source,
                  )
                  .toJson(),
          ),
          workspaceServiceProvider.overrideWithValue(
            _TabbedWorkspaceService(rootPath: temp.path, paths: [file.path]),
          ),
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
      }, operation: 'open authoring workspace');
      final workspace = container.read(workspaceControllerProvider).workspace!;
      container
          .read(sharedGitReviewProvider.notifier)
          .open(
            workspace.id,
            SharedGitReview(
              client.repository!,
              comparison: shared.GitComparison(
                shared.RepoPath.text('README.md'),
                const shared.ContentVersion.index(),
                const shared.ContentVersion.working(),
              ),
            ),
          );
      final review = find.byType(shared.GitDiffView);
      final comparisonText = find.descendant(
        of: review,
        matching: find.byType(SelectableRegion),
      );
      await pumpUntil(
        tester,
        () => comparisonText.evaluate().isNotEmpty,
        operation: 'load shared comparison',
      );
      await tester.pumpAndSettle();
      await tester.tap(comparisonText.first);
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(container.read(searchSessionProvider).active, isTrue);
      expect(find.byKey(const ValueKey('shared-search-query')), findsOneWidget);
      expect(
        find.descendant(of: review, matching: find.byType(EditableText)),
        findsNothing,
        reason: 'The retired Git-local Ctrl+F must not open comparison search',
      );
      container.read(searchSessionProvider.notifier).close();
      await tester.pumpAndSettle();
      final searchAction = find.byKey(const ValueKey('git-diff-search'));
      if (searchAction.evaluate().isNotEmpty) {
        await tester.tap(searchAction);
      } else {
        await _chooseNativeGitMenu(
          tester,
          find.byKey(const ValueKey('git-diff-overflow')),
          l10n.gitUiSearchComparison,
        );
      }
      await tester.pumpAndSettle();
      expect(container.read(searchSessionProvider).active, isFalse);
      final query = find.descendant(
        of: review,
        matching: find.byType(EditableText),
      );
      expect(query, findsOneWidget);
      expect(tester.widget<EditableText>(query).focusNode.hasFocus, isTrue);
      await tester.enterText(query, 'needle');
      await pumpUntil(
        tester,
        () => find.text('1 of 1 matches').evaluate().isNotEmpty,
        operation: 'finish background Git comparison search',
      );
      expect(tester.widget<EditableText>(query).controller.text, 'needle');
      expect(container.read(searchSessionProvider).query, isEmpty);
      expect(
        container.read(workspaceControllerProvider).activeBuffer!.text,
        '# Intro.md\n',
      );
      final documentTab = find.descendant(
        of: find.byKey(const ValueKey('editor-tab-strip')),
        matching: find.text('Intro.md'),
      );
      await tester.tap(documentTab);
      await tester.pumpAndSettle();
      final document = find.byWidgetPredicate(
        (w) => w is TextField && w.controller?.text == '# Intro.md\n',
      );
      await tester.tap(document);
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(container.read(searchSessionProvider).active, isTrue);
      expect(review, findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
