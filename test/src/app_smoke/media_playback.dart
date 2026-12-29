part of '../app_smoke_test.dart';

void _registerMediaPlayback(AppLocalizationsEn l10n) {
  testWidgets('unlabelled audio in Preview retains its player and consent', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final harness = await _pumpSearchRegression(tester, {
      'a.md':
          '# Audio\n\n'
          '<audio controls preload="metadata" autoplay '
          'src="https://media.example.test/intro.wav"></audio>\n\n'
          '<audio autoplay src="https://media.example.test/hidden.wav"></audio>\n',
    }, mode: DocumentViewModePreference.preview);
    harness.container
        .read(searchSessionProvider.notifier)
        .close(restoreFocus: false);
    await tester.pumpAndSettle();

    Finder audioControl(String label) => find.byWidgetPredicate(
      (widget) =>
          widget is BusyMarkCompactIconButton &&
          widget.tooltip == label &&
          widget.semanticLabel == label,
    );
    final play = audioControl(l10n.audioPlay);
    expect(play, findsOneWidget);
    expect(find.text(l10n.audioRemotePermission), findsNothing);
    await tester.tap(play);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(l10n.audioRemotePermission), findsOneWidget);
    expect(find.text('https://media.example.test'), findsOneWidget);

    await tester.tap(find.text(l10n.cancel).last);
    await tester.pumpAndSettle();
    expect(audioControl(l10n.audioRetry), findsOneWidget);
    expect(
      harness.container.read(workspaceControllerProvider).isDirty,
      isFalse,
    );
  });

  testWidgets(
    'Editor toolbar inserts references and removing markup preserves the file',
    (tester) async {
      tester.view.physicalSize = const Size(1480, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final root = Directory.systemTemp.createTempSync(
        'busymark-audio-toolbar-',
      );
      addTearDown(() => root.deleteSync(recursive: true));
      final doc = File(p.join(root.path, 'notes.md'))
        ..writeAsStringSync('# Notes\n\nText.\n');
      final recordings = Directory(p.join(root.path, 'recordings'))
        ..createSync();
      final wav = encodeSpeechWave(
        SpeechPcm(Uint8List(4800), sampleRate: 24000),
      );
      final recording = File(p.join(recordings.path, 'Café & Intro#.wav'))
        ..writeAsBytesSync(wav);
      final savedDocument = File(p.join(root.path, 'new.md'));
      const picker = MethodChannel('busymark/save_chooser');
      var picks = 0;
      var savePicks = 0;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(picker, (
        call,
      ) async {
        if (call.method == 'save') {
          savePicks++;
          return savePicks == 1
              ? null
              : SaveDestination.inspect(savedDocument.path).chooserReview;
        }
        expect(call.method, 'open');
        expect(call.arguments['filterLabel'], l10n.audio);
        expect(call.arguments['patterns'], containsAll(['*.wav', '*.WAV']));
        picks++;
        return picks == 1 ? null : recording.path;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          picker,
          null,
        ),
      );
      final settings = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(
              autoSave: false,
              documentViewMode: DocumentViewModePreference.editor,
            )
            .toJson();
      final container = workspaceTestContainer(
        overrides: [
          ..._smokeAccentOverrides,
          startupPathProvider.overrideWithValue(doc.path),
          workspaceFileMonitorProvider.overrideWith(
            (ref) => _SearchTestFileMonitor(),
          ),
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
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const BusyMarkApp(),
        ),
      );
      final button = find.byKey(const ValueKey('wysiwyg-insert-audio'));
      WorkspaceState state() => container.read(workspaceControllerProvider);
      final controller = container.read(workspaceControllerProvider.notifier);
      await _waitForSearchCondition(tester, () => button.evaluate().isNotEmpty);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text(l10n.audioChooseFile), findsOneWidget);
      await tester.tap(find.text(l10n.audioChooseFile));
      await _waitForSearchCondition(tester, () => picks == 1);
      expect(state().isDirty, isFalse);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.audioChooseFile));
      const reference = 'recordings/Caf%C3%A9%20%26%20Intro%23.wav';
      await _waitForSearchCondition(
        tester,
        () => state().activeBuffer!.text.contains(reference),
      );
      expect(state().isDirty, isTrue);
      expect(picks, 2);
      expect(
        root
            .listSync(recursive: true)
            .whereType<File>()
            .map((file) => file.path),
        unorderedEquals([doc.path, recording.path]),
      );
      expect(controller.undoActiveBuffer(), isTrue);
      expect(state().activeBuffer!.text, doc.readAsStringSync());
      expect(recording.readAsBytesSync(), wav);
      expect(controller.redoActiveBuffer(), isTrue);
      expect(state().activeBuffer!.text, contains(reference));
      await tester.pumpAndSettle();

      final menus = NativeMenuProbe(tester);
      final options = find.byTooltip(l10n.audioOptions);
      Future<void> openOptions() async {
        await tester.ensureVisible(options);
        await tester.tap(options);
        await _waitForSearchCondition(tester, () => menus.isOpen);
      }

      await openOptions();
      expect(menus.contains(l10n.audioExternalOpen), isTrue);
      expect(menus.contains(l10n.audioShowFolder), isTrue);
      await menus.choose('${l10n.editHtml}…');
      final editField = find.descendant(
        of: find.byType(BusyMarkDialogShell),
        matching: find.byType(EditableText),
      );
      final originalAudio = tester
          .widget<EditableText>(editField)
          .controller
          .text;
      await tester.enterText(editField, '<audio>');
      await tester.tap(find.widgetWithText(BusyMarkDialogButton, l10n.apply));
      await tester.pumpAndSettle();
      expect(find.text(l10n.audioInvalidMarkup), findsOneWidget);
      await tester.tap(find.widgetWithText(BusyMarkDialogButton, l10n.cancel));
      await tester.pumpAndSettle();
      expect(state().activeBuffer!.text, contains(originalAudio));

      await openOptions();
      await menus.choose(l10n.audioRemove);
      await _waitForSearchCondition(
        tester,
        () => !state().activeBuffer!.text.contains(reference),
      );
      expect(recording.readAsBytesSync(), wav);
      expect(controller.undoActiveBuffer(), isTrue);
      expect(state().activeBuffer!.text, contains(originalAudio));
      expect(controller.redoActiveBuffer(), isTrue);
      await tester.pumpAndSettle();

      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      final field = find.descendant(
        of: find.byType(BusyMarkDialogShell),
        matching: find.byType(EditableText),
      );
      await tester.enterText(
        field,
        'https://media.example.test/intro.mp3?x=1&y=2#t=3',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await _waitForSearchCondition(
        tester,
        () => state().activeBuffer!.text.contains('intro.mp3?x=1&amp;y=2#t=3'),
      );
      expect(find.text(l10n.audioRemotePermission), findsNothing);
      expect(picks, 2);

      bool? created;
      unawaited(
        controller.createMarkdownFile().then((result) => created = result),
      );
      await _waitForSearchCondition(tester, () => created != null);
      expect(created, isTrue);
      await tester.pumpAndSettle();
      final untitled = state().activeBuffer!;
      Future<void> chooseLocal() async {
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.audioChooseFile));
      }

      await chooseLocal();
      await _waitForSearchCondition(tester, () => savePicks == 1);
      await tester.pumpAndSettle();
      expect(state().activeBuffer!.filePath, isNull);
      expect(state().activeBuffer!.text, untitled.text);
      expect(savedDocument.existsSync(), isFalse);
      await chooseLocal();
      await _waitForSearchCondition(
        tester,
        () =>
            state().activeBuffer!.filePath == savedDocument.path &&
            state().activeBuffer!.text.contains(reference),
      );
      expect(state().activeBuffer!.opening, same(untitled.opening));
      expect(savedDocument.readAsStringSync(), isNot(contains('<audio')));
      expect(recording.readAsBytesSync(), wav);
    },
  );

  for (final (view, fileSelection) in [
    for (final view in [
      DocumentViewModePreference.source,
      DocumentViewModePreference.editor,
    ]) ...[
      (view, null),
      (view, const TextSelection(baseOffset: 13, extentOffset: 7)),
      (view, const TextSelection.collapsed(offset: 7)),
    ],
  ]) {
    final pasteDescription = switch (fileSelection) {
      null => 'structured audio paste',
      TextSelection(isCollapsed: true) => 'audio file paste at the caret',
      _ => 'audio file paste over a selection',
    };
    testWidgets(
      '$pasteDescription resumes at its captured target after first save in ${view.name}',
      (tester) async {
        final root = Directory.systemTemp.createTempSync(
          'busymark-audio-paste-',
        );
        addTearDown(() => root.deleteSync(recursive: true));
        final origin = Directory(p.join(root.path, 'original'))..createSync();
        final target = Directory(p.join(root.path, 'dest'))..createSync();
        final wave = encodeSpeechWave(
          SpeechPcm(Uint8List(4800), sampleRate: 24000),
        );
        final recording = File(p.join(origin.path, 'recording.wav'))
          ..writeAsBytesSync(wave);
        final sourcePath = p.join(origin.path, 'source.md');
        File(sourcePath).writeAsStringSync('# Existing workspace\n');
        final saved = File(p.join(target.path, 'new.md'));
        final staleDestination = File(p.join(target.path, 'stale.md'));
        final settings = _MemorySettingsStore()
          ..value = AppSettings.defaults()
              .copyWith(autoSave: false, documentViewMode: view)
              .toJson();
        final container = workspaceTestContainer(
          overrides: [
            ..._smokeAccentOverrides,
            startupPathProvider.overrideWithValue(sourcePath),
            localSettingsStoreProvider.overrideWithValue(settings),
            workspaceFileMonitorProvider.overrideWith(
              (ref) => _SearchTestFileMonitor(),
            ),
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
        final messenger = tester.binding.defaultBinaryMessenger;
        const picker = MethodChannel('busymark/save_chooser');
        const clipboard = MethodChannel(richClipboardChannelName);
        var clipboardData = <String, Object?>{
          if (fileSelection != null) ...{
            'text': recording.uri.toString(),
            'generation': 1,
          },
        };
        var fileReads = 0;
        if (fileSelection != null) {
          const assetInput = MethodChannel('com.busymark.app/asset_input');
          messenger.setMockMethodCallHandler(assetInput, (call) async {
            expect(call.method, 'readClipboardImageFiles');
            fileReads++;
            return clipboardData['generation'] == 1 ? [recording.path] : [];
          });
          addTearDown(
            () => messenger.setMockMethodCallHandler(assetInput, null),
          );
        }
        var reads = 0;
        messenger.setMockMethodCallHandler(clipboard, (call) async {
          if (call.method == 'write') {
            clipboardData = Map<String, Object?>.from(call.arguments as Map);
            return true;
          }
          expect(call.method, 'read');
          reads++;
          return clipboardData;
        });
        addTearDown(() => messenger.setMockMethodCallHandler(clipboard, null));
        var saves = 0;
        final staleSave = Completer<Object?>();
        messenger.setMockMethodCallHandler(picker, (call) async {
          expect(call.method, 'save');
          saves++;
          if (saves == 1) return null;
          if (saves == 2) return staleSave.future;
          clipboardData = {
            'text': 'New clipboard contents after Save As opened',
            'generation': 2,
          };
          return SaveDestination.inspect(saved.path).chooserReview;
        });
        addTearDown(() => messenger.setMockMethodCallHandler(picker, null));

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const BusyMarkApp(),
          ),
        );
        final controller = container.read(workspaceControllerProvider.notifier);
        DocumentBuffer? active() =>
            container.read(workspaceControllerProvider).activeBuffer;
        await _waitForSearchCondition(
          tester,
          () => active()?.filePath == sourcePath,
        );
        final existing = active()!;
        unawaited(controller.createMarkdownFile());
        await _waitForSearchCondition(
          tester,
          () => active() != null && active()!.filePath == null,
        );
        controller.updateActiveEditorMode(view);
        await tester.pumpAndSettle();
        final field = find.byType(TextField).last;
        final inputText = fileSelection?.isCollapsed == false
            ? 'Before DELETE After'
            : 'Before After';
        final selection =
            fileSelection ?? const TextSelection.collapsed(offset: 7);
        await tester.enterText(field, inputText);
        await _waitForSearchCondition(
          tester,
          () => active()?.text.trim() == inputText,
        );
        tester.widget<TextField>(field).controller!.selection = selection;
        await tester.pumpAndSettle();
        final original = active()!;
        final stamp = fileSelection == null
            ? File(
                'test/fixtures/writerside/basic_project/images/logo.png',
              ).copySync(p.join(origin.path, 'stamp.png'))
            : null;
        if (stamp != null) {
          const copied =
              'Captured <audio controls src="recording.wav#t=1"></audio> '
              '![Stamp](stamp.png) text.';
          final parsed = const MarkdownParser()
              .parse(
                filePath: sourcePath,
                source: copied,
                validateLocalReferences: false,
              )
              .busyDocument;
          final fragment = WysiwygClipboardFragment(
            mode: parsed.mode,
            sourcePath: sourcePath,
            mediaPaths: {
              'recording.wav#t=1': recording.path,
              'stamp.png': stamp.path,
            },
            blocks: [
              for (final block in parsed.blocks)
                BusyWysiwygStyledBlock(
                  kind: block.kind,
                  text: block.plainText,
                  ranges: const [],
                  completeBlock: block,
                ),
            ],
          );
          expect(
            await busyMarkRichClipboardService.write(
              RichClipboardData(
                text: copied,
                richFragment: fragment.encode(),
                mediaBytes: {'stamp.png': stamp.readAsBytesSync()},
              ),
            ),
            isTrue,
          );
        }

        Future<void> paste() async {
          await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
          await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        }

        await paste();
        await _waitForSearchCondition(tester, () => saves == 1);
        await tester.pumpAndSettle();
        expect(active()?.text, original.text);
        expect(saved.existsSync(), isFalse);
        expect(target.listSync(), isEmpty);

        await paste();
        await _waitForSearchCondition(tester, () => saves == 2);
        unawaited(controller.activateDocumentBuffer(existing.id));
        await _waitForSearchCondition(
          tester,
          () => active()?.id == existing.id,
        );
        staleSave.complete(
          SaveDestination.inspect(staleDestination.path).chooserReview,
        );
        await tester.pumpAndSettle();
        expect(active()?.text, existing.text);
        expect(target.listSync(), isEmpty);

        unawaited(controller.activateDocumentBuffer(original.id));
        await _waitForSearchCondition(
          tester,
          () => active()?.id == original.id,
        );
        await tester.pumpAndSettle();
        expect(active()?.text, original.text);
        await tester.showKeyboard(field);
        tester.widget<TextField>(field).controller!.selection = selection;
        await tester.pumpAndSettle();

        await paste();
        final reference = fileSelection == null
            ? '../original/recording.wav#t=1'
            : '../original/recording.wav';
        await _waitForSearchCondition(
          tester,
          () => active()?.text.contains(reference) == true,
          debugState: () =>
              'saves=$saves reads=$reads path=${active()?.filePath} text=${active()?.text}',
        );
        expect(saves, 3);
        expect(reads, fileSelection == null ? 3 : 6);
        expect(fileReads, fileSelection == null ? 0 : 3);
        expect(active()?.filePath, saved.path);
        expect(active()?.opening, same(original.opening));
        if (fileSelection == null) {
          expect(active()?.text, contains('Before Captured'));
          expect(active()?.text, contains('text.After'));
        } else {
          expect(
            active()?.text,
            matches(
              RegExp(
                r'^Before\s+<audio controls preload="none" '
                r'src="\.\./original/recording\.wav"></audio>\s*After\s*$',
              ),
            ),
          );
        }
        expect(active()?.text, isNot(contains('New clipboard contents')));
        expect(saved.readAsStringSync(), original.text);
        final published = target
            .listSync(recursive: true)
            .whereType<File>()
            .toList();
        expect(
          published
              .where(
                (file) =>
                    ['.md', '.wav', '.png'].contains(p.extension(file.path)),
              )
              .map((file) => p.basename(file.path)),
          unorderedEquals(['new.md', if (stamp != null) 'stamp.png']),
        );
        if (stamp != null) {
          expect(
            published
                .singleWhere((file) => p.basename(file.path) == 'stamp.png')
                .readAsBytesSync(),
            stamp.readAsBytesSync(),
          );
        }
        expect(recording.readAsBytesSync(), wave);
        expect(controller.undoActiveBuffer(), isTrue);
        expect(active()?.text, original.text);
      },
    );
  }

  for (final view in [
    DocumentViewModePreference.source,
    DocumentViewModePreference.editor,
  ]) {
    testWidgets('Read Aloud uses only the captured ${view.name} selection', (
      tester,
    ) async {
      final harness = await _pumpSearchRegression(tester, {
        'a.md':
            'Before selected words.\n\nSecond paragraph here.\n\nUnselected text.\n',
      }, mode: view);
      harness.container
          .read(searchSessionProvider.notifier)
          .close(restoreFocus: false);
      await harness.container
          .read(appSettingsControllerProvider.notifier)
          .setSpeechPreferences(
            const SpeechPreferences(backend: SpeechBackend.gemini),
          );
      await tester.pumpAndSettle();
      final menus = NativeMenuProbe(tester);
      final fields = find.byType(TextField);
      final field = fields.first;
      await tester.tap(field);
      await tester.showKeyboard(field);
      final input = tester.widget<TextField>(field).controller!;
      input.selection = const TextSelection.collapsed(offset: 7);
      await tester.pump();
      Future<void> openMenu() async {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.f10);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await _waitForSearchCondition(tester, () => menus.isOpen);
      }

      await openMenu();
      expect(menus.contains(l10n.insertAudio), isFalse);
      expect(menus.contains(l10n.readAloud), isFalse);
      menus.close();
      await tester.pumpAndSettle();

      input.selection = const TextSelection(baseOffset: 15, extentOffset: 7);
      await tester.pump();
      await openMenu();
      expect(menus.contains(l10n.insertAudio), isFalse);
      await menus.choose(l10n.readAloud, settle: false);
      await _waitForSearchCondition(
        tester,
        () => find.text(l10n.speechNarrationPreview).evaluate().isNotEmpty,
      );
      expect(find.widgetWithText(SelectableText, 'selected'), findsOneWidget);
      expect(
        find.widgetWithText(SelectableText, 'Before selected words.'),
        findsNothing,
      );
      await tester.tap(find.widgetWithText(BusyMarkDialogButton, l10n.close));
      await tester.pumpAndSettle();

      if (view == DocumentViewModePreference.editor) {
        final start = tester.getTopLeft(field) + const Offset(3, 6);
        final end = tester.getTopLeft(fields.at(1)) + const Offset(65, 6);
        final drag = await tester.startGesture(
          end,
          kind: PointerDeviceKind.mouse,
        );
        await drag.moveTo(start);
        await drag.up();
        await tester.pump();
        await openMenu();
        await menus.choose(l10n.readAloud, settle: false);
        await _waitForSearchCondition(
          tester,
          () => find.text(l10n.speechNarrationPreview).evaluate().isNotEmpty,
        );
        final preview = tester.widget<SelectableText>(
          find.descendant(
            of: find.byType(BusyMarkDialogShell),
            matching: find.byType(SelectableText),
          ),
        );
        expect(preview.data, startsWith('Before selected words.\n\nSec'));
        expect(preview.data, isNot(contains('paragraph here.')));
        expect(preview.data, isNot(contains('Unselected text.')));
        await tester.tap(find.widgetWithText(BusyMarkDialogButton, l10n.close));
        await tester.pumpAndSettle();
      }
    });
  }

  testWidgets('Read Aloud keeps selected prose across atomic Editor blocks', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final harness = await _pumpSearchRegression(tester, {
      'a.md':
          'First selected paragraph.\n\n---\n\n'
          '<audio controls src="sample.wav"></audio>\n\n'
          '![Image description](missing.png)\n\n'
          '| Name | Value |\n| --- | --- |\n| Sample | Forty-two |\n\n'
          'Last selected paragraph.\n\nOutside the selection.\n',
    }, mode: DocumentViewModePreference.editor);
    harness.container
        .read(searchSessionProvider.notifier)
        .close(restoreFocus: false);
    await tester.pumpAndSettle();
    final menus = NativeMenuProbe(tester);
    final first = find.widgetWithText(TextField, 'First selected paragraph.');
    final last = find.widgetWithText(TextField, 'Last selected paragraph.');
    final editor = tester.state<BusyMarkWysiwygEditorState>(
      find.byType(BusyMarkWysiwygEditor),
    );

    Future<String> preview() async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.f10);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await _waitForSearchCondition(tester, () => menus.isOpen);
      expect(menus.contains(l10n.readAloud), isTrue);
      expect(menus.contains(l10n.insertAudio), isFalse);
      await menus.choose(l10n.readAloud, settle: false);
      await _waitForSearchCondition(
        tester,
        () => find.text(l10n.speechNarrationPreview).evaluate().isNotEmpty,
      );
      final text = tester
          .widget<SelectableText>(
            find.descendant(
              of: find.byType(BusyMarkDialogShell),
              matching: find.byType(SelectableText),
            ),
          )
          .data!;
      await tester.tap(find.widgetWithText(BusyMarkDialogButton, l10n.close));
      await tester.pumpAndSettle();
      return text;
    }

    final drag = await tester.startGesture(
      tester.getTopLeft(last) + const Offset(67, 6),
      kind: PointerDeviceKind.mouse,
    );
    await drag.moveTo(tester.getTopLeft(first) + const Offset(49, 6));
    await drag.up();
    await tester.pump();
    final partial = editor.narrationSelection()!;
    expect(
      partial.documentSource.substring(
        partial.selectionStart,
        partial.selectionEnd,
      ),
      allOf(isNot(startsWith('First')), isNot(endsWith('paragraph.'))),
    );
    final selected = await preview();
    expect(selected, contains('Image description'));
    expect(selected, contains('Forty-two'));
    expect(selected, isNot(contains('sample.wav')));
    expect(selected, isNot(contains('Outside the selection.')));

    await tester.tap(first);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    final whole = await preview();
    expect(whole, startsWith('First selected paragraph.'));
    expect(whole, endsWith('Outside the selection.'));
  });

  testWidgets('Read Aloud requires another scope for an unmapped selection', (
    tester,
  ) async {
    final harness = await _pumpSearchRegression(tester, {
      'a.md': 'Outside the selection.\n',
    });
    harness.container
        .read(searchSessionProvider.notifier)
        .close(restoreFocus: false);
    await tester.pumpAndSettle();
    final menus = NativeMenuProbe(tester);
    await tester.tap(find.byTooltip(l10n.mainMenu));
    await _waitForSearchCondition(tester, () => menus.isOpen);
    // Simulate a captured range from an earlier, longer buffer while the
    // native menu owns focus. It cannot address the current source.
    final controller = harness.container.read(
      workspaceControllerProvider.notifier,
    );
    final buffer = harness.container
        .read(workspaceControllerProvider)
        .activeBuffer!;
    controller.updateActiveEditorState(
      buffer.editorState.copyWith(
        selection: TextSelection(
          baseOffset: 1,
          extentOffset: buffer.text.length + 8,
        ),
      ),
    );
    await menus.choose(l10n.readAloud, settle: false);
    await _waitForSearchCondition(
      tester,
      () => find.text(l10n.speechNarrationPreview).evaluate().isNotEmpty,
    );
    expect(find.textContaining(l10n.speechSelectionUnmapped), findsOneWidget);
    expect(
      find.widgetWithText(SelectableText, l10n.speechNoText),
      findsOneWidget,
    );
    expect(
      tester
          .widget<BusyMarkDialogButton>(
            find.widgetWithText(BusyMarkDialogButton, l10n.audioPlay),
          )
          .onPressed,
      isNull,
    );

    await tester.tap(find.text(l10n.speechScope));
    await _waitForSearchCondition(tester, () => menus.isOpen);
    await menus.choose(l10n.speechDocument, settle: false);
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(SelectableText, l10n.speechNoText),
      findsNothing,
    );
    expect(find.textContaining(l10n.speechSelectionUnmapped), findsNothing);
    await tester.tap(find.widgetWithText(BusyMarkDialogButton, l10n.close));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'workspace selectors reveal the sidebar and follow configured bindings',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final harness = await _pumpSearchRegression(tester, {
        'a.md': '# Heading\n\nDocument text\n',
      });
      final container = harness.container;
      container.read(searchSessionProvider.notifier).close(restoreFocus: false);
      await tester.pumpAndSettle();
      final menus = NativeMenuProbe(tester);
      final settings = container.read(appSettingsControllerProvider.notifier);
      await settings.setSidebarVisible(false);
      await tester.pumpAndSettle();
      final source = _searchSourceController(tester);
      final before = source.text;
      // Retain the live Linux Num Lock state through default and remapped
      // selector commands, including the hidden-sidebar reveal.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.numLock);
      Future<void> chord(
        LogicalKeyboardKey key, {
        bool control = true,
        bool shift = true,
        bool expectMenu = false,
      }) async {
        if (control) {
          await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        }
        if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyDownEvent(key);
        if (expectMenu) {
          await pumpUntil(
            tester,
            () => menus.isOpen,
            operation: 'open the selector while the shortcut is held',
          );
          final presentations = menus.packets.length;
          await tester.sendKeyRepeatEvent(key);
          await tester.pumpAndSettle();
          expect(menus.packets, hasLength(presentations));
        }
        await tester.sendKeyUpEvent(key);
        if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        if (control) {
          await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        }
        await tester.pumpAndSettle();
      }

      await chord(LogicalKeyboardKey.f10, expectMenu: true);
      expect(menus.isOpen, isTrue);
      expect(
        container.read(appSettingsControllerProvider).sidebarVisible,
        isFalse,
      );
      expect(menus.contains('Reading'), isTrue);
      menus.close();
      await tester.pumpAndSettle();

      await chord(LogicalKeyboardKey.f9, expectMenu: true);
      expect(menus.isOpen, isTrue);
      expect(
        container.read(appSettingsControllerProvider).sidebarVisible,
        isTrue,
      );
      expect(menus.packets.last['focusFirst'], isTrue);
      final expected = {
        'Files': 'F',
        'Commit': 'C',
        'Git Log': 'G',
        'Outline': 'O',
        'Local History': 'L',
        'Clipboard History': 'B',
        'References': 'R',
        'Recent': 'E',
        'Bookmarks': 'M',
      };
      expect({
        for (final e in menus.entries) e['label']: e['mnemonic'],
      }, expected);
      expect(container.read(gitWorkspaceSnapshotProvider), isNull);
      expect(menus.enabled('Commit'), isTrue);
      expect(menus.enabled('Git Log'), isTrue);
      expect(menus.enabled('Files'), isTrue);
      menus.close();
      await tester.pumpAndSettle();
      expect(find.byTooltip('Sidebar view (Ctrl+Shift+F9)'), findsOneWidget);
      expect(find.byTooltip('Hide sidebar (F9)'), findsOneWidget);
      await chord(LogicalKeyboardKey.f10, expectMenu: true);
      expect(menus.isOpen, isTrue);
      expect(
        {for (final e in menus.entries) e['label']: e['mnemonic']},
        {'Editor': 'E', 'Source': 'S', 'Reading': 'R', 'Dual': 'D'},
      );
      await menus.choose('Dual');
      expect(
        container.read(appSettingsControllerProvider).documentViewMode,
        DocumentViewModePreference.split,
      );
      for (final key in [
        'workspace-sidebar-view-menu',
        'workspace-content-view-menu',
      ]) {
        expect(
          tester
              .widget<BusyMarkHeaderPopupMenuButton>(find.byKey(ValueKey(key)))
              .icon,
          BusyMarkGlyphs.sidebarViews,
        );
      }
      final keymap = container.read(keymapControllerProvider.notifier);
      for (final assignment in [
        (
          BusyMarkCommandIds.sidebarViewSelector,
          const BusyMarkKeyBinding(LogicalKeyboardKey.f6),
        ),
        (
          BusyMarkCommandIds.contentViewSelector,
          const BusyMarkKeyBinding(LogicalKeyboardKey.f8),
        ),
        (
          BusyMarkCommandIds.toggleSidebar,
          const BusyMarkKeyBinding(LogicalKeyboardKey.f12),
        ),
      ]) {
        final result = await keymap.update(
          assignment.$1,
          assignment.$2,
          expected: container
              .read(appSettingsControllerProvider)
              .shortcutOverrides,
        );
        expect(result.status, KeymapUpdateStatus.saved);
      }
      await tester.pumpAndSettle();
      expect(find.byTooltip('Sidebar view (F6)'), findsOneWidget);
      expect(find.byTooltip('Content view (F8)'), findsOneWidget);
      expect(find.byTooltip('Hide sidebar (F12)'), findsOneWidget);
      await chord(LogicalKeyboardKey.f9);
      expect(menus.isOpen, isFalse);
      await chord(LogicalKeyboardKey.f10);
      expect(menus.isOpen, isFalse);
      await chord(
        LogicalKeyboardKey.f6,
        control: false,
        shift: false,
        expectMenu: true,
      );
      expect(menus.isOpen, isTrue);
      menus.close();
      await tester.pumpAndSettle();
      await chord(
        LogicalKeyboardKey.f8,
        control: false,
        shift: false,
        expectMenu: true,
      );
      expect(menus.isOpen, isTrue);
      menus.close();
      await tester.pumpAndSettle();
      for (final key in [
        LogicalKeyboardKey.digit1,
        LogicalKeyboardKey.digit2,
        LogicalKeyboardKey.digit3,
        LogicalKeyboardKey.digit4,
        LogicalKeyboardKey.digit5,
        LogicalKeyboardKey.digit6,
      ]) {
        await chord(key, shift: false);
        if (key.keyId <= LogicalKeyboardKey.digit4.keyId) await chord(key);
      }
      expect(menus.isOpen, isFalse);
      expect(
        container.read(appSettingsControllerProvider).documentViewMode,
        DocumentViewModePreference.split,
      );
      expect(container.read(workspaceControllerProvider).activeText, before);
      expect(
        HardwareKeyboard.instance.physicalKeysPressed,
        contains(PhysicalKeyboardKey.numLock),
      );
      await tester.sendKeyUpEvent(LogicalKeyboardKey.numLock);
    },
  );
}
