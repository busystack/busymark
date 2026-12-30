import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../app/app_settings.dart';
import '../app/busymark_design.dart';
import '../app/busymark_dialogs.dart';
import '../app/busymark_glyphs.dart';
import '../app/busymark_toast.dart';
import '../app/localization.dart';
import '../bookmarks/bookmark.dart';
import '../document/document_buffer.dart';
import '../document/workspace_model.dart';
import '../nextcloud_notes/application/nextcloud_connection.dart';
import '../search/search_session.dart';
import '../workspace/bookmark_resolution.dart';
import '../workspace/workspace_controller.dart';
import '../writerside/writerside_project.dart';
import 'bookmark_actions.dart';
import 'bookmark_icons.dart';

export 'bookmark_details.dart';

typedef BookmarkTargetSelection = BookmarkTarget Function();
typedef _Choice = ({
  String name,
  String detail,
  IconData icon,
  BookmarkTargetSelection select,
});

enum _Source { files, workspace, position, headings, notes, bookmarks }

/// Capture the destination before review. A selection can recheck its opening
/// and revision when the catalog transaction runs.
Future<BookmarkTargetSelection?> chooseBookmarkTarget(
  WidgetRef ref, {
  Bookmark? item,
  required Bookmarks catalog,
}) async {
  final context = ref.context;
  final l = context.l10n;
  final old = item?.target;
  final state = ref.read(workspaceControllerProvider);
  final workspace = ref.read(searchSessionProvider.notifier).workspaceVisible
      ? state.workspace
      : null;
  // Failure to open the optional Notes cache must leave local choices usable.
  final notes = ref.read(nextcloudNotesRepositoryProvider);
  if (notes.isLoading) {
    try {
      await ref.read(nextcloudNotesRepositoryProvider.future);
    } on Object {
      // The repository provider retains the error for Notes.
    }
    if (!context.mounted) return null;
  }
  final repository = ref.read(nextcloudNotesRepositoryProvider).value;
  final groups = <_Source, List<_Choice>>{_Source.files: []};
  void add(_Source group, _Choice choice) => (groups[group] ??= []).add(choice);
  if (workspace != null) {
    // Snapshot local identities once. A missing or inaccessible resource
    // must never prevent the native file chooser from being used.
    if (workspace.filesystemRootPath case final path?
        when path.isNotEmpty &&
            workspace.kind != WorkspaceKind.singleMarkdown) {
      final roots = {
        path,
        ...?workspace.writersideProject?.modules.map((m) => m.rootPath),
      };
      for (final root in roots) {
        final target = _capture(
          () => workspaceTarget(workspace, root, directory: true),
        );
        if (target == null) continue;
        add(_Source.workspace, (
          name: p.basename(root),
          detail: root,
          icon: bookmarkIcon(target),
          select: () => target,
        ));
      }
    }
    for (final buffer in state.documentBuffers) {
      if (buffer.filePath == null && !buffer.isRemote) continue;
      final origin = _capture(() => bufferTarget(workspace, buffer));
      if (origin == null) continue;
      BookmarkTarget selected([BookmarkAnchor? anchor]) {
        final current = ref.read(workspaceControllerProvider);
        final live = anchor != null
            ? current.activeBuffer
            : current.bufferForPath(buffer.filePath!);
        if (current.workspace?.id != workspace.id ||
            !_sameRevision(live, buffer)) {
          throw StateError('Document changed');
        }
        return origin.withAnchor(anchor);
      }

      if (buffer.filePath case final path?) {
        add(_Source.workspace, (
          name: buffer.displayName,
          detail: path,
          icon: bookmarkIcon(origin),
          select: selected,
        ));
      }
      if (!identical(buffer.opening, state.activeBuffer?.opening)) continue;
      final editor = buffer.editorState;
      final caret = editor.selection.extentOffset;
      if ((editor.mode == DocumentViewModePreference.source ||
              editor.mode == DocumentViewModePreference.split) &&
          caret >= 0 &&
          caret <= buffer.text.length) {
        add(_Source.position, (
          name: l.bookmarkPosition,
          detail: l.searchResultLine(
            buffer.displayName,
            '\n'.allMatches(buffer.text.substring(0, caret)).length + 1,
          ),
          icon: BusyMarkGlyphs.bookmark,
          select: () => selected(BookmarkAnchor.capture(buffer.text, caret)),
        ));
      }
      final headings = await bookmarkResolver(
        ref.container,
      ).outline(origin, buffer.text);
      if (!context.mounted) return null;
      if (headings.isNotEmpty) {
        for (final h in headings) {
          if (h.sourceStartOffset case final offset?) {
            add(_Source.headings, (
              name: h.text,
              detail: h.sourceStartLine == null
                  ? buffer.displayName
                  : l.searchResultLine(buffer.displayName, h.sourceStartLine!),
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
  }
  if (item != null) {
    for (final list in catalog.lists) {
      for (final b in list.entries) {
        if (b.id == item.id || b.target.anchor == null) continue;
        add(_Source.bookmarks, (
          name: b.name,
          detail: [
            catalog.listLabel(list),
            if (b.target.note == null) p.basename(b.target.path),
            if (b.target.anchor!.line case final line?) l.bookmarkLine(line),
          ].join(' · '),
          icon: bookmarkIcon(b.target),
          select: () => b.target,
        ));
      }
    }
  }
  if (repository != null) {
    for (final note in repository.notes) {
      if (repository.availableRecentNote(note.accountId, note.localId) ==
          null) {
        continue;
      }
      final account = repository.accountById(note.accountId)!;
      add(_Source.notes, (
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
  return _showTargetPicker(
    context,
    old,
    groups,
    (folder) => _browse(ref, old, folder),
  );
}

BookmarkTarget? _capture(BookmarkTargetSelection read) {
  try {
    return read();
  } on FileSystemException {
    return null;
  }
}

bool _sameRevision(DocumentBuffer? live, DocumentBuffer reviewed) =>
    live != null &&
    identical(live.opening, reviewed.opening) &&
    live.identity == reviewed.identity &&
    live.revision == reviewed.revision;

Future<BookmarkTarget?> _browse(
  WidgetRef ref,
  BookmarkTarget? old,
  bool folder,
) async {
  final context = ref.context;
  final l = context.l10n;
  final service = ref.read(workspaceServiceProvider);
  final path = folder
      ? await getDirectoryPath(
          confirmButtonText: l.choose,
          canCreateDirectories: false,
        )
      : (await openFile(
          acceptedTypeGroups: [
            XTypeGroup(
              label: l.files,
              extensions: const ['md', 'markdown', 'topic'],
            ),
          ],
          confirmButtonText: l.choose,
        ))?.path;
  if (path == null || !context.mounted) return null;
  final canonical = await File(path).resolveSymbolicLinks();
  if (folder) {
    final opened = await service.openPath(canonical);
    return workspaceTarget(opened, canonical, directory: true);
  }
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
  return BookmarkTarget.local(
    topic ? BookmarkKind.topic : BookmarkKind.document,
    canonical,
    owner: root,
  );
}

Future<BookmarkTargetSelection?> _showTargetPicker(
  BuildContext context,
  BookmarkTarget? old,
  Map<_Source, List<_Choice>> groups,
  Future<BookmarkTarget?> Function(bool) browse,
) {
  final l = context.l10n;
  final initial = switch (old) {
    BookmarkTarget(anchor: final anchor?) =>
      anchor.headingId == null ? _Source.position : _Source.headings,
    BookmarkTarget(note: _?) => _Source.notes,
    _ => _Source.files,
  };
  var source = groups.containsKey(initial) ? initial : _Source.files;
  _Choice? selected;
  BookmarkTarget? picked;
  String label(_Source source) => switch (source) {
    _Source.files => l.files,
    _Source.workspace => l.searchCurrentWorkspace,
    _Source.position => l.bookmarkPosition,
    _Source.headings => l.searchHeadingsCategory,
    _Source.notes => l.nextcloudNotes,
    _Source.bookmarks => l.bookmarks,
  };

  return showBusyMarkModalEditorDialog<BookmarkTargetSelection>(
    context,
    maxWidth: BusyMarkSizes.compactEditorWidth(context),
    builder: (_) => StatefulBuilder(
      builder: (context, setState) {
        final choices = groups[source]!;
        final choice = source == _Source.position ? choices.single : selected;
        final file = picked;
        final pick = source == _Source.files && file != null
            ? () => file
            : choice?.select;
        Widget browseRow({required bool folder}) {
          final path = file?.directory == folder ? file!.path : null;
          return BusyMarkActionRow(
            leading: Icon(
              folder ? BusyMarkGlyphs.folderOpen : BusyMarkGlyphs.documentOpen,
            ),
            title: folder
                ? l.openFolderOrWritersideProject
                : l.openMarkdownFile,
            subtitle: path,
            onTap: () async {
              try {
                final target = await browse(folder);
                if (context.mounted && target != null) {
                  setState(() => picked = target);
                }
              } on Object {
                if (context.mounted) {
                  BusyMarkToastOverlay.show(
                    context,
                    message: l.searchResourceUnavailable,
                  );
                }
              }
            },
          );
        }

        return BusyMarkModalEditorScaffold(
          title: old == null ? l.addBookmark : l.bookmarkChange,
          cancelLabel: l.cancel,
          saveLabel: old == null ? l.choose : l.save,
          onCancel: () => Navigator.pop(context),
          onSave: pick == null ? null : () => Navigator.pop(context, pick),
          children: [
            BusyMarkGroupedList(
              filled: true,
              children: [
                if (groups.length > 1)
                  BusyMarkComboRow<_Source>(
                    title: l.bookmarkTarget,
                    values: groups.keys.toList(),
                    labelFor: label,
                    selected: source,
                    onSelected: (value) => setState(() {
                      source = value;
                      selected = null;
                    }),
                  ),
                if (source == _Source.files) ...[
                  browseRow(folder: false),
                  browseRow(folder: true),
                ] else if (source == _Source.position)
                  BusyMarkActionRow(
                    leading: Icon(choice!.icon),
                    title: choice.detail,
                  ),
              ],
            ),
            if (choices.isNotEmpty && source != _Source.position) ...[
              const SizedBox(height: BusyMarkSpacing.md),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  maxHeight: BusyMarkSizes.sidebarComfortableRecordHeight * 5,
                ),
                child: ListView.builder(
                  key: ValueKey(source),
                  primary: false,
                  shrinkWrap: true,
                  itemCount: choices.length,
                  itemBuilder: (context, index) {
                    final row = choices[index];
                    return BusyMarkSidebarRecordRow<void>(
                      icon: row.icon,
                      title: row.name,
                      subtitle: row.detail,
                      tooltip: [row.name, row.detail].join('\n'),
                      pathSubtitle: source == _Source.workspace,
                      selected: row == selected,
                      onTap: () => setState(() => selected = row),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: BusyMarkSpacing.lg),
          ],
        );
      },
    ),
  );
}
