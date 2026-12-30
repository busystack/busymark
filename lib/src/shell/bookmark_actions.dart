import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../app/app_settings.dart';
import '../app/busymark_design.dart';
import '../app/busymark_glyphs.dart';
import '../app/busymark_toast.dart';
import '../app/localization.dart';
import '../bookmarks/bookmark.dart';
import '../bookmarks/bookmark_store.dart';
import '../core/debug_log.dart';
import '../core/source_digest.dart';
import '../document/document_buffer.dart';
import '../document/workspace_model.dart';
import '../markdown/document_outline.dart';
import '../nextcloud_notes/application/nextcloud_connection.dart';
import '../search/search_session.dart';
import '../workspace/bookmark_resolution.dart';
import '../workspace/workspace_controller.dart';
import '../writerside/writerside_parsers.dart';
import 'bookmark_details.dart';
import 'search/match_navigation.dart';
import 'workspace_navigation.dart';

BusyMarkPopupMenuItem<T> bookmarkMenuItem<T>(BuildContext context, T action) =>
    BusyMarkPopupMenuItem(
      value: action,
      label: context.l10n.addBookmark,
      icon: BusyMarkGlyphs.bookmark,
    );

Future<void> editBookmarks(
  WidgetRef ref,
  Bookmarks Function(Bookmarks) edit, {
  bool adding = false,
}) async {
  final context = ref.context;
  try {
    await ref.read(bookmarksProvider.notifier).edit(edit);
    if (context.mounted && adding) {
      BusyMarkToastOverlay.show(context, message: context.l10n.bookmarkAdded);
    }
  } on Object catch (error, stack) {
    busyMarkDebugLogError(
      '[BusyMark] Could not persist bookmarks',
      error,
      stack,
    );
    if (context.mounted) {
      BusyMarkToastOverlay.show(
        context,
        message: context.l10n.bookmarkFailure,
        priority: BusyMarkToastPriority.high,
      );
    }
  }
}

BookmarkResolver bookmarkResolver(ProviderContainer container) =>
    BookmarkResolver(
      container.read(workspaceServiceProvider),
      container.read(workspaceControllerProvider).documentBuffers,
      container.exists(nextcloudNotesRepositoryProvider)
          ? container.read(nextcloudNotesRepositoryProvider).value
          : null,
    );

Future<void> editBookmarkDetails(
  WidgetRef ref,
  Bookmark item, {
  bool remove = false,
}) async {
  final context = ref.context;
  final reviewed = ref.read(bookmarksProvider).value;
  final origin = reviewed?.listContaining(item.id);
  if (reviewed == null || origin == null) {
    BusyMarkToastOverlay.show(context, message: context.l10n.bookmarkFailure);
    return;
  }
  BookmarkDetails? value;
  if (remove) {
    if (!await confirmBookmarkRemoval(context, context.l10n.bookmarkRemove, [
      item.name,
    ])) {
      return;
    }
  } else {
    value = await showBookmarkDetails(
      context,
      item,
      reviewed,
      currentListId: origin.id,
    );
    if (value == null) return;
  }
  if (!context.mounted) return;
  await editBookmarks(ref, (catalog) {
    final current = catalog
        .list(origin.id)
        .entries
        .where((b) => b.id == item.id)
        .firstOrNull;
    if (jsonEncode(current) != jsonEncode(item)) {
      throw StateError('Bookmark changed');
    }
    return remove
        ? catalog.remove({item.id})
        : catalog.replace(
            item.copyWith(name: value!.name, description: value.description),
            to: value.listId,
          );
  });
}

Future<String> _initialName(
  Bookmark item,
  BookmarkResolver resolver,
  Workspace? workspace,
  DocumentBuffer? buffer,
  AppLocalizations l,
) async {
  final t = item.target;
  final path = t.path;
  final anchor = t.anchor;
  if (anchor?.headingText case final heading?) return heading;
  if (anchor?.line case final line?) {
    return l.searchResultLine(buffer?.displayName ?? item.name, line);
  }
  if (t.note case final note?) {
    final title = resolver.repository
        ?.availableRecentNote(note.accountId, note.localId)
        ?.title;
    return title == null || title.trim().isEmpty ? item.name : title;
  }
  if (t.kind == BookmarkKind.module || t.kind == BookmarkKind.topic) {
    final modules = [
      ?workspace?.writersideModule,
      ...?workspace?.writersideProject?.modules,
    ];
    if (t.kind == BookmarkKind.module) {
      final module = modules.where((m) => m.rootPath == path).firstOrNull;
      final config =
          module?.config ??
          const WritersideConfigParser().parse(
            p.join(path, 'writerside.cfg'),
            await resolver.service.loadText(p.join(path, 'writerside.cfg')),
          );
      final name = config.moduleName;
      if (name != null && name.trim().isNotEmpty) return name;
    } else {
      final known = modules
          .expand((m) => m.topics)
          .where((t) => t.filePath == path)
          .firstOrNull;
      if (buffer == null && known != null && known.title?.isNotEmpty == true) {
        return known.title!;
      }
      final source = buffer?.text ?? await resolver.service.loadText(path);
      const parser = WritersideTopicParser();
      final topic = p.extension(path).toLowerCase() == '.topic'
          ? parser.parseXml(filePath: path, source: source)
          : parser.parseMarkdown(
              filePath: path,
              source: source,
              topicsRoot: p.dirname(path),
            );
      if (topic.title?.trim().isNotEmpty == true) return topic.title!;
    }
  }
  return item.name;
}

