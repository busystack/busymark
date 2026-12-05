import 'dart:io';

import 'package:busymark/src/clipboard/clipboard_insertion.dart';
import 'package:busymark/src/editor/clipboard_paste_resolver.dart';
import 'package:busymark/src/editor/source/source_paste_engine.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_clipboard_fragment.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_clipboard_html.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_inline_controller.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_document_controller.dart';
import 'package:busymark/src/markdown/busymark_document.dart';
import 'package:busymark/src/markdown/document_outline.dart';
import 'package:busymark/src/markdown/markdown_model.dart';
import 'package:busymark/src/markdown/markdown_parser.dart';
import 'package:busymark/src/markdown/preview_model.dart';
import 'package:busymark/src/markdown/table_grid.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:html/parser.dart' as html;
import 'package:markdown/markdown.dart' as md;

import '../support/clipboard_fixtures.dart';
import '../support/document_history_harness.dart';

BusyMarkPastePlan _resolve(
  String html, {
  String text = 'Interoperable plain text',
  String? native,
  BusyMarkPasteDestination destination =
      BusyMarkPasteDestination.markdownSource,
  BusyMarkPasteMode mode = BusyMarkPasteMode.normal,
}) => const BusyMarkClipboardPasteResolver().resolve(
  snapshot: BusyMarkClipboardSnapshot(
    text: text,
    html: html,
    richFragment: native,
    external: native == null,
    sessionOwned: native != null,
    fromSystemClipboard: true,
  ),
  mode: mode,
  destination: destination,
  markdownMode: MarkdownMode.gfm,
);

String _paste(BusyMarkPastePlan plan) {
  final fragment =
      (plan.candidates.first as BusyMarkStructuredPasteCandidate).fragment;
  final result =
      const SourcePasteEngine().prepareStructured(
            target: const SourcePasteDocumentSnapshot(
              expectedSource: '',
              selection: TextSelection.collapsed(offset: 0),
              format: SourceDocumentFormat.markdown,
              markdownMode: MarkdownMode.gfm,
              filePath: '/project/new.md',
            ),
            fragment: fragment,
          )
          as SourcePasteReady;
  return result.edit.replacement;
}

const _filePath = '/project/new.md';

BusyDocument _parse(String source, {String path = _filePath}) =>
    const MarkdownParser()
        .parse(filePath: path, source: source, mode: MarkdownMode.gfm)
        .busyDocument;

WysiwygClipboardFragment _capture(BusyDocument document) =>
    WysiwygClipboardFragment(
      mode: document.mode,
      sourcePath: document.filePath,
      blocks: [
        for (final block in document.blocks)
          BusyWysiwygStyledBlock(
            kind: block.kind,
            text: block.plainText,
            ranges: busyInlineStyleRanges(block.inlines),
            attributes: block.attributes,
            completeBlock: busyMarkWysiwygImmutableBlockSnapshot(block),
          ),
      ],
    );

