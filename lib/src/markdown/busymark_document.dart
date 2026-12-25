import '../core/diagnostic.dart';
import '../core/source_span.dart';
import 'audio_media.dart';
import 'markdown_model.dart';
import '../writerside/writerside_document.dart';

const busyMarkXmlBindingAttribute = 'busymark-xml-binding';
const busyMarkWritersideContainerAttribute = 'busymark-writerside-container';

bool busyMarkIsWritersideContainer(BusyBlock block) =>
    block.attributes[busyMarkWritersideContainerAttribute] == 'true';

bool busyMarkIsSemanticInline(BusyInlineKind kind) => const {
  BusyInlineKind.writersideControl,
  BusyInlineKind.writersidePath,
  BusyInlineKind.writersideUiPath,
  BusyInlineKind.writersideShortcut,
}.contains(kind);

String? busyMarkSemanticInlineTag(BusyInlineKind kind) => switch (kind) {
  BusyInlineKind.writersideControl => 'control',
  BusyInlineKind.writersidePath => 'path',
  BusyInlineKind.writersideUiPath => 'ui-path',
  BusyInlineKind.writersideShortcut => 'shortcut',
  _ => null,
};

/// Marks an empty WYSIWYG paragraph that must remain a source blank line.
const busyMarkPreserveEmptyParagraphAttribute = 'preserveEmptyParagraph';

/// Marks text whose trailing or whitespace-only content was accepted as an
/// intentional edit and must not be removed by document-level canonicalization.
const busyMarkPreserveTextWhitespaceAttribute = 'preserveTextWhitespace';

/// A URL recognized by the Markdown autolink extension, emitted without link
/// delimiters. Its destination is derived from its visible URL text.
const busyMarkBareUrlAttribute = 'bareUrl';

/// Marks the editor-only paragraph after a terminal non-paragraph block.
///
/// The Markdown serializer ignores this block while it is empty. The marker is
/// removed as soon as the user enters content, at which point it becomes an
/// ordinary source-backed paragraph.
const busyMarkTransientTrailingParagraphAttribute =
    'transientTrailingParagraph';

const busyMarkWritersideAdmonitionAttribute = 'writersideAdmonition';
const busyMarkWritersideAdmonitionSourceFormAttribute =
    'writersideAdmonitionSourceForm';

const busyMarkWritersideCollapsibleAttribute = 'collapsible';
const busyMarkWritersideDefaultStateAttribute = 'default-state';
const busyMarkWritersideCollapsedTitleAttribute = 'collapsed-title';
const busyMarkWritersideCodeBlockSourceFormAttribute =
    'writersideCodeBlockSourceForm';
const busyMarkWritersideCodeBlockElementSourceForm = 'element';

bool busyMarkWritersideIsCollapsible(Map<String, String> attributes) {
  return (attributes['busymark-effective-collapsible'] ??
              attributes[busyMarkWritersideCollapsibleAttribute])
          ?.trim()
          .toLowerCase() ==
      'true';
}

bool busyMarkWritersideInitiallyExpanded(Map<String, String> attributes) {
  return (attributes['busymark-effective-default-state'] ??
              attributes[busyMarkWritersideDefaultStateAttribute])
          ?.trim()
          .toLowerCase() ==
      'expanded';
}

enum BusyAdmonitionStyle { tip, note, warning, quote }

BusyAdmonitionStyle? busyAdmonitionStyleFromName(String? value) {
  final normalized = value?.trim().toLowerCase();
  return BusyAdmonitionStyle.values
      .where((style) => style.name == normalized)
      .firstOrNull;
}

enum BusyTableAlignment { unspecified, left, center, right }

BusyTableAlignment busyTableAlignmentFromAttribute(String? value) {
  return switch (value?.toLowerCase()) {
    'left' => BusyTableAlignment.left,
    'center' => BusyTableAlignment.center,
    'right' => BusyTableAlignment.right,
    _ => BusyTableAlignment.unspecified,
  };
}

String? busyTableAlignmentAttribute(BusyTableAlignment alignment) {
  return switch (alignment) {
    BusyTableAlignment.unspecified => null,
    BusyTableAlignment.left => 'left',
    BusyTableAlignment.center => 'center',
    BusyTableAlignment.right => 'right',
  };
}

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

enum BusyBlockKind {
  heading,
  paragraph,
  math,
  codeBlock,
  unorderedListItem,
  orderedListItem,
  taskListItem,
  blockquote,
  thematicBreak,
  image,
  video,
  audio,
  table,
  htmlBlock,
  writersideAdmonition,
  writersideTabs,
  writersideProcedure,
  writersideRawXml,
  frontMatter,
  unknown,
}

class BusyBlock {
  const BusyBlock({
    required this.id,
    required this.kind,
    this.inlines = const [],
    this.children = const [],
    this.attributes = const {},
    this.rawSource,
    this.sourceSpan,
    this.posterSpan,
    this.audio,
    this.preserveRaw = false,
    this.isSourceOnly = false,
    this.isGenerated = false,
    this.isSourceProtected = false,
    this.dirty = false,
  });

