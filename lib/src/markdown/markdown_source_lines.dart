import 'raw_html_adapter.dart';

/// Physical Markdown lines retain their original offsets, including any
/// front matter skipped by the caller. Only the trailing LF is stripped.
List<MarkdownSourceLine> markdownSourceLines(String source, {int start = 0}) {
  final lines = <MarkdownSourceLine>[];
  var offset = start;
  for (final rawLine in source.substring(start).split(RegExp('(?<=\n)'))) {
    lines.add(MarkdownSourceLine(rawLine: rawLine, offset: offset));
    offset += rawLine.length;
  }
  return lines;
}

final class MarkdownSourceLine {
  const MarkdownSourceLine({required this.rawLine, required this.offset});

  final String rawLine;
  final int offset;

  String get line => rawLine.endsWith('\n')
      ? rawLine.substring(0, rawLine.length - 1)
      : rawLine;

  String get trimmed => line.trim();

  int get endOffset => offset + rawLine.length;
}

int? rawHtmlContainerEndIndex(
  String source,
  List<MarkdownSourceLine> lines,
  int startIndex,
) {
  final start = lines[startIndex];
  final end = const RawHtmlAdapter().rawHtmlContainerEnd(
    source,
    start.offset,
    start.endOffset,
  );
  if (end == null) return null;
  var index = startIndex;
  while (lines[index].endOffset < end) {
    index++;
  }
  return index + 1;
}

int? writersideContainerEndIndex(
  List<MarkdownSourceLine> lines,
  int startIndex,
  bool Function(String) isBlockTag,
) {
  final match = RegExp(
    r'^\s{0,3}<([A-Za-z][A-Za-z0-9_-]*)\b',
  ).firstMatch(lines[startIndex].line);
  final tag = match?.group(1)?.toLowerCase();
  if (tag == null || !isBlockTag(tag)) {
    return null;
  }
  final pattern = RegExp(
    '</?\\s*${RegExp.escape(tag)}(?=\\s|>|/)',
    caseSensitive: false,
  );
  var balance = 0;
  for (var index = startIndex; index < lines.length; index += 1) {
    balance += _rawHtmlTagBalance(lines[index].line, pattern);
    if (balance <= 0) {
      return index + 1;
    }
  }
  return null;
}

int _rawHtmlTagBalance(String line, RegExp pattern) {
  var balance = 0;
  for (final match in pattern.allMatches(line)) {
    if (line.startsWith('</', match.start)) {
      balance -= 1;
      continue;
    }
    if (_rawHtmlTagLooksSelfClosing(line, match.start)) {
      continue;
    }
    balance += 1;
  }
  return balance;
}

bool _rawHtmlTagLooksSelfClosing(String line, int start) {
  final end = line.indexOf('>', start);
  if (end == -1) {
    return false;
  }
  return line.substring(start, end + 1).trimRight().endsWith('/>');
}
