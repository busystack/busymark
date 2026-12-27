import 'dart:math' as math;

import '../../preview/preview_model.dart';
import '../../search/search_result_preview.dart';
import 'match_navigation.dart';

String _previewBlockSearchText(PreviewBlock block) {
  return [
    block.text,
    for (final inline in block.inlines) _previewInlineSearchText(inline),
    for (final child in block.children) _previewBlockSearchText(child),
  ].where((value) => value.isNotEmpty).join(' ');
}

int? previewSearchBlockIndex(List<PreviewBlock> blocks, DocumentMatch target) {
  int? nearestBeforeIndex;
  int? nearestAfterIndex;
  for (final (index, block) in blocks.indexed) {
    if (_previewBlockContainsSearchTarget(block, target)) {
      return index;
    }
    final startLine = block.sourceStartLine;
    if (startLine == null) {
      continue;
    }
    if (startLine <= target.line) {
      nearestBeforeIndex = index;
    } else {
      nearestAfterIndex ??= index;
    }
  }
  return _previewSearchBlockIndexForSourceLine(blocks, target) ??
      nearestBeforeIndex ??
      nearestAfterIndex;
}

int? _previewSearchBlockIndexForSourceLine(
  List<PreviewBlock> blocks,
  DocumentMatch target,
) {
  final rawLine = target.lineText.trim();
  if (rawLine.isEmpty) {
    return null;
  }
  final strippedLine = stripMarkdownForSearchResult(rawLine).toLowerCase();
  final rawNeedle = rawLine.toLowerCase();
  for (final (index, block) in blocks.indexed) {
    final searchText = _previewBlockSearchText(block).toLowerCase();
    if ((strippedLine.isNotEmpty && searchText.contains(strippedLine)) ||
        searchText.contains(rawNeedle)) {
      return index;
    }
  }
  return null;
}

String _previewInlineSearchText(PreviewInline inline) {
  return [
    inline.text,
    for (final child in inline.children) _previewInlineSearchText(child),
  ].where((value) => value.isNotEmpty).join(' ');
}

bool _previewBlockContainsSearchTarget(
  PreviewBlock block,
  DocumentMatch target,
) {
  final startOffset = block.sourceStartOffset;
  final endOffset = block.sourceEndOffset;
  if (startOffset != null &&
      endOffset != null &&
      target.start >= startOffset &&
      target.start < endOffset) {
    return true;
  }

  final startLine = block.sourceStartLine;
  final endLine = block.sourceEndLine;
  if (startLine != null &&
      endLine != null &&
      target.line >= startLine &&
      target.line <= endLine) {
    return true;
  }

  return block.children.any(
    (child) => _previewBlockContainsSearchTarget(child, target),
  );
}

double previewBlockTargetFraction(PreviewBlock block, DocumentMatch target) {
  final startOffset = block.sourceStartOffset;
  final endOffset = block.sourceEndOffset;
  if (startOffset != null && endOffset != null && endOffset > startOffset) {
    return ((target.start - startOffset) / (endOffset - startOffset))
        .clamp(0.0, 1.0)
        .toDouble();
  }

  final startLine = block.sourceStartLine;
  final endLine = block.sourceEndLine;
  if (startLine != null && endLine != null && endLine > startLine) {
    return ((target.line - startLine) / (endLine - startLine))
        .clamp(0.0, 1.0)
        .toDouble();
  }

  final sourceLine = target.lineText.trim();
  if (sourceLine.isNotEmpty && block.text.contains('\n')) {
    final sourceNeedles = {
      sourceLine,
      stripMarkdownForSearchResult(sourceLine),
    }.where((value) => value.isNotEmpty).map((value) => value.toLowerCase());
    final blockLines = block.text.split('\n');
    for (final (index, blockLine) in blockLines.indexed) {
      final normalizedBlockLine = blockLine.trim().toLowerCase();
      if (sourceNeedles.any(normalizedBlockLine.contains)) {
        final denominator = math.max(1, blockLines.length - 1);
        return (index / denominator).clamp(0.0, 1.0).toDouble();
      }
    }
  }

  return 0.0;
}
