import '../support/native_menu_probe.dart';
import 'package:flutter/gestures.dart';
import 'dart:async';
import 'dart:convert';

import 'package:busymark/src/app/localization.dart';
import 'package:busymark/l10n/generated/app_localizations_en.dart';
import 'package:busymark/src/app/app_settings.dart';
import 'package:busymark/src/app/app_theme.dart';
import 'package:busymark/src/app/busymark_design.dart';
import 'package:busymark/src/app/busymark_toast.dart';
import 'package:busymark/src/assets/asset_input_service.dart';
import 'package:busymark/src/clipboard/clipboard_history_controller.dart';
import 'package:busymark/src/clipboard/clipboard_history_panel.dart';
import 'package:busymark/src/clipboard/clipboard_insertion.dart';
import 'package:busymark/src/clipboard/clipboard_models.dart';
import 'package:busymark/src/clipboard/rich_clipboard_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

late NativeMenuProbe _menus;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Home native menus freeze ordered Ctrl, Shift and select-all selections',
    (tester) async {
      final container = _container();
      final history = container.read(
        clipboardHistoryControllerProvider.notifier,
      );
      for (final label in ['last', 'middle', 'first']) {
        history.retain(
          BusyMarkClipboardCapture(
            kind: BusyMarkClipboardContentKind.text,
            text: label,
          ),
        );
      }
      final calls = <List<String?>>[];
      await _pumpPanel(
        tester,
        container,
        home: (action, items) async {
          expect(action, ClipboardDocumentAction.newMarkdown);
          calls.add(items.map((item) => item.text).toList());
        },
      );
      Future<void> use(int index, bool multi) async {
        await _openEntryActions(tester, index: index);
        expect(_menus.enabled('View'), !multi);
        expect(_menus.enabled('Copy to Clipboard'), !multi);
        expect(_menus.enabled('Remove from History'), true);
        expect(_menus.contains('Paste'), false);
        expect(_menus.contains('Add to Existing'), true);
        await _menus.activate('Create');
        expect(_menus.contains('Writerside Topic…'), true);
        await _menus.choose('Markdown File');
      }

      await tester.tap(find.text('last'));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.tap(find.text('first'));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await use(2, true);
      expect(calls.last, ['first', 'last']);
      await use(1, false);
      expect(calls.last, ['middle']);
      await tester.tap(find.text('last'));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.tap(find.text('first'));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await use(1, true);
      expect(calls.last, ['first', 'middle', 'last']);
      await tester.tap(find.text('first'));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await _openEntryActions(tester);
      expect(_menus.enabled('View'), false);
      await _menus.choose('Remove from History');
      expect(
        container.read(clipboardHistoryControllerProvider).entries,
        isEmpty,
      );
    },
  );

  testWidgets(
    'Home View includes the complete selectable record, Escape and image preview',
    (tester) async {
      final container = _container();
      final history = container.read(
        clipboardHistoryControllerProvider.notifier,
      );
      final source = 'long line\n' * 4000 + 'last marker';
      history.retain(
        BusyMarkClipboardCapture(
          kind: BusyMarkClipboardContentKind.text,
          text: source,
        ),
      );
      await _pumpPanel(tester, container, home: (_, _) async {});
      await _openEntryActions(tester);
      await _menus.choose('View');
      expect(
        tester.widget<SelectableText>(find.byType(SelectableText)).data,
        source,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(SelectableText), findsNothing);
      history.retain(
        BusyMarkClipboardCapture(
          kind: BusyMarkClipboardContentKind.image,
          imageBytes: base64Decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
          ),
          imageMimeType: 'image/png',
        ),
      );
      await tester.pumpAndSettle();
      await _openEntryActions(tester);
      await _menus.choose('View');
      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    },
  );

  testWidgets(
    'records have equal heights and keep source details in the tooltip',
    (tester) async {
      const source = '## Introduction\n\nUse **visible tags**.\n- First item';
      final container = _container(
        clipboard: _PanelClipboard(
          const RichClipboardData(text: 'External record', generation: 1),
        ),
      );
      final history = container.read(
        clipboardHistoryControllerProvider.notifier,
      );
      history.retain(
        const BusyMarkClipboardCapture(
          kind: BusyMarkClipboardContentKind.text,
          text: 'Short',
        ),
      );
      history.retain(
        BusyMarkClipboardCapture(
          kind: BusyMarkClipboardContentKind.image,
          imageDisplayName: 'Clipboard image.png',
          imageMimeType: 'image/png',
          imageBytes: base64Decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
          ),
        ),
      );
      history.retain(
        const BusyMarkClipboardCapture(
          kind: BusyMarkClipboardContentKind.richText,
          text: 'Introduction\n\nUse visible tags.\nFirst item',
          sourceText: source,
          origin: BusyMarkClipboardOrigin(
            documentId: 'introduction',
            documentName: 'Introduction.md',
            documentPath: '/workspace/Introduction.md',
          ),
        ),
      );
      container
          .read(clipboardInsertionRegistryProvider)
          .register(_PanelInsertionTarget());
      await _pumpPanel(
        tester,
        container,
        size: const Size(250, 600),
        textScaler: TextScaler.linear(2),
      );

      expect(find.byType(TextField), findsNothing);
      expect(find.text('Clipboard History'), findsOneWidget);
      final rows = find.byWidgetPredicate(
        (widget) => widget is BusyMarkSidebarRecordRow,
      );
      expect(rows, findsNWidgets(4));
      expect({
        for (var index = 0; index < 4; index++)
          tester.getSize(rows.at(index)).height,
      }, hasLength(1));
      final visible = container
          .read(clipboardHistoryControllerProvider)
          .visible;
      final material = MaterialLocalizations.of(tester.element(rows.first));
      for (final (index, payload) in visible.indexed) {
        final row = tester.widget<BusyMarkSidebarRecordRow>(rows.at(index));
        expect(row.density, BusyMarkRecordDensity.comfortable);
        final local = payload.acquiredAt.toLocal();
        final date = material.formatShortDate(local);
        final time = material.formatTimeOfDay(TimeOfDay.fromDateTime(local));
        expect(
          row.subtitle,
          index == 0
              ? '$date $time · Current clipboard from another application'
              : '$date $time',
        );
      }
      final row = tester.widget<BusyMarkSidebarRecordRow>(rows.at(1));
      expect(row.title, source);
      expect(row.content, isNull);
      expect(row.tooltip, contains('Copied from Introduction.md'));
      expect(row.tooltip, contains('/workspace/Introduction.md'));
      final preview = tester.widget<Text>(find.text(source));
      expect(preview.maxLines, 1);
      expect(preview.strutStyle?.forceStrutHeight, isTrue);
      expect(row.semanticsLabel, startsWith('Rich text\n'));
      expect(find.text('Copied from Introduction.md'), findsNothing);
      expect(find.text('/workspace/Introduction.md'), findsNothing);
      expect(row.semanticsLabel, contains('/workspace/Introduction.md'));
      expect(
        find.text(AppLocalizationsEn().clipboardDestination('Target.md')),
        findsNothing,
      );
    },
  );

  testWidgets('large records use a short preview and do not create a tooltip', (
    tester,
  ) async {
    final largeSource = List.filled(
      4000,
      'A long clipboard payload must stay in the row preview.',
    ).join('\n');
    final container = _container();
    container
        .read(clipboardHistoryControllerProvider.notifier)
        .retain(
          BusyMarkClipboardCapture(
            kind: BusyMarkClipboardContentKind.text,
            text: largeSource,
            sourceText: largeSource,
          ),
        );
    await _pumpPanel(tester, container);

    final row = tester.widget<BusyMarkSidebarRecordRow>(
      find.byWidgetPredicate((widget) => widget is BusyMarkSidebarRecordRow),
    );
    expect(row.tooltip, isNull);
    final preview = tester.widget<Text>(
      find.textContaining('A long clipboard payload'),
    );
    expect(preview.maxLines, 1);
    expect(preview.data!.length, lessThan(largeSource.length));
    expect(largeSource, startsWith(preview.data!));
    expect(row.subtitle, isNot(startsWith('Text')));
  });

  testWidgets(
    'header owns the trailing management menu and preserves refresh and clear',
    (tester) async {
      final clipboard = _PanelClipboard(
        const RichClipboardData(text: 'current system clipboard'),
      );
      final container = _container(clipboard: clipboard);
      container
          .read(clipboardHistoryControllerProvider.notifier)
          .retain(
            const BusyMarkClipboardCapture(
              kind: BusyMarkClipboardContentKind.text,
              text: 'retained item',
              sourceText: 'retained item',
            ),
          );
      await _pumpPanel(tester, container, locale: const Locale('ar'));

      final actions = find.byKey(
        const ValueKey('clipboard-history-actions-menu'),
      );
      final title = find.text(
        AppLocalizations.of(
          tester.element(find.byType(ClipboardHistoryPanel)),
        ).clipboardHistory,
      );
      final panelContext = tester.element(find.byType(ClipboardHistoryPanel));
      final refreshLabel = MaterialLocalizations.of(
        panelContext,
      ).refreshIndicatorSemanticLabel;
      final l10n = AppLocalizations.of(panelContext);
      expect(actions, findsOneWidget);
      expect(
        tester.getCenter(actions).dx,
        lessThan(tester.getCenter(title).dx),
      );
      expect(find.byTooltip(refreshLabel), findsNothing);

      final readsBeforeRefresh = clipboard.readCalls;
      await tester.tap(actions);
      await tester.pumpAndSettle();
      expect(_menus.contains(refreshLabel), isTrue);
      expect(_menus.contains(l10n.clipboardClearAll), isTrue);
      await _menus.choose(refreshLabel);
      await tester.pumpAndSettle();
      expect(clipboard.readCalls, readsBeforeRefresh + 1);

      await tester.tap(actions);
      await tester.pumpAndSettle();
      await _menus.choose(l10n.clipboardClearAll);
      await tester.pumpAndSettle();
      expect(
        container.read(clipboardHistoryControllerProvider).entries,
        isEmpty,
      );
    },
  );

  testWidgets('keyboard navigation keeps the selected history entry visible', (
    tester,
  ) async {
    final container = _container();
    final history = container.read(clipboardHistoryControllerProvider.notifier);
    for (var index = 0; index < 24; index++) {
      history.retain(
        BusyMarkClipboardCapture(
          kind: BusyMarkClipboardContentKind.text,
          text: 'entry $index',
          sourceText: 'entry $index',
        ),
      );
    }
    container
        .read(clipboardInsertionRegistryProvider)
        .register(_PanelInsertionTarget());
    await _pumpPanel(tester, container);

    expect(
      find.byWidgetPredicate((widget) => widget is BusyMarkSidebarRecordRow),
      findsWidgets,
    );
    await tester.tap(find.text('entry 23').first);
    await tester.pump();
    for (var index = 0; index < 14; index++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
    }

    final selected = find.text('entry 9').first;
    expect(find.text('entry 9'), findsWidgets);
    final selectedRect = tester.getRect(selected);
    final listRect = tester.getRect(
      find.byKey(const ValueKey('clipboard-history-list')),
    );
    expect(selectedRect.top, greaterThanOrEqualTo(listRect.top));
    expect(selectedRect.bottom, lessThanOrEqualTo(listRect.bottom));
    final before = container
        .read(clipboardHistoryControllerProvider)
        .entries
        .map((entry) => entry.id)
        .toList();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.f10);
    expect(_menus.isOpen, isTrue, reason: 'GTK opens on keydown');
    await tester.sendKeyUpEvent(LogicalKeyboardKey.f10);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    expect(_menus.contains('Paste'), isTrue);
    expect(_menus.contains('Remove'), isTrue);
    expect(
      container
          .read(clipboardHistoryControllerProvider)
          .entries
          .map((entry) => entry.id),
      before,
    );
    _menus.close();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
    await tester.pump();
    await _menus.choose('Remove');
    expect(
      container
          .read(clipboardHistoryControllerProvider)
          .entries
          .any((entry) => entry.text == 'entry 9'),
      isFalse,
    );
    expect(
      container.read(clipboardHistoryControllerProvider).entries.length,
      before.length - 1,
    );
  });

  testWidgets(
    'Delete and Enter on a focused menu never delete or paste a list entry',
    (tester) async {
      final container = _container();
      container
          .read(clipboardHistoryControllerProvider.notifier)
          .retain(
            const BusyMarkClipboardCapture(
              kind: BusyMarkClipboardContentKind.text,
              text: 'retained entry',
              sourceText: 'retained entry',
            ),
          );
      await _pumpPanel(tester, container);

      await tester.tap(
        find.byKey(const ValueKey('clipboard-history-actions-menu')),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      await tester.pump();
      expect(
        container.read(clipboardHistoryControllerProvider).entries,
        hasLength(1),
      );
    },
  );

  testWidgets('unsupported payload disables paste for the destination', (
    tester,
  ) async {
    final container = _container();
    container
        .read(clipboardHistoryControllerProvider.notifier)
        .retain(
          BusyMarkClipboardCapture(
            kind: BusyMarkClipboardContentKind.image,
            imageBytes: Uint8List.fromList([1, 2, 3]),
            imageMimeType: 'image/png',
            imageDisplayName: 'image.png',
          ),
        );
    container
        .read(clipboardInsertionRegistryProvider)
        .register(_PanelInsertionTarget(supportImages: false));
    await _pumpPanel(tester, container);

    expect(
      find.byWidgetPredicate(
        (widget) => widget is IconButton && widget.tooltip == 'Paste',
      ),
      findsNothing,
    );
    await _openEntryActions(tester);
    expect(_menus.contains('Paste'), isTrue);
    expect(_menus.enabled('Paste'), isFalse);
    expect(_menus.contains('Paste as Plain Text'), isFalse);
  });

  testWidgets('double-clicking a shared history row pastes the item', (
    tester,
  ) async {
    final container = _container();
    container
        .read(clipboardHistoryControllerProvider.notifier)
        .retain(
          const BusyMarkClipboardCapture(
            kind: BusyMarkClipboardContentKind.text,
            text: 'double-click item',
            sourceText: 'double-click item',
          ),
        );
    final target = _PanelInsertionTarget();
    container.read(clipboardInsertionRegistryProvider).register(target);
    await _pumpPanel(tester, container);

    final rowTitle = find.text('double-click item').first;
    await tester.tap(rowTitle);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(rowTitle);
    await tester.pumpAndSettle();

    expect(target.pasteCalls, 1);
    expect(target.lastPlainText, isFalse);
  });

  testWidgets(
    'plain-text paste remains enabled when rich paste is unavailable',
    (tester) async {
      final container = _container();
      container
          .read(clipboardHistoryControllerProvider.notifier)
          .retain(
            const BusyMarkClipboardCapture(
              kind: BusyMarkClipboardContentKind.richText,
              text: 'Readable fallback',
              sourceText: '**Readable fallback**',
            ),
          );
      final target = _PanelInsertionTarget(
        normalPasteAvailable: false,
        plainTextPasteAvailable: true,
      );
      container.read(clipboardInsertionRegistryProvider).register(target);
      await _pumpPanel(tester, container);

      await _openEntryActions(tester);
      expect(_menus.contains('Paste'), isTrue);
      expect(_menus.enabled('Paste'), isFalse);
      await _menus.choose('Paste as Plain Text');
      await tester.pump();
      expect(target.pasteCalls, 1);
      expect(target.lastPlainText, isTrue);
    },
  );

  testWidgets('source-only payload has no plain-text action', (tester) async {
    final container = _container();
    container
        .read(clipboardHistoryControllerProvider.notifier)
        .retain(
          const BusyMarkClipboardCapture(
            kind: BusyMarkClipboardContentKind.text,
            sourceText: '**source only**',
          ),
        );
    container
        .read(clipboardInsertionRegistryProvider)
        .register(_PanelInsertionTarget());
    await _pumpPanel(tester, container);

    await _openEntryActions(tester);
    expect(_menus.contains('Paste as Plain Text'), isFalse);
  });

  testWidgets('image exposes plain paste only with real text', (tester) async {
    final container = _container();
    container
        .read(clipboardHistoryControllerProvider.notifier)
        .retain(
          BusyMarkClipboardCapture(
            kind: BusyMarkClipboardContentKind.image,
            text: 'image alternative',
            imageBytes: Uint8List.fromList([1, 2, 3]),
            imageMimeType: 'image/png',
          ),
        );
    final target = _PanelInsertionTarget();
    container.read(clipboardInsertionRegistryProvider).register(target);
    await _pumpPanel(tester, container);

    await _openEntryActions(tester);
    await _menus.choose('Paste as Plain Text');
    await tester.pump();
    expect(target.lastPlainText, isTrue);
  });

  testWidgets('failed insertion reports visible feedback', (tester) async {
    final container = _container();
    container
        .read(clipboardHistoryControllerProvider.notifier)
        .retain(
          const BusyMarkClipboardCapture(
            kind: BusyMarkClipboardContentKind.text,
            text: 'stale item',
            sourceText: 'stale item',
          ),
        );
    final target = _PanelInsertionTarget(
      result: ClipboardPasteResult.unsupported,
    );
    container.read(clipboardInsertionRegistryProvider).register(target);
    await _pumpPanel(tester, container);

    await _openEntryActions(tester);
    await _menus.choose('Paste');
    await tester.pump(const Duration(milliseconds: 200));
    expect(target.pasteCalls, 1);
    expect(
      find.text(AppLocalizationsEn().clipboardUnavailable),
      findsOneWidget,
    );
  });

  testWidgets('cancelled insertion is terminal without an error toast', (
    tester,
  ) async {
    final container = _container();
    container
        .read(clipboardHistoryControllerProvider.notifier)
        .retain(
          const BusyMarkClipboardCapture(
            kind: BusyMarkClipboardContentKind.text,
            text: 'cancelled item',
          ),
        );
    final target = _PanelInsertionTarget(
      result: ClipboardPasteResult.cancelled,
    );
    container.read(clipboardInsertionRegistryProvider).register(target);
    await _pumpPanel(tester, container);

    await _openEntryActions(tester);
    await _menus.choose('Paste');
    await tester.pump(const Duration(milliseconds: 200));
    expect(target.pasteCalls, 1);
    expect(find.text(AppLocalizationsEn().clipboardUnavailable), findsNothing);
  });

  testWidgets(
    'current external HTML is transient until panel insertion and remains reusable',
    (tester) async {
      const html =
          '<h1>External</h1><p><b>Bold</b> and '
          '<a href="https://example.com">linked</a></p><ul><li>Item</li></ul>';
      final clipboard = _PanelClipboard(
        const RichClipboardData(
          text: 'External\nBold and linked\nItem',
          html: html,
          generation: 21,
        ),
      );
      final container = _container(clipboard: clipboard);
      final history = container.read(
        clipboardHistoryControllerProvider.notifier,
      );
      final target = _PanelInsertionTarget(
        onInserted: history.retainCurrentAfterPaste,
      );
      container.read(clipboardInsertionRegistryProvider).register(target);
      await _pumpPanel(tester, container);
      expect(
        container.read(clipboardHistoryControllerProvider).entries,
        isEmpty,
      );

      await _openEntryActions(tester);
      await _menus.choose('Paste');
      await tester.pumpAndSettle();
      expect(target.payloads.single.html, html);
      expect(target.lastPlainText, isFalse);
      expect(
        container.read(clipboardHistoryControllerProvider).entries,
        hasLength(1),
      );
      expect(
        container.read(clipboardHistoryControllerProvider).entries.single.html,
        html,
      );

      clipboard.value = const RichClipboardData(
        text: 'Replacement clipboard',
        generation: 22,
      );
      await container
          .read(clipboardHistoryControllerProvider.notifier)
          .refreshCurrentClipboard();
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      await _openEntryActions(tester, index: 1);
      await _menus.choose('Paste');
      await tester.pumpAndSettle();
      expect(target.payloads, hasLength(2));
      expect(target.payloads.last.html, html);
    },
  );

  testWidgets(
    'failed current-item paste is not retained and plain paste stays explicit',
    (tester) async {
      final clipboard = _PanelClipboard(
        const RichClipboardData(
          text: 'Readable fallback',
          html: '<p><strong>Rich source</strong></p>',
          generation: 23,
        ),
      );
      final container = _container(clipboard: clipboard);
      final failed = _PanelInsertionTarget(
        result: ClipboardPasteResult.staleTarget,
      );
      container.read(clipboardInsertionRegistryProvider).register(failed);
      await _pumpPanel(tester, container);

      await _openEntryActions(tester);
      await _menus.choose('Paste');
      await tester.pumpAndSettle();
      expect(
        container.read(clipboardHistoryControllerProvider).entries,
        isEmpty,
      );

      final successful = _PanelInsertionTarget(
        onInserted: container
            .read(clipboardHistoryControllerProvider.notifier)
            .retainCurrentAfterPaste,
      );
      container.read(clipboardInsertionRegistryProvider).register(successful);
      await tester.pump();
      await _openEntryActions(tester);
      await _menus.choose('Paste as Plain Text');
      await tester.pumpAndSettle();
      expect(successful.lastPlainText, isTrue);
      expect(successful.payloads.single.text, 'Readable fallback');
      expect(
        container.read(clipboardHistoryControllerProvider).entries,
        hasLength(1),
      );
      expect(
        container.read(clipboardHistoryControllerProvider).entries.single.html,
        '<p><strong>Rich source</strong></p>',
      );
    },
  );

  testWidgets('successful external paste retains after the panel is disposed', (
    tester,
  ) async {
    final clipboard = _PanelClipboard(
      const RichClipboardData(text: 'delayed external', generation: 24),
    );
    final container = _container(clipboard: clipboard);
    final result = Completer<ClipboardPasteResult>();
    final target = _PanelInsertionTarget(
      resultFuture: result.future,
      onInserted: container
          .read(clipboardHistoryControllerProvider.notifier)
          .retainCurrentAfterPaste,
    );
    container.read(clipboardInsertionRegistryProvider).register(target);
    await _pumpPanel(tester, container);

    await _openEntryActions(tester);
    await _menus.choose('Paste');
    await tester.pump();
    expect(target.pasteCalls, 1);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SizedBox()),
      ),
    );
    result.complete(ClipboardPasteResult.inserted);
    await tester.pump();

    expect(
      container.read(clipboardHistoryControllerProvider).entries.single.text,
      'delayed external',
    );
  });

  testWidgets('plain source and Editor copies stay text and de-duplicate', (
    tester,
  ) async {
    final clipboard = _PanelClipboard(
      const RichClipboardData(
        text: 'source selection',
        sourceText: 'source selection',
        generation: 25,
      ),
    );
    final container = _container(clipboard: clipboard);
    final history = container.read(clipboardHistoryControllerProvider.notifier);
    history.retain(
      const BusyMarkClipboardCapture(
        kind: BusyMarkClipboardContentKind.text,
        text: 'source selection',
        sourceText: 'source selection',
      ),
    );
    await _pumpPanel(tester, container);

    for (final (index, value) in [
      'source selection',
      'Editor plain-text selection',
    ].indexed) {
      if (index > 0) {
        history.clear();
        clipboard.value = RichClipboardData(
          text: value,
          sourceText: value,
          generation: 25 + index,
        );
        history.retain(
          BusyMarkClipboardCapture(
            kind: BusyMarkClipboardContentKind.text,
            text: value,
            sourceText: value,
          ),
        );
        await history.refreshCurrentClipboard();
        await tester.pump();
      }
      expect(
        container
            .read(clipboardHistoryControllerProvider)
            .currentClipboard!
            .kind,
        BusyMarkClipboardContentKind.text,
      );
      expect(
        find.byWidgetPredicate((widget) => widget is BusyMarkSidebarRecordRow),
        findsOneWidget,
      );
    }
  });
}

