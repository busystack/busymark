import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:busymark/src/bookmarks/bookmark.dart';
import 'package:busymark/src/bookmarks/bookmark_store.dart';
import 'package:busymark/src/core/anchored_path_guard.dart';
import 'package:busymark/src/core/busymark_exception.dart';
import 'package:busymark/src/core/file_publication.dart';
import 'package:busymark/src/core/linux_file_identity.dart';
import 'package:busymark/src/document/text_format_metadata.dart';
import 'package:busymark/src/workspace/bookmark_resolution.dart';
import 'package:busymark/src/workspace/workspace_service.dart';
import 'package:busymark/src/writerside/writerside_file_publication.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

class _FaultStore extends BookmarkStore {
  _FaultStore(File file) : super(file: file);
  bool fail = false;
  @override
  Future<void> saveCatalog(File target, Bookmarks next) async {
    if (fail) {
      throw FileSystemException('Interrupted catalog write', target.path);
    }
    await super.saveCatalog(target, next);
  }
}

// Terminate the writing isolate without running its finally blocks. The next
// reader only has the prepared intent and the real filesystem to work with.
Future<void> _interruptedMove(
  (String, String, String, bool, SendPort) input,
) async {
  final (catalog, from, to, commit, port) = input;
  final store = BookmarkStore(file: File(catalog));
  await store.publish<void>([FilePublication.move(from, to)], () async {
    if (commit) await Directory(from).rename(to);
    Isolate.exit(port, 'interrupted');
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const content = '# Original\n\nBody\n';
  late Directory root, folder;
  late File file, catalog, journal;
  late _FaultStore store;
  late Bookmark item;
  late WorkspaceService service;
  final resolver = BookmarkResolver(const WorkspaceService(), [], null);

  setUp(() async {
    root = await Directory.systemTemp.createTemp('bm-reconcile-');
    folder = await Directory(p.join(root.path, 'project')).create();
    file = await File(p.join(folder.path, 'doc.md')).writeAsString(content);
    catalog = File(p.join(root.path, 'state', 'bookmarks.json'));
    journal = File('${catalog.path}.pending');
    store = _FaultStore(catalog);
    service = WorkspaceService(publish: store.publish);
    item = Bookmark(
      BookmarkTarget.local(
        BookmarkKind.document,
        file.path,
        owner: folder.path,
        anchor: BookmarkAnchor.capture(content, content.indexOf('Body')),
      ),
      'Marked',
      description: 'Keep',
    );
    await store.update((c) => c.add(item));
  });
  tearDown(() => root.delete(recursive: true));

  Future<Bookmarks> restart() => BookmarkStore(file: catalog).read();

  test(
    'failed add never advances remembered list or publishes metadata',
    () async {
      final second = BookmarkList('Research');
      final before = await store.update((c) => c.addList(second));
      store.fail = true;
      await expectLater(
        store.update(
          (c) => c.add(item.copyWith(id: 'additional'), to: second.id),
        ),
        throwsA(isA<FileSystemException>()),
      );
      expect(jsonEncode(await restart()), jsonEncode(before));
    },
  );

  test(
    'pending publication replays a v1 catalog and preserves list provenance',
    () async {
      final data = jsonDecode(await catalog.readAsString());
      data['version'] = 1;
      data.remove('lastUsedId');
      final first = data['lists'][0];
      first['name'] = 'Bookmarks';
      first.remove('systemNamed');
      first['entries'][0]['mnemonic'] = 'X';
      first['entries'][0].remove('createdAt');
      first['entries'][0].remove('updatedAt');
      await catalog.writeAsString(jsonEncode(data));
      store.fail = true;
      await WorkspaceService(
        publish: store.publish,
      ).saveTextReplacingPathIfUnchanged(
        file.path,
        'prefix\n$content',
        expectedSnapshot: await service.fileSnapshot(file.path),
      );
      expect(journal.existsSync(), isTrue);
      final recovered = await restart();
      expect(recovered.lists.single.systemNamed, isTrue);
      expect(recovered.lastUsedId, recovered.defaultId);
      expect(recovered.find(item.id)!.createdAt, isNull);
      expect(recovered.find(item.id)!.updatedAt, isNull);
      expect(
        recovered.find(item.id)?.target.identity,
        LinuxFileIdentity.durable(file.path),
      );
      expect(recovered.find(item.id)?.description, 'Keep');
      expect(journal.existsSync(), isFalse);
      expect(jsonDecode(await catalog.readAsString())['version'], 2);
    },
  );

  test(
    'failed catalog publication leaves a private replayable save, independent of history',
    () async {
      store.fail = true;
      final save = WorkspaceService(
        publish: store.publish,
        beforeNewFilePublish: (_) async {
          expect(await journal.exists(), isTrue);
          expect((await journal.stat()).mode & 0x1ff, 0x180);
          expect(await file.readAsString(), content);
        },
      );
      await save.saveTextReplacingPathIfUnchanged(
        file.path,
        'prefix\n$content',
        expectedSnapshot: await service.fileSnapshot(file.path),
      );
      expect(await file.readAsString(), 'prefix\n$content');
      final intent = await journal.readAsString();
      expect(intent, isNot(contains('Body')));
      expect(
        Bookmarks.fromJson(
          jsonDecode(await catalog.readAsString()),
        ).find(item.id)!.target.identity,
        item.target.identity,
      );
      final restored = (await restart()).find(item.id)!;
      expect(restored.description, 'Keep');
      expect(restored.createdAt, item.createdAt);
      expect(restored.updatedAt, item.updatedAt);
      expect(restored.target.identity, LinuxFileIdentity.durable(file.path));
      expect(await resolver.resolve(restored.target), BookmarkStatus.available);
      expect(await journal.exists(), isFalse);
      // Simulate losing only the final unlink after the catalog was replaced.
      await journal.writeAsString(intent);
      expect(jsonEncode((await restart()).find(item.id)), jsonEncode(restored));
      expect(await journal.exists(), isFalse);
    },
  );

  for (final failSecond in [false, true]) {
    test(
      'repeated saves with a blocked catalog and second failure=$failSecond',
      () async {
        store.fail = true;
        final first = await service.saveTextReplacingPathIfUnchanged(
          file.path,
          'first',
          expectedSnapshot: await service.fileSnapshot(file.path),
        );
        final firstId = LinuxFileIdentity.durable(file.path);
        final second = WorkspaceService(
          publish: store.publish,
          beforeNewFilePublish: (_) async {
            if (failSecond) throw StateError('cancel');
          },
        );
        final save = second.saveTextReplacingPathIfUnchanged(
          file.path,
          'second',
          expectedSnapshot: first,
        );
        if (failSecond) {
          await expectLater(save, throwsStateError);
        } else {
          await save;
        }
        expect(await file.readAsString(), failSecond ? 'first' : 'second');
        expect(await journal.exists(), isTrue);
        final restored = (await restart()).find(item.id)!;
        expect(restored.target.identity, LinuxFileIdentity.durable(file.path));
        expect(restored.target.identity, failSecond ? firstId : isNot(firstId));
        expect(await journal.exists(), isFalse);
      },
    );
  }

  test(
    'a racing same-byte replacement cannot transfer the original bookmark',
    () async {
      final racing = WorkspaceService(
        publish: store.publish,
        beforeNewFilePublish: (_) async {
          await file.rename(p.join(folder.path, 'original.md'));
          await file.writeAsString(content);
        },
      );
      await racing.saveTextReplacingPathIfUnchanged(
        file.path,
        'next',
        expectedSnapshot: await service.fileSnapshot(file.path),
      );
      final stale = (await restart()).find(item.id)!;
      expect(stale.target.identity, item.target.identity);
      expect(await resolver.resolve(stale.target), BookmarkStatus.missing);
    },
  );

  test(
    'Writerside rejects a same-byte replacement after journal preparation',
    () async {
      final anchor = await captureCanonicalDirectoryAnchor(folder.path);
      final moved = p.join(folder.path, 'original.md');
      String? replacement;
      await expectLater(
        WritersideFileUpdate.topicRename.replace(
          anchor,
          file.path,
          'updated reference',
          expectedCurrentSource: content,
          publish: store.publish,
          beforePublish: (path) async {
            expect(await journal.exists(), isTrue);
            await File(path).rename(moved);
            await file.writeAsString(content);
            replacement = LinuxFileIdentity.durable(path);
          },
        ),
        throwsA(
          isA<BusyMarkException>().having(
            (e) => e.code,
            'code',
            'writerside.topic-file.tree-changed',
          ),
        ),
      );
      expect(replacement, isNotNull);
      expect(LinuxFileIdentity.durable(file.path), replacement);
      expect(LinuxFileIdentity.durable(moved), item.target.identity);
      expect(await file.readAsString(), content);
      final stale = (await restart()).find(item.id)!;
      expect(jsonEncode(stale), jsonEncode(item));
      expect(await resolver.resolve(stale.target), BookmarkStatus.missing);
      expect(await journal.exists(), isFalse);
    },
  );

  test(
    'Writerside retains the reviewed inode until bookmark reconciliation',
    () async {
      final anchor = await captureCanonicalDirectoryAnchor(folder.path);
      late String displaced;
      await WritersideFileUpdate.topicRename.replace(
        anchor,
        file.path,
        'updated reference',
        expectedCurrentSource: content,
        publish: <T>(changes, operation) => store.publish<T>(changes, () async {
          final result = await operation();
          displaced = changes.single.staged!;
          expect(LinuxFileIdentity.durable(displaced), item.target.identity);
          expect(await File(displaced).readAsString(), content);
          return result;
        }),
      );
      expect(await File(displaced).exists(), isFalse);
      expect(await file.readAsString(), 'updated reference');
      final updated = (await restart()).find(item.id)!;
      expect(updated.target.identity, LinuxFileIdentity.durable(file.path));
      expect(updated.target.identity, isNot(item.target.identity));
      expect(await journal.exists(), isFalse);
    },
  );

  test(
    'publication waits for the first bookmark still being committed',
    () async {
      final fresh = File(p.join(root.path, 'fresh', 'bookmarks.json'));
      final creator = BookmarkStore(file: fresh);
      final publisher = BookmarkStore(file: fresh);
      final destination = p.join(folder.path, 'moved.md');
      late Future<File> publication;
      await creator.update((c) {
        // The creator holds the state lock but no catalog has appeared yet.
        expect(fresh.existsSync(), isFalse);
        publication = publisher.publish([
          FilePublication.move(file.path, destination),
        ], () => file.rename(destination));
        return c.add(item);
      });
      await publication;
      final saved = (await creator.read()).find(item.id)!;
      expect(saved.target.path, destination);
      expect(await resolver.resolve(saved.target), BookmarkStatus.available);
    },
  );

  test(
    'first bookmark creation rechecks the target after a racing save',
    () async {
      final fresh = File(p.join(root.path, 'fresh', 'bookmarks.json'));
      final creator = BookmarkStore(file: fresh);
      final publisher = BookmarkStore(file: fresh);
      late Future<Bookmarks> creation;
      final racing = WorkspaceService(
        publish: publisher.publish,
        beforeNewFilePublish: (_) async {
          expect(await fresh.exists(), isFalse);
          creation = creator.update((c) {
            // The same guard used by the Add Bookmark action under the lock.
            return resolver.current(item.target) ? c.add(item) : c;
          });
          await Future.any<void>([
            creation.then<void>((_) {}),
            Future<void>.delayed(const Duration(milliseconds: 100)),
          ]);
        },
      );
      await racing.saveTextReplacingPathIfUnchanged(
        file.path,
        'changed',
        expectedSnapshot: await racing.fileSnapshot(file.path),
      );
      expect((await creation).entries, isEmpty);
      expect(await fresh.exists(), isFalse);
      final current = Bookmark(
        BookmarkTarget.local(BookmarkKind.document, file.path),
        'Current',
      );
      await creator.update((c) => c.add(current));
      expect((await publisher.read()).entries.single.id, current.id);
    },
  );

  test(
    'unknown recovery formats remain authoritative and block unrecorded changes',
    () async {
      const corrupt = '{"version":123}';
      await journal.writeAsString(corrupt);
      await expectLater(store.read(), throwsFormatException);
      await expectLater(
        service.saveTextReplacingPathIfUnchanged(
          file.path,
          'replacement',
          expectedSnapshot: await service.fileSnapshot(file.path),
        ),
        throwsFormatException,
      );
      expect(await file.readAsString(), content);
      expect(await journal.readAsString(), corrupt);
    },
  );

  test(
    'Writerside replacement topic survives a catalog write failure',
    () async {
      final module = Directory(p.join(root.path, 'manual'))..createSync();
      final fixture = Directory('test/fixtures/writerside/toc_ui');
      for (final f in fixture.listSync(recursive: true).whereType<File>()) {
        final path = p.join(
          module.path,
          p.relative(f.path, from: fixture.path),
        );
        File(path).parent.createSync(recursive: true);
        f.copySync(path);
      }
      final workspace = await service.openPath(module.path);
      final path = p.join(module.path, 'topics', 'details.topic');
      final b = Bookmark(workspaceTarget(workspace, path), 'Topic');
      await store.update((c) => c.add(b));
      final plan = await service.prepareWritersideTopicRename(
        workspace,
        topicPath: path,
        newFileName: 'renamed.topic',
        topicModuleRoot: module.path,
      );
      store.fail = true;
      final result = await service.applyWritersideTopicRename(plan);
      expect(await File(path).exists(), isFalse);
      final restored = (await restart()).find(b.id)!;
      expect(restored.target.path, result.newTopicPath);
      expect(await resolver.resolve(restored.target), BookmarkStatus.available);
    },
  );

  for (final commit in [false, true]) {
    test(
      'directory move interrupted with publication=$commit replays only matching descendants',
      () async {
        final dest = p.join(root.path, 'moved');
        final directory = Bookmark(
          BookmarkTarget.local(BookmarkKind.folder, folder.path),
          'Root',
        );
        await store.update((c) => c.add(directory));
        final port = ReceivePort();
        addTearDown(port.close);
        await Isolate.spawn(_interruptedMove, (
          catalog.path,
          folder.path,
          dest,
          commit,
          port.sendPort,
        ), onError: port.sendPort);
        expect(await port.first, 'interrupted');
        expect(await journal.exists(), isTrue);
        final next = await restart();
        final expected = commit ? dest : folder.path;
        expect(next.find(directory.id)!.target.path, expected);
        expect(next.find(item.id)!.target.owner, expected);
        expect(next.find(item.id)!.target.path, p.join(expected, 'doc.md'));
        expect(await journal.exists(), isFalse);
        for (final b in next.entries) {
          expect(await resolver.resolve(b.target), BookmarkStatus.available);
        }
      },
    );
  }

  test(
    'an unavailable destination retains evidence and a replacement is never adopted',
    () async {
      final workspace = await service.openPath(folder.path);
      store.fail = true;
      final next = await service.renameEntity(workspace, file.path, 'other.md');
      final original = await File(next).rename(p.join(root.path, 'offline.md'));
      expect((await restart()).find(item.id)!.target.path, file.path);
      expect(await journal.exists(), isTrue);
      await File(next).writeAsString(content);
      expect((await restart()).find(item.id)!.target.path, file.path);
      await File(next).delete();
      await original.rename(next);
      expect((await restart()).find(item.id)!.target.path, next);
      expect(await journal.exists(), isFalse);
    },
  );

  test('replay cannot undo an explicit retarget or remove metadata', () async {
    final workspace = await service.openPath(folder.path);
    store.fail = true;
    final next = await service.renameEntity(workspace, file.path, 'other.md');
    final saved = await File(next).rename(p.join(root.path, 'offline.md'));
    await file.writeAsString('new');
    final chosen = item.copyWith(
      target: BookmarkTarget.local(BookmarkKind.document, file.path),
      name: 'Chosen',
    );
    final retargeted = await BookmarkStore(
      file: catalog,
    ).update((c) => c.replace(chosen));
    final committed = retargeted.find(item.id)!;
    expect(committed.createdAt, item.createdAt);
    expect(committed.updatedAt!.isAfter(item.updatedAt!), isTrue);
    expect(committed.target.identity, chosen.target.identity);
    await saved.rename(next);
    expect(jsonEncode((await restart()).find(item.id)), jsonEncode(committed));
    expect(await journal.exists(), isFalse);
  });

  test(
    'a reader cannot publish tentative batch exchanges that roll back',
    () async {
      final second = await File(
        p.join(folder.path, 'second.md'),
      ).writeAsString(content);
      final b = Bookmark(
        BookmarkTarget.local(BookmarkKind.document, second.path),
        'Second',
      );
      await store.update((c) => c.add(b));
      final writes = [
        for (final f in [file, second])
          WorkspaceBatchTextWrite(
            path: f.path,
            text: 'changed',
            expectedSnapshot: await service.fileSnapshot(f.path),
            format: TextFormatMetadata.utf8Lf,
          ),
      ];
      late Future<Bookmarks> reader;
      var read = false;
      final failing = WorkspaceService(
        publish: store.publish,
        afterBatchFileCommit: (_, count) async {
          if (count == 1) {
            reader = restart().whenComplete(() => read = true);
          } else {
            expect(read, isFalse);
            throw StateError('rollback');
          }
        },
      );
      await expectLater(
        failing.saveFormattedTextBatch(writes),
        throwsStateError,
      );
      expect(
        (await reader).find(item.id)!.target.identity,
        item.target.identity,
      );
      expect(await journal.exists(), isFalse);
      store.fail = true;
      await service.saveFormattedTextBatch(writes);
      expect(await journal.exists(), isTrue);
      final restored = await restart();
      for (final target in restored.entries.map((b) => b.target)) {
        expect(target.identity, LinuxFileIdentity.durable(target.path));
        expect(await File(target.path).readAsString(), 'changed');
      }
    },
  );

  test('a weak legacy identity never matches a reused inode', () async {
    const version = (
      identity: '3:10:42',
      inodeIdentity: '3:10:42',
      mode: 0,
      size: 10,
      modified: (1, 2),
      changed: (3, 4),
    );
    expect(LinuxFileIdentity.durableIdentity(version, () => null), isNull);
    final handle = LinuxFileIdentity.durableIdentity(
      version,
      () => 'generation1',
    )!;
    String? live = version.identity;
    final fake = BookmarkResolver(service, [], null, readIdentity: (_) => live);
    BookmarkTarget identified(String id) => BookmarkTarget.fromJson({
      ...BookmarkTarget.local(BookmarkKind.document, file.path).toJson(),
      'identity': id,
    });
    final weak = identified(version.identity);
    expect(fake.current(weak), isFalse);
    expect(await fake.resolve(weak), BookmarkStatus.unavailable);
    live = handle;
    expect(await fake.resolve(weak), BookmarkStatus.unavailable);
    final original = identified(handle);
    expect(await fake.resolve(original), BookmarkStatus.available);
    live = LinuxFileIdentity.durableIdentity(version, () => 'generation2');
    expect(await fake.resolve(original), BookmarkStatus.missing);
    expect(fake.current(original), isFalse);
    live = null;
    expect(await fake.resolve(original), BookmarkStatus.unavailable);
  });

  test(
    'device renumbering requires verified storage or explicit relocation',
    () async {
      final t = item.target.withAnchor(null);
      for (final path in [t.path, t.owner!]) {
        var remounted = true;
        final fake = BookmarkResolver(
          service,
          [],
          null,
          readIdentity: (candidate) {
            final id = LinuxFileIdentity.durable(candidate)!;
            return remounted && candidate == path
                ? '987:654:${id.split(':').skip(2).join(':')}'
                : id;
          },
        );
        expect(fake.current(t), isFalse);
        expect(await fake.resolve(t), BookmarkStatus.unavailable);
        remounted = false;
        expect(await fake.resolve(t), BookmarkStatus.available);
      }
    },
  );
}
