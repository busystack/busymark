import 'package:busymark/src/markdown/editable_text_projection.dart';
import '../support/workspace_providers.dart';
import '../support/document_history_harness.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:busymark/src/app/localization.dart';
import 'package:busymark/src/app/app_settings.dart';
import 'package:busymark/src/assets/asset_ingestion_service.dart';
import 'package:busymark/src/assets/asset_input_service.dart';
import 'package:busymark/src/assets/document_media_context.dart';
import 'package:busymark/src/app/busymark_design.dart';
import 'package:busymark/src/app/busymark_toast.dart';
import 'package:busymark/src/clipboard/clipboard_history_controller.dart';
import 'package:busymark/src/clipboard/clipboard_history_panel.dart';
import 'package:busymark/src/clipboard/clipboard_insertion.dart';
import 'package:busymark/src/clipboard/clipboard_models.dart';
import 'package:busymark/src/editor/clipboard_paste_resolver.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_clipboard_fragment.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_clipboard_html.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_document_controller.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_editor.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_inline_controller.dart';
import 'package:busymark/src/document/wysiwyg_session_state.dart';
import 'package:busymark/src/editor/writerside_video_player_host.dart';
import 'package:busymark/src/markup/busymark_document.dart';
import 'package:busymark/src/markup/markdown_model.dart';
import 'package:busymark/src/markdown/markdown_parser.dart';
import 'package:busymark/src/markdown/raw_html_adapter.dart';
import 'package:busymark/src/nextcloud_notes/application/notes_media.dart';
import 'package:busymark/src/nextcloud_notes/application/notes_repository.dart';
import 'package:busymark/src/nextcloud_notes/data/notes_api_client.dart';
import 'package:busymark/src/nextcloud_notes/data/notes_attachment_references.dart';
import 'package:busymark/src/nextcloud_notes/data/notes_store.dart';
import 'package:busymark/src/platform/native_menu_service.dart';
import 'package:busymark/src/clipboard/rich_clipboard_service.dart';
import 'package:busymark/src/speech/speech_pcm.dart';
import 'package:busymark/src/speech/speech_provider.dart';
import 'package:busymark/src/visualization/visualization_providers.dart';
import 'package:busymark/src/visualization/visualization_renderer.dart';
import 'package:busymark/src/visualization/web_render_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:html/parser.dart' as html;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;

import '../support/widget_async.dart';
import 'nextcloud_notes/notes_api_test.dart' show serverNote, testAccount;

const _source =
    '# Issues\n\n**When** selecting all, keep *formatting*.\n\n- [ ] First task\n- [x] Second task\n';
const _parser = MarkdownParser();

final _htmlBoundaries = [
  for (final boundary in [
    (leading: '', trailing: ' '),
    (leading: '', trailing: '  '),
    (leading: ' ', trailing: ''),
    (leading: '', trailing: ''),
  ])
    for (final inside in [false, true])
      (
        leading: boundary.leading,
        trailing: boundary.trailing,
        html: inside
            ? '<strong>${boundary.leading}hello world${boundary.trailing}</strong>'
            : '${boundary.leading}<strong>hello world</strong>${boundary.trailing}',
      ),
];

