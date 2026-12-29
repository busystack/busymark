import '../support/workspace_providers.dart';
import 'dart:async';
import 'dart:io';

import 'package:busymark/src/core/path_utils.dart';
import 'package:busymark/src/core/save_destination.dart';
import 'package:busymark/src/core/linux_file_identity.dart';
import 'package:busymark/src/core/atomic_file_writer.dart';
import 'package:busymark/src/writerside/writerside_project.dart';
import 'package:busymark/src/markup/writerside_editing_adapter.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_document_controller.dart';
import 'package:busymark/src/app/wysiwyg_commands.dart';

import 'package:busymark/src/markdown/markdown_parser.dart';
import 'package:busymark/src/markup/markdown_model.dart';

import 'package:busymark/src/app/app_settings.dart';
import 'package:busymark/src/core/busymark_exception.dart';
import 'package:busymark/src/core/source_span.dart';
import 'package:busymark/src/document/wysiwyg_session_state.dart';
import 'package:busymark/src/local_history/local_history_controller.dart';
import 'package:busymark/src/local_history/local_history_models.dart';
import 'package:busymark/src/local_history/local_history_store.dart';
import 'package:busymark/src/markup/busymark_document.dart';
import 'package:busymark/src/preview/preview_model.dart';
import 'package:busymark/src/document/document_buffer.dart';
import 'package:busymark/src/document/text_format_metadata.dart';
import 'package:busymark/src/workspace/recovery_persistence.dart';
import 'package:busymark/src/workspace/session_persistence.dart';
import 'package:busymark/src/workspace/workspace_controller.dart';
import 'package:busymark/src/workspace/workspace_file_monitor.dart';
import 'package:busymark/src/document/workspace_message.dart';
import 'package:busymark/src/document/workspace_model.dart';
import 'package:busymark/src/workspace/workspace_service.dart';
import 'package:busymark/src/writerside/writerside_project_creator.dart';
import 'package:busymark/src/writerside/writerside_instance_service.dart';
import 'package:busymark/src/writerside/writerside_model.dart';
import '../support/writerside_responsiveness.dart' as responsiveness;
import 'package:busymark/src/writerside/writerside_topic_creator.dart';
import 'package:busymark/src/writerside/writerside_topic_file_editor.dart';
import 'package:busymark/src/writerside/writerside_topic_removal_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

