part of '../app_smoke_test.dart';

void _registerDocumentTabs(AppLocalizationsEn l10n) {
  Finder documentTab(DocumentBuffer buffer) =>
      find.byKey(ValueKey('file:${buffer.id}'));
  Finder tabLabel(DocumentBuffer buffer) => find
      .descendant(of: documentTab(buffer), matching: find.byType(Text))
      .first;
  Future<void> openTabMenu(WidgetTester tester, DocumentBuffer buffer) async {
    await tester.ensureVisible(documentTab(buffer));
    await tester.pumpAndSettle();
    await tester.tap(tabLabel(buffer), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
  }

  Future<void> openTabComparison(
    WidgetTester tester,
    ProviderContainer container,
  ) async {
    final history = container.read(localHistoryControllerProvider.notifier);
    final buffer = container.read(workspaceControllerProvider).activeBuffer!;
    // Keep these memory-store operations in the test's zone so pending history
    // work and its completion callbacks can drain through pump().
    var done = false;
    unawaited(() async {
      await history.flushAll(
        container.read(workspaceControllerProvider).documentBuffers,
      );
      await history.selectDocumentForBuffer(buffer);
      await history.selectRevision(
        container
            .read(localHistoryControllerProvider)
            .selectedRevisions
            .first
            .id,
      );
      done = true;
    }());
    await _waitForTabAction(tester, () => done);
    expect(
      container.read(localHistoryControllerProvider).selectedRevision,
      isNotNull,
    );
  }

  for (final activation in ['mouse', 'keyboard']) {
    testWidgets(
      'Local History reactivates from Git by $activation without closing comparisons',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final h = await _tabWorkspace(
          tester,
          count: 1,
          git: true,
          openGitComparisons: false,
        );
        final editor = find.byWidgetPredicate(
          (widget) =>
              widget is TextField &&
              widget.controller?.text == '# a space 文.md\n',
        );
        final textController = tester.widget<TextField>(editor).controller!;
        await tester.enterText(editor, '# Unsaved document\n');
        textController.selection = const TextSelection.collapsed(offset: 7);
        await tester.pumpAndSettle();
        final document = h.container
            .read(workspaceControllerProvider)
            .activeBuffer!;
        final editingValue = textController.value;
        final editorState = document.editorState;
        await openTabComparison(tester, h.container);
        final history = h.container.read(localHistoryControllerProvider);
        expect(find.byType(LocalHistoryComparisonView), findsOneWidget);

        final workspace = h.container
            .read(workspaceControllerProvider)
            .workspace!;
        final repository = h.sharedClient.repository!;
        final comparison = shared.GitComparison(
          shared.RepoPath.text('README.md'),
          const shared.ContentVersion.index(),
          const shared.ContentVersion.working(),
        );
        h.container
            .read(sharedGitReviewProvider.notifier)
            .open(
              workspace.id,
              SharedGitReview(
                repository,
                comparison: comparison,
                reviewToken: h.sharedClient.snapshotToken,
              ),
            );
        await pumpUntil(
          tester,
          () => find
              .descendant(
                of: find.byType(shared.GitDiffView),
                matching: find.byType(SelectableRegion),
              )
              .evaluate()
              .isNotEmpty,
          operation: 'load Git comparison alongside Local History',
        );
        await tester.pumpAndSettle();
        final gitTab = _comparisonTabs(h.container).entries.single;
        expect(_comparisonTabs(h.container).active, same(gitTab));
        expect(find.byType(LocalHistoryComparisonView), findsNothing);
        expect(find.byType(shared.GitDiffView), findsOneWidget);

        Future<void> switchComparison({required bool toHistory}) async {
          if (activation == 'mouse') {
            final key = toHistory
                ? 'localHistory:${history.selectedRevisionId}'
                : 'gitDiff:${gitTab.id}';
            final tab = find.byKey(ValueKey(key));
            await tester.ensureVisible(tab);
            await tester.tap(
              find.descendant(of: tab, matching: find.byType(Text)).first,
            );
          } else {
            if (toHistory) {
              final content = find.descendant(
                of: find.byType(shared.GitDiffView),
                matching: find.byType(SelectableRegion),
              );
              final focus = find.descendant(
                of: content.first,
                matching: find.byWidgetPredicate(
                  (widget) => widget is Focus && widget.focusNode != null,
                ),
              );
              tester.widget<Focus>(focus.first).focusNode!.requestFocus();
              await tester.pump();
              final statusReads = h.sharedClient.statusReads;
              await tester.sendKeyEvent(LogicalKeyboardKey.f5);
              await tester.pumpAndSettle();
              expect(
                h.sharedClient.statusReads,
                statusReads,
                reason: 'F5 no longer dispatches a Git refresh',
              );
            }
            // Tab order is document, Git comparison, Local History.
            await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
            if (!toHistory) {
              await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
            }
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            if (!toHistory) {
              await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
            }
            await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
          }
          await tester.pumpAndSettle();
        }

        for (var round = 0; round < 2; round++) {
          await switchComparison(toHistory: true);
          expect(_comparisonTabs(h.container).active, isNull);
          expect(find.byType(LocalHistoryComparisonView), findsOneWidget);
          await switchComparison(toHistory: false);
          expect(_comparisonTabs(h.container).active, same(gitTab));
          expect(find.byType(LocalHistoryComparisonView), findsNothing);
        }
        expect(_comparisonTabs(h.container).entries.single, same(gitTab));
        final retainedHistory = h.container.read(
          localHistoryControllerProvider,
        );
        expect(retainedHistory.selectedRevisionId, history.selectedRevisionId);
        expect(
          retainedHistory.selectedRevision,
          same(history.selectedRevision),
        );
        final retainedDocument = h.container
            .read(workspaceControllerProvider)
            .documentBuffers
            .single;
        expect(retainedDocument.id, document.id);
        expect(retainedDocument.text, editingValue.text);
        expect(retainedDocument.isDirty, isTrue);
        expect(textController.value, editingValue);
        expect(retainedDocument.editorState.selection, editorState.selection);
        expect(
          retainedDocument.editorState.undoState,
          same(editorState.undoState),
        );
        expect(h.service.saveCount, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final count in [1, 3]) {
    testWidgets(
      'document tab menu ordering and dismissal with $count documents',
      (tester) async {
        final h = await _tabWorkspace(tester, count: count);
        final before = h.container.read(workspaceControllerProvider);
        await openTabMenu(tester, before.documentBuffers.first);
        final entries = tester
            .widgetList<PopupMenuEntry<dynamic>>(
              find.byWidgetPredicate((w) => w is PopupMenuEntry),
            )
            .toList();
        expect(
          entries.map(
            (e) => e is BusyMarkPopupMenuItem ? e.label : 'separator',
          ),
          [
            l10n.close,
            l10n.closeOtherTabs,
            l10n.shortcutCloseAllTabs,
            'separator',
            l10n.copyPath,
            l10n.addBookmark,
            'separator',
            l10n.localHistoryEllipsis,
          ],
        );
        expect((entries[1] as PopupMenuItem).enabled, count > 1);
        expect((entries[4] as PopupMenuItem).enabled, isTrue);
        expect((entries[5] as PopupMenuItem).enabled, isTrue);
        expect(
          entries.whereType<PopupMenuDivider>().map((e) => e.height),
          everyElement(BusyMarkSpacing.sm),
        );
        expect(
          h.container.read(workspaceControllerProvider).activeBufferId,
          before.activeBufferId,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        final after = h.container.read(workspaceControllerProvider);
        expect(after.activeBufferId, before.activeBufferId);
        expect(
          after.documentBuffers.map((b) => b.id),
          before.documentBuffers.map((b) => b.id),
        );
        expect(after.activeText, before.activeText);
      },
    );
  }

  for (final trigger in ['menu', 'middle', 'cross']) {
    for (final active in [false, true]) {
      testWidgets(
        '$trigger closes exactly the ${active ? 'active' : 'inactive'} document tab',
        (tester) async {
          final h = await _tabWorkspace(tester);
          final before = h.container.read(workspaceControllerProvider);
          final target = active
              ? before.activeBuffer!
              : before.documentBuffers.first;
          if (trigger == 'menu') {
            await openTabMenu(tester, target);
            await tester.tap(find.text(l10n.close));
          } else if (trigger == 'middle') {
            final gesture = await tester.startGesture(
              tester.getCenter(tabLabel(target)),
              kind: PointerDeviceKind.mouse,
              buttons: kTertiaryButton,
            );
            await tester.pump();
            expect(
              h.container.read(workspaceControllerProvider).documentBuffers,
              hasLength(3),
            );
            expect(
              h.container.read(workspaceControllerProvider).activeBufferId,
              before.activeBufferId,
            );
            await gesture.up();
          } else {
            await tester.tap(
              find.descendant(
                of: documentTab(target),
                matching: find.byTooltip('Close'),
              ),
            );
          }
          await _waitForTabAction(
            tester,
            () =>
                h.container
                    .read(workspaceControllerProvider)
                    .documentBuffers
                    .length ==
                2,
          );
          final after = h.container.read(workspaceControllerProvider);
          expect(
            after.documentBuffers.map((b) => b.id),
            before.documentBuffers
                .where((b) => b.id != target.id)
                .map((b) => b.id),
          );
          if (!active) expect(after.activeBufferId, before.activeBufferId);
          expect(h.service.saveCount, 0);
        },
      );
    }
  }

  for (final trigger in [
    'middle',
    'menu',
    'cross',
    'keyboard',
    'allKeyboard',
  ]) {
    for (final action in ['Cancel', 'Save', 'Discard']) {
      testWidgets('$trigger closes dirty document with $action once', (
        tester,
      ) async {
        final h = await _tabWorkspace(tester);
        await _tabOperation(
          tester,
          () => h.controller.activateDocumentBuffer(
            h.container
                .read(workspaceControllerProvider)
                .documentBuffers
                .first
                .id,
          ),
        );
        h.controller.updateActiveText('# Unsaved target\n');
        h.controller.updateActiveEditorState(
          h.container
              .read(workspaceControllerProvider)
              .activeBuffer!
              .editorState
              .copyWith(
                mode: DocumentViewModePreference.source,
                selection: const TextSelection(baseOffset: 2, extentOffset: 9),
              ),
        );
        await tester.pumpAndSettle();
        final target = h.container
            .read(workspaceControllerProvider)
            .activeBuffer!;
        await _tabOperation(
          tester,
          () => h.controller.activateDocumentBuffer(
            h.container
                .read(workspaceControllerProvider)
                .documentBuffers
                .last
                .id,
          ),
        );
        await tester.pumpAndSettle();
        if (trigger == 'keyboard') {
          await _tabOperation(
            tester,
            () => h.controller.activateDocumentBuffer(target.id),
          );
        }
        final activeId = h.container
            .read(workspaceControllerProvider)
            .activeBufferId;
        if (trigger == 'middle') {
          await tester.tap(tabLabel(target), buttons: kTertiaryButton);
        } else if (trigger == 'menu') {
          await openTabMenu(tester, target);
          await tester.tap(find.text(l10n.close));
        } else if (trigger == 'cross') {
          await tester.tap(
            find.descendant(
              of: documentTab(target),
              matching: find.byTooltip('Close'),
            ),
          );
        } else {
          await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
          if (trigger == 'allKeyboard') {
            await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          }
          await tester.sendKeyEvent(LogicalKeyboardKey.keyW);
          if (trigger == 'allKeyboard') {
            await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
          }
          await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        }
        await tester.pumpAndSettle();
        expect(find.text(l10n.unsavedChanges), findsOneWidget);
        expect(
          h.container.read(workspaceControllerProvider).activeBufferId,
          activeId,
        );
        await tester.tap(find.text(action));
        await tester.pumpAndSettle();
        if (action != 'Cancel') {
          await _waitForTabAction(
            tester,
            () =>
                h.container
                    .read(workspaceControllerProvider)
                    .documentBuffers
                    .length ==
                (trigger == 'allKeyboard' ? 0 : 2),
          );
        }
        final remaining = h.container
            .read(workspaceControllerProvider)
            .documentBuffers;
        if (action == 'Cancel') {
          final kept = remaining.singleWhere((b) => b.id == target.id);
          expect(kept.text, target.text);
          expect(kept.isDirty, isTrue);
          expect(kept.editorState.selection, target.editorState.selection);
          expect(
            kept.editorState.undoState,
            same(target.editorState.undoState),
          );
          expect(
            h.container.read(workspaceControllerProvider).activeBufferId,
            activeId,
          );
        } else {
          expect(remaining.any((b) => b.id == target.id), isFalse);
          expect(remaining, hasLength(trigger == 'allKeyboard' ? 0 : 2));
        }
        expect(h.service.saveCount, action == 'Save' ? 1 : 0);
      });
    }
  }

  testWidgets(
    'wheel rotation and primary and secondary tab interactions remain independent',
    (tester) async {
      final h = await _tabWorkspace(tester);
      final target = h.container
          .read(workspaceControllerProvider)
          .documentBuffers
          .first;
      await tester.sendEventToBinding(
        PointerScrollEvent(
          position: tester.getCenter(tabLabel(target)),
          scrollDelta: const Offset(0, 24),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        h.container.read(workspaceControllerProvider).documentBuffers,
        hasLength(3),
      );
      await openTabMenu(tester, target);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(
        h.container.read(workspaceControllerProvider).activeBufferId,
        isNot(target.id),
      );
      await tester.tap(tabLabel(target));
      await tester.pumpAndSettle();
      expect(
        h.container.read(workspaceControllerProvider).activeBufferId,
        target.id,
      );
    },
  );

  for (final bulk in ['other', 'all']) {
    testWidgets(
      'close $bulk document tabs also closes Git and Local History comparisons',
      (tester) async {
        final h = await _tabWorkspace(tester, git: true);
        final retainedId = h.container
            .read(workspaceControllerProvider)
            .documentBuffers
            .first
            .id;
        await _tabOperation(
          tester,
          () => h.controller.activateDocumentBuffer(retainedId),
        );
        h.controller.updateActiveText('# Retained unsaved draft\n');
        h.controller.updateActiveEditorState(
          h.container
              .read(workspaceControllerProvider)
              .activeBuffer!
              .editorState
              .copyWith(
                mode: DocumentViewModePreference.source,
                selection: const TextSelection(baseOffset: 3, extentOffset: 11),
                scrollOffset: 12,
                foldedRegionKeys: const {'keep-fold'},
              ),
        );
        await tester.pumpAndSettle();
        await tester.pumpAndSettle();
        await _tabOperation(
          tester,
          () => h.controller.activateDocumentBuffer(
            h.container
                .read(workspaceControllerProvider)
                .documentBuffers
                .last
                .id,
          ),
        );
        await tester.pumpAndSettle();
        final retained = h.container
            .read(workspaceControllerProvider)
            .documentBuffers
            .first;
        await openTabComparison(tester, h.container);
        final historyBefore = h.container
            .read(localHistoryControllerProvider)
            .snapshot
            .revisions
            .length;
        await openTabMenu(tester, retained);
        await tester.tap(
          find.text(
            bulk == 'other' ? l10n.closeOtherTabs : l10n.shortcutCloseAllTabs,
          ),
        );
        await tester.pumpAndSettle();
        if (bulk == 'all') {
          expect(find.text(l10n.unsavedChanges), findsOneWidget);
          await tester.tap(find.text(l10n.discard));
          await tester.pumpAndSettle();
        } else {
          expect(find.text(l10n.unsavedChanges), findsNothing);
        }
        await _waitForTabAction(
          tester,
          () =>
              h.container
                  .read(workspaceControllerProvider)
                  .documentBuffers
                  .length ==
              (bulk == 'other' ? 1 : 0),
        );
        final after = h.container.read(workspaceControllerProvider);
        expect(_comparisonTabs(h.container).entries, isEmpty);
        expect(
          h.container.read(localHistoryControllerProvider).selectedRevisionId,
          isNull,
        );
        expect(
          h.container
              .read(localHistoryControllerProvider)
              .snapshot
              .revisions
              .length,
          greaterThanOrEqualTo(historyBefore),
        );
        expect(h.service.saveCount, 0);
        if (bulk == 'other') {
          expect(after.documentBuffers.single.id, retained.id);
          expect(after.activeBufferId, retained.id);
          expect(after.activeBuffer!.text, retained.text);
          expect(after.activeBuffer!.isDirty, isTrue);
          expect(retained.editorState.undoState.undo, isNotEmpty);
          expect(
            after.activeBuffer!.editorState.selection,
            retained.editorState.selection,
          );
          expect(
            after.activeBuffer!.editorState.foldedRegionKeys,
            retained.editorState.foldedRegionKeys,
          );
          expect(
            after.activeBuffer!.editorState.undoState,
            same(retained.editorState.undoState),
          );
        } else {
          expect(after.documentBuffers, isEmpty);
          expect(after.workspace!.kind, WorkspaceKind.markdownFolder);
          expect(after.workspace!.openFilePaths, isEmpty);
        }
      },
    );
  }

  testWidgets(
    'comparison-only neighbors enable Close other tabs and middle click closes comparison views',
    (tester) async {
      final h = await _tabWorkspace(tester, count: 1, git: true);
      await openTabComparison(tester, h.container);
      final target = h.container
          .read(workspaceControllerProvider)
          .activeBuffer!;
      await openTabMenu(tester, target);
      final other = tester.widget<PopupMenuItem<dynamic>>(
        find.byWidgetPredicate(
          (w) => w is BusyMarkPopupMenuItem && w.label == l10n.closeOtherTabs,
        ),
      );
      expect(other.enabled, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      final revision = h.container
          .read(localHistoryControllerProvider)
          .selectedRevisionId;
      await tester.scrollUntilVisible(
        find.byKey(ValueKey('localHistory:$revision')),
        180,
        scrollable: find
            .descendant(
              of: find.byKey(const ValueKey('editor-tab-strip')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byKey(ValueKey('localHistory:$revision')),
          matching: find.byType(Text),
        ),
        buttons: kTertiaryButton,
      );
      await tester.pumpAndSettle();
      expect(
        h.container.read(localHistoryControllerProvider).selectedRevisionId,
        isNull,
      );
      await tester.tap(
        find.descendant(
          of: find.byKey(
            ValueKey(
              'gitDiff:${_comparisonTabs(h.container).entries.firstWhere((entry) => entry.comparison.path.utf8Path == 'README.md').id}',
            ),
          ),
          matching: find.byType(Text),
        ),
        buttons: kTertiaryButton,
      );
      await tester.pumpAndSettle();
      expect(
        _comparisonTabs(
          h.container,
        ).entries.map((entry) => entry.comparison.path.utf8Path).toList(),
        ['guide.md'],
      );
      await openTabMenu(tester, target);
      await tester.tap(find.text(l10n.closeOtherTabs));
      await tester.pumpAndSettle();
      expect(
        _comparisonTabs(
          h.container,
        ).entries.map((entry) => entry.comparison.path.utf8Path).toList(),
        isEmpty,
      );
      expect(
        h.container.read(workspaceControllerProvider).activeBufferId,
        target.id,
      );
    },
  );

  testWidgets('bulk close survives the strip disappearing', (tester) async {
    final h = await _tabWorkspace(tester, kind: WorkspaceKind.singleMarkdown);
    final target = h.container
        .read(workspaceControllerProvider)
        .documentBuffers
        .first;
    await openTabMenu(tester, target);
    await tester.tap(find.text(l10n.closeOtherTabs));
    await tester.pumpAndSettle();
    await _waitForTabAction(
      tester,
      () =>
          h.container
              .read(workspaceControllerProvider)
              .documentBuffers
              .length ==
          1,
    );
    expect(
      h.container.read(workspaceControllerProvider).documentBuffers.single.id,
      target.id,
    );
    expect(find.byKey(const ValueKey('editor-tab-strip')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Copy path uses exact live inactive path even after Save As or deletion',
    (tester) async {
      String? clipboard;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            clipboard = (call.arguments as Map)['text'] as String;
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
      final h = await _tabWorkspace(tester);
      var target = h.container
          .read(workspaceControllerProvider)
          .documentBuffers
          .first;
      final active = h.container
          .read(workspaceControllerProvider)
          .activeBufferId;
      await openTabMenu(tester, target);
      await tester.tap(find.text(l10n.copyPath));
      await tester.pumpAndSettle();
      expect(clipboard, h.paths.first);
      expect(
        h.container.read(workspaceControllerProvider).activeBufferId,
        active,
      );
      File(h.paths.first).deleteSync();
      await openTabMenu(tester, target);
      await tester.tap(find.text(l10n.copyPath));
      await tester.pumpAndSettle();
      expect(clipboard, h.paths.first);
      await _tabOperation(tester, () => h.controller.createMarkdownFile());
      target = h.container.read(workspaceControllerProvider).activeBuffer!;
      await tester.pumpAndSettle();
      await openTabMenu(tester, target);
      final copy = tester.widget<PopupMenuItem<dynamic>>(
        find.byWidgetPredicate(
          (w) => w is BusyMarkPopupMenuItem && w.label == l10n.copyPath,
        ),
      );
      expect(copy.enabled, isFalse);
      await tester.tap(find.text(l10n.copyPath));
      await tester.pump();
      expect(clipboard, h.paths.first);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      final newPath = '${h.service.rootPath}/saved 文 space.md';
      await openTabMenu(
        tester,
        h.container.read(workspaceControllerProvider).documentBuffers[1],
      );
      // A live path change while a native menu is pending is covered below.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await _tabOperation(tester, () => h.controller.saveActiveAs(newPath));
      await tester.pumpAndSettle();
      target = h.container.read(workspaceControllerProvider).activeBuffer!;
      await _tabOperation(
        tester,
        () => h.controller.activateDocumentBuffer(
          h.container.read(workspaceControllerProvider).documentBuffers[1].id,
        ),
      );
      await tester.pumpAndSettle();
      await openTabMenu(tester, target);
      await tester.tap(find.text(l10n.copyPath));
      await tester.pumpAndSettle();
      expect(clipboard, newPath);
    },
  );

  for (final selected in [0, 1, 2, 4, 5, 7]) {
    testWidgets(
      'native document menu serializes entries and dispatches index $selected',
      (tester) async {
        final h = await _tabWorkspace(tester);
        if (selected == 7) {
          final settings = h.container.read(
            appSettingsControllerProvider.notifier,
          );
          await settings.setSidebarView(
            SidebarContext.markdownFolder,
            SidebarView.outline,
          );
          await settings.setSidebarVisible(false);
          await tester.pumpAndSettle();
        }
        final before = h.container.read(workspaceControllerProvider);
        final target = before.documentBuffers.first;
        Map? shown;
        String? clipboard;
        const channel = MethodChannel('busymark/native_menus');
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          (call) async {
            if (call.method == 'show') {
              shown = call.arguments as Map;
              return selected;
            }
            return true;
          },
        );
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'Clipboard.setData') {
              clipboard = (call.arguments as Map)['text'] as String;
            }
            return null;
          },
        );
        addTearDown(() {
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            channel,
            null,
          );
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          );
        });
        await openTabMenu(tester, target);
        expect((shown!['entries'] as List).map((e) => (e as Map)['label']), [
          l10n.close,
          l10n.closeOtherTabs,
          l10n.shortcutCloseAllTabs,
          '',
          l10n.copyPath,
          l10n.addBookmark,
          '',
          l10n.localHistoryEllipsis,
        ]);
        expect(
          (shown!['entries'] as List).map((e) => (e as Map)['separator']),
          [false, false, false, true, false, false, true, false],
        );
        expect((shown!['entries'] as List).map((e) => (e as Map)['enabled']), [
          true,
          true,
          true,
          false,
          true,
          true,
          false,
          true,
        ]);
        if (selected <= 2) {
          await _waitForTabAction(
            tester,
            () =>
                h.container
                    .read(workspaceControllerProvider)
                    .documentBuffers
                    .length ==
                [2, 1, 0][selected],
          );
        }
        if (selected == 5) {
          await _pumpUntilCondition(
            tester,
            () => find.byType(BookmarkDetailsDialog).evaluate().isNotEmpty,
          );
          expect(
            h.container.read(bookmarksProvider).requireValue.entries,
            isEmpty,
          );
          await tester.tap(find.text(l10n.addAction).last);
          await _pumpUntilCondition(
            tester,
            () =>
                h.container.read(bookmarksProvider).value?.entries.isNotEmpty ==
                true,
          );
          final bookmark = h.container
              .read(bookmarksProvider)
              .requireValue
              .entries
              .single;
          expect(bookmark.target.path, target.filePath);
          expect(
            h.container.read(workspaceControllerProvider).activeBufferId,
            before.activeBufferId,
          );
        }
        if (selected == 7) {
          await _waitForTabAction(
            tester,
            () =>
                h.container
                    .read(localHistoryControllerProvider)
                    .selectedDocument !=
                null,
          );
        }
        final after = h.container.read(workspaceControllerProvider);
        if (selected == 0) {
          expect(after.documentBuffers.any((b) => b.id == target.id), isFalse);
        }
        if (selected == 1) expect(after.documentBuffers.single.id, target.id);
        if (selected == 2) expect(after.documentBuffers, isEmpty);
        if (selected == 4) {
          expect(clipboard, target.filePath);
          expect(after.activeBufferId, before.activeBufferId);
        }
        if (selected == 7) {
          final settings = h.container.read(appSettingsControllerProvider);
          expect(settings.sidebarVisible, isFalse);
          expect(
            settings.sidebarViews[SidebarContext.markdownFolder],
            SidebarView.outline,
          );
          expect(after.activeBufferId, target.id);
          expect(
            h.container
                .read(localHistoryControllerProvider)
                .selectedDocument
                ?.currentPath,
            target.filePath,
          );
          expect(find.byType(LocalHistoryPanel), findsOneWidget);
          await tester.tap(find.byTooltip('Hide sidebar (F9)'));
          await tester.pumpAndSettle();
          expect(find.byType(LocalHistoryPanel), findsNothing);
          expect(find.byTooltip('Show sidebar (F9)'), findsOneWidget);
          expect(
            h.container.read(appSettingsControllerProvider).sidebarVisible,
            isFalse,
          );
        }
      },
    );
  }

  testWidgets(
    'pending native Close follows an untitled buffer through its first save',
    (tester) async {
      final h = await _tabWorkspace(
        tester,
        count: 1,
        kind: WorkspaceKind.singleMarkdown,
      );
      await _tabOperation(tester, () => h.controller.createMarkdownWorkspace());
      h.controller.updateActiveText('# First-save target\n');
      await tester.pumpAndSettle();
      final target = h.container
          .read(workspaceControllerProvider)
          .activeBuffer!;
      await _tabOperation(tester, () => h.controller.createMarkdownFile());
      final retainedId = h.container
          .read(workspaceControllerProvider)
          .activeBufferId;
      final result = Completer<int?>();
      const channel = MethodChannel('busymark/native_menus');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        if (call.method == 'show') return await result.future;
        return true;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      await tester.tap(tabLabel(target), buttons: kSecondaryButton);
      await tester.pump();
      await _tabOperation(tester, () async {
        await h.controller.activateDocumentBuffer(target.id);
        await h.controller.saveActiveAs(
          '${h.service.rootPath}/first saved 文.md',
        );
        await h.controller.activateDocumentBuffer(retainedId!);
      });
      expect(
        h.container.read(workspaceControllerProvider).workspace!.kind,
        WorkspaceKind.singleMarkdown,
      );
      result.complete(0);
      await _waitForTabAction(
        tester,
        () =>
            h.container
                .read(workspaceControllerProvider)
                .documentBuffers
                .length ==
            1,
      );
      final after = h.container.read(workspaceControllerProvider);
      expect(after.documentBuffers.single.id, retainedId);
      expect(after.documentBuffers.single.isDirty, isTrue);
      expect(find.text(l10n.unsavedChanges), findsNothing);
    },
  );

  for (final actionIndex in [0, 4]) {
    for (final change in ['remove', 'workspace', 'path']) {
      testWidgets(
        'pending native menu index $actionIndex validates live target after $change',
        (tester) async {
          final h = await _tabWorkspace(tester);
          final target = h.container
              .read(workspaceControllerProvider)
              .documentBuffers
              .first;
          final result = Completer<int?>();
          String? clipboard;
          const channel = MethodChannel('busymark/native_menus');
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            channel,
            (call) async {
              if (call.method == 'show') return await result.future;
              return true;
            },
          );
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            (call) async {
              if (call.method == 'Clipboard.setData') {
                clipboard = (call.arguments as Map)['text'] as String;
              }
              return null;
            },
          );
          addTearDown(() {
            tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
              channel,
              null,
            );
            tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
              SystemChannels.platform,
              null,
            );
          });
          await tester.tap(tabLabel(target), buttons: kSecondaryButton);
          await tester.pump();
          String? newPath;
          await _tabOperation(tester, () async {
            if (change == 'remove') {
              await h.controller.closeDocumentBuffer(target.id);
            }
            if (change == 'workspace') {
              await h.controller.createMarkdownWorkspace();
            }
            if (change == 'path') {
              await h.controller.activateDocumentBuffer(target.id);
              newPath = '${h.service.rootPath}/renamed 文 space.md';
              await h.controller.saveActiveAs(newPath!);
            }
          });
          final beforeDispatch = h.container.read(workspaceControllerProvider);
          result.complete(actionIndex);
          await tester.pumpAndSettle();
          final after = h.container.read(workspaceControllerProvider);
          if (change == 'path') {
            if (actionIndex == 4) expect(clipboard, newPath);
            if (actionIndex == 0) {
              expect(
                after.documentBuffers.any((b) => b.id == target.id),
                isFalse,
              );
            }
          } else {
            expect(clipboard, isNull);
            expect(
              after.documentBuffers.map((b) => b.id),
              beforeDispatch.documentBuffers.map((b) => b.id),
            );
            expect(after.activeBufferId, beforeDispatch.activeBufferId);
          }
        },
      );
    }
  }

  testWidgets('tab keyboard shortcuts move and close editor tabs', (
    tester,
  ) async {
    final temp = Directory.systemTemp.createTempSync('busymark_tabs_');
    addTearDown(() {
      temp.deleteSync(recursive: true);
    });
    final first = File('${temp.path}/a.md')..writeAsStringSync('# A\n');
    final second = File('${temp.path}/b.md')..writeAsStringSync('# B\r\n');
    final third = File('${temp.path}/c.md')..writeAsStringSync('# C\n');
    final service = _TabbedWorkspaceService(
      rootPath: temp.path,
      paths: [first.path, second.path, third.path],
    ).._sources[second.path] = '# B\r\n';
    final container = workspaceTestContainer(
      overrides: [
        ..._smokeAccentOverrides,
        localSettingsStoreProvider.overrideWithValue(_MemorySettingsStore()),
        workspaceServiceProvider.overrideWithValue(service),
        startupPathProvider.overrideWithValue(temp.path),
      ],
    );
    addTearDown(container.dispose);

    Future<void> selectSidebarCommand(
      LogicalKeyboardKey key, {
      bool shift = false,
    }) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      if (shift) {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      }
      await tester.sendKeyDownEvent(key);
      await tester.sendKeyUpEvent(key);
      if (shift) {
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      }
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
    }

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
    expect(container.read(workspaceControllerProvider).workspace, isNotNull);

    for (final (command, expectedMode)
        in <(String, DocumentViewModePreference)>[
          (BusyMarkCommandIds.viewReading, DocumentViewModePreference.preview),
          (BusyMarkCommandIds.viewSource, DocumentViewModePreference.source),
          (BusyMarkCommandIds.viewEditor, DocumentViewModePreference.editor),
          (BusyMarkCommandIds.viewSplit, DocumentViewModePreference.split),
        ]) {
      await _executeViewCommand(tester, command);
      await tester.pumpAndSettle();
      expect(
        container.read(appSettingsControllerProvider).documentViewMode,
        expectedMode,
      );
    }

    final controller = container.read(workspaceControllerProvider.notifier);
    await controller.openActiveFile(second.path);
    await controller.openActiveFile(third.path);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('LF'), findsOneWidget);
    expect(find.text('CRLF'), findsNothing);
    final tabStrip = find.byKey(const ValueKey('editor-tab-strip'));
    final statusBar = find.byKey(const ValueKey('document-status-bar'));
    expect(tabStrip, findsOneWidget);
    expect(statusBar, findsOneWidget);
    expect(
      find.descendant(of: statusBar, matching: find.text('LF')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tabStrip, matching: find.text('LF')),
      findsNothing,
    );
    expect(
      find.ancestor(of: find.text('LF'), matching: find.byType(InkWell)),
      findsNothing,
    );
    expect(find.textContaining('UTF-8'), findsNothing);
    expect(find.textContaining('Final newline'), findsNothing);
    expect(
      container.read(workspaceControllerProvider).workspace?.openFilePaths,
      [first.path, second.path, third.path],
    );
    expect(
      container.read(workspaceControllerProvider).workspace?.activeFilePath,
      third.path,
    );

    controller.updateActiveText('# Edited third\n');
    await tester.pump();

    await selectSidebarCommand(LogicalKeyboardKey.tab);

    expect(find.text(l10n.unsavedChanges), findsNothing);
    expect(service.saveCount, 0);
    expect(
      container.read(workspaceControllerProvider).workspace?.activeFilePath,
      first.path,
    );

    await selectSidebarCommand(LogicalKeyboardKey.tab, shift: true);

    expect(
      container.read(workspaceControllerProvider).workspace?.activeFilePath,
      third.path,
    );

    await selectSidebarCommand(LogicalKeyboardKey.keyW);

    expect(find.text(l10n.unsavedChanges), findsOneWidget);
    await tester.tap(find.text(l10n.discard));
    await tester.pumpAndSettle();

    expect(
      container.read(workspaceControllerProvider).workspace?.activeFilePath,
      second.path,
    );
    expect(
      container.read(workspaceControllerProvider).workspace?.openFilePaths,
      [first.path, second.path],
    );
    expect(find.text('LF'), findsNothing);
    expect(find.text('CRLF'), findsOneWidget);
    expect(
      find.descendant(of: statusBar, matching: find.text('CRLF')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tabStrip, matching: find.text('CRLF')),
      findsNothing,
    );
    await selectSidebarCommand(LogicalKeyboardKey.keyW, shift: true);

    expect(
      container.read(workspaceControllerProvider).workspace?.activeFilePath,
      isNull,
    );
    expect(
      container.read(workspaceControllerProvider).workspace?.openFilePaths,
      isEmpty,
    );
    expect(find.text(l10n.noOpenFile), findsWidgets);
    await tester.pump(const Duration(milliseconds: 800));
  });

  testWidgets('Recent reveals the existing document behind a Git comparison', (
    tester,
  ) async {
    final h = await _tabWorkspace(tester, count: 1, git: true);
    final before = h.container.read(workspaceControllerProvider);
    final review = _comparisonTabs(h.container).active!;
    final document = before.activeBuffer!;
    final resource = RecentResource(
      path: document.filePath!,
      kind: 'markdown',
      document: true,
      lastOpenedAt: DateTime.now(),
    );
    await h.controller.recordRecentResource(resource);
    await _chooseNativeSidebar(tester, l10n.recent);
    await tester.pumpAndSettle();
    expect(_comparisonTabs(h.container).active, same(review));

    await tester.tap(
      find.byKey(ValueKey(RecentSearchResult(resource).identity)),
    );
    await pumpUntil(
      tester,
      () => _comparisonTabs(h.container).active == null,
      operation: 'reveal the existing authoring document from Recent',
    );
    final after = h.container.read(workspaceControllerProvider);
    expect(after.documentBuffers.single.id, document.id);
    expect(after.activeText, document.text);
    expect(after.workspace!.id, before.workspace!.id);
    expect(_comparisonTabs(h.container).entries, contains(review));
    expect(find.byKey(const ValueKey('document-status-bar')), findsOneWidget);
  });

  testWidgets('Git diff files are shown as separate editor tabs', (
    tester,
  ) async {
    final h = await _tabWorkspace(tester, count: 1, git: true);
    final workspace = h.container.read(workspaceControllerProvider).workspace!;
    final tabs = _comparisonTabs(h.container);
    expect(tabs.entries, hasLength(2));
    final first = tabs.entries.first, second = tabs.entries.last;
    final document = h.container
        .read(workspaceControllerProvider)
        .activeBuffer!;
    Future<void> press(LogicalKeyboardKey key, {bool shift = false}) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(key);
      if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
    }

    expect(find.byKey(ValueKey('gitDiff:${first.id}')), findsOneWidget);
    expect(find.byKey(ValueKey('gitDiff:${second.id}')), findsOneWidget);
    expect(_comparisonTabs(h.container).active, same(second));
    await tester.sendKeyEvent(LogicalKeyboardKey.f9);
    await tester.pumpAndSettle();
    expect(_comparisonTabs(h.container).active, same(second));
    await tester.sendKeyEvent(LogicalKeyboardKey.f9);
    await tester.pumpAndSettle();
    expect(_comparisonTabs(h.container).active, same(second));
    await press(LogicalKeyboardKey.tab);
    expect(_comparisonTabs(h.container).active, isNull);
    expect(
      h.container.read(workspaceControllerProvider).activeBufferId,
      document.id,
    );
    expect(find.byKey(const ValueKey('document-status-bar')), findsOneWidget);
    await press(LogicalKeyboardKey.tab);
    expect(_comparisonTabs(h.container).active, same(first));
    expect(find.byKey(const ValueKey('document-status-bar')), findsNothing);
    await press(LogicalKeyboardKey.tab, shift: true);
    expect(_comparisonTabs(h.container).active, isNull);
    await press(LogicalKeyboardKey.tab, shift: true);
    expect(_comparisonTabs(h.container).active, same(second));
    h.controller.updateActiveEditorMode(DocumentViewModePreference.preview);
    await h.container
        .read(appSettingsControllerProvider.notifier)
        .setDocumentViewMode(DocumentViewModePreference.preview);
    await tester.pumpAndSettle();
    expect(_comparisonTabs(h.container).active, same(second));
    expect(find.byType(shared.GitDiffView), findsOneWidget);
    expect(
      tester
          .widget<shared.GitDiffView>(find.byType(shared.GitDiffView))
          .showFileHeader,
      isFalse,
    );
    expect(find.byKey(const ValueKey('git-diff-file-header')), findsNothing);
    expect(find.byKey(const ValueKey('git-diff-toolbar')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(shared.GitDiffView),
        matching: find.byType(shared.GitChoiceBar<bool>),
      ),
      findsNothing,
    );
    expect(
      h.container.read(workspaceControllerProvider).activeBuffer!.text,
      document.text,
    );
    expect(find.text('Before', findRichText: true), findsNothing);
    expect(find.textContaining('old text', findRichText: true), findsWidgets);
    expect(
      find.textContaining('needle comparison', findRichText: true),
      findsWidgets,
    );
    expect(find.textContaining('@@ -1,1', findRichText: true), findsNothing);
    await press(LogicalKeyboardKey.keyW);
    await pumpUntil(
      tester,
      () => _comparisonTabs(h.container).entries.length == 1,
      operation: 'close active comparison',
    );
    expect(_comparisonTabs(h.container).active, same(first));
    expect(
      h.container.read(workspaceControllerProvider).activeBufferId,
      document.id,
    );
    expect(
      h.container.read(workspaceControllerProvider).workspace!.id,
      workspace.id,
    );
    expect(find.text(l10n.gitReturnToDocument), findsNothing);
  });
}