String _pasteIntoEditor(BusyMarkPastePlan plan) {
  final fragment =
      (plan.candidates.first as BusyMarkStructuredPasteCandidate).fragment;
  final document = _parse('Target');
  final editor = BusyMarkWysiwygDocumentController(document: document);
  addTearDown(editor.dispose);
  expect(
    editor.insertStyledBlocksAtSelection(
      blockId: document.blocks.single.id,
      selectionStart: 0,
      selectionEnd: 6,
      blocks: fragment.prepareForPaste(destination: document.blocks).blocks,
    ),
    isNotNull,
  );
  return editor.markdown;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final destination in [
    BusyMarkPasteDestination.markdownSource,
    BusyMarkPasteDestination.editor,
  ]) {
    String insert(BusyMarkPastePlan plan) =>
        destination == BusyMarkPasteDestination.editor
        ? _pasteIntoEditor(plan)
        : _paste(plan);

    String paste(String input) =>
        insert(_resolve(input, destination: destination));

    group(destination.name, () {
      test(
        'localized inline semantics keep reconstructed article blocks editable',
        () {
          // Synthetic article markup representing the relationships in the
          // report. The original browser clipboard payload is unavailable.
          final source = paste(
            '<section><h2>About <abbr title="Hypertext">HTML</abbr></h2>'
            '<figure><img src="https://example.test/chart.png" alt="Chart">'
            '<figcaption>A chart</figcaption></figure>'
            '<p><a href="https://example.test/read"><em>Read</em></a> '
            'the <span lang="fr" title="Greeting">notice</span>'
            '<sup id="return"><a href="#citation">1</a></sup>.</p>'
            '<ul><li>First <abbr title="World Wide Web">WWW</abbr></li></ul>'
            '<ol><li id="citation">Reference <a href="#return">back</a></li></ol>'
            '</section>',
          );
          final document = _parse(source);
          expect(document.blocks.map((block) => block.kind), [
            BusyBlockKind.heading,
            BusyBlockKind.htmlBlock,
            BusyBlockKind.paragraph,
            BusyBlockKind.unorderedListItem,
            BusyBlockKind.orderedListItem,
          ]);
          expect(
            document.blocks.where((block) => block.preserveRaw),
            hasLength(1),
          );
          expect(
            document.blocks[1].rawSource,
            contains('<figcaption>A chart</figcaption>'),
          );
          final heading = const BusyMarkPreviewBuilder()
              .build(document)
              .outline
              .single;
          expect(
            (heading.text, heading.level, heading.sourceStartOffset),
            ('About HTML', 2, source.indexOf('## About')),
          );
          expect(document.blocks[2].inlines.first.kind, BusyInlineKind.link);
          final rendered = html.parseFragment(md.markdownToHtml(source));
          expect(
            rendered.querySelector('sup#return a[href="#citation"]')?.text,
            '1',
          );
          expect(rendered.querySelector('li #citation'), isNotNull);
          expect(rendered.querySelector('li a[href="#return"]')?.text, 'back');
          expect(
            rendered.querySelector('span[lang=fr][title=Greeting]')?.text,
            'notice',
          );
        },
      );

      test('attributed quotation stays in its native blockquote ancestry', () {
        final document = _parse(
          paste(
            '<blockquote><p>Say '
            '<abbr title="Hypertext">HTML</abbr>.</p></blockquote>',
          ),
        );
        final quote = document.blocks.single;
        expect(quote.kind, BusyBlockKind.blockquote);
        expect(quote.preserveRaw, isFalse);
        final paragraph = quote.children.single;
        expect(paragraph.kind, BusyBlockKind.paragraph);
        expect(paragraph.inlines[1].attributes['title'], 'Hypertext');
        expect(paragraph.plainText, 'Say HTML.');
      });

      test(
        'phrasing flow preserves spaces, explicit breaks, and display boundaries',
        () {
          for (final (input, expected) in [
            ('one<span>\n two</span>', ['one two']),
            (
              '<p>one<em>\n <a href="guide.md"><span> two </span></a> </em> three</p>',
              ['one two three'],
            ),
            (
              'one<em><a href="guide.md"><span>two</span></a></em>three',
              ['onetwothree'],
            ),
            (
              '<p>a\u00a0b\u202fc <em>d\u00a0e\u202ff</em></p>',
              ['a\u00a0b\u202fc d\u00a0e\u202ff'],
            ),
            ('<p>one<br>two<br><br>three</p>', ['one\ntwo', 'three']),
            (
              '<div>one<span style="display:block">two</span>three</div>',
              ['one', 'two', 'three'],
            ),
            (
              '<div>one<div style="display:inline">two</div>three</div>',
              ['onetwothree'],
            ),
          ]) {
            final result = _parse(paste(input));
            expect(
              result.blocks.map((b) => b.plainText),
              expected,
              reason: input,
            );
            expect(
              result.blocks.every((b) => b.kind == BusyBlockKind.paragraph),
              isTrue,
            );
          }
          final pre = _parse(
            paste(
              '<p>Lead <span style="white-space: pre"> a\tb\n c  </span> end</p>',
            ),
          ).blocks.single;
          final span = pre.inlines.singleWhere(
            (i) => i.attributes['style'] != null,
          );
          expect(span.kind, BusyInlineKind.html);
          expect(span.attributes['htmlTag'], 'span');
          expect(span.plainText, ' a\tb\n c  ');
          final scoped = _parse(
            paste(
              '<html><body style="white-space:pre"><section>'
              '<!--StartFragment--><p>a\tb\n c  d</p><!--EndFragment-->'
              '</section></body></html>',
            ),
          ).blocks.single;
          expect(scoped.inlines.single.attributes['style'], 'white-space:pre');
          expect(scoped.plainText, 'a\tb\n c  d');
        },
      );

      test('image placement depends on phrasing flow, including empty alt', () {
        const image =
            '<img src="https://example.test/diagram.svg?q=1#wire" title="Diagram" alt="">';
        for (final input in [
          'Before $image after',
          'Before <span>$image</span> after',
          '<p>Before $image after</p>',
        ]) {
          final block = _parse(paste(input)).blocks.single;
          expect(block.kind, BusyBlockKind.paragraph, reason: input);
          final inline = block.inlines.singleWhere(
            (i) => i.kind == BusyInlineKind.image,
          );
          expect(inline.text, isEmpty);
          expect(
            inline.destination,
            'https://example.test/diagram.svg?q=1#wire',
          );
          expect(inline.attributes['title'], 'Diagram');
        }
        expect(_parse(paste(image)).blocks.single.kind, BusyBlockKind.image);
        expect(
          _parse(
            paste('<p>Before</p>$image<p>After</p>'),
          ).blocks.map((b) => b.kind),
          [
            BusyBlockKind.paragraph,
            BusyBlockKind.image,
            BusyBlockKind.paragraph,
          ],
        );
        final linked = _parse(
          paste('<a href="guide.md">$image</a>'),
        ).blocks.single;
        expect(linked.kind, BusyBlockKind.image);
        expect(linked.inlines.single.destination, 'guide.md');
        expect(linked.inlines.single.children.single.text, isEmpty);
      });

      test(
        'headed tables retain attributed cells and headerless tables retain roles',
        () {
          final headed = _parse(
            paste(
              '<table><tr><th>Term</th><th>Other</th></tr><tr>'
              '<td><abbr title="A | B">A | B</abbr><br>Two</td><td>X</td></tr></table>',
            ),
          ).blocks.single;
          expect(headed.kind, BusyBlockKind.table);
          final cell = headed.children.last.children.first;
          expect(cell.plainText, 'A | B\nTwo');
          expect(cell.inlines.first.attributes['title'], 'A | B');
          expect(headed.children.last.children.last.plainText, 'X');
          final headerless = _parse(
            paste(
              '<table><tr><td>7:00</td><td>Train</td></tr>'
              '<tr><td>8:00</td><td>Bus</td></tr></table>',
            ),
          ).blocks.single;
          expect(headerless.preserveRaw, isTrue);
          final table = html.parseFragment(headerless.rawSource!);
          expect(table.querySelectorAll('th'), isEmpty);
          expect(table.querySelectorAll('td').map((cell) => cell.text), [
            '7:00',
            'Train',
            '8:00',
            'Bus',
          ]);
        },
      );

      test('document base and cropped scopes precede URL and ID cleanup', () {
        const content =
            '<p><a href="../guide?q=2#part">Guide</a> '
            '<img src="pic.png?q=3#p" alt="Map"> <q cite="./ref#c">Quote</q> '
            '<a href="/help?lang=fr#nav">Root</a> <a href="?v=4#next">Query</a> '
            '<a href="//cdn.example.test/guide#x">Network</a> '
            '<a href="#outside">Outside</a> <q cite="#caf%C3%A9">Local</q>'
            '<a id="café"></a><a id="unused"></a></p>';
        final result = paste(
          '<html lang="fr"><head><base href="https://example.test/dir/page">'
          '<base href="https://ignored.test/"></head><body title="Selection">'
          '<!--StartFragment-->$content<!--EndFragment-->'
          '<p id="outside">Excluded</p></body></html>',
        );
        final output = html.parseFragment(
          const WysiwygClipboardHtml().encode(_capture(_parse(result))),
        );
        expect(
          output.querySelectorAll('a[href]').map((e) => e.attributes['href']),
          [
            'https://example.test/guide?q=2#part',
            'https://example.test/help?lang=fr#nav',
            'https://example.test/dir/page?v=4#next',
            'https://cdn.example.test/guide#x',
            'https://example.test/dir/page#outside',
          ],
        );
        expect(
          output.querySelector('img')?.attributes['src'],
          'https://example.test/dir/pic.png?q=3#p',
        );
        expect(output.querySelectorAll('q').map((e) => e.attributes['cite']), [
          'https://example.test/dir/ref#c',
          '#caf%C3%A9',
        ]);
        expect(output.querySelector('[id="café"]'), isNotNull);
        expect(output.querySelector('#unused'), isNull);
        expect(output.text, isNot(contains('Excluded')));
        expect(output.querySelector('[lang=fr][title=Selection]'), isNotNull);
        final croppedOwner = html.parseFragment(
          paste(
            '<html><head><base href="https://example.test/page"></head>'
            '<body><section id="outside">Excluded<!--StartFragment-->'
            '<p><a href="#outside" rel="next">Outside</a></p>'
            '<!--EndFragment--></section></body></html>',
          ),
        );
        expect(croppedOwner.querySelector('[id]'), isNull);
        expect(
          croppedOwner.querySelector('a')?.attributes['href'],
          'https://example.test/page#outside',
        );
        final noOrigin = _parse(
          paste('<p><a href="local.md?v=1#n">Link</a></p>'),
        );
        expect(
          noOrigin.blocks.single.inlines.single.destination,
          'local.md?v=1#n',
        );
      });

      test(
        'external directional code in English prose converts to Markdown',
        () async {
          final source = html.parseFragment(reconstructedChatCodeHtml);
          final paragraphs = source.children
              .map((paragraph) => paragraph.text)
              .toList();
          final inputs = [
            reconstructedChatCodeHtml,
            (source..querySelectorAll('code').last.attributes.remove('dir'))
                .outerHtml,
          ];
          final outputs = <String>[];
          for (final input in inputs) {
            final plan = _resolve(
              input,
              text: paragraphs.join('\n\n'),
              destination: destination,
            );
            final candidate =
                plan.candidates.first as BusyMarkStructuredPasteCandidate;
            expect(candidate.source, BusyMarkStructuredClipboardSource.html);
            final output = insert(plan);
            expect(
              output.trimRight(),
              reconstructedChatCodeMarkdown,
              reason: candidate.fragment.documentBlocks
                  .map(
                    (block) =>
                        '${block.kind.name}: ${block.rawSource ?? block.plainText}',
                  )
                  .join('\n'),
            );
            outputs.add(output);
          }

          final root = await Directory.systemTemp.createTemp(
            'busymark-inline-code-paste-',
          );
          addTearDown(() => root.delete(recursive: true));
          final file = await File(
            '${root.path}/target.md',
          ).writeAsString('Target\n');
          final writer = await DocumentHistoryHarness.create(path: file.path);
          addTearDown(writer.dispose);
          writer.controller.updateActiveText(outputs.first);
          expect(await writer.controller.saveActive(), isTrue);
          final reopened = await DocumentHistoryHarness.create(path: file.path);
          addTearDown(reopened.dispose);
          expect(
            reopened.buffer.text.trimRight(),
            reconstructedChatCodeMarkdown,
          );
          final document = _parse(reopened.buffer.text, path: file.path);
          expect(
            document.blocks.map((block) => block.kind),
            List.filled(3, BusyBlockKind.paragraph),
          );
          final preview = const BusyMarkPreviewBuilder().build(document);
          expect(preview.blocks.map((block) => block.text), paragraphs);
          expect(
            preview.blocks
                .expand((block) => block.inlines)
                .where((inline) => inline.kind != PreviewInlineKind.text)
                .map((inline) => (inline.kind, inline.text)),
            [
              (PreviewInlineKind.strong, '95 independent checks passed'),
              (PreviewInlineKind.code, '3cfba44'),
              (PreviewInlineKind.code, 'image).png'),
            ],
          );
        },
      );

      test(
        'redundant inline direction keeps rich formatting and line boundaries',
        () {
          final output = paste(
            '<section dir="ltr"><p dir="ltr">Use '
            '<strong dir="ltr">bold <code dir="ltr">path  name</code></strong> and '
            '<em><code dir="ltr">flag</code></em> '
            '<a dir="ltr" href="https://example.test" title="Guide">here</a>. '
            '<mark dir="ltr">Notice</mark>.</p>'
            '<p>Next <code>ordinary</code> paragraph.</p></section>',
          );
          final rendered = html.parseFragment(md.markdownToHtml(output));
          expect(output, isNot(contains('dir=')));
          expect(output, isNot(contains('<p>')));
          expect(output, isNot(contains('<code')));
          expect(rendered.querySelectorAll('p'), hasLength(2));
          expect(rendered.querySelector('strong')?.text, 'bold path  name');
          expect(rendered.querySelector('strong code')?.text, 'path  name');
          expect(rendered.querySelector('em code')?.text, 'flag');
          expect(
            rendered
                .querySelector('a[href="https://example.test"][title="Guide"]')
                ?.text,
            'here',
          );
          expect(rendered.querySelector('mark')?.text, 'Notice');
          expect(rendered.querySelector('p:last-child code')?.text, 'ordinary');
          expect(rendered.querySelectorAll('p').map((p) => p.text), [
            'Use bold path  name and flag here. Notice.',
            'Next ordinary paragraph.',
          ]);
          expect(
            paste(
              '<p>Example\n<code dir="ltr">123</code> text.</p>',
            ).trimRight(),
            'Example `123` text.',
          );
        },
      );

      test('inline isolation survives RTL, mixed, and directionally uncertain flow', () {
        for (final (input, selector, text) in [
          (
            '<p>Before <code dir="rtl">file !</code> after.</p>',
            'code[dir=rtl]',
            'file !',
          ),
          (
            '<div dir="rtl"><p>Before <code dir="ltr">file !</code> after.</p></div>',
            'div[dir=rtl] code[dir=ltr]',
            'file !',
          ),
          (
            '<div dir="auto"><p>العربية <code dir="ltr">file !</code></p></div>',
            'div[dir=auto] code[dir=ltr]',
            'file !',
          ),
          (
            '<p>Before <code dir="auto">العربية !</code> after.</p>',
            'code[dir=auto]',
            'العربية !',
          ),
          (
            '<p>Before <code dir="auto">file العربية !</code> after.</p>',
            'code[dir=auto]',
            'file العربية !',
          ),
          (
            '<p>Before العربية <code dir="ltr">file !</code> after.</p>',
            'code[dir=ltr]',
            'file !',
          ),
          (
            '<p>Before \u202e text\u202c <em dir="ltr">file !</em> after.</p>',
            'em[dir=ltr]',
            'file !',
          ),
          (
            '<p>Before 𐤀 <span dir="ltr">file !</span> after.</p>',
            'span[dir=ltr]',
            'file !',
          ),
          (
            '<p>Before <bdo dir="ltr">file !</bdo> after.</p>',
            'bdo[dir=ltr]',
            'file !',
          ),
          ('<p>Before <bdi>file !</bdi> after.</p>', 'bdi', 'file !'),
          (
            '<p>Before <span dir="auto">Latin</span> after.</p>',
            'span[dir=auto]',
            'Latin',
          ),
          (
            '<p>Before <span style="direction:ltr;unicode-bidi:isolate">Latin</span> after.</p>',
            'bdi[dir=ltr]',
            'Latin',
          ),
          (
            '<p>Before <mark dir="rtl">file !</mark> after.</p>',
            'mark[dir=rtl]',
            'file !',
          ),
          (
            '<p>Before<br><br><code dir="ltr">123</code></p>',
            'code[dir=ltr]',
            '123',
          ),
        ]) {
          final output = html.parseFragment(paste(input));
          expect(output.querySelector(selector)?.text, text, reason: input);
        }
        final output = html.parseFragment(
          paste(
            '<section dir="rtl"><p dir="ltr">Before <code dir="ltr">file</code> after.</p></section>',
          ),
        );
        expect(
          output
              .querySelector('section[dir=rtl] p[dir=ltr] code')
              ?.attributes['dir'],
          isNull,
        );
        expect(
          output.querySelector('section[dir=rtl] p[dir=ltr] code')?.text,
          'file',
        );
        expect(
          paste(
            '<p>Before <span style="direction:rtl">Latin</span> after.</p>',
          ).trimRight(),
          'Before Latin after.',
        );
      });

      test('native fragments retain authored inline direction', () {
        const authored = '<p>Before <code dir="ltr">file</code> after.</p>';
        final plan = _resolve(
          authored,
          native: _capture(_parse(authored)).encode(),
          destination: destination,
        );
        final candidate =
            plan.candidates.first as BusyMarkStructuredPasteCandidate;
        expect(
          candidate.source,
          BusyMarkStructuredClipboardSource.richFragment,
        );
        expect(insert(plan).trimRight(), authored);
      });

      test('expanded browser selection keeps prose and all five bullets', () {
        final items = [for (var i = 1; i <= 5; i++) '<li>Item $i</li>'].join();
        for (final input in [
          '<div>not numbered</div><ul>$items</ul>',
          '<div dir="auto">not numbered</div><ul>$items</ul>',
          '<div>not numbered</div><ul dir="auto">$items</ul>',
          '<div dir="auto"><div>not numbered</div><ul>$items</ul></div>',
        ]) {
          final markdown = paste(input).trim();
          final blocks = _parse(markdown).blocks;
          expect(blocks.map((block) => block.kind), [
            BusyBlockKind.paragraph,
            ...List.filled(5, BusyBlockKind.unorderedListItem),
          ], reason: input);
          expect(blocks.map((block) => block.plainText), [
            'not numbered',
            for (var i = 1; i <= 5; i++) 'Item $i',
          ], reason: input);
          if (input.contains('dir="auto"')) {
            expect(
              html.parseFragment(markdown).querySelector('span[dir="auto"]'),
              isNotNull,
            );
          } else {
            expect(
              markdown,
              'not numbered\n\n'
              '${[for (var i = 1; i <= 5; i++) '- Item $i'].join('\n')}',
            );
          }
        }
      });

      test('job headings, emphasis, block boundaries and address reparse', () {
        const address = '2325 Cambie Street, Vancouver, BC V5Z 2T9';
        const input =
            '<h4 dir="ltr" aria-level="4" role="heading">'
            '<strong>Job details</strong></h4>'
            '<div dir="ltr"><strong>\$20–\$21 an hour</strong></div>'
            '<div dir="ltr">Store discount, On-site parking</div>'
            '<div dir="ltr"><strong>Full-time</strong></div>'
            '<div dir="ltr">Morning shift</div>'
            '<div dir="ltr" role="link" aria-label="Open $address in maps">'
            '<u>$address</u></div>'
            '<h4 dir="ltr" role="heading" aria-level="4" '
            'data-testid="description"><strong>Full job description</strong></h4>'
            '<p>Apply <a href="https://example.test/apply" title="Application">'
            'here</a>.</p>';
        final plain = html.parseFragment(input);
        for (final element in plain.querySelectorAll(
          '[dir], [role], [aria-level], [data-testid], [aria-label]',
        )) {
          element.attributes.clear();
        }
        final underline = plain.querySelector('u')!;
        underline.replaceWith(html.parseFragment(address).nodes.single);
        for (final variant in [
          input,
          '<main dir="ltr">$input</main>',
          '<main dir="ltr">${plain.outerHtml}</main>',
        ]) {
          final output = paste(variant);
          expect(output, contains('#### Job details\n\n'));
          expect(output, contains('#### Full job description\n\n'));
          final blocks = _parse(output).blocks;
          expect(blocks.map((b) => b.plainText), [
            'Job details',
            '\$20–\$21 an hour',
            'Store discount, On-site parking',
            'Full-time',
            'Morning shift',
            address,
            'Full job description',
            'Apply here.',
          ]);
          expect(blocks.first.attributes['level'], '4');
          expect(blocks[6].attributes['level'], '4');
          final outline = const BusyMarkPreviewBuilder()
              .build(_parse(output))
              .outline;
          expect(outline.map((entry) => (entry.level, entry.text)), [
            (4, 'Job details'),
            (4, 'Full job description'),
          ]);
          expect(
            outline.last.sourceStartOffset,
            output.indexOf('#### Full job description'),
          );
          expect(blocks[1].inlines.single.kind, BusyInlineKind.strong);
          expect(blocks[3].inlines.single.kind, BusyInlineKind.strong);
          expect(blocks[5].inlines.single.kind, BusyInlineKind.text);
          final link = blocks.last.inlines.firstWhere(
            (value) => value.kind == BusyInlineKind.link,
          );
          expect(link.destination, 'https://example.test/apply');
          expect(link.attributes['title'], 'Application');
        }
      });

      test(
        'clipboard document wrappers preserve only the selected direction scope',
        () {
          for (final (input, selector) in [
            (
              '<html dir="rtl"><head><title>Hidden title</title></head><body>'
                  '<!--StartFragment--><p>ABC !</p><!--EndFragment--></body></html>',
              '[dir=rtl] p',
            ),
            (
              '<html><body dir="rtl"><!--StartFragment--><section>'
                  '<p>ABC !</p><p dir="ltr">Override !</p></section>'
                  '<!--EndFragment--></body></html>',
              '[dir=rtl] p[dir=ltr]',
            ),
            (
              '<html dir="auto"><body>العربية<!--StartFragment-->'
                  '<p>ABC !</p><!--EndFragment-->unselected tail</body></html>',
              '[dir=rtl] p',
            ),
            (
              '<html><body dir="auto">العربية<!--StartFragment-->'
                  '<p>ABC !</p><!--EndFragment-->unselected tail</body></html>',
              '[dir=rtl] p',
            ),
          ]) {
            final source = paste(input);
            final output = html.parseFragment(source);
            expect(output.querySelector(selector), isNotNull, reason: input);
            expect(output.text, contains('ABC !'));
            expect(output.text, isNot(contains('العربية')));
            expect(output.text, isNot(contains('unselected tail')));
            expect(output.text, isNot(contains('Hidden title')));
          }
          expect(paste('Leading <b>bold</b>').trim(), 'Leading **bold**');
        },
      );

      const selected = '<p>ABC !</p><p dir="ltr">Explicit LTR !</p>';
      for (final (label, input) in [
        (
          'title',
          '<html dir="auto"><head><title>العربية</title></head><body>'
              '<!--StartFragment-->$selected<!--EndFragment--></body></html>',
        ),
        (
          'hidden subtree',
          '<div dir="auto"><span hidden>العربية</span>$selected</div>',
        ),
        (
          'display:none subtree',
          '<div dir="auto"><span style="display:none">العربية</span>$selected</div>',
        ),
      ]) {
        test('auto direction survives filtering of its $label', () {
          final source = paste(input);
          final output = html.parseFragment(source);
          expect(
            output.querySelector('[dir=rtl] p')?.text,
            'ABC !',
            reason: input,
          );
          expect(
            output.querySelector('[dir=rtl] p[dir=ltr]')?.text,
            'Explicit LTR !',
          );
          expect(output.text, isNot(contains('العربية')));
        });
      }

      test('direction and accessibility attributes with meaning survive', () {
        for (final (input, selector) in [
          ('<ul><li dir="rtl">ABC</li></ul>', 'ul li[dir=rtl]'),
          (
            '<div dir="rtl"><p dir="ltr">ABC</p></div>',
            'div[dir=rtl] p[dir=ltr]',
          ),
          ('<p dir="auto">ABC العربية</p>', 'p[dir=auto]'),
          ('<p dir="ltr">123</p>', 'p[dir=ltr]'),
          ('<p>One <span dir="rtl">ABC</span></p>', 'span[dir=rtl]'),
          ('<p aria-label="Accessible name">Text</p>', 'p[aria-label]'),
          ('<h3 role="heading" aria-level="4">Text</h3>', 'h3[aria-level="4"]'),
          (
            '<table><tr><th>H</th></tr><tr><td dir="rtl">ABC</td></tr></table>',
            'td[dir=rtl]',
          ),
        ]) {
          expect(
            html.parseFragment(paste(input)).querySelector(selector),
            isNotNull,
            reason: input,
          );
        }
        expect(
          paste('<div role="heading" aria-level="4">Details</div>').trim(),
          '#### Details',
        );
      });

      test(
        'workspace save and reopen preserve the pasted outline and raw structure',
        () async {
          final root = await Directory.systemTemp.createTemp(
            'busymark-clipboard-reopen-',
          );
          addTearDown(() => root.delete(recursive: true));
          final target = await File(
            '${root.path}/target.md',
          ).writeAsString('Target\n');
          final history = await DocumentHistoryHarness.create(
            path: target.path,
          );
          addTearDown(history.dispose);
          final output = paste(
            '<h4 dir="ltr" aria-level="4" role="heading">'
            '<strong>Job details</strong></h4><p>Before</p>'
            '<figure><img src="https://example.test/chart.png" alt="Chart">'
            '<figcaption>Quarterly results</figcaption></figure>'
            '<table><tr><th colspan="2">Both</th></tr><tr><td>A</td>'
            '<td><p>Alice</p><p>Bob</p></td></tr></table><p>After</p>',
          );
          history.controller.updateActiveText(output);
          expect(await history.controller.saveActive(), isTrue);

          final reopened = await DocumentHistoryHarness.create(
            path: target.path,
          );
          addTearDown(reopened.dispose);
          expect(reopened.buffer.text, await target.readAsString());
          final document = _parse(reopened.buffer.text, path: target.path);
          expect(
            document.outline.map(
              (entry) => (entry.level, entry.text, entry.id),
            ),
            [(4, 'Job details', 'job-details')],
          );
          final preview = const BusyMarkPreviewBuilder().build(document);
          expect(preview.blocks.map((block) => block.kind), [
            PreviewBlockKind.heading,
            PreviewBlockKind.paragraph,
            PreviewBlockKind.container,
            PreviewBlockKind.container,
            PreviewBlockKind.paragraph,
          ]);
          final figure = preview.blocks[2].children.single;
          expect(figure.children.map((block) => block.text), [
            'Chart',
            'Quarterly results',
          ]);
          expect(
            figure.children.first.attributes['src'],
            'https://example.test/chart.png',
          );
          final table = document.blocks[3].children.single;
          expect(
            table.children.first.children.single.attributes['colspan'],
            '2',
          );
          expect(table.children.last.children.last.plainText, 'Alice\nBob');
        },
      );

      test('figure image, alt and caption survive persistence in order', () {
        final output = paste(
          '<p>Before</p>'
          '<figure><img src="https://example.test/chart.png" alt="Chart">'
          '<figcaption>Quarterly results</figcaption></figure><p>After</p>',
        );
        final parsed = _parse(output).blocks;
        expect(parsed.map((b) => b.kind), [
          BusyBlockKind.paragraph,
          BusyBlockKind.htmlBlock,
          BusyBlockKind.paragraph,
        ]);
        final figure = html.parseFragment(parsed[1].rawSource!);
        expect(
          figure.querySelector('figure img')!.attributes,
          containsPair('src', 'https://example.test/chart.png'),
        );
        expect(figure.querySelector('img')!.attributes['alt'], 'Chart');
        expect(figure.querySelector('figcaption')!.text, 'Quarterly results');
        expect(parsed.first.plainText, 'Before');
        expect(parsed.last.plainText, 'After');
      });

      test('merged cells and their relationships survive reparsing', () {
        for (final (input, rowContents, spans) in [
          (
            '<tr><th colspan="2">Both</th></tr><tr><td>A</td><td>B</td></tr>',
            [
              ['Both'],
              ['A', 'B'],
            ],
            ['colspan'],
          ),
          (
            '<tr><th>H</th><th>I</th></tr><tr><td rowspan="2">A</td><td>B</td></tr>'
                '<tr><td>C</td></tr>',
            [
              ['H', 'I'],
              ['A', 'B'],
              ['C'],
            ],
            ['rowspan'],
          ),
          (
            '<tr><th colspan="2">Both</th></tr>'
                '<tr><td rowspan="2">A</td><td>B</td></tr><tr><td>C</td></tr>',
            [
              ['Both'],
              ['A', 'B'],
              ['C'],
            ],
            ['colspan', 'rowspan'],
          ),
        ]) {
          final blocks = _parse(paste('<table>$input</table>')).blocks;
          final table = blocks.single.children.single;
          expect(table.kind, BusyBlockKind.table);
          expect(
            table.children.map((row) => row.children.map((c) => c.plainText)),
            rowContents,
          );
          final grid = TableGrid.place([
            for (final row in table.children) row.children,
          ], (cell) => cell.attributes);
          expect(grid.columns, 2);
          expect(
            grid.cells
                .singleWhere((cell) => cell.value.plainText == 'B')
                .column,
            1,
          );
          if (spans.contains('rowspan')) {
            expect(
              grid.cells
                  .singleWhere((cell) => cell.value.plainText == 'C')
                  .column,
              1,
            );
          }
          for (final span in spans) {
            expect(
              table.children
                  .expand((r) => r.children)
                  .where((c) => c.attributes[span] == '2'),
              hasLength(1),
            );
          }
        }
        expect(
          paste(
            '<table><tr><th>H</th><th>I</th></tr>'
            '<tr><td>A</td><td>B</td></tr></table>',
          ).trim(),
          '| H | I |\n| --- | --- |\n| A | B |',
        );
      });

      test('table cells keep block boundaries and inline spans', () {
        final output = paste(
          '<table><tr><th>Names</th></tr>'
          '<tr><td><p>A<span>lice</span></p><div>Bob<br>Carol</div></td>'
          '</tr></table>',
        );
        final table = _parse(output).blocks.single;
        expect(
          table.children.last.children.single.plainText,
          'Alice\nBob\nCarol',
        );
      });

      test(
        'fragment markers retain inherited direction and exclude unselected text',
        () {
          final output = paste(
            '<div dir="rtl"><p>Unselected before</p>'
            '<!--StartFragment--><p>ABC !</p><!--EndFragment-->'
            '<p>Unselected after</p></div>',
          );
          final wrapper = html
              .parseFragment(output)
              .querySelector('div[dir=rtl]')!;
          expect(wrapper.text, 'ABC !');
          expect(wrapper.children.single.localName, 'p');
        },
      );

      test('preformatted siblings and breaks survive Markdown round trip', () {
        for (final (input, expected) in [
          ('before <code>inside</code> after', 'before inside after'),
          ('<code>one</code>\n<code>two</code>', 'one\ntwo'),
          ('A<br>B', 'A\nB'),
          ('\n\n  A\tB\n\n', '\n  A\tB\n\n'),
          ('<code class="language-dart">\n  A\tB\n\n</code>', '\n  A\tB\n\n'),
        ]) {
          final block = _parse(paste('<pre>$input</pre>')).blocks.single;
          expect(block.kind, BusyBlockKind.codeBlock);
          expect(block.plainText, expected, reason: input);
          if (input.contains('language-dart')) {
            expect(block.attributes['language'], 'dart');
          }
        }
      });
    });
  }

  test(
    'authored HTML list order and markers render from the default adapter',
    () {
      const input =
          '<ul dir="auto"><li>Before<ul><li>Nested</li></ul>After</li></ul>'
          '\n\n<ol type="A" reversed start="5"><li>Fifth</li>'
          '<li value="2">Second</li><li>First</li></ol>'
          '\n\n<ol type="i" reversed><li>Two</li><li>One</li></ol>';
      final blocks = _parse(input).blocks;
      final item = blocks.first.children.single;
      expect(item.plainText, 'Before');
      expect(item.children.map((block) => block.plainText), [
        'Nested',
        'After',
      ]);
      expect(blocks[1].children.map((b) => b.attributes['marker']), [
        'E.',
        'B.',
        'A.',
      ]);
      expect(blocks[2].children.map((b) => b.attributes['marker']), [
        'ii.',
        'i.',
      ]);
    },
  );

  test(
    'external clipboard HTML retains authored list, figure and link metadata',
    () {
      final fragment = _capture(
        _parse(
          'Before\n\n'
          '<ol type="A" reversed start="5"><li dir="rtl">Fifth</li>'
          '<li value="2">Second</li><li><a href="guide.md" title="Guide">First</a></li></ol>'
          '\n\n<figure><img src="https://example.test/chart.png" alt="Chart">'
          '<figcaption>Quarterly results</figcaption></figure>\n\nAfter',
        ),
      );
      final published = html.parseFragment(
        const WysiwygClipboardHtml().encode(fragment),
      );
      expect(
        published.querySelector('ol[type=A][reversed][start="5"]'),
        isNotNull,
      );
      expect(published.querySelector('li[dir=rtl]')!.text, 'Fifth');
      expect(published.querySelector('li[value="2"]')!.text, 'Second');
      expect(published.querySelector('a[title=Guide]')!.text, 'First');
      expect(
        published.querySelector('figure figcaption')!.text,
        'Quarterly results',
      );
      expect(published.querySelector('figure img')!.attributes['alt'], 'Chart');
    },
  );

  test('BusyMark GFM drops the extra body cell in the former span output', () {
    final table = _parse('| Both |\n| --- |\n| A | B |').blocks.single;
    expect(table.children.last.children.map((cell) => cell.plainText), ['A']);
  });

  test(
    'native clipboard raw HTML rebases its persisted references and assets',
    () {
      const source = '/project/old/source.md';
      const target = '/project/new/target.md';
      const input =
          '<div><a href="guide%20one.md?q=a%26b#c%20d">Guide</a>'
          '<img src="chart.png" alt="Chart"></div>';
      final fragment = WysiwygClipboardFragment.decode(
        _capture(_parse(input, path: source)).encode(),
      )!;
      expect(fragment.rebase(source).markdown.trim(), input);
      final output = fragment
          .rebase(
            target,
            mediaDestinations: {'chart.png': 'assets/retained-chart.png'},
          )
          .serializeFor(
            destinationMode: MarkdownMode.gfm,
            destinationFilePath: target,
          );
      final markup = html.parseFragment(
        _parse(output, path: target).blocks.single.rawSource!,
      );
      final link = markup.querySelector('a')!.attributes['href']!;
      expect(
        Uri.file(target).resolve(link).toString(),
        'file:///project/old/guide%20one.md?q=a%26b#c%20d',
      );
      expect(
        markup.querySelector('img')!.attributes['src'],
        'assets/retained-chart.png',
      );
    },
  );

  test(
    'synthetic browser selection preserves headings, prose and destinations',
    () {
      final source = File(
        'test/fixtures/clipboard/synthetic_browser_job.html',
      ).readAsStringSync();
      final markdown = _paste(_resolve(source));
      expect(
        markdown,
        '## Example Developer\n\n'
        '**About the role**\n\n'
        'Build tools with the team.  \nOffice hours vary.\n\n'
        '[Application details](https://example.test/apply?source=listing&tracking=abc)\n\n'
        '*Keep this selected interface text.*\n\n'
        '```dart\nvoid main() {}\n```\n',
      );
      final rendered = html.parseFragment(md.markdownToHtml(markdown));
      expect(rendered.querySelector('h2')!.text, 'Example Developer');
      expect(rendered.querySelectorAll('p'), hasLength(4));
      expect(rendered.querySelectorAll('p br'), hasLength(1));
      expect(
        rendered.querySelector('p em')!.text,
        'Keep this selected interface text.',
      );
      expect(rendered.querySelectorAll('a'), hasLength(1));
      expect(
        rendered.querySelector('a')!.attributes['href'],
        'https://example.test/apply?source=listing&tracking=abc',
      );
      expect(
        rendered.querySelector('pre code')!.classes,
        contains('language-dart'),
      );

      final plain = _resolve(source, mode: BusyMarkPasteMode.plainText);
      expect(
        (plain.candidates.single as BusyMarkPlainTextPasteCandidate).text,
        'Interoperable plain text',
      );
    },
  );

  for (final destination in [
    BusyMarkPasteDestination.markdownSource,
    BusyMarkPasteDestination.editor,
  ]) {
    test('browser table preserves consecutive breaks in ${destination.name}', () {
      for (final (imported, header, body) in [
        (
          '<table><tr><th>H</th></tr><tr><td>A<br><br>B</td></tr></table>',
          'H',
          'A<br><br>B',
        ),
        (
          '<table><tr><th><p><strong>H</strong><br><br>I</p></th></tr>'
              '<tr><td><p>A<span><br><br><em>B</em></span></p></td></tr></table>',
          '**H**<br><br>I',
          'A<br><br>*B*',
        ),
      ]) {
        final plan = _resolve(imported, destination: destination);
        final fragment =
            (plan.candidates.first as BusyMarkStructuredPasteCandidate)
                .fragment;
        final table = fragment.documentBlocks.single;
        expect(table.kind, BusyBlockKind.table);
        for (final cell in table.children.expand((row) => row.children)) {
          if (cell.plainText == 'H') continue;
          expect(
            cell.inlines.where(
              (inline) => inline.kind == BusyInlineKind.hardBreak,
            ),
            hasLength(2),
          );
        }
        final String output;
        if (destination == BusyMarkPasteDestination.markdownSource) {
          output = _paste(plan);
        } else {
          final document = const MarkdownParser()
              .parse(
                source: 'Target',
                filePath: '/project/new.md',
                mode: MarkdownMode.gfm,
              )
              .busyDocument;
          final editor = BusyMarkWysiwygDocumentController(document: document);
          addTearDown(editor.dispose);
          expect(
            editor.insertStyledBlocksAtSelection(
              blockId: document.blocks.single.id,
              selectionStart: 0,
              selectionEnd: 6,
              blocks: fragment.blocks,
            ),
            isNotNull,
          );
          output = editor.markdown;
        }
        expect(output.trim(), '| $header |\n| --- |\n| $body |');
        final rendered = html.parseFragment(
          md.markdownToHtml(
            output,
            extensionSet: md.ExtensionSet.gitHubFlavored,
          ),
        );
        expect(rendered.querySelector('td')!.text, 'AB');
        expect(rendered.querySelectorAll('td br'), hasLength(2));
        if (header != 'H') {
          expect(rendered.querySelectorAll('th br'), hasLength(2));
          expect(rendered.querySelector('th strong')!.text, 'H');
          expect(rendered.querySelector('td em')!.text, 'B');
        }
      }
    });
  }

  test(
    'a line break between linked words and an image-only link remain linked',
    () {
      final markdown = _paste(
        _resolve(
          '<p><a href="guide.md#install">Read<br>this guide</a></p>'
          '<p><a href="https://example.test/big"><img src="https://example.test/small"></a></p>',
        ),
      );
      expect(
        markdown,
        '[Read  \nthis guide](guide.md#install)\n\n'
        '[![](https://example.test/small)](https://example.test/big)\n',
      );
      expect(_parse(markdown).blocks.last.kind, BusyBlockKind.image);
      final rendered = html.parseFragment(md.markdownToHtml(markdown));
      expect(rendered.querySelector('a br'), isNotNull);
      expect(
        rendered.querySelector('a[href="guide.md#install"]')!.text,
        contains('this guide'),
      );
      expect(
        rendered
            .querySelector('a[href="https://example.test/big"] img')!
            .attributes['src'],
        'https://example.test/small',
      );
    },
  );

  test(
    'DOM ownership retains tight, loose, nested, task and restarted lists',
    () {
      final source = File(
        'test/fixtures/clipboard/browser_list_ownership.html',
      ).readAsStringSync();
      final markdown = _paste(_resolve(source));
      expect(
        markdown,
        '- Design\n  - Outline\n  - Review\n- Test\n\n'
        '+ [x] Ship\n+ [ ] Document\n\n'
        '3. Third\n4. Fourth\n\n'
        '3) Restart\n4) Continue\n\n'
        '- First paragraph\n\n  Second paragraph\n\n- Last item\n',
      );
      final rendered = html.parseFragment(
        md.markdownToHtml(
          markdown,
          extensionSet: md.ExtensionSet.gitHubFlavored,
        ),
      );
      final lists = rendered.children;
      expect(lists.map((list) => list.localName), [
        'ul',
        'ul',
        'ol',
        'ol',
        'ul',
      ]);
      expect(
        lists.first.querySelectorAll('li ul li').map((node) => node.text),
        ['Outline', 'Review'],
      );
      expect(lists.first.querySelector('li p'), isNull);
      expect(lists[1].querySelectorAll('input'), hasLength(2));
      expect(lists[1].querySelectorAll('input[checked]'), hasLength(1));
      expect(lists[2].attributes['start'], '3');
      expect(lists[3].attributes['start'], '3');
      expect(
        lists[4].children.first.querySelectorAll('p').map((node) => node.text),
        ['First paragraph', 'Second paragraph'],
      );
    },
  );

  test('HTML-only list markers survive when Markdown cannot encode them', () {
    const list =
        '<ol type="A" reversed="" start="5"><li>Fifth</li>'
        '<li value="2">Second</li><li>First</li></ol>';
    final markdown = _paste(_resolve(list));
    expect(markdown, '$list\n');
    final rendered = html.parseFragment(md.markdownToHtml(markdown));
    expect(
      rendered.querySelector('ol[reversed][type="A"][start="5"]'),
      isNotNull,
    );
    expect(rendered.querySelector('ol li[value="2"]')!.text, 'Second');
  });

  test('direction with an HTML heading and a linked video retains meaning', () {
    final markup = _paste(
      _resolve(
        '<h2 class="site" dir="rtl">عنوان</h2>'
        '<p><a href="https://example.test/movie" aria-label="Watch">'
        '<video src="https://example.test/movie"></video></a></p>',
      ),
    );
    expect(
      markup,
      '<h2 dir="rtl">عنوان</h2>\n\n'
      '[Watch](https://example.test/movie)\n',
    );
    final rendered = html.parseFragment(md.markdownToHtml(markup));
    expect(rendered.querySelector('h2[dir="rtl"]')!.text, 'عنوان');
    expect(
      rendered.querySelector('a')!.attributes['href'],
      'https://example.test/movie',
    );
  });

  test('native rich fragment priority retains authored metadata', () {
    final heading = BusyBlock(
      id: 'heading',
      kind: BusyBlockKind.heading,
      attributes: const {
        'level': '2',
        'class': 'authored',
        'id': 'guide',
        'generatedId': 'false',
      },
      inlines: const [
        BusyInline(kind: BusyInlineKind.text, text: 'Native heading'),
      ],
    );
    final native = WysiwygClipboardFragment(
      mode: MarkdownMode.writersideMarkdown,
      blocks: [
        BusyWysiwygStyledBlock(
          kind: heading.kind,
          ranges: const [],
          text: heading.plainText,
          completeBlock: heading,
        ),
      ],
    );
    final plan = _resolve(
      '<h2 class="browser">Alternative</h2>',
      native: native.encode(),
    );
    final candidate = plan.candidates.first as BusyMarkStructuredPasteCandidate;
    expect(candidate.source, BusyMarkStructuredClipboardSource.richFragment);
    expect(
      candidate.fragment.documentBlocks.single.attributes['class'],
      'authored',
    );
    expect(_paste(plan), '## Native heading {id="guide" class="authored"}\n');
  });
}
