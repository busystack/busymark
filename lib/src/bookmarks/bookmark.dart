import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../core/linux_file_identity.dart';
import '../core/path_utils.dart';
import '../core/source_digest.dart';
import '../document/document_origin.dart';
import '../markdown/document_outline.dart';

enum BookmarkKind { document, folder, project, module, topic, note }

enum BookmarkStatus { available, unavailable, missing, unresolved }

typedef Json = Map<String, dynamic>;

/// Coordinates are only authoritative for the exact decoded revision.
/// Across revisions require a unique context, never the nearest line.
class BookmarkAnchor {
  BookmarkAnchor._(
    this.offset,
    this.digest,
    this.left,
    this.right,
    this.headingId,
    this.headingText,
    this.uniqueHeading,
    this.explicitHeading,
    this.line,
  );

  factory BookmarkAnchor.capture(
    String source,
    int offset, {
    DocumentOutlineHeading? heading,
    bool uniqueHeading = true,
  }) {
    RangeError.checkValueInInterval(offset, 0, source.length);
    return BookmarkAnchor._(
      offset,
      sourceDigest(source),
      source.substring((offset - 40).clamp(0, offset), offset),
      source.substring(offset, (offset + 40).clamp(offset, source.length)),
      heading?.id,
      heading?.text,
      uniqueHeading,
      heading?.generatedId == false,
      '\n'.allMatches(source.substring(0, offset)).length + 1,
    );
  }

  final int offset;
  final int? line;
  final String digest, left, right;
  final String? headingId, headingText;
  final bool uniqueHeading, explicitHeading;

  int? resolve(
    String source, {
    List<DocumentOutlineHeading> headings = const [],
    String? currentDigest,
    Map<String, int> contexts = const {},
  }) {
    if ((currentDigest ?? sourceDigest(source)) == digest &&
        offset <= source.length) {
      return offset;
    }
    if (headingId != null) {
      if (explicitHeading) {
        return headings
            .where((h) => !h.generatedId && h.id == headingId)
            .singleOrNull
            ?.sourceStartOffset;
      }
      final matches = headings.where(
        (h) => h.generatedId && h.text == headingText,
      );
      if (uniqueHeading && matches.length == 1) {
        return matches.single.sourceStartOffset;
      }
      final exact = _context(source, contexts);
      return matches.any((h) => h.sourceStartOffset == exact) ? exact : null;
    }
    return _context(source, contexts);
  }

  int? _context(String source, Map<String, int> contexts) {
    int? unique(String text, int shift) {
      if (text.trim().isEmpty) return null;
      final indexed = contexts[text];
      if (indexed != null) return indexed < 0 ? null : indexed + shift;
      final index = source.indexOf(text);
      return index >= 0 && source.lastIndexOf(text) == index
          ? index + shift
          : null;
    }

    final full = unique(left + right, left.length);
    if (full != null) return full;
    // Allow edits on one side. Conflicting evidence on opposite sides is ambiguous.
    final candidates = <int>{
      for (final (text, shift) in _fragments) ?unique(text, shift),
    };
    return candidates.singleOrNull;
  }

  Iterable<(String, int)> get _fragments sync* {
    if (left.trim().length >= 8) yield (left, left.length);
    if (right.trim().length >= 8) yield (right, 0);
    yield (
      left.substring((left.length - 12).clamp(0, left.length)) +
          right.substring(0, right.length.clamp(0, 12)),
      left.length.clamp(0, 12),
    );
  }

  /// On a heavily annotated revision, scan once per common context length.
  /// Keep only requested strings. A negative value means absent or ambiguous,
  /// exactly as in the individual indexOf/lastIndexOf check. Uncommon lengths
  /// (such as positions near the start of a document) use that check directly.
  static Future<Map<String, int>> indexContexts(
    String source,
    Iterable<BookmarkAnchor> anchors,
    bool Function() isCurrent,
  ) async {
    const threshold = 64;
    final index = <String, int>{};
    final watch = Stopwatch()..start();
    Future<void> scan(Iterable<String> contexts) async {
      final buckets = <int, Set<String>>{};
      for (final text in contexts) {
        (buckets[text.length] ??= {}).add(text);
      }
      for (final bucket in buckets.entries) {
        if (bucket.value.length < threshold) continue;
        final width = bucket.key;
        final matches = {for (final text in bucket.value) text: -1};
        for (var i = 0; i <= source.length - width; i++) {
          if (i % 8192 == 0 && watch.elapsedMilliseconds >= 6) {
            await Future<void>.delayed(Duration.zero);
            if (!isCurrent()) return;
            watch.reset();
          }
          final text = source.substring(i, i + width);
          final previous = matches[text];
          if (previous != null) matches[text] = previous == -1 ? i : -2;
        }
        index.addAll(matches);
      }
    }

    final positions = anchors.where((a) => a.headingId == null).toList();
    if (positions.length < threshold) return index;
    await scan(positions.map((a) => a.left + a.right));
    if (isCurrent()) {
      await scan(
        positions
            .where((a) => (index[a.left + a.right] ?? -1) < 0)
            .expand((a) => a._fragments.map((pair) => pair.$1)),
      );
    }
    return index;
  }

