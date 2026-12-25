import 'dart:async';
import 'dart:io';

import 'package:busymark/src/assets/document_media_context.dart';
import 'package:busymark/src/core/local_image_resolver.dart';
import 'package:busymark/src/markdown/markdown_parser.dart';
import 'package:busymark/src/workspace/workspace_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late Directory images;
  late String active;
  setUp(() {
    root = Directory.systemTemp.createTempSync('busymark-images-');
    images = Directory(p.join(root.path, 'images'))..createSync();
    active = p.join(root.path, 'README.md');
    addTearDown(() => root.deleteSync(recursive: true));
  });

  test(
    'entry limit cancels the listing and counts directories and links',
    () async {
      var seen = 0;
      var cancelled = false;
      Stream<FileSystemEntity> entries() async* {
        try {
          for (final entry in [
            images,
            Link('alias'),
            File('one'),
            File('two'),
          ]) {
            seen++;
            yield entry;
          }
        } finally {
          cancelled = true;
        }
      }

      expect(await indexLocalMediaEntries(entries(), limit: 3), {
        'one': ['one'],
      });
      expect(seen, 3);
      expect(cancelled, isTrue);
      expect(await indexLocalMediaEntries(entries(), limit: 0), isEmpty);
      expect(seen, 3);
    },
  );

  test('one lookup per destination retains every diagnostic span', () async {
    final index = _CountingIndex();
    final result = await MarkdownParser(mediaIndex: index).parseAsync(
      filePath: active,
      workspaceRoot: root.path,
      source:
          '${'![](missing.png)\n\n' * 40}![Other](other.png)\n\n![Remote](https://example.org/logo.png)',
    );
    expect(index.destinations, ['missing.png', 'other.png']);
    final missing = result.diagnostics.where(
      (d) => d.code == 'markdown.image.missing-file',
    );
    expect(
      missing.map((d) => d.sourceSpan?.startOffset),
      result.images.take(41).map((i) => i.span.startOffset),
    );
    expect(
      result.diagnostics.where((d) => d.code == 'markdown.image.missing-alt'),
      hasLength(40),
    );
  });

  test(
    'concurrent discoveries and misses share a single bounded scan',
    () async {
      var scans = 0;
      final release = Completer<void>();
      final index = LocalMediaIndex(
        scan: (path, limit) async {
          expect(path, images.path);
          expect(limit, 10000);
          scans++;
          await release.future;
          return {};
        },
      );
      Future<void> parse(String path) async {
        final result = await MarkdownParser(mediaIndex: index).parseAsync(
          filePath: path,
          workspaceRoot: root.path,
          source: '![A](first.png)\n\n![B](second.png)',
        );
        expect(
          result.diagnostics.where(
            (d) => d.code == 'markdown.image.missing-file',
          ),
          hasLength(2),
        );
      }

      final first = parse(active);
      final second = parse(p.join(root.path, 'two.md'));
      await Future<void>.delayed(Duration.zero);
      expect(scans, 1);
      release.complete();
      await Future.wait([first, second]);
      await parse(active);
      expect(scans, 1);
    },
  );

  test(
    'direct paths win and fallback rechecks sorted candidates against roots',
    () async {
      final a = File(p.join(images.path, 'a', 'my file.png'));
      final z = File(p.join(images.path, 'z', 'my file.png'));
      for (final file in [z, a]) {
        await file.create(recursive: true);
      }
      final index = LocalMediaIndex();
      Future<String?> resolve() async => index.resolve(
        activeFilePath: active,
        workspaceRoot: root.path,
        destination: 'my%20file.png?size=2#fragment',
      );
      expect(await resolve(), a.path);
      final direct = await File(p.join(root.path, 'my file.png')).create();
      expect(await resolve(), direct.path);
      await direct.delete();
      final outside = await Directory.systemTemp.createTemp('outside-images-');
      addTearDown(() => outside.delete(recursive: true));
      final target = await File(p.join(outside.path, 'outside.png')).create();
      await a.delete();
      await Link(a.path).create(target.path);
      expect(await resolve(), z.path);
      await z.delete();
      expect(await resolve(), isNull);
      await Link(p.join(images.path, 'outside')).create(outside.path);
      expect(
        await LocalMediaIndex().resolve(
          activeFilePath: active,
          workspaceRoot: root.path,
          destination: 'outside.png',
        ),
        isNull,
      );
    },
  );

  test(
    'folder discovery supplies files, diagnostics and rendering from one traversal',
    () async {
      final nested = File(p.join(images.path, 'sub', 'diagram.png'))
        ..createSync(recursive: true);
      for (final name in ['one.md', 'two.md']) {
        File(
          p.join(root.path, name),
        ).writeAsStringSync('![A](diagram.png)\n\n![B](absent.png)');
      }
      final listed = <String>[];
      final service = WorkspaceService(
        directoryLister: (directory, {required followLinks}) {
          listed.add(directory.path);
          return directory.list(followLinks: followLinks);
        },
      );
      final workspace = await service.openPath(root.path);
      expect(
        listed,
        unorderedEquals([root.path, images.path, nested.parent.path]),
      );
      expect(
        workspace.diagnostics
            .where((d) => d.code == 'markdown.image.missing-file')
            .map((d) => d.args['destination']),
        ['absent.png', 'absent.png'],
      );
      expect(workspace.copyWith().mediaIndex, same(workspace.mediaIndex));
      expect(
        resolveLocalMediaPath(
          activeFilePath: active,
          destination: 'diagram.png',
          workspaceRoot: root.path,
          index: workspace.mediaIndex,
        ),
        nested.path,
      );
      final added = File(p.join(images.path, 'sub', 'absent.png'))
        ..createSync();
      final refreshed = await service.openPath(root.path);
      expect(refreshed.mediaIndex, isNot(same(workspace.mediaIndex)));
      expect(
        refreshed.diagnostics.where(
          (d) => d.code == 'markdown.image.missing-file',
        ),
        isEmpty,
      );
      expect(refreshed.fileByPath(added.path)?.absolutePath, added.path);
      expect(
        refreshed.copyWith(files: const []).fileByPath(added.path),
        isNull,
      );
    },
  );

  testWidgets('late media results never replace a different document image', (
    tester,
  ) async {
    final old = File(p.join(images.path, 'sub', 'old.png'))
      ..createSync(recursive: true);
    final current = File(p.join(root.path, 'new.png'))..createSync();
    final reply = Completer<Map<String, List<String>>>();
    var scans = 0;
    final index = LocalMediaIndex(
      scan: (_, _) {
        scans++;
        return reply.future;
      },
    );
    Widget view(String source) => DocumentMediaScope(
      media: null,
      localIndex: index,
      child: LocalMediaBuilder(
        activeFilePath: active,
        destination: source,
        workspaceRoot: root.path,
        writersideRoot: null,
        imagesDir: 'images',
        builder: (path) =>
            Text(path ?? 'waiting', textDirection: TextDirection.ltr),
      ),
    );
    await tester.pumpWidget(view('old.png'));
    await tester.pumpWidget(view('old.png'));
    expect(scans, 1);
    expect(find.text('waiting'), findsOneWidget);
    await tester.pumpWidget(view('new.png'));
    reply.complete({
      'old.png': [old.path],
    });
    await tester.pumpAndSettle();
    expect(find.text(current.path), findsOneWidget);
    expect(find.text(old.path), findsNothing);
  });
}

class _CountingIndex extends LocalMediaIndex {
  final destinations = <String>[];
  @override
  FutureOr<String?> resolve({
    required String activeFilePath,
    required String destination,
    String? workspaceRoot,
    String? writersideRoot,
    String imagesDir = 'images',
  }) {
    destinations.add(destination);
    return null;
  }
}
