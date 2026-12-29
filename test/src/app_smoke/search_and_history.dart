part of '../app_smoke_test.dart';

void _registerSearchAndHistory(AppLocalizationsEn l10n) {
  for (final mode in [
    DocumentViewModePreference.source,
    DocumentViewModePreference.split,
  ]) {
    for (final count in [81, 3000]) {
      testWidgets(
        'shared Find/Replace navigates $count matches in ${mode.name}',
        (tester) async {
          tester.view.physicalSize = const Size(1440, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final original =
              '# Group\n${List.generate(count, (i) => 'cat $i\n').join()}';
          final harness = await _pumpSearchRegression(tester, {
            'a.md': original,
          }, mode: mode);
          final container = harness.container;
          final session = container.read(searchSessionProvider.notifier);
          session.open(category: SearchCategory.file);
          session.query('cat');
          await _waitForSearchCondition(
            tester,
            () =>
                _searchSourceController(tester).searchResult.totalMatchCount ==
                count,
          );
          final source = _searchSourceController(tester);
          final editor = tester.widget<BusyMarkSourceEditor>(
            find.byType(BusyMarkSourceEditor),
          );
          expect(editor.searchSnapshot, isNotNull);
          expect(container.read(searchSessionProvider).results, hasLength(80));
          expect(source.searchResult.currentMatchIndex, isNull);

          Future<void> expectIndex(int index, String text) async {
            final expected = RegExp('cat').allMatches(text).elementAt(index);
            await _waitForSearchCondition(
              tester,
              () =>
                  source.searchResult.currentMatchIndex == index &&
                  source.fullSelection ==
                      TextSelection(
                        baseOffset: expected.start,
                        extentOffset: expected.end,
                      ),
            );
            final state = container.read(searchSessionProvider);
            expect(source.fullText, text);
            expect(state.results.length, lessThanOrEqualTo(80));
            expect(state.documentCurrentMatchIndex, index);
            final selected = state.results[state.selected] as TextSearchResult;
            expect(selected.match.startOffset, expected.start);
            expect(selected.match.endOffset, expected.end);
            final row = find.byKey(ValueKey(selected.identity));
            await _waitForSearchCondition(
              tester,
              () =>
                  row.evaluate().isNotEmpty &&
                  tester
                      .getRect(row)
                      .overlaps(
                        tester.getRect(
                          find.byKey(const ValueKey('sidebar-search-results')),
                        ),
                      ),
            );
            expect(
              tester.widget<BusyMarkSidebarRecordRow>(row).selected,
              isTrue,
            );
          }

          Future<void> choose(int index) async {
            final match = RegExp(
              'cat',
            ).allMatches(source.fullText).elementAt(index);
            final editorState = tester.state<BusyMarkSourceEditorState>(
              find.byType(BusyMarkSourceEditor),
            );
            editorState.scrollToSearchRange(
              line:
                  '\n'
                      .allMatches(source.fullText.substring(0, match.start))
                      .length +
                  1,
              startOffset: match.start,
              endOffset: match.end,
            );
            await expectIndex(index, source.fullText);
          }

          // Starting from no selection, Previous must find the actual last match
          // inside folded content, rather than the last loaded sidebar row.
          await tester.tap(
            find.byTooltip(l10n.collapseKind(l10n.foldKindSection)).first,
          );
          await tester.pump();
          expect(source.document.hiddenRanges.ranges, isNotEmpty);
          await tester.tap(find.byTooltip(l10n.sourceSearchPreviousMatch));
          await expectIndex(count - 1, original);
          expect(source.searchResult.currentMatch!.hidden, isFalse);
          await tester.pumpAndSettle();
          final sourceField = tester.widget<TextField>(
            find.byWidgetPredicate(
              (w) => w is TextField && identical(w.controller, source),
            ),
          );
          expect(sourceField.scrollController!.offset, greaterThan(0));
          await tester.tap(find.byTooltip(l10n.sourceSearchNextMatch));
          await expectIndex(0, original);
          await choose(79);
          await tester.tap(find.byTooltip(l10n.sourceSearchNextMatch));
          await expectIndex(80, original);
          await tester.tap(find.byTooltip(l10n.sourceSearchPreviousMatch));
          await expectIndex(79, original);
          await tester.tap(find.byTooltip(l10n.sourceSearchNextMatch));
          await expectIndex(80, original);
          await tester.tap(find.byTooltip(l10n.sourceSearchNextMatch));
          await expectIndex(count == 81 ? 0 : 81, original);

          if (mode == DocumentViewModePreference.split && count == 3000) {
            tester.view.physicalSize = const Size(1100, 900);
            await tester.pumpAndSettle();
          }
          final replaceIndex = count == 81 ? 80 : 2500;
          await choose(replaceIndex);
          final occurrence = RegExp(
            'cat',
          ).allMatches(original).elementAt(replaceIndex);
          final modified = original.replaceRange(
            occurrence.start,
            occurrence.end,
            'wolf',
          );
          await tester.enterText(
            find.byKey(const ValueKey('source-search-replacement')),
            'wolf',
          );
          await tester.pump();
          await tester.tap(find.byTooltip(l10n.sourceSearchReplaceAndFindNext));
          await _waitForSearchCondition(
            tester,
            () =>
                container.read(workspaceControllerProvider).activeText ==
                modified,
          );
          await expectIndex(count == 81 ? 0 : replaceIndex, modified);
          expect(source.searchResult.totalMatchCount, count - 1);
          expect(RegExp('wolf').allMatches(source.fullText), hasLength(1));
          await tester.pumpAndSettle();
          final editable = tester
              .state<EditableTextState>(
                find.descendant(
                  of: find.byWidgetPredicate(
                    (w) => w is TextField && identical(w.controller, source),
                  ),
                  matching: find.byType(EditableText),
                ),
              )
              .renderEditable;
          final caret = editable.getLocalRectForCaret(
            TextPosition(offset: source.selection.extentOffset),
          );
          expect(caret.top, greaterThanOrEqualTo(0));
          expect(caret.bottom, lessThanOrEqualTo(editable.size.height));
          if (mode == DocumentViewModePreference.split && count == 3000) {
            expect(
              editable.localToGlobal(caret.topLeft).dy,
              greaterThan(
                tester
                    .getRect(
                      find.byKey(const ValueKey('source-search-replacement')),
                    )
                    .bottom,
              ),
              reason: 'The selected match must clear the floating controls.',
            );
          }
          await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
          await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
          await _waitForSearchCondition(
            tester,
            () =>
                source.fullText == original &&
                source.searchResult.totalMatchCount == count,
          );
          await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
          await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
          await _waitForSearchCondition(
            tester,
            () =>
                source.fullText == modified &&
                source.searchResult.totalMatchCount == count - 1,
          );
          expect(RegExp('wolf').allMatches(source.fullText), hasLength(1));
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 1));
        },
      );
    }
  }

  for (final mode in [
    DocumentViewModePreference.source,
    DocumentViewModePreference.split,
  ]) {
    for (final scenario in [
      'separated',
      'double',
      'refresh',
      'query',
      'clear',
      'category',
      'document',
      'undo/redo',
      'caret',
    ]) {
      testWidgets('shared replacement refresh $scenario in ${mode.name}', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final original = 'cat\n${'gap\n' * 200}cat\n${'tail\n' * 200}cat\n';
        final modified = original.replaceRange(0, 3, 'wolf');
        final harness = await _pumpSearchRegression(tester, {
          'a.md': original,
          'b.md': 'other cat buffer\n',
        }, mode: mode);
        final container = harness.container;
        final session = container.read(searchSessionProvider.notifier);
        final workspace = container.read(workspaceControllerProvider.notifier);
        session.open(category: SearchCategory.file);
        session.query('cat');
        await _waitForSearchCondition(
          tester,
          () =>
              _searchSourceController(tester).searchResult.totalMatchCount == 3,
        );
        var source = _searchSourceController(tester);
        expect(
          tester
              .widget<BusyMarkSourceEditor>(find.byType(BusyMarkSourceEditor))
              .searchSnapshot,
          isNotNull,
        );
        await tester.tap(find.byTooltip(l10n.sourceSearchNextMatch));
        await _waitForSearchCondition(
          tester,
          () =>
              source.searchResult.currentMatchIndex == 0 &&
              source.fullSelection.extentOffset == 3,
        );
        await tester.enterText(
          find.byKey(const ValueKey('source-search-replacement')),
          'wolf',
        );
        await tester.pump();
        await tester.tap(find.byTooltip(l10n.sourceSearchReplaceAndFindNext));
        if (scenario == 'double') {
          await tester.tap(find.byTooltip(l10n.sourceSearchReplaceAndFindNext));
        }
        // Stop after mutation, while the replacement's async refresh is pending.
        await _waitForSearchCondition(
          tester,
          () =>
              container.read(workspaceControllerProvider).activeText ==
              modified,
        );
        expect(container.read(searchSessionProvider).searching, isTrue);
        Future<void> undoRedoKey({bool redo = false}) async {
          await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
          if (redo) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
          if (redo) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        }

        switch (scenario) {
          case 'query':
            for (var i = 0; i < 12; i++) {
              session.query('missing-$i');
            }
            session.query('cat');
          case 'clear':
            session.query('');
            session.query('cat');
          case 'category':
            session.open(category: SearchCategory.workspace);
            session.query('cat');
            session.open(category: SearchCategory.file);
          case 'document':
            await workspace.openActiveFile(
              '${_SearchRegressionService.root}/b.md',
            );
          case 'undo/redo':
            await undoRedoKey();
            expect(
              container.read(workspaceControllerProvider).activeText,
              original,
            );
            await undoRedoKey(redo: true);
          case 'caret':
            source.fullSelection = const TextSelection.collapsed(offset: 7);
          case 'refresh':
            await tester.runAsync(() => session.submit());
            expect(
              container.read(searchSessionProvider).appliedSourceNavigation,
              isNonZero,
            );
            session.refresh(container.read(workspaceControllerProvider));
        }
        await tester.pump();
        source = _searchSourceController(tester);
        final selectionAfterAction = source.fullSelection;
        await _waitForSearchCondition(
          tester,
          () => !container.read(searchSessionProvider).searching,
        );
        if (scenario == 'separated' ||
            scenario == 'double' ||
            scenario == 'refresh') {
          final next = modified.indexOf('cat');
          await _waitForSearchCondition(
            tester,
            () =>
                source.fullSelection ==
                TextSelection(baseOffset: next, extentOffset: next + 3),
          );
          final state = container.read(searchSessionProvider);
          expect(state.documentMatchCount, 2);
          expect(state.documentCurrentMatchIndex, 0);
          expect(
            (state.results[state.selected] as TextSearchResult)
                .match
                .startOffset,
            next,
          );
          await tester.pumpAndSettle();
          final field = find.byWidgetPredicate(
            (w) => w is TextField && identical(w.controller, source),
          );
          final editable = tester
              .state<EditableTextState>(
                find.descendant(of: field, matching: find.byType(EditableText)),
              )
              .renderEditable;
          final caret = editable.getLocalRectForCaret(
            TextPosition(offset: source.selection.extentOffset),
          );
          expect(
            tester.widget<TextField>(field).scrollController!.offset,
            greaterThan(0),
          );
          expect(caret.top, greaterThanOrEqualTo(0));
          expect(caret.bottom, lessThanOrEqualTo(editable.size.height));
        } else {
          await tester.pump(const Duration(milliseconds: 700));
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)),
          );
          await tester.pumpAndSettle();
          expect(source.fullSelection, selectionAfterAction);
          expect(
            container.read(searchSessionProvider).appliedSourceNavigation,
            0,
          );
        }
        expect(
          source.fullText,
          scenario == 'document' ? 'other cat buffer\n' : modified,
        );
        expect(
          RegExp('wolf').allMatches(source.fullText).length,
          scenario == 'document' ? 0 : 1,
        );
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }

  testWidgets('Welcome and Recent search use the same mixed chronology', (
    tester,
  ) async {
    final settings = _MemorySettingsStore()
      ..value = AppSettings.defaults()
          .copyWith(
            reopenPreviousWorkspaceOnStartup: false,
            recentWorkspaces: [
              RecentResource(
                path: '/old.md',
                kind: 'markdown',
                document: true,
                title: 'Oldest entry',
                lastOpenedAt: DateTime.utc(2026, 1, 1),
              ),
              RecentResource(
                path: '/new-folder',
                kind: 'markdownFolder',
                title: 'Newest entry',
                lastOpenedAt: DateTime.utc(2026, 1, 3),
              ),
              RecentResource(
                path: '',
                kind: 'nextcloudNote',
                document: true,
                accountId: 'account-a',
                localId: 'offline-id',
                title: 'Middle entry',
                lastOpenedAt: DateTime.utc(2026, 1, 2),
              ),
            ],
          )
          .toJson();
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        startupPathProvider.overrideWithValue(null),
        localSettingsStoreProvider.overrideWithValue(settings),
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
    void expectChronologicalRows() {
      final newest = tester.getTopLeft(find.text('Newest entry')).dy;
      final middle = tester.getTopLeft(find.text('Middle entry')).dy;
      final oldest = tester.getTopLeft(find.text('Oldest entry')).dy;
      expect(newest, lessThan(middle));
      expect(middle, lessThan(oldest));
    }

    expectChronologicalRows();
    final search = container.read(searchSessionProvider.notifier);
    search.open(category: SearchCategory.recent);
    search.query('entry');
    await _waitForSearchCondition(
      tester,
      () => !container.read(searchSessionProvider).searching,
    );
    await tester.pumpAndSettle();
    expect(
      container
          .read(searchSessionProvider)
          .results
          .whereType<RecentSearchResult>()
          .map((r) => r.resource.title),
      ['Newest entry', 'Middle entry', 'Oldest entry'],
    );
    expectChronologicalRows();
    search.close();
    await tester.pumpAndSettle();
    expectChronologicalRows();
  });

  for (final (mode, existing) in [
    (DocumentViewModePreference.editor, false),
    (DocumentViewModePreference.preview, false),
    (DocumentViewModePreference.preview, true),
  ]) {
    for (final change in ['initialization', 'edit', 'navigation']) {
      testWidgets(
        'deleted History recovery in ${mode.name} (existing: $existing) tolerates only initialization: $change',
        (tester) async {
          final root = Directory.systemTemp.createTempSync(
            'busymark-history-initialization-',
          );
          addTearDown(() => root.deleteSync(recursive: true));
          final anchor = File(p.join(root.path, 'anchor.md'))
            ..writeAsStringSync('# Anchor\n');
          final missing = File(p.join(root.path, 'deleted.md'));
          final store = _PendingHistoryRestoreStore();
          const recovered = '# Recovered\n\nDeleted source.\n';
          final format = decodeUtf8Document(utf8.encode(recovered)).format;
          final destinationSource = decodeUtf8Document(format.encode('')).text;
          final capture = await store.capture(
            LocalHistoryCaptureRequest(
              path: missing.path,
              displayName: 'deleted.md',
              source: recovered,
              format: format,
              capturedAt: DateTime.now().toUtc(),
              reason: LocalHistoryCaptureReason.beforeDelete,
            ),
            const LocalHistoryPolicy(),
          );
          await store.markDeleted(missing.path, recursive: false);
          final document = (await store.load()).documents.single;
          final revision = (await store.readRevision(capture.revision!.id))!;
          final settings = _MemorySettingsStore()
            ..value = AppSettings.defaults()
                .copyWith(
                  autoSave: false,
                  automaticSpelling: false,
                  documentViewMode: mode,
                )
                .toJson();
          final container = workspaceTestContainer(
            overrides: [
              ..._smokeAccentOverrides,
              workspaceFileMonitorProvider.overrideWith(
                (ref) => _SearchTestFileMonitor(),
              ),
              localSettingsStoreProvider.overrideWithValue(settings),
              localHistoryStoreProvider.overrideWithValue(store),
              startupPathProvider.overrideWithValue(root.path),
            ],
          );
          addTearDown(container.dispose);
          addTearDown(() {
            if (!store.release.isCompleted) store.release.complete();
          });
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: const BusyMarkApp(),
            ),
          );
          await _waitForSearchCondition(
            tester,
            () =>
                container
                    .read(workspaceControllerProvider)
                    .activeBuffer
                    ?.filePath ==
                anchor.path,
            attempts: 3000,
          );
          final controller = container.read(
            workspaceControllerProvider.notifier,
          );
          container.read(localHistoryOpenRequestProvider.notifier).request();
          await tester.pumpAndSettle();
          final history = container.read(
            localHistoryControllerProvider.notifier,
          );
          history.inspectRetainedDocument(document.id);
          await tester.runAsync(
            () => history.selectRevision(revision.summary.id),
          );
          await tester.pump();
          if (existing) missing.writeAsBytesSync(format.encode(''));
          final restoring = controller.restoreMissingLocalHistoryRevision(
            document: document,
            revision: revision,
            destinationPath: missing.path,
            overwriteExisting: existing,
          );
          bool? restored;
          unawaited(restoring.then((value) => restored = value));
          await _waitForSearchCondition(
            tester,
            () => store.started.isCompleted || restored != null,
            attempts: 3000,
          );
          expect(
            store.started.isCompleted,
            isTrue,
            reason:
                'Recovery must reach protective capture before simulating navigation (returned $restored).',
          );
          final before = container
              .read(workspaceControllerProvider)
              .activeBuffer!;
          expect(before.filePath, missing.path);
          expect(before.text, destinationSource);
          final expected = existing ? mode : DocumentViewModePreference.editor;
          expect(before.editorState.mode, expected);
          expect(
            container.read(appSettingsControllerProvider).documentViewMode,
            mode,
          );
          // Mount the actual destination editor while the protective capture is
          // suspended. Its session report must not masquerade as a source edit.
          await tester.pumpAndSettle();
          final initialized = container
              .read(workspaceControllerProvider)
              .activeBuffer!;
          expect(initialized.text, before.text);
          expect(initialized.revision, before.revision);
          if (expected == DocumentViewModePreference.editor) {
            expect(find.byType(BusyMarkWysiwygEditor), findsOneWidget);
            expect(
              identical(initialized.editorState, before.editorState),
              isFalse,
            );
          }
          if (change == 'edit') {
            controller.updateActiveText('Concurrent user edit\n');
          }
          if (change == 'navigation') {
            await tester.runAsync(() => controller.openActiveFile(anchor.path));
            // Returning to the same tab must not revive the pending restore.
            await tester.runAsync(
              () => controller.openActiveFile(missing.path),
            );
          }
          store.release.complete();
          await _waitForSearchCondition(
            tester,
            () => restored != null,
            attempts: 3000,
          );
          await tester.pumpAndSettle();
          expect(restored, change == 'initialization');
          expect(
            container.read(workspaceControllerProvider).activeText,
            change == 'initialization'
                ? recovered
                : change == 'edit'
                ? 'Concurrent user edit\n'
                : destinationSource,
          );
          if (change == 'initialization') {
            expect(missing.readAsStringSync(), destinationSource);
            expect(controller.undoActiveBuffer(), isTrue);
            await tester.pumpAndSettle();
            expect(
              container.read(workspaceControllerProvider).activeText,
              destinationSource,
            );
            expect(controller.redoActiveBuffer(), isTrue);
            await tester.pumpAndSettle();
            expect(
              container.read(workspaceControllerProvider).activeText,
              recovered,
            );
            bool? saved;
            unawaited(controller.saveActive().then((value) => saved = value));
            // This includes real filesystem publication and protective History
            // capture, rather than only the query debounce used by this helper.
            await _waitForSearchCondition(
              tester,
              () => saved != null,
              attempts: 3000,
            );
            expect(saved, isTrue);
            expect(missing.readAsStringSync(), recovered);
          }
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 1));
        },
      );
    }
  }

  testWidgets(
    'shared History search double-click inspects exact retained revisions and restores ordinary browsing',
    (tester) async {
      final store = MemoryLocalHistoryStore();
      final now = DateTime.now().toUtc();
      for (var i = 0; i < 2; i++) {
        await store.capture(
          LocalHistoryCaptureRequest(
            path: '/retired/same.md',
            displayName: 'Retired same',
            source: i == 0 ? 'historical needle' : 'later retained revision',
            format: TextFormatMetadata.utf8Lf,
            capturedAt: now.add(Duration(seconds: i)),
            reason: LocalHistoryCaptureReason.saved,
          ),
          const LocalHistoryPolicy(),
        );
      }
      await store.remapPath('/retired/same.md', '/deleted/same.md');
      await store.markDeleted('/deleted/same.md', recursive: false);
      final harness = await _pumpSearchRegression(tester, {
        'a.md': '# Live heading\nlive source\n',
      }, historyStore: store);
      final container = harness.container;
      final history = container.read(localHistoryControllerProvider.notifier);
      await history.refresh();
      final retained = container
          .read(localHistoryControllerProvider)
          .snapshot
          .documents
          .singleWhere((d) => d.deleted);
      final before = container.read(workspaceControllerProvider).activeBuffer!;
      final session = container.read(searchSessionProvider.notifier);
      session.openHistory();
      session.query('historical needle');
      await _waitForSearchCondition(
        tester,
        () => !container.read(searchSessionProvider).searching,
      );
      final result =
          container.read(searchSessionProvider).results.single
              as HistorySearchResult;
      final revisionId =
          (result.match as LocalHistoryRevisionMatch).revision.id;
      final resultRow = find.byKey(ValueKey(result.identity));
      await tester.tap(resultRow);
      await tester.pump(kDoubleTapMinTime + const Duration(milliseconds: 1));
      await tester.tap(resultRow);
      await _waitForSearchCondition(
        tester,
        () =>
            container
                .read(localHistoryControllerProvider)
                .selectedRevision
                ?.summary
                .id ==
            revisionId,
      );
      expect(container.read(searchSessionProvider).active, isTrue);
      expect(
        container.read(localHistoryControllerProvider).selectedDocumentId,
        retained.id,
      );
      expect(
        container.read(localHistoryControllerProvider).selectedRevision!.source,
        'historical needle',
      );
      expect(
        container.read(workspaceControllerProvider).activeBuffer,
        same(before),
      );
      expect(find.byType(LocalHistoryComparisonView), findsOneWidget);
      final commands = container.read(busyMarkCommandRegistryProvider);
      final preferred = container
          .read(appSettingsControllerProvider)
          .documentViewMode;
      for (final id in [
        BusyMarkCommandIds.contentViewSelector,
        BusyMarkCommandIds.viewEditor,
        BusyMarkCommandIds.viewReading,
        BusyMarkCommandIds.viewSource,
        BusyMarkCommandIds.viewSplit,
      ]) {
        expect(await commands.execute(id), isFalse, reason: id);
      }
      expect(
        container.read(workspaceControllerProvider).activeBuffer,
        same(before),
      );
      expect(
        container.read(appSettingsControllerProvider).documentViewMode,
        preferred,
      );
      await commands.execute(BusyMarkCommandIds.localHistory);
      await tester.pump();
      expect(container.read(searchSessionProvider).active, isFalse);
      expect(find.byType(LocalHistoryPanel), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(LocalHistoryPanel),
          matching: find.byType(TextField),
        ),
        findsNothing,
      );
      expect(
        container.read(localHistoryControllerProvider).selectedRevisions,
        hasLength(2),
      );
      expect(find.byTooltip(l10n.findLocalHistoryEllipsis), findsNothing);
      container
          .read(searchSessionProvider.notifier)
          .openHistory(documentId: retained.id);
      await tester.pump();
      expect(
        container.read(searchSessionProvider).historyDocumentId,
        retained.id,
      );
      await container
          .read(busyMarkCommandRegistryProvider)
          .execute(BusyMarkCommandIds.findLocalHistory);
      expect(container.read(searchSessionProvider).historyDocumentId, isNull);
      await _waitForSearchCondition(
        tester,
        () => !container.read(searchSessionProvider).searching,
      );
      expect(
        container.read(searchSessionProvider).results.single.identity,
        result.identity,
      );
      await history.clearDocument(retained.id);
      await _waitForSearchCondition(
        tester,
        () => !container.read(searchSessionProvider).searching,
      );
      expect(container.read(searchSessionProvider).results, isEmpty);
      expect(
        container.read(localHistoryControllerProvider).selectedRevision,
        isNull,
      );
      expect(
        container.read(workspaceControllerProvider).activeBuffer,
        same(before),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets(
    'ordinary Outline keeps its tree state independently of typed Outline search',
    (tester) async {
      const text =
          '# Alpha\n## Shared\nalpha body\n# Beta\n## Shared\nbeta body\n';
      final harness = await _pumpSearchRegression(tester, {'a.md': text});
      final container = harness.container;
      final session = container.read(searchSessionProvider.notifier);
      Future<void> outlineShortcut() async {
        await _executeViewCommand(tester, BusyMarkCommandIds.sidebarOutline);
        await tester.pumpAndSettle();
      }

      await outlineShortcut();
      final tree = find.byKey(const ValueKey('workspace-sidebar-outline-tree'));
      expect(tree, findsOneWidget);
      expect(find.byKey(const ValueKey('shared-search-query')), findsNothing);
      expect(find.byKey(const ValueKey('search-category')), findsNothing);
      final ordinary = find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == '_OutlineTab',
      );
      final ordinaryState = tester.state(ordinary);
      final first = find.byKey(
        const ValueKey('workspace-sidebar-outline-row-0'),
      );
      final expander = find.descendant(
        of: first,
        matching: find.byWidgetPredicate(
          (w) => w is GestureDetector && w.child is AnimatedRotation,
        ),
      );
      await tester.tap(expander);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('workspace-sidebar-outline-row-1')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('workspace-sidebar-outline-row-3')),
        findsOneWidget,
      );
      final beforeSearch = tester.widget(tree);
      session.open(category: SearchCategory.outline);
      await tester.pumpAndSettle();
      expect(tree, findsNothing);
      final coveredTree = find.byKey(
        const ValueKey('workspace-sidebar-outline-tree'),
        skipOffstage: false,
      );
      expect(tester.widget(coveredTree), same(beforeSearch));
      expect(find.text(l10n.searchEnterText), findsOneWidget);
      expect(container.read(searchSessionProvider).results, isEmpty);
      await tester.enterText(
        find.byKey(const ValueKey('shared-search-query')),
        'Shared',
      );
      await _waitForSearchCondition(
        tester,
        () => !container.read(searchSessionProvider).searching,
      );
      expect(tester.widget(coveredTree), same(beforeSearch));
      final results = container
          .read(searchSessionProvider)
          .results
          .cast<OutlineSearchResult>();
      expect(results, hasLength(2));
      expect(results.map((r) => r.ancestors.single), ['Alpha', 'Beta']);
      expect(find.byKey(ValueKey(results.first.identity)), findsOneWidget);
      expect(tree, findsNothing);
      session.moveSelection(1);
      await tester.pump();
      expect(container.read(workspaceControllerProvider).activeText, text);
      await tester.tap(find.byKey(ValueKey(results.last.identity)));
      await _waitForSearchCondition(
        tester,
        () =>
            _searchSourceController(tester).fullSelection.start ==
            text.lastIndexOf('## Shared'),
      );
      expect(container.read(searchSessionProvider).active, isTrue);
      expect(container.read(workspaceControllerProvider).activeText, text);
      await outlineShortcut();
      expect(container.read(searchSessionProvider).active, isFalse);
      expect(tester.state(ordinary), same(ordinaryState));
      expect(
        find.byKey(const ValueKey('workspace-sidebar-outline-row-1')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('workspace-sidebar-outline-row-3')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('search-category')), findsNothing);
      // Section operations remain on the normal complete tree, outside search.
      final nativeMenus = NativeMenuProbe(tester);
      await tester.tap(
        find.byKey(const ValueKey('workspace-sidebar-outline-row-2')),
        buttons: kSecondaryButton,
      );
      await tester.pumpAndSettle();
      expect(nativeMenus.contains(l10n.moveSectionUp), isTrue);
      nativeMenus.close();
      await tester.pumpAndSettle();
      expect(container.read(workspaceControllerProvider).activeText, text);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );
}
