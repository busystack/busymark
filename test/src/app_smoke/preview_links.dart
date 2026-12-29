part of '../app_smoke_test.dart';

void _registerPreviewLinks(AppLocalizationsEn l10n) {
  testWidgets(
    'visualization source navigation inspects the tab and leaves the default alone',
    (tester) async {
      final settings = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(documentViewMode: DocumentViewModePreference.preview)
            .toJson();
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(settings),
          workspaceServiceProvider.overrideWithValue(
            const _SearchWorkspaceService(
              '# Diagram\n\n```mermaid\ngraph TD\nA --> B\n```\n',
            ),
          ),
          startupPathProvider.overrideWithValue('/tmp/diagram.md'),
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
        () => find.byType(BusyMarkVisualizationCard).evaluate().isNotEmpty,
        operation: 'show diagram in Reading',
      );
      await container
          .read(appSettingsControllerProvider.notifier)
          .setDocumentViewMode(DocumentViewModePreference.source);
      tester
          .widget<BusyMarkVisualizationCard>(
            find.byType(BusyMarkVisualizationCard),
          )
          .onEditSource!();
      await tester.pump();
      expect(
        container
            .read(workspaceControllerProvider)
            .activeBuffer!
            .editorState
            .mode,
        DocumentViewModePreference.split,
      );
      expect(
        container.read(appSettingsControllerProvider).documentViewMode,
        DocumentViewModePreference.source,
      );
      expect(find.byType(BusyMarkSourceEditor), findsOneWidget);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('preview tolerates duplicate heading anchors', (tester) async {
    const startupPath = '/tmp/duplicate-headings.md';
    const source = '''
# Title

## First {id="same"}

## Second {id="same"}
''';
    final service = _SearchWorkspaceService(source);
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(documentViewMode: DocumentViewModePreference.preview)
          .toJson();
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue(startupPath),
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
          .textContaining('Second', findRichText: true)
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }

    expect(tester.takeException(), isNull);
    expect(find.textContaining('First', findRichText: true), findsWidgets);
    expect(find.textContaining('Second', findRichText: true), findsWidgets);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('workspace-sidebar-primary-label')),
        matching: find.text('duplicate-headings.md'),
      ),
      findsOneWidget,
    );
    final outlineTree = find.byKey(
      const ValueKey('workspace-sidebar-outline-tree'),
    );
    expect(
      find.descendant(of: outlineTree, matching: find.text('Title')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: outlineTree, matching: find.text('First')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: outlineTree, matching: find.text('Second')),
      findsOneWidget,
    );
  });

  testWidgets(
    'Reading opens an unindexed sibling with a query and inline anchor',
    (tester) async {
      final binding = TestWidgetsFlutterBinding.ensureInitialized();
      binding.platformDispatcher.defaultRouteNameTestValue = '/workspace';
      addTearDown(() {
        binding.platformDispatcher.defaultRouteNameTestValue = '/';
      });
      final directory = Directory.systemTemp.createTempSync(
        'busymark_reading_sibling_link_',
      );
      addTearDown(() {
        directory.deleteSync(recursive: true);
      });
      final readme = File(p.join(directory.path, 'README.md'))
        ..writeAsStringSync('[Open guide](guide%20page.md?view=full#note)\n');
      final lastParagraph = const WysiwygClipboardHtml()
          .decode(
            '<p>See <span id="note" title="Details">Target</span> here. '
            '<a href="#note">Reference</a></p>',
            mode: MarkdownMode.gfm,
          )!
          .markdown;
      final preamble =
          '# Sibling guide\n\n${List.generate(50, (i) => 'Paragraph $i\n\n').join()}';
      final guideSource = '$preamble$lastParagraph';
      final guide = File(p.join(directory.path, 'guide page.md'))
        ..writeAsStringSync(guideSource);
      final settingsStore = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(documentViewMode: DocumentViewModePreference.preview)
            .toJson();
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(settingsStore),
        ],
      );
      addTearDown(container.dispose);
      await tester.runAsync(() async {
        await container
            .read(appSettingsControllerProvider.notifier)
            .waitUntilLoaded();
        await container
            .read(workspaceControllerProvider.notifier)
            .openPath(readme.path);
      });

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const BusyMarkApp(),
        ),
      );
      for (var index = 0; index < 30; index += 1) {
        await tester.pump(const Duration(milliseconds: 100));
        if (find.text('Open guide').evaluate().isNotEmpty) {
          break;
        }
      }

      final initialWorkspace = container
          .read(workspaceControllerProvider)
          .workspace!;
      expect(initialWorkspace.kind, WorkspaceKind.singleMarkdown);
      expect(initialWorkspace.files.map((file) => file.absolutePath), [
        readme.path,
      ]);
      expect(
        find.byKey(const ValueKey('preview-document-scroll')),
        findsOneWidget,
      );

      final linkText = tester.widget<Text>(find.text('Open guide'));
      final linkRecognizer = _firstTapRecognizer(linkText.textSpan!);
      expect(linkRecognizer?.onTap, isNotNull);
      await tester.runAsync(() async {
        linkRecognizer!.onTap!();
        for (var index = 0; index < 100; index += 1) {
          if (container
                  .read(workspaceControllerProvider)
                  .workspace
                  ?.activeFilePath ==
              guide.path) {
            break;
          }
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
      });
      await tester.pump();

      expect(find.text(l10n.linkTargetNotFound('guide page.md')), findsNothing);
      expect(find.text(l10n.cannotOpenFileTypeInEditor), findsNothing);
      expect(container.read(workspaceControllerProvider).message, isNull);
      expect(
        container.read(workspaceControllerProvider).workspace?.activeFilePath,
        guide.path,
      );
      expect(
        container.read(workspaceControllerProvider).activeText,
        guideSource,
      );
      final navigation = container.read(outlineNavigationTargetProvider);
      expect(navigation?.headingId, 'note');
      expect(navigation?.line, '\n'.allMatches(preamble).length + 1);
      expect(navigation?.editorBlockId, isNotEmpty);
      await pumpUntil(
        tester,
        () => find
            .byKey(const ValueKey('writerside-anchor-note'))
            .evaluate()
            .isNotEmpty,
        operation: 'reveal the containing paragraph for the inline target',
      );
    },
  );

  for (final remote in [false, true]) {
    testWidgets('Reading linked block and inline images (remote: $remote)', (
      tester,
    ) async {
      final menus = NativeMenuProbe(tester);
      await _withControlledImageClient((http) async {
        final binding = TestWidgetsFlutterBinding.ensureInitialized();
        binding.platformDispatcher.defaultRouteNameTestValue = '/workspace';
        addTearDown(() {
          binding.platformDispatcher.defaultRouteNameTestValue = '/';
        });
        const rootPath = '/tmp/busymark-linked-images';
        const readmePath = '$rootPath/README.md';
        const blockTargetPath = '$rootPath/block-guide.md';
        const inlineTargetPath = '$rootPath/inline-guide.md';
        final imageOrigin = remote ? 'https://example.com/' : '';
        final source =
            '''
[![Block logo](${imageOrigin}block-logo.png)](block-guide.md)

Before [![Inline logo](${imageOrigin}inline-logo.png)](inline-guide.md) after.
''';
        final parsed = const MarkdownParser().parse(
          filePath: readmePath,
          source: source,
        );
        final workspace = Workspace(
          id: readmePath,
          rootPath: rootPath,
          kind: WorkspaceKind.singleMarkdown,
          openedAt: DateTime(2026),
          activeFilePath: readmePath,
          openFilePaths: const [readmePath],
          files: [
            for (final path in const [
              readmePath,
              blockTargetPath,
              inlineTargetPath,
            ])
              DocumentFile(
                absolutePath: path,
                relativePath: p.basename(path),
                kind: DocumentKind.markdown,
                size: 1,
                lastModified: DateTime(2026),
              ),
          ],
          diagnostics: parsed.diagnostics,
          markdown: parsed,
        );
        final controller = _MutableWorkspaceController(
          WorkspaceState(
            workspace: workspace,
            // Production owns an active document buffer for this Reading surface.
            // Keep the image-link regression in that same command/view context.
            documentBuffers: [
              DocumentBuffer(
                id: 'linked-images',
                filePath: readmePath,
                text: source,
                lastSavedText: source,
                dirty: false,
                editorState: const DocumentEditorState(
                  mode: DocumentViewModePreference.preview,
                ),
              ),
            ],
            activeBufferId: 'linked-images',
            preview: const MarkdownPreviewBuilder().build(parsed),
          ),
        );
        final settingsStore = _MemorySettingsStore()
          ..value = AppSettings.defaults()
              .copyWith(documentViewMode: DocumentViewModePreference.preview)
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

        expect(find.byType(MarkdownImageView), findsNWidgets(2));
        expect(
          tester
              .widgetList<MarkdownImageView>(find.byType(MarkdownImageView))
              .map((image) => image.alt),
          ['Block logo', 'Inline logo'],
        );
        final blocked = find.text(l10n.remoteImageBlocked);
        if (remote) {
          expect(blocked, findsNWidgets(2));
          expect(http.requests, isEmpty);
          for (final destination in ['block-guide.md', 'inline-guide.md']) {
            expect(
              find.byKey(ValueKey('preview-linked-image-$destination')),
              findsNothing,
            );
          }

          await tester.tap(blocked.first);
          await tester.pump();
          expect(menus.isOpen, isTrue);
          expect(menus.contains(l10n.loadRemoteImagesForWorkspace), isFalse);
          expect(menus.entries.map((entry) => entry['label']), [
            l10n.loadThisRemoteImage,
            l10n.loadRemoteImagesInDocument,
            '',
            l10n.alwaysLoadRemoteImages,
          ]);
          expect(menus.packets.last['focusFirst'], isTrue);
          expect(
            (menus.packets.last['anchor'] as Map)['width'],
            greaterThan(0),
          );
          expect(http.requests, isEmpty);
          final focused = FocusManager.instance.primaryFocus;
          menus.close();
          await tester.pump();
          expect(FocusManager.instance.primaryFocus, same(focused));

          final pointer = tester.getCenter(blocked.last);
          final rightClick = await tester.startGesture(
            pointer,
            kind: PointerDeviceKind.mouse,
            buttons: kSecondaryMouseButton,
          );
          await tester.pump(kPressTimeout + const Duration(milliseconds: 50));
          expect(menus.isOpen, isFalse);
          expect(find.byType(AdaptiveTextSelectionToolbar), findsNothing);
          await rightClick.up();
          await tester.pump();
          expect(menus.isOpen, isTrue);
          expect(find.byType(AdaptiveTextSelectionToolbar), findsNothing);
          expect(menus.packets.last['anchor'], {
            'x': pointer.dx,
            'y': pointer.dy,
            'width': 0.0,
            'height': 0.0,
          });
          menus.close();
          await tester.pump();
          expect(controller.openedFilePath, isNull);
          expect(http.requests, isEmpty);

          for (final key in [
            LogicalKeyboardKey.contextMenu,
            LogicalKeyboardKey.f10,
            LogicalKeyboardKey.space,
            LogicalKeyboardKey.enter,
          ]) {
            if (key == LogicalKeyboardKey.f10) {
              await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
            }
            await tester.sendKeyEvent(key);
            if (key == LogicalKeyboardKey.f10) {
              await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
            }
            await tester.pump();
            expect(menus.isOpen, isTrue, reason: key.keyLabel);
            expect(http.requests, isEmpty);
            if (key != LogicalKeyboardKey.enter) {
              menus.close();
              await tester.pump();
            }
          }
          await menus.choose(l10n.loadThisRemoteImage);
          expect(blocked, findsOneWidget);
          expect(http.requests.map((request) => request.path), [
            '/inline-logo.png',
          ]);
          expect(controller.openedFilePath, isNull);
          expect(
            find.byKey(const ValueKey('preview-linked-image-block-guide.md')),
            findsNothing,
          );

          await tester.tap(blocked);
          await tester.pump();
          await menus.choose(l10n.loadThisRemoteImage);
          expect(blocked, findsNothing);
          expect(http.requests.map((request) => request.path), [
            '/inline-logo.png',
            '/block-logo.png',
          ]);
          expect(controller.openedFilePath, isNull);
          expect(
            container.read(appSettingsControllerProvider).allowRemoteImages,
            isFalse,
          );
        }

        for (final (destination, expectedPath) in const [
          ('block-guide.md', blockTargetPath),
          ('inline-guide.md', inlineTargetPath),
        ]) {
          await tester.tap(
            find.byKey(ValueKey('preview-linked-image-$destination')),
          );
          await tester.pump();
          expect(controller.openedFilePath, expectedPath);
        }
      });
    });
  }

  testWidgets(
    'new empty document opens Editor and keeps Reading as the default',
    (tester) async {
      final settingsStore = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(documentViewMode: DocumentViewModePreference.preview)
            .toJson();
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(settingsStore),
          workspaceServiceProvider.overrideWithValue(
            _StartupWorkspaceService(),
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
      await tester.pumpAndSettle();

      expect(
        container.read(appSettingsControllerProvider).documentViewMode,
        DocumentViewModePreference.preview,
      );
      expect(
        container
            .read(workspaceControllerProvider)
            .activeBuffer!
            .editorState
            .mode,
        DocumentViewModePreference.editor,
      );
      expect(
        find.byKey(const ValueKey('wysiwyg-document-scroll')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('preview-document-scroll')),
        findsNothing,
      );
    },
  );
}
