import '../../markdown/busymark_markdown_serializer.dart';
import '../../markdown/markdown_parser.dart';
import '../../markup/busymark_document.dart';
import 'wysiwyg_block_tree.dart';
import 'wysiwyg_clipboard_fragment.dart';
import 'wysiwyg_document_controller.dart';
import 'wysiwyg_inline_controller.dart';
import 'wysiwyg_selection.dart';

/// A single range snapshot drives plain text, rich copy and the eventual cut.
/// Empty blocks inside a document selection are significant paragraph breaks.
final class WysiwygClipboardSelection {
  WysiwygClipboardSelection._(
    List<WysiwygTextRange> ranges,
    this.documentSelection,
  ) : ranges = List.unmodifiable(ranges);

  final List<WysiwygTextRange> ranges;
  final bool documentSelection;

  static WysiwygClipboardSelection? capture(
    List<WysiwygTextRange> ranges, {
    required bool documentSelection,
  }) {
    final selected = documentSelection
        ? _withoutEmptySelectionEndpoints(ranges)
        : ranges.where((range) => range.start != range.end).toList();
    return selected.isEmpty
        ? null
        : WysiwygClipboardSelection._(selected, documentSelection);
  }

  /// A field-local Markdown slice may contain incomplete syntax.
  String? get sourceSlice =>
      documentSelection ? null : ranges.single.selectedSourceText;

  String get text => ranges.map(_copyTextForRange).join('\n\n');

  WysiwygClipboardFragment fragment(BusyDocument document) =>
      WysiwygClipboardFragment(
        mode: document.mode,
        sourcePath: document.filePath,
        blocks: _clipboardBlocks(document),
      );

  static List<WysiwygTextRange> _withoutEmptySelectionEndpoints(
    List<WysiwygTextRange> ranges,
  ) {
    var start = 0;
    var end = ranges.length;
    while (start < end && ranges[start].isEmpty) {
      start++;
    }
    while (end > start && ranges[end - 1].isEmpty) {
      end--;
    }
    return ranges.sublist(start, end);
  }

  List<BusyWysiwygStyledBlock> _clipboardBlocks(BusyDocument document) {
    final selected = {for (final range in ranges) range.block.id: range};
    final editable = editableBlocks(
      document.blocks,
    ).map((block) => block.id).toSet();
    final included = <String>{};
    final containers = <String, BusyBlock>{};
    void preserveQuotes(List<BusyBlock> blocks) {
      for (final block in blocks) {
        if (isStructuralBlockquote(block)) {
          final descendants = editableBlocks(block.children);
          if (descendants.isNotEmpty &&
              descendants.every(
                (child) => selected[child.id]?.coversWholeBlock == true,
              )) {
            for (final child in descendants) {
              containers.putIfAbsent(child.id, () => block);
            }
          }
        }
        preserveQuotes(block.children);
      }
    }

    preserveQuotes(document.blocks);
    BusyBlock? snapshot(BusyBlock block) {
      final range = selected[block.id];
      if (editable.contains(block.id) && range == null) return null;
      included.add(block.id);
      if (range != null && !range.coversWholeBlock) {
        return busyMarkWysiwygClipboardBlock(_partialBlock(range, document));
      }
      return busyMarkWysiwygImmutableBlockSnapshot(
        block.copyWith(
          children: [
            for (final child in block.children)
              if (snapshot(child) case final copied?) copied,
          ],
        ),
      );
    }

    final result = <BusyWysiwygStyledBlock>[];
    for (final range in ranges) {
      if (included.contains(range.block.id)) continue;
      final block = containers[range.block.id] ?? range.block;
      if (range.coversWholeBlock) {
        final copied = snapshot(block)!;
        result.add(
          BusyWysiwygStyledBlock(
            kind: copied.kind,
            text: copied.plainText,
            ranges: busyInlineStyleRanges(copied.inlines),
            attributes: copied.attributes,
            completeBlock: copied,
          ),
        );
      } else {
        result.add(_partialBlock(range, document));
      }
    }
    return result;
  }

  BusyWysiwygStyledBlock _partialBlock(
    WysiwygTextRange range,
    BusyDocument document,
  ) {
    if (range.selectedSourceText case final source?) {
      final inlines = const MarkdownParser().parseInlineFragment(
        source: source,
        mode: document.mode,
      );
      // Reuse the parsed semantics only if the source slice stands on its own.
      final stable =
          const BusyMarkMarkdownSerializer().serializeInlineFragment(inlines) ==
          source;
      final block = BusyBlock(
        id: 'clipboard-source-slice',
        kind: BusyBlockKind.paragraph,
        inlines: stable
            ? inlines
            : [BusyInline(kind: BusyInlineKind.text, text: source)],
        dirty: true,
      );
      return BusyWysiwygStyledBlock(
        kind: block.kind,
        text: block.plainText,
        ranges: const [],
        completeBlock: block,
      );
    }
    final text = range.block.plainText;
    final start = range.start.clamp(0, text.length).toInt();
    final end = range.end.clamp(start, text.length).toInt();
    return BusyWysiwygStyledBlock(
      kind: BusyBlockKind.paragraph,
      text: text.substring(start, end),
      ranges: sliceInlineStyles(
        busyInlineStyleRanges(range.block.inlines),
        start,
        end,
      ),
      completeBlock: BusyBlock(
        id: 'clipboard-slice',
        kind: BusyBlockKind.paragraph,
        inlines: busyMarkWysiwygClipboardInlineSlice(
          range.block.inlines,
          start,
          end,
        ),
        dirty: true,
      ),
    );
  }

  String _copyTextForRange(WysiwygTextRange range) {
    if (range.selectedSourceText case final source?) return source;
    if (range.coversWholeBlock) {
      return wysiwygBlockClipboardText(range.block);
    }
    final text = range.block.plainText;
    if (text.isEmpty) {
      return '';
    }
    return busyMarkWysiwygClipboardInlineSlice(
      range.block.inlines,
      range.start.clamp(0, text.length).toInt(),
      range.end.clamp(0, text.length).toInt(),
    ).map((inline) => inline.plainTextWithFallback).join();
  }
}

String wysiwygBlockClipboardText(BusyBlock block) {
  final text = block.plainTextWithFallback.trimRight();
  return switch (block.kind) {
    BusyBlockKind.unorderedListItem => '• $text',
    BusyBlockKind.orderedListItem =>
      '${block.attributes['marker'] ?? '1.'} $text',
    BusyBlockKind.taskListItem =>
      '${block.attributes['task'] == 'true' ? '[x]' : '[ ]'} $text',
    BusyBlockKind.thematicBreak => '---',
    BusyBlockKind.image =>
      text.isNotEmpty
          ? text
          : (block.attributes['src'] ?? block.rawSource ?? ''),
    BusyBlockKind.video => block.attributes['src'] ?? block.rawSource ?? '',
    BusyBlockKind.htmlBlock when block.children.isNotEmpty =>
      block.children.map(_copyTextForHtmlChild).join('\n\n'),
    BusyBlockKind.table =>
      block.children
          .map((row) => row.children.map(_copyTextForHtmlChild).join('\t'))
          .join('\n'),
    _ => text.isNotEmpty ? text : (block.rawSource ?? ''),
  };
}

String _copyTextForHtmlChild(BusyBlock block) {
  if (block.kind == BusyBlockKind.htmlBlock ||
      block.kind == BusyBlockKind.table) {
    return wysiwygBlockClipboardText(block);
  }
  return [
    wysiwygBlockClipboardText(block),
    ...block.children.map(_copyTextForHtmlChild),
  ].where((text) => text.isNotEmpty).join('\n\n');
}