void main() {
  test(
    'conditional save exchange cannot retarget the authoring buffer',
    () async {
      final root = await Directory.systemTemp.createTemp('save-monitor-owner-');
      addTearDown(() => root.delete(recursive: true));
      final file = await File(
        p.join(root.path, 'note.md'),
      ).writeAsString('old');
      final monitor = _ControlledFileMonitor();
      final service = WorkspaceService(
        beforeDisplacedValidation: (target, displaced) async {
          monitor.emitEvent(
            classifyWorkspaceFileMonitorEvent(
              FileSystemMoveEvent(target, false, displaced),
              openFilePaths: {target},
              workspaceRoot: true,
            )!,
          );
          await Future<void>.delayed(const Duration(milliseconds: 100));
        },
      );
      final harness = await _createControllerHarness(
        service: service,
        fileMonitor: monitor,
      );
      await harness.settingsController.setAutoSave(false);
      final controller = harness.controller;
      await controller.openPath(file.path);
      final id = controller.state.activeBuffer!.id;
      controller.updateActiveText('saved');
      expect(await controller.saveActive(), isTrue);
      expect(controller.state.activeBuffer!.id, id);
      expect(controller.state.activeBuffer!.filePath, file.path);
      expect(controller.state.activeBuffer!.isDirty, isFalse);
      expect(await file.readAsString(), 'saved');
    },
  );

  for (final route in ['manual', 'all', 'auto']) {
    test(
      '$route save retains editor and both external versions on final publication race',
      () async {
        final root = await Directory.systemTemp.createTemp(
          'controller-save-race-',
        );
        addTearDown(() => root.delete(recursive: true));
        final file = File(p.join(root.path, 'note.md'))..writeAsStringSync('E');
        String? recovery;
        final service = WorkspaceService(
          beforeNewFilePublish: (target) async {
            await File(target).writeAsString('A');
          },
          beforeDisplacedValidation: (target, displaced) async {
            recovery = displaced;
            await File(target).writeAsString('B');
          },
        );
        final harness = await _createControllerHarness(service: service);
        await harness.settingsController.setAutoSave(route == 'auto');
        final controller = harness.controller;
        await controller.openPath(file.path);
        controller.updateActiveText('S');
        if (route == 'manual') {
          expect(await controller.saveActive(), isFalse);
        } else if (route == 'all') {
          final result = await controller.saveAll();
          expect(result.conflictBufferIds, [controller.state.activeBuffer!.id]);
          expect(result.failedBufferIds, isEmpty);
        } else {
          expect(await controller.autoSaveActiveIfNeeded(), isFalse);
        }
        expect(await file.readAsString(), 'B');
        expect(await File(recovery!).readAsString(), 'A');
        expect(controller.state.activeBuffer!.text, 'S');
        expect(controller.state.activeBuffer!.isDirty, isTrue);
        final error =
            controller.state.message!.error as AtomicFileChangedException;
        expect(error.recoveryPath, recovery);
        await harness.settingsController.setAutoSave(false);
      },
    );
  }

  for (final operation in ['open', 'Save As']) {
    test('Recent failure preserves successful $operation', () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-recent-warning-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File(p.join(directory.path, 'document.md'));
      const text = '# Successful document operation\n';
      final settings = _FailingRecentSettingsStore();
      final harness = await _createControllerHarness(
        settingsStore: settings,
        sessionStore: MemoryDocumentSessionStore(),
        recoveryStore: MemoryDocumentRecoveryStore(),
        localHistoryStore: MemoryLocalHistoryStore(),
      );
      await harness.settingsController.setAutoSave(false);
      settings.failRecentWrites = true;
      final controller = harness.controller;
      if (operation == 'open') {
        await file.writeAsString(text);
        await controller.openPath(file.path);
      } else {
        await controller.createMarkdownFile();
        controller.updateActiveText(text);
        expect(await controller.saveActiveAs(file.path), isTrue);
      }
      await harness._container
          .read(appSettingsControllerProvider.notifier)
          .flushPersistence();
      expect(settings.failedWrites, greaterThan(0));
      expect(controller.state.activeBuffer?.filePath, file.path);
      expect(controller.state.activeText, text);
      expect(controller.state.isDirty, isFalse);
      expect(await file.readAsString(), text);
      expect(
        controller.state.message?.code,
        WorkspaceMessageCode.recentWorkspaceUpdateFailed,
      );
      expect((settings.value['recentWorkspaces'] as List?) ?? [], isEmpty);
    });
  }

  test(
    'opening reconciles a changed reread before publishing the editor model',
    () async {
      final root = await Directory.systemTemp.createTemp('busymark-open-race-');
      addTearDown(() => root.delete(recursive: true));
      final file = File(p.join(root.path, 'race.md'));
      await file.writeAsString('# Original\n');
      final service = _ChangedDuringOpenService();
      final harness = await _createControllerHarness(service: service);
      await harness.controller.openPath(file.path);
      final state = harness.controller.state;
      expect(state.activeText, '# Changed externally\n');
      expect(state.workspace!.markdown!.source, state.activeText);
      expect(state.activeBuffer!.lastSavedText, state.activeText);
      expect(
        state.activeBuffer!.diskSnapshot!.contentHash,
        (await service.fileSnapshot(file.path)).contentHash,
      );
      expect(state.activeBuffer!.isDirty, isFalse);
    },
  );

  testWidgets('cancelled Recent workspace opening restores the prior buffers', (
    tester,
  ) async {
    final service = _ClosingAutosaveWorkspaceService();
    final creating = _createControllerHarness(service: service);
    await tester.pump(Duration.zero);
    final harness = await creating;
    await harness.settingsController.setAutoSave(false);
    final controller = harness.controller;
    await controller.openPath(service.path);
    final before = controller.state;
    final recents = harness.settingsController.state.recentWorkspaces;
    service.pauseLoad = true;
    var current = true;
    final opening = controller.openPath(
      service.bPath,
      acceptNavigation: () => current,
    );
    await tester.pump();
    expect(service.loadStarted.isCompleted, isTrue);
    current = false;
    service.releaseLoad.complete();
    await tester.pump();
    await opening;
    expect(controller.state.workspace!.id, before.workspace!.id);
    expect(controller.state.activeBufferId, before.activeBufferId);
    expect(controller.state.activeText, before.activeText);
    expect(controller.state.isLoading, isFalse);
    expect(harness.settingsController.state.recentWorkspaces, same(recents));
  });
  testWidgets('cancelled search activation cannot publish a parsed tab', (
    tester,
  ) async {
    final service = _ClosingAutosaveWorkspaceService();
    final creating = _createControllerHarness(service: service);
    await tester.pump(Duration.zero);
    final harness = await creating;
    await harness.settingsController.setValidateOnEdit(false);
    await harness.settingsController.setAutoSave(false);
    final controller = harness.controller;
    await controller.openPath(service.path);
    await controller.openActiveFile(service.bPath);
    await controller.openActiveFile(service.path);
    final original = controller.state.activeBufferId;
    final recents = harness.settingsController.state.recentWorkspaces;
    service.pauseActivation = true;
    var current = true;
    final opening = controller.openActiveFile(
      service.bPath,
      acceptNavigation: () => current,
    );
    await tester.pump();
    expect(service.activationStarted.isCompleted, isTrue);
    current = false;
    service.releaseActivation.complete();
    await tester.pump();
    expect(await opening, isFalse);
    expect(controller.state.activeBufferId, original);
    expect(harness.settingsController.state.recentWorkspaces, same(recents));
  });
  for (final change in ['session', 'source']) {
    testWidgets(
      'clean close validates source identity during $change updates',
      (tester) async {
        final service = _ClosingAutosaveWorkspaceService();
        final creating = _createControllerHarness(service: service);
        await tester.pump(Duration.zero);
        final harness = await creating;
        await harness.settingsController.setValidateOnEdit(false);
        await harness.settingsController.setAutoSave(false);
        final controller = harness.controller;
        await controller.openPath(service.path);
        final before = controller.state.activeBuffer!;
        await controller.openActiveFile(service.bPath);
        await controller.activateDocumentBuffer(before.id);
        service.pauseActivation = true;
        final closing = controller.closeDocumentBuffer(before.id);
        await tester.pump();
        expect(service.activationStarted.isCompleted, isTrue);
        if (change == 'session') {
          controller.updateActiveEditorState(
            before.editorState.copyWith(
              selection: const TextSelection.collapsed(offset: 2),
            ),
          );
        } else {
          controller.updateActiveSourceText('# New unsaved content\n');
        }
        service.releaseActivation.complete();
        await tester.pump();
        expect(await closing, change == 'session');
        if (change == 'source') {
          expect(controller.state.activeBuffer!.id, before.id);
          expect(controller.state.activeText, '# New unsaved content\n');
          expect(controller.state.activeBuffer!.isDirty, isTrue);
        } else {
          expect(
            controller.state.documentBuffers.any((b) => b.id == before.id),
            isFalse,
          );
        }
      },
    );
  }
  _registerResponsivenessTests();
  _registerCorrectionBoundaryTests();
  _registerReferenceMoveTests();
  for (final outerOverride in [false, true]) {
    test(
      'numbered item property preserves starts through buffer undo redo save close reopen ($outerOverride)',
      () async {
        final root = await _createWritableWritersideFixture(
          'numbered-inspector',
        );
        addTearDown(() => root.delete(recursive: true));
        final file = File(p.join(root.path, 'topics/numbered.md'));
        final original =
            '# Numbered\n\n3. Parent\n   4. Nested first\n   5. Nested second\n4. Sibling\n'
            '${outerOverride ? '\n{start="10" id="numbered-list"}\n' : ''}';
        await file.writeAsString(original);
        final monitor = _ControlledFileMonitor();
        final harness = await _createControllerHarness(fileMonitor: monitor);
        await harness.settingsController.setAutoSave(false);
        final controller = harness.controller._notifier;
        await controller.openPath(root.path);
        await controller.openActiveFile(file.path);
        final buffer = controller.state.activeBuffer!;
        BusyDocument parseNumbered(String source) => const MarkdownParser()
            .parse(
              filePath: file.path,
              source: source,
              mode: MarkdownMode.writersideMarkdown,
            )
            .busyDocument;
        final visual = BusyMarkWysiwygDocumentController(
          document: parseNumbered(buffer.text),
        );
        addTearDown(visual.dispose);
        final target = visual.document.blocks[1].children.first;
        expect(
          visual.updateWritersideProperty(target.id, 'id', 'parent-item'),
          isTrue,
        );
        final converted = visual.markdown;
        void verify(String source) {
          final list = parseNumbered(
            source,
          ).blocks.singleWhere((b) => b.attributes['element'] == 'list');
          expect(list.attributes['start'], outerOverride ? '10' : '3');
          final item = list.children.firstWhere(
            (b) => b.attributes['element'] == 'li',
          );
          expect(item.attributes['id'], 'parent-item');
          expect(
            item.children
                .singleWhere((b) => b.attributes['element'] == 'list')
                .attributes['start'],
            '4',
          );
        }

        expect(
          controller.applyInspectorSource(
            bufferId: buffer.id,
            revision: buffer.revision,
            expectedSource: original,
            source: converted,
            requiresSourceChange: true,
          ),
          isTrue,
        );
        expect(
          controller.state.activeBuffer!.editorState.undoState.undo,
          hasLength(1),
        );
        verify(controller.state.activeText);
        expect(controller.undoActiveBuffer(), isTrue);
        expect(controller.state.activeText, original);
        expect(controller.redoActiveBuffer(), isTrue);
        expect(controller.state.activeText, converted);
        verify(controller.state.activeText);
        expect(await controller.saveActive(), isTrue);
        // Deliver and settle the save notification explicitly. The property
        // round-trip must retain the active numbered document through refresh;
        // concurrent watcher/close rejection is covered by lifetime tests.
        final savedWorkspace = controller.state.workspace;
        monitor.emit(file.path);
        await _waitFor(
          () =>
              !identical(controller.state.workspace, savedWorkspace) &&
              !controller.state.isLoading,
        );
        expect(controller.state.activeBuffer!.id, buffer.id);
        expect(controller.state.activeText, converted);
        expect(await controller.closeDocumentBuffer(buffer.id), isTrue);
        expect(await controller.openActiveFile(file.path), isTrue);
        expect(controller.state.activeText, await file.readAsString());
        verify(controller.state.activeText);
      },
    );
  }
  test(
    'inspector pending text is flushed by Save and uses one buffer undo operation',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'busymark-inspector-save-',
      );
      addTearDown(() => root.delete(recursive: true));
      final file = File(p.join(root.path, 't.topic'));
      const original = '<topic id="t" title="Title"><p>Text</p></topic>\n';
      await file.writeAsString(original);
      final harness = await _createControllerHarness();
      await harness.settingsController.setAutoSave(false);
      final controller = harness.controller._notifier;
      await controller.openPath(file.path);
      final buffer = controller.state.activeBuffer!;
      final draft = controller.propertyEdits.bind('id-target-generation', '', (
        value,
      ) {
        final visual = BusyMarkWysiwygDocumentController(
          document: const WritersideEditingAdapter().parseXml(
            filePath: file.path,
            source: buffer.text,
          )!,
        );
        final paragraph = visual.document.blocks
            .firstWhere((b) => b.attributes['element'] == 'topic')
            .children
            .firstWhere((b) => b.kind == BusyBlockKind.paragraph);
        final accepted =
            visual.updateWritersideProperty(paragraph.id, 'id', value) &&
            controller.applyInspectorSource(
              bufferId: buffer.id,
              revision: buffer.revision,
              expectedSource: buffer.text,
              source: visual.markdown,
            );
        visual.dispose();
        return accepted;
      });
      controller.propertyEdits.edit(draft, 'intro');
      expect(controller.state.activeText, original);
      expect(await controller.saveActive(), isTrue);
      expect(await file.readAsString(), contains('id="intro"'));
      expect(
        controller.state.activeBuffer!.editorState.undoState.undo,
        hasLength(1),
      );
      expect(controller.undoActiveBuffer(), isTrue);
      expect(controller.state.activeText, original);
      expect(controller.redoActiveBuffer(), isTrue);
      final live = controller.state.activeBuffer!;
      expect(
        controller.applyInspectorSource(
          bufferId: live.id,
          revision: live.revision,
          expectedSource: live.text,
          source: live.text,
          requiresSourceChange: true,
        ),
        isFalse,
        reason:
            'An intended semantic change lost by serialization must not succeed',
      );

      expect(
        controller.applyInspectorSource(
          bufferId: buffer.id,
          revision: buffer.revision,
          expectedSource: buffer.text,
          source: 'WRONG',
        ),
        isFalse,
      );
      expect(
        controller.applyInspectorSource(
          bufferId: live.id,
          revision: live.revision,
          expectedSource: live.text,
          source: live.text,
        ),
        isTrue,
      );
      expect(
        controller.state.activeBuffer!.editorState.undoState.undo,
        hasLength(1),
      );
    },
  );
  test(
    'invalid property draft cancels Save, close, and view changes without losing text',
    () async {
      final harness = await _createControllerHarness();
      await harness.settingsController.setAutoSave(false);
      final controller = harness.controller._notifier;
      await controller.openPath('test/fixtures/markdown/basic.md');
      final buffer = controller.state.activeBuffer!;
      final draft = controller.propertyEdits.bind(
        'captured',
        'old',
        (_) => false,
      );
      controller.propertyEdits.edit(draft, 'invalid');
      expect(await controller.saveActive(), isFalse);
      expect(
        await controller.closeDocumentBuffer(buffer.id, discard: true),
        isFalse,
      );
      controller.updateActiveEditorMode(DocumentViewModePreference.source);
      expect(
        controller.state.activeBuffer!.editorState.mode,
        buffer.editorState.mode,
      );
      expect(draft.text, 'invalid');
      controller.propertyEdits.revert(draft);
      expect(controller.propertyEdits.flush(), isTrue);
    },
  );
  test(
    'XML visual edits use buffer history, save and reopen without Markdown conversion',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'busymark-xml-authoring-buffer-',
      );
      addTearDown(() => root.delete(recursive: true));
      final file = File(p.join(root.path, 't.topic'));
      const original =
          '<?xml version="1.0"?>\n<topic xmlns:e="urn:extension" id="t" title="Title" e:keep="yes"><!-- keep --><p>Text</p></topic>\n';
      await file.writeAsString(original);
      final harness = await _createControllerHarness();
      await harness.settingsController.setAutoSave(false);
      await harness.settingsController.setValidateOnEdit(false);
      final controller = harness.controller._notifier;
      await controller.openPath(file.path);
      final buffer = controller.state.activeBuffer!;
      final visual = BusyMarkWysiwygDocumentController(
        document: const WritersideEditingAdapter().parseXml(
          filePath: file.path,
          source: buffer.text,
        )!,
      );
      final paragraph = visual.document.blocks
          .firstWhere((b) => b.attributes['element'] == 'topic')
          .children
          .firstWhere((b) => b.kind == BusyBlockKind.paragraph);
      visual.insertWriterside(
        BusyWritersideInsertCommand.tabs,
        paragraph.id,
        title: 'First',
      );
      final authored = visual.markdown;
      visual.rebaseCommittedSource(authored);
      controller.updateActiveWysiwygText(
        authored,
        document: visual.document,
        sourceBufferId: buffer.id,
        sourceFilePath: file.path,
      );
      expect(controller.state.activeBuffer!.dirty, isTrue);
      expect(
        controller.state.activeBuffer!.editorState.undoState.undo,
        hasLength(1),
      );
      expect(controller.undoActiveBuffer(), isTrue);
      expect(controller.state.activeText, original);
      expect(controller.state.activeBuffer!.dirty, isFalse);
      expect(controller.redoActiveBuffer(), isTrue);
      expect(controller.state.activeText, authored);
      expect(await controller.saveActive(), isTrue);
      expect(await file.readAsString(), authored);
      expect(controller.state.activeBuffer!.dirty, isFalse);
      final reopened = const WritersideEditingAdapter().parseXml(
        filePath: file.path,
        source: await file.readAsString(),
      )!;
      expect(reopened.isXmlTopic, isTrue);
      expect(const WritersideEditingAdapter().serializeXml(reopened), authored);
      expect(authored, contains('<!-- keep -->'));
      expect(authored, contains('e:keep="yes"'));
      expect(authored, contains('<tabs>'));
    },
  );
  test(
    'Welcome creation cannot overwrite an edit made during history flush',
    () async {
      final harness = await _createControllerHarness();
      final controller = harness.controller._notifier;
      await controller.openPath('test/fixtures/markdown/basic.md');
      final originalId = controller.state.activeBuffer!.id;
      final pending = controller.createMarkdownWorkspace();
      controller.updateActiveText('Edit while history is settling');
      expect(await pending, isFalse);
      expect(controller.state.documentBuffers, hasLength(1));
      expect(controller.state.activeBuffer?.id, originalId);
      expect(
        controller.state.activeBuffer?.text,
        'Edit while history is settling',
      );
    },
  );

  test('starting a Welcome workspace cannot discard a dirty buffer', () async {
    final harness = await _createControllerHarness();
    final controller = harness.controller._notifier;
    await controller.openPath('test/fixtures/markdown/basic.md');
    controller.updateActiveText('Unsaved authoritative content');
    final previous = controller.state.activeBuffer!;
    expect(await controller.createMarkdownWorkspace(), isFalse);
    expect(controller.state.documentBuffers, [previous]);
    expect(
      controller.state.activeBuffer?.text,
      'Unsaved authoritative content',
    );
  });

  test(
    'Welcome replaces clean buffers but workspace New remains additive',
    () async {
      final harness = await _createControllerHarness();
      final controller = harness.controller._notifier;
      await controller.openPath('test/fixtures/markdown/basic.md');
      final oldId = controller.state.activeBuffer!.id;
      expect(await controller.createMarkdownWorkspace(), isTrue);
      final first = controller.state.activeBuffer!;
      expect(first.id, isNot(oldId));
      expect(controller.state.documentBuffers, [first]);
      expect(controller.state.workspace?.kind, WorkspaceKind.untitledMarkdown);
      controller.updateActiveText('First draft');
      await controller.createMarkdownFile();
      expect(controller.state.documentBuffers, hasLength(2));
      expect(controller.state.documentBuffers.first.id, first.id);
      expect(controller.state.documentBuffers.first.text, 'First draft');
    },
  );

  test(
    'Safe Delete closes the topic buffer, selects a survivor, and records history',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'busymark-topic-removal-lifecycle-',
      );
      addTearDown(() => root.delete(recursive: true));
      await Directory(p.join(root.path, 'topics')).create();
      await File(p.join(root.path, 'writerside.cfg')).writeAsString(
        '<ihp><topics dir="topics"/><instance src="guide.tree"/></ihp>',
      );
      await File(p.join(root.path, 'guide.tree')).writeAsString('''
<instance-profile id="guide" start-page="survivor.md">
  <toc-element topic="survivor.md"/>
  <toc-element topic="doomed.md"/>
</instance-profile>
''');
      final survivor = File(p.join(root.path, 'topics', 'survivor.md'));
      final doomed = File(p.join(root.path, 'topics', 'doomed.md'));
      await survivor.writeAsString('# Survivor\n');
      await doomed.writeAsString('# Doomed\n');
      final history = MemoryLocalHistoryStore();
      final harness = await _createControllerHarness(
        localHistoryStore: history,
      );
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      await controller.openActiveFile(survivor.path);
      await controller.openActiveFile(doomed.path);
      final analysis = await controller.analyzeWritersideTopicRemoval(
        topicPath: doomed.path,
        mode: WritersideTopicRemovalMode.safeDeleteFile,
      );

      final result = await controller.applyWritersideTopicRemoval(
        WritersideTopicRemovalRequest(analysis: analysis!),
      );

      expect(result?.deletedFile, isTrue);
      expect(doomed.existsSync(), isFalse);
      expect(
        controller.state.documentBuffers.map((buffer) => buffer.filePath),
        isNot(contains(doomed.path)),
      );
      expect(
        controller.state.workspace?.openFilePaths,
        isNot(contains(doomed.path)),
      );
      expect(controller.state.workspace?.activeFilePath, survivor.path);
      final historySnapshot = await history.load();
      final deletedDocument = historySnapshot.documents.singleWhere(
        (document) => document.historicalPaths.contains(doomed.path),
      );
      expect(deletedDocument.deleted, isTrue);
    },
  );

  test(
    'Safe Delete journal removes the deleted tab after refresh failure restart',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'busymark-topic-removal-restart-',
      );
      addTearDown(() => root.delete(recursive: true));
      await Directory(p.join(root.path, 'topics')).create();
      await File(p.join(root.path, 'writerside.cfg')).writeAsString(
        '<ihp><topics dir="topics"/><instance src="guide.tree"/></ihp>',
      );
      await File(p.join(root.path, 'guide.tree')).writeAsString('''
<instance-profile id="guide" start-page="survivor.md">
  <toc-element topic="survivor.md"/>
  <toc-element topic="doomed.md"/>
</instance-profile>
''');
      final survivor = File(p.join(root.path, 'topics', 'survivor.md'));
      final doomed = File(p.join(root.path, 'topics', 'doomed.md'));
      await survivor.writeAsString('# Survivor\n');
      await doomed.writeAsString('# Doomed\n');
      final sessions = MemoryDocumentSessionStore();
      final recovery = MemoryDocumentRecoveryStore();
      final historyStore = MemoryLocalHistoryStore();
      final service = _FailingPostDeleteRefreshService(doomed.path);
      final harness = await _createControllerHarness(
        service: service,
        sessionStore: sessions,
        recoveryStore: recovery,
        localHistoryStore: historyStore,
      );
      final controller = harness.controller._notifier;
      await harness.settingsController.setAutoSave(false);
      await controller.openPath(root.path);
      await controller.openActiveFile(survivor.path);
      await controller.openActiveFile(doomed.path);
      final history = harness._container.read(
        localHistoryControllerProvider.notifier,
      );
      expect(await history.flushBuffer(controller.state.activeBuffer!), isTrue);
      final documentId = history.documentIdForBuffer(
        controller.state.activeBuffer!.id,
      )!;
      final analysis = await controller.analyzeWritersideTopicRemoval(
        topicPath: doomed.path,
        mode: WritersideTopicRemovalMode.safeDeleteFile,
      );
      service.failAfterDeletion = true;

      expect(
        await controller.applyWritersideTopicRemoval(
          WritersideTopicRemovalRequest(analysis: analysis!),
        ),
        isNull,
      );
      expect(doomed.existsSync(), isFalse);
      expect(sessions.value?.pendingLocalHistoryReconciliations, isNotEmpty);
      expect(
        sessions.value?.tabs.map((entry) => entry.filePath),
        contains(doomed.path),
      );
      harness._container.dispose();

      final reopened = await _createControllerHarness(
        sessionStore: sessions,
        recoveryStore: recovery,
        localHistoryStore: historyStore,
      );
      expect(
        await reopened.controller._notifier.restoreStartupSession(
          reopenCleanSession: false,
        ),
        isTrue,
      );
      expect(
        reopened.controller.state.documentBuffers.map(
          (buffer) => buffer.filePath,
        ),
        isNot(contains(doomed.path)),
      );
      final snapshot = await historyStore.load();
      expect(
        snapshot.documents
            .singleWhere((document) => document.id == documentId)
            .deleted,
        isTrue,
      );
    },
  );

  test(
    'TOC writes reject an inactive dirty tree without discarding either buffer',
    () async {
      final root = await Directory.systemTemp.createTemp('busymark-toc-dirty-');
      addTearDown(() => root.delete(recursive: true));
      await Directory(p.join(root.path, 'topics')).create();
      await File(p.join(root.path, 'writerside.cfg')).writeAsString(
        '<ihp><topics dir="topics"/><instance src="g.tree"/></ihp>',
      );
      final tree = File(p.join(root.path, 'g.tree'));
      const original =
          '<instance-profile id="g" name="Guide" start-page="a.md"><toc-element topic="a.md"/></instance-profile>';
      await tree.writeAsString(original);
      final topic = File(p.join(root.path, 'topics/a.md'));
      await topic.writeAsString('# Original\n');
      final harness = await _createControllerHarness(
        fileMonitor: _ControlledFileMonitor(),
      );
      await harness.settingsController.setAutoSave(false);
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      await controller.openActiveFile(tree.path);
      controller.updateActiveText('$original\n<!-- unsaved -->');
      await controller.openActiveFile(topic.path);
      final result = await controller.createWritersideTopic(
        const WritersideTopicCreateRequest(
          title: 'Blocked',
          fileName: 'blocked.md',
          format: WritersideTopicFormat.markdown,
        ),
        instanceTreePath: tree.path,
      );
      expect(result, isFalse);
      expect(await tree.readAsString(), original);
      expect(
        await File(p.join(root.path, 'topics/blocked.md')).exists(),
        isFalse,
      );
      expect(
        harness.controller.state.bufferForPath(tree.path)!.text,
        contains('unsaved'),
      );
      expect(
        harness.controller.state.bufferForPath(tree.path)!.isDirty,
        isTrue,
      );
      expect(harness.controller.state.activeBuffer?.filePath, topic.path);
    },
  );

  test(
    'TOC creation defers its monitor events until the new document is open',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'busymark-toc-monitor-',
      );
      addTearDown(() => root.delete(recursive: true));
      await Directory(p.join(root.path, 'topics')).create();
      await File(p.join(root.path, 'writerside.cfg')).writeAsString(
        '<ihp><topics dir="topics"/><instance src="g.tree"/></ihp>',
      );
      await File(p.join(root.path, 'g.tree')).writeAsString(
        '<instance-profile id="g" name="Guide" start-page="a.md"><toc-element topic="a.md"/></instance-profile>',
      );
      await File(
        p.join(root.path, 'topics/a.md'),
      ).writeAsString('# Original\n');
      final monitor = _ControlledFileMonitor();
      final service = _TocCreationMonitorService(monitor);
      final harness = await _createControllerHarness(
        service: service,
        fileMonitor: monitor,
      );
      await harness.controller.openPath(root.path);
      final result = await harness.controller.createWritersideTopic(
        const WritersideTopicCreateRequest(
          title: 'Created',
          fileName: 'created.md',
          format: WritersideTopicFormat.markdown,
        ),
      );
      expect(result, isTrue);
      expect(
        harness.controller.state.activeBuffer?.filePath,
        p.join(root.path, 'topics/created.md'),
      );
      expect(
        harness.controller.state.documentBuffers.map(
          (buffer) => p.basename(buffer.filePath!),
        ),
        containsAll(['a.md', 'created.md']),
      );
      await Future<void>.delayed(const Duration(milliseconds: 400));
      expect(
        harness.controller.state.activeBuffer?.filePath,
        p.join(root.path, 'topics/created.md'),
      );
    },
  );

  test(
    'Markdown topic import opens its first topic in an editable buffer',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'busymark-controller-topic-import-',
      );
      final source = await Directory.systemTemp.createTemp(
        'busymark-controller-topic-source-',
      );
      addTearDown(() => root.delete(recursive: true));
      addTearDown(() => source.delete(recursive: true));
      Directory(p.join(root.path, 'topics')).createSync();
      File(p.join(root.path, 'writerside.cfg')).writeAsStringSync(
        '<ihp><topics dir="topics"/><instance src="g.tree"/></ihp>',
      );
      final tree = File(p.join(root.path, 'g.tree'))
        ..writeAsStringSync(
          '<instance-profile id="g" name="Guide" start-page="a.md">'
          '<toc-element topic="a.md"/></instance-profile>',
        );
      final original = File(p.join(root.path, 'topics', 'a.md'))
        ..writeAsStringSync('# Original\n');
      final imported = File(p.join(source.path, 'imported.md'))
        ..writeAsStringSync('# Imported\n');
      final harness = await _createControllerHarness();
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      await controller.openActiveFile(original.path);

      final succeeded = await controller.addWritersideMarkdownTopics(
        WritersideMarkdownTopicImportRequest(
          sourceRootPath: source.path,
          selectedMarkdownPaths: [imported.path],
          treePath: tree.path,
          placement: WritersideTopicCreatePlacement.root,
        ),
      );

      final target = p.join(root.path, 'topics', 'imported.md');
      expect(succeeded, true);
      expect(controller.state.workspace?.activeFilePath, target);
      expect(controller.state.workspace?.openFilePaths, contains(target));
      expect(controller.state.activeBuffer?.filePath, target);
      expect(
        controller.state.activeBuffer?.editorState.mode,
        isNot(DocumentViewModePreference.preview),
      );
    },
  );

  test(
    'failed Markdown import preserves the active document and workspace',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'busymark-controller-topic-import-fail-',
      );
      final source = await Directory.systemTemp.createTemp(
        'busymark-controller-topic-source-',
      );
      addTearDown(() => root.delete(recursive: true));
      addTearDown(() => source.delete(recursive: true));
      Directory(p.join(root.path, 'topics')).createSync();
      File(p.join(root.path, 'writerside.cfg')).writeAsStringSync(
        '<ihp><topics dir="topics"/><instance src="g.tree"/></ihp>',
      );
      final tree = File(p.join(root.path, 'g.tree'))
        ..writeAsStringSync(
          '<instance-profile id="g" name="Guide" start-page="a.md">'
          '<toc-element topic="a.md"/></instance-profile>',
        );
      final original = File(p.join(root.path, 'topics', 'a.md'))
        ..writeAsStringSync('# Original\n');
      final conflict = File(p.join(source.path, 'a.md'))
        ..writeAsStringSync('# Conflict\n');
      final harness = await _createControllerHarness();
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      await controller.openActiveFile(original.path);
      final originalTree = tree.readAsStringSync();

      final succeeded = await controller.addWritersideMarkdownTopics(
        WritersideMarkdownTopicImportRequest(
          sourceRootPath: source.path,
          selectedMarkdownPaths: [conflict.path],
          treePath: tree.path,
          placement: WritersideTopicCreatePlacement.root,
        ),
      );

      expect(succeeded, false);
      expect(controller.state.workspace?.activeFilePath, original.path);
      expect(controller.state.activeBuffer?.filePath, original.path);
      expect(original.readAsStringSync(), '# Original\n');
      expect(tree.readAsStringSync(), originalTree);
    },
  );

  test('Validate publishes a valid table containing an escaped pipe', () async {
    final root = await Directory.systemTemp.createTemp(
      'busymark-table-validation-',
    );
    addTearDown(() => root.delete(recursive: true));
    final file = File(p.join(root.path, 'table.md'));
    await file.writeAsString('# Table\n');
    final harness = await _createControllerHarness();
    await harness.settingsController.setValidateOnEdit(false);
    await harness.settingsController.setAutoSave(false);
    final controller = harness.controller._notifier;
    await controller.openPath(file.path);
    const source =
        '| One | Two | Three |\n| --- | --- | --- |\n'
        r'| a\|b | a|b |'
        '\n';
    controller.updateActiveText(source);
    final result = await controller.validateActive();
    expect(result.status, ValidationStatus.published);
    expect(controller.isCurrentValidation(result), isTrue);
    expect(harness.controller.state.workspace!.markdown!.source, source);
    expect(harness.controller.state.workspace!.diagnostics, isEmpty);
  });

  test(
    'validation reports stale, busy and failed outcomes without publishing old results',
    () async {
      final service = _DelayedValidationWorkspaceService();
      final harness = await _createControllerHarness(service: service);
      final controller = harness.controller._notifier;
      await harness.settingsController.setValidateOnEdit(false);
      await controller.openPath(service.rootPath);
      controller.updateActiveWysiwygText(
        '# Dirty A\n',
        document: const MarkdownParser()
            .parse(filePath: service.aPath, source: '# Dirty A\n')
            .busyDocument,
      );
      final pending = controller.validateActive();
      await service.validationStarted.future;
      expect((await controller.validateActive()).status, ValidationStatus.busy);
      await controller.openActiveFile(service.bPath);
      service.finishValidation();
      final outcome = await pending;
      expect(outcome.status, ValidationStatus.stale);
      expect(outcome.filePath, service.aPath);
      expect(controller.isCurrentValidation(outcome), isFalse);
      service.failValidation = true;
      final failed = await controller.validateActive();
      expect(failed.status, ValidationStatus.failed);
      expect(failed.published, isFalse);
      expect(
        harness.controller.state.message?.code,
        WorkspaceMessageCode.validationFailed,
      );
    },
  );

  for (final clearDuringValidation in [false, true]) {
    test(
      'validation preserves the latest runtime diagnostic change: clear=$clearDuringValidation',
      () async {
        final service = _DelayedValidationWorkspaceService();
        final harness = await _createControllerHarness(service: service);
        final controller = harness.controller._notifier;
        await harness.settingsController.setValidateOnEdit(false);
        await controller.openPath(service.rootPath);
        controller.updateActiveWysiwygText(
          '# Dirty A\n',
          document: const MarkdownParser()
              .parse(filePath: service.aPath, source: '# Dirty A\n')
              .busyDocument,
        );
        if (clearDuringValidation) {
          controller.updateMathRenderDiagnostic(
            expressionId: 'math',
            code: 'math.invalid',
          );
        }
        final pending = controller.validateActive();
        await service.validationStarted.future;
        controller.updateMathRenderDiagnostic(
          expressionId: 'math',
          code: clearDuringValidation ? null : 'math.invalid',
        );
        service.finishValidation();
        final outcome = await pending;
        expect(outcome.status, ValidationStatus.published);
        expect(
          outcome.revision,
          harness.controller.state.activeBuffer!.revision,
        );
        expect(controller.isCurrentValidation(outcome), isTrue);
        expect(
          harness.controller.state.workspace!.runtimeDiagnostics,
          hasLength(clearDuringValidation ? 0 : 1),
        );
      },
    );
  }

  test(
    'math callbacks from an older editor revision cannot republish errors',
    () async {
      final harness = await _createControllerHarness();
      final controller = harness.controller._notifier;
      await harness.settingsController.setValidateOnEdit(false);
      await controller.openPath('test/fixtures/markdown/basic.md');
      final revision = controller.editRevision;
      final path = harness.controller.state.workspace!.activeFilePath;
      controller.updateActiveText('# Changed\n');
      controller.updateMathRenderDiagnostic(
        expressionId: 'old',
        code: 'math.invalidTex',
        expectedRevision: revision,
        expectedFilePath: path,
      );
      expect(harness.controller.state.workspace!.runtimeDiagnostics, isEmpty);
    },
  );

  test('Markdown validation uses the unsaved linked tab snapshot', () async {
    final root = await Directory.systemTemp.createTemp('busymark-dirty-links-');
    addTearDown(() => root.delete(recursive: true));
    final a = File(p.join(root.path, 'a.md'));
    final b = File(p.join(root.path, 'b.md'));
    await a.writeAsString('# A\n[target](b.md#dirty)\n');
    await b.writeAsString('# Saved\n');
    final harness = await _createControllerHarness();
    await harness.settingsController.setValidateOnEdit(false);
    await harness.settingsController.setAutoSave(false);
    final controller = harness.controller._notifier;
    await controller.openPath(root.path);
    await controller.openActiveFile(b.path);
    controller.updateActiveText('# Dirty\n');
    await controller.openActiveFile(a.path);
    final outcome = await controller.validateActive();
    expect(outcome.status, ValidationStatus.published);
    expect(
      harness.controller.state.workspace!.diagnostics.where(
        (d) => d.filePath == a.path,
      ),
      isEmpty,
    );
    expect(await b.readAsString(), '# Saved\n');
  });

  for (final savedAnchor in [true, false]) {
    test('discarding an inactive Writerside tab restores disk dependencies: '
        'savedAnchor=$savedAnchor', () async {
      final root = await Directory.systemTemp.createTemp(
        'busymark-discard-validation-',
      );
      addTearDown(() => root.delete(recursive: true));
      String target(bool anchor) =>
          '<topic id="b" title="B"><p'
          '${anchor ? ' id="part"' : ''}>Target</p></topic>';
      for (final entry in {
        'writerside.cfg':
            '<ihp><module name="docs"/><topics dir="topics"/></ihp>',
        'topics/a.topic':
            '<topic id="a" title="A"><a href="b.topic#part"/></topic>',
        'topics/b.topic': target(savedAnchor),
      }.entries) {
        final file = File(p.join(root.path, entry.key));
        await file.parent.create(recursive: true);
        await file.writeAsString(entry.value);
      }
      final harness = await _createControllerHarness();
      await harness.settingsController.setValidateOnEdit(false);
      await harness.settingsController.setAutoSave(false);
      final controller = harness.controller._notifier;
      final aPath = p.join(root.path, 'topics/a.topic');
      final bPath = p.join(root.path, 'topics/b.topic');
      await controller.openPath(root.path);
      await controller.openActiveFile(bPath);
      final bId = harness.controller.state.activeBuffer!.id;
      controller.updateActiveText(target(!savedAnchor));
      expect((await controller.validateActive()).published, isTrue);
      await controller.openActiveFile(aPath);
      expect((await controller.validateActive()).published, isTrue);
      Iterable<Object> linkErrors() =>
          harness.controller.state.workspace!.diagnostics.where(
            (d) =>
                d.filePath == aPath && d.code == 'writerside.link.unavailable',
          );
      expect(linkErrors(), hasLength(savedAnchor ? 1 : 0));
      expect(await controller.closeDocumentBuffer(bId, discard: true), isTrue);
      expect(harness.controller.state.bufferForPath(bPath), isNull);
      expect((await controller.validateActive()).published, isTrue);
      expect(linkErrors(), hasLength(savedAnchor ? 0 : 1));
      expect(
        harness.controller.state.workspace!.writersideModule!.sourceOverrides,
        isNot(contains(bPath)),
      );
      expect(await File(bPath).readAsString(), target(savedAnchor));
    });
  }

  Future<Directory> renameProject() async {
    final root = await Directory.systemTemp.createTemp('busymark-rename-');
    addTearDown(() => root.delete(recursive: true));
    for (final entry in {
      'writerside.cfg':
          '<ihp><module name="docs"/><topics dir="topics"/><instance src="guide.tree"/></ihp>',
      'guide.tree':
          '<instance-profile id="guide" name="Guide" start-page="a.topic"><toc-element topic="a.topic"/></instance-profile>',
      'topics/a.topic':
          '<topic id="a" title="A"><p id="anchor">Original</p></topic>',
      'topics/b.topic':
          '<topic id="b" title="B"><a href="a.topic#anchor"/></topic>',
    }.entries) {
      final file = File(p.join(root.path, entry.key));
      await file.parent.create(recursive: true);
      await file.writeAsString(entry.value);
    }
    return root;
  }

  test(
    'Writerside rename rejects a newly opened target before publishing any edit',
    () async {
      final root = await renameProject();
      final service = _InitialReadGateService();
      final harness = await _createControllerHarness(
        service: service,
        fileMonitor: _ControlledFileMonitor(),
      );
      final controller = harness.controller._notifier;
      final a = p.join(root.path, 'topics/a.topic');
      final b = p.join(root.path, 'topics/b.topic');
      await controller.openPath(root.path);
      expect(await controller.openActiveFile(a), isTrue);
      final index = (await controller.writersideEditorIndex())!;
      final symbol = index
          .definitions('a.topic#anchor', moduleId: 'docs')
          .single;
      service.armed = true;
      final rename = controller.applyWritersideRename(
        index.safeRenameEdits(symbol, 'renamed'),
      );
      await service.started.future;
      expect(service.path, b);
      expect(await controller.openActiveFile(b), isTrue);
      controller.updateActiveText('new draft');
      final draft = controller.state.activeBuffer!;
      service.release.complete();
      expect(await rename, isFalse);
      expect(controller.state.activeBuffer!.opening, same(draft.opening));
      expect(controller.state.activeText, 'new draft');
      expect(controller.state.bufferForPath(a)!.text, contains('id="anchor"'));
      expect(controller.undoActiveBuffer(), isTrue);
      expect(controller.state.activeText, contains('a.topic#anchor'));
    },
  );

  test('Writerside rename rechecks a closed target after staging', () async {
    final root = await renameProject();
    final service = _RenameSnapshotGate();
    final harness = await _createControllerHarness(
      service: service,
      fileMonitor: _ControlledFileMonitor(),
    );
    final controller = harness.controller._notifier;
    final a = p.join(root.path, 'topics/a.topic');
    final b = p.join(root.path, 'topics/b.topic');
    await controller.openPath(root.path);
    expect(await controller.openActiveFile(a), isTrue);
    final index = (await controller.writersideEditorIndex())!;
    final symbol = index.definitions('a.topic#anchor', moduleId: 'docs').single;
    final edits = index.safeRenameEdits(symbol, 'renamed');
    service.target = b;
    final rename = controller.applyWritersideRename(edits);
    await service.started.future;
    await File(b).writeAsString('external edit');
    service.release.complete();
    expect(await rename, isFalse);
    expect(controller.state.bufferForPath(b), isNull);
    expect(controller.state.bufferForPath(a)!.text, contains('id="anchor"'));
  });

  test(
    'Writerside rename stages verified edits across unsaved tabs with undo',
    () async {
      final root = await renameProject();
      final harness = await _createControllerHarness();
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      final aPath = p.join(root.path, 'topics/a.topic');
      final bPath = p.join(root.path, 'topics/b.topic');
      await controller.openActiveFile(bPath);
      controller.updateActiveText(
        '<topic id="b" title="B"><p>Unsaved</p><a href="a.topic#anchor"/></topic>',
        sourceFilePath: bPath,
      );
      await controller.openActiveFile(aPath);
      await harness.settingsController.setValidateOnEdit(false);
      final beforePreparation = controller.state;
      final index = (await controller.writersideEditorIndex())!;
      expect(
        controller.state,
        same(beforePreparation),
        reason: 'Reference preparation must not publish validation state',
      );
      final symbol = index
          .definitions('a.topic#anchor', moduleId: 'docs')
          .single;
      final edits = index.safeRenameEdits(symbol, 'renamed');
      expect(await controller.applyWritersideRename(edits), isTrue);
      final state = harness.controller.state;
      expect(
        state.documentBuffers
            .singleWhere((buffer) => buffer.filePath == bPath)
            .text,
        '<topic id="b" title="B"><p>Unsaved</p><a href="a.topic#renamed"/></topic>',
      );
      expect(
        state.documentBuffers.where((buffer) => buffer.dirty),
        hasLength(2),
      );
      expect(await File(bPath).readAsString(), isNot(contains('renamed')));
      expect(controller.undoActiveBuffer(), isTrue);
      expect(harness.controller.state.activeText, contains('id="anchor"'));
      expect(await controller.applyWritersideRename(edits), isFalse);
    },
  );

  test(
    'records opened Markdown files by file path in recent workspaces',
    () async {
      final harness = await _createControllerHarness();
      final settingsController = harness.settingsController;
      final controller = harness.controller;

      await controller.openPath('test/fixtures/markdown/basic.md');

      expect(controller.state.workspace?.kind, WorkspaceKind.singleMarkdown);
      expect(
        settingsController.state.recentWorkspaces.first.path,
        endsWith('test/fixtures/markdown/basic.md'),
      );
      expect(
        settingsController.state.recentWorkspaces.first.kind,
        'singleMarkdown',
      );

      controller.dispose();
      settingsController.dispose();
    },
  );

  test('records opened folders by folder path in recent workspaces', () async {
    final harness = await _createControllerHarness();
    final settingsController = harness.settingsController;
    final controller = harness.controller;

    await controller.openPath('test/fixtures/markdown');

    expect(controller.state.workspace?.kind, WorkspaceKind.markdownFolder);
    expect(
      settingsController.state.recentWorkspaces.first.path,
      endsWith('test/fixtures/markdown'),
    );
    expect(
      settingsController.state.recentWorkspaces.first.kind,
      'markdownFolder',
    );

    controller.dispose();
    settingsController.dispose();
  });

  test(
    'workspace file operations refresh and preserve active moved files',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-file-ops-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final first = File(p.join(directory.path, 'first.md'))
        ..writeAsStringSync('# First\n');
      final docs = Directory(p.join(directory.path, 'docs'))..createSync();
      File(p.join(docs.path, 'existing.md')).writeAsStringSync('# Existing\n');
      final harness = await _createControllerHarness();
      final settingsController = harness.settingsController;
      final controller = harness.controller;

      await controller.openPath(directory.path);
      await settingsController.setDocumentViewMode(
        DocumentViewModePreference.preview,
      );

      final created = p.join(directory.path, 'new.md');
      expect(
        await controller.createWorkspaceFile(directory.path, 'new.md'),
        isTrue,
      );
      expect(File(created).existsSync(), isTrue);
      expect(controller.state.workspace?.activeFilePath, created);
      expect(
        settingsController.state.documentViewMode,
        DocumentViewModePreference.preview,
      );
      expect(
        controller.state.activeBuffer!.editorState.mode,
        DocumentViewModePreference.editor,
      );

      final renamed = p.join(directory.path, 'renamed.md');
      expect(
        await controller.renameWorkspaceEntity(created, 'renamed.md'),
        isTrue,
      );
      expect(File(created).existsSync(), isFalse);
      expect(File(renamed).existsSync(), isTrue);
      expect(controller.state.workspace?.activeFilePath, renamed);

      final moved = p.join(docs.path, 'renamed.md');
      expect(await controller.moveWorkspaceEntity(renamed, docs.path), isTrue);
      expect(File(renamed).existsSync(), isFalse);
      expect(File(moved).existsSync(), isTrue);
      expect(controller.state.workspace?.activeFilePath, moved);

      expect(await controller.deleteWorkspaceEntity(moved), isTrue);
      expect(File(moved).existsSync(), isFalse);
      expect(controller.state.workspace?.activeFilePath, isNot(moved));
      expect([
        first.path,
        p.join(docs.path, 'existing.md'),
      ], contains(controller.state.workspace?.activeFilePath));

      controller.dispose();
      settingsController.dispose();
    },
  );

  test(
    'creates an unsaved Markdown file without adding it to recent',
    () async {
      final harness = await _createControllerHarness();
      final settingsController = harness.settingsController;
      final controller = harness.controller;

      await controller.createMarkdownFile();

      expect(controller.state.workspace?.kind, WorkspaceKind.untitledMarkdown);
      expect(controller.state.workspace?.activeFilePath, isNull);
      expect(controller.state.workspace?.markdown?.filePath, isEmpty);
      expect(controller.state.isDirty, isTrue);
      expect(settingsController.state.recentWorkspaces, isEmpty);

      controller.dispose();
      settingsController.dispose();
    },
  );

  test(
    'creates CommonMark inside Writerside without replacing project or dirty topic',
    () async {
      final service = _RecordingDocumentSourcesWorkspaceService();
      final harness = await _createControllerHarness(service: service);
      final controller = harness.controller._notifier;
      await controller.openPath('test/fixtures/writerside/basic_project');
      final originalWorkspace = controller.state.workspace!;
      final topic = controller.state.activeBuffer!;
      final dirtyTopicText = '${topic.text}\nUnsaved Writerside edit.\n';
      controller.updateActiveText(dirtyTopicText);

      await controller.createMarkdownFile();
      final untitled = controller.state.activeBuffer!;
      const markdown = '''# Draft heading

Paragraph with *emphasis*.

- one
- two

```text
code
```
''';
      controller.updateActiveText(markdown);
      await _waitFor(
        () =>
            controller.state.preview?.blocks.any(
              (block) =>
                  block.kind == PreviewBlockKind.heading &&
                  block.text == 'Draft heading',
            ) ??
            false,
      );

      final currentWorkspace = controller.state.workspace!;
      final resolved = resolveWorkspaceDocumentContext(
        currentWorkspace,
        controller.state.activeBuffer!,
      );
      expect(currentWorkspace.id, originalWorkspace.id);
      expect(currentWorkspace.kind, WorkspaceKind.writersideModule);
      expect(currentWorkspace.writersideProject, isNotNull);
      expect(currentWorkspace.writersideModule, isNotNull);
      expect(currentWorkspace.activeFilePath, isNull);
      expect(untitled.id, isNot(topic.id));
      expect(resolved.kind, DocumentKind.markdown);
      expect(resolved.markdownMode, MarkdownMode.commonMark);
      expect(currentWorkspace.markdown?.mode, MarkdownMode.commonMark);
      expect(currentWorkspace.markdown?.source, markdown);
      expect(
        controller.state.preview!.blocks.map((block) => block.kind),
        containsAll(<PreviewBlockKind>[
          PreviewBlockKind.heading,
          PreviewBlockKind.paragraph,
          PreviewBlockKind.list,
          PreviewBlockKind.code,
        ]),
      );
      final preservedTopic = controller.state.documentBuffers.singleWhere(
        (buffer) => buffer.id == topic.id,
      );
      expect(preservedTopic.text, dirtyTopicText);
      expect(preservedTopic.isDirty, isTrue);
      expect(service.lastSources[topic.filePath], dirtyTopicText);
      expect(service.lastSources.keys, isNot(contains('')));
      expect(service.lastSources, hasLength(1));

      expect(await controller.activateDocumentBuffer(topic.id), isTrue);
      expect(controller.state.activeText, dirtyTopicText);
      expect(await controller.activateDocumentBuffer(untitled.id), isTrue);
      expect(controller.state.activeText, markdown);
      expect(
        controller.state.workspace?.markdown?.mode,
        MarkdownMode.commonMark,
      );
      expect(
        controller.state.preview?.blocks.any(
          (block) => block.text == 'Draft heading',
        ),
        isTrue,
      );
    },
  );

  test('identical untitled buffers remain distinct by buffer id', () async {
    final harness = await _createControllerHarness();
    final controller = harness.controller._notifier;
    await controller.openPath('test/fixtures/writerside/basic_project');
    const source = '# Same heading\n\nSame text.\n';

    await controller.createMarkdownFile();
    controller.updateActiveText(source);
    final first = controller.state.activeBuffer!;
    controller.updateDocumentEditorState(
      first.id,
      first.editorState.copyWith(
        selection: const TextSelection.collapsed(offset: 2),
      ),
    );
    await controller.createMarkdownFile();
    controller.updateActiveText(source);
    final second = controller.state.activeBuffer!;
    controller.updateDocumentEditorState(
      second.id,
      second.editorState.copyWith(
        selection: const TextSelection.collapsed(offset: 7),
      ),
    );

    expect(first.id, isNot(second.id));
    expect(first.filePath, isNull);
    expect(second.filePath, isNull);
    expect(await controller.activateDocumentBuffer(first.id), isTrue);
    expect(controller.state.activeBuffer?.id, first.id);
    expect(controller.state.activeBuffer?.editorState.selection.baseOffset, 2);
    expect(await controller.activateDocumentBuffer(second.id), isTrue);
    expect(controller.state.activeBuffer?.id, second.id);
    expect(controller.state.activeBuffer?.editorState.selection.baseOffset, 7);
    expect(controller.state.workspace?.markdown?.source, source);
    expect(
      controller.state.preview?.blocks
          .singleWhere((block) => block.kind == PreviewBlockKind.heading)
          .text,
      'Same heading',
    );
  });

  test(
    'delayed untitled preview cannot publish into another untitled tab',
    (() async {
      final service = _BlockingUntitledPreviewWorkspaceService();
      final harness = await _createControllerHarness(service: service);
      await harness.settingsController.setValidateOnEdit(false);
      final controller = harness.controller._notifier;
      await controller.openPath('test/fixtures/writerside/basic_project');
      await controller.createMarkdownFile();
      final firstId = controller.state.activeBuffer!.id;
      service.blockNext(firstId);
      controller.updateActiveText('# First delayed\n');
      await service.started.future;

      await controller.createMarkdownFile();
      final secondId = controller.state.activeBuffer!.id;
      controller.updateActiveText('# Second current\n');
      service.release();
      await service.finished.future;
      await _waitFor(
        () =>
            controller.state.preview?.blocks.any(
              (block) => block.text == 'Second current',
            ) ??
            false,
      );

      expect(secondId, isNot(firstId));
      expect(controller.state.activeBuffer?.id, secondId);
      expect(controller.state.activeText, '# Second current\n');
      expect(
        controller.state.preview?.blocks.any(
          (block) => block.text == 'First delayed',
        ),
        isFalse,
      );
    }),
  );

  for (final mode in DocumentViewModePreference.values) {
    test(
      'new local documents under ${mode.name} never change subsequent opens',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'busymark-views-',
        );
        addTearDown(() => directory.delete(recursive: true));
        final existing = File(p.join(directory.path, 'existing.md'))
          ..writeAsStringSync('# Existing');
        final h = await _createControllerHarness();
        final controller = h.controller._notifier;
        await h.settingsController.setAutoSave(false);
        await h.settingsController.setDocumentViewMode(mode);
        final createdMode = mode == DocumentViewModePreference.preview
            ? DocumentViewModePreference.editor
            : mode;
        await controller.openPath(directory.path);
        expect(
          await controller.createWorkspaceFile(directory.path, 'new.md'),
          isTrue,
        );
        expect(h.controller.state.activeBuffer!.editorState.mode, createdMode);
        expect(h.settingsController.state.documentViewMode, mode);
        expect(await controller.openActiveFile(existing.path), isTrue);
        expect(h.controller.state.activeBuffer!.editorState.mode, mode);
        expect(
          await controller.createMarkdownWorkspace(initialText: 'clipboard'),
          isTrue,
        );
        expect(h.controller.state.activeBuffer!.text, 'clipboard');
        expect(h.controller.state.activeBuffer!.editorState.mode, createdMode);
        expect(await controller.createMarkdownFile(focusSource: true), isTrue);
        expect(h.controller.state.activeBuffer!.editorState.mode, createdMode);
        expect(h.settingsController.state.documentViewMode, mode);
        await controller.flushPersistence();
      },
    );
  }

  test(
    'tab modes survive activation and restart independently of explicit choices',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-tab-modes-',
      );
      addTearDown(() => directory.delete(recursive: true));
      String file(String name) => (File(
        p.join(directory.path, name),
      )..writeAsStringSync('# Test')).path;
      final a = file('a.md'), b = file('b.md'), c = file('c.md');
      final settings = _MemorySettingsStore();
      final session = MemoryDocumentSessionStore();
      final h = await _createControllerHarness(
        settingsStore: settings,
        sessionStore: session,
      );
      final controller = h.controller._notifier;
      await controller.openPath(directory.path);
      await controller.openActiveFile(a);
      expect(
        controller.selectDocumentView(DocumentViewModePreference.preview),
        isTrue,
      );
      await controller.openActiveFile(b);
      expect(
        h.controller.state.activeBuffer!.editorState.mode,
        DocumentViewModePreference.preview,
      );
      expect(
        controller.selectDocumentView(DocumentViewModePreference.split),
        isTrue,
      );
      await controller.openActiveFile(a);
      expect(
        h.controller.state.activeBuffer!.editorState.mode,
        DocumentViewModePreference.preview,
      );
      expect(
        h.settingsController.state.documentViewMode,
        DocumentViewModePreference.split,
      );
      expect(
        controller.updateActiveEditorMode(DocumentViewModePreference.source),
        isTrue,
      );
      await controller.flushPersistence();
      expect(settings.value['documentViewMode'], 'split');
      final restarted = await _createControllerHarness(
        settingsStore: settings,
        sessionStore: session,
      );
      expect(await restarted.controller.restorePreviousSession(), isTrue);
      final restored = restarted.controller;
      expect(
        restored.state.activeBuffer!.editorState.mode,
        DocumentViewModePreference.source,
      );
      expect(
        restored.state.bufferForPath(b)!.editorState.mode,
        DocumentViewModePreference.split,
      );
      expect(
        restarted.settingsController.state.documentViewMode,
        DocumentViewModePreference.split,
      );
      await restored.openActiveFile(c);
      expect(
        restored.state.activeBuffer!.editorState.mode,
        DocumentViewModePreference.split,
      );
      await restored.openActiveFile(a);
      expect(
        restored._notifier.selectDocumentView(
          DocumentViewModePreference.source,
        ),
        isTrue,
      );
      await restored.flushPersistence();
      expect(settings.value['documentViewMode'], 'source');
      expect(await restored.closeOpenFileTab(b), isTrue);
      expect(await restored.openActiveFile(b), isTrue);
      expect(
        restored.state.activeBuffer!.editorState.mode,
        DocumentViewModePreference.source,
      );
    },
  );

  test(
    'a rejected property edit vetoes the view and its preference, including reselection',
    () async {
      final h = await _createControllerHarness();
      final controller = h.controller._notifier;
      expect(
        controller.selectDocumentView(DocumentViewModePreference.split),
        isFalse,
      );
      await controller.createMarkdownFile();
      final draft = controller.propertyEdits;
      var calls = 0;
      final property = draft.bind('title', 'old', (_) {
        calls++;
        return false;
      });
      draft.edit(property, 'invalid');
      expect(
        controller.selectDocumentView(DocumentViewModePreference.split),
        isFalse,
      );
      expect(calls, 1);
      expect(
        h.controller.state.activeBuffer!.editorState.mode,
        DocumentViewModePreference.editor,
      );
      expect(
        h.settingsController.state.documentViewMode,
        DocumentViewModePreference.editor,
      );
      expect(draft.hasPending, isTrue);
      draft.revert(property);
      expect(
        controller.updateActiveEditorMode(DocumentViewModePreference.source),
        isTrue,
      );
      draft.edit(property, 'invalid again');
      expect(
        controller.selectDocumentView(DocumentViewModePreference.source),
        isFalse,
      );
      expect(calls, 2);
      expect(
        h.settingsController.state.documentViewMode,
        DocumentViewModePreference.editor,
      );
      draft.revert(property);
      expect(
        controller.selectDocumentView(DocumentViewModePreference.source),
        isTrue,
      );
      expect(
        h.settingsController.state.documentViewMode,
        DocumentViewModePreference.source,
      );
    },
  );

  test(
    'renaming to a source-only file preserves the default and other tabs',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'busymark-rename-mode-',
      );
      addTearDown(() => root.delete(recursive: true));
      final a = File(p.join(root.path, 'a.md'))..writeAsStringSync('alpha');
      final b = File(p.join(root.path, 'b.md'))..writeAsStringSync('beta');
      final h = await _createControllerHarness(
        fileMonitor: _ControlledFileMonitor(),
      );
      final controller = h.controller._notifier;
      await h.settingsController.setDocumentViewMode(
        DocumentViewModePreference.split,
      );
      await controller.openPath(root.path);
      expect(await controller.openActiveFile(a.path), isTrue);
      expect(await controller.openActiveFile(b.path), isTrue);
      expect(await controller.renameWorkspaceEntity(a.path, 'a.cfg'), isTrue);
      final renamed = p.join(root.path, 'a.cfg');
      expect(
        h.controller.state.bufferForPath(renamed)!.editorState.mode,
        DocumentViewModePreference.source,
      );
      expect(
        h.controller.state.activeBuffer!.editorState.mode,
        DocumentViewModePreference.split,
      );
      expect(await controller.openActiveFile(renamed), isTrue);
      expect(
        h.controller.state.activeBuffer!.editorState.mode,
        DocumentViewModePreference.source,
      );
      expect(
        h.settingsController.state.documentViewMode,
        DocumentViewModePreference.split,
      );
      await controller.flushPersistence();
    },
  );

  test(
    'relocation to a source-only destination keeps the visual preference',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'busymark-relocate-mode-',
      );
      addTearDown(() => root.delete(recursive: true));
      final original = File(p.join(root.path, 'details.md'))
        ..writeAsStringSync('details');
      final h = await _createControllerHarness(
        fileMonitor: _ControlledFileMonitor(),
      );
      final controller = h.controller._notifier;
      await h.settingsController.setDocumentViewMode(
        DocumentViewModePreference.preview,
      );
      await controller.openPath(root.path);
      expect(await controller.openActiveFile(original.path), isTrue);
      final opening = h.controller.state.activeBuffer!.opening;
      expect(
        await controller.saveActiveAs(p.join(root.path, 'details.cfg')),
        isTrue,
      );
      final active = h.controller.state.activeBuffer!;
      expect(active.opening, same(opening));
      expect(active.editorState.mode, DocumentViewModePreference.source);
      expect(
        h.settingsController.state.documentViewMode,
        DocumentViewModePreference.preview,
      );
      await controller.flushPersistence();
    },
  );

  test(
    'source-only tabs override the opening mode and cannot change it',
    () async {
      final h = await _createControllerHarness();
      final controller = h.controller._notifier;
      await h.settingsController.setDocumentViewMode(
        DocumentViewModePreference.split,
      );
      await controller.openPath('test/fixtures/writerside/basic_project');
      final workspace = h.controller.state.workspace!;
      final tree = workspace.writersideModule!.instances.first.sourceTreePath;
      expect(await controller.openActiveFile(tree), isTrue);
      expect(
        h.controller.state.activeBuffer!.editorState.mode,
        DocumentViewModePreference.source,
      );
      expect(
        controller.selectDocumentView(DocumentViewModePreference.editor),
        isFalse,
      );
      expect(
        controller.selectDocumentView(DocumentViewModePreference.source),
        isTrue,
      );
      expect(
        h.settingsController.state.documentViewMode,
        DocumentViewModePreference.split,
      );
    },
  );

  test('discarding an untitled Markdown file clears the workspace', () async {
    final harness = await _createControllerHarness();
    final settingsController = harness.settingsController;
    final controller = harness.controller;

    await controller.createMarkdownFile();
    controller.updateActiveText('# Draft\n');

    expect(await controller.discardActiveChanges(), isTrue);
    expect(controller.state.workspace, isNull);
    expect(controller.state.activeText, isEmpty);
    expect(controller.state.isDirty, isFalse);

    controller.dispose();
    settingsController.dispose();
  });

  test(
    'discarding a saved file reloads disk text and clears dirty state',
    () async {
      final harness = await _createControllerHarness();
      final settingsController = harness.settingsController;
      final controller = harness.controller;

      await controller.openPath('test/fixtures/markdown/basic.md');
      final savedText = controller.state.activeText;
      controller.updateActiveText('# Dirty\n');

      expect(await controller.discardActiveChanges(), isTrue);
      expect(controller.state.activeText, savedText);
      expect(controller.state.isDirty, isFalse);
      expect(controller.state.activeBuffer?.diskSnapshot, isNotNull);

      controller.dispose();
      settingsController.dispose();
    },
  );

  test('creates a Writerside project and records it as recent', () async {
    final parent = await Directory.systemTemp.createTemp(
      'busymark-controller-create-',
    );
    final harness = await _createControllerHarness();
    final settingsController = harness.settingsController;
    final controller = harness.controller;

    final created = await controller.createWritersideProject(
      WritersideProjectCreateRequest(
        parentDirectoryPath: parent.path,
        projectName: 'Docs',
        directoryName: 'docs',
        instanceName: 'User Guide',
        topicTitle: 'Getting started',
      ),
    );

    final rootPath = p.join(parent.path, 'docs');
    expect(created, isTrue);
    expect(controller.state.workspace?.kind, WorkspaceKind.writersideModule);
    expect(controller.state.activeText, contains('# Getting started'));
    expect(controller.state.preview, isNotNull);
    expect(settingsController.state.recentWorkspaces.first.path, rootPath);
    expect(
      settingsController.state.recentWorkspaces.first.kind,
      'writersideModule',
    );

    controller.dispose();
    settingsController.dispose();
    await parent.delete(recursive: true);
  });

  for (final dirty in [false, true]) {
    for (final outcome in [
      'valid',
      'valid existing directory',
      'nonempty',
      'read failure',
      'read failure in existing directory',
      'cancelled',
      'superseded',
      'destination replaced',
      'published entry replaced',
    ]) {
      test(
        'Writerside creation from a ${dirty ? 'dirty' : 'clean'} workspace: $outcome',
        () async {
          final root = await Directory.systemTemp.createTemp(
            'busymark-create-transaction-',
          );
          addTearDown(() => root.delete(recursive: true));
          final source = File(p.join(root.path, 'original.md'))
            ..writeAsStringSync('# Original');
          final existing = Directory(p.join(root.path, 'destination'));
          if (outcome.contains('existing directory') || outcome == 'nonempty') {
            existing.createSync();
          }
          final existingIdentity = existing.existsSync()
              ? LinuxFileIdentity.read(existing.path)
              : null;
          if (outcome == 'nonempty') {
            File(
              p.join(existing.path, 'keep.txt'),
            ).writeAsStringSync('Keep this');
          }
          final service = _WritersideCreationService(
            failRead: outcome.startsWith('read failure'),
            pause:
                outcome == 'superseded' ||
                outcome == 'published entry replaced',
          );
          final harness = await _createControllerHarness(service: service);
          final controller = harness._container.read(
            workspaceControllerProvider.notifier,
          );
          final settings = harness._container.read(
            appSettingsControllerProvider.notifier,
          );
          await settings.setAutoSave(false);
          await settings.setValidateOnEdit(false);
          WorkspaceState state() =>
              harness._container.read(workspaceControllerProvider);
          await controller.openPath(source.path);
          controller.updateActiveEditorState(
            state().activeBuffer!.editorState.copyWith(
              selection: const TextSelection.collapsed(offset: 2),
            ),
          );
          if (dirty) controller.updateActiveText('# Dirty original');
          await controller.validateActive();
          final before = state();
          expect(before.hasUnsavedChanges, dirty);
          var authorized = false;
          WorkspaceMessage? error;
          final creation = controller.createWritersideProject(
            WritersideProjectCreateRequest(
              parentDirectoryPath: root.path,
              projectName: 'Docs',
              directoryName: 'destination',
              instanceName: 'User Guide',
              topicTitle: 'Getting started',
            ),
            authorizeReplacement: (isCurrent) async {
              expect(isCurrent(), isTrue);
              expect(state().workspace?.id, before.workspace?.id);
              expect(state().workspace?.openedAt, before.workspace?.openedAt);
              expect(state().activeBuffer, same(before.activeBuffer));
              expect(
                root.listSync().any(
                  (entry) => p
                      .basename(entry.path)
                      .startsWith('.busymark-writerside-'),
                ),
                isFalse,
              );
              expect(existing.existsSync(), existingIdentity != null);
              authorized = true;
              if (outcome == 'destination replaced') {
                existing.createSync();
                File(
                  p.join(existing.path, 'keep.txt'),
                ).writeAsStringSync('Concurrent work');
              }
              return outcome != 'cancelled';
            },
            onError: (message) => error = message,
          );
          if (outcome == 'superseded') {
            await service.entered.future;
            expect(state().activeBuffer, same(before.activeBuffer));
            await controller.createMarkdownFile();
            final replacement = state();
            service.release.complete();
            expect(await creation, isFalse);
            expect(state().workspace, same(replacement.workspace));
            expect(state().activeBuffer, same(replacement.activeBuffer));
            expect(state().documentBuffers, contains(before.activeBuffer));
            expect(authorized, isTrue);
            expect(error, isNull);
            expect(existing.existsSync(), isFalse);
            expect(root.listSync().map((entry) => entry.path), [source.path]);
            return;
          }
          if (outcome == 'published entry replaced') {
            await service.entered.future;
            final replacement = File(p.join(root.path, 'replacement.xml'))
              ..writeAsStringSync('Concurrent configuration');
            replacement.renameSync(p.join(existing.path, 'writerside.cfg'));
            service.release.complete();
          }
          final succeeded = outcome.startsWith('valid');
          expect(await creation, succeeded);
          switch (outcome) {
            case 'valid':
            case 'valid existing directory':
              expect(authorized, isTrue);
              expect(state().workspace?.kind, WorkspaceKind.writersideModule);
              expect(state().documentBuffers, hasLength(1));
              expect(state().activeText, contains('Getting started'));
              expect(source.readAsStringSync(), '# Original');
            case 'nonempty':
            case 'read failure':
            case 'read failure in existing directory':
            case 'destination replaced':
            case 'published entry replaced':
              expect(authorized, outcome != 'nonempty');
              expect(
                error?.code,
                WorkspaceMessageCode.createWritersideProjectFailed,
              );
              if (outcome == 'nonempty') {
                expect(
                  File(p.join(existing.path, 'keep.txt')).readAsStringSync(),
                  'Keep this',
                );
              }
            case 'cancelled':
              expect(authorized, isTrue);
              expect(error, isNull);
          }
          if (existingIdentity != null) {
            expect(LinuxFileIdentity.read(existing.path), existingIdentity);
          }
          if (!succeeded) {
            if (outcome == 'read failure in existing directory') {
              expect(existing.listSync(), isEmpty);
            } else if (outcome == 'destination replaced') {
              expect(
                existing.listSync().map((entry) => p.basename(entry.path)),
                ['keep.txt'],
              );
              expect(
                File(p.join(existing.path, 'keep.txt')).readAsStringSync(),
                'Concurrent work',
              );
            } else if (outcome == 'published entry replaced') {
              expect(
                existing.listSync().map((entry) => p.basename(entry.path)),
                ['writerside.cfg'],
              );
              expect(
                File(
                  p.join(existing.path, 'writerside.cfg'),
                ).readAsStringSync(),
                'Concurrent configuration',
              );
            } else if (outcome != 'nonempty') {
              expect(existing.existsSync(), isFalse);
            }
            expect(
              root.listSync().any(
                (entry) =>
                    p.basename(entry.path).startsWith('.busymark-writerside-'),
              ),
              isFalse,
            );
            expect(state().workspace?.id, before.workspace?.id);
            expect(state().workspace?.openedAt, before.workspace?.openedAt);
            expect(state().documentBuffers, same(before.documentBuffers));
            expect(
              state().activeBuffer!.editorState,
              same(before.activeBuffer!.editorState),
            );
            expect(state().hasUnsavedChanges, dirty);
          }
        },
      );
    }
  }

  test(
    'creates a Writerside topic and opens it without changing recents',
    () async {
      final parent = await Directory.systemTemp.createTemp(
        'busymark-controller-create-topic-',
      );
      final harness = await _createControllerHarness();
      final settingsController = harness.settingsController;
      final controller = harness.controller;
      await controller.createWritersideProject(
        WritersideProjectCreateRequest(
          parentDirectoryPath: parent.path,
          projectName: 'Docs',
          directoryName: 'docs',
          instanceName: 'User Guide',
          topicTitle: 'Getting started',
        ),
      );
      final recentCount = settingsController.state.recentWorkspaces.length;

      final created = await controller.createWritersideTopic(
        const WritersideTopicCreateRequest(
          title: 'API Reference',
          fileName: 'api-reference.md',
        ),
      );

      final topicPath = p.join(
        parent.path,
        'docs',
        'topics',
        'api-reference.md',
      );
      expect(created, isTrue);
      expect(controller.state.workspace?.activeFilePath, topicPath);
      expect(controller.state.activeText, contains('# API Reference'));
      expect(controller.state.preview, isNotNull);
      expect(settingsController.state.recentWorkspaces, hasLength(recentCount));

      controller.dispose();
      settingsController.dispose();
      await parent.delete(recursive: true);
    },
  );

  test(
    'topic TOC actions refresh the workspace and preserve file state',
    () async {
      final parent = await Directory.systemTemp.createTemp(
        'busymark-controller-topic-actions-',
      );
      final harness = await _createControllerHarness();
      final settingsController = harness.settingsController;
      final controller = harness.controller;
      await controller.createWritersideProject(
        WritersideProjectCreateRequest(
          parentDirectoryPath: parent.path,
          projectName: 'Docs',
          directoryName: 'docs',
          instanceName: 'User Guide',
          topicTitle: 'Getting started',
        ),
      );
      await controller.createWritersideTopic(
        const WritersideTopicCreateRequest(
          title: 'Secondary',
          fileName: 'secondary.md',
        ),
      );
      final rootPath = p.join(parent.path, 'docs');
      final treePath = p.join(rootPath, 'user-guide.tree');
      final startPath = p.join(rootPath, 'topics', 'getting-started.md');
      final secondaryPath = p.join(rootPath, 'topics', 'secondary.md');
      expect(await controller.openActiveFile(startPath), isTrue);
      expect(
        controller.state.workspace?.openFilePaths,
        contains(secondaryPath),
      );

      expect(
        await controller.moveWritersideTocEntry(
          treePath: treePath,
          sourcePath: const [1],
          placement: WritersideTopicCreatePlacement.child,
          referencePath: const [0],
        ),
        isTrue,
      );
      var tree = XmlDocument.parse(File(treePath).readAsStringSync());
      var first = tree.rootElement.childElements
          .where((element) => element.name.local == 'toc-element')
          .first;
      expect(first.childElements.single.getAttribute('topic'), 'secondary.md');
      expect(controller.state.workspace?.activeFilePath, startPath);

      final renamePlan = await controller.prepareWritersideTopicRename(
        secondaryPath,
        'renamed.md',
        topicModuleRoot: rootPath,
      );
      expect(renamePlan, isNotNull);
      expect(File(secondaryPath).existsSync(), isTrue);
      expect(
        File(p.join(rootPath, 'topics', 'renamed.md')).existsSync(),
        isFalse,
      );
      expect(await controller.applyWritersideTopicRename(renamePlan!), isTrue);
      final renamedPath = p.join(rootPath, 'topics', 'renamed.md');
      tree = XmlDocument.parse(File(treePath).readAsStringSync());
      first = tree.rootElement.childElements
          .where((element) => element.name.local == 'toc-element')
          .first;
      expect(first.childElements.single.getAttribute('topic'), 'renamed.md');
      expect(controller.state.workspace?.activeFilePath, startPath);
      expect(controller.state.workspace?.openFilePaths, contains(renamedPath));
      expect(
        controller.state.workspace?.openFilePaths,
        isNot(contains(secondaryPath)),
      );
      expect(File(renamedPath).existsSync(), isTrue);

      expect(
        await controller.removeWritersideTocEntry(
          treePath: treePath,
          nodePath: const [0, 0],
        ),
        isTrue,
      );
      expect(File(renamedPath).existsSync(), isTrue);
      expect(File(treePath).readAsStringSync(), isNot(contains('renamed.md')));

      expect(await controller.deleteWritersideTopicFile(renamedPath), isTrue);
      expect(File(renamedPath).existsSync(), isFalse);

      controller.dispose();
      settingsController.dispose();
      await parent.delete(recursive: true);
    },
  );

  test(
    'reviewed topic rename is rejected after a project buffer becomes dirty',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'busymark-controller-stale-topic-preview-',
      );
      addTearDown(() => root.delete(recursive: true));
      await Directory(p.join(root.path, 'topics')).create();
      await File(p.join(root.path, 'writerside.cfg')).writeAsString(
        '<ihp><topics dir="topics"/><instance src="guide.tree"/></ihp>',
      );
      final tree = File(p.join(root.path, 'guide.tree'));
      const treeSource =
          '<instance-profile id="guide" start-page="guide.md"><toc-element topic="guide.md"/><toc-element topic="notes.md"/></instance-profile>';
      await tree.writeAsString(treeSource);
      final guide = File(p.join(root.path, 'topics', 'guide.md'));
      final notes = File(p.join(root.path, 'topics', 'notes.md'));
      await guide.writeAsString('# Guide\n');
      await notes.writeAsString('# Notes\n');
      final harness = await _createControllerHarness(
        fileMonitor: _ControlledFileMonitor(),
      );
      await harness.settingsController.setAutoSave(false);
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      final plan = await controller.prepareWritersideTopicRename(
        guide.path,
        'setup.md',
        topicModuleRoot: root.path,
      );
      expect(plan, isNotNull);
      await controller.openActiveFile(notes.path);
      controller.updateActiveText('# Notes\n\nNew unsaved project content.\n');

      expect(await controller.applyWritersideTopicRename(plan!), isFalse);

      expect(await guide.readAsString(), '# Guide\n');
      expect(await notes.readAsString(), '# Notes\n');
      expect(await tree.readAsString(), treeSource);
      expect(
        await File(p.join(root.path, 'topics', 'setup.md')).exists(),
        isFalse,
      );
      expect(
        (harness.controller.state.message!.error as BusyMarkException).code,
        'writerside.topic-file.project-buffers-dirty',
      );
    },
  );

  test(
    'public Writerside Save As copies pending properties and format without rebinding',
    () async {
      final root = await _createWritableWritersideFixture('markdown-copy');
      addTearDown(() => root.delete(recursive: true));
      final source = await File(
        p.join(root.path, 'topics', 'intro.md'),
      ).writeAsString('\uFEFF# Saved\r\n');
      final harness = await _createControllerHarness();
      await harness.settingsController.setAutoSave(false);
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      final workspace = harness.controller.state.workspace!;
      expect(await controller.openActiveFile(source.path), isTrue);
      final before = harness.controller.state.activeBuffer!;
      final session = controller.propertyEdits;
      final draft = session.bind('title', 'Saved', (value) {
        if (value.isEmpty) return false;
        controller.updateActiveText('# $value\n');
        return true;
      });
      session.edit(draft, '');
      final copy = File(p.join(root.path, 'copy.markdown'));
      Future<bool> saveAs() => controller.saveActiveAs(
        copy.path,
        authorization: SaveDestination.inspect(copy.path),
        intent: SaveAsIntent.markdown,
      );
      expect(await saveAs(), isFalse);
      expect(draft.error, isNotNull);
      expect(await copy.exists(), isFalse);

      session.edit(draft, 'Pending title');
      expect(await saveAs(), isTrue);
      final live = harness.controller.state.activeBuffer!;
      expect(live.opening, same(before.opening));
      expect(live.filePath, source.path);
      expect(live.isDirty, isTrue);
      expect(harness.controller.state.workspace!.id, workspace.id);
      expect(
        harness.controller.state.workspace!.openFilePaths,
        isNot(contains(copy.path)),
      );
      expect(await source.readAsBytes(), [
        0xef,
        0xbb,
        0xbf,
        ...'# Saved\r\n'.codeUnits,
      ]);
      expect(await copy.readAsBytes(), [
        0xef,
        0xbb,
        0xbf,
        ...'# Pending title\r\n'.codeUnits,
      ]);

      final tree = workspace
          .writersideProject!
          .modules
          .first
          .instances
          .first
          .sourceTreePath;
      expect(await controller.openActiveFile(tree), isTrue);
      expect(await saveAs(), isFalse);
      expect(await controller.saveActive(), isTrue);
    },
  );

  test(
    'public Save As rejects an open destination and source aliases',
    () async {
      final root = await Directory.systemTemp.createTemp('save-as-alias-');
      addTearDown(() => root.delete(recursive: true));
      final source = await File(
        p.join(root.path, 'source.md'),
      ).writeAsString('source');
      final other = await File(
        p.join(root.path, 'open.md'),
      ).writeAsString('open');
      final alias = await Link(
        p.join(root.path, 'alias.md'),
      ).create(source.path);
      final harness = await _createControllerHarness();
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      expect(await controller.openActiveFile(other.path), isTrue);
      expect(await controller.openActiveFile(source.path), isTrue);
      final opening = harness.controller.state.activeBuffer!.opening;

      for (final path in [source.path, other.path, alias.path]) {
        expect(
          await controller.saveActiveAs(
            path,
            authorization: SaveDestination.inspect(
              path,
              kind: SaveDestinationKind.fileOrSymbolicLink,
            ),
            intent: SaveAsIntent.markdown,
          ),
          isFalse,
        );
        expect(harness.controller.state.activeBuffer!.opening, same(opening));
        expect(harness.controller.state.activeBuffer!.filePath, source.path);
      }
      expect(await source.readAsString(), 'source');
      expect(await other.readAsString(), 'open');
      expect(await alias.target(), source.path);
    },
  );

  for (final firstSave in [true, false]) {
    test(
      '${firstSave ? 'First Save' : 'Save As'} through a directory alias protects open and changed destinations',
      () async {
        final root = await Directory.systemTemp.createTemp(
          'save-linked-owner-',
        );
        addTearDown(() => root.delete(recursive: true));
        final documents = await Directory(p.join(root.path, 'docs')).create();
        final otherDirectory = await Directory(
          p.join(root.path, 'other'),
        ).create();
        final source = await File(
          p.join(documents.path, 'source.md'),
        ).writeAsString('source');
        final open = await File(
          p.join(documents.path, 'open.md'),
        ).writeAsString('open');
        final replace = await File(
          p.join(documents.path, 'replace.md'),
        ).writeAsString('before review');
        final alias = await Link(
          p.join(root.path, 'alias'),
        ).create(documents.path);
        final linkedOpen = p.join(alias.path, 'open.md');
        final linkedReplace = p.join(alias.path, 'replace.md');
        final linkedNew = p.join(alias.path, 'new.md');
        final harness = await _createControllerHarness(
          service: WorkspaceService(
            beforeNewFilePublish: (path) async {
              if (p.basename(path) == 'new.md') {
                await alias.update(otherDirectory.path);
              }
            },
          ),
        );
        await harness.settingsController.setAutoSave(false);
        final controller = harness.controller._notifier;
        await controller.openPath(documents.path);
        expect(await controller.openActiveFile(open.path), isTrue);
        expect(await controller.openActiveFile(source.path), isTrue);
        if (firstSave) expect(await controller.createMarkdownFile(), isTrue);
        controller.updateActiveText('new content');
        final opening = harness.controller.state.activeBuffer!.opening;
        Future<bool> save(SaveDestination review) => controller.saveActiveAs(
          review.path,
          authorization: review,
          intent: SaveAsIntent.markdown,
        );

        expect(await save(SaveDestination.inspect(linkedOpen)), isFalse);
        expect(await open.readAsString(), 'open');
        final stale = SaveDestination.inspect(linkedReplace);
        await replace.writeAsString('changed after review');
        expect(await save(stale), isFalse);
        expect(await replace.readAsString(), 'changed after review');
        expect(await save(SaveDestination.inspect(linkedReplace)), isTrue);
        expect(await replace.readAsString(), 'new content');
        expect(harness.controller.state.activeBuffer!.filePath, replace.path);

        controller.updateActiveText('unpublished content');
        expect(await save(SaveDestination.inspect(linkedNew)), isFalse);
        expect(await alias.target(), otherDirectory.path);
        for (final directory in [documents, otherDirectory]) {
          expect(
            await File(p.join(directory.path, 'new.md')).exists(),
            isFalse,
          );
        }
        final active = harness.controller.state.activeBuffer!;
        expect(active.filePath, replace.path);
        expect(active.opening, same(opening));
        expect(active.text, 'unpublished content');
        expect(active.isDirty, isTrue);
      },
    );
  }

  test(
    'authorized Save As keeps a newer revision dirty against the new file',
    () async {
      final root = await Directory.systemTemp.createTemp('save-as-newer-edit-');
      addTearDown(() => root.delete(recursive: true));
      final source = await File(
        p.join(root.path, 'source.md'),
      ).writeAsString('original');
      final copy = File(p.join(root.path, 'copy.md'));
      final staged = Completer<void>();
      final release = Completer<void>();
      final harness = await _createControllerHarness(
        service: WorkspaceService(
          beforeNewFilePublish: (path) async {
            if (path == copy.path && !staged.isCompleted) {
              staged.complete();
              await release.future;
            }
          },
        ),
      );
      await harness.settingsController.setAutoSave(false);
      final controller = harness.controller._notifier;
      await controller.openPath(source.path);
      controller.updateActiveText('captured');
      final opening = harness.controller.state.activeBuffer!.opening;
      final saving = controller.saveActiveAs(
        copy.path,
        authorization: SaveDestination.inspect(copy.path),
        intent: SaveAsIntent.markdown,
      );
      await staged.future;
      expect(
        harness.controller.state.activeBuffer!.currentSaveActivity?.phase,
        DocumentSavePhase.saving,
      );
      controller.updateActiveText('newer');
      expect(
        harness.controller.state.activeBuffer!.currentSaveActivity,
        isNull,
      );
      release.complete();
      expect(await saving, isTrue);
      final current = harness.controller.state.activeBuffer!;
      expect(current.opening, same(opening));
      expect(current.filePath, copy.path);
      expect(current.isDirty, isTrue);
      expect(current.text, 'newer');
      expect(await copy.readAsString(), 'captured');
      expect(await source.readAsString(), 'original');
      expect(await controller.saveActive(), isTrue);
      expect(await copy.readAsString(), 'newer');
    },
  );

  test(
    'Save As rebases audio links in saved bytes, newer edits and history',
    () async {
      final root = await Directory.systemTemp.createTemp('save-as-audio-refs-');
      addTearDown(() => root.delete(recursive: true));
      final notes = await Directory(p.join(root.path, 'notes')).create();
      final recordings = await Directory(
        p.join(root.path, 'recordings'),
      ).create();
      final archive = await Directory(
        p.join(root.path, 'archive', 'deep'),
      ).create(recursive: true);
      final recording = await File(
        p.join(recordings.path, 'Mémo #1.mp3'),
      ).writeAsBytes([1, 2, 3]);
      final alternate = await File(
        p.join(recordings.path, 'alt.wav'),
      ).writeAsBytes([4, 5, 6]);
      await File(p.join(notes.path, 'words.md')).writeAsString('Transcript');
      const authored =
          """<audio controls src='../recordings/M&#233;mo%20%231.mp3&#63;seek=1&amp;rate=2#sample'>
<source src=../recordings/alt.wav?t&#61;1&#38;b&#61;2>
<a href='../recordings/alt.wav#end'>Download</a>
<a href='./words.md?mode=plain&amp;tag=1#words'>Read</a>
</audio>

Literal: `<audio src=../recordings/alt.wav></audio>`
""";
      const rebased =
          """<audio controls src='../../recordings/M%C3%A9mo%20%231.mp3&#63;seek=1&amp;rate=2#sample'>
<source src=../../recordings/alt.wav?t&#61;1&#38;b&#61;2>
<a href='../../recordings/alt.wav#end'>Download</a>
<a href='../../notes/words.md?mode=plain&amp;tag=1#words'>Read</a>
</audio>

Literal: `<audio src=../recordings/alt.wav></audio>`
""";
      final original = await File(
        p.join(notes.path, 'old.md'),
      ).writeAsString(authored);
      final destination = File(p.join(archive.path, 'new.md'));
      final staged = Completer<void>();
      final release = Completer<void>();
      final history = FileLocalHistoryStore(
        rootDirectory: () async => Directory(p.join(root.path, '.history')),
      );
      final harness = await _createControllerHarness(
        localHistoryStore: history,
        service: WorkspaceService(
          beforeNewFilePublish: (path) async {
            if (path == destination.path && !staged.isCompleted) {
              staged.complete();
              await release.future;
            }
          },
        ),
      );
      await harness.settingsController.setAutoSave(false);
      final controller = harness.controller._notifier;
      await controller.openPath(original.path);
      expect(
        controller.state.activeBuffer,
        isNotNull,
        reason: '${controller.state.message?.error}',
      );
      final opening = controller.state.activeBuffer!.opening;
      controller.updateActiveText('Draft\n\n$authored');
      final saving = controller.saveActiveAs(
        destination.path,
        authorization: SaveDestination.inspect(destination.path),
        intent: SaveAsIntent.markdown,
      );
      await staged.future.timeout(const Duration(seconds: 10));
      controller.updateActiveText('New edit\n\n$authored');
      release.complete();
      expect(await saving, isTrue);
      expect(await original.readAsString(), authored);
      expect(await destination.readAsString(), 'Draft\n\n$rebased');
      final active = controller.state.activeBuffer!;
      expect(active.opening, same(opening));
      expect(active.filePath, destination.path);
      expect(active.lastSavedText, 'Draft\n\n$rebased');
      expect(active.text, 'New edit\n\n$rebased');
      expect(active.isDirty, isTrue);
      expect(controller.undoActiveBuffer(), isTrue);
      expect(controller.state.activeText, 'Draft\n\n$rebased');
      expect(controller.redoActiveBuffer(), isTrue);
      expect(controller.state.activeText, 'New edit\n\n$rebased');

      expect(
        await harness._container
            .read(localHistoryControllerProvider.notifier)
            .flushAll(controller.state.documentBuffers),
        isTrue,
      );

      final snapshot = await history.load();
      Future<List<String>> historySources(String path) async {
        final document = snapshot.documents.singleWhere(
          (item) => item.currentPath == path,
        );
        return [
          for (final version in snapshot.revisionsFor(document.id))
            (await history.readRevision(version.id))!.source,
        ];
      }

      final originalRevisions = await historySources(original.path);
      expect(originalRevisions, contains(authored));
      expect(
        originalRevisions,
        everyElement(isNot(contains('../../recordings/'))),
      );
      expect(
        await historySources(destination.path),
        contains('Draft\n\n$rebased'),
      );
      expect(await recording.readAsBytes(), [1, 2, 3]);
      expect(await alternate.readAsBytes(), [4, 5, 6]);
      expect(archive.listSync().map((item) => item.path), [destination.path]);
    },
  );

  test('save as writes a new Markdown file and records it as recent', () async {
    final directory = await Directory.systemTemp.createTemp(
      'busymark-save-as-',
    );
    final file = File('${directory.path}/created.md');
    final harness = await _createControllerHarness();
    final settingsController = harness.settingsController;
    final controller = harness.controller;

    await controller.createMarkdownFile();
    controller.updateActiveText('# Created\n\nDraft text.');

    expect(await controller.saveActiveAs(file.path), isTrue);
    expect(await file.readAsString(), '# Created\n\nDraft text.');
    expect(controller.state.workspace?.kind, WorkspaceKind.singleMarkdown);
    expect(controller.state.workspace?.activeFilePath, file.path);
    expect(controller.state.isDirty, isFalse);
    expect(settingsController.state.recentWorkspaces.first.path, file.path);

    controller.dispose();
    settingsController.dispose();
    await directory.delete(recursive: true);
  });

  test(
    'saving untitled Markdown in Writerside keeps ordinary files CommonMark',
    (() async {
      final root = await _createWritableWritersideFixture('ordinary-save');
      addTearDown(() => root.delete(recursive: true));
      final harness = await _createControllerHarness();
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      await controller.createMarkdownFile();
      final bufferId = controller.state.activeBuffer!.id;
      controller.updateActiveText('# Ordinary saved note\n');
      final destination = p.join(root.path, 'notes.md');

      expect(await controller.saveActiveAs(destination), isTrue);

      final state = controller.state;
      expect(state.workspace?.kind, WorkspaceKind.writersideModule);
      expect(state.activeBuffer?.id, bufferId);
      expect(state.activeBuffer?.filePath, destination);
      final resolved = resolveWorkspaceDocumentContext(
        state.workspace!,
        state.activeBuffer!,
      );
      expect(resolved.kind, DocumentKind.markdown);
      expect(resolved.markdownMode, MarkdownMode.commonMark);
      expect(state.workspace?.markdown?.mode, MarkdownMode.commonMark);
    }),
  );

  test(
    'Writerside refresh preserves saved Markdown outside the workspace root',
    (() async {
      final root = await _createWritableWritersideFixture('external-save');
      final external = await Directory.systemTemp.createTemp(
        'busymark-writerside-external-note-',
      );
      addTearDown(() => root.delete(recursive: true));
      addTearDown(() => external.delete(recursive: true));
      final harness = await _createControllerHarness();
      final controller = harness.controller;
      await controller.openPath(root.path);
      await controller.createMarkdownFile();
      final bufferId = controller.state.activeBuffer!.id;
      const source = '''# External note

CommonMark paragraph.

- remains open
''';
      controller.updateActiveText(source);
      final destination = p.join(external.path, 'note.md');

      expect(await controller.saveActiveAs(destination), isTrue);
      expect(
        controller.state.workspace!.files.any(
          (file) => file.absolutePath == destination,
        ),
        isFalse,
      );
      expect(await controller.refreshWorkspaceFromDisk(), isTrue);

      final state = controller.state;
      final buffer = state.documentBuffers.singleWhere(
        (candidate) => candidate.id == bufferId,
      );
      expect(state.workspace?.kind, WorkspaceKind.writersideModule);
      expect(state.activeBuffer?.id, bufferId);
      expect(buffer.filePath, destination);
      expect(buffer.diskState, DocumentDiskState.present);
      expect(buffer.text, source);
      expect(state.activeText, source);
      final resolved = resolveWorkspaceDocumentContext(
        state.workspace!,
        buffer,
      );
      expect(resolved.kind, DocumentKind.markdown);
      expect(resolved.markdownMode, MarkdownMode.commonMark);
      expect(state.workspace?.markdown?.mode, MarkdownMode.commonMark);
      expect(state.workspace?.markdown?.source, source);
      expect(
        state.preview?.blocks.map((block) => block.kind),
        containsAll(<PreviewBlockKind>[
          PreviewBlockKind.heading,
          PreviewBlockKind.paragraph,
          PreviewBlockKind.list,
        ]),
      );
    }),
  );

  test(
    'saving untitled Markdown into discovered topics reclassifies it',
    (() async {
      final root = await _createWritableWritersideFixture('topic-save');
      addTearDown(() => root.delete(recursive: true));
      final harness = await _createControllerHarness();
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      await controller.createMarkdownFile();
      final bufferId = controller.state.activeBuffer!.id;
      controller.updateActiveText('# Newly discovered topic\n');
      final destination = p.join(root.path, 'topics', 'new-topic.md');

      expect(await controller.saveActiveAs(destination), isTrue);

      final state = controller.state;
      expect(state.workspace?.kind, WorkspaceKind.writersideModule);
      expect(state.activeBuffer?.id, bufferId);
      expect(state.activeBuffer?.filePath, destination);
      final resolved = resolveWorkspaceDocumentContext(
        state.workspace!,
        state.activeBuffer!,
      );
      expect(resolved.kind, DocumentKind.writersideMarkdownTopic);
      expect(resolved.markdownMode, MarkdownMode.writersideMarkdown);
      expect(state.workspace?.markdown?.mode, MarkdownMode.writersideMarkdown);
    }),
  );

  test(
    'saving multiple untitled documents creates normal file buffers',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-multiple-untitled-',
      );
      final firstFile = File(p.join(directory.path, 'first.md'));
      final secondFile = File(p.join(directory.path, 'second.md'));
      final harness = await _createControllerHarness();
      final settingsController = harness.settingsController;
      final controller = harness.controller;

      await controller.createMarkdownFile();
      controller.updateActiveText('# First draft\n');
      await controller.createMarkdownFile();
      controller.updateActiveText('# Second draft\n');
      expect(controller.state.documentBuffers, hasLength(2));

      expect(await controller.saveActiveAs(secondFile.path), isTrue);
      expect(controller.state.workspace?.kind, WorkspaceKind.singleMarkdown);
      expect(controller.state.activeBuffer?.filePath, secondFile.path);
      controller.updateActiveText('# Second saved again\n');
      expect(await controller.saveActive(), isTrue);
      expect(await secondFile.readAsString(), '# Second saved again\n');

      expect(await controller.activatePreviousOpenFileTab(), isTrue);
      expect(controller.state.activeBuffer?.filePath, isNull);
      expect(await controller.saveActiveAs(firstFile.path), isTrue);
      expect(controller.state.documentBuffers, hasLength(2));
      expect(
        controller.state.documentBuffers.map((buffer) => buffer.filePath),
        containsAll([firstFile.path, secondFile.path]),
      );

      final firstId = controller.state.activeBuffer!.id;
      expect(await controller.closeDocumentBuffer(firstId), isTrue);
      expect(controller.state.documentBuffers, hasLength(1));
      final secondId = controller.state.activeBuffer!.id;
      expect(await controller.closeDocumentBuffer(secondId), isTrue);
      expect(controller.state.documentBuffers, isEmpty);

      controller.dispose();
      settingsController.dispose();
      await directory.delete(recursive: true);
    },
  );

  test(
    'save as refuses an existing file unless overwrite is explicit',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-save-as-existing-',
      );
      final file = File('${directory.path}/existing.md');
      await file.writeAsString('# Existing\n');
      final harness = await _createControllerHarness();
      final settingsController = harness.settingsController;
      final controller = harness.controller;

      await controller.createMarkdownFile();
      controller.updateActiveText('# Draft\n');

      expect(await controller.saveActiveAs(file.path), isFalse);
      expect(await file.readAsString(), '# Existing\n');
      expect(controller.state.workspace?.kind, WorkspaceKind.untitledMarkdown);
      expect(controller.state.isDirty, isTrue);
      expect(controller.state.message?.code, WorkspaceMessageCode.saveFailed);

      final overwritten = await controller.saveActiveAs(
        file.path,
        overwriteExisting: true,
      );
      expect(overwritten, isTrue);
      expect(await file.readAsString(), '# Draft\n');

      controller.dispose();
      settingsController.dispose();
      await directory.delete(recursive: true);
    },
  );

  for (final linkedParent in [false, true]) {
    test(
      'save as explicit overwrite replaces the final symlink only (linked parent: $linkedParent)',
      () async {
        final root = await Directory.systemTemp.createTemp(
          'busymark-save-as-symlink-',
        );
        addTearDown(() => root.delete(recursive: true));
        final directory = await Directory(p.join(root.path, 'docs')).create();
        final target = File(p.join(directory.path, 'target.md'));
        final link = Link(p.join(directory.path, 'note.md'));
        await target.writeAsString('# Target\n');
        await link.create(target.path);
        final harness = await _createControllerHarness();
        final controller = harness.controller._notifier;
        await controller.createMarkdownFile();
        controller.updateActiveText('# Draft\n');

        var path = link.path;
        SaveDestination? authorization;
        if (linkedParent) {
          final alias = await Link(
            p.join(root.path, 'alias'),
          ).create(directory.path);
          path = p.join(alias.path, 'note.md');
          authorization = SaveDestination.inspect(
            path,
            kind: SaveDestinationKind.fileOrSymbolicLink,
          );
        }
        expect(
          await controller.saveActiveAs(
            path,
            overwriteExisting: true,
            authorization: authorization,
          ),
          isTrue,
        );
        expect(
          await FileSystemEntity.type(link.path, followLinks: false),
          FileSystemEntityType.file,
        );
        expect(await File(link.path).readAsString(), '# Draft\n');
        expect(await target.readAsString(), '# Target\n');
      },
      skip: Platform.isWindows ? 'POSIX symlink behavior only.' : false,
    );
  }

  test(
    'save as preserves source edits for an untitled Markdown file',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-save-as-source-',
      );
      final file = File('${directory.path}/created.md');
      final harness = await _createControllerHarness();
      final settingsController = harness.settingsController;
      final controller = harness.controller;
      const editedText = '# Created\n\nDraft text.';

      await controller.createMarkdownFile();
      controller.updateActiveText(editedText, sourceFilePath: '');

      expect(controller.state.activeText, editedText);
      expect(await controller.saveActiveAs(file.path), isTrue);
      expect(await file.readAsString(), editedText);
      expect(controller.state.activeText, editedText);
      expect(controller.state.workspace?.activeFilePath, file.path);
      expect(controller.state.isDirty, isFalse);

      controller.dispose();
      settingsController.dispose();
      await directory.delete(recursive: true);
    },
  );

  test('save as preserves edits made while writing the file', () async {
    final directory = await Directory.systemTemp.createTemp(
      'busymark-save-as-edit-during-write-',
    );
    final file = File(p.join(directory.path, 'created.md'));
    final service = _DelayedSaveAsWorkspaceService(pauseWrite: true);
    final harness = await _createControllerHarness(service: service);
    final settingsController = harness.settingsController;
    final controller = harness.controller;

    await controller.createMarkdownFile();
    controller.updateActiveText('# First draft\n');

    final save = controller.saveActiveAs(file.path);
    await service.writeStarted.future;
    controller.updateActiveText('# Newer draft\n');
    service.releaseWrite();

    expect(await save, isTrue);
    expect(await file.readAsString(), '# First draft\n');
    expect(controller.state.workspace?.activeFilePath, file.path);
    expect(controller.state.activeText, '# Newer draft\n');
    expect(controller.state.isDirty, isTrue);

    expect(await controller.saveActive(), isTrue);
    expect(await file.readAsString(), '# Newer draft\n');
    expect(controller.state.isDirty, isFalse);

    controller.dispose();
    settingsController.dispose();
    await directory.delete(recursive: true);
  });

  test('save as completes against its buffer after switching tabs', () async {
    final directory = await Directory.systemTemp.createTemp(
      'busymark-save-as-switch-tab-',
    );
    final file = File(p.join(directory.path, 'created.md'));
    final service = _DelayedSaveAsWorkspaceService(pauseWrite: true);
    final harness = await _createControllerHarness(service: service);
    final controller = harness.controller;

    await controller.createMarkdownFile();
    controller.updateActiveText('# Saved in background\n');
    final savedBufferId = controller.state.activeBuffer!.id;
    final save = controller.saveActiveAs(file.path);
    await service.writeStarted.future;

    await controller.createMarkdownFile();
    final activeUntitledId = controller.state.activeBuffer!.id;
    service.releaseWrite();

    expect(await save, isTrue);
    final savedBuffer = controller.state.documentBuffers.singleWhere(
      (buffer) => buffer.id == savedBufferId,
    );
    expect(savedBuffer.filePath, file.path);
    expect(savedBuffer.isDirty, isFalse);
    expect(controller.state.activeBuffer?.id, activeUntitledId);
    expect(controller.state.activeBuffer?.isUntitled, isTrue);
    expect(await file.readAsString(), '# Saved in background\n');

    await directory.delete(recursive: true);
  });

  test('save as preserves edits made while reopening the file', () async {
    final directory = await Directory.systemTemp.createTemp(
      'busymark-save-as-edit-during-open-',
    );
    final file = File(p.join(directory.path, 'created.md'));
    final service = _DelayedSaveAsWorkspaceService(pauseOpen: true);
    final harness = await _createControllerHarness(service: service);
    final settingsController = harness.settingsController;
    final controller = harness.controller;

    await controller.createMarkdownFile();
    controller.updateActiveText('# First draft\n');

    final save = controller.saveActiveAs(file.path);
    await service.openStarted.future;
    controller.updateActiveText('# Newer draft\n');
    service.releaseOpen();

    expect(await save, isTrue);
    expect(await file.readAsString(), '# First draft\n');
    expect(controller.state.workspace?.activeFilePath, file.path);
    expect(controller.state.activeText, '# Newer draft\n');
    expect(controller.state.isDirty, isTrue);

    expect(await controller.saveActive(), isTrue);
    expect(await file.readAsString(), '# Newer draft\n');
    expect(controller.state.isDirty, isFalse);

    controller.dispose();
    settingsController.dispose();
    await directory.delete(recursive: true);
  });

  test('switching active files reparses outline for the new file', () async {
    final harness = await _createControllerHarness();
    final settingsController = harness.settingsController;
    final controller = harness.controller;

    await controller.openPath('test/fixtures/markdown');
    final otherFile = controller.state.workspace!.files.singleWhere(
      (file) => file.relativePath == 'other.md',
    );

    await controller.openActiveFile(otherFile.absolutePath);

    expect(controller.state.workspace?.activeFilePath, otherFile.absolutePath);
    expect(
      controller.state.workspace?.markdown?.filePath,
      otherFile.absolutePath,
    );
    expect(controller.state.workspace?.markdown?.title, 'Other');
    expect(
      controller.state.workspace?.markdown?.headings.map(
        (heading) => heading.text,
      ),
      contains('Target'),
    );

    controller.dispose();
    settingsController.dispose();
  });

  test(
    'stale validation after save and tab switch does not restore previous file',
    () async {
      final service = _DelayedValidationWorkspaceService();
      final harness = await _createControllerHarness(service: service);
      final settingsController = harness.settingsController;
      final controller = harness.controller;

      await controller.openPath(service.rootPath);
      controller.updateActiveText('# Dirty A\n');

      final validation = controller.validateActive();
      await service.validationStarted.future;

      expect(await controller.saveActive(), isTrue);
      expect(await controller.openActiveFile(service.bPath), isTrue);
      controller.updateActiveText('# Dirty B\n');
      expect(await controller.saveActive(), isTrue);

      expect(controller.state.workspace?.activeFilePath, service.bPath);
      expect(controller.state.activeText, '# Dirty B\n');
      expect(service.savedTexts, ['# Dirty A\n', '# Dirty B\n']);

      service.finishValidation();
      await validation;

      expect(controller.state.workspace?.activeFilePath, service.bPath);
      expect(controller.state.activeText, '# Dirty B\n');

      controller.dispose();
      settingsController.dispose();
    },
  );

  test(
    'validation completing after save preserves the saved snapshot',
    () async {
      final service = _DelayedValidationWorkspaceService();
      final harness = await _createControllerHarness(service: service);
      final settingsController = harness.settingsController;
      final controller = harness.controller;
      await settingsController.setValidateOnEdit(false);

      await controller.openPath(service.rootPath);
      controller.updateActiveText('# Dirty A\n');
      final validation = controller.validateActive();
      await service.validationStarted.future;

      expect(await controller.saveActive(), isTrue);
      final savedSnapshot = controller.state.activeBuffer!.diskSnapshot!;
      expect(savedSnapshot.contentHash, '# Dirty A\n');

      service.finishValidation();
      await validation;

      final finalSnapshot = controller.state.activeBuffer!.diskSnapshot!;
      expect(finalSnapshot.contentHash, savedSnapshot.contentHash);
      expect(finalSnapshot.modifiedAt, savedSnapshot.modifiedAt);

      controller.updateActiveText('# Dirty A again\n');
      expect(await controller.saveActive(), isTrue);
      expect(
        controller.state.message?.code,
        isNot(WorkspaceMessageCode.saveBlockedFileChangedOnDisk),
      );

      controller.dispose();
      settingsController.dispose();
    },
  );

  test('Source defers preview work until a preview mode is visible', () async {
    final service = _PreviewTrackingWorkspaceService();
    final harness = await _createControllerHarness(service: service);
    final settingsController = harness.settingsController;
    final controller = harness.controller;
    await settingsController.setAutoSave(false);
    await settingsController.setValidateOnEdit(false);
    await controller.openPath('test/fixtures/markdown/basic.md');
    controller.updateActiveEditorMode(DocumentViewModePreference.source);
    service.resetCounts();

    controller.updateActiveSourceText('# Source edit one\n');
    controller.updateActiveSourceText('# Source edit two\n');
    controller.updateActiveText('# Source discrete edit\n');
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(service.reparseCount, greaterThan(0));
    expect(service.asyncPreviewBuildCount, 0);
    expect(
      controller.state.liveOutline?.headings.single.text,
      'Source discrete edit',
    );

    service.resetCounts();
    controller.updateActiveEditorMode(DocumentViewModePreference.preview);
    await _waitFor(
      () => controller.state.preview?.title == 'Source discrete edit',
    );

    expect(service.reparseCount, 1);
    expect(controller.state.activeText, '# Source discrete edit\n');

    service.resetCounts();
    controller.updateActiveEditorMode(DocumentViewModePreference.split);
    controller.updateActiveSourceText('# Live split edit\n');
    await _waitFor(() => controller.state.preview?.title == 'Live split edit');

    expect(service.reparseCount, 1);

    controller.dispose();
    settingsController.dispose();
  });

  test(
    'Source-only validation still runs when validate-on-edit is enabled',
    () async {
      final service = _PreviewTrackingWorkspaceService();
      final harness = await _createControllerHarness(service: service);
      final settingsController = harness.settingsController;
      final controller = harness.controller;
      await settingsController.setAutoSave(false);
      await settingsController.setValidateOnEdit(true);
      await controller.openPath('test/fixtures/markdown/basic.md');
      controller.updateActiveEditorMode(DocumentViewModePreference.source);
      service.resetCounts();

      controller.updateActiveSourceText('# Validate this Source edit\n');
      await _waitFor(
        () =>
            controller.state.workspace?.markdown?.source ==
            '# Validate this Source edit\n',
      );

      expect(service.reparseCount, 1);
      expect(service.synchronousPreviewBuildCount, 0);
      expect(service.asyncPreviewBuildCount, 0);

      controller.updateActiveEditorMode(DocumentViewModePreference.preview);
      await _waitFor(
        () => controller.state.preview?.title == 'Validate this Source edit',
      );

      expect(service.reparseCount, 2);
      expect(service.synchronousPreviewBuildCount, 1);
      expect(service.asyncPreviewBuildCount, 0);

      controller.dispose();
      settingsController.dispose();
    },
  );

  test(
    'stale text update from previous file cannot dirty active tab',
    () async {
      final service = _DelayedValidationWorkspaceService();
      final harness = await _createControllerHarness(service: service);
      final settingsController = harness.settingsController;
      final controller = harness.controller;

      await controller.openPath(service.rootPath);
      expect(await controller.openActiveFile(service.bPath), isTrue);

      controller.updateActiveText('# Stale A\n', sourceFilePath: service.aPath);

      expect(controller.state.workspace?.activeFilePath, service.bPath);
      expect(controller.state.activeText, '# B\n');
      expect(controller.state.isDirty, isFalse);
      expect(await controller.autoSaveActiveIfNeeded(), isTrue);
      expect(service.savedTexts, isEmpty);

      controller.dispose();
      settingsController.dispose();
    },
  );

  test('folder workspaces track open file tabs without duplicates', () async {
    final harness = await _createControllerHarness();
    final settingsController = harness.settingsController;
    final controller = harness.controller;

    await controller.openPath('test/fixtures/markdown');
    final initialPath = controller.state.workspace!.activeFilePath!;
    final otherFile = controller.state.workspace!.files.singleWhere(
      (file) => file.relativePath == 'other.md',
    );

    expect(controller.state.workspace?.openFilePaths, [initialPath]);

    await controller.openActiveFile(otherFile.absolutePath);
    await controller.openActiveFile(initialPath);

    expect(controller.state.workspace?.activeFilePath, initialPath);
    expect(controller.state.workspace?.openFilePaths, [
      initialPath,
      otherFile.absolutePath,
    ]);

    controller.dispose();
    settingsController.dispose();
  });

  test('Save All writes every dirty file-backed buffer', () async {
    final directory = await Directory.systemTemp.createTemp(
      'busymark-save-all-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final first = File(p.join(directory.path, 'a.md'))
      ..writeAsStringSync('# A\n');
    final second = File(p.join(directory.path, 'b.md'))
      ..writeAsStringSync('# B\n');
    final harness = await _createControllerHarness();
    final settingsController = harness.settingsController;
    final controller = harness.controller;

    await controller.openPath(directory.path);
    controller.updateActiveText('# Edited A\n');
    expect(await controller.openActiveFile(second.path), isTrue);
    controller.updateActiveText('# Edited B\n');

    final result = await controller.saveAll();

    expect(result.savedBufferIds, hasLength(2));
    expect(result.failedBufferIds, isEmpty);
    expect(result.conflictBufferIds, isEmpty);
    expect(controller.state.dirtyBuffers, isEmpty);
    expect(controller.state.workspace?.activeFilePath, second.path);
    expect(first.readAsStringSync(), '# Edited A\n');
    expect(second.readAsStringSync(), '# Edited B\n');

    controller.dispose();
    settingsController.dispose();
  });

  test(
    'Save All can be scoped without saving unrelated dirty buffers',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-save-selected-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final first = File(p.join(directory.path, 'a.md'))
        ..writeAsStringSync('# A\n');
      final second = File(p.join(directory.path, 'b.md'))
        ..writeAsStringSync('# B\n');
      final unrelated = File(p.join(directory.path, 'outside.md'))
        ..writeAsStringSync('# Outside\n');
      final harness = await _createControllerHarness();
      final settingsController = harness.settingsController;
      final controller = harness.controller;

      await controller.openPath(directory.path);
      controller.updateActiveText('# Edited A\n');
      expect(await controller.openActiveFile(second.path), isTrue);
      controller.updateActiveText('# Edited B\n');
      expect(await controller.openActiveFile(unrelated.path), isTrue);
      controller.updateActiveText('# Edited outside\n');
      final selectedIds = controller.state.documentBuffers
          .where(
            (buffer) =>
                buffer.filePath == first.path || buffer.filePath == second.path,
          )
          .map((buffer) => buffer.id)
          .toList();

      final result = await controller.saveAll(bufferIds: selectedIds);

      expect(result.savedBufferIds, unorderedEquals(selectedIds));
      expect(first.readAsStringSync(), '# Edited A\n');
      expect(second.readAsStringSync(), '# Edited B\n');
      expect(unrelated.readAsStringSync(), '# Outside\n');
      expect(controller.state.dirtyBuffers.map((buffer) => buffer.filePath), [
        unrelated.path,
      ]);

      controller.dispose();
      settingsController.dispose();
    },
  );

  test(
    'selected dirty buffers can be discarded without changing tabs',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-discard-selected-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final first = File(p.join(directory.path, 'a.md'))
        ..writeAsStringSync('# A\n');
      final second = File(p.join(directory.path, 'b.md'))
        ..writeAsStringSync('# B\n');
      final harness = await _createControllerHarness();
      final settingsController = harness.settingsController;
      final controller = harness.controller;

      await controller.openPath(directory.path);
      controller.updateActiveText('# Edited A\n');
      expect(await controller.openActiveFile(second.path), isTrue);
      controller.updateActiveText('# Edited B\n');
      final dirtyIds = controller.state.dirtyBuffers
          .map((buffer) => buffer.id)
          .toList();

      expect(await controller.discardDocumentBuffers(dirtyIds), isTrue);

      expect(controller.state.workspace?.activeFilePath, second.path);
      expect(controller.state.dirtyBuffers, isEmpty);
      expect(first.readAsStringSync(), '# A\n');
      expect(second.readAsStringSync(), '# B\n');
      expect(controller.state.activeText, '# B\n');

      controller.dispose();
      settingsController.dispose();
    },
  );

  test('closing active file tabs selects a neighboring tab', () async {
    final harness = await _createControllerHarness();
    final settingsController = harness.settingsController;
    final controller = harness.controller;

    await controller.openPath('test/fixtures/markdown');
    final initialPath = controller.state.workspace!.activeFilePath!;
    final otherFile = controller.state.workspace!.files.singleWhere(
      (file) => file.relativePath == 'other.md',
    );
    final linksFile = controller.state.workspace!.files.singleWhere(
      (file) => file.relativePath == 'links_images.md',
    );

    await controller.openActiveFile(otherFile.absolutePath);
    await controller.openActiveFile(linksFile.absolutePath);
    await controller.closeOpenFileTab(otherFile.absolutePath);

    expect(controller.state.workspace?.activeFilePath, linksFile.absolutePath);
    expect(controller.state.workspace?.openFilePaths, [
      initialPath,
      linksFile.absolutePath,
    ]);

    await controller.closeOpenFileTab(linksFile.absolutePath);

    expect(controller.state.workspace?.activeFilePath, initialPath);
    expect(controller.state.workspace?.openFilePaths, [initialPath]);

    await controller.closeOpenFileTab(initialPath);

    expect(controller.state.workspace?.activeFilePath, isNull);
    expect(controller.state.activeBuffer?.diskSnapshot, isNull);
    expect(controller.state.workspace?.openFilePaths, isEmpty);
    expect(controller.state.activeText, isEmpty);
    expect(controller.state.preview, isNull);
    expect(controller.state.isDirty, isFalse);

    controller.dispose();
    settingsController.dispose();
  });

  test('activating sibling file tabs wraps around the open tabs', () async {
    final harness = await _createControllerHarness();
    final settingsController = harness.settingsController;
    final controller = harness.controller;

    await controller.openPath('test/fixtures/markdown');
    final initialPath = controller.state.workspace!.activeFilePath!;
    final otherFile = controller.state.workspace!.files.singleWhere(
      (file) => file.relativePath == 'other.md',
    );
    final linksFile = controller.state.workspace!.files.singleWhere(
      (file) => file.relativePath == 'links_images.md',
    );

    await controller.openActiveFile(otherFile.absolutePath);
    await controller.openActiveFile(linksFile.absolutePath);

    expect(controller.state.workspace?.activeFilePath, linksFile.absolutePath);

    await controller.activateNextOpenFileTab();

    expect(controller.state.workspace?.activeFilePath, initialPath);

    await controller.activatePreviousOpenFileTab();

    expect(controller.state.workspace?.activeFilePath, linksFile.absolutePath);

    await controller.activatePreviousOpenFileTab();

    expect(controller.state.workspace?.activeFilePath, otherFile.absolutePath);

    controller.dispose();
    settingsController.dispose();
  });

  test('closing all file tabs clears the active editor state', () async {
    final harness = await _createControllerHarness();
    final settingsController = harness.settingsController;
    final controller = harness.controller;

    await controller.openPath('test/fixtures/markdown');
    final otherFile = controller.state.workspace!.files.singleWhere(
      (file) => file.relativePath == 'other.md',
    );
    final linksFile = controller.state.workspace!.files.singleWhere(
      (file) => file.relativePath == 'links_images.md',
    );

    await controller.openActiveFile(otherFile.absolutePath);
    await controller.openActiveFile(linksFile.absolutePath);

    await controller.closeAllOpenFileTabs();

    expect(controller.state.workspace?.activeFilePath, isNull);
    expect(controller.state.activeBuffer?.diskSnapshot?.modifiedAt, isNull);
    expect(controller.state.activeBuffer?.diskSnapshot, isNull);
    expect(controller.state.workspace?.openFilePaths, isEmpty);
    expect(controller.state.workspace?.markdown, isNull);
    expect(controller.state.workspace?.diagnostics, isEmpty);
    expect(controller.state.activeText, isEmpty);
    expect(controller.state.preview, isNull);
    expect(controller.state.isDirty, isFalse);

    controller.dispose();
    settingsController.dispose();
  });

  test(
    'closing all tabs aborts when a document changes during history flush',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-close-all-edit-race-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final path = p.join(directory.path, 'a.md');
      await File(path).writeAsString('# A\n');
      final historyStore = _BlockingHistoryCaptureStore();
      final harness = await _createControllerHarness(
        localHistoryStore: historyStore,
      );
      await harness.settingsController.setValidateOnEdit(false);
      final controller = harness.controller;
      await controller.openPath(directory.path);
      await _waitFor(() => historyStore.captureCount > 0);
      controller.updateActiveSourceText('# Pending checkpoint\n');
      expect(await controller.autoSaveActiveIfNeeded(), isTrue);
      expect(controller.state.activeBuffer?.isDirty, isFalse);

      historyStore.blockNextCapture = true;
      final close = controller.closeAllOpenFileTabs();
      await historyStore.captureStarted.future;
      controller.updateActiveSourceText('# Changed while Close All waits\n');
      controller.updateActiveEditorState(
        controller.state.activeBuffer!.editorState.copyWith(
          selection: const TextSelection.collapsed(offset: 9),
        ),
      );
      final live = controller.state.activeBuffer!;

      historyStore.releaseCapture.complete();
      expect(await close, isFalse);
      final surviving = controller.state.documentBuffers.singleWhere(
        (buffer) => buffer.id == live.id,
      );
      expect(surviving.text, live.text);
      expect(surviving.isDirty, isTrue);
      expect(surviving.editorState.selection, live.editorState.selection);
      expect(surviving.editorState.undoState, same(live.editorState.undoState));
      expect(controller.undoActiveBuffer(), isTrue);
      expect(controller.state.activeText, '# Pending checkpoint\n');
    },
  );

  test(
    'closing all tabs cannot clear workspace state replaced during flush',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-close-all-workspace-race-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final path = p.join(directory.path, 'a.md');
      await File(path).writeAsString('# A\n');
      final historyStore = _BlockingHistoryCaptureStore();
      final harness = await _createControllerHarness(
        localHistoryStore: historyStore,
      );
      final controller = harness.controller;
      await controller.openPath(directory.path);
      await _waitFor(() => historyStore.captureCount > 0);
      controller.updateActiveSourceText('# Pending checkpoint\n');
      expect(await controller.autoSaveActiveIfNeeded(), isTrue);
      final closingWorkspace = controller.state.workspace;

      historyStore.blockNextCapture = true;
      final close = controller.closeAllOpenFileTabs();
      await historyStore.captureStarted.future;
      await controller.createMarkdownFile();
      final replacementWorkspace = controller.state.workspace;
      final replacementBuffer = controller.state.activeBuffer!;
      expect(replacementWorkspace, isNot(same(closingWorkspace)));
      expect(replacementBuffer.isUntitled, isTrue);

      historyStore.releaseCapture.complete();
      expect(await close, isFalse);
      expect(controller.state.workspace, same(replacementWorkspace));
      expect(
        controller.state.documentBuffers.any(
          (buffer) => buffer.id == replacementBuffer.id,
        ),
        isTrue,
      );
      expect(controller.state.activeBufferId, replacementBuffer.id);
    },
  );

  test(
    'failed open preserves the current workspace and dirty document',
    () async {
      final harness = await _createControllerHarness();
      final settingsController = harness.settingsController;
      final controller = harness.controller;

      await controller.openPath('test/fixtures/markdown/basic.md');
      final workspaceId = controller.state.workspace!.id;
      final bufferId = controller.state.activeBufferId;
      await controller.openPath('test/fixtures/markdown/does-not-exist.md');
      expect(controller.state.workspace?.id, workspaceId);
      expect(controller.state.activeBufferId, bufferId);
      expect(controller.state.message?.code, WorkspaceMessageCode.openFailed);

      await settingsController.setAutoSave(false);
      controller.updateActiveText('# Unsaved work\n');
      await controller.openPath('test/fixtures/markdown/does-not-exist.md');

      expect(controller.state.workspace?.id, workspaceId);
      expect(controller.state.activeBufferId, bufferId);
      expect(controller.state.activeText, '# Unsaved work\n');
      expect(controller.state.hasUnsavedChanges, isTrue);
      expect(controller.state.isLoading, isFalse);

      controller.dispose();
      settingsController.dispose();
    },
  );

  test(
    'math renderer failures become source-linked runtime diagnostics',
    () async {
      final harness = await _createControllerHarness();
      final controller = harness.controller;
      await controller.openPath('test/fixtures/markdown/basic.md');
      final path = controller.state.workspace!.activeFilePath!;
      final span = SourceSpan.fromOffsets(
        filePath: path,
        source: controller.state.activeText,
        startOffset: 0,
        endOffset: 4,
      );

      controller.updateMathRenderDiagnostic(
        expressionId: 'inline-b0-i0',
        code: 'math.invalidTex',
        sourceSpan: span,
      );

      final workspace = controller.state.workspace!;
      expect(workspace.runtimeDiagnostics.single.code, 'math.invalidTex');
      expect(workspace.runtimeDiagnostics.single.sourceSpan, same(span));
      expect(
        workspace.allDiagnostics,
        contains(workspace.runtimeDiagnostics.single),
      );

      controller.updateMathRenderDiagnostic(
        expressionId: 'inline-b0-i0',
        code: null,
        sourceSpan: span,
      );
      expect(controller.state.workspace!.runtimeDiagnostics, isEmpty);

      controller.updateMathRenderDiagnostic(
        expressionId: 'inline-b0-i0',
        code: 'math.invalidTex',
        sourceSpan: span,
      );
      controller.updateActiveText('${controller.state.activeText}\n');
      expect(controller.state.workspace!.runtimeDiagnostics, isEmpty);
      await _waitFor(
        () =>
            controller.state.workspace?.markdown?.source ==
            controller.state.activeText,
      );
    },
  );

  test('validate on edit setting controls live diagnostics only', () async {
    final harness = await _createControllerHarness();
    final settingsController = harness.settingsController;
    await settingsController.setValidateOnEdit(false);
    final controller = harness.controller;

    await controller.openPath('test/fixtures/markdown/other.md');
    controller.updateActiveText('# Changed\n\nVisible preview.');
    await Future<void>.delayed(Duration.zero);

    expect(controller.state.workspace?.markdown?.title, 'Other');
    expect(controller.state.preview?.blocks.map((block) => block.text), [
      'Changed',
      'Visible preview.',
    ]);

    controller.dispose();
    settingsController.dispose();
  });

  test('auto save waits for an idle delay before writing', () async {
    final service = _AutosaveWorkspaceService();
    final harness = await _createControllerHarness(service: service);
    final settingsController = harness.settingsController;
    final controller = harness.controller;

    await controller.openPath(service.path);
    controller.updateActiveText('# Draft\n');
    await Future<void>.delayed(const Duration(milliseconds: 500));

    expect(service.savedTexts, isEmpty);
    expect(controller.state.isDirty, isTrue);

    // An unrelated settings change must not restart the idle deadline.
    await settingsController.setWordWrap(!settingsController.state.wordWrap);
    await Future<void>.delayed(const Duration(milliseconds: 1200));

    expect(service.savedTexts, ['# Draft\n']);
    expect(controller.state.isDirty, isFalse);

    controller.dispose();
    settingsController.dispose();
  });

  test(
    'Undo and Redo reschedule autosave after the prior save settled',
    () async {
      final service = _AutosaveWorkspaceService();
      final harness = await _createControllerHarness(service: service);
      final controller = harness.controller;

      await controller.openPath(service.path);
      controller.updateActiveText('# Changed\n');
      await _waitFor(() => service.savedTexts.length == 1);
      expect(controller.state.isDirty, isFalse);

      expect(controller.undoActiveBuffer(), isTrue);
      expect(controller.state.activeText, '# Initial\n');
      await _waitFor(() => service.savedTexts.length == 2);
      expect(service.savedTexts.last, '# Initial\n');
      expect(controller.state.isDirty, isFalse);

      expect(controller.redoActiveBuffer(), isTrue);
      expect(controller.state.activeText, '# Changed\n');
      await _waitFor(() => service.savedTexts.length == 3);
      expect(service.savedTexts.last, '# Changed\n');
      expect(controller.state.isDirty, isFalse);
    },
  );

  test(
    'inactive document updates schedule autosave without changing tabs',
    () async {
      final service = _DelayedValidationWorkspaceService();
      final harness = await _createControllerHarness(service: service);
      final controller = harness.controller;

      await harness.settingsController.setValidateOnEdit(false);
      await controller.openPath(service.rootPath);
      final aId = controller.state.activeBuffer!.id;
      expect(await controller.openActiveFile(service.bPath), isTrue);
      final activeB = controller.state.activeBuffer!.id;

      expect(controller.updateDocumentText(aId, '# Inactive change\n'), isTrue);
      expect(controller.state.activeBufferId, activeB);
      await _waitFor(() => service.savedTexts.contains('# Inactive change\n'));
      expect(controller.state.activeBufferId, activeB);
      expect(
        controller.state.documentBuffers
            .singleWhere((buffer) => buffer.id == aId)
            .isDirty,
        isFalse,
      );
    },
  );

  test(
    'failed workspace refresh restores eligible autosave scheduling',
    () async {
      final service = _FailingRefreshAutosaveWorkspaceService();
      final harness = await _createControllerHarness(service: service);
      final controller = harness.controller;

      await controller.openPath(service.path);
      controller.updateActiveText('# Save after refresh failure\n');
      service.failRefresh = true;
      expect(await controller.refreshWorkspaceFromDisk(), isFalse);
      expect(controller.state.isDirty, isTrue);

      await _waitFor(() => service.savedTexts.isNotEmpty);
      expect(service.savedTexts, ['# Save after refresh failure\n']);
      expect(controller.state.isDirty, isFalse);
    },
  );

  test('disabled autosave stays disabled after a failed refresh', () async {
    final service = _FailingRefreshAutosaveWorkspaceService();
    final harness = await _createControllerHarness(service: service);
    final controller = harness.controller;

    await harness.settingsController.setAutoSave(false);
    await controller.openPath(service.path);
    controller.updateActiveText('# Remains dirty\n');
    service.failRefresh = true;
    expect(await controller.refreshWorkspaceFromDisk(), isFalse);
    await Future<void>.delayed(const Duration(milliseconds: 1700));

    expect(service.savedTexts, isEmpty);
    expect(controller.state.isDirty, isTrue);
  });

  test('auto save remains scheduled independently for inactive tabs', () async {
    final service = _DelayedValidationWorkspaceService();
    final harness = await _createControllerHarness(service: service);
    final settingsController = harness.settingsController;
    final controller = harness.controller;

    await settingsController.setValidateOnEdit(false);
    await controller.openPath(service.rootPath);
    controller.updateActiveText('# Dirty A\n');
    expect(await controller.openActiveFile(service.bPath), isTrue);
    controller.updateActiveText('# Dirty B\n');

    await _waitFor(() => service.savedTexts.length == 2);

    expect(service.savedTexts, containsAll(['# Dirty A\n', '# Dirty B\n']));
    expect(controller.state.dirtyBuffers, isEmpty);

    controller.dispose();
    settingsController.dispose();
  });

  test(
    'auto save preserves dirty state when edits happen during save',
    () async {
      final service = _AutosaveWorkspaceService(pauseFirstSave: true);
      final harness = await _createControllerHarness(service: service);
      final settingsController = harness.settingsController;
      final controller = harness.controller;

      await controller.openPath(service.path);
      controller.updateActiveText('# First\n');
      final firstSave = controller.autoSaveActiveIfNeeded();
      await service.firstSaveStarted.future;

      controller.updateActiveText('# Second\n');
      service.releaseFirstSave();

      expect(await firstSave, isTrue);
      expect(service.savedTexts, ['# First\n']);
      expect(controller.state.isDirty, isTrue);

      expect(await controller.autoSaveActiveIfNeeded(), isTrue);
      expect(service.savedTexts, ['# First\n', '# Second\n']);
      expect(controller.state.isDirty, isFalse);

      controller.dispose();
      settingsController.dispose();
    },
  );

  test('overlapping manual save writes the newer requested revision', () async {
    final service = _AutosaveWorkspaceService(pauseFirstSave: true);
    final harness = await _createControllerHarness(service: service);
    final settingsController = harness.settingsController;
    final controller = harness.controller;

    await settingsController.setAutoSave(false);
    await controller.openPath(service.path);
    controller.updateActiveText('# First\n');
    final firstSave = controller.saveActive();
    await service.firstSaveStarted.future;

    controller.updateActiveText('# Second\n');
    final secondSave = controller.saveActive();
    service.releaseFirstSave();

    expect(await firstSave, isTrue);
    expect(await secondSave, isTrue);
    expect(service.savedTexts, ['# First\n', '# Second\n']);
    expect(controller.state.isDirty, isFalse);

    controller.dispose();
    settingsController.dispose();
  });

  test(
    'manual save completes against its buffer after switching tabs',
    () async {
      final service = _AutosaveWorkspaceService(pauseFirstSave: true);
      final harness = await _createControllerHarness(service: service);
      final controller = harness.controller;

      await controller.openPath(service.path);
      controller.updateActiveText('# Saved while inactive\n');
      final savedBufferId = controller.state.activeBuffer!.id;
      final save = controller.saveActive();
      await service.firstSaveStarted.future;

      await controller.createMarkdownFile();
      expect(controller.state.activeBuffer?.id, isNot(savedBufferId));
      service.releaseFirstSave();

      expect(await save, isTrue);
      final savedBuffer = controller.state.documentBuffers.singleWhere(
        (buffer) => buffer.id == savedBufferId,
      );
      expect(savedBuffer.isDirty, isFalse);
      expect(savedBuffer.lastSavedText, '# Saved while inactive\n');
      expect(savedBuffer.diskSnapshot?.contentHash, '# Saved while inactive\n');
      expect(controller.state.activeBuffer?.isUntitled, isTrue);
    },
  );

  test('closing a buffer waits for its in-flight autosave', () async {
    final service = _AutosaveWorkspaceService(pauseFirstSave: true);
    final harness = await _createControllerHarness(service: service);
    final controller = harness.controller;

    await controller.openPath(service.path);
    controller.updateActiveText('# Pending close\n');
    final bufferId = controller.state.activeBuffer!.id;
    final autosave = controller.autoSaveActiveIfNeeded();
    await service.firstSaveStarted.future;

    var closeCompleted = false;
    final close = controller.closeDocumentBuffer(bufferId, discard: true).then((
      value,
    ) {
      closeCompleted = true;
      return value;
    });
    await Future<void>.delayed(Duration.zero);
    expect(closeCompleted, isFalse);
    expect(
      controller.state.documentBuffers.any((buffer) => buffer.id == bufferId),
      isTrue,
    );

    service.releaseFirstSave();
    expect(await autosave, isTrue);
    expect(await close, isTrue);
    expect(
      controller.state.documentBuffers.any((buffer) => buffer.id == bufferId),
      isFalse,
    );
  });

  test(
    'discard aborts when the document changes during protective history capture',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-close-history-race-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final path = p.join(directory.path, 'draft.md');
      await File(path).writeAsString('# Disk\n');
      final historyStore = _BlockingBeforeDiscardStore();
      final harness = await _createControllerHarness(
        localHistoryStore: historyStore,
      );
      await harness.settingsController.setAutoSave(false);
      final controller = harness.controller;
      await controller.openPath(path);
      controller.updateActiveText('# Approved discard state\n');
      final bufferId = controller.state.activeBuffer!.id;

      final close = controller.closeDocumentBuffer(bufferId, discard: true);
      await historyStore.captureStarted.future;
      controller.updateActiveText('# New edit while history is writing\n');
      historyStore.releaseCapture.complete();

      expect(await close, isFalse);
      final surviving = controller.state.documentBuffers.singleWhere(
        (buffer) => buffer.id == bufferId,
      );
      expect(surviving.text, '# New edit while history is writing\n');
      expect(surviving.isDirty, isTrue);
    },
  );

  test('discard waits for its buffer in-flight autosave', () async {
    final service = _AutosaveWorkspaceService(pauseFirstSave: true);
    final harness = await _createControllerHarness(service: service);
    final controller = harness.controller;

    await controller.openPath(service.path);
    controller.updateActiveText('# Pending discard\n');
    final autosave = controller.autoSaveActiveIfNeeded();
    await service.firstSaveStarted.future;

    var discardCompleted = false;
    final discard = controller.discardActiveChanges().then((value) {
      discardCompleted = true;
      return value;
    });
    await Future<void>.delayed(Duration.zero);
    expect(discardCompleted, isFalse);

    service.releaseFirstSave();
    expect(await autosave, isTrue);
    expect(await discard, isTrue);
    expect(controller.state.activeBuffer?.isDirty, isFalse);
    expect(controller.state.activeBuffer?.diskState, DocumentDiskState.present);
  });

  test(
    'manual save waits for an in-flight autosave of the same buffer',
    () async {
      final service = _AutosaveWorkspaceService(pauseFirstSave: true);
      final harness = await _createControllerHarness(service: service);
      final controller = harness.controller;

      await controller.openPath(service.path);
      controller.updateActiveText('# Autosave revision\n');
      final autosave = controller.autoSaveActiveIfNeeded();
      await service.firstSaveStarted.future;

      controller.updateActiveText('# Manual revision\n');
      final manualSave = controller.saveActive();
      await Future<void>.delayed(Duration.zero);

      expect(service.savedTexts, ['# Autosave revision\n']);
      service.releaseFirstSave();

      expect(await autosave, isTrue);
      expect(await manualSave, isTrue);
      expect(service.completedTexts, [
        '# Autosave revision\n',
        '# Manual revision\n',
      ]);
      expect(service.diskText, '# Manual revision\n');
      expect(controller.state.isDirty, isFalse);
    },
  );

  test('Save All waits for an in-flight autosave of the same buffer', () async {
    final service = _AutosaveWorkspaceService(pauseFirstSave: true);
    final harness = await _createControllerHarness(service: service);
    final controller = harness.controller;

    await controller.openPath(service.path);
    controller.updateActiveText('# Autosave revision\n');
    final autosave = controller.autoSaveActiveIfNeeded();
    await service.firstSaveStarted.future;

    controller.updateActiveText('# Save All revision\n');
    final saveAll = controller.saveAll();
    await Future<void>.delayed(Duration.zero);
    expect(service.savedTexts, ['# Autosave revision\n']);

    service.releaseFirstSave();
    expect(await autosave, isTrue);
    expect((await saveAll).succeeded, isTrue);
    expect(service.diskText, '# Save All revision\n');
    expect(controller.state.isDirty, isFalse);
  });

  test('queued Save All cannot save to the former Save As source', () async {
    final directory = await Directory.systemTemp.createTemp('save-all-rebind-');
    addTearDown(() => directory.delete(recursive: true));
    final a = File(p.join(directory.path, 'A.md'));
    final b = File(p.join(directory.path, 'B.md'));
    await a.writeAsString('S');
    final service = _PublishedSaveAsGate();
    final harness = await _createControllerHarness(service: service);
    await harness.settingsController.setAutoSave(false);
    final controller = harness.controller;
    await controller.openPath(a.path);
    final opening = controller.state.activeBuffer!.opening;

    final saveAs = controller.saveActiveAs(b.path);
    await service.published.future;
    expect(await b.readAsString(), 'S');
    expect(controller.state.activeBuffer!.filePath, a.path);
    controller.updateActiveText('T');
    final saveAll = controller.saveAll();
    service.resume.complete();

    expect(await saveAs, isTrue);
    final outcome = await saveAll;
    expect(await a.readAsString(), 'S');
    expect(await b.readAsString(), 'S');
    expect(outcome.succeeded, isFalse);
    final rebound = controller.state.activeBuffer!;
    expect(rebound.opening, same(opening));
    expect(rebound.filePath, b.path);
    expect(rebound.text, 'T');
    expect(rebound.isDirty, isTrue);

    await b.writeAsString('external');
    expect((await controller.saveAll()).conflictBufferIds, [rebound.id]);
    expect(await b.readAsString(), 'external');
    expect(controller.state.activeBuffer!.isDirty, isTrue);
  });

  test('Save As waits for an in-flight autosave of the same buffer', () async {
    final service = _AutosaveWorkspaceService(pauseFirstSave: true);
    final harness = await _createControllerHarness(service: service);
    final controller = harness.controller;

    await controller.openPath(service.path);
    controller.updateActiveText('# Autosave revision\n');
    final autosave = controller.autoSaveActiveIfNeeded();
    await service.firstSaveStarted.future;

    controller.updateActiveText('# Save As revision\n');
    final saveAs = controller.saveActiveAs('/tmp/busymark-save-as-copy.md');
    await Future<void>.delayed(Duration.zero);
    expect(service.savedTexts, ['# Autosave revision\n']);

    service.releaseFirstSave();
    expect(await autosave, isTrue);
    expect(await saveAs, isTrue);
    expect(service.diskText, '# Save As revision\n');
    expect(
      controller.state.activeBuffer?.filePath,
      '/tmp/busymark-save-as-copy.md',
    );
    expect(controller.state.isDirty, isFalse);
  });

  for (final failFirst in [false, true]) {
    test('restoration bounds tab reads and settles them before publication '
        '(failure=$failFirst)', () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-restore-reads-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final paths = [
        for (var i = 0; i < 9; i++) p.join(directory.path, 'tab$i.md'),
      ];
      for (var i = 0; i < paths.length; i++) {
        await File(paths[i]).writeAsString('# Restored $i\n\nПривет ⛵ $i.\n');
      }
      final service = _RestoreReadGateService(paths, failFirst: failFirst);
      final sessions = MemoryDocumentSessionStore()
        ..value = WorkspaceSessionSnapshot(
          workspacePath: directory.path,
          activeBufferId: 'tab7',
          tabs: [
            for (var i = 0; i < paths.length; i++)
              DocumentSessionEntry(
                id: 'tab$i',
                filePath: paths[i],
                untitledName: null,
                editorState: DocumentEditorState(
                  mode: DocumentViewModePreference.values[i % 4],
                ),
              ),
          ],
        );
      final harness = await _createControllerHarness(
        service: service,
        sessionStore: sessions,
        recoveryStore: MemoryDocumentRecoveryStore(),
        localHistoryStore: MemoryLocalHistoryStore(),
      );
      var settled = false;
      final restoring = harness.controller.restorePreviousSession().then((
        value,
      ) {
        settled = true;
        return value;
      });
      await service.started.future;
      // The fake path check completes in microtasks; file-read completion is
      // held by explicit gates. This observes admission without an I/O timeout.
      var openingBarrierSettled = false;
      final openingBarrier = harness.controller._notifier
          .waitForWorkspaceOpening()
          .then((_) => openingBarrierSettled = true);
      await Future<void>.delayed(Duration.zero);
      final admitted = service.pending;
      var settledWhilePeersPending = false;
      if (admitted == 4) {
        service.release(failFirst ? paths[0] : paths[3]);
        await service.finished[failFirst ? paths[0] : paths[3]]!.future;
        await Future<void>.delayed(Duration.zero);
        settledWhilePeersPending = settled;
        expect(openingBarrierSettled, isFalse);
        expect(harness.controller.state.workspace, isNull);
      }
      service.releaseAll();
      final restored = await restoring;
      await openingBarrier;
      expect(admitted, 4);
      expect(settledWhilePeersPending, isFalse);
      expect(service.maximumPending, lessThanOrEqualTo(4));
      expect(service.pending, 0);
      expect(restored, !failFirst);
      if (failFirst) {
        expect(harness.controller.state.workspace, isNull);
        expect(sessions.value!.tabs, hasLength(9));
      } else {
        final buffers = harness.controller.state.documentBuffers;
        expect(buffers.map((b) => b.id), [for (var i = 0; i < 9; i++) 'tab$i']);
        expect(harness.controller.state.activeBufferId, 'tab7');
        for (var i = 0; i < buffers.length; i++) {
          expect(buffers[i].text, await File(paths[i]).readAsString());
          expect(buffers[i].diskSnapshot, isNotNull);
          expect(
            buffers[i].editorState.mode,
            DocumentViewModePreference.values[i % 4],
          );
        }
      }
    });
  }

  test(
    'window close authorization survives a refresh of the saved revision',
    () async {
      final directory = await Directory.systemTemp.createTemp('close-refresh-');
      addTearDown(() => directory.delete(recursive: true));
      final file = File(p.join(directory.path, 'document.md'));
      await file.writeAsString('# Source\n');
      final harness = await _createControllerHarness();
      await harness.settingsController.setAutoSave(false);
      final controller = harness.controller._notifier;
      await controller.openPath(directory.path);
      await controller.openActiveFile(file.path);
      final before = harness.controller.state.activeBuffer!;
      final reviewed = controller.captureWindowCloseAuthorization();

      expect(
        await controller.refreshWorkspaceFromDiskPreservingOpenTabs(),
        isTrue,
      );
      final refreshed = harness.controller.state.activeBuffer!;
      expect(refreshed.opening, same(before.opening));
      expect(refreshed.diskSnapshot, isNot(same(before.diskSnapshot)));
      expect(controller.isWindowCloseAuthorizationCurrent(reviewed), isTrue);
      controller.updateActiveText('# New edit\n');
      expect(controller.isWindowCloseAuthorizationCurrent(reviewed), isFalse);
    },
  );

  test('clean shutdown waits for adopted recovery to be published', () async {
    final directory = await Directory.systemTemp.createTemp(
      'busymark-close-during-restore-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = File(p.join(directory.path, 'recovered.md'));
    await file.writeAsString('# Saved\n');
    final service = _RestoreOpenGateService();
    final load = await service.loadTextWithSnapshot(file.path);
    final sessions = MemoryDocumentSessionStore()
      ..value = WorkspaceSessionSnapshot(
        workspacePath: file.path,
        activeBufferId: 'recovered',
        tabs: [
          DocumentSessionEntry(
            id: 'recovered',
            filePath: file.path,
            untitledName: null,
            editorState: const DocumentEditorState(),
          ),
        ],
      );
    final recovery = MemoryDocumentRecoveryStore()
      ..value = RecoverySnapshot(
        cleanShutdown: false,
        entries: [
          DocumentRecoveryEntry(
            id: 'recovered',
            workspacePath: file.path,
            filePath: file.path,
            untitledName: null,
            text: '# Retained edit\n',
            lastSavedText: load.text,
            diskSnapshot: load.snapshot,
            format: load.format,
            editorState: const DocumentEditorState(),
            revision: 1,
          ),
        ],
      );
    final harness = await _createControllerHarness(
      service: service,
      sessionStore: sessions,
      recoveryStore: recovery,
    );
    await harness.settingsController.setAutoSave(false);
    final restoring = harness.controller.restoreStartupSession(
      reopenCleanSession: false,
    );
    await service.started.future;
    expect(harness.controller.state.workspace, isNull);
    expect(recovery.value.entries.single.ownerId, recovery.ownerId);
    var closed = false;
    final closing = harness.controller.markCleanShutdown().then((_) {
      closed = true;
    });
    // A real synchronization barrier, not a timing-dependent slow file read.
    for (var turn = 0; turn < 10; turn++) {
      await Future<void>.delayed(Duration.zero);
    }
    final closedBeforePublication = closed;
    service.release.complete();
    expect(await restoring, isTrue);
    await closing;
    expect(closedBeforePublication, isFalse);
    expect(harness.controller.state.activeBuffer!.text, '# Retained edit\n');
    expect(recovery.value.entries.single.text, '# Retained edit\n');
    expect(recovery.value.cleanShutdown, isFalse);
    expect(sessions.value!.tabs.single.filePath, file.path);
    expect(await file.readAsString(), '# Saved\n');
  });

  test('clean shutdown waits for in-flight document writes', () async {
    final service = _AutosaveWorkspaceService(pauseFirstSave: true);
    final harness = await _createControllerHarness(service: service);
    final controller = harness.controller;

    await controller.openPath(service.path);
    controller.updateActiveText('# Pending autosave\n');
    final autosave = controller.autoSaveActiveIfNeeded();
    await service.firstSaveStarted.future;

    var shutdownCompleted = false;
    final shutdown = controller.markCleanShutdown().then(
      (_) => shutdownCompleted = true,
    );
    await Future<void>.delayed(Duration.zero);
    expect(shutdownCompleted, isFalse);

    service.releaseFirstSave();
    expect(await autosave, isTrue);
    await shutdown;
    expect(shutdownCompleted, isTrue);
    expect(service.diskText, '# Pending autosave\n');
  });

  test(
    'pending history from a closed clean tab prevents a clean shutdown marker',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-closed-history-shutdown-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final aPath = p.join(directory.path, 'a.md');
      final bPath = p.join(directory.path, 'b.md');
      await File(aPath).writeAsString('# A\n');
      await File(bPath).writeAsString('# B\n');
      const failedSource = '# Saved while history is unavailable\n';
      final historyStore = _PersistentSourceFailureStore(failedSource);
      final recoveryStore = MemoryDocumentRecoveryStore();
      final harness = await _createControllerHarness(
        localHistoryStore: historyStore,
        recoveryStore: recoveryStore,
      );
      await harness.settingsController.setAutoSave(false);
      final controller = harness.controller;
      await controller.openPath(directory.path);
      if (controller.state.activeBuffer?.filePath != aPath) {
        expect(await controller.openActiveFile(aPath), isTrue);
      }
      final aId = controller.state.activeBuffer!.id;
      controller.updateActiveText(failedSource);

      expect(await controller.saveActive(), isTrue);
      expect(controller.state.activeBuffer?.isDirty, isFalse);
      expect(
        harness._container
            .read(localHistoryControllerProvider.notifier)
            .pendingSnapshotForBuffer(aId)
            ?.text,
        failedSource,
      );

      expect(await controller.openActiveFile(bPath), isTrue);
      expect(await controller.closeOpenFileTab(aPath), isTrue);
      expect(
        controller.state.documentBuffers.any((buffer) => buffer.id == aId),
        isFalse,
      );

      await controller.markCleanShutdown();
      expect(recoveryStore.value.cleanShutdown, isFalse);
      expect(
        harness._container
            .read(localHistoryControllerProvider.notifier)
            .pendingSnapshotForBuffer(aId),
        isNotNull,
      );
    },
  );

  test(
    'save refuses to overwrite external file changes without force',
    () async {
      final directory = await Directory.systemTemp.createTemp('busymark-save-');
      final file = File('${directory.path}/note.md');
      await file.writeAsString('# Original\n');
      final harness = await _createControllerHarness();
      final settingsController = harness.settingsController;
      final controller = harness.controller;

      await controller.openPath(file.path);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await file.writeAsString('# External\n');
      controller.updateActiveText('# BusyMark\n');

      expect(await controller.saveActive(), isFalse);
      expect(await file.readAsString(), '# External\n');
      expect(
        await controller.saveActive(
          conflictResolution: FileSaveConflictResolution.overwrite,
        ),
        isTrue,
      );
      expect(await file.readAsString(), '# BusyMark\n');

      controller.dispose();
      settingsController.dispose();
      await directory.delete(recursive: true);
    },
  );

  test('save treats a deleted active file as an external conflict', () async {
    final directory = await Directory.systemTemp.createTemp(
      'busymark-save-missing-',
    );
    final file = File('${directory.path}/note.md');
    await file.writeAsString('# Original\n');
    final harness = await _createControllerHarness();
    final settingsController = harness.settingsController;
    final controller = harness.controller;

    await controller.openPath(file.path);
    await file.delete();
    controller.updateActiveText('# BusyMark\n');

    expect(await controller.saveActive(), isFalse);
    expect(
      controller.state.message?.code,
      WorkspaceMessageCode.saveBlockedFileChangedOnDisk,
    );
    expect(await file.exists(), isFalse);

    controller.dispose();
    settingsController.dispose();
    await directory.delete(recursive: true);
  });

  test('save detects external rewrites with unchanged modified time', () async {
    final directory = await Directory.systemTemp.createTemp(
      'busymark-save-hash-',
    );
    final file = File('${directory.path}/note.md');
    await file.writeAsString('# Original\n');
    final harness = await _createControllerHarness();
    final settingsController = harness.settingsController;
    final controller = harness.controller;

    await controller.openPath(file.path);
    final loadedSnapshot = controller.state.activeBuffer!.diskSnapshot!;
    await file.writeAsString('# External rewrite\n');
    await file.setLastModified(loadedSnapshot.modifiedAt);
    controller.updateActiveText('# BusyMark\n');

    expect(await controller.saveActive(), isFalse);
    expect(await file.readAsString(), '# External rewrite\n');
    expect(
      controller.state.message?.code,
      WorkspaceMessageCode.saveBlockedFileChangedOnDisk,
    );

    controller.dispose();
    settingsController.dispose();
    await directory.delete(recursive: true);
  });

  test('saving preserves a manually removed final newline', () async {
    final directory = await Directory.systemTemp.createTemp(
      'busymark-final-newline-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = File(p.join(directory.path, 'note.md'));
    await file.writeAsString('Saved\n');
    final harness = await _createControllerHarness();

    await harness.controller.openPath(file.path);
    harness.controller.updateActiveText('Saved');

    expect(await harness.controller.saveActive(), isTrue);
    expect(await file.readAsString(), 'Saved');
    expect(
      harness.controller.state.activeBuffer?.format.hasFinalNewline,
      false,
    );
  });

  test('WYSIWYG list edits preserve a missing final newline', () async {
    final directory = await Directory.systemTemp.createTemp(
      'busymark-wysiwyg-final-newline-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = File(p.join(directory.path, 'note.md'));
    await file.writeAsString('- original');
    final harness = await _createControllerHarness();

    await harness.controller.openPath(file.path);
    final document = harness.controller.state.workspace!.markdown!.busyDocument;
    harness.controller.updateActiveWysiwygText(
      '- changed\n',
      document: document,
      sourceFilePath: file.path,
    );

    expect(harness.controller.state.activeBuffer?.text, '- changed');
    expect(
      harness.controller.state.activeBuffer?.format.hasFinalNewline,
      isFalse,
    );
    expect(await harness.controller.saveActive(), isTrue);
    expect(await file.readAsString(), '- changed');
  });

  test(
    'spelling correction undo and redo restore source and rich selections',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-spelling-history-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File(p.join(directory.path, 'note.md'));
      await file.writeAsString('mispelled\n');
      final harness = await _createControllerHarness();
      await harness.controller.openPath(file.path);
      final controller = harness.controller._notifier;
      final buffer = controller.state.activeBuffer!;
      controller.updateActiveEditorState(
        buffer.editorState.copyWith(
          selection: const TextSelection(baseOffset: 0, extentOffset: 9),
        ),
      );
      const beforeRich = WysiwygEditorSessionState(
        activeBlockId: 'before-block',
        anchorBlockId: 'before-block',
        anchorOffset: 0,
        extentBlockId: 'before-block',
        extentOffset: 9,
      );
      const afterRich = WysiwygEditorSessionState(
        activeBlockId: 'after-block',
        anchorBlockId: 'after-block',
        anchorOffset: 10,
        extentBlockId: 'after-block',
        extentOffset: 10,
      );
      final correctedDocument = const MarkdownParser()
          .parse(filePath: file.path, source: 'misspelled\n')
          .busyDocument;

      controller.updateActiveWysiwygText(
        'misspelled\n',
        document: correctedDocument,
        sourceFilePath: file.path,
        previousWysiwygState: beforeRich,
        wysiwygState: afterRich,
      );
      expect(
        controller.state.activeBuffer!.editorState.undoState.undo,
        hasLength(1),
      );
      expect(
        controller.state.activeBuffer!.editorState.wysiwygState,
        afterRich,
      );

      expect(controller.undoActiveBuffer(), isTrue);
      expect(controller.state.activeText, 'mispelled\n');
      expect(
        controller.state.activeBuffer!.editorState.selection,
        const TextSelection(baseOffset: 0, extentOffset: 9),
      );
      expect(
        controller.state.activeBuffer!.editorState.wysiwygState,
        beforeRich,
      );

      expect(controller.redoActiveBuffer(), isTrue);
      expect(controller.state.activeText, 'misspelled\n');
      expect(
        controller.state.activeBuffer!.editorState.wysiwygState,
        afterRich,
      );
    },
  );

  test(
    'Keep Mine retains the conflict snapshot until explicit overwrite',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-keep-mine-',
      );
      addTearDown(() => directory.delete(recursive: true));
      File(p.join(directory.path, 'a.md')).writeAsStringSync('Original\n');
      File(p.join(directory.path, 'b.md')).writeAsStringSync('Other\n');
      final monitor = WorkspaceFileMonitor(
        debounce: const Duration(milliseconds: 10),
      );
      addTearDown(monitor.dispose);
      final harness = await _createControllerHarness(fileMonitor: monitor);

      await harness.controller.openPath(directory.path);
      final path = harness.controller.state.activeBuffer!.filePath!;
      final originalSnapshot =
          harness.controller.state.activeBuffer!.diskSnapshot;
      harness.controller.updateActiveText('Mine\n');
      await File(path).writeAsString('External\n');
      await _waitFor(
        () => harness.controller.state.activeBuffer?.hasConflict == true,
      );

      harness.controller.keepBufferVersion(
        harness.controller.state.activeBuffer!.id,
      );

      expect(
        harness.controller.state.activeBuffer?.diskSnapshot,
        same(originalSnapshot),
      );
      expect(
        harness.controller.state.activeBuffer?.diskState,
        DocumentDiskState.changed,
      );
      expect(await harness.controller.saveActive(), isFalse);
      expect(await File(path).readAsString(), 'External\n');
    },
  );

  test('monitor refresh waits for an active foreground refresh', () async {
    final directory = await Directory.systemTemp.createTemp(
      'busymark-refresh-',
    );
    addTearDown(() => directory.delete(recursive: true));
    File(p.join(directory.path, 'a.md')).writeAsStringSync('# Original\n');
    final monitor = _ControlledFileMonitor();
    addTearDown(monitor.dispose);
    final service = _GatedRefreshWorkspaceService();
    final harness = await _createControllerHarness(
      service: service,
      fileMonitor: monitor,
    );
    await harness.controller.openPath(directory.path);
    service.gate = Completer<void>();
    final refresh = harness.controller.refreshWorkspaceFromDisk();
    await _waitFor(() => service.refreshStarts == 1);
    monitor.emit(directory.path);
    // Cross the controller's debounce while the foreground operation is held.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final startsWhileLoading = service.refreshStarts;
    service.gate!.complete();
    service.gate = null;
    final succeeded = await refresh;
    await _waitFor(() => !harness.controller.state.isLoading);
    expect(startsWhileLoading, 1);
    expect(succeeded, isTrue);
    expect(harness.controller.state.activeText, '# Original\n');
  });

  test(
    'workspace refresh preserves an active edit and editor history made during reparse',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-refresh-active-edit-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final path = p.join(directory.path, 'a.md');
      await File(path).writeAsString('# Disk\n');
      final service = _BlockingRefreshWorkspaceService();
      final monitor = _ControlledFileMonitor();
      final harness = await _createControllerHarness(
        service: service,
        fileMonitor: monitor,
      );
      await harness.settingsController.setAutoSave(false);
      await harness.settingsController.setValidateOnEdit(false);
      await harness.controller.openPath(directory.path);

      service.pauseNextReparse();
      final refresh = harness.controller.refreshWorkspaceFromDisk();
      await service.reparseStarted.future;
      harness.controller.updateActiveEditorState(
        harness.controller.state.activeBuffer!.editorState.copyWith(
          selection: const TextSelection.collapsed(offset: 2),
        ),
      );
      harness.controller.updateActiveSourceText('# Newer one\n');
      harness.controller.updateActiveEditorState(
        harness.controller.state.activeBuffer!.editorState.copyWith(
          selection: const TextSelection.collapsed(offset: 7),
        ),
      );
      harness.controller.updateActiveSourceText('# Newer two\n');
      expect(harness.controller.undoActiveBuffer(), isTrue);
      final duringRefresh = harness.controller.state.activeBuffer!;
      expect(duringRefresh.editorState.undoState.redo, isNotEmpty);

      service.releaseReparse();
      expect(await refresh, isTrue);
      final after = harness.controller.state.activeBuffer!;
      expect(after.text, '# Newer one\n');
      expect(after.isDirty, isTrue);
      expect(after.editorState.selection, duringRefresh.editorState.selection);
      expect(
        after.editorState.undoState.undo,
        duringRefresh.editorState.undoState.undo,
      );
      expect(
        after.editorState.undoState.redo,
        duringRefresh.editorState.undoState.redo,
      );
      expect(harness.controller.redoActiveBuffer(), isTrue);
      expect(harness.controller.state.activeText, '# Newer two\n');
    },
  );

  test(
    'tab activation reconciles edits accepted while its reparse is pending',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-activation-live-edits-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final aPath = p.join(directory.path, 'a.md');
      final bPath = p.join(directory.path, 'b.md');
      await File(aPath).writeAsString('# A\n');
      await File(bPath).writeAsString('# B\n');
      final service = _BlockingRefreshWorkspaceService();
      final harness = await _createControllerHarness(service: service);
      await harness.settingsController.setAutoSave(false);
      await harness.settingsController.setValidateOnEdit(false);
      final controller = harness.controller;
      await controller.openPath(directory.path);
      final aId = controller.state.activeBuffer!.id;
      expect(await controller.openActiveFile(bPath), isTrue);
      final bId = controller.state.activeBuffer!.id;
      expect(await controller.activateDocumentBuffer(aId), isTrue);

      service.pauseNextReparse();
      final activation = controller.activateDocumentBuffer(bId);
      await service.reparseStarted.future;
      controller.updateActiveSourceText('# A edited while B activates\n');
      expect(controller.updateDocumentText(bId, '# B newest\n'), isTrue);
      final liveA = controller.state.documentBuffers.singleWhere(
        (buffer) => buffer.id == aId,
      );
      final liveB = controller.state.documentBuffers.singleWhere(
        (buffer) => buffer.id == bId,
      );

      service.releaseReparse();
      expect(await activation, isTrue);
      expect(controller.state.activeBufferId, bId);
      expect(controller.state.activeText, '# B newest\n');
      expect(
        controller.state.documentBuffers
            .singleWhere((buffer) => buffer.id == aId)
            .text,
        liveA.text,
      );
      expect(controller.state.activeBuffer!.isDirty, isTrue);
      expect(
        controller.state.activeBuffer!.editorState.undoState.undo,
        liveB.editorState.undoState.undo,
      );
      expect(controller.undoActiveBuffer(), isTrue);
      expect(controller.state.activeText, '# B\n');
    },
  );

  test(
    'opening a new tab preserves live edits and editor history in the visible document',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-first-open-live-edits-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final aPath = p.join(directory.path, 'a.md');
      final bPath = p.join(directory.path, 'b.md');
      await File(aPath).writeAsString('# A\n');
      await File(bPath).writeAsString('# B\n');
      final service = _BlockingRefreshWorkspaceService();
      final harness = await _createControllerHarness(service: service);
      await harness.settingsController.setAutoSave(false);
      await harness.settingsController.setValidateOnEdit(false);
      final controller = harness.controller;
      await controller.openPath(directory.path);
      final aId = controller.state.activeBuffer!.id;

      service.pauseNextReparse();
      final opening = controller.openActiveFile(bPath);
      await service.reparseStarted.future;
      controller.updateActiveEditorState(
        controller.state.activeBuffer!.editorState.copyWith(
          selection: const TextSelection.collapsed(offset: 2),
        ),
      );
      controller.updateActiveSourceText('# A first edit\n');
      controller.updateActiveEditorState(
        controller.state.activeBuffer!.editorState.copyWith(
          selection: const TextSelection.collapsed(offset: 8),
        ),
      );
      controller.updateActiveSourceText('# A second edit\n');
      final liveA = controller.state.activeBuffer!;

      service.releaseReparse();
      expect(await opening, isTrue);
      final preservedA = controller.state.documentBuffers.singleWhere(
        (buffer) => buffer.id == aId,
      );
      expect(preservedA.text, liveA.text);
      expect(preservedA.isDirty, isTrue);
      expect(preservedA.editorState.selection, liveA.editorState.selection);
      expect(
        preservedA.editorState.undoState,
        same(liveA.editorState.undoState),
      );
      expect(controller.state.activeBuffer?.filePath, bPath);

      expect(await controller.activateDocumentBuffer(aId), isTrue);
      expect(controller.undoActiveBuffer(), isTrue);
      expect(controller.state.activeText, '# A first edit\n');
    },
  );

  test(
    'closing the active tab aborts if it changes during next-tab activation',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-close-activation-edit-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final aPath = p.join(directory.path, 'a.md');
      final bPath = p.join(directory.path, 'b.md');
      await File(aPath).writeAsString('# A\n');
      await File(bPath).writeAsString('# B\n');
      final service = _BlockingRefreshWorkspaceService();
      final harness = await _createControllerHarness(service: service);
      await harness.settingsController.setAutoSave(false);
      await harness.settingsController.setValidateOnEdit(false);
      final controller = harness.controller;
      await controller.openPath(directory.path);
      final aId = controller.state.activeBuffer!.id;
      expect(await controller.openActiveFile(bPath), isTrue);
      expect(await controller.activateDocumentBuffer(aId), isTrue);

      service.pauseNextReparse();
      final close = controller.closeOpenFileTab(aPath);
      await service.reparseStarted.future;
      controller.updateActiveEditorState(
        controller.state.activeBuffer!.editorState.copyWith(
          selection: const TextSelection.collapsed(offset: 2),
        ),
      );
      controller.updateActiveSourceText('# A changed during close\n');
      final liveA = controller.state.activeBuffer!;

      service.releaseReparse();
      expect(await close, isFalse);
      expect(controller.state.activeBufferId, aId);
      expect(controller.state.workspace?.openFilePaths, contains(aPath));
      final preservedA = controller.state.documentBuffers.singleWhere(
        (buffer) => buffer.id == aId,
      );
      expect(preservedA.text, liveA.text);
      expect(preservedA.isDirty, isTrue);
      expect(preservedA.editorState.selection, liveA.editorState.selection);
      expect(
        preservedA.editorState.undoState,
        same(liveA.editorState.undoState),
      );
      expect(controller.undoActiveBuffer(), isTrue);
      expect(controller.state.activeText, '# A\n');
    },
  );

  test(
    'aborted discard close preserves dirty state after an editor-only change',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-discard-activation-selection-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final aPath = p.join(directory.path, 'a.md');
      final bPath = p.join(directory.path, 'b.md');
      await File(aPath).writeAsString('# A\n');
      await File(bPath).writeAsString('# B\n');
      final service = _BlockingRefreshWorkspaceService();
      final harness = await _createControllerHarness(service: service);
      await harness.settingsController.setAutoSave(false);
      await harness.settingsController.setValidateOnEdit(false);
      await harness.settingsController.setDocumentViewMode(
        DocumentViewModePreference.source,
      );
      final controller = harness.controller;
      await controller.openPath(directory.path);
      final aId = controller.state.activeBuffer!.id;
      expect(await controller.openActiveFile(bPath), isTrue);
      expect(await controller.activateDocumentBuffer(aId), isTrue);
      final completedReparsesBeforeEdit = service.completedReparseCount;
      controller.updateActiveSourceText('# Unsaved A\n');
      await _waitFor(
        () => service.completedReparseCount > completedReparsesBeforeEdit,
      );
      final dirtyA = controller.state.activeBuffer!;
      expect(dirtyA.isDirty, isTrue);
      expect(controller.state.workspace?.activeFilePath, aPath);

      service.pauseNextReparse();
      final close = controller.closeDocumentBuffer(aId, discard: true);
      await service.reparseStarted.future;
      controller.updateActiveEditorState(
        controller.state.activeBuffer!.editorState.copyWith(
          selection: const TextSelection.collapsed(offset: 4),
        ),
      );
      final liveA = controller.state.activeBuffer!;
      expect(liveA.text, dirtyA.text);
      expect(liveA.isDirty, isTrue);
      expect(liveA, isNot(same(dirtyA)));
      expect(liveA.editorState.selection.baseOffset, 4);

      service.releaseReparse();
      expect(await close, isFalse);
      final survivingA = controller.state.documentBuffers.singleWhere(
        (buffer) => buffer.id == aId,
      );
      expect(survivingA.text, dirtyA.text);
      expect(survivingA.isDirty, isTrue);
      expect(survivingA.lastSavedText, '# A\n');
      expect(survivingA.editorState.selection, liveA.editorState.selection);
      expect(
        survivingA.editorState.undoState,
        same(liveA.editorState.undoState),
      );
      expect(controller.undoActiveBuffer(), isTrue);
      expect(controller.state.activeText, '# A\n');
    },
  );

  for (final outcome in [
    'aborted',
    'closed',
    'disabled',
    'shutdown',
    'replaced',
  ]) {
    testWidgets('discard close autosave disposition: $outcome', (tester) async {
      final service = _ClosingAutosaveWorkspaceService();
      final creating = _createControllerHarness(service: service);
      await tester.pump(Duration.zero);
      final harness = await creating;
      await harness.settingsController.setValidateOnEdit(false);
      await harness.settingsController.setDocumentViewMode(
        DocumentViewModePreference.source,
      );
      if (outcome == 'disabled') {
        await harness.settingsController.setAutoSave(false);
      }
      final controller = harness.controller;
      await controller.openPath(service.path);
      final aId = controller.state.activeBuffer!.id;
      await controller.openActiveFile(service.bPath);
      await controller.activateDocumentBuffer(aId);
      controller.updateActiveSourceText('# Unsaved A\n');
      await tester.pump(const Duration(milliseconds: 500));
      final before = controller.state.activeBuffer!;
      expect(before.isDirty, isTrue);
      expect(service.savedTexts, isEmpty);

      service.pauseActivation = true;
      final close = controller.closeDocumentBuffer(aId, discard: true);
      await tester.pump();
      expect(service.activationStarted.isCompleted, isTrue);
      if (outcome != 'closed') {
        controller.updateActiveEditorState(
          before.editorState.copyWith(
            selection: const TextSelection.collapsed(offset: 4),
          ),
        );
      }
      var shutdownCompleted = false;
      final shutdown = outcome == 'shutdown'
          ? controller._notifier.markCleanShutdown().then((_) {
              shutdownCompleted = true;
            })
          : null;
      if (outcome == 'replaced') {
        await controller.openPath('/tmp/busymark-close-replacement.md');
      }
      service.releaseActivation.complete();
      await tester.pump();
      expect(await close, outcome == 'closed');
      if (shutdown != null) {
        for (var turn = 0; turn < 20 && !shutdownCompleted; turn++) {
          await tester.pump();
        }
        expect(shutdownCompleted, isTrue);
        await shutdown;
      }

      if (outcome != 'closed' && outcome != 'replaced') {
        final surviving = controller.state.activeBuffer!;
        expect(surviving.id, aId);
        expect(surviving.text, before.text);
        expect(surviving.isDirty, isTrue);
        expect(surviving.editorState.selection.baseOffset, 4);
        expect(
          surviving.editorState.undoState,
          same(before.editorState.undoState),
        );
      }
      // No more edits: only the normal 1.5-second autosave clock may write A.
      await tester.pump(const Duration(milliseconds: 1500));
      if (outcome == 'aborted') {
        expect(service.savedTexts, ['# Unsaved A\n']);
        expect(controller.state.activeBuffer!.isDirty, isFalse);
      } else {
        expect(service.savedTexts, isEmpty);
      }
      if (outcome == 'closed') {
        expect(
          controller.state.documentBuffers.any((buffer) => buffer.id == aId),
          isFalse,
        );
      }
      if (outcome == 'replaced') {
        expect(
          controller.state.workspace!.id,
          '/tmp/busymark-close-replacement.md',
        );
        expect(controller.state.activeText, '# Initial\n');
      }
      harness._container.dispose();
    });
  }

  test(
    'tab activation does not resurrect another tab closed while waiting',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-activation-closed-tab-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final aPath = p.join(directory.path, 'a.md');
      final bPath = p.join(directory.path, 'b.md');
      final cPath = p.join(directory.path, 'c.md');
      await File(aPath).writeAsString('# A\n');
      await File(bPath).writeAsString('# B\n');
      await File(cPath).writeAsString('# C\n');
      final service = _BlockingRefreshWorkspaceService();
      final harness = await _createControllerHarness(service: service);
      final controller = harness.controller;
      await controller.openPath(directory.path);
      final aId = controller.state.activeBuffer!.id;
      expect(await controller.openActiveFile(bPath), isTrue);
      final bId = controller.state.activeBuffer!.id;
      expect(await controller.openActiveFile(cPath), isTrue);
      final cId = controller.state.activeBuffer!.id;
      expect(await controller.activateDocumentBuffer(aId), isTrue);

      service.pauseNextReparse();
      final activation = controller.activateDocumentBuffer(bId);
      await service.reparseStarted.future;
      expect(await controller.closeOpenFileTab(cPath), isTrue);
      expect(
        controller.state.documentBuffers.any((buffer) => buffer.id == cId),
        isFalse,
      );

      service.releaseReparse();
      expect(await activation, isTrue);
      expect(controller.state.activeBufferId, bId);
      expect(
        controller.state.documentBuffers.any((buffer) => buffer.id == cId),
        isFalse,
      );
      expect(controller.state.workspace?.openFilePaths, isNot(contains(cPath)));
    },
  );

  test(
    'workspace refresh preserves inactive edits and does not resurrect a closed tab',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-refresh-tabs-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final aPath = p.join(directory.path, 'a.md');
      final bPath = p.join(directory.path, 'b.md');
      await File(aPath).writeAsString('# A\n');
      await File(bPath).writeAsString('# B\n');
      final service = _BlockingRefreshWorkspaceService();
      final monitor = _ControlledFileMonitor();
      final harness = await _createControllerHarness(
        service: service,
        fileMonitor: monitor,
      );
      await harness.settingsController.setAutoSave(false);
      await harness.settingsController.setValidateOnEdit(false);
      await harness.controller.openPath(directory.path);
      expect(await harness.controller.openActiveFile(bPath), isTrue);
      final bId = harness.controller.state.activeBuffer!.id;
      expect(await harness.controller.openActiveFile(aPath), isTrue);
      final aId = harness.controller.state.activeBuffer!.id;

      service.pauseNextReparse();
      final refresh = harness.controller.refreshWorkspaceFromDisk();
      await service.reparseStarted.future;
      expect(harness.controller.updateDocumentText(bId, '# B one\n'), isTrue);
      expect(harness.controller.updateDocumentText(bId, '# B two\n'), isTrue);
      expect(await harness.controller.activateDocumentBuffer(bId), isTrue);
      expect(harness.controller.undoActiveBuffer(), isTrue);
      final editedB = harness.controller.state.activeBuffer!;
      expect(await harness.controller.activateDocumentBuffer(aId), isTrue);
      expect(await harness.controller.closeDocumentBuffer(aId), isTrue);

      service.releaseReparse();
      expect(await refresh, isTrue);
      expect(
        harness.controller.state.documentBuffers.map((buffer) => buffer.id),
        [bId],
      );
      final after = harness.controller.state.activeBuffer!;
      expect(after.text, '# B one\n');
      expect(after.isDirty, isTrue);
      expect(
        after.editorState.undoState.undo,
        editedB.editorState.undoState.undo,
      );
      expect(
        after.editorState.undoState.redo,
        editedB.editorState.undoState.redo,
      );
      expect(harness.controller.state.workspace?.activeFilePath, bPath);
      expect(harness.controller.state.workspace?.markdown?.filePath, bPath);
      expect(harness.controller.state.workspace?.markdown?.source, '# B one\n');
    },
  );

  test('workspace refresh rejects a disk load superseded by typing', () async {
    final directory = await Directory.systemTemp.createTemp(
      'busymark-refresh-load-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final path = p.join(directory.path, 'a.md');
    await File(path).writeAsString('# Initial\n');
    final service = _BlockingRefreshWorkspaceService();
    final monitor = _ControlledFileMonitor();
    final harness = await _createControllerHarness(
      service: service,
      fileMonitor: monitor,
    );
    await harness.settingsController.setAutoSave(false);
    await harness.settingsController.setValidateOnEdit(false);
    await harness.controller.openPath(directory.path);
    await File(path).writeAsString('# Disk replacement\n');

    service.pauseNextLoad(path);
    final refresh = harness.controller.refreshWorkspaceFromDisk();
    await service.loadStarted.future;
    harness.controller.updateActiveEditorState(
      harness.controller.state.activeBuffer!.editorState.copyWith(
        selection: const TextSelection.collapsed(offset: 3),
      ),
    );
    harness.controller.updateActiveSourceText('# Typed while loading\n');
    final edited = harness.controller.state.activeBuffer!;
    service.releaseLoad();

    expect(await refresh, isTrue);
    final after = harness.controller.state.activeBuffer!;
    expect(after.text, edited.text);
    expect(after.isDirty, isTrue);
    expect(after.editorState.selection, edited.editorState.selection);
    expect(after.editorState.undoState.undo, edited.editorState.undoState.undo);
  });

  test('external file moves remap the open document buffer', () async {
    final directory = await Directory.systemTemp.createTemp(
      'busymark-external-move-',
    );
    addTearDown(() => directory.delete(recursive: true));
    File(p.join(directory.path, 'a.md')).writeAsStringSync('A\n');
    File(p.join(directory.path, 'b.md')).writeAsStringSync('B\n');
    final monitor = WorkspaceFileMonitor(
      debounce: const Duration(milliseconds: 10),
    );
    addTearDown(monitor.dispose);
    final harness = await _createControllerHarness(fileMonitor: monitor);

    await harness.controller.openPath(directory.path);
    final oldPath = harness.controller.state.activeBuffer!.filePath!;
    final newPath = p.join(directory.path, 'moved.md');
    await File(oldPath).rename(newPath);
    await _waitFor(
      () => harness.controller.state.activeBuffer?.filePath == newPath,
    );

    expect(harness.controller.state.workspace?.activeFilePath, newPath);
    expect(
      harness.controller.state.workspace?.openFilePaths,
      contains(newPath),
    );
    expect(
      harness.controller.state.activeBuffer?.diskState,
      DocumentDiskState.present,
    );
  });

  test('monitors saved standalone tabs outside the workspace root', () async {
    final firstDirectory = await Directory.systemTemp.createTemp(
      'busymark-monitor-first-',
    );
    final secondDirectory = await Directory.systemTemp.createTemp(
      'busymark-monitor-second-',
    );
    addTearDown(() => firstDirectory.delete(recursive: true));
    addTearDown(() => secondDirectory.delete(recursive: true));
    final firstPath = p.join(firstDirectory.path, 'first.md');
    final secondPath = p.join(secondDirectory.path, 'second.md');
    final monitor = WorkspaceFileMonitor(
      debounce: const Duration(milliseconds: 10),
    );
    addTearDown(monitor.dispose);
    final harness = await _createControllerHarness(fileMonitor: monitor);

    await harness.controller.createMarkdownFile();
    harness.controller.updateActiveText('First\n');
    expect(await harness.controller.saveActiveAs(firstPath), isTrue);
    await harness.controller.createMarkdownFile();
    harness.controller.updateActiveText('Second\n');
    expect(await harness.controller.saveActiveAs(secondPath), isTrue);

    await File(secondPath).writeAsString('Changed externally\n');
    await _waitFor(
      () =>
          harness.controller.state.activeBuffer?.text == 'Changed externally\n',
    );

    expect(harness.controller.state.activeBuffer?.filePath, secondPath);
    expect(
      harness.controller.state.activeBuffer?.diskState,
      DocumentDiskState.present,
    );
    expect(harness.controller.state.workspace?.rootPath, firstDirectory.path);
  });

  test(
    'standalone refresh preserves saved tabs in different directories',
    () async {
      final firstDirectory = await Directory.systemTemp.createTemp(
        'busymark-refresh-first-',
      );
      final secondDirectory = await Directory.systemTemp.createTemp(
        'busymark-refresh-second-',
      );
      addTearDown(() => firstDirectory.delete(recursive: true));
      addTearDown(() => secondDirectory.delete(recursive: true));
      final firstPath = p.join(firstDirectory.path, 'first.md');
      final secondPath = p.join(secondDirectory.path, 'second.md');
      final harness = await _createControllerHarness();
      final controller = harness.controller;

      await controller.createMarkdownFile();
      controller.updateActiveText('First\n');
      expect(await controller.saveActiveAs(firstPath), isTrue);
      final firstBufferId = controller.state.activeBuffer!.id;
      await controller.createMarkdownFile();
      controller.updateActiveText('Second\n');
      expect(await controller.saveActiveAs(secondPath), isTrue);

      await File(firstPath).writeAsString('First changed externally\n');
      expect(await controller.refreshWorkspaceFromDisk(), isTrue);

      final firstBuffer = controller.state.documentBuffers.singleWhere(
        (buffer) => buffer.id == firstBufferId,
      );
      expect(firstBuffer.text, 'First changed externally\n');
      expect(firstBuffer.diskState, DocumentDiskState.present);
      expect(controller.state.activeBuffer?.filePath, secondPath);
      expect(controller.state.workspace?.rootPath, firstDirectory.path);
    },
  );

  test(
    'startup leaves a clean session closed unless reopening is enabled',
    () async {
      final missingPath = p.join(
        Directory.systemTemp.path,
        'busymark-clean-startup-session-missing.md',
      );
      final sessionStore = MemoryDocumentSessionStore()
        ..value = WorkspaceSessionSnapshot(
          workspacePath: missingPath,
          activeBufferId: 'clean-session',
          tabs: [
            DocumentSessionEntry(
              id: 'clean-session',
              filePath: missingPath,
              untitledName: null,
              editorState: const DocumentEditorState(),
            ),
          ],
        );
      final harness = await _createControllerHarness(
        sessionStore: sessionStore,
      );

      expect(
        await harness.controller.restoreStartupSession(
          reopenCleanSession: false,
        ),
        isFalse,
      );
      expect(harness.controller.state.workspace, isNull);

      expect(
        await harness.controller.restoreStartupSession(
          reopenCleanSession: true,
        ),
        isTrue,
      );
      expect(harness.controller.state.activeBuffer?.filePath, missingPath);
    },
  );

  test('startup restores an interrupted session without an opt-in', () async {
    final missingPath = p.join(
      Directory.systemTemp.path,
      'busymark-interrupted-startup-session-missing.md',
    );
    final sessionStore = MemoryDocumentSessionStore()
      ..value = WorkspaceSessionSnapshot(
        workspacePath: missingPath,
        activeBufferId: 'interrupted-session',
        tabs: [
          DocumentSessionEntry(
            id: 'interrupted-session',
            filePath: missingPath,
            untitledName: null,
            editorState: const DocumentEditorState(
              mode: DocumentViewModePreference.split,
            ),
          ),
        ],
      );
    final recoveryStore = MemoryDocumentRecoveryStore()
      ..value = const RecoverySnapshot(cleanShutdown: false, entries: []);
    final harness = await _createControllerHarness(
      sessionStore: sessionStore,
      recoveryStore: recoveryStore,
    );

    expect(
      await harness.controller.restoreStartupSession(reopenCleanSession: false),
      isTrue,
    );
    expect(harness.controller.state.activeBuffer?.filePath, missingPath);
    expect(
      harness.controller.state.activeBuffer!.editorState.mode,
      DocumentViewModePreference.split,
    );
    expect(
      harness.settingsController.state.documentViewMode,
      DocumentViewModePreference.editor,
    );
  });

  test('restored sessions retain tabs whose files are missing', () async {
    final directory = await Directory.systemTemp.createTemp(
      'busymark-missing-session-file-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final missingPath = p.join(directory.path, 'missing.md');
    final sessionStore = MemoryDocumentSessionStore()
      ..value = WorkspaceSessionSnapshot(
        workspacePath: directory.path,
        activeBufferId: 'missing',
        tabs: [
          DocumentSessionEntry(
            id: 'missing',
            filePath: missingPath,
            untitledName: null,
            editorState: const DocumentEditorState(),
          ),
        ],
      );
    final harness = await _createControllerHarness(sessionStore: sessionStore);

    expect(await harness.controller.restorePreviousSession(), isTrue);
    expect(harness.controller.state.activeBuffer?.filePath, missingPath);
    expect(harness.controller.state.activeBuffer?.text, isEmpty);
    expect(harness.controller.state.activeBuffer?.deletedOnDisk, isTrue);
  });

  for (final action in ['overwrite', 'recreate', 'save as', 'appeared']) {
    test(
      'save recovered content with an unknown disk baseline: $action',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'save-recovered-',
        );
        addTearDown(() => directory.delete(recursive: true));
        final file = File(p.join(directory.path, 'original.md'));
        final copy = File(p.join(directory.path, 'copy.md'));
        if (action == 'overwrite') await file.writeAsString('unrelated');
        const content = 'recovered editor content';
        const editor = DocumentEditorState();
        final sessions = MemoryDocumentSessionStore()
          ..value = WorkspaceSessionSnapshot(
            workspacePath: file.path,
            activeBufferId: 'recovered',
            tabs: [
              DocumentSessionEntry(
                id: 'recovered',
                filePath: file.path,
                untitledName: null,
                editorState: editor,
              ),
            ],
          );
        final recovery = MemoryDocumentRecoveryStore()
          ..value = RecoverySnapshot(
            cleanShutdown: false,
            entries: [
              DocumentRecoveryEntry(
                id: 'recovered',
                workspacePath: file.path,
                filePath: file.path,
                untitledName: null,
                text: content,
                lastSavedText: 'previous',
                diskSnapshot: null,
                format: TextFormatMetadata.utf8Lf,
                editorState: editor,
                revision: 2,
              ),
            ],
          );
        final service = WorkspaceService(
          beforeNewFilePublish: (path) async {
            if (action == 'appeared') {
              await File(path).writeAsString('external');
            }
          },
        );
        final harness = await _createControllerHarness(
          service: service,
          sessionStore: sessions,
          recoveryStore: recovery,
        );
        await harness.settingsController.setAutoSave(false);
        final controller = harness.controller;
        expect(await controller.restorePreviousSession(), isTrue);
        expect(controller.state.activeBuffer!.diskSnapshot, isNull);
        expect(controller.state.activeText, content);
        expect(await controller.saveActive(), isFalse);
        expect(
          controller.state.message?.code,
          WorkspaceMessageCode.saveBlockedFileChangedOnDisk,
        );
        expect(controller.state.isDirty, isTrue);
        if (action == 'overwrite') {
          expect(await file.readAsString(), 'unrelated');
        } else {
          expect(await file.exists(), isFalse);
        }
        if (action == 'save as') {
          expect(await controller.saveActiveAs(copy.path), isTrue);
          expect(await copy.readAsString(), content);
          expect(await file.exists(), isFalse);
        } else {
          final saved = await controller.saveActive(
            conflictResolution: action == 'overwrite'
                ? FileSaveConflictResolution.overwrite
                : FileSaveConflictResolution.recreate,
          );
          expect(saved, action != 'appeared');
          expect(
            await file.readAsString(),
            action == 'appeared' ? 'external' : content,
          );
        }
        expect(controller.state.isDirty, action == 'appeared');
        expect(controller.state.activeText, content);
      },
    );
  }

  test('restored standalone sessions retain a missing document', () async {
    final directory = await Directory.systemTemp.createTemp(
      'busymark-missing-standalone-session-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final missingPath = p.join(directory.path, 'missing.md');
    final sessionStore = MemoryDocumentSessionStore()
      ..value = WorkspaceSessionSnapshot(
        workspacePath: missingPath,
        activeBufferId: 'missing',
        tabs: [
          DocumentSessionEntry(
            id: 'missing',
            filePath: missingPath,
            untitledName: null,
            editorState: const DocumentEditorState(),
          ),
        ],
      );
    final harness = await _createControllerHarness(sessionStore: sessionStore);

    expect(await harness.controller.restorePreviousSession(), isTrue);
    expect(
      harness.controller.state.workspace?.kind,
      WorkspaceKind.singleMarkdown,
    );
    expect(harness.controller.state.activeBuffer?.filePath, missingPath);
    expect(harness.controller.state.activeBuffer?.text, isEmpty);
    expect(harness.controller.state.activeBuffer?.deletedOnDisk, isTrue);
  });

  test(
    'mixed untitled and saved session restores as a standalone workspace',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-mixed-standalone-session-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final savedFile = File(p.join(directory.path, 'saved.md'));
      final sessionStore = MemoryDocumentSessionStore();
      final recoveryStore = MemoryDocumentRecoveryStore();
      final initial = await _createControllerHarness(
        sessionStore: sessionStore,
        recoveryStore: recoveryStore,
      );

      await initial.controller.createMarkdownFile();
      initial.controller.updateActiveText('First untitled text');
      await initial.controller.createMarkdownFile();
      initial.controller.updateActiveText('Second saved text');
      expect(await initial.controller.saveActiveAs(savedFile.path), isTrue);
      await initial.controller.flushPersistence();

      expect(sessionStore.value?.workspacePath, savedFile.path);

      final restored = await _createControllerHarness(
        sessionStore: sessionStore,
        recoveryStore: recoveryStore,
      );
      expect(await restored.controller.restorePreviousSession(), isTrue);
      expect(
        restored.controller.state.workspace?.kind,
        WorkspaceKind.singleMarkdown,
      );
      expect(restored.controller.state.documentBuffers, hasLength(2));
      expect(
        restored.controller.state.documentBuffers.any(
          (buffer) => buffer.isUntitled && buffer.text == 'First untitled text',
        ),
        isTrue,
      );
      expect(
        restored.controller.state.documentBuffers.any(
          (buffer) =>
              buffer.filePath == savedFile.path &&
              buffer.text == 'Second saved text',
        ),
        isTrue,
      );
    },
  );

  for (final recoveredActive in [true, false]) {
    test('Writerside session restores recovered untitled CommonMark '
        '${recoveredActive ? 'active' : 'inactive'}', () async {
      final root = Directory('test/fixtures/writerside/basic_project').absolute;
      final topicPath = p.join(root.path, 'topics', 'intro.md');
      const recoveredId = 'recovered-untitled';
      const topicId = 'restored-topic';
      const recoveredText = '# Recovered heading\n\nRecovered *text*.\n';
      final recoveredBuffer = DocumentBuffer.untitled(
        id: recoveredId,
        name: 'Recovered draft',
        text: recoveredText,
      );
      final sessionStore = MemoryDocumentSessionStore()
        ..value = WorkspaceSessionSnapshot(
          workspacePath: root.path,
          activeBufferId: recoveredActive ? recoveredId : topicId,
          tabs: [
            DocumentSessionEntry(
              id: topicId,
              filePath: topicPath,
              untitledName: null,
              editorState: const DocumentEditorState(),
            ),
            const DocumentSessionEntry(
              id: recoveredId,
              filePath: null,
              untitledName: 'Recovered draft',
              editorState: DocumentEditorState(),
            ),
          ],
        );
      final recoveryStore = MemoryDocumentRecoveryStore()
        ..value = RecoverySnapshot(
          cleanShutdown: false,
          entries: [
            DocumentRecoveryEntry.fromBuffer(
              recoveredBuffer,
              workspacePath: root.path,
            ),
          ],
        );
      final harness = await _createControllerHarness(
        sessionStore: sessionStore,
        recoveryStore: recoveryStore,
      );
      final controller = harness.controller._notifier;

      expect(await controller.restorePreviousSession(), isTrue);
      expect(controller.state.workspace?.kind, WorkspaceKind.writersideModule);
      expect(controller.state.workspace?.writersideProject, isNotNull);
      if (!recoveredActive) {
        expect(controller.state.activeBuffer?.id, topicId);
        expect(await controller.activateDocumentBuffer(recoveredId), isTrue);
      }
      final state = controller.state;
      expect(state.activeBuffer?.id, recoveredId);
      expect(state.activeBuffer?.text, recoveredText);
      final resolved = resolveWorkspaceDocumentContext(
        state.workspace!,
        state.activeBuffer!,
      );
      expect(resolved.kind, DocumentKind.markdown);
      expect(resolved.markdownMode, MarkdownMode.commonMark);
      expect(state.workspace?.markdown?.mode, MarkdownMode.commonMark);
      expect(
        state.preview?.blocks.any((block) => block.text == 'Recovered heading'),
        isTrue,
      );
    });
  }

  group('document identity and startup recovery', () {
    late Directory root;
    late String a, b;
    late MemoryDocumentSessionStore sessions;

    setUp(() async {
      root = await Directory.systemTemp.createTemp('busymark-session-');
      addTearDown(() => root.delete(recursive: true));
      a = (await File(p.join(root.path, 'a.md')).writeAsString('first')).path;
      b = (await File(p.join(root.path, 'b.md')).writeAsString('second')).path;
      sessions = MemoryDocumentSessionStore();
    });

    DocumentSessionEntry tab(String id, String path) => DocumentSessionEntry(
      id: id,
      filePath: path,
      untitledName: null,
      editorState: const DocumentEditorState(),
    );

    for (final saveAs in [true, false]) {
      test(
        'reopens the original path after ${saveAs ? 'Save As' : 'a move'}',
        () async {
          final harness = await _createControllerHarness(
            sessionStore: sessions,
            fileMonitor: _ControlledFileMonitor(),
          );
          final controller = harness.controller._notifier;
          await controller.openPath(root.path);
          expect(await controller.openActiveFile(a), isTrue);
          final copy = p.join(root.path, 'new.md');
          if (saveAs) {
            expect(await controller.saveActiveAs(copy), isTrue);
          } else {
            expect(await controller.renameWorkspaceEntity(a, 'new.md'), isTrue);
            await File(a).writeAsString('new at old path');
          }
          final moved = controller.state.activeBuffer!;
          expect(moved.filePath, copy);
          expect(await controller.openActiveFile(a), isTrue);
          final reopened = controller.state.activeBuffer!;
          expect(reopened.filePath, a);
          expect(reopened.id, isNot(moved.id));
          controller.updateActiveText('independent edits');
          expect(controller.state.bufferForPath(copy)!.text, 'first');
          await controller.flushPersistence();
          final ids = sessions.value!.tabs.map((tab) => tab.id);
          expect(ids.toSet(), hasLength(ids.length));
          expect(sessions.value!.activeBufferId, reopened.id);
        },
      );
    }

    test(
      'concurrent restore requests share one session reconstruction',
      () async {
        final service = _InitialReadGateService()..armed = true;
        sessions.value = WorkspaceSessionSnapshot(
          workspacePath: a,
          tabs: [tab('existing', a)],
          activeBufferId: 'existing',
        );
        final harness = await _createControllerHarness(
          service: service,
          sessionStore: sessions,
          fileMonitor: _ControlledFileMonitor(),
        );
        final first = harness.controller.restorePreviousSession();
        await service.started.future;
        final second = harness.controller.restorePreviousSession();
        service.release.complete();
        expect(await Future.wait([first, second]), [true, true]);
        expect(harness.controller.state.documentBuffers.single.id, 'existing');
        expect(service.preparations, 1);
      },
    );

    test(
      'superseded restoration keeps the newer session and releases its drafts',
      () async {
        final service = _InitialReadGateService()..armed = true;
        sessions.value = WorkspaceSessionSnapshot(
          workspacePath: a,
          tabs: [tab('old', a)],
          activeBufferId: 'old',
        );
        final recoveryPath = p.join(root.path, 'recovery.json');
        final prior = JsonDocumentRecoveryStore(filePathOverride: recoveryPath);
        await prior.beginRun();
        await prior.writeEntries([
          DocumentRecoveryEntry.fromBuffer(
            DocumentBuffer.untitled(
              id: 'draft',
              name: 'Draft',
              text: 'keep me',
            ),
            workspacePath: a,
            ownerId: prior.ownerId,
          ),
        ]);
        final harness = await _createControllerHarness(
          service: service,
          fileMonitor: _ControlledFileMonitor(),
          sessionStore: sessions,
          recoveryStore: JsonDocumentRecoveryStore(
            filePathOverride: recoveryPath,
          ),
        );
        final controller = harness.controller._notifier;
        final restore = controller.restorePreviousSession();
        await service.started.future;
        await controller.openPath(b);
        controller.updateActiveText('new work');
        await controller.flushPersistence();
        expect(sessions.value!.workspacePath, b);
        service.release.complete();
        expect(await restore, isFalse);
        expect(controller.state.activeBuffer!.filePath, b);
        expect(sessions.value!.workspacePath, b);
        expect(sessions.value!.tabs.single.filePath, b);
        final persisted = await JsonDocumentRecoveryStore(
          filePathOverride: recoveryPath,
        ).beginRun();
        expect(
          persisted.entries.map((entry) => entry.text),
          unorderedEquals(['keep me', 'new work']),
        );
        expect(
          persisted.entries.singleWhere((entry) => entry.id == 'draft').ownerId,
          prior.ownerId,
        );
      },
    );

    test(
      'same-path operations from separate owners both retire on replay',
      () async {
        LocalHistoryPathReconciliation deletion(String id) =>
            LocalHistoryPathReconciliation.deletion(
              operationId: id,
              sourcePath: p.join(root.path, 'gone.md'),
              recursive: false,
              ownerIds: [id],
              targets: const [],
            );
        sessions.value = WorkspaceSessionSnapshot(
          workspacePath: a,
          tabs: [tab('restored', a)],
          activeBufferId: 'restored',
          pendingLocalHistoryReconciliations: [
            deletion('first'),
            deletion('second'),
          ],
        );
        final harness = await _createControllerHarness(sessionStore: sessions);
        expect(await harness.controller.restorePreviousSession(), isTrue);
        await harness.controller.flushPersistence();
        expect(sessions.value!.pendingLocalHistoryReconciliations, isEmpty);
        expect(
          sessions.value!.retiredLocalHistoryReconciliationIds,
          containsAll(['first', 'second']),
        );
        expect(
          await sessions.runIfNoPendingLocalHistoryWork(() async {}),
          isTrue,
        );
      },
    );

    for (final reversed in [false, true]) {
      test(
        'exact recovery identity wins over a competing legacy path (reversed = $reversed)',
        () async {
          final tabs = [tab('original', b), tab('reopened', a)];
          sessions.value = WorkspaceSessionSnapshot(
            workspacePath: root.path,
            tabs: reversed ? tabs.reversed.toList() : tabs,
            activeBufferId: 'original',
          );
          final recovery = MemoryDocumentRecoveryStore()
            ..value = RecoverySnapshot(
              cleanShutdown: false,
              entries: [
                DocumentRecoveryEntry(
                  id: 'original',
                  workspacePath: root.path,
                  filePath: a,
                  untitledName: null,
                  text: 'retained',
                  lastSavedText: 'first',
                  diskSnapshot: null,
                  format: TextFormatMetadata.utf8Lf,
                  editorState: const DocumentEditorState(),
                  revision: 7,
                ),
              ],
            );
          final harness = await _createControllerHarness(
            sessionStore: sessions,
            recoveryStore: recovery,
          );
          expect(await harness.controller.restorePreviousSession(), isTrue);
          final state = harness.controller.state;
          expect(state.activeBuffer!.id, 'original');
          expect(state.activeText, 'retained');
          expect(state.activeBuffer!.isDirty, isTrue);
          expect(
            state.documentBuffers.map((buffer) => buffer.id),
            orderedEquals(
              reversed ? ['reopened', 'original'] : ['original', 'reopened'],
            ),
          );
          expect(
            state.documentBuffers.map((buffer) => buffer.text),
            unorderedEquals(['retained', 'first']),
          );
          expect(
            state.documentBuffers.where((buffer) => buffer.filePath == a),
            hasLength(1),
          );
        },
      );
    }
  });

  test(
    'a failed journal publication releases adopted recovery for retry',
    () async {
      final sessions = _FailingDocumentSessionStore()
        ..value = const WorkspaceSessionSnapshot(
          workspacePath: null,
          tabs: [],
          activeBufferId: null,
        )
        ..failSave = true;
      final entry = DocumentRecoveryEntry.fromBuffer(
        DocumentBuffer.untitled(id: 'draft', name: 'Draft', text: 'unsaved'),
        workspacePath: null,
      ).withIdentity(id: 'draft', ownerId: 'previous');
      final recovery = MemoryDocumentRecoveryStore()
        ..value = RecoverySnapshot(cleanShutdown: false, entries: [entry]);
      final harness = await _createControllerHarness(
        sessionStore: sessions,
        recoveryStore: recovery,
      );
      await expectLater(
        harness.controller.restorePreviousSession(),
        throwsStateError,
      );
      expect(recovery.value.entries.single.ownerId, 'previous');
      expect(recovery.value.entries.single.text, 'unsaved');
      expect(harness.controller.state.workspace, isNull);
      sessions.failSave = false;
      expect(await harness.controller.restorePreviousSession(), isTrue);
      expect(harness.controller.state.activeBuffer?.text, 'unsaved');
    },
  );

  test('clean marker cannot hide remaining recovery entries', () async {
    final recoveryStore = MemoryDocumentRecoveryStore();
    final sessionStore = MemoryDocumentSessionStore();
    final recoveredBuffer = DocumentBuffer.untitled(
      id: 'untitled:recovered',
      name: 'Recovered',
      text: 'Unsaved recovery',
    );
    recoveryStore.value = RecoverySnapshot(
      cleanShutdown: true,
      entries: [
        DocumentRecoveryEntry.fromBuffer(recoveredBuffer, workspacePath: null),
      ],
    );
    final harness = await _createControllerHarness(
      sessionStore: sessionStore,
      recoveryStore: recoveryStore,
    );

    expect(
      await harness.controller.restoreStartupSession(reopenCleanSession: false),
      isTrue,
    );
    expect(harness.controller.state.activeBuffer?.recovered, isTrue);
    expect(
      harness.controller.state.message?.code,
      WorkspaceMessageCode.recoveryRestored,
    );

    await harness.controller.markCleanShutdown();
    expect(recoveryStore.value.cleanShutdown, isFalse);
    expect(recoveryStore.value.entries, isNotEmpty);
  });

  for (final delay in [Duration.zero, const Duration(milliseconds: 25)]) {
    test(
      'background recovery failure stays visible until a successful retry ($delay)',
      () async {
        final recovery = _FailingRecoveryStore();
        final harness = await _createControllerHarness(
          recoveryStore: recovery,
          persistenceDelay: delay,
        );
        final controller = harness.controller;
        await controller.createMarkdownFile();
        await controller.flushPersistence();
        recovery.fail = true;
        controller.updateActiveText('Unpublished change');
        await _waitFor(() => controller.state.recoveryWriteFailed);
        expect(controller.state.isDirty, isTrue);
        expect(recovery.value.entries.single.text, isNot('Unpublished change'));

        // A scheduled failure must not make a later shutdown appear successful.
        await expectLater(
          controller.markCleanShutdown(),
          throwsA(isA<FileSystemException>()),
        );
        expect(recovery.value.cleanShutdown, isFalse);
        controller.updateActiveText('Latest change');
        expect(controller.state.recoveryWriteFailed, isTrue);
        final notifier = harness._container.read(
          workspaceControllerProvider.notifier,
        );
        await notifier.retryPersistence();
        expect(controller.state.recoveryWriteFailed, isTrue);
        recovery.fail = false;
        await notifier.retryPersistence();
        expect(controller.state.recoveryWriteFailed, isFalse);
        expect(recovery.value.entries.single.text, 'Latest change');
        expect(controller.state.isDirty, isTrue);
      },
    );
  }

  test(
    'recovery text remains restorable when the later session save fails',
    () async {
      final recoveryStore = MemoryDocumentRecoveryStore();
      final sessionStore = _FailingDocumentSessionStore();
      final harness = await _createControllerHarness(
        sessionStore: sessionStore,
        recoveryStore: recoveryStore,
      );

      await harness.controller.createMarkdownFile();
      harness.controller.updateActiveText('Latest unsaved text');
      await harness.controller.flushPersistence();

      // Simulate an older or absent recovery file immediately before the
      // persistence attempt whose session write fails.
      await recoveryStore.writeEntries(const []);
      sessionStore.failSave = true;

      await expectLater(
        harness.controller.flushPersistence(),
        throwsA(isA<StateError>()),
      );

      expect(recoveryStore.value.entries, hasLength(1));
      expect(recoveryStore.value.entries.single.text, 'Latest unsaved text');

      final restored = await _createControllerHarness(
        sessionStore: MemoryDocumentSessionStore(),
        recoveryStore: recoveryStore,
      );
      expect(await restored.controller.restorePreviousSession(), isTrue);
      expect(restored.controller.state.activeText, 'Latest unsaved text');
      expect(restored.controller.state.activeBuffer?.recovered, isTrue);
    },
  );

  test(
    'single-document session uses no workspace path after saved tabs close',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-untitled-only-session-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final savedFile = File(p.join(directory.path, 'saved.md'));
      final sessionStore = MemoryDocumentSessionStore();
      final recoveryStore = MemoryDocumentRecoveryStore();
      final initial = await _createControllerHarness(
        sessionStore: sessionStore,
        recoveryStore: recoveryStore,
      );

      await initial.controller.createMarkdownFile();
      initial.controller.updateActiveText('Remaining untitled text');
      await initial.controller.createMarkdownFile();
      initial.controller.updateActiveText('Temporary saved text');
      expect(await initial.controller.saveActiveAs(savedFile.path), isTrue);
      final savedId = initial.controller.state.activeBuffer!.id;
      expect(await initial.controller.closeDocumentBuffer(savedId), isTrue);
      await initial.controller.flushPersistence();

      expect(
        initial.controller.state.workspace?.kind,
        WorkspaceKind.singleMarkdown,
      );
      expect(initial.controller.state.documentBuffers, hasLength(1));
      expect(initial.controller.state.activeBuffer?.isUntitled, isTrue);
      expect(sessionStore.value?.workspacePath, isNull);

      final restored = await _createControllerHarness(
        sessionStore: sessionStore,
        recoveryStore: recoveryStore,
      );
      expect(await restored.controller.restorePreviousSession(), isTrue);
      expect(
        restored.controller.state.workspace?.kind,
        WorkspaceKind.untitledMarkdown,
      );
      expect(restored.controller.state.activeText, 'Remaining untitled text');
    },
  );
}

