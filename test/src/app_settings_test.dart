import 'package:busymark/src/workspace/remote_image_permissions.dart';
import 'package:busymark/src/document/workspace_model.dart';
import 'package:busymark/src/app/command_registry.dart';
import 'package:busymark/src/app/keymap_controller.dart';
import 'package:busymark/src/app/shortcut_binding.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:busymark/src/app/app_settings.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test('legacy and invalid sidebar values fall back independently', () {
    expect(
      AppSettings.fromJson({'previewVisible': false}).sidebarViews,
      isEmpty,
    );
    for (final invalid in [false, 9, [], null, 'files']) {
      expect(
        AppSettings.fromJson({'sidebarViews': invalid}).sidebarViews,
        isEmpty,
      );
    }
    final settings = AppSettings.fromJson({
      'sidebarViews': {
        'home': 'files',
        'standalone': 'removed',
        'markdownFolder': 'outline',
        'writerside': 123,
        'nextcloudNotes': 'notes',
        'obsolete': 'recent',
      },
      'sidebarVisible': false,
      'previewVisible': false,
      'documentViewMode': 'split',
    });
    expect(settings.sidebarViews, {
      SidebarContext.markdownFolder: SidebarView.outline,
      SidebarContext.nextcloudNotes: SidebarView.notes,
    });
    expect(settings.sidebarVisible, isFalse);
    expect(settings.documentViewMode, DocumentViewModePreference.split);
    expect(settings.previewVisible, isTrue);
  });

  group('concurrent settings writers', () {
    late String path;
    late JsonFileLocalSettingsStore store;

    setUp(() async {
      final root = await Directory.systemTemp.createTemp('busymark-settings-');
      addTearDown(() => root.delete(recursive: true));
      path = p.join(root.path, 'settings.json');
      store = JsonFileLocalSettingsStore(settingsFilePathOverride: path);
    });

    ProviderContainer window({
      Future<void> Function(File, File)? beforePublish,
    }) {
      final container = ProviderContainer(
        overrides: [
          localSettingsStoreProvider.overrideWithValue(
            JsonFileLocalSettingsStore(
              settingsFilePathOverride: path,
              beforePublish: beforePublish,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    AppSettingsController controller({
      Future<void> Function(File, File)? beforePublish,
    }) => window(
      beforePublish: beforePublish,
    ).read(appSettingsControllerProvider.notifier);

    Future<ProviderContainer> hydratedWindow() async {
      final container = window();
      await container
          .read(appSettingsControllerProvider.notifier)
          .waitUntilLoaded();
      return container;
    }

    test(
      'five sidebar choices survive restart and concurrent writes with reopening disabled',
      () async {
        final first = controller();
        final second = controller();
        await Future.wait([first.waitUntilLoaded(), second.waitUntilLoaded()]);
        const views = {
          SidebarContext.home: SidebarView.clipboard,
          SidebarContext.standalone: SidebarView.recent,
          SidebarContext.markdownFolder: SidebarView.outline,
          SidebarContext.writerside: SidebarView.toc,
          SidebarContext.nextcloudNotes: SidebarView.references,
        };
        await Future.wait([
          first.setReopenPreviousWorkspaceOnStartup(false),
          for (final (i, entry) in views.entries.indexed)
            (i.isEven ? first : second).setSidebarView(entry.key, entry.value),
          second.setSidebarVisible(false),
          second.setDocumentViewMode(DocumentViewModePreference.split),
        ]);
        final restarted = await hydratedWindow();
        final settings = restarted.read(appSettingsControllerProvider);
        expect(settings.sidebarViews, views);
        expect(settings.sidebarVisible, isFalse);
        expect(settings.reopenPreviousWorkspaceOnStartup, isFalse);
        expect(settings.documentViewMode, DocumentViewModePreference.split);
        await restarted
            .read(appSettingsControllerProvider.notifier)
            .setSidebarVisible(true);
        final after = AppSettings.fromJson(await store.load());
        expect(after.sidebarViews, views);
        expect(after.sidebarVisible, isTrue);
      },
    );

    test(
      'explicit reselection checks the latest choices from other windows',
      () async {
        final first = controller();
        await first.waitUntilLoaded();
        await first.setSidebarView(SidebarContext.home, SidebarView.clipboard);
        await first.setDocumentViewMode(DocumentViewModePreference.split);
        final second = controller();
        await second.waitUntilLoaded();
        await second.setSidebarView(SidebarContext.home, SidebarView.recent);
        await second.setSidebarView(SidebarContext.writerside, SidebarView.toc);
        await second.setDocumentViewMode(DocumentViewModePreference.preview);
        await first.setSidebarView(SidebarContext.home, SidebarView.clipboard);
        await first.setDocumentViewMode(DocumentViewModePreference.split);
        final saved = AppSettings.fromJson(await store.load());
        expect(saved.documentViewMode, DocumentViewModePreference.split);
        expect(saved.sidebarViews, {
          SidebarContext.home: SidebarView.clipboard,
          SidebarContext.writerside: SidebarView.toc,
        });
      },
    );

    test(
      'failed sidebar selection stays pending and retries against the latest settings',
      () async {
        var blocked = true;
        final first = controller(
          beforePublish: (_, _) async {
            if (blocked) throw const FileSystemException('write failed');
          },
        );
        await first.waitUntilLoaded();
        await first.setSidebarView(SidebarContext.home, SidebarView.clipboard);
        expect(await first.flushPersistence(), SettingsSaveResult.failed);
        expect(await store.load(), isEmpty);
        final other = controller();
        await other.waitUntilLoaded();
        await other.setSidebarView(SidebarContext.writerside, SidebarView.toc);
        blocked = false;
        expect(await first.retryPersistence(), SettingsSaveResult.saved);
        expect(AppSettings.fromJson(await store.load()).sidebarViews, {
          SidebarContext.home: SidebarView.clipboard,
          SidebarContext.writerside: SidebarView.toc,
        });
      },
    );

    ShortcutOverrides shortcuts(ProviderContainer c) =>
        c.read(appSettingsControllerProvider).shortcutOverrides;

    const f8 = BusyMarkKeyBinding(LogicalKeyboardKey.f8);
    const f12 = BusyMarkKeyBinding(LogicalKeyboardKey.f12);
    Future<KeymapUpdateStatus> assign(
      ProviderContainer c,
      String id,
      BusyMarkKeyBinding? binding, {
      bool reset = false,
      Set<String> reassign = const {},
    }) async =>
        (await c
                .read(keymapControllerProvider.notifier)
                .update(
                  id,
                  binding,
                  expected: shortcuts(c),
                  reset: reset,
                  reassign: reassign,
                ))
            .status;

    test(
      'independent shortcut edits merge and reset touches only its command',
      () async {
        final a = await hydratedWindow(), b = await hydratedWindow();
        expect(await assign(a, 'file.save', f8), KeymapUpdateStatus.saved);
        expect(await assign(b, 'editor.bold', f12), KeymapUpdateStatus.saved);
        const both = {'file.save': f8, 'editor.bold': f12};
        expect(shortcuts(b), both);
        expect(shortcuts(await hydratedWindow()), both);
        expect(
          await assign(a, 'file.save', null, reset: true),
          KeymapUpdateStatus.saved,
        );
        expect(shortcuts(await hydratedWindow()), {'editor.bold': f12});
      },
    );

    test(
      'a new binding conflict requires review before reassignment',
      () async {
        final a = await hydratedWindow(), b = await hydratedWindow();
        expect(await assign(a, 'file.save', f8), KeymapUpdateStatus.saved);
        expect(await assign(b, 'editor.bold', f8), KeymapUpdateStatus.changed);
        expect(shortcuts(b), {'file.save': f8});
        expect(await assign(b, 'editor.bold', f8), KeymapUpdateStatus.conflict);
        expect(
          await assign(b, 'editor.bold', f8, reassign: {'file.save'}),
          KeymapUpdateStatus.saved,
        );
        expect(shortcuts(await hydratedWindow()), {
          'file.save': null,
          'editor.bold': f8,
        });
        expect(await assign(a, 'file.save', f12), KeymapUpdateStatus.changed);
        await a.read(appSettingsControllerProvider.notifier).setWordWrap(false);
        expect(shortcuts(await hydratedWindow()), {
          'file.save': null,
          'editor.bold': f8,
        });
      },
    );

    test(
      'stale reassignment and reset-all cannot erase a newer binding',
      () async {
        final a = await hydratedWindow();
        await assign(a, 'file.save', f8);
        final b = await hydratedWindow(), c = await hydratedWindow();
        await assign(a, 'file.save', f12);
        expect(
          await assign(b, 'editor.bold', f8, reassign: {'file.save'}),
          KeymapUpdateStatus.changed,
        );
        final keymap = c.read(keymapControllerProvider.notifier);
        expect(await keymap.resetAll(), isFalse);
        expect(c.read(keymapControllerProvider), KeymapUpdateStatus.changed);
        expect(shortcuts(c), {'file.save': f12});
        expect(shortcuts(await hydratedWindow()), {'file.save': f12});
        expect(await keymap.resetAll(), isTrue);
        expect(shortcuts(await hydratedWindow()), isEmpty);
      },
    );

    test(
      'a failed preference has a visible result and retry preserves other writers',
      () async {
        await store.save({'wordWrap': true});
        var fail = true;
        final a = window(
          beforePublish: (_, _) async {
            if (fail) throw const FileSystemException('disk full');
          },
        );
        final settings = a.read(appSettingsControllerProvider.notifier);
        await settings.waitUntilLoaded();
        await settings.setWordWrap(false);
        expect(await settings.flushPersistence(), SettingsSaveResult.failed);
        expect(
          a.read(settingsPersistenceOutcomeProvider),
          SettingsSaveResult.failed,
        );
        expect(a.read(appSettingsControllerProvider).wordWrap, isFalse);
        expect((await store.load())['wordWrap'], isTrue);
        expect(await settings.retryPersistence(), SettingsSaveResult.failed);
        final b = await hydratedWindow();
        await b
            .read(appSettingsControllerProvider.notifier)
            .setSidebarVisible(false);
        fail = false;
        expect(await settings.retryPersistence(), SettingsSaveResult.saved);
        expect(await settings.flushPersistence(), SettingsSaveResult.saved);
        expect(
          a.read(settingsPersistenceOutcomeProvider),
          SettingsSaveResult.saved,
        );
        final reopened = (await hydratedWindow()).read(
          appSettingsControllerProvider,
        );
        expect(reopened.wordWrap, isFalse);
        expect(reopened.sidebarVisible, isFalse);
      },
    );

    test(
      'retry rejects a newly conflicting shortcut and retains other preferences',
      () async {
        var fail = true;
        final a = window(
          beforePublish: (_, _) async {
            if (fail) throw const FileSystemException('disk full');
          },
        );
        final settings = a.read(appSettingsControllerProvider.notifier);
        await settings.waitUntilLoaded();
        expect(await assign(a, 'file.save', f8), KeymapUpdateStatus.failed);
        await settings.setWordWrap(false);
        expect(
          await assign(await hydratedWindow(), 'editor.bold', f8),
          KeymapUpdateStatus.saved,
        );
        // The conflict is discovered while word wrap still cannot be saved.
        expect(await settings.retryPersistence(), SettingsSaveResult.failed);
        fail = false;
        expect(
          await settings.retryPersistence(),
          SettingsSaveResult.shortcutsChanged,
        );
        expect(shortcuts(a), {'editor.bold': f8});
        final reopened = await hydratedWindow();
        expect(shortcuts(reopened), {'editor.bold': f8});
        expect(reopened.read(appSettingsControllerProvider).wordWrap, isFalse);
      },
    );

    test(
      'stale windows preserve independent preferences and recent entries',
      () async {
        await store.save({'themeModePreference': 'future-mode', 'extra': 42});
        final a = controller(), b = controller();
        await Future.wait([a.waitUntilLoaded(), b.waitUntilLoaded()]);
        await a.setWordWrap(false);
        await b.setSidebarVisible(false);
        await a.selectWritersideInstance('/first', 'one');
        await b.selectWritersideInstance('/second', 'two');
        await a.recordOpenedWorkspace(
          path: '/first.md',
          kind: 'singleMarkdown',
        );
        await b.recordOpenedWorkspace(
          path: '/second.md',
          kind: 'singleMarkdown',
        );

        final json = await store.load();
        expect(json['themeModePreference'], 'future-mode');
        expect(json['extra'], 42);
        final saved = AppSettings.fromJson(json);
        expect(saved.wordWrap, isFalse);
        expect(saved.sidebarVisible, isFalse);
        expect(saved.selectedWritersideInstanceIds, {
          '/first': 'one',
          '/second': 'two',
        });
        expect(saved.recentWorkspaces.map((r) => r.path), [
          '/second.md',
          '/first.md',
        ]);
        expect(saved.lastOpenedPath, '/second.md');
      },
    );

    test(
      'edits during hydration wait for an overlapping publication',
      () async {
        final staged = Completer<void>();
        final publish = Completer<void>();
        final a = controller(
          beforePublish: (_, _) async {
            staged.complete();
            await publish.future;
          },
        );
        await a.waitUntilLoaded();
        final first = a.setWordWrap(false);
        await staged.future;
        final b = controller();
        final second = b.recordOpenedWorkspace(
          path: '/during.md',
          kind: 'singleMarkdown',
        );
        await b.setSidebarVisible(false);
        publish.complete();
        await Future.wait([first, second, b.waitUntilLoaded()]);

        final saved = AppSettings.fromJson(await store.load());
        expect(saved.wordWrap, isFalse);
        expect(saved.sidebarVisible, isFalse);
        expect(saved.recentWorkspaces.single.path, '/during.md');
      },
    );

    test('failed settings are retried against the latest file', () async {
      var fail = true;
      final a = controller(
        beforePublish: (_, _) async {
          if (fail) throw StateError('interrupted');
        },
      );
      final b = controller();
      await Future.wait([a.waitUntilLoaded(), b.waitUntilLoaded()]);
      await expectLater(
        a.recordOpenedWorkspace(path: '/a.md', kind: 'singleMarkdown'),
        throwsStateError,
      );
      await b.setWordWrap(false);
      expect((await store.load())['recentWorkspaces'], isEmpty);
      fail = false;
      await a.setSidebarVisible(false);
      final saved = AppSettings.fromJson(await store.load());
      expect(saved.wordWrap, isFalse);
      expect(saved.sidebarVisible, isFalse);
      expect(saved.recentWorkspaces.single.path, '/a.md');
    });

    test(
      'invalid concurrent JSON is left intact and the failure reported',
      () async {
        final a = controller();
        await a.waitUntilLoaded();
        await File(path).writeAsString('{invalid');
        await expectLater(
          a.recordOpenedWorkspace(path: '/a.md', kind: 'singleMarkdown'),
          throwsFormatException,
        );
        expect(await File(path).readAsString(), '{invalid');
      },
    );

    test('a second Linux process waits for the publication lock', () async {
      if (!Platform.isLinux) return;
      final staged = Completer<void>();
      final publish = Completer<void>();
      final a = controller(
        beforePublish: (_, _) async {
          if (staged.isCompleted) return;
          staged.complete();
          await publish.future;
        },
      );
      await a.waitUntilLoaded();
      final first = a.setWordWrap(false);
      await staged.future;
      // An independent POSIX writer must see the lock through the rename.
      final child = await Process.start('python3', [
        '-c',
        r'''
import fcntl, json, os, sys
path = sys.argv[1]
with open(path + '.lock', 'a') as lock:
    try:
        fcntl.lockf(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        sys.exit('settings were unlocked during publication')
    except BlockingIOError:
        print('waiting', flush=True)
    fcntl.lockf(lock, fcntl.LOCK_EX)
    with open(path) as src:
        settings = json.load(src)
    settings['sidebarVisible'] = False
    with open(path + '.tmp', 'w') as dst:
        json.dump(settings, dst)
    os.replace(path + '.tmp', path)
''',
        path,
      ]);
      addTearDown(() => child.kill());
      try {
        expect(
          await child.stdout
              .transform(utf8.decoder)
              .transform(const LineSplitter())
              .first,
          'waiting',
        );
      } finally {
        publish.complete();
        await first;
      }
      expect(
        await child.exitCode,
        0,
        reason: await child.stderr.transform(utf8.decoder).join(),
      );
      await a.setEditorFontSize(19);
      final saved = AppSettings.fromJson(await store.load());
      expect(saved.wordWrap, isFalse);
      expect(saved.sidebarVisible, isFalse);
      expect(saved.editorFontSize, 19);
    });
  });

  for (final startupHandoff in [false, true]) {
    test('unreadable settings do not acknowledge shortcut saves '
        '(startup handoff: $startupHandoff)', () async {
      final root = await Directory.systemTemp.createTemp(
        'busymark-settings-read-failure-',
      );
      addTearDown(() => root.delete(recursive: true));
      final path = p.join(root.path, 'settings.json');
      final unreadable = await Directory(path).create();
      final store = _CountingJsonSettingsStore(path);
      final startup = startupHandoff
          ? await StartupAppSettings.load(store)
          : null;
      final container = ProviderContainer(
        overrides: [
          localSettingsStoreProvider.overrideWithValue(store),
          appSettingsControllerProvider.overrideWith(
            () => AppSettingsController(startupSettings: startup),
          ),
        ],
      );
      addTearDown(container.dispose);
      final settings = container.read(appSettingsControllerProvider.notifier);
      await settings.waitUntilLoaded();

      expect(await settings.saveShortcutOverrides({}), isFalse);
      expect(
        container.read(settingsPersistenceOutcomeProvider),
        SettingsSaveResult.failed,
      );
      expect(store.saves, 1);
      await expectLater(store.load(), throwsA(isA<FileSystemException>()));

      await unreadable.delete();
      expect(await settings.retryPersistence(), SettingsSaveResult.saved);
      expect(store.saves, 2);
      expect(
        container.read(settingsPersistenceOutcomeProvider),
        SettingsSaveResult.saved,
      );
      expect(
        await store.load(),
        container.read(appSettingsControllerProvider).toJson(),
      );
      expect(await settings.retryPersistence(), SettingsSaveResult.saved);
      expect(store.saves, 2);
    });
  }

  test(
    'shortcut failure, retry and dedup share the ordered settings writer',
    () async {
      const first = BusyMarkKeyBinding(LogicalKeyboardKey.f8);
      const second = BusyMarkKeyBinding(LogicalKeyboardKey.f9);
      final store = _ViewModeSettingsStore()
        ..saveGate = Completer<void>()
        ..failSave = true;
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final settings = container.read(appSettingsControllerProvider.notifier);
      await settings.waitUntilLoaded();
      final saving = settings.saveShortcutOverrides({
        'file.save': first,
        'search.find': second,
      });
      var reconciled = false;
      final reconciling = settings
          .setDocumentViewMode(DocumentViewModePreference.editor)
          .then((_) => reconciled = true);
      await Future<void>.delayed(Duration.zero);
      expect(reconciled, isFalse);
      expect(store.saves, hasLength(1));
      store.saveGate!.complete();
      expect(await saving, isFalse);
      await reconciling;
      expect(
        container.read(settingsPersistenceOutcomeProvider),
        SettingsSaveResult.failed,
      );
      expect(store.saves, hasLength(2));
      store.failSave = false;
      expect(await settings.retryPersistence(), SettingsSaveResult.saved);
      await settings.setDocumentViewMode(DocumentViewModePreference.editor);
      expect(
        await settings.saveShortcutOverrides({
          'search.find': second,
          'file.save': first,
        }),
        isTrue,
      );
      expect(
        store.saves,
        hasLength(3),
        reason: 'Map order and acknowledged view mode need no new publication',
      );
      expect(
        container.read(settingsPersistenceOutcomeProvider),
        SettingsSaveResult.saved,
      );
      expect(AppSettings.fromJson(store.value).shortcutOverrides, {
        'file.save': first,
        'search.find': second,
      });
    },
  );

  test(
    'shortcut dedup includes failed qualified Recent changes in its retry',
    () async {
      const binding = BusyMarkKeyBinding(LogicalKeyboardKey.f8);
      final store = _ViewModeSettingsStore();
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final settings = container.read(appSettingsControllerProvider.notifier);
      await settings.waitUntilLoaded();
      expect(
        await settings.saveShortcutOverrides({'file.save': binding}),
        isTrue,
      );
      store.failSave = true;
      final recent = RecentResource(
        path: '',
        kind: 'nextcloudNote',
        document: true,
        accountId: 'account-one',
        accountLabel: 'One',
        localId: 'shared-local-id',
        ownerRoot: '/owner',
        title: 'Qualified title',
        lastOpenedAt: DateTime.utc(2026, 10, 20),
      );
      await expectLater(settings.recordRecent(recent), throwsStateError);
      store.failSave = false;
      expect(
        await settings.saveShortcutOverrides({'file.save': binding}),
        isTrue,
      );
      final persisted = AppSettings.fromJson(store.value);
      expect(persisted.recentWorkspaces.single.toJson(), recent.toJson());
      expect(persisted.shortcutOverrides, {'file.save': binding});
      final publications = store.saves.length;
      expect(await settings.retryPersistence(), SettingsSaveResult.saved);
      expect(store.saves, hasLength(publications));
      await settings.recordRecent(
        RecentResource(
          path: '',
          kind: 'nextcloudNote',
          document: true,
          accountId: 'account-two',
          localId: 'shared-local-id',
          title: 'Other account',
          lastOpenedAt: DateTime.utc(2026, 10, 21),
        ),
      );
      await settings.setDocumentViewMode(DocumentViewModePreference.editor);
      expect(
        AppSettings.fromJson(
          store.value,
        ).recentWorkspaces.map((r) => r.identity),
        ['account-two:shared-local-id', 'account-one:shared-local-id'],
      );
    },
  );

  test(
    'shortcut save during hydration retains loaded and pending preferences',
    () async {
      final store = _ViewModeSettingsStore()
        ..loadGate = Completer<Map<String, Object?>>();
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final settings = container.read(appSettingsControllerProvider.notifier);
      final opening = settings.recordOpenedWorkspace(
        path: '/fixture/a.md',
        kind: 'singleMarkdown',
      );
      final saving = settings.saveShortcutOverrides({
        'file.save': const BusyMarkKeyBinding(LogicalKeyboardKey.f8),
      });
      store.loadGate!.complete(
        AppSettings.defaults()
            .copyWith(wordWrap: false, editorFontSize: 19)
            .toJson(),
      );
      await opening;
      expect(await saving, isTrue);
      final persisted = AppSettings.fromJson(store.value);
      expect(persisted.wordWrap, isFalse);
      expect(persisted.editorFontSize, 19);
      expect(persisted.recentWorkspaces.single.path, '/fixture/a.md');
      expect(persisted.shortcutOverrides.keys, ['file.save']);
    },
  );

  test(
    'disposal during hydration settles admitted Recent and shortcut callers',
    () async {
      final store = _ViewModeSettingsStore()
        ..loadGate = Completer<Map<String, Object?>>();
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      final settings = container.read(appSettingsControllerProvider.notifier);
      final opening = expectLater(
        settings.recordOpenedWorkspace(
          path: '/fixture/a.md',
          kind: 'singleMarkdown',
        ),
        throwsStateError,
      );
      final saving = settings.saveShortcutOverrides(const {});
      container.dispose();
      store.loadGate!.complete(AppSettings.defaults().toJson());
      await opening;
      expect(await saving, isFalse);
      expect(store.saves, isEmpty);
    },
  );

  testWidgets('saved local theme is present in the first constructed frame', (
    tester,
  ) async {
    final store = _ViewModeSettingsStore();
    store.value['themeModePreference'] = 'dark';
    final startup = await tester.runAsync(() => StartupAppSettings.load(store));
    final frames = <BusyMarkThemeModePreference>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localSettingsStoreProvider.overrideWithValue(store),
          appSettingsControllerProvider.overrideWith(
            () => AppSettingsController(startupSettings: startup),
          ),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            final settings = ref.watch(appSettingsControllerProvider);
            frames.add(settings.themeModePreference);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(frames, [BusyMarkThemeModePreference.dark]);
    expect(store.loads, 1);
    expect(store.saves, isEmpty);
  });

  test(
    'startup settings are one-use and bound to their acknowledged store',
    () async {
      final store = _ViewModeSettingsStore();
      store.value['themeModePreference'] = 'dark';
      final startup = await StartupAppSettings.load(store);
      final container = ProviderContainer(
        overrides: [
          localSettingsStoreProvider.overrideWithValue(store),
          appSettingsControllerProvider.overrideWith(
            () => AppSettingsController(startupSettings: startup),
          ),
        ],
      );
      addTearDown(container.dispose);
      expect(
        container.read(appSettingsControllerProvider).themeModePreference,
        BusyMarkThemeModePreference.dark,
      );
      final controller = container.read(appSettingsControllerProvider.notifier);
      await controller.setDocumentViewMode(DocumentViewModePreference.editor);
      expect(store.loads, 1);
      expect(store.saves, isEmpty);
      store.value['themeModePreference'] = 'light';
      container.invalidate(appSettingsControllerProvider);
      await container
          .read(appSettingsControllerProvider.notifier)
          .waitUntilLoaded();
      expect(
        container.read(appSettingsControllerProvider).themeModePreference,
        BusyMarkThemeModePreference.light,
      );
      expect(store.loads, 2);

      final original = _ViewModeSettingsStore();
      original.value['themeModePreference'] = 'dark';
      final other = _ViewModeSettingsStore();
      other.value['themeModePreference'] = 'light';
      final mismatched = await StartupAppSettings.load(original);
      final different = ProviderContainer(
        overrides: [
          localSettingsStoreProvider.overrideWithValue(other),
          appSettingsControllerProvider.overrideWith(
            () => AppSettingsController(startupSettings: mismatched),
          ),
        ],
      );
      addTearDown(different.dispose);
      await different
          .read(appSettingsControllerProvider.notifier)
          .waitUntilLoaded();
      expect(
        different.read(appSettingsControllerProvider).themeModePreference,
        BusyMarkThemeModePreference.light,
      );
      expect(other.loads, 1);
    },
  );

  test(
    'failed startup load cannot acknowledge default settings for reuse',
    () async {
      final store = _ViewModeSettingsStore()..failLoad = true;
      final startup = await StartupAppSettings.load(store);
      final container = ProviderContainer(
        overrides: [
          localSettingsStoreProvider.overrideWithValue(store),
          appSettingsControllerProvider.overrideWith(
            () => AppSettingsController(startupSettings: startup),
          ),
        ],
      );
      addTearDown(container.dispose);
      final controller = container.read(appSettingsControllerProvider.notifier);
      await controller.waitUntilLoaded();
      await controller.setDocumentViewMode(DocumentViewModePreference.editor);
      expect(store.loads, 1);
      expect(store.saves, hasLength(1));
    },
  );

  test(
    'view-mode reconciliation reuses acknowledged unchanged settings',
    () async {
      final store = _ViewModeSettingsStore();
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final controller = container.read(appSettingsControllerProvider.notifier);
      await controller.waitUntilLoaded();
      await controller.setDocumentViewMode(DocumentViewModePreference.editor);
      expect(store.saves, isEmpty);
      await controller.setDocumentViewMode(DocumentViewModePreference.source);
      expect(store.saves, hasLength(1));
      expect(store.value['documentViewMode'], 'source');
      expect(store.value['previewVisible'], isFalse);
      await controller.setDocumentViewMode(DocumentViewModePreference.source);
      expect(store.saves, hasLength(1));
    },
  );

  test('view-mode reconciliation waits for preceding durable writes', () async {
    final store = _ViewModeSettingsStore()..saveGate = Completer<void>();
    final container = ProviderContainer(
      overrides: [localSettingsStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    final controller = container.read(appSettingsControllerProvider.notifier);
    await controller.waitUntilLoaded();
    final changing = controller.setWordWrap(false);
    var completed = false;
    final reconciling = controller
        .setDocumentViewMode(DocumentViewModePreference.editor)
        .then((_) => completed = true);
    await Future<void>.delayed(Duration.zero);
    expect(completed, isFalse);
    expect(store.saves, hasLength(1));
    store.saveGate!.complete();
    await changing;
    await reconciling;
    expect(store.saves, hasLength(1));
    expect(store.value['wordWrap'], isFalse);
  });

  test(
    'view-mode reconciliation cannot reuse state before a queued mode change',
    () async {
      final store = _ViewModeSettingsStore()..saveGate = Completer<void>();
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final controller = container.read(appSettingsControllerProvider.notifier);
      await controller.waitUntilLoaded();
      final source = controller.setDocumentViewMode(
        DocumentViewModePreference.source,
      );
      final editor = controller.setDocumentViewMode(
        DocumentViewModePreference.editor,
      );
      await Future<void>.delayed(Duration.zero);
      store.saveGate!.complete();
      await source;
      await editor;
      expect(store.saves, hasLength(2));
      expect(store.value['documentViewMode'], 'editor');
    },
  );

  test('view-mode reconciliation retries a failed write', () async {
    final store = _ViewModeSettingsStore()..failSave = true;
    final container = ProviderContainer(
      overrides: [localSettingsStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    final controller = container.read(appSettingsControllerProvider.notifier);
    await controller.waitUntilLoaded();
    await controller.setDocumentViewMode(DocumentViewModePreference.source);
    expect(store.value['documentViewMode'], 'editor');
    store.failSave = false;
    await controller.setDocumentViewMode(DocumentViewModePreference.source);
    expect(store.saves, hasLength(2));
    expect(store.value['documentViewMode'], 'source');
  });

  test(
    'view-mode reconciliation does not acknowledge a failed settings load',
    () async {
      final store = _ViewModeSettingsStore()..failLoad = true;
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final controller = container.read(appSettingsControllerProvider.notifier);
      await controller.waitUntilLoaded();
      await controller.setDocumentViewMode(DocumentViewModePreference.editor);
      expect(store.saves, hasLength(1));
    },
  );

  test(
    'view-mode reconciliation preserves requests during hydration',
    () async {
      final store = _ViewModeSettingsStore()
        ..loadGate = Completer<Map<String, Object?>>();
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final controller = container.read(appSettingsControllerProvider.notifier);
      await controller.setDocumentViewMode(DocumentViewModePreference.editor);
      store.loadGate!.complete(
        AppSettings.defaults()
            .copyWith(documentViewMode: DocumentViewModePreference.source)
            .toJson(),
      );
      await controller.waitUntilLoaded();
      expect(store.saves, hasLength(1));
      expect(store.value['documentViewMode'], 'editor');
      expect(store.value['previewVisible'], isTrue);
    },
  );

  test(
    'recent workspace write failures propagate and leave the save queue usable',
    () async {
      final store = _FailingRecentSettingsStore();
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final controller = container.read(appSettingsControllerProvider.notifier);
      await expectLater(
        controller.recordOpenedWorkspace(
          path: '/fixture/first.md',
          kind: 'singleMarkdown',
        ),
        throwsStateError,
      );
      store.fail = false;
      await controller.recordOpenedWorkspace(
        path: '/fixture/second.md',
        kind: 'singleMarkdown',
      );
      expect(store.value['lastOpenedPath'], '/fixture/second.md');
      expect(
        container.read(appSettingsControllerProvider).recentWorkspaces,
        hasLength(2),
      );
    },
  );

  test(
    'new search defaults preserve saved assignments and resolve explicitly',
    () async {
      const y = BusyMarkKeyBinding(
        LogicalKeyboardKey.keyL,
        control: true,
        shift: true,
      );
      const h = BusyMarkKeyBinding(
        LogicalKeyboardKey.keyH,
        control: true,
        shift: true,
      );
      const k = BusyMarkKeyBinding(
        LogicalKeyboardKey.keyK,
        control: true,
        alt: true,
      );
      final store = _KeymapStore()
        ..value = AppSettings.defaults()
            .copyWith(
              shortcutOverrides: {
                'editor.bold': y,
                'editor.italic': h,
                'help.keyboardShortcuts': k,
              },
            )
            .toJson();
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      await container
          .read(appSettingsControllerProvider.notifier)
          .waitUntilLoaded();
      Map<String, BusyMarkKeyBinding?> current() =>
          container.read(appSettingsControllerProvider).shortcutOverrides;
      BusyMarkCommandRegistry effective() =>
          effectiveCommandRegistry(BusyMarkCommandCatalog.metadata, current());
      expect(effective()['editor.bold']!.shortcut!.label, 'Ctrl+Shift+L');
      expect(effective()['editor.italic']!.shortcut!.label, 'Ctrl+Shift+H');
      expect(effective()['history.findLocal']!.shortcut, isNull);
      expect(effective()['search.headings']!.shortcut, isNull);
      expect(
        effective()['help.keyboardShortcuts']!.shortcut!.label,
        'Ctrl+Alt+K',
      );
      expect(
        current().containsKey('history.findLocal'),
        isFalse,
        reason: 'No invented persisted override',
      );
      final controller = container.read(keymapControllerProvider.notifier);
      final refused = await controller.update(
        'history.findLocal',
        null,
        reset: true,
        expected: current(),
      );
      expect(refused.status, KeymapUpdateStatus.conflict);
      expect(refused.conflicts.map((c) => c.id), ['editor.bold']);
      expect(effective()['editor.bold']!.shortcut!.label, 'Ctrl+Shift+L');
      final accepted = await controller.update(
        'history.findLocal',
        null,
        reset: true,
        expected: current(),
        reassign: {'editor.bold'},
      );
      expect(accepted.status, KeymapUpdateStatus.saved);
      expect(effective()['editor.bold']!.shortcut, isNull);
      expect(effective()['history.findLocal']!.shortcut!.label, 'Ctrl+Shift+L');
      expect(effective()['editor.italic']!.shortcut!.label, 'Ctrl+Shift+H');
      expect(current().containsKey('search.headings'), isFalse);
      await controller.resetAll();
      expect(effective()['search.headings']!.shortcut!.label, 'Ctrl+Shift+H');
      expect(effective()['history.findLocal']!.shortcut!.label, 'Ctrl+Shift+L');
      expect(effective()['help.keyboardShortcuts']!.shortcut, isNull);
    },
  );

  test(
    'changed Documents and Recent defaults yield to saved bindings and explicit removals',
    () {
      final saved = <String, BusyMarkKeyBinding?>{
        'file.save': const BusyMarkKeyBinding(
          LogicalKeyboardKey.keyD,
          control: true,
          shift: true,
        ),
        'file.open': const BusyMarkKeyBinding(
          LogicalKeyboardKey.keyR,
          control: true,
          shift: true,
        ),
        'search.headings': null,
      };
      final registry = effectiveCommandRegistry(
        BusyMarkCommandCatalog.metadata,
        saved,
      );
      expect(registry['file.save']!.shortcut!.label, 'Ctrl+Shift+D');
      expect(registry['file.open']!.shortcut!.label, 'Ctrl+Shift+R');
      expect(registry['workspace.quickOpen']!.shortcut, isNull);
      expect(registry['search.recent']!.shortcut, isNull);
      expect(registry['search.headings']!.shortcut, isNull);
      expect(
        validatedShortcutOverrides(BusyMarkCommandCatalog.metadata, saved),
        saved,
      );
      expect(saved.containsKey('workspace.quickOpen'), isFalse);
    },
  );

  test(
    'successive keymap edits resolve defaults regardless of record position',
    () async {
      final store = _KeymapStore();
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final keymap = container.read(keymapControllerProvider.notifier);
      for (final (id, binding) in [
        ('editor.bold', const BusyMarkKeyBinding(LogicalKeyboardKey.f12)),
        ('file.save', const BusyMarkKeyBinding(LogicalKeyboardKey.f8)),
        (
          'editor.bold',
          const BusyMarkKeyBinding(LogicalKeyboardKey.keyS, control: true),
        ),
      ]) {
        expect(
          (await keymap.update(
            id,
            binding,
            expected: container
                .read(appSettingsControllerProvider)
                .shortcutOverrides,
          )).status,
          KeymapUpdateStatus.saved,
        );
      }
      final restored = AppSettings.fromJson(store.value);
      final registry = effectiveCommandRegistry(
        BusyMarkCommandCatalog.metadata,
        restored.shortcutOverrides,
      );
      expect(registry['editor.bold']!.shortcut!.label, 'Ctrl+S');
      expect(registry['file.save']!.shortcut!.label, 'F8');
      expect(restored.autoSave, isFalse);
    },
  );

  test(
    'resetting a default checks editing aliases before one reassignment transaction',
    () async {
      final store = _KeymapStore();
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final keymap = container.read(keymapControllerProvider.notifier);
      Map<String, BusyMarkKeyBinding?> current() =>
          container.read(appSettingsControllerProvider).shortcutOverrides;
      expect(
        (await keymap.update(
          'text.copy',
          const BusyMarkKeyBinding(LogicalKeyboardKey.f8),
          expected: current(),
        )).status,
        KeymapUpdateStatus.saved,
      );
      expect(
        (await keymap.update(
          'file.save',
          const BusyMarkKeyBinding(LogicalKeyboardKey.insert, control: true),
          expected: current(),
        )).status,
        KeymapUpdateStatus.saved,
      );
      final before = current();
      final rejected = await keymap.update(
        'text.copy',
        null,
        expected: before,
        reset: true,
      );
      expect(rejected.status, KeymapUpdateStatus.conflict);
      expect(rejected.conflicts.map((c) => c.id), ['file.save']);
      expect(current(), before);
      expect(store.writes, hasLength(2));
      expect(
        (await keymap.update(
          'text.copy',
          null,
          expected: before,
          reset: true,
          reassign: {'file.save'},
        )).status,
        KeymapUpdateStatus.saved,
      );
      expect(store.writes, hasLength(3));
      expect(current().containsKey('text.copy'), isFalse);
      expect(current()['file.save'], isNull);
      final registry = effectiveCommandRegistry(
        BusyMarkCommandCatalog.metadata,
        current(),
      );
      expect(registry['file.save']!.shortcut, isNull);
      expect(
        registry
            .activators('text.copy')
            .whereType<SingleActivator>()
            .map(BusyMarkKeyBinding.fromActivator),
        contains(
          const BusyMarkKeyBinding(LogicalKeyboardKey.insert, control: true),
        ),
      );
    },
  );

  test(
    'resetting a retired sidebar default preserves unrelated keypad overrides',
    () async {
      final store = _KeymapStore();
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final keymap = container.read(keymapControllerProvider.notifier);
      Map<String, BusyMarkKeyBinding?> current() =>
          container.read(appSettingsControllerProvider).shortcutOverrides;
      const savedKey = BusyMarkKeyBinding(
        LogicalKeyboardKey.numpad3,
        control: true,
      );
      for (final (id, binding) in [
        ('sidebar.outline', const BusyMarkKeyBinding(LogicalKeyboardKey.f8)),
        ('file.save', savedKey),
      ]) {
        expect(
          (await keymap.update(id, binding, expected: current())).status,
          KeymapUpdateStatus.saved,
        );
      }
      expect(
        (await keymap.update(
          'sidebar.outline',
          null,
          expected: current(),
          reset: true,
        )).status,
        KeymapUpdateStatus.saved,
      );
      expect(current().containsKey('sidebar.outline'), isFalse);
      expect(current()['file.save'], savedKey);
      final registry = effectiveCommandRegistry(
        BusyMarkCommandCatalog.metadata,
        current(),
      );
      expect(registry.activators('sidebar.outline'), isEmpty);
      expect(registry['file.save']!.shortcut!.label, savedKey.label);
      expect(store.writes, hasLength(3));
    },
  );

  test(
    'editing another binding cannot revive a rejected stored assignment',
    () async {
      final store = _KeymapStore()
        ..value = {
          'autoSave': false,
          'shortcutOverrides': {
            'editor.bold': {
              'key': LogicalKeyboardKey.keyS.keyId,
              'control': true,
            },
          },
        };
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      await container
          .read(appSettingsControllerProvider.notifier)
          .waitUntilLoaded();
      final loaded = container
          .read(appSettingsControllerProvider)
          .shortcutOverrides;
      expect(
        effectiveCommandRegistry(
          BusyMarkCommandCatalog.metadata,
          loaded,
        )['editor.bold']!.shortcut!.label,
        'Ctrl+B',
      );
      expect(
        (await container
                .read(keymapControllerProvider.notifier)
                .update(
                  'file.save',
                  const BusyMarkKeyBinding(LogicalKeyboardKey.f12),
                  expected: loaded,
                ))
            .status,
        KeymapUpdateStatus.saved,
      );
      final current = container
          .read(appSettingsControllerProvider)
          .shortcutOverrides;
      expect(current.keys, ['file.save']);
      expect(
        effectiveCommandRegistry(
          BusyMarkCommandCatalog.metadata,
          current,
        )['editor.bold']!.shortcut!.label,
        'Ctrl+B',
      );
      expect(store.value['autoSave'], isFalse);
    },
  );

  test(
    'keymap overrides survive the existing settings file and restart',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-keymap-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final path = p.join(directory.path, 'settings.json');
      ProviderContainer start() => ProviderContainer(
        overrides: [
          localSettingsStoreProvider.overrideWithValue(
            JsonFileLocalSettingsStore(settingsFilePathOverride: path),
          ),
        ],
      );
      final first = start();
      final settings = first.read(appSettingsControllerProvider.notifier);
      await settings.waitUntilLoaded();
      await settings.setAutoSave(false);
      final keymap = first.read(keymapControllerProvider.notifier);
      expect(
        (await keymap.update(
          'editor.bold',
          const BusyMarkKeyBinding(LogicalKeyboardKey.f12),
          expected: {},
        )).status,
        KeymapUpdateStatus.saved,
      );
      expect(
        (await keymap.update(
          'search.find',
          null,
          expected: first.read(appSettingsControllerProvider).shortcutOverrides,
        )).status,
        KeymapUpdateStatus.saved,
      );
      first.dispose();
      final restarted = start();
      addTearDown(restarted.dispose);
      await restarted
          .read(appSettingsControllerProvider.notifier)
          .waitUntilLoaded();
      final loaded = restarted.read(appSettingsControllerProvider);
      expect(loaded.autoSave, isFalse);
      expect(loaded.shortcutOverrides.keys, ['editor.bold', 'search.find']);
      final effective = effectiveCommandRegistry(
        BusyMarkCommandCatalog.metadata,
        loaded.shortcutOverrides,
      );
      expect(effective['editor.bold']!.shortcut!.label, 'F12');
      expect(effective['search.find']!.shortcut, isNull);
      expect(effective['search.workspace']!.shortcut!.label, 'Ctrl+Shift+F');
    },
  );

  test(
    'keymap validates each stored binding without resetting preferences',
    () {
      final settings = AppSettings.fromJson({
        'autoSave': false,
        'shortcutOverrides': {
          'file.save': {'key': LogicalKeyboardKey.f12.keyId, 'control': true},
          'search.find': null,
          'editor.bold': {'key': -1},
          'editor.italic': {
            'key': LogicalKeyboardKey.keyI.keyId,
            'control': 'yes',
          },
          'bad id': {'key': LogicalKeyboardKey.f11.keyId},
        },
      });
      expect(settings.autoSave, isFalse);
      expect(settings.shortcutOverrides.keys, ['file.save', 'search.find']);
      final restored = AppSettings.fromJson(settings.toJson());
      expect(restored.shortcutOverrides, settings.shortcutOverrides);
      final registry = effectiveCommandRegistry(
        BusyMarkCommandCatalog.metadata,
        restored.shortcutOverrides,
      );
      expect(registry['file.save']!.shortcut!.label, 'Ctrl+F12');
      expect(registry['search.find']!.shortcut, isNull);
      expect(
        BusyMarkCommandCatalog.metadata['search.find']!.shortcut!.label,
        'Ctrl+F',
      );
    },
  );

  test(
    'keymap update revalidates hydration, conflicts, resets and stale editors',
    () async {
      final store = _KeymapStore();
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final settings = container.read(appSettingsControllerProvider.notifier);
      final keymap = container.read(keymapControllerProvider.notifier);
      Map<String, BusyMarkKeyBinding?> current() =>
          container.read(appSettingsControllerProvider).shortcutOverrides;
      final binding = BusyMarkKeyBinding(
        LogicalKeyboardKey.keyS,
        control: true,
        alt: true,
      );
      final conflict = await keymap.update(
        'editor.bold',
        binding,
        expected: {},
      );
      expect(conflict.status, KeymapUpdateStatus.conflict);
      expect(conflict.conflicts.map((c) => c.id), ['application.settings']);
      expect(store.writes, isEmpty);
      final result = await keymap.update(
        'editor.bold',
        binding,
        expected: {},
        reassign: {'application.settings'},
      );
      expect(result.status, KeymapUpdateStatus.saved);
      expect(current(), {'editor.bold': binding, 'application.settings': null});
      expect(store.writes, hasLength(1));
      expect(
        (await keymap.update('file.save', null, expected: {})).status,
        KeymapUpdateStatus.changed,
      );
      expect(
        (await keymap.update(
          'application.settings',
          null,
          reset: true,
          expected: current(),
        )).status,
        KeymapUpdateStatus.conflict,
      );
      expect(
        (await keymap.update(
          'application.settings',
          null,
          reset: true,
          expected: current(),
          reassign: {'editor.bold'},
        )).status,
        KeymapUpdateStatus.saved,
      );
      expect(current(), {'editor.bold': null});
      await settings.setAutoSave(false);
      expect(await keymap.resetAll(), isTrue);
      expect(current(), isEmpty);
      expect(store.value['autoSave'], isFalse);
    },
  );

  test(
    'keymap serialized saves expose failure and retry the latest preferences',
    () async {
      final store = _KeymapStore()..fail = true;
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final keymap = container.read(keymapControllerProvider.notifier);
      final first = await keymap.update(
        'file.save',
        const BusyMarkKeyBinding(LogicalKeyboardKey.f12),
        expected: {},
      );
      expect(first.status, KeymapUpdateStatus.failed);
      expect(
        container.read(keymapControllerProvider),
        KeymapUpdateStatus.failed,
      );
      expect(
        container
            .read(appSettingsControllerProvider)
            .shortcutOverrides['file.save']!
            .key,
        LogicalKeyboardKey.f12,
      );
      await container
          .read(appSettingsControllerProvider.notifier)
          .setWordWrap(false);
      store.fail = false;
      final current = container
          .read(appSettingsControllerProvider)
          .shortcutOverrides;
      final pending = keymap.update(
        'file.open',
        const BusyMarkKeyBinding(LogicalKeyboardKey.f10, control: true),
        expected: current,
      );
      final stale = keymap.update('file.save', null, expected: current);
      expect((await pending).status, KeymapUpdateStatus.saved);
      expect((await stale).status, KeymapUpdateStatus.changed);
      await keymap.retry();
      expect(
        container.read(keymapControllerProvider),
        KeymapUpdateStatus.saved,
      );
      final persisted = AppSettings.fromJson(store.value);
      expect(persisted.wordWrap, isFalse);
      expect(persisted.shortcutOverrides.keys, ['file.save', 'file.open']);
      final restart = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(restart.dispose);
      await restart
          .read(appSettingsControllerProvider.notifier)
          .waitUntilLoaded();
      expect(
        restart.read(appSettingsControllerProvider).shortcutOverrides,
        persisted.shortcutOverrides,
      );
    },
  );

  test(
    'stored mixed Recent normalizes timestamps and identities with one limit',
    () {
      final entries = [
        for (var i = 0; i < 20; i++)
          RecentResource(
            path: i.isEven ? '/docs/$i.md' : '/work/$i',
            kind: i.isEven ? 'markdown' : 'markdownFolder',
            document: i.isEven,
            lastOpenedAt: DateTime.utc(2026, 1, i + 1),
          ),
        RecentResource(
          path: '/docs/18.md',
          kind: 'markdown',
          document: true,
          lastOpenedAt: DateTime.utc(2024),
        ),
      ];
      final settings = AppSettings.fromJson({
        'recentWorkspaces': entries.reversed.map((r) => r.toJson()).toList(),
      });
      expect(settings.recentWorkspaces.map((r) => r.path), [
        for (var i = 19; i >= 8; i--) i.isEven ? '/docs/$i.md' : '/work/$i',
      ]);
      expect(
        settings.recentWorkspaces[1].lastOpenedAt,
        DateTime.utc(2026, 1, 19),
      );
      expect(settings.toJson().containsKey('recentWorkspaces'), isTrue);
      expect(
        AppSettings.fromJson(
          settings.toJson(),
        ).recentWorkspaces.map((r) => r.identity),
        settings.recentWorkspaces.map((r) => r.identity),
      );
    },
  );
  test(
    'Recent retains old timestamps and twelve mixed resources in timestamp order',
    () async {
      final oldTime = DateTime.utc(2024, 1, 2);
      final store = _MemorySettingsStore()
        ..value = {
          'recentWorkspaces': [
            RecentResource(
              path: '/old/file.md',
              kind: 'singleMarkdown',
              lastOpenedAt: oldTime,
            ).toJson(),
          ],
        };
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final controller = container.read(appSettingsControllerProvider.notifier);
      await controller.waitUntilLoaded();
      expect(
        container
            .read(appSettingsControllerProvider)
            .recentWorkspaces
            .single
            .lastOpenedAt,
        oldTime,
      );
      for (var i = 0; i < 13; i++) {
        await controller.recordRecent(
          RecentResource(
            path: '/docs/$i.md',
            kind: 'markdown',
            document: true,
            lastOpenedAt: DateTime.utc(2026, 1, i * 2 + 1),
          ),
        );
        await controller.recordRecent(
          RecentResource(
            path: '/work/$i',
            kind: 'markdownFolder',
            lastOpenedAt: DateTime.utc(2026, 1, i * 2 + 2),
          ),
        );
      }
      var recent = container
          .read(appSettingsControllerProvider)
          .recentWorkspaces;
      expect(recent, hasLength(12));
      expect(recent.map((r) => r.path), [
        for (var i = 12; i >= 7; i--) ...['/work/$i', '/docs/$i.md'],
      ]);
      expect(recent.where((r) => r.isDocument), hasLength(6));
      expect(recent.where((r) => !r.isDocument), hasLength(6));
      for (final account in ['account-a', 'account-b', 'account-a']) {
        await controller.recordRecent(
          RecentResource(
            path: '',
            kind: 'nextcloudNote',
            document: true,
            accountId: account,
            localId: 'offline-local-id',
            title: 'Same title',
            lastOpenedAt: DateTime.now(),
          ),
        );
      }
      recent = container.read(appSettingsControllerProvider).recentWorkspaces;
      expect(recent.where((r) => r.accountId != null), hasLength(2));
      expect(recent.first.identity, 'account-a:offline-local-id');
      expect(
        AppSettings.fromJson(store.value).recentWorkspaces.first.localId,
        'offline-local-id',
      );
      await controller.removeRecentAccount('account-a');
      expect(
        container
            .read(appSettingsControllerProvider)
            .recentWorkspaces
            .any((r) => r.accountId == 'account-a'),
        isFalse,
      );
      await controller.moveRecentPath('/docs/12.md', '/docs/renamed.md');
      expect(
        container
            .read(appSettingsControllerProvider)
            .recentWorkspaces
            .any((r) => r.path == '/docs/renamed.md'),
        isTrue,
      );
      await controller.removeRecentWorkspace('account-b:offline-local-id');
      expect(
        container
            .read(appSettingsControllerProvider)
            .recentWorkspaces
            .any((r) => r.accountId != null),
        isFalse,
      );
    },
  );
  test(
    'inspector starts closed after loading an old visible preference',
    () async {
      final store = _MemorySettingsStore();
      store.value.addAll({
        'elementPropertiesVisible': true,
        'elementPropertiesWidth': 390.0,
      });
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final controller = container.read(appSettingsControllerProvider.notifier);
      expect(
        container.read(appSettingsControllerProvider).elementPropertiesVisible,
        isFalse,
      );
      await controller.waitUntilLoaded();
      expect(
        container.read(appSettingsControllerProvider).elementPropertiesVisible,
        isFalse,
      );
      expect(
        container.read(appSettingsControllerProvider).elementPropertiesWidth,
        390,
      );
      await controller.setElementPropertiesVisible(true);
      expect(
        container.read(appSettingsControllerProvider).elementPropertiesVisible,
        isTrue,
      );
    },
  );
  test(
    'an explicit inspector request during settings hydration stays open',
    () async {
      final container = ProviderContainer(
        overrides: [
          localSettingsStoreProvider.overrideWithValue(_MemorySettingsStore()),
        ],
      );
      addTearDown(container.dispose);
      final controller = container.read(appSettingsControllerProvider.notifier);
      await controller.setElementPropertiesVisible(true);
      await controller.waitUntilLoaded();
      expect(
        container.read(appSettingsControllerProvider).elementPropertiesVisible,
        isTrue,
      );
    },
  );
  test(
    'Element Properties preferences persist independently of navigation sidebar',
    () {
      final settings = AppSettings.defaults().copyWith(
        sidebarVisible: false,
        elementPropertiesVisible: true,
        elementPropertiesWidth: 390,
      );
      final restored = AppSettings.fromJson(settings.toJson());
      expect(restored.sidebarVisible, isFalse);
      expect(restored.elementPropertiesVisible, isTrue);
      expect(restored.elementPropertiesWidth, 390);
      expect(
        AppSettings.fromJson({
          'elementPropertiesWidth': 9999,
        }).elementPropertiesWidth,
        600,
      );
      expect(
        AppSettings.fromJson({
          'elementPropertiesWidth': 1,
        }).elementPropertiesWidth,
        260,
      );
    },
  );
  test(
    'hydration and redundant sidebar requests do not count as user transitions',
    () async {
      final store = _MemorySettingsStore();
      store.value['sidebarVisible'] = false;
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final controller = container.read(appSettingsControllerProvider.notifier);
      await controller.waitUntilLoaded();
      expect(container.read(sidebarTransitionGenerationProvider), 0);
      await controller.setSidebarVisible(false);
      expect(container.read(sidebarTransitionGenerationProvider), 0);
      await controller.setSidebarVisible(true);
      expect(container.read(sidebarTransitionGenerationProvider), 1);
      await controller.setSidebarVisible(true);
      expect(container.read(sidebarTransitionGenerationProvider), 1);
      await controller.setSidebarVisible(false);
      expect(container.read(sidebarTransitionGenerationProvider), 2);
    },
  );
  test('window behavior defaults protect unsaved changes', () {
    final settings = AppSettings.defaults();

    expect(settings.confirmCloseWithUnsavedChanges, isTrue);
    expect(settings.reopenPreviousWorkspaceOnStartup, isFalse);
    expect(settings.toJson()['reopenPreviousWorkspaceOnStartup'], isFalse);
  });

  test('reopen workspace setting is migration-safe', () {
    expect(
      AppSettings.fromJson(
        const <String, Object?>{},
      ).reopenPreviousWorkspaceOnStartup,
      isFalse,
    );
    expect(
      AppSettings.fromJson(const <String, Object?>{
        'reopenPreviousWorkspaceOnStartup': true,
      }).reopenPreviousWorkspaceOnStartup,
      isTrue,
    );
  });

  test('document view mode defaults to editor', () {
    final settings = AppSettings.defaults();

    expect(settings.documentViewMode, DocumentViewModePreference.editor);
    expect(settings.previewVisible, isTrue);
  });

  test('auto save defaults to enabled', () {
    final settings = AppSettings.defaults();

    expect(settings.autoSave, isTrue);
    expect(settings.toJson()['autoSave'], isTrue);
  });

  test(
    'clipboard position defaults to End and persists both options',
    () async {
      expect(
        AppSettings.fromJson({
          'clipboardInsertionPosition': 'unknown',
        }).clipboardInsertionPosition,
        ClipboardInsertionPosition.end,
      );
      final store = _MemorySettingsStore();
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final controller = container.read(appSettingsControllerProvider.notifier);
      expect(
        container
            .read(appSettingsControllerProvider)
            .clipboardInsertionPosition,
        ClipboardInsertionPosition.end,
      );
      for (final value in ClipboardInsertionPosition.values) {
        await controller.setClipboardInsertionPosition(value);
        await controller.flushPersistence();
        expect(
          AppSettings.fromJson(await store.load()).clipboardInsertionPosition,
          value,
        );
      }
    },
  );

  test('history settings have bounded privacy-preserving defaults', () {
    final settings = AppSettings.defaults();

    expect(settings.clipboardHistoryEnabled, isTrue);
    expect(settings.localHistoryRecordingEnabled, isTrue);
    expect(settings.localHistoryCheckpointSeconds, 60);
    expect(settings.localHistoryRetentionDays, 30);
    expect(settings.localHistoryMaximumStorageMiB, 512);
    expect(settings.localHistoryExcludedPaths, isEmpty);
    expect(settings.toJson()['clipboardHistoryEnabled'], isTrue);
  });

  test(
    'history settings validate persisted ranges and absolute exclusions',
    () {
      final settings = AppSettings.fromJson(<String, Object?>{
        'localHistoryCheckpointSeconds': 0,
        'localHistoryRetentionDays': 99999,
        'localHistoryMaximumStorageMiB': 0,
        'localHistoryExcludedPaths': [
          'relative/private',
          '/workspace/private/../private',
        ],
      });

      expect(settings.localHistoryCheckpointSeconds, 10);
      expect(settings.localHistoryRetentionDays, 3650);
      expect(settings.localHistoryMaximumStorageMiB, 16);
      expect(settings.localHistoryExcludedPaths, ['/workspace/private']);
    },
  );

  test('AI defaults disabled and provider settings never persist secrets', () {
    final defaults = AppSettings.defaults();
    expect(defaults.aiProviderPreference, AiProviderPreference.disabled);
    expect(defaults.aiOllamaEndpoint, 'http://127.0.0.1:11434');
    expect(defaults.aiOllamaModel, isEmpty);
    expect(defaults.aiOpenAiModel, 'gpt-5.6-terra');
    expect(defaults.aiGeminiModel, 'gemini-3.6-flash');
    expect(
      defaults.aiModelRoutingPreference,
      AiModelRoutingPreference.automatic,
    );
    expect(defaults.aiCloudProviderConsentIds, isEmpty);

    final reloaded = AppSettings.fromJson(
      defaults
          .copyWith(
            aiProviderPreference: AiProviderPreference.openAi,
            aiOllamaEndpoint: 'http://localhost:11434',
            aiOllamaModel: 'local-model',
            aiOpenAiModel: 'gpt-5.6-sol',
            aiGeminiModel: 'gemini-custom',
            aiModelRoutingPreference: AiModelRoutingPreference.fixed,
            aiCloudProviderConsentIds: const ['openai'],
          )
          .toJson(),
    );

    expect(reloaded.aiProviderPreference, AiProviderPreference.openAi);
    expect(reloaded.aiOllamaEndpoint, 'http://localhost:11434');
    expect(reloaded.aiOllamaModel, 'local-model');
    expect(reloaded.aiOpenAiModel, 'gpt-5.6-sol');
    expect(reloaded.aiGeminiModel, 'gemini-custom');
    expect(reloaded.aiModelRoutingPreference, AiModelRoutingPreference.fixed);
    expect(reloaded.aiCloudProviderConsentIds, ['openai']);
    final serialized = jsonEncode(reloaded.toJson()).toLowerCase();
    expect(serialized, isNot(contains('apikey')));
    expect(serialized, isNot(contains('api_key')));
    expect(serialized, isNot(contains('secret')));
  });

  test('editing button direction defaults to horizontal', () {
    final defaults = AppSettings.defaults();
    final missing = AppSettings.fromJson(const <String, Object?>{});
    final unknown = AppSettings.fromJson(const <String, Object?>{
      'editorToolbarDirection': 'diagonal',
    });

    expect(defaults.editorToolbarDirection, EditorToolbarDirection.horizontal);
    expect(missing.editorToolbarDirection, EditorToolbarDirection.horizontal);
    expect(unknown.editorToolbarDirection, EditorToolbarDirection.horizontal);
    expect(defaults.toJson()['editorToolbarDirection'], 'horizontal');
  });

  test('editing button direction round-trips through settings JSON', () {
    final stored = AppSettings.defaults()
        .copyWith(editorToolbarDirection: EditorToolbarDirection.vertical)
        .toJson();
    final reloaded = AppSettings.fromJson(stored);

    expect(reloaded.editorToolbarDirection, EditorToolbarDirection.vertical);
    expect(reloaded.toJson()['editorToolbarDirection'], 'vertical');
  });

  test('remote images default to blocked', () {
    final settings = AppSettings.defaults();

    expect(settings.allowRemoteImages, isFalse);
    expect(settings.remoteImageAllowedWorkspacePaths, isEmpty);
    expect(settings.allowsRemoteImagesForWorkspace('/tmp/docs'), isFalse);
    expect(settings.toJson()['allowRemoteImages'], isFalse);
  });

  test('Git workspaces default to untrusted', () {
    final settings = AppSettings.defaults();

    expect(settings.trustedGitWorkspacePaths, isEmpty);
    expect(settings.trustsGitWorkspace('/tmp/docs'), isFalse);
    expect(settings.toJson()['trustedGitWorkspacePaths'], isEmpty);
  });

  test('legacy preview visibility migrates to source mode when hidden', () {
    final settings = AppSettings.fromJson(<String, Object?>{
      'previewVisible': false,
    });

    expect(settings.documentViewMode, DocumentViewModePreference.source);
    expect(settings.previewVisible, isFalse);
  });

  test('language defaults to system locale', () {
    final settings = AppSettings.defaults();

    expect(settings.localeTag, isNull);
    expect(settings.locale, isNull);
    expect(settings.toJson()['localeTag'], isNull);
  });

  test('language override persists as locale tag', () {
    final settings = AppSettings.fromJson(<String, Object?>{'localeTag': 'de'});

    expect(settings.localeTag, 'de');
    expect(settings.locale, const Locale('de'));
    expect(settings.toJson()['localeTag'], 'de');
    expect(settings.copyWith(localeTag: null).locale, isNull);
  });

  test('legacy Norwegian locale tag migrates to Bokmal', () {
    final settings = AppSettings.fromJson(<String, Object?>{'localeTag': 'no'});

    expect(settings.localeTag, 'nb');
    expect(settings.locale, const Locale('nb'));
    expect(settings.toJson()['localeTag'], 'nb');
  });

  test('supported script variants canonicalize to the available catalog', () {
    final settings = AppSettings.fromJson(<String, Object?>{
      'localeTag': 'fa-Arab',
    });

    expect(settings.localeTag, 'fa');
    expect(settings.locale, const Locale('fa'));
  });

  test('regional variants canonicalize and unsupported tags are discarded', () {
    final regional = AppSettings.fromJson(<String, Object?>{
      'localeTag': 'de-DE',
    });
    final unsupported = AppSettings.fromJson(<String, Object?>{
      'localeTag': 'eo',
    });

    expect(regional.localeTag, 'de');
    expect(regional.locale, const Locale('de'));
    expect(unsupported.localeTag, isNull);
    expect(unsupported.locale, isNull);
    expect(AppSettings.defaults().copyWith(localeTag: 'eo').localeTag, isNull);
  });

  test('unused product settings are not persisted', () {
    final json = AppSettings.defaults().toJson();

    expect(json, isNot(containsPair('previewMode', anything)));
    expect(json, isNot(containsPair('validationLevel', anything)));
    expect(json, isNot(containsPair('checkExternalLinks', anything)));
    expect(json, isNot(containsPair('checkExternalImages', anything)));
    expect(
      json,
      isNot(containsPair('officialBuilderIntegrationEnabled', anything)),
    );
  });

  test(
    'file settings store keeps the live JSON intact until publication',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-settings-atomic-',
      );
      addTearDown(() async {
        if (await directory.exists()) {
          await directory.delete(recursive: true);
        }
      });
      final settingsPath = p.join(directory.path, 'settings.json');
      final target = File(settingsPath);
      final initialStore = JsonFileLocalSettingsStore(
        settingsFilePathOverride: settingsPath,
      );
      await initialStore.save(<String, Object?>{'generation': 1});
      final publishReached = Completer<void>();
      final allowPublish = Completer<void>();
      addTearDown(() {
        if (!allowPublish.isCompleted) {
          allowPublish.complete();
        }
      });
      final store = JsonFileLocalSettingsStore(
        settingsFilePathOverride: settingsPath,
        beforePublish: (stagedFile, targetFile) async {
          publishReached.complete();
          expect(targetFile.path, target.path);
          expect(
            (jsonDecode(await targetFile.readAsString()) as Map)['generation'],
            1,
          );
          expect(
            (jsonDecode(await stagedFile.readAsString()) as Map)['generation'],
            2,
          );
          expect(p.dirname(stagedFile.parent.path), directory.path);
          await allowPublish.future;
        },
      );

      final save = store.save(<String, Object?>{'generation': 2});
      await publishReached.future;

      expect((jsonDecode(await target.readAsString()) as Map)['generation'], 1);
      allowPublish.complete();
      await save;

      expect((await store.load())['generation'], 2);
      expect(
        await directory
            .list()
            .where(
              (entity) =>
                  p.basename(entity.path).startsWith('.busymark-settings-'),
            )
            .toList(),
        isEmpty,
      );
    },
  );

  test(
    'failed settings publication preserves the previous valid JSON',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'busymark-settings-failure-',
      );
      addTearDown(() async {
        if (await directory.exists()) {
          await directory.delete(recursive: true);
        }
      });
      final settingsPath = p.join(directory.path, 'settings.json');
      final initialStore = JsonFileLocalSettingsStore(
        settingsFilePathOverride: settingsPath,
      );
      await initialStore.save(<String, Object?>{'generation': 1});
      final interruptedStore = JsonFileLocalSettingsStore(
        settingsFilePathOverride: settingsPath,
        beforePublish: (stagedFile, targetFile) {
          throw StateError('simulated interruption before atomic publication');
        },
      );

      await expectLater(
        interruptedStore.save(<String, Object?>{'generation': 2}),
        throwsStateError,
      );

      expect((await initialStore.load())['generation'], 1);
      expect(
        await directory
            .list()
            .where(
              (entity) =>
                  p.basename(entity.path).startsWith('.busymark-settings-'),
            )
            .toList(),
        isEmpty,
      );
    },
  );

  test('window behavior settings persist', () async {
    final store = _MemorySettingsStore();
    final container = ProviderContainer(
      overrides: [localSettingsStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    final controller = container.read(appSettingsControllerProvider.notifier);
    await Future<void>.delayed(Duration.zero);

    await controller.setConfirmCloseWithUnsavedChanges(false);
    await controller.setReopenPreviousWorkspaceOnStartup(true);

    expect(store.value['confirmCloseWithUnsavedChanges'], isFalse);
    expect(store.value['reopenPreviousWorkspaceOnStartup'], isTrue);
    expect(
      container
          .read(appSettingsControllerProvider)
          .confirmCloseWithUnsavedChanges,
      isFalse,
    );
    expect(
      container
          .read(appSettingsControllerProvider)
          .reopenPreviousWorkspaceOnStartup,
      isTrue,
    );
  });

  test('auto save setting persists', () async {
    final store = _MemorySettingsStore();
    final container = ProviderContainer(
      overrides: [localSettingsStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    final controller = container.read(appSettingsControllerProvider.notifier);
    await Future<void>.delayed(Duration.zero);

    await controller.setAutoSave(false);

    expect(store.value['autoSave'], isFalse);
    expect(container.read(appSettingsControllerProvider).autoSave, isFalse);
  });

  test('editing button direction setting persists', () async {
    final store = _MemorySettingsStore();
    final container = ProviderContainer(
      overrides: [localSettingsStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    final controller = container.read(appSettingsControllerProvider.notifier);
    await Future<void>.delayed(Duration.zero);

    await controller.setEditorToolbarDirection(EditorToolbarDirection.vertical);

    expect(store.value['editorToolbarDirection'], 'vertical');
    expect(
      container.read(appSettingsControllerProvider).editorToolbarDirection,
      EditorToolbarDirection.vertical,
    );
  });

  test(
    'Writerside instance selection and icon color persist across renames',
    () async {
      final store = _MemorySettingsStore();
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final controller = container.read(appSettingsControllerProvider.notifier);
      await Future<void>.delayed(Duration.zero);

      await controller.selectWritersideInstance('/tmp/docs/../docs', 'guide');
      await controller.setWritersideInstanceIconColor(
        '/tmp/docs',
        'guide',
        WritersideInstanceIconColor.purple,
      );
      await controller.renameWritersideInstancePreferences(
        '/tmp/docs',
        'guide',
        'product',
      );

      final settings = container.read(appSettingsControllerProvider);
      expect(settings.selectedWritersideInstanceId('/tmp/docs'), 'product');
      expect(
        settings.writersideInstanceIconColor('/tmp/docs', 'product'),
        WritersideInstanceIconColor.purple,
      );
      expect(
        settings.writersideInstanceIconColor('/tmp/docs', 'guide'),
        WritersideInstanceIconColor.automatic,
      );
      final reloaded = AppSettings.fromJson(store.value);
      expect(reloaded.selectedWritersideInstanceId('/tmp/docs'), 'product');
      expect(
        reloaded.writersideInstanceIconColor('/tmp/docs', 'product'),
        WritersideInstanceIconColor.purple,
      );
    },
  );

  test(
    'initial load preserves user actions made before it completes',
    () async {
      final store = _DelayedSettingsStore();
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final controller = container.read(appSettingsControllerProvider.notifier);

      final autoSaveFuture = controller.setAutoSave(false);
      final recentFuture = controller.recordOpenedWorkspace(
        path: '/tmp/new.md',
        kind: WorkspaceKindForTest.singleMarkdown,
      );
      var initialActionsCompleted = false;
      unawaited(
        Future.wait([autoSaveFuture, recentFuture]).then((_) {
          initialActionsCompleted = true;
        }),
      );

      await Future<void>.delayed(Duration.zero);
      expect(initialActionsCompleted, isFalse);
      expect(container.read(appSettingsControllerProvider).autoSave, isFalse);
      expect(
        container
            .read(appSettingsControllerProvider)
            .recentWorkspaces
            .single
            .path,
        '/tmp/new.md',
      );

      store.completeLoad(
        AppSettings.defaults()
            .copyWith(
              wordWrap: false,
              recentWorkspaces: [
                RecentResource(
                  path: '/tmp/old.md',
                  kind: WorkspaceKindForTest.singleMarkdown,
                  lastOpenedAt: DateTime(2026),
                ),
              ],
            )
            .toJson(),
      );
      await store.saved;
      await Future.wait([autoSaveFuture, recentFuture]);
      expect(initialActionsCompleted, isTrue);

      final settings = container.read(appSettingsControllerProvider);
      expect(settings.wordWrap, isFalse);
      expect(settings.autoSave, isFalse);
      expect(settings.recentWorkspaces.map((item) => item.path), [
        '/tmp/new.md',
        '/tmp/old.md',
      ]);
      expect(store.value['wordWrap'], isFalse);
      expect(store.value['autoSave'], isFalse);
      expect(
        (store.value['recentWorkspaces'] as List)
            .cast<Map<String, Object?>>()
            .map((item) => item['path']),
        ['/tmp/new.md', '/tmp/old.md'],
      );
    },
  );

  test(
    'removing a recent workspace persists without affecting files',
    () async {
      final store = _MemorySettingsStore()
        ..value = AppSettings.defaults()
            .copyWith(
              recentWorkspaces: [
                RecentResource(
                  path: '/tmp/docs',
                  kind: WorkspaceKindForTest.singleMarkdown,
                  lastOpenedAt: DateTime(2026, 1, 2),
                ),
                RecentResource(
                  path: '/tmp/other',
                  kind: WorkspaceKindForTest.singleMarkdown,
                  lastOpenedAt: DateTime(2026, 1, 1),
                ),
              ],
            )
            .toJson();
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final controller = container.read(appSettingsControllerProvider.notifier);
      await controller.waitUntilLoaded();

      await controller.removeRecentWorkspace('/tmp/docs/.');

      expect(
        container
            .read(appSettingsControllerProvider)
            .recentWorkspaces
            .map((item) => item.path),
        ['/tmp/other'],
      );
      expect(
        AppSettings.fromJson(
          store.value,
        ).recentWorkspaces.map((item) => item.path),
        ['/tmp/other'],
      );
    },
  );

  test('remote image permissions persist globally and per workspace', () async {
    final store = _MemorySettingsStore();
    final container = ProviderContainer(
      overrides: [localSettingsStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    final controller = container.read(appSettingsControllerProvider.notifier);
    await Future<void>.delayed(Duration.zero);

    await controller.allowRemoteImagesForWorkspace('/tmp/docs/../docs');

    var settings = container.read(appSettingsControllerProvider);
    expect(settings.allowRemoteImages, isFalse);
    expect(settings.allowsRemoteImagesForWorkspace('/tmp/docs'), isTrue);
    expect(settings.allowsRemoteImagesForWorkspace('/tmp/other'), isFalse);
    expect(store.value['remoteImageAllowedWorkspacePaths'], ['/tmp/docs']);

    await controller.setAllowRemoteImages(true);

    settings = container.read(appSettingsControllerProvider);
    expect(settings.allowRemoteImages, isTrue);
    expect(settings.allowsRemoteImagesForWorkspace('/tmp/other'), isTrue);
    expect(store.value['allowRemoteImages'], isTrue);

    await controller.clearRemoteImageWorkspacePermissions();

    settings = container.read(appSettingsControllerProvider);
    expect(settings.remoteImageAllowedWorkspacePaths, isEmpty);
    expect(store.value['remoteImageAllowedWorkspacePaths'], isEmpty);
  });

  test(
    'typed remote-image grants reload independently of legacy paths and global settings',
    () async {
      Workspace local(String path, WorkspaceKind kind) => Workspace(
        id: path,
        rootPath: kind == WorkspaceKind.singleMarkdown ? p.dirname(path) : path,
        kind: kind,
        openedAt: DateTime(2026),
        files: const [],
        diagnostics: const [],
      );
      final folder = local('/tmp/allowed', WorkspaceKind.markdownFolder);
      final writerside = local('/tmp/allowed', WorkspaceKind.writersideModule);
      final standalone = local(
        '/tmp/allowed/readme.md',
        WorkspaceKind.singleMarkdown,
      );
      final legacy = local(
        '/tmp/legacy/readme.md',
        WorkspaceKind.singleMarkdown,
      );
      final nextcloud = Workspace.nextcloudNotes('account-for-notes');
      final otherAccount = Workspace.nextcloudNotes('other-account');
      final store = _MemorySettingsStore()
        ..value = {
          'remoteImageAllowedWorkspacePaths': ['/tmp/legacy'],
        };

      final original = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      final controller = original.read(appSettingsControllerProvider.notifier);
      await Future<void>.delayed(Duration.zero);
      for (final workspace in [folder, nextcloud]) {
        await controller.allowRemoteImagesForWorkspaceId(
          remoteImageWorkspaceId(workspace)!,
        );
      }
      await controller.setAllowRemoteImages(true);
      original.dispose();

      final restarted = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(restarted.dispose);
      final reopened = restarted.read(appSettingsControllerProvider.notifier);
      await Future<void>.delayed(Duration.zero);
      AppSettings read() => restarted.read(appSettingsControllerProvider);
      expect(allowsWorkspaceRemoteImages(read(), standalone), isTrue);
      await reopened.setAllowRemoteImages(false);
      expect(remoteImageWorkspaceId(standalone), isNull);
      for (final workspace in [folder, legacy, nextcloud]) {
        expect(allowsWorkspaceRemoteImages(read(), workspace), isTrue);
      }
      for (final workspace in [standalone, writerside, otherAccount]) {
        expect(allowsWorkspaceRemoteImages(read(), workspace), isFalse);
      }

      await reopened.clearRemoteImageWorkspacePermissions();
      expect(store.value['remoteImageAllowedWorkspacePaths'], isEmpty);
      expect(store.value['remoteImageAllowedWorkspaceIds'], isEmpty);
      expect(allowsWorkspaceRemoteImages(read(), legacy), isFalse);
      expect(allowsWorkspaceRemoteImages(read(), nextcloud), isFalse);
    },
  );

  test(
    'Git workspace trust persists, normalizes, and can be cleared',
    () async {
      final store = _MemorySettingsStore();
      final container = ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final controller = container.read(appSettingsControllerProvider.notifier);
      await Future<void>.delayed(Duration.zero);

      await controller.trustGitWorkspace('/tmp/docs/../docs');

      var settings = container.read(appSettingsControllerProvider);
      expect(settings.trustsGitWorkspace('/tmp/docs'), isTrue);
      expect(settings.trustsGitWorkspace('/tmp/other'), isFalse);
      expect(store.value['trustedGitWorkspacePaths'], ['/tmp/docs']);

      await controller.clearTrustedGitWorkspaces();

      settings = container.read(appSettingsControllerProvider);
      expect(settings.trustedGitWorkspacePaths, isEmpty);
      expect(store.value['trustedGitWorkspacePaths'], isEmpty);
    },
  );

  test(
    'Git workspace trust follows the canonical workspace identity',
    () async {
      final root = await Directory.systemTemp.createTemp('busymark-git-trust-');
      addTearDown(() async {
        if (await root.exists()) {
          await root.delete(recursive: true);
        }
      });
      final first = await Directory('${root.path}/first').create();
      final second = await Directory('${root.path}/second').create();
      final workspaceLink = Link('${root.path}/workspace');
      await workspaceLink.create(first.path);

      final settings = AppSettings.defaults().copyWith(
        trustedGitWorkspacePaths: [first.path],
      );
      expect(settings.trustsGitWorkspace(workspaceLink.path), isTrue);

      await workspaceLink.delete();
      await workspaceLink.create(second.path);

      expect(settings.trustsGitWorkspace(workspaceLink.path), isFalse);
    },
    skip: Platform.isWindows,
  );

  test('stored Git trust does not follow a replaced canonical path', () async {
    final root = await Directory.systemTemp.createTemp(
      'busymark-stored-git-trust-',
    );
    addTearDown(() async {
      if (await root.exists()) {
        await root.delete(recursive: true);
      }
    });
    final trustedPath = await Directory('${root.path}/trusted').create();
    final replacement = await Directory('${root.path}/replacement').create();
    final stored = AppSettings.defaults()
        .copyWith(trustedGitWorkspacePaths: [trustedPath.path])
        .toJson();

    await trustedPath.delete();
    await Link(trustedPath.path).create(replacement.path);
    final reloaded = AppSettings.fromJson(stored);

    expect(reloaded.trustsGitWorkspace(trustedPath.path), isFalse);
    expect(reloaded.trustedGitWorkspacePaths, [trustedPath.path]);
  }, skip: Platform.isWindows);

  test('Git trust preserves leading and trailing path whitespace', () async {
    final root = await Directory.systemTemp.createTemp(
      'busymark-git-trust-whitespace-',
    );
    addTearDown(() async {
      if (await root.exists()) {
        await root.delete(recursive: true);
      }
    });
    final plain = await Directory('${root.path}/repo').create();
    final spaced = await Directory('${root.path}/repo ').create();

    final plainTrusted = AppSettings.fromJson(<String, Object?>{
      'trustedGitWorkspacePaths': [plain.path],
    });
    expect(plainTrusted.trustsGitWorkspace(plain.path), isTrue);
    expect(plainTrusted.trustsGitWorkspace(spaced.path), isFalse);

    final spacedTrusted = AppSettings.fromJson(<String, Object?>{
      'trustedGitWorkspacePaths': [spaced.path],
    });
    expect(spacedTrusted.trustsGitWorkspace(spaced.path), isTrue);
    expect(spacedTrusted.trustsGitWorkspace(plain.path), isFalse);
  });
}

abstract final class WorkspaceKindForTest {
  static const singleMarkdown = 'singleMarkdown';
}

class _MemorySettingsStore implements LocalSettingsStore {
  Map<String, Object?> value = <String, Object?>{};

  @override
  Future<Map<String, Object?>> load() async => value;

  @override
  Future<void> save(Map<String, Object?> json) async {
    value = json;
  }
}

class _CountingJsonSettingsStore extends JsonFileLocalSettingsStore {
  _CountingJsonSettingsStore(String path)
    : super(settingsFilePathOverride: path);

  int saves = 0;

  @override
  Future<void> update(AppSettings Function(AppSettings) change) {
    saves++;
    return super.update(change);
  }
}

class _ViewModeSettingsStore implements LocalSettingsStore {
  Map<String, Object?> value = AppSettings.defaults().toJson();
  final saves = <Map<String, Object?>>[];
  Completer<void>? saveGate;
  Completer<Map<String, Object?>>? loadGate;
  bool failSave = false;
  bool failLoad = false;
  int loads = 0;

  @override
  Future<Map<String, Object?>> load() async {
    loads++;
    if (failLoad) throw StateError('injected settings load failure');
    return loadGate == null ? value : await loadGate!.future;
  }

  @override
  Future<void> save(Map<String, Object?> json) async {
    saves.add(Map.of(json));
    await saveGate?.future;
    if (failSave) throw StateError('injected settings write failure');
    value = Map.of(json);
  }
}

class _DelayedSettingsStore implements LocalSettingsStore {
  final _load = Completer<Map<String, Object?>>();
  final _saved = Completer<void>();
  Map<String, Object?> value = <String, Object?>{};

  Future<void> get saved => _saved.future;

  void completeLoad(Map<String, Object?> json) {
    value = json;
    _load.complete(json);
  }

  @override
  Future<Map<String, Object?>> load() => _load.future;

  @override
  Future<void> save(Map<String, Object?> json) async {
    value = json;
    if (!_saved.isCompleted) {
      _saved.complete();
    }
  }
}

class _FailingRecentSettingsStore extends _MemorySettingsStore {
  bool fail = true;
  @override
  Future<void> save(Map<String, Object?> json) async {
    if (fail) throw StateError('injected settings write failure');
    await super.save(json);
  }
}

class _KeymapStore implements LocalSettingsStore {
  Map<String, Object?> value = {'autoSave': false};
  final writes = <Map<String, Object?>>[];
  bool fail = false;
  @override
  Future<Map<String, Object?>> load() async => value;
  @override
  Future<void> save(Map<String, Object?> next) async {
    if (fail) throw FileSystemException('test persistence failure');
    writes.add(next);
    value = next;
  }
}
