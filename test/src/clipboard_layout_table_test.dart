import 'dart:io';

import 'package:busymark/src/clipboard/clipboard_insertion.dart';
import 'package:busymark/src/editor/clipboard_paste_resolver.dart';
import 'package:busymark/src/editor/source/source_paste_engine.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_document_controller.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_clipboard_html.dart';
import 'package:busymark/src/markdown/busymark_document.dart';
import 'package:busymark/src/markdown/markdown_model.dart';
import 'package:busymark/src/markdown/markdown_parser.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:html/parser.dart' as html;

Iterable<BusyBlock> _tables(List<BusyBlock> blocks) sync* {
  for (final block in blocks) {
    if (block.kind == BusyBlockKind.table) {
      yield block;
    } else {
      yield* _tables(block.children);
    }
  }
}

void main() {
  final source = File(
    'test/fixtures/clipboard/layout_table_job.html',
  ).readAsStringSync();
  const plainText =
      'Example Developer\nReference Example-42\nPlain description';
  final snapshot = BusyMarkClipboardSnapshot(
    html: source,
    text: plainText,
    external: true,
    sessionOwned: false,
    fromSystemClipboard: true,
  );
  const resolver = BusyMarkClipboardPasteResolver();
  const parser = MarkdownParser();

  test('data tables remain tables, including borderless and single-column data', () {
    for (final source in [
      '<table border="0"><tr><td>Name</td><td>Value</td></tr></table>',
      '<table><tr><td>First</td></tr><tr><td>Second</td></tr></table>',
      '<table><tr><th>Title</th></tr><tr><td><p>One</p><p>Two</p></td></tr></table>',
      '<table role="table"><tr><td><h2>Heading in a data cell</h2></td></tr></table>',
      '<table border="1"><tr><td><h2>Heading in a bordered cell</h2></td></tr></table>',
      '<table><caption>Data title</caption><tr><td><p>One</p><p>Two</p></td></tr></table>',
      '<table><tr><td><p>One</p><p>Two</p></td><td>Value</td></tr></table>',
      '<table><tr><td colspan="2"><h2>Spanning header</h2></td></tr></table>',
    ]) {
      final decoded = const WysiwygClipboardHtml().decode(
        source,
        mode: MarkdownMode.gfm,
      )!;
      expect(_tables(decoded.documentBlocks), hasLength(1), reason: source);
    }
  });

  test('nested layout wrappers retain their inner data table and prose', () {
    final wrapped = '<table><tr><td>$source</td></tr></table>';
    final decoded = const WysiwygClipboardHtml().decode(
      wrapped,
      mode: MarkdownMode.gfm,
    )!;
    expect(decoded.documentBlocks.first.kind, BusyBlockKind.heading);
    expect(_tables(decoded.documentBlocks), hasLength(1));
    expect(
      decoded.documentBlocks.last.plainText,
      'Send questions to\u00a0team@example.test.',
    );
  });

  test(
    'explicit presentation table keeps caption, cell order and direction',
    () {
      final decoded = const WysiwygClipboardHtml().decode(
        '<table role="presentation" dir="rtl"><caption>Caption</caption><tr>'
        '<td><p>First</p></td><td dir="ltr"><p>Second</p></td>'
        '</tr></table>',
        mode: MarkdownMode.gfm,
      )!;
      final layout = decoded.documentBlocks.single;
      final paragraphs = [
        for (final child in layout.children)
          child.kind == BusyBlockKind.htmlBlock ? child.children.single : child,
      ];
      expect(paragraphs.map((block) => block.plainText), [
        'Caption',
        'First',
        'Second',
      ]);
      expect(paragraphs.map((block) => block.attributes['dir']), [
        'rtl',
        'rtl',
        'ltr',
      ]);
      expect(
        paragraphs.every((block) => block.kind == BusyBlockKind.paragraph),
        isTrue,
      );
    },
  );

  for (final destination in [
    BusyMarkPasteDestination.editor,
    BusyMarkPasteDestination.markdownSource,
  ]) {
    test('${destination.name} preserves content inside a layout table', () {
      final plan = resolver.resolve(
        snapshot: snapshot,
        mode: BusyMarkPasteMode.normal,
        destination: destination,
        markdownMode: MarkdownMode.gfm,
      );
      final candidate =
          plan.candidates.first as BusyMarkStructuredPasteCandidate;
      final blocks = candidate.fragment.documentBlocks;
      expect(blocks.first.kind, BusyBlockKind.heading);
      expect(_tables(blocks), hasLength(1));
      expect(
        blocks
            .expand((block) => block.children)
            .where((block) => block.kind == BusyBlockKind.unorderedListItem),
        hasLength(3),
      );

      final target = parser
          .parse(
            filePath: '/destination.md',
            source: 'Target\n',
            mode: MarkdownMode.gfm,
          )
          .busyDocument;
      late String output;
      if (destination == BusyMarkPasteDestination.editor) {
        final controller = BusyMarkWysiwygDocumentController(document: target);
        addTearDown(controller.dispose);
        expect(
          controller.insertStyledBlocksAtSelection(
            blockId: target.blocks.first.id,
            selectionStart: 0,
            selectionEnd: 6,
            blocks: candidate.fragment.blocks,
          ),
          isNotNull,
        );
        output = controller.markdown;
      } else {
        final prepared = const SourcePasteEngine().prepareStructured(
          target: const SourcePasteDocumentSnapshot(
            expectedSource: 'Target\n',
            selection: TextSelection(baseOffset: 0, extentOffset: 6),
            format: SourceDocumentFormat.markdown,
            markdownMode: MarkdownMode.gfm,
            filePath: '/destination.md',
          ),
          fragment: candidate.fragment,
        );
        expect(prepared, isA<SourcePasteReady>());
        final edit = (prepared as SourcePasteReady).edit;
        output = edit.expectedSource.replaceRange(
          edit.start,
          edit.end,
          edit.replacement,
        );
      }
      var previous = -1;
      for (final text in [
        '## Example Developer',
        '<td>Reference</td><td>Example-42</td>',
        'Job Description',
        '**About the team**',
        'We build helpful tools for our community.',
        '- Design accessible interfaces.',
        '- Test changes carefully.',
        'Work with colleagues across the organization.',
        '**Qualifications**',
        '- Experience delivering reliable software.',
        'Closing invitation with [application details](https://example.test/careers).',
      ]) {
        final index = output.indexOf(text);
        expect(index, greaterThan(previous), reason: '$text in:\n$output');
        previous = index;
      }
      final reparsed = parser
          .parse(
            filePath: '/destination.md',
            source: output,
            mode: MarkdownMode.gfm,
          )
          .busyDocument;
      expect(reparsed.blocks.first.kind, BusyBlockKind.heading);
      expect(_tables(reparsed.blocks), hasLength(1));
      final markup = html.parseFragment(output);
      expect(markup.querySelectorAll('th'), isEmpty);
      expect(markup.querySelectorAll('tr'), hasLength(3));
      expect(
        markup.querySelectorAll('tr').first.nodes.map((cell) => cell.text),
        ['Reference', 'Example-42'],
      );
      expect(
        reparsed.blocks.where(
          (block) => block.kind == BusyBlockKind.unorderedListItem,
        ),
        hasLength(3),
      );
    });

    test('${destination.name} plain paste ignores layout and rich content', () {
      final plan = resolver.resolve(
        snapshot: snapshot,
        mode: BusyMarkPasteMode.plainText,
        destination: destination,
      );
      expect(plan.candidates, hasLength(1));
      expect(
        (plan.candidates.single as BusyMarkPlainTextPasteCandidate).text,
        plainText,
      );
    });
  }
}
