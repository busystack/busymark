import '../support/workspace_providers.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:busymark/src/core/save_destination.dart';
import 'package:busymark/src/app/localization.dart';
import 'package:busymark/l10n/generated/app_localizations_en.dart';
import 'package:busymark/src/app/app_settings.dart';
import 'package:busymark/src/bootstrap/app_router.dart';
import 'package:busymark/src/app/busymark_design.dart';
import 'package:busymark/src/app/busymark_toast.dart';
import 'package:busymark/src/core/atomic_file_writer.dart';
import 'package:busymark/src/markup/busymark_document.dart';
import 'package:busymark/src/markup/markdown_model.dart';
import 'package:busymark/src/markdown/markdown_parser.dart';
import 'package:busymark/src/spellcheck/markdown_spelling_projection.dart';
import 'package:busymark/src/spellcheck/spelling_coordinator.dart';
import 'package:busymark/src/spellcheck/spelling_catalog.dart';
import 'package:busymark/src/spellcheck/spelling_dictionary_downloader.dart';
import 'package:busymark/src/spellcheck/spelling_dictionary_importer.dart';
import 'package:busymark/src/spellcheck/spelling_dictionary_installer.dart';
import 'package:busymark/src/preferences/spelling_language.dart';
import 'package:busymark/src/spellcheck/spelling_projection.dart';
import 'package:busymark/src/spellcheck/spelling_replacement.dart';
import 'package:busymark/src/spellcheck/spelling_session_controller.dart';
import 'package:busymark/src/spellcheck/spelling_word_store.dart';
import 'package:busymark/src/spellcheck/spelling_worker.dart';
import 'package:busymark/src/spellcheck/wysiwyg_spelling_projection.dart';
import 'package:busymark/src/spellcheck/writerside_spelling_projection.dart';
import 'package:busymark/src/document/document_buffer.dart';
import 'package:busymark/src/shell/workspace/workspace_screen.dart';
import 'package:busymark/src/shell/workspace/settings_screen.dart';
import 'package:busymark/src/document/workspace_model.dart';
import 'package:crypto/crypto.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

const _snapshot = SpellingSnapshotIdentity(
  bufferId: 'buffer',
  contentRevision: 1,
  documentKind: DocumentKind.markdown,
  contextGeneration: 1,
);