Future<Directory> _createWritableWritersideFixture(String suffix) async {
  final root = await Directory.systemTemp.createTemp(
    'busymark-writerside-$suffix-',
  );
  final topics = Directory(p.join(root.path, 'topics'));
  await topics.create();
  await File(p.join(root.path, 'writerside.cfg')).writeAsString(
    '<ihp><topics dir="topics"/><instance src="guide.tree"/></ihp>',
  );
  await File(p.join(root.path, 'guide.tree')).writeAsString(
    '<instance-profile id="guide" name="Guide" start-page="intro.md">'
    '<toc-element topic="intro.md"/></instance-profile>',
  );
  await File(p.join(topics.path, 'intro.md')).writeAsString('# Intro\n');
  return root;
}

Future<void> _waitFor(bool Function() condition) async {
  final deadline = DateTime.now().add(const Duration(seconds: 3));
  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('Timed out waiting for workspace state');
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

Future<_WorkspaceControllerHarness> _createControllerHarness({
  WorkspaceService service = const WorkspaceService(),
  LocalSettingsStore? settingsStore,
  WorkspaceFileMonitor? fileMonitor,
  DocumentSessionStore? sessionStore,
  DocumentRecoveryStore? recoveryStore,
  Duration? persistenceDelay,
  LocalHistoryStore? localHistoryStore,
}) async {
  final container = workspaceTestContainer(
    overrides: [
      localSettingsStoreProvider.overrideWithValue(
        settingsStore ?? _MemorySettingsStore(),
      ),
      workspaceServiceProvider.overrideWithValue(service),
      if (fileMonitor != null)
        workspaceFileMonitorProvider.overrideWithValue(fileMonitor),
      if (sessionStore != null)
        documentSessionStoreProvider.overrideWithValue(sessionStore),
      if (recoveryStore != null)
        documentRecoveryStoreProvider.overrideWithValue(recoveryStore),
      if (persistenceDelay != null)
        documentPersistenceDelayProvider.overrideWithValue(persistenceDelay),
      if (localHistoryStore != null)
        localHistoryStoreProvider.overrideWithValue(localHistoryStore),
    ],
  );
  addTearDown(container.dispose);
  container.read(appSettingsControllerProvider.notifier);
  container.read(workspaceControllerProvider.notifier);
  await Future<void>.delayed(Duration.zero);
  return _WorkspaceControllerHarness(container);
}

class _WorkspaceControllerHarness {
  _WorkspaceControllerHarness(this._container);

  final ProviderContainer _container;

  late final controller = _WorkspaceControllerDriver(_container);
  late final settingsController = _AppSettingsControllerDriver(_container);
}

class _WorkspaceControllerDriver {
  const _WorkspaceControllerDriver(this._container);

  final ProviderContainer _container;

  WorkspaceController get _notifier =>
      _container.read(workspaceControllerProvider.notifier);

  WorkspaceState get state => _container.read(workspaceControllerProvider);

  Future<void> openPath(String path, {bool Function()? acceptNavigation}) =>
      _notifier.openPath(path, acceptNavigation: acceptNavigation);

  Future<void> createMarkdownFile() => _notifier.createMarkdownFile();

  Future<bool> createWorkspaceFile(String directoryPath, String fileName) =>
      _notifier.createWorkspaceFile(directoryPath, fileName);

  Future<bool> renameWorkspaceEntity(String path, String newName) =>
      _notifier.renameWorkspaceEntity(path, newName);

  Future<bool> moveWorkspaceEntity(String sourcePath, String targetDirectory) =>
      _notifier.moveWorkspaceEntity(sourcePath, targetDirectory);

  Future<bool> deleteWorkspaceEntity(String path) =>
      _notifier.deleteWorkspaceEntity(path);

  Future<bool> createWritersideProject(
    WritersideProjectCreateRequest request,
  ) => _notifier.createWritersideProject(request);

  Future<bool> createWritersideTopic(WritersideTopicCreateRequest request) =>
      _notifier.createWritersideTopic(request);

  Future<bool> moveWritersideTocEntry({
    required String treePath,
    required List<int> sourcePath,
    required WritersideTopicCreatePlacement placement,
    required List<int>? referencePath,
  }) => _notifier.moveWritersideTocEntry(
    treePath: treePath,
    sourcePath: sourcePath,
    placement: placement,
    referencePath: referencePath,
  );

  Future<bool> removeWritersideTocEntry({
    required String treePath,
    required List<int> nodePath,
  }) => _notifier.removeWritersideTocEntry(
    treePath: treePath,
    nodePath: nodePath,
  );

  Future<bool> renameWritersideTopicFile(
    String topicPath,
    String newFileName,
  ) => _notifier.renameWritersideTopicFile(topicPath, newFileName);

  Future<WritersideTopicRenamePlan?> prepareWritersideTopicRename(
    String topicPath,
    String newFileName, {
    required String topicModuleRoot,
  }) => _notifier.prepareWritersideTopicRename(
    topicPath,
    newFileName,
    topicModuleRoot: topicModuleRoot,
  );

  Future<bool> applyWritersideTopicRename(WritersideTopicRenamePlan plan) =>
      _notifier.applyWritersideTopicRename(plan);

  Future<bool> deleteWritersideTopicFile(String topicPath) =>
      _notifier.deleteWritersideTopicFile(topicPath);

  Future<bool> openActiveFile(
    String path, {
    bool Function()? acceptNavigation,
  }) => _notifier.openActiveFile(path, acceptNavigation: acceptNavigation);

  Future<bool> activateNextOpenFileTab() => _notifier.activateNextOpenFileTab();

  Future<bool> activatePreviousOpenFileTab() =>
      _notifier.activatePreviousOpenFileTab();

  Future<bool> closeOpenFileTab(String path) =>
      _notifier.closeOpenFileTab(path);

  Future<bool> closeDocumentBuffer(String bufferId, {bool discard = false}) =>
      _notifier.closeDocumentBuffer(bufferId, discard: discard);

  Future<bool> closeAllOpenFileTabs() => _notifier.closeAllOpenFileTabs();

  Future<bool> activateDocumentBuffer(String bufferId) =>
      _notifier.activateDocumentBuffer(bufferId);

  void updateActiveText(String text, {String? sourceFilePath}) {
    _notifier.updateActiveText(text, sourceFilePath: sourceFilePath);
  }

  void updateActiveSourceText(String text) {
    final selection = state.activeBuffer!.editorState.selection;
    _notifier.updateActiveSourceText(
      text,
      previousSelection: selection,
      selection: selection,
    );
  }

  void updateActiveEditorState(DocumentEditorState editorState) =>
      _notifier.updateActiveEditorState(editorState);

  bool updateDocumentText(String bufferId, String text) =>
      _notifier.updateDocumentText(bufferId, text);

  bool undoActiveBuffer() => _notifier.undoActiveBuffer();

  bool redoActiveBuffer() => _notifier.redoActiveBuffer();

  void updateActiveEditorMode(DocumentViewModePreference mode) {
    _notifier.updateActiveEditorMode(mode);
  }

  void updateActiveWysiwygText(
    String text, {
    required BusyDocument document,
    String? sourceFilePath,
  }) {
    _notifier.updateActiveWysiwygText(
      text,
      document: document,
      sourceFilePath: sourceFilePath,
    );
  }

  void updateMathRenderDiagnostic({
    required String expressionId,
    required String? code,
    SourceSpan? sourceSpan,
  }) {
    _notifier.updateMathRenderDiagnostic(
      expressionId: expressionId,
      code: code,
      sourceSpan: sourceSpan,
    );
  }

  Future<bool> saveActive({FileSaveConflictResolution? conflictResolution}) =>
      _notifier.saveActive(conflictResolution: conflictResolution);

  Future<bool> saveActiveAs(String path, {bool overwriteExisting = false}) =>
      _notifier.saveActiveAs(path, overwriteExisting: overwriteExisting);

  Future<SaveAllResult> saveAll({Iterable<String>? bufferIds}) =>
      _notifier.saveAll(bufferIds: bufferIds);

  Future<bool> discardDocumentBuffers(Iterable<String> bufferIds) =>
      _notifier.discardDocumentBuffers(bufferIds);

  Future<bool> autoSaveActiveIfNeeded() => _notifier.autoSaveActiveIfNeeded();

  Future<bool> discardActiveChanges() => _notifier.discardActiveChanges();

  Future<bool> refreshWorkspaceFromDisk() =>
      _notifier.refreshWorkspaceFromDiskPreservingOpenTabs();

  void keepBufferVersion(String bufferId) =>
      _notifier.keepBufferVersion(bufferId);

  Future<ValidationOutcome> validateActive() => _notifier.validateActive();

  Future<bool> restorePreviousSession() => _notifier.restorePreviousSession();

  Future<bool> restoreStartupSession({required bool reopenCleanSession}) =>
      _notifier.restoreStartupSession(reopenCleanSession: reopenCleanSession);

  Future<void> markCleanShutdown() => _notifier.markCleanShutdown();

  Future<void> flushPersistence() => _notifier.flushPersistence();

  void dispose() {}
}

class _AppSettingsControllerDriver {
  const _AppSettingsControllerDriver(this._container);

  final ProviderContainer _container;

  AppSettingsController get _notifier =>
      _container.read(appSettingsControllerProvider.notifier);

  AppSettings get state => _container.read(appSettingsControllerProvider);

  Future<void> setDocumentViewMode(DocumentViewModePreference mode) =>
      _notifier.setDocumentViewMode(mode);

  Future<void> setValidateOnEdit(bool enabled) =>
      _notifier.setValidateOnEdit(enabled);

  Future<void> setAutoSave(bool enabled) => _notifier.setAutoSave(enabled);

  Future<void> setWordWrap(bool enabled) => _notifier.setWordWrap(enabled);

  void dispose() {}
}

class _MemorySettingsStore implements LocalSettingsStore {
  Map<String, Object?> value = <String, Object?>{};

  @override
  Future<Map<String, Object?>> load() async => value;

  @override
  Future<void> save(Map<String, Object?> json) async {
    value = json;
  }
}

class _FailingRecentSettingsStore extends _MemorySettingsStore {
  bool failRecentWrites = false;
  int failedWrites = 0;

  @override
  Future<void> save(Map<String, Object?> json) async {
    if (failRecentWrites &&
        ((json['recentWorkspaces'] as List?)?.isNotEmpty ?? false)) {
      failedWrites++;
      throw StateError('Recent storage unavailable');
    }
    await super.save(json);
  }
}

class _BlockingBeforeDiscardStore extends MemoryLocalHistoryStore {
  final captureStarted = Completer<void>();
  final releaseCapture = Completer<void>();

  @override
  Future<LocalHistoryCaptureResult> capture(
    LocalHistoryCaptureRequest request,
    LocalHistoryPolicy policy,
  ) async {
    if (request.reason == LocalHistoryCaptureReason.beforeDiscard) {
      captureStarted.complete();
      await releaseCapture.future;
    }
    return super.capture(request, policy);
  }
}

class _BlockingHistoryCaptureStore extends MemoryLocalHistoryStore {
  var blockNextCapture = false;
  var captureCount = 0;
  final captureStarted = Completer<void>();
  final releaseCapture = Completer<void>();

  @override
  Future<LocalHistoryCaptureResult> capture(
    LocalHistoryCaptureRequest request,
    LocalHistoryPolicy policy,
  ) async {
    captureCount++;
    if (blockNextCapture) {
      blockNextCapture = false;
      captureStarted.complete();
      await releaseCapture.future;
    }
    return super.capture(request, policy);
  }
}

class _PersistentSourceFailureStore extends MemoryLocalHistoryStore {
  _PersistentSourceFailureStore(this.failedSource);

  final String failedSource;

  @override
  Future<LocalHistoryCaptureResult> capture(
    LocalHistoryCaptureRequest request,
    LocalHistoryPolicy policy,
  ) {
    if (request.source == failedSource) {
      throw const LocalHistoryStorageException(
        'Injected persistent capture failure',
      );
    }
    return super.capture(request, policy);
  }
}

class _FailingRecoveryStore extends MemoryDocumentRecoveryStore {
  bool fail = false;

  @override
  Future<void> writeEntries(List<DocumentRecoveryEntry> entries) {
    if (fail) throw const FileSystemException('fixture disk full');
    return super.writeEntries(entries);
  }
}

class _FailingDocumentSessionStore extends MemoryDocumentSessionStore {
  bool failSave = false;

  @override
  Future<void> save(WorkspaceSessionSnapshot snapshot) {
    if (failSave) {
      throw StateError('simulated session save failure');
    }
    return super.save(snapshot);
  }
}

class _PublishedSaveAsGate extends WorkspaceService {
  final published = Completer<void>();
  final resume = Completer<void>();

  @override
  Future<WorkspaceFileSnapshot> saveNewText(
    String path,
    String text, {
    Future<void> Function()? onPublished,
  }) async {
    final snapshot = await super.saveNewText(
      path,
      text,
      onPublished: onPublished,
    );
    published.complete();
    await resume.future;
    return snapshot;
  }
}

class _DelayedSaveAsWorkspaceService extends WorkspaceService {
  _DelayedSaveAsWorkspaceService({
    this.pauseWrite = false,
    this.pauseOpen = false,
  });

  final bool pauseWrite;
  final bool pauseOpen;
  final writeStarted = Completer<void>();
  final openStarted = Completer<void>();
  final _releaseWrite = Completer<void>();
  final _releaseOpen = Completer<void>();

  @override
  Future<WorkspaceFileSnapshot> saveNewText(
    String path,
    String text, {
    Future<void> Function()? onPublished,
  }) async {
    writeStarted.complete();
    if (pauseWrite) {
      await _releaseWrite.future;
    }
    return super.saveNewText(path, text, onPublished: onPublished);
  }

  @override
  Future<Workspace> openPath(String path) async {
    openStarted.complete();
    if (pauseOpen) {
      await _releaseOpen.future;
    }
    return super.openPath(path);
  }

  void releaseWrite() {
    if (!_releaseWrite.isCompleted) {
      _releaseWrite.complete();
    }
  }

  void releaseOpen() {
    if (!_releaseOpen.isCompleted) {
      _releaseOpen.complete();
    }
  }
}

class _PreviewTrackingWorkspaceService extends WorkspaceService {
  int reparseCount = 0;
  int synchronousPreviewBuildCount = 0;
  int asyncPreviewBuildCount = 0;

  void resetCounts() {
    reparseCount = 0;
    synchronousPreviewBuildCount = 0;
    asyncPreviewBuildCount = 0;
  }

  @override
  Future<Workspace> reparseDocument(
    Workspace workspace,
    DocumentBuffer buffer,
  ) {
    reparseCount++;
    return super.reparseDocument(workspace, buffer);
  }

  @override
  PreviewDocument? buildDocumentPreview(
    Workspace workspace,
    DocumentBuffer buffer,
  ) {
    synchronousPreviewBuildCount++;
    return super.buildDocumentPreview(workspace, buffer);
  }

  @override
  Future<PreviewDocument?> buildDocumentPreviewAsync(
    Workspace workspace,
    DocumentBuffer buffer,
  ) {
    asyncPreviewBuildCount++;
    return super.buildDocumentPreviewAsync(workspace, buffer);
  }
}

class _BlockingUntitledPreviewWorkspaceService extends WorkspaceService {
  final started = Completer<void>();
  final finished = Completer<void>();
  final _release = Completer<void>();
  String? _blockedBufferId;

  void blockNext(String bufferId) => _blockedBufferId = bufferId;

  void release() {
    if (!_release.isCompleted) _release.complete();
  }

  @override
  Future<PreviewDocument?> buildDocumentPreviewAsync(
    Workspace workspace,
    DocumentBuffer buffer,
  ) async {
    final preview = await super.buildDocumentPreviewAsync(workspace, buffer);
    if (_blockedBufferId != buffer.id) return preview;
    _blockedBufferId = null;
    if (!started.isCompleted) started.complete();
    await _release.future;
    if (!finished.isCompleted) finished.complete();
    return preview;
  }
}

class _RecordingDocumentSourcesWorkspaceService extends WorkspaceService {
  Map<String, String> lastSources = const {};

  @override
  Future<Workspace> withDocumentSources(
    Workspace workspace,
    Map<String, String> sources,
  ) {
    lastSources = Map.unmodifiable(sources);
    return super.withDocumentSources(workspace, sources);
  }
}

class _AutosaveWorkspaceService extends WorkspaceService {
  _AutosaveWorkspaceService({this.pauseFirstSave = false});

  final bool pauseFirstSave;
  final path = '/tmp/busymark-autosave.md';
  final savedTexts = <String>[];
  final completedTexts = <String>[];
  String? diskText;
  final firstSaveStarted = Completer<void>();
  final _releaseFirstSave = Completer<void>();

  @override
  Future<Workspace> openPath(String path) async {
    return Workspace(
      id: path,
      rootPath: path,
      kind: WorkspaceKind.singleMarkdown,
      openedAt: DateTime(2026),
      activeFilePath: path,
      files: [
        DocumentFile(
          absolutePath: path,
          relativePath: 'autosave.md',
          kind: DocumentKind.markdown,
          size: 11,
          lastModified: _autosaveInitialModifiedAt,
        ),
      ],
      diagnostics: const [],
    );
  }

  @override
  Future<WorkspaceFileLoad> loadTextWithSnapshot(
    String path, {
    int? maximumBytes,
  }) async {
    return WorkspaceFileLoad(
      text: '# Initial\n',
      snapshot: WorkspaceFileSnapshot(
        modifiedAt: _autosaveInitialModifiedAt,
        size: 11,
        contentHash: 'initial',
      ),
    );
  }

  @override
  Future<bool> fileChangedSince(
    String path,
    WorkspaceFileSnapshot? knownSnapshot,
  ) async {
    return false;
  }

  @override
  Future<WorkspaceFileSnapshot> saveText(String path, String text) async {
    return _recordSave(text);
  }

  @override
  Future<WorkspaceFileSnapshot> saveTextIfUnchanged(
    String path,
    String text, {
    required WorkspaceFileSnapshot expectedSnapshot,
  }) async {
    return _recordSave(text);
  }

  @override
  Future<WorkspaceFileSnapshot> saveNewText(
    String path,
    String text, {
    Future<void> Function()? onPublished,
  }) async {
    final result = await _recordSave(text);
    await onPublished?.call();
    return result;
  }

  Future<WorkspaceFileSnapshot> _recordSave(String text) async {
    savedTexts.add(text);
    if (pauseFirstSave && savedTexts.length == 1) {
      firstSaveStarted.complete();
      await _releaseFirstSave.future;
    } else if (!firstSaveStarted.isCompleted) {
      firstSaveStarted.complete();
    }
    completedTexts.add(text);
    diskText = text;
    return WorkspaceFileSnapshot(
      modifiedAt: DateTime(2026, 1, savedTexts.length + 1),
      size: text.length,
      contentHash: text,
    );
  }

  @override
  Future<Workspace> reparseDocument(
    Workspace workspace,
    DocumentBuffer buffer,
  ) async {
    return workspace.copyWith(diagnostics: const []);
  }

  void releaseFirstSave() {
    if (!_releaseFirstSave.isCompleted) {
      _releaseFirstSave.complete();
    }
  }
}

class _ClosingAutosaveWorkspaceService extends _AutosaveWorkspaceService {
  final bPath = '/tmp/busymark-close-autosave-b.md';
  var pauseActivation = false;
  final activationStarted = Completer<void>();
  final releaseActivation = Completer<void>();
  bool pauseLoad = false;
  final loadStarted = Completer<void>();
  final releaseLoad = Completer<void>();

  @override
  Future<WorkspaceFileLoad> loadTextWithSnapshot(
    String path, {
    int? maximumBytes,
  }) async {
    if (pauseLoad) {
      pauseLoad = false;
      loadStarted.complete();
      await releaseLoad.future;
    }
    return super.loadTextWithSnapshot(path, maximumBytes: maximumBytes);
  }

  @override
  Future<Workspace> reparseDocument(
    Workspace workspace,
    DocumentBuffer buffer,
  ) async {
    if (pauseActivation && buffer.filePath == bPath) {
      pauseActivation = false;
      activationStarted.complete();
      await releaseActivation.future;
    }
    return super.reparseDocument(workspace, buffer);
  }
}

class _FailingRefreshAutosaveWorkspaceService
    extends _AutosaveWorkspaceService {
  var failRefresh = false;

  @override
  Future<Workspace> openPath(String path) {
    if (failRefresh) throw StateError('injected refresh failure');
    return super.openPath(path);
  }
}

class _FailingPostDeleteRefreshService extends WorkspaceService {
  _FailingPostDeleteRefreshService(this.deletedPath);

  final String deletedPath;
  var failAfterDeletion = false;

  @override
  Future<Workspace> openPath(String path) {
    if (failAfterDeletion && !File(deletedPath).existsSync()) {
      throw StateError('injected post-delete refresh failure');
    }
    return super.openPath(path);
  }
}

class _DelayedValidationWorkspaceService extends WorkspaceService {
  final rootPath = '/tmp/busymark-delayed-validation';
  late final aPath = p.join(rootPath, 'a.md');
  late final bPath = p.join(rootPath, 'b.md');
  final savedTexts = <String>[];
  final _documents = <String, String>{};
  final _snapshots = <String, WorkspaceFileSnapshot>{};
  final validationStarted = Completer<void>();
  final _finishValidation = Completer<void>();
  var _pausedValidation = false;
  var failValidation = false;

  void _ensureDocuments() {
    _documents.putIfAbsent(aPath, () => '# A\n');
    _documents.putIfAbsent(bPath, () => '# B\n');
    _snapshots.putIfAbsent(aPath, () => _delayedSnapshot(_documents[aPath]!));
    _snapshots.putIfAbsent(bPath, () => _delayedSnapshot(_documents[bPath]!));
  }

  @override
  Future<Workspace> openPath(String path) async {
    _ensureDocuments();
    return Workspace(
      id: rootPath,
      rootPath: rootPath,
      kind: WorkspaceKind.markdownFolder,
      openedAt: DateTime(2026),
      activeFilePath: aPath,
      openFilePaths: [aPath],
      files: [
        DocumentFile(
          absolutePath: aPath,
          relativePath: 'a.md',
          kind: DocumentKind.markdown,
          size: 4,
          lastModified: _delayedInitialModifiedAt,
        ),
        DocumentFile(
          absolutePath: bPath,
          relativePath: 'b.md',
          kind: DocumentKind.markdown,
          size: 4,
          lastModified: _delayedInitialModifiedAt,
        ),
      ],
      diagnostics: const [],
    );
  }

  @override
  Future<WorkspaceFileLoad> loadTextWithSnapshot(
    String path, {
    int? maximumBytes,
  }) async {
    _ensureDocuments();
    return WorkspaceFileLoad(
      text: _documents[path]!,
      snapshot: _snapshots[path]!,
    );
  }

  @override
  Future<bool> fileChangedSince(
    String path,
    WorkspaceFileSnapshot? knownSnapshot,
  ) async {
    _ensureDocuments();
    final current = _snapshots[path];
    return knownSnapshot == null ||
        current == null ||
        current.differsFrom(knownSnapshot);
  }

  @override
  Future<WorkspaceFileSnapshot> saveText(String path, String text) async {
    savedTexts.add(text);
    final snapshot = _delayedSnapshot(text, savedTexts.length);
    _documents[path] = text;
    _snapshots[path] = snapshot;
    return snapshot;
  }

  @override
  Future<WorkspaceFileSnapshot> saveTextIfUnchanged(
    String path,
    String text, {
    required WorkspaceFileSnapshot expectedSnapshot,
  }) async {
    return saveText(path, text);
  }

  @override
  Future<Workspace> reparseDocument(
    Workspace workspace,
    DocumentBuffer buffer,
  ) async {
    if (!_pausedValidation && buffer.text == '# Dirty A\n') {
      _pausedValidation = true;
      validationStarted.complete();
      await _finishValidation.future;
    }
    if (failValidation) throw StateError('Validation failed');
    return workspace.copyWith(diagnostics: const []);
  }

  void finishValidation() {
    if (!_finishValidation.isCompleted) {
      _finishValidation.complete();
    }
  }
}

WorkspaceFileSnapshot _delayedSnapshot(String text, [int revision = 0]) {
  return WorkspaceFileSnapshot(
    modifiedAt: DateTime(2026, 2, revision + 1),
    size: text.length,
    contentHash: text,
  );
}

final _autosaveInitialModifiedAt = DateTime(2026);
final _delayedInitialModifiedAt = DateTime(2026, 2);

class _ControlledFileMonitor extends WorkspaceFileMonitor {
  final _events = StreamController<WorkspaceFileMonitorEvent>.broadcast();
  @override
  Stream<WorkspaceFileMonitorEvent> get events => _events.stream;
  void emitEvent(WorkspaceFileMonitorEvent event) => _events.add(event);
  void emit(String path) => _events.add(
    WorkspaceFileMonitorEvent(
      kind: WorkspaceFileEventKind.workspaceChanged,
      path: path,
    ),
  );
  @override
  Future<void> start({
    required String rootPath,
    required Iterable<String> openFilePaths,
  }) async {}
  @override
  void updateOpenFilePaths(Iterable<String> paths) {}
  @override
  Future<void> dispose() => _events.close();
}

class _TocCreationMonitorService extends WorkspaceService {
  _TocCreationMonitorService(this.monitor);
  final _ControlledFileMonitor monitor;
  @override
  Future<WritersideTopicCreateResult> createWritersideTopic(
    Workspace workspace,
    WritersideTopicCreateRequest request, {
    String? instanceTreePath,
    String? initialSource,
    Future<void> Function()? validateBeforePublish,
  }) async {
    final result = await super.createWritersideTopic(
      workspace,
      request,
      instanceTreePath: instanceTreePath,
      validateBeforePublish: validateBeforePublish,
      initialSource: initialSource,
    );
    monitor.emit(workspace.rootPath);
    return result;
  }

  @override
  Future<WorkspaceFileLoad> loadTextWithSnapshot(
    String path, {
    int? maximumBytes,
  }) async {
    if (path.endsWith('/created.md')) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
    }
    return super.loadTextWithSnapshot(path, maximumBytes: maximumBytes);
  }
}

