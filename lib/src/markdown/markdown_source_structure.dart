import '../core/source_span.dart';
import '../markup/busymark_document.dart';

class BusyMarkMarkdownTableCellRegion {
  const BusyMarkMarkdownTableCellRegion({
    required this.table,
    required this.cell,
    required this.row,
    required this.column,
    required this.span,
  });

  final BusyBlock table;
  final BusyBlock cell;
  final int row;
  final int column;
  final SourceSpan span;
}

class BusyMarkSourceLineBounds {
  const BusyMarkSourceLineBounds({required this.start, required this.end});

  final int start;
  final int end;
}

/// Returns the physical line containing an insertion position.
///
/// The preceding line break is searched strictly before [offset]. A position
/// on a line feed therefore belongs to the line ending there, while a position
/// immediately after it belongs to the following line.
BusyMarkSourceLineBounds busyMarkSourceLineBounds(String source, int offset) {
  final position = offset.clamp(0, source.length).toInt();
  final precedingBreak = position == 0
      ? -1
      : source.lastIndexOf('\n', position - 1);
  final followingBreak = source.indexOf('\n', position);
  return BusyMarkSourceLineBounds(
    start: precedingBreak + 1,
    end: followingBreak < 0 ? source.length : followingBreak,
  );
}

/// Maps modeled Markdown table cells back to their exact source content spans.
/// Pipes escaped with a backslash remain cell content rather than delimiters.
List<BusyMarkMarkdownTableCellRegion> busyMarkMarkdownTableCellRegions({
  required String source,
  required BusyBlock table,
}) {
  final tableSpan = table.sourceSpan;
  if (tableSpan == null ||
      tableSpan.startOffset < 0 ||
      tableSpan.endOffset > source.length) {
    return const [];
  }
  final raw = source.substring(tableSpan.startOffset, tableSpan.endOffset);
  final lines = <({String text, int offset})>[];
  var offset = 0;
  for (final rawLine in raw.split(RegExp('(?<=\n)'))) {
    var text = rawLine;
    if (text.endsWith('\n')) text = text.substring(0, text.length - 1);
    if (text.endsWith('\r')) text = text.substring(0, text.length - 1);
    lines.add((text: text, offset: offset));
    offset += rawLine.length;
  }
  final regions = <BusyMarkMarkdownTableCellRegion>[];
  for (final (rowIndex, row) in table.children.indexed) {
    final lineIndex = rowIndex == 0 ? 0 : rowIndex + 1;
    if (lineIndex >= lines.length) break;
    final line = lines[lineIndex];
    final spans = busyMarkMarkdownTableCellSpans(line.text);
    for (final (column, cell) in row.children.indexed) {
      if (column >= spans.length) break;
      final local = spans[column];
      regions.add(
        BusyMarkMarkdownTableCellRegion(
          table: table,
          cell: cell,
          row: rowIndex,
          column: column,
          span: SourceSpan.fromOffsets(
            filePath: tableSpan.filePath,
            source: source,
            startOffset: tableSpan.startOffset + line.offset + local.start,
            endOffset: tableSpan.startOffset + line.offset + local.end,
          ),
        ),
      );
    }
  }
  return regions;
}

/// Returns absolute-within-line content spans without treating indentation
/// outside an optional leading pipe as a table cell.
List<({int start, int end})> busyMarkMarkdownTableCellSpans(String line) {
  final delimiters = <int>[];
  var escaped = false;
  for (var index = 0; index < line.length; index++) {
    final codeUnit = line.codeUnitAt(index);
    if (codeUnit == 0x5c && !escaped) {
      escaped = true;
      continue;
    }
    if (codeUnit == 0x7c && !escaped) delimiters.add(index);
    escaped = false;
  }
  var meaningfulStart = 0;
  while (meaningfulStart < line.length &&
      _horizontalWhitespace(line.codeUnitAt(meaningfulStart))) {
    meaningfulStart++;
  }
  var meaningfulEnd = line.length;
  while (meaningfulEnd > meaningfulStart &&
      _horizontalWhitespace(line.codeUnitAt(meaningfulEnd - 1))) {
    meaningfulEnd--;
  }
  final hasLeadingOuterPipe =
      meaningfulStart < meaningfulEnd && delimiters.contains(meaningfulStart);
  final hasTrailingOuterPipe =
      meaningfulEnd > meaningfulStart && delimiters.contains(meaningfulEnd - 1);
  final contentStart = hasLeadingOuterPipe ? meaningfulStart : 0;
  final contentEnd = hasTrailingOuterPipe ? meaningfulEnd : line.length;
  final contentDelimiters = delimiters
      .where((offset) => offset >= contentStart && offset < contentEnd)
      .toList(growable: false);
  final boundaries = <int>[contentStart, ...contentDelimiters, contentEnd];
  final spans = <({int start, int end})>[];
  for (var index = 0; index < boundaries.length - 1; index++) {
    if (index == 0 && hasLeadingOuterPipe) {
      continue;
    }
    if (index == boundaries.length - 2 && hasTrailingOuterPipe) {
      continue;
    }
    var start = boundaries[index] + (index == 0 ? 0 : 1);
    var end = boundaries[index + 1];
    while (start < end && _horizontalWhitespace(line.codeUnitAt(start))) {
      start++;
    }
    while (end > start && _horizontalWhitespace(line.codeUnitAt(end - 1))) {
      end--;
    }
    spans.add((start: start, end: end));
  }
  return spans;
}

bool _horizontalWhitespace(int codeUnit) =>
    codeUnit == 0x20 || codeUnit == 0x09;
