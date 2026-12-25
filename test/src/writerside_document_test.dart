import 'dart:io';

import 'package:busymark/src/core/diagnostic.dart';
import 'package:busymark/src/core/source_span.dart';
import 'package:busymark/src/writerside/writerside_editing_adapter.dart';
import 'package:busymark/src/markdown/preview_model.dart';
import 'package:busymark/src/markdown/busymark_document.dart';
import 'package:busymark/src/markdown/markdown_model.dart';
import 'package:busymark/src/markdown/markdown_parser.dart';
import 'package:busymark/src/writerside/writerside_document.dart';
import 'package:busymark/src/writerside/writerside_document_parser.dart';
import 'package:busymark/src/writerside/writerside_document_renderer.dart';
import 'package:busymark/src/writerside/writerside_document_resolver.dart';
import 'package:busymark/src/writerside/writerside_document_serializer.dart';
import 'package:busymark/src/writerside/writerside_module_service.dart';
import 'package:busymark/src/writerside/writerside_schema.dart';
import 'package:busymark/src/workspace/workspace_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

void main() {
  test('large XML retains exact spans and reuses its authored editor tree', () {
    final source =
        '<topic id="large" title="Large">\r\n'
        '${List.generate(2000, (i) => '<p id="p$i">日本語 😀 <b>bold $i</b></p>\r\n').join()}'
        '</topic>';
    final parsed = const WritersideDocumentParser().parseXml(
      filePath: 'large.topic',
      source: source,
    );
    expect(parsed.isWellFormed, isTrue);
    final mapper = SourceLocationMapper(source);
    void check(WritersideDocumentNode node) {
      final span = node.span;
      expect(
        source.substring(span.startOffset, span.endOffset),
        node.rawSource,
      );
      final start = mapper.locationForOffset(span.startOffset);
      final end = mapper.locationForOffset(span.endOffset);
      expect((span.startLine, span.startColumn), (start.line, start.column));
      expect((span.endLine, span.endColumn), (end.line, end.column));
      if (node is WritersideElementNode) {
        for (final child in node.children) {
          check(child);
        }
      }
    }

    for (final node in parsed.nodes) {
      check(node);
    }
    final editor = const WritersideEditingAdapter().fromAuthoredXml(parsed)!;
    expect(identical(editor.authoredXml, parsed), isTrue);
    expect(editor.source, source);
    expect(editor.filePath, 'large.topic');
    expect(const WritersideDocumentSerializer().serialize(parsed), source);
    final different = const WritersideDocumentParser().parseXml(
      filePath: 'other.topic',
      source: '<topic id="other"><p>Other</p></topic>',
    );
    expect(different.rootElement!.span.startLine, 1);
    expect(different.rootElement!.span.endLine, 1);
  });

  test('embedded Markdown keeps its positions on both sides of CDATA', () {
    const source =
        '<chapter title="Example">\n\n'
        'First **paragraph**.\n\n'
        '<![CDATA[**literal**]]>\n\n'
        'Second **paragraph**.\n\n'
        '</chapter>';
    const filePath = 'example.md';
    final document = const WritersideDocumentParser().parseMarkdown(
      filePath: filePath,
      source: source,
      markdown: BusyDocument(
        filePath: filePath,
        mode: MarkdownMode.writersideMarkdown,
        blocks: [
          BusyBlock(
            id: 'chapter',
            kind: BusyBlockKind.writersideRawXml,
            rawSource: source,
            sourceSpan: SourceSpan.entireFile(filePath, source),
          ),
        ],
      ),
    );
    final children = document.rootElement!.children;
    final paragraphs = children.whereType<WritersideMarkdownBlockNode>();
    expect(paragraphs.map((node) => node.block.plainText), [
      'First paragraph.',
      'Second paragraph.',
    ]);
    for (final node in paragraphs) {
      final span = node.block.sourceSpan!;
      expect(span.startOffset, source.indexOf(node.rawSource));
      expect(
        source.substring(span.startOffset, span.endOffset),
        node.rawSource,
      );
    }
    expect(children.whereType<WritersideTextNode>().single.text, '**literal**');
    expect(const WritersideDocumentSerializer().serialize(document), source);
  });

  for (final protectedSource in [false, true]) {
    test(
      'complex Markdown retains semantic XML spans (protected=$protectedSource)',
      () async {
        final file = File(
          'test/fixtures/writerside/markdown_export_compatibility/topics/main.md',
        );
        final source =
            '${await file.readAsString()}${protectedSource ? '\n> [nested]: https://example.com\n> Nested definition.\n' : ''}';
        final markdown = const MarkdownParser().parse(
          filePath: file.absolute.path,
          source: source,
          mode: MarkdownMode.writersideMarkdown,
          validateLocalReferences: false,
        );
        expect(
          markdown.busyDocument.blocks.any(
            (b) => b.isSourceOnly || b.isSourceProtected,
          ),
          protectedSource,
        );
        final document = const WritersideDocumentParser().parseMarkdown(
          filePath: markdown.filePath,
          source: source,
          markdown: markdown.busyDocument,
        );
        expect(document.nodes.whereType<WritersideRawNode>(), isEmpty);
        final structure = document.elements.singleWhere(
          (e) => e.name == 'show-structure',
        );
        expect(structure.span.startLine, 1);
        expect(structure.rawSource, '<show-structure/>');
        final notes = document.elements.where((e) => e.name == 'note').toList();
        expect(notes, hasLength(2));
        const note = '<note><p>Repeated semantic note.</p></note>';
        final positions = RegExp(
          RegExp.escape(note),
        ).allMatches(source).map((m) => m.start).toList();
        // The first spelling is fenced code, not a semantic note.
        expect(notes.map((e) => e.span.startOffset), positions.skip(1));
        for (final node in notes) {
          expect(
            source.substring(node.span.startOffset, node.span.endOffset),
            note,
          );
        }
        expect(
          const WritersideDocumentSerializer().serialize(document),
          source,
        );
      },
    );
  }

  test('Writerside heading aliases prefer exact IDs and reject ambiguity', () {
    const source = '''# Links

## Read.file

## Explicit {id="read-file"}

## Same.file

## Same/file

## Only.file {id="custom"}
''';
    final markdown = const MarkdownParser().parse(
      filePath: '/tmp/aliases.md',
      source: source,
      mode: MarkdownMode.writersideMarkdown,
      validateLocalReferences: false,
    );
    final document = const WritersideDocumentParser().parseMarkdown(
      filePath: markdown.filePath,
      source: source,
      markdown: markdown.busyDocument,
    );
    expect(document.contentById('read-file')!.first.plainText, 'Explicit');
    expect(document.contentById('same-file'), isNull);
    expect(document.contentById('only-file'), isNull);
    expect(document.contentById('custom')!.first.plainText, 'Only.file');
  });

  test('malformed semantic XML is still reported after a scanner mismatch', () {
    const source = '''# Invalid

1. First

   Continuation.
2. Second

<note><p>Unclosed paragraph</note>
''';
    final markdown = const MarkdownParser().parse(
      filePath: '/tmp/invalid.md',
      source: source,
      mode: MarkdownMode.writersideMarkdown,
      validateLocalReferences: false,
    );
    final document = const WritersideDocumentParser().parseMarkdown(
      filePath: markdown.filePath,
      source: source,
      markdown: markdown.busyDocument,
    );
    expect(
      document.nodes.whereType<WritersideRawNode>().map(
        (node) => node.rawSource,
      ),
      contains(contains('<note><p>Unclosed paragraph</note>')),
    );
  });

  test(
    'lossless XML nodes preserve exact duplicate ranges and generic markup',
    () {
      const source = '''<?xml version="1.0"?>
<topic id="ranges" title="Ranges">
  <p data-custom="first">same</p>
  <p data-custom="second">same</p>
  <search-keyword custom="kept">semantic search</search-keyword>
</topic>''';
      final document = const WritersideDocumentParser().parseXml(
        filePath: '/tmp/ranges.topic',
        source: source,
      );
      final paragraphs = document.elements
          .where((element) => element.name == 'p')
          .toList();

      expect(document.isWellFormed, isTrue);
      expect(paragraphs, hasLength(2));
      expect(
        paragraphs[0].span.startOffset,
        isNot(paragraphs[1].span.startOffset),
      );
      expect(paragraphs[0].rawSource, '<p data-custom="first">same</p>');
      expect(paragraphs[1].attributes['data-custom'], 'second');
      final generic = document.elements.singleWhere(
        (element) => element.name == 'search-keyword',
      );
      expect(generic.semanticKind, WritersideSemanticKind.metadata);
      expect(generic.schemaKnown, isTrue);
      expect(generic.attributes['custom'], 'kept');
      expect(const WritersideDocumentSerializer().serialize(document), source);
      expect(WritersideSchema.builderVersion, '2026.08.0328');
    },
  );

  test('Writerside Markdown round-trips native and generic markup', () {
    const source = '''# Semantic Markdown

<quote author="BusyMark">Known semantic markup.</quote>

<card custom="preserved">Generic schema content.</card>
''';
    final markdown = const MarkdownParser().parse(
      filePath: '/tmp/semantic.md',
      source: source,
      mode: MarkdownMode.writersideMarkdown,
      validateLocalReferences: false,
    );
    final document = const WritersideDocumentParser().parseMarkdown(
      filePath: markdown.filePath,
      source: source,
      markdown: markdown.busyDocument,
    );

    expect(document.format, WritersideDocumentFormat.markdown);
    expect(
      document.elements.singleWhere((element) => element.name == 'card'),
      isA<WritersideSemanticElementNode>(),
    );
    expect(const WritersideDocumentSerializer().serialize(document), source);
  });

  test('modified semantic XML reconstructs equivalent escaped markup', () {
    const source = '''<?xml version="1.0"?>
<topic id="modified" title="Before"><p data-custom="kept">Before</p></topic>''';
    final document = const WritersideDocumentParser().parseXml(
      filePath: '/tmp/modified.topic',
      source: source,
    );
    final root = document.rootElement!;
    final paragraph = root.children.whereType<WritersideElementNode>().single;
    final text = paragraph.children.whereType<WritersideTextNode>().single;
    final changedParagraph = paragraph.copyWith(
      attributes: {...paragraph.attributes, 'data-added': 'A & B'},
      children: [text.copyWith(text: 'After & <safe>')],
    );
    final changedRoot = root.copyWith(children: [changedParagraph]);
    final changed = document.copyWith(
      nodes: [document.nodes.first, changedRoot],
    );

    final serialized = const WritersideDocumentSerializer().serialize(changed);
    final reparsed = const WritersideDocumentParser().parseXml(
      filePath: document.filePath,
      source: serialized,
    );

    expect(serialized, contains('data-custom="kept"'));
    expect(serialized, contains('data-added="A &amp; B"'));
    expect(reparsed.isWellFormed, isTrue);
    expect(reparsed.rootElement!.plainText, 'After & <safe>');
  });

  test('modified conformance topic retains qualified namespace names', () async {
    final fixture = File(
      p.join(
        Directory.current.path,
        'test',
        'fixtures',
        'writerside',
        'conformance_project',
        'topics',
        'features.topic',
      ),
    );
    final expected = await fixture.readAsString();
    final source = expected.replaceFirst(
      'Lossless semantic quote.',
      'Before namespace-safe edit.',
    );
    final document = const WritersideDocumentParser().parseXml(
      filePath: fixture.path,
      source: source,
    );
    final root = document.rootElement!;
    final quote = root.children.whereType<WritersideElementNode>().singleWhere(
      (element) => element.name == 'quote',
    );
    final quoteText = quote.children.whereType<WritersideTextNode>().single;
    final changedQuote = quote.copyWith(
      children: [quoteText.copyWith(text: 'Lossless semantic quote.')],
    );
    final changedRoot = root.copyWith(
      children: [
        for (final child in root.children)
          if (identical(child, quote)) changedQuote else child,
      ],
    );
    final changed = document.copyWith(
      nodes: [
        for (final node in document.nodes)
          if (identical(node, root)) changedRoot else node,
      ],
    );

    final serialized = const WritersideDocumentSerializer().serialize(changed);
    final parsed = XmlDocument.parse(serialized);

    expect(root.qualifiedName, 'topic');
    expect(
      root.qualifiedAttributes.map((attribute) => attribute.qualifiedName),
      containsAll(['xmlns:xsi', 'xsi:noNamespaceSchemaLocation']),
    );
    expect(
      serialized,
      contains('xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"'),
    );
    expect(
      serialized,
      contains(
        'xsi:noNamespaceSchemaLocation="https://resources.jetbrains.com/writerside/1.0/topic.v2.xsd"',
      ),
    );
    expect(parsed.rootElement.name.local, 'topic');
    expect(serialized, expected);
  });

  test(
    'resolver applies includes, filters, groups, variables, and cycles',
    () async {
      final fixture = await _ResolvedFixture.create();
      addTearDown(fixture.dispose);
      final module = await const WritersideModuleService().load(fixture.path);
      final topic = module.topicByReference('main.topic')!;
      final instance = module.instances.singleWhere(
        (instance) => instance.id == 'guide',
      );

      final resolved = const WritersideDocumentResolver().resolve(
        topic.document,
        WritersideResolveContext(
          module: module,
          topic: topic,
          instance: instance,
        ),
      );
      final busy = const WritersideDocumentRenderer().toBusyDocument(
        resolved.document,
        title: resolved.title,
      );
      final text = _documentText(busy.blocks);
      final preview = const BusyMarkPreviewBuilder().build(busy);

      expect(text, contains('Hello BusyMark'));
      expect(text, contains('Linux only'));
      expect(text, contains('Nested content'));
      expect(text, contains('Filtered only'));
      expect(text, isNot(contains('Unfiltered should be absent')));
      expect(text, isNot(contains('Windows only')));
      expect(text, isNot(contains('Excluded from guide')));
      expect(text, contains('guide|main|%escaped%'));
      expect(
        resolved.diagnostics.map((diagnostic) => diagnostic.code),
        contains('writerside.include.cycle'),
      );
      expect(_previewText(preview.blocks), contains('Hello BusyMark'));
    },
  );

  test('resolver negates the complete instance list', () async {
    final fixture = await _ResolvedFixture.create();
    addTearDown(fixture.dispose);
    final module = await const WritersideModuleService().load(fixture.path);
    final topic = module.topicByReference('main.topic')!;

    String resolveFor(String instanceId) {
      final resolved = const WritersideDocumentResolver().resolve(
        topic.document,
        WritersideResolveContext(
          module: module,
          topic: topic,
          instance: module.instances.singleWhere(
            (instance) => instance.id == instanceId,
          ),
        ),
      );
      return _documentText(
        const WritersideDocumentRenderer()
            .toBusyDocument(resolved.document)
            .blocks,
      );
    }

    expect(resolveFor('foo'), isNot(contains('Not foo or bar')));
    expect(resolveFor('bar'), isNot(contains('Not foo or bar')));
    expect(resolveFor('other'), contains('Not foo or bar'));
  });

  test('XML list type is inherited by every list item', () {
    const source = '''<topic id="lists" title="Lists">
  <list type="decimal" start="2"><li>Two</li><li>Three</li></list>
  <list type="alpha-lower"><li>Alpha</li></list>
  <list type="checkbox"><li checked="true">Done</li><li>Open</li></list>
  <list type="none"><li>Plain</li></list>
</topic>''';
    final document = const WritersideDocumentParser().parseXml(
      filePath: '/tmp/lists.topic',
      source: source,
    );
    final blocks = const WritersideDocumentRenderer()
        .toBusyDocument(document)
        .blocks;

    expect(blocks.map((block) => block.attributes['marker']), [
      '2.',
      '3.',
      'a.',
      '-',
      '-',
      '',
    ]);
    expect(blocks[2].attributes['listType'], 'alpha-lower');
    expect(blocks[3].kind, BusyBlockKind.taskListItem);
    expect(blocks[3].attributes['task'], 'true');
    expect(blocks[4].attributes['task'], 'false');
    expect(blocks[5].attributes['markerHidden'], 'true');
  });

  test('XML lists retain numeric ordinals and their container identity', () {
    final document = const WritersideDocumentParser().parseXml(
      filePath: '/tmp/lists.topic',
      source: File(
        'test/fixtures/writerside/list_numbering.topic',
      ).readAsStringSync(),
    );
    final blocks = const WritersideDocumentRenderer()
        .toBusyDocument(document)
        .blocks;
    expect(blocks.take(6).map((b) => b.attributes['listOrdinal']), [
      '3',
      '4',
      '1',
      '2',
      '1',
      '2',
    ]);
    expect(blocks.take(2).map((b) => b.attributes['marker']), ['c.', 'd.']);
    final ids = blocks.take(6).map((b) => b.attributes['listId']).toList();
    expect(ids, everyElement(isNotNull));
    expect(ids[0], ids[1]);
    expect(ids[2], ids[3]);
    expect(ids[4], ids[5]);
    expect({ids[0], ids[2], ids[4]}, hasLength(3));
  });

  test(
    'repeated list includes have distinct occurrence IDs and original source spans',
    () async {
      final fixture = Directory(
        'test/fixtures/writerside/repeated_list_include',
      ).absolute;
      final module = await const WritersideModuleService().load(fixture.path);
      final topic = module.topicByReference('start.topic')!;
      final resolved = const WritersideDocumentResolver().resolve(
        topic.document,
        WritersideResolveContext(
          module: module,
          topic: topic,
          instance: module.instances.single,
        ),
      );
      expect(resolved.diagnostics, isEmpty);
      final originalItems = module
          .topicByReference('library.topic')!
          .document
          .elements
          .where((element) => element.name == 'li')
          .toList();
      const renderer = WritersideDocumentRenderer();
      final rendered = renderer.toBusyDocument(resolved.document);
      expect(rendered.blocks, hasLength(4));
      final ids = rendered.blocks.map((b) => b.attributes['listId']).toList();
      expect(ids, everyElement(isNotNull));
      expect(ids[0], ids[1]);
      expect(ids[2], ids[3]);
      expect(ids[0], isNot(ids[2]));
      expect(rendered.blocks.map((b) => b.attributes['listOrdinal']), [
        '1',
        '2',
        '1',
        '2',
      ]);
      for (var i = 0; i < rendered.blocks.length; i++) {
        final span = rendered.blocks[i].sourceSpan!;
        final original = originalItems[i % 2].span;
        expect(span.filePath, original.filePath);
        expect(span.startOffset, original.startOffset);
        expect(span.endOffset, original.endOffset);
      }
      expect(
        renderer
            .toBusyDocument(resolved.document)
            .blocks
            .map((b) => b.attributes['listId']),
        ids,
      );
    },
  );

  test('workspace exposes resolver errors with exact source spans', () async {
    final fixture = await _ResolvedFixture.create();
    addTearDown(fixture.dispose);

    final workspace = await const WorkspaceService().openPath(fixture.path);
    final cycle = workspace.diagnostics.singleWhere(
      (diagnostic) => diagnostic.code == 'writerside.include.cycle',
    );

    expect(cycle.severity, DiagnosticSeverity.error);
    expect(cycle.sourceSpan, isNotNull);
    expect(cycle.sourceSpan!.filePath, endsWith('library.topic'));
  });
}

