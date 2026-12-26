import 'package:flutter/services.dart';

import '../../document/wysiwyg_session_state.dart';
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
    return OrderedDocumentSelection(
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

class OrderedDocumentSelection {
  const OrderedDocumentSelection({required this.start, required this.end});

  final WysiwygTextPosition start;
  final WysiwygTextPosition end;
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
