import '../../markdown/busymark_document.dart';
import '../../markdown/markdown_source_map.dart';
import '../../writerside/writerside_document.dart';
import '../../writerside/writerside_document_parser.dart';
import '../../writerside/writerside_editing_adapter.dart';
import 'wysiwyg_inline_controller.dart';

Iterable<
  ({
    BusyInlineStyleRange range,
    int begin,
    int end,
    int localBegin,
    int localEnd,
    bool xmlSource,
  })
>
authoredInlineRanges(
  BusyDocument document,
  String source,
  BusyBlock block,
) sync* {
  if (block.sourceSpan == null) return;
  if (document.isXmlTopic && document.authoredXml?.source != source) return;
  final raw =
      block.attributes['busymark-native-inline-source'] ??
      block.rawSource ??
      '';
  if (block.children.isNotEmpty &&
      !block.attributes.containsKey('element') &&
      block.attributes.containsKey('busymark-native-source-map') &&
      !block.attributes.containsKey('busymark-native-inline-source')) {
    return;
  }
  if (!document.isXmlTopic && block.attributes.containsKey('element')) {
    // Semantic XML islands retain bindings relative to their own authored
    // fragment. Use that same adapter to map text occurrences, including
    // variables, then translate back into the containing Markdown source.
    const prefix = '<topic id="inspector" title="Inspector">';
    final wrapped = '$prefix$raw</topic>';
    final xml = const WritersideEditingAdapter().parseXml(
      filePath: document.filePath,
      source: wrapped,
    );
    final element = xml?.blocks.first.children
        .where((b) => !b.isSourceOnly)
        .singleOrNull;
    if (xml != null && element?.plainText == block.plainText) {
      final references = busyInlineReferenceRanges(block.inlines);
      for (final entry in authoredInlineRanges(xml, wrapped, element!)) {
        final owner = references
            .where(
              (r) =>
                  r.kind == entry.range.kind &&
                  r.start == entry.range.start &&
                  r.end == entry.range.end &&
                  r.referenceIndex == entry.range.referenceIndex,
            )
            .firstOrNull;
        if (owner != null) {
          final begin = markdownProjectedSourceOffset(
            block,
            entry.begin - prefix.length,
            inline: true,
          );
          final end = markdownProjectedSourceOffset(
            block,
            entry.end - prefix.length,
            inline: true,
          );
          if (begin == null || end == null) continue;
          yield (
            range: owner,
            begin: begin,
            end: end,
            localBegin: entry.begin - prefix.length,
            localEnd: entry.end - prefix.length,
            xmlSource: entry.xmlSource,
          );
        }
      }
    }
    return;
  }
  final mapped =
      !document.isXmlTopic && !block.attributes.containsKey('element')
      ? const MarkdownSourceMapper()
            .createInlineParserContext(
              documentSource: source,
              mode: document.mode,
              mapWritersideReferences: true,
            )
            .parseMapped(raw)
      : null;
  final mappedReferences = <BusyInline>[];
  void collect(List<BusyInline> inlines, bool inheritedIgnore) {
    for (final inline in inlines) {
      final ignore = switch (inline.attributes['ignore-vars']) {
        'true' => true,
        'false' => false,
        _ => inheritedIgnore,
      };
      if (inline.kind != BusyInlineKind.writersideVariable || !ignore) {
        if (mapped!.ranges.containsKey(inline)) mappedReferences.add(inline);
      }
      collect(inline.children, ignore);
    }
  }

  if (mapped != null) {
    collect(mapped.inlines, block.attributes['ignore-vars'] == 'true');
  }
  final references = busyInlineReferenceRanges(block.inlines);
  final xmlVariables = document.isXmlTopic
      ? const WritersideEditingAdapter()
            .xmlVariableSourceRanges(document, block)
            .toList()
      : const <({int start, int end, int sourceStart, int sourceEnd})>[];
  for (final range in references) {
    if (!{
      BusyInlineKind.link,
      BusyInlineKind.image,
      BusyInlineKind.writersideVariable,
      BusyInlineKind.writersideShortcut,
    }.contains(range.kind)) {
      continue;
    }
    final binding = range.attributes['xml-source-binding']?.split(':');
    int? begin;
    int? end;
    int? localBegin;
    int? localEnd;
    var xmlSource = false;
    if (document.isXmlTopic && binding?.length == 2) {
      xmlSource = true;
      begin = int.tryParse(binding![0]);
      end = int.tryParse(binding[1]);
      localBegin = begin == null ? null : begin - block.sourceSpan!.startOffset;
      localEnd = end == null ? null : end - block.sourceSpan!.startOffset;
    } else if (mapped != null) {
      final peers = references.where((r) => r.kind == range.kind).toList();
      final ordinal = peers.indexOf(range);
      final candidates =
          mappedReferences.where((e) => e.kind == range.kind).toList()..sort(
            (a, b) =>
                mapped.ranges[a]!.start.compareTo(mapped.ranges[b]!.start),
          );
      if (ordinal >= 0 && candidates.length == peers.length) {
        final positioned = mapped.ranges[candidates[ordinal]]!;
        final attributes = RegExp(
          r'^\{(?:\s*[\w:.-]+\s*=\s*"[^"]*"\s*)+\}',
        ).firstMatch(raw.substring(positioned.end));
        xmlSource = positioned.rawHtmlFragment != null;
        localBegin = positioned.start;
        localEnd = positioned.end + (attributes?.end ?? 0);
        begin = markdownProjectedSourceOffset(
          block,
          positioned.start,
          inline: true,
        );
        end = markdownProjectedSourceOffset(
          block,
          positioned.end + (attributes?.end ?? 0),
          inline: true,
        );
      }
    } else if (document.isXmlTopic &&
        range.kind == BusyInlineKind.writersideVariable) {
      final occurrence = xmlVariables
          .where((v) => v.start == range.start && v.end == range.end)
          .singleOrNull;
      if (occurrence != null) {
        begin = occurrence.sourceStart;
        end = occurrence.sourceEnd;
        localBegin = begin - block.sourceSpan!.startOffset;
        localEnd = end - block.sourceSpan!.startOffset;
      }
    }
    if (begin != null &&
        end != null &&
        localBegin != null &&
        localEnd != null) {
      yield (
        range: range,
        begin: begin,
        end: end,
        localBegin: localBegin,
        localEnd: localEnd,
        xmlSource: xmlSource,
      );
    }
  }
}

/// Reuse the authored semantic parser to protect declarations that an opaque
/// editing block cannot safely expose as one unscoped navigation owner.
bool topicNavigationEditable(BusyDocument document) {
  final semantic =
      document.authoredXml ??
      const WritersideDocumentParser().parseMarkdown(
        filePath: document.filePath,
        source: document.source ?? '',
        markdown: document,
      );
  final declarations = semantic.elements
      .where((e) => e.name == 'show-structure')
      .toList();
  final topLevel = document.isXmlTopic
      ? semantic.rootElement?.children
                .whereType<WritersideElementNode>()
                .where((e) => e.name == 'show-structure')
                .length ??
            0
      : semantic.nodes
            .whereType<WritersideElementNode>()
            .where((e) => e.name == 'show-structure')
            .length;
  return declarations.length < 2 &&
      declarations.length == topLevel &&
      !declarations.any(
        (e) => e.attributes.keys.any(
          {'instance', 'filter', 'switcher-key'}.contains,
        ),
      );
}
