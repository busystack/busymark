import 'dart:io';

import 'package:busymark/src/app/app_settings.dart';
import 'package:busymark/src/app/localization.dart';
import 'package:busymark/src/bookmarks/bookmark.dart';
import 'package:busymark/src/bookmarks/bookmark_store.dart';
import 'package:busymark/src/shell/bookmarks_panel.dart';
import 'package:busymark/src/markdown/document_outline.dart';
import 'package:busymark/src/workspace/bookmark_resolution.dart';
import 'package:busymark/src/workspace/workspace_controller.dart';
import 'package:busymark/src/workspace/workspace_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../support/workspace_providers.dart';

class _MemoryBookmarks extends BookmarkStore {
  _MemoryBookmarks(this.catalog);
  final Bookmarks catalog;
  @override
  Future<Bookmarks> read() async => catalog;
}

class _Settings implements LocalSettingsStore {
  @override
  Future<Map<String, Object?>> load() async => AppSettings.defaults().toJson();
  @override
  Future<void> save(Map<String, Object?> values) async {}
}

class _CountedService extends WorkspaceService {
  final paths = <String>[];
  int get reads => paths.length;
  @override
  Future<String> loadText(String path, {int? maximumBytes}) {
    paths.add(path);
    return super.loadText(path, maximumBytes: maximumBytes);
  }
}

class _CountedResolver extends BookmarkResolver {
  _CountedResolver(WorkspaceService service) : super(service, [], null);
  int parses = 0;
  @override
  Future<List<DocumentOutlineHeading>> outline(
    BookmarkTarget target,
    String source,
  ) {
    parses++;
    return super.outline(target, source);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    '1,000 mixed anchors share one read and parse for a changed document',
    () async {
      final root = await Directory.systemTemp.createTemp('bookmark-anchors-');
      addTearDown(() => root.delete(recursive: true));
      const body = '# Chapter\n\nTarget in the body of this document.\n';
      final file = await File(p.join(root.path, 'book.md')).writeAsString(body);
      final base = BookmarkTarget.local(BookmarkKind.document, file.path);
      final service = _CountedService();
      final resolver = _CountedResolver(service);
      final heading = (await resolver.outline(base, body)).single;
      final positions = [
        base.withAnchor(
          BookmarkAnchor.capture(
            body,
            heading.sourceStartOffset!,
            heading: heading,
          ),
        ),
        base.withAnchor(BookmarkAnchor.capture(body, body.indexOf('Target'))),
      ];
      final items = List.generate(
        1000,
        (i) => Bookmark(positions[i % 2], 'Mark $i'),
      );
      resolver.parses = 0;
      await file.writeAsString('preface\n\n$body');
      final results = await resolver.resolveMany(items, isCurrent: () => true);
      expect(results, hasLength(1000));
      expect(results.values, everyElement(BookmarkStatus.available));
      expect(service.reads, 1);
      expect(resolver.parses, 1);
      await resolver.resolveMany(
        items,
        isCurrent: () => true,
        missingOnly: true,
      );
      expect(service.reads, 1);
      expect(resolver.parses, 1);
      await file.writeAsString('Unrelated');
      final changed = await resolver.resolveMany(items, isCurrent: () => true);
      expect(changed.values, everyElement(BookmarkStatus.unresolved));
      expect(service.reads, 2);
      expect(resolver.parses, 2);
      await file.delete();
      final missing = await resolver.resolveMany(
        items,
        isCurrent: () => true,
        missingOnly: true,
      );
      expect(missing.values, everyElement(BookmarkStatus.missing));
      expect(service.reads, 2);
    },
  );
  test(
    '1,000 distinct positions share a line index on a large live revision',
    () async {
      final root = await Directory.systemTemp.createTemp('bookmark-large-');
      addTearDown(() => root.delete(recursive: true));
      final text = List.generate(
        5000,
        (i) => 'Row $i with some unique surrounding text for position $i.',
      ).join('\n');
      final file = await File(
        p.join(root.path, 'large.md'),
      ).writeAsString(text);
      final base = BookmarkTarget.local(BookmarkKind.document, file.path);
      final service = _CountedService();
      final resolver = _CountedResolver(service);
      final sample = BookmarkAnchor.capture(text, 0).toJson();
      final items = <Bookmark>[];
      for (var i = 0; i < 1000; i++) {
        final offset = text.indexOf('position ${i * 5}.');
        final a = BookmarkAnchor.fromJson({
          ...sample,
          'offset': offset,
          'left': text.substring(offset - 40, offset),
          'right': text.substring(offset, offset + 40),
        });
        items.add(Bookmark(base.withAnchor(a), 'Destination $i'));
      }
      final watch = Stopwatch()..start();
      final result = await resolver.resolveAnchors(
        items,
        'Preface\n$text',
        isCurrent: () => true,
      );
      watch.stop();
      // ignore: avoid_print
      print(
        'Resolved ${result.length} distinct positions in ${text.length} characters in ${watch.elapsedMilliseconds} ms',
      );
      expect(result, hasLength(items.length));
      for (final (i, item) in items.indexed) {
        expect(result[item]?.line, i * 5 + 2);
      }
      final repeated = await resolver.resolveAnchors(
        items,
        '$text\n$text',
        isCurrent: () => true,
      );
      expect(
        repeated,
        isEmpty,
        reason: 'A second exact occurrence must leave a position unresolved.',
      );
      final changed = text.replaceAll(
        'unique surrounding',
        'modified surrounding',
      );
      final partial = await resolver.resolveAnchors(
        items,
        changed,
        isCurrent: () => true,
      );
      for (final item in items.take(20)) {
        expect(partial[item]?.offset, item.target.anchor!.resolve(changed));
      }
      expect(service.reads, 0);
      expect(resolver.parses, 0);
    },
  );

