import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:crypto/crypto.dart';

import 'package:busymark/src/app/localization.dart';
import '../app/app_settings.dart';
import '../core/diagnostic.dart';
import '../editor/source/source_editor.dart';
import '../text/source_search.dart';
import '../editor/source_language.dart';
import '../editor/wysiwyg/wysiwyg_block_widgets.dart';
import '../editor/wysiwyg/wysiwyg_editor.dart';
import '../markup/busymark_document.dart';
import '../markup/markdown_model.dart';
import '../markdown/markdown_parser.dart';
import '../workspace/workspace_controller.dart';
import '../document/document_buffer.dart';
import '../document/workspace_model.dart';
import '../spellcheck/markdown_spelling_projection.dart';
import '../spellcheck/spelling_catalog.dart';
import '../spellcheck/spelling_coordinator.dart';
import '../spellcheck/spelling_dictionary_downloader.dart';
import '../preferences/spelling_language.dart';
import '../spellcheck/spelling_projection.dart';
import '../spellcheck/spelling_replacement.dart';
import '../spellcheck/spelling_session_controller.dart';
import '../spellcheck/spelling_word_store.dart';
import '../spellcheck/spelling_worker.dart';
import '../spellcheck/wysiwyg_spelling_projection.dart';

const spellingReleaseSmokeArgument = '--spelling-release-smoke=';

String? spellingReleaseSmokeReportPath(
  Iterable<String> arguments, {
  Map<String, String>? environment,
}) {
  if ((environment ?? Platform.environment)['BUSYMARK_RELEASE_SMOKE'] != '1') {
    return null;
  }
  for (final argument in arguments) {
    if (!argument.startsWith(spellingReleaseSmokeArgument)) continue;
    final path = argument.substring(spellingReleaseSmokeArgument.length);
    return path.trim().isEmpty ? null : path;
  }
  return null;
}

