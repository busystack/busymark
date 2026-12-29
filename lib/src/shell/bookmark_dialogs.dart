import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../app/app_settings.dart';
import '../app/busymark_design.dart';
import '../app/busymark_dialogs.dart';
import '../app/busymark_glyphs.dart';
import '../app/busymark_native_controls.dart';
import '../app/localization.dart';
import '../bookmarks/bookmark.dart';
import '../bookmarks/bookmark_store.dart';
import '../document/document_origin.dart';
import '../document/workspace_model.dart';
import '../nextcloud_notes/application/nextcloud_connection.dart';
import '../nextcloud_notes/domain/notes_search.dart';
import '../search/search_session.dart';
import '../workspace/bookmark_resolution.dart';
import '../workspace/workspace_controller.dart';
import '../writerside/writerside_project.dart';
import 'bookmark_actions.dart';

typedef BookmarkDetails = ({String name, String description, String mnemonic});

class BookmarkDetailsDialog extends StatefulWidget {
  const BookmarkDetailsDialog({
    super.key,
    required this.title,
    required this.catalog,
    this.item,
    this.list,
  });
  final String title;
  final Bookmarks catalog;
  final Bookmark? item;
  final BookmarkList? list;
  @override
  State<BookmarkDetailsDialog> createState() => _BookmarkDetailsDialogState();
}

class _BookmarkDetailsDialogState extends State<BookmarkDetailsDialog> {
  late final name = TextEditingController(
    text: widget.item?.name ?? widget.list?.name,
  );
  late final description = TextEditingController(
    text: widget.item?.description,
  );
  late final mnemonic = TextEditingController(text: widget.item?.mnemonic);
  @override
  void dispose() {
    name.dispose();
    description.dispose();
    mnemonic.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final key = mnemonic.text.trim().toUpperCase();
    final valid =
        name.text.trim().isNotEmpty &&
        (widget.item == null
            ? !widget.catalog.lists.any(
                (g) => g != widget.list && g.name == name.text.trim(),
              )
            : key.isEmpty ||
                  RegExp(r'^[A-Z0-9]$').hasMatch(key) &&
                      !widget.catalog.entries.any(
                        (b) => b != widget.item && b.mnemonic == key,
                      ));
    void accept() {
      if (valid) {
        Navigator.pop(context, (
          name: name.text.trim(),
          description: description.text.trim(),
          mnemonic: key,
        ));
      }
    }

    return BusyMarkNativeDialogShell(
      title: widget.title,
      maxWidth: BusyMarkSizes.dialog,
      actions: [
        BusyMarkNativeDialogButton(
          label: l.cancel,
          onPressed: () => Navigator.pop(context),
        ),
        BusyMarkNativeDialogButton(
          label: widget.list == null && widget.item == null ? l.create : l.save,
          suggested: true,
          onPressed: valid ? accept : null,
        ),
      ],
      children: [
        BusyMarkNativeTextEntry(
          label: l.gitAuthorName,
          autofocus: true,
          controller: name,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => accept(),
        ),
        if (widget.item != null) ...[
          const SizedBox(height: BusyMarkSpacing.md),
          BusyMarkNativeTextEntry(
            label: l.bookmarkDescription,
            controller: description,
            maxLines: 3,
          ),
          const SizedBox(height: BusyMarkSpacing.md),
          BusyMarkNativeTextEntry(
            label: l.bookmarkMnemonic,
            hintText: 'A–Z · 0–9',
            controller: mnemonic,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => accept(),
          ),
        ],
      ],
    );
  }
}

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