String _documentText(Iterable<BusyBlock> blocks) {
  final buffer = StringBuffer();
  for (final block in blocks) {
    buffer.writeln(block.plainText);
    buffer.writeln(_documentText(block.children));
  }
  return buffer.toString();
}

String _previewText(Iterable<PreviewBlock> blocks) => [
  for (final block in blocks) ...[block.text, _previewText(block.children)],
].join('\n');

class _ResolvedFixture {
  const _ResolvedFixture(this.directory);

  final Directory directory;
  String get path => directory.path;

  static Future<_ResolvedFixture> create() async {
    final directory = await Directory.systemTemp.createTemp(
      'busymark-writerside-resolver-',
    );
    final topics = await Directory(p.join(directory.path, 'topics')).create();
    await File(p.join(directory.path, 'writerside.cfg')).writeAsString('''
<ihp version="2026.2">
  <module name="resolver-docs"/>
  <topics dir="topics"/>
  <vars src="v.list"/>
  <instance-groups src="groups.xml"/>
  <instance src="guide.tree"/>
  <instance src="foo.tree"/>
  <instance src="bar.tree"/>
  <instance src="other.tree"/>
</ihp>
''');
    await File(
      p.join(directory.path, 'v.list'),
    ).writeAsString('<vars><var name="product" value="Default"/></vars>');
    await File(p.join(directory.path, 'groups.xml')).writeAsString(
      '<instance-groups><group id="desktop" instances="guide"/>'
      '</instance-groups>',
    );
    await File(p.join(directory.path, 'guide.tree')).writeAsString('''
<instance-profile id="guide" name="Guide" start-page="main.topic">
  <toc-element topic="main.topic"/>
</instance-profile>
''');
    for (final id in ['foo', 'bar', 'other']) {
      await File(p.join(directory.path, '$id.tree')).writeAsString('''
<instance-profile id="$id" name="$id" start-page="main.topic">
  <toc-element topic="main.topic"/>
</instance-profile>
''');
    }
    await File(p.join(topics.path, 'main.topic')).writeAsString('''
<topic id="main" title="Main">
  <include from="library.topic" element-id="shared" use-filter="empty,linux">
    <var name="product" value="BusyMark"/>
  </include>
  <include from="library.topic" element-id="filtered-only" use-filter="linux"/>
  <include from="library.topic" element-id="cycle"/>
  <p>%currentId%|%thisTopic%|%\\escaped%</p>
</topic>
''');
    await File(p.join(topics.path, 'library.topic')).writeAsString('''
<topic id="library" title="Library">
  <snippet id="shared">
    <p>Hello %product%</p>
    <p filter="windows">Windows only</p>
    <p filter="linux" instance="@desktop">Linux only</p>
    <p instance="!guide">Excluded from guide</p>
    <p instance="!foo,bar">Not foo or bar</p>
    <include element-id="nested"/>
  </snippet>
  <snippet id="filtered-only">
    <p>Unfiltered should be absent</p>
    <p filter="linux">Filtered only</p>
  </snippet>
  <snippet id="nested"><p>Nested content</p></snippet>
  <snippet id="cycle"><include element-id="cycle"/></snippet>
</topic>
''');
    return _ResolvedFixture(directory);
  }

  Future<void> dispose() => directory.delete(recursive: true);
}
