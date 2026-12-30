import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;

import '../app/busymark_glyphs.dart';
import '../bookmarks/bookmark.dart';
import '../workspace/workspace_glyphs.dart';

IconData bookmarkIcon(BookmarkTarget target) {
  if (target.anchor case final anchor?) {
    return anchor.headingId == null
        ? BusyMarkGlyphs.bookmark
        : BusyMarkGlyphs.heading;
  }
  return bookmarkKindIcon(target.kind, path: target.path);
}

IconData bookmarkKindIcon(BookmarkKind kind, {String path = ''}) =>
    switch (kind) {
      BookmarkKind.folder => BusyMarkGlyphs.folder,
      BookmarkKind.project => BusyMarkGlyphs.writersideProject,
      BookmarkKind.module => BusyMarkGlyphs.previewView,
      BookmarkKind.document => BusyMarkGlyphs.document,
      BookmarkKind.topic =>
        p.extension(path).toLowerCase() == '.topic'
            ? BusyMarkGlyphs.code
            : WorkspaceGlyphs.forPath(path),
      BookmarkKind.note => BusyMarkGlyphs.documentHistory,
    };
