import 'package:busymark/src/app/localization.dart';
import 'package:busymark/src/app/app_theme.dart';
import 'package:busymark/src/app/busymark_glyphs.dart';
import 'package:busymark/src/app/path_label.dart';
import 'package:busymark/src/app/busymark_design.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:window_manager/window_manager.dart';
import 'package:yaru/yaru.dart';

Widget app(
  Widget child, {
  Brightness brightness = Brightness.light,
  String locale = 'en',
  double scale = 1,
  bool contrast = false,
  Color accentColor = const Color(0xffb34cb4),
}) => MaterialApp(
  locale: Locale(locale),
  localizationsDelegates: busyMarkLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: buildBusyMarkTheme(
    brightness: brightness,
    accentColor: accentColor,
    highContrast: contrast,
  ),
  home: Scaffold(
    body: MediaQuery(
      data: MediaQueryData(
        textScaler: TextScaler.linear(scale),
        highContrast: contrast,
      ),
      child: child,
    ),
  ),
);

Border paintedBorder(WidgetTester tester, Finder row) => tester
    .widgetList<AnimatedContainer>(
      find.descendant(of: row, matching: find.byType(AnimatedContainer)),
    )
    .map((w) => w.foregroundDecoration)
    .whereType<BoxDecoration>()
    .map((d) => d.border)
    .whereType<Border>()
    .single;

double contrastRatio(Color first, Color second) {
  final a = first.computeLuminance() + .05;
  final b = second.computeLuminance() + .05;
  return a > b ? a / b : b / a;
}

