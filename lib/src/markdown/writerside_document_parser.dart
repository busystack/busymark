import '../markup/busymark_document.dart';
import 'markdown_parser.dart';
import '../markup/writerside_document.dart';
import '../markup/writerside_syntax_parser.dart';

class WritersideDocumentParser extends WritersideSyntaxParser {
  const WritersideDocumentParser();

  WritersideDocument parseMarkdown({
    required String filePath,
    required String source,
    required BusyDocument markdown,
  }) => parseMixedContent(
    filePath: filePath,
    source: source,
    markdown: markdown,
    parseSegment: parseWritersideSegment,
  );
}
