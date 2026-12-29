import '../core/path_utils.dart';
import '../markup/busymark_document.dart';
import '../markup/markdown_model.dart';

/// One heading in the active document's outline.
///
/// Parsed previews provide source coordinates, while a live WYSIWYG document
/// additionally provides [editorBlockId]. Newly inserted editor blocks may not
/// have source coordinates until the serialized Markdown is parsed.
class DocumentOutlineHeading {
  const DocumentOutlineHeading({
    required this.level,
    required this.text,
    required this.id,
    this.sourceStartLine,
    this.sourceStartOffset,
    this.editorBlockId,
    this.generatedId = true,
  });

  factory DocumentOutlineHeading.fromMarkdown(MarkdownHeading heading) {
    return DocumentOutlineHeading(
      level: heading.level,
      text: heading.text,
      id: heading.id,
      generatedId: heading.generatedId,
      sourceStartLine: heading.span.startLine,
      sourceStartOffset: heading.span.startOffset,
    );
  }

  final int level;
  final String text;
  final String id;
  final bool generatedId;
  final int? sourceStartLine;
  final int? sourceStartOffset;
  final String? editorBlockId;
}

/// Projects the editable, top-level headings that serialize into the outline.
///
/// Nested headings (for example inside a blockquote) are deliberately omitted:
/// the Markdown outline scanner does not expose them either. Generated IDs are
/// recalculated from live semantic text so unsaved WYSIWYG renames and duplicate
/// suffixes stay aligned with the parser without mutating stable editor IDs.
extension BusyDocumentOutline on BusyDocument {
  List<DocumentOutlineHeading> get outline {
    final headings = <DocumentOutlineHeading>[];
    final generatedIdOccurrences = <String, int>{};

    Iterable<BusyBlock> xmlHeadings(Iterable<BusyBlock> candidates) sync* {
      for (final block in candidates) {
        if (block.kind == BusyBlockKind.heading) yield block;
        yield* xmlHeadings(block.children);
      }
    }

    for (final block in isXmlTopic ? xmlHeadings(blocks) : blocks) {
      if (block.kind != BusyBlockKind.heading) {
        continue;
      }
      final generated = block.attributes['generatedId'] != 'false';
      final text = block.plainTextWithFallback;
      final id = generated
          ? nextGeneratedHeadingId(slugForHeading(text), generatedIdOccurrences)
          : block.attributes['id'] ?? block.id;
      final level = (int.tryParse(block.attributes['level'] ?? '') ?? 1)
          .clamp(1, 6)
          .toInt();
      final sourceSpan = block.sourceSpan;
      headings.add(
        DocumentOutlineHeading(
          level: level,
          text: text,
          id: id,
          sourceStartLine: sourceSpan?.startLine,
          sourceStartOffset: sourceSpan?.startOffset,
          editorBlockId: block.id,
          generatedId: generated,
        ),
      );
    }

    return List.unmodifiable(headings);
  }
}

/// A projection of the existing model; browsing keeps the complete tree.
class DocumentOutlineMatch {
  const DocumentOutlineMatch(this.heading, this.ancestors);
  final DocumentOutlineHeading heading;
  final List<DocumentOutlineHeading> ancestors;
}

/// Match headings in document order, retaining ancestor context and the exact
/// source/editor identities. This never parses or changes the outline.
List<DocumentOutlineMatch> matchDocumentOutline(
  List<DocumentOutlineHeading> headings,
  String query, {
  int maximumResults = 80,
}) {
  final normalized = query.trim().toLowerCase();
  if (normalized.isEmpty || maximumResults <= 0) return const [];
  final matches = <DocumentOutlineMatch>[];
  final ancestors = <DocumentOutlineHeading>[];
  for (final heading in headings) {
    while (ancestors.isNotEmpty && ancestors.last.level >= heading.level) {
      ancestors.removeLast();
    }
    if (heading.text.toLowerCase().contains(normalized)) {
      matches.add(DocumentOutlineMatch(heading, List.unmodifiable(ancestors)));
      if (matches.length >= maximumResults) break;
    }
    ancestors.add(heading);
  }
  return List.unmodifiable(matches);
}
