import 'package:flutter/widgets.dart';

/// Decorations belong to one exact serialization. Editors own the mapping
/// from these coordinates to their visible gutter rows and editable fields.
class EditorMarkers {
  EditorMarkers({
    required this.source,
    required this.byLine,
    required this.offsets,
    required this.positionsByLine,
    required this.buildForOffsets,
  });

  final String source;
  final Widget? Function(int line) byLine;
  final List<int> offsets;
  // Headings have a gutter/margin button but no character-boundary marker.
  final Map<int, Set<int>> positionsByLine;
  late final Set<int> positions = positionsByLine.values
      .expand((v) => v)
      .toSet();
  final Widget Function(Iterable<int> offsets) buildForOffsets;
}

/// Local offsets are only valid while the field still has the mapped text.
typedef FieldPositions = ({String text, List<int> offsets});

/// A small downward pointer at the caret's x coordinate. Keep it in the
/// leading above the glyphs, away from spelling waves and the baseline.
void paintBookmarkBoundary(Canvas canvas, Offset caret, Color color) {
  final path = Path()
    ..moveTo(caret.dx - 3.5, caret.dy)
    ..lineTo(caret.dx + 3.5, caret.dy)
    ..lineTo(caret.dx, caret.dy + 5)
    ..close();
  canvas.drawPath(path, Paint()..color = color);
}