/// Exercises spelling through the installed executable, editor widgets, and
/// bundle.
///
/// This deliberately resolves no host dictionary path. It covers the bundled
/// native asset, real dictionary, Source and WYSIWYG transaction paths,
/// workspace undo/redo, and the normal personal-word storage path.
Future<int> runSpellingReleaseSmoke(String reportPath) async {
  final reportFile = File(p.normalize(p.absolute(reportPath)));
  await reportFile.parent.create(recursive: true);
  SpellingWorker? worker;
  final checks = <String, Object?>{};
  try {
    final bundledRoot = const SpellingResourceLocator().locate();
    if (bundledRoot == null) {
      throw StateError('Installed spelling resources were not found.');
    }
    checks['resourceRoot'] = bundledRoot;
    await _verifyInstalledSpellingInventory(bundledRoot);
    checks['resourceChecksumInventory'] = true;
    final nativeNoticeRoot = Directory(
      p.normalize(
        p.join(bundledRoot, '..', '..', 'licenses', 'busymark-spellcheck'),
      ),
    );
    for (final relative in [
      'Apache-2.0.txt',
      'DEPENDENCIES.md',
      p.join('hunspell', 'COPYING'),
      p.join('hunspell', 'COPYING.LESSER'),
      p.join('hunspell', 'COPYING.MPL'),
      p.join('hunspell', 'license.hunspell'),
      p.join('hunspell', 'license.myspell'),
    ]) {
      if (!await File(p.join(nativeNoticeRoot.path, relative)).exists()) {
        throw StateError(
          'Installed native dependency notice is missing: $relative',
        );
      }
    }
    checks['nativeDependencyNotices'] = true;
    final catalog = await SpellingDictionaryCatalog.load(
      bundledRoot: bundledRoot,
      verifyChecksums: true,
    );
    checks['availableDictionaryCount'] = catalog.availableEntries.length;
    final bundledPairs = await Directory(bundledRoot)
        .list(recursive: true)
        .where(
          (entity) =>
              entity is File &&
              (entity.path.endsWith('.aff') || entity.path.endsWith('.dic')),
        )
        .length;
    checks['bundledDictionaryFileCount'] = bundledPairs;
    if (bundledPairs != 0) {
      throw StateError('The installed package contains language pairs.');
    }
    final englishResource = catalog.availableById('en-US');
    if (englishResource == null) {
      throw StateError('The en-US resource is absent from the catalog.');
    }
    final support = await getApplicationSupportDirectory();
    final dictionaryRoot = resolveSpellingDictionaryStorageRoot(
      applicationSupportRoot: support.path,
    );
    final downloadedRoot = p.join(dictionaryRoot, 'downloaded');
    worker = await SpellingWorker.start();
    var installedDuringRun = false;
    var installedCatalog = await SpellingDictionaryCatalog.load(
      bundledRoot: bundledRoot,
      downloadedRoot: downloadedRoot,
    );
    if (installedCatalog.installedById('en-US') == null) {
      await const SpellingDictionaryDownloader().install(
        resource: englishResource,
        downloadedRoot: downloadedRoot,
        validateNativePair: (aff, dic, probe) => worker!.validateDictionary(
          affPath: aff,
          dicPath: dic,
          knownValidProbe: probe,
        ),
        cancellation: SpellingDictionaryDownloadCancellation(),
        onProgress: (_, _) {},
      );
      installedDuringRun = true;
      installedCatalog = await SpellingDictionaryCatalog.load(
        bundledRoot: bundledRoot,
        downloadedRoot: downloadedRoot,
      );
    }
    final english = installedCatalog.installedById('en-US');
    if (english == null) {
      throw StateError('The installed en-US dictionary is unavailable.');
    }
    checks['dictionaryInstalledDuringRun'] = installedDuringRun;
    checks['installedDictionaryCount'] = installedCatalog.installations.length;
    if (installedCatalog.installations.length != 1) {
      throw StateError('The smoke profile did not contain exactly one pair.');
    }

    final session = SpellingSessionController(
      bundledRoot: bundledRoot,
      applicationSupportRoot: support.path,
      dictionaryStorageRoot: dictionaryRoot,
    );
    try {
      final settings = AppSettings.defaults().copyWith(
        automaticSpelling: true,
        defaultSpellingLanguage: null,
      );
      final unresolved = DocumentBuffer.untitled(
        id: 'release-language-transition',
        name: 'release-language-transition.md',
        text: 'helo',
      );
      final richDocument = const MarkdownParser()
          .parse(
            filePath: unresolved.id,
            source: unresolved.text,
            mode: MarkdownMode.commonMark,
            validateLocalReferences: false,
          )
          .busyDocument;
      SpellingSessionInput input(
        DocumentBuffer buffer, {
        BusyDocument? document,
      }) => SpellingSessionInput(
        buffer: buffer,
        workspace: null,
        settings: settings,
        documentKind: DocumentKind.markdown,
        markdownMode: MarkdownMode.commonMark,
        richDocument: document,
      );
      session.update(input(unresolved));
      await _waitForSpellingState(
        session,
        (state) => state.status == SpellingPresentationStatus.languageRequired,
      );
      final selected = unresolved.copyWith(
        editorState: unresolved.editorState.copyWith(
          spellingLanguage: const SpellingLanguageOverride.selected('en-US'),
        ),
      );
      session.update(input(selected, document: richDocument));
      await _waitForSpellingState(session, (state) {
        return state.status != SpellingPresentationStatus.languageRequired &&
            state.status != SpellingPresentationStatus.checking;
      });
      final richOccurrence = session.misspellings.singleOrNull;
      final richAnnotation = session.annotations.singleOrNull;
      if (session.state.status != SpellingPresentationStatus.ready ||
          !session.state.complete ||
          richOccurrence?.word != 'helo' ||
          richAnnotation == null) {
        throw StateError(
          'Installed dictionary session transition failed: '
          '${session.state.status}, complete=${session.state.complete}, '
          'message=${session.state.message}, '
          'misspellings=${session.misspellings.length}, '
          'annotations=${session.annotations.length}.',
        );
      }
      checks['sessionLanguageTransition'] = true;

      final richTarget = richAnnotation.target;
      if (richTarget is! SpellingRichBlockTarget) {
        throw StateError(
          'The real rich session produced ${richTarget.runtimeType}.',
        );
      }
      final richKey = GlobalKey<BusyMarkWysiwygEditorState>();
      await _mountSmokeEditor(
        BusyMarkWysiwygEditor(
          key: richKey,
          document: richDocument,
          documentId: selected.id,
          contentRevision: selected.revision,
          spellingAnnotations: [richAnnotation],
          onDocumentChanged: (_) {},
          onSourceChanged: (_, _) {},
        ),
      );
      final mountedRichBlock = _mountedWidgets<BusyMarkWysiwygBlockField>()
          .singleWhere((field) => field.block.id == richTarget.blockId);
      if (richTarget.documentGeneration !=
              richKey.currentState?.spellingDocumentGeneration ||
          mountedRichBlock.spellingRanges.length != 1 ||
          mountedRichBlock.spellingRanges.single !=
              const TextRange(start: 0, end: 4) ||
          !_hasMountedSpellingPainter('_SpellingUnderlinePainter')) {
        throw StateError(
          'The real rich annotation did not mount its underline: '
          'target=${richTarget.blockId}/${richTarget.documentGeneration}, '
          'mounted=${mountedRichBlock.block.id}/'
          '${richKey.currentState?.spellingDocumentGeneration}, '
          'ranges=${mountedRichBlock.spellingRanges}.',
        );
      }
      checks['realRichUnderline'] = true;
      await _unmountSmokeEditor();

      session.update(input(selected));
      await _waitForSpellingState(session, (state) {
        return state.status == SpellingPresentationStatus.ready &&
            session.annotations.singleOrNull?.target is SpellingSourceTarget;
      });
      final sourceOccurrence = session.misspellings.singleOrNull;
      final sourceAnnotation = session.annotations.singleOrNull;
      if (session.state.status != SpellingPresentationStatus.ready ||
          !session.state.complete ||
          sourceOccurrence?.word != 'helo' ||
          sourceAnnotation == null ||
          sourceAnnotation.target is! SpellingSourceTarget ||
          sourceAnnotation.start != 0 ||
          sourceAnnotation.end != 4) {
        throw StateError(
          'The real Source session did not publish the expected annotation.',
        );
      }
      await _mountSmokeEditor(
        BusyMarkSourceEditor(
          text: selected.text,
          language: SourceSyntaxLanguage.markdown,
          filePath: null,
          documentId: selected.id,
          diagnostics: const <Diagnostic>[],
          editorFontSize: 14,
          wordWrap: true,
          searchActive: false,
          searchOptions: const SourceSearchOptions(),
          onChanged: (_, _) {},
          onOpenSearch: () {},
          onCloseSearch: () {},
          editRevision: selected.revision,
          spellingAnnotations: [sourceAnnotation],
        ),
      );
      if (!_hasMountedSpellingPainter('_SourceTextPainter')) {
        throw StateError(
          'The real Source annotation did not mount its underline overlay.',
        );
      }
      checks['realSourceUnderline'] = true;
      await _unmountSmokeEditor();

      final quotedFence = selected.copyWith(
        text: '''> ```java
> zzzzquotedcode
> ```

helo
''',
        revision: selected.revision + 1,
      );
      session.update(input(quotedFence));
      await _waitForSpellingState(session, (state) {
        return state.status == SpellingPresentationStatus.ready &&
            state.complete &&
            session.misspellings.any(
              (occurrence) =>
                  occurrence.run.snapshot.contentRevision ==
                  quotedFence.revision,
            );
      });
      final quotedWords = session.misspellings
          .map((occurrence) => occurrence.word)
          .toList(growable: false);
      if (quotedWords.length != 1 || quotedWords.single != 'helo') {
        throw StateError(
          'Quoted fenced code leaked into real spelling prose: $quotedWords.',
        );
      }
      checks['quotedFencedCodeExcluded'] = true;
    } finally {
      session.dispose();
    }

    const source = 'This is helo.\n';
    final container = ProviderContainer();
    final workspace = container.read(workspaceControllerProvider.notifier);
    await workspace.createMarkdownFile();
    workspace.updateActiveText(source);
    var buffer = container.read(workspaceControllerProvider).activeBuffer!;
    final snapshot = SpellingSnapshotIdentity(
      bufferId: buffer.id,
      contentRevision: buffer.revision,
      documentKind: DocumentKind.markdown,
      contextGeneration: 1,
    );
    final projection = const MarkdownSpellingProjector().project(
      filePath: buffer.id,
      source: source,
      mode: MarkdownMode.gfm,
      languageId: 'en-US',
      snapshot: snapshot,
    );
    final context = SpellingEngineContext(
      languageId: english.id,
      affPath: english.affPath,
      dicPath: english.dicPath,
      baseFingerprint: english.fingerprint,
      installation: english,
      personalRevision: 0,
      projectIdentity: null,
      projectRevision: 0,
      customWords: const [],
    );
    final checked = await worker.check(context: context, runs: projection.runs);
    final occurrence = checked.occurrences.singleWhere(
      (candidate) =>
          candidate.word == 'helo' &&
          candidate.outcome == SpellingCheckOutcome.rejected,
    );
    final suggestions = await worker.suggestions(
      context: context,
      word: occurrence.word,
    );
    if (!suggestions.contains('hello')) {
      throw StateError('The installed dictionary did not suggest hello.');
    }
    checks['rejectedWord'] = occurrence.word;
    checks['suggestion'] = 'hello';

    final preparedSource = await prepareSpellingCorrection(
      occurrence: occurrence,
      suggestion: 'hello',
      source: source,
    );
    final corrected = preparedSource.replacementSource!;
    if (corrected != 'This is hello.\n') {
      throw StateError('The exact source correction changed unexpected text.');
    }
    final sourceKey = GlobalKey<BusyMarkSourceEditorState>();
    await _mountSmokeEditor(
      BusyMarkSourceEditor(
        key: sourceKey,
        text: source,
        language: SourceSyntaxLanguage.markdown,
        filePath: null,
        documentId: buffer.id,
        diagnostics: const <Diagnostic>[],
        editorFontSize: 14,
        wordWrap: true,
        searchActive: false,
        searchOptions: const SourceSearchOptions(),
        onChanged: (_, _) {},
        onTransactionalChanged:
            (text, sourceFilePath, previousSelection, selection, undoGroup) =>
                workspace.updateActiveSourceText(
                  text,
                  sourceFilePath: sourceFilePath,
                  previousSelection: previousSelection,
                  selection: selection,
                  undoGroup: undoGroup,
                ),
        onOpenSearch: () {},
        onCloseSearch: () {},
        editRevision: buffer.revision,
        initialSelection: const TextSelection(baseOffset: 8, extentOffset: 12),
        spellingAnnotations: [_annotationFor(occurrence)],
      ),
    );
    if (sourceKey.currentState?.applyPreparedSpellingCorrection(
          occurrence: occurrence,
          plan: preparedSource.plan,
          expectedSource: source,
          replacementSource: corrected,
        ) !=
        true) {
      throw StateError('The installed Source editor rejected the correction.');
    }
    await _settleSmokeFrames();
    buffer = container.read(workspaceControllerProvider).activeBuffer!;
    if (buffer.text != corrected ||
        buffer.editorState.selection !=
            const TextSelection.collapsed(offset: 13)) {
      throw StateError('The Source editor did not publish its transaction.');
    }
    if (!workspace.undoActiveBuffer() ||
        container.read(workspaceControllerProvider).activeBuffer?.text !=
            source ||
        container
                .read(workspaceControllerProvider)
                .activeBuffer
                ?.editorState
                .selection !=
            const TextSelection(baseOffset: 8, extentOffset: 12) ||
        !workspace.redoActiveBuffer() ||
        container.read(workspaceControllerProvider).activeBuffer?.text !=
            corrected ||
        container
                .read(workspaceControllerProvider)
                .activeBuffer
                ?.editorState
                .selection !=
            const TextSelection.collapsed(offset: 13)) {
      throw StateError(
        'Workspace undo/redo did not retain the Source correction selection.',
      );
    }
    checks['correctedSource'] = corrected;
    checks['sourceEditorTransaction'] = true;
    checks['workspaceHistoryRoundTrip'] = true;

    await _exerciseRichEditor(
      container: container,
      workspace: workspace,
      worker: worker,
      context: context,
      source: '**helo**\n',
      expected: '**hello**\n',
      expectedTarget: SpellingRichBlockTarget,
    );
    checks['formattedRichEditorTransaction'] = true;
    await _exerciseRichEditor(
      container: container,
      workspace: workspace,
      worker: worker,
      context: context,
      source: '| Heading |\n| --- |\n| helo |\n',
      expected: '| Heading |\n| --- |\n| hello |\n',
      expectedTarget: SpellingRichTableCellTarget,
    );
    checks['tableCellEditorTransaction'] = true;

    final personalFile = p.join(support.path, 'spelling', 'personal.json');
    final store = SpellingWordStore(filePath: personalFile);
    final before = await store.read();
    final hadPersistedWord = before
        .wordsFor('en-US')
        .contains('BusyMarkReleaseTerm');
    await store.addWord('en-US', 'BusyMarkReleaseTerm');
    final restarted = await SpellingWordStore(filePath: personalFile).read();
    if (!restarted.wordsFor('en-US').contains('BusyMarkReleaseTerm')) {
      throw StateError('The personal word did not survive store restart.');
    }
    checks['personalWordPersisted'] = true;
    checks['personalWordPresentBeforeRun'] = hadPersistedWord;

    await _unmountSmokeEditor();
    container.dispose();

    await _writeReport(reportFile, {'ok': true, 'checks': checks});
    return 0;
  } on Object catch (error, stackTrace) {
    await _writeReport(reportFile, {
      'ok': false,
      'checks': checks,
      'error': error.toString(),
      'stackTrace': stackTrace.toString(),
    });
    return 1;
  } finally {
    await worker?.close();
  }
}

