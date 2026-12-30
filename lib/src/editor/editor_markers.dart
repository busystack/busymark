import 'package:flutter/widgets.dart';

/// Decorations belong to one exact serialization. Editors own the mapping
/// from these coordinates to their visible gutter rows and document blocks.
class EditorMarkers {
  EditorMarkers({
    required this.source,
    required this.byLine,
    required this.offsets,
    required this.buildForOffsets,
  });

  final String source;
  final Widget? Function(int line) byLine;
  final List<int> offsets;
  final Widget Function(Iterable<int> offsets) buildForOffsets;
}
