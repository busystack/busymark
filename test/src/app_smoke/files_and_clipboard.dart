part of '../app_smoke_test.dart';

void _registerFilesAndClipboard(AppLocalizationsEn l10n) {
  for (final destination in [
    'markdown',
    'existing',
    'project',
    'topic',
    'xml topic',
    'existing topic',
    'cancel',
  ]) {
    testWidgets('Home clipboard $destination uses real resource navigation', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 950);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const rich = MethodChannel('com.busymark.app/rich_clipboard');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        rich,
        (_) async => <String, Object?>{'generation': 1},
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          rich,
          null,
        ),
      );
      final root = Directory.systemTemp.createTempSync('home-clipboard-');
      addTearDown(() => root.deleteSync(recursive: true));
      final file = File(p.join(root.path, 'original.md'))
        ..writeAsStringSync('---\ntitle: Original\n---\nOriginal');
      if (destination.contains('topic')) {
        File(p.join(root.path, 'writerside.cfg')).writeAsStringSync(
          '<ihp version="2.0"><topics dir="topics"/><instance src="guide.tree"/></ihp>',
        );
        File(p.join(root.path, 'guide.tree')).writeAsStringSync(
          '<instance-profile id="guide" name="Guide" start-page="intro.md"><toc-element topic="intro.md"/></instance-profile>',
        );
        Directory(p.join(root.path, 'topics')).createSync();
        File(
          p.join(root.path, 'topics', 'intro.md'),
        ).writeAsStringSync('# Intro\n\nOriginal');
      }
      final menus = NativeMenuProbe(tester);
      const channel = MethodChannel('plugins.flutter.io/file_selector');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        (_) async => destination == 'cancel'
            ? null
            : destination == 'existing'
            ? [file.path]
            : root.path,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      final settings = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(
              autoSave: false,
              documentViewMode: DocumentViewModePreference.source,
              recentWorkspaces: [
                if (destination == 'existing' ||
                    destination == 'existing topic')
                  RecentResource(
                    path: destination == 'existing' ? file.path : root.path,
                    kind: destination == 'existing'
                        ? WorkspaceKind.singleMarkdown.name
                        : WorkspaceKind.writersideModule.name,
                    lastOpenedAt: DateTime(2026),
                  ),
              ],
            )
            .toJson();
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          startupPathProvider.overrideWithValue(null),
          localSettingsStoreProvider.overrideWithValue(settings),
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
      container
          .read(clipboardHistoryControllerProvider.notifier)
          .retain(
            const BusyMarkClipboardCapture(
              kind: BusyMarkClipboardContentKind.text,
              text: 'Home needle & <safe>',
            ),
          );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const BusyMarkApp(),
        ),
      );
      await tester.pumpAndSettle();
      final selector = find.byKey(
        const ValueKey('workspace-sidebar-view-menu'),
      );
      await tester.tap(selector);
      await tester.pumpAndSettle();
      expect(menus.contains(l10n.recent), true);
      await menus.choose(l10n.clipboardHistory);
      expect(
        container
            .read(appSettingsControllerProvider)
            .sidebarViews[SidebarContext.home],
        SidebarView.clipboard,
      );
      expect(find.text(l10n.createMarkdownFile), findsOneWidget);
      if (destination == 'markdown') {
        await tester.tap(selector);
        await tester.pumpAndSettle();
        await menus.choose(l10n.recent);
        expect(find.byType(ClipboardHistoryPanel), findsNothing);
        final search = container.read(searchSessionProvider.notifier);
        search.open(category: SearchCategory.recent);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('search-category')));
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        search.close();
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.f9);
        await tester.pumpAndSettle();
        expect(settings.value['sidebarVisible'], isFalse);
        search.open(category: SearchCategory.clipboard);
        await tester.pumpAndSettle();
        final query = find.descendant(
          of: find.byKey(const ValueKey('shared-search-query')),
          matching: find.byType(TextField),
        );
        expect(tester.widget<TextField>(query).focusNode!.hasFocus, isTrue);
        search.query('needle');
        await search.submit();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Home needle & <safe>').first);
        await tester.pumpAndSettle();
        expect(container.read(searchSessionProvider).active, false);
        expect(find.byType(ClipboardHistoryPanel), findsOneWidget);
        expect(settings.value['sidebarVisible'], isFalse);
        expect(
          container
              .read(appSettingsControllerProvider)
              .sidebarViews[SidebarContext.home],
          SidebarView.recent,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(
          tester.widget<SelectableText>(find.byType(SelectableText)).data,
          'Home needle & <safe>',
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        await tester.tap(selector);
        await tester.pumpAndSettle();
        await menus.choose(l10n.clipboardHistory);
        expect(settings.value['sidebarVisible'], isTrue);
        expect(settings.value['sidebarViews'], {'home': 'clipboard'});
      }
      await tester.tap(
        find.text('Home needle & <safe>').first,
        buttons: kSecondaryMouseButton,
      );
      await tester.pumpAndSettle();
      await menus.activate(
        destination.startsWith('existing')
            ? l10n.clipboardAddExisting
            : l10n.create,
      );
      await menus.choose(switch (destination) {
        'markdown' => l10n.clipboardMarkdownFile,
        'existing' => '${l10n.clipboardMarkdownFile}…',
        'project' || 'cancel' => '${l10n.clipboardProject}…',
        _ => '${l10n.clipboardTopic}…',
      }, settle: false);
      WorkspaceState state() => container.read(workspaceControllerProvider);
      if (destination.startsWith('existing')) {
        final path = destination == 'existing' ? file.path : root.path;
        final recent = find.byWidgetPredicate(
          (widget) =>
              widget is BusyMarkSidebarRecordRow &&
              widget.title == p.basename(path) &&
              widget.subtitle == p.dirname(path) &&
              widget.pathSubtitle,
        );
        final dialogRecent = find.descendant(
          of: find.byType(BusyMarkDialogShell),
          matching: recent,
        );
        await _pumpUntilFound(tester, dialogRecent);
        await tester.pumpAndSettle();
        await tester.tap(dialogRecent);
      }
      if (destination == 'cancel') {
        await tester.pumpAndSettle();
        expect(state().workspace, isNull);
        expect(root.listSync(), hasLength(1));
        return;
      }
      if (destination == 'project' ||
          destination == 'topic' ||
          destination == 'xml topic') {
        final dialog = find.byType(BusyMarkModalEditorScaffold);
        await _pumpUntilFound(tester, dialog);
        await tester.pumpAndSettle();
        if (destination == 'xml topic') {
          tester
              .widget<BusyMarkComboRow<WritersideTopicFormat>>(
                find.byType(BusyMarkComboRow<WritersideTopicFormat>),
              )
              .onSelected(WritersideTopicFormat.xml);
          await tester.pumpAndSettle();
          tester
              .widget<BusyMarkComboRow<WritersideTopicCreatePlacement>>(
                find.byType(BusyMarkComboRow<WritersideTopicCreatePlacement>),
              )
              .onSelected(WritersideTopicCreatePlacement.child);
          await tester.pumpAndSettle();
        }
        await tester.enterText(
          find
              .descendant(of: dialog, matching: find.byType(EditableText))
              .first,
          'Fresh',
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: dialog,
            matching: find.text(
              destination == 'project' ? l10n.create : l10n.tocOk,
            ),
          ),
        );
      }
      if (destination == 'existing topic') {
        final topic = find.byWidgetPredicate(
          (widget) =>
              widget is BusyMarkSidebarRecordRow &&
              widget.title == 'Intro' &&
              widget.subtitle == p.join(root.path, 'topics', 'intro.md') &&
              widget.pathSubtitle,
        );
        await _pumpUntilFound(tester, topic);
        await tester.pumpAndSettle();
        await tester.tap(topic);
      }
      await _pumpUntilCondition(
        tester,
        () => state().activeBuffer?.text.contains('Home needle') == true,
        timeout: const Duration(seconds: 20),
        diagnostics: () => '${state().message?.error} ${state().activeText}',
      );
      await tester.pumpAndSettle();
      if (destination == 'xml topic') {
        expect(state().activeBuffer!.filePath, endsWith('.topic'));
        final topic = xml.XmlDocument.parse(state().activeText).rootElement;
        expect(topic.childElements.single.name.local, 'p');
        expect(topic.childElements.single.innerText, 'Home needle & <safe>');
        expect(topic.findAllElements('safe'), isEmpty);
        final tree = xml.XmlDocument.parse(
          File(p.join(root.path, 'guide.tree')).readAsStringSync(),
        );
        final intro = tree.rootElement.childElements.single;
        expect(intro.getAttribute('topic'), 'intro.md');
        expect(
          intro.childElements.single.getAttribute('topic'),
          p.basename(state().activeBuffer!.filePath!),
        );
      } else {
        expect(state().activeText, endsWith('Home needle & <safe>'));
      }
      expect(find.byType(WelcomeScreen), findsNothing);
      if (destination == 'existing' ||
          destination == 'existing topic' ||
          destination == 'markdown') {
        expect(state().activeBuffer!.dirty, true);
        expect(
          container
              .read(workspaceControllerProvider.notifier)
              .undoActiveBuffer(),
          true,
        );
        expect(
          state().activeText,
          destination == 'markdown' ? isEmpty : endsWith('Original'),
        );
        expect(file.readAsStringSync(), endsWith('Original'));
      } else {
        expect(
          File(state().activeBuffer!.filePath!).readAsStringSync(),
          state().activeText,
        );
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('Files view shows hidden, empty, and unsupported entries', (
    tester,
  ) async {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.defaultRouteNameTestValue = '/workspace';
    addTearDown(() {
      binding.platformDispatcher.defaultRouteNameTestValue = '/';
    });
    final temp = Directory.systemTemp.createTempSync('busymark_files_all_');
    addTearDown(() {
      temp.deleteSync(recursive: true);
    });
    File('${temp.path}/README.md').writeAsStringSync('# Readme\n');
    File('${temp.path}/binary.bin').writeAsBytesSync([0, 1, 2]);
    Directory('${temp.path}/empty').createSync();
    final idea = Directory('${temp.path}/.idea')..createSync();
    File('${idea.path}/.gitignore').writeAsStringSync('/workspace.xml\n');
    final openedWorkspace = (await tester.runAsync(
      () => const WorkspaceService().openPath(temp.path),
    ))!;
    final controller = _MutableWorkspaceController(
      WorkspaceState(
        workspace: openedWorkspace,
        documentBuffers: [
          DocumentBuffer(
            id: 'fixture',
            filePath: openedWorkspace.activeFilePath,
            text: '# Readme\n',
            lastSavedText: '# Readme\n',
            dirty: false,
          ),
        ],
        activeBufferId: 'fixture',
      ),
    );
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(_MemorySettingsStore()),
        workspaceControllerProvider.overrideWith(() => controller),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const BusyMarkApp(),
      ),
    );
    for (var i = 0; i < 10; i += 1) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await _chooseNativeSidebar(tester, l10n.files);
    await tester.pump(const Duration(milliseconds: 300));

    final workspace = container.read(workspaceControllerProvider).workspace!;
    expect(
      workspace.directories.map((directory) => directory.relativePath),
      containsAll(['.idea', 'empty']),
    );
    expect(
      workspace.files.map((file) => file.relativePath),
      containsAll(['README.md', 'binary.bin', '.idea/.gitignore']),
    );
    expect(find.text('.idea'), findsOneWidget);
    expect(find.text('empty'), findsOneWidget);
    expect(find.text('binary.bin'), findsOneWidget);
    final binaryRow = tester.widget<BusyMarkSidebarRowSurface>(
      find
          .ancestor(
            of: find.text('binary.bin'),
            matching: find.byType(BusyMarkSidebarRowSurface),
          )
          .first,
    );
    expect(binaryRow.onTap, isNull);

    expect(find.text('.gitignore'), findsOneWidget);
    final gitIgnoreRow = tester.widget<BusyMarkSidebarRowSurface>(
      find
          .ancestor(
            of: find.text('.gitignore'),
            matching: find.byType(BusyMarkSidebarRowSurface),
          )
          .first,
    );
    expect(gitIgnoreRow.onTap, isNotNull);
  });

  testWidgets('workspace sidebar is on the right in Arabic', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final temp = Directory.systemTemp.createTempSync('busymark_sidebar_rtl_');
    addTearDown(() {
      temp.deleteSync(recursive: true);
    });
    final ar = AppLocalizationsAr();
    final file = File('${temp.path}/Intro.md')..writeAsStringSync('# Intro\n');
    final service = _TabbedWorkspaceService(
      rootPath: temp.path,
      paths: [file.path],
    );
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(
            localeTag: 'ar',
            documentViewMode: DocumentViewModePreference.source,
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
      return state.workspace != null &&
          !state.isLoading &&
          find.byType(TextField).evaluate().isNotEmpty;
    }, operation: 'finish workspace startup');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();

    final sidebarRect = tester.getRect(
      find.byTooltip('${ar.sidebarViewMenu} (Ctrl+Shift+F9)'),
    );
    final sourceRect = tester.getRect(find.byType(TextField).last);
    final scaffold = find.byType(Scaffold).last;
    final resolvedHeaderPadding = BusyMarkInsets.sidebarHeader.resolve(
      TextDirection.rtl,
    );

    expect(Directionality.of(tester.element(scaffold)), TextDirection.rtl);
    expect(sidebarRect.left, greaterThan(sourceRect.right));
    expect(resolvedHeaderPadding.right, BusyMarkSpacing.md);
    expect(resolvedHeaderPadding.left, BusyMarkSpacing.md);
  });

  testWidgets('workspace sidebar is on the right in Persian', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final temp = Directory.systemTemp.createTempSync('busymark_sidebar_fa_');
    addTearDown(() {
      temp.deleteSync(recursive: true);
    });
    final fa = AppLocalizationsFa();
    final file = File('${temp.path}/Intro.md')..writeAsStringSync('# Intro\n');
    final service = _TabbedWorkspaceService(
      rootPath: temp.path,
      paths: [file.path],
    );
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(
            localeTag: 'fa',
            documentViewMode: DocumentViewModePreference.source,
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
      return state.workspace != null &&
          !state.isLoading &&
          find.byType(TextField).evaluate().isNotEmpty;
    }, operation: 'finish workspace startup');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();

    final sidebarRect = tester.getRect(
      find.byTooltip('${fa.sidebarViewMenu} (Ctrl+Shift+F9)'),
    );
    final sourceField = tester.widget<TextField>(find.byType(TextField).last);
    final sourceRect = tester.getRect(find.byType(TextField).last);
    final scaffold = find.byType(Scaffold).last;

    expect(Directionality.of(tester.element(scaffold)), TextDirection.rtl);
    expect(sidebarRect.left, greaterThan(sourceRect.right));
    expect(sourceField.textDirection, TextDirection.ltr);
  });

  testWidgets(
    'Arabic untitled workspace stays RTL and diagnostic metadata stays LTR',
    (tester) async {
      final binding = TestWidgetsFlutterBinding.ensureInitialized();
      binding.platformDispatcher.defaultRouteNameTestValue = '/workspace';
      addTearDown(() {
        binding.platformDispatcher.defaultRouteNameTestValue = '/';
      });
      final ar = AppLocalizationsAr();
      const diagnosticPath = '/tmp/topic-مقدمة.md';
      const diagnostic = Diagnostic(
        code: 'markdown.front-matter.malformed',
        severity: DiagnosticSeverity.warning,
        filePath: diagnosticPath,
        sourceSpan: SourceSpan(
          filePath: diagnosticPath,
          startOffset: 0,
          endOffset: 1,
          startLine: 12,
          startColumn: 4,
          endLine: 12,
          endColumn: 5,
        ),
      );
      final workspace = const WorkspaceService()
          .createUntitledMarkdown(source: '# عنوان\n')
          .copyWith(diagnostics: const [diagnostic]);
      final activeBuffer = DocumentBuffer.untitled(
        id: 'arabic-untitled-active',
        name: ar.untitledMarkdownFileName,
        text: '# عنوان\n',
        mode: DocumentViewModePreference.source,
      );
      final controller = _MutableWorkspaceController(
        WorkspaceState(
          workspace: workspace,
          documentBuffers: [activeBuffer],
          activeBufferId: activeBuffer.id,
        ),
      );
      final settingsStore = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(
              localeTag: 'ar',
              documentViewMode: DocumentViewModePreference.source,
            )
            .toJson();
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(settingsStore),
          workspaceControllerProvider.overrideWith(() => controller),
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

      final projectName = find.descendant(
        of: find.byKey(const ValueKey('workspace-sidebar-primary-label')),
        matching: find.text(ar.untitledMarkdownFileName),
      );
      final outlineTitle = find.descendant(
        of: find.byKey(const ValueKey('workspace-sidebar-outline-tree')),
        matching: find.text('عنوان'),
      );
      expect(projectName, findsOneWidget);
      expect(outlineTitle, findsOneWidget);
      expect(Directionality.of(tester.element(projectName)), TextDirection.rtl);
      expect(
        Directionality.of(tester.element(outlineTitle)),
        TextDirection.rtl,
      );

      await tester.tap(find.byTooltip(ar.validate));
      await tester.pumpAndSettle();

      const metadata = 'markdown.front-matter.malformed - topic-مقدمة.md 12:4';
      final metadataFinder = find.text(metadata);
      expect(metadataFinder, findsOneWidget);
      expect(
        tester.widget<Text>(metadataFinder).textDirection,
        TextDirection.ltr,
      );
    },
  );

  testWidgets('RTL topic copy keeps bidi controls out of clipboard data', (
    tester,
  ) async {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.defaultRouteNameTestValue = '/workspace';
    addTearDown(() {
      binding.platformDispatcher.defaultRouteNameTestValue = '/';
    });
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
    final root = Directory.systemTemp.createTempSync(
      'busymark-rtl-topic-copy-',
    );
    addTearDown(() {
      if (root.existsSync()) {
        root.deleteSync(recursive: true);
      }
    });
    Directory(p.join(root.path, 'topics')).createSync();
    File(p.join(root.path, 'writerside.cfg')).writeAsStringSync('''
<ihp version="2.0">
  <topics dir="topics"/>
  <instance src="guide.tree"/>
</ihp>
''');
    File(p.join(root.path, 'guide.tree')).writeAsStringSync('''
<instance-profile id="guide" name="Guide" start-page="start.md">
  <toc-element topic="start.md" id="nav-start" toc-title="Navigation label"/>
  <toc-element href="https://example.com/docs"/>
</instance-profile>
''');
    File(
      p.join(root.path, 'topics', 'start.md'),
    ).writeAsStringSync('# Start\n');
    final workspace = (await tester.runAsync(
      () => const WorkspaceService().openPath(root.path),
    ))!;
    final controller = _MutableWorkspaceController(
      WorkspaceState(
        workspace: workspace,
        documentBuffers: [
          DocumentBuffer(
            id: 'fixture',
            filePath: workspace.activeFilePath,
            text: '# Start\n',
            lastSavedText: '# Start\n',
            dirty: false,
          ),
        ],
        activeBufferId: 'fixture',
      ),
    );
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults().copyWith(localeTag: 'ar').toJson();
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceControllerProvider.overrideWith(() => controller),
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
    final ar = AppLocalizationsAr();
    await _chooseNativeSidebar(tester, ar.toc);
    await tester.pumpAndSettle();
    final nativeMenus = NativeMenuProbe(tester);

    const href = 'https://example.com/docs';
    final hrefRow = find.textContaining(href);
    expect(hrefRow, findsOneWidget);
    final rendered = tester.widget<Text>(hrefRow).data!;
    expect('\u2066'.allMatches(rendered), hasLength(1));
    expect('\u2069'.allMatches(rendered), hasLength(1));

    await tester.tap(hrefRow, buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    await nativeMenus.choose(ar.copyName);
    await tester.pumpAndSettle();

    expect(clipboardText, href);
    expect(clipboardText, isNot(contains(RegExp('[\u2066-\u2069]'))));

    for (final (label, expected) in [
      (ar.tocCopyFileName('start.md'), 'start.md'),
      (ar.tocCopyFilePath, p.join(root.path, 'topics/start.md')),
      (ar.tocCopyTopicTitle('Start'), 'Start'),
      (ar.tocCopyElementId('nav-start'), 'nav-start'),
    ]) {
      await tester.tap(
        find.text('Navigation label'),
        buttons: kSecondaryButton,
      );
      await tester.pumpAndSettle();
      await nativeMenus.activate(ar.tocCopySpecial);
      await tester.pumpAndSettle();
      await nativeMenus.choose(label);
      await tester.pumpAndSettle();
      expect(clipboardText, expected);
      expect(clipboardText, isNot(contains(RegExp('[\u2066-\u2069]'))));
    }
  });

  testWidgets('TOC Copy uses an inactive origin topic open buffer', (
    tester,
  ) async {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.defaultRouteNameTestValue = '/workspace';
    addTearDown(
      () => binding.platformDispatcher.defaultRouteNameTestValue = '/',
    );
    String? clipboardText;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboardText = (call.arguments as Map)['text'] as String?;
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
    final root = Directory.systemTemp.createTempSync(
      'busymark-toc-copy-buffer-',
    );
    addTearDown(() => root.deleteSync(recursive: true));
    final mainTopics = Directory(p.join(root.path, 'topics'))..createSync();
    final sharedRoot = Directory(p.join(root.path, 'shared'))..createSync();
    final sharedTopics = Directory(p.join(sharedRoot.path, 'topics'))
      ..createSync();
    File(p.join(root.path, 'writerside.cfg')).writeAsStringSync('''
<ihp><module name="main"/><topics dir="topics"/><instance src="guide.tree"/></ihp>
''');
    File(p.join(root.path, 'guide.tree')).writeAsStringSync('''
<instance-profile id="guide" start-page="active.md">
  <toc-element topic="shared.md" origin="shared"/>
  <toc-element topic="active.md"/>
</instance-profile>
''');
    final active = File(p.join(mainTopics.path, 'active.md'))
      ..writeAsStringSync('# Active\n');
    File(p.join(sharedRoot.path, 'writerside.cfg')).writeAsStringSync('''
<ihp><module name="shared"/><topics dir="topics"/><instance src="library.tree"/></ihp>
''');
    File(p.join(sharedRoot.path, 'library.tree')).writeAsStringSync('''
<instance-profile id="library" is-library="true"><toc-element topic="shared.md"/></instance-profile>
''');
    final shared = File(p.join(sharedTopics.path, 'shared.md'))
      ..writeAsStringSync('# Shared saved\n');
    final workspace = (await tester.runAsync(
      () => const WorkspaceService().openPath(root.path),
    ))!;
    final controller = _MutableWorkspaceController(
      WorkspaceState(
        workspace: workspace.copyWith(
          activeFilePath: active.path,
          openFilePaths: [shared.path, active.path],
        ),
        documentBuffers: [
          DocumentBuffer(
            id: 'shared',
            filePath: shared.path,
            text: '# Shared unsaved\n',
            lastSavedText: '# Shared saved\n',
            dirty: true,
          ),
          DocumentBuffer(
            id: 'active',
            filePath: active.path,
            text: '# Active\n',
            lastSavedText: '# Active\n',
            dirty: false,
          ),
        ],
        activeBufferId: 'active',
      ),
    );
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        workspaceControllerProvider.overrideWith(() => controller),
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
    final en = AppLocalizationsEn();
    await _chooseNativeSidebar(tester, en.toc);
    await tester.pumpAndSettle();
    final nativeMenus = NativeMenuProbe(tester);
    await tester.tap(find.text('Shared saved'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    await nativeMenus.choose(en.copy);
    await tester.pumpAndSettle();
    expect(clipboardText, '# Shared unsaved\n');
  });

  testWidgets('TOC Paste reviews an inactive dirty tree before moving', (
    tester,
  ) async {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.defaultRouteNameTestValue = '/workspace';
    addTearDown(
      () => binding.platformDispatcher.defaultRouteNameTestValue = '/',
    );
    final root = Directory.systemTemp.createTempSync(
      'busymark-toc-paste-tree-',
    );
    addTearDown(() => root.deleteSync(recursive: true));
    final topics = Directory(p.join(root.path, 'topics'))..createSync();
    File(p.join(root.path, 'writerside.cfg')).writeAsStringSync('''
<ihp><topics dir="topics"/><instance src="guide.tree"/></ihp>
''');
    final tree = File(p.join(root.path, 'guide.tree'))
      ..writeAsStringSync('''
<instance-profile id="guide" start-page="a.md">
  <toc-element topic="a.md"/>
  <toc-element topic="b.md"/>
</instance-profile>
''');
    File(p.join(topics.path, 'a.md')).writeAsStringSync('# Topic A\n');
    final active = File(p.join(topics.path, 'b.md'))
      ..writeAsStringSync('# Topic B\n');
    final workspace = (await tester.runAsync(
      () => const WorkspaceService().openPath(root.path),
    ))!;
    final controller = _MutableWorkspaceController(
      WorkspaceState(
        workspace: workspace.copyWith(
          activeFilePath: active.path,
          openFilePaths: [tree.path, active.path],
        ),
        documentBuffers: [
          DocumentBuffer(
            id: 'tree',
            filePath: tree.path,
            text: '${tree.readAsStringSync()}<!-- unsaved -->\n',
            lastSavedText: tree.readAsStringSync(),
            dirty: true,
          ),
          DocumentBuffer(
            id: 'active',
            filePath: active.path,
            text: '# Topic B\n',
            lastSavedText: '# Topic B\n',
            dirty: false,
          ),
        ],
        activeBufferId: 'active',
      ),
    );
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        workspaceControllerProvider.overrideWith(() => controller),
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
    final en = AppLocalizationsEn();
    await _chooseNativeSidebar(tester, en.toc);
    await tester.pumpAndSettle();
    final nativeMenus = NativeMenuProbe(tester);
    await tester.tap(find.text('Topic A'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    await nativeMenus.choose(en.cut);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Topic B').first, buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    await nativeMenus.choose(en.pasteAfterTopic);
    await tester.pumpAndSettle();
    expect(find.text(en.unsavedChanges), findsOneWidget);
    expect(find.textContaining('guide.tree'), findsWidgets);
    expect(controller.movedTopicPlacement, isNull);
    await tester.tap(find.text(en.cancel));
    await tester.pumpAndSettle();
  });

  testWidgets('source undo cannot restore saved text from previous tab', (
    tester,
  ) async {
    final temp = Directory.systemTemp.createTempSync('busymark_source_undo_');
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
    expect(container.read(workspaceControllerProvider).workspace, isNotNull);
    await container
        .read(appSettingsControllerProvider.notifier)
        .setDocumentViewMode(DocumentViewModePreference.source);
    for (var i = 0; i < 10; i += 1) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find.byType(TextField).evaluate().isNotEmpty) {
        break;
      }
    }

    final sourceField = find.descendant(
      of: find.byType(BusyMarkSourceEditor),
      matching: find.byType(TextField),
    );
    expect(
      tester.widget<TextField>(sourceField).controller?.text,
      '# Introduction.md\n',
    );
    await tester.tap(sourceField);
    await tester.enterText(sourceField, '# Edited Introduction\n');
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
      tester.widget<TextField>(sourceField).controller?.text,
      '# System-Design.md\n',
    );

    await tester.tap(sourceField);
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
      tester.widget<TextField>(sourceField).controller?.text,
      '# System-Design.md\n',
    );
    expect(service.savedPath, first.path);
    expect(service.savedText, '# Edited Introduction\n');
  });
}