Future<void> _verifyInstalledSpellingInventory(String root) async {
  final inventory = File(p.join(root, 'CHECKSUMS.sha256'));
  if (!await inventory.exists()) {
    throw StateError('Installed spelling checksum inventory is missing.');
  }
  for (final line in await inventory.readAsLines()) {
    if (line.trim().isEmpty) continue;
    final match = RegExp(r'^([0-9a-f]{64})  (.+)$').firstMatch(line);
    if (match == null) {
      throw StateError('Installed spelling checksum inventory is malformed.');
    }
    final file = File(p.join(root, match.group(2)!));
    if (!await file.exists() ||
        (await sha256.bind(file.openRead()).first).toString() !=
            match.group(1)) {
      throw StateError(
        'Installed spelling resource failed checksum: ${match.group(2)}',
      );
    }
  }
}

Future<void> _waitForSpellingState(
  SpellingSessionController controller,
  bool Function(SpellingPresentationState state) condition,
) async {
  final elapsed = Stopwatch()..start();
  while (!condition(controller.state)) {
    if (elapsed.elapsed > const Duration(seconds: 15)) {
      throw TimeoutException(
        'Spelling session did not settle: ${controller.state.status}, '
        'message=${controller.state.message}.',
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 25));
  }
}

Future<void> _exerciseRichEditor({
  required ProviderContainer container,
  required WorkspaceController workspace,
  required SpellingWorker worker,
  required SpellingEngineContext context,
  required String source,
  required String expected,
  required Type expectedTarget,
}) async {
  workspace.updateActiveText(source);
  final buffer = container.read(workspaceControllerProvider).activeBuffer!;
  final document = const MarkdownParser()
      .parse(
        filePath: buffer.id,
        source: source,
        mode: MarkdownMode.commonMark,
        validateLocalReferences: false,
      )
      .busyDocument;
  final snapshot = SpellingSnapshotIdentity(
    bufferId: buffer.id,
    contentRevision: buffer.revision,
    documentKind: DocumentKind.markdown,
    contextGeneration: 1,
  );
  final projection = const WysiwygSpellingProjector().project(
    document: document,
    languageId: context.languageId,
    snapshot: snapshot,
    documentGeneration: 0,
  );
  if (!projection.complete) {
    throw StateError(projection.message ?? 'Rich projection was incomplete.');
  }
  final checked = await worker.check(context: context, runs: projection.runs);
  final occurrence = checked.occurrences.singleWhere(
    (candidate) =>
        candidate.word == 'helo' &&
        candidate.run.target.runtimeType == expectedTarget,
  );
  final key = GlobalKey<BusyMarkWysiwygEditorState>();
  var publishedDocument = document;
  await _mountSmokeEditor(
    BusyMarkWysiwygEditor(
      key: key,
      document: document,
      documentId: buffer.id,
      contentRevision: buffer.revision,
      spellingAnnotations: [_annotationFor(occurrence)],
      onDocumentChanged: (value) => publishedDocument = value,
      onSourceChanged: (_, _) {},
      onSpellingSourceChanged: (_, value, before, after) =>
          workspace.updateActiveWysiwygText(
            value,
            document: publishedDocument,
            previousWysiwygState: before,
            wysiwygState: after,
          ),
    ),
  );
  final field = key.currentState?.spellingFieldSnapshot(occurrence);
  if (field == null) {
    throw StateError('The installed rich editor did not expose its field.');
  }
  final prepared = await prepareSpellingCorrection(
    occurrence: occurrence,
    suggestion: 'hello',
    field: field,
  );
  if (key.currentState?.applyPreparedSpellingCorrection(
        occurrence: occurrence,
        suggestion: 'hello',
        plan: prepared.plan,
        expectedFieldText: field,
        preparedFieldText: prepared.replacementField,
      ) !=
      true) {
    throw StateError('The installed rich editor rejected a correction.');
  }
  await _settleSmokeFrames();
  if (container.read(workspaceControllerProvider).activeBuffer?.text !=
      expected) {
    throw StateError('The rich correction changed unexpected source.');
  }
  if (!workspace.undoActiveBuffer() ||
      container.read(workspaceControllerProvider).activeBuffer?.text !=
          source ||
      !workspace.redoActiveBuffer() ||
      container.read(workspaceControllerProvider).activeBuffer?.text !=
          expected) {
    throw StateError('Rich editor correction failed workspace undo/redo.');
  }
}

