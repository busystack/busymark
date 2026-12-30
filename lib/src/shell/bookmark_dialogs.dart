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
import 'bookmark_icons.dart';

export 'bookmark_details.dart';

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
        icon: bookmarkKindIcon(
          workspaceBookmarkKind(workspace, path, directory: true),
        ),
        select: () => workspaceTarget(workspace, path, directory: true),
      ));
      if (workspace.writersideProject case final project?) {
        for (final module in project.modules) {
          final root = module.rootPath;
          if (root != path) {
            choices.add((
              name: p.basename(root),
              detail: root,
              icon: bookmarkKindIcon(BookmarkKind.module),
              select: () => workspaceTarget(workspace, root, directory: true),
            ));
          }
        }
      }
    }
    if (state.activeBuffer case final buffer?
        when buffer.filePath != null || buffer.isRemote) {
      final origin =
          buffer.filePath == null ||
              FileSystemEntity.typeSync(buffer.filePath!, followLinks: false) ==
                  FileSystemEntityType.file
          ? bufferTarget(workspace, buffer)
          : null;
      BookmarkTarget selected(BookmarkAnchor anchor) {
        final live = ref.read(workspaceControllerProvider).activeBuffer;
        if (!identical(live?.opening, buffer.opening) ||
            live?.revision != buffer.revision) {
          throw StateError('Document changed');
        }
        return origin!.withAnchor(anchor);
      }

      final editor = buffer.editorState;
      final caret = editor.selection.extentOffset;
      if (origin != null &&
          (editor.mode == DocumentViewModePreference.source ||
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
      final headings = origin == null
          ? null
          : await bookmarkResolver(ref.container).outline(origin, buffer.text);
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
          icon: bookmarkKindIcon(
            workspaceBookmarkKind(workspace, buffer.filePath!),
            path: buffer.filePath!,
          ),
          select: () {
            final live = ref
                .read(workspaceControllerProvider)
                .bufferForPath(buffer.filePath!);
            if (!identical(live?.opening, buffer.opening) ||
                live?.revision != buffer.revision) {
              throw StateError('Document changed');
            }
            return bufferTarget(workspace, buffer);
          },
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
          icon: bookmarkIcon(b.target),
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
        icon: bookmarkKindIcon(BookmarkKind.note),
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