void main() {
  setUp(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final name in ['yaru_window', 'yaru_window/events']) {
      messenger.setMockMethodCallHandler(
        MethodChannel(name),
        (call) async => call.method == 'state' ? <String, Object?>{} : null,
      );
    }
  });

  test('document kinds expose one authoritative spelling capability', () {
    expect(DocumentKind.markdown.supportsSpelling, isTrue);
    expect(DocumentKind.writersideMarkdownTopic.supportsSpelling, isTrue);
    expect(DocumentKind.writersideXmlTopic.supportsSpelling, isTrue);
    for (final kind in DocumentKind.values.where(
      (kind) =>
          kind != DocumentKind.markdown &&
          kind != DocumentKind.writersideMarkdownTopic &&
          kind != DocumentKind.writersideXmlTopic,
    )) {
      expect(kind.supportsSpelling, isFalse, reason: kind.name);
    }
  });

  test('effective spelling language preserves document and project order', () {
    expect(
      resolveSpellingLanguageId(
        override: const SpellingLanguageOverride.selected('fr-CA'),
        projectLanguage: 'de-DE',
        defaultLanguage: 'en-CA',
      ),
      'fr-CA',
    );
    expect(
      resolveSpellingLanguageId(
        override: const SpellingLanguageOverride.inherit(),
        projectLanguage: 'de-DE',
        defaultLanguage: 'en-CA',
      ),
      'de-DE',
    );
    expect(
      resolveSpellingLanguageId(
        override: const SpellingLanguageOverride.inherit(),
        projectLanguage: null,
        defaultLanguage: 'en-CA',
      ),
      'en-CA',
    );
    expect(
      resolveSpellingLanguageId(
        override: const SpellingLanguageOverride.disabled(),
        projectLanguage: 'de-DE',
        defaultLanguage: 'en-CA',
      ),
      isNull,
    );
  });

  test('session identity changes when a stable buffer is saved to a path', () {
    final settings = AppSettings.defaults();
    final untitled = DocumentBuffer.untitled(
      id: 'stable-buffer',
      name: 'Untitled.md',
      text: 'helo',
    );
    SpellingSessionInput input(DocumentBuffer buffer) => SpellingSessionInput(
      buffer: buffer,
      workspace: null,
      settings: settings,
      documentKind: DocumentKind.markdown,
      markdownMode: MarkdownMode.commonMark,
    );

    final firstSave = untitled.copyWith(filePath: '/tmp/first.md');
    final saveAs = firstSave.copyWith(filePath: '/tmp/second.md');
    expect(input(untitled).identity, isNot(input(firstSave).identity));
    expect(input(firstSave).identity, isNot(input(saveAs).identity));
    expect(saveAs.id, untitled.id);
    expect(saveAs.revision, untitled.revision);
  });

  test('downloaded dictionaries use revision-shared Snap storage', () {
    expect(
      resolveSpellingDictionaryStorageRoot(
        applicationSupportRoot: '/snap/revision/data',
        environment: const {'SNAP_USER_COMMON': '/snap/common'},
      ),
      '/snap/common/spelling/dictionaries',
    );
  });

  test('first save and Save As republish source routing immediately', () async {
    final temporary = await Directory.systemTemp.createTemp(
      'busymark-save-as-spelling-',
    );
    addTearDown(() async {
      if (await temporary.exists()) await temporary.delete(recursive: true);
    });
    final bundle = await _createFixtureBundle(temporary);
    final controller = SpellingSessionController(
      bundledRoot: bundle,
      applicationSupportRoot: p.join(temporary.path, 'support'),
      dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
      verifyDictionaryChecksums: false,
    );
    addTearDown(controller.dispose);
    final settings = AppSettings.defaults().copyWith(
      defaultSpellingLanguage: 'en-Test',
    );
    var buffer = DocumentBuffer.untitled(
      id: 'stable-save-buffer',
      name: 'Untitled.md',
      text: 'helo',
    );
    SpellingSessionInput input() => SpellingSessionInput(
      buffer: buffer,
      workspace: null,
      settings: settings,
      documentKind: DocumentKind.markdown,
      markdownMode: MarkdownMode.commonMark,
    );

    await controller.checkNow(input());
    expect(
      (controller.misspellings.single.run.target as SpellingSourceTarget)
          .filePath,
      'stable-save-buffer',
    );
    for (final path in ['/tmp/first-save.md', '/tmp/save-as.md']) {
      buffer = buffer.copyWith(filePath: path);
      controller.update(input());
      await _waitFor(
        () =>
            controller.state.status == SpellingPresentationStatus.ready &&
            controller.misspellings.singleOrNull?.run.target
                is SpellingSourceTarget &&
            (controller.misspellings.single.run.target as SpellingSourceTarget)
                    .filePath ==
                path,
      );
      final occurrence = controller.occurrenceAtSource(1);
      expect(occurrence, isNotNull);
      expect(controller.isCurrent(occurrence!), isTrue);
      expect(buffer.id, 'stable-save-buffer');
      expect(buffer.revision, 0);
    }
  });

  group('persistent spelling words', () {
    late Directory temporary;
    late String path;

    setUp(() async {
      temporary = await Directory.systemTemp.createTemp('busymark-words-');
      path = p.join(temporary.path, 'spelling.json');
    });

    tearDown(() async {
      if (await temporary.exists()) await temporary.delete(recursive: true);
    });

    test('rereads and merges independent external changes', () async {
      final first = SpellingWordStore(filePath: path, projectStore: true);
      final second = SpellingWordStore(filePath: path, projectStore: true);

      await Future.wait([
        first.addWord('en-US', 'BusyMark'),
        second.addWord('en-US', 'BusyStack'),
      ]);
      await first.setProjectLanguage('en-US');
      final saved = await second.read();

      expect(saved.projectLanguage, 'en-US');
      expect(
        saved.wordsFor('en-US'),
        containsAll(<String>['BusyMark', 'BusyStack']),
      );
      expect(saved.revision, 3);
    });

    test('coordinates writers in independent application processes', () async {
      final flutterRoot = Platform.environment['FLUTTER_ROOT'];
      final dartExecutable = flutterRoot == null
          ? 'dart'
          : p.join(flutterRoot, 'bin', 'cache', 'dart-sdk', 'bin', 'dart');
      final helper = p.join(
        Directory.current.path,
        'test',
        'support',
        'spelling_word_store_process.dart',
      );
      final results = await Future.wait([
        Process.run(dartExecutable, [
          '--packages=.dart_tool/package_config.json',
          helper,
          path,
          'BusyMark',
        ], workingDirectory: Directory.current.path),
        Process.run(dartExecutable, [
          '--packages=.dart_tool/package_config.json',
          helper,
          path,
          'BusyStack',
        ], workingDirectory: Directory.current.path),
      ]);
      for (final result in results) {
        expect(
          result.exitCode,
          0,
          reason: '${result.stdout}\n${result.stderr}',
        );
      }

      final saved = await SpellingWordStore(
        filePath: path,
        projectStore: true,
      ).read();
      expect(saved.wordsFor('en-US'), containsAll(['BusyMark', 'BusyStack']));
      expect(saved.revision, 2);
    });

    test('merges an external edit injected after staging', () async {
      final delayed = _DelayedAtomicFileWriter();
      addTearDown(delayed.releaseIfNeeded);
      final store = SpellingWordStore(filePath: path, writer: delayed);
      final mutation = store.addWord('en-US', 'BusyMark');
      await delayed.started.future;
      await File(path).writeAsString(
        jsonEncode({
          'schemaVersion': 1,
          'revision': 7,
          'words': {
            'en-US': [
              {'key': 'BusyStack', 'display': 'BusyStack'},
            ],
          },
        }),
        flush: true,
      );
      delayed.releaseIfNeeded();

      final saved = await mutation;
      expect(saved.wordsFor('en-US'), containsAll(['BusyMark', 'BusyStack']));
      expect(saved.revision, 8);
    });

    test('merges an external replacement after the atomic exchange', () async {
      await SpellingWordStore(filePath: path).addWord('en-US', 'InitialWord');
      final exchanged = _PostExchangeAtomicFileWriter();
      addTearDown(exchanged.releaseIfNeeded);
      final store = SpellingWordStore(filePath: path, writer: exchanged);
      final mutation = store.addWord('en-US', 'BusyMark');
      await exchanged.exchanged.future;

      await File(path).writeAsString(
        jsonEncode({
          'schemaVersion': 1,
          'revision': 7,
          'words': {
            'en-US': [
              {'key': 'BusyStack', 'display': 'BusyStack'},
            ],
          },
        }),
        flush: true,
      );
      exchanged.releaseIfNeeded();

      final saved = await mutation;
      expect(saved.wordsFor('en-US'), containsAll(['BusyMark', 'BusyStack']));
      expect(saved.revision, 8);
    });

    test(
      'preserves a newer destination and the rejected displaced version',
      () async {
        await SpellingWordStore(filePath: path).addWord('en-US', 'InitialWord');
        final writer = _RejectedExchangeAtomicFileWriter();
        addTearDown(writer.releaseIfNeeded);
        final mutation = SpellingWordStore(
          filePath: path,
          writer: writer,
        ).addWord('en-US', 'BusyMark');

        await writer.beforeValidated.future;
        await File(path).writeAsString(
          jsonEncode({
            'schemaVersion': 1,
            'revision': 7,
            'words': {
              'en-US': [
                {'key': 'BusyStack', 'display': 'BusyStack'},
              ],
            },
          }),
          flush: true,
        );
        writer.releaseBeforeExchange();
        await writer.exchanged.future;
        await File(path).writeAsString(
          jsonEncode({
            'schemaVersion': 1,
            'revision': 8,
            'words': {
              'en-US': [
                {'key': 'NewestExternal', 'display': 'NewestExternal'},
              ],
            },
          }),
          flush: true,
        );
        writer.releaseValidation();

        AtomicFileChangedException? conflict;
        try {
          await mutation;
          fail('Expected publication ownership to be reported as uncertain.');
        } on AtomicFileChangedException catch (error) {
          conflict = error;
        }
        expect(conflict.recoveryPath, isNotNull);
        expect(
          (await SpellingWordStore(filePath: path).read()).wordsFor('en-US'),
          ['NewestExternal'],
        );
        expect(
          (await SpellingWordStore(
            filePath: conflict.recoveryPath!,
          ).read()).wordsFor('en-US'),
          ['BusyStack'],
        );
      },
    );

    test(
      'preserves case while merging canonical Unicode equivalents',
      () async {
        final store = SpellingWordStore(filePath: path);

        await store.addWord('en-US', 'BusyBrand');
        await store.addWord('en-US', 'busybrand');
        await store.addWord('en-US', 'Cafe\u0301');
        await store.addWord('en-US', 'Café');
        var saved = await store.read();

        expect(saved.wordsFor('en-US'), ['BusyBrand', 'Café', 'busybrand']);
        await store.removeWord('en-US', 'BusyBrand');
        saved = await store.read();
        expect(saved.wordsFor('en-US'), ['Café', 'busybrand']);
      },
    );

    test(
      'rebuilds untrusted stored keys from validated display values',
      () async {
        await File(path).writeAsString(
          jsonEncode({
            'schemaVersion': 1,
            'revision': 4,
            'words': {
              'en-US': [
                {'key': 'forged-key', 'display': 'BusyBrand'},
              ],
            },
          }),
        );

        final saved = await SpellingWordStore(filePath: path).read();
        expect(saved.wordsByLanguage['en-US']!.single.key, 'BusyBrand');
        await expectLater(
          SpellingWordStore(filePath: path).addWord('en-US', 'bad\u0001word'),
          throwsArgumentError,
        );
      },
    );

    test(
      'case-distinct words survive restart into the native worker',
      () async {
        final store = SpellingWordStore(filePath: path);
        var saved = await store.addWord('en-Test', 'BusyBrand');
        final worker = await SpellingWorker.start();
        addTearDown(worker.close);

        var result = await worker.check(
          context: _fixtureContext(
            project: 'persistent-case',
            revision: saved.revision,
            words: saved.wordsFor('en-Test').toList(),
          ),
          runs: [_run('BusyBrand busybrand')],
        );
        expect(result.occurrences.map((item) => item.word), ['busybrand']);

        saved = await SpellingWordStore(
          filePath: path,
        ).addWord('en-Test', 'busybrand');
        result = await worker.check(
          context: _fixtureContext(
            project: 'persistent-case',
            revision: saved.revision,
            words: saved.wordsFor('en-Test').toList(),
          ),
          runs: [_run('BusyBrand busybrand')],
        );
        expect(result.occurrences, isEmpty);
      },
    );

    test('malformed storage is reported instead of overwritten', () async {
      await File(path).writeAsString('{broken');
      final store = SpellingWordStore(filePath: path);

      await expectLater(
        store.addWord('en-US', 'BusyMark'),
        throwsFormatException,
      );
      expect(await File(path).readAsString(), '{broken');
    });
  });

  test(
    'staging validation accepts numeric header revisions and count drift',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'busymark-dictionary-structure-',
      );
      addTearDown(() async {
        if (await temporary.exists()) await temporary.delete(recursive: true);
      });
      final aff = File(p.join(temporary.path, 'test.aff'));
      final dic = File(p.join(temporary.path, 'test.dic'));
      final affBytes = utf8.encode('SET UTF-8\n');
      final dicBytes = utf8.encode('2\t1\nhello\n');
      await aff.writeAsBytes(affBytes);
      await dic.writeAsBytes(dicBytes);

      await expectLater(
        validateSpellingDictionaryPair(
          affSource: aff,
          dicSource: dic,
          expectedAffSize: affBytes.length,
          expectedDicSize: dicBytes.length,
          expectedAffSha256: sha256.convert(affBytes).toString(),
          expectedDicSha256: sha256.convert(dicBytes).toString(),
        ),
        completes,
      );

      final emptyBytes = utf8.encode('1\n');
      await dic.writeAsBytes(emptyBytes);
      await expectLater(
        validateSpellingDictionaryPair(
          affSource: aff,
          dicSource: dic,
          expectedAffSize: affBytes.length,
          expectedDicSize: emptyBytes.length,
          expectedAffSha256: sha256.convert(affBytes).toString(),
          expectedDicSha256: sha256.convert(emptyBytes).toString(),
        ),
        throwsFormatException,
      );
    },
  );

  test(
    'dictionary import publishes a complete pair only after validation',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'busymark-import-',
      );
      final fixture = p.join(
        Directory.current.path,
        'packages',
        'busymark_spellcheck_native',
        'test',
        'fixtures',
      );
      final imported = p.join(temporary.path, 'dictionaries');
      try {
        await const SpellingDictionaryImporter().import(
          affPath: p.join(fixture, 'test.aff'),
          dicPath: p.join(fixture, 'test.dic'),
          languageId: 'en-Test',
          displayLabel: 'Test English',
          importedRoot: imported,
          validateNativePair: (_, _, _) async => 'UTF-8',
        );
        final published = Directory(p.join(imported, 'en-Test'));
        expect(
          File(p.join(published.path, 'dictionary.aff')).existsSync(),
          isTrue,
        );
        expect(
          File(p.join(published.path, 'dictionary.dic')).existsSync(),
          isTrue,
        );
        expect(
          File(p.join(published.path, 'manifest.json')).existsSync(),
          isTrue,
        );

        await expectLater(
          const SpellingDictionaryImporter().import(
            affPath: p.join(fixture, 'test.aff'),
            dicPath: p.join(fixture, 'test.dic'),
            languageId: 'fr-Test',
            displayLabel: 'Broken',
            importedRoot: imported,
            validateNativePair: (_, _, _) async => throw StateError('rejected'),
          ),
          throwsStateError,
        );
        expect(Directory(p.join(imported, 'fr-Test')).existsSync(), isFalse);
      } finally {
        if (await temporary.exists()) await temporary.delete(recursive: true);
      }
    },
  );

  group('on-demand dictionary installation', () {
    late Directory temporary;
    late File fixtureAff;
    late File fixtureDic;
    late SpellingDictionaryResource resource;

    setUp(() async {
      temporary = await Directory.systemTemp.createTemp('busymark-download-');
      final fixture = p.join(
        Directory.current.path,
        'packages',
        'busymark_spellcheck_native',
        'test',
        'fixtures',
      );
      fixtureAff = File(p.join(fixture, 'test.aff'));
      fixtureDic = File(p.join(fixture, 'test.dic'));
      resource = SpellingDictionaryResource(
        resourceId: 'en-Test',
        id: 'en-Test',
        locales: const ['en-Test', 'en-Shared'],
        label: 'Test English',
        affSourcePath: 'fixture/test.aff',
        dicSourcePath: 'fixture/test.dic',
        affDownloadUrl: Uri.parse('https://example.invalid/test.aff'),
        dicDownloadUrl: Uri.parse('https://example.invalid/test.dic'),
        affSize: await fixtureAff.length(),
        dicSize: await fixtureDic.length(),
        affSha256: (await sha256.bind(fixtureAff.openRead()).first).toString(),
        dicSha256: (await sha256.bind(fixtureDic.openRead()).first).toString(),
        sourceRevision: 'fixture',
        knownValidProbe: 'hello',
      );
    });

    tearDown(() async {
      if (await temporary.exists()) await temporary.delete(recursive: true);
    });

    Future<void> copyDownload({
      required Uri source,
      required File destination,
      required int expectedBytes,
      required SpellingDictionaryDownloadCancellation cancellation,
      required void Function(int receivedBytes) onProgress,
    }) async {
      cancellation.throwIfCancelled();
      final input = source.path.endsWith('.aff') ? fixtureAff : fixtureDic;
      final bytes = await input.readAsBytes();
      expect(bytes, hasLength(expectedBytes));
      await destination.writeAsBytes(bytes, flush: true);
      onProgress(bytes.length);
    }

    test('installs only one shared resource and reuses it by locale', () async {
      final root = p.join(temporary.path, 'downloaded');
      final installation =
          await SpellingDictionaryDownloader(
            downloadFile: copyDownload,
          ).install(
            resource: resource,
            downloadedRoot: root,
            validateNativePair: (_, _, _) async => 'UTF-8',
            cancellation: SpellingDictionaryDownloadCancellation(),
            onProgress: (_, _) {},
          );

      expect(installation.resourceId, 'en-Test');
      expect(
        await Directory(
          root,
        ).list().where((entity) => entity is Directory).length,
        1,
      );
      final catalogRoot = Directory(p.join(temporary.path, 'catalog'));
      await catalogRoot.create();
      await File(p.join(catalogRoot.path, 'dictionaries.json')).writeAsString(
        jsonEncode({
          'schemaVersion': 2,
          'dictionaries': [_resourceJson(resource)],
        }),
      );
      final catalog = await SpellingDictionaryCatalog.load(
        bundledRoot: catalogRoot.path,
        downloadedRoot: root,
      );
      expect(catalog.availableEntries, hasLength(1));
      expect(
        catalog.installedById('en-Test'),
        same(catalog.installedById('en-Shared')),
      );
    });

    test('cancellation and checksum failure leave no installation', () async {
      final cancelledRoot = p.join(temporary.path, 'cancelled');
      final cancellation = SpellingDictionaryDownloadCancellation();
      await expectLater(
        SpellingDictionaryDownloader(
          downloadFile:
              ({
                required source,
                required destination,
                required expectedBytes,
                required cancellation,
                required onProgress,
              }) async {
                cancellation.cancel();
                cancellation.throwIfCancelled();
              },
        ).install(
          resource: resource,
          downloadedRoot: cancelledRoot,
          validateNativePair: (_, _, _) async => 'UTF-8',
          cancellation: cancellation,
          onProgress: (_, _) {},
        ),
        throwsA(isA<SpellingDictionaryDownloadCancelled>()),
      );
      expect(await _publishedDirectories(cancelledRoot), isEmpty);

      final badRoot = p.join(temporary.path, 'bad-checksum');
      final badResource = SpellingDictionaryResource(
        resourceId: resource.resourceId,
        id: resource.id,
        locales: resource.locales,
        label: resource.label,
        affSourcePath: resource.affSourcePath,
        dicSourcePath: resource.dicSourcePath,
        affDownloadUrl: resource.affDownloadUrl,
        dicDownloadUrl: resource.dicDownloadUrl,
        affSize: resource.affSize,
        dicSize: resource.dicSize,
        affSha256: '0' * 64,
        dicSha256: resource.dicSha256,
        sourceRevision: resource.sourceRevision,
        knownValidProbe: resource.knownValidProbe,
      );
      await expectLater(
        SpellingDictionaryDownloader(downloadFile: copyDownload).install(
          resource: badResource,
          downloadedRoot: badRoot,
          validateNativePair: (_, _, _) async => 'UTF-8',
          cancellation: SpellingDictionaryDownloadCancellation(),
          onProgress: (_, _) {},
        ),
        throwsFormatException,
      );
      expect(await _publishedDirectories(badRoot), isEmpty);
    });

    test('cancellation observes the atomic publication commit point', () async {
      final beforeRoot = p.join(temporary.path, 'cancel-before-commit');
      var guardCalls = 0;
      await expectLater(
        const SpellingDictionaryPairInstaller().install(
          affSource: fixtureAff,
          dicSource: fixtureDic,
          spec: SpellingDictionaryInstallSpec.downloaded(resource),
          destinationRoot: beforeRoot,
          validateNativePair: (_, _, _) async => 'UTF-8',
          cancellationGuard: () {
            guardCalls++;
            if (guardCalls == 4) {
              throw const SpellingDictionaryDownloadCancelled();
            }
          },
        ),
        throwsA(isA<SpellingDictionaryDownloadCancelled>()),
      );
      expect(await _publishedDirectories(beforeRoot), isEmpty);

      final afterRoot = p.join(temporary.path, 'cancel-after-commit');
      final cancellation = SpellingDictionaryDownloadCancellation();
      final installation =
          await SpellingDictionaryDownloader(
            installer: SpellingDictionaryPairInstaller(
              onCommitted: (_) => cancellation.cancel(),
            ),
            downloadFile: copyDownload,
          ).install(
            resource: resource,
            downloadedRoot: afterRoot,
            validateNativePair: (_, _, _) async => 'UTF-8',
            cancellation: cancellation,
            onProgress: (_, _) {},
          );

      expect(cancellation.isCancelled, isTrue);
      expect(Directory(installation.directoryPath).existsSync(), isTrue);
      expect(await _publishedDirectories(afterRoot), hasLength(1));
    });

    test(
      'a stale invalid record cannot remove a repaired installation',
      () async {
        final root = p.join(temporary.path, 'stale-invalid');
        final destination = Directory(p.join(root, 'en-Test'));
        await destination.create(recursive: true);
        await File(
          p.join(destination.path, 'manifest.json'),
        ).writeAsString('malformed');
        final catalogRoot = Directory(p.join(temporary.path, 'stale-catalog'));
        await catalogRoot.create();
        await File(p.join(catalogRoot.path, 'dictionaries.json')).writeAsString(
          jsonEncode({
            'schemaVersion': 2,
            'dictionaries': [_resourceJson(resource)],
          }),
        );
        final invalid = (await SpellingDictionaryCatalog.load(
          bundledRoot: catalogRoot.path,
          downloadedRoot: root,
        )).invalidInstallations.single;
        final repaired = await const SpellingDictionaryPairInstaller().install(
          affSource: fixtureAff,
          dicSource: fixtureDic,
          spec: SpellingDictionaryInstallSpec.downloaded(resource),
          destinationRoot: root,
          validateNativePair: (_, _, _) async => 'UTF-8',
          replaceExisting: true,
        );
        await expectLater(
          const SpellingDictionaryPairInstaller().removeInvalid(
            installation: invalid,
            installationRoot: root,
          ),
          throwsStateError,
        );
        expect(await File(repaired.affPath).exists(), isTrue);
        expect(await File(repaired.dicPath).exists(), isTrue);
      },
    );

    test(
      'a stale valid descriptor cannot remove a replacement in another process',
      () async {
        final root = p.join(temporary.path, 'process-removal');
        final installer = const SpellingDictionaryPairInstaller();
        final old = await installer.install(
          affSource: fixtureAff,
          dicSource: fixtureDic,
          spec: SpellingDictionaryInstallSpec.downloaded(resource),
          destinationRoot: root,
          validateNativePair: (_, _, _) async => 'UTF-8',
        );
        final flutterRoot = Platform.environment['FLUTTER_ROOT'];
        final dartExecutable = flutterRoot == null
            ? 'dart'
            : p.join(flutterRoot, 'bin', 'cache', 'dart-sdk', 'bin', 'dart');
        final process = await Process.start(dartExecutable, [
          '--packages=.dart_tool/package_config.json',
          p.join(
            Directory.current.path,
            'test',
            'support',
            'spelling_dictionary_installer_process.dart',
          ),
          fixtureAff.path,
          fixtureDic.path,
          root,
          'remove',
        ], workingDirectory: Directory.current.path);
        addTearDown(() => process.kill());
        final errors = process.stderr.transform(utf8.decoder).join();
        expect(
          await process.stdout
              .transform(utf8.decoder)
              .transform(const LineSplitter())
              .first,
          'ready',
        );
        final replacement = await installer.install(
          affSource: fixtureAff,
          dicSource: fixtureDic,
          spec: SpellingDictionaryInstallSpec(
            resourceId: resource.resourceId,
            id: resource.id,
            locales: resource.locales,
            label: resource.label,
            sourceRevision: 'repaired-fixture',
            affSha256: resource.affSha256,
            dicSha256: resource.dicSha256,
            affSize: resource.affSize,
            dicSize: resource.dicSize,
            kind: SpellingDictionaryInstallationKind.downloaded,
          ),
          destinationRoot: root,
          validateNativePair: (_, _, _) async => 'UTF-8',
          replaceExisting: true,
        );
        process.stdin.writeln('go');
        await process.stdin.close();
        expect(await process.exitCode, 3, reason: await errors);
        expect(old.directoryPath, replacement.directoryPath);
        expect(File(replacement.affPath).existsSync(), isTrue);
        expect(File(replacement.dicPath).existsSync(), isTrue);
        final manifest =
            jsonDecode(
                  await File(
                    p.join(replacement.directoryPath, 'manifest.json'),
                  ).readAsString(),
                )
                as Map<String, Object?>;
        expect(manifest['sourceRevision'], 'repaired-fixture');
      },
    );

    test(
      'a captured dictionary cannot open a concurrently replaced pair',
      () async {
        final root = p.join(temporary.path, 'dictionary-read-replacement');
        const installer = SpellingDictionaryPairInstaller();
        final installed = await installer.install(
          affSource: fixtureAff,
          dicSource: fixtureDic,
          spec: SpellingDictionaryInstallSpec.downloaded(resource),
          destinationRoot: root,
          validateNativePair: (_, _, _) async => 'UTF-8',
        );
        final replacement = await installer.install(
          affSource: fixtureAff,
          dicSource: fixtureDic,
          destinationRoot: root,
          validateNativePair: (_, _, _) async => 'UTF-8',
          spec: SpellingDictionaryInstallSpec(
            resourceId: resource.resourceId,
            id: resource.id,
            locales: resource.locales,
            label: resource.label,
            sourceRevision: 'new-revision',
            affSha256: resource.affSha256,
            dicSha256: resource.dicSha256,
            affSize: resource.affSize,
            dicSize: resource.dicSize,
            kind: SpellingDictionaryInstallationKind.downloaded,
          ),
          replaceExisting: true,
        );
        await expectLater(
          installed.withFiles(
            () async => fail('The captured revision was replaced'),
          ),
          throwsA(isA<FileSystemException>()),
        );
        expect(
          await replacement.withFiles(
            () async => File(replacement.dicPath).length(),
          ),
          resource.dicSize,
        );
      },
    );

    test('catalog waits through a replacement publication gap', () async {
      final root = p.join(temporary.path, 'catalog-publication-gap');
      final catalogRoot = Directory(p.join(temporary.path, 'gap-catalog'));
      await catalogRoot.create();
      await File(p.join(catalogRoot.path, 'dictionaries.json')).writeAsString(
        jsonEncode({
          'schemaVersion': 2,
          'dictionaries': [_resourceJson(resource)],
        }),
      );
      await const SpellingDictionaryPairInstaller().install(
        affSource: fixtureAff,
        dicSource: fixtureDic,
        spec: SpellingDictionaryInstallSpec.downloaded(resource),
        destinationRoot: root,
        validateNativePair: (_, _, _) async => 'UTF-8',
      );
      final moved = Completer<void>();
      final release = Completer<void>();
      final replacement =
          SpellingDictionaryPairInstaller(
            onReplacementMoved: () async {
              moved.complete();
              await release.future;
            },
          ).install(
            affSource: fixtureAff,
            dicSource: fixtureDic,
            spec: SpellingDictionaryInstallSpec(
              resourceId: resource.resourceId,
              id: resource.id,
              locales: resource.locales,
              label: 'Replaced Test English',
              sourceRevision: resource.sourceRevision,
              affSha256: resource.affSha256,
              dicSha256: resource.dicSha256,
              affSize: resource.affSize,
              dicSize: resource.dicSize,
              kind: SpellingDictionaryInstallationKind.downloaded,
            ),
            destinationRoot: root,
            validateNativePair: (_, _, _) async => 'UTF-8',
            replaceExisting: true,
          );
      await moved.future;
      final listed = Completer<void>();
      final catalogFuture = SpellingDictionaryCatalog.load(
        bundledRoot: catalogRoot.path,
        downloadedRoot: root,
        onInstallationListed: (path, entries) {
          if (path == root && !listed.isCompleted) {
            expect(
              entries.any(
                (name) => name.startsWith('.busymark-replaced-en-Test-'),
              ),
              isTrue,
            );
            listed.complete();
          }
        },
      );
      await listed.future;
      release.complete();
      await replacement;
      final catalog = await catalogFuture;
      expect(catalog.invalidInstallations, isEmpty);
      expect(catalog.installedById('en-Test')?.label, 'Replaced Test English');
    });

    test(
      'a late no-replace publisher cannot replace a completed installation',
      () async {
        final root = p.join(temporary.path, 'publisher-race');
        final validating = Completer<void>();
        final release = Completer<void>();
        var commits = 0;
        final installer = SpellingDictionaryPairInstaller(
          onCommitted: (_) => commits++,
        );
        final first = installer.install(
          affSource: fixtureAff,
          dicSource: fixtureDic,
          spec: SpellingDictionaryInstallSpec.downloaded(resource),
          destinationRoot: root,
          validateNativePair: (_, _, _) async {
            validating.complete();
            await release.future;
            return 'UTF-8';
          },
        );
        await validating.future;
        final second = await installer.install(
          affSource: fixtureAff,
          dicSource: fixtureDic,
          spec: SpellingDictionaryInstallSpec.downloaded(resource),
          destinationRoot: root,
          validateNativePair: (_, _, _) async => 'UTF-8',
        );
        final before = await File(
          p.join(second.directoryPath, 'manifest.json'),
        ).readAsBytes();
        release.complete();
        await expectLater(first, throwsA(isA<FileSystemException>()));
        expect(commits, 1);
        expect(
          await File(
            p.join(second.directoryPath, 'manifest.json'),
          ).readAsBytes(),
          before,
        );
        expect(
          await File(second.affPath).readAsBytes(),
          await fixtureAff.readAsBytes(),
        );
        expect(
          await File(second.dicPath).readAsBytes(),
          await fixtureDic.readAsBytes(),
        );
      },
    );

    test(
      'independent process observes the published no-replace destination',
      () async {
        final root = p.join(temporary.path, 'process-publisher');
        final flutterRoot = Platform.environment['FLUTTER_ROOT'];
        final dartExecutable = flutterRoot == null
            ? 'dart'
            : p.join(flutterRoot, 'bin', 'cache', 'dart-sdk', 'bin', 'dart');
        final helper = p.join(
          Directory.current.path,
          'test',
          'support',
          'spelling_dictionary_installer_process.dart',
        );
        final process = await Process.start(dartExecutable, [
          '--packages=.dart_tool/package_config.json',
          helper,
          fixtureAff.path,
          fixtureDic.path,
          root,
        ], workingDirectory: Directory.current.path);
        addTearDown(() => process.kill());
        final errors = process.stderr.transform(utf8.decoder).join();
        expect(
          await process.stdout
              .transform(utf8.decoder)
              .transform(const LineSplitter())
              .first,
          'validating',
        );
        final installed = await const SpellingDictionaryPairInstaller().install(
          affSource: fixtureAff,
          dicSource: fixtureDic,
          spec: SpellingDictionaryInstallSpec.downloaded(resource),
          destinationRoot: root,
          validateNativePair: (_, _, _) async => 'UTF-8',
        );
        final manifest = await File(
          p.join(installed.directoryPath, 'manifest.json'),
        ).readAsBytes();
        process.stdin.writeln('go');
        await process.stdin.close();
        expect(await process.exitCode, 2, reason: await errors);
        expect(
          await File(
            p.join(installed.directoryPath, 'manifest.json'),
          ).readAsBytes(),
          manifest,
        );
        expect(await _publishedDirectories(root), hasLength(1));
      },
    );

    test('stalled response times out, cancels, and permits retry', () async {
      final body = StreamController<List<int>>();
      final cancelled = Completer<void>();
      body.onCancel = () {
        if (!cancelled.isCompleted) cancelled.complete();
      };
      body.add(const [1]);
      final destination = File(p.join(temporary.path, 'stalled.dic'));

      await expectLater(
        receiveSpellingDictionaryBody(
          bytes: body.stream,
          destination: destination,
          expectedBytes: 2,
          cancellation: SpellingDictionaryDownloadCancellation(),
          onProgress: (_) {},
          inactivityTimeout: const Duration(milliseconds: 30),
        ),
        throwsA(isA<TimeoutException>()),
      );
      await cancelled.future;

      await receiveSpellingDictionaryBody(
        bytes: Stream.fromIterable(const [
          [1],
          [2],
        ]),
        destination: destination,
        expectedBytes: 2,
        cancellation: SpellingDictionaryDownloadCancellation(),
        onProgress: (_) {},
        inactivityTimeout: const Duration(milliseconds: 30),
      );
      expect(await destination.readAsBytes(), [1, 2]);
    });

    test(
      'asynchronous output sink errors fail the receiver without zone leaks',
      () async {
        final destination = Directory(
          p.join(temporary.path, 'output-is-directory'),
        );
        await destination.create();
        final uncaught = <Object>[];
        final failure = await runZonedGuarded<Future<Object?>>(() async {
          try {
            await receiveSpellingDictionaryBody(
              bytes: Stream.fromFuture(
                Future.delayed(
                  const Duration(milliseconds: 20),
                  () => <int>[1],
                ),
              ),
              destination: File(destination.path),
              expectedBytes: 1,
              cancellation: SpellingDictionaryDownloadCancellation(),
              onProgress: (_) {},
            ).timeout(const Duration(seconds: 2));
            return null;
          } on Object catch (error) {
            return error;
          }
        }, (error, _) => uncaught.add(error));
        expect(failure, isA<FileSystemException>());
        expect(uncaught, isEmpty);
        expect(await destination.exists(), isTrue);
      },
    );

    test('a failed replacement cannot damage a working installation', () async {
      final root = p.join(temporary.path, 'working');
      final installed =
          await SpellingDictionaryDownloader(
            downloadFile: copyDownload,
          ).install(
            resource: resource,
            downloadedRoot: root,
            validateNativePair: (_, _, _) async => 'UTF-8',
            cancellation: SpellingDictionaryDownloadCancellation(),
            onProgress: (_, _) {},
          );
      final originalAff = await File(installed.affPath).readAsBytes();
      final originalDic = await File(installed.dicPath).readAsBytes();
      final badResource = SpellingDictionaryResource(
        resourceId: resource.resourceId,
        id: resource.id,
        locales: resource.locales,
        label: resource.label,
        affSourcePath: resource.affSourcePath,
        dicSourcePath: resource.dicSourcePath,
        affDownloadUrl: resource.affDownloadUrl,
        dicDownloadUrl: resource.dicDownloadUrl,
        affSize: resource.affSize,
        dicSize: resource.dicSize,
        affSha256: '0' * 64,
        dicSha256: resource.dicSha256,
        sourceRevision: resource.sourceRevision,
        knownValidProbe: resource.knownValidProbe,
      );

      await expectLater(
        SpellingDictionaryDownloader(downloadFile: copyDownload).install(
          resource: badResource,
          downloadedRoot: root,
          validateNativePair: (_, _, _) async => 'UTF-8',
          cancellation: SpellingDictionaryDownloadCancellation(),
          onProgress: (_, _) {},
        ),
        throwsFormatException,
      );

      expect(await _publishedDirectories(root), hasLength(1));
      expect(await File(installed.affPath).readAsBytes(), originalAff);
      expect(await File(installed.dicPath).readAsBytes(), originalDic);
    });

    test('a failed controller download exposes a working retry', () async {
      final catalogRoot = Directory(p.join(temporary.path, 'catalog'));
      await catalogRoot.create();
      await File(p.join(catalogRoot.path, 'dictionaries.json')).writeAsString(
        jsonEncode({
          'schemaVersion': 2,
          'dictionaries': [_resourceJson(resource)],
        }),
      );
      var failNextDownload = true;
      final controller = SpellingSessionController(
        bundledRoot: catalogRoot.path,
        applicationSupportRoot: p.join(temporary.path, 'support'),
        dictionaryStorageRoot: p.join(temporary.path, 'managed'),
        dictionaryDownloader: SpellingDictionaryDownloader(
          downloadFile:
              ({
                required source,
                required destination,
                required expectedBytes,
                required cancellation,
                required onProgress,
              }) async {
                if (failNextDownload) {
                  failNextDownload = false;
                  throw const SocketException('test download failure');
                }
                await copyDownload(
                  source: source,
                  destination: destination,
                  expectedBytes: expectedBytes,
                  cancellation: cancellation,
                  onProgress: onProgress,
                );
              },
        ),
      );
      addTearDown(controller.dispose);
      await controller.prepareSettings(null);

      await expectLater(
        controller.installDictionary(resource.id),
        throwsA(isA<SocketException>()),
      );
      expect(
        controller.dictionaryInstallStatus?.phase,
        SpellingDictionaryInstallPhase.failed,
      );

      await controller.retryDictionaryInstallation();

      expect(controller.dictionaryInstallStatus, isNull);
      expect(controller.catalog?.installedById(resource.id), isNotNull);
      expect(
        await _publishedDirectories(
          p.join(temporary.path, 'managed', 'downloaded'),
        ),
        hasLength(1),
      );
    });

    test(
      'controller reserves an installation before coordinator startup',
      () async {
        final catalogRoot = Directory(
          p.join(temporary.path, 'admission-catalog'),
        );
        await catalogRoot.create();
        await File(p.join(catalogRoot.path, 'dictionaries.json')).writeAsString(
          jsonEncode({
            'schemaVersion': 2,
            'dictionaries': [_resourceJson(resource)],
          }),
        );
        final entered = Completer<void>();
        final release = Completer<void>();
        var downloads = 0;
        final controller = SpellingSessionController(
          bundledRoot: catalogRoot.path,
          applicationSupportRoot: p.join(temporary.path, 'admission-support'),
          dictionaryStorageRoot: p.join(temporary.path, 'admission-managed'),
          coordinatorStarter: () async {
            entered.complete();
            await release.future;
            return SpellingCoordinator.start();
          },
          dictionaryDownloader: SpellingDictionaryDownloader(
            downloadFile:
                ({
                  required source,
                  required destination,
                  required expectedBytes,
                  required cancellation,
                  required onProgress,
                }) async {
                  downloads++;
                  await copyDownload(
                    source: source,
                    destination: destination,
                    expectedBytes: expectedBytes,
                    cancellation: cancellation,
                    onProgress: onProgress,
                  );
                },
          ),
        );
        addTearDown(controller.dispose);
        await controller.prepareSettings(null);
        final first = controller.installDictionary(resource.id);
        final firstAssertion = expectLater(first, completes);
        await entered.future;
        final second = controller.installDictionary(resource.id);
        release.complete();
        await expectLater(second, throwsA(isA<StateError>()));
        await firstAssertion;
        expect(downloads, 2);
        expect(controller.dictionaryInstallStatus, isNull);
        expect(controller.catalog?.installedById(resource.id), isNotNull);
      },
    );

    test(
      'controller releases installation ownership after setup failure',
      () async {
        final catalogRoot = Directory(p.join(temporary.path, 'setup-catalog'));
        await catalogRoot.create();
        await File(p.join(catalogRoot.path, 'dictionaries.json')).writeAsString(
          jsonEncode({
            'schemaVersion': 2,
            'dictionaries': [_resourceJson(resource)],
          }),
        );
        var starts = 0;
        final controller = SpellingSessionController(
          bundledRoot: catalogRoot.path,
          applicationSupportRoot: p.join(temporary.path, 'setup-support'),
          dictionaryStorageRoot: p.join(temporary.path, 'setup-managed'),
          coordinatorStarter: () {
            starts++;
            if (starts == 1) return Future.error(StateError('startup failed'));
            return SpellingCoordinator.start();
          },
          dictionaryDownloader: SpellingDictionaryDownloader(
            downloadFile: copyDownload,
          ),
        );
        addTearDown(controller.dispose);
        await controller.prepareSettings(null);
        await expectLater(
          controller.installDictionary(resource.id),
          throwsA(isA<StateError>()),
        );
        expect(
          controller.dictionaryInstallStatus?.phase,
          SpellingDictionaryInstallPhase.failed,
        );
        await controller.retryDictionaryInstallation();
        expect(starts, 2);
        expect(controller.dictionaryInstallStatus, isNull);
        expect(controller.catalog?.installedById(resource.id), isNotNull);
      },
    );

    test(
      'controller cancellation remains with the reserved startup operation',
      () async {
        final catalogRoot = Directory(
          p.join(temporary.path, 'cancel-startup-catalog'),
        );
        await catalogRoot.create();
        await File(p.join(catalogRoot.path, 'dictionaries.json')).writeAsString(
          jsonEncode({
            'schemaVersion': 2,
            'dictionaries': [_resourceJson(resource)],
          }),
        );
        final entered = Completer<void>();
        final release = Completer<void>();
        var downloads = 0;
        final controller = SpellingSessionController(
          bundledRoot: catalogRoot.path,
          applicationSupportRoot: p.join(
            temporary.path,
            'cancel-startup-support',
          ),
          dictionaryStorageRoot: p.join(
            temporary.path,
            'cancel-startup-managed',
          ),
          coordinatorStarter: () async {
            entered.complete();
            await release.future;
            return SpellingCoordinator.start();
          },
          dictionaryDownloader: SpellingDictionaryDownloader(
            downloadFile:
                ({
                  required source,
                  required destination,
                  required expectedBytes,
                  required cancellation,
                  required onProgress,
                }) async {
                  downloads++;
                  await copyDownload(
                    source: source,
                    destination: destination,
                    expectedBytes: expectedBytes,
                    cancellation: cancellation,
                    onProgress: onProgress,
                  );
                },
          ),
        );
        addTearDown(controller.dispose);
        await controller.prepareSettings(null);
        final first = controller.installDictionary(resource.id);
        await entered.future;
        controller.cancelDictionaryInstallation();
        await expectLater(
          controller.installDictionary(resource.id),
          throwsA(isA<StateError>()),
        );
        release.complete();
        await first;
        expect(downloads, 0);
        expect(controller.dictionaryInstallStatus, isNull);
        expect(controller.catalog?.installedById(resource.id), isNull);
      },
    );
  });

  test(
    'aliased imports remain selectable across collision, restart, and removal',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'busymark-alias-import-',
      );
      addTearDown(() async {
        if (await temporary.exists()) await temporary.delete(recursive: true);
      });
      final fixture = await _createAliasedFixtureBundle(temporary);
      final support = p.join(temporary.path, 'support');
      final storage = p.join(temporary.path, 'dictionary-storage');
      var controller = SpellingSessionController(
        bundledRoot: fixture.bundle,
        applicationSupportRoot: support,
        dictionaryStorageRoot: storage,
        verifyDictionaryChecksums: false,
      );
      await controller.prepareSettings(null);
      expect(controller.catalog!.installedById('nl-AW')!.imported, isFalse);

      await controller.importDictionary(
        affPath: fixture.aff,
        dicPath: fixture.dic,
        languageId: 'nl-NL',
        displayLabel: 'Imported Dutch',
      );
      final imported = controller.catalog!.installedById('nl-NL')!;
      expect(imported.id, 'nl-NL');
      expect(imported.imported, isTrue);
      expect(
        controller.catalog!.entries.where((entry) => entry.id == 'nl-NL'),
        hasLength(1),
      );
      final input = SpellingSessionInput(
        buffer: DocumentBuffer.untitled(
          id: 'alias-import',
          name: 'alias.md',
          text: 'helo',
        ),
        workspace: null,
        settings: AppSettings.defaults().copyWith(
          defaultSpellingLanguage: 'nl-NL',
        ),
        documentKind: DocumentKind.markdown,
        markdownMode: MarkdownMode.commonMark,
      );
      controller.update(input);
      await _waitFor(
        () => controller.state.status == SpellingPresentationStatus.ready,
      );
      expect(controller.effectiveLanguage, 'nl-NL');
      expect(controller.misspellings.single.word, 'helo');
      controller.dispose();

      controller = SpellingSessionController(
        bundledRoot: fixture.bundle,
        applicationSupportRoot: support,
        dictionaryStorageRoot: storage,
        verifyDictionaryChecksums: false,
      );
      addTearDown(controller.dispose);
      controller.update(input.refreshed());
      await _waitFor(
        () => controller.state.status == SpellingPresentationStatus.ready,
      );
      expect(controller.catalog!.installedById('nl-NL')!.imported, isTrue);

      await controller.removeImportedDictionary('nl-NL');
      expect(
        controller.catalog!.installations.where(
          (installation) => installation.id == 'nl-NL',
        ),
        isEmpty,
      );
      expect(controller.catalog!.installedById('nl-AW')!.imported, isFalse);
      expect(controller.catalog!.installedById('nl-NL')!.id, 'nl-AW');
    },
  );

  test(
    'same-resource import collision is rejected before publication',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'busymark-import-collision-',
      );
      addTearDown(() async {
        if (await temporary.exists()) await temporary.delete(recursive: true);
      });
      final bundle = await _createFixtureBundle(temporary);
      final fixtureRoot = p.join(
        Directory.current.path,
        'packages',
        'busymark_spellcheck_native',
        'test',
        'fixtures',
      );
      final storage = p.join(temporary.path, 'dictionary-storage');
      final controller = SpellingSessionController(
        bundledRoot: bundle,
        applicationSupportRoot: p.join(temporary.path, 'support'),
        dictionaryStorageRoot: storage,
        verifyDictionaryChecksums: false,
      );
      addTearDown(controller.dispose);
      await controller.prepareSettings(null);

      await expectLater(
        controller.importDictionary(
          affPath: p.join(fixtureRoot, 'test.aff'),
          dicPath: p.join(fixtureRoot, 'test.dic'),
          languageId: 'en-Test',
          displayLabel: 'Imported Test English',
        ),
        throwsStateError,
      );
      expect(await _publishedDirectories(p.join(storage, 'imported')), isEmpty);
      expect(controller.catalog!.installedById('en-Test')!.imported, isFalse);
    },
  );

  test(
    'an import does not impersonate the downloadable resource row',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'busymark-import-first-ownership-',
      );
      addTearDown(() async {
        if (await temporary.exists()) await temporary.delete(recursive: true);
      });
      final bundle = await _createFixtureBundle(temporary);
      final fixtureRoot = p.join(
        Directory.current.path,
        'packages',
        'busymark_spellcheck_native',
        'test',
        'fixtures',
      );
      final storage = p.join(temporary.path, 'dictionary-storage');
      await Directory(p.join(storage, 'downloaded')).delete(recursive: true);
      final controller = SpellingSessionController(
        bundledRoot: bundle,
        applicationSupportRoot: p.join(temporary.path, 'support'),
        dictionaryStorageRoot: storage,
        verifyDictionaryChecksums: false,
        dictionaryDownloader: SpellingDictionaryDownloader(
          downloadFile:
              ({
                required source,
                required destination,
                required expectedBytes,
                required cancellation,
                required onProgress,
              }) async {
                final fixture = File(
                  p.join(
                    fixtureRoot,
                    source.path.endsWith('.aff') ? 'test.aff' : 'test.dic',
                  ),
                );
                await fixture.copy(destination.path);
                onProgress(expectedBytes);
              },
        ),
      );
      addTearDown(controller.dispose);
      await controller.prepareSettings(null);
      await controller.importDictionary(
        affPath: p.join(fixtureRoot, 'test.aff'),
        dicPath: p.join(fixtureRoot, 'test.dic'),
        languageId: 'en-Test',
        displayLabel: 'Local Test English',
      );

      final catalog = controller.catalog!;
      expect(catalog.installedById('en-Test')?.imported, isTrue);
      expect(
        catalog.installationForResource(
          'en-Test',
          kind: SpellingDictionaryInstallationKind.downloaded,
        ),
        isNull,
      );
      await controller.removeDownloadedDictionary('en-Test');
      expect(controller.catalog!.installedById('en-Test')?.imported, isTrue);
      await expectLater(
        controller.installDictionary('en-Test'),
        throwsStateError,
      );

      await controller.removeImportedDictionary('en-Test');
      expect(controller.catalog!.installedById('en-Test'), isNull);
      await controller.installDictionary('en-Test');
      final downloaded = controller.catalog!.installationForResource(
        'en-Test',
        kind: SpellingDictionaryInstallationKind.downloaded,
      );
      expect(downloaded, isNotNull);
      expect(downloaded!.imported, isFalse);
    },
  );

  test('invalid imported installation is removable by exact record', () async {
    final temporary = await Directory.systemTemp.createTemp(
      'busymark-invalid-import-',
    );
    addTearDown(() async {
      if (await temporary.exists()) await temporary.delete(recursive: true);
    });
    final bundle = await _createFixtureBundle(temporary);
    final storage = p.join(temporary.path, 'dictionary-storage');
    final broken = Directory(p.join(storage, 'imported', 'xx-Test'));
    await broken.create(recursive: true);
    await File(p.join(broken.path, 'manifest.json')).writeAsString(
      jsonEncode({
        'schemaVersion': 1,
        'kind': 'imported',
        'resourceId': 'xx-Test',
        'id': 'xx-Test',
        'locales': ['xx-Test'],
        'label': 'Broken import',
        'sourceRevision': 'local-import',
        'affPath': 'missing.aff',
        'dicPath': 'missing.dic',
        'affSha256': '0' * 64,
        'dicSha256': '0' * 64,
      }),
    );
    final controller = SpellingSessionController(
      bundledRoot: bundle,
      applicationSupportRoot: p.join(temporary.path, 'support'),
      dictionaryStorageRoot: storage,
      verifyDictionaryChecksums: false,
    );
    addTearDown(controller.dispose);
    await controller.prepareSettings(null);
    final invalid = controller.catalog!.invalidInstallations.singleWhere(
      (entry) => entry.id == 'xx-Test',
    );

    await controller.removeInvalidDictionary(invalid);

    expect(await broken.exists(), isFalse);
    expect(
      controller.catalog!.invalidInstallations.where(
        (entry) => entry.id == 'xx-Test',
      ),
      isEmpty,
    );
  });

  test(
    'invalid downloaded installation repairs through settings API',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'busymark-dictionary-repair-',
      );
      addTearDown(() async {
        if (await temporary.exists()) await temporary.delete(recursive: true);
      });
      final bundle = await _createFixtureBundle(temporary);
      final fixture = p.join(
        Directory.current.path,
        'packages',
        'busymark_spellcheck_native',
        'test',
        'fixtures',
      );
      final fixtureAff = File(p.join(fixture, 'test.aff'));
      final fixtureDic = File(p.join(fixture, 'test.dic'));
      final storage = p.join(temporary.path, 'dictionary-storage');
      await File(
        p.join(storage, 'downloaded', 'en-Test', 'dictionary.dic'),
      ).delete();
      var notifications = 0;
      final controller = SpellingSessionController(
        bundledRoot: bundle,
        applicationSupportRoot: p.join(temporary.path, 'support'),
        dictionaryStorageRoot: storage,
        verifyDictionaryChecksums: false,
        dictionaryDownloader: SpellingDictionaryDownloader(
          downloadFile:
              ({
                required source,
                required destination,
                required expectedBytes,
                required cancellation,
                required onProgress,
              }) async {
                cancellation.throwIfCancelled();
                final sourceFile = source.path.endsWith('.aff')
                    ? fixtureAff
                    : fixtureDic;
                final bytes = await sourceFile.readAsBytes();
                expect(bytes, hasLength(expectedBytes));
                await destination.writeAsBytes(bytes, flush: true);
                onProgress(bytes.length);
              },
        ),
      )..addListener(() => notifications++);
      addTearDown(controller.dispose);
      await controller.prepareSettings(null);
      expect(controller.catalog!.installedById('en-Test'), isNull);
      expect(controller.catalog!.invalidById('en-Test'), isNotNull);

      final beforeInstall = notifications;
      await controller.installDictionary('en-Test');

      expect(controller.dictionaryInstallStatus, isNull);
      expect(controller.catalog!.invalidById('en-Test'), isNull);
      expect(controller.catalog!.installedById('en-Test'), isNotNull);
      expect(notifications, greaterThan(beforeInstall));
    },
  );

  test('Ignore Once keeps its authored anchor across editor modes', () async {
    const source = 'helo hello helo\n';
    const snapshot = SpellingSnapshotIdentity(
      bufferId: 'mode-switch',
      contentRevision: 3,
      documentKind: DocumentKind.markdown,
      contextGeneration: 2,
    );
    final document = const MarkdownParser()
        .parse(
          filePath: '/tmp/mode-switch.md',
          source: source,
          mode: MarkdownMode.commonMark,
          validateLocalReferences: false,
        )
        .busyDocument;
    final coordinator = await SpellingCoordinator.start();
    addTearDown(coordinator.dispose);
    final context = _fixtureContext(project: 'ignore-once', revision: 0);

    await coordinator.checkNow(
      SpellingCheckRequest(
        snapshot: snapshot,
        engineContext: context,
        automatic: false,
        project: () async => const WysiwygSpellingProjector().project(
          document: document,
          languageId: 'en-Test',
          snapshot: snapshot,
          documentGeneration: 5,
        ),
      ),
    );
    final first = coordinator.misspellings.singleWhere(
      (occurrence) => occurrence.sourceStart == 0,
    );
    expect(coordinator.isCurrent(first), isTrue);
    coordinator.ignoreOnce(first);
    expect(coordinator.isCurrent(first), isFalse);
    expect(coordinator.annotations, hasLength(1));

    await coordinator.checkNow(
      SpellingCheckRequest(
        snapshot: snapshot,
        engineContext: context,
        automatic: false,
        project: () async => const MarkdownSpellingProjector().project(
          filePath: '/tmp/mode-switch.md',
          source: source,
          mode: MarkdownMode.commonMark,
          languageId: 'en-Test',
          snapshot: snapshot,
        ),
      ),
    );

    expect(coordinator.annotations, hasLength(1));
    expect(coordinator.annotations.single.start, source.lastIndexOf('helo'));
  });

  test(
    'source hit testing excludes formatting and link destination gaps',
    () async {
      const source = '**mispel**led [mispelled](destination)\n';
      const snapshot = SpellingSnapshotIdentity(
        bufferId: 'source-hit-segments',
        contentRevision: 1,
        documentKind: DocumentKind.markdown,
        contextGeneration: 1,
      );
      final coordinator = await SpellingCoordinator.start();
      addTearDown(coordinator.dispose);
      await coordinator.checkNow(
        SpellingCheckRequest(
          snapshot: snapshot,
          engineContext: _fixtureContext(project: 'source-hit', revision: 0),
          automatic: false,
          project: () async => const MarkdownSpellingProjector().project(
            filePath: '/tmp/source-hit.md',
            source: source,
            mode: MarkdownMode.commonMark,
            languageId: 'en-Test',
            snapshot: snapshot,
          ),
        ),
      );

      expect(coordinator.misspellings, hasLength(2));
      expect(coordinator.occurrenceAtSource(0), isNull);
      expect(coordinator.occurrenceAtSource(3)?.word, 'mispelled');
      expect(coordinator.occurrenceAtSource(8), isNull);
      expect(
        coordinator.occurrenceAtSource(source.indexOf('destination') + 2),
        isNull,
      );
      expect(
        coordinator.occurrenceAtSource(source.indexOf('[mispelled]') + 2)?.word,
        'mispelled',
      );
    },
  );

  test(
    'Ignore Once follows one transaction across edit, undo, redo, and tabs',
    () async {
      const bufferId = 'anchor-transactions';
      final coordinator = await SpellingCoordinator.start();
      addTearDown(coordinator.dispose);
      final context = _fixtureContext(project: 'anchors', revision: 0);

      Future<void> check(String source, int revision, {String id = bufferId}) {
        final snapshot = SpellingSnapshotIdentity(
          bufferId: id,
          contentRevision: revision,
          documentKind: DocumentKind.markdown,
          contextGeneration: 1,
        );
        return coordinator.checkNow(
          SpellingCheckRequest(
            snapshot: snapshot,
            engineContext: context,
            automatic: false,
            project: () async => MarkdownSpellingProjector().project(
              filePath: '/tmp/$id.md',
              source: source,
              mode: MarkdownMode.commonMark,
              languageId: 'en-Test',
              snapshot: snapshot,
            ),
          ),
        );
      }

      await check('helo hello helo', 1);
      coordinator.ignoreOnce(coordinator.misspellings.last);
      coordinator.translateSourceEdit(
        bufferId: bufferId,
        start: 0,
        oldEnd: 0,
        newEnd: 4,
      );
      await check('sun helo hello helo', 2);
      expect(coordinator.annotations.map((item) => item.start), [4]);

      coordinator.translateSourceEdit(
        bufferId: bufferId,
        start: 0,
        oldEnd: 4,
        newEnd: 0,
      );
      await check('helo hello helo', 3);
      expect(coordinator.annotations.map((item) => item.start), [0]);

      coordinator.translateSourceEdit(
        bufferId: bufferId,
        start: 0,
        oldEnd: 0,
        newEnd: 4,
      );
      await check('sun helo hello helo', 4);
      expect(coordinator.annotations.map((item) => item.start), [4]);
      coordinator.translateSourceEdit(
        bufferId: bufferId,
        start: 0,
        oldEnd: 4,
        newEnd: 0,
      );
      await check('helo hello helo', 5);

      coordinator.translateSourceEdit(
        bufferId: bufferId,
        start: 0,
        oldEnd: 4,
        newEnd: 5,
      );
      await check('hello hello helo', 6);
      expect(coordinator.annotations, isEmpty);

      await check('helo', 1, id: 'other-tab');
      await check('hello hello helo', 6);
      expect(coordinator.annotations, isEmpty);

      coordinator.invalidateBufferAnchors(bufferId);
      await check('hello hello helo', 7);
      expect(coordinator.annotations.single.start, 'hello hello '.length);
      coordinator.ignoreOnce(coordinator.misspellings.single);
      coordinator.closeBuffer(bufferId);
      await check('hello hello helo', 8);
      expect(coordinator.annotations, hasLength(1));
    },
  );

  test(
    'document ignores survive tab changes but not an actual close',
    () async {
      final coordinator = await SpellingCoordinator.start();
      addTearDown(coordinator.dispose);
      final context = _fixtureContext(project: 'ignore-lifecycle', revision: 0);
      const firstSnapshot = SpellingSnapshotIdentity(
        bufferId: 'first',
        contentRevision: 1,
        documentKind: DocumentKind.markdown,
        contextGeneration: 1,
      );
      const secondSnapshot = SpellingSnapshotIdentity(
        bufferId: 'second',
        contentRevision: 1,
        documentKind: DocumentKind.markdown,
        contextGeneration: 1,
      );

      Future<SpellingOccurrence> check(
        SpellingSnapshotIdentity snapshot,
      ) async {
        await coordinator.checkNow(
          SpellingCheckRequest(
            snapshot: snapshot,
            engineContext: context,
            automatic: false,
            project: () async => SpellingProjectionResult(
              runs: [_runFor('helo', snapshot: snapshot)],
              complete: true,
            ),
          ),
        );
        return coordinator.misspellings.single;
      }

      final first = await check(firstSnapshot);
      coordinator.ignoreAllInDocument(first);
      expect(coordinator.isCurrent(first), isFalse);

      await check(secondSnapshot);
      final returned = await check(firstSnapshot);
      expect(coordinator.isCurrent(returned), isFalse);

      coordinator.closeBuffer(firstSnapshot.bufferId);
      final reopened = await check(firstSnapshot);
      expect(coordinator.isCurrent(reopened), isTrue);
    },
  );

  test('a delayed suggestion cannot revive after language changes', () async {
    final delayed = Completer<List<String>>();
    final coordinator = await SpellingCoordinator.start(
      suggestionLookup: (_, _) => delayed.future,
    );
    addTearDown(coordinator.dispose);
    const oldSnapshot = SpellingSnapshotIdentity(
      bufferId: 'language-change',
      contentRevision: 4,
      documentKind: DocumentKind.markdown,
      contextGeneration: 1,
    );
    const newSnapshot = SpellingSnapshotIdentity(
      bufferId: 'language-change',
      contentRevision: 4,
      documentKind: DocumentKind.markdown,
      contextGeneration: 2,
    );
    final oldContext = _fixtureContext(
      project: 'language-change',
      revision: 0,
      languageId: 'en-Old',
    );
    final newContext = _fixtureContext(
      project: 'language-change',
      revision: 0,
      languageId: 'en-New',
    );

    await coordinator.checkNow(
      SpellingCheckRequest(
        snapshot: oldSnapshot,
        engineContext: oldContext,
        automatic: false,
        project: () async => SpellingProjectionResult(
          runs: [_runFor('helo', snapshot: oldSnapshot, languageId: 'en-Old')],
          complete: true,
        ),
      ),
    );
    final oldOccurrence = coordinator.misspellings.single;
    final oldSuggestions = coordinator.suggestions(
      oldOccurrence,
      context: oldContext,
    );

    await coordinator.checkNow(
      SpellingCheckRequest(
        snapshot: newSnapshot,
        engineContext: newContext,
        automatic: false,
        project: () async => SpellingProjectionResult(
          runs: [_runFor('helo', snapshot: newSnapshot, languageId: 'en-New')],
          complete: true,
        ),
      ),
    );
    final newOccurrence = coordinator.misspellings.single;
    delayed.complete(const ['hello']);

    await expectLater(oldSuggestions, throwsStateError);
    expect(coordinator.isCurrent(oldOccurrence), isFalse);
    expect(coordinator.isCurrent(newOccurrence), isTrue);
    expect(oldOccurrence.id, isNot(newOccurrence.id));
  });

  test(
    'a manual request waits for its own result while a check runs',
    () async {
      final coordinator = await SpellingCoordinator.start();
      addTearDown(coordinator.dispose);
      final firstProjection = Completer<SpellingProjectionResult>();
      var firstProjectionStarted = false;
      const firstSnapshot = SpellingSnapshotIdentity(
        bufferId: 'manual-wait',
        contentRevision: 1,
        documentKind: DocumentKind.markdown,
        contextGeneration: 1,
      );
      const secondSnapshot = SpellingSnapshotIdentity(
        bufferId: 'manual-wait',
        contentRevision: 2,
        documentKind: DocumentKind.markdown,
        contextGeneration: 1,
      );
      final context = _fixtureContext(project: 'manual-wait', revision: 0);

      final first = coordinator.checkNow(
        SpellingCheckRequest(
          snapshot: firstSnapshot,
          engineContext: context,
          automatic: false,
          project: () {
            firstProjectionStarted = true;
            return firstProjection.future;
          },
        ),
      );
      await _waitFor(() => firstProjectionStarted);
      var secondCompleted = false;
      final second = coordinator
          .checkNow(
            SpellingCheckRequest(
              snapshot: secondSnapshot,
              engineContext: context,
              automatic: false,
              project: () async => SpellingProjectionResult(
                runs: [_runFor('helo', snapshot: secondSnapshot)],
                complete: true,
              ),
            ),
          )
          .whenComplete(() => secondCompleted = true);

      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(secondCompleted, isFalse);
      firstProjection.complete(
        SpellingProjectionResult(
          runs: [_runFor('hello', snapshot: firstSnapshot)],
          complete: true,
        ),
      );
      await Future.wait([first, second]);

      expect(secondCompleted, isTrue);
      expect(coordinator.state.status, SpellingPresentationStatus.ready);
      expect(coordinator.misspellings.single.word, 'helo');
      expect(coordinator.misspellings.single.run.snapshot, secondSnapshot);
    },
  );

  test('checks in bounded batches and reuses unchanged run results', () async {
    final coordinator = await SpellingCoordinator.start();
    addTearDown(coordinator.dispose);
    final context = _fixtureContext(project: 'progressive', revision: 0);
    final publications = <({SpellingPresentationStatus status, int count})>[];
    void listen() => publications.add((
      status: coordinator.state.status,
      count: coordinator.state.occurrences.length,
    ));
    coordinator.addListener(listen);
    addTearDown(() => coordinator.removeListener(listen));

    List<SpellingProseRun> runs(SpellingSnapshotIdentity snapshot) => [
      for (var index = 0; index < 25; index++)
        SpellingProseRun(
          id: 'progressive-$index',
          text: 'helo',
          languageId: 'en-Test',
          atoms: const [],
          target: const SpellingSourceTarget(filePath: '/tmp/progressive.md'),
          snapshot: snapshot,
        ),
    ];

    const firstSnapshot = SpellingSnapshotIdentity(
      bufferId: 'progressive',
      contentRevision: 1,
      documentKind: DocumentKind.markdown,
      contextGeneration: 1,
    );
    await coordinator.checkNow(
      SpellingCheckRequest(
        snapshot: firstSnapshot,
        engineContext: context,
        automatic: false,
        project: () async =>
            SpellingProjectionResult(runs: runs(firstSnapshot), complete: true),
      ),
    );
    expect(coordinator.misspellings, hasLength(25));
    expect(
      publications.any(
        (state) =>
            state.status == SpellingPresentationStatus.checking &&
            state.count > 0 &&
            state.count < 25,
      ),
      isTrue,
    );

    publications.clear();
    const secondSnapshot = SpellingSnapshotIdentity(
      bufferId: 'progressive',
      contentRevision: 2,
      documentKind: DocumentKind.markdown,
      contextGeneration: 1,
    );
    await coordinator.checkNow(
      SpellingCheckRequest(
        snapshot: secondSnapshot,
        engineContext: context,
        automatic: false,
        project: () async => SpellingProjectionResult(
          runs: runs(secondSnapshot),
          complete: true,
        ),
      ),
    );

    expect(coordinator.misspellings, hasLength(25));
    expect(
      publications.any(
        (state) =>
            state.status == SpellingPresentationStatus.checking &&
            state.count == 25,
      ),
      isTrue,
    );
  });

  test('cached runs cover the complete checked text across edits', () async {
    final coordinator = await SpellingCoordinator.start();
    addTearDown(coordinator.dispose);
    final context = _fixtureContext(project: 'cache-coverage', revision: 0);

    Future<void> check(
      String source,
      int revision,
      List<String> expected,
    ) async {
      final snapshot = SpellingSnapshotIdentity(
        bufferId: 'cache-coverage',
        contentRevision: revision,
        documentKind: DocumentKind.markdown,
        contextGeneration: 1,
      );
      await coordinator.checkNow(
        SpellingCheckRequest(
          snapshot: snapshot,
          engineContext: context,
          automatic: false,
          project: () async => const MarkdownSpellingProjector().project(
            filePath: '/tmp/cache-coverage.md',
            source: source,
            mode: MarkdownMode.commonMark,
            languageId: 'en-Test',
            snapshot: snapshot,
          ),
        ),
      );
      expect(coordinator.state.complete, isTrue);
      expect(
        coordinator.misspellings.map((item) => item.word),
        expected,
        reason: source,
      );
      for (final occurrence in coordinator.misspellings) {
        expect(
          source.substring(occurrence.sourceStart!, occurrence.sourceEnd!),
          occurrence.word,
        );
      }
    }

    await check('hello `code`wrld', 1, ['wrld']);
    await check('hello wrld', 2, ['wrld']);
    await check('hello `code`wrld', 3, ['wrld']);
    await check('hello wrld', 4, ['wrld']);
  });

  test(
    'a NUL suffix cannot complete checking and recovers after correction',
    () async {
      final coordinator = await SpellingCoordinator.start();
      addTearDown(coordinator.dispose);
      final context = _fixtureContext(project: 'nul-document', revision: 0);
      Future<void> check(String text, int revision) {
        final snapshot = SpellingSnapshotIdentity(
          bufferId: 'nul-document',
          contentRevision: revision,
          documentKind: DocumentKind.markdown,
          contextGeneration: 1,
        );
        return coordinator.checkNow(
          SpellingCheckRequest(
            snapshot: snapshot,
            engineContext: context,
            automatic: false,
            project: () async => SpellingProjectionResult(
              runs: [_runFor(text, snapshot: snapshot)],
              complete: true,
            ),
          ),
        );
      }

      await check('hello\u0000wrld', 1);
      expect(coordinator.state.complete, isFalse);
      expect(coordinator.state.status, SpellingPresentationStatus.incomplete);
      await check('hello wrld', 2);
      expect(coordinator.state.complete, isTrue);
      expect(coordinator.misspellings.single.word, 'wrld');
      await check('hello helo', 3);
      expect(coordinator.misspellings.single.word, 'helo');
    },
  );

  test('project initialization publishes only the latest owner', () async {
    for (final completeLatestFirst in [true, false]) {
      final temporary = await Directory.systemTemp.createTemp(
        'busymark-project-race-',
      );
      addTearDown(() async {
        if (await temporary.exists()) await temporary.delete(recursive: true);
      });
      final bundle = await _createFixtureBundle(temporary);
      final firstRoot = p.join(temporary.path, 'first');
      final secondRoot = p.join(temporary.path, 'second');
      await Directory(firstRoot).create();
      await Directory(secondRoot).create();
      final firstRead = Completer<SpellingWordStoreSnapshot>();
      final secondRead = Completer<SpellingWordStoreSnapshot>();
      var firstStarted = false;
      var secondStarted = false;
      final controller = SpellingSessionController(
        bundledRoot: bundle,
        applicationSupportRoot: p.join(temporary.path, 'support'),
        dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
        verifyDictionaryChecksums: false,
        wordStoreReader: (store) {
          if (!store.projectStore) return store.read();
          if (p.isWithin(firstRoot, store.filePath)) {
            firstStarted = true;
            return firstRead.future;
          }
          secondStarted = true;
          return secondRead.future;
        },
      );
      addTearDown(controller.dispose);
      final settings = AppSettings.defaults().copyWith(
        defaultSpellingLanguage: 'en-Test',
      );

      controller.update(
        _sessionInput(
          id: 'first-buffer',
          root: firstRoot,
          text: 'FirstProjectWord',
          settings: settings,
        ),
      );
      await _waitFor(() => firstStarted);
      controller.update(
        _sessionInput(
          id: 'second-buffer',
          root: secondRoot,
          text: 'SecondProjectWord',
          settings: settings,
        ),
      );
      await _waitFor(() => secondStarted);
      final firstSnapshot = _wordSnapshot('FirstProjectWord');
      final secondSnapshot = _wordSnapshot('SecondProjectWord');
      if (completeLatestFirst) {
        secondRead.complete(secondSnapshot);
        firstRead.complete(firstSnapshot);
      } else {
        firstRead.complete(firstSnapshot);
        secondRead.complete(secondSnapshot);
      }
      await _waitFor(
        () => controller.state.status == SpellingPresentationStatus.ready,
      );

      expect(controller.projectWords.wordsFor('en-Test'), [
        'SecondProjectWord',
      ]);
      expect(controller.misspellings, isEmpty);
      controller.dispose();
    }
  });

  test(
    'older same-project Settings read cannot undo a newer snapshot',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'busymark-project-refresh-order-',
      );
      addTearDown(() => temporary.delete(recursive: true));
      final bundle = await _createFixtureBundle(temporary);
      final root = p.join(temporary.path, 'project');
      await Directory(root).create();
      final input = _sessionInput(
        id: 'project-refresh-order',
        root: root,
        text: 'BusyBrand',
        settings: AppSettings.defaults().copyWith(
          defaultSpellingLanguage: 'en-Test',
        ),
      );
      final readEntered = Completer<void>();
      final readRelease = Completer<void>();
      var delayNext = false;
      final controller = SpellingSessionController(
        bundledRoot: bundle,
        applicationSupportRoot: p.join(temporary.path, 'support'),
        dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
        verifyDictionaryChecksums: false,
        wordStoreReader: (store) async {
          final snapshot = await store.read();
          if (store.projectStore && delayNext) {
            delayNext = false;
            readEntered.complete();
            await readRelease.future;
          }
          return snapshot;
        },
      );
      addTearDown(controller.dispose);
      await controller.prepareSettings(input.workspace);
      delayNext = true;
      final older = controller.prepareSettings(input.workspace);
      await readEntered.future;
      final store = SpellingWordStore(
        filePath: p.join(root, '.busymark', 'spelling.json'),
        projectStore: true,
      );
      await store.addWord('en-Test', 'BusyBrand');
      await store.setProjectLanguage('en-Test');
      await controller.prepareSettings(input.workspace);
      expect(controller.projectWords.wordsFor('en-Test'), ['BusyBrand']);
      expect(controller.projectWords.projectLanguage, 'en-Test');
      readRelease.complete();
      await older;
      expect(controller.projectWords.wordsFor('en-Test'), ['BusyBrand']);
      expect(controller.projectWords.projectLanguage, 'en-Test');
      expect((await store.read()).wordsFor('en-Test'), ['BusyBrand']);
      await controller.checkNow(input);
      expect(controller.misspellings, isEmpty);
    },
  );

  test('older project watcher read cannot undo Settings publication', () async {
    final temporary = await Directory.systemTemp.createTemp(
      'busymark-project-watcher-order-',
    );
    addTearDown(() => temporary.delete(recursive: true));
    final bundle = await _createFixtureBundle(temporary);
    final root = p.join(temporary.path, 'project');
    await Directory(root).create();
    final input = _sessionInput(
      id: 'project-watcher-order',
      root: root,
      text: 'BusyBrand',
      settings: AppSettings.defaults().copyWith(
        defaultSpellingLanguage: 'en-Test',
      ),
    );
    final readEntered = Completer<void>();
    final readRelease = Completer<void>();
    var delayNext = false;
    final controller = SpellingSessionController(
      bundledRoot: bundle,
      applicationSupportRoot: p.join(temporary.path, 'support'),
      dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
      verifyDictionaryChecksums: false,
      wordStoreReader: (store) async {
        final snapshot = await store.read();
        if (store.projectStore && delayNext) {
          delayNext = false;
          readEntered.complete();
          await readRelease.future;
        }
        return snapshot;
      },
    );
    addTearDown(controller.dispose);
    await controller.prepareSettings(input.workspace);
    final store = SpellingWordStore(
      filePath: p.join(root, '.busymark', 'spelling.json'),
      projectStore: true,
    );
    delayNext = true;
    await store.addWord('en-Test', 'OldWord');
    await readEntered.future;
    await const AtomicFileWriter().writeBytes(
      store.filePath,
      utf8.encode(
        '${jsonEncode({
          'schemaVersion': 1,
          'revision': 1,
          'projectLanguage': 'en-Test',
          'words': {
            'en-Test': [
              {'key': 'busybrand', 'display': 'BusyBrand'},
            ],
          },
        })}\n',
      ),
      overwrite: true,
    );
    await controller.prepareSettings(input.workspace);
    expect(controller.projectWords.wordsFor('en-Test'), ['BusyBrand']);
    readRelease.complete();
    await Future<void>.delayed(Duration.zero);
    expect(controller.projectWords.wordsFor('en-Test'), ['BusyBrand']);
    expect(controller.projectWords.projectLanguage, 'en-Test');
    final persisted = await store.read();
    expect(persisted.wordsFor('en-Test'), ['BusyBrand']);
    expect(persisted.projectLanguage, 'en-Test');
    await controller.checkNow(input);
    expect(controller.misspellings, isEmpty);
  });

  test('project read begun during a mutation cannot undo its result', () async {
    for (final changeLanguage in [false, true]) {
      final temporary = await Directory.systemTemp.createTemp(
        'busymark-project-mutation-refresh-',
      );
      addTearDown(() => temporary.delete(recursive: true));
      final bundle = await _createFixtureBundle(temporary);
      final root = p.join(temporary.path, 'project');
      await Directory(root).create();
      final filePath = p.join(root, '.busymark', 'spelling.json');
      final external = SpellingWordStore(
        filePath: filePath,
        projectStore: true,
      );
      await external.addWord('en-Test', 'BusyBrand');
      final writer = _GatedSpellingAtomicFileWriter();
      final readEntered = Completer<void>();
      final readRelease = Completer<void>();
      var holdRead = false;
      final controller = SpellingSessionController(
        bundledRoot: bundle,
        applicationSupportRoot: p.join(temporary.path, 'support'),
        dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
        verifyDictionaryChecksums: false,
        wordStoreFactory: ({required filePath, required projectStore}) =>
            SpellingWordStore(
              filePath: filePath,
              projectStore: projectStore,
              writer: projectStore ? writer : const AtomicFileWriter(),
            ),
        wordStoreReader: (store) async {
          final snapshot = await store.read();
          if (store.projectStore && holdRead) {
            holdRead = false;
            readEntered.complete();
            await readRelease.future;
          }
          return snapshot;
        },
      );
      addTearDown(controller.dispose);
      final input = _sessionInput(
        id: 'project-mutation-refresh',
        root: root,
        text: 'BusyBrand',
        settings: AppSettings.defaults().copyWith(
          defaultSpellingLanguage: changeLanguage ? 'fr-CA' : 'en-Test',
        ),
      );
      await controller.prepareSettings(input.workspace);
      writer.holdNextWrite();
      final mutation = changeLanguage
          ? controller.setProjectLanguage('en-Test')
          : controller.removeProjectWord('en-Test', 'BusyBrand');
      await writer.entered.future;
      holdRead = true;
      final refresh = controller.prepareSettings(input.workspace);
      await readEntered.future;
      writer.release.complete();
      await mutation;
      readRelease.complete();
      await refresh;
      final words = controller.projectWords;
      expect(words.wordsFor('en-Test').isEmpty, !changeLanguage);
      expect(words.projectLanguage, changeLanguage ? 'en-Test' : null);
      final persisted = await external.read();
      expect(persisted.wordsFor('en-Test').isEmpty, !changeLanguage);
      expect(persisted.projectLanguage, changeLanguage ? 'en-Test' : null);
      await controller.checkNow(input);
      expect(controller.misspellings.isEmpty, changeLanguage);
      expect(controller.effectiveLanguage, 'en-Test');
    }
  });

  test(
    'superseded project conflict read preserves newer state and error',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'busymark-project-conflict-refresh-',
      );
      addTearDown(() => temporary.delete(recursive: true));
      final bundle = await _createFixtureBundle(temporary);
      final root = p.join(temporary.path, 'project');
      await Directory(root).create();
      final filePath = p.join(root, '.busymark', 'spelling.json');
      final recoveryPath = p.join(temporary.path, 'preserved-project.json');
      final writer = _ToggleFailAtomicFileWriter();
      final readEntered = Completer<void>();
      final readRelease = Completer<void>();
      var holdNextRead = false;
      final controller = SpellingSessionController(
        bundledRoot: bundle,
        applicationSupportRoot: p.join(temporary.path, 'support'),
        dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
        verifyDictionaryChecksums: false,
        wordStoreFactory: ({required filePath, required projectStore}) =>
            SpellingWordStore(
              filePath: filePath,
              projectStore: projectStore,
              writer: projectStore ? writer : const AtomicFileWriter(),
            ),
        wordStoreReader: (store) async {
          final snapshot = await store.read();
          if (store.projectStore && holdNextRead) {
            holdNextRead = false;
            readEntered.complete();
            await readRelease.future;
          }
          return snapshot;
        },
      );
      addTearDown(controller.dispose);
      final input = _sessionInput(
        id: 'project-conflict-refresh',
        root: root,
        text: 'BusyBrand',
        settings: AppSettings.defaults().copyWith(
          defaultSpellingLanguage: 'en-Test',
        ),
      );
      await controller.prepareSettings(input.workspace);
      writer
        ..conflictRecoveryPath = recoveryPath
        ..conflictDestinationBytes = utf8.encode(
          '${jsonEncode({
            'schemaVersion': 1,
            'revision': 77,
            'projectLanguage': 'en-Test',
            'words': {
              'en-Test': [
                {'key': 'external', 'display': 'external'},
              ],
            },
          })}\n',
        );
      holdNextRead = true;
      final mutation = controller.removeProjectWord('en-Test', 'BusyBrand');
      final conflict = expectLater(
        mutation,
        throwsA(
          isA<AtomicFileChangedException>().having(
            (error) => error.recoveryPath,
            'recoveryPath',
            recoveryPath,
          ),
        ),
      );
      await readEntered.future;
      final external = SpellingWordStore(
        filePath: filePath,
        projectStore: true,
      );
      await external.addWord('en-Test', 'BusyBrand');
      await controller.prepareSettings(input.workspace);
      expect(controller.projectWords.wordsFor('en-Test'), [
        'BusyBrand',
        'external',
      ]);
      readRelease.complete();
      await conflict;
      expect(controller.projectWords.wordsFor('en-Test'), [
        'BusyBrand',
        'external',
      ]);
      expect(controller.projectWords.projectLanguage, 'en-Test');
      expect((await external.read()).wordsFor('en-Test'), [
        'BusyBrand',
        'external',
      ]);
    },
  );

  test('superseded project watcher error cannot replace valid state', () async {
    final temporary = await Directory.systemTemp.createTemp(
      'busymark-project-watcher-error-',
    );
    addTearDown(() => temporary.delete(recursive: true));
    final bundle = await _createFixtureBundle(temporary);
    final root = p.join(temporary.path, 'project');
    await Directory(root).create();
    final input = _sessionInput(
      id: 'project-watcher-error',
      root: root,
      text: 'BusyBrand',
      settings: AppSettings.defaults().copyWith(
        defaultSpellingLanguage: 'en-Test',
      ),
    );
    final entered = Completer<void>();
    final release = Completer<void>();
    var staleErrorNext = false;
    var currentErrorNext = false;
    final controller = SpellingSessionController(
      bundledRoot: bundle,
      applicationSupportRoot: p.join(temporary.path, 'support'),
      dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
      verifyDictionaryChecksums: false,
      wordStoreReader: (store) async {
        final snapshot = await store.read();
        if (store.projectStore && staleErrorNext) {
          staleErrorNext = false;
          entered.complete();
          await release.future;
          throw StateError('superseded project read');
        }
        if (store.projectStore && currentErrorNext) {
          currentErrorNext = false;
          throw StateError('current project read');
        }
        return snapshot;
      },
    );
    addTearDown(controller.dispose);
    await controller.prepareSettings(input.workspace);
    final external = SpellingWordStore(
      filePath: p.join(root, '.busymark', 'spelling.json'),
      projectStore: true,
    );
    staleErrorNext = true;
    await external.addWord('en-Test', 'OldWord');
    await entered.future;
    await external.addWord('en-Test', 'BusyBrand');
    await controller.prepareSettings(input.workspace);
    expect(controller.projectWords.wordsFor('en-Test'), [
      'BusyBrand',
      'OldWord',
    ]);
    release.complete();
    await Future<void>.delayed(Duration.zero);
    expect(controller.state.status, isNot(SpellingPresentationStatus.failure));
    expect(controller.projectWords.wordsFor('en-Test'), [
      'BusyBrand',
      'OldWord',
    ]);
    currentErrorNext = true;
    await external.addWord('en-Test', 'AnotherWord');
    await _waitFor(
      () => controller.state.status == SpellingPresentationStatus.failure,
    );
    expect(controller.state.message, contains('current project read'));
  });

  test('project watcher recovers after identical dictionary repair', () async {
    final temporary = await Directory.systemTemp.createTemp(
      'busymark-project-repair-',
    );
    addTearDown(() => temporary.delete(recursive: true));
    final bundle = await _createFixtureBundle(temporary);
    final root = p.join(temporary.path, 'project');
    await Directory(root).create();
    final filePath = p.join(root, '.busymark', 'spelling.json');
    final external = SpellingWordStore(filePath: filePath, projectStore: true);
    await external.addWord('en-Test', 'BusyBrand');
    final validBytes = await File(filePath).readAsString();
    final controller = SpellingSessionController(
      bundledRoot: bundle,
      applicationSupportRoot: p.join(temporary.path, 'support'),
      dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
      verifyDictionaryChecksums: false,
    );
    addTearDown(controller.dispose);
    final input = _sessionInput(
      id: 'project-repair',
      root: root,
      text: 'BusyBrand',
      settings: AppSettings.defaults().copyWith(
        defaultSpellingLanguage: 'en-Test',
      ),
    );
    controller.update(input);
    await _waitFor(
      () => controller.state.status == SpellingPresentationStatus.ready,
    );
    expect(controller.misspellings, isEmpty);
    await File(filePath).writeAsString('{ malformed', flush: true);
    await _waitFor(
      () => controller.state.status == SpellingPresentationStatus.failure,
    );
    expect(controller.state.message, contains('FormatException'));
    await File(filePath).writeAsString(validBytes, flush: true);
    await _waitFor(
      () => controller.state.status == SpellingPresentationStatus.ready,
    );
    expect(controller.state.complete, isTrue);
    expect(controller.projectWords.wordsFor('en-Test'), ['BusyBrand']);
    expect(controller.misspellings, isEmpty);
    expect(await File(filePath).readAsString(), validBytes);
  });

  test(
    'project repair recovers a later failed preparation at latest revision',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'busymark-project-preparation-repair-',
      );
      addTearDown(() => temporary.delete(recursive: true));
      final bundle = await _createFixtureBundle(temporary);
      final root = p.join(temporary.path, 'project');
      await Directory(root).create();
      final filePath = p.join(root, '.busymark', 'spelling.json');
      final external = SpellingWordStore(
        filePath: filePath,
        projectStore: true,
      );
      await external.addWord('en-Test', 'BusyBrand');
      await external.setProjectLanguage('en-Test');
      final validBytes = await File(filePath).readAsString();
      var failedProjectReads = 0;
      final controller = SpellingSessionController(
        bundledRoot: bundle,
        applicationSupportRoot: p.join(temporary.path, 'support'),
        dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
        verifyDictionaryChecksums: false,
        wordStoreReader: (store) async {
          try {
            return await store.read();
          } on FormatException {
            if (store.projectStore) failedProjectReads++;
            rethrow;
          }
        },
      );
      addTearDown(controller.dispose);
      SpellingSessionInput input(String text, int revision) => _sessionInput(
        id: 'project-preparation-repair',
        root: root,
        text: text,
        revision: revision,
        settings: AppSettings.defaults(),
      );
      controller.update(input('BusyBrand', 0));
      await _waitFor(
        () => controller.state.status == SpellingPresentationStatus.ready,
      );
      await File(filePath).writeAsString('{ malformed', flush: true);
      await _waitFor(
        () => controller.state.status == SpellingPresentationStatus.failure,
      );
      expect(failedProjectReads, greaterThanOrEqualTo(1));
      final watcherFailure = controller.state;
      controller.update(input('BusyBrand wrld', 1));
      await _waitFor(
        () =>
            controller.state.status == SpellingPresentationStatus.failure &&
            !identical(controller.state, watcherFailure),
      );
      expect(failedProjectReads, greaterThanOrEqualTo(2));
      expect(controller.state.message, contains('FormatException'));
      await File(filePath).writeAsString(validBytes, flush: true);
      await _waitFor(
        () => controller.state.status == SpellingPresentationStatus.ready,
      );
      expect(controller.state.complete, isTrue);
      expect(controller.projectWords.wordsFor('en-Test'), ['BusyBrand']);
      expect(controller.projectWords.projectLanguage, 'en-Test');
      expect(controller.effectiveLanguage, 'en-Test');
      expect(controller.misspellings.map((entry) => entry.word), ['wrld']);
      expect(controller.misspellings.single.run.snapshot.contentRevision, 1);
      expect(await File(filePath).readAsString(), validBytes);
    },
  );

  test(
    'project reread does not clear an unrelated personal read failure',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'busymark-unrelated-project-repair-',
      );
      addTearDown(() => temporary.delete(recursive: true));
      final bundle = await _createFixtureBundle(temporary);
      final root = p.join(temporary.path, 'project');
      await Directory(root).create();
      var failPersonalRead = false;
      final controller = SpellingSessionController(
        bundledRoot: bundle,
        applicationSupportRoot: p.join(temporary.path, 'support'),
        dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
        verifyDictionaryChecksums: false,
        wordStoreReader: (store) {
          if (!store.projectStore && failPersonalRead) {
            throw StateError('unrelated personal read failure');
          }
          return store.read();
        },
      );
      addTearDown(controller.dispose);
      final input = _sessionInput(
        id: 'unrelated-project-repair',
        root: root,
        text: 'wrld',
        settings: AppSettings.defaults().copyWith(
          defaultSpellingLanguage: 'en-Test',
        ),
      );
      controller.update(input);
      await _waitFor(
        () => controller.state.status == SpellingPresentationStatus.ready,
      );
      failPersonalRead = true;
      await controller.checkNow(input);
      expect(controller.state.status, SpellingPresentationStatus.failure);
      expect(
        controller.state.message,
        contains('unrelated personal read failure'),
      );
      failPersonalRead = false;
      await controller.prepareSettings(input.workspace);
      expect(controller.state.status, SpellingPresentationStatus.failure);
      expect(
        controller.state.message,
        contains('unrelated personal read failure'),
      );
    },
  );

  test(
    'failed personal initialization retries after repair and shares first load',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'busymark-personal-retry-',
      );
      addTearDown(() => temporary.delete(recursive: true));
      final bundle = await _createFixtureBundle(temporary);
      final support = p.join(temporary.path, 'support');
      final gate = Completer<void>();
      var reads = 0;
      var fail = true;
      final controller = SpellingSessionController(
        bundledRoot: bundle,
        applicationSupportRoot: support,
        dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
        verifyDictionaryChecksums: false,
        wordStoreReader: (store) async {
          if (!store.projectStore) {
            reads++;
            if (reads == 1) await gate.future;
            if (fail) throw const FormatException('Malformed personal words');
          }
          return store.read();
        },
      );
      addTearDown(controller.dispose);
      final first = controller.prepareSettings(null);
      final concurrent = controller.prepareSettings(null);
      await _waitFor(() => reads == 1);
      gate.complete();
      await expectLater(first, throwsA(isA<FormatException>()));
      await expectLater(concurrent, throwsA(isA<FormatException>()));
      expect(reads, 1);

      fail = false;
      await SpellingWordStore(
        filePath: p.join(support, 'spelling', 'personal.json'),
      ).addWord('en-Test', 'RepairedWord');
      await controller.prepareSettings(null);
      expect(reads, 2);
      expect(controller.personalWords.wordsFor('en-Test'), ['RepairedWord']);
    },
  );

  test('explicit checks and Settings refresh external personal words', () async {
    final temporary = await Directory.systemTemp.createTemp(
      'busymark-personal-fresh-',
    );
    addTearDown(() => temporary.delete(recursive: true));
    final bundle = await _createFixtureBundle(temporary);
    final support = p.join(temporary.path, 'support');
    final personalPath = p.join(support, 'spelling', 'personal.json');
    SpellingSessionController controller() => SpellingSessionController(
      bundledRoot: bundle,
      applicationSupportRoot: support,
      dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
      verifyDictionaryChecksums: false,
    );
    final first = controller();
    final second = controller();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    final input = _sessionInput(
      id: 'shared-personal',
      root: temporary.path,
      text: 'BusyBrand',
      settings: AppSettings.defaults().copyWith(
        defaultSpellingLanguage: 'en-Test',
      ),
    );
    await first.checkNow(input);
    await second.checkNow(input);
    expect(
      first.state.status,
      SpellingPresentationStatus.ready,
      reason: first.state.message,
    );
    expect(
      second.state.status,
      SpellingPresentationStatus.ready,
      reason: second.state.message,
    );
    expect(first.misspellings.single.word, 'BusyBrand');
    await first.addPersonalWord(first.misspellings.single);
    await second.checkNow(input);
    expect(second.misspellings, isEmpty);
    expect(second.personalWords.wordsFor('en-Test'), ['BusyBrand']);
    await first.removePersonalWord('en-Test', 'BusyBrand');
    await second.checkNow(input);
    expect(second.misspellings.single.word, 'BusyBrand');

    await SpellingWordStore(
      filePath: personalPath,
    ).addWord('en-Test', 'BusyBrand');
    await second.prepareSettings(input.workspace);
    expect(second.personalWords.wordsFor('en-Test'), ['BusyBrand']);
    await const AtomicFileWriter().writeBytes(
      personalPath,
      utf8.encode(
        '${jsonEncode({'schemaVersion': 1, 'revision': second.personalWords.revision, 'words': {}})}\n',
      ),
      overwrite: true,
    );
    await second.checkNow(input);
    expect(second.misspellings.single.word, 'BusyBrand');
  });

  test('late personal refresh cannot undo a newer local mutation', () async {
    final temporary = await Directory.systemTemp.createTemp(
      'busymark-personal-race-',
    );
    addTearDown(() => temporary.delete(recursive: true));
    final bundle = await _createFixtureBundle(temporary);
    final support = p.join(temporary.path, 'support');
    final store = SpellingWordStore(
      filePath: p.join(support, 'spelling', 'personal.json'),
    );
    await store.addWord('en-Test', 'BusyBrand');
    final gate = Completer<SpellingWordStoreSnapshot>();
    var reads = 0;
    final controller = SpellingSessionController(
      bundledRoot: bundle,
      applicationSupportRoot: support,
      dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
      verifyDictionaryChecksums: false,
      wordStoreReader: (candidate) {
        if (!candidate.projectStore && ++reads == 2) return gate.future;
        return candidate.read();
      },
    );
    addTearDown(controller.dispose);
    await controller.prepareSettings(null);
    final stale = controller.personalWords;
    final refreshing = controller.prepareSettings(null);
    await _waitFor(() => reads == 2);
    await controller.removePersonalWord('en-Test', 'BusyBrand');
    gate.complete(stale);
    await refreshing;
    expect(controller.personalWords.wordsFor('en-Test'), isEmpty);
    expect((await store.read()).wordsFor('en-Test'), isEmpty);
  });

  test(
    'refresh begun during a personal mutation cannot undo its result',
    () async {
      for (final removing in [true, false]) {
        final temporary = await Directory.systemTemp.createTemp(
          'busymark-personal-overlap-',
        );
        addTearDown(() => temporary.delete(recursive: true));
        final bundle = await _createFixtureBundle(temporary);
        final support = p.join(temporary.path, 'support');
        final store = SpellingWordStore(
          filePath: p.join(support, 'spelling', 'personal.json'),
        );
        if (removing) await store.addWord('en-Test', 'BusyBrand');
        final writer = _GatedSpellingAtomicFileWriter();
        final readRelease = Completer<void>();
        final readEntered = Completer<void>();
        var holdRead = false;
        final controller = SpellingSessionController(
          bundledRoot: bundle,
          applicationSupportRoot: support,
          dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
          verifyDictionaryChecksums: false,
          wordStoreFactory: ({required filePath, required projectStore}) =>
              SpellingWordStore(
                filePath: filePath,
                projectStore: projectStore,
                writer: writer,
              ),
          wordStoreReader: (candidate) async {
            final snapshot = await candidate.read();
            if (holdRead && !candidate.projectStore) {
              readEntered.complete();
              await readRelease.future;
            }
            return snapshot;
          },
        );
        addTearDown(controller.dispose);
        final input = _sessionInput(
          id: 'overlap',
          root: temporary.path,
          text: 'BusyBrand',
          settings: AppSettings.defaults().copyWith(
            defaultSpellingLanguage: 'en-Test',
          ),
        );
        await controller.checkNow(input);
        expect(controller.misspellings.isEmpty, removing);
        writer.holdNextWrite();
        final mutation = removing
            ? controller.removePersonalWord('en-Test', 'BusyBrand')
            : controller.addPersonalWord(controller.misspellings.single);
        await writer.entered.future;
        holdRead = true;
        final refresh = controller.prepareSettings(null);
        await readEntered.future;
        holdRead = false;
        writer.release.complete();
        await mutation;
        readRelease.complete();
        await refresh;
        expect(controller.personalWords.wordsFor('en-Test').isEmpty, removing);
        expect((await store.read()).wordsFor('en-Test').isEmpty, removing);
        await controller.checkNow(input);
        expect(controller.misspellings.isEmpty, !removing);
      }
    },
  );

  test(
    'an older personal refresh cannot replace a newer publication',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'busymark-personal-refresh-order-',
      );
      addTearDown(() => temporary.delete(recursive: true));
      final bundle = await _createFixtureBundle(temporary);
      final support = p.join(temporary.path, 'support');
      final store = SpellingWordStore(
        filePath: p.join(support, 'spelling', 'personal.json'),
      );
      final firstRelease = Completer<void>();
      final firstEntered = Completer<void>();
      var refreshReads = 0;
      var trackRefresh = false;
      final controller = SpellingSessionController(
        bundledRoot: bundle,
        applicationSupportRoot: support,
        dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
        verifyDictionaryChecksums: false,
        wordStoreReader: (candidate) async {
          final snapshot = await candidate.read();
          if (trackRefresh && !candidate.projectStore && ++refreshReads == 1) {
            firstEntered.complete();
            await firstRelease.future;
          }
          return snapshot;
        },
      );
      addTearDown(controller.dispose);
      final input = _sessionInput(
        id: 'refresh-order',
        root: temporary.path,
        text: 'BusyBrand',
        settings: AppSettings.defaults().copyWith(
          defaultSpellingLanguage: 'en-Test',
        ),
      );
      await controller.prepareSettings(null);
      trackRefresh = true;
      final older = controller.prepareSettings(null);
      await firstEntered.future;
      await store.addWord('en-Test', 'BusyBrand');
      await controller.prepareSettings(null);
      expect(controller.personalWords.wordsFor('en-Test'), ['BusyBrand']);
      firstRelease.complete();
      await older;
      expect(controller.personalWords.wordsFor('en-Test'), ['BusyBrand']);
      expect((await store.read()).wordsFor('en-Test'), ['BusyBrand']);
      await controller.checkNow(input);
      expect(controller.misspellings, isEmpty);
    },
  );

  test(
    'a superseded conflict read cannot replace a newer personal refresh',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'busymark-personal-conflict-refresh-',
      );
      addTearDown(() => temporary.delete(recursive: true));
      final bundle = await _createFixtureBundle(temporary);
      final support = p.join(temporary.path, 'support');
      final personalPath = p.join(support, 'spelling', 'personal.json');
      final recoveryPath = p.join(temporary.path, 'preserved-personal.json');
      final writer = _ToggleFailAtomicFileWriter();
      final readEntered = Completer<void>();
      final readRelease = Completer<void>();
      var holdNextRead = false;
      final controller = SpellingSessionController(
        bundledRoot: bundle,
        applicationSupportRoot: support,
        dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
        verifyDictionaryChecksums: false,
        wordStoreFactory: ({required filePath, required projectStore}) =>
            SpellingWordStore(
              filePath: filePath,
              projectStore: projectStore,
              writer: writer,
            ),
        wordStoreReader: (candidate) async {
          final snapshot = await candidate.read();
          if (holdNextRead && !candidate.projectStore) {
            holdNextRead = false;
            readEntered.complete();
            await readRelease.future;
          }
          return snapshot;
        },
      );
      addTearDown(controller.dispose);
      await controller.prepareSettings(null);
      writer
        ..conflictRecoveryPath = recoveryPath
        ..conflictDestinationBytes = utf8.encode(
          '${jsonEncode({
            'schemaVersion': 1,
            'revision': 77,
            'words': {
              'en-Test': [
                {'key': 'external', 'display': 'external'},
              ],
            },
          })}\n',
        );
      holdNextRead = true;
      final mutation = controller.removePersonalWord('en-Test', 'BusyBrand');
      final conflict = expectLater(
        mutation,
        throwsA(
          isA<AtomicFileChangedException>().having(
            (error) => error.recoveryPath,
            'recoveryPath',
            recoveryPath,
          ),
        ),
      );
      await readEntered.future;
      final external = SpellingWordStore(filePath: personalPath);
      await external.addWord('en-Test', 'newer');
      await controller.prepareSettings(null);
      expect(controller.personalWords.wordsFor('en-Test'), [
        'external',
        'newer',
      ]);
      readRelease.complete();
      await conflict;
      expect(controller.personalWords.wordsFor('en-Test'), [
        'external',
        'newer',
      ]);
      expect((await external.read()).wordsFor('en-Test'), [
        'external',
        'newer',
      ]);
      final input = _sessionInput(
        id: 'conflict-refresh',
        root: temporary.path,
        text: 'newer',
        settings: AppSettings.defaults().copyWith(
          defaultSpellingLanguage: 'en-Test',
        ),
      );
      await controller.checkNow(input);
      expect(controller.misspellings, isEmpty);
    },
  );

  testWidgets('Settings holds a failed preparation until deliberate retry', (
    tester,
  ) async {
    late Directory temporary;
    late String bundle;
    await tester.runAsync(() async {
      temporary = await Directory.systemTemp.createTemp(
        'busymark-settings-retry-',
      );
      bundle = await _createFixtureBundle(temporary);
    });
    addTearDown(() => temporary.delete(recursive: true));
    var reads = 0;
    var fail = true;
    final controller = SpellingSessionController(
      bundledRoot: bundle,
      applicationSupportRoot: p.join(temporary.path, 'support'),
      dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
      wordStoreReader: (store) async {
        if (!store.projectStore) {
          reads++;
          if (fail) throw const FormatException('malformed personal.json');
        }
        return store.read();
      },
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [
          spellingSessionControllerProvider.overrideWith((ref) => controller),
          localSettingsStoreProvider.overrideWithValue(
            _SpellingMemorySettingsStore(),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => (child!),
          home: const SettingsScreen(
            returnTarget: SettingsReturnTarget.welcome,
            initialPage: SettingsPage.editor,
          ),
        ),
      ),
    );
    await _pumpWidgetUntil(
      tester,
      () => find
          .byKey(const ValueKey('retry-spelling-settings'))
          .evaluate()
          .isNotEmpty,
    );
    expect(reads, 1);
    for (var frame = 0; frame < 6; frame++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(reads, 1);
    expect(tester.takeException(), isNull);
    expect(find.text('Could not load spelling settings'), findsOneWidget);
    fail = false;
    await tester.tap(find.byKey(const ValueKey('retry-spelling-settings')));
    await _pumpWidgetUntil(
      tester,
      () => reads == 2 && controller.catalog != null,
    );
    expect(find.byKey(const ValueKey('retry-spelling-settings')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('warm no-workspace Settings refreshes personal words once', (
    tester,
  ) async {
    late Directory temporary;
    late String bundle;
    await tester.runAsync(() async {
      temporary = await Directory.systemTemp.createTemp(
        'busymark-settings-warm-',
      );
      bundle = await _createFixtureBundle(temporary);
    });
    addTearDown(() => temporary.delete(recursive: true));
    final support = p.join(temporary.path, 'support');
    var reads = 0;
    final controller = SpellingSessionController(
      bundledRoot: bundle,
      applicationSupportRoot: support,
      dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
      verifyDictionaryChecksums: false,
      wordStoreReader: (store) {
        if (!store.projectStore) reads++;
        return store.read();
      },
    );
    addTearDown(controller.dispose);
    SpellingSessionController activeController = controller;
    await tester.runAsync(() async {
      await controller.prepareSettings(null);
      await SpellingWordStore(
        filePath: p.join(support, 'spelling', 'personal.json'),
      ).addWord('en-Test', 'BusyBrand');
    });
    expect(reads, 1);
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [
          spellingSessionControllerProvider.overrideWith(
            (ref) => activeController,
          ),
          localSettingsStoreProvider.overrideWithValue(
            _SpellingMemorySettingsStore(),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => (child!),
          home: const SettingsScreen(
            returnTarget: SettingsReturnTarget.welcome,
            initialPage: SettingsPage.editor,
          ),
        ),
      ),
    );
    await _pumpWidgetUntil(
      tester,
      () => controller.personalWords.wordsFor('en-Test').contains('BusyBrand'),
    );
    expect(reads, 2);
    expect(controller.personalWords.wordsFor('en-Test'), ['BusyBrand']);
    BusyMarkActionRow personalRow() => tester.widget<BusyMarkActionRow>(
      find.ancestor(
        of: find.text('Personal Dictionary'),
        matching: find.byType(BusyMarkActionRow),
      ),
    );
    expect(personalRow().subtitle, '1');
    var nextReads = 0;
    final nextController = SpellingSessionController(
      bundledRoot: bundle,
      applicationSupportRoot: support,
      dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
      verifyDictionaryChecksums: false,
      wordStoreReader: (store) {
        if (!store.projectStore) nextReads++;
        return store.read();
      },
    );
    addTearDown(nextController.dispose);
    await tester.runAsync(() async {
      await nextController.prepareSettings(null);
      await SpellingWordStore(
        filePath: p.join(support, 'spelling', 'personal.json'),
      ).addWord('en-Test', 'OtherBrand');
    });
    expect(nextReads, 1);
    activeController = nextController;
    ProviderScope.containerOf(
      tester.element(find.byType(SettingsScreen)),
    ).invalidate(spellingSessionControllerProvider);
    await _pumpWidgetUntil(
      tester,
      () =>
          nextReads == 2 &&
          nextController.personalWords
              .wordsFor('en-Test')
              .contains('OtherBrand'),
    );
    expect(nextController.personalWords.wordsFor('en-Test'), [
      'BusyBrand',
      'OtherBrand',
    ]);
    expect(personalRow().subtitle, '2');
    for (var frame = 0; frame < 6; frame++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(nextReads, 2);
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    expect(tester.takeException(), isNull);
  });

  testWidgets('warm Settings observes an external dictionary removal once', (
    tester,
  ) async {
    late Directory temporary;
    late String bundle;
    await tester.runAsync(() async {
      temporary = await Directory.systemTemp.createTemp(
        'busymark-settings-catalog-',
      );
      bundle = await _createFixtureBundle(temporary);
    });
    addTearDown(() => temporary.delete(recursive: true));
    final storage = p.join(temporary.path, 'dictionary-storage');
    var loads = 0;
    final first = SpellingSessionController(
      bundledRoot: bundle,
      applicationSupportRoot: p.join(temporary.path, 'first-support'),
      dictionaryStorageRoot: storage,
    );
    final second = SpellingSessionController(
      bundledRoot: bundle,
      applicationSupportRoot: p.join(temporary.path, 'second-support'),
      dictionaryStorageRoot: storage,
      catalogLoader:
          ({
            required bundledRoot,
            required downloadedRoot,
            required importedRoot,
            required verifyChecksums,
          }) {
            loads++;
            return SpellingDictionaryCatalog.load(
              bundledRoot: bundledRoot,
              downloadedRoot: downloadedRoot,
              importedRoot: importedRoot,
              verifyChecksums: verifyChecksums,
            );
          },
    );
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    await tester.runAsync(() async {
      await first.prepareSettings(null);
      await second.prepareSettings(null);
      await first.removeDownloadedDictionary('en-Test');
    });
    expect(loads, 1);
    expect(second.catalog!.installedById('en-Test'), isNotNull);
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [
          spellingSessionControllerProvider.overrideWith((ref) => second),
          localSettingsStoreProvider.overrideWithValue(
            _SpellingMemorySettingsStore(),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => (child!),
          home: const SettingsScreen(
            returnTarget: SettingsReturnTarget.welcome,
            initialPage: SettingsPage.spellingDictionaries,
          ),
        ),
      ),
    );
    await _pumpWidgetUntil(
      tester,
      () => loads == 2 && second.catalog!.installedById('en-Test') == null,
    );
    expect(find.textContaining('Not installed'), findsWidgets);
    for (var frame = 0; frame < 6; frame++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(loads, 2);
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'leaving Settings during preparation ignores its late completion',
    (tester) async {
      late Directory temporary;
      late String bundle;
      await tester.runAsync(() async {
        temporary = await Directory.systemTemp.createTemp(
          'busymark-settings-leave-',
        );
        bundle = await _createFixtureBundle(temporary);
      });
      addTearDown(() => temporary.delete(recursive: true));
      final entered = Completer<void>();
      final release = Completer<void>();
      final controller = SpellingSessionController(
        bundledRoot: bundle,
        applicationSupportRoot: p.join(temporary.path, 'support'),
        dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
        wordStoreReader: (store) async {
          if (!store.projectStore) {
            entered.complete();
            await release.future;
          }
          return store.read();
        },
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        workspaceTestScope(
          overrides: [
            spellingSessionControllerProvider.overrideWith((ref) => controller),
            localSettingsStoreProvider.overrideWithValue(
              _SpellingMemorySettingsStore(),
            ),
          ],
          child: MaterialApp(
            localizationsDelegates: busyMarkLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => (child!),
            home: const SettingsScreen(
              returnTarget: SettingsReturnTarget.welcome,
              initialPage: SettingsPage.editor,
            ),
          ),
        ),
      );
      await _pumpWidgetUntil(tester, () => entered.isCompleted);
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      release.complete();
      await tester.pump(const Duration(milliseconds: 20));
      expect(tester.takeException(), isNull);
    },
  );

  test('concurrent first requests start exactly one worker', () async {
    final temporary = await Directory.systemTemp.createTemp(
      'busymark-worker-start-',
    );
    addTearDown(() async {
      if (await temporary.exists()) await temporary.delete(recursive: true);
    });
    final bundle = await _createFixtureBundle(temporary);
    final root = p.join(temporary.path, 'project');
    await Directory(root).create();
    final startupGate = Completer<void>();
    var starts = 0;
    final controller = SpellingSessionController(
      bundledRoot: bundle,
      applicationSupportRoot: p.join(temporary.path, 'support'),
      dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
      verifyDictionaryChecksums: false,
      coordinatorStarter: () async {
        starts++;
        await startupGate.future;
        return SpellingCoordinator.start();
      },
    );
    addTearDown(controller.dispose);
    final settings = AppSettings.defaults().copyWith(
      defaultSpellingLanguage: 'en-Test',
    );

    controller.update(
      _sessionInput(
        id: 'startup',
        root: root,
        text: 'helo',
        settings: settings,
      ),
    );
    await _waitFor(() => starts == 1);
    controller.update(
      _sessionInput(
        id: 'startup',
        root: root,
        text: 'helo again',
        revision: 1,
        settings: settings,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(starts, 1);
    startupGate.complete();
    await _waitFor(
      () => controller.state.status == SpellingPresentationStatus.ready,
    );
    expect(starts, 1);
  });

  test('a project-word mutation cannot publish into a later project', () async {
    final temporary = await Directory.systemTemp.createTemp(
      'busymark-project-mutation-',
    );
    addTearDown(() async {
      if (await temporary.exists()) await temporary.delete(recursive: true);
    });
    final bundle = await _createFixtureBundle(temporary);
    final firstRoot = p.join(temporary.path, 'first');
    final secondRoot = p.join(temporary.path, 'second');
    await Directory(firstRoot).create();
    await Directory(secondRoot).create();
    final delayedWriter = _DelayedAtomicFileWriter();
    addTearDown(delayedWriter.releaseIfNeeded);
    final controller = SpellingSessionController(
      bundledRoot: bundle,
      applicationSupportRoot: p.join(temporary.path, 'support'),
      dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
      verifyDictionaryChecksums: false,
      wordStoreFactory: ({required filePath, required projectStore}) =>
          SpellingWordStore(
            filePath: filePath,
            projectStore: projectStore,
            writer: projectStore && p.isWithin(firstRoot, filePath)
                ? delayedWriter
                : const AtomicFileWriter(),
          ),
    );
    addTearDown(controller.dispose);
    final settings = AppSettings.defaults().copyWith(
      defaultSpellingLanguage: 'en-Test',
    );
    controller.update(
      _sessionInput(
        id: 'first-mutation',
        root: firstRoot,
        text: 'ProjectTypoo',
        settings: settings,
      ),
    );
    await _waitFor(
      () => controller.state.status == SpellingPresentationStatus.ready,
    );
    final occurrence = controller.misspellings.single;
    final mutation = controller.addProjectWord(occurrence);
    await delayedWriter.started.future;

    controller.update(
      _sessionInput(
        id: 'second-mutation',
        root: secondRoot,
        text: 'helo',
        settings: settings,
      ),
    );
    await _waitFor(
      () =>
          controller.state.status == SpellingPresentationStatus.ready &&
          controller.misspellings.singleOrNull?.word == 'helo',
    );
    delayedWriter.releaseIfNeeded();
    await mutation;

    expect(controller.projectWords.wordsFor('en-Test'), isEmpty);
    expect(
      (await SpellingWordStore(
        filePath: p.join(firstRoot, '.busymark', 'spelling.json'),
        projectStore: true,
      ).read()).wordsFor('en-Test'),
      ['ProjectTypoo'],
    );
  });

  test('new input hides old results before preparation can fail', () async {
    final temporary = await Directory.systemTemp.createTemp(
      'busymark-preparation-failure-',
    );
    addTearDown(() async {
      if (await temporary.exists()) await temporary.delete(recursive: true);
    });
    final bundle = await _createFixtureBundle(temporary);
    final goodRoot = p.join(temporary.path, 'good');
    final badRoot = p.join(temporary.path, 'bad');
    await Directory(goodRoot).create();
    await Directory(p.join(badRoot, '.busymark')).create(recursive: true);
    await File(
      p.join(badRoot, '.busymark', 'spelling.json'),
    ).writeAsString('{broken');
    final controller = SpellingSessionController(
      bundledRoot: bundle,
      applicationSupportRoot: p.join(temporary.path, 'support'),
      dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
      verifyDictionaryChecksums: false,
    );
    addTearDown(controller.dispose);
    final settings = AppSettings.defaults().copyWith(
      defaultSpellingLanguage: 'en-Test',
    );
    controller.update(
      _sessionInput(
        id: 'good-buffer',
        root: goodRoot,
        text: 'helo',
        settings: settings,
      ),
    );
    await _waitFor(
      () => controller.state.status == SpellingPresentationStatus.ready,
    );
    final oldOccurrence = controller.misspellings.single;

    controller.update(
      _sessionInput(
        id: 'bad-buffer',
        root: badRoot,
        text: 'different',
        settings: settings,
      ),
    );
    expect(controller.state.status, SpellingPresentationStatus.checking);
    expect(controller.misspellings, isEmpty);
    expect(controller.occurrenceAtSource(0), isNull);
    expect(controller.isCurrent(oldOccurrence), isFalse);
    await _waitFor(
      () => controller.state.status == SpellingPresentationStatus.failure,
    );
    expect(controller.misspellings, isEmpty);
    expect(controller.state.message, contains('FormatException'));
  });

  test('external project-word edits refresh an open document', () async {
    final temporary = await Directory.systemTemp.createTemp(
      'busymark-external-words-',
    );
    addTearDown(() async {
      if (await temporary.exists()) await temporary.delete(recursive: true);
    });
    final bundle = await _createFixtureBundle(temporary);
    final root = p.join(temporary.path, 'project');
    await Directory(root).create(recursive: true);
    final storeFile = File(p.join(root, '.busymark', 'spelling.json'));
    final externalStore = SpellingWordStore(
      filePath: storeFile.path,
      projectStore: true,
    );
    final controller = SpellingSessionController(
      bundledRoot: bundle,
      applicationSupportRoot: p.join(temporary.path, 'support'),
      dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
      verifyDictionaryChecksums: false,
    );
    addTearDown(controller.dispose);
    final settings = AppSettings.defaults().copyWith(
      defaultSpellingLanguage: 'en-Test',
    );
    controller.update(
      _sessionInput(
        id: 'external-words',
        root: root,
        text: 'BusyBrand',
        settings: settings,
      ),
    );
    await _waitFor(
      () => controller.state.status == SpellingPresentationStatus.ready,
    );
    expect(controller.misspellings.single.word, 'BusyBrand');

    await externalStore.addWord('en-Test', 'BusyBrand');
    await _waitFor(
      () =>
          controller.projectWords.revision == 1 &&
          controller.state.status == SpellingPresentationStatus.ready &&
          controller.misspellings.isEmpty,
    );
    expect(controller.projectWords.wordsFor('en-Test'), ['BusyBrand']);

    // Replace the inode while deliberately retaining the same revision. The
    // effective-word fingerprint, rather than the advisory counter, must
    // rebuild the native dictionary and invalidate checked-run caches.
    await const AtomicFileWriter().writeBytes(
      storeFile.path,
      utf8.encode(
        '${jsonEncode({'schemaVersion': 1, 'revision': 1, 'words': {}})}\n',
      ),
      overwrite: true,
    );
    await _waitFor(
      () =>
          controller.projectWords.wordsFor('en-Test').isEmpty &&
          controller.state.status == SpellingPresentationStatus.ready &&
          controller.misspellings.singleOrNull?.word == 'BusyBrand',
    );

    await externalStore.addWord('en-Test', 'BusyBrand');
    await _waitFor(
      () =>
          controller.projectWords.revision == 2 &&
          controller.state.status == SpellingPresentationStatus.ready &&
          controller.misspellings.isEmpty,
    );

    Future<void> siblingRename(
      int revision,
      List<Map<String, String>> words,
    ) async {
      final staged = File('${storeFile.path}.sibling-$revision');
      await staged.writeAsString(
        '${jsonEncode({
          'schemaVersion': 1,
          'revision': revision,
          'words': {'en-Test': words},
        })}\n',
        flush: true,
      );
      await staged.rename(storeFile.path);
    }

    await siblingRename(3, const []);
    await _waitFor(
      () =>
          controller.projectWords.revision == 3 &&
          controller.misspellings.singleOrNull?.word == 'BusyBrand',
    );
    await siblingRename(4, const [
      {'key': 'BusyBrand', 'display': 'BusyBrand'},
    ]);
    await _waitFor(
      () =>
          controller.projectWords.revision == 4 &&
          controller.misspellings.isEmpty,
    );

    await siblingRename(5, const []);
    await _waitFor(
      () =>
          controller.projectWords.revision == 5 &&
          controller.misspellings.singleOrNull?.word == 'BusyBrand',
    );

    // The effective list is already empty. Reattachment must therefore not
    // depend on a changed snapshot being published during directory removal.
    await storeFile.parent.delete(recursive: true);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    await externalStore.addWord('en-Test', 'BusyBrand');
    await _waitFor(
      () =>
          controller.projectWords.wordsFor('en-Test').contains('BusyBrand') &&
          controller.misspellings.isEmpty,
    );
  });

  testWidgets(
    'review dialog keeps one traversal through skip, back, correction, and persistence',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      late final Directory temporary;
      late final SpellingSessionController controller;
      late DocumentBuffer buffer;
      BusyDocument? richDocument;
      var richGeneration = 0;
      late final AppSettings settings;
      final personalWriter = _ToggleFailAtomicFileWriter();
      await tester.runAsync(() async {
        temporary = await Directory.systemTemp.createTemp(
          'busymark-review-dialog-',
        );
        final bundle = await _createFixtureBundle(temporary);
        controller = SpellingSessionController(
          bundledRoot: bundle,
          applicationSupportRoot: p.join(temporary.path, 'support'),
          dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
          verifyDictionaryChecksums: false,
          coordinatorStarter: () => SpellingCoordinator.start(
            suggestionLookup: (_, word) async => switch (word) {
              'helo' => const ['hello'],
              'wrld' => const ['world'],
              _ => const [],
            },
          ),
          wordStoreFactory:
              ({required String filePath, required bool projectStore}) =>
                  SpellingWordStore(
                    filePath: filePath,
                    projectStore: projectStore,
                    writer: personalWriter,
                  ),
        );
        buffer = DocumentBuffer.untitled(
          id: 'review-dialog',
          name: 'review.md',
          text: 'helo wrld eror',
        );
        settings = AppSettings.defaults().copyWith(
          defaultSpellingLanguage: 'en-Test',
        );
        await controller.checkNow(
          SpellingSessionInput(
            buffer: buffer,
            workspace: null,
            settings: settings,
            documentKind: DocumentKind.markdown,
            markdownMode: MarkdownMode.commonMark,
          ),
        );
      });
      addTearDown(() async {
        if (await temporary.exists()) await temporary.delete(recursive: true);
      });
      addTearDown(controller.dispose);
      SpellingSessionInput input() => SpellingSessionInput(
        buffer: buffer,
        workspace: null,
        settings: settings,
        documentKind: DocumentKind.markdown,
        markdownMode: MarkdownMode.commonMark,
        richDocument: richDocument,
        richDocumentGeneration: richGeneration,
      );
      expect(controller.misspellings.map((item) => item.word), [
        'helo',
        'wrld',
        'eror',
      ]);
      final reveals = <String>[];
      final l10n = AppLocalizationsEn();
      var initialIndex = 0;
      final navigatorObserver = _RecordingNavigatorObserver();
      late BuildContext hostContext;
      Future<bool> Function() chooseLanguage = () async => false;

      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [navigatorObserver],
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              hostContext = context;
              return TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (context) => BusyMarkSpellingReviewDialog(
                    spelling: controller,
                    initialIndex: initialIndex,
                    onReveal: (occurrence) => reveals.add(occurrence.word),
                    onCorrect: (occurrence, suggestion) async {
                      final start = occurrence.sourceStart!;
                      final end = occurrence.sourceEnd!;
                      buffer = buffer.copyWith(
                        text: buffer.text.replaceRange(start, end, suggestion),
                        revision: buffer.revision + 1,
                      );
                      return SpellingReviewCorrection(
                        coordinateScope:
                            'document:${occurrence.run.snapshot.bufferId}',
                        start: start,
                        oldEnd: end,
                        newEnd: start + suggestion.length,
                      );
                    },
                    onChooseLanguage: () => chooseLanguage(),
                  ),
                ),
                child: const Text('Open review'),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('Open review'));
      await _pumpWidgetUntil(
        tester,
        () => find.text('helo').evaluate().isNotEmpty,
      );
      expect(find.text('helo'), findsOneWidget);

      await tester.tap(find.text(l10n.sourceSearchNextMatch));
      await tester.pump();
      expect(find.text('wrld'), findsOneWidget);
      await tester.tap(find.text(l10n.sourceSearchPreviousMatch));
      await tester.pump();
      expect(find.text('helo'), findsOneWidget);

      await tester.tap(find.text(l10n.ignoreSpellingOnce));
      await tester.pump();
      expect(find.text('wrld'), findsOneWidget);
      await _pumpWidgetUntil(
        tester,
        () => find.text('world').evaluate().isNotEmpty,
      );
      await tester.tap(find.text('world'));
      await tester.runAsync(() => controller.checkNow(input()));
      await tester.pump();
      await _pumpWidgetUntil(
        tester,
        () => find.text('eror').evaluate().isNotEmpty,
      );
      expect(buffer.text, 'helo world eror');
      expect(reveals, contains('eror'));

      final erorOccurrence = controller.misspellings.singleWhere(
        (occurrence) => occurrence.word == 'eror',
      );
      expect(controller.isCurrent(erorOccurrence), isTrue);
      final addPersonal = find.widgetWithText(
        BusyMarkDialogButton,
        l10n.addPersonalSpellingWord,
      );
      await tester.ensureVisible(addPersonal);
      personalWriter.failWrites = true;
      tester.widget<BusyMarkDialogButton>(addPersonal).onPressed!.call();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 500)),
      );
      await _pumpWidgetUntil(
        tester,
        () =>
            tester.widget<BusyMarkDialogButton>(addPersonal).onPressed != null,
      );
      expect(find.text('eror'), findsOneWidget);
      expect(
        controller.personalWords.wordsFor('en-Test'),
        isNot(contains('eror')),
      );

      personalWriter.failWrites = false;
      tester.widget<BusyMarkDialogButton>(addPersonal).onPressed!.call();
      await _pumpWidgetUntil(
        tester,
        () =>
            controller.personalWords.wordsFor('en-Test').contains('eror') &&
            find.text(l10n.checkSpelling).evaluate().isEmpty,
      );
      expect(controller.personalWords.wordsFor('en-Test'), contains('eror'));
      controller.endManualReview();
      await tester.pump(const Duration(milliseconds: 300));
      await _pumpWidgetUntil(
        tester,
        () => controller.state.status == SpellingPresentationStatus.ready,
      );

      buffer = DocumentBuffer.untitled(
        id: 'review-dialog-wrap',
        name: 'review-wrap.md',
        text: 'helo\n\nhelo\n\nhelo',
      );
      await tester.runAsync(() => controller.checkNow(input()));
      initialIndex = 2;
      await tester.tap(find.text('Open review'));
      await _pumpWidgetUntil(
        tester,
        () => find.text('hello').evaluate().isNotEmpty,
      );
      await tester.tap(find.text('hello'));
      await tester.runAsync(() => controller.checkNow(input()));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byType(BusyMarkSpellingReviewDialog), findsOneWidget);
      expect(controller.misspellings, hasLength(2));
      expect(buffer.text, 'helo\n\nhelo\n\nhello');
      await _pumpWidgetUntil(
        tester,
        () => find.text('hello').evaluate().isNotEmpty,
      );
      await tester.tap(find.text('hello'));
      await tester.runAsync(() => controller.checkNow(input()));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(buffer.text, 'hello\n\nhelo\n\nhello');
      await tester.tap(find.text(l10n.close));
      await tester.pumpAndSettle();

      buffer = DocumentBuffer.untitled(
        id: 'review-dialog-rich',
        name: 'review-rich.md',
        text: 'helo\n\nwrld\n\nmistakke\n',
      );
      richDocument = const MarkdownParser()
          .parse(
            filePath: '/tmp/review-rich.md',
            source: buffer.text,
            mode: MarkdownMode.commonMark,
            validateLocalReferences: false,
          )
          .busyDocument;
      richGeneration++;
      await tester.runAsync(() => controller.checkNow(input()));
      initialIndex = 1;
      await tester.tap(find.text('Open review'));
      await _pumpWidgetUntil(
        tester,
        () => find.text('wrld').evaluate().isNotEmpty,
      );
      await tester.tap(find.text(l10n.sourceSearchNextMatch));
      await tester.pump();
      expect(reveals.last, 'mistakke');
      await tester.tap(find.text(l10n.sourceSearchNextMatch));
      await tester.pump();
      expect(reveals.last, 'helo');
      await _pumpWidgetUntil(
        tester,
        () => find.text('hello').evaluate().isNotEmpty,
      );
      await tester.tap(find.text('hello'));
      richDocument = const MarkdownParser()
          .parse(
            filePath: '/tmp/review-rich.md',
            source: buffer.text,
            mode: MarkdownMode.commonMark,
            validateLocalReferences: false,
          )
          .busyDocument;
      richGeneration++;
      await tester.runAsync(() => controller.checkNow(input()));
      await _pumpWidgetUntil(
        tester,
        () => find.byType(BusyMarkSpellingReviewDialog).evaluate().isEmpty,
      );
      expect(buffer.text, 'hello\n\nwrld\n\nmistakke\n');

      buffer = DocumentBuffer.untitled(
        id: 'review-dialog-rich-table',
        name: 'review-rich-table.md',
        text: '| helo | wrld | mistakke |\n| --- | --- | --- |\n',
      );
      richDocument = const MarkdownParser()
          .parse(
            filePath: '/tmp/review-rich-table.md',
            source: buffer.text,
            mode: MarkdownMode.gfm,
            validateLocalReferences: false,
          )
          .busyDocument;
      richGeneration++;
      await tester.runAsync(() => controller.checkNow(input()));
      initialIndex = 1;
      await tester.tap(find.text('Open review'));
      await _pumpWidgetUntil(
        tester,
        () => find.text('wrld').evaluate().isNotEmpty,
      );
      await tester.tap(find.text(l10n.sourceSearchNextMatch));
      await tester.pump();
      expect(reveals.last, 'mistakke');
      await tester.tap(find.text(l10n.sourceSearchNextMatch));
      await tester.pump();
      expect(reveals.last, 'helo');
      await tester.tap(find.text(l10n.close));
      await tester.pumpAndSettle();
      richDocument = null;

      buffer = DocumentBuffer.untitled(
        id: 'review-dialog-batch',
        name: 'review-batch.md',
        text: List.filled(15, 'helo').join('\n\n'),
      );
      await tester.runAsync(() => controller.checkNow(input()));
      initialIndex = 13;
      await tester.tap(find.text('Open review'));
      await _pumpWidgetUntil(
        tester,
        () => find.text('hello').evaluate().isNotEmpty,
      );
      await tester.tap(find.text('hello'));
      await tester.runAsync(() => controller.checkNow(input()));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(buffer.text.split('\n\n')[13], 'hello');
      expect(find.byType(BusyMarkSpellingReviewDialog), findsOneWidget);
      await tester.tap(find.text(l10n.close));
      await tester.pumpAndSettle();

      for (final action in [
        l10n.ignoreSpellingOnce,
        l10n.ignoreSpellingDocument,
      ]) {
        buffer = DocumentBuffer.untitled(
          id: 'review-single-${action.hashCode}',
          name: 'review-single.md',
          text: 'helo',
        );
        await tester.runAsync(() => controller.checkNow(input()));
        initialIndex = 0;
        final popsBefore = navigatorObserver.popCount;
        await tester.tap(find.text('Open review'));
        await _pumpWidgetUntil(
          tester,
          () => find.text(action).evaluate().isNotEmpty,
        );
        final callback = tester
            .widget<BusyMarkDialogButton>(
              find.widgetWithText(BusyMarkDialogButton, action),
            )
            .onPressed!;
        callback();
        callback();
        await tester.pumpAndSettle();

        expect(navigatorObserver.popCount, popsBefore + 1);
        expect(find.text('Open review'), findsOneWidget);
        expect(find.byType(BusyMarkSpellingReviewDialog), findsNothing);
      }

      buffer = DocumentBuffer.untitled(
        id: 'review-language-chooser',
        name: 'review-language.md',
        text: 'helo',
      );
      await tester.runAsync(() => controller.checkNow(input()));
      initialIndex = 0;
      chooseLanguage = () async =>
          await showDialog<bool>(
            context: hostContext,
            builder: (context) => AlertDialog(
              title: const Text('Language chooser probe'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel chooser'),
                ),
              ],
            ),
          ) ??
          false;
      await tester.tap(find.text('Open review'));
      await _pumpWidgetUntil(
        tester,
        () => find.text(l10n.chooseSpellingLanguage).evaluate().isNotEmpty,
      );
      await tester.tap(find.text(l10n.chooseSpellingLanguage));
      await _pumpWidgetUntil(
        tester,
        () => find.text('Language chooser probe').evaluate().isNotEmpty,
      );
      final chooserPopsBefore = navigatorObserver.popCount;
      controller.ignoreOnce(controller.misspellings.single);
      await tester.pump();
      expect(find.text('Language chooser probe'), findsOneWidget);
      expect(navigatorObserver.popCount, chooserPopsBefore);
      await tester.tap(find.text('Cancel chooser'));
      await tester.pumpAndSettle();
      expect(find.text('Open review'), findsOneWidget);
    },
  );

  testWidgets(
    'review word-store conflict stays current and exposes preserved recovery path',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final temporary = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('busymark-review-conflict-'),
      ))!;
      addTearDown(() async {
        if (await temporary.exists()) await temporary.delete(recursive: true);
      });
      final bundle = (await tester.runAsync(
        () => _createFixtureBundle(temporary),
      ))!;
      final recoveryPath = p.join(temporary.path, 'preserved-personal.json');
      final writer = _ToggleFailAtomicFileWriter();
      final conflictDestinationBytes = utf8.encode(
        '${jsonEncode({
          'schemaVersion': 1,
          'revision': 77,
          'words': {
            'en-Test': [
              {'key': 'external', 'display': 'external'},
            ],
          },
        })}\n',
      );
      final controller = SpellingSessionController(
        bundledRoot: bundle,
        applicationSupportRoot: p.join(temporary.path, 'support'),
        dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
        verifyDictionaryChecksums: false,
        wordStoreFactory:
            ({required String filePath, required bool projectStore}) =>
                SpellingWordStore(
                  filePath: filePath,
                  projectStore: projectStore,
                  writer: writer,
                ),
      );
      addTearDown(controller.dispose);
      final buffer = DocumentBuffer.untitled(
        id: 'review-dialog-conflict',
        name: 'review-conflict.md',
        text: 'helo',
      );
      final settings = AppSettings.defaults().copyWith(
        defaultSpellingLanguage: 'en-Test',
      );
      await tester.runAsync(
        () => controller.checkNow(
          SpellingSessionInput(
            buffer: buffer,
            workspace: null,
            settings: settings,
            documentKind: DocumentKind.markdown,
            markdownMode: MarkdownMode.commonMark,
          ),
        ),
      );
      final occurrence = controller.misspellings.single;
      writer
        ..conflictRecoveryPath = recoveryPath
        ..conflictDestinationBytes = conflictDestinationBytes;
      String? copiedPath;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copiedPath =
                (call.arguments as Map<Object?, Object?>)['text'] as String?;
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
      final l10n = AppLocalizationsEn();

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => BusyMarkToastOverlay(child: child!),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (context) => BusyMarkSpellingReviewDialog(
                  spelling: controller,
                  initialIndex: 0,
                  onReveal: (_) {},
                  onCorrect: (_, _) async => null,
                  onChooseLanguage: () async => false,
                ),
              ),
              child: const Text('Open review'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open review'));
      await _pumpWidgetUntil(
        tester,
        () => find.text('helo').evaluate().isNotEmpty,
      );
      expect(controller.isCurrent(occurrence), isTrue);
      final writesBefore = writer.writeCount;
      final addPersonal = find.widgetWithText(
        BusyMarkDialogButton,
        l10n.addPersonalSpellingWord,
      );
      await tester.ensureVisible(addPersonal);
      tester.widget<BusyMarkDialogButton>(addPersonal).onPressed!.call();
      await _pumpWidgetUntil(tester, () => writer.writeCount > writesBefore);
      await _pumpWidgetUntil(
        tester,
        () => find
            .text(l10n.spellingDictionaryRecoveryConflict)
            .evaluate()
            .isNotEmpty,
      );

      expect(writer.writeCount, writesBefore + 1);
      expect(await tester.runAsync(() => File(recoveryPath).exists()), isTrue);
      expect(controller.personalWords.revision, 77);
      expect(controller.personalWords.wordsFor('en-Test'), ['external']);
      expect(find.byType(BusyMarkSpellingReviewDialog), findsOneWidget);
      expect(find.text('helo'), findsWidgets);
      final reconciledOccurrence = controller.misspellings.single;
      expect(reconciledOccurrence.word, 'helo');
      expect(reconciledOccurrence.sourceStart, occurrence.sourceStart);
      expect(controller.isCurrent(reconciledOccurrence), isTrue);
      expect(
        find.text(l10n.spellingDictionaryRecoveryConflict),
        findsOneWidget,
      );

      await tester.pump(const Duration(seconds: 10));
      expect(
        find.text(l10n.spellingDictionaryRecoveryConflict),
        findsOneWidget,
      );
      await tester.tap(find.text(l10n.copyPath));
      await tester.pump(const Duration(milliseconds: 250));
      expect(copiedPath, recoveryPath);
      expect(await tester.runAsync(() => File(recoveryPath).exists()), isTrue);
    },
  );

  test('equivalent rebuild does not cancel session initialization', () async {
    final temporary = await Directory.systemTemp.createTemp(
      'busymark-session-',
    );
    addTearDown(() async {
      if (await temporary.exists()) await temporary.delete(recursive: true);
    });
    final bundle = await _createFixtureBundle(temporary);
    final controller = SpellingSessionController(
      bundledRoot: bundle,
      applicationSupportRoot: p.join(temporary.path, 'support'),
      dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
      verifyDictionaryChecksums: false,
    );
    addTearDown(controller.dispose);
    final buffer = DocumentBuffer.untitled(
      id: 'equivalent-input',
      name: 'equivalent.md',
      text: 'helo',
    );
    final settings = AppSettings.defaults().copyWith(
      defaultSpellingLanguage: 'en-Test',
    );
    final first = SpellingSessionInput(
      buffer: buffer,
      workspace: null,
      settings: settings,
      documentKind: DocumentKind.markdown,
      markdownMode: MarkdownMode.commonMark,
    );
    final equivalent = SpellingSessionInput(
      buffer: buffer,
      workspace: null,
      settings: settings,
      documentKind: DocumentKind.markdown,
      markdownMode: MarkdownMode.commonMark,
    );

    controller.update(first);
    controller.update(equivalent);
    await _waitFor(
      () => controller.state.status == SpellingPresentationStatus.ready,
    );

    expect(controller.misspellings.single.word, 'helo');

    final changedController = SpellingSessionController(
      bundledRoot: bundle,
      applicationSupportRoot: p.join(temporary.path, 'changed-support'),
      dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
      verifyDictionaryChecksums: false,
    );
    addTearDown(changedController.dispose);
    changedController.update(first);
    changedController.update(
      SpellingSessionInput(
        buffer: buffer.copyWith(text: 'hello', revision: 1),
        workspace: null,
        settings: settings,
        documentKind: DocumentKind.markdown,
        markdownMode: MarkdownMode.commonMark,
      ),
    );
    await _waitFor(
      () => changedController.state.status == SpellingPresentationStatus.ready,
    );
    expect(changedController.misspellings, isEmpty);
  });

  test(
    'automatic session checks after an unresolved language is selected',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'busymark-language-transition-',
      );
      addTearDown(() async {
        if (await temporary.exists()) await temporary.delete(recursive: true);
      });
      final bundle = await _createFixtureBundle(temporary);
      final controller = SpellingSessionController(
        bundledRoot: bundle,
        applicationSupportRoot: p.join(temporary.path, 'support'),
        dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
        verifyDictionaryChecksums: false,
      );
      addTearDown(controller.dispose);
      final settings = AppSettings.defaults().copyWith(
        defaultSpellingLanguage: null,
        automaticSpelling: true,
      );
      final buffer = DocumentBuffer.untitled(
        id: 'language-transition',
        name: 'language-transition.md',
        text: 'helo',
      );
      SpellingSessionInput input(DocumentBuffer value) => SpellingSessionInput(
        buffer: value,
        workspace: null,
        settings: settings,
        documentKind: DocumentKind.markdown,
        markdownMode: MarkdownMode.commonMark,
      );

      controller.update(input(buffer));
      await _waitFor(
        () =>
            controller.state.status ==
            SpellingPresentationStatus.languageRequired,
      );

      controller.update(
        input(
          buffer.copyWith(
            editorState: buffer.editorState.copyWith(
              spellingLanguage: const SpellingLanguageOverride.selected(
                'en-Test',
              ),
            ),
          ),
        ),
      );
      await _waitFor(() {
        final status = controller.state.status;
        return status != SpellingPresentationStatus.languageRequired &&
            status != SpellingPresentationStatus.checking;
      });

      expect(controller.state.status, SpellingPresentationStatus.ready);
      expect(controller.state.complete, isTrue);
      expect(controller.misspellings.single.word, 'helo');
      expect(controller.annotations, isNotEmpty);
    },
  );

  test(
    'an available but absent dictionary is not downloaded implicitly',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'busymark-not-installed-',
      );
      addTearDown(() async {
        if (await temporary.exists()) await temporary.delete(recursive: true);
      });
      final bundle = await _createFixtureBundle(temporary);
      final dictionaryStorage = Directory(
        p.join(temporary.path, 'dictionary-storage'),
      );
      await dictionaryStorage.delete(recursive: true);
      final controller = SpellingSessionController(
        bundledRoot: bundle,
        applicationSupportRoot: p.join(temporary.path, 'support'),
        dictionaryStorageRoot: dictionaryStorage.path,
        verifyDictionaryChecksums: false,
      );
      addTearDown(controller.dispose);
      final buffer = DocumentBuffer.untitled(
        id: 'not-installed',
        name: 'not-installed.md',
        text: 'helo',
      );
      controller.update(
        SpellingSessionInput(
          buffer: buffer,
          workspace: null,
          settings: AppSettings.defaults().copyWith(
            defaultSpellingLanguage: 'en-Test',
          ),
          documentKind: DocumentKind.markdown,
          markdownMode: MarkdownMode.commonMark,
        ),
      );
      await _waitFor(
        () =>
            controller.state.status ==
            SpellingPresentationStatus.dictionaryNotInstalled,
      );

      expect(controller.catalog?.availableById('en-Test'), isNotNull);
      expect(controller.catalog?.installedById('en-Test'), isNull);
      expect(await _publishedDirectories(dictionaryStorage.path), isEmpty);
    },
  );

  test(
    'removing a downloaded pair keeps words and reports not installed',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'busymark-remove-dictionary-',
      );
      addTearDown(() async {
        if (await temporary.exists()) await temporary.delete(recursive: true);
      });
      final bundle = await _createFixtureBundle(temporary);
      final support = p.join(temporary.path, 'support');
      final personal = SpellingWordStore(
        filePath: p.join(support, 'spelling', 'personal.json'),
      );
      await personal.addWord('en-Test', 'BusyMarkTerm');
      final controller = SpellingSessionController(
        bundledRoot: bundle,
        applicationSupportRoot: support,
        dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
      );
      addTearDown(controller.dispose);
      final buffer = DocumentBuffer.untitled(
        id: 'remove-installed',
        name: 'remove-installed.md',
        text: 'helo',
      );
      controller.update(
        SpellingSessionInput(
          buffer: buffer,
          workspace: null,
          settings: AppSettings.defaults().copyWith(
            defaultSpellingLanguage: 'en-Test',
          ),
          documentKind: DocumentKind.markdown,
          markdownMode: MarkdownMode.commonMark,
        ),
      );
      await _waitFor(
        () => controller.state.status == SpellingPresentationStatus.ready,
      );
      await controller.removeDownloadedDictionary('en-Test');
      await _waitFor(
        () =>
            controller.state.status ==
            SpellingPresentationStatus.dictionaryNotInstalled,
      );

      expect(controller.catalog?.installedById('en-Test'), isNull);
      expect(
        (await personal.read()).wordsFor('en-Test'),
        contains('BusyMarkTerm'),
      );
    },
  );

  test(
    'warm instance refreshes external installation at explicit boundaries',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'busymark-external-inventory-',
      );
      addTearDown(() async {
        if (await temporary.exists()) await temporary.delete(recursive: true);
      });
      final bundle = await _createFixtureBundle(temporary);
      final storage = p.join(temporary.path, 'dictionary-storage');
      SpellingSessionController controller() => SpellingSessionController(
        bundledRoot: bundle,
        applicationSupportRoot: p.join(temporary.path, 'support'),
        dictionaryStorageRoot: storage,
      );
      final first = controller();
      final second = controller();
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      await first.prepareSettings(null);
      await second.prepareSettings(null);
      expect(second.catalog!.installedById('en-Test'), isNotNull);
      await first.removeDownloadedDictionary('en-Test');
      await second.prepareSettings(null);
      expect(second.catalog!.installedById('en-Test'), isNull);
      final input = SpellingSessionInput(
        buffer: DocumentBuffer.untitled(
          id: 'external-inventory',
          name: 'external-inventory.md',
          text: 'helo',
        ),
        workspace: null,
        settings: AppSettings.defaults().copyWith(
          defaultSpellingLanguage: 'en-Test',
        ),
        documentKind: DocumentKind.markdown,
        markdownMode: MarkdownMode.commonMark,
      );
      await second.checkNow(input);
      expect(
        second.state.status,
        SpellingPresentationStatus.dictionaryNotInstalled,
      );
      final fixture = p.join(
        Directory.current.path,
        'packages',
        'busymark_spellcheck_native',
        'test',
        'fixtures',
      );
      final catalogResource = second.catalog!.availableById('en-Test')!;
      await const SpellingDictionaryPairInstaller().install(
        affSource: File(p.join(fixture, 'test.aff')),
        dicSource: File(p.join(fixture, 'test.dic')),
        spec: SpellingDictionaryInstallSpec.downloaded(catalogResource),
        destinationRoot: p.join(storage, 'downloaded'),
        validateNativePair: (_, _, _) async => 'UTF-8',
      );
      await second.checkNow(input);
      expect(second.catalog!.installedById('en-Test'), isNotNull);
      expect(second.state.status, SpellingPresentationStatus.ready);
      expect(second.misspellings.single.word, 'helo');
      final installation = second.catalog!.installedById('en-Test')!;
      await File(
        p.join(installation.directoryPath, 'manifest.json'),
      ).writeAsString('malformed');
      await second.prepareSettings(null);
      expect(second.catalog!.installedById('en-Test'), isNull);
      expect(second.catalog!.invalidById('en-Test'), isNotNull);
      await const SpellingDictionaryPairInstaller().install(
        affSource: File(p.join(fixture, 'test.aff')),
        dicSource: File(p.join(fixture, 'test.dic')),
        spec: SpellingDictionaryInstallSpec.downloaded(catalogResource),
        destinationRoot: p.join(storage, 'downloaded'),
        validateNativePair: (_, _, _) async => 'UTF-8',
        replaceExisting: true,
      );
      await second.checkNow(input);
      expect(second.catalog!.invalidById('en-Test'), isNull);
      expect(second.catalog!.installedById('en-Test'), isNotNull);
      expect(second.state.status, SpellingPresentationStatus.ready);
    },
  );

  test(
    'warm instance replaces an active imported dictionary fingerprint',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'busymark-external-import-',
      );
      addTearDown(() async {
        if (await temporary.exists()) await temporary.delete(recursive: true);
      });
      final bundle = await _createFixtureBundle(temporary);
      final storage = p.join(temporary.path, 'dictionary-storage');
      final fixture = p.join(
        Directory.current.path,
        'packages',
        'busymark_spellcheck_native',
        'test',
        'fixtures',
      );
      SpellingSessionController controller(String name) =>
          SpellingSessionController(
            bundledRoot: bundle,
            applicationSupportRoot: p.join(temporary.path, '$name-support'),
            dictionaryStorageRoot: storage,
          );
      final first = controller('first');
      final second = controller('second');
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      await first.prepareSettings(null);
      await second.prepareSettings(null);
      await first.removeDownloadedDictionary('en-Test');
      await first.importDictionary(
        affPath: p.join(fixture, 'test.aff'),
        dicPath: p.join(fixture, 'test.dic'),
        languageId: 'en-Test',
        displayLabel: 'Imported English',
      );
      final input = SpellingSessionInput(
        buffer: DocumentBuffer.untitled(
          id: 'external-import',
          name: 'external-import.md',
          text: 'newword helo',
        ),
        workspace: null,
        settings: AppSettings.defaults().copyWith(
          defaultSpellingLanguage: 'en-Test',
        ),
        documentKind: DocumentKind.markdown,
        markdownMode: MarkdownMode.commonMark,
      );
      await second.checkNow(input);
      expect(second.catalog!.installedById('en-Test')!.imported, isTrue);
      expect(
        second.misspellings.map((word) => word.word),
        containsAll(['newword', 'helo']),
      );
      final originalFingerprint = second.catalog!
          .installedById('en-Test')!
          .fingerprint;
      final revised = File(p.join(temporary.path, 'revised.dic'));
      final originalDic = await File(
        p.join(fixture, 'test.dic'),
      ).readAsString();
      await revised.writeAsString(
        '${originalDic.replaceFirst('11\n', '12\n')}newword\n',
      );
      final aff = File(p.join(fixture, 'test.aff'));
      final spec = SpellingDictionaryInstallSpec(
        resourceId: 'en-Test',
        id: 'en-Test',
        locales: const ['en-Test'],
        label: 'Imported English',
        sourceRevision: 'local-import',
        affSha256: (await sha256.bind(aff.openRead()).first).toString(),
        dicSha256: (await sha256.bind(revised.openRead()).first).toString(),
        affSize: await aff.length(),
        dicSize: await revised.length(),
        kind: SpellingDictionaryInstallationKind.imported,
      );
      await const SpellingDictionaryPairInstaller().install(
        affSource: aff,
        dicSource: revised,
        spec: spec,
        destinationRoot: p.join(storage, 'imported'),
        validateNativePair: (_, _, _) async => 'UTF-8',
        replaceExisting: true,
      );
      await second.checkNow(input);
      expect(
        second.catalog!.installedById('en-Test')!.fingerprint,
        isNot(originalFingerprint),
      );
      expect(second.state.status, SpellingPresentationStatus.ready);
      expect(second.misspellings.map((word) => word.word), ['helo']);
      await first.prepareSettings(null);
      await first.removeImportedDictionary('en-Test');
      await second.checkNow(input);
      expect(second.catalog!.installedById('en-Test'), isNull);
      expect(
        second.state.status,
        SpellingPresentationStatus.dictionaryNotInstalled,
      );
    },
  );

  test('concurrent warm catalog preparations share one owned read', () async {
    final temporary = await Directory.systemTemp.createTemp(
      'busymark-catalog-single-flight-',
    );
    addTearDown(() async {
      if (await temporary.exists()) await temporary.delete(recursive: true);
    });
    final bundle = await _createFixtureBundle(temporary);
    final entered = Completer<void>();
    final release = Completer<void>();
    final secondPersonalRefresh = Completer<void>();
    var loads = 0;
    var personalReads = 0;
    final controller = SpellingSessionController(
      bundledRoot: bundle,
      applicationSupportRoot: p.join(temporary.path, 'support'),
      dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
      wordStoreReader: (store) async {
        final snapshot = await store.read();
        if (!store.projectStore && ++personalReads == 3) {
          secondPersonalRefresh.complete();
        }
        return snapshot;
      },
      catalogLoader:
          ({
            required bundledRoot,
            required downloadedRoot,
            required importedRoot,
            required verifyChecksums,
          }) async {
            loads++;
            final snapshot = await SpellingDictionaryCatalog.load(
              bundledRoot: bundledRoot,
              downloadedRoot: downloadedRoot,
              importedRoot: importedRoot,
              verifyChecksums: verifyChecksums,
            );
            if (loads == 2) {
              entered.complete();
              await release.future;
            }
            return snapshot;
          },
    );
    addTearDown(controller.dispose);
    await controller.prepareSettings(null);
    final first = controller.prepareSettings(null);
    await entered.future;
    final second = controller.prepareSettings(null);
    await secondPersonalRefresh.future;
    // The read has completed; drain its continuations so the second prepare
    // joins the catalog request before releasing that request.
    await Future<void>(() {});
    expect(loads, 2);
    release.complete();
    await Future.wait([first, second]);
    expect(loads, 2);
    expect(controller.catalog!.installedById('en-Test'), isNotNull);
  });

  test('a delayed catalog read cannot undo a local installation', () async {
    final temporary = await Directory.systemTemp.createTemp(
      'busymark-catalog-install-overlap-',
    );
    addTearDown(() async {
      if (await temporary.exists()) await temporary.delete(recursive: true);
    });
    final bundle = await _createFixtureBundle(temporary);
    final fixture = p.join(
      Directory.current.path,
      'packages',
      'busymark_spellcheck_native',
      'test',
      'fixtures',
    );
    final downloadEntered = Completer<void>();
    final releaseDownload = Completer<void>();
    final readEntered = Completer<void>();
    final releaseRead = Completer<void>();
    final published = Completer<void>();
    var gateNextRead = false;
    final controller = SpellingSessionController(
      bundledRoot: bundle,
      applicationSupportRoot: p.join(temporary.path, 'support'),
      dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
      dictionaryDownloader: SpellingDictionaryDownloader(
        installer: SpellingDictionaryPairInstaller(
          onCommitted: (_) => published.complete(),
        ),
        downloadFile:
            ({
              required source,
              required destination,
              required expectedBytes,
              required cancellation,
              required onProgress,
            }) async {
              if (source.path.endsWith('.aff')) {
                downloadEntered.complete();
                await releaseDownload.future;
              }
              cancellation.throwIfCancelled();
              final input = File(
                p.join(
                  fixture,
                  source.path.endsWith('.aff') ? 'test.aff' : 'test.dic',
                ),
              );
              final bytes = await input.readAsBytes();
              expect(bytes, hasLength(expectedBytes));
              await destination.writeAsBytes(bytes, flush: true);
              onProgress(bytes.length);
            },
      ),
      catalogLoader:
          ({
            required bundledRoot,
            required downloadedRoot,
            required importedRoot,
            required verifyChecksums,
          }) async {
            final snapshot = await SpellingDictionaryCatalog.load(
              bundledRoot: bundledRoot,
              downloadedRoot: downloadedRoot,
              importedRoot: importedRoot,
              verifyChecksums: verifyChecksums,
            );
            if (gateNextRead) {
              gateNextRead = false;
              readEntered.complete();
              await releaseRead.future;
            }
            return snapshot;
          },
    );
    addTearDown(controller.dispose);
    await controller.prepareSettings(null);
    await controller.removeDownloadedDictionary('en-Test');
    final installation = controller.installDictionary('en-Test');
    await downloadEntered.future;
    gateNextRead = true;
    final oldRead = controller.prepareSettings(null);
    await readEntered.future;
    expect(controller.catalog!.installedById('en-Test'), isNull);
    releaseDownload.complete();
    await published.future;
    releaseRead.complete();
    await Future.wait([oldRead, installation]);
    expect(controller.catalog!.installedById('en-Test'), isNotNull);
    expect(controller.dictionaryInstallStatus, isNull);
  });

  test('a failed warm catalog refresh remains retryable', () async {
    final temporary = await Directory.systemTemp.createTemp(
      'busymark-catalog-refresh-retry-',
    );
    addTearDown(() async {
      if (await temporary.exists()) await temporary.delete(recursive: true);
    });
    final bundle = await _createFixtureBundle(temporary);
    var fail = false;
    var loads = 0;
    final controller = SpellingSessionController(
      bundledRoot: bundle,
      applicationSupportRoot: p.join(temporary.path, 'support'),
      dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
      catalogLoader:
          ({
            required bundledRoot,
            required downloadedRoot,
            required importedRoot,
            required verifyChecksums,
          }) {
            loads++;
            if (fail) throw StateError('injected catalog read failure');
            return SpellingDictionaryCatalog.load(
              bundledRoot: bundledRoot,
              downloadedRoot: downloadedRoot,
              importedRoot: importedRoot,
              verifyChecksums: verifyChecksums,
            );
          },
    );
    addTearDown(controller.dispose);
    await controller.prepareSettings(null);
    final original = controller.catalog;
    fail = true;
    await expectLater(controller.prepareSettings(null), throwsStateError);
    expect(controller.catalog, same(original));
    fail = false;
    await controller.prepareSettings(null);
    expect(loads, 3);
    expect(controller.catalog!.installedById('en-Test'), isNotNull);
  });

  test(
    'automatic checking rereads inventory after dictionary load fails',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'busymark-catalog-native-open-',
      );
      addTearDown(() async {
        if (await temporary.exists()) await temporary.delete(recursive: true);
      });
      final bundle = await _createFixtureBundle(temporary);
      final startupEntered = Completer<void>();
      final releaseStartup = Completer<void>();
      final controller = SpellingSessionController(
        bundledRoot: bundle,
        applicationSupportRoot: p.join(temporary.path, 'support'),
        dictionaryStorageRoot: p.join(temporary.path, 'dictionary-storage'),
        coordinatorStarter: () async {
          startupEntered.complete();
          await releaseStartup.future;
          return SpellingCoordinator.start();
        },
      );
      addTearDown(controller.dispose);
      final buffer = DocumentBuffer.untitled(
        id: 'native-open-race',
        name: 'native-open-race.md',
        text: 'helo',
      );
      SpellingSessionInput input(DocumentBuffer value) => SpellingSessionInput(
        buffer: value,
        workspace: null,
        settings: AppSettings.defaults().copyWith(
          defaultSpellingLanguage: 'en-Test',
        ),
        documentKind: DocumentKind.markdown,
        markdownMode: MarkdownMode.commonMark,
      );
      controller.update(input(buffer));
      await startupEntered.future;
      final installed = controller.catalog!.installedById('en-Test')!;
      await Directory(installed.directoryPath).delete(recursive: true);
      releaseStartup.complete();
      await _waitFor(
        () =>
            controller.state.status == SpellingPresentationStatus.failure ||
            controller.state.status == SpellingPresentationStatus.incomplete,
      );
      controller.update(input(buffer.copyWith(text: 'wrld', revision: 1)));
      await _waitFor(
        () => controller.state.status != SpellingPresentationStatus.checking,
      );
      expect(
        controller.state.status,
        SpellingPresentationStatus.dictionaryNotInstalled,
      );
      expect(controller.catalog!.installedById('en-Test'), isNull);
    },
  );

  group('long-lived spelling worker', () {
    late SpellingWorker worker;

    setUp(() async => worker = await SpellingWorker.start());
    tearDown(() => worker.close());

    test('catalog validation requires its resource-specific probe', () async {
      final fixture = p.join(
        Directory.current.path,
        'packages',
        'busymark_spellcheck_native',
        'test',
        'fixtures',
      );
      final affPath = p.join(fixture, 'test.aff');
      final dicPath = p.join(fixture, 'test.dic');

      expect(
        await worker.validateDictionary(
          affPath: affPath,
          dicPath: dicPath,
          knownValidProbe: 'hello',
        ),
        'UTF-8',
      );
      await expectLater(
        worker.validateDictionary(
          affPath: affPath,
          dicPath: dicPath,
          knownValidProbe: 'definitelynotaword',
        ),
        throwsA(isA<StateError>()),
      );
    });

    test(
      'projects source and rich snapshots through reusable messages',
      () async {
        const source = '**helo** hello\n';
        final document = const MarkdownParser()
            .parse(
              filePath: '/tmp/worker-project.md',
              source: source,
              mode: MarkdownMode.commonMark,
              validateLocalReferences: false,
            )
            .busyDocument;
        final sourceProjection = await worker.project(
          const SpellingProjectionJob(
            filePath: '/tmp/worker-project.md',
            source: source,
            documentKind: DocumentKind.markdown,
            markdownMode: MarkdownMode.commonMark,
            languageId: 'en-Test',
            snapshot: _snapshot,
          ),
        );
        final richProjection = await worker.project(
          SpellingProjectionJob(
            filePath: '/tmp/worker-project.md',
            source: source,
            documentKind: DocumentKind.markdown,
            markdownMode: MarkdownMode.commonMark,
            languageId: 'en-Test',
            snapshot: _snapshot,
            richDocument: document,
            richDocumentGeneration: 4,
          ),
        );

        expect(sourceProjection.complete, isTrue);
        expect(sourceProjection.runs.single.text, 'helo hello');
        expect(richProjection.complete, isTrue);
        expect(richProjection.runs.single.text, 'helo hello');
        expect(
          richProjection.runs.single.target,
          isA<SpellingRichBlockTarget>(),
        );
      },
    );

    test('incrementally reuses unaffected plain Markdown runs', () async {
      const firstSource = 'helo first\n\nwrld second\n';
      const secondSource = 'hello first\n\nwrld second\n';
      final first = await worker.project(
        const SpellingProjectionJob(
          filePath: '/tmp/incremental.md',
          source: firstSource,
          documentKind: DocumentKind.markdown,
          markdownMode: MarkdownMode.commonMark,
          languageId: 'en-Test',
          snapshot: _snapshot,
        ),
      );
      final second = await worker.project(
        const SpellingProjectionJob(
          filePath: '/tmp/incremental.md',
          source: secondSource,
          documentKind: DocumentKind.markdown,
          markdownMode: MarkdownMode.commonMark,
          languageId: 'en-Test',
          snapshot: SpellingSnapshotIdentity(
            bufferId: 'buffer',
            contentRevision: 2,
            documentKind: DocumentKind.markdown,
            contextGeneration: 1,
          ),
        ),
      );

      expect(first.runs.map((run) => run.text), ['helo first', 'wrld second']);
      expect(second.runs.map((run) => run.text), [
        'hello first',
        'wrld second',
      ]);
      expect(
        secondSource.substring(
          second.runs.last.atoms.first.sourceStart,
          second.runs.last.atoms.last.sourceEnd,
        ),
        'wrld second',
      );
      expect(second.runs.last.snapshot.contentRevision, 2);
    });

    test(
      'incremental Markdown projection agrees with a fresh structural parse',
      () async {
        final cases = <(String, String)>[
          ('```text\n\nhelo\n\n```\n', '```text\n\nhelop\n\n```\n'),
          ('<!--\n\nhelo\n\n-->\n', '<!--\n\nhelop\n\n-->\n'),
          ('---\n\nhelo\n\n---\n', '---\n\nhelop\n\n---\n'),
          ('<pre>\n\nhelo\n\n</pre>\n', '<pre>\n\nhelop\n\n</pre>\n'),
          ('- parent\n\n  helo\n', '- parent\n\n  helop\n'),
        ];
        for (final (oldSource, newSource) in cases) {
          await worker.project(
            SpellingProjectionJob(
              filePath: '/tmp/differential.md',
              source: oldSource,
              documentKind: DocumentKind.markdown,
              markdownMode: MarkdownMode.commonMark,
              languageId: 'en-Test',
              snapshot: _snapshot,
            ),
          );
          const nextSnapshot = SpellingSnapshotIdentity(
            bufferId: 'buffer',
            contentRevision: 2,
            documentKind: DocumentKind.markdown,
            contextGeneration: 1,
          );
          final incremental = await worker.project(
            SpellingProjectionJob(
              filePath: '/tmp/differential.md',
              source: newSource,
              documentKind: DocumentKind.markdown,
              markdownMode: MarkdownMode.commonMark,
              languageId: 'en-Test',
              snapshot: nextSnapshot,
            ),
          );
          final fresh = const MarkdownSpellingProjector().project(
            filePath: '/tmp/differential.md',
            source: newSource,
            mode: MarkdownMode.commonMark,
            languageId: 'en-Test',
            snapshot: nextSnapshot,
          );

          Object signature(SpellingProjectionResult projection) => [
            projection.complete,
            projection.message,
            for (final run in projection.runs)
              [
                run.text,
                switch (run.target) {
                  SpellingSourceTarget(:final filePath) => filePath,
                  _ => run.target.runtimeType.toString(),
                },
                for (final atom in run.atoms)
                  [
                    atom.logicalText,
                    atom.logicalStart,
                    atom.logicalEnd,
                    atom.sourceStart,
                    atom.sourceEnd,
                    atom.transformation.name,
                    atom.context.name,
                  ],
              ],
          ];

          expect(
            signature(incremental),
            equals(signature(fresh)),
            reason: 'Incremental mismatch for:\n$newSource',
          );
        }
      },
    );

    test('projection cache rebinds source targets after Save As', () async {
      const source = 'helo';
      final first = await worker.project(
        const SpellingProjectionJob(
          filePath: '/tmp/original.md',
          source: source,
          documentKind: DocumentKind.markdown,
          markdownMode: MarkdownMode.commonMark,
          languageId: 'en-Test',
          snapshot: _snapshot,
        ),
      );
      final saved = await worker.project(
        const SpellingProjectionJob(
          filePath: '/tmp/saved-as.md',
          source: source,
          documentKind: DocumentKind.markdown,
          markdownMode: MarkdownMode.commonMark,
          languageId: 'en-Test',
          snapshot: _snapshot,
        ),
      );

      expect(
        (first.runs.single.target as SpellingSourceTarget).filePath,
        '/tmp/original.md',
      );
      expect(
        (saved.runs.single.target as SpellingSourceTarget).filePath,
        '/tmp/saved-as.md',
      );
    });

    test('project custom words do not leak between contexts', () async {
      final accepted = await worker.check(
        context: _fixtureContext(
          project: 'one',
          revision: 1,
          words: const ['busystack'],
        ),
        runs: [_run('busystack')],
      );
      final rejected = await worker.check(
        context: _fixtureContext(project: 'two', revision: 0),
        runs: [_run('busystack')],
      );

      expect(accepted.occurrences, isEmpty);
      expect(
        rejected.occurrences.single.outcome,
        SpellingCheckOutcome.rejected,
      );
    });

    test('quoted corrections retain straight and curly punctuation', () async {
      for (final fixture in [
        (
          source: "'helo'",
          word: 'helo',
          suggestion: 'hello',
          expected: "'hello'",
        ),
        (
          source: '‘helo’',
          word: 'helo',
          suggestion: 'hello',
          expected: '‘hello’',
        ),
        (
          source: "'helo world'",
          word: 'helo',
          suggestion: 'hello',
          expected: "'hello world'",
        ),
        (
          source: "'hello wrld'",
          word: 'wrld',
          suggestion: 'world',
          expected: "'hello world'",
        ),
        (
          source: '‘hello wrld’',
          word: 'wrld',
          suggestion: 'world',
          expected: '‘hello world’',
        ),
        (
          source: "'don't wrld,'",
          word: 'wrld',
          suggestion: 'world',
          expected: "'don't world,'",
        ),
      ]) {
        final run = const MarkdownSpellingProjector()
            .project(
              filePath: '/tmp/quoted.md',
              source: fixture.source,
              mode: MarkdownMode.commonMark,
              languageId: 'en-Test',
              snapshot: _snapshot,
            )
            .runs
            .single;
        final checked = await worker.check(
          context: _fixtureContext(project: 'quoted', revision: 0),
          runs: [run],
        );
        final occurrence = checked.occurrences.firstWhere(
          (candidate) => candidate.word == fixture.word,
        );
        expect(
          const SpellingReplacementPlanner()
              .build(occurrence: occurrence, suggestion: fixture.suggestion)
              .applyToSource(fixture.source),
          fixture.expected,
        );
      }
    });

    test('quotation context survives projection and worker barriers', () async {
      for (final fixture in [
        (source: "'click `run` helo'", expected: "'click `run` hello'"),
        (source: r"'value $x$ helo'", expected: r"'value $x$ hello'"),
      ]) {
        final projection = const MarkdownSpellingProjector().project(
          filePath: '/tmp/barrier.md',
          source: fixture.source,
          mode: MarkdownMode.commonMark,
          languageId: 'en-Test',
          snapshot: _snapshot,
        );
        final checked = await worker.check(
          context: _fixtureContext(project: 'barrier', revision: 0),
          runs: projection.runs,
        );
        final occurrence = checked.occurrences.singleWhere(
          (candidate) => candidate.word == 'helo',
        );
        expect(occurrence.sourceEnd, fixture.source.length - 1);
        expect(
          const SpellingReplacementPlanner()
              .build(occurrence: occurrence, suggestion: 'hello')
              .applyToSource(fixture.source),
          fixture.expected,
        );
      }

      const xml = "<p>'value %project% helo'</p>";
      final xmlProjection = const WritersideXmlSpellingProjector().project(
        filePath: '/tmp/barrier.topic',
        source: xml,
        languageId: 'en-Test',
        snapshot: _snapshot,
      );
      final xmlChecked = await worker.check(
        context: _fixtureContext(project: 'barrier', revision: 0),
        runs: xmlProjection.runs,
      );
      final xmlOccurrence = xmlChecked.occurrences.singleWhere(
        (candidate) => candidate.word == 'helo',
      );
      expect(
        const SpellingReplacementPlanner()
            .build(occurrence: xmlOccurrence, suggestion: 'hello')
            .applyToSource(xml),
        "<p>'value %project% hello'</p>",
      );
    });

    test('quotation context survives a bounded worker chunk', () async {
      final middle = List.filled(9000, 'hello').join(' ');
      final text = "'hello $middle wrld'";
      final result = await worker.check(
        context: _fixtureContext(project: 'chunk-quote', revision: 0),
        runs: [_run(text)],
      );
      final occurrence = result.occurrences.singleWhere(
        (candidate) => candidate.word == 'wrld',
      );
      expect(occurrence.logicalEnd, text.length - 1);
      expect(
        text.replaceRange(
          occurrence.logicalStart,
          occurrence.logicalEnd,
          'world',
        ),
        "'hello $middle world'",
      );
    });

    test('removing a custom exception does not forbid a base word', () async {
      await worker.check(
        context: _fixtureContext(
          project: 'one',
          revision: 1,
          words: const ['hello'],
        ),
        runs: [_run('hello')],
      );
      final rebuilt = await worker.check(
        context: _fixtureContext(project: 'one', revision: 2),
        runs: [_run('hello')],
      );

      expect(rebuilt.occurrences, isEmpty);
    });

    test('prose around 64 KiB is checked across bounded chunks', () async {
      final fixtures = [
        List.filled(10000, 'hello').join(' '),
        List.filled(8000, 'hello 🙂').join(' '),
      ];
      expect(utf8.encode(fixtures.first).length, lessThan(64 * 1024));
      expect(utf8.encode(fixtures.last).length, greaterThan(64 * 1024));

      for (final middle in fixtures) {
        final text = 'helo $middle helo';
        final result = await worker.check(
          context: _fixtureContext(project: 'one', revision: 0),
          runs: [_run(text)],
        );

        expect(result.complete, isTrue);
        expect(result.error, isNull);
        expect(result.occurrences.map((item) => item.word), ['helo', 'helo']);
        expect(result.occurrences.first.logicalStart, 0);
        expect(result.occurrences.last.logicalEnd, text.length);
      }
    });

    test('isolates encoding and oversized-token failures', () async {
      final temporary = await Directory.systemTemp.createTemp(
        'busymark-token-failures-',
      );
      addTearDown(() async {
        if (await temporary.exists()) await temporary.delete(recursive: true);
      });
      final aff = File(p.join(temporary.path, 'latin.aff'));
      final dic = File(p.join(temporary.path, 'latin.dic'));
      await aff.writeAsString(
        'SET ISO8859-1\nTRY abcdefghijklmnopqrstuvwxyz\n',
      );
      await dic.writeAsString('1\nhello\n');
      final context = SpellingEngineContext(
        languageId: 'en-Test',
        affPath: aff.path,
        dicPath: dic.path,
        baseFingerprint: 'latin-fixture',
        personalRevision: 0,
        projectIdentity: 'token-failures',
        projectRevision: 0,
        customWords: const [],
      );

      final encodingText = 'helo Ελληνικά helo';
      final encodingResult = await worker.check(
        context: context,
        runs: [_run(encodingText)],
      );
      expect(encodingResult.complete, isFalse);
      expect(
        encodingResult.occurrences
            .where((item) => item.outcome == SpellingCheckOutcome.rejected)
            .map((item) => item.word),
        ['helo', 'helo'],
      );
      expect(
        encodingResult.occurrences
            .singleWhere(
              (item) => item.outcome == SpellingCheckOutcome.unchecked,
            )
            .word,
        'Ελληνικά',
      );

      for (final oversized in ['x' * (70 * 1024), 'é' * (35 * 1024)]) {
        final oversizedText = 'helo $oversized,wrld';
        final oversizedResult = await worker.check(
          context: context,
          runs: [_run(oversizedText)],
        );
        expect(oversizedResult.complete, isFalse);
        expect(
          oversizedResult.occurrences
              .where((item) => item.outcome == SpellingCheckOutcome.rejected)
              .map((item) => item.word),
          ['helo', 'wrld'],
        );
        final unchecked = oversizedResult.occurrences.singleWhere(
          (item) => item.outcome == SpellingCheckOutcome.unchecked,
        );
        expect(unchecked.word, oversized);
        expect(unchecked.logicalStart, 'helo '.length);
        expect(unchecked.logicalEnd, 'helo '.length + oversized.length);
      }
    });

    test('normal, large, and superseded checks stay bounded', () async {
      final context = _fixtureContext(project: 'performance', revision: 0);
      final normalWatch = Stopwatch()..start();
      final normal = await worker.check(
        context: context,
        runs: [_run(List.filled(200, 'hello').join(' '))],
      );
      normalWatch.stop();

      final largeRuns = [
        for (var index = 0; index < 128; index++)
          _run(List.filled(256, index.isEven ? 'hello' : 'helo').join(' ')),
      ];
      final largeWatch = Stopwatch()..start();
      final first = worker.check(context: context, runs: largeRuns);
      final superseded = worker.check(context: context, runs: largeRuns);
      final latest = worker.check(context: context, runs: largeRuns);
      final results = await Future.wait([first, superseded, latest]);
      largeWatch.stop();

      final suggestionWatch = Stopwatch()..start();
      final suggestions = await worker.suggestions(
        context: context,
        word: 'helo',
      );
      suggestionWatch.stop();
      debugPrint(
        'spelling benchmark: normal=${normalWatch.elapsedMilliseconds}ms '
        'large/latest=${largeWatch.elapsedMilliseconds}ms '
        'suggestion=${suggestionWatch.elapsedMilliseconds}ms',
      );

      expect(normal.complete, isTrue);
      expect(results.last.complete, isTrue);
      expect(results.take(2).any((result) => result.cancelled), isTrue);
      expect(suggestions, contains('hello'));
      expect(normalWatch.elapsed, lessThan(const Duration(seconds: 5)));
      expect(largeWatch.elapsed, lessThan(const Duration(seconds: 30)));
      expect(suggestionWatch.elapsed, lessThan(const Duration(seconds: 5)));
    }, timeout: const Timeout(Duration(seconds: 45)));
  });
}

