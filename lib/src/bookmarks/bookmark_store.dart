import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../app/app_locale.dart';
import '../app/app_settings.dart';
import '../app/localization.dart';
import '../core/debug_log.dart';
import '../core/file_publication.dart';
import '../core/linux_atomic_file_api.dart';
import '../core/private_state_file.dart';
import '../core/state_file_lock.dart';
import 'bookmark.dart';
import 'bookmark_reconciliation.dart';

final bookmarkStoreProvider = Provider((ref) => BookmarkStore());

final _generalName = Provider((ref) {
  final locale = ref.watch(
    appSettingsControllerProvider.select((s) => s.locale),
  );
  final resolved = resolveBusyMarkLocales(
    locale == null ? PlatformDispatcher.instance.locales : [locale],
    AppLocalizations.supportedLocales,
  );
  return lookupAppLocalizations(resolved).bookmarkGeneral;
});

final bookmarksProvider = AsyncNotifierProvider<BookmarkController, Bookmarks>(
  BookmarkController.new,
  retry: (_, _) => null,
);

class BookmarkStore {
  BookmarkStore({File? file}) : _file = file;
  File? _file;
  bool _retryPending = false;
  bool get retryPending => _retryPending;
  static final _legacyNames = {
    for (final locale in AppLocalizations.supportedLocales)
      lookupAppLocalizations(locale).bookmarks,
  };
  Future<File> get file async => _file ??= File(
    p.join((await getApplicationSupportDirectory()).path, 'bookmarks.json'),
  );

  File _journal(File target) => File('${target.path}.pending');

  Future<Bookmarks> _catalog(File target) async {
    try {
      return Bookmarks.fromJson(
        jsonDecode(await target.readAsString()),
        legacyNames: _legacyNames,
      );
    } on PathNotFoundException {
      return Bookmarks.initial('General');
    }
  }

  Future<Bookmarks> read() async {
    final target = await file;
    if (!await _journal(target).exists()) {
      _retryPending = false;
      return _catalog(target);
    }
    return withStateFileLock(
      target,
      () async => (await _recover(target)).catalog,
      privateDirectory: true,
    );
  }

  Future<void> _write(File file, Json data) async {
    await writeAtomicJson(file, data);
    // The prepared intent must survive losing the process immediately after
    // renaming the document. Flush the catalog before retiring that intent.
    if (Platform.isLinux) {
      final api = LinuxAtomicFileApi.instance;
      final fd = api.openDirectory(file.parent.path);
      try {
        api.flushDirectory(fd, file.parent.path);
      } finally {
        api.closeDescriptor(fd);
      }
    }
  }

  Future<void> saveCatalog(File target, Bookmarks next) async {
    final data = jsonDecode(jsonEncode(next)) as Json;
    Bookmarks.fromJson(data);
    await _write(target, data);
  }

  Future<void> _record(File target, List<BookmarkTransition> pending) async {
    final journal = _journal(target);
    if (pending.isEmpty) {
      await journal.delete();
    } else {
      await _write(journal, {'version': 1, 'changes': pending});
    }
  }

  /// Caller holds the same cross-process lock for staging, the filesystem
  /// operation and reconciliation. A reader cannot replay a live batch while
  /// its exchanges may still roll back. Process death releases the lock.
  Future<({Bookmarks catalog, List<BookmarkTransition> pending})> _recover(
    File target,
  ) async {
    final catalog = await _catalog(target);
    final journal = _journal(target);
    _retryPending = await journal.exists();
    if (!_retryPending) {
      return (catalog: catalog, pending: <BookmarkTransition>[]);
    }
    if (!await target.exists()) {
      throw StateError('Bookmark catalog unavailable');
    }
    final changes = BookmarkTransition.decode(await journal.readAsString());
    final byId = {for (final change in changes) change.id: change};
    if (byId.length != changes.length) {
      throw const FormatException('Duplicate pending bookmark');
    }
    final pending = <BookmarkTransition>[];
    final identities = <String, String?>{};
    var changed = false;
    Bookmark replay(Bookmark item) {
      final next = byId[item.id]?.reconcile(item, pending, identities) ?? item;
      if (!identical(next, item)) changed = true;
      return next;
    }

    final lists = [
      for (final list in catalog.lists)
        list.copyWith(entries: list.entries.map(replay)),
    ];
    final next = changed ? catalog.withLists(lists) : catalog;
    try {
      if (changed) await saveCatalog(target, next);
      if (pending.length != changes.length) await _record(target, pending);
      _retryPending = pending.isNotEmpty;
      return (catalog: next, pending: pending);
    } on FileSystemException catch (error, stack) {
      // Keep the verified projection usable. A following publication can
      // extend the same intent even while the catalog itself is unwritable.
      busyMarkDebugLogError(
        '[BusyMark] Bookmark reconciliation pending',
        error,
        stack,
      );
      return (catalog: next, pending: changes);
    }
  }