class _GatedRefreshWorkspaceService extends WorkspaceService {
  Completer<void>? gate;
  var refreshStarts = 0;
  @override
  Future<Workspace> openPath(String path) async {
    final pending = gate;
    if (pending != null) {
      refreshStarts++;
      await pending.future;
    }
    return super.openPath(path);
  }
}

class _BlockingRefreshWorkspaceService extends WorkspaceService {
  var _pauseReparse = false;
  String? _pausedLoadPath;
  var completedReparseCount = 0;
  final reparseStarted = Completer<void>();
  final loadStarted = Completer<void>();
  final _reparseRelease = Completer<void>();
  final _loadRelease = Completer<void>();

  void pauseNextReparse() => _pauseReparse = true;

  void releaseReparse() {
    if (!_reparseRelease.isCompleted) _reparseRelease.complete();
  }

  void pauseNextLoad(String path) => _pausedLoadPath = p.normalize(path);

  void releaseLoad() {
    if (!_loadRelease.isCompleted) _loadRelease.complete();
  }

  @override
  Future<WorkspaceFileLoad> loadTextWithSnapshot(
    String path, {
    int? maximumBytes,
  }) async {
    final loaded = await super.loadTextWithSnapshot(
      path,
      maximumBytes: maximumBytes,
    );
    if (_pausedLoadPath != null &&
        p.equals(_pausedLoadPath!, p.normalize(path))) {
      _pausedLoadPath = null;
      if (!loadStarted.isCompleted) loadStarted.complete();
      await _loadRelease.future;
    }
    return loaded;
  }