Future<void> _openEntryActions(WidgetTester tester, {int index = 0}) async {
  final rows = find.descendant(
    of: find.byKey(const ValueKey('clipboard-history-list')),
    matching: find.byWidgetPredicate(
      (widget) => widget is BusyMarkSidebarRecordRow,
    ),
  );
  expect(rows, findsWidgets);
  expect(
    find.descendant(
      of: rows,
      matching: find.byTooltip(AppLocalizationsEn().actions),
    ),
    findsNothing,
  );
  await tester.tap(rows.at(index), buttons: kSecondaryMouseButton);
  await tester.pumpAndSettle();
  expect(_menus.packets, isNotEmpty);
}

ProviderContainer _container({RichClipboardService? clipboard}) {
  final container = ProviderContainer(
    overrides: [
      localSettingsStoreProvider.overrideWithValue(_MemorySettingsStore()),
      richClipboardServiceProvider.overrideWithValue(
        clipboard ?? _EmptyClipboard(),
      ),
      clipboardAssetInputServiceProvider.overrideWithValue(_EmptyAssetInput()),
    ],
  );
  addTearDown(container.dispose);
  container.read(clipboardHistoryControllerProvider.notifier);
  return container;
}

Future<void> _pumpPanel(
  WidgetTester tester,
  ProviderContainer container, {
  Locale? locale,
  Size size = const Size(600, 600),
  TextScaler textScaler = TextScaler.noScaling,
  Future<void> Function(
    ClipboardDocumentAction,
    List<BusyMarkClipboardPayload>,
  )?
  home,
}) async {
  _menus = NativeMenuProbe(tester);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: busyMarkLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: textScaler),
          child: BusyMarkToastOverlay(child: child!),
        ),
        theme: buildBusyMarkTheme(
          brightness: Brightness.light,
          accentColor: Colors.blue,
        ),
        home: Scaffold(body: ClipboardHistoryPanel(onDocumentAction: home)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _PanelInsertionTarget
    implements
        BusyMarkClipboardInsertionTarget,
        BusyMarkClipboardInsertionCapabilities {
  _PanelInsertionTarget({
    this.supportImages = true,
    this.normalPasteAvailable,
    this.plainTextPasteAvailable,
    this.result = ClipboardPasteResult.inserted,
    this.resultFuture,
    this.onInserted,
  });

  final bool supportImages;
  final bool? normalPasteAvailable;
  final bool? plainTextPasteAvailable;
  final ClipboardPasteResult result;
  final Future<ClipboardPasteResult>? resultFuture;
  final ValueChanged<BusyMarkClipboardPayload>? onInserted;
  int pasteCalls = 0;
  bool? lastPlainText;
  final payloads = <BusyMarkClipboardPayload>[];

  @override
  String get documentId => 'panel-target';

  @override
  String get documentName => 'Target.md';

  @override
  String? get documentPath => '/workspace/Target.md';

  @override
  bool get editable => true;

  @override
  bool canPaste(
    BusyMarkClipboardPayload payload, {
    required BusyMarkPasteMode mode,
  }) {
    final configured = mode == BusyMarkPasteMode.plainText
        ? plainTextPasteAvailable
        : normalPasteAvailable;
    if (configured != null) return configured;
    if (mode == BusyMarkPasteMode.plainText) {
      return payload.hasPlainTextRepresentation;
    }
    return supportImages || payload.kind != BusyMarkClipboardContentKind.image;
  }

  @override
  Future<ClipboardPasteResult> paste(
    BusyMarkClipboardPayload payload, {
    required BusyMarkPasteMode mode,
  }) async {
    pasteCalls++;
    lastPlainText = mode == BusyMarkPasteMode.plainText;
    payloads.add(payload);
    final outcome = await (resultFuture ?? Future.value(result));
    if (outcome == ClipboardPasteResult.inserted) onInserted?.call(payload);
    return outcome;
  }

  @override
  void requestEditorFocus() {}
}

class _MemorySettingsStore implements LocalSettingsStore {
  Map<String, Object?> value = {};

  @override
  Future<Map<String, Object?>> load() async => value;

  @override
  Future<void> save(Map<String, Object?> json) async => value = json;
}

class _EmptyClipboard extends RichClipboardService {
  _EmptyClipboard()
    : super(channel: const MethodChannel('busymark.test/panel-clipboard'));

  @override
  Future<RichClipboardData> read({bool plainTextOnly = false}) async =>
      const RichClipboardData();
}

class _PanelClipboard extends RichClipboardService {
  _PanelClipboard(this.value)
    : super(
        channel: const MethodChannel('busymark.test/current-panel-clipboard'),
      );

  RichClipboardData value;
  int readCalls = 0;

  @override
  Future<RichClipboardData> read({bool plainTextOnly = false}) async {
    readCalls++;
    return value;
  }
}

class _EmptyAssetInput extends AssetInputService {
  _EmptyAssetInput()
    : super(channel: const MethodChannel('busymark.test/panel-assets'));

  @override
  Future<List<String>> readClipboardImageFiles() async => const [];

  @override
  Future<Uint8List?> readClipboardImagePng() async => null;
}