SpellingAnnotation _annotationFor(SpellingOccurrence occurrence) =>
    SpellingAnnotation(
      occurrenceId: occurrence.id,
      start: occurrence.run.target is SpellingSourceTarget
          ? occurrence.sourceStart!
          : occurrence.fieldStart!,
      end: occurrence.run.target is SpellingSourceTarget
          ? occurrence.sourceEnd!
          : occurrence.fieldEnd!,
      target: occurrence.run.target,
    );

Future<void> _mountSmokeEditor(Widget editor) async {
  runApp(
    MaterialApp(
      localizationsDelegates: busyMarkLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SizedBox(width: 1000, height: 700, child: editor)),
    ),
  );
  await _settleSmokeFrames();
}

Future<void> _unmountSmokeEditor() async {
  runApp(const SizedBox.shrink());
  await _settleSmokeFrames();
}

List<T> _mountedWidgets<T extends Widget>() {
  final widgets = <T>[];
  void visit(Element element) {
    final widget = element.widget;
    if (widget is T) widgets.add(widget);
    element.visitChildElements(visit);
  }

  WidgetsBinding.instance.rootElement?.visitChildElements(visit);
  return widgets;
}

bool _hasMountedSpellingPainter(String typeName) {
  return _mountedWidgets<CustomPaint>().any(
    (paint) =>
        paint.painter?.runtimeType.toString() == typeName ||
        paint.foregroundPainter?.runtimeType.toString() == typeName,
  );
}

Future<void> _settleSmokeFrames() async {
  for (var index = 0; index < 3; index++) {
    await WidgetsBinding.instance.endOfFrame.timeout(
      const Duration(seconds: 5),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

Future<void> _writeReport(File file, Map<String, Object?> report) =>
    file.writeAsString(
      '${const JsonEncoder.withIndent('  ').convert(report)}\n',
      flush: true,
    );