  Json toJson() => {
    'offset': offset,
    'line': ?line,
    'digest': digest,
    'left': left,
    'right': right,
    'headingId': headingId,
    'headingText': headingText,
    'uniqueHeading': uniqueHeading,
    'explicitHeading': explicitHeading,
  };
  factory BookmarkAnchor.fromJson(Json j) => BookmarkAnchor._(
    j['offset'],
    j['digest'],
    j['left'],
    j['right'],
    j['headingId'],
    j['headingText'],
    j['uniqueHeading'],
    j['explicitHeading'] ?? false,
    j['line'],
  );
}

class BookmarkTarget {
  const BookmarkTarget._(
    this.kind,
    this.path,
    this.identity,
    this.owner,
    this.ownerIdentity,
    this.note,
    this.anchor,
  );

  factory BookmarkTarget.local(
    BookmarkKind kind,
    String path, {
    String? owner,
    BookmarkAnchor? anchor,
  }) {
    final absolute = p.normalize(p.absolute(path));
    final target = BookmarkTarget._(
      kind,
      absolute,
      LinuxFileIdentity.durable(absolute),
      owner,
      owner == null ? null : LinuxFileIdentity.durable(owner),
      null,
      anchor,
    );
    if (kind == BookmarkKind.note ||
        target.identity == null ||
        owner != null && target.ownerIdentity == null ||
        FileSystemEntity.typeSync(absolute, followLinks: false) !=
            (target.directory
                ? FileSystemEntityType.directory
                : FileSystemEntityType.file)) {
      throw FileSystemException(
        'Cannot identify bookmark destination',
        absolute,
      );
    }
    return target;
  }
  factory BookmarkTarget.remote(
    NextcloudNoteReference note, {
    BookmarkAnchor? anchor,
  }) => BookmarkTarget._(BookmarkKind.note, '', null, null, null, note, anchor);

  final BookmarkKind kind;
  final String path;
  final String? identity, owner, ownerIdentity;
  final NextcloudNoteReference? note;
  final BookmarkAnchor? anchor;
  bool get directory => switch (kind) {
    BookmarkKind.folder || BookmarkKind.project || BookmarkKind.module => true,
    _ => false,
  };
  String get location => note?.identity ?? path;

  BookmarkTarget withAnchor(BookmarkAnchor? value) =>
      BookmarkTarget._(kind, path, identity, owner, ownerIdentity, note, value);

  BookmarkTarget relocated(
    String from,
    String to, {
    String? previous,
    String? published,
  }) {
    if (note != null) return this;
    final next = remapMovedPath(path, from, to);
    if (next == null) return this;
    if (published != null && (identity != previous || path != from)) {
      return this;
    }
    return BookmarkTarget._(
      kind,
      next,
      published ?? identity,
      remapMovedPath(owner, from, to) ?? owner,
      ownerIdentity,
      null,
      anchor,
    );
  }

  Json toJson() => {
    'kind': kind.name,
    'path': path,
    'identity': identity,
    'owner': owner,
    'ownerIdentity': ownerIdentity,
    'note': note?.toJson(),
    'anchor': anchor?.toJson(),
  };
  factory BookmarkTarget.fromJson(Json j) {
    final target = BookmarkTarget._(
      BookmarkKind.values.byName(j['kind']),
      j['path'],
      j['identity'],
      j['owner'],
      j['ownerIdentity'],
      NextcloudNoteReference.fromJson(j['note']),
      j['anchor'] == null ? null : BookmarkAnchor.fromJson(j['anchor']),
    );
    if ((target.kind == BookmarkKind.note) != (target.note != null) ||
        target.note == null &&
            (!p.isAbsolute(target.path) ||
                target.identity == null ||
                target.identity!.isEmpty) ||
        target.note != null &&
            (target.path.isNotEmpty ||
                target.identity != null ||
                target.owner != null) ||
        (target.owner == null) != (target.ownerIdentity == null) ||
        target.owner != null &&
            (target.ownerIdentity == null ||
                !p.isWithin(target.owner!, target.path)) ||
        target.directory && target.anchor != null ||
        (target.anchor?.offset ?? 0) < 0) {
      throw const FormatException('Invalid bookmark target');
    }
    return target;
  }
}

