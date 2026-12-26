import '../../markup/busymark_document.dart';

/// The editing order omits protected source and flattens transparent
/// containers. Renderers and clipboard snapshots share this traversal.
List<BusyBlock> editableBlocks(List<BusyBlock> blocks) {
  return [for (final entry in editableBlockEntries(blocks)) entry.block];
}

List<TableCellEntry> tableCellEntries(List<BusyBlock> blocks) {
  final cells = <TableCellEntry>[];
  void visit(List<BusyBlock> candidates) {
    for (final block in candidates) {
      if (block.kind == BusyBlockKind.table) {
        for (final row in block.children) {
          for (final cell in row.children) {
            cells.add(TableCellEntry(table: block, cell: cell));
          }
        }
      } else {
        visit(block.children);
      }
    }
  }

  visit(blocks);
  return cells;
}

List<EditableBlockEntry> editableBlockEntries(List<BusyBlock> blocks) {
  final entries = <EditableBlockEntry>[];
  void visit(List<BusyBlock> children, int depth) {
    for (final block in children) {
      if (block.kind == BusyBlockKind.frontMatter || block.isSourceOnly) {
        continue;
      }
      if (block.attributes['busymark-list-form'] == 'markdown' ||
          isStructuralBlockquote(block)) {
        visit(block.children, depth);
        continue;
      }
      entries.add(EditableBlockEntry(block: block, depth: depth));
      if (showsNestedEditorBlocks(block)) visit(block.children, depth + 1);
    }
  }

  visit(blocks, 0);
  return entries;
}

bool isStructuralBlockquote(BusyBlock block) =>
    block.kind == BusyBlockKind.blockquote &&
    block.children.isNotEmpty &&
    !block.isSourceProtected;

bool showsNestedEditorBlocks(BusyBlock block) {
  if (block.isSourceProtected) {
    return false;
  }
  return busyMarkIsWritersideContainer(block) ||
      isListItemBlock(block) ||
      block.kind == BusyBlockKind.blockquote;
}

bool isListItemBlock(BusyBlock block) => switch (block.kind) {
  BusyBlockKind.unorderedListItem ||
  BusyBlockKind.orderedListItem ||
  BusyBlockKind.taskListItem => true,
  _ => false,
};

class EditableBlockEntry {
  const EditableBlockEntry({required this.block, required this.depth});

  final BusyBlock block;
  final int depth;
}

class TableCellEntry {
  const TableCellEntry({required this.table, required this.cell});

  final BusyBlock table;
  final BusyBlock cell;
}
