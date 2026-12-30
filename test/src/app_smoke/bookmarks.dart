part of '../app_smoke_test.dart';

class _ReviewBookmarkStore extends BookmarkStore {
  _ReviewBookmarkStore({required super.file});
  bool failNext = false;
  @override
  Future<void> saveCatalog(File target, Bookmarks next) async {
    if (failNext) {
      failNext = false;
      throw FileSystemException(
        'Simulated bookmark storage failure',
        target.path,
      );
    }
    await super.saveCatalog(target, next);
  }
}

void _registerBookmarks(AppLocalizationsEn l10n) {
  testWidgets(
    'Bookmarks on Home manage lists, select, copy, move and navigate from Search',
    (tester) async {
      final menus = NativeMenuProbe(tester);
      final root = Directory.systemTemp.createTempSync('bookmark-ui-');
      addTearDown(() => root.deleteSync(recursive: true));
      final docs = Directory(p.join(root.path, 'docs'))..createSync();
      const text = '# Welcome\n\n## Start\n\nDestination';
      final file = File(p.join(docs.path, 'guide.md'))..writeAsStringSync(text);
      final store = BookmarkStore(
        file: File(p.join(root.path, 'data', 'bookmarks.json')),
      );
      final target = BookmarkTarget.local(
        BookmarkKind.document,
        file.path,
        owner: docs.path,
      );
      final pos = Bookmark(
        target.withAnchor(
          BookmarkAnchor.capture(text, text.indexOf('Destination') + 4),
        ),
        'Jump to destination',
        description: 'needle',
      );
      final settings = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(
              sidebarVisible: true,
              documentViewMode: DocumentViewModePreference.source,
              recentWorkspaces: [
                RecentResource(
                  path: file.path,
                  kind: 'singleMarkdown',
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
          bookmarkStoreProvider.overrideWithValue(store),
          nextcloudNotesDatabasePathProvider.overrideWith(
            (_) async => p.join(root.path, 'notes', 'notes.sqlite3'),
          ),
        ],
      );
      addTearDown(container.dispose);
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() => store.update((c) => c.add(pos)));
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const BusyMarkApp(),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> menu(Finder row) async {
        await tester.tap(row, buttons: kSecondaryMouseButton);
        await tester.pumpAndSettle();
        expect(menus.isOpen, isTrue);
      }

      Bookmarks? catalog() => container.read(bookmarksProvider).value;
      await menu(find.text('guide.md'));
      await menus.choose(l10n.addBookmark);
      await _pumpUntilCondition(
        tester,
        () => find.byType(BookmarkDetailsDialog).evaluate().isNotEmpty,
      );
      expect(find.text(l10n.bookmarkGeneral), findsOneWidget);
      final addFields = find.descendant(
        of: find.byType(BookmarkDetailsDialog),
        matching: find.byType(EditableText),
      );
      expect(
        tester.widget<EditableText>(addFields.first).focusNode.hasFocus,
        isTrue,
      );
      expect(
        tester.widget<EditableText>(addFields.first).controller.text,
        'guide.md',
      );
      expect(
        tester.widget<EditableText>(addFields.last).controller.text,
        isEmpty,
      );
      await tester.enterText(addFields.first, '  ');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      expect(find.byType(BookmarkDetailsDialog), findsOneWidget);
      await tester.tap(find.text(l10n.cancel).last);
      await tester.pumpAndSettle();
      expect(catalog()!.entries, hasLength(1));
      await menu(find.text('guide.md'));
      await menus.choose(l10n.addBookmark);
      await _pumpUntilCondition(
        tester,
        () => find.byType(BookmarkDetailsDialog).evaluate().isNotEmpty,
      );
      await tester.tap(find.text(l10n.addAction).last);
      await _pumpUntilCondition(tester, () => catalog()?.entries.length == 2);
      await tester.tap(
        find.byKey(const ValueKey('workspace-sidebar-view-menu')),
      );
      await tester.pumpAndSettle();
      await menus.choose(l10n.bookmarks);
      await tester.tap(find.byTooltip(l10n.bookmarkListNew));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(EditableText).last,
        l10n.bookmarkGeneral,
      );
      await tester.pumpAndSettle();
      expect(find.text(l10n.bookmarkNameConflict), findsOneWidget);
      await tester.enterText(find.byType(EditableText).last, 'Review');
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.create).last);
      await _pumpUntilCondition(tester, () => catalog()?.lists.length == 2);
      final header = find.byKey(const ValueKey('bookmark-default'));
      final child = find.byKey(ValueKey('bookmark-${pos.id}'));
      expect(tester.getRect(header).left, tester.getRect(child).left);
      expect(tester.getRect(header).width, tester.getRect(child).width);
      final listIcon = find.descendant(
        of: header,
        matching: find.byIcon(BusyMarkGlyphs.unorderedList),
      );
      final bookmarkIcon = find.descendant(
        of: child,
        matching: find.byIcon(BusyMarkGlyphs.bookmark),
      );
      expect(tester.getCenter(bookmarkIcon).dx, tester.getCenter(listIcon).dx);
      expect(find.byTooltip(l10n.bookmarkDefault), findsOneWidget);
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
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
      await menu(child);
      final rows = (menus.packets.last['entries'] as List).cast<Map>();
      expect(rows.map((row) => row['label']), [
        l10n.bookmarkGoTo,
        l10n.openInFiles,
        '',
        l10n.bookmarkEdit,
        l10n.bookmarkChange,
        l10n.bookmarkCopy,
        '',
        l10n.copyFileName,
        l10n.copyPath,
        '',
        l10n.moveUp,
        l10n.moveDown,
        '',
        l10n.bookmarkRemove,
      ]);
      expect(
        rows[5]['icon'],
        BusyMarkGlyphs.nativeMenuIconName(BusyMarkGlyphs.copy),
      );
      await menus.choose(l10n.copyFileName);
      expect(copied, 'guide.md');
      await menu(find.text('guide.md'));
      await menus.choose(l10n.copyPath);
      expect(copied, file.path);
      await menu(find.text('Review'));
      await menus.choose(l10n.bookmarkSetDefault);
      await _pumpUntilCondition(
        tester,
        () => catalog()!.defaultId == catalog()!.lists.last.id,
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.tap(find.text(pos.name));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      await menu(find.text('guide.md'));
      expect(menus.contains(l10n.bookmarkChange), isFalse);
      expect(menus.contains(l10n.copyPath), isFalse);
      await menus.activate(l10n.bookmarkCopy);
      await menus.choose('Review');
      await _pumpUntilCondition(tester, () => catalog()!.entries.length == 4);
      expect(catalog()!.lists.last.entries, hasLength(2));
      expect(container.read(workspaceControllerProvider).activeBuffer, isNull);
      final first = find.byKey(ValueKey('bookmark-${pos.id}'));
      await tester.drag(
        first,
        tester.getCenter(find.text('Review')) - tester.getCenter(first),
      );
      await _pumpUntilCondition(
        tester,
        () => catalog()!.lists.first.entries.isEmpty,
      );
      await menu(find.byKey(const ValueKey('bookmark-default')));
      await menus.choose(l10n.delete);
      await tester.tap(find.text(l10n.removeAction).last);
      await _pumpUntilCondition(tester, () => catalog()!.lists.length == 1);
      expect(catalog()!.lists.single.id, catalog()!.defaultId);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.tap(first);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.f2);
      await tester.pumpAndSettle();
      final fields = find.descendant(
        of: find.byType(BookmarkDetailsDialog),
        matching: find.byType(EditableText),
      );
      expect(fields, findsNWidgets(2));
      await tester.enterText(fields.first, 'Start here');
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.save).last);
      await _pumpUntilCondition(
        tester,
        () => catalog()!.find(pos.id)?.name == 'Start here',
      );
      expect(catalog()!.find(pos.id)?.name, 'Start here');
      expect(catalog()!.find(pos.id)?.description, 'needle');
      await tester.tap(find.text('Review'));
      await _pumpUntilCondition(tester, () => !catalog()!.lists.last.expanded);
      expect(find.text(pos.name), findsNothing);
      await tester.tap(find.byTooltip(l10n.bookmarkSearch));
      await tester.pumpAndSettle();
      final session = container.read(searchSessionProvider.notifier);
      session.query('needle');
      await session.submit();
      await tester.pumpAndSettle();
      expect(container.read(searchSessionProvider).results, hasLength(2));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _pumpUntilCondition(
        tester,
        () => container.read(documentMatchProvider) != null,
      );
      final state = container.read(workspaceControllerProvider);
      expect(state.workspace?.rootPath, docs.path);
      expect(state.activeBuffer?.filePath, file.path);
      expect(
        container.read(documentMatchProvider)?.start,
        text.indexOf('Destination') + 4,
      );
      expect(state.hasUnsavedChanges, isFalse);
      final gutter = find.descendant(
        of: find.byType(BusyMarkSourceEditor),
        matching: find.byType(BookmarkIndicator),
      );
      await _pumpUntilCondition(tester, () => gutter.evaluate().isNotEmpty);
      expect(gutter, findsOneWidget);
      final button = find.descendant(
        of: gutter,
        matching: find.byType(BusyMarkCompactIconButton),
      );
      expect(
        tester.widget<BusyMarkCompactIconButton>(button).foregroundColor,
        Theme.of(tester.element(button)).colorScheme.primary,
      );
      expect(
        tester.getSize(button),
        const Size(BusyMarkSizes.compactIcon, BusyMarkSizes.sidebarTreeControl),
      );
      final ribbon = find.descendant(
        of: button,
        matching: find.byIcon(BusyMarkGlyphs.bookmarked),
      );
      final glyph = tester.renderObject<RenderBox>(ribbon);
      final painted = MatrixUtils.transformRect(
        glyph.getTransformTo(null),
        Offset.zero & glyph.size,
      );
      // The button padding must not shrink the icon to the gutter slot width.
      expect(painted.height, BusyMarkSizes.iconSm);
      final gutterLeft = tester
          .getTopLeft(find.byType(BusyMarkSourceGutter))
          .dx;
      expect(painted.center.dx, gutterLeft + BusyMarkSizes.compactIcon / 2);
      await tester.tap(gutter);
      await tester.pumpAndSettle();
      expect(menus.isOpen, isFalse);
      expect(find.text(l10n.bookmarkDetails), findsOneWidget);
      final details = find.byType(BusyMarkDialogShell);
      expect(
        find.descendant(
          of: details,
          matching: find.byType(BusyMarkDialogTitleBar),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: details, matching: find.byType(BusyMarkActionRow)),
        findsNothing,
      );
      expect(
        find.descendant(of: details, matching: find.byType(EditableText)),
        findsNothing,
      );
      expect(find.text(l10n.bookmarkCreated), findsOneWidget);
      expect(find.text(l10n.bookmarkUpdated), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: details,
          matching: find.byIcon(BusyMarkGlyphs.downArrow),
        ),
      );
      await tester.pumpAndSettle();
      expect(menus.entries, hasLength(2));
      await menus.choose('2. Review · Start here');
      expect(find.text('needle'), findsOneWidget);
      await tester.tap(find.text(l10n.delete).last);
      await tester.pumpAndSettle();
      expect(find.text(l10n.bookmarkRemove), findsOneWidget);
      expect(find.text('Start here'), findsOneWidget);
      await tester.tap(find.text(l10n.cancel).last);
      await tester.pumpAndSettle();
      expect(catalog()!.find(pos.id), isNotNull);
      final match = container.read(documentMatchProvider)!;
      expect(match.exactCaret, isTrue);
      await _pumpUntilCondition(
        tester,
        () =>
            _searchSourceController(tester).fullSelection ==
            TextSelection.collapsed(offset: match.start),
      );
      final tab = find.byKey(const ValueKey('editor-tab-strip'));
      final tabIndicator = find.descendant(
        of: tab,
        matching: find.byType(BookmarkIndicator),
      );
      await _pumpUntilCondition(
        tester,
        () => tabIndicator.evaluate().isNotEmpty,
      );
      expect(tabIndicator, findsOneWidget);
      final controller = container.read(workspaceControllerProvider.notifier);
      Future<void> line(int n) async {
        await _pumpUntilCondition(
          tester,
          () => container.read(editorBookmarkMarkers)?.byLine(n) != null,
        );
        expect(gutter, findsOneWidget);
      }

      await line(5);
      controller.updateActiveText('Intro\n$text');
      await line(6);
      expect(container.read(editorBookmarkMarkers)?.byLine(5), isNull);
      // Flutter retains snapshots and editor state across hot reload. Only
      // the presentation objects should be regenerated, using the live text.
      final previousMarkers = container.read(editorBookmarkMarkers)!;
      final previousCatalog = catalog()!;
      final dirty = container.read(workspaceControllerProvider).activeBuffer!;
      final reassembling = tester.binding.reassembleApplication();
      // The binding waits for the frame following the warm-up frame.
      await tester.pumpAndSettle();
      await reassembling;
      await _pumpUntilCondition(tester, () {
        final markers = container.read(editorBookmarkMarkers);
        return markers != null && !identical(markers, previousMarkers);
      });
      expect(catalog(), same(previousCatalog));
      final restored = container
          .read(workspaceControllerProvider)
          .activeBuffer!;
      expect(restored.opening, same(dirty.opening));
      expect(restored.text, dirty.text);
      expect(restored.revision, dirty.revision);
      expect(
        container.read(workspaceControllerProvider).hasUnsavedChanges,
        isTrue,
      );
      expect(container.read(editorBookmarkMarkers)!.positionsByLine, {
        6: {match.start + 'Intro\n'.length},
      });
      await line(6);
      expect(controller.undoActiveBuffer(), isTrue);
      await line(5);
      expect(controller.redoActiveBuffer(), isTrue);
      await line(6);
      controller.updateActiveText('unrelated');
      await _pumpUntilCondition(tester, () => gutter.evaluate().isEmpty);
      expect(controller.undoActiveBuffer(), isTrue);
      await line(6);
      expect(controller.undoActiveBuffer(), isTrue);
      await line(5);

      Future<void> mode(DocumentViewModePreference value) async {
        controller.updateActiveEditorMode(value);
        await container
            .read(appSettingsControllerProvider.notifier)
            .setDocumentViewMode(value);
        await tester.pumpAndSettle();
      }

      await mode(DocumentViewModePreference.editor);
      final rich = find.descendant(
        of: find.byType(BusyMarkWysiwygEditor),
        matching: find.byType(BookmarkIndicator),
      );
      await _pumpUntilCondition(tester, () => rich.evaluate().isNotEmpty);
      expect(rich, findsOneWidget);
      void reveal(int offset) => container
          .read(documentMatchProvider.notifier)
          .navigate(
            container.read(workspaceControllerProvider).activeBuffer!,
            offset,
            offset,
            match.digest,
            exactCaret: true,
          );
      reveal(match.start);
      await _pumpUntilCondition(
        tester,
        () => tester
            .widgetList<EditableText>(find.byType(EditableText))
            .any(
              (w) =>
                  w.controller.text == 'Destination' &&
                  w.controller.selection ==
                      const TextSelection.collapsed(offset: 4),
            ),
      );
      // The offset inside the heading prefix exists only in Source.
      final insideSyntax = text.indexOf('##') + 1;
      reveal(insideSyntax);
      await _pumpUntilCondition(
        tester,
        () =>
            find.byType(BusyMarkSourceEditor).evaluate().isNotEmpty &&
            _searchSourceController(tester).fullSelection ==
                TextSelection.collapsed(offset: insideSyntax),
      );
      await mode(DocumentViewModePreference.split);
      await line(5);
      await mode(DocumentViewModePreference.source);
      await menu(gutter);
      await menus.activate('2. Review · Start here');
      await menus.choose(l10n.bookmarkRemove);
      await tester.tap(find.text(l10n.removeAction).last);
      await _pumpUntilCondition(tester, () => catalog()!.find(pos.id) == null);
      await line(5);
      await menu(gutter);
      await menus.choose(l10n.bookmarkEdit);
      await tester.pumpAndSettle();
      expect(find.text(l10n.bookmarkEdit), findsOneWidget);
      await tester.enterText(fields.first, 'Edited in gutter');
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.save).last);
      await _pumpUntilCondition(
        tester,
        () => catalog()!.entries.any((b) => b.name == 'Edited in gutter'),
      );
      expect(file.readAsStringSync(), text);
      expect(
        container.read(workspaceControllerProvider).hasUnsavedChanges,
        isFalse,
      );

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );
  testWidgets(
    'Bookmarks from tabs, Files, Outline, editor and TOC retain their reviewed destination',
    (tester) async {
      final menus = NativeMenuProbe(tester);
      final root = Directory.systemTemp.createTempSync('bm-surface-');
      addTearDown(() => root.deleteSync(recursive: true));
      final project = Directory('test/fixtures/writerside/toc_ui').absolute;
      final store = _ReviewBookmarkStore(
        file: File(p.join(root.path, 'data', 'bookmarks.json')),
      );
      final review = BookmarkList('Review');
      final custom = BookmarkList('General');
      await tester.runAsync(
        () => store.update(
          (c) => c.localized('Général').addList(custom).addList(review),
        ),
      );
      final settings = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(
              autoSave: false,
              sidebarVisible: true,
              documentViewMode: DocumentViewModePreference.source,
            )
            .toJson();
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          startupPathProvider.overrideWithValue(project.path),
          localSettingsStoreProvider.overrideWithValue(settings),
          bookmarkStoreProvider.overrideWithValue(store),
          nextcloudNotesDatabasePathProvider.overrideWith(
            (_) async => p.join(root.path, 'notes', 'notes.sqlite3'),
          ),
        ],
      );
      addTearDown(container.dispose);
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const BusyMarkApp(),
        ),
      );
      WorkspaceState state() => container.read(workspaceControllerProvider);
      Bookmarks catalog() => container.read(bookmarksProvider).requireValue;
      final dialog = find.byType(BookmarkDetailsDialog);
      final fields = find.descendant(
        of: dialog,
        matching: find.byType(EditableText),
      );
      Future<void> wait(Finder target) => _pumpUntilCondition(
        tester,
        () => target.evaluate().isNotEmpty,
        diagnostics: () => tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => t.data)
            .join(', '),
      );
      Future<void> sidebar(String name) async {
        await tester.tap(
          find.byKey(const ValueKey('workspace-sidebar-view-menu')),
        );
        await tester.pumpAndSettle();
        await menus.choose(name);
        await tester.pumpAndSettle();
      }

      Future<void> add(Finder row) async {
        await tester.tap(row, buttons: kSecondaryMouseButton);
        await tester.pumpAndSettle();
        await menus.choose(l10n.addBookmark);
        await wait(dialog);
        expect(
          tester.widget<EditableText>(fields.first).controller.text,
          isNotEmpty,
        );
      }

      Future<void> confirm(int expected) async {
        await tester.tap(find.text(l10n.addAction).last);
        await _pumpUntilCondition(
          tester,
          () => catalog().entries.length == expected,
        );
      }

      Future<void> enterDescription(String text) async {
        final field = tester.widget<EditableText>(fields.last);
        expect(field.minLines, greaterThan(1));
        expect(field.keyboardType, TextInputType.multiline);
        expect(field.textInputAction, TextInputAction.newline);
        await tester.tap(fields.last);
        await tester.pump();
        expect(field.focusNode.hasFocus, isTrue);
        await tester.enterText(fields.last, text.split('\n').first);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.testTextInput.receiveAction(TextInputAction.newline);
        await tester.pumpAndSettle();
        expect(dialog, findsOneWidget);
        expect(field.focusNode.hasFocus, isTrue);
        await tester.enterText(fields.last, text);
        await tester.pumpAndSettle();
      }

      await wait(find.byType(BusyMarkSourceEditor));
      expect(state().activeBuffer?.filePath, endsWith('home.md'));
      final tab = find.byKey(const ValueKey('editor-tab-strip'));
      final tabName = find.descendant(
        of: tab,
        matching: find.textContaining('home.md'),
      );
      await add(tabName);
      expect(
        tester.widget<EditableText>(fields.first).controller.text,
        contains('Welcome'),
      );
      final combo = find.byType(BusyMarkComboRow<String>);
      final selector = tester.widget<BusyMarkComboRow<String>>(combo);
      expect(selector.labelFor('default'), 'BusyMark · General');
      expect(selector.labelFor(custom.id), 'General');
      expect(
        tester.widget<BusyMarkComboRow<String>>(combo).selected,
        'default',
      );
      tester.widget<BusyMarkComboRow<String>>(combo).onSelected(review.id);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.cancel).last);
      await tester.pumpAndSettle();
      expect(catalog().lastUsedId, 'default');
      expect(catalog().entries, isEmpty);
      await add(tabName);
      tester.widget<BusyMarkComboRow<String>>(combo).onSelected(review.id);
      await tester.pumpAndSettle();
      store.failNext = true;
      await tester.tap(find.text(l10n.addAction).last);
      await wait(find.text(l10n.bookmarkFailure));
      expect(find.text(l10n.bookmarkAdded), findsNothing);
      expect(catalog().lastUsedId, 'default');
      expect(catalog().entries, isEmpty);
      await add(tabName);
      expect(
        tester.widget<BusyMarkComboRow<String>>(combo).selected,
        'default',
      );
      tester.widget<BusyMarkComboRow<String>>(combo).onSelected(review.id);
      await tester.pumpAndSettle();
      await confirm(1);
      expect(catalog().lastUsedId, review.id);
      expect(catalog().defaultId, 'default');
      await wait(
        find.descendant(of: tab, matching: find.byType(BookmarkIndicator)),
      );
      await sidebar(l10n.files);
      final file = find.widgetWithText(BusyMarkSidebarTreeRow, 'home.md');
      await wait(file);
      await wait(
        find.descendant(of: file, matching: find.byType(BookmarkIndicator)),
      );
      await add(find.descendant(of: file, matching: find.text('home.md')));
      expect(menus.contains(l10n.copyFileName), isTrue);
      expect(menus.contains(l10n.copyName), isFalse);
      expect(
        tester.widget<BusyMarkComboRow<String>>(combo).selected,
        review.id,
      );
      await confirm(2);
      await sidebar(l10n.toc);
      final tocMarker = find.descendant(
        of: find.byType(BusyMarkSidebarTreeRow),
        matching: find.byType(BookmarkIndicator),
      );
      await wait(tocMarker);
      expect(tocMarker, findsOneWidget);
      await add(
        find.ancestor(
          of: tocMarker,
          matching: find.byType(BusyMarkSidebarTreeRow),
        ),
      );
      await confirm(3);
      await sidebar(l10n.outline);
      final heading = find.byKey(
        const ValueKey('workspace-sidebar-outline-row-0'),
      );
      await wait(heading);
      await add(heading);
      expect(
        tester.widget<EditableText>(fields.first).controller.text,
        contains('Welcome'),
      );
      await confirm(4);
      await wait(
        find.descendant(of: heading, matching: find.byType(BookmarkIndicator)),
      );
      final buffer = state().activeBuffer!;
      final source = find.byType(BusyMarkSourceEditor);
      final marks = find.descendant(
        of: source,
        matching: find.byType(BookmarkIndicator),
      );
      await wait(marks);
      await tester.tap(source);
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      final commands = container.read(busyMarkCommandRegistryProvider);
      await commands.execute(BusyMarkCommandIds.bookmarkPosition);
      await wait(dialog);
      expect(
        tester.widget<EditableText>(fields.first).controller.text,
        contains('Line 1'),
      );
      await confirm(5);
      expect(catalog().entries.last.target.anchor?.line, 1);
      await wait(marks);
      expect(marks, findsOneWidget);
      await add(tabName);
      final controller = container.read(workspaceControllerProvider.notifier);
      controller.updateActiveText('Before\n\n${buffer.text}');
      await tester.tap(find.text(l10n.addAction).last);
      await _pumpUntilCondition(
        tester,
        () => find.text(l10n.bookmarkFailure).evaluate().isNotEmpty,
      );
      expect(catalog().entries, hasLength(5));
      expect(catalog().lastUsedId, review.id);
      await _pumpUntilCondition(
        tester,
        () => container.read(editorBookmarkMarkers)?.byLine(3) != null,
      );
      expect(controller.undoActiveBuffer(), isTrue);
      await _pumpUntilCondition(
        tester,
        () => container.read(editorBookmarkMarkers)?.byLine(1) != null,
      );
      await sidebar(l10n.bookmarks);
      await tester.tap(find.byTooltip(l10n.bookmarkListNew));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(catalog().lists, hasLength(3));
      final actions = find.descendant(
        of: find.byType(BookmarksPanel),
        matching: find.byTooltip(l10n.actions),
      );
      await tester.tap(actions.first);
      await tester.pumpAndSettle();
      await menus.choose(l10n.addBookmark);
      await wait(find.text(l10n.bookmarkTarget));
      await tester.tap(find.text(l10n.bookmarkTarget));
      await tester.pumpAndSettle();
      await menus.activate(l10n.searchCurrentWorkspace);
      await tester.pumpAndSettle();
      final choice = find.widgetWithText(
        BusyMarkSidebarRecordRow<void>,
        p.basename(project.path),
      );
      await wait(choice);
      await tester.tap(choice);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.choose).last);
      await wait(dialog);
      expect(
        tester.widget<BusyMarkComboRow<String>>(combo).selected,
        review.id,
      );
      const description = 'Review the module\n\nCheck the heading';
      await enterDescription(description);
      await confirm(6);
      expect(catalog().entries.last.target.kind, BookmarkKind.module);
      final module = catalog().entries.last;
      expect(module.description, description);
      await wait(
        find.descendant(
          of: find.byKey(const ValueKey('workspace-sidebar-primary-row')),
          matching: find.byType(BookmarkIndicator),
        ),
      );
      final row = find.byKey(ValueKey('bookmark-${module.id}'));
      await tester.ensureVisible(row);
      await tester.tap(row, buttons: kSecondaryMouseButton);
      await tester.pumpAndSettle();
      await menus.choose(l10n.bookmarkChange);
      await wait(find.text(l10n.bookmarkTarget));
      expect(
        find.descendant(
          of: find.byType(BusyMarkModalEditorScaffold),
          matching: find.byType(EditableText),
        ),
        findsNothing,
      );
      await tester.tap(find.text(l10n.bookmarkTarget));
      await tester.pumpAndSettle();
      await menus.activate(l10n.searchHeadingsCategory);
      await tester.pumpAndSettle();
      final destination = find.descendant(
        of: find.byType(BusyMarkModalEditorScaffold),
        matching: find.byType(BusyMarkSidebarRecordRow<void>),
      );
      await wait(destination.first);
      await tester.tap(destination.first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.save).last);
      await _pumpUntilCondition(
        tester,
        () => catalog().find(module.id)?.target.anchor?.headingText != null,
      );
      expect(catalog().find(module.id)?.name, module.name);
      expect(catalog().find(module.id)?.target.path, buffer.filePath);
      expect(catalog().listContaining(module.id)?.id, review.id);
      // Open the details via a destination and edit the selected record.
      await wait(marks);
      await tester.tap(marks.first);
      await wait(find.text(l10n.bookmarkDetails));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(BusyMarkDialogShell),
          matching: find.byIcon(BusyMarkGlyphs.downArrow),
        ),
      );
      await tester.pumpAndSettle();
      await menus.choose(
        menus.entries
            .map((e) => e['label'] as String)
            .singleWhere((label) => label.endsWith(' · ${module.name}')),
      );
      await tester.tap(find.text(l10n.editAction).last);
      await tester.pump();
      expect(dialog, findsNothing);
      await wait(dialog);
      expect(
        find.byType(BusyMarkDialogShell, skipOffstage: false),
        findsNothing,
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(fields.last).controller.text,
        description,
      );
      expect(
        tester.widget<BusyMarkComboRow<String>>(combo).selected,
        review.id,
      );
      tester.widget<BusyMarkComboRow<String>>(combo).onSelected(custom.id);
      await tester.enterText(fields.first, 'New title');
      const revised = 'In another list\nSecond line';
      await enterDescription(revised);
      await tester.tap(find.text(l10n.save).last);
      await _pumpUntilCondition(
        tester,
        () => catalog().listContaining(module.id)?.id == custom.id,
      );
      expect(catalog().find(module.id)?.name, 'New title');
      expect(catalog().find(module.id)?.description, revised);
      final saved = await tester.runAsync(store.read);
      expect(saved!.find(module.id)?.description, revised);
      expect(catalog().lastUsedId, review.id);
      expect(catalog().defaultId, 'default');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );
}
