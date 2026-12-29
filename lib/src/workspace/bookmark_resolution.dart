import 'dart:io';

import 'package:path/path.dart' as p;

import '../app/app_settings.dart';
import '../bookmarks/bookmark.dart';
import '../core/linux_file_identity.dart';
import '../core/source_digest.dart';
import '../document/document_buffer.dart';
import '../document/workspace_model.dart';
import '../markdown/document_outline.dart';
import '../markup/markdown_mode.dart';
import '../markup/writerside_editing_adapter.dart';
import '../nextcloud_notes/application/notes_repository.dart';
import '../nextcloud_notes/domain/notes_models.dart';
import '../writerside/writerside_project.dart';
import 'workspace_service.dart';

BookmarkTarget workspaceTarget(
  Workspace workspace,
  String path, {
  bool directory = false,
}) {
  if (directory) {
    final project = workspace.writersideProject;
    final module = workspace.writersideModule;
    final kind = project?.rootPath == path && module?.rootPath != path
        ? BookmarkKind.project
        : module?.rootPath == path ||
              (project?.modules.any((m) => m.rootPath == path) ?? false)
        ? BookmarkKind.module
        : BookmarkKind.folder;
    return BookmarkTarget.local(kind, path);
  }
  final file = workspace.fileByPath(path);
  final topic =
      file?.kind == DocumentKind.writersideXmlTopic ||
      file?.kind == DocumentKind.writersideMarkdownTopic ||
      workspace.writersideProject?.modules.any(
            (m) => m.topics.any((t) => t.filePath == path),
          ) ==
          true ||
      workspace.writersideModule?.topics.any((t) => t.filePath == path) == true;
  final root = workspace.filesystemRootPath;
  return BookmarkTarget.local(
    topic ? BookmarkKind.topic : BookmarkKind.document,
    path,
    owner:
        root != null &&
            workspace.kind != WorkspaceKind.singleMarkdown &&
            p.isWithin(root, path)
        ? root
        : null,
  );
}

BookmarkTarget bufferTarget(Workspace workspace, DocumentBuffer buffer) =>
    buffer.remoteNote == null
    ? workspaceTarget(workspace, buffer.filePath!)
    : BookmarkTarget.remote(buffer.remoteNote!);

BookmarkTarget recentTarget(RecentResource resource) {
  if (resource.accountId case final id?) {
    return BookmarkTarget.remote(
      NextcloudNoteReference(accountId: id, localId: resource.localId!),
    );
  }
  final kind = resource.isDocument
      ? resource.kind.startsWith('writerside')
            ? BookmarkKind.topic
            : BookmarkKind.document
      : resource.kind == WorkspaceKind.writersideModule.name
      ? WritersideProjectService.isModuleRoot(resource.path)
            ? BookmarkKind.module
            : BookmarkKind.project
      : BookmarkKind.folder;
  return BookmarkTarget.local(kind, resource.path, owner: resource.ownerRoot);
}

bool matchesBookmark(BookmarkTarget target, DocumentBuffer buffer) =>
    target.note != null
    ? buffer.remoteNote == target.note
    : buffer.filePath == target.path;

class BookmarkResolver {
  BookmarkResolver(this.service, this.buffers, this.repository);
  final WorkspaceService service;
  final Iterable<DocumentBuffer> buffers;
  final NotesRepository? repository;

  bool current(BookmarkTarget t) {
    try {
      if (t.note case final note?) {
        return repository?.availableRecentNote(note.accountId, note.localId) !=
            null;
      }
      return t.identity != null &&
          LinuxFileIdentity.read(t.path) == t.identity &&
          (t.owner == null ||
              LinuxFileIdentity.read(t.owner!) == t.ownerIdentity);
    } on FileSystemException {
      return false;
    }
  }