SpellingEngineContext _fixtureContext({
  required String project,
  required int revision,
  List<String> words = const [],
  String languageId = 'en-Test',
}) {
  final fixture = p.join(
    Directory.current.path,
    'packages',
    'busymark_spellcheck_native',
    'test',
    'fixtures',
  );
  return SpellingEngineContext(
    languageId: languageId,
    affPath: p.join(fixture, 'test.aff'),
    dicPath: p.join(fixture, 'test.dic'),
    baseFingerprint: 'controlled-fixture',
    personalRevision: 0,
    projectIdentity: project,
    projectRevision: revision,
    customWords: words,
  );
}

SpellingProseRun _run(String text) => SpellingProseRun(
  id: 'run-${text.length}',
  text: text,
  languageId: 'en-Test',
  atoms: const [],
  target: const SpellingSourceTarget(filePath: '/tmp/test.md'),
  snapshot: _snapshot,
);

SpellingProseRun _runFor(
  String text, {
  required SpellingSnapshotIdentity snapshot,
  String languageId = 'en-Test',
}) => SpellingProseRun(
  id: 'run-${text.length}',
  text: text,
  languageId: languageId,
  atoms: const [],
  target: const SpellingSourceTarget(filePath: '/tmp/test.md'),
  snapshot: snapshot,
);