class Bookmark {
  factory Bookmark(
    BookmarkTarget target,
    String name, {
    String? id,
    String description = '',
  }) {
    final now = DateTime.now().toUtc();
    return Bookmark._(
      target,
      name,
      id ?? const Uuid().v4(),
      description,
      now,
      now,
    );
  }

  Bookmark._(
    this.target,
    this.name,
    this.id,
    this.description,
    this.createdAt,
    this.updatedAt,
  );
  final String id, name, description;
  final BookmarkTarget target;
  // Older catalogs contain no evidence of the original creation or edit time.
  final DateTime? createdAt, updatedAt;

  // Projections (including file publication recovery) preserve the timestamps.
  // Only committed user edits and list changes advance updatedAt.
  Bookmark copyWith({
    String? id,
    BookmarkTarget? target,
    String? name,
    String? description,
  }) => Bookmark._(
    target ?? this.target,
    name ?? this.name,
    id ?? this.id,
    description ?? this.description,
    createdAt,
    updatedAt,
  );
  Bookmark _edited([Bookmark? value]) => Bookmark._(
    value?.target ?? target,
    value?.name ?? name,
    id,
    value?.description ?? description,
    createdAt,
    DateTime.now().toUtc(),
  );

  Json toJson() => {
    'id': id,
    'name': name,
    'description': description,
    if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    'target': target.toJson(),
  };
  factory Bookmark.fromJson(Json j) => Bookmark._(
    BookmarkTarget.fromJson(j['target']),
    j['name'],
    j['id'] as String,
    j['description'],
    j['createdAt'] == null ? null : DateTime.parse(j['createdAt']).toUtc(),
    j['updatedAt'] == null ? null : DateTime.parse(j['updatedAt']).toUtc(),
  );
}

class BookmarkList {
  BookmarkList(
    this.name, {
    String? id,
    this.expanded = true,
    this.systemNamed = false,
    Iterable<Bookmark> entries = const [],
  }) : id = id ?? const Uuid().v4(),
       entries = List.unmodifiable(entries);
  final String id, name;
  final bool expanded, systemNamed;
  final List<Bookmark> entries;
  BookmarkList copyWith({
    String? name,
    bool? expanded,
    Iterable<Bookmark>? entries,
  }) => BookmarkList(
    name ?? this.name,
    id: id,
    expanded: expanded ?? this.expanded,
    systemNamed: name == null && systemNamed,
    entries: entries ?? this.entries,
  );
  Json toJson() => {
    'id': id,
    'name': systemNamed ? 'General' : name,
    'systemNamed': systemNamed,
    'expanded': expanded,
    'entries': entries,
  };
  factory BookmarkList.fromJson(Json j, {required bool systemNamed}) =>
      BookmarkList(
        j['name'],
        id: j['id'] as String,
        expanded: j['expanded'],
        systemNamed: systemNamed,
        entries: (j['entries'] as List).cast<Json>().map(Bookmark.fromJson),
      );
}

/// Immutable snapshots. A transaction publishes an entire validated catalog.
class Bookmarks {
  Bookmarks(Iterable<BookmarkList> groups, this.defaultId, {String? lastUsedId})
    : lists = List.unmodifiable(groups) {
    this.lastUsedId = lists.any((g) => g.id == lastUsedId)
        ? lastUsedId!
        : defaultId;
    final ids = <String>{};
    final names = <String>{};
    void check(String id, String name) {
      if (id.isEmpty || !ids.add(id) || name.trim().isEmpty) {
        throw const FormatException('Invalid bookmark');
      }
    }

    for (final list in lists) {
      check(list.id, list.name);
      if (list.systemNamed && list.id != 'default') {
        throw const FormatException('Invalid system list');
      }
      if (!list.systemNamed && !names.add(list.name)) {
        throw const FormatException('Duplicate list name');
      }
      for (final item in list.entries) {
        check(item.id, item.name);
      }
    }
    list(defaultId);
  }

  factory Bookmarks.initial(String name) => Bookmarks([
    BookmarkList(name, id: 'default', systemNamed: true),
  ], 'default');
  final List<BookmarkList> lists;
  final String defaultId;
  late final String lastUsedId;

  // Derive presentation from the immutable lists on first use, including
  // for snapshots retained across a hot reload. Only the system label can
  // need disambiguation after a language change.
  late final String _systemListLabel = _resolveSystemListLabel();

  String _resolveSystemListLabel() {
    final name = lists.singleWhere((g) => g.systemNamed).name;
    final custom = {
      for (final group in lists)
        if (!group.systemNamed) group.name,
    };
    if (!custom.contains(name)) return name;
    var label = 'BusyMark · $name';
    for (var i = 2; custom.contains(label); i++) {
      label = 'BusyMark $i · $name';
    }
    return label;
  }

  String listLabel(BookmarkList group) =>
      group.systemNamed ? _systemListLabel : group.name;

