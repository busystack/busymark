part of '../app_smoke_test.dart';

void _registerEditorAndPreview(AppLocalizationsEn l10n) {
  testWidgets('Editor and Preview share a frame while Split stays fluid', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(
            documentViewMode: DocumentViewModePreference.editor,
            automaticSpelling: false,
          )
          .toJson();
    const service = _SearchWorkspaceService(
      '# Shared document frame\n\nParagraph line one\nParagraph line two\n',
    );
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue('/tmp/shared-frame.md'),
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
      if (find
          .byKey(const ValueKey('wysiwyg-document-content'))
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }

    final editorContent = find.byKey(
      const ValueKey('wysiwyg-document-content'),
    );
    final editorScroll = find.byKey(const ValueKey('wysiwyg-document-scroll'));
    expect(editorContent, findsOneWidget);
    expect(editorScroll, findsOneWidget);
    final editorRect = tester.getRect(editorContent);
    final editorScrollRect = tester.getRect(editorScroll);
    expect(editorScrollRect.width, greaterThan(editorRect.width));
    expect(editorScrollRect.right, greaterThan(editorRect.right));
    final editorHeadingRect = tester.getRect(
      find.descendant(of: editorContent, matching: find.byType(TextField)),
    );
    final editorParagraphRect = tester.getRect(
      find.descendant(of: editorScroll, matching: find.byType(TextField)).at(1),
    );
    final editorParagraphStyle = tester
        .widget<TextField>(
          find
              .descendant(of: editorScroll, matching: find.byType(TextField))
              .at(1),
        )
        .style;
    final editorPadding = tester
        .widget<ScrollablePositionedList>(editorScroll)
        .padding;
    final expectedStandalone = BusyMarkDocumentLayoutSpec.standalone
        .withEditingToolbar(
          placement: EditorToolbarPlacement.topLeft,
          direction: EditorToolbarDirection.horizontal,
        );
    expect(editorPadding, expectedStandalone.scrollPadding);

    container
        .read(workspaceControllerProvider.notifier)
        .updateActiveEditorMode(DocumentViewModePreference.preview);
    await container
        .read(appSettingsControllerProvider.notifier)
        .setDocumentViewMode(DocumentViewModePreference.preview);
    await tester.pump(const Duration(milliseconds: 100));

    final previewContent = find.byKey(
      const ValueKey('preview-document-content'),
    );
    final previewScroll = find.byKey(const ValueKey('preview-document-scroll'));
    expect(previewContent, findsOneWidget);
    expect(previewScroll, findsOneWidget);
    final previewRect = tester.getRect(previewContent);
    final previewScrollRect = tester.getRect(previewScroll);
    expect(previewScrollRect.width, closeTo(editorScrollRect.width, 0.1));
    expect(previewScrollRect.right, closeTo(editorScrollRect.right, 0.1));
    expect(previewScrollRect.width, greaterThan(previewRect.width));
    expect(previewScrollRect.right, greaterThan(previewRect.right));
    final previewHeading = find.descendant(
      of: previewContent,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains('Shared document frame'),
      ),
    );
    expect(previewHeading, findsOneWidget);
    final previewHeadingRect = tester.getRect(previewHeading);
    final previewParagraph = find.descendant(
      of: previewScroll,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.textSpan?.toPlainText().contains('Paragraph line one') ==
                true,
      ),
    );
    expect(previewParagraph, findsOneWidget);
    final previewParagraphRect = tester.getRect(previewParagraph);
    final previewParagraphStyle = tester
        .widget<Text>(previewParagraph)
        .textSpan
        ?.style;
    expect(previewRect.left, closeTo(editorRect.left, 0.1));
    expect(previewRect.right, closeTo(editorRect.right, 0.1));
    expect(previewHeadingRect.left, closeTo(editorHeadingRect.left, 0.1));
    expect(previewHeadingRect.top, closeTo(editorHeadingRect.top, 0.1));
    expect(previewParagraphRect.left, closeTo(editorParagraphRect.left, 0.1));
    expect(previewParagraphRect.top, closeTo(editorParagraphRect.top, 0.1));
    expect(editorParagraphStyle?.height, BusyMarkTypography.bodyLineHeight);
    expect(previewParagraphStyle?.height, editorParagraphStyle?.height);
    expect(
      previewParagraphRect.height,
      closeTo(editorParagraphRect.height, 0.1),
    );
    expect(
      tester.widget<ScrollablePositionedList>(previewScroll).padding,
      editorPadding,
    );
    final previewControllerBeforeSplit = tester
        .widget<ScrollablePositionedList>(previewScroll)
        .itemScrollController;

    container
        .read(workspaceControllerProvider.notifier)
        .updateActiveEditorMode(DocumentViewModePreference.split);
    await container
        .read(appSettingsControllerProvider.notifier)
        .setDocumentViewMode(DocumentViewModePreference.split);
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(
      tester
          .widget<ScrollablePositionedList>(previewScroll)
          .itemScrollController,
      same(previewControllerBeforeSplit),
    );

    final splitPaneRect = tester.getRect(previewScroll);
    final splitContentRect = tester.getRect(previewContent);
    expect(
      splitContentRect.left,
      closeTo(
        splitPaneRect.left +
            BusyMarkDocumentLayoutSpec.splitPreview.minimumInsets.left,
        0.1,
      ),
    );
    expect(
      splitContentRect.right,
      closeTo(
        splitPaneRect.right -
            BusyMarkDocumentLayoutSpec.splitPreview.minimumInsets.right,
        0.1,
      ),
    );
    expect(
      splitContentRect.top,
      closeTo(
        splitPaneRect.top +
            BusyMarkDocumentLayoutSpec.splitPreview.scrollPadding.top,
        0.1,
      ),
    );
    expect(
      tester.widget<ScrollablePositionedList>(previewScroll).padding,
      BusyMarkDocumentLayoutSpec.splitPreview.scrollPadding,
    );
  });

  testWidgets(
    'rendered views ignore redundant blanks while Source preserves them',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const source =
          '# Test Title 1\n'
          '\n'
          'Lorem ipsum dolor\n'
          '\n'
          '\n'
          '\n'
          'Lorem ipsume dolor 2\n'
          '\n'
          '\n'
          'Sincerely,\n'
          '\n'
          'User name\n';
      final settingsStore = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(documentViewMode: DocumentViewModePreference.editor)
            .toJson();
      const service = _SearchWorkspaceService(source);
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(settingsStore),
          workspaceServiceProvider.overrideWithValue(service),
          startupPathProvider.overrideWithValue('/tmp/empty-paragraphs.md'),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const BusyMarkApp(),
        ),
      );
      final editorContent = find.byKey(
        const ValueKey('wysiwyg-document-content'),
      );
      final editorScroll = find.byKey(
        const ValueKey('wysiwyg-document-scroll'),
      );
      final editorFieldFinder = find.descendant(
        of: editorScroll,
        matching: find.byType(TextField),
      );
      for (
        var i = 0;
        i < 30 && editorFieldFinder.evaluate().length != 5;
        i += 1
      ) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(editorContent, findsOneWidget);
      final editorFields = tester
          .widgetList<TextField>(editorFieldFinder)
          .toList();
      final editorEmptyFields = editorFields
          .where((field) => field.controller?.text.isEmpty ?? false)
          .toList();
      expect(editorFields, hasLength(5));
      expect(editorEmptyFields, isEmpty);
      final editorContentTops = [
        for (var index = 0; index < editorFields.length; index += 1)
          tester.getTopLeft(editorFieldFinder.at(index)).dy,
      ];

      container
          .read(workspaceControllerProvider.notifier)
          .updateActiveEditorMode(DocumentViewModePreference.preview);
      await container
          .read(appSettingsControllerProvider.notifier)
          .setDocumentViewMode(DocumentViewModePreference.preview);
      await tester.pump(const Duration(milliseconds: 100));
      final previewScroll = find.byKey(
        const ValueKey('preview-document-scroll'),
      );
      final previewContentFinders = [
        for (final text in const [
          'Test Title 1',
          'Lorem ipsum dolor',
          'Lorem ipsume dolor 2',
          'Sincerely,',
          'User name',
        ])
          find.descendant(
            of: previewScroll,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Text && widget.textSpan?.toPlainText() == text,
            ),
          ),
      ];
      for (final finder in previewContentFinders) {
        expect(finder, findsOneWidget);
      }
      final previewContentTops = [
        for (final finder in previewContentFinders)
          tester.getTopLeft(finder).dy,
      ];
      for (var index = 1; index < previewContentTops.length; index += 1) {
        expect(
          previewContentTops[index] - previewContentTops.first,
          closeTo(editorContentTops[index] - editorContentTops.first, 0.1),
        );
      }
      expect(find.text(l10n.untitledResult), findsNothing);

      container
          .read(workspaceControllerProvider.notifier)
          .updateActiveEditorMode(DocumentViewModePreference.source);
      await container
          .read(appSettingsControllerProvider.notifier)
          .setDocumentViewMode(DocumentViewModePreference.source);
      final sourceEditor = find.byType(BusyMarkSourceEditor);
      for (var i = 0; i < 30 && sourceEditor.evaluate().isEmpty; i += 1) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final sourceField = find.descendant(
        of: sourceEditor,
        matching: find.byType(TextField),
      );
      expect(sourceField, findsOneWidget);
      expect(tester.widget<TextField>(sourceField).controller?.text, source);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'standalone HTML breaks preserve one blank line in every document view',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const source = 'Before\n<br>\n<br>\nAfter\n';
      const renderedText = 'Before\n\nAfter';
      final settingsStore = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(documentViewMode: DocumentViewModePreference.editor)
            .toJson();
      const service = _SearchWorkspaceService(source);
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          localSettingsStoreProvider.overrideWithValue(settingsStore),
          workspaceServiceProvider.overrideWithValue(service),
          startupPathProvider.overrideWithValue('/tmp/explicit-blank-line.md'),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const BusyMarkApp(),
        ),
      );
      final editorScroll = find.byKey(
        const ValueKey('wysiwyg-document-scroll'),
      );
      final editorField = find.descendant(
        of: editorScroll,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is TextField && widget.controller?.text == renderedText,
        ),
      );
      for (var i = 0; i < 30 && editorField.evaluate().isEmpty; i += 1) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(editorField, findsOneWidget);

      container
          .read(workspaceControllerProvider.notifier)
          .updateActiveEditorMode(DocumentViewModePreference.preview);
      await container
          .read(appSettingsControllerProvider.notifier)
          .setDocumentViewMode(DocumentViewModePreference.preview);
      await tester.pump(const Duration(milliseconds: 100));
      final previewScroll = find.byKey(
        const ValueKey('preview-document-scroll'),
      );
      expect(
        find.descendant(
          of: previewScroll,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Text &&
                widget.textSpan?.toPlainText() == renderedText,
          ),
        ),
        findsOneWidget,
      );

      container
          .read(workspaceControllerProvider.notifier)
          .updateActiveEditorMode(DocumentViewModePreference.source);
      await container
          .read(appSettingsControllerProvider.notifier)
          .setDocumentViewMode(DocumentViewModePreference.source);
      final sourceEditor = find.byType(BusyMarkSourceEditor);
      for (var i = 0; i < 30 && sourceEditor.evaluate().isEmpty; i += 1) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final sourceField = find.descendant(
        of: sourceEditor,
        matching: find.byType(TextField),
      );
      expect(sourceField, findsOneWidget);
      expect(tester.widget<TextField>(sourceField).controller?.text, source);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Editor and Preview share task-list presentation and wrapping', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    const paragraph =
        'P1 — Git push can target the wrong workspace. '
        'lib/src/git/application/git_controller.dart captures repository A, '
        'awaits its remotes, then reads the current repository again. '
        'Switching repositories during that await can target the wrong remote.';
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(documentViewMode: DocumentViewModePreference.editor)
          .toJson();
    const service = _SearchWorkspaceService(
      '- [x] $paragraph\n'
      '- [ ] Pending task\n',
    );
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue('/tmp/wrap-parity.md'),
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
      if (find
          .byWidgetPredicate(
            (widget) =>
                widget is TextField && widget.controller?.text == paragraph,
          )
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }

    final editorField = find.byWidgetPredicate(
      (widget) => widget is TextField && widget.controller?.text == paragraph,
    );
    final editorRender = _findRenderEditable(
      tester.renderObject<RenderObject>(editorField),
    );
    expect(editorRender, isNotNull);
    final editorLineEnds = _visualLineEndOffsets(
      paragraph,
      (selection) => editorRender!.getBoxesForSelection(selection),
    );
    final editorFieldWidth = tester.getSize(editorField).width;
    expect(editorLineEnds.length, greaterThan(1));
    final editorCheckedMarker = _taskMarkerVisual(tester, checked: true);
    final editorUncheckedMarker = _taskMarkerVisual(tester, checked: false);
    final editorMarkerColors = BusyMarkSurfaceColors.of(
      tester.element(editorCheckedMarker.finder),
    );
    final editorPrimary = Theme.of(
      tester.element(editorCheckedMarker.finder),
    ).colorScheme.primary;
    expect(editorCheckedMarker.onTaskChanged, isNotNull);
    expect(editorUncheckedMarker.onTaskChanged, isNotNull);
    expect(editorCheckedMarker.color, editorPrimary);
    expect(editorUncheckedMarker.color, editorMarkerColors.foreground);

    container
        .read(workspaceControllerProvider.notifier)
        .updateActiveEditorMode(DocumentViewModePreference.preview);
    await container
        .read(appSettingsControllerProvider.notifier)
        .setDocumentViewMode(DocumentViewModePreference.preview);
    await tester.pump(const Duration(milliseconds: 100));

    final previewText = find.byWidgetPredicate(
      (widget) => widget is Text && widget.textSpan?.toPlainText() == paragraph,
    );
    final previewRichText = find.descendant(
      of: previewText,
      matching: find.byType(RichText),
    );
    final previewRender = tester.renderObject<RenderParagraph>(previewRichText);
    final previewLineEnds = _visualLineEndOffsets(
      paragraph,
      (selection) => previewRender.getBoxesForSelection(selection),
    );
    final previewCheckedMarker = _taskMarkerVisual(tester, checked: true);
    final previewUncheckedMarker = _taskMarkerVisual(tester, checked: false);

    expect(previewLineEnds, editorLineEnds);
    expect(
      tester.getSize(previewRichText).width,
      closeTo(
        editorFieldWidth - BusyMarkDocumentTextGeometry.editableLayoutInset,
        0.01,
      ),
    );
    expect(previewCheckedMarker.onTaskChanged, isNull);
    expect(previewUncheckedMarker.onTaskChanged, isNull);
    expect(previewCheckedMarker.size, editorCheckedMarker.size);
    expect(previewUncheckedMarker.size, editorUncheckedMarker.size);
    expect(previewCheckedMarker.glyphSize, editorCheckedMarker.glyphSize);
    expect(previewUncheckedMarker.glyphSize, editorUncheckedMarker.glyphSize);
    expect(previewCheckedMarker.color, editorCheckedMarker.color);
    expect(previewUncheckedMarker.color, editorUncheckedMarker.color);
  });

  testWidgets('Editor and Preview reuse the same quote shell geometry', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(
            documentViewMode: DocumentViewModePreference.editor,
            automaticSpelling: false,
          )
          .toJson();
    const service = _SearchWorkspaceService('> Shared quote.\n');
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue('/tmp/shared-quote.md'),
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
      if (find.byType(BusyMarkDocumentCallout).evaluate().isNotEmpty) {
        break;
      }
    }

    final editorShell = find.byType(BusyMarkDocumentCallout);
    final editorText = find.descendant(
      of: editorShell,
      matching: find.byType(TextField),
    );
    final editorIcon = find.descendant(
      of: editorShell,
      matching: find.byIcon(BusyMarkGlyphs.blockquote),
    );
    expect(editorShell, findsOneWidget);
    expect(editorText, findsOneWidget);
    expect(editorIcon, findsOneWidget);
    final editorShellRect = tester.getRect(editorShell);
    final editorTextRect = tester.getRect(editorText);
    final editorIconRect = tester.getRect(editorIcon);

    container
        .read(workspaceControllerProvider.notifier)
        .updateActiveEditorMode(DocumentViewModePreference.preview);
    await container
        .read(appSettingsControllerProvider.notifier)
        .setDocumentViewMode(DocumentViewModePreference.preview);
    await tester.pump(const Duration(milliseconds: 100));

    final previewShell = find.byType(BusyMarkDocumentCallout);
    final previewText = find.descendant(
      of: previewShell,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is RichText && widget.text.toPlainText() == 'Shared quote.',
      ),
    );
    final previewIcon = find.descendant(
      of: previewShell,
      matching: find.byIcon(BusyMarkGlyphs.blockquote),
    );
    expect(previewShell, findsOneWidget);
    expect(previewText, findsOneWidget);
    expect(previewIcon, findsOneWidget);
    final previewShellRect = tester.getRect(previewShell);
    final previewTextRect = tester.getRect(previewText);
    final previewIconRect = tester.getRect(previewIcon);

    expect(previewShellRect.left, closeTo(editorShellRect.left, 0.1));
    expect(previewShellRect.right, closeTo(editorShellRect.right, 0.1));
    expect(previewShellRect.top, closeTo(editorShellRect.top, 0.1));
    expect(
      previewTextRect.left - previewShellRect.left,
      closeTo(editorTextRect.left - editorShellRect.left, 0.1),
    );
    expect(
      previewTextRect.top - previewShellRect.top,
      closeTo(editorTextRect.top - editorShellRect.top, 0.1),
    );
    final editorIconOffset = editorIconRect.topLeft - editorShellRect.topLeft;
    final previewIconOffset =
        previewIconRect.topLeft - previewShellRect.topLeft;
    expect(previewIconOffset.dx, closeTo(editorIconOffset.dx, 0.1));
    expect(previewIconOffset.dy, closeTo(editorIconOffset.dy, 0.1));
  });

  testWidgets('Editor and Preview reuse the same code block presentation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    const code =
        'final values = <int>[40, 2];\nprint(values.first + values.last);';
    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(
            localeTag: 'ar',
            documentViewMode: DocumentViewModePreference.editor,
            automaticSpelling: false,
          )
          .toJson();
    const service = _SearchWorkspaceService('```dart\n$code\n```\n\nمرحبا\n');
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue('/tmp/shared-code-block.md'),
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
      if (find.byType(BusyMarkDocumentCodeBlock).evaluate().isNotEmpty) {
        break;
      }
    }

    final editorShell = find.byType(BusyMarkDocumentCodeBlock);
    final editorField = find.descendant(
      of: editorShell,
      matching: find.byType(TextField),
    );
    expect(editorShell, findsOneWidget);
    expect(editorField, findsOneWidget);
    expect(
      find.descendant(
        of: editorShell,
        matching: find.byIcon(BusyMarkGlyphs.code),
      ),
      findsNothing,
    );
    final editorTextField = tester.widget<TextField>(editorField);
    expect(editorTextField.controller?.text, code);
    expect(editorTextField.textDirection, TextDirection.ltr);
    final editorShellRect = tester.getRect(editorShell);
    final editorTextRect = tester.getRect(editorField);
    final editorStyle = editorTextField.style;

    container
        .read(workspaceControllerProvider.notifier)
        .updateActiveEditorMode(DocumentViewModePreference.preview);
    await container
        .read(appSettingsControllerProvider.notifier)
        .setDocumentViewMode(DocumentViewModePreference.preview);
    await tester.pump(const Duration(milliseconds: 100));

    final previewShell = find.byType(BusyMarkDocumentCodeBlock);
    final previewText = find.descendant(
      of: previewShell,
      matching: find.byWidgetPredicate(
        (widget) => widget is Text && widget.textSpan?.toPlainText() == code,
      ),
    );
    expect(previewShell, findsOneWidget);
    expect(previewText, findsOneWidget);
    expect(
      find.descendant(
        of: previewShell,
        matching: find.byIcon(BusyMarkGlyphs.code),
      ),
      findsNothing,
    );
    final previewTextWidget = tester.widget<Text>(previewText);
    expect(previewTextWidget.textSpan?.toPlainText(), code);
    expect(Directionality.of(tester.element(previewText)), TextDirection.ltr);
    final previewArabic = find.descendant(
      of: find.byKey(const ValueKey('preview-document-scroll')),
      matching: find.byWidgetPredicate(
        (widget) => widget is RichText && widget.text.toPlainText() == 'مرحبا',
      ),
    );
    expect(previewArabic, findsOneWidget);
    expect(Directionality.of(tester.element(previewArabic)), TextDirection.rtl);
    final previewStyle = previewTextWidget.textSpan?.style;
    final previewShellRect = tester.getRect(previewShell);
    final previewTextRect = tester.getRect(previewText);

    expect(previewShellRect.left, closeTo(editorShellRect.left, 0.1));
    expect(previewShellRect.right, closeTo(editorShellRect.right, 0.1));
    expect(previewShellRect.top, closeTo(editorShellRect.top, 0.1));
    expect(previewShellRect.height, closeTo(editorShellRect.height, 0.1));
    expect(
      previewTextRect.left - previewShellRect.left,
      closeTo(editorTextRect.left - editorShellRect.left, 0.1),
    );
    expect(
      previewTextRect.top - previewShellRect.top,
      closeTo(editorTextRect.top - editorShellRect.top, 0.1),
    );
    expect(editorStyle?.fontFamily, BusyMarkTypography.monoFontFamily);
    expect(previewStyle?.fontFamily, editorStyle?.fontFamily);
    expect(previewStyle?.fontFamilyFallback, editorStyle?.fontFamilyFallback);
    expect(previewStyle?.fontSize, editorStyle?.fontSize);
    expect(previewStyle?.height, editorStyle?.height);
  });

  testWidgets('Editor and Preview share professional heading hierarchy', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(
            documentViewMode: DocumentViewModePreference.editor,
            automaticSpelling: false,
          )
          .toJson();
    const headings = ['First', 'Second', 'Third', 'Fourth', 'Fifth', 'Sixth'];
    const service = _SearchWorkspaceService('''
# First

## Second

### Third

#### Fourth

##### Fifth

###### Sixth

Body paragraph.

Before break.

---

After break.
''');
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue('/tmp/shared-block-geometry.md'),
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
      if (find.byType(BusyMarkDocumentThematicBreak).evaluate().isNotEmpty) {
        break;
      }
    }

    Finder editorHeading(String text) => find.byWidgetPredicate(
      (widget) => widget is TextField && widget.controller?.text == text,
    );
    final editorHeadingRects = <String, Rect>{};
    final editorHeadingStyles = <String, TextStyle?>{};
    for (final heading in headings) {
      final finder = editorHeading(heading);
      expect(finder, findsOneWidget);
      editorHeadingRects[heading] = tester.getRect(finder);
      editorHeadingStyles[heading] = tester.widget<TextField>(finder).style;
    }
    final editorBody = find.byWidgetPredicate(
      (widget) =>
          widget is TextField && widget.controller?.text == 'Body paragraph.',
    );
    expect(editorBody, findsOneWidget);
    final editorBodyStyle = tester.widget<TextField>(editorBody).style;
    final editorBodyRect = tester.getRect(editorBody);
    final editorColors = BusyMarkSurfaceColors.of(
      tester.element(editorHeading(headings.first)),
    );
    final editorHeadingSizes = [
      for (final heading in headings) editorHeadingStyles[heading]!.fontSize!,
    ];
    for (var index = 0; index < editorHeadingSizes.length - 1; index += 1) {
      expect(
        editorHeadingSizes[index],
        greaterThan(editorHeadingSizes[index + 1]),
        reason:
            '${headings[index]} should be larger than '
            '${headings[index + 1]}',
      );
    }
    final editorBodySize = editorBodyStyle!.fontSize!;
    for (var index = 0; index < editorHeadingSizes.length; index += 1) {
      expect(
        editorHeadingSizes[index],
        greaterThan(editorBodySize),
        reason: '${headings[index]} should be visibly larger than body text',
      );
    }
    expect(
      editorHeadingSizes[3],
      lessThanOrEqualTo(editorBodySize * 1.11),
      reason: 'H4 should not jump disproportionately above body text',
    );
    for (var index = 3; index < editorHeadingSizes.length - 1; index += 1) {
      expect(
        editorHeadingSizes[index] - editorHeadingSizes[index + 1],
        lessThanOrEqualTo(editorBodySize * 0.03),
        reason: 'H4-H6 should form a smooth visual progression',
      );
    }
    for (final heading in headings.skip(3)) {
      expect(
        editorHeadingRects[heading]!.height,
        greaterThanOrEqualTo(editorBodyRect.height - 0.1),
        reason: '$heading should not render shorter than body text',
      );
    }
    for (final style in editorHeadingStyles.values) {
      expect(style?.color, editorColors.foreground);
      expect(style?.fontWeight, FontWeight.w700);
      expect(style?.height, isNotNull);
      expect(style?.height, lessThan(BusyMarkTypography.bodyLineHeight));
    }
    final editorBreak = find.byType(BusyMarkDocumentThematicBreak);
    expect(editorBreak, findsOneWidget);
    expect(
      tester.widget<BusyMarkDocumentThematicBreak>(editorBreak).editable,
      isTrue,
    );
    final editorBreakRect = tester.getRect(editorBreak);
    final editorAfterRect = _rightmostTextRect(tester, 'After break.');
    expect(
      editorBreakRect.height,
      closeTo(
        BusyMarkInsets.documentThematicBreakBlock.vertical +
            BusyMarkStroke.thematicBreak,
        0.01,
      ),
    );

    container
        .read(workspaceControllerProvider.notifier)
        .updateActiveEditorMode(DocumentViewModePreference.preview);
    await container
        .read(appSettingsControllerProvider.notifier)
        .setDocumentViewMode(DocumentViewModePreference.preview);
    await tester.pump(const Duration(milliseconds: 100));

    final previewScroll = find.byKey(const ValueKey('preview-document-scroll'));
    Finder previewHeading(String text) => find.descendant(
      of: previewScroll,
      matching: find.byWidgetPredicate(
        (widget) => widget is Text && widget.textSpan?.toPlainText() == text,
      ),
    );
    final previewHeadingStyles = <String, TextStyle?>{};
    for (final heading in headings) {
      final finder = previewHeading(heading);
      expect(finder, findsOneWidget);
      final previewRect = tester.getRect(finder);
      final previewStyle = tester.widget<Text>(finder).textSpan?.style;
      previewHeadingStyles[heading] = previewStyle;
      final editorRect = editorHeadingRects[heading]!;
      final editorStyle = editorHeadingStyles[heading];
      expect(previewRect.left, closeTo(editorRect.left, 0.1));
      expect(previewRect.top, closeTo(editorRect.top, 0.1));
      expect(previewRect.height, closeTo(editorRect.height, 0.1));
      expect(previewStyle?.fontSize, editorStyle?.fontSize);
      expect(previewStyle?.fontWeight, editorStyle?.fontWeight);
      expect(previewStyle?.height, editorStyle?.height);
    }
    final previewBody = find.descendant(
      of: previewScroll,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.textSpan?.toPlainText() == 'Body paragraph.',
      ),
    );
    expect(previewBody, findsOneWidget);
    final previewBodyStyle = tester.widget<Text>(previewBody).textSpan?.style;
    expect(previewBodyStyle?.fontSize, editorBodyStyle.fontSize);
    for (final heading in headings) {
      expect(
        previewHeadingStyles[heading]?.color,
        editorHeadingStyles[heading]?.color,
      );
    }

    final previewBreak = find.byType(BusyMarkDocumentThematicBreak);
    expect(previewBreak, findsOneWidget);
    expect(
      tester.widget<BusyMarkDocumentThematicBreak>(previewBreak).editable,
      isFalse,
    );
    final previewBreakRect = tester.getRect(previewBreak);
    final previewAfterRect = _rightmostTextRect(tester, 'After break.');
    expect(previewBreakRect, editorBreakRect);
    expect(previewAfterRect.left, closeTo(editorAfterRect.left, 0.1));
    expect(previewAfterRect.top, closeTo(editorAfterRect.top, 0.1));
  });

  testWidgets('Editor and Preview share admonition and image presentation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(
            documentViewMode: DocumentViewModePreference.editor,
            automaticSpelling: false,
          )
          .toJson();
    const source = '''
<warning>Shared warning.</warning>

![Shared image](missing.png){ width="320" }
''';
    final root = Directory('test/fixtures/writerside/basic_project').absolute;
    const service = WorkspaceService();
    final workspace = (await tester.runAsync(
      () => service.openPath(root.path),
    ))!;
    final activeBuffer = DocumentBuffer(
      id: 'writerside-rich-blocks-active',
      filePath: workspace.activeFilePath,
      text: source,
      lastSavedText: source,
      dirty: false,
      editorState: const DocumentEditorState(
        mode: DocumentViewModePreference.editor,
      ),
    );
    final preview = service.buildDocumentPreview(workspace, activeBuffer);
    final controller = _MutableWorkspaceController(
      WorkspaceState(
        workspace: workspace,
        preview: preview,
        documentBuffers: [activeBuffer],
        activeBufferId: activeBuffer.id,
      ),
    );
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.defaultRouteNameTestValue = '/workspace';
    addTearDown(() {
      binding.platformDispatcher.defaultRouteNameTestValue = '/';
    });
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
    for (var i = 0; i < 30; i += 1) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find.byType(BusyMarkDocumentAdmonition).evaluate().isNotEmpty &&
          find.byType(MarkdownImageView).evaluate().isNotEmpty) {
        break;
      }
    }
    await tester.pump(BusyMarkMotion.bannerReveal);
    final spellingBanner = find.byType(BusyMarkBanner);
    expect(tester.widget<BusyMarkBanner>(spellingBanner).revealed, isFalse);
    expect(tester.getSize(spellingBanner).height, 0);

    final editorAdmonition = find.byType(BusyMarkDocumentAdmonition);
    final editorImage = find.byType(MarkdownImageView);
    expect(editorAdmonition, findsOneWidget);
    expect(editorImage, findsOneWidget);
    // The utility pane starts closed; hover access must not open it.
    expect(find.byType(BusyMarkWritersideProperties), findsNothing);
    expect(
      find.descendant(
        of: editorAdmonition,
        matching: find.byIcon(BusyMarkGlyphs.warning),
      ),
      findsOneWidget,
    );
    final editorAdmonitionRect = tester.getRect(editorAdmonition);
    final editorImageRect = tester.getRect(editorImage);
    final editorImageWidget = tester.widget<MarkdownImageView>(editorImage);
    expect(editorImageWidget.width, 320);
    expect(editorImageWidget.maxWidth, 320);

    container
        .read(workspaceControllerProvider.notifier)
        .updateActiveEditorMode(DocumentViewModePreference.preview);
    await container
        .read(appSettingsControllerProvider.notifier)
        .setDocumentViewMode(DocumentViewModePreference.preview);
    await tester.pump(const Duration(milliseconds: 100));

    final previewAdmonition = find.byType(BusyMarkDocumentAdmonition);
    final previewImage = find.byType(MarkdownImageView);
    expect(previewAdmonition, findsOneWidget);
    expect(previewImage, findsOneWidget);
    expect(
      find.descendant(
        of: previewAdmonition,
        matching: find.byIcon(BusyMarkGlyphs.warning),
      ),
      findsOneWidget,
    );
    final previewImageWidget = tester.widget<MarkdownImageView>(previewImage);
    expect(previewImageWidget.width, editorImageWidget.width);
    expect(previewImageWidget.maxWidth, editorImageWidget.maxWidth);
    expect(tester.getRect(previewAdmonition), editorAdmonitionRect);
    expect(tester.getRect(previewImage), editorImageRect);
  });

  testWidgets('Preview renders structured formatted and nested quotes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final settingsStore = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(documentViewMode: DocumentViewModePreference.preview)
          .toJson();
    const service = _SearchWorkspaceService('''
> First **bold**.
>
> Second *italic*.
>
> > اقتباس متداخل
''');
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(settingsStore),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue('/tmp/structured-quote.md'),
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
      if (find.byType(BusyMarkDocumentCallout).evaluate().length == 2) {
        break;
      }
    }

    Finder richText(String text) => find.byWidgetPredicate(
      (widget) => widget is RichText && widget.text.toPlainText() == text,
    );

    final shells = find.byType(BusyMarkDocumentCallout);
    final first = richText('First bold.');
    final second = richText('Second italic.');
    final nested = richText('اقتباس متداخل');
    expect(shells, findsNWidgets(2));
    expect(first, findsOneWidget);
    expect(second, findsOneWidget);
    expect(nested, findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains('First bold.') &&
            widget.text.toPlainText().contains('Second italic.'),
      ),
      findsNothing,
    );
    expect(tester.getRect(second).top, greaterThan(tester.getRect(first).top));
    expect(
      _textSpanStyleForText(
        tester.widget<RichText>(first).text as TextSpan,
        'bold',
      )?.fontWeight,
      FontWeight.w700,
    );
    expect(
      _textSpanStyleForText(
        tester.widget<RichText>(second).text as TextSpan,
        'italic',
      )?.fontStyle,
      FontStyle.italic,
    );

    final outerShell = find.ancestor(of: first, matching: shells);
    expect(outerShell, findsOneWidget);
    final nestedShells = find.ancestor(of: nested, matching: shells);
    expect(nestedShells, findsNWidgets(2));
    final outerRect = tester.getRect(outerShell);
    final nestedTextRect = tester.getRect(nested);
    expect(outerRect.contains(nestedTextRect.topLeft), isTrue);
    expect(outerRect.contains(nestedTextRect.bottomRight), isTrue);
    expect(Directionality.of(tester.element(nested)), TextDirection.rtl);
    final quoteIconRects = find
        .byIcon(BusyMarkGlyphs.blockquote)
        .evaluate()
        .map(
          (element) => tester.getRect(
            find.byElementPredicate((candidate) => candidate == element),
          ),
        );
    expect(
      quoteIconRects.any((rect) => rect.left > nestedTextRect.right),
      isTrue,
    );
  });
}