  @override
  Future<Workspace> reparseDocument(
    Workspace workspace,
    DocumentBuffer buffer,
  ) async {
    final reparsed = await super.reparseDocument(workspace, buffer);
    if (_pauseReparse) {
      _pauseReparse = false;
      if (!reparseStarted.isCompleted) reparseStarted.complete();
      await _reparseRelease.future;
    }
    completedReparseCount++;
    return reparsed;
  }
}

Future<void> _waitForPublishedWorkspace(
  ProviderContainer container,
  bool Function(WorkspaceState) predicate,
) async {
  final completed = Completer<void>();
  final subscription = container.listen<WorkspaceState>(
    workspaceControllerProvider,
    (previous, next) {
      if (predicate(next) && !completed.isCompleted) {
        completed.complete();
      }
    },
    fireImmediately: true,
  );
  try {
    await completed.future;
  } finally {
    subscription.close();
  }
}

void _registerResponsivenessTests() {
  test(
    'Writerside tab preparation loads once and current activation loads zero',
    () async {
      final root = await responsiveness.syntheticProject();
      final loader = responsiveness.CountingModule();
      final harness = await _createControllerHarness(
        service: WorkspaceService(writersideService: loader),
        fileMonitor: _ControlledFileMonitor(),
      );
      await harness.settingsController.setAutoSave(false);
      await harness.settingsController.setValidateOnEdit(false);
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      loader.loads = 0;
      expect(
        await controller.openActiveFile(p.join(root.path, 'topics/other.md')),
        isTrue,
      );
      expect(loader.loads, 1);
      final other = controller.state.activeBuffer!;
      loader.loads = 0;
      expect(
        await controller.openActiveFile(p.join(root.path, 'topics/home.md')),
        isTrue,
      );
      expect(loader.loads, 0);
      expect(controller.state.workspace!.markdown!.title, 'Home');
      expect(controller.state.preview, isNotNull);
      await controller.closeDocumentBuffer(other.id);
      expect(
        controller.state.workspace!.sourceOverrides,
        isNot(contains(other.filePath)),
      );
    },
  );
  test(
    'configuration preview does not reparse in a derived loop and closing all buffers relinquishes overlays',
    () async {
      final root = await responsiveness.syntheticProject();
      final loader = responsiveness.CountingModule();
      final harness = await _createControllerHarness(
        service: WorkspaceService(writersideService: loader),
        fileMonitor: _ControlledFileMonitor(),
      );
      await harness.settingsController.setAutoSave(false);
      await harness.settingsController.setValidateOnEdit(false);
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      final homeId = controller.state.activeBuffer!.id;
      await controller.openActiveFile(p.join(root.path, 'writerside.cfg'));
      final configId = controller.state.activeBuffer!.id;
      expect(controller.state.preview, isNotNull);
      await controller.closeDocumentBuffer(homeId);
      await controller.closeDocumentBuffer(configId);
      expect(controller.state.documentBuffers, isEmpty);
      expect(controller.state.workspace!.sourceOverrides, isEmpty);
      expect(
        controller.state.workspace!.writersideModule!.sourceOverrides,
        isEmpty,
      );
    },
  );
  for (final project in [false, true]) {
    for (final discard in [false, true]) {
      test(
        'last untitled buffer keeps ${project ? 'project' : 'folder'} open on ${discard ? 'discard' : 'bulk close'}',
        () async {
          final root = project
              ? await responsiveness.syntheticProject()
              : await Directory.systemTemp.createTemp('busymark-tabs-folder-');
          if (!project) {
            addTearDown(() => root.delete(recursive: true));
            await File(
              p.join(root.path, 'saved.md'),
            ).writeAsString('# Saved\n');
          }
          final harness = await _createControllerHarness(
            fileMonitor: _ControlledFileMonitor(),
          );
          await harness.settingsController.setAutoSave(false);
          final controller = harness.controller._notifier;
          await controller.openPath(root.path);
          final savedId = controller.state.activeBuffer!.id;
          await controller.createMarkdownFile();
          final draft = controller.state.activeBuffer!;
          await controller.closeDocumentBuffer(savedId);
          expect(controller.state.documentBuffers.single.id, draft.id);
          final workspaceId = controller.state.workspace!.id;
          if (discard) {
            expect(await controller.discardActiveChanges(), isTrue);
          } else {
            controller.state = controller.state.copyWith(
              documentBuffers: [draft.copyWith(dirty: false)],
            );
            expect(await controller.closeAllOpenFileTabs(), isTrue);
          }
          expect(controller.state.documentBuffers, isEmpty);
          expect(controller.state.workspace!.id, workspaceId);
          expect(
            controller.state.workspace!.kind,
            project
                ? WorkspaceKind.writersideModule
                : WorkspaceKind.markdownFolder,
          );
          expect(controller.state.workspace!.openFilePaths, isEmpty);
          expect(controller.state.workspace!.sourceOverrides, isEmpty);
        },
      );
    }
  }

  test(
    'closing all Writerside tabs completes override relinquishment',
    () async {
      final root = await responsiveness.syntheticProject();
      final loader = responsiveness.CountingModule();
      final harness = await _createControllerHarness(
        service: WorkspaceService(writersideService: loader),
        fileMonitor: _ControlledFileMonitor(),
      );
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      await controller.openActiveFile(p.join(root.path, 'topics/other.md'));
      loader.loads = 0;
      expect(await controller.closeAllOpenFileTabs(), isTrue);
      expect(controller.state.documentBuffers, isEmpty);
      expect(controller.state.workspace!.sourceOverrides, isEmpty);
      expect(
        controller.state.workspace!.writersideModule!.sourceOverrides,
        isEmpty,
      );
      expect(loader.loads, 1);
    },
  );
  test(
    'closed-tab reconciliation rejects obsolete disk models and keeps tabs closed',
    () async {
      final root = await responsiveness.syntheticProject();
      final loader = responsiveness.CountingModule();
      final service = _GatedClosedSourcesService(loader);
      final harness = await _createControllerHarness(
        service: service,
        fileMonitor: _ControlledFileMonitor(),
      );
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      await controller.openActiveFile(p.join(root.path, 'topics/other.md'));
      final originalModel = controller.state.workspace!.writersideModule;
      service.pause();
      final close = controller.closeAllOpenFileTabs();
      await service.started.future;
      await File(
        p.join(root.path, 'topics/other.md'),
      ).writeAsString('# Latest dependency\n');
      service.release();
      expect(await close, isTrue);
      // A stale closed-buffer completion must not replace the live model.
      expect(controller.state.workspace!.writersideModule, same(originalModel));
      expect(
        controller.state.workspace!.writersideModule!
            .topicByReference('other.md')!
            .title,
        'Other',
      );
      await controller.refreshWorkspaceFromDiskPreservingOpenTabs();
      expect(controller.state.documentBuffers, isEmpty);
      expect(controller.state.activeBuffer, isNull);
      expect(controller.state.workspace!.activeFilePath, isNull);
      expect(
        controller.state.workspace!.writersideModule!
            .topicByReference('other.md')!
            .title,
        'Latest dependency',
      );
      service.pause();
      final refresh = controller.refreshWorkspaceFromDiskPreservingOpenTabs();
      await service.started.future;
      await File(
        p.join(root.path, 'topics/other.md'),
      ).writeAsString('# Current dependency\n');
      service.release();
      expect(await refresh, isTrue);
      expect(controller.state.documentBuffers, isEmpty);
      expect(controller.state.workspace!.activeFilePath, isNull);
      expect(
        controller.state.workspace!.writersideModule!
            .topicByReference('other.md')!
            .title,
        'Current dependency',
      );
      expect(controller.state.workspace!.sourceOverrides, isEmpty);
    },
  );
  for (final change in [
    'active',
    'inactive',
    'closure',
    'workspace',
    'external',
    'disposal',
  ]) {
    test(
      'Writerside preparation rejects obsolete full input state: $change',
      () async {
        final root = await responsiveness.syntheticProject();
        final monitor = _ControlledFileMonitor();
        final service = _GatedPreparationService(
          responsiveness.CountingModule(),
        );
        final harness = await _createControllerHarness(
          service: service,
          fileMonitor: monitor,
        );
        await harness.settingsController.setAutoSave(false);
        await harness.settingsController.setValidateOnEdit(false);
        final controller = harness.controller._notifier;
        final home = p.join(root.path, 'topics/home.md');
        final other = p.join(root.path, 'topics/other.md');
        await controller.openPath(root.path);
        await controller.openActiveFile(other);
        final otherId = controller.state.activeBuffer!.id;
        await controller.openActiveFile(home);
        service.pause();
        final pending = controller.openActiveFile(other);
        await service.started.future;
        switch (change) {
          case 'active':
            harness.controller.updateActiveSourceText('# Live active\n');
          case 'inactive':
            controller.updateDocumentText(otherId, '# Live inactive\n');
          case 'closure':
            await controller.closeDocumentBuffer(otherId);
          case 'workspace':
            await controller.openPath('test/fixtures/markdown/basic.md');
          case 'external':
            await File(home).writeAsString('# External\n');
            monitor.emit(home);
            await Future<void>.delayed(const Duration(milliseconds: 300));
          case 'disposal':
            harness._container.dispose();
        }
        service.release();
        await pending;
        if (change == 'disposal') return;
        if (change == 'workspace') {
          expect(controller.state.workspace!.rootPath, isNot(root.path));
        } else if (change == 'closure') {
          expect(
            controller.state.documentBuffers.map((b) => b.id),
            isNot(contains(otherId)),
          );
        } else if (change == 'active' || change == 'inactive') {
          final changedPath = change == 'active' ? home : other;
          final expected = change == 'active'
              ? '# Live active\n'
              : '# Live inactive\n';
          expect(
            controller.state.documentBuffers
                .singleWhere((b) => b.filePath == changedPath)
                .text,
            expected,
          );
          final topic = controller.state.workspace!.writersideModule!.topics
              .singleWhere((t) => t.filePath == changedPath);
          expect(topic.document.source, expected);
        } else {
          await Future<void>.delayed(const Duration(milliseconds: 700));
          expect(
            controller.state.documentBuffers
                .singleWhere((b) => b.filePath == home)
                .text,
            '# External\n',
          );
        }
      },
    );
  }
  test(
    'rapid Writerside activation keeps derived work bounded and publishes the latest request',
    () async {
      final root = await responsiveness.syntheticProject();
      final loader = responsiveness.CountingModule();
      final service = _GatedPreparationService(loader);
      final harness = await _createControllerHarness(
        service: service,
        fileMonitor: _ControlledFileMonitor(),
      );
      await harness.settingsController.setAutoSave(false);
      await harness.settingsController.setValidateOnEdit(false);
      final controller = harness.controller._notifier;
      final home = p.join(root.path, 'topics/home.md');
      final other = p.join(root.path, 'topics/other.md');
      await controller.openPath(root.path);
      await controller.openActiveFile(other);
      await controller.openActiveFile(home);
      service.maxRunning = 0;
      loader.loads = 0;
      service.pause();
      final first = controller.openActiveFile(other);
      await service.started.future;
      final requests = [
        for (var i = 0; i < 20; i++)
          controller.openActiveFile(i.isEven ? home : other),
      ];
      service.release();
      await Future.wait([first, ...requests]);
      expect(service.maxRunning, lessThanOrEqualTo(2));
      expect(loader.loads, 0);
      expect(controller.state.activeBuffer!.filePath, other);
      expect(controller.state.workspace!.markdown!.filePath, other);
      expect(controller.state.documentBuffers, hasLength(2));
    },
  );
  test(
    'covered creation notifications are acknowledged, external same-size writes remain visible',
    () async {
      final root = await responsiveness.syntheticProject();
      final loader = responsiveness.CountingModule();
      final monitor = _ControlledFileMonitor();
      final service = _CoveredCreationService(loader, monitor);
      final harness = await _createControllerHarness(
        service: service,
        fileMonitor: monitor,
      );
      await harness.settingsController.setAutoSave(false);
      await harness.settingsController.setValidateOnEdit(false);
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      expect(
        await controller.createWritersideTopic(
          const WritersideTopicCreateRequest(
            title: 'Created',
            fileName: 'created.md',
          ),
        ),
        isTrue,
      );
      final count = loader.loads;
      final topic = p.join(root.path, 'topics/created.md');
      final tree = p.join(root.path, 'guide.tree');
      monitor.emit(topic);
      monitor.emit(tree);
      monitor.emit(tree);
      await Future<void>.delayed(const Duration(milliseconds: 700));
      expect(loader.loads, count);
      expect(controller.state.activeBuffer!.filePath, topic);
      final source = await File(topic).readAsString();
      await File(
        topic,
      ).writeAsString(source.replaceFirst('Created', 'Changed'));
      monitor.emit(topic);
      await _waitForPublishedWorkspace(
        harness._container,
        (state) =>
            !state.isLoading &&
            (state.activeBuffer?.text.contains('Changed') == true &&
                state.workspace?.writersideModule
                        ?.topicByReference('created.md')
                        ?.title ==
                    'Changed'),
      );
      expect(loader.loads, greaterThan(count));
      expect(controller.state.activeBuffer!.text, contains('Changed'));
      expect(
        controller.state.workspace!.writersideModule!
            .topicByReference('created.md')!
            .title,
        'Changed',
      );
    },
  );
  test(
    'a failed mutation cannot acknowledge its write notifications',
    () async {
      final root = await responsiveness.syntheticProject();
      final loader = responsiveness.CountingModule();
      final monitor = _ControlledFileMonitor();
      final harness = await _createControllerHarness(
        service: _FailedPublicationService(loader, monitor),
        fileMonitor: monitor,
      );
      await harness.settingsController.setAutoSave(false);
      await harness.settingsController.setValidateOnEdit(false);
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      final before = loader.loads;
      expect(
        await controller.createWritersideTopic(
          const WritersideTopicCreateRequest(
            title: 'Failed',
            fileName: 'failed.md',
          ),
        ),
        isFalse,
      );
      await _waitForPublishedWorkspace(
        harness._container,
        (state) =>
            !state.isLoading &&
            (state.workspace?.writersideModule?.instances.first.name ==
                'GUIDE'),
      );
      expect(loader.loads, greaterThan(before));
      expect(
        await File(p.join(root.path, 'topics/failed.md')).exists(),
        isFalse,
      );
      expect(
        controller.state.workspace!.writersideModule!.instances.first.name,
        'GUIDE',
      );
    },
  );
  test(
    'quarantine and duplicate delayed deletion events acknowledge incorporated absence',
    () async {
      final root = await responsiveness.syntheticProject();
      final loader = responsiveness.CountingModule();
      final monitor = _ControlledFileMonitor();
      final harness = await _createControllerHarness(
        service: WorkspaceService(writersideService: loader),
        fileMonitor: monitor,
      );
      await harness.settingsController.setAutoSave(false);
      await harness.settingsController.setValidateOnEdit(false);
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      final topic = p.join(root.path, 'topics/other.md');
      await controller.openActiveFile(topic);
      final analysis = await controller.analyzeWritersideTopicRemoval(
        topicPath: topic,
        mode: WritersideTopicRemovalMode.safeDeleteFile,
      );
      expect(
        await controller.applyWritersideTopicRemoval(
          WritersideTopicRemovalRequest(
            analysis: analysis!,
            updateUsagesAutomatically: true,
          ),
        ),
        isNotNull,
      );
      final count = loader.loads;
      final event = classifyWorkspaceFileMonitorEvent(
        FileSystemMoveEvent(
          topic,
          false,
          p.join(
            root.path,
            'topics/.other.md.busymark-safe-delete-quarantine-1-2-0',
          ),
        ),
        openFilePaths: {topic},
        workspaceRoot: true,
      )!;
      monitor.emitEvent(event);
      monitor.emitEvent(event);
      await Future<void>.delayed(const Duration(milliseconds: 700));
      expect(loader.loads, count);
      expect(
        controller.state.documentBuffers.map((b) => b.filePath),
        isNot(contains(topic)),
      );
      await File(topic).writeAsString('# External recreation\n');
      monitor.emit(topic);
      await _waitForPublishedWorkspace(
        harness._container,
        (state) =>
            !state.isLoading &&
            (state.workspace?.writersideModule
                    ?.topicByReference('other.md')
                    ?.title ==
                'External recreation'),
      );
      expect(loader.loads, greaterThan(count));
      expect(
        controller.state.workspace!.writersideModule!
            .topicByReference('other.md')!
            .title,
        'External recreation',
      );
    },
  );
  test(
    'an external same-size write during acknowledgement invalidates the consumed fingerprint',
    () async {
      final root = await responsiveness.syntheticProject();
      final loader = responsiveness.CountingModule();
      final monitor = _ControlledFileMonitor();
      final service = _AcknowledgementGateService(loader);
      final harness = await _createControllerHarness(
        service: service,
        fileMonitor: monitor,
      );
      await harness.settingsController.setAutoSave(false);
      await harness.settingsController.setValidateOnEdit(false);
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      await controller.createWritersideTopic(
        const WritersideTopicCreateRequest(
          title: 'Created',
          fileName: 'created.md',
        ),
      );
      final count = loader.loads;
      final tree = File(p.join(root.path, 'guide.tree'));
      service.gatePath = tree.path;
      monitor.emit(tree.path);
      await service.started.future;
      final previous = await tree.readAsString();
      await tree.writeAsString(previous.replaceFirst('Guide', 'GUIDE'));
      service.release.complete();
      await _waitForPublishedWorkspace(
        harness._container,
        (state) =>
            !state.isLoading &&
            (state.workspace?.writersideModule?.instances.first.name ==
                'GUIDE'),
      );
      expect(loader.loads, greaterThan(count));
      expect(
        controller.state.workspace!.writersideModule!.instances.first.name,
        'GUIDE',
      );
    },
  );
  for (final phase in ['anchor', 'disk']) {
    test(
      'disposal during covered notification verification is safe: $phase',
      () async {
        final root = await responsiveness.syntheticProject();
        final loader = responsiveness.CountingModule();
        final monitor = _ControlledFileMonitor();
        final service = _AcknowledgementGateService(loader);
        final harness = await _createControllerHarness(
          service: service,
          fileMonitor: monitor,
        );
        final controller = harness.controller._notifier;
        await controller.openPath(root.path);
        await controller.createWritersideTopic(
          const WritersideTopicCreateRequest(
            title: 'Created',
            fileName: 'created.md',
          ),
        );
        final count = loader.loads;
        final tree = p.join(root.path, 'guide.tree');
        if (phase == 'disk') service.gatePath = tree;
        monitor.emit(tree);
        if (phase == 'disk') {
          await service.started.future;
          harness._container.dispose();
          service.release.complete();
        } else {
          // Delivery starts anchor IO in the first microtask. Dispose before its
          // completion rather than relying on a wall-clock race.
          final disposed = Completer<void>();
          scheduleMicrotask(() {
            harness._container.dispose();
            disposed.complete();
          });
          await disposed.future;
        }
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(loader.loads, count);
      },
    );
  }
  test(
    'covered TOC removal notifications require no subsequent module processing',
    () async {
      final root = await responsiveness.syntheticProject();
      final loader = responsiveness.CountingModule();
      final monitor = _ControlledFileMonitor();
      final harness = await _createControllerHarness(
        service: WorkspaceService(writersideService: loader),
        fileMonitor: monitor,
      );
      await harness.settingsController.setAutoSave(false);
      await harness.settingsController.setValidateOnEdit(false);
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      final tree = p.join(root.path, 'guide.tree');
      final analysis = await controller.analyzeWritersideTopicRemoval(
        topicPath: p.join(root.path, 'topics/other.md'),
        mode: WritersideTopicRemovalMode.removeFromInstance,
        treePath: tree,
        nodePath: [1],
      );
      expect(
        await controller.applyWritersideTopicRemoval(
          WritersideTopicRemovalRequest(analysis: analysis!),
        ),
        isNotNull,
      );
      final count = loader.loads;
      monitor.emit(tree);
      await Future<void>.delayed(const Duration(milliseconds: 700));
      expect(loader.loads, count);
      expect(
        controller
            .state
            .workspace!
            .writersideModule!
            .instances
            .first
            .topicFileSet,
        isNot(contains('other.md')),
      );
    },
  );
}