SpellingSessionInput _sessionInput({
  required String id,
  required String root,
  required String text,
  required AppSettings settings,
  int revision = 0,
}) {
  var buffer = DocumentBuffer.untitled(id: id, name: '$id.md', text: text);
  if (revision != 0) buffer = buffer.copyWith(revision: revision);
  return SpellingSessionInput(
    buffer: buffer,
    workspace: Workspace(
      id: 'workspace-$id',
      rootPath: root,
      kind: WorkspaceKind.markdownFolder,
      openedAt: DateTime(2026),
      files: const [],
      diagnostics: const [],
    ),
    settings: settings,
    documentKind: DocumentKind.markdown,
    markdownMode: MarkdownMode.commonMark,
  );
}

SpellingWordStoreSnapshot _wordSnapshot(String word) =>
    SpellingWordStoreSnapshot(
      revision: 1,
      wordsByLanguage: {
        'en-Test': [SpellingWordEntry(key: word, display: word)],
      },
    );

Future<String> _createFixtureBundle(Directory temporary) async {
  final fixture = p.join(
    Directory.current.path,
    'packages',
    'busymark_spellcheck_native',
    'test',
    'fixtures',
  );
  final bundle = Directory(p.join(temporary.path, 'bundle'));
  await bundle.create(recursive: true);
  final sourceAff = File(p.join(fixture, 'test.aff'));
  final sourceDic = File(p.join(fixture, 'test.dic'));
  final affChecksum = await sha256.bind(sourceAff.openRead()).first;
  final dicChecksum = await sha256.bind(sourceDic.openRead()).first;
  await File(p.join(bundle.path, 'dictionaries.json')).writeAsString(
    jsonEncode({
      'schemaVersion': 2,
      'dictionaries': [
        {
          'resourceId': 'en-Test',
          'id': 'en-Test',
          'knownValidProbe': 'hello',
          'locales': ['en-Test'],
          'label': 'Test English',
          'affSourcePath': 'test/test.aff',
          'dicSourcePath': 'test/test.dic',
          'affDownloadUrl': 'https://example.invalid/test.aff',
          'dicDownloadUrl': 'https://example.invalid/test.dic',
          'affSize': await sourceAff.length(),
          'dicSize': await sourceDic.length(),
          'sourceRevision': 'fixture',
          'affSha256': affChecksum.toString(),
          'dicSha256': dicChecksum.toString(),
        },
      ],
    }),
  );
  final installed = Directory(
    p.join(temporary.path, 'dictionary-storage', 'downloaded', 'en-Test'),
  );
  await installed.create(recursive: true);
  await sourceAff.copy(p.join(installed.path, 'dictionary.aff'));
  await sourceDic.copy(p.join(installed.path, 'dictionary.dic'));
  await File(p.join(installed.path, 'manifest.json')).writeAsString(
    jsonEncode({
      'schemaVersion': 1,
      'kind': 'downloaded',
      'resourceId': 'en-Test',
      'id': 'en-Test',
      'locales': ['en-Test'],
      'label': 'Test English',
      'sourceRevision': 'fixture',
      'affPath': 'dictionary.aff',
      'dicPath': 'dictionary.dic',
      'affSha256': affChecksum.toString(),
      'dicSha256': dicChecksum.toString(),
    }),
  );
  return bundle.path;
}

