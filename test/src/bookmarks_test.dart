import 'dart:convert';
import 'dart:io';

import 'package:busymark/src/app/app_settings.dart';
import 'package:busymark/src/app/localization.dart';
import 'package:busymark/src/shell/bookmark_icons.dart';
import 'package:busymark/src/app/busymark_glyphs.dart';
import 'package:busymark/src/bookmarks/bookmark.dart';
import 'package:busymark/src/bookmarks/bookmark_store.dart';
import 'package:busymark/src/bootstrap/app_router.dart';
import 'package:busymark/src/document/document_origin.dart';
import 'package:busymark/src/nextcloud_notes/application/notes_repository.dart';
import 'package:busymark/src/nextcloud_notes/data/notes_store.dart';
import 'package:busymark/src/nextcloud_notes/domain/notes_models.dart';
import 'package:busymark/src/search/search_session.dart';
import 'package:busymark/src/workspace/bookmark_resolution.dart';
import 'package:busymark/src/workspace/workspace_controller.dart';
import 'package:busymark/src/workspace/workspace_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import '../support/workspace_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late BookmarkStore store;
  late File source;
  const text =
      '# First\n\n## Two\n\nThis is a paragraph with the target here.\n';
  final resolver = BookmarkResolver(const WorkspaceService(), [], null);
  setUp(() async {
    root = await Directory.systemTemp.createTemp('bm-marks-');
    store = BookmarkStore(
      file: File(p.join(root.path, 'data', 'bookmarks.json')),
    );
    source = File(p.join(root.path, 'project', 'file.md'));
    await source.parent.create();
    await source.writeAsString(text);
  });
  tearDown(() async {
    await root.delete(recursive: true);
  });

  BookmarkTarget target() => BookmarkTarget.local(
    BookmarkKind.document,
    source.path,
    owner: source.parent.path,
  );

  test(
    'editing and moving publishes one bookmark and preserves list preferences',
    () async {
      final review = BookmarkList('Review');
      final archived = BookmarkList('Archive', expanded: false);
      final first = Bookmark(target(), 'First');
      final second = Bookmark(target(), 'Second');
      final renamed = first.copyWith(name: 'Read', description: 'Chapter 1');
      await store.update(
        (c) => c
            .addList(review)
            .addList(archived)
            .add(first, to: review.id)
            .add(second),
      );
      final edited = await store.update(
        (c) => c.replace(renamed, to: review.id),
      );
      expect(edited.entries.map((b) => b.id), [first.id, second.id]);
      final moved = renamed.copyWith(name: 'Read again');
      final saved = await store.update(
        (c) => c.replace(moved, to: archived.id),
      );
      final after = await BookmarkStore(file: await store.file).read();
      expect(after.list(review.id).entries.single.id, second.id);
      expect(after.list(archived.id).expanded, isTrue);
      expect(
        jsonEncode(after.list(archived.id).entries.single),
        jsonEncode(saved.find(first.id)),
      );
      expect(after.find(first.id)!.name, moved.name);
      expect(after.find(first.id)!.description, moved.description);
      expect(after.find(first.id)!.createdAt, first.createdAt);
      expect(
        after.find(first.id)!.updatedAt!.isAfter(first.createdAt!),
        isTrue,
      );
      expect(after.lastUsedId, review.id);
      expect(after.defaultId, 'default');
      await expectLater(
        store.update((c) => c.replace(first, to: 'deleted')),
        throwsStateError,
      );
      expect(jsonEncode(await store.read()), jsonEncode(after));
    },
  );

  test(
    'bookmark timestamps track edits, moves and copies across restarts',
    () async {
      final review = BookmarkList('Review');
      final original = Bookmark(target(), 'First');
      expect(original.createdAt!.isUtc, isTrue);
      expect(original.createdAt, original.updatedAt);
      final saved = await store.update((c) => c.addList(review).add(original));
      final restored = (await store.read()).find(original.id)!;
      expect(restored.createdAt, original.createdAt);
      expect(restored.updatedAt, original.updatedAt);
      expect(saved.replace(restored), same(saved));
      final moved = await store.update(
        (c) => c.transfer({original.id}, review.id),
      );
      final mark = moved.find(original.id)!;
      expect(mark.createdAt, original.createdAt);
      expect(mark.updatedAt!.isAfter(original.updatedAt!), isTrue);
      final both = await store.update(
        (c) => c.transfer({original.id}, review.id, copy: true),
      );
      final copy = both.entries.last;
      expect(copy.createdAt, copy.updatedAt);
      expect(copy.createdAt!.isAfter(original.createdAt!), isTrue);
      expect(both.find(original.id)!.updatedAt, mark.updatedAt);
      await store.update((c) => c.transfer({copy.id}, review.id, index: 0));
      expect((await store.read()).find(copy.id)!.updatedAt, copy.updatedAt);
      final updated = await store.update(
        (c) => c.replace(mark.copyWith(description: 'Details')),
      );
      expect(
        updated.find(mark.id)!.updatedAt!.isAfter(mark.updatedAt!),
        isTrue,
      );
      expect(jsonEncode(await store.read()), jsonEncode(updated));
    },
  );

  test('legacy bookmarks retain unknown dates until an actual edit', () async {
    final old = Bookmark(target(), 'Legacy');
    final data = jsonDecode(jsonEncode(Bookmarks.initial('General').add(old)));
    final entry = data['lists'][0]['entries'][0];
    entry.remove('createdAt');
    entry.remove('updatedAt');
    final file = await store.file;
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(data));
    final loaded = (await store.read()).find(old.id)!;
    expect(loaded.createdAt, isNull);
    expect(loaded.updatedAt, isNull);
    await store.update((c) => c.replace(loaded.copyWith(name: 'Edited')));
    final edited = (await store.read()).find(old.id)!;
    expect(edited.createdAt, isNull);
    expect(edited.updatedAt!.isUtc, isTrue);
    entry['updatedAt'] = 'invalid';
    await file.writeAsString(jsonEncode(data));
    await expectLater(
      store.update((c) => c.remove({old.id})),
      throwsFormatException,
    );
    expect(await file.readAsString(), jsonEncode(data));
  });

  test(
    'creation remembers a stable list independently of the default across restarts',
    () async {
      final second = BookmarkList('Review');
      final third = BookmarkList('Reference');
      final a = Bookmark(target(), 'First');
      await store.update(
        (s) => s.addList(second).addList(third).add(a, to: second.id),
      );
      final fresh = BookmarkStore(file: await store.file);
      final restored = await fresh.read();
      expect(restored.lastUsedId, second.id);
      expect(restored.defaultId, 'default');
      final again = await fresh.update(
        (s) => s
            .updateList(second.id, (g) => g.copyWith(name: 'My review'))
            .add(Bookmark(target(), 'Second')),
      );
      expect(again.list(second.id).entries.map((b) => b.name), [
        'First',
        'Second',
      ]);
      expect(again.deleteList(second.id).lastUsedId, 'default');
      final changed = await fresh.update((s) => s.setDefault(third.id));
      expect(changed.lastUsedId, third.id);
      expect((await store.read()).lastUsedId, third.id);
      expect(changed.setDefault('default').lastUsedId, 'default');
    },
  );

  test(
    'v1 factory identity migrates, same labels on user lists and custom names survive',
    () async {
      final b = Bookmark(target(), 'Original', description: 'Untouched');
      final data =
          jsonDecode(
                jsonEncode(
                  Bookmarks.initial('Bookmarks')
                      .add(b)
                      .addList(BookmarkList('Bookmarks', id: 'user'))
                      .setDefault('user'),
                ),
              )
              as Map<String, dynamic>;
      data['version'] = 1;
      data.remove('lastUsedId');
      for (final row in data['lists']) {
        row.remove('systemNamed');
      }
      data['lists'][0]['name'] = 'Bookmarks';
      data['lists'][0]['entries'][0]['mnemonic'] = 'Q';
      await store.update((s) => s.add(b));
      final file = await store.file;
      await file.writeAsString(jsonEncode(data));
      final migrated = await store.read();
      expect(migrated.lastUsedId, 'user');
      for (final locale in AppLocalizations.supportedLocales) {
        final l = lookupAppLocalizations(locale);
        final display = migrated.localized(l.bookmarkGeneral);
        expect(display.lists.first.name, l.bookmarkGeneral);
        expect(display.lists.last.name, 'Bookmarks');
        expect(display.find(b.id)?.description, b.description);
      }
      await store.update(
        (s) => s.updateList('default', (g) => g.copyWith(name: 'General')),
      );
      expect(
        (await store.read()).localized('Général').list('default').name,
        'General',
      );
      expect(jsonDecode(await file.readAsString())['version'], 2);
      expect(await file.readAsString(), isNot(contains('mnemonic')));
      data['lists'][0]['name'] = 'Favorites';
      expect(
        Bookmarks.fromJson(data).localized('Général').lists.first.name,
        'Favorites',
      );
    },
  );

  test(
    'changing the application language relabels only the factory list',
    () async {
      final container = workspaceTestContainer(
        overrides: [
          localSettingsStoreProvider.overrideWithValue(_Settings()),
          bookmarkStoreProvider.overrideWithValue(store),
        ],
      );
      addTearDown(container.dispose);
      final language = container.read(appSettingsControllerProvider.notifier);
      await language.setLocaleTag('fr');
      final markers = container.read(bookmarksProvider.notifier);
      await markers.edit((c) => c.addList(BookmarkList('Research')));
      Future<List<String>> names() async => (await container.read(
        bookmarksProvider.future,
      )).lists.map((l) => l.name).toList();
      expect(await names(), ['Général', 'Research']);
      await language.setLocaleTag('de');
      expect(await names(), ['Allgemein', 'Research']);
      await markers.edit(
        (c) => c.updateList('default', (l) => l.copyWith(name: 'Allgemein')),
      );
      await language.setLocaleTag('fr');
      expect(await names(), ['Allgemein', 'Research']);
    },
  );

  test(
    'a language collision qualifies only the system label and survives a restart',
    () async {
      final custom = BookmarkList('General');
      final reserved = BookmarkList('BusyMark · General');
      await store.update(
        (c) => c
            .localized('Général')
            .addList(custom)
            .addList(reserved)
            .setDefault(custom.id),
      );
      final current = await BookmarkStore(file: await store.file).read();
      List<String> labels(Bookmarks c) => c.lists.map(c.listLabel).toList();
      expect(labels(current.localized('Général')), [
        'Général',
        'General',
        'BusyMark · General',
      ]);
      final english = current.localized('General');
      expect(labels(english), [
        'BusyMark 2 · General',
        'General',
        'BusyMark · General',
      ]);
      expect(english.list('default').name, 'General');
      expect(english.defaultId, custom.id);
      expect(english.lastUsedId, custom.id);
      expect(labels(english.deleteList(reserved.id)), [
        'BusyMark · General',
        'General',
      ]);
      expect(labels(english.deleteList(custom.id)), [
        'General',
        'BusyMark · General',
      ]);
      expect(
        labels(english.localized('Général')),
        labels(current.localized('Général')),
      );
      expect(
        await (await store.file).readAsString(),
        isNot(contains('BusyMark 2')),
      );
    },
  );

  test('icons preserve document format and anchor type', () {
    expect(bookmarkIcon(target()), BusyMarkGlyphs.document);
    expect(
      bookmarkIcon(target().withAnchor(BookmarkAnchor.capture(text, 3))),
      BusyMarkGlyphs.bookmark,
    );
    expect(
      bookmarkKindIcon(BookmarkKind.topic, path: 'article.topic'),
      BusyMarkGlyphs.code,
    );
    expect(
      bookmarkKindIcon(BookmarkKind.topic, path: 'article.md'),
      BusyMarkGlyphs.markdownFile,
    );
    expect(
      bookmarkKindIcon(BookmarkKind.module),
      isNot(bookmarkKindIcon(BookmarkKind.project)),
    );
    expect(bookmarkKindIcon(BookmarkKind.note), BusyMarkGlyphs.documentHistory);
    expect(bookmarkKindIcon(BookmarkKind.folder), BusyMarkGlyphs.folder);
  });

  test(
    'list and item transactions, multi-copy and order survive restart',
    () async {
      final a = Bookmark(target(), 'a', description: 'a custom description');
      final b = Bookmark(target(), 'b');
      final c = Bookmark(target(), 'c');
      final second = BookmarkList('second');
      final result = await store.update(
        (s) => s
            .add(a)
            .add(b)
            .add(c)
            .addList(second)
            .setDefault(second.id)
            .moveList(second.id, 0)
            .transfer({c.id, a.id}, second.id, copy: true)
            .transfer({a.id, b.id}, second.id, index: 1)
            .updateList(
              second.id,
              (g) => g.copyWith(name: 'renamed', expanded: false),
            ),
      );
      final restored = await BookmarkStore(file: await store.file).read();
      expect(jsonEncode(restored), jsonEncode(result));
      expect(restored.defaultId, second.id);
      expect(restored.lists.first.name, 'renamed');
      expect(restored.lists.first.expanded, isFalse);
      expect(restored.entries.map((b) => b.name), ['a', 'a', 'b', 'c', 'c']);
      expect(restored.entries.map((b) => b.id).toSet(), hasLength(5));
      expect(restored.entries.first.description, a.description);
      final reordered = restored.transfer({a.id}, second.id, index: 4);
      expect(reordered.list(second.id).entries.last.id, a.id);
      expect(reordered.remove({b.id, c.id}).entries, hasLength(3));
      expect(reordered.deleteList(second.id).entries.single.id, c.id);
      expect(() => restored.add(a), throwsFormatException);
      expect((await (await store.file).stat()).mode & 0x1ff, 0x180);
    },
  );

  test(
    'competing writers merge and aborted writes retain authoritative state',
    () async {
      final file = await store.file;
      await Future.wait([
        for (var i = 0; i < 12; i++)
          BookmarkStore(
            file: file,
          ).update((s) => s.add(Bookmark(target(), 'entry $i'))),
      ]);
      expect((await store.read()).entries, hasLength(12));
      final before = await file.readAsString();
      await expectLater(
        store.update((_) => throw StateError('aborted')),
        throwsStateError,
      );
      await File(
        p.join(
          (await file.parent.createTemp('.busymark-state-')).path,
          'bookmarks.json',
        ),
      ).writeAsString('{partial');
      expect(jsonEncode(await store.read()), jsonEncode(jsonDecode(before)));
      for (final data in [
        '{broken',
        '{"version":99}',
        '{"version":1,"lists":[],"defaultId":"lost"}',
      ]) {
        await file.writeAsString(data);
        await expectLater(
          store.update((c) => c.addList(BookmarkList('unrelated'))),
          throwsA(anything),
        );
        expect(await file.readAsString(), data);
      }
    },
  );

  test(
    'external disappearance, remount, unrelated replacement and explicit relocation',
    () async {
      final item = Bookmark(target(), 'stable');
      await store.update((c) => c.add(item));
      final dir = source.parent;
      final disconnected = await dir.rename(p.join(root.path, 'offline'));
      expect(await resolver.resolve(item.target), BookmarkStatus.unavailable);
      await disconnected.rename(dir.path);
      expect(await resolver.resolve(item.target), BookmarkStatus.available);
      final moved = await source.rename(p.join(dir.path, 'new.md'));
      expect(await resolver.resolve(item.target), BookmarkStatus.missing);
      await source.writeAsString(text);
      expect(await resolver.resolve(item.target), BookmarkStatus.missing);
      final changed = item.copyWith(
        target: item.target.relocated(source.path, moved.path),
      );
      expect(await resolver.resolve(changed.target), BookmarkStatus.available);
      await store.update((c) => c.replace(changed));
      expect((await store.read()).find(item.id)!.target.path, moved.path);
    },
  );

  test(
    'a reviewed move does not carry a stale bookmark onto a replacement',
    () async {
      final container = workspaceTestContainer(
        overrides: [
          bookmarkStoreProvider.overrideWithValue(store),
          localSettingsStoreProvider.overrideWithValue(_Settings()),
        ],
      );
      addTearDown(container.dispose);
      final markers = container.read(bookmarksProvider.notifier);
      final stale = Bookmark(target(), 'Original', description: 'Keep me');
      await markers.edit((c) => c.add(stale));
      await source.rename(p.join(source.parent.path, 'original.md'));
      await source.writeAsString(text);
      final replacement = Bookmark(target(), 'Replacement');
      await markers.edit((c) => c.add(replacement));
      final next = await source.rename(p.join(source.parent.path, 'other.md'));
      await markers.relocate(source.path, next.path);
      final catalog = await store.read();
      expect(catalog.find(stale.id)!.target.path, source.path);
      expect(catalog.find(stale.id)!.description, stale.description);
      expect(catalog.find(replacement.id)!.target.path, next.path);
      expect(
        await resolver.resolve(catalog.find(stale.id)!.target),
        BookmarkStatus.missing,
      );
      expect(
        await resolver.resolve(catalog.find(replacement.id)!.target),
        BookmarkStatus.available,
      );
    },
  );

  test(
    'headings and source positions follow edits without guessing ambiguous offsets',
    () async {
      final doc = target();
      final heading = (await resolver.outline(doc, text)).last;
      final h = doc.withAnchor(
        BookmarkAnchor.capture(
          text,
          heading.sourceStartOffset!,
          heading: heading,
        ),
      );
      final pos = doc.withAnchor(
        BookmarkAnchor.capture(text, text.indexOf('target')),
      );
      const next = 'a new introduction\n\n$text';
      expect(await resolver.offset(h, next), next.indexOf('## Two'));
      expect(await resolver.offset(pos, next), next.indexOf('target'));
      await source.writeAsString('unrelated');
      expect(await resolver.resolve(h), BookmarkStatus.unresolved);
      expect(await resolver.resolve(pos), BookmarkStatus.unresolved);
      expect(await resolver.offset(pos, '$text$text'), isNull);
      expect(await resolver.offset(h, '$text$text'), isNull);
      await source.writeAsString(next);
      expect(await resolver.resolve(h), BookmarkStatus.available);
      expect(await resolver.resolve(pos), BookmarkStatus.available);
    },
  );

  test(
    'Writerside project, module, Markdown and XML topics retain ownership',
    () async {
      final project = Directory(p.join(root.path, 'docs'))..createSync();
      final module = Directory(p.join(project.path, 'manual'))..createSync();
      for (final f in Directory(
        'test/fixtures/writerside/toc_ui',
      ).listSync(recursive: true).whereType<File>()) {
        final path = p.join(
          module.path,
          p.relative(f.path, from: 'test/fixtures/writerside/toc_ui'),
        );
        File(path).parent.createSync(recursive: true);
        f.copySync(path);
      }
      final workspace = await const WorkspaceService().openPath(project.path);
      final targets = [
        workspaceTarget(workspace, project.path, directory: true),
        workspaceTarget(workspace, module.path, directory: true),
        for (final topic in ['home.md', 'details.topic'])
          workspaceTarget(workspace, p.join(module.path, 'topics', topic)),
      ];
      expect(targets.map((t) => t.kind), [
        BookmarkKind.project,
        BookmarkKind.module,
        BookmarkKind.topic,
        BookmarkKind.topic,
      ]);
      for (final t in targets) {
        expect(await resolver.resolve(t), BookmarkStatus.available);
        if (!t.directory) expect(t.owner, project.path);
      }
      const xml =
          '<topic id="intro" title="Hello"><chapter id="links" title="Links"><p>Body</p></chapter></topic>';
      final headings = await resolver.outline(targets.last, xml);
      final heading = headings.last;
      final t = targets.last.withAnchor(
        BookmarkAnchor.capture(
          xml,
          heading.sourceStartOffset!,
          heading: heading,
        ),
      );
      expect(
        await resolver.offset(t, '\n$xml'),
        heading.sourceStartOffset! + 1,
      );
      expect(
        await resolver.offset(t, xml.replaceAll('Links', 'Resources')),
        heading.sourceStartOffset,
      );
      expect(
        await resolver.offset(t, xml.replaceAll('links', 'replacement')),
        isNull,
      );
      final configuration = File(p.join(module.path, 'writerside.cfg'));
      final moved = await configuration.rename(
        p.join(module.path, 'disabled.txt'),
      );
      expect(await resolver.resolve(targets.first), BookmarkStatus.missing);
      expect(await resolver.resolve(targets[1]), BookmarkStatus.missing);
      await moved.rename(configuration.path);
      expect(await resolver.resolve(targets.first), BookmarkStatus.available);
    },
  );

  test(
    'account-qualified Notes bookmarks survive disconnect and reject other accounts',
    () async {
      final repo = NotesRepository(
        store: await NotesStore.open(
          path: p.join(root.path, 'notes', 'data.sqlite3'),
        ),
        clientForAccount: (_) async => throw StateError('offline'),
      );
      await repo.initialize();
      addTearDown(repo.dispose);
      const account = 'ba6d02cd-42fe-4e14-a577-3e2c13822459';
      await repo.upsertAccount(
        NextcloudAccount(
          id: account,
          server: Uri.parse('https://cloud.test'),
          loginName: 'author',
          appVersion: '6.1.0',
        ),
      );
      final note = await repo.create(account, title: 'offline', content: text);
      final notes = BookmarkResolver(const WorkspaceService(), [], repo);
      BookmarkTarget remote(String owner, String id) => BookmarkTarget.remote(
        NextcloudNoteReference(accountId: owner, localId: id),
        anchor: BookmarkAnchor.capture(text, 8),
      );
      final t = remote(account, note.localId);
      await store.update((c) => c.add(Bookmark(t, 'draft')));
      expect(await notes.resolve(t), BookmarkStatus.available);
      expect(
        await notes.resolve(remote('other', note.localId)),
        BookmarkStatus.unavailable,
      );
      expect(
        await notes.resolve(remote(account, 'wrong')),
        BookmarkStatus.missing,
      );
      await repo.removeAccount(account);
      expect(
        await notes.resolve((await store.read()).entries.single.target),
        BookmarkStatus.unavailable,
      );
    },
  );

  test(
    'real save, rename and directory move update bookmarks independently of Recent and search',
    () async {
      final container = workspaceTestContainer(
        overrides: [
          bookmarkStoreProvider.overrideWithValue(store),
          localSettingsStoreProvider.overrideWithValue(_Settings()),
        ],
      );
      addTearDown(container.dispose);
      await container
          .read(appSettingsControllerProvider.notifier)
          .waitUntilLoaded();
      final controller = container.read(workspaceControllerProvider.notifier);
      await controller.openPath(source.parent.path);
      final item = Bookmark(
        target(),
        'Title',
        description: 'a distinct phrase',
      );
      final markers = container.read(bookmarksProvider.notifier);
      await markers.edit((c) => c.add(item));
      controller.updateActiveText('prefix\n$text');
      expect(await controller.saveActive(), isTrue);
      expect(
        (await store.read()).entries.single.target.identity,
        isNot(item.target.identity),
      );
      expect(
        await controller.renameWorkspaceEntity(source.path, 'guide.md'),
        isTrue,
      );
      final folder = Directory(p.join(source.parent.path, 'nested'))
        ..createSync();
      await markers.edit(
        (c) => c.add(
          Bookmark(
            BookmarkTarget.local(BookmarkKind.folder, folder.path),
            'nested',
          ),
        ),
      );
      expect(
        await controller.moveWorkspaceEntity(
          p.join(source.parent.path, 'guide.md'),
          folder.path,
        ),
        isTrue,
      );
      expect(
        await controller.renameWorkspaceEntity(folder.path, 'final'),
        isTrue,
      );
      final result = await store.read();
      expect(
        result.find(item.id)!.target.path,
        p.join(source.parent.path, 'final', 'guide.md'),
      );
      for (final b in result.entries) {
        expect(await resolver.resolve(b.target), BookmarkStatus.available);
      }
      final search = container.read(searchSessionProvider.notifier);
      for (final route in ['/', '/workspace']) {
        container.read(appRouterProvider).go(route);
        await Future<void>.delayed(Duration.zero);
        search.open(category: SearchCategory.bookmarks);
        search.query('distinct');
        await search.submit();
        expect(
          (container.read(searchSessionProvider).results.single
                  as BookmarkSearchResult)
              .item
              .id,
          item.id,
        );
      }
    },
  );
}

class _Settings implements LocalSettingsStore {
  @override
  Future<Map<String, Object?>> load() async => AppSettings.defaults().toJson();
  @override
  Future<void> save(Map<String, Object?> values) async {}
}
