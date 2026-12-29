import 'package:busymark/src/app/app_settings.dart';
import 'package:busymark/src/app/app_theme.dart';
import 'package:busymark/src/app/busymark_design.dart';
import 'package:busymark/src/app/localization.dart';
import 'package:busymark/src/app/system_accent.dart';
import 'package:busymark/src/document/document_buffer.dart';
import 'package:busymark/src/document/workspace_model.dart';
import 'package:busymark/src/editor/link_destination.dart';
import 'package:busymark/src/references/reference_controller.dart';
import 'package:busymark/src/references/reference_index.dart';
import 'package:busymark/src/shell/references/reference_ui.dart';
import 'package:busymark/src/shell/search/match_navigation.dart';
import 'package:busymark/src/workspace/workspace_controller.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yaru/yaru.dart';

import '../../support/native_menu_probe.dart';
import '../../support/workspace_providers.dart';

class FixtureIndex extends ReferenceController {
  FixtureIndex(this.index);
  final ReferenceIndex index;
  @override
  void refresh() {}
  @override
  AsyncValue<ReferenceIndex> build() => AsyncData(index);
}

class FixtureWorkspace extends WorkspaceController {
  @override
  Future<bool> openActiveFile(
    String path, {
    bool Function()? acceptNavigation,
  }) async => acceptNavigation?.call() != false;
  @override
  WorkspaceState build() => WorkspaceState(
    workspace: Workspace(
      id: 'fixture',
      rootPath: '/workspace',
      kind: WorkspaceKind.markdownFolder,
      openedAt: DateTime(2026),
      files: const [],
      diagnostics: const [],
    ),
    activeBufferId: 'source',
    documentBuffers: [
      DocumentBuffer(
        id: 'source',
        filePath: '/workspace/source.md',
        text: 'source',
        lastSavedText: 'source',
        dirty: false,
      ),
    ],
  );
}

class NavigableFixtureWorkspace extends FixtureWorkspace {
  NavigableFixtureWorkspace(this.index);
  final ReferenceIndex index;
  DocumentViewModePreference? navigatedMode;
  @override
  bool updateActiveEditorMode(DocumentViewModePreference mode) {
    navigatedMode = mode;
    return true;
  }

  @override
  WorkspaceState build() => super.build().copyWith(
    documentBuffers: [
      DocumentBuffer(
        id: 'source',
        filePath: '/workspace/source.md',
        text: index.documents['/workspace/source.md']!.source,
        lastSavedText: index.documents['/workspace/source.md']!.source,
        dirty: false,
      ),
    ],
  );
  @override
  Future<bool> openActiveFile(
    String path, {
    bool Function()? acceptNavigation,
  }) async {
    if (acceptNavigation?.call() == false) return false;
    final doc = index.documents[path]!;
    state = state.copyWith(
      activeBufferId: path,
      documentBuffers: [
        ...state.documentBuffers.where((b) => b.id != path),
        DocumentBuffer(
          id: path,
          filePath: path,
          text: doc.source,
          lastSavedText: doc.source,
          dirty: false,
        ),
      ],
    );
    return true;
  }
}

class UntitledFixtureWorkspace extends FixtureWorkspace {
  @override
  WorkspaceState build() => super.build().copyWith(
    documentBuffers: [
      DocumentBuffer(
        id: 'source',
        untitledName: 'Untitled',
        text: '',
        lastSavedText: '',
        dirty: false,
      ),
    ],
  );
}