class _WritersideCreationService extends WorkspaceService {
  _WritersideCreationService({required this.failRead, required this.pause});

  final bool failRead;
  final bool pause;
  final entered = Completer<void>();
  final release = Completer<void>();
  @override
  Future<WorkspaceFileLoad> loadTextWithSnapshot(
    String path, {
    int? maximumBytes,
  }) async {
    if (p.basename(path) == 'getting-started.md') {
      if (pause) {
        entered.complete();
        await release.future;
      }
      if (failRead) {
        throw FileSystemException('Injected initial-topic read failure', path);
      }
    }
    return super.loadTextWithSnapshot(path, maximumBytes: maximumBytes);
  }
}

class _ChangedDuringOpenService extends WorkspaceService {
  @override
  Future<Workspace> openPath(String path) async {
    final workspace = await super.openPath(path);
    await File(path).writeAsString('# Changed externally\n');
    return workspace;
  }
}

class _GatedClosedSourcesService extends WorkspaceService {
  _GatedClosedSourcesService(responsiveness.CountingModule loader)
    : super(writersideService: loader);
  Completer<void> started = Completer<void>();
  Completer<void>? _gate;
  void pause() {
    started = Completer<void>();
    _gate = Completer<void>();
  }

  void release() => _waiting!.complete();
  Completer<void>? _waiting;
  @override
  Future<Workspace> withDocumentSources(
    Workspace workspace,
    Map<String, String> sources,
  ) async {
    final result = await super.withDocumentSources(workspace, sources);
    if (sources.isEmpty && _gate != null) {
      _waiting = _gate;
      _gate = null;
      started.complete();
      await _waiting!.future;
    }
    return result;
  }
}

