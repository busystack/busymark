import '../core/diagnostic.dart';
import '../writerside/writerside_document.dart';
import 'document_content.dart';
import 'markdown_mode.dart';

export 'document_content.dart';

class BusyDocument {
  const BusyDocument({
    required this.filePath,
    required this.mode,
    required this.blocks,
    this.title,
    this.diagnostics = const [],
    this.frontMatter = const {},
    this.rawFrontMatter,
    this.source,
    this.imageSource,
    this.authoredXml,
    this.resolvedWritersideXml = false,
  });

  final String filePath;
  final MarkdownMode mode;
  final String? title;
  final List<BusyBlock> blocks;
  final List<Diagnostic> diagnostics;
  final Map<String, String> frontMatter;
  final String? rawFrontMatter;
  final String? source;
  final String? imageSource;

  /// The unresolved authored XML tree. Presentation resolution never owns saves.
  final WritersideDocument? authoredXml;
  final bool resolvedWritersideXml;
  bool get isXmlTopic => authoredXml != null;
  bool get isWriterside =>
      isXmlTopic || mode == MarkdownMode.writersideMarkdown;

  BusyDocument copyWith({
    String? title,
    List<BusyBlock>? blocks,
    List<Diagnostic>? diagnostics,
    Map<String, String>? frontMatter,
    String? rawFrontMatter,
    String? source,
    String? imageSource,
    WritersideDocument? authoredXml,
  }) {
    return BusyDocument(
      filePath: filePath,
      mode: mode,
      title: title ?? this.title,
      blocks: blocks ?? this.blocks,
      diagnostics: diagnostics ?? this.diagnostics,
      frontMatter: frontMatter ?? this.frontMatter,
      rawFrontMatter: rawFrontMatter ?? this.rawFrontMatter,
      source: source ?? this.source,
      imageSource: imageSource ?? this.imageSource,
      authoredXml: authoredXml ?? this.authoredXml,
      resolvedWritersideXml: resolvedWritersideXml,
    );
  }
}