  Future<BookmarkStatus> resolve(BookmarkTarget t) async {
    try {
      String? content;
      if (t.note case final note?) {
        if (repository?.accountById(note.accountId)?.disconnectPending !=
            false) {
          return BookmarkStatus.unavailable;
        }
        final item = repository!.noteById(note.localId);
        if (item == null ||
            item.accountId != note.accountId ||
            item.syncState == NoteSyncState.deletedRemotely) {
          return BookmarkStatus.missing;
        }
        if (!current(t)) return BookmarkStatus.unavailable;
        content = item.content;
      } else {
        final type = await FileSystemEntity.type(t.path, followLinks: false);
        if (type == FileSystemEntityType.notFound) {
          // An absent mount or unreadable parent is not evidence of deletion.
          final parent = p.dirname(t.path);
          if (t.owner != null &&
              LinuxFileIdentity.read(t.owner!) != t.ownerIdentity) {
            return BookmarkStatus.unavailable;
          }
          // For a missing subtree, the verified owning workspace is still
          // evidence of mounted storage, even when the immediate parent is gone.
          final ancestor = await Directory(parent).exists() ? parent : t.owner;
          if (ancestor == null) return BookmarkStatus.unavailable;
          final device = LinuxFileIdentity.read(
            ancestor,
          )?.split(':').take(2).join(':');
          if (device == null || !t.identity!.startsWith('$device:')) {
            return BookmarkStatus.unavailable;
          }
          try {
            await File(t.path).resolveSymbolicLinks();
            return BookmarkStatus.unavailable;
          } on FileSystemException catch (e) {
            return e.osError?.errorCode == 2
                ? BookmarkStatus.missing
                : BookmarkStatus.unavailable;
          }
        }
        if (t.owner != null && !await Directory(t.owner!).exists()) {
          return BookmarkStatus.unavailable;
        }
        final identity = LinuxFileIdentity.read(t.path);
        if (identity == null ||
            !t.identity!.startsWith(
              '${identity.split(':').take(2).join(':')}:',
            )) {
          return BookmarkStatus.unavailable;
        }
        if (type !=
                (t.directory
                    ? FileSystemEntityType.directory
                    : FileSystemEntityType.file) ||
            !current(t)) {
          return BookmarkStatus.missing;
        }
        if (t.directory) {
          await Directory(t.path).list(followLinks: false).isEmpty;
          if (t.kind == BookmarkKind.module &&
              !WritersideProjectService.isModuleRoot(t.path)) {
            return BookmarkStatus.missing;
          }
          if (t.kind == BookmarkKind.project) {
            final roots = await const WritersideProjectService()
                .discoverModuleRoots(t.path);
            if (roots.roots.isEmpty) {
              return roots.complete
                  ? BookmarkStatus.missing
                  : BookmarkStatus.unavailable;
            }
          }
        } else {
          final handle = await File(t.path).open();
          await handle.close();
        }
      }
      if (t.anchor != null) {
        final buffer = buffers.where((b) => matchesBookmark(t, b)).firstOrNull;
        content = buffer?.text ?? content ?? await service.loadText(t.path);
        if (await offset(t, content) == null) return BookmarkStatus.unresolved;
      }
      return current(t) ? BookmarkStatus.available : BookmarkStatus.unavailable;
    } on Object {
      return BookmarkStatus.unavailable;
    }
  }

  Future<List<DocumentOutlineHeading>> outline(
    BookmarkTarget target,
    String source,
  ) async {
    if (p.extension(target.path).toLowerCase() == '.topic') {
      return const WritersideEditingAdapter()
              .parseXml(filePath: target.path, source: source)
              ?.outline ??
          const [];
    }
    final document = await service.markdownParser.parseAsync(
      filePath: target.note == null ? target.path : 'note.md',
      source: source,
      mode: target.kind == BookmarkKind.topic
          ? MarkdownMode.writersideMarkdown
          : MarkdownMode.gfm,
      validateLocalReferences: false,
    );
    return document.headings.map(DocumentOutlineHeading.fromMarkdown).toList();
  }

  Future<int?> offset(BookmarkTarget target, String source) async {
    final anchor = target.anchor!;
    return anchor.resolve(
      source,
      headings:
          anchor.headingId == null || sourceDigest(source) == anchor.digest
          ? const []
          : await outline(target, source),
    );
  }
}
