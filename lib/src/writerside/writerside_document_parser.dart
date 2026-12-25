import '../markdown/busymark_document.dart';
import '../markdown/markdown_parser.dart';
import 'writerside_document.dart';
import 'writerside_syntax_parser.dart';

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
