import 'dart:async';
import 'dart:io';

import 'package:busymark/src/bookmarks/bookmark_store.dart';
import 'package:busymark/src/local_history/local_history_controller.dart';
import 'package:busymark/src/local_history/local_history_store.dart';
import 'package:busymark/src/spellcheck/spelling_session_controller.dart';
import 'package:busymark/src/workspace/recovery_persistence.dart';
import 'package:busymark/src/workspace/session_persistence.dart';
import 'package:busymark/src/workspace/workspace_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:path/path.dart' as p;

/// Explicitly isolate workspace tests from application state and wall time.
/// A test may opt back in to any individual service, including file stores.
List<Override> _workspaceOverrides(List<Override> overrides) {
  final explicit = overrides.map((override) => override.origin).toSet();
  final defaults = [
    bookmarkStoreProvider.overrideWith((ref) {
      final root = Directory.systemTemp.createTempSync('busymark-bookmarks-');
      ref.onDispose(() => root.deleteSync(recursive: true));
      return BookmarkStore(file: File(p.join(root.path, 'bookmarks.json')));
    }),
    documentSessionStoreProvider.overrideWith(
      (_) => MemoryDocumentSessionStore(),
    ),
    documentRecoveryStoreProvider.overrideWith(
      (_) => MemoryDocumentRecoveryStore(),
    ),
    documentPersistenceDelayProvider.overrideWithValue(Duration.zero),
    localHistoryStoreProvider.overrideWith((_) => MemoryLocalHistoryStore()),
    localHistoryTimerFactoryProvider.overrideWithValue(
      (delay, callback) => _InactiveLocalHistoryTimer(),
    ),
    spellingSessionControllerProvider.overrideWith(
      (_) => SpellingSessionController(
        applicationSupportRoot: p.join(
          Directory.systemTemp.path,
          'busymark-spelling-tests-$pid',
        ),
      ),
    ),
  ];
  return [
    for (final item in defaults)
      if (!explicit.contains(item.origin)) item,
    ...overrides,
  ];
}

ProviderContainer workspaceTestContainer({
  List<Override> overrides = const [],
}) => ProviderContainer(overrides: _workspaceOverrides(overrides));

ProviderScope workspaceTestScope({
  Key? key,
  required Widget child,
  List<Override> overrides = const [],
}) => ProviderScope(
  key: key,
  overrides: _workspaceOverrides(overrides),
  child: child,
);

class _InactiveLocalHistoryTimer implements Timer {
  @override
  void cancel() {}

  @override
  bool get isActive => false;

  @override
  int get tick => 0;
}