class _GatedPreparationService extends WorkspaceService {
  _GatedPreparationService(responsiveness.CountingModule loader)
    : super(writersideService: loader);
  Completer<void> started = Completer<void>();
  Completer<void>? _gate;
  void pause() {
    started = Completer<void>();
    _gate = Completer<void>();
  }

  void release() => _waiting?.complete();
  Completer<void>? _waiting;
  int running = 0;
  int maxRunning = 0;
  @override
  Future<Workspace> prepareDocument(
    Workspace workspace,
    DocumentBuffer buffer,
    Map<String, String> sources,
  ) async {
    final gate = _gate;
    _gate = null;
    running++;
    if (running > maxRunning) maxRunning = running;
    try {
      final result = await super.prepareDocument(workspace, buffer, sources);
      if (gate != null) {
        _waiting = gate;
        started.complete();
        await gate.future;
      }
      return result;
    } finally {
      running--;
    }
  }
}

class _CoveredCreationService extends WorkspaceService {
  _CoveredCreationService(responsiveness.CountingModule loader, this.monitor)
    : super(writersideService: loader);
  final _ControlledFileMonitor monitor;
  @override
  Future<WritersideTopicCreateResult> createWritersideTopic(
    Workspace workspace,
    WritersideTopicCreateRequest request, {
    String? instanceTreePath,
    String? initialSource,
    Future<void> Function()? validateBeforePublish,
  }) async {
    final result = await super.createWritersideTopic(
      workspace,
      request,
      instanceTreePath: instanceTreePath,
      initialSource: initialSource,
      validateBeforePublish: validateBeforePublish,
    );
    monitor.emit(result.topicPath);
    monitor.emit(p.join(workspace.rootPath, 'guide.tree'));
    return result;
  }
}

class _FailedPublicationService extends WorkspaceService {
  _FailedPublicationService(responsiveness.CountingModule loader, this.monitor)
    : super(writersideService: loader);
  final _ControlledFileMonitor monitor;
  @override
  Future<WritersideTopicCreateResult> createWritersideTopic(
    Workspace workspace,
    WritersideTopicCreateRequest request, {
    String? instanceTreePath,
    String? initialSource,
    Future<void> Function()? validateBeforePublish,
  }) async {
    final tree = File(p.join(workspace.rootPath, 'guide.tree'));
    await tree.writeAsString(
      (await tree.readAsString()).replaceFirst('Guide', 'GUIDE'),
    );
    monitor.emit(tree.path);
    throw StateError('Simulated failed mutation');
  }
}

class _AcknowledgementGateService extends WorkspaceService {
  _AcknowledgementGateService(responsiveness.CountingModule loader)
    : super(writersideService: loader);
  String? gatePath;
  final started = Completer<void>();
  final release = Completer<void>();
  @override
  Future<WorkspaceFileSnapshot> fileSnapshot(String path) async {
    final result = await super.fileSnapshot(path);
    if (gatePath == path) {
      gatePath = null;
      started.complete();
      await release.future;
    }
    return result;
  }
}

