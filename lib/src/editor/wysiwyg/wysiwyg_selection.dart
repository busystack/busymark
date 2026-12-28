import 'package:flutter/services.dart';

import '../../document/wysiwyg_session_state.dart';
import '../../markdown/editable_text_projection.dart';
import '../../markup/busymark_document.dart';

typedef WysiwygDocumentVersion = ({String filePath, int generation});

class WysiwygTextPosition {
  const WysiwygTextPosition({
    required this.blockId,
    required this.offset,
    this.affinity = TextAffinity.downstream,
  });

  final String blockId;
  final int offset;
  final TextAffinity affinity;

  @override
  bool operator ==(Object other) {
    return other is WysiwygTextPosition &&
        other.blockId == blockId &&
        other.offset == offset &&
        other.affinity == affinity;
  }

  @override
  int get hashCode => Object.hash(blockId, offset, affinity);
}

class WysiwygTextSelection {
  const WysiwygTextSelection({required this.anchor, required this.extent});

  final WysiwygTextPosition anchor;
  final WysiwygTextPosition extent;
  OrderedDocumentSelection? ordered(List<BusyBlock> blocks) {
    final anchorIndex = blocks.indexWhere(
      (block) => block.id == anchor.blockId,
    );
    final extentIndex = blocks.indexWhere(
      (block) => block.id == extent.blockId,
    );
    if (anchorIndex == -1 || extentIndex == -1) {
      return null;
    }
    final anchorFirst =
        anchorIndex < extentIndex ||
        (anchorIndex == extentIndex && anchor.offset <= extent.offset);
    return OrderedDocumentSelection._(
      blocks,
      anchorFirst ? anchorIndex : extentIndex,
      anchorFirst ? extentIndex : anchorIndex,
      start: anchorFirst ? anchor : extent,
      end: anchorFirst ? extent : anchor,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is WysiwygTextSelection &&
        other.anchor == anchor &&
        other.extent == extent;
  }

  @override
  int get hashCode => Object.hash(anchor, extent);
}

/// Both endpoints refer to the same visible block ordering. A reversed drag
/// (including one inside a single field) uses the same range projections.
final class OrderedDocumentSelection {
  const OrderedDocumentSelection._(
    this._blocks,
    this._first,
    this._last, {
    required this.start,
    required this.end,
  });

  final List<BusyBlock> _blocks;
  final int _first;
  final int _last;
  final WysiwygTextPosition start;
  final WysiwygTextPosition end;

  Set<String> get blockIds => {
    for (var i = _first; i <= _last; i++) _blocks[i].id,
  };

  List<WysiwygTextRange> ranges({
    bool includeEmptyRanges = false,
    bool useFieldCoordinates = false,
  }) {
    final ranges = <WysiwygTextRange>[];
    for (var index = _first; index <= _last; index++) {
      final block = _blocks[index];
      final fieldSource =
          useFieldCoordinates && busyMarkWysiwygBlockContainsMath(block)
          ? busyMarkWysiwygEditableText(block)
          : null;
      final length = fieldSource?.length ?? block.plainText.length;
      final from = index == _first ? start.offset.clamp(0, length) : 0;
      final range = WysiwygTextRange(
        block: block,
        start: from,
        end: index == _last ? end.offset.clamp(from, length) : length,
        sourceFieldText: fieldSource,
      );
      if (includeEmptyRanges || !range.isEmpty) ranges.add(range);
    }
    return ranges;
  }
}

class WysiwygTextRange {
  const WysiwygTextRange({
    required this.block,
    required this.start,
    required this.end,
    this.sourceFieldText,
  });

  final BusyBlock block;
  final int start;
  final int end;
  // Active math fields edit Markdown source. Other ranges use semantic text.
  final String? sourceFieldText;

  String? get selectedSourceText => sourceFieldText?.substring(start, end);

  // Atomic document blocks can have content without any field-local offsets.
  bool get isEmpty =>
      start == end &&
      !(block.plainText.isEmpty && block.isAtomicSelectionBlock);

  bool get coversWholeBlock =>
      start <= 0 && end >= (sourceFieldText?.length ?? block.plainText.length);
}

class WysiwygClipboardTarget {
  const WysiwygClipboardTarget({
    required this.document,
    required this.documentId,
    required this.activeBlockId,
    required this.activeCellId,
    required this.selection,
    required this.textSelection,
    required this.composing,
  });
  final WysiwygDocumentVersion document;
  final String documentId;
  final String? activeBlockId;
  final String? activeCellId;
  final WysiwygTextSelection? selection;
  final TextSelection? textSelection;
  final TextRange? composing;

  bool matches(WysiwygClipboardTarget current) =>
      document == current.document &&
      documentId == current.documentId &&
      activeBlockId == current.activeBlockId &&
      activeCellId == current.activeCellId &&
      selection == current.selection &&
      textSelection == current.textSelection &&
      composing == current.composing;

  // First save can assign new block IDs. Validate the rebound positions
  // against the captured selection before resuming a suspended paste.
  bool matchesRebound(
    WysiwygClipboardTarget captured,
    String path,
    WysiwygEditorSessionState rebound,
  ) =>
      document.filePath == path &&
      documentId == captured.documentId &&
      activeBlockId == rebound.activeBlockId &&
      activeCellId == rebound.activeCellId &&
      (captured.selection != null
          ? selection?.anchor.blockId == rebound.anchorBlockId &&
                selection?.anchor.offset == rebound.anchorOffset &&
                selection?.extent.blockId == rebound.extentBlockId &&
                selection?.extent.offset == rebound.extentOffset
          : textSelection == captured.textSelection);
}
