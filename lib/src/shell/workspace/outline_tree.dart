import '../../markdown/document_outline.dart';
import 'tree_selection.dart';

typedef OutlineRow = ({DocumentOutlineHeading heading, int index});
typedef OutlineDocument = ({
  String workspaceId,
  String? bufferId,
  String? filePath,
});

/// A heading's document index is independent of its position in a collapsed
/// list. Keep expansion and selection across text changes to the same outline.
final class OutlineTree {
  OutlineDocument? _document;
  List<DocumentOutlineHeading> _headings = const [];
  final _collapsed = <int>{};
  Set<int> _selected = {};
  int? _anchor;
  final _blocks = <String, int>{};
  final _offsets = <int, int>{};
  final _ids = <String, int>{};
  final _visibleIndex = <int>[];
  List<OutlineRow> _visible = const [];

  List<OutlineRow> get visibleRows => _visible;
  List<OutlineRow> get selectedRows =>
      _visible.where((row) => _selected.contains(row.index)).toList();
  bool get hasSelection => _selected.isNotEmpty;
  bool isSelected(int index) => _selected.contains(index);
  bool isExpanded(int index) => !_collapsed.contains(index);
  bool hasChildren(int index) =>
      index + 1 < _headings.length &&
      _headings[index + 1].level > _headings[index].level;

  /// Returns true when the view must reset its keyboard and reveal positions.
  bool update(OutlineDocument document, List<DocumentOutlineHeading> headings) {
    if (document == _document && identical(headings, _headings)) return false;
    final reset = document != _document || !_sameStructure(headings);
    _document = document;
    _headings = headings;
    if (reset) {
      _collapsed.clear();
      _selected.clear();
      _anchor = null;
    }
    _blocks.clear();
    _offsets.clear();
    _ids.clear();
    for (var i = 0; i < headings.length; i++) {
      final heading = headings[i];
      if (heading.editorBlockId case final id?) _blocks[id] ??= i;
      if (heading.sourceStartOffset case final offset?) _offsets[offset] ??= i;
      _ids[heading.id] ??= i;
    }
    _project();
    return reset;
  }

  bool _sameStructure(List<DocumentOutlineHeading> headings) {
    if (_headings.length != headings.length) return false;
    for (var i = 0; i < headings.length; i++) {
      final a = _headings[i];
      final b = headings[i];
      if (a.level != b.level ||
          a.id != b.id ||
          a.editorBlockId != b.editorBlockId ||
          a.editorBlockId == null &&
              a.sourceStartOffset != b.sourceStartOffset) {
        return false;
      }
    }
    return true;
  }

  void toggle(int index) {
    if (!hasChildren(index)) return;
    if (!_collapsed.remove(index)) _collapsed.add(index);
    _project();
  }

  void _project() {
    _visibleIndex.clear();
    final rows = <OutlineRow>[];
    int? hiddenBelow;
    for (var i = 0; i < _headings.length; i++) {
      final heading = _headings[i];
      if (hiddenBelow == null || heading.level <= hiddenBelow) {
        rows.add((heading: heading, index: i));
        hiddenBelow = _collapsed.contains(i) ? heading.level : null;
      }
      // Hidden headings resolve to the visible parent that collapsed them.
      _visibleIndex.add(rows.length - 1);
    }
    _visible = List.unmodifiable(rows);
  }

  int? viewportRow({
    String? editorBlockId,
    int? sourceStartOffset,
    String? headingId,
  }) {
    final index =
        _blocks[editorBlockId] ??
        _offsets[sourceStartOffset] ??
        _ids[headingId];
    return index == null ? null : _visibleIndex[index];
  }

  void select(int visibleIndex, TreeSelectionModifiers modifiers) {
    final update = updatedTreeSelection(
      visibleKeys: [for (final row in _visible) row.index],
      selectedKeys: _selected,
      anchorKey: _anchor,
      clickedIndex: visibleIndex,
      modifiers: modifiers,
    );
    _selected = update.selectedKeys;
    _anchor = update.anchorKey;
  }
}

typedef OutlineSectionCapabilities = ({
  bool canPromote,
  bool canDemote,
  bool canMoveUp,
  bool canMoveDown,
});

OutlineSectionCapabilities outlineSectionCapabilities(
  List<DocumentOutlineHeading> headings,
  int headingIndex,
) {
  final level = headings[headingIndex].level;
  var sectionEndIndex = headingIndex + 1;
  while (sectionEndIndex < headings.length &&
      headings[sectionEndIndex].level > level) {
    sectionEndIndex += 1;
  }
  var canMoveUp = false;
  for (var index = headingIndex - 1; index >= 0; index -= 1) {
    if (headings[index].level < level) {
      break;
    }
    if (headings[index].level == level) {
      canMoveUp = true;
      break;
    }
  }
  return (
    canPromote: level > 1,
    canDemote: headings
        .getRange(headingIndex, sectionEndIndex)
        .every((candidate) => candidate.level < 6),
    canMoveUp: canMoveUp,
    canMoveDown:
        sectionEndIndex < headings.length &&
        headings[sectionEndIndex].level == level,
  );
}
