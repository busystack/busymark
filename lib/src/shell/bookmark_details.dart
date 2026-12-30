import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../app/busymark_design.dart';
import '../app/busymark_dialogs.dart';
import '../app/busymark_native_controls.dart';
import '../app/localization.dart';
import '../bookmarks/bookmark.dart';

Future<bool> confirmBookmarkRemoval(
  BuildContext context,
  String title,
  Iterable<String> names,
) async =>
    await showBusyMarkModalDialog<bool>(
      context,
      builder: (context) => BusyMarkNativeDialogShell(
        title: title,
        actions: [
          BusyMarkNativeDialogButton(
            label: context.l10n.cancel,
            onPressed: () => Navigator.pop(context),
          ),
          BusyMarkNativeDialogButton(
            label: context.l10n.removeAction,
            destructive: true,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
        children: [Text(names.join('\n'))],
      ),
    ) ==
    true;

typedef BookmarkDetails = ({String name, String description, String listId});

Future<BookmarkDetails?> showBookmarkDetails(
  BuildContext context,
  Bookmark item,
  Bookmarks catalog, {
  String? currentListId,
}) => showBusyMarkModalEditorDialog<BookmarkDetails>(
  context,
  maxWidth: BusyMarkSizes.compactEditorWidth(context),
  builder: (_) => BookmarkDetailsDialog(
    item: item,
    catalog: catalog,
    currentListId: currentListId,
  ),
);

class BookmarkDetailsDialog extends StatefulWidget {
  const BookmarkDetailsDialog({
    super.key,
    required this.item,
    required this.catalog,
    this.currentListId,
  });
  final Bookmark item;
  final Bookmarks catalog;
  final String? currentListId;

  @override
  State<BookmarkDetailsDialog> createState() => _BookmarkDetailsDialogState();
}

class _BookmarkDetailsDialogState extends State<BookmarkDetailsDialog> {
  late final name = TextEditingController(text: widget.item.name)
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.item.name.length,
    );
  late final description = TextEditingController(text: widget.item.description);
  late String listId = widget.currentListId ?? widget.catalog.lastUsedId;
  // The dialog reviews a fixed catalog. Avoid scanning the lists for every
  // menu label on each keystroke.
  late final listLabels = {
    for (final list in widget.catalog.lists)
      list.id: widget.catalog.listLabel(list),
  };
  late bool canSave = name.text.trim().isNotEmpty;

  @override
  void dispose() {
    name.dispose();
    description.dispose();
    super.dispose();
  }

  void accept() {
    if (name.text.trim().isEmpty) return;
    Navigator.pop(context, (
      name: name.text.trim(),
      description: description.text.trim(),
      listId: listId,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final adding = widget.currentListId == null;
    return BusyMarkModalEditorScaffold(
      title: adding ? l.addBookmark : l.bookmarkEdit,
      cancelLabel: l.cancel,
      saveLabel: adding ? l.addAction : l.save,
      onCancel: () => Navigator.pop(context),
      onSave: canSave ? accept : null,
      children: [
        BusyMarkGroupedList(
          filled: true,
          children: [
            BusyMarkGroupedTextEntry(
              label: l.resourceName,
              autofocus: true,
              controller: name,
              textInputAction: TextInputAction.done,
              onChanged: (value) {
                final valid = value.trim().isNotEmpty;
                if (valid != canSave) setState(() => canSave = valid);
              },
              onSubmitted: (_) => accept(),
            ),
            BusyMarkGroupedTextEntry(
              label: l.bookmarkDescription,
              controller: description,
              minLines: 3,
              maxLines: 10,
              alignLabelWithHint: true,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
            ),
            BusyMarkComboRow<String>(
              title: l.bookmarkList,
              values: listLabels.keys.toList(),
              selected: listId,
              labelFor: (id) => listLabels[id]!,
              onSelected: (id) => setState(() => listId = id),
            ),
          ],
        ),
        const SizedBox(height: BusyMarkSpacing.lg),
      ],
    );
  }
}