  testWidgets('expanded bookmarks build only the viewport and nearby rows', (
    tester,
  ) async {
    final root = Directory.systemTemp.createTempSync('bookmark-scale-');
    addTearDown(() => root.deleteSync(recursive: true));
    const source = '# Title\n';
    final targets = [
      for (final part in ['first', 'middle', 'last'])
        BookmarkTarget.local(
          BookmarkKind.document,
          (File(p.join(root.path, '$part.md'))..writeAsStringSync(source)).path,
          anchor: BookmarkAnchor.capture(source, 3),
        ),
    ];
    final service = _CountedService();
    final group = BookmarkList(
      'Group',
      entries: List.generate(
        1000,
        (i) => Bookmark(targets[i * 3 ~/ 1000], 'Entry $i'),
      ),
    );
    final store = _MemoryBookmarks(Bookmarks([group], group.id));
    final container = workspaceTestContainer(
      overrides: [
        localSettingsStoreProvider.overrideWithValue(_Settings()),
        workspaceServiceProvider.overrideWithValue(service),
        bookmarkStoreProvider.overrideWithValue(store),
      ],
    );
    addTearDown(container.dispose);
    await container.read(bookmarksProvider.future);
    final stopwatch = Stopwatch()..start();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SizedBox(width: 300, height: 600, child: BookmarksPanel()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    stopwatch.stop();
    final count = find
        .textContaining('Entry ', skipOffstage: false)
        .evaluate()
        .length;
    debugPrint('Built $count records in ${stopwatch.elapsedMilliseconds} ms');
    expect(find.text('Entry 0'), findsOneWidget);
    expect(count, inInclusiveRange(1, 50));
    Future<void> waitForRead(String path) async {
      for (var i = 0; i < 100; i++) {
        await tester.pump(const Duration(milliseconds: 200));
        if (service.paths.contains(path)) return;
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
      }
      fail('Expected the mounted page to refresh $path. Read ${service.paths}');
    }

    await waitForRead(targets.first.path);
    await tester.pump(const Duration(seconds: 8));
    expect(service.paths, everyElement(targets.first.path));
    service.paths.clear();
    await waitForRead(targets.first.path);
    final list = tester.state<ScrollableState>(find.byType(Scrollable).first);
    list.position.jumpTo(list.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(find.text('Entry 0', skipOffstage: false), findsNothing);
    expect(
      find.textContaining('Entry ', skipOffstage: false).evaluate().length,
      lessThan(50),
    );
    await waitForRead(targets.last.path);
    expect(service.paths, isNot(contains(targets[1].path)));
    service.paths.clear();
    await tester.pump(const Duration(seconds: 8));
    await waitForRead(targets.last.path);
    expect(service.paths, everyElement(targets.last.path));
    final lastVisible =
        find.textContaining('Entry ').hitTestable().evaluate().last.widget
            as Text;
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.tap(find.text(lastVisible.data!));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
