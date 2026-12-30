import '../support/workspace_providers.dart';
import 'package:busymark/src/bookmarks/bookmark.dart';
import 'package:busymark/src/bookmarks/bookmark_store.dart';
import 'package:busymark/src/shell/bookmarks_panel.dart';
import 'package:busymark/src/shell/bookmark_indicators.dart';
import 'package:busymark/src/clipboard/clipboard_history_controller.dart';
import 'package:busymark/src/clipboard/clipboard_models.dart';
import '../support/widget_async.dart';
import '../support/native_menu_probe.dart';
import 'dart:async';
import 'package:busymark/src/search/search_session.dart';
import 'package:busymark/src/shell/search/search_sidebar.dart';
import 'package:busymark/src/shell/search/welcome_notes_action.dart';
import 'package:busymark/src/app/command_registry.dart';
import 'dart:io';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:busymark/src/nextcloud_notes/data/notes_api_client.dart';

import 'package:busymark/src/app/localization.dart';
import 'package:busymark/l10n/generated/app_localizations_en.dart';
import 'package:busymark/src/app/app_settings.dart';
import 'package:busymark/src/editor/source/source_editor.dart';
import 'package:busymark/src/app/busymark_design.dart';
import 'package:busymark/src/nextcloud_notes/domain/notes_conflict.dart';
import 'package:busymark/src/bootstrap/app_router.dart';
import 'package:busymark/src/bootstrap/busymark_app.dart';
import 'package:busymark/src/app/system_accent.dart';
import 'package:busymark/src/app/window_control_service.dart';
import 'package:busymark/src/nextcloud_notes/application/notes_settings_controller.dart';
import 'package:window_manager/window_manager.dart';
import 'package:busymark/src/shell/history/local_history_comparison_view.dart';
import 'package:busymark/src/local_history/local_history_controller.dart';
import 'package:busymark/src/local_history/local_history_models.dart';
import 'package:busymark/src/local_history/local_history_store.dart';
import 'package:busymark/src/nextcloud_notes/application/nextcloud_connection.dart';
import 'package:busymark/src/nextcloud_notes/application/notes_navigation.dart';
import 'package:busymark/src/nextcloud_notes/application/notes_repository.dart';
import 'package:busymark/src/nextcloud_notes/data/notes_store.dart';
import 'package:busymark/src/nextcloud_notes/domain/notes_models.dart';
import 'package:busymark/src/shell/notes/notes_sidebar.dart';
import 'package:busymark/src/shell/notes/notes_workspace_ui.dart';
import 'package:busymark/src/shell/workspace/settings_screen.dart';
import 'package:busymark/src/document/document_buffer.dart';
import 'package:busymark/src/shell/workspace/document_status_bar.dart';
import 'package:busymark/src/workspace/recovery_persistence.dart';
import 'package:busymark/src/workspace/session_persistence.dart';
import 'package:busymark/src/document/text_format_metadata.dart';
import 'package:busymark/src/workspace/workspace_controller.dart';
import 'package:busymark/src/document/workspace_model.dart';
import 'package:busymark/src/document/workspace_message.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

Future<void> settleStorage(
  WidgetTester tester, {
  bool Function()? until,
}) async {
  // Give real history/attachment I/O a real async turn before settling frames.
  // Animating an indeterminate loader in fake time cannot complete that I/O.
  final deadline = DateTime.now().add(const Duration(seconds: 10));
  var rounds = 0;
  bool loading() => find
      .byWidgetPredicate(
        (w) =>
            w is LinearProgressIndicator && w.value == null ||
            w is CircularProgressIndicator && w.value == null,
      )
      .evaluate()
      .isNotEmpty;
  do {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 30));
    rounds++;
  } while ((rounds < 10 || loading() || until?.call() == false) &&
      DateTime.now().isBefore(deadline));
  await tester.pumpAndSettle();
}