Future<void> addBookmark(
  WidgetRef ref,
  Bookmark Function() capture, {
  bool Function()? valid,
  String? title,
}) async {
  final context = ref.context;
  try {
    final item = capture();
    final target = item.target;
    final container = ref.container;
    final origin = container.read(workspaceControllerProvider);
    final buffer = origin.documentBuffers
        .where((b) => matchesBookmark(target, b))
        .firstOrNull;
    final l = context.l10n;
    final note = target.note;
    if (note != null &&
        container.read(nextcloudNotesRepositoryProvider).value == null) {
      await container.read(nextcloudNotesRepositoryProvider.future);
    }
    final resolver = bookmarkResolver(container);
    final revision = note == null
        ? null
        : resolver.repository
              ?.availableRecentNote(note.accountId, note.localId)
              ?.revision;
    bool current() {
      if (!context.mounted || valid?.call() == false) return false;
      final state = container.read(workspaceControllerProvider);
      final live = state.documentBuffers
          .where((b) => matchesBookmark(target, b))
          .firstOrNull;
      final now = bookmarkResolver(container);
      return state.workspace?.id == origin.workspace?.id &&
          identical(live?.opening, buffer?.opening) &&
          live?.identity == buffer?.identity &&
          live?.revision == buffer?.revision &&
          (target.anchor == null ||
              identical(state.activeBuffer?.opening, buffer?.opening)) &&
          (note == null ||
              revision != null &&
                  now.repository
                          ?.availableRecentNote(note.accountId, note.localId)
                          ?.revision ==
                      revision) &&
          now.current(target);
    }

    final catalog = await container.read(bookmarksProvider.future);
    final name = await _initialName(
      item,
      resolver,
      origin.workspace,
      buffer,
      l,
    );
    if (!context.mounted || !current()) throw StateError('Target unavailable');
    final value = await showBookmarkDetails(
      context,
      item.copyWith(name: title ?? name),
      catalog,
    );
    if (!context.mounted || value == null) return;
    await editBookmarks(ref, (catalog) {
      if (!current()) throw StateError('Bookmark target changed');
      return catalog.add(
        Bookmark(
          target,
          value.name,
          id: item.id,
          description: value.description,
        ),
        to: value.listId,
      );
    }, adding: true);
  } on Object catch (error, stack) {
    busyMarkDebugLogError('[BusyMark] Could not add bookmark', error, stack);
    if (context.mounted) {
      BusyMarkToastOverlay.show(
        context,
        message: context.l10n.searchResourceUnavailable,
      );
    }
  }
}

Future<void> addBufferBookmark(
  WidgetRef ref,
  DocumentBuffer buffer, {
  DocumentOutlineHeading? heading,
  int? offset,
}) async {
  final context = ref.context;
  final state = ref.read(workspaceControllerProvider);
  final workspace = state.workspace;
  if (workspace == null ||
      buffer.remoteNote == null && buffer.filePath == null) {
    return;
  }
  bool valid() {
    final live = ref.read(workspaceControllerProvider);
    return live.workspace?.id == workspace.id &&
        live.documentBuffers.any(
          (b) =>
              identical(b.opening, buffer.opening) &&
              b.revision == buffer.revision &&
              b.identity == buffer.identity,
        );
  }

  try {
    final target = bufferTarget(workspace, buffer);
    BookmarkAnchor? anchor;
    if (heading != null) {
      final headings = await bookmarkResolver(
        ref.container,
      ).outline(target, buffer.text);
      final matches = headings.where((h) => h.text == heading.text);
      // Writerside can expand variables in the visible title. Use the
      // authored heading at the reviewed source location for its anchor.
      final parsed =
          matches.where((h) => h.id == heading.id).singleOrNull ??
          matches.singleOrNull ??
          (target.kind == BookmarkKind.topic &&
                  heading.sourceStartOffset != null
              ? headings
                    .where(
                      (h) =>
                          h.sourceStartOffset == heading.sourceStartOffset &&
                          h.level == heading.level,
                    )
                    .singleOrNull
              : null);
      final start = parsed?.sourceStartOffset;
      if (parsed == null || start == null) {
        throw StateError('Unresolved heading');
      }
      anchor = BookmarkAnchor.capture(
        buffer.text,
        start,
        heading: parsed,
        uniqueHeading: headings.where((h) => h.text == parsed.text).length == 1,
      );
    } else if (offset != null) {
      anchor = BookmarkAnchor.capture(buffer.text, offset);
    }
    if (!context.mounted || !valid()) return;
    await addBookmark(
      ref,
      () => Bookmark(target.withAnchor(anchor), buffer.displayName),
      valid: valid,
      title: heading?.text,
    );
  } on Object catch (error, stack) {
    busyMarkDebugLogError(
      '[BusyMark] Could not capture document bookmark',
      error,
      stack,
    );
    if (context.mounted) {
      BusyMarkToastOverlay.show(
        context,
        message: context.l10n.searchResourceUnavailable,
      );
    }
  }
}