  Bookmarks withLists(Iterable<BookmarkList> groups) =>
      Bookmarks(groups, defaultId, lastUsedId: lastUsedId);

  Bookmarks localized(String general) => withLists(
    lists.map(
      (g) => g.systemNamed && g.name != general
          ? BookmarkList(
              general,
              id: g.id,
              expanded: g.expanded,
              entries: g.entries,
              systemNamed: true,
            )
          : g,
    ),
  );
  BookmarkList list(String id) => lists.singleWhere((l) => l.id == id);
  Iterable<Bookmark> get entries => lists.expand((l) => l.entries);
  Bookmark? find(String id) => entries.where((b) => b.id == id).firstOrNull;
  Bookmarks setDefault(String id) => Bookmarks(lists, id);
  Bookmarks addList(BookmarkList group) => withLists([...lists, group]);
  Bookmarks updateList(String id, BookmarkList Function(BookmarkList) change) {
    list(id);
    return withLists(lists.map((l) => l.id == id ? change(l) : l));
  }

  Bookmarks deleteList(String id) {
    final remaining = lists.where((l) => l.id != id);
    return Bookmarks(
      remaining,
      id == defaultId ? remaining.first.id : defaultId,
      lastUsedId: lastUsedId,
    );
  }

  Bookmarks moveList(String id, int index) {
    final next = lists.toList()..remove(list(id));
    next.insert(index, list(id));
    return withLists(next);
  }

  Bookmarks add(Bookmark item, {String? to}) =>
      _append(item, to ?? lastUsedId, remember: true);

  Bookmarks _append(Bookmark item, String to, {required bool remember}) {
    final destination = list(to);
    return Bookmarks(
      [
        for (final group in lists)
          if (group == destination)
            group.copyWith(expanded: true, entries: [...group.entries, item])
          else
            group,
      ],
      defaultId,
      lastUsedId: remember ? destination.id : lastUsedId,
    );
  }

  BookmarkList? listContaining(String id) =>
      lists.where((l) => l.entries.any((b) => b.id == id)).firstOrNull;

  Bookmarks replace(Bookmark item, {String? to}) {
    final parent = listContaining(item.id);
    if (parent == null) throw StateError('Bookmark removed');
    final current = parent.entries.firstWhere((b) => b.id == item.id);
    if (to != null && to != parent.id) {
      return remove({
        item.id,
      })._append(current._edited(item), to, remember: false);
    }
    if (current.name == item.name &&
        current.description == item.description &&
        jsonEncode(current.target) == jsonEncode(item.target)) {
      return this;
    }
    final replacement = current._edited(item);
    return updateList(
      parent.id,
      (l) => l.copyWith(
        entries: l.entries.map((b) => b.id == item.id ? replacement : b),
      ),
    );
  }

  Bookmarks remove(Set<String> ids) => withLists(
    lists.map(
      (l) => l.copyWith(entries: l.entries.where((b) => !ids.contains(b.id))),
    ),
  );

  /// Insertion points refer to the destination before removing the selection.
  Bookmarks transfer(
    Set<String> ids,
    String destination, {
    bool copy = false,
    int? index,
  }) {
    final selected = [
      for (final group in lists)
        for (final item in group.entries)
          if (ids.contains(item.id))
            if (copy)
              Bookmark(item.target, item.name, description: item.description)
            else if (group.id != destination)
              item._edited()
            else
              item,
    ];
    if (selected.length != ids.length) throw StateError('Selection changed');
    final original = list(destination).entries;
    final at = index ?? original.length;
    final insert = copy
        ? at
        : original.take(at).where((b) => !ids.contains(b.id)).length;
    return (copy ? this : remove(ids)).updateList(destination, (l) {
      final next = l.entries.toList()..insertAll(insert, selected);
      return l.copyWith(entries: next, expanded: true);
    });
  }

  Json toJson() => {
    'version': 2,
    'defaultId': defaultId,
    'lastUsedId': lastUsedId,
    'lists': lists,
  };
  factory Bookmarks.fromJson(
    Json j, {
    Set<String> legacyNames = const {'Bookmarks'},
  }) {
    final legacy = j['version'] == 1;
    if (!legacy && j['version'] != 2) {
      throw const FormatException('Unsupported bookmark format');
    }
    return Bookmarks(
      (j['lists'] as List).cast<Json>().map(
        (row) => BookmarkList.fromJson(
          row,
          // The v1 factory reserved this ID. User-created lists have UUIDs.
          systemNamed: legacy
              ? row['id'] == 'default' && legacyNames.contains(row['name'])
              : row['systemNamed'] as bool,
        ),
      ),
      j['defaultId'],
      lastUsedId: legacy ? null : j['lastUsedId'],
    ).localized('General');
  }
}
