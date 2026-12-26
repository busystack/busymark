import 'dart:math' as math;

typedef TreeSelectionModifiers = ({bool control, bool shift});
typedef TreeSelectionUpdate<K extends Object> = ({
  Set<K> selectedKeys,
  K anchorKey,
});

TreeSelectionUpdate<K> updatedTreeSelection<K extends Object>({
  required List<K> visibleKeys,
  required Set<K> selectedKeys,
  required K? anchorKey,
  required int clickedIndex,
  required TreeSelectionModifiers modifiers,
}) {
  final clickedKey = visibleKeys[clickedIndex];
  if (modifiers.shift) {
    final anchorIndex = anchorKey == null ? -1 : visibleKeys.indexOf(anchorKey);
    final rangeStart = math.min(
      anchorIndex < 0 ? clickedIndex : anchorIndex,
      clickedIndex,
    );
    final rangeEnd = math.max(
      anchorIndex < 0 ? clickedIndex : anchorIndex,
      clickedIndex,
    );
    final range = visibleKeys.getRange(rangeStart, rangeEnd + 1);
    return (
      selectedKeys: modifiers.control
          ? ({...selectedKeys, ...range})
          : range.toSet(),
      anchorKey: anchorIndex < 0 ? clickedKey : anchorKey!,
    );
  }
  if (modifiers.control) {
    final next = {...selectedKeys};
    if (!next.remove(clickedKey)) {
      next.add(clickedKey);
    }
    return (selectedKeys: next, anchorKey: clickedKey);
  }
  return (selectedKeys: {clickedKey}, anchorKey: clickedKey);
}
