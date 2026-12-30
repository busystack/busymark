import 'package:busymark/src/app/app_theme.dart';
import 'package:busymark/src/app/busymark_design.dart';
import 'package:busymark/src/app/localization.dart';
import 'package:busymark/src/bookmarks/bookmark.dart';
import 'package:busymark/src/core/diagnostic.dart';
import 'package:busymark/src/core/source_span.dart';
import 'package:busymark/src/document/document_origin.dart';
import 'package:busymark/src/editor/editor_markers.dart';
import 'package:busymark/src/editor/source/source_editor.dart';
import 'package:busymark/src/editor/source/source_gutter.dart';
import 'package:busymark/src/editor/source_highlighter.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_editor.dart';
import 'package:busymark/src/markdown/markdown_parser.dart';
import 'package:busymark/src/markup/writerside_editing_adapter.dart';
import 'package:busymark/src/shell/bookmark_indicators.dart';
import 'package:busymark/src/text/source_search.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yaru/yaru.dart';

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: busyMarkLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SizedBox(width: 480, height: 550, child: child)),
);

EditorMarkers _markers(String text, List<int> offsets) {
  final lines = <int, Set<int>>{};
  for (final offset in offsets) {
    final n = '\n'.allMatches(text.substring(0, offset)).length + 1;
    (lines[n] ??= {}).add(offset);
  }
  Widget button(int n) => SizedBox.square(
    key: ValueKey('mark-$n'),
    dimension: 14,
    child: const ColoredBox(color: Color(0xff4080a0)),
  );
  return EditorMarkers(
    source: text,
    offsets: offsets,
    positionsByLine: lines,
    byLine: (n) => lines.containsKey(n) ? button(n) : null,
    buildForOffsets: (items) => button(items.first),
  );
}