void main() {
  final index = ReferenceIndex(
    root: '/workspace',
    parsed: [
      ParsedReferenceDocument(
        const ReferenceDocument(
          identity: '/workspace/source.md',
          path: '/workspace/source.md',
          title: 'Source',
          source: '[target](target.md#actual)',
        ),
      ),
      ParsedReferenceDocument(
        const ReferenceDocument(
          identity: '/workspace/target.md',
          path: '/workspace/target.md',
          title: 'Target',
          source: '# Actual',
        ),
      ),
    ],
  );
  Widget app(Widget home) => workspaceTestScope(
    overrides: [
      referenceIndexProvider.overrideWith(() => FixtureIndex(index)),
      workspaceControllerProvider.overrideWith(FixtureWorkspace.new),
      refactoringRecoveryProvider.overrideWith((_) async => []),
    ],
    child: MaterialApp(
      localizationsDelegates: busyMarkLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: home),
    ),
  );
  for (final locale in ['en', 'de', 'ja', 'ar']) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('native direction labels fit $locale at $scale', (
        tester,
      ) async {
        await tester.pumpWidget(
          workspaceTestScope(
            overrides: [
              referenceIndexProvider.overrideWith(() => FixtureIndex(index)),
              workspaceControllerProvider.overrideWith(FixtureWorkspace.new),
              refactoringRecoveryProvider.overrideWith((_) async => []),
            ],
            child: MaterialApp(
              locale: Locale(locale),
              localizationsDelegates: busyMarkLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: buildBusyMarkTheme(
                brightness: Brightness.light,
                accentColor: busyMarkDefaultAccentColor,
              ),
              home: Scaffold(
                body: MediaQuery(
                  data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                  child: Builder(
                    builder: (context) => SizedBox(
                      width: referenceSidebarMinimumWidth(context),
                      child: const ReferencesPanel(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final context = tester.element(find.byType(ReferencesPanel));
        final l10n = AppLocalizations.of(context);
        for (final label in [l10n.referenceIncoming, l10n.referenceOutgoing]) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.textContaining('$label ('),
          );
          expect(
            paragraph.getMaxIntrinsicWidth(double.infinity),
            lessThanOrEqualTo(paragraph.size.width + .1),
            reason: 'Direction names must remain complete',
          );
          expect(
            paragraph.getMinIntrinsicHeight(paragraph.size.width),
            lessThanOrEqualTo(paragraph.size.height + .1),
          );
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
  testWidgets('both counted directions coexist and collapse independently', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(app(const ReferencesPanel()));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Actions'), findsOneWidget);
    expect(find.text('Incoming (0)'), findsOneWidget);
    expect(find.text('Outgoing (1)'), findsOneWidget);
    expect(find.byType(YaruTabBar), findsNothing);
    expect(find.byKey(const ValueKey('references-scope')), findsNothing);
    expect(find.text('source.md'), findsOneWidget);
    expect(find.text('/workspace'), findsNothing);
    expect(find.text('Target'), findsOneWidget);
    expect(find.textContaining('Resolved'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('references-section-false')));
    await tester.pumpAndSettle();
    expect(find.text('Target'), findsNothing);
    semantics.dispose();
  });
  testWidgets(
    'one direction can load or fail while the other retains results',
    (tester) async {
      for (final incoming in <AsyncValue<ReferencePanelResults>>[
        const AsyncLoading(),
        AsyncError(StateError('incoming failure'), StackTrace.empty),
      ]) {
        await tester.pumpWidget(
          workspaceTestScope(
            key: UniqueKey(),
            overrides: [
              referenceIndexProvider.overrideWith(() => FixtureIndex(index)),
              workspaceControllerProvider.overrideWith(FixtureWorkspace.new),
              refactoringRecoveryProvider.overrideWith((_) async => []),
              referencePanelResultsProvider((
                identity: '/workspace/source.md',
                incoming: true,
                anchor: null,
                count: 100,
              )).overrideWith((_) => incoming),
            ],
            child: MaterialApp(
              localizationsDelegates: busyMarkLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(body: ReferencesPanel()),
            ),
          ),
        );
        await tester.pump();
        expect(find.text('Outgoing (1)'), findsOneWidget);
        expect(find.text('Target'), findsOneWidget);
        expect(find.text('Incoming (0)'), findsNothing);
        if (incoming.isLoading) {
          expect(find.byType(YaruCircularProgressIndicator), findsOneWidget);
        } else {
          expect(find.textContaining('incoming failure'), findsOneWidget);
          expect(find.text('Retry'), findsOneWidget);
        }
      }
    },
  );
  testWidgets('disclosures survive leaving and reopening References', (
    tester,
  ) async {
    final container = workspaceTestContainer(
      overrides: [
        referenceIndexProvider.overrideWith(() => FixtureIndex(index)),
        workspaceControllerProvider.overrideWith(FixtureWorkspace.new),
        refactoringRecoveryProvider.overrideWith((_) async => []),
      ],
    );
    addTearDown(container.dispose);
    Widget mount(Widget child) => UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: busyMarkLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );
    await tester.pumpWidget(mount(const ReferencesPanel()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('references-section-false')));
    await tester.pumpAndSettle();
    expect(find.text('Target'), findsNothing);
    await tester.pumpWidget(mount(const SizedBox()));
    await tester.pumpWidget(mount(const ReferencesPanel()));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<BusyMarkSidebarTreeRow>(
            find.byKey(const ValueKey('references-section-false')),
          )
          .expanded,
      isFalse,
    );
    expect(
      tester
          .widget<BusyMarkSidebarTreeRow>(
            find.byKey(const ValueKey('references-section-true')),
          )
          .expanded,
      isTrue,
    );
    expect(find.text('Target'), findsNothing);
  });

  testWidgets('an active untitled document has an accurate empty state', (
    tester,
  ) async {
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [
          referenceIndexProvider.overrideWith(() => FixtureIndex(index)),
          workspaceControllerProvider.overrideWith(
            UntitledFixtureWorkspace.new,
          ),
          refactoringRecoveryProvider.overrideWith((_) async => []),
        ],
        child: MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: ReferencesPanel()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(ReferencesPanel));
    final l10n = AppLocalizations.of(context);
    expect(find.text(l10n.referenceNoResults), findsNWidgets(2));
    expect(find.text(l10n.referenceNoActiveDocument), findsNothing);
    expect(find.text('Untitled'), findsOneWidget);
  });
  testWidgets(
    'stale source occurrence refreshes without selecting unrelated text',
    (tester) async {
      await tester.pumpWidget(app(const ReferencesPanel()));
      await tester.pumpAndSettle();
      await selectReferenceContext(tester, 0);
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ReferencesPanel)),
      );
      expect(container.read(documentMatchProvider), isNull);
    },
  );
  testWidgets(
    'chooser searches actual heading targets and preserves manual URLs',
    (tester) async {
      LinkDestination? result;
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showReferenceLinkChooser(context);
              },
              child: const Text('Choose'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Choose'));
      await tester.pumpAndSettle();
      expect(find.text('Choose link target'), findsOneWidget);
      await tester.enterText(find.byType(EditableText).last, 'Actual');
      await tester.pumpAndSettle();
      expect(find.text('Actual'), findsWidgets);
      await tester.tap(find.text('target.md#actual'));
      await tester.pumpAndSettle();
      expect(result?.href, 'target.md#actual');
      await tester.tap(find.text('Choose'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(EditableText).first,
        'https://example.com/manual',
      );
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(result?.href, 'https://example.com/manual');
    },
  );
  testWidgets(
    'native scope and direction preserve documents and clear document-specific anchors',
    (tester) async {
      final scopedIndex = ReferenceIndex(
        root: '/workspace',
        parsed: [
          ParsedReferenceDocument(
            const ReferenceDocument(
              identity: '/workspace/source.md',
              path: '/workspace/source.md',
              title: 'Source',
              source:
                  '# One\n\n[first](target.md)\n\n# Two\n\n[second](target.md)',
            ),
          ),
          ParsedReferenceDocument(
            const ReferenceDocument(
              identity: '/workspace/target.md',
              path: '/workspace/target.md',
              title: 'Target',
              source: '# Destination\n\n[back](source.md#one)',
            ),
          ),
        ],
      );
      final controller = NavigableFixtureWorkspace(scopedIndex);
      final container = workspaceTestContainer(
        overrides: [
          referenceIndexProvider.overrideWith(() => FixtureIndex(scopedIndex)),
          workspaceControllerProvider.overrideWith(() => controller),
          refactoringRecoveryProvider.overrideWith((_) async => []),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: busyMarkLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: SizedBox(width: 300, child: ReferencesPanel()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final original = container
          .read(workspaceControllerProvider)
          .activeBuffer!
          .text;
      expect(find.text('source.md'), findsOneWidget);
      expect(find.byType(BusyMarkSidebarRecordRow<bool>), findsNWidgets(3));
      expect(find.byType(SegmentedButton<bool>), findsNothing);
      expect(find.byType(DropdownButton<String>), findsNothing);
      expect(find.byType(ListTile), findsNothing);
      expect(find.byType(PopupMenuButton<bool>), findsNothing);
      expect(find.byType(TextButton), findsNothing);
      final menu = NativeMenuProbe(tester);
      await tester.tap(find.byKey(const ValueKey('references-actions')));
      await tester.pumpAndSettle();
      expect(
        menu.entries.map((e) => e['label']),
        containsAll(['Whole document', 'One', 'Two']),
      );
      expect(
        menu.entries.singleWhere(
          (e) => e['label'] == 'Whole document',
        )['selected'],
        isTrue,
      );
      await menu.activate('One');
      await tester.pumpAndSettle();
      expect(find.text('Scope: One'), findsOneWidget);
      expect(find.byType(BusyMarkSidebarRecordRow<bool>), findsNWidgets(2));
      expect(find.textContaining('first'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('references-section-false')));
      await tester.pumpAndSettle();
      expect(find.textContaining('back'), findsOneWidget);
      expect(
        container.read(workspaceControllerProvider).activeBuffer!.text,
        original,
      );
      await controller.openActiveFile('/workspace/target.md');
      await tester.pumpAndSettle();
      expect(find.text('target.md'), findsOneWidget);
      expect(find.text('Scope: Whole document'), findsNothing);
      expect(find.byType(BusyMarkSidebarRecordRow<bool>), findsNWidgets(2));
      // Collapse Incoming; Outgoing remains independently expanded after navigation.
      await tester.tap(find.byKey(const ValueKey('references-section-true')));
      await tester.tap(find.byKey(const ValueKey('references-section-false')));
      await tester.pumpAndSettle();
      expect(find.byType(BusyMarkSidebarRecordRow<bool>), findsOneWidget);
      await tester.tap(find.byType(BusyMarkSidebarRecordRow<bool>));
      await tester.pumpAndSettle();
      expect(
        container.read(workspaceControllerProvider).activeBuffer!.filePath,
        '/workspace/source.md',
      );
      expect(
        container.read(documentMatchProvider)?.digest,
        scopedIndex.documents['/workspace/source.md']!.revision,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('empty document has accurate context and an empty native state', (
    tester,
  ) async {
    final empty = workspaceTestContainer(
      overrides: [
        workspaceControllerProvider.overrideWith(EmptyFixtureWorkspace.new),
        referenceIndexProvider.overrideWith(() => FixtureIndex(index)),
        refactoringRecoveryProvider.overrideWith((_) async => []),
      ],
    );
    addTearDown(empty.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: empty,
        child: MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: ReferencesPanel()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('References'), findsOneWidget);
    expect(find.text('No active document'), findsNWidgets(2));
    expect(find.text('source.md'), findsNothing);
    expect(find.byType(BusyMarkSidebarRecordRow<bool>), findsNothing);
  });

  testWidgets('native loading error retry and recovery stay available', (
    tester,
  ) async {
    final loader = RecoverableFixtureIndex(index);
    await tester.pumpWidget(
      workspaceTestScope(
        overrides: [
          workspaceControllerProvider.overrideWith(FixtureWorkspace.new),
          referenceIndexProvider.overrideWith(() => loader),
          refactoringRecoveryProvider.overrideWith(
            (_) async => ['pending-journal'],
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: ReferencesPanel()),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(YaruCircularProgressIndicator), findsNWidgets(2));
    loader.fail();
    await tester.pumpAndSettle();
    expect(find.textContaining('reference fixture failure'), findsNWidgets(2));
    expect(find.text('Retry'), findsNWidgets(2));
    expect(find.byType(TextButton), findsNothing);
    await tester.tap(find.text('Retry').first);
    await tester.pumpAndSettle();
    expect(loader.retries, 1);
    expect(find.byType(BusyMarkSidebarRecordRow<bool>), findsOneWidget);
    expect(find.text('Recovery'), findsOneWidget);
  });

  for (final heading in [
    (source: '# Café', id: 'café', label: 'Café'),
    (
      source: '# Explicit {id="élément%20id"}',
      id: 'élément%20id',
      label: 'Explicit',
    ),
  ]) {
    testWidgets('chooser → index → exact target navigation: ${heading.id}', (
      tester,
    ) async {
      final target = ParsedReferenceDocument(
        ReferenceDocument(
          identity: '/workspace/target.md',
          path: '/workspace/target.md',
          title: 'Target',
          source: heading.source,
        ),
      );
      final chooserIndex = ReferenceIndex(
        root: '/workspace',
        parsed: [
          ParsedReferenceDocument(
            const ReferenceDocument(
              identity: '/workspace/source.md',
              path: '/workspace/source.md',
              title: 'Source',
              source: 'source',
            ),
          ),
          target,
        ],
      );
      Widget scoped(
        Widget child,
        ReferenceIndex value, {
        bool navigate = false,
      }) => workspaceTestScope(
        overrides: [
          referenceIndexProvider.overrideWith(() => FixtureIndex(value)),
          workspaceControllerProvider.overrideWith(
            () => navigate
                ? NavigableFixtureWorkspace(value)
                : FixtureWorkspace(),
          ),
          refactoringRecoveryProvider.overrideWith((_) async => []),
        ],
        child: MaterialApp(
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: child),
        ),
      );
      LinkDestination? result;
      await tester.pumpWidget(
        scoped(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  result = await showReferenceLinkChooser(context),
              child: const Text('Choose'),
            ),
          ),
          chooserIndex,
        ),
      );
      await tester.tap(find.text('Choose'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).last, heading.label);
      await tester.pumpAndSettle();
      final href = 'target.md#${Uri.encodeComponent(heading.id)}';
      await tester.tap(find.text(href));
      await tester.pumpAndSettle();
      expect(result!.href, href);
      final source = ParsedReferenceDocument(
        ReferenceDocument(
          identity: '/workspace/source.md',
          path: '/workspace/source.md',
          title: 'Source',
          source: '[chosen](${result!.href})',
        ),
      );
      final resolved = ReferenceIndex(
        root: '/workspace',
        parsed: [source, target],
      );
      expect(
        resolved.references.single.resolution,
        ReferenceResolution.resolved,
      );
      expect(
        resolved
            .query(target.document.identity, incoming: true, anchor: heading.id)
            .total,
        1,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        scoped(const ReferencesPanel(), resolved, navigate: true),
      );
      await tester.pumpAndSettle();
      await selectReferenceContext(tester, 1);
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ReferencesPanel)),
      );
      final navigation = container.read(documentMatchProvider)!;
      expect(navigation.documentId, target.document.identity);
      expect(navigation.start, target.headings.single.span.startOffset);
      expect(navigation.end, target.headings.single.span.endOffset);
      expect(navigation.digest, target.document.revision);
      final workspace =
          container.read(workspaceControllerProvider.notifier)
              as NavigableFixtureWorkspace;
      expect(workspace.navigatedMode, DocumentViewModePreference.source);
      final opened = container.read(workspaceControllerProvider).activeBuffer!;
      expect(navigation.appliesTo(opened), isTrue);
      expect(navigation.appliesTo(opened.edited('changed')), isFalse);
      // The fixture reopens the same path, content and revision as a new tab.
      await workspace.openActiveFile(opened.filePath!);
      final reopened = container
          .read(workspaceControllerProvider)
          .activeBuffer!;
      expect(navigation.appliesTo(reopened), isFalse);
    });
  }
}

Future<void> selectReferenceContext(WidgetTester tester, int choice) async {
  final menus = <MethodCall>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('busymark/native_menus'),
    (call) async {
      menus.add(call);
      return call.method == 'show' ? choice : null;
    },
  );
  try {
    final row = find.byType(BusyMarkSidebarRecordRow<bool>);
    final mouse = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await mouse.down(tester.getCenter(row));
    await mouse.up();
    await tester.pumpAndSettle();
    final entries =
        ((menus.singleWhere((call) => call.method == 'show').arguments
                    as Map)['entries']
                as List)
            .cast<Map>();
    expect(entries.map((e) => e['label']), contains('Source location'));
    if (choice == 1) {
      expect(entries.map((e) => e['label']), contains('Target location'));
    }
  } finally {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('busymark/native_menus'),
      null,
    );
  }
}

class EmptyFixtureWorkspace extends FixtureWorkspace {
  @override
  WorkspaceState build() => WorkspaceState();
}

class RecoverableFixtureIndex extends FixtureIndex {
  RecoverableFixtureIndex(super.index);
  int retries = 0;
  @override
  AsyncValue<ReferenceIndex> build() => const AsyncLoading();
  void fail() => state = AsyncError(
    StateError('reference fixture failure'),
    StackTrace.current,
  );
  @override
  void refresh() {
    retries++;
    state = AsyncData(index);
  }
}
