import 'package:busymark/src/assets/document_media_resolver.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_block_tree.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_clipboard_media.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_clipboard_selection.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_selection.dart';
import 'package:busymark/src/markup/busymark_document.dart';
import 'package:busymark/src/markup/markdown_mode.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  BusyBlock paragraph(String id, String text) => BusyBlock(
    id: id,
    kind: BusyBlockKind.paragraph,
    inlines: [BusyInline(kind: BusyInlineKind.text, text: text)],
  );

  BusyDocument document(List<BusyBlock> blocks) => BusyDocument(
    filePath: '/notes/source.md',
    mode: MarkdownMode.gfm,
    blocks: blocks,
  );

  WysiwygClipboardSelection capture(
    BusyDocument doc, {
    int start = 0,
    int end = 100,
  }) {
    final blocks = editableBlocks(doc.blocks);
    final selection = WysiwygTextSelection(
      anchor: WysiwygTextPosition(blockId: blocks.last.id, offset: end),
      extent: WysiwygTextPosition(blockId: blocks.first.id, offset: start),
    );
    final ranges = selection
        .ordered(blocks)!
        .ranges(includeEmptyRanges: true, useFieldCoordinates: true);
    return WysiwygClipboardSelection.capture(ranges, documentSelection: true)!;
  }

  test(
    'reverse copy trims empty endpoints and retains interior paragraph breaks',
    () {
      final doc = document([
        paragraph('a', 'skip'),
        paragraph('b', 'first'),
        paragraph('c', ''),
        paragraph('d', 'last'),
        paragraph('e', 'skip'),
      ]);
      final copied = capture(doc, start: 4, end: 0);
      expect(copied.text, 'first\n\n\n\nlast');
      expect(copied.ranges.map((range) => range.block.id), ['b', 'c', 'd']);
      expect(copied.fragment(doc).documentBlocks, hasLength(3));
    },
  );

  test(
    'a complete quote keeps its container and a partial quote clips only its leaves',
    () {
      final doc = document([
        const BusyBlock(id: 'meta', kind: BusyBlockKind.frontMatter),
        BusyBlock(
          id: 'quote',
          kind: BusyBlockKind.blockquote,
          children: [paragraph('a', 'first'), paragraph('b', 'second')],
        ),
      ]);
      final block = capture(doc).fragment(doc).documentBlocks.single;
      expect(block.kind, BusyBlockKind.blockquote);
      expect(block.children, hasLength(2));
      final partial = capture(doc, start: 2, end: 3);
      expect(partial.text, 'rst\n\nsec');
      expect(partial.fragment(doc).documentBlocks.map((b) => b.plainText), [
        'rst',
        'sec',
      ]);
    },
  );

  test('math selection uses source offsets and a field slice stays plain', () {
    const math = BusyBlock(
      id: 'm',
      kind: BusyBlockKind.math,
      rawSource: r'$$x+y$$',
    );
    final range = capture(document([math]), start: 1, end: 4).ranges.single;
    final field = WysiwygClipboardSelection.capture([
      range,
    ], documentSelection: false)!;
    expect(field.sourceSlice, r'$x+');
    expect(field.text, field.sourceSlice);
  });

  test(
    'atomic image endpoints survive selection and missing media prevents cut',
    () async {
      final doc = document([
        const BusyBlock(
          id: 'image',
          kind: BusyBlockKind.image,
          attributes: {'src': 'attachment.png'},
        ),
        const BusyBlock(
          id: 'remote',
          kind: BusyBlockKind.image,
          attributes: {'src': 'https://example.org/linked.png'},
        ),
      ]);
      final copied = capture(doc);
      expect(copied.ranges, hasLength(2));
      final requested = <String>[];
      final result = await captureWysiwygClipboardMedia(
        copied.fragment(doc),
        media: DocumentMediaContext(
          identity: 'note',
          resolve: (path) async {
            requested.add(path);
            return null;
          },
          resolveCached: (_) => null,
        ),
        audioAccess: null,
        workspaceRoot: null,
        writersideRoot: null,
        imagesDir: 'images',
      );
      expect(requested, ['attachment.png']);
      expect(result.complete, isFalse);
      expect(result.bytes, isEmpty);
    },
  );
}