Future<({String bundle, String aff, String dic})> _createAliasedFixtureBundle(
  Directory temporary,
) async {
  final fixture = p.join(
    Directory.current.path,
    'packages',
    'busymark_spellcheck_native',
    'test',
    'fixtures',
  );
  final aff = File(p.join(fixture, 'test.aff'));
  final dic = File(p.join(fixture, 'test.dic'));
  final affChecksum = await sha256.bind(aff.openRead()).first;
  final dicChecksum = await sha256.bind(dic.openRead()).first;
  final bundle = Directory(p.join(temporary.path, 'alias-bundle'));
  await bundle.create(recursive: true);
  await File(p.join(bundle.path, 'dictionaries.json')).writeAsString(
    jsonEncode({
      'schemaVersion': 2,
      'dictionaries': [
        {
          'resourceId': 'nl-AW',
          'id': 'nl-AW',
          'knownValidProbe': 'hello',
          'locales': ['nl-AW', 'nl-NL'],
          'label': 'Dutch',
          'affSourcePath': 'nl/test.aff',
          'dicSourcePath': 'nl/test.dic',
          'affDownloadUrl': 'https://example.invalid/test.aff',
          'dicDownloadUrl': 'https://example.invalid/test.dic',
          'affSize': await aff.length(),
          'dicSize': await dic.length(),
          'sourceRevision': 'fixture',
          'affSha256': affChecksum.toString(),
          'dicSha256': dicChecksum.toString(),
        },
      ],
    }),
  );
  final installed = Directory(
    p.join(temporary.path, 'dictionary-storage', 'downloaded', 'nl-AW'),
  );
  await installed.create(recursive: true);
  await aff.copy(p.join(installed.path, 'dictionary.aff'));
  await dic.copy(p.join(installed.path, 'dictionary.dic'));
  await File(p.join(installed.path, 'manifest.json')).writeAsString(
    jsonEncode({
      'schemaVersion': 1,
      'kind': 'downloaded',
      'resourceId': 'nl-AW',
      'id': 'nl-AW',
      'locales': ['nl-AW', 'nl-NL'],
      'label': 'Dutch',
      'sourceRevision': 'fixture',
      'affPath': 'dictionary.aff',
      'dicPath': 'dictionary.dic',
      'affSha256': affChecksum.toString(),
      'dicSha256': dicChecksum.toString(),
    }),
  );
  return (bundle: bundle.path, aff: aff.path, dic: dic.path);
}

