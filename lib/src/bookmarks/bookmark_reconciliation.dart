import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../core/file_publication.dart';
import '../core/linux_file_identity.dart';
import '../core/path_utils.dart';
import 'bookmark.dart';

/// A prepared transition only authorizes one specific bookmark binding. The
/// name, description, mnemonic, position, order and list always come from the
/// authoritative catalog, never from a recovery copy.
final class BookmarkTransition {
  BookmarkTransition._(
    this.id,
    this.before,
    this.after, {
    this.confirmed,
    this.displaced,
  });

  final String id;
  final BookmarkTarget before, after;
  final String? displaced;

  // If writing the catalog failed after an earlier publication, the next
  // operation must be able to roll back to that verified intermediate binding.
  final BookmarkTarget? confirmed;

  BookmarkTransition following(BookmarkTransition? prior) {
    if (prior == null || _same(prior.before, before)) return this;
    return BookmarkTransition._(
      id,
      prior.before,
      after,
      confirmed: before,
      displaced: displaced,
    );
  }

  static Iterable<BookmarkTransition> prepare(
    Bookmarks catalog,
    List<FilePublication> changes,
  ) sync* {
    final exact = {
      for (final c in changes)
        if (c.staged != null) c.from: c,
    };
    final moves = changes.where((c) => c.staged == null).toList();
    final identities = <String, String?>{};
    String? inspect(String path) =>
        identities.putIfAbsent(path, () => _identity(path));
    for (final item in catalog.entries) {
      final source = item.target;
      if (source.note != null ||
          !LinuxFileIdentity.isDurable(source.identity)) {
        continue;
      }
      final change =
          exact[source.path] ??
          moves
              .where((c) => remapMovedPath(source.path, c.from, c.to) != null)
              .firstOrNull;
      if (change == null) continue;
      final next = source.relocated(
        change.from,
        change.to,
        previous: source.identity,
        published: change.staged == null ? null : inspect(change.staged!),
      );
      if (change.staged != null && next.identity == source.identity) continue;
      // A recreated source path must never carry the old bookmark along.
      final check = change.observed ? next.path : source.path;
      if (inspect(check) != source.identity ||
          next.owner != null && !p.isWithin(next.owner!, next.path)) {
        continue;
      }
      yield BookmarkTransition._(
        item.id,
        source.withAnchor(null),
        next.withAnchor(null),
        displaced: change.from == change.to ? change.staged : null,
      );
    }
  }

  static String? _identity(String path) {
    try {
      return LinuxFileIdentity.durable(path);
    } on FileSystemException {
      return null;
    }
  }

  static bool _same(BookmarkTarget a, BookmarkTarget b) =>
      a.path == b.path &&
      a.identity == b.identity &&
      a.kind == b.kind &&
      a.owner == b.owner &&
      a.ownerIdentity == b.ownerIdentity;

  Bookmark reconcile(
    Bookmark item,
    List<BookmarkTransition> pending,
    Map<String, String?> identities,
  ) {
    if (!_same(item.target, before) &&
        (confirmed == null || !_same(item.target, confirmed!))) {
      return item;
    }
    String? inspect(String path) =>
        identities.putIfAbsent(path, () => _identity(path));
    bool present(BookmarkTarget target) =>
        inspect(target.path) == target.identity &&
        (target.owner == null ||
            inspect(target.owner!) == target.ownerIdentity);
    Bookmark adopt(BookmarkTarget target) =>
        item.copyWith(target: target.withAnchor(item.target.anchor));

    final original = confirmed ?? before;
    if (present(original)) {
      // Never published, or rolled back to the last verified identity.
      return confirmed == null ? item : adopt(original);
    }
    if (displaced case final path? when inspect(path) == after.identity) {
      // The candidate is still in staging. Publication was rejected or
      // rolled back, even if another writer now owns the destination.
      return confirmed == null ? item : adopt(original);
    }
    if (present(after)) {
      // Atomic exchange leaves the original in staging until cleanup. If a
      // different inode was displaced, the reviewed file was replaced first.
      if (displaced case final path?) {
        final prior = inspect(path);
        if (prior != null && prior != original.identity) {
          return confirmed == null ? item : adopt(original);
        }
      }
      return adopt(after);
    }
    // A temporarily inaccessible volume cannot prove publication or rollback.
    pending.add(this);
    return item;
  }

  Json toJson() => {
    'id': id,
    'before': before.toJson(),
    'after': after.toJson(),
    'confirmed': ?confirmed?.toJson(),
    'displaced': ?displaced,
  };

  factory BookmarkTransition.fromJson(Json json) {
    final before = BookmarkTarget.fromJson(json['before']);
    final after = BookmarkTarget.fromJson(json['after']);
    final confirmed = json['confirmed'] == null
        ? null
        : BookmarkTarget.fromJson(json['confirmed']);
    if (confirmed != null &&
            (!LinuxFileIdentity.isDurable(confirmed.identity) ||
                confirmed.kind != before.kind ||
                confirmed.ownerIdentity != before.ownerIdentity ||
                confirmed.anchor != null) ||
        !LinuxFileIdentity.isDurable(before.identity) ||
        !LinuxFileIdentity.isDurable(after.identity) ||
        before.kind != after.kind ||
        before.ownerIdentity != after.ownerIdentity ||
        before.anchor != null ||
        after.anchor != null) {
      throw const FormatException('Invalid bookmark publication');
    }
    return BookmarkTransition._(
      json['id'] as String,
      before,
      after,
      confirmed: confirmed,
      displaced: json['displaced'] as String?,
    );
  }

  static List<BookmarkTransition> decode(String text) {
    final json = jsonDecode(text) as Json;
    if (json['version'] != 1) {
      throw const FormatException('Unsupported bookmark journal');
    }
    return (json['changes'] as List)
        .cast<Json>()
        .map(BookmarkTransition.fromJson)
        .toList();
  }
}