WysiwygClipboardFragment _fragment(
  String source, {
  String path = '/source/topic.md',
}) {
  final document = _parser
      .parse(
        filePath: path,
        source: source,
        mode: MarkdownMode.writersideMarkdown,
      )
      .busyDocument;
  return WysiwygClipboardFragment(
    mode: document.mode,
    sourcePath: path,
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
}

String _insert(
  WysiwygClipboardFragment fragment, {
  String source = 'Target\n',
}) {
  final target = _parser
      .parse(filePath: '/destination/topic.md', source: source)
      .busyDocument;
  final controller = BusyMarkWysiwygDocumentController(document: target);
  final result = controller.insertStyledBlocksAtSelection(
    blockId: target.blocks.first.id,
    selectionStart: 0,
    selectionEnd: target.blocks.first.plainText.length,
    blocks: fragment.blocks,
  );
  expect(result, isNotNull);
  final output = controller.markdown;
  controller.dispose();
  return output;
}

// Keep boundary spaces in the fixture independently of Markdown/HTML parsing.
WysiwygClipboardFragment _boundaryFragment(String leading, String trailing) =>
    WysiwygClipboardFragment(
      mode: MarkdownMode.writersideMarkdown,
      blocks: [
        BusyWysiwygStyledBlock(
          kind: BusyBlockKind.paragraph,
          text: '${leading}hello world$trailing',
          ranges: [
            BusyInlineStyleRange(
              start: leading.length,
              end: leading.length + 11,
              kind: BusyInlineKind.strong,
            ),
          ],
        ),
      ],
    );

List<Object> _inlineTree(List<BusyInline> inlines) => [
  for (final inline in inlines)
    [inline.kind.name, inline.plainText, _inlineTree(inline.children)],
];

List<(int, int)> _strongRanges(BusyBlock block) => [
  for (final range in busyInlineStyleRanges(block.inlines))
    if (range.kind == BusyInlineKind.strong) (range.start, range.end),
];

// Compare coverage rather than wrapper nesting: a visual run may have several
// equivalent inline representations, but every character must retain its style.
void _expectInlineSemantics(
  BusyBlock block,
  String text,
  List<BusyInlineStyleRange> expected,
) {
  expect(block.plainText, text);
  final actual = busyInlineStyleRanges(block.inlines);
  for (final kind in [
    BusyInlineKind.strong,
    BusyInlineKind.emphasis,
    BusyInlineKind.link,
  ]) {
    Map<int, Object> coverage(List<BusyInlineStyleRange> ranges) => {
      for (final range in ranges.where((range) => range.kind == kind))
        for (var offset = range.start; offset < range.end; offset++)
          offset: kind == BusyInlineKind.link ? range.destination ?? '' : true,
    };
    expect(coverage(actual), coverage(expected), reason: '$kind in $text');
  }
}

void _expectSavedSemantics(
  String markdown,
  MarkdownMode mode,
  String text,
  List<BusyInlineStyleRange> ranges,
) {
  final parsed = _parser
      .parse(filePath: '/reparsed.md', source: markdown, mode: mode)
      .busyDocument;
  // Markdown block parsing intentionally consumes trailing paragraph whitespace.
  // The original editor text and saved bytes are checked separately.
  final recovered = text.trimRight();
  _expectInlineSemantics(parsed.blocks.single, recovered, [
    for (final range in ranges)
      BusyInlineStyleRange(
        start: range.start.clamp(0, recovered.length),
        end: range.end.clamp(0, recovered.length),
        kind: range.kind,
        destination: range.destination,
      ),
  ]);
  expect(parsed.blocks.single.plainText, isNot(contains('**')));
}

void _expectBoundaryReplacement(
  BusyBlock block,
  String markdown,
  int? caret, {
  required String leading,
  required String trailing,
}) {
  if (caret == null) {
    // Buffer history replays authored source through the production parser.
    // Paragraph boundary whitespace remains in the source, not its inline tree.
    expect(markdown, '$leading**hello world**$trailing\n');
    _expectSavedSemantics(
      markdown,
      MarkdownMode.writersideMarkdown,
      '${leading}hello world$trailing',
      [
        BusyInlineStyleRange(
          start: leading.length,
          end: leading.length + 11,
          kind: BusyInlineKind.strong,
        ),
      ],
    );
    expect(
      _inlineTree(block.inlines),
      _inlineTree(
        _parser
            .parse(filePath: '/replayed.md', source: markdown)
            .busyDocument
            .blocks
            .single
            .inlines,
      ),
    );
    return;
  }
  expect(
    {
      'text': block.plainText,
      'strong': _strongRanges(block),
      'markdown': markdown,
      'caret': caret,
    },
    {
      'text': '${leading}hello world$trailing',
      'strong': [(leading.length, leading.length + 11)],
      'markdown': '$leading**hello world**$trailing\n',
      'caret': leading.length + 11 + trailing.length,
    },
    reason: 'Live inline tree: ${_inlineTree(block.inlines)}',
  );
  expect(_inlineTree(block.inlines), [
    if (leading.isNotEmpty) ['text', leading, <Object>[]],
    [
      'strong',
      'hello world',
      [
        ['text', 'hello world', <Object>[]],
      ],
    ],
    if (trailing.isNotEmpty) ['text', trailing, <Object>[]],
  ]);
  for (final mode in [
    MarkdownMode.commonMark,
    MarkdownMode.writersideMarkdown,
  ]) {
    _expectSavedSemantics(markdown, mode, block.plainText, [
      BusyInlineStyleRange(
        start: leading.length,
        end: leading.length + 11,
        kind: BusyInlineKind.strong,
      ),
    ]);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'native fragment preserves formatting and structured blocks through JSON',
    () {
      const source =
          '$_source\n- Parent\n  - **Child**\n\n| A | B |\n| --- | --- |\n| one | **two** |\n\n```dart\nfinal x = 1;\n```\n';
      final decoded = WysiwygClipboardFragment.decode(
        _fragment(source).encode(),
      )!;
      final output = _insert(decoded);
      expect(output, contains('# Issues'));
      expect(output, contains('**When**'));
      expect(output, contains('- [ ] First task'));
      expect(output, contains('- [x] Second task'));
      expect(output, contains('**Child**'));
      expect(output, contains('| one | **two** |'));
      expect(output, contains('```dart\nfinal x = 1;\n```'));
    },
  );

  for (final trailing in [' ', '  ']) {
    test('structured replacement boundary with ${trailing.length} spaces', () {
      final fragment = _boundaryFragment('', trailing);
      final incoming = busyMarkWysiwygClipboardBlock(fragment.blocks.single);
      expect(incoming.plainText, 'hello world$trailing');
      expect(_strongRanges(incoming), [(0, 11)]);
      expect(incoming.inlines.last.kind, BusyInlineKind.text);
      expect(incoming.inlines.last.text, trailing);
      final document = _parser
          .parse(filePath: '/destination.md', source: '**hello wold**\n')
          .busyDocument;
      final controller = BusyMarkWysiwygDocumentController(document: document);
      addTearDown(controller.dispose);
      final result = controller.insertStyledBlocksAtSelection(
        blockId: document.blocks.single.id,
        selectionStart: 0,
        selectionEnd: 10,
        blocks: fragment.blocks,
        replacementScope: BusyWysiwygReplacementScope.fieldContent,
      );
      _expectBoundaryReplacement(
        controller.document.blocks.single,
        controller.markdown,
        result!.offset,
        leading: '',
        trailing: trailing,
      );
    });
  }

  for (final kind in [BusyInlineKind.strong, BusyInlineKind.emphasis]) {
    for (final mode in [
      MarkdownMode.commonMark,
      MarkdownMode.writersideMarkdown,
    ]) {
      test(
        'paste boundary preserves a ${kind.name} run across link wrappers ($mode)',
        () {
          final ranges = [
            BusyInlineStyleRange(start: 0, end: 11, kind: kind),
            const BusyInlineStyleRange(
              start: 6,
              end: 11,
              kind: BusyInlineKind.link,
              destination: 'guide.md',
              attributes: {'title': 'Guide'},
            ),
          ];
          final fragment = WysiwygClipboardFragment(
            mode: mode,
            blocks: [
              BusyWysiwygStyledBlock(
                kind: BusyBlockKind.paragraph,
                text: 'hello world ',
                ranges: ranges,
              ),
            ],
          );
          final incoming = fragment.documentBlocks.single;
          _expectInlineSemantics(incoming, 'hello world ', ranges);
          final document = _parser
              .parse(
                filePath: '/destination.md',
                source: 'Target\n',
                mode: mode,
              )
              .busyDocument;
          final controller = BusyMarkWysiwygDocumentController(
            document: document,
          );
          addTearDown(controller.dispose);
          controller.insertStyledBlocksAtSelection(
            blockId: document.blocks.single.id,
            selectionStart: 0,
            selectionEnd: 6,
            blocks: fragment.blocks,
            replacementScope: BusyWysiwygReplacementScope.fieldContent,
          );
          final pasted = controller.document.blocks.single;
          _expectInlineSemantics(pasted, 'hello world ', ranges);
          final link = busyInlineStyleRanges(
            pasted.inlines,
          ).singleWhere((range) => range.kind == BusyInlineKind.link);
          expect(link.destination, 'guide.md');
          expect(link.attributes, {'title': 'Guide'});
          _expectSavedSemantics(
            controller.markdown,
            mode,
            'hello world ',
            ranges,
          );
          final delimiter = kind == BusyInlineKind.strong ? '**' : '*';
          expect(
            controller.markdown,
            '$delimiter'
            'hello [world](guide.md "Guide")$delimiter \n',
          );
        },
      );
    }
  }

  test('HTML decoding preserves formatting-edge whitespace', () {
    for (final value in _htmlBoundaries) {
      final decoded = const WysiwygClipboardHtml().decode(
        value.html,
        mode: MarkdownMode.writersideMarkdown,
      )!;
      _expectInlineSemantics(
        decoded.documentBlocks.single,
        '${value.leading}hello world${value.trailing}',
        [
          BusyInlineStyleRange(
            start: value.leading.length,
            end: value.leading.length + 11,
            kind: BusyInlineKind.strong,
          ),
        ],
      );
      expect(
        decoded.markdown,
        '${value.leading}**hello world**${value.trailing}\n',
      );
    }
  });

  test(
    'HTML clipboard documents preserve body spaces and discard head content',
    () {
      final decoded = const WysiwygClipboardHtml().decode(
        '<html><head><meta charset="utf-8"><title>Other document</title></head>'
        '<body> <strong>hello world</strong>  </body></html>',
        mode: MarkdownMode.commonMark,
      )!;
      expect(decoded.blocks.single.text, ' hello world  ');
      expect(decoded.markdown, ' **hello world**  \n');
    },
  );

  for (final kind in [BusyInlineKind.strong, BusyInlineKind.emphasis]) {
    for (final nested in [false, true]) {
      test(
        'HTML formatting retains internal whitespace across a link ($kind, nested=$nested)',
        () {
          final tag = kind == BusyInlineKind.strong ? 'strong' : 'em';
          final otherTag = kind == BusyInlineKind.strong ? 'em' : 'strong';
          final label = nested ? '<$otherTag>world</$otherTag>' : 'world';
          final fragment = const WysiwygClipboardHtml().decode(
            '<$tag>hello <a href="guide.md">$label</a></$tag> ',
            mode: MarkdownMode.commonMark,
          )!;
          final ranges = [
            BusyInlineStyleRange(start: 0, end: 11, kind: kind),
            if (nested)
              BusyInlineStyleRange(
                start: 6,
                end: 11,
                kind: kind == BusyInlineKind.strong
                    ? BusyInlineKind.emphasis
                    : BusyInlineKind.strong,
              ),
            const BusyInlineStyleRange(
              start: 6,
              end: 11,
              kind: BusyInlineKind.link,
              destination: 'guide.md',
            ),
          ];
          _expectInlineSemantics(
            fragment.documentBlocks.single,
            'hello world ',
            ranges,
          );
          final output = _insert(fragment);
          for (final mode in [
            MarkdownMode.commonMark,
            MarkdownMode.writersideMarkdown,
          ]) {
            _expectSavedSemantics(output, mode, 'hello world ', ranges);
          }
          expect(output.endsWith(' \n'), isTrue);
        },
      );
    }
  }

  test(
    'clipboard whitespace mode leaves ordinary raw HTML normalization intact',
    () {
      var id = 0;
      for (final preserve in [false, true]) {
        final blocks = RawHtmlAdapter(preserveInlineWhitespace: preserve)
            .parseRawHtmlBlock(
              '<div> <strong>hello world</strong>  </div>',
              () => 'html-${id++}',
            )!
            .blocks;
        expect(
          blocks.single.plainText,
          preserve ? ' hello world  ' : 'hello world',
        );
        expect(_strongRanges(blocks.single), [
          (preserve ? 1 : 0, preserve ? 12 : 11),
        ]);
      }
    },
  );

  test('clipboard HTML layout whitespace adds no structural text', () {
    final decoded = const WysiwygClipboardHtml().decode('''
      <div>
        <h2>
          Heading
        </h2>
        <p><strong>First</strong></p>
        <p>
          Second
        </p>
        <ul>
          <li><strong>Parent</strong>
            <ul><li>Child</li></ul>
          </li>
        </ul>
        <table border="1">
          <tr><th>A</th><th>B</th></tr>
          <tr><td><strong>One</strong></td><td>Two</td></tr>
        </table>
      </div>
    ''', mode: MarkdownMode.writersideMarkdown)!;
    final blocks = decoded.documentBlocks;
    expect(blocks.map((block) => block.kind), [
      BusyBlockKind.heading,
      BusyBlockKind.paragraph,
      BusyBlockKind.paragraph,
      BusyBlockKind.writersideRawXml,
      BusyBlockKind.table,
    ]);
    expect(blocks.take(3).map((block) => block.plainText), [
      'Heading',
      'First',
      'Second',
    ]);
    final parent = blocks[3].children.single;
    expect(parent.plainText, 'Parent');
    expect(parent.children.single.children.single.plainText, 'Child');
    expect(
      blocks.last.children
          .expand((row) => row.children)
          .map((cell) => cell.plainText),
      ['A', 'B', 'One', 'Two'],
    );
  });

  for (final mode in [
    MarkdownMode.commonMark,
    MarkdownMode.writersideMarkdown,
  ]) {
    for (final value in [
      (
        name: 'adjacent strong segments',
        text: 'hello world ',
        ranges: const [
          BusyInlineStyleRange(start: 0, end: 6, kind: BusyInlineKind.strong),
          BusyInlineStyleRange(start: 6, end: 11, kind: BusyInlineKind.strong),
        ],
      ),
      (
        name: 'adjacent strong and emphasis',
        text: 'helloworld ',
        ranges: const [
          BusyInlineStyleRange(start: 0, end: 5, kind: BusyInlineKind.strong),
          BusyInlineStyleRange(
            start: 5,
            end: 10,
            kind: BusyInlineKind.emphasis,
          ),
        ],
      ),
      (
        name: 'strong beside a plain link',
        text: 'hello world ',
        ranges: const [
          BusyInlineStyleRange(start: 0, end: 5, kind: BusyInlineKind.strong),
          BusyInlineStyleRange(
            start: 6,
            end: 11,
            kind: BusyInlineKind.link,
            destination: 'guide.md',
          ),
        ],
      ),
      (
        name: 'partially strong link label',
        text: 'hello world ',
        ranges: const [
          BusyInlineStyleRange(start: 6, end: 11, kind: BusyInlineKind.strong),
          BusyInlineStyleRange(
            start: 0,
            end: 11,
            kind: BusyInlineKind.link,
            destination: 'guide.md',
          ),
        ],
      ),
      (
        name: 'strong run starting in a link',
        text: 'hello world ',
        ranges: const [
          BusyInlineStyleRange(start: 0, end: 11, kind: BusyInlineKind.strong),
          BusyInlineStyleRange(
            start: 0,
            end: 5,
            kind: BusyInlineKind.link,
            destination: 'guide.md',
          ),
        ],
      ),
      (
        name: 'nested strong and emphasis across a link',
        text: 'hello world ',
        ranges: const [
          BusyInlineStyleRange(start: 0, end: 11, kind: BusyInlineKind.strong),
          BusyInlineStyleRange(
            start: 6,
            end: 11,
            kind: BusyInlineKind.emphasis,
          ),
          BusyInlineStyleRange(
            start: 6,
            end: 11,
            kind: BusyInlineKind.link,
            destination: 'guide.md',
          ),
        ],
      ),
      (
        name: 'nested emphasis and strong across a link',
        text: 'hello world ',
        ranges: const [
          BusyInlineStyleRange(
            start: 0,
            end: 11,
            kind: BusyInlineKind.emphasis,
          ),
          BusyInlineStyleRange(start: 6, end: 11, kind: BusyInlineKind.strong),
          BusyInlineStyleRange(
            start: 6,
            end: 11,
            kind: BusyInlineKind.link,
            destination: 'guide.md',
          ),
        ],
      ),
      (
        name: 'nested coincident formatting',
        text: 'hello world ',
        ranges: const [
          BusyInlineStyleRange(start: 0, end: 11, kind: BusyInlineKind.strong),
          BusyInlineStyleRange(
            start: 0,
            end: 11,
            kind: BusyInlineKind.emphasis,
          ),
        ],
      ),
    ]) {
      test('paste serialization preserves ${value.name} ($mode)', () {
        final document = _parser
            .parse(filePath: '/destination.md', source: 'Target\n', mode: mode)
            .busyDocument;
        final controller = BusyMarkWysiwygDocumentController(
          document: document,
        );
        addTearDown(controller.dispose);
        controller.insertStyledBlocksAtSelection(
          blockId: document.blocks.single.id,
          selectionStart: 0,
          selectionEnd: 6,
          replacementScope: BusyWysiwygReplacementScope.fieldContent,
          blocks: [
            BusyWysiwygStyledBlock(
              kind: BusyBlockKind.paragraph,
              text: value.text,
              ranges: value.ranges,
            ),
          ],
        );
        _expectInlineSemantics(
          controller.document.blocks.single,
          value.text,
          value.ranges,
        );
        expect(controller.markdown.endsWith(' \n'), isTrue);
        _expectSavedSemantics(
          controller.markdown,
          mode,
          value.text,
          value.ranges,
        );
      });
    }
  }

  test('single rich paragraphs preserve list descendants through source', () {
    final incoming = _fragment('**X**\n').blocks;
    final cases = <({String source, BusyBlockKind kind})>[
      (
        source: '- Parent\n  - Child\n    - Grand\n',
        kind: BusyBlockKind.unorderedListItem,
      ),
      (
        source: '1. Parent\n   1. Child\n      1. Grand\n',
        kind: BusyBlockKind.orderedListItem,
      ),
      (
        source: '- [ ] Parent\n  - [x] Child\n    - Grand\n',
        kind: BusyBlockKind.taskListItem,
      ),
    ];
    final selections = <({int start, int end, String text})>[
      (start: 0, end: 6, text: 'X'),
      (start: 1, end: 5, text: 'PXt'),
      (start: 3, end: 3, text: 'ParXent'),
    ];

    for (final value in cases) {
      for (final selection in selections) {
        final document = _parser
            .parse(filePath: '/destination.md', source: value.source)
            .busyDocument;
        final controller = BusyMarkWysiwygDocumentController(
          document: document,
        );
        addTearDown(controller.dispose);
        final root = document.blocks.single;

        final result = controller.insertStyledBlocksAtSelection(
          blockId: root.id,
          selectionStart: selection.start,
          selectionEnd: selection.end,
          blocks: incoming,
        );

        expect(result, isNotNull);
        final live = controller.document.blocks.single;
        expect(live.kind, value.kind);
        expect(live.plainText, selection.text);
        expect(live.children.single.plainText, 'Child');
        expect(live.children.single.children.single.plainText, 'Grand');
        final reparsed = _parser
            .parse(filePath: '/destination.md', source: controller.markdown)
            .busyDocument
            .blocks
            .single;
        expect(reparsed.kind, value.kind, reason: controller.markdown);
        expect(reparsed.plainText, selection.text, reason: controller.markdown);
        expect(reparsed.children.single.plainText, 'Child');
        expect(reparsed.children.single.children.single.plainText, 'Grand');
      }
    }
  });

  test(
    'fragment rejects invalid versions, ranges, kinds, and excessive nesting',
    () {
      for (final change in <void Function(Map<String, dynamic>)>[
        (map) => map['version'] = 99,
        (map) => map['mode'] = 'nonexistent',
        (map) => map['blocks'][0]['kind'] = 'nonexistent',
        (map) => map['blocks'][0]['ranges'] = [
          {'start': -1, 'end': 500, 'kind': 'strong'},
        ],
        (map) => map['blocks'][0]['completeBlock']['inlines'] = null,
      ]) {
        final map =
            jsonDecode(_fragment(_source).encode()) as Map<String, dynamic>;
        change(map);
        expect(WysiwygClipboardFragment.decode(jsonEncode(map)), isNull);
      }
      expect(
        WysiwygClipboardFragment.decode('${'[' * 200}0${']' * 200}'),
        isNull,
      );
      expect(WysiwygClipboardFragment.decode('not json'), isNull);
    },
  );

  test('relative links are rebased for another document', () {
    final fragment = _fragment('[Guide](guide.md#section)\n');
    expect(
      _insert(fragment.rebase('/destination/topic.md')),
      contains('../source/guide.md#section'),
    );
    expect(fragment.rebase('/source/topic.md'), same(fragment));
  });

  test('inline images retain their source media path between projects', () {
    final original = _fragment('Before ![Alt](diagram.png) after\n');
    final fragment = WysiwygClipboardFragment(
      blocks: original.blocks,
      mode: original.mode,
      sourcePath: original.sourcePath,
      mediaPaths: const {'diagram.png': '/source/images/diagram.png'},
    );
    final decoded = WysiwygClipboardFragment.decode(fragment.encode())!;
    expect(
      _insert(decoded.rebase('/destination/topic.md')),
      contains('![Alt](/source/images/diagram.png)'),
    );
    expect(
      const WysiwygClipboardHtml().encode(decoded),
      contains('src="file:///source/images/diagram.png"'),
    );
    expect(
      _insert(
        decoded.rebase(
          '/destination/topic.md',
          mediaDestinations: const {
            'diagram.png': 'images/diagram-retained.png',
          },
        ),
      ),
      contains('![Alt](images/diagram-retained.png)'),
    );
    expect(
      _insert(
        decoded.rebase(
          '/source/topic.md',
          mediaDestinations: const {
            'diagram.png': 'images/diagram-recovered.png',
          },
        ),
      ),
      contains('![Alt](images/diagram-recovered.png)'),
    );
  });

  test('Writerside structure survives the fragment and insertion', () {
    const source =
        '<note><p>Keep <b>this</b> note.</p></note>\n\n'
        '<tabs><tab title="First"><p>Tab content</p></tab></tabs>\n';
    final decoded = WysiwygClipboardFragment.decode(
      _fragment(source).encode(),
    )!;
    final output = _insert(decoded);
    expect(output, contains('<note>'));
    expect(output, contains('this'));
    expect(output, contains('<tabs>'));
    expect(output, contains('title="First"'));
    expect(output, contains('Tab content'));
  });

  test(
    'styled table-cell insertion preserves emphasis and table structure',
    () {
      final document = _parser
          .parse(
            filePath: '/destination/topic.md',
            source: '| A | B |\n| --- | --- |\n| before after | keep |\n',
          )
          .busyDocument;
      final table = document.blocks.single;
      final cell = table.children.last.children.first;
      final controller = BusyMarkWysiwygDocumentController(document: document);
      final offset = controller.insertStyledInlinesInTableCell(
        tableBlockId: table.id,
        cellId: cell.id,
        selectionStart: 7,
        selectionEnd: 7,
        blocks: _fragment('**Bold**\n\n*Italic*\n').blocks,
      );
      expect(offset, 18);
      expect(
        controller.markdown,
        contains('| before **Bold** *Italic*after | keep |'),
      );
      expect(controller.document.blocks.single.kind, BusyBlockKind.table);
      controller.dispose();
    },
  );

  test(
    'clipboard service serializes writes and reads the latest result',
    () async {
      const channel = MethodChannel('test/rich_clipboard_order');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final gate = Completer<void>();
      final started = Completer<void>();
      final writes = <String>[];
      var data = <String, dynamic>{};
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'write') {
          final value = Map<String, dynamic>.from(call.arguments as Map);
          writes.add(value['text'] as String);
          if (writes.length == 1) {
            started.complete();
            await gate.future;
          }
          data = value;
          return true;
        }
        return data;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final service = RichClipboardService(channel: channel);
      final first = service.write(const RichClipboardData(text: 'first'));
      await started.future;
      final second = service.write(
        const RichClipboardData(text: 'second', html: '<b>second</b>'),
      );
      final read = service.read();
      expect(writes, ['first']);
      gate.complete();
      expect(await first, isTrue);
      expect(await second, isTrue);
      expect((await read).html, '<b>second</b>');
      expect(writes, ['first', 'second']);
    },
  );

  test('clipboard HTML carries headings, emphasis, tasks, tables, and code', () {
    const source =
        '$_source\n| A | B |\n| --- | --- |\n| one | **two** |\n\n```dart\nx < 3\n```\n';
    final encoded = const WysiwygClipboardHtml().encode(_fragment(source));
    final dom = html.parse(encoded);
    expect(dom.querySelector('h1')!.text, 'Issues');
    expect(dom.querySelector('strong')!.text, 'When');
    expect(dom.querySelector('em')!.text, 'formatting');
    expect(dom.querySelectorAll('li').map((e) => e.text), [
      '☐ First task',
      '☑ Second task',
    ]);
    expect(dom.querySelectorAll('table'), hasLength(1));
    expect(dom.querySelector('pre code')!.text, 'x < 3');
    expect(dom.querySelectorAll('script,input'), isEmpty);
    final decoded = const WysiwygClipboardHtml().decode(
      encoded,
      mode: MarkdownMode.writersideMarkdown,
    )!;
    expect(_insert(decoded), contains('- [x] Second task'));
  });

  test('external HTML blockquotes survive Editor serialization', () {
    for (final htmlSource in [
      '<blockquote><p>Quoted</p></blockquote>',
      '<blockquote><blockquote><p>Nested</p></blockquote></blockquote>',
      '<blockquote><ul><li>Listed</li></ul></blockquote>',
    ]) {
      final fragment = const WysiwygClipboardHtml().decode(
        htmlSource,
        mode: MarkdownMode.commonMark,
      );
      expect(fragment, isNotNull);
      final output = _insert(fragment!);
      final parsed = _parser
          .parse(filePath: '/quote.md', source: output)
          .busyDocument;
      expect(parsed.blocks.single.kind, BusyBlockKind.blockquote);
      expect(parsed.blocks.single.children, isNotEmpty, reason: output);
    }
  });

  test('clipboard fragment serializes its selected structure as Markdown', () {
    final markdown = _fragment(_source).markdown;
    expect(markdown, contains('# Issues'));
    expect(markdown, contains('**When**'));
    expect(markdown, contains('- [ ] First task'));
    expect(markdown, contains('- [x] Second task'));
  });

  test('HTML normalization preserves supported CSS and checkbox state safely', () {
    const source =
        '<html><head><style>p{color:red}</style></head><body>'
        '<h1>Title</h1><p><span style="font-weight:700;font-style:italic;text-decoration:underline">Mixed</span>'
        '<a href="javascript:alert(1)" onclick="alert(2)">label</a><script>bad()</script></p>'
        '<ul><li><input type="checkbox" checked>Done</li></ul></body></html>';
    final decoded = const WysiwygClipboardHtml().decode(
      source,
      mode: MarkdownMode.gfm,
    )!;
    final output = _insert(decoded);
    expect(output, contains('# Title'));
    expect(output, contains('Mixed'));
    expect(output, contains('- [x] Done'));
    expect(output, isNot(contains('javascript')));
    expect(output, isNot(contains('bad()')));
    final ranges = decoded.blocks
        .expand((block) => block.ranges)
        .map((range) => range.kind)
        .toSet();
    expect(
      ranges,
      containsAll([
        BusyInlineKind.strong,
        BusyInlineKind.emphasis,
        BusyInlineKind.underline,
      ]),
    );
  });

  group('Editor clipboard', () {
    late Map<String, dynamic> systemData;
    late Completer<void>? readGate;
    late Completer<void>? writeGate;
    late bool failWrite;
    late int readCalls;
    const channel = MethodChannel(richClipboardChannelName);
    const videoChannel = MethodChannel(writersideVideoPlayerChannelName);
    setUp(() {
      systemData = {};
      readGate = null;
      writeGate = null;
      failWrite = false;
      readCalls = 0;
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'write') {
          await writeGate?.future;
          if (failWrite) throw PlatformException(code: 'clipboard.unavailable');
          systemData = Map<String, dynamic>.from(call.arguments as Map);
          return true;
        }
        if (call.method == 'read') {
          readCalls++;
          await readGate?.future;
          return Map<String, dynamic>.from(systemData);
        }
        return null;
      });
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          systemData = Map<String, dynamic>.from(call.arguments as Map);
        }
        if (call.method == 'Clipboard.getData') {
          return {'text': systemData['text']};
        }
        if (call.method == 'Clipboard.hasStrings') {
          return {'value': systemData['text'] != null};
        }
        return null;
      });
      messenger.setMockMethodCallHandler(videoChannel, (_) async => null);
    });
    tearDown(() {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, null);
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      messenger.setMockMethodCallHandler(videoChannel, null);
    });

    Future<void> key(
      WidgetTester tester,
      LogicalKeyboardKey key, {
      bool shift = false,
      bool startsRealIo = false,
    }) async {
      Future<void> send() async {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(key);
        if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      }

      if (startsRealIo) {
        // Start filesystem continuations in the real event loop. Otherwise
        // each completed I/O await needs another fake-clock widget frame.
        await tester.runAsync(send);
      } else {
        await send();
      }
      await tester.pump();
    }

    Future<void> waitForImageIo(
      WidgetTester tester,
      bool Function() complete, {
      required String operation,
      String Function()? diagnostics,
    }) async {
      await pumpUntil(
        tester,
        complete,
        operation: operation,
        diagnostics: diagnostics,
      );
    }

    Future<void> mount(
      WidgetTester tester,
      String id,
      String source,
      ValueChanged<String> changed, {
      BusyMarkClipboardInsertionRegistry? registry,
      RichClipboardService? clipboardService,
      ValueChanged<BusyMarkClipboardCapture>? onCaptured,
      ValueChanged<BusyDocument>? onDocumentChanged,
      String? filePath,
      String? workspaceRoot,
      AssetWorkspaceKind? assetWorkspaceKind,
      AssetInputService? assetInputService,
      AssetIngestionService assetIngestionService =
          const AssetIngestionService(),
      BusyMarkWysiwygTransactionalSourceChanged? onTransactionalSourceChanged,
      bool hostToasts = false,
      bool providerScope = false,
      bool readOnly = false,
      DocumentMediaContext? documentMedia,
      bool focusFirstField = true,
      MarkdownMode mode = MarkdownMode.writersideMarkdown,
      WysiwygEditorSessionState Function(BusyDocument document)?
      initialSessionFor,
    }) async {
      final document = _parser
          .parse(filePath: filePath ?? '/$id.md', source: source, mode: mode)
          .busyDocument;
      final history = await DocumentHistoryHarness.create(source: source);
      addTearDown(history.dispose);
      final initialSession =
          initialSessionFor?.call(document) ??
          const WysiwygEditorSessionState();
      history.controller.updateDocumentEditorState(
        history.buffer.id,
        history.buffer.editorState.copyWith(wysiwygState: initialSession),
      );
      void traverse(bool redo) {
        final changedHistory = redo
            ? history.controller.redoActiveBuffer()
            : history.controller.undoActiveBuffer();
        if (changedHistory) {
          changed(history.buffer.text);
          onDocumentChanged?.call(
            _parser
                .parse(
                  filePath: document.filePath,
                  source: history.buffer.text,
                  mode: mode,
                )
                .busyDocument,
          );
        }
      }

      final app = MaterialApp(
        localizationsDelegates: busyMarkLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: hostToasts
            ? (context, child) => BusyMarkToastOverlay(child: child!)
            : null,
        home: Scaffold(
          body: DocumentMediaScope(
            media: documentMedia,
            child: DocumentReadOnlyScope(
              readOnly: readOnly,
              child: BusyMarkWysiwygEditor(
                key: ValueKey(id),
                clipboardService: clipboardService ?? RichClipboardService(),
                clipboardInsertionRegistry: registry,
                onClipboardCaptured: onCaptured,
                workspaceRoot: workspaceRoot,
                assetWorkspaceKind: assetWorkspaceKind,
                assetInputService: assetInputService,
                assetIngestionService: assetIngestionService,
                onTransactionalSourceChanged: onTransactionalSourceChanged,
                readEditBase: history.readBase,
                readSessionState: () => history.buffer.editorState.wysiwygState,
                onUndo: () => traverse(false),
                onRedo: () => traverse(true),
                onSessionChanged: (_, value) {
                  history.controller.updateDocumentEditorState(
                    history.buffer.id,
                    history.buffer.editorState.copyWith(wysiwygState: value),
                  );
                },
                initialSessionState: initialSession,
                document: document,
                onDocumentChanged: onDocumentChanged,
                onSourceChanged: (_, value) {
                  history.controller.updateActiveText(value);
                  changed(value);
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(
        providerScope
            ? workspaceTestScope(
                overrides: [
                  webRenderHostProvider.overrideWithValue(_ClipboardMathHost()),
                ],
                child: app,
              )
            : app,
      );
      await tester.pumpAndSettle();
      if (!focusFirstField) return;
      final field = tester.widget<TextField>(find.byType(TextField).first);
      field.focusNode!.requestFocus();
      field.controller!.selection = const TextSelection.collapsed(offset: 0);
      await tester.pump();
    }

    for (final entryPath in ['plain paste', 'text input']) {
      testWidgets(
        'whole-heading $entryPath newline replacement with identical suffix is not a prepend',
        (tester) async {
          const original = '## About the job\n';
          BusyDocument? live;
          var source = original;
          await mount(
            tester,
            'heading-identical-suffix',
            original,
            (value) => source = value,
            onDocumentChanged: (value) => live = value,
          );
          final field = tester.widget<TextField>(
            find.widgetWithText(TextField, 'About the job'),
          );
          field.controller!.selection = const TextSelection(
            baseOffset: 0,
            extentOffset: 13,
          );
          await tester.pump();
          if (entryPath == 'plain paste') {
            systemData = {'text': '\nAbout the job'};
            await key(tester, LogicalKeyboardKey.keyV, shift: true);
          } else {
            tester.testTextInput.updateEditingValue(
              const TextEditingValue(
                text: '\nAbout the job',
                selection: TextSelection.collapsed(offset: 14),
              ),
            );
          }
          await tester.pumpAndSettle();
          expect(
            live!.blocks.map((b) => b.kind),
            everyElement(BusyBlockKind.paragraph),
          );
          expect(source, isNot(contains('##')));
          await key(tester, LogicalKeyboardKey.keyZ);
          await tester.pumpAndSettle();
          expect(source, original);
        },
      );

      for (final end in [0, 5, 13]) {
        testWidgets(
          'heading boundary $entryPath replaces prefix $end without losing structure',
          (tester) async {
            const original = '## About the job {id="job"}\n';
            var source = original;
            BusyDocument? live;
            var publications = 0;
            await mount(tester, 'heading-boundary', original, (value) {
              source = value;
              publications++;
            }, onDocumentChanged: (value) => live = value);
            final field = tester.widget<TextField>(
              find.widgetWithText(TextField, 'About the job'),
            );
            field.controller!.selection = TextSelection(
              baseOffset: 0,
              extentOffset: end,
            );
            await tester.pump();
            if (entryPath == 'plain paste') {
              systemData = {'text': '\n'};
              await key(tester, LogicalKeyboardKey.keyV, shift: true);
            } else {
              tester.testTextInput.updateEditingValue(
                TextEditingValue(
                  text: '\n${'About the job'.substring(end)}',
                  selection: const TextSelection.collapsed(offset: 1),
                ),
              );
            }
            await tester.pumpAndSettle();
            expect(publications, 1);
            expect(live!.blocks.first.kind, BusyBlockKind.paragraph);
            if (end < 13) {
              final heading = live!.blocks.last;
              expect(heading.kind, BusyBlockKind.heading);
              expect(heading.attributes['id'], 'job');
              expect(heading.plainText, 'About the job'.substring(end));
              final target = tester.widget<TextField>(
                find.widgetWithText(TextField, heading.plainText),
              );
              expect(target.focusNode!.hasFocus, isTrue);
              expect(
                target.controller!.selection,
                const TextSelection.collapsed(offset: 0),
              );
              tester.testTextInput.updateEditingValue(
                TextEditingValue(
                  text: 'X${heading.plainText}',
                  selection: const TextSelection.collapsed(offset: 1),
                ),
              );
              await tester.pumpAndSettle();
              expect(source, contains('## X${heading.plainText}'));
              await key(tester, LogicalKeyboardKey.keyZ);
              await tester.pumpAndSettle();
            } else {
              expect(
                live!.blocks.where((b) => b.kind == BusyBlockKind.heading),
                isEmpty,
              );
            }
            final edited = source;
            await key(tester, LogicalKeyboardKey.keyZ);
            await tester.pumpAndSettle();
            expect(source, original);
            await key(tester, LogicalKeyboardKey.keyZ, shift: true);
            await tester.pumpAndSettle();
            expect(source, edited);
            expect(
              live!.blocks.map((b) => b.kind),
              _parser
                  .parse(filePath: '/heading.md', source: edited)
                  .busyDocument
                  .blocks
                  .map((b) => b.kind),
            );
          },
        );
      }
    }

    testWidgets(
      'accepted replacement does not leave stale full-heading selection context',
      (tester) async {
        var source = '## About the job\n';
        BusyDocument? live;
        await mount(
          tester,
          'heading-selection-context',
          source,
          (value) => source = value,
          onDocumentChanged: (value) => live = value,
        );
        final field = tester.widget<TextField>(
          find.widgetWithText(TextField, 'About the job'),
        );
        field.controller!.selection = const TextSelection(
          baseOffset: 0,
          extentOffset: 13,
        );
        await tester.pump();
        tester.testTextInput.updateEditingValue(
          const TextEditingValue(
            text: 'Other the job',
            selection: TextSelection.collapsed(offset: 13),
          ),
        );
        await tester.pumpAndSettle();
        tester.testTextInput.updateEditingValue(
          const TextEditingValue(
            text: 'Other the job\n',
            selection: TextSelection.collapsed(offset: 14),
          ),
        );
        await tester.pumpAndSettle();
        expect(live!.blocks.first.kind, BusyBlockKind.heading);
        expect(live!.blocks.first.plainText, 'Other the job');
        expect(source, startsWith('## Other the job\n'));
      },
    );

    for (final plainText in [false, true]) {
      testWidgets(
        'text-only URL paste then ordinary Enter recognizes a live link (plainText=$plainText)',
        (tester) async {
          const url = 'https://example.com';
          systemData = {'text': url};
          var source = '';
          BusyDocument? live;
          await mount(
            tester,
            'bare-url-$plainText',
            source,
            (value) => source = value,
            onDocumentChanged: (value) => live = value,
          );
          await key(tester, LogicalKeyboardKey.keyV, shift: plainText);
          await tester.pumpAndSettle();
          expect(live!.blocks.single.plainText, url);
          expect(busyInlineStyleRanges(live!.blocks.single.inlines), isEmpty);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pumpAndSettle();
          final link = live!.blocks.first.inlines.single;
          expect(link.kind, BusyInlineKind.link);
          expect(link.plainText, url);
          expect(link.destination, url);
          expect(source, '$url\n\n');
          final fields = tester
              .widgetList<TextField>(find.byType(TextField))
              .where(
                (field) => field.controller is BusyMarkWysiwygTextController,
              )
              .toList();
          expect(fields, hasLength(2));
          expect(fields.last.controller!.text, '');
          expect(fields.last.focusNode!.hasFocus, isTrue);
          expect(
            fields.last.controller!.selection,
            const TextSelection.collapsed(offset: 0),
          );
          final span = fields.first.controller!.buildTextSpan(
            context: tester.element(find.byType(TextField).first),
            withComposing: false,
          );
          expect(
            (span.children!.single as TextSpan).style!.decoration,
            TextDecoration.underline,
          );
          await key(tester, LogicalKeyboardKey.keyZ);
          expect(live!.blocks, hasLength(1));
          expect(live!.blocks.single.plainText, url);
          expect(busyInlineStyleRanges(live!.blocks.single.inlines), isEmpty);
          await key(tester, LogicalKeyboardKey.keyZ, shift: true);
          expect(live!.blocks.first.inlines.single.kind, BusyInlineKind.link);
          expect(source, '$url\n\n');
          final completedField = tester.widget<TextField>(
            find.byType(TextField).first,
          );
          completedField.focusNode!.requestFocus();
          completedField.controller!.selection = const TextSelection.collapsed(
            offset: 8,
          );
          await tester.pump();
          await key(tester, LogicalKeyboardKey.keyK);
          await tester.pumpAndSettle();
          final destination = find.byKey(
            const ValueKey('wysiwyg-link-destination-field'),
          );
          expect(destination, findsOneWidget);
          expect(
            tester
                .widget<EditableText>(
                  find.descendant(
                    of: destination,
                    matching: find.byType(EditableText),
                  ),
                )
                .controller
                .text,
            url,
          );
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
          await key(tester, LogicalKeyboardKey.keyZ);
          await key(tester, LogicalKeyboardKey.keyZ);
          expect(source, '');
          expect(
            tester
                .widget<TextField>(find.byType(TextField).first)
                .controller!
                .text,
            '',
          );
        },
      );
    }

    for (final suffix in ['<', '*<', '*']) {
      testWidgets(
        'text-only URL suffix $suffix survives Enter, source reload and label edit',
        (tester) async {
          const url = 'https://example.com';
          const changed = 'https://other.com';
          final text = '$url$suffix';
          systemData = {'text': text};
          var source = '';
          BusyDocument? live;
          await mount(
            tester,
            'url-boundary-$suffix',
            source,
            (value) => source = value,
            onDocumentChanged: (value) => live = value,
          );
          await key(tester, LogicalKeyboardKey.keyV);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pumpAndSettle();
          expect(live!.blocks.first.plainText, text);
          final next = tester.widget<TextField>(
            find
                .byWidgetPredicate(
                  (w) =>
                      w is TextField &&
                      w.controller is BusyMarkWysiwygTextController,
                )
                .last,
          );
          expect(next.focusNode!.hasFocus, isTrue);
          expect(
            next.controller!.selection,
            const TextSelection.collapsed(offset: 0),
          );
          expect(source, '$text\n\n');
          BusyInlineStyleRange link() => busyInlineStyleRanges(
            live!.blocks.first.inlines,
          ).where((range) => range.kind == BusyInlineKind.link).single;
          expect(
            (link().start, link().end, link().destination),
            (0, url.length, url),
          );
          var first = tester.widget<TextField>(find.byType(TextField).first);
          final spans = first.controller!
              .buildTextSpan(
                context: tester.element(find.byType(TextField).first),
                withComposing: false,
              )
              .children!
              .cast<TextSpan>();
          expect(spans.first.style!.decoration, TextDecoration.underline);
          expect(spans.last.style!.decoration, isNot(TextDecoration.underline));
          if (suffix == '*') {
            first.focusNode!.requestFocus();
            first.controller!.selection = TextSelection(
              baseOffset: 0,
              extentOffset: text.length,
            );
            await tester.pump();
            await key(tester, LogicalKeyboardKey.keyB);
            expect(source, '**[$url]($url)\\***\n\n');
            expect(
              link().attributes.containsKey(busyMarkBareUrlAttribute),
              isFalse,
            );
          }
          final saved = source;
          await tester.enterText(
            find.byType(TextField).first,
            '$changed$suffix',
          );
          await tester.pumpAndSettle();
          final liveDestination = link().destination;
          final liveSource = source;
          expect(liveDestination, suffix == '*' ? url : changed);
          await mount(
            tester,
            'url-boundary-reopened-$suffix',
            saved,
            (value) => source = value,
            onDocumentChanged: (value) => live = value,
          );
          await tester.enterText(
            find.byType(TextField).first,
            '$changed$suffix',
          );
          await tester.pumpAndSettle();
          expect(link().destination, liveDestination);
          expect(source.trim(), liveSource.trim());
          expect(live!.blocks.first.plainText, '$changed$suffix');
        },
      );
    }

    for (final suffix in ['&copy;', '&amp;', '&amp;*<tag>']) {
      testWidgets(
        'text-only URL character-reference suffix survives Enter and reopening: $suffix',
        (tester) async {
          const url = 'https://example.com';
          final text = '$url$suffix';
          systemData = {'text': text};
          var source = '';
          BusyDocument? live;
          await mount(
            tester,
            'url-reference-$suffix',
            source,
            (value) => source = value,
            onDocumentChanged: (value) => live = value,
          );
          await key(tester, LogicalKeyboardKey.keyV);
          expect(live!.blocks.single.plainText, text);
          expect(busyInlineStyleRanges(live!.blocks.single.inlines), isEmpty);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pumpAndSettle();
          void check(BusyDocument document) {
            expect(document.blocks.first.plainText, text);
            final link = busyInlineStyleRanges(
              document.blocks.first.inlines,
            ).single;
            expect(
              (link.kind, link.start, link.end, link.destination),
              (BusyInlineKind.link, 0, url.length, url),
            );
            expect(document.blocks.first.plainText.substring(link.end), suffix);
          }

          check(live!);
          final next = tester.widget<TextField>(
            find
                .byWidgetPredicate(
                  (w) =>
                      w is TextField &&
                      w.controller is BusyMarkWysiwygTextController,
                )
                .last,
          );
          expect(next.focusNode!.hasFocus, isTrue);
          expect(
            next.controller!.selection,
            const TextSelection.collapsed(offset: 0),
          );
          final saved = source;
          check(
            _parser
                .parse(
                  filePath: 'topic.md',
                  source: saved,
                  mode: MarkdownMode.writersideMarkdown,
                )
                .busyDocument,
          );
          await mount(
            tester,
            'url-reference-reopened-$suffix',
            saved,
            (value) => source = value,
            onDocumentChanged: (value) => live = value,
          );
          expect(
            tester
                .widget<TextField>(find.byType(TextField).first)
                .controller!
                .text,
            text,
          );
        },
      );
    }

    for (final nested in [false, true]) {
      testWidgets(
        'formatting only a pasted URL suffix preserves the boundary (nested=$nested)',
        (tester) async {
          const url = 'https://example.com';
          const text = '$url*';
          systemData = {'text': text};
          var source = '';
          BusyDocument? live;
          await mount(
            tester,
            'formatted-url-suffix-$nested',
            source,
            (value) => source = value,
            onDocumentChanged: (value) => live = value,
          );
          await key(tester, LogicalKeyboardKey.keyV);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pumpAndSettle();
          final first = tester.widget<TextField>(find.byType(TextField).first);
          first.focusNode!.requestFocus();
          first.controller!.selection = const TextSelection(
            baseOffset: url.length,
            extentOffset: text.length,
          );
          await tester.pump();
          await key(tester, LogicalKeyboardKey.keyB);
          if (nested) await key(tester, LogicalKeyboardKey.keyI);
          await tester.pumpAndSettle();

          void check(BusyDocument document) {
            final block = document.blocks.first;
            expect(block.plainText, text);
            final ranges = busyInlineStyleRanges(block.inlines);
            final link = ranges
                .where((range) => range.kind == BusyInlineKind.link)
                .single;
            expect(
              (link.start, link.end, link.destination),
              (0, url.length, url),
            );
            final bold = ranges
                .where((range) => range.kind == BusyInlineKind.strong)
                .single;
            expect((bold.start, bold.end), (url.length, text.length));
            final italic = ranges.where(
              (range) => range.kind == BusyInlineKind.emphasis,
            );
            if (nested) {
              expect(
                (italic.single.start, italic.single.end),
                (url.length, text.length),
              );
            } else {
              expect(italic, isEmpty);
            }
          }

          check(live!);
          final saved = source;
          final reparsed = _parser
              .parse(
                filePath: 'formatted.md',
                source: saved,
                mode: MarkdownMode.writersideMarkdown,
              )
              .busyDocument;
          check(reparsed);
          final liveLink = busyInlineStyleRanges(
            live!.blocks.first.inlines,
          ).where((range) => range.kind == BusyInlineKind.link).single;
          expect(
            liveLink.attributes.containsKey(busyMarkBareUrlAttribute),
            isFalse,
          );
          expect(
            saved,
            nested ? '[$url]($url)***\\****\n\n' : '[$url]($url)**\\***\n\n',
          );
          await tester.enterText(
            find.byType(TextField).first,
            'https://other.com*',
          );
          await tester.pumpAndSettle();
          final liveDestination =
              busyInlineStyleRanges(live!.blocks.first.inlines)
                  .where((range) => range.kind == BusyInlineKind.link)
                  .single
                  .destination;
          expect(liveDestination, url);
          await mount(
            tester,
            'formatted-url-suffix-reopened-$nested',
            saved,
            (value) => source = value,
            onDocumentChanged: (value) => live = value,
          );
          await tester.enterText(
            find.byType(TextField).first,
            'https://other.com*',
          );
          await tester.pumpAndSettle();
          expect(
            busyInlineStyleRanges(live!.blocks.first.inlines)
                .where((range) => range.kind == BusyInlineKind.link)
                .single
                .destination,
            liveDestination,
          );
        },
      );
    }

    testWidgets(
      'pasted URL retains live link coverage through split, Backspace and suffix formatting',
      (tester) async {
        const url = 'https://example.com/path';
        const prefix = 'https://example.com';
        systemData = {'text': url};
        var source = '';
        BusyDocument? live;
        await mount(
          tester,
          'url-rejoin-format',
          source,
          (value) => source = value,
          onDocumentChanged: (value) => live = value,
        );
        await key(tester, LogicalKeyboardKey.keyV);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        var first = tester.widget<TextField>(find.byType(TextField).first);
        first.focusNode!.requestFocus();
        first.controller!.selection = const TextSelection.collapsed(
          offset: prefix.length,
        );
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(live!.blocks.first.inlines.single.destination, prefix);
        expect(live!.blocks[1].plainText, '/path');
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.pumpAndSettle();
        expect(live!.blocks.first.inlines.single.destination, url);
        expect(source, '$url\n\n');
        first = tester.widget<TextField>(find.byType(TextField).first);
        expect(
          first.controller!.selection,
          const TextSelection.collapsed(offset: prefix.length),
        );
        expect(first.focusNode!.hasFocus, isTrue);
        first.controller!.selection = const TextSelection(
          baseOffset: prefix.length,
          extentOffset: url.length,
        );
        await tester.pump();
        await key(tester, LogicalKeyboardKey.keyB);
        void checkFormatted() {
          final block = live!.blocks.first;
          expect(block.inlines.single.kind, BusyInlineKind.link);
          expect(block.inlines.single.plainText, url);
          expect(block.inlines.single.destination, url);
          final bold = busyInlineStyleRanges(
            block.inlines,
          ).where((range) => range.kind == BusyInlineKind.strong).single;
          expect((bold.start, bold.end), (prefix.length, url.length));
          expect(source, '[https://example.co&#109;**/path**]($url)\n\n');
        }

        checkFormatted();
        final formattedField = tester.widget<TextField>(
          find.byType(TextField).first,
        );
        final spans = formattedField.controller!
            .buildTextSpan(
              context: tester.element(find.byType(TextField).first),
              withComposing: false,
            )
            .children!
            .cast<TextSpan>();
        expect(
          spans.every(
            (span) => span.style!.decoration == TextDecoration.underline,
          ),
          isTrue,
        );
        expect(spans.last.style!.fontWeight, FontWeight.w700);
        await key(tester, LogicalKeyboardKey.keyZ);
        expect(source, '$url\n\n');
        expect(live!.blocks.first.inlines.single.destination, url);
        await key(tester, LogicalKeyboardKey.keyZ, shift: true);
        checkFormatted();
      },
    );

    Future<void> copyAll(WidgetTester tester, {String source = _source}) async {
      await mount(tester, 'origin', source, (_) {});
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyC);
    }

    testWidgets('fresh Editor restores system clipboard formatting and undo', (
      tester,
    ) async {
      await copyAll(tester);
      expect(systemData.keys, containsAll(['text', 'html', 'token']));
      expect(systemData, isNot(contains('fragment')));
      expect(systemData['text'], contains('[ ] First task'));
      var result = '';
      await mount(tester, 'destination', 'Target\n', (value) => result = value);
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyV);
      expect(result, contains('# Issues'));
      expect(result, contains('**When**'));
      expect(result, contains('- [x] Second task'));
      await key(tester, LogicalKeyboardKey.keyZ);
      expect(result, 'Target\n');
      await key(tester, LogicalKeyboardKey.keyZ, shift: true);
      expect(result, contains('**When**'));
    });

    testWidgets('Editor pastes a web layout table as a complete document', (
      tester,
    ) async {
      systemData = {
        'html': File(
          'test/fixtures/clipboard/layout_table_job.html',
        ).readAsStringSync(),
        'text': 'Plain job description',
      };
      var result = 'Target\n';
      await mount(tester, 'layout-table', result, (value) => result = value);
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyV);
      await tester.pumpAndSettle();
      final document = _parser
          .parse(filePath: '/pasted.md', source: result)
          .busyDocument;
      expect(document.blocks.first.kind, BusyBlockKind.heading);
      expect(
        html
            .parseFragment(result)
            .querySelectorAll('table td')
            .map((e) => e.text),
        [
          'Reference',
          'Example-42',
          'Location',
          'Example City',
          'Schedule',
          'Full time',
        ],
      );
      expect(
        document.blocks.where(
          (block) => block.kind == BusyBlockKind.unorderedListItem,
        ),
        hasLength(3),
      );
      expect(
        document.blocks.last.plainText,
        'Send questions to\u00a0team@example.test.',
      );
      expect(result, contains('Closing invitation with [application details]'));
      await key(tester, LogicalKeyboardKey.keyZ);
      expect(result, 'Target\n');
      await key(tester, LogicalKeyboardKey.keyV, shift: true);
      expect(result.trim(), 'Plain job description');
    });

    testWidgets(
      'complete heading list and code blocks retain structure at every paragraph position',
      (tester) async {
        final registry = BusyMarkClipboardInsertionRegistry();
        addTearDown(registry.dispose);
        final cases = <({String source, BusyBlockKind kind, String text})>[
          (
            source: '## Heading\n',
            kind: BusyBlockKind.heading,
            text: 'Heading',
          ),
          (
            source: '- Item\n',
            kind: BusyBlockKind.unorderedListItem,
            text: 'Item',
          ),
          (
            source: '```text\ncode\n```\n',
            kind: BusyBlockKind.codeBlock,
            text: 'code',
          ),
        ];
        for (final blockCase in cases) {
          final fragment = _fragment(blockCase.source);
          for (final position in [0, 4, 9]) {
            var result = 'leftright\n';
            await mount(
              tester,
              '${blockCase.kind.name}-$position',
              result,
              (value) => result = value,
              registry: registry,
            );
            final field = tester.widget<TextField>(
              find.byType(TextField).first,
            );
            field.controller!.selection = TextSelection.collapsed(
              offset: position,
            );

            expect(
              await registry.paste(
                BusyMarkClipboardPayload(
                  id: '${blockCase.kind.name}-$position',
                  acquiredAt: DateTime.utc(2026),
                  kind: BusyMarkClipboardContentKind.richText,
                  text: blockCase.text,
                  richFragment: fragment.encode(),
                ),
              ),
              ClipboardPasteResult.inserted,
            );
            await tester.pump();

            final parsed = _parser
                .parse(
                  filePath: '/destination.md',
                  source: result,
                  mode: MarkdownMode.writersideMarkdown,
                  validateLocalReferences: false,
                )
                .busyDocument;
            expect(
              parsed.blocks
                  .expand(
                    (block) =>
                        block.attributes['busymark-list-form'] == 'markdown'
                        ? block.children
                        : [block],
                  )
                  .where((block) => block.kind == blockCase.kind),
              hasLength(1),
              reason:
                  '${blockCase.kind.name} was flattened at paragraph offset $position: $result',
            );
            expect(
              parsed.blocks
                  .expand(
                    (block) =>
                        block.attributes['busymark-list-form'] == 'markdown'
                        ? block.children
                        : [block],
                  )
                  .singleWhere((block) => block.kind == blockCase.kind)
                  .plainText,
              blockCase.text,
            );
            expect(
              parsed.blocks
                  .where((block) => block.kind == BusyBlockKind.paragraph)
                  .map((block) => block.plainText)
                  .join(),
              'leftright',
            );
          }
        }
      },
    );

    testWidgets(
      'complete blocks in list items preserve descendants and undo tree',
      (tester) async {
        final registry = BusyMarkClipboardInsertionRegistry();
        addTearDown(registry.dispose);
        const original = '- Parent\n  - Child\n';
        for (final insertedSource in [
          '## Heading\n',
          '- Inserted\n',
          '```text\ncode\n```\n',
        ]) {
          final fragment = _fragment(insertedSource);
          for (final offset in [0, 3, 6]) {
            var result = original;
            await mount(
              tester,
              'nested-${insertedSource.hashCode}-$offset',
              result,
              (value) => result = value,
              registry: registry,
            );
            final field = tester.widget<TextField>(
              find.byType(TextField).first,
            );
            field.focusNode!.requestFocus();
            field.controller!.selection = TextSelection.collapsed(
              offset: offset,
            );

            expect(
              await registry.paste(
                BusyMarkClipboardPayload(
                  id: 'nested-${insertedSource.hashCode}-$offset',
                  acquiredAt: DateTime.utc(2026),
                  kind: BusyMarkClipboardContentKind.richText,
                  text: insertedSource,
                  richFragment: fragment.encode(),
                ),
              ),
              ClipboardPasteResult.inserted,
            );
            await tester.pump();

            final parsed = _parser
                .parse(
                  filePath: '/destination.md',
                  source: result,
                  validateLocalReferences: false,
                )
                .busyDocument;
            expect(parsed.blocks, hasLength(1), reason: result);
            final root = parsed.blocks.single;
            expect(root.kind, BusyBlockKind.unorderedListItem);
            expect(
              root.children.where((block) => block.plainText == 'Child'),
              hasLength(1),
              reason: result,
            );
            await key(tester, LogicalKeyboardKey.keyZ);
            expect(result, original);
          }
        }
      },
    );

    testWidgets(
      'single rich paragraph field replacement preserves every list subtree',
      (tester) async {
        final registry = BusyMarkClipboardInsertionRegistry();
        addTearDown(registry.dispose);
        final fragment = _fragment('**X**\n');
        for (final (index, source) in <String>[
          '- Parent\n  - Child\n    - Grand\n',
          '1. Parent\n   1. Child\n      1. Grand\n',
          '- [ ] Parent\n  - [x] Child\n    - Grand\n',
        ].indexed) {
          var result = source;
          await mount(
            tester,
            'single-nested-$index',
            result,
            (value) => result = value,
            registry: registry,
          );
          final parent = tester.widget<TextField>(find.byType(TextField).first);
          parent.controller!.selection = const TextSelection(
            baseOffset: 0,
            extentOffset: 6,
          );

          expect(
            await registry.paste(
              BusyMarkClipboardPayload(
                id: 'single-nested-payload-$index',
                acquiredAt: DateTime.utc(2026),
                kind: BusyMarkClipboardContentKind.richText,
                text: 'X',
                richFragment: fragment.encode(),
              ),
            ),
            ClipboardPasteResult.inserted,
          );
          await tester.pumpAndSettle();

          void expectTree() {
            final root = _parser
                .parse(filePath: '/nested.md', source: result)
                .busyDocument
                .blocks
                .single;
            expect(root.plainText, 'X', reason: result);
            expect(root.children.single.plainText, 'Child', reason: result);
            expect(
              root.children.single.children.single.plainText,
              'Grand',
              reason: result,
            );
          }

          expectTree();
          await key(tester, LogicalKeyboardKey.keyZ);
          expect(result, source);
          await key(tester, LogicalKeyboardKey.keyZ, shift: true);
          expectTree();
        }
      },
    );

    testWidgets('attributed external inlines survive typing, Cut and Undo', (
      tester,
    ) async {
      const original = 'Before after.\n';
      systemData = {
        'html':
            '<span lang="fr" title="Translation">'
            '<abbr title="United Nations">ONU</abbr> '
            '<a href="guide.md?view=full#start" rel="next" target="_blank" '
            'aria-label="Read the guide"><em title="Label">guide</em></a>'
            '</span> ',
        'text': 'ONU guide ',
      };
      var result = original;
      final path = Directory.systemTemp.createTempSync('busymark-inline-edit-');
      addTearDown(() => path.delete(recursive: true));
      final file = File(p.join(path.path, 'page.md'))
        ..writeAsStringSync(original);
      await mount(
        tester,
        'attributed-external-inline',
        original,
        (value) => result = value,
        filePath: file.path,
        mode: MarkdownMode.gfm,
      );
      TextEditingController field() =>
          tester.widget<TextField>(find.byType(TextField)).controller!;
      field().selection = const TextSelection.collapsed(offset: 7);
      await key(tester, LogicalKeyboardKey.keyV);
      await tester.pumpAndSettle();
      expect(field().text, 'Before ONU guide after.');
      expect(field().selection, const TextSelection.collapsed(offset: 17));
      expect(
        _parser
            .parse(filePath: file.path, source: result)
            .busyDocument
            .blocks
            .single
            .kind,
        BusyBlockKind.paragraph,
      );

      Future<void> replace(int start, int end, String value) async {
        final f = field();
        f.selection = TextSelection(baseOffset: start, extentOffset: end);
        await tester.pump();
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: f.text.replaceRange(start, end, value),
            selection: TextSelection.collapsed(offset: start + value.length),
          ),
        );
        await tester.pump();
      }

      await replace(17, 17, '!');
      await replace(8, 10, 'x');
      await replace(11, 13, 'X');
      expect(field().text, 'Before Ox gXde !after.');
      final edited = result;
      final markup = html.parseFragment(edited);
      expect(
        markup.querySelector('span[lang="fr"]')?.attributes['title'],
        'Translation',
      );
      expect(markup.querySelector('abbr[title="United Nations"]')?.text, 'Ox');
      final link = markup.querySelector('a')!;
      expect(link.attributes, containsPair('href', 'guide.md?view=full#start'));
      expect(link.attributes, containsPair('rel', 'next'));
      expect(link.attributes, containsPair('target', '_blank'));
      expect(link.attributes, containsPair('aria-label', 'Read the guide'));
      expect(link.querySelector('em[title="Label"]')?.text, 'gXde');

      field().selection = const TextSelection(baseOffset: 13, extentOffset: 11);
      await key(tester, LogicalKeyboardKey.keyC);
      expect(systemData['text'], 'Xd');
      final copied = html.parseFragment(systemData['html'] as String);
      expect(
        copied.querySelector('span[lang="fr"] em[title="Label"]')?.text,
        'Xd',
      );
      expect(
        copied.querySelector('a')?.attributes['aria-label'],
        'Read the guide',
      );
      await key(tester, LogicalKeyboardKey.keyX);
      expect(field().text, 'Before Ox ge !after.');
      await key(tester, LogicalKeyboardKey.keyZ);
      expect(result, edited);
      await tester.runAsync(() async {
        final writer = await DocumentHistoryHarness.create(path: file.path);
        try {
          writer.controller.updateActiveText(result);
          expect(await writer.controller.saveActive(), isTrue);
        } finally {
          writer.dispose();
        }
        final reopened = await DocumentHistoryHarness.create(path: file.path);
        try {
          expect(reopened.buffer.text, edited);
        } finally {
          reopened.dispose();
        }
      });
    });

    testWidgets(
      'RTL Editor paste retains the code scope and authored offsets',
      (tester) async {
        const original = 'שלום סוף\n';
        var result = original;
        systemData = {'html': '<code dir="ltr">ab-12</code>', 'text': 'ab-12'};
        await mount(
          tester,
          'rtl-clipboard',
          original,
          (value) => result = value,
          mode: MarkdownMode.gfm,
        );
        final field = find.byType(TextField);
        tester.widget<TextField>(field).controller!.selection =
            const TextSelection.collapsed(offset: 5);
        await key(tester, LogicalKeyboardKey.keyV);
        await tester.pumpAndSettle();
        final editor = tester.widget<TextField>(field).controller!;
        expect(editor.text, 'שלום \u2066ab-12\u2069סוף');
        expect(editor.selection, const TextSelection.collapsed(offset: 12));
        expect(result, contains('שלום <code dir="ltr">ab-12</code>סוף'));
        final render = tester
            .state<EditableTextState>(find.byType(EditableText))
            .renderEditable;
        final first = render.getLocalRectForCaret(
          const TextPosition(offset: 6),
        );
        final last = render.getLocalRectForCaret(
          const TextPosition(offset: 10),
        );
        expect(first.left, lessThan(last.left));
        tester.testTextInput.updateEditingValue(
          const TextEditingValue(
            text: 'שלום \u2066ab-12\u2069!סוף',
            selection: TextSelection.collapsed(offset: 13),
          ),
        );
        await tester.pumpAndSettle();
        expect(result, contains('שלום <code dir="ltr">ab-12</code>!סוף'));
        expect(result, isNot(contains(RegExp(r'[\u2066-\u2069]'))));
        await key(tester, LogicalKeyboardKey.keyA);
        await key(tester, LogicalKeyboardKey.keyC);
        expect(systemData['text'], 'שלום ab-12!סוף');
        expect(
          html
              .parseFragment(systemData['html'] as String)
              .querySelector('code[dir="ltr"]')
              ?.text,
          'ab-12',
        );
      },
    );

    testWidgets(
      'an implicit bdi changes direction after a script-changing edit',
      (tester) async {
        var source = 'Target\n';
        systemData = {
          'html': '<p>A <bdi>Latin</bdi> B</p>',
          'text': 'A Latin B',
        };
        await mount(
          tester,
          'automatic-direction',
          source,
          (value) => source = value,
          mode: MarkdownMode.gfm,
        );
        await key(tester, LogicalKeyboardKey.keyA);
        await key(tester, LogicalKeyboardKey.keyV);
        await tester.pumpAndSettle();
        final field = tester
            .widget<TextField>(find.byType(TextField))
            .controller!;
        expect(field.text, 'A \u2068Latin\u2069 B');
        field.selection = const TextSelection(baseOffset: 3, extentOffset: 8);
        await tester.pump();
        tester.testTextInput.updateEditingValue(
          const TextEditingValue(
            text: 'A \u2068שלום\u2069 B',
            selection: TextSelection.collapsed(offset: 7),
          ),
        );
        await tester.pumpAndSettle();
        expect(source.trimRight(), 'A <bdi>שלום</bdi> B');
        final render = tester
            .state<EditableTextState>(find.byType(EditableText))
            .renderEditable;
        double left(int i) => render
            .getBoxesForSelection(
              TextSelection(baseOffset: i, extentOffset: i + 1),
            )
            .single
            .left;
        expect(left(3), greaterThan(left(6)));
        await key(tester, LogicalKeyboardKey.keyA);
        await key(tester, LogicalKeyboardKey.keyC);
        expect(systemData['text'], 'A שלום B');
        expect(
          html
              .parseFragment(systemData['html'] as String)
              .querySelector('bdi')
              ?.attributes,
          isNot(contains('dir')),
        );
      },
    );

    testWidgets('external History binds referenced IDs anew for each paste', (
      tester,
    ) async {
      const original =
          'Existing <span id="note">Original</span>.\n\nOne\n\nTwo\n';
      const incoming =
          '<p><span id="note">Target</span> <q cite="#note">Quote</q> '
          '<a href="#note" aria-describedby="note">Back</a></p>';
      final registry = BusyMarkClipboardInsertionRegistry();
      addTearDown(registry.dispose);
      final payload = BusyMarkClipboardPayload(
        id: 'external-reference-history',
        acquiredAt: DateTime.utc(2026),
        kind: BusyMarkClipboardContentKind.richText,
        html: incoming,
        text: 'Target Quote Back',
        external: true,
      );
      var result = original;
      await mount(
        tester,
        'history-references',
        original,
        (value) => result = value,
        registry: registry,
        mode: MarkdownMode.gfm,
      );
      for (final name in ['One', 'Two']) {
        final field = find.byWidgetPredicate(
          (widget) => widget is TextField && widget.controller?.text == name,
        );
        await tester.tap(field);
        final f = tester.widget<TextField>(field);
        f.controller!.selection = TextSelection(
          baseOffset: 0,
          extentOffset: name.length,
        );
        await tester.pump();
        expect(registry.canPaste(payload), isTrue);
        expect(registry.canPaste(payload), isTrue);
        expect(await registry.paste(payload), ClipboardPasteResult.inserted);
        await tester.pumpAndSettle();
        expect(
          _parser
              .parse(filePath: '/page.md', source: result)
              .busyDocument
              .blocks
              .first
              .plainText,
          'Existing Original.',
          reason: result,
        );
      }
      final output = html.parseFragment(result);
      expect(payload.html, incoming);
      expect(output.querySelectorAll('[id]').map((e) => e.id), [
        'note',
        'note-2',
        'note-3',
      ], reason: result);
      expect(output.querySelectorAll('q').map((e) => e.attributes['cite']), [
        '#note-2',
        '#note-3',
      ]);
      expect(output.querySelectorAll('a').map((e) => e.attributes['href']), [
        '#note-2',
        '#note-3',
      ]);
      expect(
        output
            .querySelectorAll('a')
            .map((e) => e.attributes['aria-describedby']),
        ['note-2', 'note-3'],
      );
      await key(tester, LogicalKeyboardKey.keyZ);
      expect(result, contains('Two'));
      expect(result, isNot(contains('note-3')));
      expect(result, contains('note-2'));
    });

    testWidgets(
      'history rich paste keeps the committed caret and typing position',
      (tester) async {
        final registry = BusyMarkClipboardInsertionRegistry();
        addTearDown(registry.dispose);
        var result = 'leftright\n';
        await mount(
          tester,
          'history-rich-caret',
          result,
          (value) => result = value,
          registry: registry,
        );
        var field = tester.widget<TextField>(find.byType(TextField).first);
        field.focusNode!.requestFocus();
        field.controller!.selection = const TextSelection.collapsed(offset: 4);

        final fragment = _fragment('**X**\n');
        expect(
          await registry.paste(
            BusyMarkClipboardPayload(
              id: 'history-rich-caret-payload',
              acquiredAt: DateTime.utc(2026),
              kind: BusyMarkClipboardContentKind.richText,
              text: 'X',
              richFragment: fragment.encode(),
            ),
          ),
          ClipboardPasteResult.inserted,
        );
        await tester.pumpAndSettle();

        field = tester
            .widgetList<TextField>(find.byType(TextField))
            .singleWhere(
              (candidate) => candidate.controller?.text == 'leftXright',
            );
        expect(field.focusNode!.hasFocus, isTrue);
        expect(
          field.controller!.selection,
          const TextSelection.collapsed(offset: 5),
        );
        tester.testTextInput.updateEditingValue(
          const TextEditingValue(
            text: 'leftXYright',
            selection: TextSelection.collapsed(offset: 6),
          ),
        );
        await tester.pump();
        expect(field.controller!.text, 'leftXYright');
        expect(
          _parser
              .parse(filePath: '/result.md', source: result)
              .busyDocument
              .blocks
              .single
              .plainText,
          'leftXYright',
        );
      },
    );

    for (final table in [false, true]) {
      testWidgets(
        'partial math source Copy and Cut use field offsets (table=$table)',
        (tester) async {
          const fieldSource = r'A $x$ Z';
          final original = table
              ? '| Value |\n| --- |\n| $fieldSource |\n'
              : '$fieldSource\n';
          var result = original;
          final capture = <BusyMarkClipboardCapture>[];
          await mount(
            tester,
            'math-source-selection',
            original,
            (source) => result = source,
            providerScope: true,
            focusFirstField: false,
            onCaptured: capture.add,
            mode: MarkdownMode.gfm,
          );
          Future<TextEditingController> openSource() async {
            final rendered = find.byWidgetPredicate(
              (widget) =>
                  widget.key is ValueKey<String> &&
                  (widget.key! as ValueKey<String>).value.startsWith(
                    'wysiwyg-rendered-math-',
                  ),
            );
            if (rendered.evaluate().isNotEmpty) await tester.tap(rendered);
            await tester.pumpAndSettle();
            final field = tester.widget<TextField>(
              find.widgetWithText(TextField, fieldSource),
            );
            expect(field.focusNode!.hasFocus, isTrue);
            return field.controller!;
          }

          for (final (start, end) in [
            (3, 4),
            (2, 3),
            (4, 5),
            (0, 2),
            (5, 7),
            (1, 4),
            (3, 6),
          ]) {
            final controller = await openSource();
            controller.selection = TextSelection(
              baseOffset: end,
              extentOffset: start,
            );
            final selected = fieldSource.substring(start, end);
            await key(tester, LogicalKeyboardKey.keyC);
            expect(systemData['text'], selected, reason: 'Copy [$start, $end)');
            expect(capture.last.sourceText, selected);
            await key(tester, LogicalKeyboardKey.keyC, shift: true);
            expect(
              systemData['text'],
              selected,
              reason: 'Copy as plain text [$start, $end)',
            );
            expect(capture.last.sourceText, selected);
            if (start == 3 && end == 4) {
              final before = capture.length;
              failWrite = true;
              await key(tester, LogicalKeyboardKey.keyX);
              failWrite = false;
              expect(result, original);
              expect(capture, hasLength(before));
              expect(controller.text, fieldSource);

              writeGate = Completer<void>();
              await key(tester, LogicalKeyboardKey.keyX);
              final selection = controller.selection;
              controller.selection = const TextSelection.collapsed(offset: 0);
              writeGate!.complete();
              writeGate = null;
              await tester.pumpAndSettle();
              expect(systemData['text'], selected);
              expect(result, original);
              expect(controller.text, fieldSource);
              controller.selection = selection;
            }
            await key(tester, LogicalKeyboardKey.keyX);
            expect(systemData['text'], selected, reason: 'Cut [$start, $end)');
            final saved = _parser
                .parse(
                  filePath: '/math.md',
                  source: result,
                  mode: MarkdownMode.gfm,
                )
                .busyDocument
                .blocks
                .single;
            final edited = table ? saved.children.last.children.single : saved;
            final expected = fieldSource.replaceRange(start, end, '');
            expect(
              busyMarkWysiwygEditableText(edited),
              expected,
              reason: result,
            );
            await key(tester, LogicalKeyboardKey.keyZ);
            expect(result, original);
          }
        },
      );
    }

    test(
      'direction projection tracks controls through disjoint input edits',
      () {
        const original = 'A<br><bdo dir="rtl">BC</bdo> \u2067D\u2069';
        final document = _parser
            .parse(
              filePath: '/direction.md',
              source: original,
              mode: MarkdownMode.gfm,
            )
            .busyDocument;
        final block = document.blocks.single;
        final controller = BusyMarkWysiwygTextController(
          text: block.plainText,
          ranges: const [],
        )..updateFromBlock(block);
        addTearDown(controller.dispose);
        final editable = controller.editableController;
        final before = editable.text;
        expect(before, 'A\n\u2067\u202eBC\u202c\u2069 \u2067D\u2069');
        editable.selection = TextSelection.collapsed(offset: before.length);
        final after = '${before.replaceFirst('\n', '')}E';
        editable.value = TextEditingValue(
          text: after,
          selection: TextSelection.collapsed(offset: after.length),
        );
        expect(controller.text, 'ABC \u2067D\u2069E');
        expect(controller.selection.extentOffset, controller.text.length);
      },
    );

    testWidgets(
      'typing beside a directional table break preserves authored inlines',
      (tester) async {
        const source =
            '| Value |\n| --- |\n| A<br><bdo dir="rtl">BC</bdo> D |\n';
        final root = Directory.systemTemp.createTempSync(
          'busymark-clipboard-directed-break-',
        );
        addTearDown(() => root.delete(recursive: true));
        final file = File('${root.path}/table.md')..writeAsStringSync(source);
        final savedClips = <BusyMarkClipboardCapture>[];
        var result = source;
        await mount(
          tester,
          'directed-break',
          source,
          (value) => result = value,
          filePath: file.path,
          focusFirstField: false,
          onCaptured: savedClips.add,
          mode: MarkdownMode.gfm,
        );
        final field = find.byWidgetPredicate(
          (widget) =>
              widget is TextField &&
              (widget.controller?.text.contains('BC') ?? false),
        );
        await tester.tap(field);
        final editable = tester.widget<TextField>(field).controller!;
        expect(editable.text, contains('\n\u2067\u202eBC'));
        editable.selection = TextSelection.collapsed(
          offset: editable.text.length,
        );
        await tester.pump();
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: '${editable.text}E',
            selection: TextSelection.collapsed(
              offset: editable.text.length + 1,
            ),
          ),
        );
        await tester.pumpAndSettle();

        void checkCell(String markdown, String expected) {
          final cell = _parser
              .parse(
                filePath: file.path,
                source: markdown,
                mode: MarkdownMode.gfm,
              )
              .busyDocument
              .blocks
              .single
              .children
              .last
              .children
              .single;
          expect(cell.plainText, 'A\nBC $expected', reason: markdown);
          expect(
            cell.inlines.where(
              (inline) => inline.kind == BusyInlineKind.hardBreak,
            ),
            hasLength(1),
          );
          final direction = cell.inlines.singleWhere(
            (inline) => inline.attributes['htmlTag'] == 'bdo',
          );
          expect(
            (direction.attributes['dir'], direction.plainText),
            ('rtl', 'BC'),
          );
          expect(markdown, contains('<br><bdo dir="rtl">BC</bdo> $expected'));
          expect(
            markdown,
            isNot(contains(RegExp(r'[\u202c-\u202e\u2066-\u2069]'))),
          );
        }

        checkCell(result, 'DE');
        expect(
          editable.selection,
          TextSelection.collapsed(offset: editable.text.length),
        );
        await key(tester, LogicalKeyboardKey.keyA);
        await key(tester, LogicalKeyboardKey.keyC);
        expect(systemData['text'], 'A\nBC DE');
        final copied = savedClips.single;
        expect(copied.sourceText, 'A  \n<bdo dir="rtl">BC</bdo> DE\n');
        expect(
          copied.sourceText,
          isNot(contains(RegExp(r'[\u202c-\u202e\u2066-\u2069]'))),
        );
        final external = html.parseFragment(copied.html!);
        expect(external.querySelectorAll('br'), hasLength(1));
        expect(external.querySelector('bdo[dir="rtl"]')?.text, 'BC');
        expect(external.text, 'ABC DE');
        expect(
          copied.html,
          isNot(contains(RegExp(r'[\u202c-\u202e\u2066-\u2069]'))),
        );

        final reopened = await tester.runAsync(() async {
          final writer = await DocumentHistoryHarness.create(path: file.path);
          try {
            writer.controller.updateActiveText(result);
            expect(await writer.controller.saveActive(), isTrue);
          } finally {
            writer.dispose();
          }
          final reader = await DocumentHistoryHarness.create(path: file.path);
          try {
            return reader.buffer.text;
          } finally {
            reader.dispose();
          }
        });
        checkCell(reopened!, 'DE');
        await key(tester, LogicalKeyboardKey.keyZ);
        expect(result, source);
        checkCell(result, 'D');
      },
    );

    testWidgets(
      'A01 cross-block formula selection copies and cuts authored text',
      (tester) async {
        const field = r'A $x$ Z';
        const original = '$field\n\nAfter\n';
        var result = original;
        await mount(
          tester,
          'cross-math',
          original,
          (value) => result = value,
          providerScope: true,
          focusFirstField: false,
          mode: MarkdownMode.gfm,
        );
        await tester.tap(
          find.byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                (w.key as ValueKey<String>).value.startsWith(
                  'wysiwyg-rendered-math-',
                ),
          ),
        );
        await tester.pumpAndSettle();
        final mathField = tester.widget<TextField>(
          find.widgetWithText(TextField, field),
        );
        final next = tester.widget<TextField>(
          find.widgetWithText(TextField, 'After'),
        );
        mathField.controller!.selection = TextSelection.collapsed(
          offset: field.indexOf('Z'),
        );
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
        expect(mathField.controller!.selection.textInside(field), 'Z');
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
        expect(next.focusNode!.hasFocus, isTrue);
        expect(next.controller!.selection.extentOffset, 0);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.pump();
        expect(next.controller!.selection.extentOffset, 1);
        await key(tester, LogicalKeyboardKey.keyC);
        expect(systemData['text'], 'Z\n\nA');
        failWrite = true;
        await key(tester, LogicalKeyboardKey.keyX);
        failWrite = false;
        expect(result, original);
        await key(tester, LogicalKeyboardKey.keyX);
        expect(systemData['text'], 'Z\n\nA');
        expect(result, 'A \$x\$ fter\n');
        await key(tester, LogicalKeyboardKey.keyZ);
        expect(result, original);
      },
    );

    for (final (rich, reverse) in [
      (false, false),
      (true, false),
      (false, true),
      (true, true),
    ]) {
      testWidgets(
        'cross-block formula selection with ${rich ? 'rich' : 'plain'} replacement reverse=$reverse',
        (tester) async {
          const field = r'A $x$ Z';
          const original = '$field\n\nAfter\n';
          var result = original;
          await mount(
            tester,
            'cross-math-replacement',
            original,
            (value) => result = value,
            providerScope: true,
            focusFirstField: false,
            mode: MarkdownMode.gfm,
          );
          final nextField = find.widgetWithText(TextField, 'After');
          if (reverse) {
            await tester.showKeyboard(nextField);
          } else {
            await tester.tap(
              find.byWidgetPredicate(
                (w) =>
                    w.key is ValueKey<String> &&
                    (w.key as ValueKey<String>).value.startsWith(
                      'wysiwyg-rendered-math-',
                    ),
              ),
            );
          }
          await tester.pumpAndSettle();
          final mathFieldFinder = find.widgetWithText(TextField, field);
          final from = tester.widget<TextField>(
            reverse ? nextField : mathFieldFinder,
          );
          from.controller!.selection = TextSelection.collapsed(
            offset: reverse ? 1 : field.indexOf('Z'),
          );
          final arrow = reverse
              ? LogicalKeyboardKey.arrowLeft
              : LogicalKeyboardKey.arrowRight;
          await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          await tester.sendKeyEvent(arrow);
          await tester.pump();
          expect(
            from.controller!.selection.textInside(from.controller!.text),
            reverse ? 'A' : 'Z',
          );
          await tester.sendKeyEvent(arrow);
          await tester.pumpAndSettle();
          final to = tester.widget<TextField>(
            reverse ? mathFieldFinder : nextField,
          );
          expect(to.focusNode!.hasFocus, isTrue);
          expect(
            to.controller!.selection.extentOffset,
            reverse ? field.length : 0,
          );
          await tester.sendKeyEvent(arrow);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
          await tester.pump();
          expect(
            to.controller!.selection.extentOffset,
            reverse ? field.indexOf('Z') : 1,
          );
          await key(tester, LogicalKeyboardKey.keyC);
          expect(systemData['text'], 'Z\n\nA');

          systemData = {'text': 'X', if (rich) 'html': '<strong>X</strong>'};
          await key(tester, LogicalKeyboardKey.keyV, shift: !rich);

          final expected = rich ? r'A $x$ **X**fter' : r'A $x$ Xfter';
          expect(result, '$expected\n');
          final replacement = tester.widget<TextField>(
            find.widgetWithText(TextField, expected),
          );
          expect(replacement.focusNode!.hasFocus, isTrue);
          expect(
            replacement.controller!.selection,
            TextSelection.collapsed(offset: expected.indexOf('fter')),
          );
          if (!reverse) {
            final saved = result;
            final reopened = await tester.runAsync(() async {
              final dir = await Directory.systemTemp.createTemp(
                'busymark-formula-paste-',
              );
              try {
                final file = await File(
                  p.join(dir.path, 'topic.md'),
                ).writeAsString(original);
                final writer = await DocumentHistoryHarness.create(
                  path: file.path,
                );
                try {
                  writer.controller.updateActiveText(saved);
                  expect(await writer.controller.saveActive(), isTrue);
                } finally {
                  writer.dispose();
                }
                final reader = await DocumentHistoryHarness.create(
                  path: file.path,
                );
                try {
                  return _parser
                      .parse(
                        filePath: file.path,
                        source: reader.buffer.text,
                        mode: MarkdownMode.gfm,
                      )
                      .busyDocument;
                } finally {
                  reader.dispose();
                }
              } finally {
                await dir.delete(recursive: true);
              }
            });
            final paragraph = reopened!.blocks.single;
            expect(paragraph.plainText, 'A x Xfter');
            expect(
              paragraph.inlines
                  .singleWhere((i) => i.kind == BusyInlineKind.math)
                  .text,
              'x',
            );
            expect(
              paragraph.inlines
                  .where((i) => i.kind == BusyInlineKind.strong)
                  .map((i) => i.plainText),
              rich ? ['X'] : isEmpty,
            );
          }
          await key(tester, LogicalKeyboardKey.keyZ);
          expect(result, original);
        },
      );
    }

    for (final (table, rich) in [
      (false, false),
      (false, true),
      (true, false),
      (true, true),
    ]) {
      testWidgets(
        'formula field selection replacement table=$table rich=$rich',
        (tester) async {
          const field = r'A $x$ Z tail';
          String source(String value) =>
              table ? '| Value |\n| --- |\n| $value |\n' : '$value\n';
          final original = source(field);
          var result = original;
          await mount(
            tester,
            'local-math-replacement',
            original,
            (value) => result = value,
            providerScope: true,
            focusFirstField: false,
            mode: MarkdownMode.gfm,
          );
          await tester.tap(
            find.byWidgetPredicate(
              (w) =>
                  w.key is ValueKey<String> &&
                  (w.key as ValueKey<String>).value.startsWith(
                    'wysiwyg-rendered-math-',
                  ),
            ),
          );
          await tester.pumpAndSettle();
          final editable = tester.widget<TextField>(
            find.widgetWithText(TextField, field),
          );
          editable.controller!.selection = TextSelection.collapsed(
            offset: field.indexOf('Z') + 1,
          );
          await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
          await tester.pump();
          expect(editable.controller!.selection.textInside(field), 'Z');

          systemData = {'text': 'X', if (rich) 'html': '<strong>X</strong>'};
          await key(tester, LogicalKeyboardKey.keyV, shift: !rich);

          final expected = rich ? r'A $x$ **X** tail' : r'A $x$ X tail';
          expect(result, source(expected));
          final replacement = tester.widget<TextField>(
            find.widgetWithText(TextField, expected),
          );
          expect(replacement.focusNode!.hasFocus, isTrue);
          expect(
            replacement.controller!.selection,
            TextSelection.collapsed(offset: expected.indexOf(' tail')),
          );
          await key(tester, LogicalKeyboardKey.keyZ);
          expect(result, original);
        },
      );
    }

    for (final (table, math) in [(true, true), (false, true), (true, false)]) {
      for (final origin in ['native', 'external', 'history']) {
        testWidgets(
          'A02 rich $origin paste keeps inline semantics table=$table math=$math',
          (tester) async {
            final registry = BusyMarkClipboardInsertionRegistry();
            addTearDown(registry.dispose);
            final service = RichClipboardService();
            final field = math ? r'A $x$ Z' : 'A Z';
            final original = table
                ? '| Value |\n| --- |\n| $field |\n'
                : '$field\n';
            var result = original;
            await mount(
              tester,
              'rich-math-$origin',
              original,
              (value) => result = value,
              registry: registry,
              clipboardService: service,
              providerScope: math,
              focusFirstField: false,
              mode: MarkdownMode.gfm,
            );
            if (math) {
              await tester.tap(
                find.byWidgetPredicate(
                  (w) =>
                      w.key is ValueKey<String> &&
                      (w.key as ValueKey<String>).value.startsWith(
                        'wysiwyg-rendered-math-',
                      ),
                ),
              );
            } else {
              await tester.showKeyboard(find.widgetWithText(TextField, field));
            }
            await tester.pumpAndSettle();
            tester
                .widget<TextField>(find.widgetWithText(TextField, field))
                .controller!
                .selection = TextSelection.collapsed(
              offset: field.indexOf('Z'),
            );
            const incoming =
                '<p><a href="https://example.test" title="Link title"><strong>X</strong></a></p>';
            final fragment = _fragment(
              '[**X**](https://example.test "Link title")\n',
            );
            if (origin == 'history') {
              expect(
                await registry.paste(
                  BusyMarkClipboardPayload(
                    id: 'paste',
                    acquiredAt: DateTime.utc(2026),
                    kind: BusyMarkClipboardContentKind.richText,
                    text: 'X',
                    richFragment: fragment.encode(),
                  ),
                ),
                ClipboardPasteResult.inserted,
              );
            } else {
              if (origin == 'native') {
                expect(
                  await service.write(
                    RichClipboardData(
                      text: 'X',
                      richFragment: fragment.encode(),
                    ),
                  ),
                  isTrue,
                );
              } else {
                systemData = {'html': incoming, 'text': 'X'};
              }
              await key(tester, LogicalKeyboardKey.keyV);
            }
            await tester.pumpAndSettle();
            final block = _parser
                .parse(
                  filePath: '/target.md',
                  source: result,
                  mode: MarkdownMode.gfm,
                )
                .busyDocument
                .blocks
                .single;
            final cell = table ? block.children.last.children.single : block;
            expect(cell.plainText, math ? 'A x XZ' : 'A XZ', reason: result);
            expect(
              cell.inlines
                  .where((i) => i.kind == BusyInlineKind.math)
                  .map((i) => i.text),
              math ? ['x'] : [],
            );
            final link = cell.inlines.singleWhere(
              (i) => i.kind == BusyInlineKind.link,
            );
            expect(
              (link.destination, link.attributes['title']),
              ('https://example.test', 'Link title'),
            );
            expect(
              (link.children.single.kind, link.children.single.plainText),
              (BusyInlineKind.strong, 'X'),
            );
            await key(tester, LogicalKeyboardKey.keyZ);
            expect(result, original);
          },
        );
      }
    }

    testWidgets('A03 read-only Editor History paste cannot stage an image', (
      tester,
    ) async {
      final root = Directory.systemTemp.createTempSync(
        'busymark-readonly-editor-',
      );
      addTearDown(() => root.delete(recursive: true));
      final registry = BusyMarkClipboardInsertionRegistry();
      addTearDown(registry.dispose);
      final captures = <BusyMarkClipboardCapture>[];
      var source = 'Protected\n';
      final published = <IngestedAsset>[];
      final gate = Completer<void>();
      addTearDown(() {
        if (!gate.isCompleted) gate.complete();
      });
      var pausePublication = false;
      final service = AssetIngestionService(
        hooks: AssetIngestionHooks(
          afterPublication: (asset) async {
            published.add(asset);
            if (pausePublication) await gate.future;
          },
        ),
      );
      Future<void> mountTarget({required bool readOnly}) => mount(
        tester,
        'protected',
        source,
        (value) => source = value,
        readOnly: readOnly,
        filePath: '${root.path}/topic.md',
        workspaceRoot: root.path,
        assetIngestionService: service,
        registry: registry,
        onCaptured: captures.add,
      );
      await mountTarget(readOnly: true);
      final bytes = utf8.encode(
        '<svg xmlns="http://www.w3.org/2000/svg" width="1" height="1"/>',
      );
      final image = File('${root.path}/original.svg')..writeAsBytesSync(bytes);
      final native = _fragment(
        'Before ![Panel](panel.svg) after',
        path: '${root.path}/source.md',
      );
      final fragment = WysiwygClipboardFragment(
        blocks: native.blocks,
        mode: native.mode,
        sourcePath: native.sourcePath,
        mediaPaths: {'panel.svg': image.path},
      );
      final payload = BusyMarkClipboardPayload(
        id: 'image',
        acquiredAt: DateTime.utc(2026),
        kind: BusyMarkClipboardContentKind.richText,
        text: 'Before Panel after',
        external: true,
        richFragment: fragment.encode(),
        mediaBytes: {'panel.svg': bytes},
      );
      image.deleteSync();
      final available = registry.canPaste(payload);
      final outcome = await tester.runAsync(() => registry.paste(payload));
      await tester.pumpAndSettle();
      expect(
        (
          available,
          outcome,
          source,
          captures.length,
          root.listSync(recursive: true).whereType<File>().length,
        ),
        (false, ClipboardPasteResult.unavailable, 'Protected\n', 0, 0),
      );
      expect(published, isEmpty);

      await mountTarget(readOnly: false);
      expect(registry.canPaste(payload), isTrue);
      pausePublication = true;
      ClipboardPasteResult? pendingResult;
      await tester.runAsync(() async {
        unawaited(
          registry.paste(payload).then((value) => pendingResult = value),
        );
      });
      await waitForImageIo(
        tester,
        () => published.isNotEmpty,
        operation: 'stage History image',
      );
      expect(File(published.single.absolutePath).readAsBytesSync(), bytes);
      await mountTarget(readOnly: true);
      expect(registry.canPaste(payload), isFalse);
      gate.complete();
      await waitForImageIo(
        tester,
        () => pendingResult != null,
        operation: 'roll back protected History image',
      );
      expect(pendingResult, ClipboardPasteResult.staleTarget);
      expect(File(published.single.absolutePath).existsSync(), isFalse);
      expect(source, 'Protected\n');
      expect(captures, isEmpty);
    });

    for (final count in [256, 257]) {
      testWidgets(
        'A04 clipboard retention is truthful for $count local images',
        (tester) async {
          final root = Directory.systemTemp.createTempSync(
            'busymark-copy-images-',
          );
          addTearDown(() => root.delete(recursive: true));
          final bytes = utf8.encode(
            '<svg xmlns="http://www.w3.org/2000/svg" width="1" height="1"/>',
          );
          final references = List.generate(
            count,
            (index) => 'image-$index.svg',
          );
          for (final reference in references) {
            File('${root.path}/$reference').writeAsBytesSync(bytes);
          }
          final historyScope = workspaceTestContainer(
            overrides: [
              localSettingsStoreProvider.overrideWithValue(
                _ClipboardMemorySettingsStore(),
              ),
            ],
          );
          addTearDown(historyScope.dispose);
          final captures = <BusyMarkClipboardCapture>[];
          final source =
              '${references.map((reference) => '![i]($reference)').join(' ')}\n';
          await mount(
            tester,
            'many-images',
            source,
            (_) {},
            filePath: '${root.path}/topic.md',
            workspaceRoot: root.path,
            onCaptured: captures.add,
            mode: MarkdownMode.gfm,
          );
          await key(tester, LogicalKeyboardKey.keyA);
          await key(tester, LogicalKeyboardKey.keyC, startsRealIo: true);
          await waitForImageIo(
            tester,
            () => captures.isNotEmpty,
            operation: 'retain selected media',
          );
          final capture = captures.single;
          final fragment = WysiwygClipboardFragment.decode(
            capture.richFragment!,
          )!;
          final inlines = fragment.blocks.single.completeBlock!.inlines;
          expect(
            inlines
                .where((i) => i.kind == BusyInlineKind.image)
                .map((i) => i.destination),
            references,
          );
          final history = historyScope.read(
            clipboardHistoryControllerProvider.notifier,
          );
          final retained = history.retain(capture);
          final entries = historyScope
              .read(clipboardHistoryControllerProvider)
              .entries;
          if (count == 256 || capture.mediaComplete) {
            expect(retained, ClipboardRetentionResult.retained);
            expect(entries.single.mediaBytes, {
              for (final ref in references) ref: bytes,
            });
            expect(capture.mediaComplete, isTrue);
            expect(capture.mediaBytes, {
              for (final ref in references) ref: bytes,
            });
          } else {
            expect(capture.mediaComplete, isFalse);
            expect(retained, ClipboardRetentionResult.oversized);
            expect(entries, isEmpty);
          }
        },
      );
    }

    testWidgets('A11 pending Editor Copy keeps the original document origin', (
      tester,
    ) async {
      final clipboard = RichClipboardService();
      final captures = <BusyMarkClipboardCapture>[];
      await mount(
        tester,
        'reused-copy',
        'Document A\n',
        (_) {},
        filePath: '/one/a.md',
        clipboardService: clipboard,
        onCaptured: captures.add,
      );
      await key(tester, LogicalKeyboardKey.keyA);
      writeGate = Completer<void>();
      await key(tester, LogicalKeyboardKey.keyC);
      expect(captures, isEmpty);
      await mount(
        tester,
        'reused-copy',
        'Document B\n',
        (_) {},
        filePath: '/two/b.md',
        clipboardService: clipboard,
        onCaptured: captures.add,
      );
      writeGate!.complete();
      await tester.pumpAndSettle();
      expect(systemData['text'], 'Document A');
      expect((await clipboard.read()).origin?.documentPath, '/one/a.md');
      expect(captures.single.origin?.documentPath, '/one/a.md');
    });

    testWidgets('local Editor audio clipboard rebases the original files', (
      tester,
    ) async {
      final root = Directory.systemTemp.createTempSync(
        'editor-audio-reference-',
      );
      addTearDown(() => root.deleteSync(recursive: true));
      final input = Directory(p.join(root.path, 'input'))..createSync();
      final output = Directory(p.join(root.path, 'output', 'nested'))
        ..createSync(recursive: true);
      final wave = encodeSpeechWave(
        SpeechPcm(Uint8List(4800), sampleRate: 24000),
      );
      final recording = File(p.join(input.path, 'Café.wav'))
        ..writeAsBytesSync(wave);
      final alternate = File(p.join(input.path, 'alternate.wav'))
        ..writeAsBytesSync(wave);
      const source =
          "<audio controls='false' aria-label='Audio'>\n"
          '<source src="Caf%C3%A9.wav?take=1&amp;part=2#t=1">\n'
          '<source src=alternate.wav>\n'
          '<a href=alternate.wav#download>Recording</a>\n'
          '<a href="transcript.md?lang=fr#part">Transcript</a></audio>\n';
      const originalMarkdown = 'Before\n\n$source\nAfter\n';
      const destinationMarkdown = 'Destination\n';
      final originFile = File(p.join(input.path, 'origin.md'))
        ..writeAsStringSync(originalMarkdown);
      final destinationFile = File(p.join(output.path, 'destination.md'))
        ..writeAsStringSync(destinationMarkdown);
      final clipboard = RichClipboardService();
      final captured = <BusyMarkClipboardCapture>[];
      await mount(
        tester,
        'local-audio-origin',
        originalMarkdown,
        (_) {},
        filePath: originFile.path,
        workspaceRoot: root.path,
        mode: MarkdownMode.commonMark,
        clipboardService: clipboard,
        onCaptured: captured.add,
      );
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyC, startsRealIo: true);
      await waitForImageIo(
        tester,
        () => captured.isNotEmpty,
        operation: 'capture local audio references',
      );
      expect(captured.single.mediaComplete, isTrue);

      var pasted = '';
      await mount(
        tester,
        'local-audio-destination',
        destinationMarkdown,
        (value) => pasted = value,
        filePath: destinationFile.path,
        workspaceRoot: root.path,
        mode: MarkdownMode.commonMark,
        clipboardService: clipboard,
      );
      await key(tester, LogicalKeyboardKey.keyV, startsRealIo: true);
      await waitForImageIo(
        tester,
        () => pasted.isNotEmpty,
        operation: 'paste local audio references',
      );
      expect(pasted, contains("controls='false' aria-label='Audio'"));
      expect(
        pasted,
        contains('src="../../input/Caf%C3%A9.wav?take=1&amp;part=2#t=1"'),
      );
      expect(pasted, contains('href=../../input/alternate.wav#download'));
      expect(pasted, contains('href="../../input/transcript.md?lang=fr#part"'));
      expect(
        root
            .listSync(recursive: true)
            .whereType<File>()
            .map((file) => file.path),
        unorderedEquals([
          recording.path,
          alternate.path,
          originFile.path,
          destinationFile.path,
        ]),
      );
      expect(recording.readAsBytesSync(), wave);
      expect(alternate.readAsBytesSync(), wave);
      expect(originFile.readAsStringSync(), originalMarkdown);
      expect(destinationFile.readAsStringSync(), destinationMarkdown);
    });

    testWidgets(
      'unplayed Notes audio copies across notes and after offline restart',
      (tester) async {
        const recording = '.attachments.1/recording%20%C3%A9.wav';
        const authoredSrc = '$recording?take=8&mic=1#t=1';
        const authoredLink = '$recording#download';
        const source =
            "Before\n\n<audio controls src='$recording?take=8&amp;mic=1#t=1'>"
            '<a href=$authoredLink>Download recording</a></audio>\n\nAfter\n';
        final wave = encodeSpeechWave(
          SpeechPcm(Uint8List(4800), sampleRate: 24000),
        );
        final fetches = <String>[];
        final account = testAccount();
        var offline = false;
        final root = Directory.systemTemp.createTempSync(
          'clipboard-notes-audio-',
        );
        late NotesRepository repository;
        var repositoryOpen = false;
        Future<void> open() async {
          final transport = MockClient((request) async {
            if (request.url.path.endsWith('/attachment/1')) {
              final resource = request.url.queryParameters['path']!;
              fetches.add(resource);
              if (offline) throw http.ClientException('test is offline');
              return http.Response.bytes(
                wave,
                200,
                headers: {'content-type': 'audio/wav'},
              );
            }
            expect(request.url.path, endsWith('/v1/notes'));
            return http.Response(
              jsonEncode([
                serverNote(1, content: source),
                serverNote(2, content: 'Destination\n'),
              ]),
              200,
            );
          });
          repository = NotesRepository(
            clock: () => DateTime.utc(2026, 11, 27),
            store: await NotesStore.open(
              path: p.join(root.path, 'notes.sqlite3'),
            ),
            clientForAccount: (account) async => NotesApiClient(
              client: transport,
              account: account,
              appPassword: 'fixture',
            ),
          );
          await repository.initialize();
          repositoryOpen = true;
        }

        addTearDown(() async {
          if (repositoryOpen) await repository.dispose();
          await root.delete(recursive: true);
        });
        await tester.runAsync(() async {
          await open();
          await repository.upsertAccount(account);
          await repository.synchronize(account.id, allowWrites: false);
        });
        final clipboard = RichClipboardService();
        for (final restarted in [false, true]) {
          if (restarted) {
            await tester.runAsync(() async {
              await repository.dispose();
              repositoryOpen = false;
              offline = true;
              await open();
            });
          }
          final original = repository.notes.singleWhere(
            (note) => note.serverId == 1,
          );
          final destination = repository.notes.singleWhere(
            (note) => note.serverId == 2,
          );
          final originalMedia = NextcloudDocumentMedia(
            repository,
            account.id,
            original.localId,
          );
          final destinationMedia = NextcloudDocumentMedia(
            repository,
            account.id,
            destination.localId,
          );
          expect(originalMedia.context.resolveCached(recording), isNull);
          final captures = <BusyMarkClipboardCapture>[];
          await mount(
            tester,
            'audio-original-$restarted',
            source,
            (_) {},
            mode: MarkdownMode.commonMark,
            clipboardService: clipboard,
            onCaptured: captures.add,
            documentMedia: originalMedia.context,
            assetIngestionService: originalMedia.ingestion,
          );
          await key(tester, LogicalKeyboardKey.keyA);
          await key(tester, LogicalKeyboardKey.keyA);
          await key(tester, LogicalKeyboardKey.keyC, startsRealIo: true);
          await waitForImageIo(
            tester,
            () => captures.isNotEmpty,
            operation: 'capture unplayed note audio',
          );
          final captured = captures.single;
          expect(captured.mediaComplete, isTrue);
          expect(captured.mediaBytes, {authoredSrc: wave, authoredLink: wave});
          expect(fetches, ['.attachments.1/recording é.wav']);

          var pasted = '';
          await mount(
            tester,
            'audio-destination-$restarted',
            'Destination\n',
            (value) => pasted = value,
            mode: MarkdownMode.commonMark,
            clipboardService: clipboard,
            documentMedia: destinationMedia.context,
            assetIngestionService: destinationMedia.ingestion,
          );
          await key(tester, LogicalKeyboardKey.keyV, startsRealIo: true);
          await waitForImageIo(
            tester,
            () => pasted.isNotEmpty,
            operation: 'paste into destination note',
          );
          expect(pasted, contains('Before'));
          expect(pasted, contains('After'));
          final attached = (await tester.runAsync(
            () => repository.attachments(destination.localId),
          ))!;
          expect(attached, hasLength(restarted ? 2 : 1));
          final references = notesAttachmentReferences(
            pasted,
          ).where((item) => item.audio).toList();
          expect(references, hasLength(2));
          final reference = references.first.reference;
          expect(
            references.map((entry) => entry.reference),
            everyElement(reference),
          );
          expect(references.map((entry) => entry.suffix), [
            '?take=8&mic=1#t=1',
            '#download',
          ]);
          expect(pasted, contains("src='$reference?take=8&amp;mic=1#t=1'"));
          expect(pasted, contains('href=$reference#download'));
          final asset = attached.singleWhere(
            (item) => item.reference == reference,
          );
          expect(
            await tester.runAsync(
              () => repository.store.attachmentBytes(asset.id),
            ),
            wave,
          );
        }
      },
    );

    testWidgets(
      'unavailable provider audio marks Copy incomplete and prevents normal Paste',
      (tester) async {
        const source =
            'Before\n\n<audio controls src="unavailable.wav#t=1"></audio>\n\nAfter\n';
        final references = <String>[];
        final captures = <BusyMarkClipboardCapture>[];
        final clipboard = RichClipboardService();
        await mount(
          tester,
          'unavailable-audio',
          source,
          (_) {},
          mode: MarkdownMode.commonMark,
          clipboardService: clipboard,
          onCaptured: captures.add,
          documentMedia: DocumentMediaContext(
            identity: 'missing',
            resolve: (reference) async {
              references.add(reference);
              return null;
            },
            resolveCached: (_) =>
                throw StateError('Copy should use the asynchronous resolver'),
          ),
        );
        await key(tester, LogicalKeyboardKey.keyA);
        await key(tester, LogicalKeyboardKey.keyA);
        await key(tester, LogicalKeyboardKey.keyC);
        expect(references, ['unavailable.wav']);
        expect(captures.single.mediaComplete, isFalse);
        expect(captures.single.mediaBytes, isEmpty);
        final data = await clipboard.read();
        expect(data.mediaComplete, isFalse);
        var result = 'Destination\n';
        await mount(
          tester,
          'no-media-paste',
          result,
          (value) => result = value,
          clipboardService: clipboard,
        );
        await key(tester, LogicalKeyboardKey.keyV);
        expect(result, 'Destination\n');
      },
    );

    testWidgets('rich paste in math fields uses source coordinates', (
      tester,
    ) async {
      final registry = BusyMarkClipboardInsertionRegistry();
      addTearDown(registry.dispose);
      final fragment = _fragment('**X**\n');
      final cases = <({int offset, String expected})>[
        (offset: 2, expected: r'a **X**$x$ b'),
        (offset: 3, expected: r'a $**X**x$ b'),
        (offset: 5, expected: r'a $x$**X** b'),
      ];
      for (final (index, value) in cases.indexed) {
        var result =
            r'a $x$ b'
            '\n';
        await mount(
          tester,
          'math-rich-$index',
          result,
          (source) => result = source,
          registry: registry,
          providerScope: true,
          focusFirstField: false,
        );
        final renderedMath = find.byWidgetPredicate(
          (widget) =>
              widget.key is ValueKey<String> &&
              ((widget.key! as ValueKey<String>).value).startsWith(
                'wysiwyg-rendered-math-',
              ),
        );
        await tester.tap(renderedMath);
        await tester.pump();
        var field = tester.widget<TextField>(find.byType(TextField).first);
        field.controller!.selection = TextSelection.collapsed(
          offset: value.offset,
        );

        expect(
          await registry.paste(
            BusyMarkClipboardPayload(
              id: 'math-rich-payload-$index',
              acquiredAt: DateTime.utc(2026),
              kind: BusyMarkClipboardContentKind.richText,
              text: 'X',
              richFragment: fragment.encode(),
            ),
          ),
          ClipboardPasteResult.inserted,
        );
        await tester.pumpAndSettle();

        expect(result, '${value.expected}\n');
        field = tester.widget<TextField>(find.byType(TextField).first);
        expect(field.controller!.text, value.expected);
        expect(
          field.controller!.selection.extentOffset,
          value.expected.indexOf('X') + 3,
        );
        await key(tester, LogicalKeyboardKey.keyZ);
        expect(
          result,
          r'a $x$ b'
          '\n',
        );
      }
    });

    testWidgets('math structural paste returns the committed block caret', (
      tester,
    ) async {
      final registry = BusyMarkClipboardInsertionRegistry();
      addTearDown(registry.dispose);
      final fragment = _fragment('## Heading\n\nFirst\n\nSecond\n');

      var result =
          r'a $x$ b'
          '\n';
      await mount(
        tester,
        'math-structural-caret',
        result,
        (source) => result = source,
        registry: registry,
        providerScope: true,
        focusFirstField: false,
      );
      final renderedMath = find.byWidgetPredicate(
        (widget) =>
            widget.key is ValueKey<String> &&
            ((widget.key! as ValueKey<String>).value).startsWith(
              'wysiwyg-rendered-math-',
            ),
      );
      await tester.tap(renderedMath);
      await tester.pump();
      final originalField = tester.widget<TextField>(
        find.byType(TextField).first,
      );
      originalField.controller!.selection = const TextSelection.collapsed(
        offset: 2,
      );

      expect(
        await registry.paste(
          BusyMarkClipboardPayload(
            id: 'math-structural-caret-payload',
            acquiredAt: DateTime.utc(2026),
            kind: BusyMarkClipboardContentKind.richText,
            text: 'Heading\n\nFirst\n\nSecond',
            richFragment: fragment.encode(),
          ),
        ),
        ClipboardPasteResult.inserted,
      );
      await tester.pumpAndSettle();

      final parsed = _parser
          .parse(filePath: '/math.md', source: result)
          .busyDocument;
      expect(
        parsed.blocks.where((block) => block.kind == BusyBlockKind.heading),
        hasLength(1),
      );
      expect(
        parsed.blocks.map((block) => block.plainText),
        containsAll(['First', 'Second']),
      );
      final focused = tester
          .widgetList<TextField>(find.byType(TextField))
          .singleWhere((field) => field.focusNode?.hasFocus ?? false);
      final caret = focused.controller!.selection.extentOffset;
      final beforeTyping = focused.controller!.text;
      final afterTyping = beforeTyping.replaceRange(caret, caret, 'Q');
      final focusedFinder = find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            identical(widget.controller, focused.controller),
      );
      await tester.showKeyboard(focusedFinder);
      focused.controller!.selection = TextSelection.collapsed(offset: caret);
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: afterTyping,
          selection: TextSelection.collapsed(offset: caret + 1),
        ),
      );
      await tester.pump();
      expect(focused.controller!.text, afterTyping);
      expect(result, contains('Q'));
    });

    testWidgets(
      'math structural paste preserves list descendants through Undo and Redo',
      (tester) async {
        final registry = BusyMarkClipboardInsertionRegistry();
        addTearDown(registry.dispose);
        final fragment = _fragment('## Heading\n\nFirst\n\nSecond\n');
        const original = '- Parent \$x\$ tail\n  - Existing\n';
        var result = original;
        await mount(
          tester,
          'math-list-structural-history',
          result,
          (source) => result = source,
          registry: registry,
          providerScope: true,
          focusFirstField: false,
        );
        final renderedMath = find.byWidgetPredicate(
          (widget) =>
              widget.key is ValueKey<String> &&
              ((widget.key! as ValueKey<String>).value).startsWith(
                'wysiwyg-rendered-math-',
              ),
        );
        await tester.tap(renderedMath);
        await tester.pump();
        final field = tester.widget<TextField>(find.byType(TextField).first);
        field.controller!.selection = const TextSelection.collapsed(offset: 7);

        expect(
          await registry.paste(
            BusyMarkClipboardPayload(
              id: 'math-list-structural-history-payload',
              acquiredAt: DateTime.utc(2026),
              kind: BusyMarkClipboardContentKind.richText,
              text: 'Heading\n\nFirst\n\nSecond',
              richFragment: fragment.encode(),
            ),
          ),
          ClipboardPasteResult.inserted,
        );
        await tester.pump();

        final pasted = result;
        expect(pasted, isNot(original));
        expect(
          RegExp(r'Existing').allMatches(pasted),
          hasLength(1),
          reason: pasted,
        );
        final parsed = _parser
            .parse(filePath: '/math-list.md', source: pasted)
            .busyDocument;
        expect(
          parsed.blocks
              .expand((block) => [block, ...block.children])
              .where((block) => block.plainText == 'Existing'),
          hasLength(1),
        );

        await key(tester, LogicalKeyboardKey.keyZ);
        expect(result, original);
        await key(tester, LogicalKeyboardKey.keyZ, shift: true);
        expect(result, pasted);
        expect(RegExp(r'Existing').allMatches(result), hasLength(1));
      },
    );

    for (final mode in [
      MarkdownMode.commonMark,
      MarkdownMode.writersideMarkdown,
    ]) {
      for (final withPlainText in [false, true]) {
        for (final value in _htmlBoundaries) {
          testWidgets(
            'normal HTML paste retains boundary spaces ($mode, plain=$withPlainText, ${value.html})',
            (tester) async {
              const original = '**hello wold**\n';
              var saved = original;
              BusyDocument? live;
              systemData = {
                'html': value.html,
                if (withPlainText)
                  'text': '${value.leading}hello world${value.trailing}',
              };
              await mount(
                tester,
                'html-boundary',
                original,
                (source) => saved = source,
                onDocumentChanged: (document) => live = document,
                mode: mode,
              );
              final service = tester
                  .widget<BusyMarkWysiwygEditor>(
                    find.byType(BusyMarkWysiwygEditor),
                  )
                  .clipboardService!;
              final snapshot = BusyMarkClipboardSnapshot.fromSystem(
                await service.read(),
              );
              expect(snapshot.richFragment, isNull);
              expect(
                snapshot.text,
                withPlainText
                    ? '${value.leading}hello world${value.trailing}'
                    : null,
              );
              final candidate =
                  const BusyMarkClipboardPasteResolver()
                          .resolve(
                            snapshot: snapshot,
                            mode: BusyMarkPasteMode.normal,
                            destination: BusyMarkPasteDestination.editor,
                            markdownMode: mode,
                          )
                          .candidates
                          .first
                      as BusyMarkStructuredPasteCandidate;
              expect(candidate.source, BusyMarkStructuredClipboardSource.html);
              // Exercise the keyboard path even when the decoder is defective.
              tester
                  .widget<TextField>(find.byType(TextField).first)
                  .controller!
                  .selection = const TextSelection(
                baseOffset: 0,
                extentOffset: 10,
              );
              await tester.pump();
              await key(tester, LogicalKeyboardKey.keyV);
              await tester.pumpAndSettle();
              _expectBoundaryReplacement(
                live!.blocks.single,
                saved,
                tester
                    .widget<TextField>(find.byType(TextField).first)
                    .controller!
                    .selection
                    .extentOffset,
                leading: value.leading,
                trailing: value.trailing,
              );
              expect(
                candidate.fragment.blocks.single.text,
                '${value.leading}hello world${value.trailing}',
              );
              await key(tester, LogicalKeyboardKey.keyZ);
              await tester.pumpAndSettle();
              expect(saved, original);
              _expectInlineSemantics(live!.blocks.single, 'hello wold', [
                const BusyInlineStyleRange(
                  start: 0,
                  end: 10,
                  kind: BusyInlineKind.strong,
                ),
              ]);
              await key(tester, LogicalKeyboardKey.keyZ, shift: true);
              await tester.pumpAndSettle();
              _expectBoundaryReplacement(
                live!.blocks.single,
                saved,
                null,
                leading: value.leading,
                trailing: value.trailing,
              );
            },
          );
        }
      }
    }

    for (final mode in [
      MarkdownMode.commonMark,
      MarkdownMode.writersideMarkdown,
    ]) {
      for (final kind in [BusyInlineKind.strong, BusyInlineKind.emphasis]) {
        for (final useHtml in [false, true]) {
          testWidgets(
            'normal ${useHtml ? 'HTML' : 'structured'} paste saves linked ${kind.name} and restores history ($mode)',
            (tester) async {
              var saved = 'Target\n';
              BusyDocument? live;
              final ranges = [
                BusyInlineStyleRange(start: 0, end: 11, kind: kind),
                const BusyInlineStyleRange(
                  start: 6,
                  end: 11,
                  kind: BusyInlineKind.link,
                  destination: 'guide.md',
                  attributes: {'title': 'Guide'},
                ),
              ];
              final fragment = WysiwygClipboardFragment(
                mode: mode,
                blocks: [
                  BusyWysiwygStyledBlock(
                    kind: BusyBlockKind.paragraph,
                    text: 'hello world ',
                    ranges: ranges,
                  ),
                ],
              );
              await mount(
                tester,
                'linked-paste',
                saved,
                (source) => saved = source,
                onDocumentChanged: (document) => live = document,
                mode: mode,
              );
              final service = tester
                  .widget<BusyMarkWysiwygEditor>(
                    find.byType(BusyMarkWysiwygEditor),
                  )
                  .clipboardService!;
              final tag = kind == BusyInlineKind.strong ? 'strong' : 'em';
              expect(
                await service.write(
                  RichClipboardData(
                    text: 'hello world ',
                    html: useHtml
                        ? '<$tag>hello <a href="guide.md" title="Guide">world</a></$tag> '
                        : null,
                    richFragment: useHtml ? null : fragment.encode(),
                  ),
                ),
                isTrue,
              );
              tester
                  .widget<TextField>(find.byType(TextField).first)
                  .controller!
                  .selection = const TextSelection(
                baseOffset: 0,
                extentOffset: 6,
              );
              await tester.pump();
              await key(tester, LogicalKeyboardKey.keyV);
              await tester.pumpAndSettle();
              final delimiter = kind == BusyInlineKind.strong ? '**' : '*';
              final expected =
                  '${delimiter}hello [world](guide.md "Guide")$delimiter \n';
              void check({bool replay = false}) {
                expect(saved, expected);
                _expectInlineSemantics(
                  live!.blocks.single,
                  replay ? 'hello world' : 'hello world ',
                  ranges,
                );
                _expectSavedSemantics(saved, mode, 'hello world ', ranges);
              }

              check();
              expect(
                tester
                    .widget<TextField>(find.byType(TextField).first)
                    .controller!
                    .selection,
                const TextSelection.collapsed(offset: 12),
              );
              await key(tester, LogicalKeyboardKey.keyZ);
              await tester.pumpAndSettle();
              expect(saved, 'Target\n');
              _expectInlineSemantics(live!.blocks.single, 'Target', []);
              await key(tester, LogicalKeyboardKey.keyZ, shift: true);
              await tester.pumpAndSettle();
              check(replay: true);
              await mount(tester, 'linked-reopened', saved, (_) {}, mode: mode);
              expect(
                tester
                    .widget<TextField>(find.byType(TextField).first)
                    .controller!
                    .text,
                'hello world',
              );
              final reopened = _parser
                  .parse(
                    filePath: '/linked-reopened.md',
                    source: saved,
                    mode: mode,
                  )
                  .busyDocument;
              _expectInlineSemantics(
                reopened.blocks.single,
                'hello world',
                ranges,
              );
            },
          );
        }
      }
    }

    for (final plain in [false, true]) {
      for (final boundary in [
        (leading: '', trailing: ' '),
        (leading: '', trailing: '  '),
        (leading: ' ', trailing: ''),
        (leading: '', trailing: ''),
      ]) {
        testWidgets('${plain ? 'plain' : 'structured'} paste boundary '
            '${boundary.leading.length}/${boundary.trailing.length}', (
          tester,
        ) async {
          const original = '**hello wold**\n';
          var saved = original;
          BusyDocument? live;
          await mount(
            tester,
            'paste-boundary',
            original,
            (value) => saved = value,
            onDocumentChanged: (value) => live = value,
          );
          final fragment = _boundaryFragment(
            boundary.leading,
            boundary.trailing,
          );
          final service = tester
              .widget<BusyMarkWysiwygEditor>(find.byType(BusyMarkWysiwygEditor))
              .clipboardService!;
          expect(
            await service.write(
              RichClipboardData(
                text: fragment.blocks.single.text,
                richFragment: fragment.encode(),
              ),
            ),
            isTrue,
          );
          final incoming = await service.read();
          expect(incoming.text, fragment.blocks.single.text);
          expect(
            _strongRanges(
              WysiwygClipboardFragment.decode(
                incoming.richFragment!,
              )!.documentBlocks.single,
            ),
            [(boundary.leading.length, boundary.leading.length + 11)],
          );
          final field = tester.widget<TextField>(find.byType(TextField).first);
          expect(field.controller!.text, 'hello wold');
          field.controller!.selection = const TextSelection(
            baseOffset: 0,
            extentOffset: 10,
          );
          await tester.pump();
          await key(tester, LogicalKeyboardKey.keyV, shift: plain);
          await tester.pumpAndSettle();
          void check({bool checkCaret = true}) {
            final current = tester
                .widget<TextField>(find.byType(TextField).first)
                .controller!;
            expect(
              current.text,
              checkCaret
                  ? fragment.blocks.single.text
                  : fragment.blocks.single.text.trimRight(),
            );
            expect(current.selection.isCollapsed, isTrue);
            _expectBoundaryReplacement(
              live!.blocks.single,
              saved,
              checkCaret ? current.selection.extentOffset : null,
              leading: boundary.leading,
              trailing: boundary.trailing,
            );
          }

          check();
          await key(tester, LogicalKeyboardKey.keyZ);
          await tester.pumpAndSettle();
          expect(saved, original);
          expect(live!.blocks.single.plainText, 'hello wold');
          expect(_strongRanges(live!.blocks.single), [(0, 10)]);
          await key(tester, LogicalKeyboardKey.keyZ, shift: true);
          await tester.pumpAndSettle();
          check(checkCaret: false);
        });
      }
    }

    for (final plain in [false, true]) {
      for (final value in [
        (
          name: 'whitespace only',
          source: '**hello wold**\n',
          start: 0,
          end: 10,
          text: '  ',
          ranges: <BusyInlineStyleRange>[],
          expected: '  \n',
        ),
        (
          name: 'internal spaces',
          source: '**Target**\n',
          start: 2,
          end: 4,
          text: '   ',
          ranges: <BusyInlineStyleRange>[],
          expected: '**Ta   et**\n',
        ),
        (
          name: 'emphasis',
          source: '*hello wold*\n',
          start: 0,
          end: 10,
          text: 'hello world ',
          ranges: [
            const BusyInlineStyleRange(
              start: 0,
              end: 11,
              kind: BusyInlineKind.emphasis,
            ),
          ],
          expected: '*hello world* \n',
        ),
        (
          name: 'nested emphasis',
          source: '**hello *wold***\n',
          start: 0,
          end: 10,
          text: 'hello world ',
          ranges: [
            const BusyInlineStyleRange(
              start: 0,
              end: 11,
              kind: BusyInlineKind.strong,
            ),
            const BusyInlineStyleRange(
              start: 6,
              end: 11,
              kind: BusyInlineKind.emphasis,
            ),
          ],
          expected: '**hello *world*** \n',
        ),
      ]) {
        testWidgets(
          '${plain ? 'plain' : 'structured'} paste boundary preserves ${value.name}',
          (tester) async {
            var saved = value.source;
            BusyDocument? live;
            await mount(
              tester,
              'paste-format-boundary',
              saved,
              (source) => saved = source,
              onDocumentChanged: (document) => live = document,
            );
            final fragment = WysiwygClipboardFragment(
              mode: MarkdownMode.writersideMarkdown,
              blocks: [
                BusyWysiwygStyledBlock(
                  kind: BusyBlockKind.paragraph,
                  text: value.text,
                  ranges: value.ranges,
                ),
              ],
            );
            final service = tester
                .widget<BusyMarkWysiwygEditor>(
                  find.byType(BusyMarkWysiwygEditor),
                )
                .clipboardService!;
            expect(
              await service.write(
                RichClipboardData(
                  text: value.text,
                  richFragment: fragment.encode(),
                ),
              ),
              isTrue,
            );
            tester
                .widget<TextField>(find.byType(TextField).first)
                .controller!
                .selection = TextSelection(
              baseOffset: value.start,
              extentOffset: value.end,
            );
            await tester.pump();
            await key(tester, LogicalKeyboardKey.keyV, shift: plain);
            await tester.pumpAndSettle();
            void check({bool checkCaret = true}) {
              expect(
                saved,
                value.expected,
                reason:
                    'Live inline tree: ${live!.blocks.map((b) => _inlineTree(b.inlines)).toList()}',
              );
              final field = tester
                  .widget<TextField>(find.byType(TextField).first)
                  .controller!;
              if (!checkCaret && value.text == '  ') {
                expect(live!.blocks, isEmpty);
                expect(field.text, '');
                return;
              }
              expect(field.text, live!.blocks.single.plainText);
              if (checkCaret) {
                expect(
                  field.selection,
                  TextSelection.collapsed(
                    offset: value.start + value.text.length,
                  ),
                );
              }
              if (value.text == '  ') {
                expect(field.text, '  ');
                expect(_inlineTree(live!.blocks.single.inlines), [
                  ['text', '  ', <Object>[]],
                ]);
              } else {
                final reparsed = _parser
                    .parse(filePath: '/reparsed.md', source: saved)
                    .busyDocument
                    .blocks
                    .single;
                expect(_inlineTree(live!.blocks.single.inlines), [
                  ..._inlineTree(reparsed.inlines),
                  if (checkCaret && value.expected.endsWith(' \n'))
                    ['text', ' ', <Object>[]],
                ]);
              }
            }

            check();
            await key(tester, LogicalKeyboardKey.keyZ);
            expect(saved, value.source);
            await key(tester, LogicalKeyboardKey.keyZ, shift: true);
            await tester.pumpAndSettle();
            check(checkCaret: false);
          },
        );
      }
    }

    testWidgets('plain paste persists intentional whitespace through history', (
      tester,
    ) async {
      final registry = BusyMarkClipboardInsertionRegistry();
      addTearDown(registry.dispose);
      final cases =
          <
            ({
              String source,
              int start,
              int end,
              String pasted,
              String expected,
            })
          >[
            (
              source: 'Target\n',
              start: 0,
              end: 6,
              pasted: '   ',
              expected: '   \n',
            ),
            (
              source: 'Target\n',
              start: 6,
              end: 6,
              pasted: ' ',
              expected: 'Target \n',
            ),
            (
              source: '**Target**\n',
              start: 2,
              end: 4,
              pasted: '   ',
              expected: '**Ta   et**\n',
            ),
          ];
      for (final (index, value) in cases.indexed) {
        var result = value.source;
        await mount(
          tester,
          'whitespace-$index',
          result,
          (source) => result = source,
          registry: registry,
        );
        var field = tester.widget<TextField>(find.byType(TextField).first);
        field.controller!.selection = TextSelection(
          baseOffset: value.start,
          extentOffset: value.end,
        );

        expect(
          await registry.paste(
            BusyMarkClipboardPayload(
              id: 'whitespace-payload-$index',
              acquiredAt: DateTime.utc(2026),
              kind: BusyMarkClipboardContentKind.text,
              text: value.pasted,
            ),
            mode: BusyMarkPasteMode.plainText,
          ),
          ClipboardPasteResult.inserted,
        );
        await tester.pumpAndSettle();

        expect(result, value.expected);
        final reopened = BusyMarkWysiwygDocumentController(
          document: _parser
              .parse(filePath: '/reopened.md', source: result)
              .busyDocument,
        );
        expect(reopened.markdown, result);
        reopened.dispose();

        await key(tester, LogicalKeyboardKey.keyZ);
        expect(result, value.source);
        await key(tester, LogicalKeyboardKey.keyZ, shift: true);
        expect(result, value.expected);
      }
    });

    testWidgets(
      'whole-document paste preserves whitespace and heading replacement scope',
      (tester) async {
        final registry = BusyMarkClipboardInsertionRegistry();
        addTearDown(registry.dispose);

        var whitespace = 'First\n\nSecond\n';
        await mount(
          tester,
          'whole-document-whitespace',
          whitespace,
          (source) => whitespace = source,
          registry: registry,
        );
        await key(tester, LogicalKeyboardKey.keyA);
        await key(tester, LogicalKeyboardKey.keyA);
        expect(
          await registry.paste(
            BusyMarkClipboardPayload(
              id: 'whole-document-whitespace-payload',
              acquiredAt: DateTime.utc(2026),
              kind: BusyMarkClipboardContentKind.text,
              text: '   ',
            ),
            mode: BusyMarkPasteMode.plainText,
          ),
          ClipboardPasteResult.inserted,
        );
        await tester.pumpAndSettle();
        expect(whitespace, '   \n');
        final reopened = BusyMarkWysiwygDocumentController(
          document: _parser
              .parse(filePath: '/reopened.md', source: whitespace)
              .busyDocument,
        );
        expect(reopened.markdown, whitespace);
        reopened.dispose();
        await key(tester, LogicalKeyboardKey.keyZ);
        expect(whitespace, 'First\n\nSecond\n');
        await key(tester, LogicalKeyboardKey.keyZ, shift: true);
        expect(whitespace, '   \n');

        final rich = _fragment('**X**\n');
        var heading = '## Old\n';
        await mount(
          tester,
          'whole-heading-scope',
          heading,
          (source) => heading = source,
          registry: registry,
        );
        await key(tester, LogicalKeyboardKey.keyA);
        await key(tester, LogicalKeyboardKey.keyA);
        expect(
          await registry.paste(
            BusyMarkClipboardPayload(
              id: 'whole-heading-scope-payload',
              acquiredAt: DateTime.utc(2026),
              kind: BusyMarkClipboardContentKind.richText,
              text: 'X',
              richFragment: rich.encode(),
            ),
          ),
          ClipboardPasteResult.inserted,
        );
        await tester.pumpAndSettle();
        expect(heading, '**X**\n');
        expect(
          _parser
              .parse(filePath: '/heading.md', source: heading)
              .busyDocument
              .blocks
              .single
              .kind,
          BusyBlockKind.paragraph,
        );
        await key(tester, LogicalKeyboardKey.keyZ);
        expect(heading, '## Old\n');
        await key(tester, LogicalKeyboardKey.keyZ, shift: true);
        expect(heading, '**X**\n');

        await mount(
          tester,
          'heading-field-scope',
          '## Old\n',
          (source) => heading = source,
          registry: registry,
        );
        await key(tester, LogicalKeyboardKey.keyA);
        expect(
          await registry.paste(
            BusyMarkClipboardPayload(
              id: 'heading-field-scope-payload',
              acquiredAt: DateTime.utc(2026),
              kind: BusyMarkClipboardContentKind.richText,
              text: 'X',
              richFragment: rich.encode(),
            ),
          ),
          ClipboardPasteResult.inserted,
        );
        await tester.pumpAndSettle();
        expect(heading, '## **X**\n');
      },
    );

    testWidgets(
      'history rich paste restores table-cell focus and committed caret',
      (tester) async {
        final registry = BusyMarkClipboardInsertionRegistry();
        addTearDown(registry.dispose);
        var result = '| H |\n| --- |\n| leftright |\n';
        await mount(
          tester,
          'history-table-caret',
          result,
          (value) => result = value,
          registry: registry,
        );
        var cell = tester
            .widgetList<TextField>(find.byType(TextField))
            .singleWhere((field) => field.controller?.text == 'leftright');
        cell.focusNode!.requestFocus();
        cell.controller!.selection = const TextSelection.collapsed(offset: 4);
        await tester.pump();

        final fragment = _fragment('**X**\n');
        expect(
          await registry.paste(
            BusyMarkClipboardPayload(
              id: 'history-table-caret-payload',
              acquiredAt: DateTime.utc(2026),
              kind: BusyMarkClipboardContentKind.richText,
              text: 'X',
              richFragment: fragment.encode(),
            ),
          ),
          ClipboardPasteResult.inserted,
        );
        await tester.pumpAndSettle();

        cell = tester
            .widgetList<TextField>(find.byType(TextField))
            .singleWhere((field) => field.controller?.text == 'leftXright');
        expect(cell.focusNode!.hasFocus, isTrue);
        expect(
          cell.controller!.selection,
          const TextSelection.collapsed(offset: 5),
        );
        tester.testTextInput.updateEditingValue(
          const TextEditingValue(
            text: 'leftXYright',
            selection: TextSelection.collapsed(offset: 6),
          ),
        );
        await tester.pump();
        expect(cell.controller!.text, 'leftXYright');
        expect(result, contains('left**XY**right'));
      },
    );

    testWidgets(
      'history multi-paragraph paste focuses the committed last paragraph',
      (tester) async {
        final registry = BusyMarkClipboardInsertionRegistry();
        addTearDown(registry.dispose);
        var result = 'leftright\n';
        await mount(
          tester,
          'history-multi-paragraph-caret',
          result,
          (value) => result = value,
          registry: registry,
        );
        final original = tester.widget<TextField>(find.byType(TextField).first);
        original.focusNode!.requestFocus();
        original.controller!.selection = const TextSelection.collapsed(
          offset: 4,
        );

        final fragment = _fragment('*A*\n\n**B**\n');
        expect(
          await registry.paste(
            BusyMarkClipboardPayload(
              id: 'history-multi-paragraph-caret-payload',
              acquiredAt: DateTime.utc(2026),
              kind: BusyMarkClipboardContentKind.richText,
              text: 'A\n\nB',
              richFragment: fragment.encode(),
            ),
          ),
          ClipboardPasteResult.inserted,
        );
        await tester.pumpAndSettle();

        final last = tester
            .widgetList<TextField>(find.byType(TextField))
            .singleWhere((field) => field.controller?.text == 'Bright');
        expect(last.focusNode!.hasFocus, isTrue);
        expect(
          last.controller!.selection,
          const TextSelection.collapsed(offset: 1),
        );
        tester.testTextInput.updateEditingValue(
          const TextEditingValue(
            text: 'BXright',
            selection: TextSelection.collapsed(offset: 2),
          ),
        );
        await tester.pump();
        expect(last.controller!.text, 'BXright');
        expect(
          _parser
              .parse(filePath: '/result.md', source: result)
              .busyDocument
              .blocks
              .map((block) => block.plainText),
          ['leftA', 'BXright'],
        );
      },
    );

    testWidgets('copy all does not duplicate nested list children', (
      tester,
    ) async {
      await copyAll(
        tester,
        source: 'Before\n\n- Parent\n  - **Child**\n\nAfter\n',
      );
      var result = '';
      await mount(tester, 'destination', 'Target\n', (value) => result = value);
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyV);
      expect(RegExp('Child').allMatches(result), hasLength(1));
      expect(result, contains('  - **Child**'));
    });

    testWidgets('whole-document copy preserves a structured blockquote', (
      tester,
    ) async {
      await copyAll(
        tester,
        source: 'Before\n\n> First\n>\n> **Second**\n\nAfter\n',
      );
      var result = '';
      await mount(tester, 'destination', 'Target\n', (value) => result = value);
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyV);
      expect(result, contains('> First'));
      expect(result, contains('> **Second**'));
      expect(RegExp('Second').allMatches(result), hasLength(1));
    });

    testWidgets('right-click opens the menu for a whole-document selection', (
      tester,
    ) async {
      systemData = {'text': 'Paste', 'generation': 68};
      await mount(tester, 'issues', _source, (_) {});
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyA);

      await tester.tap(
        find.widgetWithText(TextField, 'When selecting all, keep formatting.'),
        buttons: kSecondaryMouseButton,
      );
      await tester.pumpAndSettle();

      for (final label in [
        'Cut',
        'Copy',
        'Copy Plain Text',
        'Paste',
        'Select all',
      ]) {
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is BusyMarkPopupMenuItem && widget.label == label,
          ),
          findsOneWidget,
        );
      }
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(systemData.keys, containsAll(['text', 'html', 'token']));
      expect(systemData, isNot(contains('fragment')));
      expect(systemData['text'], contains('[ ] First task'));
    });

    testWidgets('image-only clipboard context menu offers only normal Paste', (
      tester,
    ) async {
      systemData = {'generation': 70};
      List<Map<Object?, Object?>>? nativeEntries;
      const nativeMenuChannel = MethodChannel(nativeMenuChannelName);
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        nativeMenuChannel,
        (call) async {
          if (call.method != 'show') return null;
          final arguments = call.arguments as Map<Object?, Object?>;
          nativeEntries = (arguments['entries'] as List<Object?>)
              .cast<Map<Object?, Object?>>();
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          nativeMenuChannel,
          null,
        ),
      );
      await mount(
        tester,
        'image-menu',
        'Target\n',
        (_) {},
        assetInputService: _ClipboardImageAssetInput(
          Uint8List.fromList(const [0x89, 0x50, 0x4e, 0x47]),
        ),
      );
      final field = find.byType(TextField).first;
      final editable = find.descendant(
        of: field,
        matching: find.byType(EditableText),
      );
      expect(
        tester
            .state<EditableTextState>(editable)
            .contextMenuButtonItems
            .where((item) => item.type == ContextMenuButtonType.paste),
        isEmpty,
      );

      await tester.tap(field, buttons: kSecondaryMouseButton);
      await tester.pumpAndSettle();

      final labels = nativeEntries!.map((entry) => entry['label']).toList();
      expect(labels, contains('Paste'));
      expect(labels, isNot(contains('Paste as Plain Text')));
      expect(
        nativeEntries!.singleWhere(
          (entry) => entry['label'] == 'Paste',
        )['shortcut'],
        'Ctrl+V',
      );
    });

    testWidgets('Copy Plain Text strips formatting in another Editor', (
      tester,
    ) async {
      await mount(tester, 'issues', _source, (_) {});
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyC, shift: true);

      expect(systemData.keys, containsAll(['text', 'token']));
      expect(systemData, isNot(contains('fragment')));
      expect(systemData['text'], startsWith('Issues'));
      expect(
        systemData['text'],
        contains('When selecting all, keep formatting.'),
      );
      expect(systemData['text'], contains('[ ] First task'));
      expect(systemData['text'], isNot(contains('# Issues')));
      expect(systemData['text'], isNot(contains('**When**')));

      var result = '';
      await mount(tester, 'destination', 'Target\n', (value) => result = value);
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyV);
      expect(result, contains('Issues'));
      expect(result, contains('When selecting all, keep formatting.'));
      expect(result, isNot(contains('# Issues')));
      expect(result, isNot(contains('**When**')));
      expect(result, isNot(contains('- [x] Second task')));
    });

    testWidgets('document selection menu can copy plain text', (tester) async {
      systemData = {'text': 'Paste', 'generation': 69};
      await mount(tester, 'issues', _source, (_) {});
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyA);
      await tester.tap(
        find.widgetWithText(TextField, 'When selecting all, keep formatting.'),
        buttons: kSecondaryMouseButton,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Copy Plain Text'));
      await tester.pumpAndSettle();
      expect(systemData.keys, containsAll(['text', 'token']));
      expect(systemData, isNot(contains('fragment')));
      expect(systemData['text'], startsWith('Issues'));
      expect(systemData['text'], isNot(contains('**When**')));
    });

    testWidgets(
      'partial inline copy keeps formatting inside another paragraph',
      (tester) async {
        await mount(tester, 'origin', 'A **bold** word\n', (_) {});
        final field = tester.widget<TextField>(find.byType(TextField).first);
        field.controller!.selection = const TextSelection(
          baseOffset: 2,
          extentOffset: 6,
        );
        await key(tester, LogicalKeyboardKey.keyC);
        var result = '';
        await mount(
          tester,
          'destination',
          'Before after\n',
          (value) => result = value,
        );
        tester
            .widget<TextField>(find.byType(TextField).first)
            .controller!
            .selection = const TextSelection.collapsed(
          offset: 7,
        );
        await key(tester, LogicalKeyboardKey.keyV);
        expect(result, 'Before **bold**after\n');
      },
    );

    for (final source in [
      '<div dir="auto">Keep me</div>\n\nAfter\n',
      'Before\n\n<div dir="auto">Keep me</div>\n\nAfter\n',
      'Before\n\n<div dir="auto">Keep me</div>\n',
    ]) {
      testWidgets('whole-document Copy and Cut include raw HTML in $source', (
        tester,
      ) async {
        var result = source;
        await mount(tester, 'origin', source, (value) => result = value);
        await key(tester, LogicalKeyboardKey.keyA);
        await key(tester, LogicalKeyboardKey.keyA);
        await key(tester, LogicalKeyboardKey.keyC);
        final copied = systemData['html'];
        expect(copied, contains('Keep me'));
        expect(systemData['text'], contains('Keep me'));
        expect(result, source);
        await key(tester, LogicalKeyboardKey.keyX);
        expect(systemData['html'], copied);
        expect(result.trim(), isEmpty);
        await key(tester, LogicalKeyboardKey.keyZ);
        expect(result, source);
      });
    }

    for (final reverse in [false, true]) {
      testWidgets('Cut excludes collapsed text endpoints (reverse=$reverse)', (
        tester,
      ) async {
        const source = 'Before\n\n<div>Keep me</div>\n\nAfter\n';
        var result = source;
        await mount(
          tester,
          'origin',
          source,
          (value) => result = value,
          focusFirstField: false,
          initialSessionFor: (document) {
            final first = document.blocks.first;
            final last = document.blocks.last;
            return WysiwygEditorSessionState(
              activeBlockId: reverse ? first.id : last.id,
              anchorBlockId: reverse ? last.id : first.id,
              anchorOffset: reverse ? 0 : first.plainText.length,
              extentBlockId: reverse ? first.id : last.id,
              extentOffset: reverse ? first.plainText.length : 0,
            );
          },
        );
        await key(tester, LogicalKeyboardKey.keyX);
        expect(systemData['text'], 'Keep me');
        expect(systemData['html'], contains('<div>Keep me</div>'));
        expect(
          _parser
              .parse(filePath: '/cut.md', source: result)
              .busyDocument
              .blocks
              .map((block) => block.plainText),
          ['Before', 'After'],
        );
        await key(tester, LogicalKeyboardKey.keyZ);
        expect(result, source);
      });
    }

    testWidgets(
      'whole-document Copy publishes semantic HTML without the native token',
      (tester) async {
        const source =
            'Before\n\n'
            '<ol type="A" reversed start="5"><li dir="rtl">Fifth</li>'
            '<li value="2">Second</li><li><a href="https://example.test" title="Guide">First</a></li></ol>'
            '\n\nAfter\n';
        await copyAll(tester, source: source);
        final published = html.parseFragment(systemData['html'] as String);
        expect(
          published.querySelector('ol[type=A][reversed][start="5"]'),
          isNotNull,
        );
        expect(published.querySelector('li[dir=rtl]')!.text, 'Fifth');
        expect(published.querySelector('li[value="2"]')!.text, 'Second');
        expect(published.querySelector('a[title=Guide]')!.text, 'First');
        expect(
          systemData['text'],
          'Before\n\nE. Fifth\n\nB. Second\n\nA. First\n\nAfter',
        );

        systemData.remove('token');
        var result = '';
        await mount(
          tester,
          'other-editor',
          'Target\n',
          (value) => result = value,
        );
        await key(tester, LogicalKeyboardKey.keyA);
        await key(tester, LogicalKeyboardKey.keyV);
        expect(result, contains('<ol type="A" reversed="" start="5">'));
        expect(result, contains('title="Guide"'));
      },
    );

    for (final (label, source) in [
      ('leading', '<video src="https://example.test/clip.mp4"/>\n\nAfter\n'),
      ('trailing', 'Before\n\n<video src="https://example.test/clip.mp4"/>\n'),
      ('only', '<video src="https://example.test/clip.mp4"/>\n'),
    ]) {
      testWidgets('Copy and Cut include the $label video block', (
        tester,
      ) async {
        var output = source;
        final captures = <BusyMarkClipboardCapture>[];
        await mount(
          tester,
          'video-selection',
          source,
          (value) => output = value,
          focusFirstField: label != 'only',
          onCaptured: captures.add,
        );
        if (label == 'only') {
          tester
              .state<BusyMarkWysiwygEditorState>(
                find.byType(BusyMarkWysiwygEditor),
              )
              .restoreEditingFocus();
          await tester.pumpAndSettle();
        }
        await key(tester, LogicalKeyboardKey.keyA);
        await key(tester, LogicalKeyboardKey.keyA);
        await key(tester, LogicalKeyboardKey.keyC);
        final copied = WysiwygClipboardFragment.decode(
          captures.single.richFragment!,
        )!;
        expect(
          copied.documentBlocks
              .singleWhere((b) => b.kind == BusyBlockKind.video)
              .attributes['src'],
          'https://example.test/clip.mp4',
        );
        expect(output, source);
        failWrite = true;
        await key(tester, LogicalKeyboardKey.keyX);
        expect(captures, hasLength(1));
        expect(output, source);
        failWrite = false;
        await key(tester, LogicalKeyboardKey.keyX);
        expect(captures.last.richFragment, captures.first.richFragment);
        expect(output.trim(), isEmpty);
        await key(tester, LogicalKeyboardKey.keyZ);
        expect(output, source);
      });
    }

    testWidgets('native Copy and Paste retain attributed deletion in prose', (
      tester,
    ) async {
      const cite = 'https://example.test/change';
      const date = '2026-11-26';
      const fixture =
          'Before <del cite="$cite" datetime="$date">old</del> after\n';
      final clipboard = RichClipboardService();
      await mount(
        tester,
        'del-origin',
        fixture,
        (_) {},
        clipboardService: clipboard,
        mode: MarkdownMode.gfm,
      );
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyC);
      final published = html
          .parseFragment(systemData['html'] as String)
          .querySelector('del')!;
      expect(published.text, 'old');
      expect(published.attributes['cite'], cite);
      expect(published.attributes['datetime'], date);
      expect(systemData['token'], isNotEmpty);
      expect(systemData['text'], 'Before old after');

      // The native selection must win over a distinct HTML representation.
      systemData['html'] = '<p>HTML fallback</p>';
      expect((await clipboard.read()).sessionOwned, isTrue);
      var destination = 'Target\n';
      await mount(
        tester,
        'del-target',
        destination,
        (value) => destination = value,
        clipboardService: clipboard,
        mode: MarkdownMode.gfm,
      );
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyV);
      final deletion = html.parseFragment(destination).querySelector('del');
      expect(deletion?.text, 'old', reason: destination);
      expect(deletion?.attributes['cite'], cite);
      expect(deletion?.attributes['datetime'], date);
    });

    testWidgets('whole-document Copy and Cut include empty-alt images', (
      tester,
    ) async {
      const source =
          '![](https://example.test/first.png)\n\nMiddle\n\n'
          '![](https://example.test/last.png)\n';
      var result = source;
      await mount(
        tester,
        'origin',
        source,
        (value) => result = value,
        focusFirstField: false,
      );
      tester
          .state<BusyMarkWysiwygEditorState>(find.byType(BusyMarkWysiwygEditor))
          .restoreEditingFocus();
      await tester.pumpAndSettle();
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyC);
      final copied = html.parseFragment(systemData['html'] as String);
      expect(
        copied.querySelectorAll('img').map((image) => image.attributes['src']),
        ['https://example.test/first.png', 'https://example.test/last.png'],
      );
      await key(tester, LogicalKeyboardKey.keyX);
      expect(
        html
            .parseFragment(systemData['html'] as String)
            .querySelectorAll('img'),
        hasLength(2),
      );
      expect(result.trim(), isEmpty);
      await key(tester, LogicalKeyboardKey.keyZ);
      expect(result, source);
    });

    testWidgets(
      'Select All and Cut work in a document containing only an image',
      (tester) async {
        const source = '![](https://example.test/only.png)\n';
        var result = source;
        await mount(
          tester,
          'image-only',
          source,
          (value) => result = value,
          focusFirstField: false,
        );
        await tester.tapAt(const Offset(400, 400));
        await tester.pumpAndSettle();
        await key(tester, LogicalKeyboardKey.keyA);
        await key(tester, LogicalKeyboardKey.keyX);
        expect(
          html
              .parseFragment(systemData['html'] as String)
              .querySelector('img')
              ?.attributes['src'],
          'https://example.test/only.png',
        );
        expect(result.trim(), isEmpty);
        await key(tester, LogicalKeyboardKey.keyZ);
        expect(result, source);
      },
    );

    testWidgets('cut transfers formatting before deleting the selection', (
      tester,
    ) async {
      var origin = 'A **bold** word\n';
      await mount(tester, 'origin', origin, (value) => origin = value);
      tester
          .widget<TextField>(find.byType(TextField).first)
          .controller!
          .selection = const TextSelection(
        baseOffset: 2,
        extentOffset: 6,
      );

      await key(tester, LogicalKeyboardKey.keyX);
      expect(origin, 'A  word\n');
      expect(systemData.keys, containsAll(['text', 'html', 'token']));
      expect(systemData, isNot(contains('fragment')));
      expect(systemData['text'], 'bold');
      expect(systemData['html'], contains('<strong>bold</strong>'));

      var destination = '';
      await mount(
        tester,
        'destination',
        'Before after\n',
        (value) => destination = value,
      );
      tester
          .widget<TextField>(find.byType(TextField).first)
          .controller!
          .selection = const TextSelection.collapsed(
        offset: 7,
      );
      await key(tester, LogicalKeyboardKey.keyV);
      expect(destination, 'Before **bold**after\n');
    });

    testWidgets('malformed native fragment falls back to HTML', (tester) async {
      systemData = {
        'fragment': '{"version":99}',
        'html': '<p><b>Fallback</b></p>',
        'text': 'Fallback',
      };
      var result = '';
      await mount(tester, 'destination', 'Target\n', (value) => result = value);
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyV);
      expect(result, '**Fallback**\n');
    });

    testWidgets('HTML-only clipboard imports into a fresh Editor', (
      tester,
    ) async {
      systemData = {
        'html': '<h1>Other app</h1><p><b>Bold</b></p>',
        'text': 'Other app\nBold',
      };
      var result = '';
      await mount(tester, 'destination', 'Target\n', (value) => result = value);
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyV);
      expect(result, contains('# Other app'));
      expect(result, contains('**Bold**'));
      expect(readCalls, 1);
    });

    testWidgets('HTML clipboard plain paste inserts only its text', (
      tester,
    ) async {
      systemData = {
        'html': '<h1>Other app</h1><p><b>Bold</b></p>',
        'text': '  Other app\nBold\n',
      };
      var result = '';
      await mount(tester, 'plain-html', 'Target\n', (value) => result = value);
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyV, shift: true);
      expect(result, startsWith('  Other app'));
      expect(result, contains('Bold'));
      expect(result, isNot(contains('# Other app')));
      expect(result, isNot(contains('**Bold**')));
      expect(readCalls, 1);
    });

    testWidgets('retained external HTML preserves structure on history paste', (
      tester,
    ) async {
      systemData = {
        'html':
            '<h1>External</h1><p><b>Bold</b> and '
            '<a href="https://example.com">linked</a></p><ul><li>Item</li></ul>',
        'text': 'External\nBold and linked\nItem',
      };
      final historyClipboard = _WysiwygHistoryClipboard(
        const RichClipboardData(
          html:
              '<h1>External</h1><p><b>Bold</b> and '
              '<a href="https://example.com">linked</a></p><ul><li>Item</li></ul>',
          text: 'External\nBold and linked\nItem',
          generation: 31,
        ),
      );
      final historyScope = workspaceTestContainer(
        overrides: [
          localSettingsStoreProvider.overrideWithValue(
            _ClipboardMemorySettingsStore(),
          ),
          richClipboardServiceProvider.overrideWithValue(historyClipboard),
          clipboardAssetInputServiceProvider.overrideWithValue(
            _ClipboardEmptyAssetInput(),
          ),
        ],
      );
      addTearDown(historyScope.dispose);
      final history = historyScope.read(
        clipboardHistoryControllerProvider.notifier,
      );
      await history.refreshCurrentClipboard();
      final current = historyScope
          .read(clipboardHistoryControllerProvider)
          .currentClipboard!;
      expect(current.html, contains('<h1>External</h1>'));
      expect(
        historyScope.read(clipboardHistoryControllerProvider).entries,
        isEmpty,
      );

      final registry = BusyMarkClipboardInsertionRegistry();
      addTearDown(registry.dispose);
      var first = '';
      await mount(
        tester,
        'first',
        'Target\n',
        (value) => first = value,
        registry: registry,
        onCaptured: history.retain,
      );
      await key(tester, LogicalKeyboardKey.keyA);
      expect(await registry.paste(current), ClipboardPasteResult.inserted);
      await tester.pump();
      expect(first, contains('**Bold**'));
      expect(first, contains('[linked](https://example.com)'));
      expect(first, contains('- Item'));
      expect(
        historyScope.read(clipboardHistoryControllerProvider).entries,
        hasLength(1),
      );

      systemData = {'text': 'Replacement clipboard'};
      historyClipboard.value = const RichClipboardData(
        text: 'Replacement clipboard',
        generation: 32,
      );
      await history.refreshCurrentClipboard();
      var retained = '';
      await mount(
        tester,
        'retained',
        'Target\n',
        (value) => retained = value,
        registry: registry,
      );
      await key(tester, LogicalKeyboardKey.keyA);
      final value = historyScope
          .read(clipboardHistoryControllerProvider)
          .entries
          .single;
      expect(await registry.paste(value), ClipboardPasteResult.inserted);
      await tester.pump();
      expect(retained, contains('# External'));
      expect(retained, contains('**Bold**'));
      expect(retained, contains('[linked](https://example.com)'));
      expect(retained, contains('- Item'));

      var plain = '';
      await mount(
        tester,
        'plain',
        'Target\n',
        (value) => plain = value,
        registry: registry,
      );
      await key(tester, LogicalKeyboardKey.keyA);
      expect(
        await registry.paste(current, mode: BusyMarkPasteMode.plainText),
        ClipboardPasteResult.inserted,
      );
      await tester.pump();
      expect(plain, contains('External'));
      expect(plain, contains('Bold and linked'));
      expect(plain, contains('Item'));
      expect(plain, isNot(contains('**Bold**')));
      expect(plain, isNot(contains('[linked]')));
    });

    testWidgets(
      'current HTML-only and malformed HTML use ordinary importer fallbacks',
      (tester) async {
        final service = _WysiwygHistoryClipboard(
          const RichClipboardData(
            html: '<h2>HTML only</h2><p><em>Supported</em></p>',
            generation: 33,
          ),
        );
        final historyScope = workspaceTestContainer(
          overrides: [
            localSettingsStoreProvider.overrideWithValue(
              _ClipboardMemorySettingsStore(),
            ),
            richClipboardServiceProvider.overrideWithValue(service),
            clipboardAssetInputServiceProvider.overrideWithValue(
              _ClipboardEmptyAssetInput(),
            ),
          ],
        );
        addTearDown(historyScope.dispose);
        final history = historyScope.read(
          clipboardHistoryControllerProvider.notifier,
        );
        final registry = BusyMarkClipboardInsertionRegistry();
        addTearDown(registry.dispose);

        await history.refreshCurrentClipboard();
        final htmlOnly = historyScope
            .read(clipboardHistoryControllerProvider)
            .currentClipboard!;
        var htmlOnlyResult = '';
        await mount(
          tester,
          'html-only-current',
          'Target\n',
          (value) => htmlOnlyResult = value,
          registry: registry,
        );
        await key(tester, LogicalKeyboardKey.keyA);
        expect(await registry.paste(htmlOnly), ClipboardPasteResult.inserted);
        await tester.pump();
        expect(htmlOnlyResult, contains('## HTML only'));
        expect(htmlOnlyResult, contains('*Supported*'));

        service.value = const RichClipboardData(
          html: '<not-valid><p>',
          text: 'Safe text alternative',
          generation: 34,
        );
        await history.refreshCurrentClipboard();
        final malformed = historyScope
            .read(clipboardHistoryControllerProvider)
            .currentClipboard!;
        var fallback = '';
        await mount(
          tester,
          'malformed-current',
          'Target\n',
          (value) => fallback = value,
          registry: registry,
        );
        await key(tester, LogicalKeyboardKey.keyA);
        expect(await registry.paste(malformed), ClipboardPasteResult.inserted);
        await tester.pump();
        expect(fallback, contains('Safe text alternative'));
      },
    );

    testWidgets(
      'external image history retains the bytes ingested before its dialog',
      (tester) async {
        final root = (await tester.runAsync(
          () => Directory.systemTemp.createTemp(
            'busymark-clipboard_image-snapshot-',
          ),
        ))!;
        addTearDown(() async {
          if (await root.exists()) await root.delete(recursive: true);
        });
        final original = base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
        );
        final replacement = Uint8List.fromList(original);
        replacement[replacement.length - 1] ^= 0xff;
        final sourceFile = File('${root.path}/original.png');
        await tester.runAsync(() => sourceFile.writeAsBytes(original));
        systemData = {'text': sourceFile.path};
        final historyScope = workspaceTestContainer(
          overrides: [
            localSettingsStoreProvider.overrideWithValue(
              _ClipboardMemorySettingsStore(),
            ),
          ],
        );
        addTearDown(historyScope.dispose);
        final history = historyScope.read(
          clipboardHistoryControllerProvider.notifier,
        );
        var changed = '';
        var published = false;
        await mount(
          tester,
          'image-snapshot',
          'Target\n',
          (value) => changed = value,
          onCaptured: history.retain,
          filePath: '${root.path}/target.md',
          assetWorkspaceKind: AssetWorkspaceKind.standalone,
          assetIngestionService: AssetIngestionService(
            hooks: AssetIngestionHooks(
              afterPublication: (_) async {
                published = true;
              },
            ),
          ),
        );

        await key(tester, LogicalKeyboardKey.keyV);
        await waitForImageIo(
          tester,
          () =>
              find.byKey(BusyMarkImageDialogKeys.submit).evaluate().isNotEmpty,
          operation: 'external image dialog',
          diagnostics: () =>
              'clipboard reads=$readCalls, published=$published, '
              'source exists=${sourceFile.existsSync()}, '
              'clipboard=$systemData, editor focus='
              '${tester.widget<TextField>(find.byType(TextField).first).focusNode?.hasFocus}',
        );
        expect(find.byKey(BusyMarkImageDialogKeys.submit), findsOneWidget);
        await tester.runAsync(() => sourceFile.writeAsBytes(replacement));
        await tester.tap(find.byKey(BusyMarkImageDialogKeys.submit));
        await tester.pumpAndSettle();

        expect(changed, contains('images/original.png'));
        final retainedEntries = historyScope
            .read(clipboardHistoryControllerProvider)
            .entries;
        expect(retainedEntries, hasLength(1));
        expect(retainedEntries.single.text, sourceFile.path);
        expect(retainedEntries.single.kind, BusyMarkClipboardContentKind.image);
        expect(retainedEntries.single.imageBytes, original);
        expect(
          await tester.runAsync(
            () => File('${root.path}/images/original.png').readAsBytes(),
          ),
          original,
        );

        final payload = retainedEntries.single;
        final replayDirectory = Directory('${root.path}/replay');
        await tester.runAsync(replayDirectory.create);
        final registry = BusyMarkClipboardInsertionRegistry();
        addTearDown(registry.dispose);
        var replayed = '';
        await mount(
          tester,
          'image-replay',
          'Target\n',
          (value) => replayed = value,
          registry: registry,
          filePath: '${replayDirectory.path}/target.md',
          assetWorkspaceKind: AssetWorkspaceKind.standalone,
        );
        final replay = registry.paste(payload);
        await waitForImageIo(
          tester,
          () =>
              find.byKey(BusyMarkImageDialogKeys.submit).evaluate().isNotEmpty,
          operation: 'history replay image dialog',
        );
        expect(find.byKey(BusyMarkImageDialogKeys.submit), findsOneWidget);
        await tester.tap(find.byKey(BusyMarkImageDialogKeys.submit));
        await tester.pumpAndSettle();
        expect(await replay, ClipboardPasteResult.inserted);
        expect(replayed, contains('images/original.png'));
        expect(
          await tester.runAsync(
            () => File(
              '${replayDirectory.path}/images/original.png',
            ).readAsBytes(),
          ),
          original,
        );

        await tester.runAsync(sourceFile.delete);
        final deletedReplayDirectory = Directory('${root.path}/deleted-replay');
        await tester.runAsync(deletedReplayDirectory.create);
        var deletedReplay = '';
        await mount(
          tester,
          'image-deleted-replay',
          'Target\n',
          (value) => deletedReplay = value,
          registry: registry,
          filePath: '${deletedReplayDirectory.path}/target.md',
          assetWorkspaceKind: AssetWorkspaceKind.standalone,
        );
        final replayAfterDelete = registry.paste(payload);
        await waitForImageIo(
          tester,
          () =>
              find.byKey(BusyMarkImageDialogKeys.submit).evaluate().isNotEmpty,
          operation: 'deleted-source image replay dialog',
        );
        expect(find.byKey(BusyMarkImageDialogKeys.submit), findsOneWidget);
        await tester.tap(find.byKey(BusyMarkImageDialogKeys.submit));
        await tester.pumpAndSettle();
        expect(await replayAfterDelete, ClipboardPasteResult.inserted);
        expect(deletedReplay, contains('images/original.png'));
        expect(
          await tester.runAsync(
            () => File(
              '${deletedReplayDirectory.path}/images/original.png',
            ).readAsBytes(),
          ),
          original,
        );

        final plainDirectory = Directory('${root.path}/plain');
        await tester.runAsync(plainDirectory.create);
        var plain = '';
        await mount(
          tester,
          'image-plain-replay',
          'Target\n',
          (value) => plain = value,
          registry: registry,
          filePath: '${plainDirectory.path}/target.md',
          assetWorkspaceKind: AssetWorkspaceKind.standalone,
        );
        final plainField = tester.widget<TextField>(
          find.byType(TextField).first,
        );
        plainField.controller!.selection = TextSelection(
          baseOffset: 0,
          extentOffset: plainField.controller!.text.length,
        );
        expect(
          await registry.paste(payload, mode: BusyMarkPasteMode.plainText),
          ClipboardPasteResult.inserted,
        );
        await tester.pump();
        // Plain text keeps the literal path in the editor; Markdown source
        // escapes underscores, including those in a caller's TMPDIR.
        expect(plain, '${sourceFile.path.replaceAll('_', r'\_')}\n');
        expect(
          tester
              .widget<TextField>(find.byType(TextField).first)
              .controller!
              .text,
          sourceFile.path,
        );
        expect(
          await tester.runAsync(
            () => Directory('${plainDirectory.path}/images').exists(),
          ),
          isFalse,
        );
      },
    );

    testWidgets('history panel path paste has one editor-owned retention write', (
      tester,
    ) async {
      final root = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('busymark-panel-path-retention-'),
      ))!;
      addTearDown(() async {
        if (await root.exists()) await root.delete(recursive: true);
      });
      final original = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
      );
      final sourceFile = File('${root.path}/panel.png');
      await tester.runAsync(() => sourceFile.writeAsBytes(original));
      final clipboard = _WysiwygHistoryClipboard(
        RichClipboardData(text: sourceFile.path, generation: 80),
      );
      final container = workspaceTestContainer(
        overrides: [
          localSettingsStoreProvider.overrideWithValue(
            _ClipboardMemorySettingsStore(),
          ),
          richClipboardServiceProvider.overrideWithValue(clipboard),
          clipboardAssetInputServiceProvider.overrideWithValue(
            _ClipboardEmptyAssetInput(),
          ),
        ],
      );
      addTearDown(container.dispose);
      final registry = container.read(clipboardInsertionRegistryProvider);
      final history = container.read(
        clipboardHistoryControllerProvider.notifier,
      );
      var changed = 'Target\n';
      var published = false;
      final document = _parser
          .parse(
            filePath: '${root.path}/target.md',
            source: changed,
            mode: MarkdownMode.writersideMarkdown,
          )
          .busyDocument;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: busyMarkLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Row(
                children: [
                  Expanded(
                    child: BusyMarkWysiwygEditor(
                      document: document,
                      onSourceChanged: (_, value) => changed = value,
                      clipboardService: RichClipboardService(),
                      clipboardInsertionRegistry: registry,
                      onClipboardCaptured: history.retain,
                      assetWorkspaceKind: AssetWorkspaceKind.standalone,
                      assetIngestionService: AssetIngestionService(
                        hooks: AssetIngestionHooks(
                          afterPublication: (_) async {
                            published = true;
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 320, child: ClipboardHistoryPanel()),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final editorField = find.widgetWithText(TextField, 'Target');
      await tester.tap(editorField);
      await tester.pump();
      expect(
        container.read(clipboardHistoryControllerProvider).entries,
        isEmpty,
      );

      final pathRow = find.text(sourceFile.path).first;
      await tester.tap(pathRow);
      await tester.pump();
      // This tests the panel's retention ownership, not its wall-clock double
      // tap interval. Keyboard activation remains deterministic under suite
      // load, which can exceed that interval between two tester.tap calls.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await waitForImageIo(
        tester,
        () => find.byKey(BusyMarkImageDialogKeys.submit).evaluate().isNotEmpty,
        operation: 'history panel image dialog',
        diagnostics: () {
          final state = container.read(clipboardHistoryControllerProvider);
          final payload = state.currentClipboard;
          return 'published=$published, source exists=${sourceFile.existsSync()}, '
              'history entries=${state.entries.length}, '
              'registry can paste=${payload == null ? null : registry.canPaste(payload, mode: BusyMarkPasteMode.normal)}';
        },
      );
      expect(find.byKey(BusyMarkImageDialogKeys.submit), findsOneWidget);
      await tester.tap(find.byKey(BusyMarkImageDialogKeys.submit));
      await tester.pumpAndSettle();

      expect(changed, contains('images/panel.png'));
      final entries = container
          .read(clipboardHistoryControllerProvider)
          .entries;
      expect(entries, hasLength(1));
      expect(entries.single.kind, BusyMarkClipboardContentKind.image);
      expect(entries.single.text, sourceFile.path);
      expect(entries.single.imageBytes, original);
    });

    testWidgets('raw HTML links and retained images survive history paste', (
      tester,
    ) async {
      final root = Directory.systemTemp.createTempSync(
        'busymark-raw-html-media-',
      );
      addTearDown(() => root.delete(recursive: true));
      final sourceDir = Directory('${root.path}/source')..createSync();
      final destinationDir = Directory('${root.path}/destination')
        ..createSync();
      final guide = File('${sourceDir.path}/guide with space.md')
        ..writeAsStringSync('# Guide');
      final sourcePath = '${sourceDir.path}/origin.md';
      final target = File('${destinationDir.path}/target.md');
      final image = File('${sourceDir.path}/diagram.svg');
      final bytes = utf8.encode(
        '<svg xmlns="http://www.w3.org/2000/svg" width="1" height="1"/>',
      );
      image.writeAsBytesSync(bytes);
      const authored =
          'Before\n\n<div><a href="guide%20with%20space.md#guide">'
          'Guide</a><img src="diagram.svg?v=a%26b#detail%202" alt="Diagram"></div>\n\nAfter\n';
      final captures = <BusyMarkClipboardCapture>[];
      await mount(
        tester,
        'raw-html-origin',
        authored,
        (_) {},
        filePath: sourcePath,
        workspaceRoot: root.path,
        onCaptured: captures.add,
      );
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyC);
      for (var attempt = 0; attempt < 100 && captures.isEmpty; attempt++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump();
      }

      final capture = captures.single;
      expect(capture.mediaBytes['diagram.svg?v=a%26b#detail%202'], bytes);
      final payload = BusyMarkClipboardPayload(
        id: 'wysiwyg-raw-html-history',
        acquiredAt: DateTime.utc(2026),
        kind: capture.kind,
        text: capture.text,
        html: capture.html,
        sourceText: capture.sourceText,
        richFragment: capture.richFragment,
        mediaBytes: capture.mediaBytes,
        mediaComplete: capture.mediaComplete,
      );
      // The retained clipboard must be sufficient after the original image disappears.
      image.deleteSync();
      final registry = BusyMarkClipboardInsertionRegistry();
      addTearDown(registry.dispose);
      var output = 'Target\n';
      await mount(
        tester,
        'raw-html-target',
        output,
        (value) => output = value,
        filePath: target.path,
        workspaceRoot: root.path,
        registry: registry,
        assetWorkspaceKind: AssetWorkspaceKind.markdownWorkspace,
      );
      await key(tester, LogicalKeyboardKey.keyA);
      expect(
        await tester.runAsync(() => registry.paste(payload)),
        ClipboardPasteResult.inserted,
      );
      target.writeAsStringSync(output);

      final reopened = _parser
          .parse(filePath: target.path, source: target.readAsStringSync())
          .busyDocument;
      final raw = reopened.blocks.singleWhere(
        (b) => b.kind == BusyBlockKind.htmlBlock,
      );
      expect(
        raw.rawSource,
        contains('href="../source/guide%20with%20space.md#guide"'),
      );
      expect(
        raw.rawSource,
        contains('src="../images/diagram.svg?v=a%26b#detail%202"'),
      );
      expect(
        Uri.file(
          target.path,
        ).resolve('../source/guide%20with%20space.md').toFilePath(),
        guide.path,
      );
      expect(File('${root.path}/images/diagram.svg').readAsBytesSync(), bytes);
    });

    testWidgets('copied local video can be pasted from history in Editor', (
      tester,
    ) async {
      final root = (await tester.runAsync(
        () =>
            Directory.systemTemp.createTemp('busymark-wysiwyg-history-video-'),
      ))!;
      addTearDown(() async {
        if (await root.exists()) await root.delete(recursive: true);
      });
      final video = Uint8List.fromList([
        0,
        0,
        0,
        20,
        ...ascii.encode('ftypmp42'),
        0,
        0,
        0,
        0,
      ]);
      await tester.runAsync(
        () => File('${root.path}/clip.mp4').writeAsBytes(video),
      );
      final captures = <BusyMarkClipboardCapture>[];
      await mount(
        tester,
        'video-origin',
        'Before\n\n<video src="clip.mp4" title="Local clip"/>\n\nAfter\n',
        (_) {},
        onCaptured: captures.add,
        filePath: '${root.path}/origin.md',
        workspaceRoot: root.path,
        assetWorkspaceKind: AssetWorkspaceKind.markdownWorkspace,
      );
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyC);
      for (var attempt = 0; attempt < 100 && captures.isEmpty; attempt++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump();
      }

      expect(captures, hasLength(1));
      expect(captures.single.mediaComplete, isTrue);
      expect(captures.single.mediaBytes['clip.mp4'], video);
      final payload = BusyMarkClipboardPayload(
        id: 'wysiwyg-video-history',
        acquiredAt: DateTime.utc(2026),
        kind: captures.single.kind,
        text: captures.single.text,
        sourceText: captures.single.sourceText,
        html: captures.single.html,
        richFragment: captures.single.richFragment,
        mediaBytes: captures.single.mediaBytes,
        mediaComplete: captures.single.mediaComplete,
      );
      final registry = BusyMarkClipboardInsertionRegistry();
      addTearDown(registry.dispose);
      var changed = '';
      await mount(
        tester,
        'video-destination',
        'Target\n',
        (value) => changed = value,
        registry: registry,
        filePath: '${root.path}/target.md',
        workspaceRoot: root.path,
        assetWorkspaceKind: AssetWorkspaceKind.markdownWorkspace,
      );
      await key(tester, LogicalKeyboardKey.keyA);

      expect(registry.canPaste(payload), isTrue);
      expect(
        await tester.runAsync(() => registry.paste(payload)),
        ClipboardPasteResult.inserted,
      );
      await tester.pump();
      expect(changed, contains('<video src="images/clip.mp4"'));
      expect(
        await tester.runAsync(
          () => File('${root.path}/images/clip.mp4').readAsBytes(),
        ),
        video,
      );
    });

    testWidgets(
      'video and poster survive cross-directory clipboard history paste',
      (tester) async {
        final root = Directory.systemTemp.createTempSync(
          'busymark-video-poster-',
        );
        addTearDown(() => root.delete(recursive: true));
        final from = Directory('${root.path}/origin')..createSync();
        final to = Directory('${root.path}/destination')..createSync();
        final video = Uint8List.fromList([
          0,
          0,
          0,
          20,
          ...ascii.encode('ftypmp42'),
          0,
          0,
          0,
          0,
        ]);
        final png = base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
        );
        final clip = File('${from.path}/clip.mp4')..writeAsBytesSync(video);
        final poster = File('${from.path}/poster.png')..writeAsBytesSync(png);
        final historyScope = workspaceTestContainer(
          overrides: [
            localSettingsStoreProvider.overrideWithValue(
              _ClipboardMemorySettingsStore(),
            ),
          ],
        );
        addTearDown(historyScope.dispose);
        final captures = <BusyMarkClipboardCapture>[];
        await mount(
          tester,
          'video-with-poster',
          'Before\n\n'
              "<video src=\"clip.mp4?v=2#t=4\" preview-src='poster.png?v=a%26b#detail%202'/>"
              '\n\nAfter\n',
          (_) {},
          onCaptured: (capture) {
            captures.add(capture);
            historyScope
                .read(clipboardHistoryControllerProvider.notifier)
                .retain(capture);
          },
          filePath: '${from.path}/origin.md',
          workspaceRoot: root.path,
        );
        await key(tester, LogicalKeyboardKey.keyA);
        await key(tester, LogicalKeyboardKey.keyA);
        await key(tester, LogicalKeyboardKey.keyC, startsRealIo: true);
        await waitForImageIo(
          tester,
          () => captures.isNotEmpty,
          operation: 'video and poster capture',
        );
        final capture = captures.single;
        expect(capture.mediaBytes['clip.mp4?v=2#t=4'], video);
        expect(capture.mediaBytes['poster.png?v=a%26b#detail%202'], png);
        clip.deleteSync();
        poster.deleteSync();
        final payload = historyScope
            .read(clipboardHistoryControllerProvider)
            .entries
            .single;
        final registry = BusyMarkClipboardInsertionRegistry();
        addTearDown(registry.dispose);
        final path = '${to.path}/target.md';
        var source = 'Target\n';
        await mount(
          tester,
          'video-poster-target',
          source,
          (value) => source = value,
          registry: registry,
          filePath: path,
          workspaceRoot: root.path,
          assetWorkspaceKind: AssetWorkspaceKind.markdownWorkspace,
        );
        await key(tester, LogicalKeyboardKey.keyA);
        expect(
          await tester.runAsync(() => registry.paste(payload)),
          ClipboardPasteResult.inserted,
        );
        final saved = await tester.runAsync(() async {
          await File(path).writeAsString('Target\n');
          final workspace = await DocumentHistoryHarness.create(path: path);
          try {
            workspace.controller.updateActiveText(source);
            expect(await workspace.controller.saveActive(), isTrue);
          } finally {
            workspace.dispose();
          }
          final reopened = await DocumentHistoryHarness.create(path: path);
          try {
            return reopened.buffer.text;
          } finally {
            reopened.dispose();
          }
        });
        final document = _parser
            .parse(
              filePath: path,
              source: saved!,
              mode: MarkdownMode.writersideMarkdown,
            )
            .busyDocument;
        final attrs = document.blocks
            .singleWhere((b) => b.kind == BusyBlockKind.video)
            .attributes;
        expect(attrs['src'], '../images/clip.mp4?v=2#t=4');
        expect(attrs['preview-src'], '../images/poster.png?v=a%26b#detail%202');
        for (final (key, expected) in [('src', video), ('preview-src', png)]) {
          final local = Uri.file(
            path,
          ).resolve(attrs[key]!).replace(query: '', fragment: '');
          expect(
            File(
              Uri(scheme: 'file', path: local.path).toFilePath(),
            ).readAsBytesSync(),
            expected,
          );
        }

        final staleDirectory = Directory('${root.path}/stale')..createSync();
        final published = <IngestedAsset>[];
        final rolledBack = <IngestedAsset>[];
        final resume = Completer<void>();
        addTearDown(() {
          if (!resume.isCompleted) resume.complete();
        });
        var staleSource = 'Target\n';
        await mount(
          tester,
          'stale-video-poster-target',
          staleSource,
          (value) => staleSource = value,
          registry: registry,
          filePath: '${staleDirectory.path}/target.md',
          assetWorkspaceKind: AssetWorkspaceKind.standalone,
          assetIngestionService: AssetIngestionService(
            hooks: AssetIngestionHooks(
              afterPublication: (asset) async {
                published.add(asset);
                if (published.length == 2) await resume.future;
              },
              afterRollback: (asset) async => rolledBack.add(asset),
            ),
          ),
        );
        await key(tester, LogicalKeyboardKey.keyA);
        ClipboardPasteResult? staleResult;
        unawaited(registry.paste(payload).then((value) => staleResult = value));
        await waitForImageIo(
          tester,
          () => published.length == 2,
          operation: 'video and poster published before target changes',
        );
        final controller = tester
            .widget<TextField>(find.byType(TextField).first)
            .controller!;
        controller.selection = const TextSelection.collapsed(offset: 2);
        resume.complete();
        await waitForImageIo(
          tester,
          () => staleResult != null,
          operation: 'stale video and poster paste rolls back',
        );
        expect(staleResult, ClipboardPasteResult.staleTarget);
        expect(staleSource, 'Target\n');
        expect(
          rolledBack.map((asset) => asset.absolutePath),
          unorderedEquals(published.map((asset) => asset.absolutePath)),
        );
        expect(
          published.every((asset) => !File(asset.absolutePath).existsSync()),
          isTrue,
        );
      },
    );

    testWidgets('image paste cancellation is terminal and cleans new assets', (
      tester,
    ) async {
      final root = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('busymark-image-cancel-'),
      ))!;
      addTearDown(() async {
        if (await root.exists()) await root.delete(recursive: true);
      });
      final png = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
      );
      final source = File('${root.path}/source.png');
      await tester.runAsync(() => source.writeAsBytes(png));
      final publishedAssets = <IngestedAsset>[];
      final committedAssets = <IngestedAsset>[];
      final rolledBackAssets = <IngestedAsset>[];
      final completedRollbacks = <IngestedAsset>[];
      final ingestion = AssetIngestionService(
        hooks: AssetIngestionHooks(
          afterPublication: (asset) async => publishedAssets.add(asset),
          beforeCommit: (asset) async => committedAssets.add(asset),
          beforeRollback: (asset) async => rolledBackAssets.add(asset),
          afterRollback: (asset) async => completedRollbacks.add(asset),
        ),
      );

      Future<void> waitForDialog() async {
        await waitForImageIo(
          tester,
          () =>
              find.byKey(BusyMarkImageDialogKeys.cancel).evaluate().isNotEmpty,
          operation: 'image cancellation dialog',
        );
        expect(find.byKey(BusyMarkImageDialogKeys.cancel), findsOneWidget);
      }

      Future<void> expectNoPublishedAsset(String directory) async {
        final images = Directory('$directory/images');
        final entries = await tester.runAsync(
          () async => await images.exists()
              ? images.list().where((entity) => entity is File).toList()
              : const <FileSystemEntity>[],
        );
        expect(entries, isEmpty);
      }

      Future<void> waitForRollbackCount(int count) async {
        await waitForImageIo(
          tester,
          () => completedRollbacks.length >= count,
          operation: 'image rollback count $count',
        );
        expect(completedRollbacks, hasLength(count));
      }

      systemData = {'text': source.path};
      final pathCaptures = <BusyMarkClipboardCapture>[];
      var pathResult = 'Target\n';
      await mount(
        tester,
        'path-cancel',
        pathResult,
        (value) => pathResult = value,
        onCaptured: pathCaptures.add,
        filePath: '${root.path}/path.md',
        assetWorkspaceKind: AssetWorkspaceKind.standalone,
        assetIngestionService: ingestion,
      );
      await key(tester, LogicalKeyboardKey.keyV);
      await waitForDialog();
      await tester.tap(find.byKey(BusyMarkImageDialogKeys.cancel));
      await tester.pumpAndSettle();
      await waitForRollbackCount(1);
      expect(pathResult, 'Target\n');
      expect(pathCaptures, isEmpty);
      expect(publishedAssets, hasLength(1));
      expect(committedAssets, isEmpty);
      expect(rolledBackAssets, hasLength(1));
      expect(publishedAssets.last.publicationId, isNotNull);
      expect(rolledBackAssets.last, same(publishedAssets.last));
      await expectNoPublishedAsset(root.path);

      final nativeDirectory = Directory('${root.path}/native')..createSync();
      systemData = {'generation': 71};
      var nativeResult = 'Target\n';
      await mount(
        tester,
        'native-cancel',
        nativeResult,
        (value) => nativeResult = value,
        filePath: '${nativeDirectory.path}/target.md',
        assetWorkspaceKind: AssetWorkspaceKind.standalone,
        assetInputService: _ClipboardImageAssetInput(png),
        assetIngestionService: ingestion,
      );
      await key(tester, LogicalKeyboardKey.keyV);
      await waitForDialog();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await waitForRollbackCount(2);
      expect(nativeResult, 'Target\n');
      await expectNoPublishedAsset(nativeDirectory.path);

      final historyDirectory = Directory('${root.path}/history')..createSync();
      final registry = BusyMarkClipboardInsertionRegistry();
      addTearDown(registry.dispose);
      final historyCaptures = <BusyMarkClipboardCapture>[];
      var historyResult = 'Target\n';
      await mount(
        tester,
        'history-cancel',
        historyResult,
        (value) => historyResult = value,
        registry: registry,
        onCaptured: historyCaptures.add,
        filePath: '${historyDirectory.path}/target.md',
        assetWorkspaceKind: AssetWorkspaceKind.standalone,
        assetIngestionService: ingestion,
      );
      ClipboardPasteResult? pasteResult;
      registry
          .paste(
            BusyMarkClipboardPayload(
              id: 'cancel-image-history',
              acquiredAt: DateTime.utc(2026),
              kind: BusyMarkClipboardContentKind.image,
              text: source.path,
              imageBytes: png,
              imageMimeType: 'image/png',
              imageDisplayName: 'source.png',
              external: true,
            ),
          )
          .then((value) => pasteResult = value);
      await waitForDialog();
      await tester.tap(find.byKey(BusyMarkImageDialogKeys.cancel));
      await tester.pumpAndSettle();
      await waitForImageIo(
        tester,
        () => pasteResult != null,
        operation: 'cancelled history paste result',
      );
      expect(pasteResult, ClipboardPasteResult.cancelled);
      await waitForRollbackCount(3);
      expect(historyResult, 'Target\n');
      expect(historyCaptures, isEmpty);
      await expectNoPublishedAsset(historyDirectory.path);
    });

    testWidgets('image picker alternatives stay provisional until acceptance', (
      tester,
    ) async {
      final root = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('busymark-image-alternatives-'),
      ))!;
      addTearDown(() async {
        if (await root.exists()) await root.delete(recursive: true);
      });
      final base = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
      );
      final files = <File>[];
      for (final (index, name) in ['a.png', 'b.png', 'c.png'].indexed) {
        final bytes = Uint8List.fromList(base)..[base.length - 1] ^= index;
        final file = File('${root.path}/$name');
        await tester.runAsync(() => file.writeAsBytes(bytes));
        files.add(file);
      }
      final published = <IngestedAsset>[];
      final committed = <IngestedAsset>[];
      final rolledBack = <IngestedAsset>[];
      final reserved = <String>[];
      final ingestion = AssetIngestionService(
        hooks: AssetIngestionHooks(
          afterDestinationReserved: (path) async {
            reserved.add(path);
          },
          afterPublication: (asset) async {
            published.add(asset);
          },
          beforeCommit: (asset) async => committed.add(asset),
          afterRollback: (asset) async => rolledBack.add(asset),
        ),
      );
      const pickerChannel = MethodChannel('plugins.flutter.io/file_selector');
      final picks = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        pickerChannel,
        (_) async => [picks.removeAt(0)],
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          pickerChannel,
          null,
        ),
      );

      Future<void> waitForCount(List<Object> values, int count) async {
        await waitForImageIo(
          tester,
          () => values.length >= count,
          operation: 'image publication/rollback count $count',
          diagnostics: () {
            final fields = find.byType(TextField);
            final focused = fields.evaluate().isEmpty
                ? null
                : tester.widget<TextField>(fields.first).focusNode?.hasFocus;
            return 'clipboard reads=$readCalls, reserved=${reserved.length}, '
                'published=${published.length}, committed=${committed.length}, '
                'rolled back=${rolledBack.length}, editor focus=$focused, '
                'clipboard=$systemData';
          },
        );
        expect(values.length, greaterThanOrEqualTo(count));
      }

      Future<void> waitForDialog() async {
        await waitForImageIo(
          tester,
          () =>
              find.byKey(BusyMarkImageDialogKeys.choose).evaluate().isNotEmpty,
          operation: 'image alternatives dialog',
        );
        expect(find.byKey(BusyMarkImageDialogKeys.choose), findsOneWidget);
      }

      Future<void> chooseImage(File file, int publicationCount) async {
        final commitsBefore = committed.length;
        picks.add(file.path);
        await tester.runAsync(
          () => tester.tap(find.byKey(BusyMarkImageDialogKeys.choose)),
        );
        await waitForCount(published, publicationCount);
        final sourceField = find.descendant(
          of: find.byKey(BusyMarkImageDialogKeys.source),
          matching: find.byType(TextField),
        );
        await waitForImageIo(
          tester,
          () =>
              tester.widget<TextField>(sourceField).controller!.text ==
              published.last.markdownPath,
          operation: 'selected image reflected in dialog',
        );
        expect(committed, hasLength(commitsBefore));
      }

      systemData = {'text': files[0].path};
      var result = 'Target\n';
      await mount(
        tester,
        'alternative-cancel',
        result,
        (source) => result = source,
        filePath: '${root.path}/cancel.md',
        assetWorkspaceKind: AssetWorkspaceKind.standalone,
        assetIngestionService: ingestion,
      );
      await key(tester, LogicalKeyboardKey.keyV, startsRealIo: true);
      await waitForCount(published, 1);
      await waitForDialog();
      await chooseImage(files[1], 2);
      await tester.tap(find.byKey(BusyMarkImageDialogKeys.cancel));
      await tester.pumpAndSettle();
      await waitForCount(rolledBack, 2);
      expect(result, 'Target\n');
      expect(committed, isEmpty);

      final acceptedDirectory = Directory('${root.path}/accepted')
        ..createSync();
      systemData = {'text': files[0].path};
      await mount(
        tester,
        'alternative-accept',
        result,
        (source) => result = source,
        filePath: '${acceptedDirectory.path}/target.md',
        assetWorkspaceKind: AssetWorkspaceKind.standalone,
        assetIngestionService: ingestion,
      );
      await key(tester, LogicalKeyboardKey.keyV, startsRealIo: true);
      await waitForCount(published, 3);
      await waitForDialog();
      await chooseImage(files[1], 4);
      await chooseImage(files[2], 5);
      await tester.tap(find.byKey(BusyMarkImageDialogKeys.submit));
      await tester.pumpAndSettle();
      await waitForCount(committed, 1);
      await waitForCount(rolledBack, 4);

      expect(result, contains('images/c.png'));
      expect(p.basename(committed.single.absolutePath), 'c.png');
      final remaining = await tester.runAsync(
        () => Directory('${acceptedDirectory.path}/images')
            .list()
            .where((entity) => entity is File)
            .map((entity) => p.basename(entity.path))
            .toList(),
      );
      expect(remaining, ['c.png']);

      final invalidDirectory = Directory('${root.path}/invalid')..createSync();
      result = 'Target\n';
      systemData = {'text': files[0].path};
      await mount(
        tester,
        'alternative-invalid',
        result,
        (source) => result = source,
        filePath: '${invalidDirectory.path}/target.md',
        assetWorkspaceKind: AssetWorkspaceKind.standalone,
        assetIngestionService: ingestion,
      );
      await key(tester, LogicalKeyboardKey.keyV, startsRealIo: true);
      await waitForCount(published, 6);
      await waitForDialog();
      await chooseImage(files[1], 7);
      final destination = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Target'),
      );
      destination.controller!.value = const TextEditingValue(
        text: 'Changed',
        selection: TextSelection.collapsed(offset: 7),
      );
      await tester.pump();
      await tester.tap(find.byKey(BusyMarkImageDialogKeys.submit));
      await tester.pumpAndSettle();
      await waitForCount(rolledBack, 6);
      expect(result, 'Target\n');
      expect(committed, hasLength(1));
      final invalidFiles = await tester.runAsync(
        () => Directory(
          '${invalidDirectory.path}/images',
        ).list().where((entity) => entity is File).toList(),
      );
      expect(invalidFiles, isEmpty);
    });

    testWidgets(
      'image finalization failure preserves the inserted reference and file',
      (tester) async {
        final root = (await tester.runAsync(
          () => Directory.systemTemp.createTemp('busymark-image-finalization-'),
        ))!;
        addTearDown(() async {
          if (await root.exists()) await root.delete(recursive: true);
        });
        final source = File('${root.path}/source.png');
        await tester.runAsync(
          () => source.writeAsBytes(
            base64Decode(
              'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
            ),
          ),
        );
        final published = <IngestedAsset>[];
        var commitAttempts = 0;
        var rollbacks = 0;
        final ingestion = AssetIngestionService(
          hooks: AssetIngestionHooks(
            afterPublication: (asset) async => published.add(asset),
            beforeCommit: (_) async {
              commitAttempts += 1;
              throw const FileSystemException('injected finalization failure');
            },
            afterRollback: (_) async => rollbacks += 1,
          ),
        );
        systemData = {'text': source.path};
        var result = 'Target\n';
        await mount(
          tester,
          'image-finalization-failure',
          result,
          (value) => result = value,
          filePath: '${root.path}/target.md',
          assetWorkspaceKind: AssetWorkspaceKind.standalone,
          assetIngestionService: ingestion,
          hostToasts: true,
        );
        final l10n = AppLocalizations.of(
          tester.element(find.byType(BusyMarkWysiwygEditor)),
        );
        await key(tester, LogicalKeyboardKey.keyV);
        await waitForImageIo(
          tester,
          () =>
              find.byKey(BusyMarkImageDialogKeys.submit).evaluate().isNotEmpty,
          operation: 'finalization image dialog',
        );
        await tester.tap(find.byKey(BusyMarkImageDialogKeys.submit));
        await waitForImageIo(
          tester,
          () => find.text(l10n.clipboardUnavailable).evaluate().isNotEmpty,
          operation: 'failed image commit reported to the user',
        );

        expect(commitAttempts, 1);
        expect(rollbacks, 0);
        expect(published, hasLength(1));
        expect(
          RegExp(
            RegExp.escape(published.single.markdownPath),
          ).allMatches(result),
          hasLength(1),
        );
        expect(
          await tester.runAsync(
            () => File(published.single.absolutePath).readAsBytes(),
          ),
          await tester.runAsync(source.readAsBytes),
        );
        final pending = await tester.runAsync(
          () => Directory('${root.path}/images/.busymark-asset-transactions')
              .list()
              .where(
                (entity) =>
                    entity is File && !entity.path.endsWith('directory.lock'),
              )
              .toList(),
        );
        expect(pending, hasLength(1));
        final recordSource = await tester.runAsync(
          () => File(pending!.single.path).readAsString(),
        );
        final record = jsonDecode(recordSource!) as Map<String, dynamic>;
        expect(record['publicationToken'], published.single.publicationId);
        expect(
          record['finalFilename'],
          p.basename(published.single.absolutePath),
        );
      },
    );

    testWidgets(
      'native and history image filesystem failures are handled outcomes',
      (tester) async {
        final png = base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
        );
        final ingestion = _FileSystemFailingAssetIngestionService();
        final historyScope = workspaceTestContainer(
          overrides: [
            localSettingsStoreProvider.overrideWithValue(
              _ClipboardMemorySettingsStore(),
            ),
          ],
        );
        addTearDown(historyScope.dispose);
        final history = historyScope.read(
          clipboardHistoryControllerProvider.notifier,
        );
        final transactions = <String>[];
        var result = 'Target\n';
        systemData = {'generation': 801};
        await mount(
          tester,
          'native-filesystem-failure',
          result,
          (value) => result = value,
          onCaptured: history.retain,
          assetInputService: _ClipboardImageAssetInput(png),
          assetIngestionService: ingestion,
          onTransactionalSourceChanged: (_, source, _) =>
              transactions.add(source),
          hostToasts: true,
        );

        await key(tester, LogicalKeyboardKey.keyV);
        await tester.pump();

        expect(result, 'Target\n');
        expect(transactions, isEmpty);
        expect(
          historyScope.read(clipboardHistoryControllerProvider).entries,
          isEmpty,
        );
        expect(
          find.text(
            'The current clipboard content is unavailable or unsupported.',
          ),
          findsWidgets,
        );
        expect(find.byKey(BusyMarkImageDialogKeys.submit), findsNothing);

        final registry = BusyMarkClipboardInsertionRegistry();
        addTearDown(registry.dispose);
        await mount(
          tester,
          'history-filesystem-failure',
          result,
          (value) => result = value,
          registry: registry,
          onCaptured: history.retain,
          assetIngestionService: ingestion,
          onTransactionalSourceChanged: (_, source, _) =>
              transactions.add(source),
          hostToasts: true,
        );
        final pasteResult = await registry.paste(
          BusyMarkClipboardPayload(
            id: 'filesystem-image-history',
            acquiredAt: DateTime.utc(2026),
            kind: BusyMarkClipboardContentKind.image,
            imageBytes: png,
            imageMimeType: 'image/png',
            imageDisplayName: 'failure.png',
            external: true,
          ),
        );
        await tester.pump();

        expect(pasteResult, ClipboardPasteResult.unsupported);
        expect(result, 'Target\n');
        expect(transactions, isEmpty);
        expect(
          historyScope.read(clipboardHistoryControllerProvider).entries,
          isEmpty,
        );
        expect(
          find.text(
            'The current clipboard content is unavailable or unsupported.',
          ),
          findsWidgets,
        );
        expect(ingestion.calls, 2);
      },
    );

    testWidgets(
      'plain history paste replaces a document selection ending at a non-field block',
      (tester) async {
        final registry = BusyMarkClipboardInsertionRegistry();
        addTearDown(registry.dispose);
        var result = 'First\n\n---\n';
        await mount(
          tester,
          'plain-document-selection',
          result,
          (value) => result = value,
          registry: registry,
          initialSessionFor: (document) => WysiwygEditorSessionState(
            activeBlockId: document.blocks.first.id,
            anchorBlockId: document.blocks.first.id,
            anchorOffset: 0,
            extentBlockId: document.blocks.last.id,
            extentOffset: document.blocks.last.plainText.length,
          ),
        );

        expect(
          await registry.paste(
            BusyMarkClipboardPayload(
              id: 'plain-document-selection-payload',
              acquiredAt: DateTime.utc(2026),
              kind: BusyMarkClipboardContentKind.text,
              text: 'Replacement',
            ),
            mode: BusyMarkPasteMode.plainText,
          ),
          ClipboardPasteResult.inserted,
        );
        await tester.pump();
        expect(result, 'Replacement\n');
      },
    );

    testWidgets('image history follows table and multi-block destinations', (
      tester,
    ) async {
      final root = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('busymark-image-routing-'),
      ))!;
      addTearDown(() async {
        if (await root.exists()) await root.delete(recursive: true);
      });
      final png = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
      );
      final payload = BusyMarkClipboardPayload(
        id: 'routed-image',
        acquiredAt: DateTime.utc(2026),
        kind: BusyMarkClipboardContentKind.image,
        imageBytes: png,
        imageMimeType: 'image/png',
        imageDisplayName: 'routed.png',
      );
      final registry = BusyMarkClipboardInsertionRegistry();
      addTearDown(registry.dispose);

      Future<void> submitImage() async {
        await waitForImageIo(
          tester,
          () =>
              find.byKey(BusyMarkImageDialogKeys.submit).evaluate().isNotEmpty,
          operation: 'history image dialog',
        );
        expect(find.byKey(BusyMarkImageDialogKeys.submit), findsOneWidget);
        await tester.tap(find.byKey(BusyMarkImageDialogKeys.submit));
        await tester.pumpAndSettle();
      }

      var tableResult = '| H |\n| --- |\n| Cell |\n';
      await mount(
        tester,
        'table-image-routing',
        tableResult,
        (value) => tableResult = value,
        registry: registry,
        filePath: '${root.path}/table.md',
        assetWorkspaceKind: AssetWorkspaceKind.standalone,
      );
      final cell = tester
          .widgetList<TextField>(find.byType(TextField))
          .singleWhere((field) => field.controller?.text == 'Cell');
      cell.focusNode!.requestFocus();
      cell.controller!.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 4,
      );
      await tester.pump();
      late Future<ClipboardPasteResult> tablePaste;
      await tester.runAsync(() async {
        tablePaste = registry.paste(payload);
      });
      await submitImage();
      expect(
        await tester.runAsync(() => tablePaste),
        ClipboardPasteResult.inserted,
      );
      expect(tableResult, contains('![Image](images/routed.png)'));
      expect(tableResult, contains('| H |'));
      await key(tester, LogicalKeyboardKey.keyZ);
      expect(tableResult, '| H |\n| --- |\n| Cell |\n');

      final multiDirectory = Directory('${root.path}/multi')..createSync();
      var multiResult = 'First\n\nSecond\n';
      await mount(
        tester,
        'multi-image-routing',
        multiResult,
        (value) => multiResult = value,
        registry: registry,
        filePath: '${multiDirectory.path}/target.md',
        assetWorkspaceKind: AssetWorkspaceKind.standalone,
      );
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyA);
      late Future<ClipboardPasteResult> multiPaste;
      await tester.runAsync(() async {
        multiPaste = registry.paste(payload);
      });
      await submitImage();
      expect(
        await tester.runAsync(() => multiPaste),
        ClipboardPasteResult.inserted,
      );
      expect(multiResult, contains('![Image](images/routed.png)'));
      expect(multiResult, isNot(contains('First')));
      expect(multiResult, isNot(contains('Second')));
      await key(tester, LogicalKeyboardKey.keyZ);
      expect(multiResult, 'First\n\nSecond\n');
    });

    testWidgets('Ctrl+Shift+V pastes only interoperable plain text', (
      tester,
    ) async {
      await copyAll(tester);
      var result = 'Target\n';
      await mount(tester, 'destination', result, (value) => result = value);
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyV, shift: true);
      expect(result, contains('Issues'));
      expect(result, isNot(contains('# Issues')));
      expect(result, isNot(contains('**')));
      expect(readCalls, 1);
    });

    testWidgets('plain paste never probes or ingests an existing image path', (
      tester,
    ) async {
      final root = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('busymark-plain-path-'),
      ))!;
      addTearDown(() async {
        if (await root.exists()) await root.delete(recursive: true);
      });
      final image = File('${root.path}/image_path.png');
      await tester.runAsync(() => image.writeAsBytes([1, 2, 3]));
      systemData = {'text': image.path};
      final ingestion = _CountingAssetIngestionService();
      var result = 'Target\n';
      await mount(
        tester,
        'plain-image-path',
        result,
        (value) => result = value,
        filePath: '${root.path}/target.md',
        assetWorkspaceKind: AssetWorkspaceKind.standalone,
        assetIngestionService: ingestion,
      );
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyV, shift: true);

      expect(result, '${image.path.replaceAll('_', r'\_')}\n');
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        image.path,
      );
      expect(ingestion.fileCalls, 0);
      expect(ingestion.byteCalls, 0);
      expect(find.byKey(BusyMarkImageDialogKeys.submit), findsNothing);
    });

    testWidgets('failed clipboard write leaves cut selection intact', (
      tester,
    ) async {
      var result = _source;
      await mount(tester, 'origin', _source, (value) => result = value);
      await key(tester, LogicalKeyboardKey.keyA);
      await key(tester, LogicalKeyboardKey.keyA);
      failWrite = true;
      await key(tester, LogicalKeyboardKey.keyX);
      expect(result, _source);
      expect(systemData, isEmpty);
    });

    testWidgets('paste does not edit a destination changed during the read', (
      tester,
    ) async {
      systemData = {'text': 'Pasted', 'html': '<p><b>Pasted</b></p>'};
      var result = 'Target\n';
      await mount(tester, 'destination', result, (value) => result = value);
      readGate = Completer<void>();
      await key(tester, LogicalKeyboardKey.keyV);
      await tester.enterText(find.byType(TextField).first, 'Changed');
      readGate!.complete();
      await tester.pumpAndSettle();
      expect(result, 'Changed\n');
    });

    testWidgets('Editor paste preserves composition before and during reads', (
      tester,
    ) async {
      systemData = {'text': 'Pasted'};
      var result = 'Target\n';
      final registry = BusyMarkClipboardInsertionRegistry();
      addTearDown(registry.dispose);
      final captures = <BusyMarkClipboardCapture>[];
      await mount(
        tester,
        'composing-editor',
        result,
        (value) => result = value,
        registry: registry,
        onCaptured: captures.add,
      );
      var field = tester.widget<TextField>(find.byType(TextField).first);
      field.controller!.value = const TextEditingValue(
        text: 'Target',
        selection: TextSelection.collapsed(offset: 1),
        composing: TextRange(start: 0, end: 1),
      );
      final readsBefore = readCalls;
      await key(tester, LogicalKeyboardKey.keyV);
      expect(readCalls, readsBefore);
      expect(
        field.controller!.value.composing,
        const TextRange(start: 0, end: 1),
      );
      expect(result, 'Target\n');
      expect(
        await registry.paste(
          BusyMarkClipboardPayload(
            id: 'composing-history',
            acquiredAt: DateTime.utc(2026),
            kind: BusyMarkClipboardContentKind.text,
            text: 'History',
            external: true,
          ),
        ),
        ClipboardPasteResult.unavailable,
      );
      expect(captures, isEmpty);

      field.controller!.value = const TextEditingValue(
        text: 'Target',
        selection: TextSelection.collapsed(offset: 1),
      );
      readGate = Completer<void>();
      await key(tester, LogicalKeyboardKey.keyV);
      field = tester.widget<TextField>(find.byType(TextField).first);
      field.controller!.value = const TextEditingValue(
        text: 'Target',
        selection: TextSelection.collapsed(offset: 1),
        composing: TextRange(start: 0, end: 1),
      );
      readGate!.complete();
      await tester.pumpAndSettle();
      expect(result, 'Target\n');
      expect(
        field.controller!.value.composing,
        const TextRange(start: 0, end: 1),
      );
      expect(captures, isEmpty);
    });

    testWidgets('table-cell paste shortcut is consumed during composition', (
      tester,
    ) async {
      systemData = {'text': 'Pasted'};
      var result = '| A |\n| --- |\n| Cell |\n';
      await mount(tester, 'composing-cell', result, (value) => result = value);
      final cell = tester
          .widgetList<TextField>(find.byType(TextField))
          .where((field) => field.controller is BusyMarkWysiwygTextController)
          .last;
      cell.focusNode!.requestFocus();
      cell.controller!.value = const TextEditingValue(
        text: 'Cell',
        selection: TextSelection.collapsed(offset: 1),
        composing: TextRange(start: 0, end: 1),
      );
      final readsBefore = readCalls;
      await key(tester, LogicalKeyboardKey.keyV);
      expect(readCalls, readsBefore);
      expect(result, '| A |\n| --- |\n| Cell |\n');
      expect(
        cell.controller!.value.composing,
        const TextRange(start: 0, end: 1),
      );
    });

    testWidgets(
      'composition starting during image ingestion invalidates and cleans paste',
      (tester) async {
        final root = (await tester.runAsync(
          () => Directory.systemTemp.createTemp(
            'busymark-composing-image-paste-',
          ),
        ))!;
        addTearDown(() async {
          if (await root.exists()) await root.delete(recursive: true);
        });
        final ingestion = _DelayedAssetIngestionService();
        final registry = BusyMarkClipboardInsertionRegistry();
        addTearDown(registry.dispose);
        final captures = <BusyMarkClipboardCapture>[];
        var result = 'Target\n';
        await mount(
          tester,
          'composing-image-paste',
          result,
          (value) => result = value,
          registry: registry,
          onCaptured: captures.add,
          filePath: '${root.path}/target.md',
          assetWorkspaceKind: AssetWorkspaceKind.standalone,
          assetIngestionService: ingestion,
        );
        final png = base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
        );
        ClipboardPasteResult? pasteResult;
        await tester.runAsync(() async {
          registry
              .paste(
                BusyMarkClipboardPayload(
                  id: 'composing-image-history',
                  acquiredAt: DateTime.utc(2026),
                  kind: BusyMarkClipboardContentKind.image,
                  imageBytes: png,
                  imageMimeType: 'image/png',
                  imageDisplayName: 'composing.png',
                  external: true,
                ),
              )
              .then((value) => pasteResult = value);
        });
        await tester.pump();
        expect(ingestion.started.isCompleted, isTrue);

        final field = tester.widget<TextField>(find.byType(TextField).first);
        field.controller!.value = const TextEditingValue(
          text: 'Target',
          selection: TextSelection.collapsed(offset: 1),
          composing: TextRange(start: 0, end: 1),
        );
        ingestion.release.complete();
        await waitForImageIo(
          tester,
          () => pasteResult != null,
          operation: 'stale image paste result',
        );

        expect(pasteResult, ClipboardPasteResult.staleTarget);
        expect(result, 'Target\n');
        expect(captures, isEmpty);
        expect(
          field.controller!.value.composing,
          const TextRange(start: 0, end: 1),
        );
        final images = Directory('${root.path}/images');
        final published = await tester.runAsync(
          () async => await images.exists()
              ? images.list().where((entity) => entity is File).toList()
              : const <FileSystemEntity>[],
        );
        expect(published, isEmpty);
      },
    );

    testWidgets('cut does not delete a selection changed during the write', (
      tester,
    ) async {
      var result = 'Target\n';
      await mount(tester, 'origin', result, (value) => result = value);
      await key(tester, LogicalKeyboardKey.keyA);
      writeGate = Completer<void>();
      await key(tester, LogicalKeyboardKey.keyX);
      final field = tester.widget<TextField>(find.byType(TextField).first);
      field.controller!.selection = const TextSelection.collapsed(offset: 0);
      writeGate!.complete();
      await tester.pumpAndSettle();
      expect(result, 'Target\n');
      expect(systemData['text'], 'Target');
    });

    testWidgets('paste is cancelled when the destination Editor is replaced', (
      tester,
    ) async {
      systemData = {'html': '<p><b>Pasted</b></p>', 'text': 'Pasted'};
      await mount(tester, 'destination', 'Target\n', (_) {});
      readGate = Completer<void>();
      await key(tester, LogicalKeyboardKey.keyV);
      var result = 'Other\n';
      await mount(tester, 'other', result, (value) => result = value);
      readGate!.complete();
      await tester.pumpAndSettle();
      expect(result, 'Other\n');
    });
  });
}