void _registerCorrectionBoundaryTests() {
  for (final phase in ['replacement', 'quarantine', 'final deletion']) {
    for (final returnToOriginal in [false, true]) {
      test(
        'remaining removal $phase accepts clean navigation return=$returnToOriginal',
        () async {
          final root = await responsiveness.syntheticProject();
          final target = p.join(root.path, 'topics/other.md');
          final third = p.join(root.path, 'topics/third.md');
          await File(third).writeAsString('# Third\n');
          final tree = File(p.join(root.path, 'guide.tree'));
          if (phase != 'replacement') {
            await tree.writeAsString(
              '<instance-profile id="guide" start-page="home.md"><toc-element topic="home.md"/></instance-profile>',
            );
          }
          final beforeTree = await tree.readAsString();
          final gate = _RemovalVerificationGate(
            phase,
            target,
            tree.path,
            beforeTree,
          );
          final loader = responsiveness.CountingModule();
          final harness = await _createControllerHarness(
            service: WorkspaceService(
              writersideService: loader,
              writersideTopicRemovalService: _GatedRemovalVerificationService(
                gate,
              ),
            ),
            fileMonitor: _ControlledFileMonitor(),
          );
          await harness.settingsController.setAutoSave(false);
          await harness.settingsController.setValidateOnEdit(false);
          final controller = harness.controller._notifier;
          await controller.openPath(root.path);
          await controller.openActiveFile(target);
          await controller.openActiveFile(third);
          controller.updateActiveEditorMode(DocumentViewModePreference.source);
          await controller.createMarkdownFile();
          controller.updateActiveText('# Unrelated unsaved note\n');
          final untitled = controller.state.activeBuffer!;
          await controller.openActiveFile(p.join(root.path, 'topics/home.md'));
          final original = controller.state.activeBuffer!;
          final before = List<DocumentBuffer>.of(
            controller.state.documentBuffers,
          );
          final analysis = await controller.analyzeWritersideTopicRemoval(
            topicPath: target,
            mode: phase == 'replacement'
                ? WritersideTopicRemovalMode.removeFromInstance
                : WritersideTopicRemovalMode.safeDeleteFile,
            treePath: phase == 'replacement' ? tree.path : null,
            nodePath: phase == 'replacement' ? [1] : null,
          );
          expect(analysis, isNotNull);
          gate.armed = true;
          final pending = controller.applyWritersideTopicRemoval(
            WritersideTopicRemovalRequest(analysis: analysis!),
          );
          await gate.started.future;
          final loads = loader.loads;
          expect(await controller.openActiveFile(third), isTrue);
          if (returnToOriginal) {
            expect(
              await controller.activateDocumentBuffer(original.id),
              isTrue,
            );
          }
          final navigationLoads = loader.loads;
          gate.release.complete();
          expect(await pending, isNotNull);
          expect(
            navigationLoads,
            loads,
            reason: 'clean navigation adds no parse',
          );
          expect(await File(target).exists(), phase == 'replacement');
          if (phase == 'replacement') {
            expect(await tree.readAsString(), isNot(contains('other.md')));
            expect(controller.state.bufferForPath(target)!.text, '# Other\n');
          } else {
            expect(await tree.readAsString(), beforeTree);
            expect(controller.state.bufferForPath(target), isNull);
          }
          for (final saved in before.where((b) => b.filePath != target)) {
            final live = controller.state.documentBuffers.singleWhere(
              (b) => b.id == saved.id,
            );
            expect(live.text, saved.text);
            expect(live.revision, saved.revision);
            expect(live.lastSavedText, saved.lastSavedText);
            expect(live.isDirty, saved.isDirty);
            expect(live.diskState, saved.diskState);
            expect(live.editorState.mode, saved.editorState.mode);
            expect(live.editorState.selection, saved.editorState.selection);
            expect(
              live.editorState.undoState.undo,
              saved.editorState.undoState.undo,
            );
            expect(
              live.editorState.undoState.redo,
              saved.editorState.undoState.redo,
            );
          }
          expect(
            controller.state.activeBuffer!.filePath,
            returnToOriginal ? original.filePath : third,
          );
          expect(
            controller.state.documentBuffers
                .singleWhere((b) => b.id == untitled.id)
                .text,
            '# Unrelated unsaved note\n',
          );
        },
      );
    }
  }
  for (final phase in ['replacement', 'quarantine', 'final deletion']) {
    for (final change in [
      'inactive edit',
      'reopen',
      'close all',
      'dispose',
      'disk input',
    ]) {
      test(
        'remaining removal $phase rejects $change after clean navigation',
        () async {
          final root = await responsiveness.syntheticProject();
          final target = p.join(root.path, 'topics/other.md');
          final home = p.join(root.path, 'topics/home.md');
          final third = p.join(root.path, 'topics/third.md');
          await File(third).writeAsString('# Third\n');
          final tree = File(p.join(root.path, 'guide.tree'));
          if (phase != 'replacement') {
            await tree.writeAsString(
              '<instance-profile id="guide" start-page="home.md"><toc-element topic="home.md"/></instance-profile>',
            );
          }
          final beforeTree = await tree.readAsString();
          final gate = _RemovalVerificationGate(
            phase,
            target,
            tree.path,
            beforeTree,
          );
          final loader = responsiveness.CountingModule();
          final service = _RemovalNavigationWorkspaceService(loader, gate);
          final harness = await _createControllerHarness(
            service: service,
            fileMonitor: _ControlledFileMonitor(),
          );
          await harness.settingsController.setAutoSave(false);
          await harness.settingsController.setValidateOnEdit(false);
          final controller = harness.controller._notifier;
          await controller.openPath(root.path);
          await controller.openActiveFile(target);
          final targetBuffer = controller.state.activeBuffer!;
          await controller.openActiveFile(third);
          await controller.openActiveFile(home);
          final analysis = await controller.analyzeWritersideTopicRemoval(
            topicPath: target,
            mode: phase == 'replacement'
                ? WritersideTopicRemovalMode.removeFromInstance
                : WritersideTopicRemovalMode.safeDeleteFile,
            treePath: phase == 'replacement' ? tree.path : null,
            nodePath: phase == 'replacement' ? [1] : null,
          );
          gate.armed = true;
          final pending = controller.applyWritersideTopicRemoval(
            WritersideTopicRemovalRequest(analysis: analysis!),
          );
          await gate.started.future;
          expect(await controller.openActiveFile(third), isTrue);
          if (change == 'inactive edit') {
            controller.updateDocumentText(
              targetBuffer.id,
              '# Keep this unsaved edit\n',
            );
          } else if (change == 'reopen') {
            await controller.openPath(root.path);
          } else if (change == 'close all') {
            for (final buffer in List<DocumentBuffer>.of(
              controller.state.documentBuffers,
            )) {
              expect(await controller.closeDocumentBuffer(buffer.id), isTrue);
            }
          } else if (change == 'dispose') {
            harness._container.dispose();
          } else {
            await File(home).writeAsString('# External disk edit\n');
          }
          final preparations = service.preparations;
          gate.release.complete();
          expect(await pending, isNull);
          expect(await File(target).readAsString(), '# Other\n');
          expect(await tree.readAsString(), beforeTree);
          expect(
            await root
                .list(recursive: true)
                .where((e) => e.path.contains('safe-delete'))
                .toList(),
            isEmpty,
          );
          if (change == 'inactive edit') {
            final live = controller.state.documentBuffers.singleWhere(
              (b) => b.id == targetBuffer.id,
            );
            expect(live.text, '# Keep this unsaved edit\n');
            expect(live.isDirty, isTrue);
          } else if (change == 'reopen') {
            expect(controller.state.activeBuffer!.filePath, home);
            expect(
              service.preparations,
              preparations,
              reason: 'old navigation must not prepare a reopened workspace',
            );
          } else if (change == 'close all') {
            expect(controller.state.documentBuffers, isEmpty);
          } else if (change == 'disk input') {
            expect(await File(home).readAsString(), '# External disk edit\n');
          }
        },
      );
    }
  }
  test('remaining resource discovery presents stable limited inputs', () async {
    final root = await responsiveness.resourceLimitedProject();
    final loader = _ResourceLimitCountingModule();
    final service = WorkspaceService(writersideService: loader);
    final harness = await _createControllerHarness(
      service: service,
      fileMonitor: _ControlledFileMonitor(),
    );
    await harness.settingsController.setAutoSave(false);
    await harness.settingsController.setValidateOnEdit(false);
    final controller = harness.controller._notifier;
    await controller.openPath(root.path);
    var project = controller.state.workspace!.writersideProject!;
    expect(project.moduleDiscoveryComplete, isFalse);
    expect(project.inputSnapshot!.consistent, isTrue);
    expect(
      project.inputSnapshot!.incompleteDirectories,
      isNot(contains(p.join(root.path, 'images'))),
    );
    expect(await project.observedInputsMatchDisk(), isTrue);
    expect(await project.inputsMatchDisk(), isFalse);
    expect(controller.state.activeBuffer!.text, '# Home\n');
    expect(controller.state.workspace!.markdown!.source, '# Home\n');
    expect(controller.state.preview!.title, 'Home');
    expect(
      controller.state.workspace!.diagnostics.any(
        (d) => d.code == 'workspace.scan.skipped',
      ),
      isTrue,
    );
    for (final mode in WritersideTopicRemovalMode.values) {
      expect(
        await controller.analyzeWritersideTopicRemoval(
          topicPath: p.join(root.path, 'topics/other.md'),
          mode: mode,
          treePath: mode == WritersideTopicRemovalMode.removeFromInstance
              ? p.join(root.path, 'guide.tree')
              : null,
          nodePath: mode == WritersideTopicRemovalMode.removeFromInstance
              ? [1]
              : null,
        ),
        isNull,
      );
    }
    controller.updateActiveText('# Current readable content\n');
    expect((await controller.validateActive()).published, isTrue);
    expect(controller.state.preview!.title, 'Current readable content');
    expect(
      controller.state.workspace!.markdown!.source,
      '# Current readable content\n',
    );
    await controller.openActiveFile(p.join(root.path, 'topics/other.md'));
    final loads = loader.loads;
    for (var i = 0; i < 3; i++) {
      expect(
        await controller.openActiveFile(p.join(root.path, 'topics/home.md')),
        isTrue,
      );
      expect((await controller.validateActive()).published, isTrue);
      expect(
        await controller.openActiveFile(p.join(root.path, 'topics/other.md')),
        isTrue,
      );
    }
    expect(loader.loads, loads);
    project = controller.state.workspace!.writersideProject!;
    expect(await project.observedInputsMatchDisk(), isTrue);
    expect(await project.inputsMatchDisk(), isFalse);
    await File(p.join(root.path, 'images/new.png')).writeAsString('new');
    expect(await project.observedInputsMatchDisk(), isFalse);
    loader.limit = 10000;
    expect((await controller.validateActive()).published, isTrue);
    final complete = controller.state.workspace!.writersideProject!;
    expect(complete.moduleDiscoveryComplete, isTrue);
    expect(complete.inputSnapshot!.discoveryComplete, isTrue);
    expect(await complete.inputsMatchDisk(), isTrue);
    expect(
      await controller.refreshWorkspaceFromDiskPreservingOpenTabs(),
      isTrue,
    );
    expect(
      controller.state.workspace!.diagnostics.any(
        (d) => d.code == 'workspace.scan.skipped',
      ),
      isFalse,
    );
    expect(
      controller.state.bufferForPath(p.join(root.path, 'topics/home.md'))!.text,
      '# Current readable content\n',
    );
    expect(await File(p.join(root.path, 'topics/other.md')).exists(), isTrue);
  });
  for (final phase in ['replacement', 'quarantine', 'final deletion']) {
    for (final change in [
      'edit',
      'inactive edit',
      'workspace replacement',
      'same-project reopening',
    ]) {
      test(
        'correction removal $phase rejects $change during verification',
        () async {
          final root = await responsiveness.syntheticProject();
          final path = p.join(root.path, 'topics/other.md');
          final tree = File(p.join(root.path, 'guide.tree'));
          if (phase != 'replacement') {
            await tree.writeAsString(
              '<instance-profile id="guide" start-page="home.md"><toc-element topic="home.md"/></instance-profile>',
            );
          }
          final before = await tree.readAsString();
          final gate = _RemovalVerificationGate(phase, path, tree.path, before);
          final harness = await _createControllerHarness(
            service: WorkspaceService(
              writersideTopicRemovalService: _GatedRemovalVerificationService(
                gate,
              ),
            ),
            fileMonitor: _ControlledFileMonitor(),
          );
          await harness.settingsController.setAutoSave(false);
          await harness.settingsController.setValidateOnEdit(false);
          final controller = harness.controller._notifier;
          await controller.openPath(root.path);
          await controller.openActiveFile(path);
          final buffer = controller.state.activeBuffer!;
          if (change == 'inactive edit') {
            await controller.openActiveFile(
              p.join(root.path, 'topics/home.md'),
            );
          }
          final analysis = await controller.analyzeWritersideTopicRemoval(
            topicPath: path,
            mode: phase == 'replacement'
                ? WritersideTopicRemovalMode.removeFromInstance
                : WritersideTopicRemovalMode.safeDeleteFile,
            treePath: phase == 'replacement' ? tree.path : null,
            nodePath: phase == 'replacement' ? [1] : null,
          );
          expect(analysis, isNotNull);
          gate.armed = true;
          final pending = controller.applyWritersideTopicRemoval(
            WritersideTopicRemovalRequest(
              analysis: analysis!,
              updateUsagesAutomatically: true,
            ),
          );
          await gate.started.future.timeout(const Duration(seconds: 10));
          if (change == 'edit' || change == 'inactive edit') {
            controller.updateDocumentText(
              buffer.id,
              '# Unsaved during verification\n',
            );
            expect(
              controller.state.documentBuffers
                  .singleWhere((b) => b.id == buffer.id)
                  .revision,
              greaterThan(buffer.revision),
            );
          } else {
            await controller.openPath(
              change == 'same-project reopening'
                  ? root.path
                  : 'test/fixtures/markdown/basic.md',
            );
          }
          gate.release.complete();
          final result = await pending;
          expect(result, isNull);
          expect(gate.unauthorizedMutations, isEmpty);
          expect(await File(path).readAsString(), '# Other\n');
          expect(await tree.readAsString(), before);
          expect(
            await root
                .list(recursive: true)
                .where((e) => e.path.contains('safe-delete'))
                .toList(),
            isEmpty,
          );
          if (change == 'edit' || change == 'inactive edit') {
            final live = controller.state.documentBuffers.singleWhere(
              (b) => b.id == buffer.id,
            );
            expect(live.text, '# Unsaved during verification\n');
            expect(live.isDirty, isTrue);
            expect(live.revision, greaterThan(buffer.revision));
          } else {
            expect(
              controller.state.workspace!.kind,
              change == 'same-project reopening'
                  ? WorkspaceKind.writersideModule
                  : WorkspaceKind.singleMarkdown,
            );
          }
        },
      );
    }
  }
  for (final phase in ['disk before refresh', 'preparation after disk scan']) {
    for (final inactive in [false, true]) {
      test(
        'correction deletion reconciliation preserves a newer accepted edit $phase inactive=$inactive',
        () async {
          final root = await responsiveness.syntheticProject();
          final path = p.join(root.path, 'topics/other.md');
          final service = _PostDeleteRefreshGateService(path, phase);
          final harness = await _createControllerHarness(
            service: service,
            fileMonitor: _ControlledFileMonitor(),
          );
          await harness.settingsController.setAutoSave(false);
          await harness.settingsController.setValidateOnEdit(false);
          final controller = harness.controller._notifier;
          await controller.openPath(root.path);
          await controller.openActiveFile(path);
          final buffer = controller.state.activeBuffer!;
          if (inactive) {
            await controller.openActiveFile(
              p.join(root.path, 'topics/home.md'),
            );
          }
          final analysis = await controller.analyzeWritersideTopicRemoval(
            topicPath: path,
            mode: WritersideTopicRemovalMode.safeDeleteFile,
          );
          service.armed = true;
          final pending = controller.applyWritersideTopicRemoval(
            WritersideTopicRemovalRequest(
              analysis: analysis!,
              updateUsagesAutomatically: true,
            ),
          );
          await service.started.future.timeout(const Duration(seconds: 10));
          expect(await File(path).exists(), isFalse);
          controller.updateDocumentText(
            buffer.id,
            '# Recover this newer content\n',
          );
          final edited = controller.state.documentBuffers.singleWhere(
            (b) => b.id == buffer.id,
          );
          service.release.complete();
          expect(await pending, isNotNull);
          expect(await File(path).exists(), isFalse);
          final live = controller.state.documentBuffers.singleWhere(
            (b) => b.id == buffer.id,
          );
          expect(live.text, edited.text);
          expect(live.revision, edited.revision);
          expect(live.editorState.selection, edited.editorState.selection);
          expect(
            live.editorState.undoState.undo,
            edited.editorState.undoState.undo,
          );
          expect(
            live.editorState.undoState.redo,
            edited.editorState.undoState.redo,
          );
          expect(live.editorState.mode, edited.editorState.mode);
          expect(live.lastSavedText, edited.lastSavedText);
          expect(live.isDirty, isTrue);
          expect(live.diskState, DocumentDiskState.deleted);
        },
      );
    }
  }
  for (final creating in [false, true]) {
    for (final automatic in [false, true]) {
      test(
        'correction initial ${creating ? "creation" : "open"} recovers model/read mismatch automatic=$automatic',
        () async {
          final root = await responsiveness.syntheticProject();
          final service = _InitialReadGateService();
          final harness = await _createControllerHarness(
            service: service,
            fileMonitor: _ControlledFileMonitor(),
          );
          await harness.settingsController.setAutoSave(false);
          await harness.settingsController.setValidateOnEdit(automatic);
          final controller = harness.controller._notifier;
          service.armed = true;
          final pending = creating
              ? controller.createWritersideProject(
                  WritersideProjectCreateRequest(
                    parentDirectoryPath: root.path,
                    directoryName: 'created',
                    projectName: 'Created',
                    instanceName: 'Guide',
                    topicTitle: 'Initial',
                  ),
                )
              : controller.openPath(root.path);
          await service.started.future.timeout(const Duration(seconds: 10));
          await File(
            service.path!,
          ).writeAsString('# Changed after model load\n');
          service.release.complete();
          await pending;
          expect(
            controller.state.activeBuffer!.text,
            '# Changed after model load\n',
          );
          await _waitForPublishedWorkspace(
            harness._container,
            (s) => s.preview?.title == 'Changed after model load',
          ).timeout(const Duration(seconds: 5));
          expect(
            controller.state.activeBuffer!.text,
            '# Changed after model load\n',
          );
          expect(service.preparations, 1);
          if (automatic || !creating) {
            expect(
              controller.state.workspace!.markdown!.source,
              '# Changed after model load\n',
            );
            expect(
              controller.state.workspace!.writersideModule!.topics
                  .singleWhere((t) => t.filePath == service.path)
                  .document
                  .source,
              '# Changed after model load\n',
            );
          } else {
            expect(
              controller.state.workspace!.markdown!.source,
              isNot('# Changed after model load\n'),
            );
            final outcome = await controller.validateActive();
            expect(outcome.published, isTrue);
            expect(
              controller.state.workspace!.markdown!.source,
              '# Changed after model load\n',
            );
          }
        },
      );
    }
  }

  for (final change in ['inactive edit', 'configuration write']) {
    test('correction limited preparation rejects superseded $change', () async {
      final root = await responsiveness.syntheticProject();
      final loader = _LimitCountingModule();
      final service = _GatedPreparationService(loader);
      final harness = await _createControllerHarness(
        service: service,
        fileMonitor: _ControlledFileMonitor(),
      );
      await harness.settingsController.setAutoSave(false);
      await harness.settingsController.setValidateOnEdit(false);
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      final home = controller.state.activeBuffer!;
      await controller.openActiveFile(p.join(root.path, 'topics/other.md'));
      service.pause();
      final pending = controller.validateActive();
      await service.started.future;
      if (change == 'inactive edit') {
        controller.updateDocumentText(
          home.id,
          '# New inactive readable input\n',
        );
      } else {
        final config = File(p.join(root.path, 'writerside.cfg'));
        await config.writeAsString('${await config.readAsString()}\n');
      }
      service.release();
      expect((await pending).status, ValidationStatus.stale);
      if (change == 'inactive edit') {
        expect(
          controller.state.documentBuffers
              .singleWhere((b) => b.id == home.id)
              .text,
          '# New inactive readable input\n',
        );
      }
      expect((await controller.validateActive()).published, isTrue);
      expect(
        controller.state.workspace!.writersideProject!.moduleDiscoveryComplete,
        isFalse,
      );
    });
  }

  test(
    'correction discovery refresh keeps the live selected instance through reconciliation',
    () async {
      final root = await responsiveness.syntheticProject();
      await File(p.join(root.path, 'writerside.cfg')).writeAsString(
        '<ihp name="Test"><topics dir="topics"/><instance src="guide.tree"/><instance src="second.tree"/></ihp>',
      );
      await File(p.join(root.path, 'second.tree')).writeAsString(
        '<instance-profile id="second" start-page="other.md"><toc-element topic="other.md"/></instance-profile>',
      );
      await File(p.join(root.path, 'topics/other.md')).writeAsString(
        '# Other\n\n<if instance="second">Second-only content</if>\n',
      );
      final harness = await _createControllerHarness(
        fileMonitor: _ControlledFileMonitor(),
      );
      await harness.settingsController.setAutoSave(false);
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      expect(
        await controller.selectWritersideContext(
          moduleId:
              controller.state.workspace!.writersideProject!.activeModuleId!,
          instanceId: 'second',
        ),
        isTrue,
      );
      await File(
        p.join(root.path, 'topics/added.md'),
      ).writeAsString('# Added\n');
      expect(
        await controller.refreshWorkspaceFromDiskPreservingOpenTabs(),
        isTrue,
      );
      expect(
        controller.state.workspace!.writersideProject!.activeInstanceId,
        'second',
      );
      expect(
        controller
            .state
            .workspace!
            .writersideProject!
            .activeInstance!
            .topicFileSet,
        {'other.md'},
      );
      expect(
        controller.state.preview!.blocks.map((b) => b.text).join('\n'),
        contains('Second-only content'),
      );
    },
  );
  for (final limit in [4, 2]) {
    test(
      'correction incomplete tree traversal publishes readable edited content and settles limit=$limit',
      () async {
        final root = await responsiveness.syntheticProject();
        // The topic scan sees both readable topics, but the enclosing project
        // discovery is capped. This exercises incomplete(), not maxParsedDocuments.
        final service = _LimitedDiscoveryService()..loader.limit = limit;
        final harness = await _createControllerHarness(
          service: service,
          fileMonitor: _ControlledFileMonitor(),
        );
        await harness.settingsController.setAutoSave(false);
        await harness.settingsController.setValidateOnEdit(false);
        final controller = harness.controller._notifier;
        await controller.openPath(root.path);
        expect(
          controller
              .state
              .workspace!
              .writersideProject!
              .moduleDiscoveryComplete,
          isFalse,
        );
        expect(
          controller.state.workspace!.writersideModule!.topics,
          isNotEmpty,
        );
        controller.updateActiveText('# Readable current edit\n');
        final outcome = await controller.validateActive();
        expect(outcome.published, isTrue);
        expect(controller.state.preview!.title, 'Readable current edit');
        expect(
          controller.state.workspace!.markdown!.source,
          '# Readable current edit\n',
        );
        expect(
          controller.state.workspace!.diagnostics.any(
            (d) => d.code == 'workspace.scan.skipped',
          ),
          isTrue,
        );
        final loads = service.loader.loads;
        await controller.openActiveFile(p.join(root.path, 'topics/other.md'));
        await controller.openActiveFile(p.join(root.path, 'topics/home.md'));
        expect(
          controller.state.activeBuffer!.text,
          '# Readable current edit\n',
        );
        expect(controller.state.preview!.title, 'Readable current edit');
        await Future<void>.delayed(const Duration(milliseconds: 700));
        expect(service.loader.loads, loads + 1);
        expect(
          await controller.analyzeWritersideTopicRemoval(
            topicPath: p.join(root.path, 'topics/other.md'),
            mode: WritersideTopicRemovalMode.safeDeleteFile,
          ),
          isNull,
        );
        service.complete = true;
        expect((await controller.validateActive()).published, isTrue);
        expect(
          controller
              .state
              .workspace!
              .writersideProject!
              .moduleDiscoveryComplete,
          isTrue,
        );
        expect(
          controller.state.workspace!.writersideProject!.diagnostics.any(
            (d) => d.code == 'workspace.scan.skipped',
          ),
          isFalse,
        );
        expect(
          await controller.refreshWorkspaceFromDiskPreservingOpenTabs(),
          isTrue,
        );
        expect(
          controller.state.workspace!.diagnostics.any(
            (d) => d.code == 'workspace.scan.skipped',
          ),
          isFalse,
        );
      },
    );
  }
}

class _RemovalVerificationGate {
  _RemovalVerificationGate(this.phase, this.topic, this.tree, this.treeBefore);
  final String phase;
  final String topic;
  final String tree;
  final String treeBefore;
  final unauthorizedMutations = <String>[];
  bool armed = false;
  final started = Completer<void>();
  final release = Completer<void>();
}

class _GatedRemovalVerificationService extends WritersideTopicRemovalService {
  _GatedRemovalVerificationService(this.gate);
  final _RemovalVerificationGate gate;
  @override
  Future<WritersideTopicRemovalResult> apply(
    WritersideTopicRemovalRequest request, {
    WritersideProject? project,
    void Function(Iterable<String>)? validateBeforeCommit,
  }) => super.apply(
    request,
    project: _VerificationProject(project!, gate),
    validateBeforeCommit: (paths) {
      if (gate.phase != 'final deletion' &&
          gate.release.isCompleted &&
          (!File(gate.topic).existsSync() ||
              File(gate.tree).readAsStringSync() != gate.treeBefore)) {
        gate.unauthorizedMutations.add('changed disk before later live check');
      }
      validateBeforeCommit?.call(paths);
    },
  );
}

class _VerificationProject extends WritersideProject {
  _VerificationProject(WritersideProject project, this.gate)
    : super(
        rootPath: project.rootPath,
        modules: project.modules,
        activeModuleId: project.activeModuleId,
        activeInstanceId: project.activeInstanceId,
        index: project.index,
        diagnostics: project.diagnostics,
        moduleDiscoveryComplete: project.moduleDiscoveryComplete,
        moduleDiscoveryDiagnostics: project.moduleDiscoveryDiagnostics,
        inputSnapshot: project.inputSnapshot,
      );
  final _RemovalVerificationGate gate;
  int checks = 0;
  @override
  Future<bool> inputsMatchDisk({
    bool requireDiskSources = false,
    Set<String> ignoredPaths = const {},
  }) async {
    checks++;
    if (gate.phase != 'final deletion' &&
        gate.release.isCompleted &&
        (!await File(gate.topic).exists() ||
            await File(gate.tree).readAsString() != gate.treeBefore)) {
      gate.unauthorizedMutations.add('changed disk at verification $checks');
    }
    final result = await super.inputsMatchDisk(
      requireDiskSources: requireDiskSources,
      ignoredPaths: ignoredPaths,
    );
    final shouldGate = switch (gate.phase) {
      'replacement' => checks == 3,
      'quarantine' => checks == 4,
      'final deletion' => ignoredPaths.any((p) => p.endsWith('other.md')),
      _ => false,
    };
    if (gate.armed && shouldGate) {
      gate.armed = false;
      gate.started.complete();
      await gate.release.future;
    }
    return result;
  }
}

class _PostDeleteRefreshGateService extends WorkspaceService {
  _PostDeleteRefreshGateService(this.target, this.phase);
  final String phase;
  final String target;
  bool armed = false;
  final started = Completer<void>();
  final release = Completer<void>();
  @override
  Future<Workspace> openPath(String path) async {
    if (phase == 'disk before refresh' &&
        armed &&
        !await File(target).exists()) {
      armed = false;
      started.complete();
      await release.future;
    }
    return super.openPath(path);
  }

  @override
  Future<Workspace> prepareDocument(
    Workspace workspace,
    DocumentBuffer buffer,
    Map<String, String> sources,
  ) async {
    final result = await super.prepareDocument(workspace, buffer, sources);
    if (phase == 'preparation after disk scan' &&
        armed &&
        !await File(target).exists()) {
      armed = false;
      started.complete();
      await release.future;
    }
    return result;
  }
}

class _RestoreReadGateService extends WorkspaceService {
  _RestoreReadGateService(this.paths, {required this.failFirst});
  final List<String> paths;
  final bool failFirst;
  final started = Completer<void>();
  final gates = <String, Completer<void>>{};
  final finished = <String, Completer<void>>{};
  bool armed = false;
  bool released = false;
  int pending = 0;
  int maximumPending = 0;

  @override
  Future<Workspace> openPath(String path) async {
    final workspace = await super.openPath(path);
    armed = true;
    return workspace;
  }

  @override
  Future<bool> pathExists(String path) => armed && paths.contains(path)
      ? Future.value(true)
      : super.pathExists(path);

  @override
  Future<WorkspaceFileLoad> loadTextWithSnapshot(
    String path, {
    int? maximumBytes,
  }) async {
    if (!armed || !paths.contains(path)) {
      return super.loadTextWithSnapshot(path, maximumBytes: maximumBytes);
    }
    pending++;
    if (pending > maximumPending) maximumPending = pending;
    final gate = gates.putIfAbsent(path, Completer<void>.new);
    final done = finished.putIfAbsent(path, Completer<void>.new);
    if (!started.isCompleted) started.complete();
    try {
      if (!released) await gate.future;
      if (failFirst && path == paths.first) {
        throw StateError('injected restore read failure');
      }
      return await super.loadTextWithSnapshot(path, maximumBytes: maximumBytes);
    } finally {
      pending--;
      if (!done.isCompleted) done.complete();
    }
  }

  void release(String path) => gates[path]!.complete();
  void releaseAll() {
    released = true;
    for (final gate in gates.values) {
      if (!gate.isCompleted) gate.complete();
    }
  }
}

class _RestoreOpenGateService extends WorkspaceService {
  final started = Completer<void>();
  final release = Completer<void>();

  @override
  Future<Workspace> openPath(String path) async {
    started.complete();
    await release.future;
    return super.openPath(path);
  }
}

class _RenameSnapshotGate extends WorkspaceService {
  String? target;
  final started = Completer<void>();
  final release = Completer<void>();

  @override
  Future<WorkspaceFileSnapshot> fileSnapshot(String path) async {
    if (path == target) {
      target = null;
      started.complete();
      await release.future;
    }
    return super.fileSnapshot(path);
  }
}

class _InitialReadGateService extends WorkspaceService {
  bool armed = false;
  String? path;
  int preparations = 0;
  final started = Completer<void>();
  final release = Completer<void>();
  @override
  Future<WorkspaceFileLoad> loadTextWithSnapshot(
    String path, {
    int? maximumBytes,
  }) async {
    if (armed) {
      armed = false;
      this.path = path;
      started.complete();
      await release.future;
    }
    return super.loadTextWithSnapshot(path, maximumBytes: maximumBytes);
  }

  @override
  Future<Workspace> prepareDocument(
    Workspace workspace,
    DocumentBuffer buffer,
    Map<String, String> sources,
  ) {
    preparations++;
    return super.prepareDocument(workspace, buffer, sources);
  }
}

class _LimitedDiscoveryService extends WorkspaceService {
  final loader = _LimitCountingModule();
  bool get complete => loader.complete;
  set complete(bool value) => loader.complete = value;
  WorkspaceService get delegate => WorkspaceService(
    scanOptions: WorkspaceScanOptions(maxTreeEntries: complete ? 10000 : 4),
    writersideService: loader,
  );
  @override
  Future<Workspace> openPath(String path) => delegate.openPath(path);
  @override
  Future<Workspace> prepareDocument(
    Workspace workspace,
    DocumentBuffer buffer,
    Map<String, String> sources,
  ) async {
    final prepared = await delegate.prepareDocument(workspace, buffer, sources);
    return prepared;
  }

  @override
  Future<WritersideTopicRemovalAnalysis> analyzeWritersideTopicRemoval(
    Workspace workspace, {
    required String topicPath,
    required WritersideTopicRemovalMode mode,
    String? treePath,
    List<int>? nodePath,
  }) => delegate.analyzeWritersideTopicRemoval(
    workspace,
    topicPath: topicPath,
    mode: mode,
    treePath: treePath,
    nodePath: nodePath,
  );
}

class _LimitCountingModule extends responsiveness.CountingModule {
  bool complete = false;
  int limit = 4;
  @override
  WorkspaceScanOptions get scanOptions =>
      WorkspaceScanOptions(maxTreeEntries: complete ? 10000 : limit);
}

class _ResourceLimitCountingModule extends responsiveness.CountingModule {
  int limit = 8;
  @override
  WorkspaceScanOptions get scanOptions =>
      WorkspaceScanOptions(maxTreeEntries: limit);
}

class _RemovalNavigationWorkspaceService extends WorkspaceService {
  _RemovalNavigationWorkspaceService(
    responsiveness.CountingModule loader,
    _RemovalVerificationGate gate,
  ) : super(
        writersideService: loader,
        writersideTopicRemovalService: _GatedRemovalVerificationService(gate),
      );
  int preparations = 0;
  @override
  Future<Workspace> prepareDocument(
    Workspace workspace,
    DocumentBuffer buffer,
    Map<String, String> sources,
  ) {
    preparations++;
    return super.prepareDocument(workspace, buffer, sources);
  }
}

void _registerReferenceMoveTests() {
  test(
    'reviewed Markdown move preserves outside audio without modifying it',
    () async {
      final fixture = await Directory.systemTemp.createTemp('move-audio-refs-');
      addTearDown(() => fixture.delete(recursive: true));
      final root = await Directory(p.join(fixture.path, 'workspace')).create();
      final destination = await Directory(
        p.join(root.path, 'section', 'deep'),
      ).create(recursive: true);
      final recording = await File(
        p.join(fixture.path, 'outside clip.wav'),
      ).writeAsBytes([7, 8, 9]);
      final transcript = await File(
        p.join(root.path, 'words.md'),
      ).writeAsString('Read me');
      final source = await File(p.join(root.path, 'audio.md')).writeAsString(
        '<audio controls src="../outside&#32;clip.wav?start=1&amp;end=2#clip">'
        '<a href="words.md#notes">Transcript</a></audio>\n',
      );
      final moved = File(p.join(destination.path, 'audio.md'));
      final harness = await _createControllerHarness(
        localHistoryStore: FileLocalHistoryStore(
          rootDirectory: () async =>
              Directory(p.join(fixture.path, '.history')),
        ),
      );
      await harness.settingsController.setAutoSave(false);
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      await controller.openActiveFile(source.path);
      final opening = controller.state.activeBuffer!.opening;
      final plan = (await controller.prepareMarkdownMove(
        source.path,
        moved.path,
      ))!;
      const expected =
          '<audio controls src="../../../outside%20clip.wav?start=1&amp;end=2#clip">'
          '<a href="../../words.md#notes">Transcript</a></audio>\n';
      expect(plan.files.single.path, source.path);
      expect(plan.files.single.result, expected);
      expect(plan.snapshots.containsKey(recording.path), isFalse);
      expect(
        await controller.moveWorkspaceEntity(
          source.path,
          destination.path,
          reviewedPlan: plan,
        ),
        isTrue,
      );
      expect(await source.exists(), isFalse);
      expect(await moved.readAsString(), expected);
      expect(controller.state.activeBuffer!.opening, same(opening));
      expect(controller.state.activeText, expected);
      expect(await recording.readAsBytes(), [7, 8, 9]);
      expect(await transcript.readAsString(), 'Read me');
    },
  );

  test(
    'ordinary local rename refuses unreviewed links and dirty buffers and preserves tab identity after reviewed application',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'busymark-reviewed-rename-',
      );
      addTearDown(() => root.delete(recursive: true));
      final source = File(p.join(root.path, 'source.md')),
          target = File(p.join(root.path, 'target.md'));
      await source.writeAsString('[target](target.md)');
      await target.writeAsString('# Target');
      final harness = await _createControllerHarness(
        localHistoryStore: FileLocalHistoryStore(
          rootDirectory: () async => Directory(p.join(root.path, '.history')),
        ),
      );
      await harness.settingsController.setAutoSave(false);
      final controller = harness.controller._notifier;
      await controller.openPath(root.path);
      await controller.openActiveFile(target.path);
      final id = controller.state.activeBuffer!.id;
      expect(
        await controller.renameWorkspaceEntity(target.path, 'renamed.md'),
        isFalse,
      );
      expect(await source.readAsString(), '[target](target.md)');
      controller.updateActiveText('# Dirty');
      await expectLater(
        controller.prepareMarkdownMove(
          target.path,
          p.join(root.path, 'renamed.md'),
        ),
        throwsA(anything),
      );
      expect(await controller.saveActive(), isTrue);
      final plan = await controller.prepareMarkdownMove(
        target.path,
        p.join(root.path, 'renamed.md'),
      );
      expect(
        await controller
            .renameWorkspaceEntity(
              target.path,
              'renamed.md',
              reviewedPlan: plan,
            )
            .timeout(const Duration(seconds: 10)),
        isTrue,
      );
      expect(controller.state.activeBuffer!.id, id);
      expect(controller.state.activeBuffer!.text, '# Dirty');
      expect(await source.readAsString(), '[target](renamed.md)');
    },
  );
}
