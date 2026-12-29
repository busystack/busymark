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
  BookmarkResolver(
    this.service,
    this.buffers,
    this.repository, {
    this.readIdentity = LinuxFileIdentity.durable,
  });
  final String? Function(String) readIdentity;
  bool _comparable(String? stored, String? actual) =>
      LinuxFileIdentity.isDurable(stored) &&
      LinuxFileIdentity.isDurable(actual) &&
      stored!.startsWith("${actual!.split(':').take(2).join(':')}:") &&
      stored.contains(':handle:') == actual.contains(':handle:');
  final WorkspaceService service;
  final Iterable<DocumentBuffer> buffers;
  final NotesRepository? repository;

  bool current(BookmarkTarget t) {
    try {
      if (t.note case final note?) {
        return repository?.availableRecentNote(note.accountId, note.localId) !=
            null;
      }
      return LinuxFileIdentity.isDurable(t.identity) &&
          readIdentity(t.path) == t.identity &&
          (t.owner == null ||
              LinuxFileIdentity.isDurable(t.ownerIdentity) &&
                  readIdentity(t.owner!) == t.ownerIdentity);
    } on FileSystemException {
      return false;
    }
  }

  Future<BookmarkStatus> _availability(BookmarkTarget t) async {
    try {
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
      } else {
        // A changed device number may be a remount, and missing birth/handle
        // evidence may be temporary. Neither authorizes cleanup or rebinding.
        if (!LinuxFileIdentity.isDurable(t.identity) ||
            t.owner != null &&
                !_comparable(t.ownerIdentity, readIdentity(t.owner!))) {
          return BookmarkStatus.unavailable;
        }
        final type = await FileSystemEntity.type(t.path, followLinks: false);
        if (type == FileSystemEntityType.notFound) {
          // An absent mount or unreadable parent is not evidence of deletion.
          final parent = p.dirname(t.path);
          if (t.owner != null && readIdentity(t.owner!) != t.ownerIdentity) {
            return BookmarkStatus.unavailable;
          }
          // For a missing subtree, the verified owning workspace is still
          // evidence of mounted storage, even when the immediate parent is gone.
          final ancestor = await Directory(parent).exists() ? parent : t.owner;
          if (ancestor == null) return BookmarkStatus.unavailable;
          final device = readIdentity(ancestor)?.split(':').take(2).join(':');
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
        final identity = readIdentity(t.path);
        if (!_comparable(t.identity, identity)) {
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
      return current(t) ? BookmarkStatus.available : BookmarkStatus.unavailable;
    } on Object {
      return BookmarkStatus.unavailable;
    }
  }

  Future<BookmarkStatus> resolve(BookmarkTarget target) async {
    final status = await _availability(target);
    if (status != BookmarkStatus.available || target.anchor == null) {
      return status;
    }
    try {
      final offset = await this.offset(target, await _source(target));
      if (!current(target)) return BookmarkStatus.unavailable;
      return offset == null
          ? BookmarkStatus.unresolved
          : BookmarkStatus.available;
    } on Object {
      return BookmarkStatus.unavailable;
    }
  }

  Future<String> _source(BookmarkTarget t) async {
    final buffer = buffers.where((b) => matchesBookmark(t, b)).firstOrNull;
    if (buffer != null) return buffer.text;
    if (t.note case final note?) {
      return repository!
          .availableRecentNote(note.accountId, note.localId)!
          .content;
    }
    return service.loadText(t.path);
  }

  /// Each pass owns a single revision per destination. Never retain document
  /// text across refreshes or read it just to test for a missing destination.
  Future<Map<String, BookmarkStatus>> resolveMany(
    Iterable<Bookmark> items, {
    required bool Function() isCurrent,
    bool missingOnly = false,
  }) async {
    final groups = <Object, List<Bookmark>>{};
    for (final item in items) {
      final t = item.target;
      final key = (
        t.kind,
        t.path,
        t.identity,
        t.owner,
        t.ownerIdentity,
        t.note,
      );
      (groups[key] ??= []).add(item);
    }
    final result = <String, BookmarkStatus>{};
    for (final group in groups.values) {
      if (!isCurrent()) break;
      final t = group.first.target;
      final status = await _availability(t);
      for (final item in group) {
        result[item.id] = status;
      }
      if (missingOnly || status != BookmarkStatus.available || !isCurrent()) {
        continue;
      }
      final anchored = group.where((b) => b.target.anchor != null);
      if (anchored.isEmpty) continue;
      try {
        final source = await _source(t);
        if (!isCurrent()) break;
        final digest = sourceDigest(source);
        final headings =
            anchored.any((b) {
              final a = b.target.anchor!;
              return a.headingId != null && a.digest != digest;
            })
            ? await outline(t, source)
            : const <DocumentOutlineHeading>[];
        if (!isCurrent()) break;
        for (final item in anchored) {
          if (item.target.anchor!.resolve(
                source,
                headings: headings,
                currentDigest: digest,
              ) ==
              null) {
            result[item.id] = BookmarkStatus.unresolved;
          }
        }
        if (!current(t)) {
          for (final item in group) {
            result[item.id] = BookmarkStatus.unavailable;
          }
        }
      } on Object {
        for (final item in anchored) {
          result[item.id] = BookmarkStatus.unavailable;
        }
      }
    }
    return result;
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
    final digest = sourceDigest(source);
    return anchor.resolve(
      source,
      currentDigest: digest,
      headings: anchor.headingId == null || digest == anchor.digest
          ? const []
          : await outline(target, source),
    );
  }
}
