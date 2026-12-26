/// Encode a plain title for a Markdown heading. Backslash escapes alone
/// still leave Writerside variables and attribute lists visible to scanners.
String writersideMarkdownTitleText(String title) {
  final line = title.replaceAll(RegExp(r'\s+'), ' ').trim();
  return line.replaceAllMapped(RegExp(r'[&<>$%\[\]()!`*_{}#\\=:~]'), (match) {
    final character = match[0]!;
    return switch (character) {
      '&' => '&amp;',
      '<' => '&lt;',
      '>' => '&gt;',
      _ => '&#${character.codeUnitAt(0)};',
    };
  });
}

String writersideMarkdownHeading(String title, {String? original}) {
  final text = writersideMarkdownTitleText(title);
  if (original == null) return '# $text';
  final attributes = RegExp(
    r'\s+(\{[^\r\n]*\})\s*$',
  ).firstMatch(original)?.group(1);
  final ending = original.endsWith('\r\n')
      ? '\r\n'
      : original.endsWith('\n')
      ? '\n'
      : '';
  return '# $text${attributes == null ? '' : ' $attributes'}$ending';
}

String escapeWritersideXmlAttribute(String value) => value
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&apos;');
