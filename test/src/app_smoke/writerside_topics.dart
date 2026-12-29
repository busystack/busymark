part of '../app_smoke_test.dart';

void _registerWritersideTopics(AppLocalizationsEn l10n) {
  for (final nativeHostAvailable in [false, true]) {
    testWidgets(
      'Table of Contents creates from selection and exposes nested Writerside actions${nativeHostAvailable ? ' with an available native host' : ''}',
      (tester) async {
        const yaruWindowChannel = MethodChannel('yaru_window');
        const yaruWindowEventsChannel = MethodChannel('yaru_window/events');
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(yaruWindowChannel, (call) async {
              if (call.method == 'state') {
                return <String, Object?>{};
              }
              return null;
            });
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              yaruWindowEventsChannel,
              (_) async => null,
            );
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            ..setMockMethodCallHandler(yaruWindowChannel, null)
            ..setMockMethodCallHandler(yaruWindowEventsChannel, null);
        });
        final binding = TestWidgetsFlutterBinding.ensureInitialized();
        binding.platformDispatcher.defaultRouteNameTestValue = '/workspace';
        addTearDown(() {
          binding.platformDispatcher.defaultRouteNameTestValue = '/';
        });
        final root = Directory.systemTemp.createTempSync(
          'busymark-topics-sidebar-',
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
  <instance src="api.tree"/>
</ihp>
''');
        File(p.join(root.path, 'guide.tree')).writeAsStringSync('''
<instance-profile id="guide" name="Guide" start-page="nested.md">
  <toc-element topic="parent.md">
    <toc-element topic="nested.md" toc-title="Nested entry"/>
  </toc-element>
  <toc-element topic="loose.md"/>
  <toc-element topic="target.md"/>
  <toc-element ref="loose.md" in="guide" toc-title="Ref entry"/>
  <toc-element topic="shared.md" origin="shared-docs" toc-title="Origin entry"/>
</instance-profile>
''');
        File(p.join(root.path, 'api.tree')).writeAsStringSync('''
<instance-profile id="api" name="API Reference" start-page="api.md">
  <toc-element topic="api.md"/>
</instance-profile>
''');
        File(
          p.join(root.path, 'topics', 'parent.md'),
        ).writeAsStringSync('# Parent\n');
        File(
          p.join(root.path, 'topics', 'nested.md'),
        ).writeAsStringSync('# Nested\n');
        File(
          p.join(root.path, 'topics', 'loose.md'),
        ).writeAsStringSync('# Loose\n');
        File(
          p.join(root.path, 'topics', 'target.md'),
        ).writeAsStringSync('# Target\n');
        File(
          p.join(root.path, 'topics', 'api.md'),
        ).writeAsStringSync('# API\n');
        final sharedModule = Directory(p.join(root.path, 'shared'))
          ..createSync();
        File(p.join(sharedModule.path, 'writerside.cfg')).writeAsStringSync('''
<ihp version="2.0">
  <module name="shared-docs"/>
  <topics dir="."/>
  <instance src="shared.tree"/>
</ihp>
''');
        File(p.join(sharedModule.path, 'shared.tree')).writeAsStringSync('''
<instance-profile id="shared" name="Shared" start-page="shared.md">
  <toc-element topic="shared.md"/>
</instance-profile>
''');
        File(
          p.join(sharedModule.path, 'shared.md'),
        ).writeAsStringSync('# Shared\n');
        final workspace = (await tester.runAsync(
          () => const WorkspaceService().openPath(root.path),
        ))!;
        final workspaceState = WorkspaceState(
          workspace: workspace,
          documentBuffers: [
            DocumentBuffer(
              id: 'fixture',
              filePath: workspace.activeFilePath,
              text: '# Nested\n',
              lastSavedText: '# Nested\n',
              dirty: false,
            ),
          ],
          activeBufferId: 'fixture',
        );
        final controller = _MutableWorkspaceController(workspaceState);
        final nativeCalls = <MethodCall>[];
        if (nativeHostAvailable) {
          const channel = MethodChannel(nativeWritersideDialogChannelName);
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            channel,
            (call) async {
              if (call.method != 'showCreateTopic') {
                throw MissingPluginException();
              }
              nativeCalls.add(call);
              return null;
            },
          );
          addTearDown(
            () => tester.binding.defaultBinaryMessenger
                .setMockMethodCallHandler(channel, null),
          );
        }
        Future<void> acceptCreation() async {
          expect(find.byType(BusyMarkModalEditorScaffold), findsOneWidget);
          expect(find.byType(Dialog), findsOneWidget);
          expect(nativeCalls, isEmpty);
          await tester.tap(find.text(l10n.tocOk));
          await tester.pumpAndSettle();
        }

        final container = workspaceTestContainer(
          overrides: [
            ..._smokeAccentOverrides,
            localSettingsStoreProvider.overrideWithValue(
              _MemorySettingsStore(),
            ),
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
        await tester.pump();
        for (var index = 0; index < 10; index += 1) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        final nativeMenus = NativeMenuProbe(tester);
        Future<void> openPopup(
          Finder anchor, {
          int buttons = kPrimaryButton,
        }) async {
          await tester.tap(anchor, buttons: buttons);
          await tester.pumpAndSettle();
        }

        Iterable<Object> popupMenuItem(String label) =>
            nativeMenus.matching(label, includeShortcut: false);

        await openPopup(
          find.byTooltip('${l10n.sidebarViewMenu} (Ctrl+Shift+F9)'),
        );
        await nativeMenus.activate(l10n.files);
        await tester.pumpAndSettle();
        await nativeMenus.activate('target.md');
        await tester.pump(const Duration(milliseconds: 200));
        final filesDeleteHandled = await tester.sendKeyDownEvent(
          LogicalKeyboardKey.delete,
        );
        expect(filesDeleteHandled, isTrue);
        await tester.pumpAndSettle();
        await tester.sendKeyUpEvent(LogicalKeyboardKey.delete);
        expect(
          controller.analyzedRemovalMode,
          WritersideTopicRemovalMode.safeDeleteFile,
        );
        expect(nativeMenus.matching(l10n.delete), hasLength(1));
        expect(nativeMenus.matching(l10n.tocSafeDelete), hasLength(1));
        final mandatorySafeDelete = tester.widget<BusyMarkCheckbox>(
          find.descendant(
            of: find.widgetWithText(BusyMarkActionRow, l10n.tocSafeDelete),
            matching: find.byType(BusyMarkCheckbox),
          ),
        );
        expect(mandatorySafeDelete.value, isTrue);
        expect(mandatorySafeDelete.onChanged, isNull);
        expect(
          nativeMenus.matching(l10n.updateUsagesAutomatically),
          hasLength(1),
        );
        expect(nativeMenus.matching(l10n.reviewUsages), hasLength(1));
        await nativeMenus.activate(l10n.cancel);
        await tester.pump(const Duration(milliseconds: 200));

        await openPopup(find.text('target.md'), buttons: kSecondaryButton);
        expect(popupMenuItem(l10n.tocRefactorMenu), hasLength(1));
        await nativeMenus.activate(l10n.tocRefactorMenu);
        await tester.pumpAndSettle();
        expect(popupMenuItem(l10n.tocSafeDelete), hasLength(1));
        if (nativeMenus.isOpen) {
          nativeMenus.close();
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        }
        await tester.pumpAndSettle();

        await openPopup(
          find.byTooltip('${l10n.sidebarViewMenu} (Ctrl+Shift+F9)'),
        );
        await nativeMenus.activate(l10n.toc);
        await tester.pumpAndSettle();

        final instanceSelector = find.byKey(
          const ValueKey('writerside-instance-selector'),
        );
        expect(instanceSelector, findsOneWidget);
        final instanceSelectorTrigger = find.byKey(
          const ValueKey('writerside-instance-selector-trigger'),
        );
        expect(instanceSelectorTrigger, findsOneWidget);
        expect(
          find.descendant(
            of: instanceSelector,
            matching: find.byType(FilledButton),
          ),
          findsNothing,
        );
        final instanceAction = tester.widget<BusyMarkHeaderIconButton>(
          instanceSelectorTrigger,
        );
        expect(instanceAction.onPressed, isNotNull);
        expect(instanceAction.tooltip, l10n.selectInstance);
        expect(instanceAction.icon, BusyMarkGlyphs.selectContext);
        expect(instanceAction.transparent, isTrue);
        final instanceSelectorRect = tester.getRect(instanceSelectorTrigger);
        final tocHeaderRowRect = tester.getRect(
          find.byKey(const ValueKey('workspace-sidebar-first-content')),
        );
        final firstTocRow = find.byKey(
          const ValueKey('workspace-sidebar-toc-row-0'),
        );
        final firstTocRowRect = tester.getRect(firstTocRow);
        final firstTocRowSurface = find.descendant(
          of: firstTocRow,
          matching: find.byType(BusyMarkSidebarRowSurface),
        );
        expect(firstTocRowSurface, findsOneWidget);
        expect(
          tester.widget<BusyMarkSidebarRowSurface>(firstTocRowSurface).onTap,
          isNotNull,
        );
        final titleIcon = find.descendant(
          of: find.byKey(const ValueKey('workspace-sidebar-first-content')),
          matching: find.byIcon(BusyMarkGlyphs.orderedList),
        );
        expect(titleIcon, findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('workspace-sidebar-toc-row-0')),
            matching: find.byIcon(BusyMarkGlyphs.document),
          ),
          findsNothing,
        );
        expect(
          firstTocRowRect.left,
          tocHeaderRowRect.left + BusyMarkSpacing.sm,
        );
        expect(
          tocHeaderRowRect.right - firstTocRowRect.right,
          BusyMarkSpacing.sm,
        );
        final newTopicRect = tester.getRect(
          find.byKey(const ValueKey('workspace-sidebar-new-topic-menu')),
        );
        final actionsRect = tester.getRect(
          find.byKey(const ValueKey('workspace-sidebar-toc-menu')),
        );
        expect(instanceSelectorRect.center.dy, newTopicRect.center.dy);
        expect(instanceSelectorRect.right, lessThan(newTopicRect.left));
        expect(newTopicRect.right, lessThan(actionsRect.left));
        final primaryMenuRect = tester.getRect(
          find.byTooltip('${l10n.sidebarViewMenu} (Ctrl+Shift+F9)'),
        );
        final tocMenuRect = tester.getRect(
          find.descendant(
            of: find.byKey(const ValueKey('workspace-sidebar-toc-menu')),
            matching: find.byType(IconButton),
          ),
        );
        expect(instanceSelectorRect.height, tocMenuRect.height);
        expect(tocMenuRect.top - tocHeaderRowRect.top, BusyMarkSpacing.sm);
        expect(instanceSelectorRect.height, BusyMarkSizes.iconButton);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(
          tester.getCenter(
            find.byKey(const ValueKey('workspace-sidebar-toc-row-0')),
          ),
        );
        await tester.pump();
        expect(
          find.descendant(
            of: firstTocRow,
            matching: find.byType(BusyMarkCompactIconButton),
          ),
          findsNothing,
        );
        expect(tocMenuRect.center.dx, primaryMenuRect.center.dx);
        await mouse.moveTo(Offset.zero);
        await tester.pump();
        expect(nativeMenus.matching(l10n.instances), isEmpty);
        expect(
          find.byKey(const ValueKey('writerside-instance-guide')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('writerside-instance-api')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('writerside-module-selector')),
          findsOneWidget,
        );
        await openPopup(
          find.byKey(const ValueKey('writerside-module-selector')),
        );
        await nativeMenus.activate('shared-docs');
        await tester.pump(const Duration(milliseconds: 200));
        expect(controller.selectedWritersideModuleId, 'shared-docs');
        await openPopup(instanceSelector);
        String instanceLabel(String fragment) =>
            nativeMenus.entries.singleWhere(
                  (entry) => (entry['label'] as String).contains(fragment),
                )['label']
                as String;
        final apiInstance = instanceLabel('API Reference');
        final guideInstance = instanceLabel('Guide');
        expect(nativeMenus.matching(apiInstance), hasLength(1));
        expect(nativeMenus.matching(guideInstance), hasLength(1));
        final guideOptionColor = nativeMenus.entries.singleWhere(
          (e) => e['label'] == guideInstance,
        )['iconColor'];
        final apiOptionColor = nativeMenus.entries.singleWhere(
          (e) => e['label'] == apiInstance,
        )['iconColor'];
        expect(guideOptionColor, isNotNull);
        expect(
          nativeMenus.entries.singleWhere(
            (e) => e['label'] == guideInstance,
          )['selected'],
          isTrue,
        );
        expect(apiOptionColor, isNotNull);
        expect(apiOptionColor, isNot(guideOptionColor));
        await nativeMenus.activate(apiInstance);
        await tester.pump(const Duration(milliseconds: 200));
        expect(controller.selectedWritersideInstanceId, 'api');
        await openPopup(instanceSelector);
        expect(nativeMenus.matching(guideInstance), hasLength(1));
        expect(
          nativeMenus.entries.singleWhere(
            (e) => e['label'] == apiInstance,
          )['selected'],
          isTrue,
        );
        expect(
          nativeMenus.entries.singleWhere(
            (e) => e['label'] == apiInstance,
          )['iconColor'],
          apiOptionColor,
        );
        await nativeMenus.activate(guideInstance);
        await tester.pump(const Duration(milliseconds: 200));

        expect(nativeMenus.matching('Nested entry'), hasLength(1));
        expect(find.byTooltip(l10n.newTopic), findsOneWidget);
        expect(find.byTooltip(l10n.actions), findsOneWidget);
        expect(find.byTooltip(l10n.tocSynchronize), findsNothing);
        expect(find.byTooltip(l10n.newChildTopic), findsNothing);
        final tocMenuButton = find.descendant(
          of: find.byKey(const ValueKey('workspace-sidebar-toc-menu')),
          matching: find.byType(IconButton),
        );
        expect(tester.widget<IconButton>(tocMenuButton).isSelected, isFalse);
        await openPopup(find.byTooltip(l10n.actions));
        expect(tester.widget<IconButton>(tocMenuButton).isSelected, isFalse);
        expect(nativeMenus.matching(l10n.newTopic), isEmpty);
        expect(nativeMenus.contains(l10n.tocSynchronize), isTrue);
        expect(nativeMenus.enabled(l10n.tocSynchronize), isTrue);
        expect(nativeMenus.matching(l10n.newInstance), hasLength(1));
        expect(nativeMenus.matching(l10n.newTocLibrary), hasLength(1));
        expect(nativeMenus.matching(l10n.editInstance), hasLength(1));
        expect(nativeMenus.matching(l10n.openTocFile), hasLength(1));
        expect(nativeMenus.matching(l10n.export), isEmpty);
        final tocActionSequence = nativeMenus.entries
            .map(
              (entry) =>
                  entry['separator'] == true ? '<divider>' : entry['label'],
            )
            .toList();
        expect(tocActionSequence, [
          l10n.tocSynchronize,
          '<divider>',
          l10n.newInstance,
          l10n.newTocLibrary,
          '<divider>',
          l10n.editInstance,
          l10n.openTocFile,
        ]);
        await nativeMenus.activate(l10n.editInstance);
        await tester.pumpAndSettle();
        expect(nativeMenus.matching(l10n.instanceOutputSettings), hasLength(1));
        expect(
          find.byKey(const ValueKey('writerside-instance-name')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('writerside-instance-id')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('writerside-instance-version')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('writerside-instance-web-path')),
          findsOneWidget,
        );
        expect(
          nativeMenus.matching(l10n.allowSearchEngineIndexing),
          hasLength(1),
        );
        expect(nativeMenus.matching(l10n.offlineArtifact), hasLength(1));
        expect(nativeMenus.matching(l10n.instanceAppearance), hasLength(1));
        await nativeMenus.activate(l10n.cancel);
        await tester.pumpAndSettle();

        await openPopup(find.byTooltip(l10n.actions));
        await nativeMenus.activate(l10n.newInstance);
        await tester.pumpAndSettle();
        expect(nativeMenus.matching(l10n.createInstance), hasLength(1));
        expect(nativeMenus.matching(l10n.emptyInstance), hasLength(1));
        await nativeMenus.activate(l10n.emptyInstance);
        await tester.pumpAndSettle();
        expect(nativeMenus.matching(l10n.markdownFiles), hasLength(1));
        if (nativeMenus.isOpen) {
          nativeMenus.close();
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        }
        await tester.pumpAndSettle();
        expect(nativeMenus.matching(l10n.instanceAppearance), hasLength(1));
        await nativeMenus.activate(l10n.cancel);
        await tester.pumpAndSettle();

        await openPopup(find.byTooltip(l10n.newTopic));
        await nativeMenus.activate(l10n.tocEmptyMdTopic);
        await tester.pumpAndSettle();
        if (nativeMenus.isOpen) {
          nativeMenus.close();
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        }
        await tester.pumpAndSettle();

        expect(find.byType(BusyMarkModalEditorScaffold), findsNothing);
        expect(controller.createdTopicRequest, isNull);

        await openPopup(find.byTooltip(l10n.newTopic));
        expect(nativeMenus.matching(l10n.addLocalMarkdownFiles), hasLength(1));
        expect(nativeMenus.matching(l10n.tocLinkTopicFiles), hasLength(1));
        await nativeMenus.activate(l10n.tocEmptyMdTopic);
        await tester.pumpAndSettle();

        expect(nativeMenus.matching(l10n.newTopic), hasLength(1));
        expect(find.byType(BusyMarkModalEditorScaffold), findsOneWidget);
        expect(find.byType(BusyMarkModalEditorSurface), findsOneWidget);
        expect(
          tester.getRect(find.byType(Dialog)).bottom -
              tester.getRect(find.byType(BusyMarkGroupedList)).bottom,
          greaterThanOrEqualTo(BusyMarkSpacing.lg),
        );
        expect(find.byType(BusyMarkEditorHeader), findsOneWidget);
        expect(find.byType(Dialog), findsOneWidget);
        expect(find.byType(BusyMarkDialogShell), findsNothing);
        expect(
          tester
              .widget<BusyMarkGroupedList>(find.byType(BusyMarkGroupedList))
              .filled,
          isTrue,
        );
        expect(nativeCalls, isEmpty);
        expect(
          find.descendant(
            of: find.byType(BusyMarkModalEditorScaffold),
            matching: find.byType(BusyMarkGroupedTextEntry),
          ),
          findsNWidgets(2),
        );
        expect(nativeMenus.matching(l10n.topicPlacement), isEmpty);

        final entries = find.byType(BusyMarkGroupedTextEntry);
        final title = entries.at(0);
        final name = entries.at(1);
        expect(
          tester.widget<BusyMarkGroupedTextEntry>(title).controller!.text,
          l10n.defaultNewTopicTitle,
        );
        await tester.enterText(title, 'Résumé 世界');
        await tester.pump();
        expect(
          tester.widget<BusyMarkGroupedTextEntry>(name).controller!.text,
          '${slugForHeading('Résumé 世界')}.md',
        );
        await tester.enterText(title, 'Hello World');
        await tester.pump();
        expect(
          tester.widget<BusyMarkGroupedTextEntry>(name).controller!.text,
          'hello-world.md',
        );
        await tester.enterText(name, 'manual');
        await tester.enterText(title, 'Changed title');
        await tester.pump();
        expect(
          tester.widget<BusyMarkGroupedTextEntry>(name).controller!.text,
          'manual',
        );
        for (final invalid in [
          '',
          '../unsafe.md',
          'CON.md',
          'parent.md',
          'wrong.topic',
        ]) {
          await tester.enterText(name, invalid);
          await tester.pump();
          expect(
            tester
                .widget<ElevatedButton>(
                  find.byWidgetPredicate(
                    (widget) =>
                        widget is ElevatedButton &&
                        widget.child is Text &&
                        (widget.child! as Text).data == l10n.tocOk,
                  ),
                )
                .onPressed,
            isNull,
          );
        }
        await tester.enterText(name, 'root-topic');
        await tester.enterText(title, ' ');
        await tester.pump();
        expect(nativeMenus.matching(l10n.topicTitleRequired), hasLength(1));
        await tester.enterText(title, 'Created Root');
        await tester.pump();
        final pendingCreation = Completer<bool>();
        controller.createTopic = (_) => pendingCreation.future;
        final submissionsBeforeEnter = controller.createTopicCount;
        await tester.tap(title);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(controller.createTopicCount, submissionsBeforeEnter);
        final filenameEditor = tester.widget<EditableText>(
          find.descendant(of: name, matching: find.byType(EditableText)),
        );
        expect(filenameEditor.focusNode.hasFocus, isTrue);
        await tester.tap(title);
        await tester.pump();
        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pump();
        expect(controller.createTopicCount, submissionsBeforeEnter);
        expect(filenameEditor.focusNode.hasFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(controller.createTopicCount, submissionsBeforeEnter + 1);
        expect(
          tester
              .widget<BusyMarkModalEditorScaffold>(
                find.byType(BusyMarkModalEditorScaffold),
              )
              .cancelEnabled,
          isFalse,
        );
        expect(tester.widget<BusyMarkGroupedTextEntry>(title).enabled, isFalse);
        if (nativeMenus.isOpen) {
          nativeMenus.close();
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        }
        await tester.pump();
        expect(find.byType(BusyMarkModalEditorScaffold), findsOneWidget);
        final count = controller.createTopicCount;
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();
        expect(controller.createTopicCount, count);
        pendingCreation.complete(false);
        await tester.pumpAndSettle();
        expect(
          nativeMenus.matching(l10n.createWritersideTopicFailed),
          hasLength(1),
        );
        expect(
          tester.widget<BusyMarkGroupedTextEntry>(title).controller!.text,
          'Created Root',
        );
        expect(
          tester.widget<BusyMarkGroupedTextEntry>(name).controller!.text,
          'root-topic',
        );
        controller.createTopic = null;

        await acceptCreation();

        expect(controller.createdTopicRequest, isNotNull);
        expect(
          controller.createdTopicRequest!.placement,
          WritersideTopicCreatePlacement.root,
        );
        expect(controller.createdTopicRequest!.referenceTocPath, isNull);
        expect(controller.createdTopicRequest!.referenceTopic, isNull);
        expect(
          controller.createdTopicTreePath,
          p.join(root.path, 'guide.tree'),
        );

        await openPopup(instanceSelector);
        await nativeMenus.activate(apiInstance);
        await tester.pumpAndSettle();
        expect(nativeMenus.matching('API'), hasLength(1));

        await openPopup(find.byTooltip(l10n.newTopic));
        await nativeMenus.activate(l10n.tocEmptyMdTopic);
        await tester.pumpAndSettle();
        await acceptCreation();
        expect(controller.createdTopicTreePath, p.join(root.path, 'api.tree'));

        await openPopup(instanceSelector);
        await nativeMenus.activate(guideInstance);
        await tester.pumpAndSettle();

        await nativeMenus.activate('Nested entry');
        await tester.pump(const Duration(milliseconds: 200));
        await tester.sendKeyDownEvent(LogicalKeyboardKey.delete);
        await tester.pumpAndSettle();
        await tester.sendKeyUpEvent(LogicalKeyboardKey.delete);
        expect(
          controller.analyzedRemovalMode,
          WritersideTopicRemovalMode.removeFromInstance,
        );
        expect(nativeMenus.matching(l10n.removeTocElement), hasLength(1));
        expect(nativeMenus.matching(l10n.setRedirectTo), hasLength(1));
        expect(
          nativeMenus.matching(l10n.updateUsagesAutomatically),
          hasLength(1),
        );
        expect(nativeMenus.matching(l10n.topicUsagesCount(1)), hasLength(1));
        expect(find.byType(Checkbox), findsNothing);
        expect(find.byType(CheckboxListTile), findsNothing);
        final removalControls = tester
            .widgetList<BusyMarkCheckbox>(find.byType(BusyMarkCheckbox))
            .toList();
        expect(removalControls, hasLength(2));
        removalControls.last.onChanged!(false);
        await tester.pump();
        expect(
          tester
              .widgetList<BusyMarkCheckbox>(find.byType(BusyMarkCheckbox))
              .last
              .value,
          isFalse,
        );
        tester
            .widgetList<BusyMarkCheckbox>(find.byType(BusyMarkCheckbox))
            .last
            .onChanged!(true);
        await tester.pump();
        expect(nativeMenus.matching(l10n.reviewUsages), hasLength(1));
        expect(nativeMenus.matching(l10n.removeAction), hasLength(1));
        await nativeMenus.activate(l10n.reviewUsages);
        await tester.pumpAndSettle();
        expect(nativeMenus.matching(l10n.doRefactor), hasLength(1));
        await nativeMenus.activate(l10n.doRefactor);
        await tester.pumpAndSettle();
        expect(controller.appliedTopicRemovalCount, 1);
        expect(nativeMenus.matching(l10n.removeTocElement), isEmpty);

        for (final label in ['Ref entry', 'Origin entry']) {
          await nativeMenus.activate(label);
          await tester.pump(const Duration(milliseconds: 200));
          await tester.sendKeyDownEvent(LogicalKeyboardKey.delete);
          await tester.pumpAndSettle();
          await tester.sendKeyUpEvent(LogicalKeyboardKey.delete);
          expect(
            controller.analyzedRemovalMode,
            WritersideTopicRemovalMode.removeFromInstance,
          );
          expect(nativeMenus.matching(l10n.removeTocElement), hasLength(1));
          await nativeMenus.activate(l10n.cancel);
          await tester.pumpAndSettle();
        }

        await tester.pumpAndSettle();
        await openPopup(find.text('Nested entry'), buttons: kSecondaryButton);

        for (final label in [
          l10n.copy,
          l10n.aiRefineWithAi,
          l10n.newSiblingTopic,
          l10n.newChildTopic,
          l10n.tocDuplicate,
          l10n.tocCopySpecial,
          l10n.tocEditTitleAction,
          l10n.renameTopicFile,
          l10n.cut,
          l10n.pasteAfterTopic,
          l10n.pasteAsChildTopic,
          l10n.tocRemoveElementAction,
          l10n.tocSetHomePage,
          l10n.tocGoToElement('guide.tree'),
          l10n.addBookmark,
          l10n.copyName,
          l10n.copyPath,
          l10n.openInFiles,
          l10n.fileHistory,
        ]) {
          expect(popupMenuItem(label), hasLength(1));
        }
        expect(popupMenuItem(l10n.addToGit), isEmpty);
        expect(popupMenuItem(l10n.safeDeleteTopicFile), isEmpty);
        expect(popupMenuItem(l10n.delete), isEmpty);
        expect(popupMenuItem('Preview Topic'), isEmpty);
        if (nativeMenus.isOpen) {
          nativeMenus.close();
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        }
        await tester.pumpAndSettle();

        await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
        await tester.pumpAndSettle();
        expect(popupMenuItem(l10n.openInFiles), hasLength(1));
        expect(popupMenuItem(l10n.addToGit), isEmpty);
        expect(popupMenuItem(l10n.fileHistory), hasLength(1));
        if (nativeMenus.isOpen) {
          nativeMenus.close();
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        }
        await tester.pumpAndSettle();

        await openPopup(find.text('Nested entry'), buttons: kSecondaryButton);
        await nativeMenus.activate(l10n.newChildTopic);
        await tester.pumpAndSettle();
        await nativeMenus.activate(l10n.tocEmptyXmlTopic);
        await tester.pumpAndSettle();
        expect(nativeMenus.matching(l10n.newTopic), hasLength(1));
        await acceptCreation();
        expect(
          controller.createdTopicRequest!.placement,
          WritersideTopicCreatePlacement.child,
        );
        expect(controller.createdTopicRequest!.referenceTocPath, [0, 0]);
        expect(controller.createdTopicRequest!.referenceTopic, 'nested.md');
        expect(controller.createdTopicRequest!.referenceTocIdentity, isNotNull);

        await openPopup(find.text('Nested entry'), buttons: kSecondaryButton);
        await nativeMenus.activate(l10n.newSiblingTopic);
        await tester.pumpAndSettle();
        await nativeMenus.activate(l10n.tocEmptyMdTopic);
        await tester.pumpAndSettle();
        expect(nativeMenus.matching(l10n.newTopic), hasLength(1));
        await acceptCreation();
        expect(
          controller.createdTopicRequest!.placement,
          WritersideTopicCreatePlacement.sibling,
        );
        expect(controller.createdTopicRequest!.referenceTocPath, [0, 0]);

        // Exercise actual row drag recognizers, including the pointer-relative
        // child/before zones and the selection captured for a multi-item drag.
        Future<void> dragBetween(Finder source, Offset destination) async {
          final gesture = await tester.startGesture(
            tester.getCenter(source),
            kind: PointerDeviceKind.mouse,
          );
          await gesture.moveBy(const Offset(22, 0));
          await tester.pump();
          await gesture.moveTo(destination);
          await tester.pump(const Duration(milliseconds: 700));
          await gesture.up();
          await tester.pumpAndSettle();
        }

        await dragBetween(
          find.text('Loose'),
          tester.getCenter(find.text('Target')),
        );
        expect(controller.dragRequest!.sources.single.sourcePath, [1]);
        expect(controller.dragRequest!.referencePath, [2]);
        expect(
          controller.dragRequest!.placement,
          WritersideTopicCreatePlacement.child,
        );
        controller.dragRequest = null;
        await dragBetween(
          find.text('Parent'),
          tester.getCenter(find.text('Nested entry')),
        );
        expect(
          controller.dragRequest,
          isNull,
          reason: 'Ancestor cannot enter its descendant',
        );
        await openPopup(find.text('Target'), buttons: kSecondaryButton);
        if (nativeMenus.isOpen) {
          nativeMenus.close();
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        }
        await tester.pumpAndSettle();
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await nativeMenus.activate('Loose');
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pump(kDoubleTapTimeout);
        await tester.pumpAndSettle();
        final parentRow = find.byKey(
          const ValueKey('workspace-sidebar-toc-row-0'),
        );
        await tester.tap(
          find.descendant(
            of: parentRow,
            matching: find.byType(AnimatedRotation),
          ),
        );
        await tester.pump(kDoubleTapTimeout);
        await tester.pumpAndSettle();
        expect(nativeMenus.matching('Nested entry'), isEmpty);
        await dragBetween(find.text('Loose'), tester.getCenter(parentRow));
        expect(
          nativeMenus.matching('Nested entry'),
          hasLength(1),
          reason: 'Hover expands a collapsed destination during the drag',
        );
        expect(
          controller.dragRequest!.placement,
          WritersideTopicCreatePlacement.child,
        );
        await openPopup(find.text('Target'), buttons: kSecondaryButton);
        if (nativeMenus.isOpen) {
          nativeMenus.close();
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        }
        await tester.pumpAndSettle();
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await nativeMenus.activate('Loose');
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pump(kDoubleTapTimeout);
        await tester.pumpAndSettle();
        await dragBetween(
          find.text('Loose'),
          tester.getTopLeft(parentRow) + const Offset(80, 3),
        );
        expect(
          controller.dragRequest!.sources.map((entry) => entry.sourcePath),
          [
            [1],
            [2],
          ],
        );
        expect(controller.dragRequest!.referencePath, [0]);
        expect(controller.dragRequest!.beforeReference, isTrue);
        await openPopup(find.text('Nested entry'), buttons: kSecondaryButton);
        if (nativeMenus.isOpen) {
          nativeMenus.close();
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        }
        await tester.pumpAndSettle();

        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.tap(
          find.byKey(const ValueKey('workspace-sidebar-toc-row-1')),
        );
        await tester.tap(
          find.byKey(const ValueKey('workspace-sidebar-toc-row-2')),
        );
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pump();
        await openPopup(find.text('Target'), buttons: kSecondaryButton);
        for (final label in [
          l10n.copy,
          l10n.cut,
          l10n.aiRefineWithAi,
          l10n.removeTocElements,
        ]) {
          expect(popupMenuItem(label), hasLength(1));
        }
        expect(popupMenuItem(l10n.delete), isEmpty);
        expect(popupMenuItem(l10n.safeDeleteTopicFile), isEmpty);
        expect(nativeMenus.matching(l10n.newSiblingTopic), isEmpty);
        expect(nativeMenus.matching(l10n.copyName), isEmpty);
        if (nativeMenus.isOpen) {
          nativeMenus.close();
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        }
        await tester.pumpAndSettle();

        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.tap(
          find.byKey(const ValueKey('workspace-sidebar-toc-row-1')),
        );
        await tester.tap(
          find.byKey(const ValueKey('workspace-sidebar-toc-row-1')),
        );
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.tap(
          find.byKey(const ValueKey('workspace-sidebar-toc-row-2')),
        );
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.pump();
        await openPopup(find.text('Target'), buttons: kSecondaryButton);
        expect(nativeMenus.matching(l10n.aiRefineWithAi), hasLength(1));
        expect(nativeMenus.matching(l10n.newSiblingTopic), isEmpty);
        if (nativeMenus.isOpen) {
          nativeMenus.close();
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        }
        await tester.pumpAndSettle();

        await openPopup(find.text('Nested entry'), buttons: kSecondaryButton);

        expect(nativeMenus.contains(l10n.cut), isTrue);
        await tester.pumpAndSettle();
        expect(nativeMenus.contains(l10n.cut), isTrue);
        await tester.pumpAndSettle();
        await nativeMenus.activate(l10n.cut);
        await tester.pumpAndSettle();
        await openPopup(find.text('Parent'), buttons: kSecondaryButton);
        expect(nativeMenus.contains(l10n.pasteAfterTopic), isTrue);
        expect(nativeMenus.enabled(l10n.pasteAfterTopic), isTrue);

        if (nativeMenus.isOpen) {
          nativeMenus.close();
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        }
        await tester.pumpAndSettle();
        File(
          p.join(root.path, 'topics', 'inserted.md'),
        ).writeAsStringSync('# Inserted\n');
        File(p.join(root.path, 'guide.tree')).writeAsStringSync('''
<instance-profile id="guide" name="Guide" start-page="nested.md">
  <toc-element topic="parent.md">
    <toc-element topic="inserted.md"/>
    <toc-element topic="nested.md" toc-title="Nested entry"/>
  </toc-element>
  <toc-element topic="loose.md"/>
  <toc-element topic="target.md"/>
</instance-profile>
''');
        final refreshedWorkspace = (await tester.runAsync(
          () => const WorkspaceService().openPath(root.path),
        ))!;
        controller.replaceWorkspace(refreshedWorkspace);
        await tester.pumpAndSettle();

        await openPopup(find.text('Parent'), buttons: kSecondaryButton);
        expect(nativeMenus.contains(l10n.pasteAfterTopic), isTrue);
        expect(nativeMenus.enabled(l10n.pasteAfterTopic), isFalse);

        if (nativeMenus.isOpen) {
          nativeMenus.close();
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        }
        await tester.pumpAndSettle();
        await openPopup(find.text('Loose'), buttons: kSecondaryButton);
        expect(nativeMenus.contains(l10n.cut), isTrue);
        await tester.pumpAndSettle();
        await nativeMenus.activate(l10n.cut);
        await tester.pumpAndSettle();
        await openPopup(find.text('Target'), buttons: kSecondaryButton);
        expect(nativeMenus.contains(l10n.pasteAsChildTopic), isTrue);
        expect(nativeMenus.enabled(l10n.pasteAsChildTopic), isTrue);
        expect(nativeMenus.contains(l10n.pasteAsChildTopic), isTrue);
        await tester.pumpAndSettle();
        await nativeMenus.activate(l10n.pasteAsChildTopic);
        await tester.pumpAndSettle();

        expect(
          controller.movedTopicPlacement,
          WritersideTopicCreatePlacement.child,
        );
        expect(controller.movedTopicSourcePath, [1]);
        expect(controller.movedTopicReferencePath, [2]);
        expect(nativeMenus.matching('Loose'), hasLength(1));
        final movedRoots = controller
            .state
            .workspace!
            .writersideModule!
            .instances
            .first
            .tocRoots;
        final targetNode = movedRoots.singleWhere(
          (node) => node.topicFileName == 'target.md',
        );
        expect(targetNode.children.single.topicFileName, 'loose.md');

        await openPopup(find.byTooltip(l10n.mainMenu));
        expect(nativeMenus.contains(l10n.export), isTrue);
        expect(nativeMenus.enabled(l10n.export), isTrue);
        await nativeMenus.activate(l10n.export);
        for (var index = 0; index < 20; index++) {
          await tester.pump(const Duration(milliseconds: 100));
          if (find.byType(BusyMarkModalEditorSurface).evaluate().isNotEmpty) {
            break;
          }
        }
        expect(find.byType(BusyMarkModalEditorSurface), findsOneWidget);
        expect(find.byType(BusyMarkModalEditorScaffold), findsOneWidget);
        expect(find.byType(BusyMarkComboRow<ExportFormat>), findsOneWidget);
        expect(find.byType(SegmentedButton<ExportFormat>), findsNothing);
        expect(nativeMenus.matching(l10n.pdfPageSize), hasLength(1));
        expect(nativeMenus.matching(l10n.pdfIncludePageNumbers), hasLength(1));
        await nativeMenus.activate(l10n.cancel);
        await tester.pumpAndSettle();

        await openPopup(find.byTooltip(l10n.actions));
        expect(nativeMenus.matching(l10n.tocSynchronize), hasLength(1));
        expect(nativeMenus.matching(l10n.newInstance), hasLength(1));
        expect(nativeMenus.matching(l10n.newTocLibrary), hasLength(1));
        expect(nativeMenus.matching(l10n.editInstance), hasLength(1));
        expect(nativeMenus.matching(l10n.openTocFile), hasLength(1));
        expect(nativeMenus.contains(l10n.export), isFalse);
        if (nativeMenus.isOpen) {
          nativeMenus.close();
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        }
        await tester.pumpAndSettle();

        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyE);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        for (var index = 0; index < 20; index++) {
          await tester.pump(const Duration(milliseconds: 100));
          if (find.byType(BusyMarkModalEditorSurface).evaluate().isNotEmpty) {
            break;
          }
        }
        expect(find.byType(BusyMarkModalEditorSurface), findsOneWidget);
        final formatRow = tester.widget<BusyMarkComboRow<ExportFormat>>(
          find.byType(BusyMarkComboRow<ExportFormat>),
        );
        expect(formatRow.title, l10n.exportFormat);
        expect(formatRow.values, ExportFormat.values);
        expect(formatRow.selected, ExportFormat.pdf);
        await nativeMenus.activate(l10n.cancel);
        await tester.pumpAndSettle();
        await openPopup(instanceSelectorTrigger, buttons: kSecondaryButton);
        await nativeMenus.activate(l10n.openTocFile);
        await tester.pumpAndSettle();
        expect(controller.openedFilePath, p.join(root.path, 'guide.tree'));
        expect(
          controller.requestedEditorMode,
          DocumentViewModePreference.source,
        );

        File(p.join(root.path, 'guide.tree')).writeAsStringSync(
          '<instance-profile id="guide" name="Guide" start-page="nested.md">'
          '<toc-element toc-title="Drag source"/>'
          '${[for (var i = 0; i < 40; i++) '<toc-element toc-title="Long $i"/>'].join()}'
          '<toc-element toc-title="Distant destination"/>'
          '</instance-profile>',
        );
        controller.replaceWorkspace(
          (await tester.runAsync(
            () => const WorkspaceService().openPath(root.path),
          ))!,
        );
        await tester.pumpAndSettle();
        controller.openedFilePath = null;
        await nativeMenus.activate('Drag source');
        await tester.pump(const Duration(milliseconds: 100));
        await nativeMenus.activate('Drag source');
        await tester.pumpAndSettle();
        expect(
          controller.openedFilePath,
          p.join(root.path, 'guide.tree'),
          reason: 'An empty-group double-click opens its source tree',
        );
        final viewport = tester.getRect(
          find.ancestor(
            of: find.text('Drag source'),
            matching: find.byType(ScrollablePositionedList),
          ),
        );
        final edge = Offset(viewport.center.dx, viewport.bottom - 16);
        final distant = find.text('Distant destination').hitTestable();
        expect(distant, findsNothing);
        final scrollDrag = await tester.startGesture(
          tester.getCenter(find.text('Drag source')),
          kind: PointerDeviceKind.mouse,
        );
        await scrollDrag.moveBy(const Offset(22, 0));
        await tester.pump();
        for (var step = 0; step < 60 && distant.evaluate().isEmpty; step++) {
          await scrollDrag.moveTo(edge + Offset(step.isEven ? 0 : 1, 0));
          await tester.pump(const Duration(milliseconds: 140));
        }
        expect(
          distant,
          findsOneWidget,
          reason:
              'Edge autoscroll reaches a destination outside the initial viewport',
        );
        await scrollDrag.moveTo(tester.getCenter(distant));
        await tester.pump(const Duration(milliseconds: 20));
        await scrollDrag.up();
        await tester.pumpAndSettle();
        expect(controller.dragRequest!.sources.single.sourcePath, [0]);
        expect(controller.dragRequest!.referencePath, [41]);
      },
    );
  }

  for (final longPath in [false, true]) {
    testWidgets(
      'Writerside topic rename uses Preview, Do Refactor, and shared entry points'
      '${longPath ? ' with long paths' : ''}',
      (tester) async {
        const yaruWindowChannel = MethodChannel('yaru_window');
        const yaruWindowEventsChannel = MethodChannel('yaru_window/events');
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(yaruWindowChannel, (call) async {
              if (call.method == 'state') return <String, Object?>{};
              return null;
            });
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              yaruWindowEventsChannel,
              (_) async => null,
            );
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            ..setMockMethodCallHandler(yaruWindowChannel, null)
            ..setMockMethodCallHandler(yaruWindowEventsChannel, null);
        });
        final binding = TestWidgetsFlutterBinding.ensureInitialized();
        binding.platformDispatcher.defaultRouteNameTestValue = '/workspace';
        await binding.setSurfaceSize(const Size(1440, 900));
        addTearDown(() async {
          binding.platformDispatcher.defaultRouteNameTestValue = '/';
          await binding.setSurfaceSize(null);
        });
        final temporary = Directory.systemTemp.createTempSync(
          'busymark-topic-rename-ui-',
        );
        final root = longPath
            ? (Directory(
                p.joinAll([
                  temporary.path,
                  for (var index = 0; index < 4; index++)
                    'long-project-segment-$index-with-readable-project-details',
                ]),
              )..createSync(recursive: true))
            : temporary;
        addTearDown(() {
          if (temporary.existsSync()) temporary.deleteSync(recursive: true);
        });
        final topics = Directory(p.join(root.path, 'topics'))..createSync();
        final configPath = p.join(root.path, 'writerside.cfg');
        final treePath = p.join(root.path, 'guide.tree');
        final topicPath = p.join(topics.path, 'guide.topic');
        final linksPath = p.join(topics.path, 'links.md');
        File(configPath).writeAsStringSync('''
<ihp version="2.0"><topics dir="topics"/><instance src="guide.tree"/></ihp>
''');
        File(treePath).writeAsStringSync('''
<instance-profile id="guide" start-page="guide.topic">
  <toc-element topic="guide.topic"/>
  <toc-element topic="links.md"/>
</instance-profile>
''');
        const topicSource =
            '<topic id="guide" title="Guide">'
            '<chapter id="install" title="Install"/>'
            '</topic>\n';
        File(topicPath).writeAsStringSync(topicSource);
        File(linksPath).writeAsStringSync('# Links\n\n[Guide](guide.topic)\n');
        final workspace = (await tester.runAsync(
          () => const WorkspaceService().openPath(root.path),
        ))!;
        final setupPlan = (await tester.runAsync(
          () => const WorkspaceService().prepareWritersideTopicRename(
            workspace,
            topicPath: topicPath,
            newFileName: 'setup.topic',
            topicModuleRoot: root.path,
          ),
        ))!;
        final controller =
            _MutableWorkspaceController(
                WorkspaceState(
                  workspace: workspace,
                  documentBuffers: [
                    DocumentBuffer(
                      id: 'fixture',
                      editorState: const DocumentEditorState(
                        mode: DocumentViewModePreference.source,
                      ),
                      filePath: workspace.activeFilePath,
                      text: topicSource,
                      lastSavedText: topicSource,
                      dirty: false,
                    ),
                  ],
                  activeBufferId: 'fixture',
                ),
              )
              ..topicRenamePlans['setup.topic'] = setupPlan
              ..simulateTopicRename = true;
        final container = workspaceTestContainer(
          overrides: [
            ..._smokeAccentOverrides,
            localSettingsStoreProvider.overrideWithValue(
              _MemorySettingsStore(),
            ),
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
        await tester.pump();
        for (var index = 0; index < 10; index++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        final nativeMenus = NativeMenuProbe(tester);
        if (!longPath) {
          await tester.sendKeyEvent(LogicalKeyboardKey.f9);
          await tester.pumpAndSettle();
          await _executeViewCommand(
            tester,
            BusyMarkCommandIds.elementProperties,
          );
          await tester.pumpAndSettle();
          final inspector = tester.widget<BusyMarkWritersideProperties>(
            find.byType(BusyMarkWritersideProperties),
          );
          inspector.onRenameTopic!();
          await tester.pumpAndSettle();
          expect(nativeMenus.matching(l10n.rename), hasLength(1));
          expect(
            container.read(appSettingsControllerProvider).sidebarVisible,
            isFalse,
          );
          await nativeMenus.activate(l10n.cancel);
          await tester.pumpAndSettle();
          inspector.onClose();
          await tester.pumpAndSettle();
          expect(find.byTooltip('Hide sidebar (F9)'), findsOneWidget);
          await tester.sendKeyEvent(LogicalKeyboardKey.f9);
          await tester.pumpAndSettle();
          expect(find.byTooltip('Show sidebar (F9)'), findsOneWidget);
          await tester.sendKeyEvent(LogicalKeyboardKey.f9);
          await tester.pumpAndSettle();
        }

        Future<void> openPopup(Finder anchor) async {
          await tester.tap(anchor, buttons: kSecondaryButton);
          await tester.pumpAndSettle();
        }

        Future<void> pressShiftF6() async {
          await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          await tester.sendKeyDownEvent(LogicalKeyboardKey.f6);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.f6);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
          await tester.pumpAndSettle();
        }

        Future<void> enterRename(String fileName) async {
          final field = find.descendant(
            of: find.byType(BusyMarkDialogShell),
            matching: find.byType(EditableText),
          );
          expect(field, findsOneWidget);
          await tester.enterText(field, fileName);
          await tester.pump();
        }

        await tester.tap(
          find.byTooltip('${l10n.sidebarViewMenu} (Ctrl+Shift+F9)'),
        );
        await tester.pumpAndSettle();
        await nativeMenus.activate(l10n.toc);
        await tester.pumpAndSettle();
        final firstRow = find.byKey(
          const ValueKey('workspace-sidebar-toc-row-0'),
        );
        await tester.tap(firstRow);
        await tester.pump();

        await pressShiftF6();
        expect(nativeMenus.matching(l10n.rename), hasLength(1));
        expect(nativeMenus.matching(l10n.preview), hasLength(1));
        expect(nativeMenus.matching(l10n.tocRefactorMenu), hasLength(1));
        await nativeMenus.activate(l10n.cancel);
        await tester.pumpAndSettle();
        expect(File(topicPath).readAsStringSync(), topicSource);

        await openPopup(firstRow);
        expect(nativeMenus.matching(l10n.renameTopicFile), hasLength(1));
        await nativeMenus.activate(l10n.renameTopicFile);
        await tester.pumpAndSettle();
        await enterRename('setup.topic');
        await nativeMenus.activate(l10n.preview);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(
          nativeMenus.matching(l10n.topicRenamePreviewTitle),
          hasLength(1),
          reason:
              'prepared=${controller.topicRenamePrepareCount}, '
              'error=${controller.state.message?.error}',
        );
        expect(nativeMenus.matching(l10n.doRefactor), hasLength(1));
        if (longPath) {
          final scrollable = find
              .descendant(
                of: find.byKey(const ValueKey('topic-rename-preview-scroll')),
                matching: find.byType(Scrollable),
              )
              .first;
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('topic-rename-affected-files')),
            400,
            scrollable: scrollable,
          );
          await tester.pumpAndSettle();
        }
        expect(nativeMenus.matching('guide.topic → setup.topic'), hasLength(1));
        expect(nativeMenus.matching('guide.tree'), hasLength(1));
        expect(nativeMenus.matching('links.md'), hasLength(1));
        expect(File(topicPath).readAsStringSync(), topicSource);
        expect(File(p.join(topics.path, 'setup.topic')).existsSync(), isFalse);

        if (longPath) {
          expect(tester.takeException(), isNull);
          await tester.ensureVisible(find.text('links.md'));
          await tester.pumpAndSettle();
          expect(find.text('links.md').hitTestable(), findsOneWidget);
          expect(find.text(l10n.doRefactor).hitTestable(), findsOneWidget);
          await nativeMenus.activate('links.md');
          await tester.pumpAndSettle();
          final scrollable = find
              .descendant(
                of: find.byKey(const ValueKey('topic-rename-preview-scroll')),
                matching: find.byType(Scrollable),
              )
              .first;
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('topic-rename-path-change')),
            -400,
            scrollable: scrollable,
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }

        controller.rejectTopicRename = true;
        await nativeMenus.activate(l10n.doRefactor);
        await tester.pump();
        expect(
          nativeMenus.matching(l10n.topicRenamePreviewTitle),
          hasLength(1),
        );
        expect(File(topicPath).readAsStringSync(), topicSource);
        expect(File(p.join(topics.path, 'setup.topic')).existsSync(), isFalse);

        controller.rejectTopicRename = false;
        controller.appliedTopicRenamePlan = null;
        controller.markWritersideProjectBufferDirty(
          path: linksPath,
          text: '# Links\n\nUnsaved after preview.\n',
          lastSavedText: File(linksPath).readAsStringSync(),
        );
        await nativeMenus.activate(l10n.doRefactor);
        await tester.pumpAndSettle();
        expect(nativeMenus.matching(l10n.topicRenamePreviewTitle), isEmpty);
        expect(controller.appliedTopicRenamePlan, isNull);
        expect(File(topicPath).readAsStringSync(), topicSource);
        expect(File(p.join(topics.path, 'setup.topic')).existsSync(), isFalse);

        controller.removeProjectDirtyBufferForTest();
        await openPopup(firstRow);
        await nativeMenus.activate(l10n.renameTopicFile);
        await tester.pumpAndSettle();
        await enterRename('setup.topic');
        await nativeMenus.activate(l10n.preview);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await nativeMenus.activate(l10n.doRefactor);
        await tester.pumpAndSettle();
        expect(controller.appliedTopicRenamePlan, same(setupPlan));
        expect(File(topicPath).readAsStringSync(), topicSource);
        expect(File(treePath).readAsStringSync(), contains('guide.topic'));
        expect(File(linksPath).readAsStringSync(), contains('(guide.topic)'));

        await tester.tap(
          find.byTooltip('${l10n.sidebarViewMenu} (Ctrl+Shift+F9)'),
        );
        await tester.pumpAndSettle();
        await nativeMenus.activate(l10n.files);
        await tester.pumpAndSettle();
        controller.appliedTopicRenamePlan = null;
        await openPopup(find.text('guide.topic').first);
        await nativeMenus.activate(l10n.renameTopicFile);
        await tester.pumpAndSettle();
        await enterRename('setup.topic');
        await nativeMenus.activate(l10n.tocRefactorMenu);
        await tester.pumpAndSettle();
        expect(controller.appliedTopicRenamePlan, same(setupPlan));

        await openPopup(find.text('guide.tree'));
        await nativeMenus.activate(l10n.rename);
        await tester.pumpAndSettle();
        expect(nativeMenus.matching(l10n.preview), isEmpty);
        expect(nativeMenus.matching(l10n.rename), isNotEmpty);
        await nativeMenus.activate(l10n.cancel);
        await tester.pumpAndSettle();

        await openPopup(find.text('guide.topic').first);
        await nativeMenus.activate(l10n.renameTopicFile);
        await tester.pumpAndSettle();
        expect(nativeMenus.matching(l10n.preview), hasLength(1));
        expect(nativeMenus.matching(l10n.tocRefactorMenu), hasLength(1));
        await nativeMenus.activate(l10n.cancel);
        await tester.pumpAndSettle();

        final sourceField = find.descendant(
          of: find.byType(BusyMarkSourceEditor),
          matching: find.byType(TextField),
        );
        expect(sourceField, findsOneWidget);
        await tester.tap(sourceField);
        final sourceController = tester
            .widget<TextField>(sourceField)
            .controller!;
        final sourceEditor = tester.widget<BusyMarkSourceEditor>(
          find.byType(BusyMarkSourceEditor),
        );
        controller.editorIndexOverride = const WritersideProjectIndex(
          symbols: [],
          references: [],
          diagnostics: [],
        );
        sourceEditor.onSymbolAction!(
          SourceSymbolAction.usages,
          topicSource.length - 1,
        );
        await tester.pumpAndSettle();
        expect(find.byType(BusyMarkDialogShell), findsOneWidget);
        expect(nativeMenus.matching(l10n.noResults), hasLength(1));
        expect(find.byType(AlertDialog), findsNothing);
        await nativeMenus.activate(l10n.close);
        await tester.pumpAndSettle();
        controller.editorIndexOverride = null;

        sourceEditor.onSymbolAction!(
          SourceSymbolAction.usages,
          topicSource.indexOf('guide') + 1,
        );
        await tester.pumpAndSettle();
        expect(nativeMenus.matching('${l10n.findUsages}: guide'), hasLength(1));
        expect(find.byType(BusyMarkDialogShell), findsOneWidget);
        expect(find.byType(BusyMarkActionRow), findsWidgets);
        expect(nativeMenus.matching('links.md'), isNotEmpty);
        await nativeMenus.activate(l10n.close);
        await tester.pumpAndSettle();

        sourceEditor.onSymbolAction!(
          SourceSymbolAction.rename,
          topicSource.indexOf('install') + 1,
        );
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField), 'invalid!');
        await nativeMenus.activate(l10n.rename);
        await tester.pumpAndSettle();
        expect(find.byType(BusyMarkDialogShell), findsOneWidget);
        expect(nativeMenus.matching(l10n.cannotRenameSymbol), hasLength(1));
        expect(find.byType(AlertDialog), findsNothing);
        expect(controller.state.activeText, topicSource);
        await nativeMenus.activate(l10n.close);
        await tester.pumpAndSettle();

        sourceController.selection = TextSelection.collapsed(
          offset: topicSource.indexOf('guide') + 1,
        );
        await pressShiftF6();
        expect(nativeMenus.matching(l10n.renameTopicFileInstead), hasLength(1));
        expect(controller.state.activeText, topicSource);
        expect(File(topicPath).readAsStringSync(), topicSource);
        await nativeMenus.activate(l10n.close);
        await tester.pumpAndSettle();

        await tester.tap(sourceField);
        sourceController.selection = TextSelection.collapsed(
          offset: topicSource.indexOf('install') + 1,
        );
        await pressShiftF6();
        expect(nativeMenus.matching('${l10n.rename}: install'), hasLength(1));
        expect(find.byType(BusyMarkModalEditorScaffold), findsOneWidget);
        expect(find.byType(Dialog), findsOneWidget);
        expect(find.byType(AlertDialog), findsNothing);
        await tester.tapAt(const Offset(1, 1));
        await tester.pump();
        expect(find.byType(BusyMarkModalEditorScaffold), findsOneWidget);
        await tester.enterText(find.byType(TextFormField), 'renamed-install');
        await nativeMenus.activate(l10n.rename);
        await tester.pumpAndSettle();
        expect(controller.state.activeText, contains('id="renamed-install"'));
        expect(controller.state.activeText, contains('id="guide"'));
      },
    );
  }

  testWidgets(
    'topic rename saves every dirty Writerside project source before planning',
    (tester) async {
      const yaruWindowChannel = MethodChannel('yaru_window');
      const yaruWindowEventsChannel = MethodChannel('yaru_window/events');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(yaruWindowChannel, (call) async {
            if (call.method == 'state') return <String, Object?>{};
            return null;
          });
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(yaruWindowEventsChannel, (_) async => null);
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockMethodCallHandler(yaruWindowChannel, null)
          ..setMockMethodCallHandler(yaruWindowEventsChannel, null);
      });
      final binding = TestWidgetsFlutterBinding.ensureInitialized();
      binding.platformDispatcher.defaultRouteNameTestValue = '/workspace';
      await binding.setSurfaceSize(const Size(1440, 900));
      addTearDown(() async {
        binding.platformDispatcher.defaultRouteNameTestValue = '/';
        await binding.setSurfaceSize(null);
      });

      final root = Directory.systemTemp.createTempSync(
        'busymark-topic-rename-dirty-project-',
      );
      addTearDown(() {
        if (root.existsSync()) root.deleteSync(recursive: true);
      });
      final topics = Directory(p.join(root.path, 'topics'))..createSync();
      File(p.join(root.path, 'writerside.cfg')).writeAsStringSync(
        '<ihp><topics dir="topics"/><instance src="guide.tree"/></ihp>\n',
      );
      const savedTree = '''
<instance-profile id="guide" start-page="guide.md">
  <toc-element topic="guide.md"/>
  <toc-element topic="notes.md"/>
  <toc-element topic="notes.topic"/>
</instance-profile>
''';
      const dirtyTree = '''
<instance-profile id="guide" start-page="guide.md">
  <toc-element topic="guide.md"/>
  <toc-element topic="guide.md"/>
  <toc-element topic="notes.md"/>
  <toc-element topic="notes.topic"/>
</instance-profile>
''';
      final tree = File(p.join(root.path, 'guide.tree'))
        ..writeAsStringSync(savedTree);
      final guide = File(p.join(topics.path, 'guide.md'))
        ..writeAsStringSync('# Guide\n');
      final markdown = File(p.join(topics.path, 'notes.md'))
        ..writeAsStringSync('# Notes\n');
      final xml = File(p.join(topics.path, 'notes.topic'))
        ..writeAsStringSync('<topic id="notes" title="Notes"/>\n');
      const workspaceService = WorkspaceService();
      final workspace = (await tester.runAsync(
        () => workspaceService.openPath(root.path),
      ))!;

      Future<DocumentBuffer> buffer(
        String id,
        File file,
        String saved,
        String current,
      ) async {
        final snapshot = (await tester.runAsync(
          () => workspaceService.fileSnapshot(file.path),
        ))!;
        return DocumentBuffer.file(
          id: id,
          filePath: file.path,
          text: saved,
          snapshot: snapshot,
          format: TextFormatMetadata.utf8Lf,
        ).edited(current);
      }

      final cleanGuide = await buffer('guide', guide, '# Guide\n', '# Guide\n');
      final dirtyMarkdown = await buffer(
        'markdown',
        markdown,
        '# Notes\n',
        '# Notes\n\n[Guide](guide.md)\n',
      );
      final dirtyXml = await buffer(
        'xml',
        xml,
        '<topic id="notes" title="Notes"/>\n',
        '<topic id="notes" title="Notes"><a href="guide.md">Guide</a></topic>\n',
      );
      final dirtyTreeBuffer = await buffer('tree', tree, savedTree, dirtyTree);
      tree.writeAsStringSync(dirtyTree);
      markdown.writeAsStringSync('# Notes\n\n[Guide](guide.md)\n');
      xml.writeAsStringSync(
        '<topic id="notes" title="Notes"><a href="guide.md">Guide</a></topic>\n',
      );
      final authoritativePlan = (await tester.runAsync(
        () => workspaceService.prepareWritersideTopicRename(
          workspace,
          topicPath: guide.path,
          newFileName: 'setup.md',
          topicModuleRoot: root.path,
        ),
      ))!;
      tree.writeAsStringSync(savedTree);
      markdown.writeAsStringSync('# Notes\n');
      xml.writeAsStringSync('<topic id="notes" title="Notes"/>\n');
      final controller =
          _MutableWorkspaceController(
              WorkspaceState(
                workspace: workspace.copyWith(
                  activeFilePath: guide.path,
                  openFilePaths: [
                    tree.path,
                    markdown.path,
                    xml.path,
                    guide.path,
                  ],
                ),
                documentBuffers: [
                  dirtyTreeBuffer,
                  dirtyMarkdown,
                  dirtyXml,
                  cleanGuide,
                ],
                activeBufferId: cleanGuide.id,
              ),
            )
            ..topicRenamePlans['setup.md'] = authoritativePlan
            ..simulateTopicRename = true;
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
      await tester.pump();
      for (var index = 0; index < 10; index++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await _chooseNativeSidebar(tester, l10n.toc);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('workspace-sidebar-toc-row-0')),
      );
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.f6);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.f6);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      final renameField = find.descendant(
        of: find.byType(BusyMarkDialogShell),
        matching: find.byType(EditableText),
      );
      await tester.enterText(renameField, 'setup.md');
      await tester.tap(find.text(l10n.tocRefactorMenu));
      await tester.pumpAndSettle();

      expect(find.text(l10n.unsavedChanges), findsOneWidget);
      for (final name in ['guide.tree', 'notes.md', 'notes.topic']) {
        expect(find.text(name), findsWidgets);
      }
      expect(controller.topicRenamePrepareCount, 0);
      await tester.tap(find.text(l10n.save));
      await tester.pumpAndSettle();

      expect(controller.topicRenamePrepareCount, 1);
      expect(tree.readAsStringSync(), dirtyTree);
      expect(markdown.readAsStringSync(), contains('(guide.md)'));
      expect(xml.readAsStringSync(), contains('href="guide.md"'));
      final prepared = controller.appliedTopicRenamePlan;
      expect(prepared, isNotNull);
      final plannedByPath = {
        for (final change in prepared!.changedFiles)
          p.basename(change.path): change.resultingSource,
      };
      for (final name in ['guide.tree', 'notes.md', 'notes.topic']) {
        expect(
          plannedByPath[name],
          contains('setup.md'),
          reason: '$name must be part of the clean-disk authoritative plan',
        );
      }
      expect(File(guide.path).existsSync(), isTrue);
      expect(File(p.join(topics.path, 'setup.md')).existsSync(), isFalse);
    },
  );
}