Map<String, Object?> _resourceJson(SpellingDictionaryResource resource) => {
  'resourceId': resource.resourceId,
  'id': resource.id,
  'knownValidProbe': resource.knownValidProbe,
  'locales': resource.locales,
  'label': resource.label,
  'affSourcePath': resource.affSourcePath,
  'dicSourcePath': resource.dicSourcePath,
  'affDownloadUrl': resource.affDownloadUrl.toString(),
  'dicDownloadUrl': resource.dicDownloadUrl.toString(),
  'affSize': resource.affSize,
  'dicSize': resource.dicSize,
  'sourceRevision': resource.sourceRevision,
  'affSha256': resource.affSha256,
  'dicSha256': resource.dicSha256,
};

Future<List<FileSystemEntity>> _publishedDirectories(String rootPath) async {
  final root = Directory(rootPath);
  if (!await root.exists()) return const [];
  return root
      .list()
      .where(
        (entity) =>
            entity is Directory && !p.basename(entity.path).startsWith('.'),
      )
      .toList();
}

Future<void> _waitFor(
  bool Function() predicate, {
  Duration timeout = const Duration(seconds: 10),
}) async {
  final watch = Stopwatch()..start();
  while (!predicate()) {
    if (watch.elapsed > timeout) {
      throw TimeoutException('Timed out waiting for spelling state.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

final class _RecordingNavigatorObserver extends NavigatorObserver {
  int popCount = 0;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    popCount++;
    super.didPop(route, previousRoute);
  }
}

Future<void> _pumpWidgetUntil(
  WidgetTester tester,
  bool Function() predicate, {
  Duration timeout = const Duration(seconds: 10),
}) async {
  final watch = Stopwatch()..start();
  while (!predicate()) {
    if (watch.elapsed > timeout) {
      throw TimeoutException('Timed out waiting for spelling widget state.');
    }
    await tester.pump(const Duration(milliseconds: 20));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
  }
}

final class _SpellingMemorySettingsStore implements LocalSettingsStore {
  @override
  Future<Map<String, Object?>> load() async => {};

  @override
  Future<void> save(Map<String, Object?> json) async {}
}

final class _DelayedAtomicFileWriter extends AtomicFileWriter {
  _DelayedAtomicFileWriter();

  final Completer<void> started = Completer<void>();
  final Completer<void> _release = Completer<void>();

  void releaseIfNeeded() {
    if (!_release.isCompleted) _release.complete();
  }

  @override
  Future<void> writeBytes(
    String targetPath,
    List<int> bytes, {
    required bool overwrite,
    SaveDestination? authorization,
    FutureOr<void> Function()? beforePublish,
    void Function()? checkBeforeCommit,
    FutureOr<bool> Function(String replacedPath)? acceptReplaced,
  }) async {
    await super.writeBytes(
      targetPath,
      bytes,
      overwrite: overwrite,
      beforePublish: () async {
        if (!started.isCompleted) started.complete();
        await _release.future;
        await beforePublish?.call();
      },
      acceptReplaced: acceptReplaced,
    );
  }
}

final class _ToggleFailAtomicFileWriter extends AtomicFileWriter {
  bool failWrites = false;
  String? conflictRecoveryPath;
  List<int>? conflictDestinationBytes;
  var writeCount = 0;

  @override
  Future<void> writeBytes(
    String targetPath,
    List<int> bytes, {
    required bool overwrite,
    SaveDestination? authorization,
    FutureOr<void> Function()? beforePublish,
    void Function()? checkBeforeCommit,
    FutureOr<bool> Function(String replacedPath)? acceptReplaced,
  }) async {
    writeCount++;
    if (failWrites) {
      throw FileSystemException('Injected spelling word-store failure.');
    }
    final recoveryPath = conflictRecoveryPath;
    if (recoveryPath != null) {
      final destinationBytes = conflictDestinationBytes;
      if (destinationBytes == null) {
        throw StateError('Conflict destination bytes were not configured.');
      }
      await File(targetPath).parent.create(recursive: true);
      await File(targetPath).writeAsBytes(destinationBytes, flush: true);
      await File(recoveryPath).writeAsBytes(bytes, flush: true);
      throw AtomicFileChangedException(targetPath, recoveryPath: recoveryPath);
    }
    await super.writeBytes(
      targetPath,
      bytes,
      overwrite: overwrite,
      beforePublish: beforePublish,
      checkBeforeCommit: checkBeforeCommit,
      acceptReplaced: acceptReplaced,
    );
  }
}

final class _GatedSpellingAtomicFileWriter extends AtomicFileWriter {
  Completer<void> entered = Completer<void>();
  Completer<void> release = Completer<void>();
  bool _hold = false;

  void holdNextWrite() {
    entered = Completer<void>();
    release = Completer<void>();
    _hold = true;
  }

  @override
  Future<void> writeBytes(
    String targetPath,
    List<int> bytes, {
    required bool overwrite,
    SaveDestination? authorization,
    FutureOr<void> Function()? beforePublish,
    void Function()? checkBeforeCommit,
    FutureOr<bool> Function(String replacedPath)? acceptReplaced,
  }) async {
    if (_hold) {
      _hold = false;
      entered.complete();
      await release.future;
    }
    await super.writeBytes(
      targetPath,
      bytes,
      overwrite: overwrite,
      beforePublish: beforePublish,
      checkBeforeCommit: checkBeforeCommit,
      acceptReplaced: acceptReplaced,
    );
  }
}

final class _PostExchangeAtomicFileWriter extends AtomicFileWriter {
  final Completer<void> exchanged = Completer<void>();
  final Completer<void> _release = Completer<void>();

  void releaseIfNeeded() {
    if (!_release.isCompleted) _release.complete();
  }

  @override
  Future<void> writeBytes(
    String targetPath,
    List<int> bytes, {
    required bool overwrite,
    SaveDestination? authorization,
    FutureOr<void> Function()? beforePublish,
    void Function()? checkBeforeCommit,
    FutureOr<bool> Function(String replacedPath)? acceptReplaced,
  }) async {
    await super.writeBytes(
      targetPath,
      bytes,
      overwrite: overwrite,
      beforePublish: beforePublish,
      checkBeforeCommit: checkBeforeCommit,
      acceptReplaced: acceptReplaced == null
          ? null
          : (replacedPath) async {
              if (!exchanged.isCompleted) exchanged.complete();
              await _release.future;
              return acceptReplaced(replacedPath);
            },
    );
  }
}

final class _RejectedExchangeAtomicFileWriter extends AtomicFileWriter {
  final Completer<void> beforeValidated = Completer<void>();
  final Completer<void> exchanged = Completer<void>();
  final Completer<void> _releaseBefore = Completer<void>();
  final Completer<void> _releaseValidation = Completer<void>();

  void releaseBeforeExchange() {
    if (!_releaseBefore.isCompleted) _releaseBefore.complete();
  }

  void releaseValidation() {
    if (!_releaseValidation.isCompleted) _releaseValidation.complete();
  }

  void releaseIfNeeded() {
    releaseBeforeExchange();
    releaseValidation();
  }

  @override
  Future<void> writeBytes(
    String targetPath,
    List<int> bytes, {
    required bool overwrite,
    SaveDestination? authorization,
    FutureOr<void> Function()? beforePublish,
    void Function()? checkBeforeCommit,
    FutureOr<bool> Function(String replacedPath)? acceptReplaced,
  }) async {
    await super.writeBytes(
      targetPath,
      bytes,
      overwrite: overwrite,
      beforePublish: () async {
        await beforePublish?.call();
        if (!beforeValidated.isCompleted) beforeValidated.complete();
        await _releaseBefore.future;
      },
      acceptReplaced: acceptReplaced == null
          ? null
          : (replacedPath) async {
              if (!exchanged.isCompleted) exchanged.complete();
              await _releaseValidation.future;
              return acceptReplaced(replacedPath);
            },
    );
  }
}
