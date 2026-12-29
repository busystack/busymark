part of '../app_smoke_test.dart';

void _registerWritersideSidebar(AppLocalizationsEn l10n) {
  testWidgets('Writerside sidebar commands survive document view changes', (
    tester,
  ) async {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.defaultRouteNameTestValue = '/workspace';
    addTearDown(() {
      binding.platformDispatcher.defaultRouteNameTestValue = '/';
    });
    const clipboardChannel = MethodChannel(richClipboardChannelName);
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      clipboardChannel,
      (call) async => call.method == 'read'
          ? <String, Object?>{
              'text': 'Native sidebar clipboard record',
              'generation': 1,
            }
          : null,
    );
    addTearDown(
      () => binding.defaultBinaryMessenger.setMockMethodCallHandler(
        clipboardChannel,
        null,
      ),
    );
    final root = Directory('test/fixtures/writerside/basic_project').absolute;
    final workspace = (await tester.runAsync(
      () => const WorkspaceService().openPath(root.path),
    ))!;
    final source = workspace.markdown?.source ?? '';
    final activePath = workspace.activeFilePath!;
    final activeBuffer = DocumentBuffer(
      id: 'writerside-sidebar-active',
      filePath: activePath,
      text: source,
      lastSavedText: source,
      dirty: false,
    );
    final controller = _MutableWorkspaceController(
      WorkspaceState(
        workspace: workspace,
        documentBuffers: [activeBuffer],
        activeBufferId: activeBuffer.id,
      ),
    );
    final container = workspaceTestContainer(
      overrides: [
        _smokeAccentOverrides.first,
        ..._smokeAccentOverrides.skip(2),
        localSettingsStoreProvider.overrideWithValue(_MemorySettingsStore()),
        workspaceControllerProvider.overrideWith(() => controller),
        sharedGitClientFactoryProvider.overrideWithValue(
          ({required authorize, prompts}) =>
              _shellGitClient(_gitSidebarShortcutState(workspace.rootPath)),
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

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('workspace-sidebar-primary-label')),
        matching: find.text('BusyMark Test'),
      ),
      findsOneWidget,
    );

    Future<void> selectView(LogicalKeyboardKey key) async {
      if (key == LogicalKeyboardKey.digit4) {
        await container
            .read(appSettingsControllerProvider.notifier)
            .trustGitWorkspace(
              container.read(workspaceControllerProvider).workspace!.rootPath,
            );
      }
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
      expect(controller.selectDocumentView(expectedMode), isTrue);
      await tester.pumpAndSettle();
      expect(
        container.read(appSettingsControllerProvider).documentViewMode,
        expectedMode,
      );
    }

    await setDocumentViewMode(DocumentViewModePreference.source);
    final activeDocumentField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField &&
          widget.controller?.text.contains('# Introduction') == true,
    );
    expect(activeDocumentField, findsOneWidget);
    await tester.tap(activeDocumentField);
    await tester.pump();

    final primaryRow = find.byKey(
      const ValueKey('workspace-sidebar-primary-row'),
    );
    const firstContentKey = ValueKey('workspace-sidebar-first-content');
    Finder viewMarker(LogicalKeyboardKey key) {
      return switch (key) {
        LogicalKeyboardKey.digit1 => find.byKey(
          const ValueKey('workspace-sidebar-path-menu'),
        ),
        LogicalKeyboardKey.digit2 => find.byTooltip(l10n.actions),
        LogicalKeyboardKey.digit3 => find.byKey(
          const ValueKey('workspace-sidebar-outline-tree'),
        ),
        LogicalKeyboardKey.digit4 => find.text(l10n.gitNoChanges),
        _ => throw ArgumentError.value(key, 'key'),
      };
    }

    Finder? actionMenuMarker(LogicalKeyboardKey key) {
      if (key == LogicalKeyboardKey.digit1) {
        return find.byKey(const ValueKey('workspace-sidebar-path-menu'));
      }
      if (key == LogicalKeyboardKey.digit2) {
        return find.byKey(const ValueKey('workspace-sidebar-toc-menu'));
      }
      if (key == LogicalKeyboardKey.digit3) {
        return find.byKey(
          const ValueKey('workspace-sidebar-outline-file-menu'),
        );
      }
      if (key == LogicalKeyboardKey.digit4) {
        return find.byKey(const ValueKey('workspace-sidebar-branch-menu'));
      }
      return null;
    }

    final headerPositions = <String, Offset>{};
    double? contextTextCenter;
    void verifyIdentityHeader(String title, {bool hasContext = true}) {
      final header = find.byWidgetPredicate(
        (w) =>
            w is shared.NativeSidebarHeader && w.title == title ||
            w is BusyMarkSidebarHeader && w.title == title,
      );
      expect(header, findsOneWidget);
      final dynamic widget = tester.widget(header);
      expect(widget.contextLine != null, hasContext);
      final expectedIcon = {
        l10n.files: BusyMarkGlyphs.folder,
        l10n.toc: BusyMarkGlyphs.orderedList,
        l10n.outline: BusyMarkGlyphs.indentFor(TextDirection.ltr),
        l10n.gitUiCommit: BusyMarkGlyphs.branch,
        l10n.gitHostGitLog: BusyMarkGlyphs.history,
        l10n.localHistory: BusyMarkGlyphs.history,
        l10n.clipboardHistory: BusyMarkGlyphs.paste,
        l10n.references: BusyMarkGlyphs.link,
      }[title]!;
      expect((widget.leading as Icon).icon, expectedIcon);
      final actions = widget.actions as List<Widget>;
      for (var i = 1; i < actions.length; i++) {
        expect(
          tester.getRect(find.byWidget(actions[i - 1])).right,
          lessThan(tester.getRect(find.byWidget(actions[i])).left),
        );
      }
      final heading = find.descendant(of: header, matching: find.text(title));
      final text = tester.widget<Text>(heading);
      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
      final pos = tester.getTopLeft(heading);
      headerPositions[title] = pos;
      expect(
        tester
            .widget<BusyMarkHeaderPopupMenuButton>(
              find.byKey(const ValueKey('workspace-sidebar-view-menu')),
            )
            .icon,
        BusyMarkGlyphs.sidebarViews,
      );
      final guide = headerPositions.values.first;
      expect(pos.dx, closeTo(guide.dx, .01));
      expect(pos.dy, closeTo(guide.dy, .01), reason: title);
      if (hasContext) {
        final contextLine = find.byWidget(widget.contextLine!);
        expect(
          tester.getTopLeft(contextLine).dx,
          closeTo(tester.getTopLeft(header).dx + BusyMarkSpacing.md, .01),
        );
        expect(
          find.descendant(of: contextLine, matching: find.byType(Icon)),
          findsNothing,
        );
        final label = find
            .descendant(of: contextLine, matching: find.byType(Text))
            .first;
        final center =
            tester.getCenter(label).dy - tester.getBottomLeft(heading).dy;
        contextTextCenter ??= center;
        expect(
          center,
          closeTo(contextTextCenter!, .01),
          reason: '$title context text alignment',
        );
        expect(
          tester.getTopLeft(contextLine).dy,
          greaterThan(tester.getBottomLeft(heading).dy),
        );
      }
    }

    final actionMenuGuideRight = tester.getRect(primaryRow).right;
    double? actionMenuRight;
    for (final (key, label, contextRow, expectedDocumentView)
        in <(LogicalKeyboardKey, String, bool, DocumentViewModePreference)>[
          (
            LogicalKeyboardKey.digit1,
            'Files',
            true,
            DocumentViewModePreference.source,
          ),
          (
            LogicalKeyboardKey.digit2,
            'Topics',
            true,
            DocumentViewModePreference.preview,
          ),
          (
            LogicalKeyboardKey.digit3,
            'Outline',
            true,
            DocumentViewModePreference.split,
          ),
          (
            LogicalKeyboardKey.digit4,
            'Git',
            true,
            DocumentViewModePreference.editor,
          ),
        ]) {
      await setDocumentViewMode(expectedDocumentView);
      await selectView(key);
      expect(viewMarker(key), findsOneWidget, reason: '$label selected view');
      verifyIdentityHeader(switch (key) {
        LogicalKeyboardKey.digit1 => l10n.files,
        LogicalKeyboardKey.digit2 => l10n.toc,
        LogicalKeyboardKey.digit3 => l10n.outline,
        _ => l10n.gitUiCommit,
      });
      if (key == LogicalKeyboardKey.digit4) {
        final commit = find.byType(shared.GitCommitView);
        expect(commit, findsOneWidget);
        expect(
          tester.widget<shared.GitCommitView>(commit).session.host.spacing,
          BusyMarkSpacing.sm,
        );
        expect(
          tester.getRect(commit).top,
          greaterThanOrEqualTo(
            tester
                .getBottomLeft(
                  find.byKey(const ValueKey('workspace-sidebar-primary-row')),
                )
                .dy,
          ),
        );
        expect(
          tester.getRect(commit).bottom,
          lessThanOrEqualTo(tester.view.physicalSize.height),
        );
        expect(find.byTooltip('Actions'), findsOneWidget);
        expect(find.text('Commit scope: entire repository'), findsNothing);
        expect(
          find.descendant(of: commit, matching: find.text('Commit')),
          findsNWidgets(2),
        );
        expect(find.text(l10n.gitCommitMessage), findsOneWidget);
        continue;
      }
      final firstContent = find.byKey(firstContentKey);
      expect(firstContent, findsOneWidget, reason: label);
      final gap =
          tester.getTopLeft(firstContent).dy -
          tester.getBottomLeft(primaryRow).dy;
      expect(
        gap,
        closeTo(BusyMarkInsets.sidebarHeader.bottom, 0.01),
        reason: '$label sidebar gap',
      );
      final actionMenu = actionMenuMarker(key);
      if (actionMenu != null) {
        final right = tester.getRect(actionMenu).right;
        actionMenuRight ??= right;
        expect(
          right,
          closeTo(actionMenuRight, 0.01),
          reason: '$label action menu trailing edge',
        );
        expect(
          right,
          closeTo(actionMenuGuideRight, 0.01),
          reason: '$label action menu header alignment',
        );
      }
      if (contextRow) {
        expect(
          tester.getSize(firstContent).height,
          greaterThanOrEqualTo(BusyMarkSizes.iconButton),
          reason: '$label sidebar context row height',
        );
      }
    }

    for (final (key, title, context) in [
      (LogicalKeyboardKey.digit5, l10n.localHistory, true),
      (LogicalKeyboardKey.digit6, l10n.clipboardHistory, false),
    ]) {
      await selectView(key);
      verifyIdentityHeader(title, hasContext: context);
    }
    {
      final viewMenus = NativeMenuProbe(tester);
      await tester.tap(
        find.byKey(const ValueKey('workspace-sidebar-view-menu')),
      );
      await tester.pumpAndSettle();
      await viewMenus.activate(l10n.gitHostGitLog);
      await tester.pumpAndSettle();
      verifyIdentityHeader(l10n.gitHostGitLog);
    }
    {
      final viewMenus = NativeMenuProbe(tester);
      await tester.tap(
        find.byKey(const ValueKey('workspace-sidebar-view-menu')),
      );
      await tester.pumpAndSettle();
      viewMenus.select(l10n.references);
      await pumpUntil(
        tester,
        () => container.read(referenceIndexProvider).hasValue,
        operation: 'index the actual active document for References',
        frameStep: const Duration(milliseconds: 50),
        diagnostics: () => container.read(referenceIndexProvider).toString(),
      );
      await tester.pumpAndSettle();
      verifyIdentityHeader(l10n.references);
      await tester.tap(
        find.byKey(const ValueKey('workspace-sidebar-view-menu')),
      );
      await tester.pumpAndSettle();
      expect(
        viewMenus.entries.singleWhere(
          (e) => e['label'] == l10n.references,
        )['selected'],
        isTrue,
      );
      viewMenus.close();
      await tester.pumpAndSettle();
    }
    expect(headerPositions, hasLength(8));

    await selectView(LogicalKeyboardKey.digit3);
    final outlineFileMenu = find.byKey(
      const ValueKey('workspace-sidebar-outline-file-menu'),
    );
    final outlineFileActions = find.descendant(
      of: outlineFileMenu,
      matching: find.byTooltip(l10n.actions),
    );
    final nativeMenus = NativeMenuProbe(tester);
    await tester.tap(outlineFileActions);
    await tester.pumpAndSettle();
    expect(nativeMenus.matching(l10n.copyFileName), hasLength(1));
    expect(nativeMenus.matching(l10n.copyPath), hasLength(1));
    expect(nativeMenus.matching(l10n.openInFiles), hasLength(1));
    expect(nativeMenus.matching(l10n.aiRefineWithAi), hasLength(1));
    expect(nativeMenus.matching(l10n.export), isEmpty);
    expect(find.byType(PopupMenuDivider), findsNothing);
    nativeMenus.close();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    await selectView(LogicalKeyboardKey.digit2);
    final selectedTopic = find.byType(BusyMarkSidebarTreeRow).first;
    expect(
      find.descendant(
        of: selectedTopic,
        matching: find.byTooltip(l10n.actions),
      ),
      findsNothing,
    );
    await tester.tap(selectedTopic, buttons: kSecondaryMouseButton);
    await tester.pump(kDoubleTapTimeout);
    await tester.pumpAndSettle();
    expect(nativeMenus.matching(l10n.newSiblingTopic), hasLength(1));
    expect(nativeMenus.matching(l10n.copyPath), hasLength(1));
    nativeMenus.close();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
    await tester.pumpAndSettle();
    expect(nativeMenus.matching(l10n.newSiblingTopic), hasLength(1));
    nativeMenus.close();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
  });

  testWidgets(
    'Files stages an exact path through the existing workspace session',
    (tester) async {
      final root = Directory.systemTemp.createTempSync('busymark-files-stage-');
      addTearDown(() => root.deleteSync(recursive: true));
      const name = r'notes\draft.md';
      final file = File(p.join(root.path, name))..writeAsStringSync('# Draft');
      final repository = testGitRepository(root.path);
      final client = _FilesStagingFixture(
        testGitSnapshot(repository, [testGitChange(name)]),
      );
      final settings = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(trustedGitWorkspacePaths: [root.path])
            .toJson();
      var clientsCreated = 0;
      final container = workspaceTestContainer(
        overrides: [
          _smokeAccentOverrides.first,
          ..._smokeAccentOverrides.skip(2),
          localSettingsStoreProvider.overrideWithValue(settings),
          workspaceServiceProvider.overrideWithValue(
            _TabbedWorkspaceService(rootPath: root.path, paths: [file.path]),
          ),
          startupPathProvider.overrideWithValue(root.path),
          sharedGitClientFactoryProvider.overrideWithValue(({
            required authorize,
            prompts,
          }) {
            clientsCreated++;
            client.authorize = authorize;
            return client;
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
      await pumpUntil(
        tester,
        () =>
            client.watchSubscriptions == 1 &&
            !container.read(workspaceControllerProvider).isLoading,
        operation: 'start Files status and repository monitoring',
      );
      expect(find.byType(shared.GitFeatureSidebar), findsNothing);
      expect(client.statusReads, 1);
      final row = find.byWidgetPredicate(
        (widget) =>
            widget is BusyMarkSidebarTreeRow &&
            widget.gitDecoration?.status == shared.GitFileStatus.modified,
      );
      final menus = NativeMenuProbe(tester);
      await tester.tap(row, buttons: kSecondaryMouseButton);
      await tester.pump();
      await menus.choose(l10n.addToGit, settle: false);
      await pumpUntil(
        tester,
        () =>
            client.staged?.paths.isNotEmpty == true &&
            container
                    .read(gitWorkspaceSnapshotProvider)
                    ?.changes
                    .single
                    .staged ==
                true,
        operation: 'stage the reviewed Files path',
      );
      expect(client.staged!.paths.single, shared.RepoPath.text(name));
      expect(client.staged!.expectedSnapshot, client.snapshotToken);
      expect(client.staged!.contentTokens, {
        shared.RepoPath.text(name).key: 'workingTree',
      });
      await _chooseNativeSidebar(tester, l10n.gitCommit);
      await pumpUntil(
        tester,
        () => find.byType(shared.GitCommitView).evaluate().isNotEmpty,
        operation: 'open Commit with the Files session',
      );
      expect(client.watchSubscriptions, 1);
      expect(clientsCreated, 1);
      final session = tester
          .widget<shared.GitCommitView>(find.byType(shared.GitCommitView))
          .session;
      expect(
        session.snapshot,
        same(container.read(gitWorkspaceSnapshotProvider)),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      expect(client.watchCancellations, 1);
    },
    skip: !Platform.isLinux,
  );

  testWidgets('Files view colors entries by Git status', (tester) async {
    final temp = Directory.systemTemp.createTempSync('busymark_file_vcs_');
    addTearDown(() {
      temp.deleteSync(recursive: true);
    });
    final docs = Directory('${temp.path}/docs')..createSync();
    final readme = File('${temp.path}/README.md')..writeAsStringSync('# R\n');
    final api = File('${docs.path}/api.md')..writeAsStringSync('# API\n');
    final draft = File('${temp.path}/draft.md')..writeAsStringSync('# D\n');
    final repository = testGitRepository(temp.path);
    final service = _TabbedWorkspaceService(
      rootPath: temp.path,
      paths: [readme.path, api.path, draft.path],
    );
    final gitClient = _shellGitClient(
      testGitSnapshot(repository, [
        testGitChange('README.md'),
        testGitChange('docs/api.md', index: 'A', worktree: '.'),
        testGitChange('draft.md', index: '?', worktree: '?'),
      ]),
    );
    final container = workspaceTestContainer(
      overrides: [
        _smokeAccentOverrides.first,
        ..._smokeAccentOverrides.skip(2),
        localSettingsStoreProvider.overrideWithValue(_MemorySettingsStore()),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue(temp.path),
        sharedGitClientFactoryProvider.overrideWithValue(
          ({required authorize, prompts}) => gitClient,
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
    await pumpUntil(tester, () {
      final state = container.read(workspaceControllerProvider);
      return state.workspace != null && !state.isLoading;
    }, operation: 'finish workspace startup');
    await pumpUntil(
      tester,
      () => container.read(gitWorkspaceSnapshotProvider) != null,
      operation: 'load shared status in Files',
    );
    await tester.pumpAndSettle();

    _expectTextWithVcsColor(tester, 'README.md', shared.GitFileStatus.modified);
    final docsRow = tester.widget<BusyMarkSidebarTreeRow>(
      find
          .ancestor(
            of: find.text('docs'),
            matching: find.byType(BusyMarkSidebarTreeRow),
          )
          .first,
    );
    expect(
      docsRow.gitDecoration?.directoryState,
      shared.GitDirectoryChangeState.immediate,
    );
    expect(docsRow.gitDecoration?.status, isNull);
    _expectTextWithVcsColor(tester, 'api.md', shared.GitFileStatus.added);
    _expectTextWithVcsColor(tester, 'draft.md', shared.GitFileStatus.untracked);
  });

  testWidgets(
    'Files tree explains modified plus deleted topics and clears decorations',
    (tester) async {
      final temp = Directory.systemTemp.createTempSync('busymark_topics_vcs_');
      addTearDown(() {
        temp.deleteSync(recursive: true);
      });
      final docs = Directory('${temp.path}/topics')..createSync();
      final readme = File('${temp.path}/README.md')..writeAsStringSync('# R\n');
      final api = File('${docs.path}/named-export-presets.md')
        ..writeAsStringSync('# API\n');
      final draft = File('${temp.path}/draft.md')..writeAsStringSync('# D\n');
      final repository = testGitRepository(temp.path);
      final service = _TabbedWorkspaceService(
        rootPath: temp.path,
        paths: [readme.path, api.path, draft.path],
      );
      final gitClient = _shellGitClient(
        testGitSnapshot(repository, [
          testGitChange('README.md'),
          testGitChange('topics/named-export-presets.md'),
          testGitChange('topics/releasev051.md', worktree: 'D'),
          testGitChange('draft.md', index: '?', worktree: '?'),
        ]),
      );
      final container = workspaceTestContainer(
        overrides: [
          _smokeAccentOverrides.first,
          ..._smokeAccentOverrides.skip(2),
          localSettingsStoreProvider.overrideWithValue(_MemorySettingsStore()),
          workspaceServiceProvider.overrideWithValue(service),
          startupPathProvider.overrideWithValue(temp.path),
          sharedGitClientFactoryProvider.overrideWithValue(
            ({required authorize, prompts}) => gitClient,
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
      await pumpUntil(tester, () {
        final state = container.read(workspaceControllerProvider);
        return state.workspace != null && !state.isLoading;
      }, operation: 'finish workspace startup');
      await pumpUntil(
        tester,
        () => container.read(gitWorkspaceSnapshotProvider) != null,
        operation: 'load shared status in Files',
      );
      await tester.pumpAndSettle();

      final rowFinder = find.ancestor(
        of: find.text('topics'),
        matching: find.byType(BusyMarkSidebarTreeRow),
      );
      final row = tester.widget<BusyMarkSidebarTreeRow>(rowFinder.first);
      expect(
        row.gitDecoration?.directoryState,
        shared.GitDirectoryChangeState.immediate,
      );
      expect(row.gitDecoration?.status, isNull);
      expect(row.tooltip, contains('2 directly in this directory'));
      expect(row.tooltip, contains('1 deleted'));
      _expectTextWithVcsColor(
        tester,
        'named-export-presets.md',
        shared.GitFileStatus.modified,
      );
      expect(find.text('releasev051.md'), findsNothing);
      final status = container.read(gitWorkspaceSnapshotProvider)!;
      expect(
        status.changes
            .singleWhere((file) => file.worktree == 'D')
            .path
            .utf8Path,
        'topics/releasev051.md',
      );
      gitClient.replaceStatus(testGitSnapshot(repository));
      await tester.pumpAndSettle();
      expect(
        tester.widget<BusyMarkSidebarTreeRow>(rowFinder.first).gitDecoration,
        isNull,
      );
    },
  );
}
