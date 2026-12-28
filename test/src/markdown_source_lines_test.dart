import 'package:busymark/src/markdown/markdown_escapes.dart';
import 'package:busymark/src/markdown/markdown_source_lines.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('nested Writerside tags preserve offsets and caller tag policy', () {
    const frontMatter = '---\r\ntitle: привет\r\n---\r\n';
    const container = '<note>\r\n<NOTE/>\r\n<note>text</note>\r\n</note>\r\n';
    const source = '$frontMatter$container# Next';
    final lines = markdownSourceLines(source, start: frontMatter.length);
    final end = writersideContainerEndIndex(lines, 0, (tag) => tag == 'note');
    expect(end, 4);
    expect(lines.first.offset, frontMatter.length);
    expect(lines[end!].offset, source.indexOf('# Next'));
    expect(lines[end - 1].endOffset, lines[end].offset);
    expect(writersideContainerEndIndex(lines, 0, (_) => false), isNull);
    expect(
      writersideContainerEndIndex(lines.take(3).toList(), 0, (_) => true),
      isNull,
    );
  });

  test('escape parity stops at the beginning of an inline field', () {
    const source = r'\\\*';
    expect(isMarkdownEscaped(source, 3), isTrue);
    expect(isMarkdownEscaped(source, 3, start: 1), isFalse);
    expect(isMarkdownEscaped(source, 3, start: 3), isFalse);
    expect(isMarkdownEscaped(source, 0), isFalse);
  });
}