// Inspect the actual canvas commands in global coordinates. Checking only
// the model offsets misses both misplaced and absent painted markers.
List<Offset> _pointers(WidgetTester tester, {required bool source}) {
  final result = <Offset>[];
  for (final element in find.byType(CustomPaint).evaluate()) {
    final widget = element.widget as CustomPaint;
    final painter = source ? widget.foregroundPainter : widget.painter;
    final type = source ? '_SourceTextPainter' : '_SpellingUnderlinePainter';
    if (painter == null || painter.runtimeType.toString() != type) continue;
    final box = element.renderObject! as RenderBox;
    final canvas = TestRecordingCanvas();
    painter.paint(canvas, box.size);
    for (final call in canvas.invocations) {
      if (call.invocation.memberName != #drawPath) continue;
      final path = call.invocation.positionalArguments.first as Path;
      result.add(box.localToGlobal(path.getBounds().topCenter));
    }
  }
  return result;
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets(
      'Bookmark indicator paints flat pointer and keyboard states ($brightness)',
      (tester) async {
        final item = Bookmark(
          BookmarkTarget.remote(
            NextcloudNoteReference(accountId: 'work', localId: 'memo'),
          ),
          'Plan',
        );
        final theme = buildBusyMarkTheme(
          brightness: brightness,
          accentColor: ThemeData().colorScheme.primary,
        );
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: theme,
              localizationsDelegates: busyMarkLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: Center(
                  child: BookmarkIndicator([(list: 'General', item: item)]),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final marker = find.byType(BookmarkIndicator);
        expect(Theme.of(tester.element(marker)).brightness, brightness);
        final rect = tester.getRect(marker);
        expect(rect.size, const Size.square(BusyMarkSizes.sidebarTreeControl));
        final colors = BusyMarkSurfaceColors.of(tester.element(marker));
        // Inspect the button surface after Yaru has merged its default style.
        Material surface() => tester.widget<Material>(
          find.descendant(of: marker, matching: find.byType(Material)),
        );
        Color? focusColor() => tester
            .widget<YaruFocusBorder>(
              find.descendant(
                of: marker,
                matching: find.byType(YaruFocusBorder),
              ),
            )
            .borderColor;
        final button = tester.widget<IconButton>(
          find.descendant(of: marker, matching: find.byType(IconButton)),
        );
        expect(button.tooltip, contains(item.name));
        expect(button.style!.splashFactory, NoSplash.splashFactory);
        expect(surface().color, BusyMarkLinuxPalette.transparent);
        expect(
          surface().shape,
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(BusyMarkRadius.sm),
          ),
        );
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(rect.center);
        await tester.pumpAndSettle();
        expect(surface().color, colors.controlHover);
        await mouse.down(rect.center);
        await tester.pumpAndSettle();
        expect(surface().color, colors.controlActive);
        expect(focusColor()!.a, 0);
        expect(tester.getRect(marker), rect);
        await mouse.cancel();
        await mouse.moveTo(Offset.zero);
        await tester.pumpAndSettle();
        expect(surface().color, BusyMarkLinuxPalette.transparent);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(focusColor(), BusyMarkFocusStyle.color(theme.colorScheme));
        expect(tester.getRect(marker), rect);
      },
    );
  }

  for (final language in ['en', 'ar']) {
    testWidgets(
      'Consolidated bookmark choices anchor, scroll and restore focus ($language)',
      (tester) async {
        const window = Size(380, 560);
        tester.view.physicalSize = window;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final target = BookmarkTarget.remote(
          NextcloudNoteReference(accountId: 'work', localId: 'memo'),
        );
        const count = 32;
        var outsideTaps = 0;
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              locale: Locale(language),
              localizationsDelegates: busyMarkLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => outsideTaps++,
                  child: Align(
                    alignment: AlignmentDirectional.bottomEnd,
                    child: BookmarkIndicator([
                      for (var i = 0; i < count; i++)
                        (
                          list: 'List $i',
                          item: Bookmark(target, 'Bookmark $i'),
                        ),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final indicator = find.byType(BookmarkIndicator);
        final focus = tester
            .widget<BusyMarkCompactIconButton>(
              find.descendant(
                of: indicator,
                matching: find.byType(BusyMarkCompactIconButton),
              ),
            )
            .focusNode!;
        final anchor = tester.getRect(indicator);
        final chooser = find.byType(ListView);
        final details = find.byType(BusyMarkDialogShell);
        final first = find.widgetWithText(BusyMarkActionRow, 'Bookmark 0');

        Future<void> press(LogicalKeyboardKey key) async {
          await tester.sendKeyEvent(key);
          await tester.pumpAndSettle();
        }

        await tester.tap(indicator);
        await tester.pumpAndSettle();
        expect(details, findsNothing);
        expect(tester.getRect(indicator), anchor);
        final bounds = tester.getRect(chooser);
        expect(bounds.bottom, lessThanOrEqualTo(anchor.top));
        expect(bounds.left, greaterThanOrEqualTo(0));
        expect(bounds.right, lessThanOrEqualTo(window.width));
        expect(bounds.height, lessThanOrEqualTo(window.height / 3 + 0.001));
        final chevron = find.descendant(
          of: first,
          matching: find.byIcon(
            language == 'ar' ? YaruIcons.go_previous : YaruIcons.go_next,
          ),
        );
        expect(chevron, findsOneWidget);
        final chevronX = tester.getCenter(chevron).dx;
        final textX = tester.getCenter(find.text('Bookmark 0')).dx;
        expect(
          chevronX,
          language == 'ar' ? lessThan(textX) : greaterThan(textX),
        );
        expect(
          find.descendant(of: first, matching: find.text('List 0')),
          findsOneWidget,
        );

        tester.view.physicalSize = const Size(290, 460);
        await tester.pumpAndSettle();
        final resized = tester.getRect(chooser);
        expect(
          resized.bottom,
          lessThanOrEqualTo(tester.getRect(indicator).top),
        );
        expect(resized.right, lessThanOrEqualTo(290));
        tester.view.physicalSize = window;
        await tester.pumpAndSettle();

        // Enter on the popover itself has no default selection.
        await press(LogicalKeyboardKey.enter);
        expect(details, findsNothing);
        expect(chooser, findsOneWidget);
        await press(LogicalKeyboardKey.escape);
        expect(chooser, findsNothing);
        expect(focus.hasPrimaryFocus, isTrue);

        await press(LogicalKeyboardKey.enter);
        await tester.tapAt(const Offset(190, 30));
        await tester.pumpAndSettle();
        expect(chooser, findsNothing);
        expect(outsideTaps, 0);
        expect(focus.hasPrimaryFocus, isTrue);

        await press(LogicalKeyboardKey.enter);
        await press(LogicalKeyboardKey.arrowDown);
        await press(LogicalKeyboardKey.arrowDown);
        await press(LogicalKeyboardKey.enter);
        expect(chooser, findsNothing);
        expect(
          find.descendant(of: details, matching: find.text('Bookmark 1')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: details, matching: find.text('List 1')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: details,
            matching: find.byType(BusyMarkMenuButton<int>),
          ),
          findsNothing,
        );
        await press(LogicalKeyboardKey.escape);
        expect(focus.hasPrimaryFocus, isTrue);

        await press(LogicalKeyboardKey.enter);
        for (var i = 0; i < count; i++) {
          await press(LogicalKeyboardKey.arrowDown);
          final row = FocusManager.instance.primaryFocus?.context
              ?.findAncestorWidgetOfExactType<BusyMarkActionRow>();
          expect(row?.title, 'Bookmark $i');
          expect(find.text('Bookmark $i').hitTestable(), findsOneWidget);
        }
        final last = find.text('Bookmark ${count - 1}');
        await press(LogicalKeyboardKey.enter);
        expect(chooser, findsNothing);
        expect(find.descendant(of: details, matching: last), findsOneWidget);
      },
    );

    testWidgets('Bookmark chooser wraps similar long labels ($language)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(290, 570);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final target = BookmarkTarget.remote(
        NextcloudNoteReference(accountId: 'work', localId: 'memo'),
      );
      const names = [
        'Documentation release checklist for publication · Approved',
        'Documentation release checklist for publication · Needs revision',
      ];
      const lists = [
        'Technical writing team review queue · Active',
        'Technical writing team review queue · Archived',
      ];
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: Locale(language),
            localizationsDelegates: busyMarkLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.5)),
              child: child!,
            ),
            home: Scaffold(
              body: Center(
                child: BookmarkIndicator([
                  for (var i = 0; i < names.length; i++)
                    (list: lists[i], item: Bookmark(target, names[i])),
                ]),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(BookmarkIndicator));
      await tester.pumpAndSettle();

      final chooser = find.byType(ListView);
      final scrollable = find.descendant(
        of: chooser,
        matching: find.byType(Scrollable),
      );
      for (final label in [names.first, lists.first, names.last, lists.last]) {
        final text = find.descendant(of: chooser, matching: find.text(label));
        await tester.scrollUntilVisible(text, 45, scrollable: scrollable);
        await tester.pumpAndSettle();
        expect(text.hitTestable(), findsOneWidget);
        final paragraph = tester.renderObject<RenderParagraph>(text);
        expect(paragraph.didExceedMaxLines, isFalse, reason: label);
        final boxes = paragraph.getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: label.length),
        );
        expect(boxes.map((box) => box.top).toSet(), hasLength(greaterThan(1)));
      }
      await tester.ensureVisible(find.text(names.last));
      await tester.pumpAndSettle();
      await tester.tap(find.text(names.last));
      await tester.pumpAndSettle();
      final details = find.byType(BusyMarkDialogShell);
      expect(
        find.descendant(of: details, matching: find.text(names.last)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: details, matching: find.text(lists.last)),
        findsOneWidget,
      );
    });

    testWidgets(
      'Bookmark Details wraps long values and has a native close button ($language)',
      (tester) async {
        tester.view.physicalSize = const Size(470, 610);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final list = 'Release planning ' * 8;
        final item = Bookmark(
          BookmarkTarget.remote(
            NextcloudNoteReference(accountId: 'work', localId: 'memo'),
          ),
          'A long bookmark title ' * 6,
          description: 'Full text without an ellipsis. ' * 12,
        );
        final old = Bookmark.fromJson(
          item.toJson()
            ..remove('createdAt')
            ..remove('updatedAt'),
        );
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              locale: Locale(language),
              localizationsDelegates: busyMarkLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.5)),
                child: child!,
              ),
              home: Scaffold(
                body: Center(
                  child: BookmarkIndicator([(list: list, item: old)]),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byType(BookmarkIndicator));
        await tester.pumpAndSettle();
        final l = tester.element(find.byType(BusyMarkDialogShell)).l10n;
        expect(find.byType(EditableText), findsNothing);
        expect(find.text(l.bookmarkDateUnknown), findsNWidgets(2));
        for (final value in [item.name, item.description, list]) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.text(value),
          );
          expect(paragraph.didExceedMaxLines, isFalse);
          expect(paragraph.maxLines, isNull);
        }
        await tester.ensureVisible(find.text(l.bookmarkUpdated));
        await tester.pumpAndSettle();
        expect(find.text(l.bookmarkUpdated).hitTestable(), findsOneWidget);
        await tester.tap(find.byType(YaruWindowControl));
        await tester.pumpAndSettle();
        expect(find.byType(BusyMarkDialogShell), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final wrap in [false, true]) {
    testWidgets(
      'Source keeps gutter, wrap and scroll geometry when marks change (wrap=$wrap)',
      (tester) async {
        final source = 'Start ${'long line ' * 7}end\nSecond';
        final marks = _markers(source, [13, 18, 18]);
        Future<void> render(EditorMarkers? value) async {
          await tester.pumpWidget(
            _app(
              BusyMarkSourceEditor(
                text: source,
                language: SourceSyntaxLanguage.markdown,
                filePath: '/doc.md',
                diagnostics: const [],
                editorFontSize: 14,
                wordWrap: wrap,
                searchActive: false,
                searchOptions: const SourceSearchOptions(),
                onChanged: (_, _) {},
                onOpenSearch: () {},
                onCloseSearch: () {},
                markers: value,
              ),
            ),
          );
          await tester.pumpAndSettle();
        }

        await render(null);
        final controller =
            tester.widget<TextField>(find.byType(TextField)).controller!
                as BusyMarkSourceEditingController;
        final scroll = tester
            .widget<SingleChildScrollView>(
              find.byKey(const ValueKey('source-horizontal-scroll-view')),
            )
            .controller!;
        if (!wrap) {
          scroll.jumpTo(90);
          await tester.pumpAndSettle();
          expect(scroll.offset, 90);
        }
        final gutter = find.byType(BusyMarkSourceGutter);
        final original = tester.getRect(gutter);
        expect(original.width, BusyMarkSizes.sourceGutterWidth);
        expect(
          tester
              .getCenter(find.descendant(of: gutter, matching: find.text('1')))
              .dx,
          original.center.dx,
        );
        final text = find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText() == controller.text,
        );
        List<Object> geometry() => [
          tester.getRect(gutter),
          for (final n in ['1', '2'])
            tester.getRect(find.descendant(of: gutter, matching: find.text(n))),
          tester.getRect(text),
          tester.getRect(find.byType(EditableText)),
          scroll.offset,
          scroll.position.maxScrollExtent,
        ];
        final before = geometry();
        await render(marks);
        expect(geometry(), before);
        expect(find.byKey(const ValueKey('mark-1')), findsOneWidget);
        final paragraph = tester.renderObject<RenderParagraph>(text);
        expect(_pointers(tester, source: true), [
          for (final index in [13, 18])
            paragraph.localToGlobal(
              paragraph.getOffsetForCaret(
                TextPosition(offset: index),
                Rect.zero,
              ),
            ),
        ]);
        expect(controller.fullText, source);
        await render(null);
        expect(geometry(), before);
        expect(_pointers(tester, source: true), isEmpty);
      },
    );
  }

  testWidgets(
    'Source fits bookmarks, diagnostics and folding around a centered line number',
    (tester) async {
      const filePath = '/doc.md';
      final prefix = 'line\n' * 99;
      final source = '$prefix# Intro\nBody\n';
      final start = prefix.length;
      final diagnostic = Diagnostic(
        code: 'markdown.heading.duplicate-id',
        severity: DiagnosticSeverity.warning,
        filePath: filePath,
        args: const {'id': 'intro'},
        sourceSpan: SourceSpan.fromOffsets(
          filePath: filePath,
          source: source,
          startOffset: start,
          endOffset: start + 7,
        ),
      );
      await tester.pumpWidget(
        _app(
          BusyMarkSourceEditor(
            text: source,
            language: SourceSyntaxLanguage.markdown,
            filePath: filePath,
            diagnostics: [diagnostic],
            editorFontSize: 14,
            wordWrap: true,
            searchActive: false,
            searchOptions: const SourceSearchOptions(),
            onChanged: (_, _) {},
            onOpenSearch: () {},
            onCloseSearch: () {},
            markers: _markers(source, [start + 4]),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final scroll =
          tester
                  .state<EditableTextState>(find.byType(EditableText))
                  .renderEditable
                  .offset
              as ScrollPosition;
      scroll.jumpTo(scroll.maxScrollExtent);
      await tester.pumpAndSettle();
      final gutter = find.byType(BusyMarkSourceGutter);
      final marker = find.byKey(const ValueKey('mark-100'));
      final dot = find.byTooltip('Duplicate heading ID "intro".');
      final fold = find.descendant(
        of: gutter,
        matching: find.byType(BusyMarkCompactIconButton),
      );
      final number = find.descendant(of: gutter, matching: find.text('100'));
      Rect bounds(Finder f) {
        final box = tester.renderObject<RenderBox>(f);
        return MatrixUtils.transformRect(
          box.getTransformTo(null),
          Offset.zero & box.size,
        );
      }

      expect(marker.hitTestable(), findsOneWidget);
      expect(bounds(number).center.dx, bounds(gutter).center.dx);
      expect(bounds(marker).overlaps(bounds(dot)), isFalse);
      expect(bounds(marker).right, lessThanOrEqualTo(bounds(number).left));
      expect(bounds(number).right, lessThanOrEqualTo(bounds(fold).center.dx));
    },
  );

  for (final (name, source, visible, hidden) in [
    (
      'inline Markdown',
      'First **bravo** and [link](https://example.org).\n',
      'First bravo and link.',
      'example',
    ),
    ('link label', '[bravo](https://example.org)\n', 'bravo', 'example'),
    ('heading text', '## bravo\n', 'bravo', '##'),
    ('list item', '- first\n- bravo\n', 'bravo', null),
    ('Unicode', '🦊 bravo!\n', '🦊 bravo!', null),
    ('nested quote', '> First **bravo** here.\n', 'First bravo here.', null),
    (
      'table cell',
      '| Item | Count |\n| --- | --- |\n| bravo | 1 |\n',
      'bravo',
      null,
    ),
    (
      'XML entity',
      '<topic id="guide" title="Title"><p>First &amp; bravo.</p></topic>',
      'First & bravo.',
      'amp',
    ),
  ]) {
    testWidgets('Editor paints and navigates to the exact boundary in $name', (
      tester,
    ) async {
      final doc = source.startsWith('<')
          ? const WritersideEditingAdapter().parseXml(
              filePath: '/guide.topic',
              source: source,
            )!
          : const MarkdownParser()
                .parse(filePath: '/guide.md', source: source)
                .busyDocument;
      final key = GlobalKey<BusyMarkWysiwygEditorState>();
      final offset = source.indexOf('bravo') + 2;
      final expected = visible.indexOf('bravo') + 2;
      Future<void> render(EditorMarkers? marks) async {
        await tester.pumpWidget(
          _app(
            BusyMarkWysiwygEditor(
              key: key,
              document: doc,
              documentId: 'example',
              contentRevision: 1,
              markers: marks,
              onDocumentChanged: (_) {},
              onSourceChanged: (_, _) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await render(null);
      final field = find.byWidgetPredicate(
        (w) => w is EditableText && w.controller.text == visible,
      );
      expect(field, findsOneWidget);
      final before = tester.getRect(field);
      await render(_markers(source, [offset]));
      expect(tester.getRect(field), before);
      expect(
        find.byKey(ValueKey('mark-$offset')).hitTestable(),
        findsOneWidget,
      );
      final editable = tester.state<EditableTextState>(field).renderEditable;
      final caret = editable.getLocalRectForCaret(
        TextPosition(offset: expected),
      );
      expect(
        _pointers(tester, source: false).single,
        offsetMoreOrLessEquals(
          editable.localToGlobal(caret.topLeft),
          epsilon: 0.001,
        ),
      );
      expect(
        key.currentState!.revealPosition(offset, current: () => true),
        isTrue,
      );
      await tester.pumpAndSettle();
      final controller = tester.widget<EditableText>(field).controller;
      expect(controller.selection, TextSelection.collapsed(offset: expected));
      expect(controller.text, visible);
      expect(key.currentState!.serializedSource, source);
      expect(key.currentState!.narrationSelection()?.anchorOffset, offset);
      if (hidden != null) {
        await render(_markers(source, [source.indexOf(hidden) + 1]));
        expect(_pointers(tester, source: false), isEmpty);
        expect(
          key.currentState!.revealPosition(
            source.indexOf(hidden) + 1,
            current: () => true,
          ),
          isFalse,
        );
      }
      await render(null);
      expect(_pointers(tester, source: false), isEmpty);
      expect(tester.getRect(field).size, before.size);
    });
  }
}
