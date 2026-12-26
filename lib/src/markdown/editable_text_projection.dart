import '../markup/audio_media.dart';
import '../markup/busymark_document.dart';
import 'busymark_markdown_serializer.dart';
import '../markup/markdown_model.dart';
import 'markdown_source_map.dart';

bool busyMarkWysiwygBlockContainsMath(BusyBlock block) {
  bool contains(List<BusyInline> inlines) => inlines.any(
    (inline) =>
        inline.kind == BusyInlineKind.math ||
        inline.audio == null && contains(inline.children),
  );
  return block.kind == BusyBlockKind.math || contains(block.inlines);
}

Map<int, BusyAudio> busyMarkWysiwygInlineAudio(List<BusyInline> inlines) {
  final positions = <int, BusyAudio>{};
  var offset = 0;

  void visit(BusyInline inline) {
    if (inline.audio case final audio?) {
      positions[offset++] = audio;
    } else if (inline.children.isEmpty) {
      offset += inline.text.length;
    } else {
      inline.children.forEach(visit);
    }
  }

  inlines.forEach(visit);
  return positions;
}

bool busyMarkWysiwygBlockDescendantsContainMath(BusyBlock block) {
  return block.children.any(
    (child) =>
        busyMarkWysiwygBlockContainsMath(child) ||
        busyMarkWysiwygBlockDescendantsContainMath(child),
  );
}

String busyMarkWysiwygEditableText(BusyBlock block) {
  if (!busyMarkWysiwygBlockContainsMath(block)) {
    return block.plainText;
  }
  if (block.kind != BusyBlockKind.math && block.inlines.isNotEmpty) {
    final raw = block.rawSource;
    if (!block.dirty &&
        block.sourceSpan != null &&
        raw != null &&
        _containsImage(block.inlines)) {
      if (_authoredMathFieldSource(raw) case final authored?) {
        return authored;
      }
    }
    return _serializeEditableInlines(block).source;
  }
  final source =
      block.rawSource ??
      const BusyMarkMarkdownSerializer().serializeBlock(block);
  return source.replaceFirst(RegExp(r'(?:\r\n|\r|\n)$'), '');
}

BusyMarkSerializedInlineFragment _serializeEditableInlines(
  BusyBlock block, {
  int textOffset = 0,
}) => const BusyMarkMarkdownSerializer().serializeInlineFragmentAtTextOffset(
  block.inlines,
  textOffset: textOffset,
  atBlockStart: true,
);

/// Projects a semantic caret into a regenerated editable field, closing any
/// inline delimiters at that boundary before placing the caret.
int busyMarkWysiwygFieldOffsetForTextOffset(BusyBlock block, int textOffset) =>
    busyMarkWysiwygBlockContainsMath(block)
    ? _serializeEditableInlines(block, textOffset: textOffset).sourceOffset
    : textOffset;

bool _containsImage(List<BusyInline> inlines) => inlines.any(
  (inline) =>
      inline.kind == BusyInlineKind.image || _containsImage(inline.children),
);

String? _authoredMathFieldSource(String raw) {
  final mapped = const MarkdownSourceMapper()
      .createInlineParserContext(
        documentSource: raw,
        mode: MarkdownMode.commonMark,
      )
      .parsePositionedBlocks(raw);
  if (mapped.length != 1 || !mapped.single.positionRecordsComplete) {
    return null;
  }
  final content = mapped.single;
  final start = content.sourceStart;
  final end = content.sourceEnd;
  if (start == null ||
      end == null ||
      start < 0 ||
      end <= start ||
      end > raw.length) {
    return null;
  }
  final breaks = [...content.positionedLineBreaks]
    ..sort(
      (left, right) =>
          (left.sourceOffset ?? -1).compareTo(right.sourceOffset ?? -1),
    );
  final field = StringBuffer();
  var cursor = start;
  for (final lineBreak in breaks) {
    final offset = lineBreak.sourceOffset;
    if (offset == null || offset < cursor || offset >= end) continue;
    final prefixEnd =
        offset +
        lineBreak.lineEnding.length +
        lineBreak.continuationPrefix.length;
    if (prefixEnd > end ||
        !raw.startsWith(
          '${lineBreak.lineEnding}${lineBreak.continuationPrefix}',
          offset,
        )) {
      return null;
    }
    field.write(raw.substring(cursor, offset + lineBreak.lineEnding.length));
    cursor = prefixEnd;
  }
  field.write(raw.substring(cursor, end));
  return field.toString();
}

/// Maps an inline Markdown source boundary back to the block's semantic text
/// coordinate. Math-bearing fields use source coordinates while the document
/// insertion APIs and ordinary fields use semantic coordinates.
int busyMarkWysiwygTextOffsetForSourceOffset(
  BusyBlock block,
  int sourceOffset,
) {
  final source = busyMarkWysiwygEditableText(block);
  final target = sourceOffset.clamp(0, source.length).toInt();
  final textLength = block.plainText.length;
  var low = 0;
  var high = textLength;
  var bestTextOffset = 0;
  var bestSourceOffset = 0;
  while (low <= high) {
    final textOffset = low + ((high - low) ~/ 2);
    final mapped = _serializeEditableInlines(
      block,
      textOffset: textOffset,
    ).sourceOffset;
    if ((mapped - target).abs() < (bestSourceOffset - target).abs() ||
        ((mapped - target).abs() == (bestSourceOffset - target).abs() &&
            mapped <= target)) {
      bestTextOffset = textOffset;
      bestSourceOffset = mapped;
    }
    if (mapped == target) return textOffset;
    if (mapped < target) {
      low = textOffset + 1;
    } else {
      high = textOffset - 1;
    }
  }
  return bestTextOffset;
}