  final String id;
  final BusyBlockKind kind;
  final List<BusyInline> inlines;
  final List<BusyBlock> children;
  final Map<String, String> attributes;
  final String? rawSource;
  final SourceSpan? sourceSpan;
  final SourceSpan? posterSpan;
  final BusyAudio? audio;
  final bool preserveRaw;
  final bool isSourceOnly;
  final bool isGenerated;
  final bool isSourceProtected;
  final bool dirty;

  /// The text and inline object positions used by the Editor.
  String get plainText => inlines.map((inline) => inline.plainText).join();

  String get plainTextWithFallback =>
      inlines.map((inline) => inline.plainTextWithFallback).join();

  /// An explicit block source wins. Linked and formatted images keep the
  /// position of the inline that supplied their source.
  ({String source, SourceSpan? span}) get imageReference {
    final explicit = attributes['src']?.trim() ?? '';
    BusyInline? firstImage(List<BusyInline> items) {
      for (final inline in items) {
        if (inline.kind == BusyInlineKind.image &&
            (explicit.isNotEmpty ||
                inline.destination?.trim().isNotEmpty == true)) {
          return inline;
        }
        if (firstImage(inline.children) case final image?) return image;
      }
      return null;
    }

    final image = firstImage(inlines);
    return (
      source: explicit.isNotEmpty ? explicit : image?.destination?.trim() ?? '',
      span: image?.imageSpan,
    );
  }

  bool get isAtomicSelectionBlock =>
      kind == BusyBlockKind.image ||
      kind == BusyBlockKind.video ||
      kind == BusyBlockKind.audio ||
      kind == BusyBlockKind.table ||
      kind == BusyBlockKind.thematicBreak ||
      preserveRaw && rawSource?.isNotEmpty == true;

  BusyBlock copyWith({
    String? id,
    BusyBlockKind? kind,
    List<BusyInline>? inlines,
    List<BusyBlock>? children,
    Map<String, String>? attributes,
    String? rawSource,
    SourceSpan? sourceSpan,
    SourceSpan? posterSpan,
    BusyAudio? audio,
    bool clearPosterSpan = false,
    bool? preserveRaw,
    bool? isSourceOnly,
    bool? isGenerated,
    bool? isSourceProtected,
    bool? dirty,
  }) {
    return BusyBlock(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      inlines: inlines ?? this.inlines,
      children: children ?? this.children,
      attributes: attributes ?? this.attributes,
      rawSource: rawSource ?? this.rawSource,
      sourceSpan: sourceSpan ?? this.sourceSpan,
      posterSpan: clearPosterSpan ? null : posterSpan ?? this.posterSpan,
      audio: audio ?? this.audio,
      preserveRaw: preserveRaw ?? this.preserveRaw,
      isSourceOnly: isSourceOnly ?? this.isSourceOnly,
      isGenerated: isGenerated ?? this.isGenerated,
      isSourceProtected: isSourceProtected ?? this.isSourceProtected,
      dirty: dirty ?? this.dirty,
    );
  }
}

enum BusyInlineKind {
  text,
  math,
  strong,
  emphasis,
  underline,
  strikethrough,
  code,
  link,
  image,
  audio,
  softBreak,
  hardBreak,
  html,
  writersideVariable,
  writersideControl,
  writersidePath,
  writersideUiPath,
  writersideShortcut,
  unknown,
}

/// An inline player occupies a single UTF-16 position in the semantic field.
/// Its authored fallback remains available as children for HTML and export.
const busyMarkInlineAudioPlaceholder = '\uFFFC';

class BusyInline {
  const BusyInline({
    required this.kind,
    required this.text,
    this.destination,
    this.imageSpan,
    this.sourceSpan,
    this.audio,
    this.children = const [],
    this.attributes = const {},
  });

  final BusyInlineKind kind;
  final String text;
  final String? destination;
  final SourceSpan? imageSpan;
  final SourceSpan? sourceSpan;
  final BusyAudio? audio;
  final List<BusyInline> children;
  final Map<String, String> attributes;

  String get plainText {
    if (audio != null) return busyMarkInlineAudioPlaceholder;
    if (children.isNotEmpty) {
      return children.map((inline) => inline.plainText).join();
    }
    return text;
  }

  /// Text for labels and plain-text export, where there are no editable atoms.
  String get plainTextWithFallback => children.isEmpty
      ? text
      : children.map((inline) => inline.plainTextWithFallback).join();

  BusyInline copyWith({
    BusyInlineKind? kind,
    String? text,
    String? destination,
    List<BusyInline>? children,
    Map<String, String>? attributes,
    SourceSpan? imageSpan,
    SourceSpan? sourceSpan,
    BusyAudio? audio,
    bool clearImageSpan = false,
  }) {
    return BusyInline(
      kind: kind ?? this.kind,
      text: text ?? this.text,
      destination: destination ?? this.destination,
      imageSpan: clearImageSpan ? null : imageSpan ?? this.imageSpan,
      sourceSpan: sourceSpan ?? this.sourceSpan,
      audio: audio ?? this.audio,
      children: children ?? this.children,
      attributes: attributes ?? this.attributes,
    );
  }
}