void main() {
  late Directory root;
  late NotesRepository repository;
  var fixtureClosed = false;
  const accountId = '123e4567-e89b-42d3-a456-426614174000';
  setUp(() async {
    fixtureClosed = false;
    // Recovery dialogs also use Yaru's window state stream. Give every widget
    // test its own native boundary rather than inheriting a prior test's mock.
    for (final channelName in ['yaru_window', 'yaru_window/events']) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            MethodChannel(channelName),
            (call) async => call.method == 'state' ? <String, Object?>{} : null,
          );
    }
    root = await Directory.systemTemp.createTemp('notes-ui-test-');
    final store = await NotesStore.open(
      path: p.join(root.path, 'notes.sqlite3'),
    );
    await store.saveAccount(
      NextcloudAccount(
        id: accountId,
        server: Uri.parse('https://cloud.example/nextcloud/'),
        loginName: 'exact-user',
        appVersion: '6.1.0',
      ),
    );
    await store.saveNote(
      const NextcloudNote(
        localId: '223e4567-e89b-42d3-a456-426614174000',
        accountId: accountId,
        title: 'Personal note',
        content: 'private search text',
        category: 'Personal',
        favorite: true,
      ),
    );
    await store.saveAttachment(
      const NotesAttachment(
        id: '623e4567-e89b-42d3-a456-426614174000',
        noteId: '223e4567-e89b-42d3-a456-426614174000',
        filename: 'report.pdf',
        reference: 'busymark-attachment:account:note:attachment',
        remotePath: '.attachments.1/report.pdf',
        state: 'uploaded',
      ),
      Uint8List.fromList([1, 2, 3]),
    );
    await store.saveNote(
      const NextcloudNote(
        localId: '323e4567-e89b-42d3-a456-426614174000',
        accountId: accountId,
        title: 'Shared note',
        content: 'shared material',
        category: 'Projects/BusyMark',
        readonly: true,
      ),
    );
    await store.saveNote(
      const NextcloudNote(
        localId: '423e4567-e89b-42d3-a456-426614174000',
        accountId: accountId,
        title: 'Deleted note',
        content: '',
        syncState: NoteSyncState.deletedRemotely,
        revision: 1,
        ackRevision: 1,
      ),
    );
    await store.saveNote(
      const NextcloudNote(
        localId: '523e4567-e89b-42d3-a456-426614174000',
        accountId: accountId,
        serverId: 5,
        title: 'Recoverable edit',
        content: 'durable local work',
        revision: 2,
        ackRevision: 1,
        syncState: NoteSyncState.deletedRemotely,
      ),
    );
    for (final state in [NoteSyncState.forbidden, NoteSyncState.unavailable]) {
      await store.saveNote(
        NextcloudNote(
          localId: 'blocked-${state.name}',
          accountId: accountId,
          serverId: state == NoteSyncState.forbidden ? 6 : 7,
          title: 'Blocked durable note',
          content: 'durable pending content',
          readonly: true,
          revision: 2,
          ackRevision: 1,
          syncState: state,
          remote: NoteState(
            id: state == NoteSyncState.forbidden ? 6 : 7,
            etag: 'server-reference',
            content: 'server content',
            title: 'Blocked durable note',
            category: '',
            favorite: false,
            readonly: true,
            modified: 0,
            error: state == NoteSyncState.unavailable,
          ),
        ),
      );
    }
    await store.saveNote(
      const NextcloudNote(
        localId: '723e4567-e89b-42d3-a456-426614174000',
        accountId: accountId,
        serverId: 8,
        title: 'Uncertain attachment note',
        content: '[file](busymark-attachment:uncertain)',
        syncState: NoteSyncState.conflict,
        remote: NoteState(
          id: 8,
          etag: 'etag',
          content: '',
          title: 'Uncertain attachment note',
          category: '',
          favorite: false,
          readonly: false,
          modified: 0,
        ),
      ),
    );
    await store.saveAttachment(
      const NotesAttachment(
        id: '823e4567-e89b-42d3-a456-426614174000',
        noteId: '723e4567-e89b-42d3-a456-426614174000',
        filename: 'uncertain.pdf',
        reference: 'busymark-attachment:uncertain',
        state: 'uncertain',
      ),
      Uint8List.fromList([1, 2, 3]),
    );
    const readonlyBase = NoteState(
      id: 9,
      etag: 'readonly-base',
      content: 'base content',
      title: 'Read-only conflict',
      category: '',
      favorite: false,
      readonly: false,
      modified: 1,
    );
    const readonlyRemote = NoteState(
      id: 9,
      etag: 'readonly-fresh',
      content: 'remote content',
      title: 'Read-only conflict',
      category: '',
      favorite: false,
      readonly: true,
      modified: 2,
    );
    await store.saveNote(
      const NextcloudNote(
        localId: 'readonly-favorite-conflict',
        accountId: accountId,
        serverId: 9,
        title: 'Read-only conflict',
        content: 'base content',
        favorite: true,
        readonly: true,
        etag: 'readonly-base',
        base: readonlyBase,
        remote: readonlyRemote,
        revision: 2,
        ackRevision: 1,
        syncState: NoteSyncState.conflict,
      ),
    );
    final creationAttempt = NotesCreationAttempt(
      id: 'uncertain-attempt',
      revision: 1,
      localContent: 'possible content',
      wireBody:
          '{"content":"possible content","title":"Requested","category":"","favorite":false,"modified":3}',
      knownServerIds: const {},
      candidateServerIds: const {10, 11},
    );
    await store.saveNote(
      NextcloudNote(
        localId: 'uncertain-create',
        accountId: accountId,
        title: 'Requested',
        content: 'possible content',
        creationAttempt: creationAttempt,
        syncState: NoteSyncState.creationUncertain,
        errorMessage: 'Two possible server notes were found.',
      ),
    );
    for (final candidate in [
      const NoteState(
        id: 10,
        etag: 'candidate-10',
        content: 'possible content',
        title: 'Sanitized A',
        category: '',
        favorite: false,
        readonly: false,
        modified: 3,
      ),
      const NoteState(
        id: 11,
        etag: 'candidate-11',
        content: 'possible content',
        title: 'Sanitized B',
        category: 'Category',
        favorite: false,
        readonly: false,
        modified: 3,
      ),
    ]) {
      await store.saveNote(
        NextcloudNote(
          localId: 'creation-candidate-${candidate.id}',
          accountId: accountId,
          serverId: candidate.id,
          title: candidate.title,
          content: candidate.content,
          category: candidate.category,
          etag: candidate.etag,
          base: candidate,
          revision: 1,
          ackRevision: 1,
          syncState: NoteSyncState.synced,
        ),
      );
    }
    const metadataBase = NoteState(
      id: 12,
      etag: 'metadata-base',
      content: 'body',
      title: 'A',
      category: '',
      favorite: false,
      readonly: false,
      modified: 1,
    );
    await store.saveNote(
      const NextcloudNote(
        localId: 'metadata-server',
        accountId: accountId,
        serverId: 12,
        title: 'A',
        content: 'body',
        etag: 'metadata-base',
        base: metadataBase,
        revision: 1,
        ackRevision: 1,
        syncState: NoteSyncState.synced,
      ),
    );
    repository = _CachedNotesRepository(store: store);
    await repository.initialize();
  });
  tearDown(() async {
    if (!fixtureClosed) await repository.dispose();
    await root.delete(recursive: true);
    for (final channelName in ['yaru_window', 'yaru_window/events']) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(channelName), null);
    }
  });

  Future<void> pump(
    WidgetTester tester, {
    double height = 1000,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(1000, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [
          nextcloudNotesRepositoryProvider.overrideWith(
            (ref) async => repository,
          ),
          localSettingsStoreProvider.overrideWithValue(_TabSettings()),
          localHistoryStoreProvider.overrideWithValue(
            MemoryLocalHistoryStore(),
          ),
          documentSessionStoreProvider.overrideWithValue(
            MemoryDocumentSessionStore(),
          ),
          documentRecoveryStoreProvider.overrideWithValue(
            MemoryDocumentRecoveryStore(),
          ),
        ],
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: height,
              child: const _NotesSearchHarness(accountId: accountId),
            ),
          ),
        ),
      ),
    );
    final scope = ProviderScope.containerOf(
      tester.element(find.byType(_NotesSearchHarness)),
    );
    scope.read(appRouterProvider).go('/workspace');
    await tester.runAsync(
      () => scope
          .read(workspaceControllerProvider.notifier)
          .openNextcloudWorkspace(accountId),
    );
    await settleStorage(tester);
  }

  Future<ProviderContainer> pumpWelcome(
    WidgetTester tester, {
    NextcloudConnectionController? connection,
    LocalSettingsStore? settings,
    Future<NotesRepository> Function()? repositoryLoader,
    NativeWindowController? nativeWindow,
    NotesSettingsController? serverSettings,
    Duration? persistenceDelay,
  }) async {
    tester.view.physicalSize = const Size(1100, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = workspaceTestContainer(
      overrides: [
        bookmarkStoreProvider.overrideWithValue(
          BookmarkStore(
            file: File(p.join(root.path, 'data', 'bookmarks.json')),
          ),
        ),
        if (persistenceDelay != null)
          documentPersistenceDelayProvider.overrideWithValue(persistenceDelay),
        if (nativeWindow != null)
          nativeWindowControllerProvider.overrideWithValue(nativeWindow),
        if (serverSettings != null)
          notesSettingsProvider.overrideWith(() => serverSettings),
        if (connection != null)
          nextcloudConnectionProvider.overrideWith(() => connection),
        nextcloudNotesRepositoryProvider.overrideWith(
          (ref) async =>
              repositoryLoader == null ? repository : await repositoryLoader(),
        ),
        localSettingsStoreProvider.overrideWithValue(
          settings ?? _TabSettings(),
        ),
        linuxAccentPlatformProvider.overrideWithValue(false),
        localHistoryStoreProvider.overrideWithValue(MemoryLocalHistoryStore()),
        documentSessionStoreProvider.overrideWithValue(
          MemoryDocumentSessionStore(),
        ),
        documentRecoveryStoreProvider.overrideWithValue(
          MemoryDocumentRecoveryStore(),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const BusyMarkApp(),
      ),
    );
    await settleStorage(tester);
    return container;
  }

  Future<void> closeFixture(WidgetTester tester) async {
    var closed = false;
    unawaited(repository.dispose().then((_) => closed = true));
    for (var i = 0; i < 1000 && !closed; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(
      closed,
      isTrue,
      reason: 'Finish durability and listener cleanup before leaving fake time',
    );
    fixtureClosed = true;
  }

  testWidgets('New from Settings honors its unsaved server settings guard', (
    tester,
  ) async {
    final menus = NativeMenuProbe(tester);
    final container = await pumpWelcome(
      tester,
      serverSettings: _WindowDraftSettings(),
    );
    final router = container.read(appRouterProvider);
    router.go('/settings?returnTo=welcome&page=nextcloudNotes');
    await settleStorage(tester);
    expect(container.read(notesSettingsProvider).dirty, isTrue);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyN);
    await tester.pumpAndSettle();
    expect(menus.contains('New Markdown File'), isTrue);
    expect(menus.packets.last['focusFirst'], isTrue);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    menus.select('New Markdown File');
    await settleStorage(tester);
    final dialog = find.byType(BusyMarkDialogShell);
    await tester.tap(
      find.descendant(of: dialog, matching: find.text('Cancel')),
    );
    await settleStorage(tester);
    expect(router.routeInformationProvider.value.uri.path, '/settings');
    expect(container.read(notesSettingsProvider).dirty, isTrue);
    expect(container.read(workspaceControllerProvider).workspace, isNull);

    await tester.tap(find.byKey(const ValueKey('header-new-menu')));
    await tester.pumpAndSettle();
    menus.select('New Markdown File');
    await settleStorage(tester);
    await tester.tap(
      find.descendant(of: dialog, matching: find.text('Discard')),
    );
    await settleStorage(tester);
    expect(router.routeInformationProvider.value.uri.path, '/workspace');
    expect(
      container.read(workspaceControllerProvider).activeBuffer?.isUntitled,
      isTrue,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final (action, laterEdit) in [
    ('Save', false),
    ('Discard', false),
    ('Cancel', false),
    ('Discard', true),
    (null, false),
  ]) {
    testWidgets(
      'window close during Notes persistence (${action ?? 'no confirmation'}, later edit: $laterEdit)',
      (tester) async {
        final native = _NotesNativeWindow();
        final container = await pumpWelcome(
          tester,
          nativeWindow: native,
          persistenceDelay: const Duration(hours: 1),
          settings: _RecentReopenSettings(
            failSave: false,
            value: {
              'autoSave': false,
              'automaticSpelling': false,
              'confirmCloseWithUnsavedChanges': action != null,
            },
          ),
        );
        final controller = container.read(workspaceControllerProvider.notifier);
        expect(
          await tester.runAsync(
            () => controller.openNextcloudWorkspace(accountId),
          ),
          isTrue,
        );
        container.read(appRouterProvider).go('/workspace');
        await settleStorage(tester);
        final id = container
            .read(workspaceControllerProvider)
            .activeBuffer!
            .remoteNote!
            .localId;
        const reviewed = 'Reviewed offline edit';
        controller.updateActiveText(reviewed);
        expect(container.read(workspaceControllerProvider).isDirty, isTrue);
        expect(repository.noteById(id)!.content, isNot(reviewed));
        final close = container
            .read(windowControlServiceProvider)
            .requestClose();
        var closeFinished = false;
        unawaited(close.then((_) => closeFinished = true));
        final dialog = find.widgetWithText(
          BusyMarkDialogShell,
          AppLocalizationsEn().closeUnsavedChangesTitle,
        );
        if (action != null) {
          await settleStorage(tester);
          expect(dialog, findsOneWidget);
          final persistence = controller.flushPersistence();
          var persisted = false;
          unawaited(persistence.then((_) => persisted = true));
          await pumpUntil(
            tester,
            () => persisted,
            operation: 'persist the reviewed Notes edit',
          );
          await persistence;
          expect(dialog, findsOneWidget);
          expect(native.closeCount, 0);
          expect(container.read(workspaceControllerProvider).isDirty, isFalse);
          if (laterEdit) controller.updateActiveText('New edit after review');
          await tester.tap(find.widgetWithText(BusyMarkDialogButton, action));
        }
        await pumpUntil(
          tester,
          () => closeFinished,
          operation: 'finish the window close request',
          frameStep: const Duration(milliseconds: 100),
        );
        await close;
        await tester.pumpAndSettle();
        expect(dialog, findsNothing);
        expect(native.closeCount, action == 'Cancel' || laterEdit ? 0 : 1);
        if (laterEdit) {
          expect(
            container.read(workspaceControllerProvider).activeText,
            'New edit after review',
          );
        } else {
          expect(repository.noteById(id)!.content, reviewed);
          expect(container.read(workspaceControllerProvider).isDirty, isFalse);
        }
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await closeFixture(tester);
      },
    );
  }

  testWidgets('native close protects a dirty or saving server settings draft', (
    tester,
  ) async {
    final nativeWindow = _NotesNativeWindow();
    final settings = _WindowDraftSettings();
    final container = await pumpWelcome(
      tester,
      nativeWindow: nativeWindow,
      serverSettings: settings,
    );
    container
        .read(appRouterProvider)
        .go('/settings?returnTo=welcome&page=nextcloudNotes');
    await settleStorage(tester);
    final original = container.read(notesSettingsProvider).original;
    nativeWindow.listeners.single.onWindowClose();
    nativeWindow.listeners.single.onWindowClose();
    await settleStorage(tester);
    expect(find.byType(BusyMarkDialogShell), findsOneWidget);
    expect(nativeWindow.closeCount, 0);
    await tester.tap(
      find.descendant(
        of: find.byType(BusyMarkDialogShell),
        matching: find.text('Cancel'),
      ),
    );
    await settleStorage(tester);
    expect(container.read(notesSettingsProvider).original, same(original));
    expect(
      container.read(notesSettingsProvider).draft!.notesPath,
      'Unsaved/Notes',
    );
    settings.setSaving(true);
    await tester.pump();
    nativeWindow.listeners.single.onWindowClose();
    await tester.pump(const Duration(milliseconds: 100));
    expect(nativeWindow.closeCount, 0);
    expect(find.byType(BusyMarkDialogShell), findsNothing);
    settings.setSaving(false);
    await tester.pump();
    nativeWindow.listeners.single.onWindowClose();
    await settleStorage(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(BusyMarkDialogShell),
        matching: find.text('Discard'),
      ),
    );
    await pumpUntil(
      tester,
      () => nativeWindow.closeCount != 0,
      operation: 'close after discarding the server settings draft',
      frameStep: const Duration(milliseconds: 100),
    );
    expect(find.byType(BusyMarkDialogShell), findsNothing);
    expect(nativeWindow.closeCount, 1);
    expect(container.read(notesSettingsProvider).dirty, isFalse);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('account settings can retry local repository initialization', (
    tester,
  ) async {
    var failed = true;
    var attempts = 0;
    final container = await pumpWelcome(
      tester,
      repositoryLoader: () async {
        attempts++;
        if (failed) throw const FileSystemException('controlled store failure');
        return repository;
      },
    );
    container
        .read(appRouterProvider)
        .go('/settings?returnTo=welcome&page=nextcloudNotes');
    await settleStorage(tester);
    expect(
      find.text(
        'BusyMark could not load the local Notes store. Retry to open your cached notes.',
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<BusyMarkActionRow>(
            find.byKey(const ValueKey('nextcloud-connect')),
          )
          .enabled,
      isFalse,
    );
    failed = false;
    final failedAttempts = attempts;
    await tester.tap(find.text('Retry'));
    await settleStorage(tester);
    expect(attempts, greaterThan(failedAttempts));
    expect(
      find.text(
        'BusyMark could not load the local Notes store. Retry to open your cached notes.',
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'Notes survives Outline and Search with category, sort, expansion and actual scroll geometry',
    (tester) async {
      await tester.runAsync(() async {
        for (var i = 0; i < 60; i++) {
          await repository.create(
            accountId,
            title: 'Project $i',
            category: 'Projects/BusyMark',
          );
        }
      });
      final container = await pumpWelcome(tester);
      await tester.runAsync(
        () => container
            .read(workspaceControllerProvider.notifier)
            .openNextcloudWorkspace(accountId),
      );
      container.read(appRouterProvider).go('/workspace');
      await settleStorage(tester);
      tester
          .widget<BusyMarkSidebarTreeRow>(
            find.byKey(const ValueKey('notes-category-Projects')),
          )
          .onTap!();
      await settleStorage(tester);
      tester
          .widget<BusyMarkPopupSelector<NotesSort>>(
            find.byType(BusyMarkPopupSelector<NotesSort>),
          )
          .onSelected(NotesSort.titleDescending);
      tester
          .widget<BusyMarkSidebarTreeRow>(
            find.byKey(const ValueKey('notes-category-Projects')),
          )
          .onToggle!();
      await settleStorage(tester);
      final list = tester.widget<ListView>(
        find.byKey(const ValueKey('nextcloud-notes-list')),
      );
      list.controller!.jumpTo(150);
      await tester.pump();
      final nav = container.read(notesNavigationProvider(accountId));
      final selected = nav.visible[4].localId;
      nav.select(selected);
      final registry = container.read(busyMarkCommandRegistryProvider);
      await registry.execute(BusyMarkCommandIds.sidebarOutline);
      await settleStorage(tester);
      expect(find.byType(NextcloudNotesSidebar), findsNothing);
      await registry.execute(BusyMarkCommandIds.sidebarFiles);
      await settleStorage(tester);
      expect(find.byType(NextcloudNotesSidebar), findsOneWidget);
      expect(container.read(notesNavigationProvider(accountId)), same(nav));
      expect(nav.destination, NotesDestination.category);
      expect(nav.category, 'Projects');
      expect(nav.sort, NotesSort.titleDescending);
      expect(nav.collapsed, contains('Projects'));
      expect(nav.selected, contains(selected));
      expect(
        tester
            .widget<BusyMarkSidebarRecordRow<String>>(
              find.byKey(ValueKey('nextcloud-note-$selected')),
            )
            .focusNode!
            .hasFocus,
        isTrue,
      );
      expect(list.controller!.offset, 150);
      container
          .read(searchSessionProvider.notifier)
          .open(category: SearchCategory.workspace);
      await settleStorage(tester);
      container.read(searchSessionProvider.notifier).close();
      await settleStorage(tester);
      expect(nav.destination, NotesDestination.category);
      expect(list.controller!.offset, 150);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  for (final destination in [
    NotesDestination.favorites,
    NotesDestination.recovery,
  ]) {
    testWidgets(
      'creating through the command from $destination reveals a live selected note',
      (tester) async {
        await pump(tester);
        final container = ProviderScope.containerOf(
          tester.element(find.byType(_NotesSearchHarness)),
        );
        final nav = container.read(notesNavigationProvider(accountId));
        tester
            .widget<BusyMarkSidebarTreeRow>(find.byKey(ValueKey(destination)))
            .onTap!();
        await settleStorage(tester);
        await tester.runAsync(
          () => container
              .read(workspaceControllerProvider.notifier)
              .createNextcloudNote(title: 'Created from filter'),
        );
        await settleStorage(tester);
        final id = container
            .read(workspaceControllerProvider)
            .activeBuffer!
            .remoteNote!
            .localId;
        expect(nav.destination, NotesDestination.all);
        expect(nav.selected, contains(id));
        expect(
          find.byKey(ValueKey('nextcloud-note-$id')).hitTestable(),
          findsOneWidget,
        );
        expect(repository.noteById(id)!.favorite, isFalse);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets(
    'New Markdown from Notes guards dirty work and focuses local Source',
    (tester) async {
      final menus = NativeMenuProbe(tester);
      final settings = _RecentReopenSettings(
        failSave: false,
        value: AppSettings.defaults()
            .copyWith(
              autoSave: false,
              automaticSpelling: false,
              documentViewMode: DocumentViewModePreference.source,
            )
            .toJson(),
      );
      final connection = _ConnectingWelcomeAccount(repository.accounts.first)
        ..connected = true;
      final container = await pumpWelcome(
        tester,
        settings: settings,
        persistenceDelay: const Duration(hours: 1),
        connection: connection,
      );
      try {
        final controller = container.read(workspaceControllerProvider.notifier);
        final before = repository.notes.length;
        await tester.tap(find.byKey(const ValueKey('header-open-menu')));
        await tester.pumpAndSettle();
        menus.select('Browse Nextcloud Notes');
        await settleStorage(tester);
        expect(
          container
              .read(workspaceControllerProvider)
              .workspace
              ?.nextcloudAccountId,
          accountId,
        );

        controller.updateActiveEditorMode(DocumentViewModePreference.source);
        await container
            .read(appSettingsControllerProvider.notifier)
            .setDocumentViewMode(DocumentViewModePreference.source);
        await settleStorage(tester);
        final priorBufferId = container
            .read(workspaceControllerProvider)
            .activeBufferId;
        await tester.tap(find.byKey(const ValueKey('header-new-menu')));
        await tester.pumpAndSettle();
        menus.select('New Nextcloud Note');
        await settleStorage(
          tester,
          until: () =>
              repository.notes.length == before + 1 &&
              container.read(workspaceControllerProvider).activeBufferId !=
                  priorBufferId,
        );
        expect(repository.notes.length, before + 1);
        final active = container
            .read(workspaceControllerProvider)
            .activeBuffer!;
        expect(active.remoteNote?.accountId, accountId);
        expect(active.editorState.mode, DocumentViewModePreference.source);
        final source = find.descendant(
          of: find.byType(BusyMarkSourceEditor),
          matching: find.byType(EditableText),
        );
        expect(
          tester.widget<EditableText>(source).focusNode.hasPrimaryFocus,
          isTrue,
        );
        controller.updateActiveText('Unsaved note draft');
        await settleStorage(tester);

        for (final choice in ['Cancel', 'Discard']) {
          await tester.tap(find.byKey(const ValueKey('header-new-menu')));
          await tester.pumpAndSettle();
          menus.select('New Markdown File');
          await tester.pumpAndSettle();
          expect(find.text('Discard'), findsOneWidget);
          await tester.tap(find.text(choice));
          await settleStorage(
            tester,
            until: choice == 'Discard'
                ? () =>
                      container
                          .read(workspaceControllerProvider)
                          .workspace
                          ?.kind ==
                      WorkspaceKind.untitledMarkdown
                : null,
          );
          if (choice == 'Cancel') {
            expect(
              container.read(workspaceControllerProvider).activeText,
              'Unsaved note draft',
            );
            expect(
              container.read(workspaceControllerProvider).activeBuffer?.id,
              active.id,
            );
          }
        }

        final state = container.read(workspaceControllerProvider);
        expect(state.workspace?.kind, WorkspaceKind.untitledMarkdown);
        expect(state.documentBuffers.single.isRemote, isFalse);
        expect(repository.notes.length, before + 1);
        expect(
          repository.noteById(active.remoteNote!.localId)?.content,
          active.text,
        );

        final field = tester.widget<EditableText>(source);
        expect(field.focusNode.hasPrimaryFocus, isTrue);
        expect(
          field.controller.selection,
          const TextSelection.collapsed(offset: 0),
        );
        tester.testTextInput.enterText('First local keystrokes');
        await tester.pump();
        expect(
          container.read(workspaceControllerProvider).activeText,
          'First local keystrokes',
        );
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await closeFixture(tester);
      }
    },
  );

  testWidgets(
    'Bookmarks reopen cached notes, protect dirty text and only clean up missing targets',
    (tester) async {
      final menus = NativeMenuProbe(tester);
      final container = await pumpWelcome(
        tester,
        persistenceDelay: const Duration(hours: 1),
      );
      final store = container.read(bookmarkStoreProvider);
      final controller = container.read(workspaceControllerProvider.notifier);
      WorkspaceState state() => container.read(workspaceControllerProvider);
      Bookmarks? catalog() => container.read(bookmarksProvider).value;
      final project = Directory('test/fixtures/writerside/toc_ui').absolute;
      final topic = p.join(project.path, 'topics', 'details.topic');
      final local = Bookmark(
        BookmarkTarget.local(BookmarkKind.topic, topic, owner: project.path),
        'Open XML',
      );
      Bookmark remote(String account, String id, String name) => Bookmark(
        BookmarkTarget.remote(
          NextcloudNoteReference(accountId: account, localId: id),
        ),
        name,
      );
      final live = remote(
        accountId,
        '223e4567-e89b-42d3-a456-426614174000',
        'Open cached',
      );
      final unavailable = remote(
        '923e4567-e89b-42d3-a456-426614174000',
        live.target.note!.localId,
        'Disconnected',
      );
      final missing = remote(
        accountId,
        '423e4567-e89b-42d3-a456-426614174000',
        'Gone',
      );
      final hidden = missing.copyWith(id: 'hidden', name: 'Collapsed');
      try {
        await tester.runAsync(
          () => store.update(
            (c) => c
                .add(live)
                .add(missing)
                .add(unavailable)
                .add(local)
                .addList(
                  BookmarkList('Closed', expanded: false, entries: [hidden]),
                ),
          ),
        );
        container.invalidate(bookmarksProvider);
        Future<void> showBookmarks() async {
          await tester.tap(
            find.byKey(const ValueKey('workspace-sidebar-view-menu')),
          );
          await tester.pumpAndSettle();
          await menus.choose('Bookmarks');
          await settleStorage(tester, until: () => catalog() != null);
        }

        await showBookmarks();
        final actions = find.descendant(
          of: find.byType(BookmarksPanel),
          matching: find.byTooltip('Actions'),
        );
        await settleStorage(
          tester,
          until: () => find.textContaining('Missing').evaluate().isNotEmpty,
        );
        expect(find.textContaining('Unavailable'), findsWidgets);
        await tester.tap(find.text('Open cached'), buttons: kSecondaryButton);
        await tester.pumpAndSettle();
        final labels = AppLocalizationsEn();
        expect(menus.contains(labels.bookmarkGoTo), isTrue);
        expect(menus.contains(labels.openInFiles), isFalse);
        expect(menus.contains(labels.copyFileName), isFalse);
        expect(menus.contains(labels.copyPath), isFalse);
        await menus.choose(labels.bookmarkChange);
        await settleStorage(
          tester,
          until: () => find.text(labels.bookmarkTarget).evaluate().isNotEmpty,
        );
        expect(find.text(labels.nextcloudNotes), findsWidgets);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(catalog()!.find(live.id)?.target.note, live.target.note);
        await tester.tap(actions.first);
        await tester.pumpAndSettle();
        await menus.choose('Remove Missing Bookmarks');
        await settleStorage(
          tester,
          until: () => find.text('Remove').evaluate().isNotEmpty,
        );
        expect(find.textContaining('Collapsed'), findsOneWidget);
        await tester.tap(find.text('Remove').last);
        await settleStorage(
          tester,
          until: () => catalog()?.entries.length == 3,
        );
        expect(catalog()!.find(missing.id), isNull);
        expect(catalog()!.find(hidden.id), isNull);
        expect(catalog()!.find(unavailable.id)?.name, 'Disconnected');
        await tester.tap(find.text('Open cached'));
        await tester.pumpAndSettle();
        await settleStorage(
          tester,
          until: () => state().activeBuffer?.remoteNote == live.target.note,
        );
        expect(state().activeText, 'private search text');
        await tester.tap(
          find.text('Shared note').first,
          buttons: kSecondaryButton,
        );
        await tester.pumpAndSettle();
        await menus.choose('Add Bookmark');
        await settleStorage(
          tester,
          until: () => find.text('Add').evaluate().isNotEmpty,
        );
        await tester.tap(find.text('Add').last);
        await settleStorage(
          tester,
          until: () => catalog()?.entries.length == 4,
        );
        expect(catalog()!.entries.last.target.note?.accountId, accountId);
        expect(catalog()!.entries.last.name, 'Shared note');
        Finder markerFor(Bookmark item) => find.descendant(
          of: find.descendant(
            of: find.byKey(
              ValueKey('nextcloud-note-${item.target.note!.localId}'),
            ),
            matching: find.byType(BookmarkIndicator),
          ),
          matching: find.byType(BusyMarkCompactIconButton),
        );
        final shared = markerFor(catalog()!.entries.last);
        final personal = markerFor(live);
        await settleStorage(
          tester,
          until: () =>
              shared.evaluate().isNotEmpty && personal.evaluate().isNotEmpty,
        );
        expect(personal, findsOneWidget);
        expect(shared, findsOneWidget);
        final label = tester
            .widget<BusyMarkCompactIconButton>(personal)
            .tooltip;
        expect(label, contains('Open cached'));
        expect(label, isNot(contains('Shared note')));
        expect(label, isNot(contains('Disconnected')));
        final second = tester.widget<BusyMarkCompactIconButton>(shared).tooltip;
        expect(second, contains('Shared note'));
        expect(second, isNot(contains('Open cached')));
        await showBookmarks();
        controller.updateActiveText('pending note changes');
        await settleStorage(tester);
        await tester.tap(find.text('Open XML'));
        await tester.pumpAndSettle();
        await settleStorage(
          tester,
          until: () => find.text('Discard').evaluate().isNotEmpty,
        );
        await tester.tap(find.text('Cancel'));
        await settleStorage(tester);
        expect(state().activeText, 'pending note changes');
        expect(state().hasUnsavedChanges, isTrue);
        expect(state().activeBuffer?.remoteNote, live.target.note);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await closeFixture(tester);
      }
    },
  );

  testWidgets('Recent opens a Writerside-owned document from Notes and back', (
    tester,
  ) async {
    final menus = NativeMenuProbe(tester);
    final project = Directory('test/fixtures/writerside/toc_ui').absolute;
    final topic = p.join(project.path, 'topics', 'home.md');
    final missing = p.join(project.path, 'topics', 'missing.md');
    const localId = '223e4567-e89b-42d3-a456-426614174000';
    final settings = _RecentReopenSettings(
      failSave: false,
      value: AppSettings.defaults()
          .copyWith(
            autoSave: false,
            automaticSpelling: false,
            recentWorkspaces: [
              RecentResource(
                path: topic,
                ownerRoot: project.path,
                kind: 'writersideModule',
                document: true,
                title: 'Writerside recent topic',
                lastOpenedAt: DateTime.utc(2026, 10, 20),
              ),
              RecentResource(
                path: missing,
                ownerRoot: project.path,
                kind: 'writersideModule',
                document: true,
                title: 'Missing recent topic',
                lastOpenedAt: DateTime.utc(2026, 10, 20),
              ),
              RecentResource(
                path: '',
                accountId: 'removed',
                localId: localId,
                kind: 'nextcloudNote',
                document: true,
                title: 'Removed account entry',
                lastOpenedAt: DateTime.utc(2026, 10, 20),
              ),
              RecentResource(
                path: '',
                accountId: accountId,
                localId: '423e4567-e89b-42d3-a456-426614174000',
                kind: 'nextcloudNote',
                document: true,
                title: 'Unavailable note entry',
                lastOpenedAt: DateTime.utc(2026, 10, 20),
              ),
              RecentResource(
                path: '',
                accountId: accountId,
                localId: localId,
                kind: 'nextcloudNote',
                document: true,
                title: 'Recent cached note',
                lastOpenedAt: DateTime.utc(2026, 10, 20),
              ),
            ],
          )
          .toJson(),
    );
    final container = await pumpWelcome(
      tester,
      settings: settings,
      persistenceDelay: const Duration(hours: 1),
    );
    try {
      final router = container.read(appRouterProvider);
      final controller = container.read(workspaceControllerProvider.notifier);
      WorkspaceState state() => container.read(workspaceControllerProvider);

      Future<void> showRecent(String initialView) async {
        await tester.tap(
          find.byKey(const ValueKey('workspace-sidebar-view-menu')),
        );
        await tester.pumpAndSettle();
        expect(
          menus.entries.singleWhere((row) => row['selected'] == true)['label'],
          initialView,
        );
        menus.select('Recent');
        await settleStorage(tester);
      }

      await tester.tap(find.text('Recent cached note'));
      await settleStorage(tester);
      expect(state().workspace?.nextcloudAccountId, accountId);
      expect(state().activeBuffer?.remoteNote?.localId, localId);
      await showRecent('Nextcloud Notes');
      controller.updateActiveText('Keep my remote edits');
      await settleStorage(tester);
      final unavailable = container
          .read(appSettingsControllerProvider)
          .recentWorkspaces
          .where(
            (resource) =>
                resource.path == missing ||
                resource.localId == '423e4567-e89b-42d3-a456-426614174000' ||
                resource.accountId == 'removed',
          )
          .toList();
      expect(unavailable, hasLength(3));
      for (final resource in unavailable) {
        await tester.tap(
          find.byKey(ValueKey(RecentSearchResult(resource).identity)),
        );
        await settleStorage(tester);
        expect(state().activeText, 'Keep my remote edits');
        expect(state().workspace?.nextcloudAccountId, accountId);
      }

      final item = tester.widget<BusyMarkSidebarRecordRow>(
        find.ancestor(
          of: find.text('Writerside recent topic'),
          matching: find.byWidgetPredicate(
            (widget) => widget is BusyMarkSidebarRecordRow,
          ),
        ),
      );
      item.onTap!();
      item.onTap!();
      await settleStorage(tester);
      expect(find.text('Discard'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await settleStorage(tester);
      expect(state().activeText, 'Keep my remote edits');
      expect(router.routeInformationProvider.value.uri.path, '/workspace');

      Future<void> openWriterside({String? choice}) async {
        final settled = Completer<void>.sync();
        final subscription = container.listen(workspaceControllerProvider, (
          before,
          after,
        ) {
          if (before?.isLoading == true &&
              !after.isLoading &&
              !settled.isCompleted) {
            settled.complete();
          }
        });
        try {
          await tester.runAsync(
            () => tester.tap(find.text('Writerside recent topic')),
          );
          if (choice != null) {
            final action = find.text(choice).hitTestable();
            await pumpUntil(
              tester,
              () => action.evaluate().isNotEmpty,
              operation: 'confirm departure from the dirty note',
            );
            await tester.runAsync(() => tester.tap(action));
          }
          await pumpUntil(
            tester,
            () => state().isLoading || settled.isCompleted,
            operation: 'start opening the recorded Writerside document',
          );
          // The opening uses real file scans and model workers. The published
          // state signals completion, even if the ancillary Recent write is
          // still waiting on a widget-clock callback.
          await tester.runAsync(() => settled.future);
        } finally {
          subscription.close();
        }
        await tester.pumpAndSettle();
        expect(state().isLoading, isFalse);
        expect(state().workspace?.kind, WorkspaceKind.writersideModule);
        expect(state().activeBuffer?.filePath, topic);
        expect(find.text('Discard'), findsNothing);
      }

      await openWriterside(choice: 'Discard');
      expect(repository.noteById(localId)?.content, 'private search text');
      await showRecent('Files');
      final sameWorkspace = state().workspace!.id;
      final sameBuffer = state().activeBuffer!.id;
      final topicRecent = state().activeBuffer!.displayName;
      final topicRecord = container
          .read(appSettingsControllerProvider)
          .recentWorkspaces
          .firstWhere(
            (resource) =>
                resource.path == topic && resource.ownerRoot == project.path,
          );
      await tester.tap(
        find.byKey(ValueKey(RecentSearchResult(topicRecord).identity)),
      );
      await settleStorage(tester);
      expect(state().workspace!.id, sameWorkspace, reason: topicRecent);
      expect(state().documentBuffers.single.id, sameBuffer);

      Future<void> returnToNote() async {
        final noteRecord = container
            .read(appSettingsControllerProvider)
            .recentWorkspaces
            .firstWhere((resource) => resource.localId == localId);
        await tester.tap(
          find.byKey(ValueKey(RecentSearchResult(noteRecord).identity)),
        );
        await pumpUntil(
          tester,
          () =>
              state().workspace?.nextcloudAccountId == accountId &&
              state().activeBuffer?.remoteNote?.localId == localId &&
              !state().isLoading,
          operation: 'reopen the recorded Nextcloud note',
        );
        expect(state().isDirty, isFalse);
      }

      await returnToNote();
      await showRecent('Recent');
      await openWriterside();
      await showRecent('Recent');
      await returnToNote();
      await showRecent('Recent');
      controller.updateActiveText('Save this note before leaving');
      await tester.pump();
      await openWriterside(choice: 'Save');
      expect(
        (await tester.runAsync(
          repository.store.notes,
        ))!.singleWhere((note) => note.localId == localId).content,
        'Save this note before leaving',
      );
      expect(tester.takeException(), isNull);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      await closeFixture(tester);
    }
  });

  for (final choice in ['Cancel', 'Discard', 'Save']) {
    testWidgets(
      'retained Notes history reviews a dirty local document: $choice',
      (tester) async {
        const localId = '223e4567-e89b-42d3-a456-426614174000';
        const reference = NextcloudNoteReference(
          accountId: accountId,
          localId: localId,
        );
        const retainedSource = 'Retained Notes revision';
        const localDraft = 'Unsaved local draft';
        final localRoot = Directory(p.join(root.path, 'authoring'))
          ..createSync();
        final local = File(p.join(localRoot.path, 'local.md'))
          ..writeAsStringSync('Local disk source');
        final settings = _RecentReopenSettings(
          failSave: false,
          value: AppSettings.defaults()
              .copyWith(autoSave: false, automaticSpelling: false)
              .toJson(),
        );
        final container = await pumpWelcome(
          tester,
          settings: settings,
          persistenceDelay: const Duration(hours: 1),
        );
        try {
          final controller = container.read(
            workspaceControllerProvider.notifier,
          );
          WorkspaceState state() => container.read(workspaceControllerProvider);
          final store = container.read(localHistoryStoreProvider);
          final history = container.read(
            localHistoryControllerProvider.notifier,
          );
          final recovery =
              container.read(documentRecoveryStoreProvider)
                  as MemoryDocumentRecoveryStore;
          await tester.runAsync(() => controller.openPath(local.path));
          expect(state().activeBuffer?.filePath, local.path);
          container.read(appRouterProvider).go('/workspace');
          await tester.pumpAndSettle();
          controller.updateActiveText(localDraft);
          await controller.flushPersistence();
          expect(recovery.value.entries.single.text, localDraft);
          final captured = await store.capture(
            LocalHistoryCaptureRequest(
              remoteNote: reference,
              displayName: 'Personal note',
              source: retainedSource,
              format: TextFormatMetadata.utf8Lf,
              capturedAt: DateTime.now().toUtc(),
              reason: LocalHistoryCaptureReason.saved,
            ),
            const LocalHistoryPolicy(),
          );
          await history.refresh();
          history.inspectRetainedDocument(captured.document.id);
          await history.selectRevision(captured.revision!.id);
          await tester.pump();
          final comparison = find.byType(LocalHistoryComparisonView);
          expect(comparison, findsOneWidget);
          final l10n = AppLocalizations.of(tester.element(comparison));
          final restore = find.byWidgetPredicate(
            (widget) =>
                widget is IconButton &&
                widget.tooltip == l10n.localHistoryRestoreRevision &&
                widget.onPressed != null,
          );
          await pumpUntil(
            tester,
            () => restore.evaluate().isNotEmpty,
            operation: 'show the retained note restore action',
          );
          final confirm = find.text(switch (choice) {
            'Cancel' => l10n.cancel,
            'Discard' => l10n.discard,
            _ => l10n.save,
          }).hitTestable();
          await tester.tap(restore);
          await pumpUntil(
            tester,
            () => confirm.evaluate().isNotEmpty,
            operation: 'review the dirty local document before restoring',
          );
          await tester.tap(confirm);
          if (choice == 'Cancel') {
            await pumpUntil(
              tester,
              () => restore.evaluate().isNotEmpty,
              operation: 'finish cancelling the retained restore',
            );
            expect(state().activeBuffer?.filePath, local.path);
            expect(state().activeText, localDraft);
            expect(state().isDirty, isTrue);
            expect(
              repository.noteById(localId)?.content,
              'private search text',
            );
            expect(recovery.value.entries.single.text, localDraft);
          } else {
            await pumpUntil(
              tester,
              () =>
                  repository.noteById(localId)?.content == retainedSource &&
                  state().activeBuffer?.remoteNote == reference &&
                  !state().isDirty,
              operation: 'durably restore the selected Notes revision',
            );
            expect(state().activeText, retainedSource);
            await controller.flushPersistence();
            expect(recovery.value.entries, isEmpty);
            final snapshot = await store.load();
            final sources = await Future.wait([
              for (final revision in snapshot.revisions)
                store.readRevision(revision.id),
            ]);
            expect(
              sources.map((revision) => revision?.source),
              containsAll([localDraft, 'private search text', retainedSource]),
            );
          }
          expect(
            local.readAsStringSync(),
            choice == 'Save' ? localDraft : 'Local disk source',
          );
          expect(
            (await store.readRevision(captured.revision!.id))?.source,
            retainedSource,
          );
          expect(tester.takeException(), isNull);
        } finally {
          await tester.pumpWidget(const SizedBox.shrink());
          container.dispose();
          await closeFixture(tester);
        }
      },
    );
  }

  testWidgets(
    'Welcome retains a remote revocation warning without a phantom connected account',
    (tester) async {
      final container = await pumpWelcome(
        tester,
        connection: _RemovedConnection(),
      );
      container.read(nextcloudConnectionProvider);
      await container
          .read(appSettingsControllerProvider.notifier)
          .setThemeModePreference(BusyMarkThemeModePreference.dark);
      await settleStorage(tester);
      expect(container.read(nextcloudConnectionProvider).account, isNull);
      expect(
        find.textContaining('App-password revocation was not confirmed'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Nextcloud Security settings'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Page and End navigation reveal actual scaled note row geometry in a short sidebar',
    (tester) async {
      await tester.runAsync(() async {
        for (var i = 0; i < 50; i++) {
          await repository.create(
            accountId,
            title: 'Variable height note $i with a long title',
            category: '',
          );
        }
      });
      await pump(tester, height: 420, textScale: 1.6);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(_NotesSearchHarness)),
      );
      final nav = container.read(notesNavigationProvider(accountId));
      tester
          .widget<BusyMarkSidebarRecordRow<String>>(
            find.byKey(ValueKey('nextcloud-note-${nav.visible.first.localId}')),
          )
          .focusNode!
          .requestFocus();
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await settleStorage(tester);
      expect(nav.focused, nav.visible.first.localId);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await settleStorage(tester);
      expect(
        nav.visible.indexWhere((n) => n.localId == nav.focused),
        greaterThan(1),
      );
      expect(
        find.byKey(ValueKey('nextcloud-note-${nav.focused}')).hitTestable(),
        findsOneWidget,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await settleStorage(tester);
      expect(nav.focused, nav.visible.last.localId);
      expect(
        find.byKey(ValueKey('nextcloud-note-${nav.focused}')).hitTestable(),
        findsOneWidget,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await settleStorage(tester);
      expect(nav.focused, nav.visible.first.localId);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  for (final failSave in [false, true]) {
    testWidgets(
      'qualified Recent reopening keeps account identity when save fails=$failSave',
      (tester) async {
        const otherAccount = '923e4567-e89b-42d3-a456-426614174000';
        const localId = '223e4567-e89b-42d3-a456-426614174000';
        await tester.runAsync(
          () => repository.upsertAccount(
            NextcloudAccount(
              id: otherAccount,
              server: Uri.parse('https://other.example/'),
              loginName: 'other',
              appVersion: '6.1.0',
            ),
          ),
        );
        final settings = _RecentReopenSettings(
          failSave: failSave,
          value: AppSettings.defaults()
              .copyWith(
                autoSave: false,
                reopenPreviousWorkspaceOnStartup: false,
                recentWorkspaces: [
                  RecentResource(
                    path: '',
                    kind: 'nextcloudNote',
                    document: true,
                    accountId: otherAccount,
                    localId: localId,
                    title: 'Wrong account row',
                    lastOpenedAt: DateTime.utc(2026, 10, 21),
                  ),
                  RecentResource(
                    path: '',
                    kind: 'nextcloudNote',
                    document: true,
                    accountId: accountId,
                    accountLabel: 'Original account',
                    localId: localId,
                    title: 'Qualified reopen row',
                    lastOpenedAt: DateTime.utc(2026, 10, 20),
                  ),
                ],
              )
              .toJson(),
        );
        final container = await pumpWelcome(tester, settings: settings);
        await tester.tap(find.text('Wrong account row'));
        await settleStorage(tester);
        expect(container.read(workspaceControllerProvider).workspace, isNull);
        await tester.tap(find.text('Qualified reopen row'));
        await settleStorage(tester);
        final state = container.read(workspaceControllerProvider);
        expect(state.workspace!.nextcloudAccountId, accountId);
        expect(state.activeBuffer!.remoteNote!.accountId, accountId);
        expect(state.activeBuffer!.remoteNote!.localId, localId);
        expect(state.activeText, 'private search text');
        expect(
          container
              .read(appRouterProvider)
              .routeInformationProvider
              .value
              .uri
              .path,
          '/workspace',
        );
        expect(state.message?.code, isNot(WorkspaceMessageCode.openFailed));
        if (failSave) {
          expect(
            state.message?.code,
            WorkspaceMessageCode.recentWorkspaceUpdateFailed,
          );
        }
        await container
            .read(appSettingsControllerProvider.notifier)
            .flushPersistence();
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
      },
    );
  }

  for (final scenario in ['create', 'add', 'connect', 'cancel', 'image']) {
    testWidgets('Home clipboard $scenario with Nextcloud Notes', (
      tester,
    ) async {
      final create = scenario != 'add';
      final connecting = scenario == 'connect' || scenario == 'cancel';
      final menus = NativeMenuProbe(tester);
      final container = await pumpWelcome(
        tester,
        connection: connecting
            ? _ConnectingWelcomeAccount(repository.accounts.first)
            : null,
      );
      const rich = MethodChannel('com.busymark.app/rich_clipboard');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        rich,
        (_) async => <String, Object?>{'generation': 1},
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          rich,
          null,
        ),
      );
      final before = repository.notes.length;
      container
          .read(clipboardHistoryControllerProvider.notifier)
          .retain(
            scenario == 'image'
                ? BusyMarkClipboardCapture(
                    kind: BusyMarkClipboardContentKind.image,
                    imageDisplayName: 'clipboard.png',
                    imageMimeType: 'image/png',
                    imageBytes: base64Decode(
                      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
                    ),
                  )
                : const BusyMarkClipboardCapture(
                    kind: BusyMarkClipboardContentKind.text,
                    text: 'clipboard seed',
                  ),
          );
      container.read(clipboardHistoryOpenRequestProvider.notifier).request();
      await tester.pumpAndSettle();
      await tester.tap(
        find.text(scenario == 'image' ? 'clipboard.png' : 'clipboard seed'),
        buttons: kSecondaryMouseButton,
      );
      await tester.pumpAndSettle();
      await menus.activate(create ? 'Create' : 'Add to Existing');
      await menus.choose(
        create ? 'Nextcloud Note' : 'Nextcloud Note…',
        settle: false,
      );
      if (connecting) {
        await settleStorage(
          tester,
          until: () => find.text('Connect').evaluate().isNotEmpty,
        );
        expect(repository.notes.length, before);
        if (scenario == 'cancel') {
          container.read(appRouterProvider).go('/');
          await settleStorage(tester);
          expect(container.read(welcomeNotesActionProvider), isNull);
          expect(repository.notes.length, before);
          await tester.pumpWidget(const SizedBox.shrink());
          await closeFixture(tester);
          return;
        }
        await tester.tap(find.text('Connect'));
      }
      if (!create) {
        final noteRow = find.byWidgetPredicate(
          (widget) =>
              widget is BusyMarkSidebarRecordRow &&
              widget.title == 'Personal note' &&
              widget.density == BusyMarkRecordDensity.comfortable,
        );
        await settleStorage(tester, until: () => noteRow.evaluate().isNotEmpty);
        await tester.tap(noteRow);
      }
      await settleStorage(
        tester,
        until: () => container
            .read(workspaceControllerProvider)
            .activeText
            .contains(
              scenario == 'image' ? 'busymark-attachment:' : 'clipboard seed',
            ),
      );
      final state = container.read(workspaceControllerProvider);
      if (scenario == 'image') {
        final id = state.activeBuffer!.remoteNote!.localId;
        final stored = await tester.runAsync(
          () => repository.store.attachments(id),
        );
        expect(state.activeText, contains(stored!.single.reference));
        expect(stored.single.filename, 'clipboard.png');
      } else {
        expect(
          state.activeText,
          create ? 'clipboard seed' : 'private search text\n\nclipboard seed',
        );
      }
      expect(repository.notes.length, before + (create ? 1 : 0));
      expect(state.activeBuffer!.remoteNote!.accountId, accountId);
      expect(
        container
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        '/workspace',
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await closeFixture(tester);
    });
  }

  testWidgets(
    'Welcome New Note without an account cancels on returning from settings',
    (tester) async {
      await tester.runAsync(() async {
        await repository.dispose();
        repository = _CachedNotesRepository(
          store: await NotesStore.open(path: '${root.path}/empty.sqlite3'),
        );
        await repository.initialize();
      });
      final container = await pumpWelcome(tester);
      await tester.tap(
        find.byKey(const ValueKey('welcome-new-nextcloud-note')),
      );
      await settleStorage(tester);
      expect(
        container
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        '/settings',
      );
      expect(
        container.read(welcomeNotesActionProvider),
        WelcomeNotesAction.create,
      );
      expect(repository.notes, isEmpty);
      container.read(appRouterProvider).go('/');
      await settleStorage(tester);
      expect(
        container
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        '/',
      );
      expect(container.read(welcomeNotesActionProvider), isNull);
      expect(repository.notes, isEmpty);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Welcome resumes exactly one requested note after successful connection',
    (tester) async {
      final connection = _ConnectingWelcomeAccount(repository.accounts.first);
      final container = await pumpWelcome(tester, connection: connection);
      final before = repository.notes.length;
      await tester.tap(
        find.byKey(const ValueKey('welcome-new-nextcloud-note')),
      );
      await settleStorage(tester);
      expect(
        container
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        '/settings',
      );
      expect(repository.notes.length, before);
      await tester.tap(find.text('Connect'));
      await settleStorage(tester);
      await tester.runAsync(() async {
        final deadline = DateTime.now().add(const Duration(seconds: 10));
        while (container.read(welcomeNotesActionProvider.notifier).busy &&
            DateTime.now().isBefore(deadline)) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      });
      await settleStorage(tester);
      expect(repository.notes.length, before + 1);
      expect(
        container
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        '/workspace',
      );
      expect(container.read(welcomeNotesActionProvider), isNull);
      expect(
        container
            .read(workspaceControllerProvider)
            .activeBuffer!
            .remoteNote!
            .accountId,
        accountId,
      );
      container.read(appRouterProvider).go('/');
      await settleStorage(tester);
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      await tester.pump();
      // Settings created this stream inside FakeAsync. Flush its cancellation
      // while closing the fixture's real SQLite worker.
      var closed = false;
      await tester.runAsync(() async {
        unawaited(repository.dispose().then((_) => closed = true));
      });
      for (var i = 0; i < 100 && !closed; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
      expect(
        closed,
        isTrue,
        reason: 'Fixture storage and provider subscriptions must close.',
      );
    },
  );

  testWidgets(
    'Welcome New Note claims double activation once and records the individual note',
    (tester) async {
      final container = await pumpWelcome(tester);
      final navigation = container.read(notesNavigationProvider(accountId));
      navigation.destination = NotesDestination.favorites;
      navigation.update(repository.notes, accountId);
      final before = repository.notes.length;
      final registry = container.read(busyMarkCommandRegistryProvider);
      await tester.runAsync(() async {
        await Future.wait([
          registry.execute(BusyMarkCommandIds.newNote),
          registry.execute(BusyMarkCommandIds.newNote),
        ]);
        final deadline = DateTime.now().add(const Duration(seconds: 10));
        while (container.read(welcomeNotesActionProvider.notifier).busy &&
            DateTime.now().isBefore(deadline)) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      });
      await settleStorage(tester);
      expect(
        repository.notes.length,
        before + 1,
        reason:
            '${container.read(workspaceControllerProvider).message}; ${container.read(appRouterProvider).routeInformationProvider.value.uri}',
      );
      final active = container.read(workspaceControllerProvider).activeBuffer!;
      expect(active.remoteNote!.accountId, accountId);
      expect(
        navigation.visible.map((note) => note.localId),
        contains(active.remoteNote!.localId),
      );
      expect(navigation.selected, contains(active.remoteNote!.localId));
      expect(
        find
            .byKey(ValueKey('nextcloud-note-${active.remoteNote!.localId}'))
            .hitTestable(),
        findsOneWidget,
      );
      expect(
        container
            .read(appSettingsControllerProvider)
            .recentWorkspaces
            .where(
              (r) =>
                  r.accountId == accountId &&
                  r.localId == active.remoteNote!.localId,
            ),
        hasLength(1),
      );
      expect(
        container
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        '/workspace',
      );
      container.read(appRouterProvider).go('/');
      await settleStorage(tester);
      expect(container.read(searchSessionProvider.notifier).categories, [
        SearchCategory.recent,
        SearchCategory.bookmarks,
        SearchCategory.clipboard,
        SearchCategory.actions,
      ]);
      expect(
        find.byKey(const ValueKey('welcome-new-nextcloud-note')),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'pending Welcome Notes operation is cancelled when leaving connection settings',
    (tester) async {
      final container = await pumpWelcome(tester);
      final pending = container.read(welcomeNotesActionProvider.notifier);
      final before = repository.notes.length;
      pending.request(WelcomeNotesAction.create);
      container
          .read(appRouterProvider)
          .go(
            '${settingsLocation(SettingsReturnTarget.welcome)}&page=nextcloudNotes',
          );
      await settleStorage(tester);
      expect(
        container.read(welcomeNotesActionProvider),
        WelcomeNotesAction.create,
      );
      container.read(appRouterProvider).go('/workspace');
      await settleStorage(tester);
      expect(container.read(welcomeNotesActionProvider), isNull);
      expect(repository.notes.length, before);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  test('Nextcloud settings route selects its dedicated page', () {
    expect(
      settingsPageFromRouteValue('nextcloudNotes'),
      SettingsPage.nextcloudNotes,
    );
  });

  testWidgets(
    'correction: Recovery Search finds deleted records rather than live notes',
    (tester) async {
      await pump(tester);
      await tester.tap(find.text('Recovery').first);
      await settleStorage(tester);
      expect(find.text('Deleted note'), findsOneWidget);
      ProviderScope.containerOf(
            tester.element(find.byType(_NotesSearchHarness)),
          )
          .read(searchSessionProvider.notifier)
          .open(category: SearchCategory.workspace);
      await settleStorage(tester);
      final field = find.descendant(
        of: find.byKey(const ValueKey('shared-search-query')),
        matching: find.byType(TextField),
      );
      await tester.enterText(field, 'title:Deleted');
      await tester.pump(const Duration(milliseconds: 200));
      await settleStorage(tester);
      expect(
        find.descendant(
          of: find.byType(SearchSidebar),
          matching: find.text('Deleted note'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(SearchSidebar),
          matching: find.text('Personal note'),
        ),
        findsNothing,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settleStorage(tester);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'correction: Show more reaches all 320 indexed occurrences through the shared sidebar',
    (tester) async {
      final expected = <Key>{};
      await tester.runAsync(() async {
        for (var n = 0; n < 10; n++) {
          final note = await repository.create(
            accountId,
            title: 'Page $n',
            content: List.filled(32, 'pagingneedle').join(' '),
          );
          expected.addAll([
            for (var i = 0; i < 32; i++)
              ValueKey<(String, String, int?, int?)>((
                'notes-search-hit',
                note.localId,
                i * 13,
                i * 13 + 12,
              )),
          ]);
        }
      });
      await pump(tester);
      ProviderScope.containerOf(
            tester.element(find.byType(_NotesSearchHarness)),
          )
          .read(searchSessionProvider.notifier)
          .open(category: SearchCategory.workspace);
      await settleStorage(tester);
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('shared-search-query')),
          matching: find.byType(TextField),
        ),
        'pagingneedle',
      );
      await tester.pump(const Duration(milliseconds: 200));
      await settleStorage(tester);
      for (final count in [80, 160, 240, 320]) {
        final list = tester.widget<ListView>(
          find.byKey(const ValueKey('sidebar-search-results')),
        );
        final delegate = list.childrenDelegate as SliverChildBuilderDelegate;
        expect(delegate.estimatedChildCount, count);
        final context = tester.element(
          find.byKey(const ValueKey('sidebar-search-results')),
        );
        final keys = {
          for (var i = 0; i < count; i++) delegate.builder(context, i)!.key!,
        };
        expect(keys.length, count);
        expect(expected.containsAll(keys), true);
        if (count < 320) {
          expect(find.text('Show more results'), findsOneWidget);
          await tester.tap(find.text('Show more results'));
          await settleStorage(tester);
        } else {
          expect(keys, expected);
          expect(find.text('Show more results'), findsNothing);
        }
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settleStorage(tester);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'correction: Recovery search activation opens preview and keeps the current document',
    (tester) async {
      final container = workspaceTestContainer(
        overrides: [
          nextcloudNotesRepositoryProvider.overrideWith(
            (ref) async => repository,
          ),
          localSettingsStoreProvider.overrideWithValue(_TabSettings()),
          linuxAccentPlatformProvider.overrideWithValue(false),
          localHistoryStoreProvider.overrideWithValue(
            MemoryLocalHistoryStore(),
          ),
          documentSessionStoreProvider.overrideWithValue(
            MemoryDocumentSessionStore(),
          ),
          documentRecoveryStoreProvider.overrideWithValue(
            MemoryDocumentRecoveryStore(),
          ),
        ],
      );
      addTearDown(container.dispose);
      const personalId = '223e4567-e89b-42d3-a456-426614174000';
      const deletedId = '423e4567-e89b-42d3-a456-426614174000';
      final controller = container.read(workspaceControllerProvider.notifier);
      await tester.runAsync(() async {
        await controller.openNextcloudWorkspace(accountId);
        await controller.openNextcloudNote(personalId);
      });
      container.read(appRouterProvider).go('/workspace');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: busyMarkLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: SizedBox(
                width: 300,
                height: 1000,
                child: _NotesSearchHarness(accountId: accountId),
              ),
            ),
          ),
        ),
      );
      await settleStorage(tester);
      await tester.tap(find.text('Recovery').first);
      await settleStorage(tester);
      ProviderScope.containerOf(
            tester.element(find.byType(_NotesSearchHarness)),
          )
          .read(searchSessionProvider.notifier)
          .open(category: SearchCategory.workspace);
      await settleStorage(tester);
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('shared-search-query')),
          matching: find.byType(TextField),
        ),
        'title:Deleted',
      );
      await tester.pump(const Duration(milliseconds: 200));
      await settleStorage(tester);
      expect(find.byTooltip('Source location'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settleStorage(tester);
      expect(find.byType(SearchSidebar), findsNothing);
      expect(find.byType(NotesRecoveryDialog), findsOneWidget);
      expect(
        tester
            .widget<NotesRecoveryDialog>(find.byType(NotesRecoveryDialog))
            .note
            .localId,
        deletedId,
      );
      expect(
        container
            .read(workspaceControllerProvider)
            .activeBuffer
            ?.remoteNote
            ?.localId,
        personalId,
      );
      expect(
        container
            .read(workspaceControllerProvider)
            .documentBuffers
            .any((b) => b.remoteNote?.localId == deletedId),
        false,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settleStorage(tester);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('remote editor tabs retain note titles through metadata rename', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final channelName in ['yaru_window', 'yaru_window/events']) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            MethodChannel(channelName),
            (call) async => call.method == 'state' ? <String, Object?>{} : null,
          );
    }
    final container = workspaceTestContainer(
      overrides: [
        nextcloudNotesRepositoryProvider.overrideWith(
          (ref) async => repository,
        ),
        localSettingsStoreProvider.overrideWithValue(_TabSettings()),
        linuxAccentPlatformProvider.overrideWithValue(false),
        localHistoryStoreProvider.overrideWithValue(MemoryLocalHistoryStore()),
        documentSessionStoreProvider.overrideWithValue(
          MemoryDocumentSessionStore(),
        ),
        documentRecoveryStoreProvider.overrideWithValue(
          MemoryDocumentRecoveryStore(),
        ),
      ],
    );
    addTearDown(container.dispose);
    final controller = container.read(workspaceControllerProvider.notifier);
    const personalId = '223e4567-e89b-42d3-a456-426614174000';
    const sharedId = '323e4567-e89b-42d3-a456-426614174000';
    await tester.runAsync(() async {
      expect(await controller.openNextcloudWorkspace(accountId), isTrue);
      expect(await controller.openNextcloudNote(personalId), isTrue);
      expect(await controller.openNextcloudNote(sharedId), isTrue);
    });
    container.read(appRouterProvider).go('/workspace');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const BusyMarkApp(),
      ),
    );
    await settleStorage(tester);
    final strip = find.byKey(const ValueKey('editor-tab-strip'));
    Finder tab(String title) =>
        find.descendant(of: strip, matching: find.text(title));
    expect(tab('Personal note'), findsOneWidget);
    expect(tab('Shared note'), findsOneWidget);
    final before = container
        .read(workspaceControllerProvider)
        .documentBuffers
        .firstWhere((buffer) => buffer.remoteNote?.localId == personalId);
    await tester.runAsync(
      () => controller.updateNextcloudNoteMetadata(
        personalId,
        title: 'Renamed personal note',
      ),
    );
    await settleStorage(tester);
    expect(tab('Personal note'), findsNothing);
    expect(tab('Renamed personal note'), findsOneWidget);
    expect(tab('Shared note'), findsOneWidget);
    final after = container
        .read(workspaceControllerProvider)
        .documentBuffers
        .firstWhere((buffer) => buffer.remoteNote?.localId == personalId);
    expect(after.identity, before.identity);
    expect(after.filePath, isNull);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final action in ['middle', 'other', 'all']) {
    testWidgets(
      'remote tab $action closing keeps notes and disables Copy path',
      (tester) async {
        final container = workspaceTestContainer(
          overrides: [
            nextcloudNotesRepositoryProvider.overrideWith(
              (ref) async => repository,
            ),
            localSettingsStoreProvider.overrideWithValue(_TabSettings()),
            linuxAccentPlatformProvider.overrideWithValue(false),
            localHistoryStoreProvider.overrideWithValue(
              MemoryLocalHistoryStore(),
            ),
            documentSessionStoreProvider.overrideWithValue(
              MemoryDocumentSessionStore(),
            ),
            documentRecoveryStoreProvider.overrideWithValue(
              MemoryDocumentRecoveryStore(),
            ),
          ],
        );
        addTearDown(container.dispose);
        final controller = container.read(workspaceControllerProvider.notifier);
        const personalId = '223e4567-e89b-42d3-a456-426614174000';
        const sharedId = '323e4567-e89b-42d3-a456-426614174000';
        await tester.runAsync(() async {
          await controller.openNextcloudWorkspace(accountId);
          await controller.openNextcloudNote(personalId);
          await controller.openNextcloudNote(sharedId);
        });
        container.read(appRouterProvider).go('/workspace');
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const BusyMarkApp(),
          ),
        );
        await settleStorage(tester);
        final target = container
            .read(workspaceControllerProvider)
            .documentBuffers
            .singleWhere((buffer) => buffer.remoteNote?.localId == personalId);
        final activeId = container
            .read(workspaceControllerProvider)
            .activeBufferId;
        Finder label() => find
            .descendant(
              of: find.byKey(ValueKey('file:${target.id}')),
              matching: find.byType(Text),
            )
            .first;
        Map? menu;
        var choice = 4; // Disabled Copy path must not dispatch or write.
        var clipboardWrites = 0;
        const channel = MethodChannel('busymark/native_menus');
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          (call) async {
            if (call.method == 'show') {
              menu = call.arguments as Map;
              return choice;
            }
            return true;
          },
        );
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'Clipboard.setData') clipboardWrites++;
            return null;
          },
        );
        addTearDown(() {
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            channel,
            null,
          );
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          );
        });
        await tester.tap(label(), buttons: kSecondaryButton);
        await settleStorage(tester);
        final entries = menu!['entries'] as List;
        expect((entries[4] as Map)['enabled'], isFalse);
        expect(clipboardWrites, 0);
        expect(
          container.read(workspaceControllerProvider).activeBufferId,
          activeId,
        );
        if (action == 'middle') {
          await tester.tap(label(), buttons: kTertiaryButton);
        } else {
          choice = action == 'other' ? 1 : 2;
          await tester.tap(label(), buttons: kSecondaryButton);
        }
        for (var i = 0; i < 100; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump(const Duration(milliseconds: 10));
          if (container
                  .read(workspaceControllerProvider)
                  .documentBuffers
                  .length ==
              (action == 'all' ? 0 : 1)) {
            break;
          }
        }
        await settleStorage(tester);
        final state = container.read(workspaceControllerProvider);
        expect(state.documentBuffers, hasLength(action == 'all' ? 0 : 1));
        if (action == 'other') expect(state.activeBufferId, target.id);
        if (action == 'middle') {
          expect(state.documentBuffers.single.remoteNote?.localId, sharedId);
        }
        expect(state.workspace!.kind, WorkspaceKind.nextcloudNotes);
        expect((repository as _CachedNotesRepository).deleteCalls, 0);
        expect(repository.noteById(personalId)?.content, 'private search text');
        expect(repository.noteById(sharedId)?.content, 'shared material');
        expect(clipboardWrites, 0);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets(
    'cached note list searches content and excludes clean deletion tombstones',
    (tester) async {
      await pump(tester);
      expect(find.text('Personal note'), findsOneWidget);
      expect(find.text('Shared note'), findsOneWidget);
      expect(find.text('Deleted note'), findsNothing);
      ProviderScope.containerOf(
            tester.element(find.byType(_NotesSearchHarness)),
          )
          .read(searchSessionProvider.notifier)
          .open(category: SearchCategory.workspace);
      await settleStorage(tester);
      final dialog = find.byType(SearchSidebar);
      final field = find.descendant(
        of: find.byKey(const ValueKey('shared-search-query')),
        matching: find.byType(TextField),
      );
      await tester.enterText(field, 'private search');
      await tester.pump(const Duration(milliseconds: 200));
      for (var i = 0; i < 30; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      expect(
        find.descendant(
          of: dialog,
          matching: find.textContaining('Personal note'),
        ),
        findsNWidgets(2),
      );
      expect(
        find.descendant(
          of: dialog,
          matching: find.textContaining('Shared note'),
        ),
        findsNothing,
      );
      final results = ProviderScope.containerOf(
        tester.element(dialog),
      ).read(searchSessionProvider).results.cast<NoteSearchResult>();
      expect(results, hasLength(2));
      expect(
        results.every(
          (r) =>
              r.accountId == accountId &&
              r.hit.localId == '223e4567-e89b-42d3-a456-426614174000',
        ),
        isTrue,
      );
      expect(results.map((r) => (r.hit.start, r.hit.end)), [(0, 7), (8, 14)]);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'pointer and keyboard multiselection preserves reviewed context targets after resorting',
    (tester) async {
      final menu = NativeMenuProbe(tester);
      late NextcloudNote alpha, beta, gamma;
      await tester.runAsync(() async {
        final account = repository.accountById(accountId)!;
        await repository.removeAccount(accountId);
        await repository.upsertAccount(account);
        alpha = await repository.create(accountId, title: 'Alpha');
        beta = await repository.create(accountId, title: 'Beta');
        gamma = await repository.create(accountId, title: 'Gamma');
      });
      await pump(tester);
      final sort = tester.widget<BusyMarkPopupSelector<NotesSort>>(
        find.byType(BusyMarkPopupSelector<NotesSort>),
      );
      sort.onSelected(NotesSort.titleAscending);
      await tester.pumpAndSettle();
      Finder row(NextcloudNote note) =>
          find.byKey(ValueKey('nextcloud-note-${note.localId}'));
      bool selected(NextcloudNote note) =>
          tester.widget<BusyMarkSidebarRecordRow>(row(note)).selected;
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.tap(row(alpha));
      await tester.tap(row(gamma));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(selected(alpha), true);
      expect(selected(beta), false);
      expect(selected(gamma), true);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.tap(row(beta));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
      expect(selected(alpha), false);
      expect(selected(beta), true);
      expect(selected(gamma), true);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect([alpha, beta, gamma].every(selected), true);
      sort.onSelected(NotesSort.titleDescending);
      await tester.pumpAndSettle();
      expect([alpha, beta, gamma].every(selected), true);
      await tester.tap(row(beta), buttons: kSecondaryButton);
      await settleStorage(tester);
      expect(find.byTooltip('Selected notes (3)'), findsOneWidget);
      // The menu has captured the reviewed identities and metadata. A durable
      // update can reorder the list while the menu is open without retargeting.
      await tester.runAsync(
        () => repository.patchMetadata(
          repository.metadataSnapshot(beta.localId),
          title: 'Zeta',
        ),
      );
      await settleStorage(tester);
      await menu.activate('Move to category');
      await settleStorage(tester);
      final review = find.byType(BusyMarkDialogShell);
      expect(review, findsOneWidget);
      for (final title in ['Alpha', 'Beta', 'Gamma']) {
        expect(
          find.descendant(of: review, matching: find.text(title)),
          findsOneWidget,
        );
      }
      expect(
        find.descendant(of: review, matching: find.text('Zeta')),
        findsNothing,
      );
      await tester.tap(
        find.descendant(of: review, matching: find.text('Cancel')),
      );
      await settleStorage(tester);
      expect(repository.noteById(beta.localId)!.title, 'Zeta');
      await tester.tap(find.text('Favorites').first);
      await settleStorage(tester);
      expect(find.text('Selected notes (3)'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'context keyboard sessions capture their own note, including the first opening',
    (tester) async {
      final menu = NativeMenuProbe(tester);
      late NextcloudNote alpha, beta;
      await tester.runAsync(() async {
        final account = repository.accountById(accountId)!;
        await repository.removeAccount(accountId);
        await repository.upsertAccount(account);
        alpha = await repository.create(accountId, title: 'Alpha');
        beta = await repository.create(accountId, title: 'Beta');
      });
      await pump(tester);
      Finder row(NextcloudNote note) =>
          find.byKey(ValueKey('nextcloud-note-${note.localId}'));
      Finder surface(NextcloudNote note) => find.descendant(
        of: find.byKey(ValueKey('nextcloud-note-${note.localId}')),
        matching: find.byType(BusyMarkSidebarRowSurface),
      );
      Future<void> keyboardOpen(NextcloudNote note) async {
        final focus = tester
            .widget<BusyMarkSidebarRowSurface>(surface(note))
            .focusNode!;
        for (var i = 0; i < 40 && !focus.hasPrimaryFocus; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }
        expect(focus.hasPrimaryFocus, isTrue);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.f10);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.pumpAndSettle();
      }

      await keyboardOpen(beta);
      await menu.activate('Favorites');
      await settleStorage(
        tester,
        until: () => repository.noteById(beta.localId)?.favorite == true,
      );
      expect(repository.noteById(beta.localId)!.favorite, isTrue);
      expect(repository.noteById(alpha.localId)!.favorite, isFalse);
      await tester.tap(row(alpha), buttons: kSecondaryMouseButton);
      await tester.pumpAndSettle();
      menu.close();
      await tester.pumpAndSettle();
      await keyboardOpen(beta);
      await menu.activate('Remove favorite');
      await settleStorage(
        tester,
        until: () => repository.noteById(beta.localId)?.favorite == false,
      );
      expect(repository.noteById(beta.localId)!.favorite, isFalse);
      expect(repository.noteById(alpha.localId)!.favorite, isFalse);
      await tester.tap(row(alpha), buttons: kSecondaryMouseButton);
      await tester.pumpAndSettle();
      menu.close();
      await tester.pumpAndSettle();
      await keyboardOpen(beta);
      await menu.activate('Note Properties');
      await settleStorage(tester);
      final field = find.descendant(
        of: find.byType(BusyMarkGroupedTextEntry).first,
        matching: find.byType(TextField),
      );
      expect(tester.widget<TextField>(field).controller!.text, 'Beta');
      await tester.enterText(field, 'Only Beta renamed');
      await tester.tap(find.widgetWithText(BusyMarkDialogButton, 'Save'));
      await settleStorage(tester);
      expect(repository.noteById(beta.localId)!.title, 'Only Beta renamed');
      expect(repository.noteById(alpha.localId)!.title, 'Alpha');
      await tester.pumpWidget(const SizedBox.shrink());
      await settleStorage(tester);
      await closeFixture(tester);
    },
  );

  for (final becomesReadOnly in [false, true]) {
    testWidgets(
      'retained conflict requires review of changed remote before retry and preserves merge: readonly=$becomesReadOnly',
      (tester) async {
        const id = '723e4567-e89b-42d3-a456-426614174000';
        final fixture = repository as _CachedNotesRepository;
        fixture.serverNotes[8] = fixture.noteById(id)!.remote!;
        await tester.pumpWidget(
          workspaceTestScope(
            overrides: [
              nextcloudNotesRepositoryProvider.overrideWith(
                (_) async => repository,
              ),
              localHistoryStoreProvider.overrideWithValue(
                MemoryLocalHistoryStore(),
              ),
              documentSessionStoreProvider.overrideWithValue(
                MemoryDocumentSessionStore(),
              ),
              documentRecoveryStoreProvider.overrideWithValue(
                MemoryDocumentRecoveryStore(),
              ),
            ],
            child: MaterialApp(
              localizationsDelegates: busyMarkLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(
                body: NextcloudNoteStatus(localId: id, unsaved: false),
              ),
            ),
          ),
        );
        await settleStorage(tester);
        await tester.tap(find.text('Compare'));
        await settleStorage(tester);
        final field = find.descendant(
          of: find.byWidgetPredicate(
            (w) => w is BusyMarkGroupedTextEntry && w.label == 'Merge',
          ),
          matching: find.byType(TextField),
        );
        await tester.enterText(field, 'Distinctive manual merge against A');
        fixture.serverNotes[8] = NoteState(
          id: 8,
          etag: 'B',
          content: 'Unreviewed remote version B',
          title: 'Server B title',
          category: '',
          favorite: false,
          readonly: becomesReadOnly,
          modified: 2,
        );
        final submit = find.widgetWithText(BusyMarkDialogButton, 'Merge');
        await tester.runAsync(() => tester.tap(submit));
        await settleStorage(tester);
        expect(fixture.noteById(id)!.syncState, NoteSyncState.conflict);
        expect(fixture.noteById(id)!.remote!.etag, 'B');
        expect(
          tester.widget<TextField>(field).controller!.text,
          'Distinctive manual merge against A',
        );
        if (becomesReadOnly) {
          expect(submit, findsNothing);
        } else {
          expect(tester.widget<BusyMarkDialogButton>(submit).onPressed, isNull);
        }
        expect(
          find.textContaining('Your merge draft is retained'),
          findsOneWidget,
        );
        expect(
          find.textContaining(
            'Unreviewed remote version B',
            findRichText: true,
          ),
          findsWidgets,
        );
        await tester.ensureVisible(
          find.text('I have reviewed the current server version'),
        );
        await tester.tap(
          find.text('I have reviewed the current server version'),
        );
        await tester.pumpAndSettle();
        if (becomesReadOnly) {
          expect(tester.widget<TextField>(field).readOnly, isTrue);
          expect(tester.widget<TextField>(field).enabled, isTrue);
          expect(
            find.widgetWithText(BusyMarkDialogButton, 'Merge'),
            findsNothing,
          );
          expect(
            find.widgetWithText(BusyMarkDialogButton, 'Keep Mine'),
            findsNothing,
          );
          String? copied;
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            (call) async {
              if (call.method == 'Clipboard.setData') {
                copied = (call.arguments as Map)['text'] as String;
              }
              return null;
            },
          );
          addTearDown(
            () => tester.binding.defaultBinaryMessenger
                .setMockMethodCallHandler(SystemChannels.platform, null),
          );
          await tester.ensureVisible(field);
          await tester.tap(field);
          await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
          await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
          await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
          await tester.pump();
          expect(copied, 'Distinctive manual merge against A');
          final retained = repository.noteById(id)!.content;
          final priorIds = repository.notes.map((n) => n.localId).toSet();
          await tester.tap(
            find.widgetWithText(
              BusyMarkDialogButton,
              'New note from retained text',
            ),
          );
          await settleStorage(tester);
          final recovered = repository.notes.singleWhere(
            (n) => !priorIds.contains(n.localId),
          );
          final reference = RegExp(
            r'busymark-attachment:[^)]+',
          ).firstMatch(recovered.content)!.group(0)!;
          expect(
            reference,
            startsWith('busymark-attachment:$accountId:${recovered.localId}:'),
          );
          expect(
            recovered.content,
            retained.replaceAll('busymark-attachment:uncertain', reference),
          );
          expect(recovered.content, isNot(copied));
          expect(repository.noteById(id)!.content, retained);
          expect(
            fixture.serverRequests.every((r) => r.method == 'GET'),
            isTrue,
          );
          expect(
            fixture.serverNotes[8]!.content,
            'Unreviewed remote version B',
          );
          await tester.pumpWidget(const SizedBox.shrink());
          await closeFixture(tester);
          return;
        }
        expect(tester.widget<BusyMarkDialogButton>(submit).onPressed, isNull);
        await tester.ensureVisible(
          find.byType(BusyMarkComboRow<NotesMergeChoice?>),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byType(BusyMarkComboRow<NotesMergeChoice?>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Take remote: Server B title'));
        await tester.pumpAndSettle();
        await tester.runAsync(() => tester.tap(submit));
        await settleStorage(tester);
        expect(find.byType(BusyMarkDialogShell), findsNothing);
        expect(
          repository.noteById(id)!.content,
          'Distinctive manual merge against A',
        );
        expect(repository.noteById(id)!.base!.etag, 'B');
        expect(repository.noteById(id)!.title, 'Server B title');
        await tester.pumpWidget(const SizedBox.shrink());
        await closeFixture(tester);
      },
    );
  }

  for (final adopting in [true, false]) {
    testWidgets(
      'manual conflict merge survives successful attachment ${adopting ? 'adoption' : 'retry'}',
      (tester) async {
        const id = '723e4567-e89b-42d3-a456-426614174000';
        await tester.pumpWidget(
          workspaceTestScope(
            overrides: [
              nextcloudNotesRepositoryProvider.overrideWith(
                (_) async => repository,
              ),
              localHistoryStoreProvider.overrideWithValue(
                MemoryLocalHistoryStore(),
              ),
              documentSessionStoreProvider.overrideWithValue(
                MemoryDocumentSessionStore(),
              ),
              documentRecoveryStoreProvider.overrideWithValue(
                MemoryDocumentRecoveryStore(),
              ),
            ],
            child: MaterialApp(
              localizationsDelegates: busyMarkLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(
                body: NextcloudNoteStatus(localId: id, unsaved: false),
              ),
            ),
          ),
        );
        await settleStorage(tester);
        await tester.tap(find.text('Compare'));
        await settleStorage(tester);
        final merge = find.descendant(
          of: find.byWidgetPredicate(
            (w) => w is BusyMarkGroupedTextEntry && w.label == 'Merge',
          ),
          matching: find.byType(TextField),
        );
        await tester.enterText(
          merge,
          'Manual merge remains after attachment action',
        );
        if (adopting) {
          final reference = find.descendant(
            of: find.byWidgetPredicate(
              (w) => w is BusyMarkGroupedTextEntry && w.label != 'Merge',
            ),
            matching: find.byType(TextField),
          );
          await tester.enterText(reference, '.attachments.8/uncertain.pdf');
          final button = find.descendant(
            of: find.widgetWithText(BusyMarkActionRow, 'uncertain.pdf'),
            matching: find.text('Take remote'),
          );
          await tester.ensureVisible(button);
          await tester.pumpAndSettle();
          expect(button.hitTestable(), findsOneWidget);
          await tester.runAsync(() => tester.tap(button));
        } else {
          await tester.tap(find.widgetWithText(BusyMarkActionRow, 'Retry'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 250));
          await tester.runAsync(
            () =>
                tester.tap(find.widgetWithText(BusyMarkDialogButton, 'Retry')),
          );
        }
        await settleStorage(tester);
        expect(find.byType(BusyMarkDialogShell), findsOneWidget);
        expect(
          tester.widget<TextField>(merge).controller!.text,
          'Manual merge remains after attachment action',
        );
        final attachments = await tester.runAsync(
          () => repository.attachments(id),
        );
        expect(attachments!.single.state, adopting ? 'uploaded' : 'pending');
        expect(
          find.widgetWithText(BusyMarkActionRow, 'uncertain.pdf'),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await closeFixture(tester);
      },
    );
  }

  testWidgets('single-note deletion explains a stale review without deleting', (
    tester,
  ) async {
    const id = '223e4567-e89b-42d3-a456-426614174000';
    final l10n = AppLocalizationsEn();
    final menu = NativeMenuProbe(tester);
    final container = await pumpWelcome(tester);
    await tester.runAsync(() async {
      expect(
        await container
            .read(workspaceControllerProvider.notifier)
            .openNextcloudWorkspace(accountId),
        isTrue,
      );
    });
    container.read(appRouterProvider).go('/workspace');
    await settleStorage(tester);
    final row = find.byKey(const ValueKey('nextcloud-note-$id'));
    await tester.tap(row, buttons: kSecondaryMouseButton);
    await tester.pump();
    await menu.choose(l10n.nextcloudDeleteNote);
    expect(
      find.widgetWithText(BusyMarkDialogShell, l10n.nextcloudDeleteNote),
      findsOneWidget,
    );

    await tester.runAsync(
      () => repository.save(id, content: 'Changed after review'),
    );
    await settleStorage(tester);
    await tester.tap(find.widgetWithText(BusyMarkDialogButton, l10n.delete));
    await settleStorage(tester);

    expect(find.text(l10n.notesBatchReviewChanged), findsOneWidget);
    expect(row, findsOneWidget);
    expect(repository.noteById(id)!.content, 'Changed after review');
    expect((repository as _CachedNotesRepository).deleteCalls, 0);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a selected Notes batch offers a reviewed deletion action', (
    tester,
  ) async {
    const ids = [
      '223e4567-e89b-42d3-a456-426614174000',
      '323e4567-e89b-42d3-a456-426614174000',
    ];
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [
          nextcloudNotesRepositoryProvider.overrideWith(
            (_) async => repository,
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => showNotesBatch(context, ref, ids),
                child: const Text('Review selected notes'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Review selected notes'));
    await settleStorage(tester);
    await tester.tap(find.byType(BusyMarkComboRow<String>));
    await tester.pumpAndSettle();
    final deleteOption = find.text('Delete');
    expect(deleteOption, findsOneWidget);
    await tester.tap(deleteOption);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(BusyMarkDialogButton, 'Delete'), findsOneWidget);
    expect(find.widgetWithText(BusyMarkDialogButton, 'Cancel'), findsOneWidget);
    await tester.tap(find.widgetWithText(BusyMarkDialogButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(repository.noteById(ids.first), isNotNull);
    expect(repository.noteById(ids.last), isNotNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('mixed batch keeps each skipped and conflicted reason visible', (
    tester,
  ) async {
    const ids = [
      '223e4567-e89b-42d3-a456-426614174000',
      '323e4567-e89b-42d3-a456-426614174000',
      'metadata-server',
    ];
    final reviewed = [for (final id in ids) repository.metadataSnapshot(id)];
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [
          nextcloudNotesRepositoryProvider.overrideWith(
            (_) async => repository,
          ),
          localHistoryStoreProvider.overrideWithValue(
            MemoryLocalHistoryStore(),
          ),
          documentSessionStoreProvider.overrideWithValue(
            MemoryDocumentSessionStore(),
          ),
          documentRecoveryStoreProvider.overrideWithValue(
            MemoryDocumentRecoveryStore(),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => showNotesBatch(
                  context,
                  ref,
                  ids,
                  initialAction: 'move',
                  reviewedTargets: reviewed,
                ),
                child: const Text('Review batch'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Review batch'));
    await settleStorage(tester);
    await tester.enterText(find.byType(TextField), 'Batch category');
    await tester.runAsync(
      () => repository.patchMetadata(
        repository.metadataSnapshot('metadata-server'),
        category: 'Concurrent category',
      ),
    );
    await tester.runAsync(
      () => tester.tap(find.widgetWithText(BusyMarkDialogButton, 'Save')),
    );
    await settleStorage(tester);
    expect(repository.noteById(ids[0])!.category, 'Batch category');
    expect(repository.noteById(ids[1])!.category, 'Projects/BusyMark');
    expect(repository.noteById(ids[2])!.metadataConflict, isNotNull);
    expect(find.textContaining('This note is read-only.'), findsOneWidget);
    expect(
      find.textContaining('This note changed after review.'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Saved locally · sync pending: 1'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'properties retain metadata across secondary actions and failed durable saves',
    (tester) async {
      await pump(tester);
      final row = find.byKey(
        const ValueKey('nextcloud-note-223e4567-e89b-42d3-a456-426614174000'),
      );
      await openNativeNoteProperties(tester, row);
      await settleStorage(tester);
      final title = find.descendant(
        of: find.byType(BusyMarkGroupedTextEntry).first,
        matching: find.byType(TextField),
      );
      await tester.enterText(title, 'Preserved metadata draft');
      const channel = MethodChannel('plugins.flutter.io/file_selector');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        (_) async => null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      for (final label in ['Add attachment…', 'Save local copy…']) {
        await tester.runAsync(
          () => tester.tap(find.widgetWithText(BusyMarkActionRow, label)),
        );
        await settleStorage(tester);
        expect(
          tester.widget<TextField>(title).controller!.text,
          'Preserved metadata draft',
        );
        expect(find.text('Note Properties'), findsOneWidget);
      }
      (repository as _CachedNotesRepository).failMetadata = true;
      await tester.runAsync(
        () => tester.tap(find.widgetWithText(BusyMarkDialogButton, 'Save')),
      );
      await settleStorage(tester);
      expect(find.textContaining('Your draft is retained'), findsOneWidget);
      expect(
        tester.widget<TextField>(title).controller!.text,
        'Preserved metadata draft',
      );
      expect(
        repository.noteById('223e4567-e89b-42d3-a456-426614174000')!.title,
        'Personal note',
      );
      (repository as _CachedNotesRepository).failMetadata = false;
      await tester.runAsync(
        () => tester.tap(find.widgetWithText(BusyMarkDialogButton, 'Save')),
      );
      await settleStorage(tester);
      expect(find.text('Note Properties'), findsNothing);
      expect(
        repository.noteById('223e4567-e89b-42d3-a456-426614174000')!.title,
        'Preserved metadata draft',
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'unsupported remote attachment deletion is disabled with an explanation',
    (tester) async {
      await tester.runAsync(
        () => repository.upsertAccount(
          repository.accountById(accountId)!.copyWith(appVersion: '6.0.1'),
        ),
      );
      await pump(tester);
      final row = find.byKey(
        const ValueKey('nextcloud-note-223e4567-e89b-42d3-a456-426614174000'),
      );
      await openNativeNoteProperties(tester, row);
      await settleStorage(tester);
      final attachment = find.widgetWithText(BusyMarkActionRow, 'report.pdf');
      expect(
        find.text('This server does not support deleting remote attachments.'),
        findsOneWidget,
      );
      final button = tester.widget<BusyMarkCompactIconButton>(
        find.descendant(
          of: attachment,
          matching: find.byType(BusyMarkCompactIconButton),
        ),
      );
      expect(button.onPressed, isNull);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'favorites and ancestor category filtering operate on cached notes',
    (tester) async {
      await pump(tester);
      await tester.tap(find.text('Favorites').first);
      await settleStorage(tester);
      expect(find.text('Shared note'), findsNothing);
      expect(find.text('Personal note'), findsOneWidget);
      await tester.tap(find.text('All notes').first);
      await settleStorage(tester);
      await tester.ensureVisible(find.text('Projects').last);
      await settleStorage(tester);
      await tester.tap(find.text('Projects').last);
      await settleStorage(tester);
      expect(find.text('Shared note'), findsOneWidget);
      expect(find.text('Personal note'), findsNothing);
    },
  );

  testWidgets('moving the last selected category note clears its filter', (
    tester,
  ) async {
    await pump(tester);
    await tester.ensureVisible(find.text('Personal').last);
    await tester.tap(find.text('Personal').last);
    await settleStorage(tester);
    expect(find.text('Shared note'), findsNothing);
    await tester.runAsync(
      () => repository.save(
        '223e4567-e89b-42d3-a456-426614174000',
        content: 'private search text',
        category: '',
      ),
    );
    await settleStorage(tester);
    expect(find.text('Personal note'), findsOneWidget);
    expect(find.text('Shared note'), findsOneWidget);
    expect(
      tester
          .widget<BusyMarkSidebarTreeRow>(
            find.ancestor(
              of: find.text('All notes'),
              matching: find.byType(BusyMarkSidebarTreeRow),
            ),
          )
          .selected,
      isTrue,
    );
  });

  testWidgets(
    'the final category can disappear without hiding uncategorized notes',
    (tester) async {
      late NextcloudNote categorized;
      await tester.runAsync(() async {
        final account = repository.accountById(accountId)!;
        await repository.removeAccount(accountId);
        await repository.upsertAccount(account);
        categorized = await repository.create(
          accountId,
          title: 'Move me',
          category: 'Last',
        );
        await repository.create(accountId, title: 'Uncategorized draft');
      });
      await pump(tester);
      await tester.ensureVisible(find.text('Last').last);
      await tester.tap(find.text('Last').last);
      await settleStorage(tester);
      expect(find.text('Uncategorized draft'), findsNothing);
      await tester.runAsync(
        () => repository.save(categorized.localId, content: '', category: ''),
      );
      await settleStorage(tester);
      expect(find.text('Last'), findsNothing);
      expect(find.text('Move me'), findsOneWidget);
      expect(find.text('Uncategorized draft'), findsOneWidget);
    },
  );

  testWidgets(
    'uncertain attachment controls remain available with fetched remote state',
    (tester) async {
      await tester.pumpWidget(
        workspaceTestScope(
          overrides: [
            nextcloudNotesRepositoryProvider.overrideWith(
              (ref) async => repository,
            ),
          ],
          child: MaterialApp(
            localizationsDelegates: busyMarkLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: NextcloudNoteStatus(
                localId: '723e4567-e89b-42d3-a456-426614174000',
                unsaved: false,
              ),
            ),
          ),
        ),
      );
      await settleStorage(tester);
      await tester.tap(find.text('Compare'));
      await settleStorage(tester);
      await tester.runAsync(
        () async => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await settleStorage(tester);
      expect(find.text('uncertain.pdf'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Attachment reference on server'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await settleStorage(tester);
    },
  );

  testWidgets(
    'read-only metadata stays read-only while favorite is writable and export is explicit',
    (tester) async {
      await pump(tester);
      await openNativeNoteProperties(
        tester,
        find.byKey(
          const ValueKey('nextcloud-note-323e4567-e89b-42d3-a456-426614174000'),
        ),
      );
      await settleStorage(tester);
      final fields = tester
          .widgetList<TextField>(
            find.descendant(
              of: find.byType(Dialog),
              matching: find.byType(TextField),
            ),
          )
          .toList();
      expect(fields.where((field) => field.readOnly), hasLength(2));
      expect(find.text('Save local copy…'), findsOneWidget);
      expect(find.text('Copy Path'), findsNothing);
      expect(find.text('Open in Files'), findsNothing);
      final favorite = find.byType(BusyMarkSwitchRow).last;
      expect(tester.widget<BusyMarkSwitchRow>(favorite).enabled, isTrue);
    },
  );

  testWidgets(
    'attachment deletion warns about links and cancellation retains the file',
    (tester) async {
      const localId = '223e4567-e89b-42d3-a456-426614174000';
      await tester.runAsync(() async {
        // This case needs a server note that owns the already uploaded file.
        // Other cases use this note as a local draft.
        final note = repository.noteById(localId)!;
        final path = repository.store.path;
        await repository.store.saveNote(
          note.copyWith(
            serverId: 1,
            content: '${note.content}\n[Report](.attachments.1/report.pdf)',
          ),
        );
        await repository.dispose();
        repository = _CachedNotesRepository(
          store: await NotesStore.open(path: path),
        );
        await repository.initialize();
      });
      await pump(tester);
      await openNativeNoteProperties(
        tester,
        find.byKey(const ValueKey('nextcloud-note-$localId')),
      );
      await settleStorage(tester);
      for (
        var attempt = 0;
        attempt < 20 && find.text('report.pdf').evaluate().isEmpty;
        attempt++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await settleStorage(tester);
      }
      expect(find.text('Add attachment…'), findsOneWidget);
      expect(find.text('report.pdf'), findsOneWidget);
      await tester.ensureVisible(find.byTooltip('Delete'));
      await settleStorage(tester);
      await tester.tap(find.byTooltip('Delete'));
      await settleStorage(tester);
      expect(
        find.text(
          'Deleting this attachment makes its links in the note unavailable. Retained bytes can be recovered through local history.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel').last);
      await settleStorage(tester);
      expect(find.text('report.pdf'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'remote deletion offers explicit discard with a second confirmation',
    (tester) async {
      const note = NextcloudNote(
        localId: '523e4567-e89b-42d3-a456-426614174000',
        accountId: accountId,
        serverId: 5,
        title: 'Recoverable edit',
        content: 'durable local work',
        revision: 2,
        ackRevision: 1,
        syncState: NoteSyncState.deletedRemotely,
      );
      await tester.pumpWidget(
        workspaceTestScope(
          overrides: [
            nextcloudNotesRepositoryProvider.overrideWith(
              (ref) async => repository,
            ),
          ],
          child: MaterialApp(
            localizationsDelegates: busyMarkLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Consumer(
              builder: (context, ref, child) => Scaffold(
                body: TextButton(
                  onPressed: () => showNextcloudConflict(context, ref, note),
                  child: const Text('Resolve'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Resolve'));
      await settleStorage(tester);
      expect(find.text('New note from retained text'), findsOneWidget);
      await tester.tap(find.text('Discard'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Discard'), findsNWidgets(3));
      expect(find.text('Recoverable edit'), findsOneWidget);
      await tester.tap(find.text('Cancel').last);
      await settleStorage(tester);
      expect(find.text('Resolve'), findsOneWidget);
      expect(find.text('Discard'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await settleStorage(tester);
      expect(find.text('Discard'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('merge requires explicit choices for divergent scalar metadata', (
    tester,
  ) async {
    const id = '723e4567-e89b-42d3-a456-426614174000';
    await tester.runAsync(
      () => repository.save(
        id,
        content: repository.noteById(id)!.content,
        title: 'Local title',
        category: 'Local category',
        favorite: true,
      ),
    );
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [
          nextcloudNotesRepositoryProvider.overrideWith(
            (ref) async => repository,
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: NextcloudNoteStatus(localId: id, unsaved: false),
          ),
        ),
      ),
    );
    await settleStorage(tester);
    await tester.tap(find.text('Compare'));
    await settleStorage(tester);
    final button = find.byWidgetPredicate(
      (w) => w is BusyMarkDialogButton && w.label == 'Merge',
    );
    expect(tester.widget<BusyMarkDialogButton>(button).onPressed, isNull);
    final dropdowns = find.byType(BusyMarkComboRow<NotesMergeChoice?>);
    expect(dropdowns, findsNWidgets(3));
    for (var i = 0; i < 3; i++) {
      final dropdown = tester.widget<BusyMarkComboRow<NotesMergeChoice?>>(
        dropdowns.at(i),
      );
      // Exercise the actual dialog state callback and verify Apply enablement.
      dropdown.onSelected(NotesMergeChoice.remote);
      await settleStorage(tester);
    }
    expect(tester.widget<BusyMarkDialogButton>(button).onPressed, isNotNull);
    await tester.tap(find.text('Cancel'));
    await settleStorage(tester);
    expect(repository.noteById(id)!.title, 'Local title');
    expect(tester.takeException(), isNull);
  });

  for (final draft in [false, true]) {
    for (final choice in [
      'Use previous edit',
      'Keep Mine',
      'Merge',
      'New note from retained text',
    ]) {
      testWidgets(
        'local metadata review applies the displayed choice: draft=$draft $choice',
        (tester) async {
          for (final channelName in ['yaru_window', 'yaru_window/events']) {
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
                .setMockMethodCallHandler(
                  MethodChannel(channelName),
                  (call) async =>
                      call.method == 'state' ? <String, Object?>{} : null,
                );
            addTearDown(
              () => TestDefaultBinaryMessengerBinding
                  .instance
                  .defaultBinaryMessenger
                  .setMockMethodCallHandler(MethodChannel(channelName), null),
            );
          }
          final id = draft
              ? '223e4567-e89b-42d3-a456-426614174000'
              : 'metadata-server';
          await tester.runAsync(() async {
            final snapshot = repository.metadataSnapshot(id);
            await repository.patchMetadata(snapshot, title: 'B');
            await repository.patchMetadata(snapshot, title: 'C');
          });
          tester.view.physicalSize = const Size(1200, 1000);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          await tester.pumpWidget(
            workspaceTestScope(
              overrides: [
                nextcloudNotesRepositoryProvider.overrideWith(
                  (ref) async => repository,
                ),
                localSettingsStoreProvider.overrideWithValue(_TabSettings()),
                linuxAccentPlatformProvider.overrideWithValue(false),
                localHistoryStoreProvider.overrideWithValue(
                  MemoryLocalHistoryStore(),
                ),
                documentSessionStoreProvider.overrideWithValue(
                  MemoryDocumentSessionStore(),
                ),
                documentRecoveryStoreProvider.overrideWithValue(
                  MemoryDocumentRecoveryStore(),
                ),
              ],
              child: MaterialApp(
                localizationsDelegates: busyMarkLocalizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: Scaffold(
                  body: NextcloudNoteStatus(localId: id, unsaved: false),
                ),
              ),
            ),
          );
          await settleStorage(tester);
          await tester.runAsync(() => tester.tap(find.text('Compare')));
          for (
            var i = 0;
            i < 100 && find.text('Use previous edit').evaluate().isEmpty;
            i++
          ) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 10)),
            );
            await tester.pump(const Duration(milliseconds: 50));
          }
          await settleStorage(tester);
          expect(find.text('Use previous edit'), findsOneWidget);
          expect(find.text('Take Remote'), findsNothing);
          await tester.tap(find.byType(BusyMarkComboRow<NotesMergeChoice?>));
          await settleStorage(tester);
          expect(find.text('Previous local edit: B'), findsOneWidget);
          expect(find.text('Keep Mine: C'), findsOneWidget);
          await tester.tap(find.text('Previous local edit: B'));
          await settleStorage(tester);
          await tester.runAsync(() async {
            await tester.tap(
              find.byWidgetPredicate(
                (w) => w is BusyMarkDialogButton && w.label == choice,
              ),
            );
          });
          final completion = Stopwatch()..start();
          bool finished() => choice == 'New note from retained text'
              ? repository.notes.any((n) => n.localId != id && n.title == 'C')
              : repository.noteById(id)!.metadataConflict == null;
          while (!finished() &&
              completion.elapsed < const Duration(seconds: 30)) {
            await tester.pump(const Duration(milliseconds: 50));
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 10)),
            );
          }
          await settleStorage(tester);
          expect(finished(), isTrue);
          final selected = choice == 'New note from retained text'
              ? repository.notes.singleWhere(
                  (n) => n.localId != id && n.title == 'C',
                )
              : repository.noteById(id)!;
          expect(
            selected.title,
            choice == 'Keep Mine' || choice == 'New note from retained text'
                ? 'C'
                : 'B',
          );
          expect(tester.takeException(), isNull);
          final container = ProviderScope.containerOf(
            tester.element(find.byType(NextcloudNoteStatus)),
          );
          await tester.runAsync(() async {
            container.dispose();
          });
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.runAsync(() => repository.dispose());
        },
      );
    }
  }

  for (final (syncState, pending, failure, dirty, label) in [
    (NoteSyncState.synced, false, null, false, 'Synced'),
    (NoteSyncState.synced, true, null, false, 'Saved locally · Sync pending'),
    (NoteSyncState.offline, true, null, false, 'Saved locally · Offline'),
    (
      NoteSyncState.pending,
      true,
      NotesFailureCode.server,
      false,
      'Saved locally · Sync failed',
    ),
    (NoteSyncState.conflict, true, null, false, 'Conflict'),
    (NoteSyncState.pending, true, null, true, 'Modified'),
  ]) {
    testWidgets('document save status represents Notes durability: $label', (
      tester,
    ) async {
      const id = 'metadata-server';
      final note = repository
          .noteById(id)!
          .copyWith(
            revision: 4,
            ackRevision: pending ? 3 : 4,
            syncState: syncState,
            failureCode: failure,
          );
      await tester.runAsync(() async {
        await repository.store.saveNote(note);
        await repository.dispose();
        repository = _CachedNotesRepository(
          store: await NotesStore.open(
            path: p.join(root.path, 'notes.sqlite3'),
          ),
        );
        await repository.initialize();
      });
      final buffer = DocumentBuffer.nextcloud(
        reference: NextcloudNoteReference(
          accountId: note.accountId,
          localId: id,
        ),
        title: note.title,
        content: note.content,
      );
      await tester.pumpWidget(
        workspaceTestScope(
          overrides: [
            nextcloudNotesRepositoryProvider.overrideWith(
              (ref) async => repository,
            ),
          ],
          child: MaterialApp(
            localizationsDelegates: busyMarkLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) => BusyMarkDocumentStatusBar(
                  format: buffer.format,
                  saveStatus: DocumentSaveStatus.forBuffer(
                    context,
                    ref,
                    dirty ? buffer.edited('Unstored edit') : buffer,
                    pendingProperties: false,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await settleStorage(
        tester,
        until: () => find.text(label).evaluate().isNotEmpty,
      );
      expect(find.text(label), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  for (final state in [NoteSyncState.pending, NoteSyncState.synced]) {
    testWidgets('persisted metadata review shows conflict rather than $state', (
      tester,
    ) async {
      const id = 'metadata-server';
      await tester.runAsync(() async {
        final snapshot = repository.metadataSnapshot(id);
        await repository.patchMetadata(snapshot, title: 'B');
        await repository.patchMetadata(snapshot, title: 'C');
        final note = repository.noteById(id)!;
        await repository.store.saveNote(note.copyWith(syncState: state));
        await repository.dispose();
        repository = _CachedNotesRepository(
          store: await NotesStore.open(
            path: p.join(root.path, 'notes.sqlite3'),
          ),
        );
        await repository.initialize();
      });
      await tester.pumpWidget(
        workspaceTestScope(
          overrides: [
            nextcloudNotesRepositoryProvider.overrideWith(
              (ref) async => repository,
            ),
          ],
          child: MaterialApp(
            localizationsDelegates: busyMarkLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: NextcloudNoteStatus(localId: id, unsaved: false),
            ),
          ),
        ),
      );
      await settleStorage(tester);
      expect(find.text('Conflicts'), findsOneWidget);
      expect(find.text('Compare'), findsOneWidget);
      expect(find.text('Synced'), findsNothing);
      expect(find.text('Saved locally'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('read-only favorite conflict offers a safe merge', (
    tester,
  ) async {
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [
          nextcloudNotesRepositoryProvider.overrideWith(
            (ref) async => repository,
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: NextcloudNoteStatus(
              localId: 'readonly-favorite-conflict',
              unsaved: false,
            ),
          ),
        ),
      ),
    );
    await settleStorage(tester);
    await tester.tap(find.text('Compare'));
    await settleStorage(tester);
    final merge = find.byWidgetPredicate(
      (widget) => widget is BusyMarkDialogButton && widget.label == 'Merge',
    );
    expect(merge, findsOneWidget);
    expect(tester.widget<BusyMarkDialogButton>(merge).onPressed, isNotNull);
    expect(find.text('Keep Mine'), findsNothing);
    await tester.tap(find.text('Cancel'));
    await settleStorage(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('uncertain creation lets the user select a candidate', (
    tester,
  ) async {
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [
          nextcloudNotesRepositoryProvider.overrideWith(
            (ref) async => repository,
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: NextcloudNoteStatus(
              localId: 'uncertain-create',
              unsaved: false,
            ),
          ),
        ),
      ),
    );
    await settleStorage(tester);
    await tester.tap(find.text('Compare'));
    await settleStorage(tester);
    final takeRemote = find.byWidgetPredicate(
      (widget) =>
          widget is BusyMarkDialogButton &&
          widget.label == 'Use this server note',
    );
    expect(takeRemote, findsNothing);
    final candidates = find.byType(BusyMarkComboRow<int?>);
    expect(candidates, findsOneWidget);
    tester.widget<BusyMarkComboRow<int?>>(candidates).onSelected(10);
    await settleStorage(tester);
    expect(takeRemote, findsOneWidget);
    expect(find.textContaining('Sanitized A'), findsWidgets);
    await tester.tap(find.text('Cancel'));
    await settleStorage(tester);
    expect(repository.noteById('uncertain-create')!.serverId, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'selecting and confirming candidate binds draft and retains newer edits',
    (tester) async {
      for (final channelName in ['yaru_window', 'yaru_window/events']) {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              MethodChannel(channelName),
              (call) async =>
                  call.method == 'state' ? <String, Object?>{} : null,
            );
      }
      await tester.runAsync(
        () => repository.save(
          'uncertain-create',
          content: 'newer editor content',
        ),
      );
      await tester.pumpWidget(
        workspaceTestScope(
          overrides: [
            nextcloudNotesRepositoryProvider.overrideWith(
              (ref) async => repository,
            ),
            localSettingsStoreProvider.overrideWithValue(_TabSettings()),
            localHistoryStoreProvider.overrideWithValue(
              MemoryLocalHistoryStore(),
            ),
            documentSessionStoreProvider.overrideWithValue(
              MemoryDocumentSessionStore(),
            ),
            documentRecoveryStoreProvider.overrideWithValue(
              MemoryDocumentRecoveryStore(),
            ),
          ],
          child: MaterialApp(
            localizationsDelegates: busyMarkLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: NextcloudNoteStatus(
                localId: 'uncertain-create',
                unsaved: false,
              ),
            ),
          ),
        ),
      );
      await settleStorage(tester);
      await tester.runAsync(() => tester.tap(find.text('Compare')));
      for (
        var i = 0;
        i < 100 && find.byType(BusyMarkComboRow<int?>).evaluate().isEmpty;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.tap(find.byType(BusyMarkComboRow<int?>));
      await settleStorage(tester);
      await tester.tap(find.text('Sanitized A (#10)').last);
      await settleStorage(tester);
      expect(find.textContaining('identity is unconfirmed'), findsOneWidget);
      expect(find.textContaining('#10'), findsWidgets);
      await tester.runAsync(
        () => tester.tap(find.text('Use this server note')),
      );
      final confirmationDeadline = Stopwatch()..start();
      while (repository.noteById('uncertain-create')!.serverId == null &&
          confirmationDeadline.elapsed < const Duration(seconds: 30)) {
        // Modal dismissal needs widget frames; SQLite needs real async time.
        await tester.pump(const Duration(milliseconds: 50));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
      }
      await tester.pump(const Duration(milliseconds: 250));
      final uiContainer = ProviderScope.containerOf(
        tester.element(find.byType(NextcloudNoteStatus)),
      );
      expect(
        repository.noteById('uncertain-create')!.serverId,
        10,
        reason:
            '${uiContainer.read(workspaceControllerProvider).message?.error}',
      );
      expect(
        repository.noteById('uncertain-create')!.content,
        'newer editor content',
      );
      expect(
        repository.noteById('uncertain-create')!.hasPendingChanges,
        isTrue,
      );
      expect(repository.noteById('creation-candidate-10'), isNull);
      expect(repository.noteById('creation-candidate-11'), isNotNull);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  for (final state in [NoteSyncState.forbidden, NoteSyncState.unavailable]) {
    testWidgets(
      '${state.name} pending changes offer recovery without overwrite',
      (tester) async {
        await tester.pumpWidget(
          workspaceTestScope(
            overrides: [
              nextcloudNotesRepositoryProvider.overrideWith(
                (ref) async => repository,
              ),
            ],
            child: MaterialApp(
              localizationsDelegates: busyMarkLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: NextcloudNoteStatus(
                  localId: 'blocked-${state.name}',
                  unsaved: false,
                ),
              ),
            ),
          ),
        );
        await settleStorage(tester);
        await tester.tap(find.text('Compare'));
        await settleStorage(tester);
        expect(find.text('New note from retained text'), findsOneWidget);
        expect(find.text('Merge'), findsNothing);
        expect(find.text('Keep Mine'), findsNothing);
        await tester.tap(find.text('Cancel'));
        await settleStorage(tester);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

class _ConnectingWelcomeAccount extends NextcloudConnectionController {
  _ConnectingWelcomeAccount(this.account);
  final NextcloudAccount account;
  bool connected = false;
  @override
  NextcloudConnectionState build() => const NextcloudConnectionState();
  @override
  Future<void> reload() async => state = NextcloudConnectionState(
    account: connected ? account : null,
    phase: connected
        ? NextcloudConnectionPhase.connected
        : NextcloudConnectionPhase.idle,
  );
  @override
  Future<bool> connect(String serverUrl) async {
    connected = true;
    await reload();
    return true;
  }
}

class _TabSettings implements LocalSettingsStore {
  @override
  Future<Map<String, Object?>> load() async => {'automaticSpelling': false};
  @override
  Future<void> save(Map<String, Object?> values) async {}
}

class _CachedNotesRepository extends NotesRepository {
  _CachedNotesRepository({
    required NotesStore store,
    Map<int, NoteState>? serverNotes,
  }) : this._(store: store, serverNotes: serverNotes ?? {}, serverRequests: []);
  _CachedNotesRepository._({
    required super.store,
    required this.serverNotes,
    required this.serverRequests,
  }) : super(
         clientForAccount: (account) async => NotesApiClient(
           client: MockClient((request) async {
             serverRequests.add(request);
             if (request.url.path.contains('/attachment/')) {
               return http.Response.bytes([1, 2, 3], 200);
             }
             if (request.url.path.endsWith('/settings')) {
               return http.Response(
                 jsonEncode({'notesPath': 'Notes', 'fileSuffix': '.md'}),
                 200,
               );
             }
             final id = int.parse(request.url.pathSegments.last);
             if (serverNotes[id] case final remote?) {
               return http.Response(jsonEncode(remote.toJson()), 200);
             }
             final candidate = (await store.notes()).firstWhere(
               (n) => n.serverId == id,
             );
             return http.Response(jsonEncode(candidate.base!.toJson()), 200);
           }),
           account: account,
           appPassword: 'fixture',
         ),
       );

  final Map<int, NoteState> serverNotes;
  final List<http.Request> serverRequests;

  bool failMetadata = false;
  @override
  Future<NextcloudNote> patchMetadata(
    NotesMetadataSnapshot snapshot, {
    String? title,
    String? category,
    bool? favorite,
  }) {
    if (failMetadata) {
      throw const FileSystemException('fixture storage failure');
    }
    return super.patchMetadata(
      snapshot,
      title: title,
      category: category,
      favorite: favorite,
    );
  }

  int deleteCalls = 0;
  @override
  Future<void> delete(
    String localId, {
    NextcloudNote? reviewed,
    int? expectedAccountGeneration,
    bool Function()? editorIsProtected,
  }) {
    deleteCalls++;
    return super.delete(
      localId,
      reviewed: reviewed,
      expectedAccountGeneration: expectedAccountGeneration,
      editorIsProtected: editorIsProtected,
    );
  }

  @override
  Future<void> synchronize(
    String accountId, {
    bool allowWrites = true,
    bool refreshCapabilities = false,
    bool onlyFreshWrites = false,
  }) async {}
}

class _NotesSearchHarness extends ConsumerWidget {
  const _NotesSearchHarness({required this.accountId});
  final String accountId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final search = ref.watch(searchSessionProvider);
    return Column(
      children: [
        if (search.active) const SearchHeaderField(),
        Expanded(
          child: IndexedStack(
            index: search.active ? 1 : 0,
            children: [
              NextcloudNotesSidebar(accountId: accountId),
              const SearchSidebar(),
            ],
          ),
        ),
      ],
    );
  }
}

class _RecentReopenSettings implements LocalSettingsStore {
  _RecentReopenSettings({required this.failSave, required this.value});
  final bool failSave;
  Map<String, Object?> value;
  @override
  Future<Map<String, Object?>> load() async => value;
  @override
  Future<void> save(Map<String, Object?> next) async {
    if (failSave) throw StateError('injected Recent persistence failure');
    value = next;
  }
}

class _RemovedConnection extends NextcloudConnectionController {
  @override
  NextcloudConnectionState build() => const NextcloudConnectionState(
    removedWithWarning: true,
    error: 'fixture remote revocation warning',
  );
}

class _NotesNativeWindow implements NativeWindowController {
  final listeners = <WindowListener>[];
  var closeCount = 0;
  @override
  Future<void> setPreventClose(bool value) async {}
  @override
  Future<bool> isFullScreen() async => false;
  @override
  Future<void> setFullScreen(bool value) async {}
  @override
  Future<void> close() async {
    closeCount++;
  }

  @override
  void addListener(WindowListener listener) => listeners.add(listener);
  @override
  void removeListener(WindowListener listener) => listeners.remove(listener);
}

class _WindowDraftSettings extends NotesSettingsController {
  @override
  NotesSettingsState build() => const NotesSettingsState(
    accountId: '123e4567-e89b-42d3-a456-426614174000',
    original: NotesSettings(notesPath: 'Notes', fileSuffix: '.md'),
    draft: NotesSettings(notesPath: 'Unsaved/Notes', fileSuffix: '.md'),
    phase: NotesSettingsPhase.ready,
  );
  @override
  Future<void> load(String id, {bool discard = false}) async {}
  void setSaving(bool saving) {
    state = NotesSettingsState(
      accountId: state.accountId,
      original: state.original,
      draft: state.draft,
      phase: saving ? NotesSettingsPhase.saving : NotesSettingsPhase.ready,
    );
  }
}

Future<void> openNativeNoteProperties(WidgetTester tester, Finder row) async {
  final menu = NativeMenuProbe(tester);
  try {
    expect(
      find.descendant(of: row, matching: find.byTooltip('Note actions')),
      findsNothing,
    );
    await tester.tap(row, buttons: kSecondaryMouseButton);
    await tester.pump();
    expect(menu.contains('Note Properties'), isTrue);
    await menu.choose('Note Properties', settle: false);
  } finally {
    menu.dispose();
  }
}