/// All changes of identity require an explicit choice. Locating a moved
/// document preserves its anchor. Changing the target replaces the entire reference.
Future<BookmarkTarget?> chooseBookmarkTarget(
  WidgetRef ref, {
  Bookmark? item,
  bool locate = false,
}) async {
  final context = ref.context;
  final l = context.l10n;
  final old = item?.target;
  final state = ref.read(workspaceControllerProvider);
  final workspace = ref.read(searchSessionProvider.notifier).workspaceVisible
      ? state.workspace
      : null;
  final service = ref.read(workspaceServiceProvider);
  // Failure to open the optional Notes cache must leave local choices usable.
  final notes = ref.read(nextcloudNotesRepositoryProvider);
  if (notes.isLoading && (!locate || old?.note != null)) {
    try {
      await ref.read(nextcloudNotesRepositoryProvider.future);
    } on Object {
      // The repository provider retains the error for Notes.
    }
    if (!context.mounted) return null;
  }
  final repository = ref.read(nextcloudNotesRepositoryProvider).value;
  final choices =
      <
        ({
          String name,
          String detail,
          IconData icon,
          BookmarkTarget? Function() select,
        })
      >[];
  if (!locate || old?.note == null) {
    if (!locate || old?.directory == false) {
      choices.add((
        name: l.openMarkdownFile,
        detail: '',
        icon: BusyMarkGlyphs.document,
        select: () => null,
      ));
    }
    if (!locate || old?.directory == true) {
      choices.add((
        name: l.openFolderOrWritersideProject,
        detail: '',
        icon: BusyMarkGlyphs.folder,
        select: () => null,
      ));
    }
  }
  if (!locate && workspace != null) {
    if (workspace.filesystemRootPath case final path?
        when path.isNotEmpty &&
            workspace.kind != WorkspaceKind.singleMarkdown) {
      choices.add((
        name: p.basename(path),
        detail: path,
        icon: BusyMarkGlyphs.folder,
        select: () => workspaceTarget(workspace, path, directory: true),
      ));
      if (workspace.writersideProject case final project?) {
        for (final module in project.modules) {
          final root = module.rootPath;
          if (root != path) {
            choices.add((
              name: p.basename(root),
              detail: root,
              icon: BusyMarkGlyphs.writersideProject,
              select: () => workspaceTarget(workspace, root, directory: true),
            ));
          }
        }
      }
    }
    if (state.activeBuffer case final buffer?
        when item != null && (buffer.filePath != null || buffer.isRemote)) {
      BookmarkTarget selected(BookmarkAnchor anchor) {
        final live = ref.read(workspaceControllerProvider).activeBuffer;
        if (!identical(live?.opening, buffer.opening) ||
            live?.revision != buffer.revision) {
          throw StateError('Document changed');
        }
        return bufferTarget(workspace, buffer).withAnchor(anchor);
      }

      final editor = buffer.editorState;
      final caret = editor.selection.extentOffset;
      if ((editor.mode == DocumentViewModePreference.source ||
              editor.mode == DocumentViewModePreference.split) &&
          caret >= 0 &&
          caret <= buffer.text.length) {
        choices.add((
          name: l.bookmarkPosition,
          detail: l.searchResultLine(
            buffer.displayName,
            '\n'.allMatches(buffer.text.substring(0, caret)).length + 1,
          ),
          icon: BusyMarkGlyphs.bookmark,
          select: () => selected(BookmarkAnchor.capture(buffer.text, caret)),
        ));
      }
      // An inaccessible open document must not block access to the file picker.
      final headings =
          buffer.filePath == null ||
              FileSystemEntity.typeSync(buffer.filePath!, followLinks: false) ==
                  FileSystemEntityType.file
          ? await bookmarkResolver(
              ref.container,
            ).outline(bufferTarget(workspace, buffer), buffer.text)
          : null;
      if (!context.mounted) return null;
      if (headings != null) {
        for (final h in headings) {
          if (h.sourceStartOffset case final offset?) {
            choices.add((
              name: h.text,
              detail: buffer.displayName,
              icon: BusyMarkGlyphs.heading,
              select: () => selected(
                BookmarkAnchor.capture(
                  buffer.text,
                  offset,
                  heading: h,
                  uniqueHeading:
                      headings.where((v) => v.text == h.text).length == 1,
                ),
              ),
            ));
          }
        }
      }
    }
    for (final buffer in state.documentBuffers) {
      if (buffer.filePath != null) {
        choices.add((
          name: buffer.displayName,
          detail: buffer.filePath!,
          icon: BusyMarkGlyphs.document,
          select: () => bufferTarget(workspace, buffer),
        ));
      }
    }
  }
  if (!locate && item != null) {
    for (final b in ref.read(bookmarksProvider).requireValue.entries) {
      if (b != item && b.target.anchor != null) {
        choices.add((
          name: b.name,
          detail: b.target.location,
          icon: BusyMarkGlyphs.bookmark,
          select: () => b.target,
        ));
      }
    }
  }
  if (repository != null && (!locate || old?.note != null)) {
    for (final note in repository.notes) {
      if (repository.availableRecentNote(note.accountId, note.localId) ==
          null) {
        continue;
      }
      final account = repository.accountById(note.accountId)!;
      choices.add((
        name: note.title,
        detail:
            '${account.loginName} · ${account.server.host} · ${note.category}',
        icon: BusyMarkGlyphs.documentHistory,
        select: () => BookmarkTarget.remote(
          NextcloudNoteReference(
            accountId: note.accountId,
            localId: note.localId,
          ),
        ),
      ));
    }
  }
  final title = locate
      ? l.bookmarkLocate
      : item == null
      ? l.addBookmark
      : l.bookmarkChange;
  var filter = '';
  final index = await showBusyMarkModalDialog<int>(
    context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final shown = choices.indexed.where((entry) {
          final choice = entry.$2;
          return filter.isEmpty ||
              normalizeNotesSearch(
                '${choice.name} ${choice.detail}',
              ).contains(filter);
        }).toList();
        Widget row(int index) {
          final (i, choice) = shown[index];
          return BusyMarkActionRow(
            title: choice.name,
            subtitle: choice.detail.isEmpty ? null : choice.detail,
            leading: Icon(choice.icon),
            onTap: () => Navigator.pop(context, i),
          );
        }

        return BusyMarkNativeDialogShell(
          title: title,
          actions: [
            BusyMarkNativeDialogButton(
              label: l.cancel,
              onPressed: () => Navigator.pop(context),
            ),
          ],
          children: [
            if (old != null) Text(old.location),
            if (choices.length > 8) ...[
              BusyMarkNativeTextEntry(
                label: l.search,
                autofocus: true,
                onChanged: (query) =>
                    setState(() => filter = normalizeNotesSearch(query.trim())),
                onSubmitted: (_) {
                  if (shown.length == 1) {
                    Navigator.pop(context, shown.single.$1);
                  }
                },
              ),
              const SizedBox(height: BusyMarkSpacing.md),
            ],
            if (shown.isEmpty)
              Text(choices.isEmpty ? l.searchAccountUnavailable : l.noResults)
            else if (choices.length > 8)
              SizedBox(
                height: BusyMarkSizes.sidebarComfortableRecordHeight * 6,
                child: ListView.builder(
                  key: ValueKey(filter),
                  primary: false,
                  itemCount: shown.length,
                  itemBuilder: (_, i) => row(i),
                ),
              )
            else
              for (var i = 0; i < shown.length; i++) row(i),
          ],
        );
      },
    ),
  );
  if (index == null || !context.mounted) return null;
  final choice = choices[index];
  var next = choice.select();
  if (next == null) {
    final folder = choice.icon == BusyMarkGlyphs.folder;
    final path = folder
        ? await getDirectoryPath(confirmButtonText: l.open)
        : (await openFile(
            acceptedTypeGroups: [
              XTypeGroup(
                label: l.files,
                extensions: const ['md', 'markdown', 'topic'],
              ),
            ],
            confirmButtonText: l.open,
          ))?.path;
    if (path == null || !context.mounted) return null;
    final canonical = await File(path).resolveSymbolicLinks();
    if (folder) {
      final opened = await service.openPath(canonical);
      next = workspaceTarget(opened, canonical, directory: true);
    } else {
      String? root;
      if (old?.owner != null && p.isWithin(old!.owner!, canonical)) {
        root = old.owner;
      }
      var parent = p.dirname(canonical);
      while (parent != p.dirname(parent)) {
        if (WritersideProjectService.isModuleRoot(parent)) {
          root ??= parent;
          break;
        }
        parent = p.dirname(parent);
      }
      final topic =
          p.extension(canonical) == '.topic' || parent != p.dirname(parent);
      if (topic && root == null) throw StateError('No Writerside module');
      next = BookmarkTarget.local(
        topic ? BookmarkKind.topic : BookmarkKind.document,
        canonical,
        owner: root,
      );
    }
  }
  return locate ? next.withAnchor(old!.anchor) : next;
}