class _ClipboardMemorySettingsStore implements LocalSettingsStore {
  Map<String, Object?> value = {};

  @override
  Future<Map<String, Object?>> load() async => value;

  @override
  Future<void> save(Map<String, Object?> json) async => value = json;
}

class _ClipboardEmptyAssetInput extends AssetInputService {
  _ClipboardEmptyAssetInput()
    : super(channel: const MethodChannel('busymark.test/wysiwyg-assets'));

  @override
  Future<List<String>> readClipboardImageFiles() async => const [];

  @override
  Future<Uint8List?> readClipboardImagePng() async => null;
}

class _ClipboardImageAssetInput extends AssetInputService {
  _ClipboardImageAssetInput(this.bytes)
    : super(channel: const MethodChannel('busymark.test/wysiwyg-image-assets'));

  final Uint8List bytes;

  @override
  Future<List<String>> readClipboardImageFiles() async => const [];

  @override
  Future<Uint8List?> readClipboardImagePng() async => bytes;
}

class _CountingAssetIngestionService extends AssetIngestionService {
  int fileCalls = 0;
  int byteCalls = 0;

  @override
  Future<IngestedAssetSnapshot> ingestFileSnapshot({
    required String sourcePath,
    required AssetIngestionRequest request,
    required AssetIngestionOrigin origin,
  }) {
    fileCalls++;
    throw StateError('Plain-text paste must not ingest a file.');
  }