void main() {
  testWidgets(
    'Linux settings destinations expose an activatable button to assistive technology',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        var activations = 0;
        await tester.pumpWidget(
          app(
            BusyMarkSidebarNavigation(
              children: [
                BusyMarkSidebarNavigationTile(
                  title: const Text('Speech'),
                  selected: false,
                  leading: const Icon(BusyMarkGlyphs.speaker),
                  onTap: () => activations++,
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        final speech = tester.getSemantics(find.text('Speech'));
        final data = speech.getSemanticsData();
        expect(data.label, 'Speech');
        expect(data.flagsCollection.isButton, isTrue);
        expect(data.hasAction(SemanticsAction.tap), isTrue);
        speech.owner!.performAction(speech.id, SemanticsAction.tap);
        expect(activations, 1);
      } finally {
        semantics.dispose();
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.linux),
  );

  testWidgets(
    'Windows navigation retains the outlined keyboard focus treatment',
    (tester) async {
      const row = ValueKey('windows-navigation');
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        app(
          BusyMarkSidebarRecordRow<void>(
            key: row,
            title: 'Recent destination',
            icon: BusyMarkGlyphs.folder,
            role: BusyMarkListRole.navigation,
            focusNode: node,
            onTap: () {},
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(node.hasPrimaryFocus, isTrue);
      expect(
        paintedBorder(tester, find.byKey(row)).top.color.a,
        greaterThan(0),
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets('informational header stays separate from neighboring actions', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                const BusyMarkSidebarHeader(
                  title: 'Git Log',
                  contextLine: Text('Selected subject'),
                ),
                Semantics(
                  button: true,
                  onTap: () {},
                  child: const Text('Commit details'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.byType(BusyMarkSidebarHeader)),
        matchesSemantics(label: 'Git Log\nSelected subject', isButton: false),
      );
    } finally {
      semantics.dispose();
    }
  });
  for (final brightness in Brightness.values) {
    for (final locale in ['en', 'de', 'ja', 'ar']) {
      for (final scale in [1.0, 1.5]) {
        testWidgets(
          'eight headers share icon/title/context geometry $brightness $locale $scale',
          (tester) async {
            tester.view.physicalSize = const Size(800, 1200);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);
            final labels = [
              'Files',
              'Table of Contents',
              'Outline',
              'Commit',
              'Git Log',
              'Local History',
              'Clipboard History',
              'References',
            ];
            final icons = [
              BusyMarkGlyphs.folder,
              BusyMarkGlyphs.orderedList,
              BusyMarkGlyphs.indentFor(
                locale == 'ar' ? TextDirection.rtl : TextDirection.ltr,
              ),
              BusyMarkGlyphs.branch,
              BusyMarkGlyphs.history,
              BusyMarkGlyphs.history,
              BusyMarkGlyphs.paste,
              BusyMarkGlyphs.link,
            ];
            final contexts = [
              '/very/long/directory/path/日本語/العربية',
              'Development',
              'Current document with long name.md',
              'feature/long-branch-name',
              'Selected historical subject with a deliberately long name',
              'Current document.md',
              '',
              'introduction.md',
            ];
            for (final width in [240.0, 300.0]) {
              await tester.pumpWidget(
                app(
                  Align(
                    alignment: AlignmentDirectional.topStart,
                    child: SizedBox(
                      width: width,
                      child: Column(
                        children: [
                          for (var i = 0; i < labels.length; i++)
                            BusyMarkSidebarHeader(
                              key: ValueKey('header-$i'),
                              title: labels[i],
                              leading: Icon(icons[i], key: ValueKey('icon-$i')),
                              contextLine: i == 6
                                  ? null
                                  : Text(
                                      contexts[i],
                                      key: ValueKey('context-$i'),
                                    ),
                              actions: [
                                if ({1, 3, 4}.contains(i))
                                  SizedBox(
                                    key: ValueKey('select-$i'),
                                    width: 34,
                                    height: 34,
                                  ),
                                SizedBox(
                                  key: ValueKey('action-$i'),
                                  width: 34,
                                  height: 34,
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                  brightness: brightness,
                  locale: locale,
                  scale: scale,
                ),
              );
              await tester.pumpAndSettle();
              final rtl = locale == 'ar';
              double start(Finder f) =>
                  rtl ? tester.getRect(f).right : tester.getRect(f).left;
              for (var i = 0; i < labels.length; i++) {
                final header = find.byKey(ValueKey('header-$i'));
                final title = find.text(labels[i]);
                final icon = find.byKey(ValueKey('icon-$i'));
                final action = find.byKey(ValueKey('action-$i'));
                expect(start(title), start(find.text(labels.first)));
                expect(
                  start(icon),
                  start(find.byKey(const ValueKey('icon-0'))),
                );
                expect(tester.getSize(icon), const Size.square(16));
                expect(tester.getCenter(title).dy, tester.getCenter(action).dy);
                expect(tester.getCenter(icon).dy, tester.getCenter(action).dy);
                expect(
                  tester.getRect(action).top - tester.getRect(header).top,
                  8,
                );
                expect(
                  tester.getRect(action).right,
                  tester.getRect(find.byKey(const ValueKey('action-0'))).right,
                );
                final text = tester.widget<Text>(title);
                expect(text.maxLines, 1);
                expect(text.overflow, TextOverflow.ellipsis);
                if (i != 6) {
                  final context = find.byKey(ValueKey('context-$i'));
                  expect(start(context), start(icon));
                  expect(
                    tester.getRect(context).top - tester.getRect(action).bottom,
                    4,
                  );
                  expect(
                    tester.getRect(header).bottom -
                        tester.getRect(context).bottom,
                    8,
                  );
                  final style = DefaultTextStyle.of(tester.element(context));
                  expect(style.style.fontSize, lessThan(text.style!.fontSize!));
                  expect(
                    style.style.color,
                    Theme.of(
                      tester.element(context),
                    ).colorScheme.onSurfaceVariant,
                  );
                  expect(style.maxLines, 1);
                  expect(style.overflow, TextOverflow.ellipsis);
                  expect(
                    find.descendant(of: context, matching: find.byType(Icon)),
                    findsNothing,
                  );
                }
                if ({1, 3, 4}.contains(i)) {
                  final select = find.byKey(ValueKey('select-$i'));
                  expect(
                    rtl
                        ? tester.getCenter(select).dx >
                              tester.getCenter(action).dx
                        : tester.getCenter(select).dx <
                              tester.getCenter(action).dx,
                    isTrue,
                  );
                }
              }
              expect(find.byKey(const ValueKey('context-6')), findsNothing);
              expect(
                tester.getSize(find.byKey(const ValueKey('header-6'))).height,
                lessThan(
                  tester.getSize(find.byKey(const ValueKey('header-0'))).height,
                ),
              );
              expect(tester.takeException(), isNull);
            }
          },
        );
        testWidgets(
          'comfortable records retain two lines without inflating history $brightness $locale $scale',
          (tester) async {
            await tester.pumpWidget(
              app(
                SizedBox(
                  width: 280,
                  child: Column(
                    children: [
                      BusyMarkSidebarRecordRow<void>(
                        key: const ValueKey('recent'),
                        icon: BusyMarkGlyphs.folder,
                        title: 'Long recent workspace name 日本語 العربية',
                        subtitle: '/long/path/to/workspace',
                        pathSubtitle: true,
                        density: BusyMarkRecordDensity.comfortable,
                        selected: true,
                        onTap: () {},
                      ),
                      BusyMarkSidebarRecordRow<void>(
                        key: const ValueKey('history'),
                        icon: BusyMarkGlyphs.history,
                        title: '12:34',
                        compact: true,
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
                brightness: brightness,
                locale: locale,
                scale: scale,
              ),
            );
            await tester.pumpAndSettle();
            expect(
              tester.getSize(find.byKey(const ValueKey('recent'))).height,
              greaterThanOrEqualTo(54),
            );
            expect(
              tester.getSize(find.byKey(const ValueKey('history'))).height,
              lessThan(
                tester.getSize(find.byKey(const ValueKey('recent'))).height,
              ),
            );
            expect(
              tester
                  .widget<BusyMarkPathLabel>(find.byType(BusyMarkPathLabel))
                  .path,
              '/long/path/to/workspace',
            );
            final surface = find.descendant(
              of: find.byKey(const ValueKey('recent')),
              matching: find.byType(BusyMarkSidebarRowSurface),
            );
            final rowRect = tester.getRect(surface);
            final label = tester.getRect(
              find.text('Long recent workspace name 日本語 العربية'),
            );
            expect(
              locale == 'ar'
                  ? rowRect.right - label.right
                  : label.left - rowRect.left,
              closeTo(42, .01),
            );
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
    for (final contrast in [false, true]) {
      testWidgets(
        'navigation fills track focus separately from selection $brightness contrast=$contrast',
        (tester) async {
          final node = FocusNode();
          addTearDown(node.dispose);
          final treeNode = FocusNode();
          addTearDown(treeNode.dispose);
          var activations = 0;
          const current = ValueKey('current-destination');
          const recent = ValueKey('recent-destination');
          const category = ValueKey('notes-category');
          await tester.pumpWidget(
            app(
              Column(
                children: [
                  BusyMarkMasterTile(
                    key: current,
                    title: const Text('Current destination'),
                    selected: true,
                    onTap: () {},
                  ),
                  BusyMarkSidebarRecordRow<void>(
                    key: recent,
                    title: 'Recent destination',
                    subtitle: 'Recent location',
                    icon: BusyMarkGlyphs.folder,
                    role: BusyMarkListRole.navigation,
                    focusNode: node,
                    onTap: () => activations++,
                  ),
                  BusyMarkSidebarTreeRow(
                    key: category,
                    role: BusyMarkListRole.navigation,
                    depth: 0,
                    title: 'Notes category',
                    trailing: const Text('12 notes'),
                    focusNode: treeNode,
                    onTap: () {},
                  ),
                ],
              ),
              brightness: brightness,
              contrast: contrast,
            ),
          );
          Color fill(Key key) => tester
              .widgetList<DecoratedBox>(
                find.descendant(
                  of: find.byKey(key),
                  matching: find.byType(DecoratedBox),
                ),
              )
              .map((box) => box.decoration)
              .whereType<BoxDecoration>()
              .firstWhere((box) => box.borderRadius != null)
              .color!;
          final selection = fill(current);
          expect(selection.a, greaterThan(0));
          expect(fill(recent).a, 0);
          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          final target = tester.getCenter(find.byKey(recent));
          await mouse.addPointer(location: target);
          await tester.pumpAndSettle();
          final hover = fill(recent);
          expect(hover.a, greaterThan(0));
          await mouse.down(target);
          await tester.pump(const Duration(milliseconds: 150));
          expect(fill(recent).a, greaterThan(hover.a));
          await mouse.up();
          await mouse.removePointer();
          await tester.pumpAndSettle();
          expect(node.hasPrimaryFocus, isTrue);
          expect(fill(recent).a, 0);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pumpAndSettle();
          final keyboardFill = fill(recent);
          final context = tester.element(find.byKey(recent));
          final colors = BusyMarkSurfaceColors.of(context);
          void expectFocusContrast(Color fill, List<String> labels) {
            for (final surface in [
              colors.sidebar,
              colors.secondarySidebar,
              colors.dialog,
            ]) {
              final paintedFill = Color.alphaBlend(fill, surface);
              expect(
                contrastRatio(paintedFill, surface),
                greaterThanOrEqualTo(3),
                reason: 'Keyboard focus must contrast with its surroundings',
              );
              for (final label in labels) {
                final text = find.text(label);
                final foreground = DefaultTextStyle.of(
                  tester.element(text),
                ).style.merge(tester.widget<Text>(text).style).color!;
                expect(
                  contrastRatio(
                    Color.alphaBlend(foreground, paintedFill),
                    paintedFill,
                  ),
                  greaterThanOrEqualTo(4.5),
                  reason: 'The focused row label must remain readable: $label',
                );
              }
            }
          }

          expectFocusContrast(keyboardFill, [
            'Recent destination',
            'Recent location',
          ]);
          final contrastWithSelection = contrastRatio(
            Color.alphaBlend(keyboardFill, colors.sidebar),
            Color.alphaBlend(selection, colors.sidebar),
          );
          expect(contrastWithSelection, greaterThanOrEqualTo(3));
          expect(
            contrastWithSelection,
            lessThan(3.5),
            reason:
                'The navigation cue only needs enough contrast to stand out',
          );
          final icon = tester.widget<Icon>(find.byIcon(BusyMarkGlyphs.folder));
          expect(
            contrastRatio(icon.color!, keyboardFill),
            greaterThanOrEqualTo(3),
          );
          expect(activations, 2);
          expect(fill(current), selection);
          expect(find.byType(YaruFocusBorder), findsNothing);

          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.inactive,
          );
          await tester.pumpAndSettle();
          expect(fill(recent).a, 0);
          expect(fill(current), selection);
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          );
          await tester.pumpAndSettle();
          expect(fill(recent), keyboardFill);
          expect(node.hasPrimaryFocus, isTrue);

          // Some X11 window managers deliver GTK activation changes without
          // changing Flutter's reported lifecycle state.
          for (final listener in windowManager.listeners) {
            listener.onWindowBlur();
          }
          await tester.pumpAndSettle();
          expect(fill(recent).a, 0);
          expect(fill(current), selection);
          for (final listener in windowManager.listeners) {
            listener.onWindowFocus();
          }
          await tester.pumpAndSettle();
          expect(fill(recent), keyboardFill);
          expect(node.hasPrimaryFocus, isTrue);

          await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
          await tester.pumpAndSettle();
          expect(fill(recent).a, 0);
          expectFocusContrast(fill(current), ['Current destination']);

          treeNode.requestFocus();
          await tester.pumpAndSettle();
          expect(fill(current), selection);
          expectFocusContrast(fill(category), ['Notes category', '12 notes']);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.linux),
      );

      testWidgets(
        'resource focus modality, traversal and return $brightness contrast=$contrast',
        (tester) async {
          final nodes = [FocusNode(), FocusNode()];
          addTearDown(() {
            for (final node in nodes) {
              node.dispose();
            }
          });
          var opened = 0, activated = 0;
          await tester.pumpWidget(
            app(
              Column(
                children: [
                  for (var i = 0; i < 2; i++)
                    BusyMarkSidebarRowSurface(
                      key: ValueKey(i),
                      enabled: true,
                      clickable: true,
                      selected: i == 0,
                      focusNode: nodes[i],
                      onTap: () => activated++,
                      onSecondaryTapUp: (_) => opened++,
                      onKeyEvent: (_, e) {
                        if (e is KeyDownEvent &&
                            e.logicalKey == LogicalKeyboardKey.arrowDown) {
                          nodes[1 - i].requestFocus();
                          return KeyEventResult.handled;
                        }
                        return KeyEventResult.ignored;
                      },
                      child: Text('row $i'),
                    ),
                ],
              ),
              brightness: brightness,
              contrast: contrast,
              accentColor: BusyMarkLinuxPalette.ubuntuOrangeAccent,
            ),
          );
          await tester.pumpAndSettle();
          final first = find.byKey(const ValueKey(0));
          final second = find.byKey(const ValueKey(1));
          Future<void> click(
            Finder f, {
            int buttons = kPrimaryMouseButton,
          }) async {
            final mouse = await tester.createGesture(
              kind: PointerDeviceKind.mouse,
              buttons: buttons,
            );
            await mouse.down(tester.getCenter(f));
            await mouse.up();
            await tester.pumpAndSettle();
          }

          await click(first);
          expect(nodes[0].hasFocus, isTrue);
          expect(paintedBorder(tester, first).top.color.a, 0);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pumpAndSettle();
          expect(activated, 2);
          expect(paintedBorder(tester, first).top.color.a, contrast ? 1 : .65);
          expect(paintedBorder(tester, first).top.width, 2);
          expect(
            paintedBorder(tester, first).top.strokeAlign,
            BorderSide.strokeAlignInside,
          );
          final scheme = Theme.of(tester.element(first)).colorScheme;
          expect(
            paintedBorder(tester, first).top.color,
            BusyMarkFocusStyle.color(scheme, highContrast: contrast),
          );
          final colors = BusyMarkSurfaceColors.of(tester.element(first));
          final surface = Color.alphaBlend(colors.control, colors.sidebar);
          final outline = Color.alphaBlend(
            paintedBorder(tester, first).top.color,
            surface,
          );
          expect(
            contrastRatio(outline, surface),
            greaterThanOrEqualTo(3),
            reason: 'Keyboard outline contrasts against selected rows',
          );
          if (brightness == Brightness.light) {
            expect(
              contrastRatio(scheme.primary, surface),
              lessThan(3),
              reason: 'Yaru\'s primary-color default follows Ubuntu orange',
            );
          }
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pumpAndSettle();
          expect(nodes[1].hasFocus, isTrue);
          expect(paintedBorder(tester, first).top.color.a, 0);
          expect(paintedBorder(tester, second).top.color.a, greaterThan(0));
          await click(first, buttons: kSecondaryMouseButton);
          expect(opened, 1);
          expect(nodes[0].hasFocus, isTrue);
          expect(paintedBorder(tester, first).top.color.a, 0);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          expect(nodes[1].hasFocus, isTrue);
          expect(paintedBorder(tester, second).top.color.a, greaterThan(0));
          await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
          await tester.pumpAndSettle();
          expect(nodes[0].hasFocus, isTrue);
          expect(paintedBorder(tester, first).top.color.a, greaterThan(0));
        },
        variant: TargetPlatformVariant.only(TargetPlatform.linux),
      );
    }
  }
}
