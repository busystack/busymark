import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../app/app_locale.dart';
import '../app/app_settings.dart';
import '../app/localization.dart';
import '../core/linux_file_identity.dart';
import '../core/private_state_file.dart';
import '../core/state_file_lock.dart';
import 'bookmark.dart';

final bookmarkStoreProvider = Provider((ref) {
  final locale = ref.read(appSettingsControllerProvider).locale;
  final resolved = resolveBusyMarkLocales(
    locale == null ? PlatformDispatcher.instance.locales : [locale],
    AppLocalizations.supportedLocales,
  );
  return BookmarkStore(defaultName: lookupAppLocalizations(resolved).bookmarks);
});
final bookmarksProvider = AsyncNotifierProvider<BookmarkController, Bookmarks>(
  BookmarkController.new,
  retry: (_, _) => null,
);

class BookmarkStore {
  BookmarkStore({File? file, this.defaultName = 'Bookmarks'}) : _file = file;
  File? _file;
  final String defaultName;
  Future<File> get file async => _file ??= File(
    p.join((await getApplicationSupportDirectory()).path, 'bookmarks.json'),
  );

  Future<Bookmarks> read() async {
    final target = await file;
    try {
      return Bookmarks.fromJson(jsonDecode(await target.readAsString()));
    } on PathNotFoundException {
      return Bookmarks.initial(defaultName);
    }
  }

  Future<Bookmarks> update(Bookmarks Function(Bookmarks) edit) async {
    final target = await file;
    return withStateFileLock(target, () async {
      final before = await read();
      final next = edit(before);
      if (!identical(before, next)) {
        // Check the serialized representation before replacing authoritative state.
        final data = jsonDecode(jsonEncode(next)) as Json;
        Bookmarks.fromJson(data);
        await writeAtomicJson(target, data);
      }
      return next;
    }, privateDirectory: true);
  }
}

class BookmarkController extends AsyncNotifier<Bookmarks> {
  @override
  Future<Bookmarks> build() => ref.watch(bookmarkStoreProvider).read();

  Future<void> edit(Bookmarks Function(Bookmarks) change) async {
    await future;
    if (!ref.mounted) return;
    final next = await ref.read(bookmarkStoreProvider).update(change);
    if (ref.mounted) state = AsyncData(next);
  }

  Future<void> relocate(
    String from,
    String to, {
    String? previous,
    String? published,
  }) async {
    await edit((catalog) {
      // A directory move can affect every bookmark. Remap them in one pass
      // and validate the resulting catalog once.
      var changed = false;
      Bookmark remap(Bookmark item) {
        final next = item.target.relocated(
          from,
          to,
          previous: previous,
          published: published,
        );
        if (identical(next, item.target)) return item;
        // A stale bookmark at the source path must never follow a
        // different file moved into or out of that path.
        try {
          if (next.identity == null ||
              LinuxFileIdentity.read(next.path) != next.identity) {
            return item;
          }
        } on FileSystemException {
          return item;
        }
        changed = true;
        return item.copyWith(target: next);
      }

      final lists = [
        for (final list in catalog.lists)
          list.copyWith(entries: list.entries.map(remap)),
      ];
      return changed ? Bookmarks(lists, catalog.defaultId) : catalog;
    });
  }
}