  @override
  Future<IngestedAsset> ingestBytes({
    required Uint8List bytes,
    required String suggestedFileName,
    required AssetIngestionRequest request,
    required AssetIngestionOrigin origin,
  }) {
    byteCalls++;
    throw StateError('Plain-text paste must not ingest bytes.');
  }
}

class _DelayedAssetIngestionService extends AssetIngestionService {
  final started = Completer<void>();
  final release = Completer<void>();

  @override
  Future<IngestedAsset> ingestBytes({
    required Uint8List bytes,
    required String suggestedFileName,
    required AssetIngestionRequest request,
    required AssetIngestionOrigin origin,
  }) async {
    if (!started.isCompleted) started.complete();
    await release.future;
    return super.ingestBytes(
      bytes: bytes,
      suggestedFileName: suggestedFileName,
      request: request,
      origin: origin,
    );
  }
}

class _FileSystemFailingAssetIngestionService extends AssetIngestionService {
  int calls = 0;

  @override
  Future<IngestedAsset> ingestBytes({
    required Uint8List bytes,
    required String suggestedFileName,
    required AssetIngestionRequest request,
    required AssetIngestionOrigin origin,
  }) {
    calls++;
    throw FileSystemException('Test filesystem failure');
  }
}

class _WysiwygHistoryClipboard extends RichClipboardService {
  _WysiwygHistoryClipboard(this.value)
    : super(channel: const MethodChannel('busymark.test/wysiwyg-history'));

  RichClipboardData value;

  @override
  Future<RichClipboardData> read({bool plainTextOnly = false}) async => value;
}

class _ClipboardMathHost implements WebRenderHost {
  @override
  Future<Map<Object?, Object?>> renderMathBatch({
    required List<Map<String, Object?>> expressions,
    required VisualizationCancellationToken cancellationToken,
  }) async {
    cancellationToken.throwIfCancelled();
    return {
      'results': [
        for (final item in expressions)
          {
            'id': item['id'],
            'svg':
                '<svg xmlns="http://www.w3.org/2000/svg" '
                'viewBox="0 0 20 14"><path d="M0 7h20"/></svg>',
            'width': 20,
            'height': 14,
            'depth': 2,
          },
      ],
    };
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