Future<void> openBookmark(WidgetRef ref, Bookmark item) {
  final container = ref.container;
  final navigation = ref.read(workspaceNavigationProvider);
  final origin = ref.read(searchSessionProvider);
  final target = item.target;
  bool retained() {
    final live = container.read(bookmarksProvider).value?.find(item.id)?.target;
    return identical(live, target) ||
        live != null && jsonEncode(live) == jsonEncode(target);
  }

  return navigation.run((bookmark: item.id), (_, current) async {
    try {
      if (target.note != null) {
        await container.read(nextcloudNotesRepositoryProvider.future);
      }
      if (!current()) return;
      final resolver = bookmarkResolver(container);
      final status = await resolver.resolve(target);
      if (!current() ||
          !retained() ||
          container.read(searchSessionProvider).requestRevision !=
              origin.requestRevision) {
        return;
      }
      if (status != BookmarkStatus.available) {
        final context = navigation.dialogContext;
        if (context != null && context.mounted) {
          BusyMarkToastOverlay.show(
            context,
            message: bookmarkStatusText(context, status),
          );
        }
        return;
      }
      final resource = RecentResource(
        path: target.path,
        document: !target.directory,
        ownerRoot: target.owner,
        accountLabel: target.note == null
            ? null
            : resolver.repository
                  ?.accountById(target.note!.accountId)
                  ?.server
                  .toString(),
        kind: switch (target.kind) {
          BookmarkKind.folder => WorkspaceKind.markdownFolder.name,
          BookmarkKind.project ||
          BookmarkKind.module => WorkspaceKind.writersideModule.name,
          BookmarkKind.note => 'nextcloudNote',
          BookmarkKind.document => 'markdown',
          BookmarkKind.topic => 'writersideTopic',
        },
        title: target.note == null
            ? null
            : resolver.repository?.noteById(target.note!.localId)?.title,
        accountId: target.note?.accountId,
        localId: target.note?.localId,
        lastOpenedAt: DateTime.now(),
      );
      await navigateResource(
        navigation,
        resource,
        current,
        markdownFolder:
            target.kind == BookmarkKind.document && target.owner != null,
        validateIdentity: () => retained() && resolver.current(target),
        onRevealed: () async {
          if (target.anchor == null) return;
          final stillRevealed = navigation.guardReveal();
          final buffer = container
              .read(workspaceControllerProvider)
              .activeBuffer;
          if (buffer == null || !matchesBookmark(target, buffer)) return;
          final offset = await resolver.offset(target, buffer.text);
          // Home has no editor. Wait until the destination page has mounted
          // its range listener and recheck the opening after the frame.
          await WidgetsBinding.instance.endOfFrame;
          if (!stillRevealed() ||
              navigation.dialogContext?.mounted != true ||
              !retained() ||
              !resolver.current(target)) {
            return;
          }
          final live = container.read(workspaceControllerProvider).activeBuffer;
          if (!identical(live?.opening, buffer.opening) ||
              live?.revision != buffer.revision) {
            return;
          }
          if (offset == null) {
            navigation.showUnavailable();
            return;
          }
          container
              .read(documentMatchProvider.notifier)
              .navigate(
                buffer,
                offset,
                offset,
                sourceDigest(buffer.text),
                exactCaret: target.anchor!.headingId == null,
              );
        },
      );
    } on Object catch (error, stack) {
      busyMarkDebugLogError('[BusyMark] Could not open bookmark', error, stack);
      if (current()) navigation.showUnavailable();
    }
  });
}

String bookmarkStatusText(BuildContext context, BookmarkStatus status) =>
    switch (status) {
      BookmarkStatus.available => '',
      BookmarkStatus.missing => context.l10n.referenceMissing,
      BookmarkStatus.unavailable => context.l10n.bookmarkUnavailable,
      BookmarkStatus.unresolved => context.l10n.unresolved,
    };
