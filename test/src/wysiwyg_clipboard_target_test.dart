import 'package:busymark/src/document/wysiwyg_session_state.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_selection.dart';
import 'package:busymark/src/markup/document_content.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'reverse selections follow block order and reject removed endpoints',
    () {
      const blocks = [
        BusyBlock(id: 'z', kind: BusyBlockKind.paragraph),
        BusyBlock(id: 'a', kind: BusyBlockKind.paragraph),
      ];
      const selection = WysiwygTextSelection(
        anchor: WysiwygTextPosition(blockId: 'a', offset: 1),
        extent: WysiwygTextPosition(blockId: 'z', offset: 3),
      );
      expect(selection.ordered(blocks)!.start, selection.extent);
      expect(selection.ordered([blocks.last]), isNull);
    },
  );

  test('paste requires the captured input or the exact first-save binding', () {
    WysiwygClipboardTarget target(
      String path,
      String id, {
      int caret = 2,
      int version = 1,
      TextRange? composing,
    }) => WysiwygClipboardTarget(
      document: (filePath: path, generation: version),
      documentId: 'buffer',
      activeBlockId: id,
      activeCellId: null,
      selection: null,
      textSelection: TextSelection.collapsed(offset: caret),
      composing: composing,
    );
    final captured = target('untitled', 'old');
    expect(captured.matches(target('untitled', 'old')), isTrue);
    expect(captured.matches(target('untitled', 'old', version: 2)), isFalse);
    expect(
      captured.matches(
        target('untitled', 'old', composing: const TextRange(start: 1, end: 2)),
      ),
      isFalse,
    );
    const rebound = WysiwygEditorSessionState(activeBlockId: 'new');
    bool accepts(WysiwygClipboardTarget saved) =>
        saved.matchesRebound(captured, '/saved.md', rebound);
    expect(accepts(target('/saved.md', 'new')), isTrue);
    expect(accepts(target('/saved.md', 'old')), isFalse);
    expect(accepts(target('/saved.md', 'new', caret: 3)), isFalse);
    expect(accepts(target('/other.md', 'new')), isFalse);
  });
}
