part of '../app_smoke_test.dart';

void _registerPreviewRendering() {
  testWidgets('Editor and Preview share ordered list styling and geometry', (
    tester,
  ) async {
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
    final service = _SearchWorkspaceService(
      '# Title\n\n'
      '1. First item\n'
      '2. Second item\n'
      '\n'
      'After list paragraph.\n',
    );
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue('/tmp/list-spacing.md'),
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
      if (find.byType(BusyMarkDocumentListMarker).evaluate().length == 2) {
        break;
      }
    }

    final editorFirst = _rightmostTextRect(tester, 'First item');
    final editorSecond = _rightmostTextRect(tester, 'Second item');
    final editorAfter = _rightmostTextRect(tester, 'After list paragraph.');
    final editorMarkers = find.byType(BusyMarkDocumentListMarker);
    expect(editorMarkers, findsNWidgets(2));
    final editorMarkerRect = tester.getRect(editorMarkers.first);
    final editorMarkerText = tester.widget<Text>(
      find.descendant(of: editorMarkers.first, matching: find.text('1.')),
    );
    final editorMarkerColors = BusyMarkSurfaceColors.of(
      tester.element(editorMarkers.first),
    );
    final editorItemGap = editorSecond.top - editorFirst.bottom;
    final editorAfterListGap = editorAfter.top - editorSecond.bottom;

    expect(editorMarkerRect.width, greaterThanOrEqualTo(24));
    expect(editorMarkerText.style?.color, editorMarkerColors.foreground);
    expect(editorMarkerText.style?.fontWeight, FontWeight.w600);
    expect(editorAfterListGap, greaterThan(editorItemGap + BusyMarkSpacing.xs));

    container
        .read(workspaceControllerProvider.notifier)
        .updateActiveEditorMode(DocumentViewModePreference.preview);
    await container
        .read(appSettingsControllerProvider.notifier)
        .setDocumentViewMode(DocumentViewModePreference.preview);
    await tester.pump(const Duration(milliseconds: 100));

    final previewFirst = _rightmostTextRect(tester, 'First item');
    final previewSecond = _rightmostTextRect(tester, 'Second item');
    final previewAfter = _rightmostTextRect(tester, 'After list paragraph.');
    final previewMarkers = find.byType(BusyMarkDocumentListMarker);
    expect(previewMarkers, findsNWidgets(2));
    final previewMarkerRect = tester.getRect(previewMarkers.first);
    final previewMarkerText = tester.widget<Text>(
      find.descendant(of: previewMarkers.first, matching: find.text('1.')),
    );
    final previewItemGap = previewSecond.top - previewFirst.bottom;
    final previewAfterListGap = previewAfter.top - previewSecond.bottom;

    expect(previewFirst.left, closeTo(editorFirst.left, 0.1));
    expect(previewSecond.left, closeTo(editorSecond.left, 0.1));
    expect(previewAfter.left, closeTo(editorAfter.left, 0.1));
    expect(previewMarkerRect.left, closeTo(editorMarkerRect.left, 0.1));
    expect(previewMarkerRect.width, editorMarkerRect.width);
    expect(previewMarkerText.style, editorMarkerText.style);
    expect(previewItemGap, closeTo(editorItemGap, 0.1));
    expect(previewAfterListGap, closeTo(editorAfterListGap, 0.1));
  });

  testWidgets('preview renders nested list children', (tester) async {
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(documentViewMode: DocumentViewModePreference.preview)
          .toJson();
    final service = _SearchWorkspaceService(
      '* Элемент списка А\n'
      '  * Вложенный элемент (нужно сделать 2 или 4 пробела)\n'
      '  * Еще один вложенный элемент\n'
      '  * **Ссылка:** [Яндекс](https://yandex.ru)\n',
    );
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue('/tmp/nested-list.md'),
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
          .byKey(const ValueKey('workspace-page-frame'))
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }

    expect(find.textContaining('Элемент списка А'), findsOneWidget);
    expect(
      find.textContaining('Вложенный элемент (нужно сделать 2 или 4 пробела)'),
      findsOneWidget,
    );
    expect(find.textContaining('Еще один вложенный элемент'), findsOneWidget);
    expect(find.textContaining('Ссылка:'), findsOneWidget);
    expect(find.textContaining('Яндекс'), findsOneWidget);
  });

  testWidgets('preview renders raw HTML table as table cells', (tester) async {
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(documentViewMode: DocumentViewModePreference.preview)
          .toJson();
    final service = _SearchWorkspaceService(
      '<table>\n'
      '  <tr><th>Name</th><th>Value</th></tr>\n'
      '  <tr><td>A</td></tr>\n'
      '</table>\n',
    );
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue('/tmp/raw-html-table.md'),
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
          .byKey(const ValueKey('workspace-page-frame'))
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }

    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Value'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    expect(find.textContaining('<table>'), findsNothing);
  });

  for (final mode in [
    DocumentViewModePreference.source,
    DocumentViewModePreference.editor,
  ]) {
    testWidgets(
      '${mode.name} shortcut pastes the reconstructed ChatGPT selection',
      (tester) async {
        const channel = MethodChannel(richClipboardChannelName);
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        var markup = reconstructedChatCodeHtml;
        var generation = 18;
        messenger.setMockMethodCallHandler(channel, (call) async {
          if (call.method != 'read') return null;
          return {
            'text': 'Interoperable plain text',
            'html': markup,
            'generation': generation,
          };
        });
        addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
        final settings = _MemorySettingsStore()
          ..value = AppSettings.defaults()
              .copyWith(
                documentViewMode: mode,
                autoSave: false,
                validateOnEdit: false,
              )
              .toJson();
        final container = workspaceTestContainer(
          overrides: [
            ..._smokeAccentOverrides,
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
            workspaceServiceProvider.overrideWithValue(
              _SearchWorkspaceService('Target\n'),
            ),
            startupPathProvider.overrideWithValue(
              '/tmp/clipboard-reconstruction.md',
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
        final surface = find.byType(
          mode == DocumentViewModePreference.source
              ? BusyMarkSourceEditor
              : BusyMarkWysiwygEditor,
        );
        final fields = find.descendant(
          of: surface,
          matching: find.byType(TextField),
        );
        await pumpUntil(
          tester,
          () => fields.evaluate().isNotEmpty,
          operation: 'open the clipboard target editor',
        );
        await tester.tap(fields.first);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pumpAndSettle();
        final inserted = container.read(workspaceControllerProvider).activeText;
        expect(inserted.trimRight(), reconstructedChatCodeMarkdown);
        final blocks = const MarkdownParser()
            .parse(
              filePath: '/tmp/clipboard-reconstruction.md',
              source: inserted,
            )
            .busyDocument
            .blocks;
        expect(
          blocks.map((block) => block.kind),
          List.filled(3, BusyBlockKind.paragraph),
        );
        if (mode == DocumentViewModePreference.editor) {
          expect(fields, findsNWidgets(3));
        }

        markup = '<h2>About <abbr title="Hypertext">HTML</abbr></h2>';
        generation++;
        await tester.tap(fields.first);
        tester.widget<TextField>(fields.first).controller!.selection =
            const TextSelection.collapsed(offset: 0);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pumpAndSettle();
        final workspace = container.read(workspaceControllerProvider);
        expect(
          workspace.activeText,
          startsWith('## About <abbr title="Hypertext">HTML</abbr>\n'),
        );
        final heading = workspace.liveOutline!.headings.single;
        expect(
          (heading.text, heading.level, heading.sourceStartOffset),
          ('About HTML', 2, 0),
        );
        await _executeViewCommand(tester, BusyMarkCommandIds.sidebarOutline);
        final outline = find.byKey(
          const ValueKey('workspace-sidebar-outline-tree'),
        );
        await tester.tap(
          find.descendant(of: outline, matching: find.text('About HTML')),
        );
        await tester.pumpAndSettle();
        final target = container.read(outlineNavigationTargetProvider);
        expect(target?.headingId, heading.id);
        expect(target?.editorBlockId, heading.editorBlockId);
        if (mode == DocumentViewModePreference.source) {
          expect(
            tester.widget<TextField>(fields.first).controller!.selection.start,
            0,
          );
        } else {
          expect(
            tester.widget<TextField>(fields.first).controller!.text,
            'About HTML',
          );
        }
      },
    );
  }

  testWidgets('reopened Preview renders normalized clipboard code and bold', (
    tester,
  ) async {
    final directory = Directory.systemTemp.createTempSync(
      'busymark-preview-clipboard-code-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = File(p.join(directory.path, 'pasted.md'))
      ..writeAsStringSync('Draft\n');
    final source = const WysiwygClipboardHtml()
        .decode(
          '<p>Before <strong>bold</strong> <code dir="ltr">file).md</code> after.</p>'
          '<p>Next paragraph.</p>',
          mode: MarkdownMode.gfm,
        )!
        .serializeFor(
          destinationMode: MarkdownMode.gfm,
          destinationFilePath: file.path,
        );
    expect(
      source.trimRight(),
      'Before **bold** `file).md` after.\n\nNext paragraph.',
    );
    await tester.runAsync(() async {
      final writer = await DocumentHistoryHarness.create(path: file.path);
      try {
        writer.controller.updateActiveText(source);
        expect(await writer.controller.saveActive(), isTrue);
      } finally {
        writer.dispose();
      }
    });
    final settings = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(documentViewMode: DocumentViewModePreference.preview)
          .toJson();
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settings),
        localHistoryStoreProvider.overrideWithValue(MemoryLocalHistoryStore()),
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
    final paragraph = find.text('Before bold file).md after.');
    await pumpUntil(
      tester,
      () => paragraph.evaluate().isNotEmpty,
      operation: 'render the saved clipboard document in Preview',
    );
    expect(
      find.byKey(const ValueKey('preview-document-scroll')),
      findsOneWidget,
    );
    expect(find.text('Next paragraph.'), findsOneWidget);
    final spans = <TextSpan>[];
    tester.widget<Text>(paragraph).textSpan!.visitChildren((span) {
      if (span is TextSpan) spans.add(span);
      return true;
    });
    expect(
      spans.singleWhere((s) => s.text == 'bold').style?.fontWeight,
      FontWeight.w700,
    );
    expect(
      spans.singleWhere((s) => s.text == 'file).md').style?.fontFamily,
      BusyMarkTypography.monoFontFamily,
    );
  });

  testWidgets('reopened Preview renders and follows linked table blocks', (
    tester,
  ) async {
    const source =
        'Before <bdo dir="rtl">ABC</bdo> after.\n\n'
        '<a href="guide.md" dir="rtl" title="Use <a> links">\n'
        '<!-- <a> -->\n<p>Linked flow !</p>\n'
        '<p dir="ltr">Flow override !</p>\n</a>\n\n'
        '<table><tr><th>Items</th></tr>'
        '<tr><td><a href="guide.md"><ul><li>One</li><li>Two</li></ul></a></td></tr>'
        '<tr><td><a href="heading.md" dir="rtl"><h3>Linked heading</h3>'
        '<p dir="ltr">Cell override !</p></a></td></tr></table>\n';
    final directory = Directory.systemTemp.createTempSync(
      'busymark-linked-table-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = File(p.join(directory.path, 'table.md'))
      ..writeAsStringSync('Draft\n');
    File(p.join(directory.path, 'guide.md')).writeAsStringSync('# Guide\n');
    final headingFile = File(p.join(directory.path, 'heading.md'))
      ..writeAsStringSync('# Heading destination\n');
    await tester.runAsync(() async {
      final writer = await DocumentHistoryHarness.create(path: file.path);
      try {
        writer.controller.updateActiveText(source);
        expect(await writer.controller.saveActive(), isTrue);
        expect(await file.readAsString(), source);
      } finally {
        writer.dispose();
      }
    });
    final settings = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(documentViewMode: DocumentViewModePreference.preview)
          .toJson();
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settings),
        localHistoryStoreProvider.overrideWithValue(MemoryLocalHistoryStore()),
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
    await pumpUntil(
      tester,
      () => find.text('Linked heading').evaluate().isNotEmpty,
      operation: 'render the reopened table in Preview',
    );
    expect(
      find.byKey(const ValueKey('preview-document-scroll')),
      findsOneWidget,
      reason: container.read(workspaceControllerProvider).activeText,
    );
    final directionalParagraph = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.textContaining('ABC'),
        matching: find.byType(RichText),
      ),
    );
    final offset = directionalParagraph.text.toPlainText().indexOf('ABC');
    double left(int index) => directionalParagraph
        .getBoxesForSelection(
          TextSelection(baseOffset: index, extentOffset: index + 1),
        )
        .single
        .left;
    expect(left(offset), greaterThan(left(offset + 2)));
    for (final (label, direction) in [
      ('Linked heading', TextDirection.rtl),
      ('Cell override !', TextDirection.ltr),
      ('Linked flow !', TextDirection.rtl),
      ('Flow override !', TextDirection.ltr),
    ]) {
      expect(
        tester.widget<Text>(find.text(label)).textDirection,
        direction,
        reason: label,
      );
    }
    expect(find.byType(BusyMarkDocumentListMarker), findsNWidgets(2));
    final one = tester.widget<Text>(find.text('One'));
    final two = tester.widget<Text>(find.text('Two'));
    final heading = tester.widget<Text>(find.text('Linked heading'));
    final flow = tester.widget<Text>(find.text('Linked flow !'));
    expect(
      heading.textSpan!.style!.fontSize,
      greaterThan(one.textSpan!.style!.fontSize!),
    );
    expect(_firstTapRecognizer(one.textSpan!)?.onTap, isNotNull);
    expect(_firstTapRecognizer(two.textSpan!)?.onTap, isNotNull);
    expect(_firstTapRecognizer(flow.textSpan!)?.onTap, isNotNull);
    final follow = _firstTapRecognizer(heading.textSpan!)?.onTap;
    expect(follow, isNotNull);
    await tester.runAsync(() async => follow!());
    await pumpUntil(
      tester,
      () =>
          container
              .read(workspaceControllerProvider)
              .workspace
              ?.activeFilePath ==
          headingFile.path,
      operation: 'open the linked heading destination from Preview',
    );
  });

  testWidgets('Reading applies Markdown table column alignment', (
    tester,
  ) async {
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(documentViewMode: DocumentViewModePreference.preview)
          .toJson();
    final service = _SearchWorkspaceService(
      '| Center heading | Right heading |\n'
      '| :---: | ---: |\n'
      '| Center value | Right value |\n',
    );
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue('/tmp/aligned-table.md'),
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
      if (find.text('Center heading').evaluate().isNotEmpty) {
        break;
      }
    }

    for (final text in const ['Center heading', 'Center value']) {
      expect(tester.widget<Text>(find.text(text)).textAlign, TextAlign.center);
    }
    for (final text in const ['Right heading', 'Right value']) {
      expect(tester.widget<Text>(find.text(text)).textAlign, TextAlign.right);
    }
  });

  testWidgets('preview search result click lands on code block line', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    const target = 'conda activate example-service';
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(documentViewMode: DocumentViewModePreference.preview)
          .toJson();
    final service = _SearchWorkspaceService(_technicalReadmeSearchSource());
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue('/tmp/search-readme-scroll.md'),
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
          .byKey(const ValueKey('workspace-page-frame'))
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'ac');
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump();

    await _tapLeftmostText(tester, target);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    final rect = _rightmostTextRect(tester, target);
    final offset = _largestScrollableOffset(tester);
    expect(rect.top, greaterThan(0));
    expect(rect.bottom, lessThan(800), reason: 'rect=$rect offset=$offset');
  });
}
