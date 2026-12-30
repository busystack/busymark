import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../document/document_buffer.dart';
import '../../search/workspace_text_search.dart';
import '../../text/source_line_index.dart';

/// A verified source range from Search or References. A new request is a new
/// object, even when the user selects the same occurrence again.
final class DocumentMatch {
  DocumentMatch._(
    DocumentBuffer buffer,
    this.start,
    this.end,
    this.digest,
    this.exactCaret,
  ) : opening = buffer.opening,
      revision = buffer.revision,
      documentId = buffer.identity {
    final lines = SourceLineIndex(buffer.text);
    final match = lines.lineAtOffset(start);
    line = match.number;
    lineText = boundedSearchSnippet(
      match.text,
      matchStart: start - match.startOffset,
    );
    lineCount = lines.lineCount;
  }

  final Object opening;
  final int revision;
  final String documentId, digest;
  final int start, end;
  final bool exactCaret;
  late final int line;
  late final String lineText;
  late final int lineCount;

  bool appliesTo(DocumentBuffer? buffer) =>
      buffer != null &&
      identical(buffer.opening, opening) &&
      buffer.revision == revision &&
      buffer.identity == documentId;
}

final documentMatchProvider =
    NotifierProvider<DocumentMatchController, DocumentMatch?>(
      DocumentMatchController.new,
    );

class DocumentMatchController extends Notifier<DocumentMatch?> {
  @override
  DocumentMatch? build() => null;

  void navigate(
    DocumentBuffer buffer,
    int start,
    int end,
    String digest, {
    bool exactCaret = false,
  }) {
    if (start < 0 || end < start || end > buffer.text.length) return;
    state = DocumentMatch._(buffer, start, end, digest, exactCaret);
  }
}
