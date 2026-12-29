part of '../app_smoke_test.dart';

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
          BookmarkAnchor.capture(text, text.indexOf('Destination')),
        ),
        'Jump to destination',
        mnemonic: 'A',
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
      await _pumpUntilCondition(tester, () => catalog()?.entries.length == 2);
      await tester.tap(
        find.byKey(const ValueKey('workspace-sidebar-view-menu')),
      );
      await tester.pumpAndSettle();
      await menus.choose(l10n.bookmarks);
      await tester.tap(find.byTooltip(l10n.bookmarkListNew));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).last, 'Review');
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.create).last);
      await _pumpUntilCondition(tester, () => catalog()?.lists.length == 2);
      await menu(find.text('Review'));
      await menus.choose(l10n.bookmarkSetDefault);
      await _pumpUntilCondition(
        tester,
        () => catalog()!.defaultId == catalog()!.lists.last.id,
      );
      await tester.tap(find.text(pos.name));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      await menu(find.text('guide.md'));
      expect(menus.contains(l10n.bookmarkLocate), isFalse);
      await menus.activate(l10n.bookmarkCopy);
      await menus.choose('Review');
      await _pumpUntilCondition(tester, () => catalog()!.entries.length == 4);
      expect(
        catalog()!.lists.last.entries.every((b) => b.mnemonic.isEmpty),
        isTrue,
      );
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
      await tester.tap(first);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.f2);
      await tester.pumpAndSettle();
      final fields = find.descendant(
        of: find.byType(BookmarkDetailsDialog),
        matching: find.byType(EditableText),
      );
      expect(fields, findsNWidgets(3));
      await tester.enterText(fields.first, 'Start here');
      await tester.enterText(fields.last, 'z');
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.save).last);
      await _pumpUntilCondition(
        tester,
        () => catalog()!.find(pos.id)?.mnemonic == 'Z',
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
        text.indexOf('Destination'),
      );
      expect(state.hasUnsavedChanges, isFalse);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );
}
