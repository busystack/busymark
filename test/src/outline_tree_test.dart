import 'package:busymark/src/markdown/document_outline.dart';
import 'package:busymark/src/shell/workspace/outline_tree.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const document = (workspaceId: 'workspace', bufferId: 'a', filePath: '/a.md');
  const click = (shift: false, control: false);
  const shift = (shift: true, control: false);
  DocumentOutlineHeading heading(
    int level,
    String block,
    int offset, [
    String? title,
  ]) => DocumentOutlineHeading(
    level: level,
    editorBlockId: block,
    sourceStartOffset: offset,
    id: 'reused',
    text: title ?? block,
  );
  final headings = [
    heading(1, 'root', 0),
    heading(3, 'nested', 10),
    heading(4, 'leaf', 20),
    heading(2, 'sibling', 30),
    heading(1, 'last', 40),
  ];
  late OutlineTree outline;
  setUp(() => outline = OutlineTree()..update(document, headings));

  test(
    'viewport lookup prioritizes block then offset then the first heading id',
    () {
      final rows = outline.visibleRows;
      expect(
        outline.viewportRow(
          editorBlockId: 'leaf',
          sourceStartOffset: 10,
          headingId: 'reused',
        ),
        2,
      );
      expect(
        outline.viewportRow(
          editorBlockId: 'gone',
          sourceStartOffset: 10,
          headingId: 'reused',
        ),
        1,
      );
      expect(outline.viewportRow(headingId: 'reused'), 0);
      expect(outline.viewportRow(headingId: 'absent'), isNull);
      outline.select(2, click);
      expect(outline.update(document, headings), isFalse);
      expect(outline.visibleRows, same(rows));
      expect(outline.selectedRows.single.index, 2);
    },
  );

  test(
    'nested collapse retains child expansion state and skips hidden selections',
    () {
      outline.toggle(1);
      expect(outline.viewportRow(editorBlockId: 'leaf'), 1);
      outline.toggle(0);
      expect(outline.viewportRow(editorBlockId: 'leaf'), 0);
      expect(outline.visibleRows.map((row) => row.index), [0, 4]);
      outline.toggle(0);
      expect(outline.visibleRows.map((row) => row.index), [0, 1, 3, 4]);
      outline.select(1, click);
      outline.select(3, shift);
      expect(outline.selectedRows.map((row) => row.index), [1, 3, 4]);
    },
  );

  test(
    'a live title change refreshes offsets but a document switch resets selection',
    () {
      outline.toggle(1);
      outline.select(1, click);
      final renamed = [...headings]
        ..[1] = heading(3, 'nested', 12, 'new title');
      expect(outline.update(document, renamed), isFalse);
      expect(outline.selectedRows.single.heading.text, 'new title');
      expect(outline.viewportRow(sourceStartOffset: 10), isNull);
      expect(outline.viewportRow(sourceStartOffset: 12), 1);
      expect(outline.isExpanded(1), isFalse);
      expect(
        outline.update((
          workspaceId: 'workspace',
          bufferId: 'b',
          filePath: '/a.md',
        ), renamed),
        isTrue,
      );
      expect(outline.isExpanded(1), isTrue);
      expect(outline.hasSelection, isFalse);
    },
  );

  test(
    'a level change invalidates old positional keys even with identical ids',
    () {
      outline.toggle(1);
      outline.select(1, click);
      final next = [...headings]..[2] = heading(2, 'leaf', 20);
      expect(outline.update(document, next), isTrue);
      expect(outline.hasSelection, isFalse);
      expect(outline.hasChildren(1), isFalse);
      expect(outline.visibleRows, hasLength(5));
      expect(outlineSectionCapabilities(next, 2).canMoveDown, isTrue);
    },
  );
}