  Future<Bookmarks> update(Bookmarks Function(Bookmarks) edit) async {
    final target = await file;
    return withStateFileLock(target, () async {
      final before = (await _recover(target)).catalog;
      final next = edit(before);
      if (!identical(before, next)) await saveCatalog(target, next);
      return next;
    }, privateDirectory: true);
  }

  Future<T> publish<T>(
    List<FilePublication> changes,
    Future<T> Function() operation, {
    void Function(Bookmarks)? onReconciled,
  }) async {
    final target = await file;
    // The first add validates its target under this lock. An absent catalog
    // can also mean that a creator is about to publish the first snapshot.
    return withStateFileLock(target, () async {
      final recovering = await _journal(target).exists();
      final prior = await _recover(target);
      if (recovering) onReconciled?.call(prior.catalog);
      final prepared = BookmarkTransition.prepare(
        prior.catalog,
        changes,
      ).toList();
      if (prepared.isEmpty) return operation();
      final combined = {for (final t in prior.pending) t.id: t};
      for (final transition in prepared) {
        combined[transition.id] = transition.following(combined[transition.id]);
      }
      await _record(target, combined.values.toList());
      _retryPending = true;
      try {
        return await operation();
      } finally {
        // No failure here may roll back a successful file publication or
        // obscure its original error. The private intent remains replayable.
        try {
          final result = await _recover(target);
          onReconciled?.call(result.catalog);
        } on Object catch (error, stack) {
          busyMarkDebugLogError(
            '[BusyMark] Bookmark reconciliation pending',
            error,
            stack,
          );
        }
      }
    }, privateDirectory: true);
  }
}

class BookmarkController extends AsyncNotifier<Bookmarks> {
  @override
  Future<Bookmarks> build() {
    final name = ref.watch(_generalName);
    return ref
        .watch(bookmarkStoreProvider)
        .read()
        .then((c) => c.localized(name));
  }

  Future<void> edit(Bookmarks Function(Bookmarks) change) async {
    await future;
    if (!ref.mounted) throw StateError('Closed bookmark session');
    final next = await ref
        .read(bookmarkStoreProvider)
        .update((c) => change(c.localized(ref.read(_generalName))));
    reconciled(next);
  }

  void reconciled(Bookmarks catalog) {
    if (ref.mounted) {
      state = AsyncData(catalog.localized(ref.read(_generalName)));
    }
  }

  /// External moves have already been committed by the time the monitor
  /// reports them. Only the identity at the destination can authorize them.
  Future<void> relocate(String from, String to) => ref
      .read(bookmarkStoreProvider)
      .publish(
        [FilePublication.move(from, to, observed: true)],
        () async {},
        onReconciled: reconciled,
      );

  Future<void> retryReconciliation() async {
    final store = ref.read(bookmarkStoreProvider);
    if (!store.retryPending) return;
    final before = state.value;
    try {
      final catalog = await store.read();
      if (ref.mounted &&
          identical(before, state.value) &&
          jsonEncode(before) != jsonEncode(catalog)) {
        reconciled(catalog);
      }
    } on Object catch (error, stack) {
      busyMarkDebugLogError(
        '[BusyMark] Could not retry bookmark reconciliation',
        error,
        stack,
      );
    }
  }
}
