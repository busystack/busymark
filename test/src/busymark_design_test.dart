import 'dart:async';
import 'dart:ui' as ui;

import 'package:busymark/src/app/localization.dart';
import 'package:busymark/src/app/app_settings.dart';
import 'package:busymark/src/app/app_theme.dart';
import 'package:busymark/src/app/busymark_design.dart';
import 'package:busymark/src/app/busymark_dialog_identity.dart';
import 'package:busymark/src/app/busymark_glyphs.dart';
import 'package:busymark/src/editor/document_layout.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_toolbar.dart';
import 'package:busymark/src/platform/native_menu_service.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaru/yaru.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('switch suppresses state halos and preserves focus borders', (
    tester,
  ) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    final theme = buildBusyMarkTheme(
      brightness: Brightness.light,
      accentColor: const Color(0xFF3584E4),
    );

    final inheritedTheme = YaruSwitchThemeData(
      color: const WidgetStatePropertyAll(Color(0xFF123456)),
      borderColor: const WidgetStatePropertyAll(Color(0xFF234567)),
      thumbColor: const WidgetStatePropertyAll(Color(0xFF345678)),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: YaruTheme(
          data: const YaruThemeData(focusBorders: true),
          child: Theme(
            data: theme,
            child: YaruSwitchTheme(
              data: inheritedTheme,
              child: Scaffold(
                body: BusyMarkSwitch(
                  value: true,
                  onChanged: (_) {},
                  autofocus: true,
                  focusNode: focusNode,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final switchFinder = find.byType(BusyMarkSwitch);
    final localTheme = _busyMarkSwitchTheme(tester, switchFinder);
    expect(
      localTheme.indicatorColor?.resolve({WidgetState.hovered}),
      Colors.transparent,
    );
    expect(
      localTheme.indicatorColor?.resolve({WidgetState.focused}),
      Colors.transparent,
    );
    expect(localTheme.color, same(inheritedTheme.color));
    expect(localTheme.borderColor, same(inheritedTheme.borderColor));
    expect(localTheme.thumbColor, same(inheritedTheme.thumbColor));
    expect(focusNode.hasFocus, isTrue);
    expect(
      find.descendant(of: switchFinder, matching: find.byType(YaruFocusBorder)),
      findsOneWidget,
    );
  });

  const switchAccents = {
    'blue': Color(0xFF3584E4),
    'purple': Color(0xFFB34CB4),
  };
  for (final brightness in Brightness.values) {
    for (final accent in switchAccents.entries) {
      testWidgets('checked switch follows ${accent.key} track states in '
          '${brightness.name}', (tester) async {
        final theme = buildBusyMarkTheme(
          brightness: brightness,
          accentColor: accent.value,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: Center(
                child: BusyMarkSwitch(
                  key: const ValueKey('switch'),
                  value: true,
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        );

        final switchFinder = find.byKey(const ValueKey('switch'));
        Color selectedTrack() => tester
            .widget<YaruSwitch>(
              find.descendant(
                of: switchFinder,
                matching: find.byType(YaruSwitch),
              ),
            )
            .selectedColor!;
        final normal = selectedTrack();
        expect(
          normal,
          _expectedRadioColor(
            accent.value,
            brightness: brightness,
            stateDelta: 0,
          ),
        );

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(tester.getCenter(switchFinder));
        await tester.pump();

        final hovered = selectedTrack();
        expect(
          hovered,
          _expectedRadioColor(
            accent.value,
            brightness: brightness,
            stateDelta: 0.07,
          ),
        );
        expect(
          HSLColor.fromColor(hovered).lightness,
          greaterThan(HSLColor.fromColor(normal).lightness),
        );

        await mouse.down(tester.getCenter(switchFinder));
        await tester.pump();
        final pressed = selectedTrack();
        expect(
          pressed,
          _expectedRadioColor(
            accent.value,
            brightness: brightness,
            stateDelta: -0.07,
          ),
        );
        expect(pressed, isNot(normal));
        expect(pressed, isNot(hovered));

        await mouse.up();
        await tester.pump();
        expect(selectedTrack(), hovered);

        await mouse.moveTo(Offset.zero);
        await tester.pump();
        expect(selectedTrack(), normal);
      });
    }
  }

  testWidgets('disabled switch preserves inherited disabled styling', (
    tester,
  ) async {
    const disabledTrack = Color(0xFF595959);
    const disabledThumb = Color(0xFF9A9A9A);
    final inheritedTheme = YaruSwitchThemeData(
      color: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.disabled) ? disabledTrack : null,
      ),
      thumbColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.disabled) ? disabledThumb : null,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: buildBusyMarkTheme(
          brightness: Brightness.dark,
          accentColor: const Color(0xFFB34CB4),
        ),
        home: YaruSwitchTheme(
          data: inheritedTheme,
          child: const Scaffold(
            body: Center(
              child: BusyMarkSwitch(
                key: ValueKey('switch'),
                value: true,
                onChanged: null,
              ),
            ),
          ),
        ),
      ),
    );

    final switchFinder = find.byKey(const ValueKey('switch'));
    Color? disabledSelectedTrack() => _busyMarkSwitchTheme(
      tester,
      switchFinder,
    ).color!.resolve({WidgetState.disabled, WidgetState.selected});
    Color? disabledSelectedThumb() => _busyMarkSwitchTheme(
      tester,
      switchFinder,
    ).thumbColor!.resolve({WidgetState.disabled, WidgetState.selected});

    expect(disabledSelectedTrack(), disabledTrack);
    expect(disabledSelectedThumb(), disabledThumb);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(switchFinder));
    await tester.pump();

    expect(disabledSelectedTrack(), disabledTrack);
    expect(disabledSelectedThumb(), disabledThumb);
    expect(
      tester.getSemantics(find.byType(YaruSwitch)).flagsCollection.isEnabled,
      ui.Tristate.isFalse,
    );
  });

  testWidgets('switch row owns its control and activates exactly once', (
    tester,
  ) async {
    final changes = <bool>[];

    Widget buildRow() => MaterialApp(
      home: Scaffold(
        body: BusyMarkSwitchRow(
          title: 'Automatic save',
          value: false,
          onChanged: changes.add,
        ),
      ),
    );

    await tester.pumpWidget(buildRow());

    final row = find.byType(BusyMarkSwitchRow);
    expect(
      find.descendant(of: row, matching: find.byType(YaruSwitchListTile)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: row, matching: find.byType(BusyMarkSwitch)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: row, matching: find.byType(YaruSwitch)),
      findsOneWidget,
    );
    expect(
      tester
          .widget<YaruSwitchListTile>(find.byType(YaruSwitchListTile))
          .control,
      isA<BusyMarkSwitch>(),
    );

    await tester.tap(find.byType(YaruSwitch));
    await tester.pump();
    expect(changes, [true]);

    changes.clear();
    await tester.pumpWidget(buildRow());
    await tester.tap(find.text('Automatic save'));
    await tester.pump();
    expect(changes, [true]);
  });

  testWidgets('switch preserves Yaru drag activation', (tester) async {
    final changes = <bool>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: BusyMarkSwitch(value: false, onChanged: changes.add),
          ),
        ),
      ),
    );

    await tester.drag(find.byType(YaruSwitch), const Offset(40, 0));
    await tester.pump();

    expect(changes, [true]);
  });

  testWidgets('radio suppresses state halos and preserves focus borders', (
    tester,
  ) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    final theme = buildBusyMarkTheme(
      brightness: Brightness.light,
      accentColor: const Color(0xFF3584E4),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: YaruTheme(
          data: const YaruThemeData(focusBorders: true),
          child: Theme(
            data: theme,
            child: Scaffold(
              body: BusyMarkRadioButton<String>(
                value: 'md',
                groupValue: 'md',
                onChanged: (_) {},
                title: const Text('Markdown'),
                autofocus: true,
                focusNode: focusNode,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final radio = find.byType(BusyMarkRadioButton<String>);
    final localTheme = tester.widget<YaruRadioTheme>(
      find.descendant(of: radio, matching: find.byType(YaruRadioTheme)),
    );
    expect(
      localTheme.data.indicatorColor?.resolve({WidgetState.hovered}),
      Colors.transparent,
    );
    expect(
      localTheme.data.indicatorColor?.resolve({WidgetState.focused}),
      Colors.transparent,
    );
    expect(focusNode.hasFocus, isTrue);
    expect(
      tester
          .widget<YaruToggleButton>(
            find.descendant(of: radio, matching: find.byType(YaruToggleButton)),
          )
          .hasFocusBorder,
      isFalse,
      reason:
          'BusyMark owns the shared modality-aware indicator around the upstream control',
    );
    expect(
      find.descendant(of: radio, matching: find.byType(YaruFocusBorder)),
      findsOneWidget,
    );
  });

  const radioAccents = {'blue': Color(0xFF3584E4), 'purple': Color(0xFFB34CB4)};
  for (final brightness in Brightness.values) {
    for (final accent in radioAccents.entries) {
      testWidgets('selected radio follows ${accent.key} accent states in '
          '${brightness.name}', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: buildBusyMarkTheme(
              brightness: brightness,
              accentColor: accent.value,
            ),
            home: Scaffold(
              body: Center(
                child: BusyMarkRadioButton<String>(
                  key: const ValueKey('radio'),
                  value: 'md',
                  groupValue: 'md',
                  onChanged: (_) {},
                  title: const Text('Markdown'),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        final radio = find.byKey(const ValueKey('radio'));
        Color selectedColor() {
          final localTheme = tester.widget<YaruRadioTheme>(
            find.descendant(of: radio, matching: find.byType(YaruRadioTheme)),
          );
          return localTheme.data.color!.resolve({WidgetState.selected})!;
        }

        final normal = selectedColor();
        expect(
          normal,
          _expectedRadioColor(
            accent.value,
            brightness: brightness,
            stateDelta: 0,
          ),
        );

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(tester.getCenter(radio));
        await tester.pump();

        final hovered = selectedColor();
        expect(hovered, isNot(normal));
        expect(
          hovered,
          _expectedRadioColor(
            accent.value,
            brightness: brightness,
            stateDelta: 0.07,
          ),
        );

        await mouse.down(tester.getCenter(radio));
        await tester.pump();
        expect(
          selectedColor(),
          _expectedRadioColor(
            accent.value,
            brightness: brightness,
            stateDelta: -0.07,
          ),
        );

        await mouse.up();
        await tester.pump();
        expect(selectedColor(), hovered);

        await mouse.moveTo(Offset.zero);
        await tester.pump();
        expect(selectedColor(), normal);
      });
    }
  }

  testWidgets(
    'informational dialog keeps the close control at the right edge',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildBusyMarkTheme(
            brightness: Brightness.light,
            accentColor: const Color(0xFFB34CB4),
          ),
          home: const Scaffold(
            body: BusyMarkInformationalDialog(
              closeLabel: 'Close',
              maxWidth: 460,
              child: Text('Information'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final dialogRect = tester.getRect(find.byType(Dialog));
      final closeRect = tester.getRect(find.byType(YaruWindowControl));
      expect(closeRect.center.dx, greaterThan(dialogRect.center.dx));
    },
  );

  test('Split Preview stays fluid without copying Source-only chrome', () {
    const layout = BusyMarkDocumentLayoutSpec.splitPreview;

    expect(
      layout.minimumInsets,
      const EdgeInsets.fromLTRB(
        BusyMarkSpacing.xl,
        BusyMarkSourceEditorMetrics.paddingTop,
        BusyMarkSpacing.xl,
        BusyMarkSizes.iconButton,
      ),
    );
    expect(
      layout.minimumInsets.left,
      lessThan(BusyMarkSizes.sourceGutterWidth),
    );
    expect(layout.maxContentWidth, isNull);
  });

  testWidgets(
    'document frame centers wide content and honors physical safe edges',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      Future<Rect> contentRect({
        required double width,
        required TextDirection textDirection,
        required BusyMarkDocumentLayoutSpec layout,
      }) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Directionality(
              textDirection: textDirection,
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: width,
                  height: 100,
                  child: BusyMarkDocumentContentFrame(
                    layout: layout,
                    contentKey: const ValueKey('document-content'),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        );
        return tester.getRect(find.byKey(const ValueKey('document-content')));
      }

      for (final textDirection in TextDirection.values) {
        final wideRect = await contentRect(
          width: 1000,
          textDirection: textDirection,
          layout: BusyMarkDocumentLayoutSpec.standalone,
        );
        expect(wideRect.left, 120);
        expect(wideRect.width, BusyMarkSizes.documentContentWidth);
        expect(wideRect.right, 880);

        final leftToolbarLayout = BusyMarkDocumentLayoutSpec.standalone
            .withEditingToolbar(
              placement: EditorToolbarPlacement.topLeft,
              direction: EditorToolbarDirection.vertical,
            );
        final narrowRect = await contentRect(
          width: 840,
          textDirection: textDirection,
          layout: leftToolbarLayout,
        );
        expect(narrowRect.left, BusyMarkSizes.wysiwygToolbarClearance);
        expect(narrowRect.right, 840 - BusyMarkSpacing.xl);

        final splitPreviewRect = await contentRect(
          width: 500,
          textDirection: textDirection,
          layout: BusyMarkDocumentLayoutSpec.splitPreview,
        );
        expect(splitPreviewRect.left, BusyMarkSpacing.xl);
        expect(splitPreviewRect.right, 500 - BusyMarkSpacing.xl);
      }
    },
  );

  test('toolbar clearance is applied only to the toolbar edge', () {
    const base = BusyMarkDocumentLayoutSpec.standalone;

    final top = base.withEditingToolbar(
      placement: EditorToolbarPlacement.topRight,
      direction: EditorToolbarDirection.horizontal,
    );
    expect(top.minimumInsets.top, BusyMarkSizes.wysiwygToolbarClearance);
    expect(top.minimumInsets.bottom, base.minimumInsets.bottom);

    final bottom = base.withEditingToolbar(
      placement: EditorToolbarPlacement.bottomLeft,
      direction: EditorToolbarDirection.horizontal,
    );
    expect(bottom.minimumInsets.top, base.minimumInsets.top);
    expect(bottom.minimumInsets.bottom, BusyMarkSizes.wysiwygToolbarClearance);

    final right = base.withEditingToolbar(
      placement: EditorToolbarPlacement.bottomRight,
      direction: EditorToolbarDirection.vertical,
    );
    expect(right.minimumInsets.left, base.minimumInsets.left);
    expect(right.minimumInsets.right, BusyMarkSizes.wysiwygToolbarClearance);
  });

  test('sidebar header and list compose the shared vertical gap', () {
    final header = BusyMarkInsets.sidebarHeader.resolve(TextDirection.ltr);
    final tocLtr = BusyMarkInsets.sidebarViewHeader.resolve(TextDirection.ltr);
    final tocRtl = BusyMarkInsets.sidebarViewHeader.resolve(TextDirection.rtl);

    expect(header.bottom + BusyMarkInsets.sidebarList.top, BusyMarkSpacing.sm);
    expect(tocLtr.top, BusyMarkSpacing.sm);
    expect(tocLtr.left, BusyMarkSpacing.md);
    expect(tocLtr.right, BusyMarkSpacing.md);
    expect(tocRtl.left, BusyMarkSpacing.md);
    expect(tocRtl.right, BusyMarkSpacing.md);
  });

  testWidgets('header controls delegate geometry and elevation to Yaru', (
    tester,
  ) async {
    final theme = buildBusyMarkTheme(
      brightness: Brightness.light,
      accentColor: const Color(0xFF3584E4),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Row(
            children: [
              BusyMarkHeaderIconButton(
                key: const ValueKey('elevated-icon-button'),
                tooltip: 'Elevated action',
                icon: BusyMarkGlyphs.edit,
                elevated: true,
                borderRadius: BusyMarkRadius.lg,
                onPressed: () {},
              ),
              BusyMarkHeaderIconButton(
                key: const ValueKey('flat-icon-button'),
                tooltip: 'Flat action',
                icon: BusyMarkGlyphs.edit,
                onPressed: () {},
              ),
              const BusyMarkHeaderIconButton(
                key: ValueKey('disabled-accented-icon-button'),
                tooltip: 'Disabled accented action',
                icon: BusyMarkGlyphs.edit,
                accented: true,
                onPressed: null,
              ),
              BusyMarkHeaderIconButton(
                key: const ValueKey('custom-icon-button'),
                tooltip: 'Custom action',
                icon: BusyMarkGlyphs.clear,
                foregroundColor: const Color(0xFF7764D8),
                transparent: false,
                onPressed: () {},
              ),
              BusyMarkHeaderPopupMenuButton<String>(
                key: const ValueKey('elevated-popup-button'),
                tooltip: 'Elevated menu',
                icon: BusyMarkGlyphs.menuVertical,
                elevated: true,
                itemBuilder: (_) => [
                  BusyMarkPopupMenuItem(value: 'action', label: 'Action'),
                ],
                onSelected: (_) {},
              ),
            ],
          ),
        ),
      ),
    );

    YaruIconButton iconButton(String key) {
      return tester.widget<YaruIconButton>(
        find.descendant(
          of: find.byKey(ValueKey(key)),
          matching: find.byType(YaruIconButton),
        ),
      );
    }

    final elevatedIcon = iconButton('elevated-icon-button');
    final flatIcon = iconButton('flat-icon-button');
    final disabledAccentedIcon = iconButton('disabled-accented-icon-button');
    final customIcon = iconButton('custom-icon-button');
    final elevatedPopup = iconButton('elevated-popup-button');
    final expectedElevation =
        theme.cardTheme.elevation ?? BusyMarkElevation.surface;
    final colors = theme.extension<BusyMarkSurfaceColors>()!;

    expect(elevatedIcon.iconSize, BusyMarkSizes.iconButton);
    expect(elevatedIcon.isSelected, isFalse);
    expect(
      tester.getSize(
        find.descendant(
          of: find.byKey(const ValueKey('elevated-icon-button')),
          matching: find.byType(YaruIconButton),
        ),
      ),
      const Size.square(BusyMarkSizes.iconButton),
    );
    expect(
      tester.getSize(
        find.descendant(
          of: find.byKey(const ValueKey('elevated-popup-button')),
          matching: find.byType(YaruIconButton),
        ),
      ),
      const Size.square(BusyMarkSizes.iconButton),
    );
    expect(elevatedIcon.style?.elevation?.resolve({}), expectedElevation);
    expect(
      elevatedIcon.style?.shadowColor?.resolve({}),
      theme.colorScheme.shadow,
    );
    expect(
      elevatedIcon.style?.surfaceTintColor?.resolve({}),
      BusyMarkLinuxPalette.transparent,
    );
    expect(elevatedPopup.style?.elevation?.resolve({}), expectedElevation);
    expect(flatIcon.style?.elevation, isNull);
    expect(flatIcon.style?.backgroundColor?.resolve({}), isNull);
    expect(elevatedIcon.style?.backgroundColor?.resolve({}), colors.control);
    expect(elevatedPopup.style?.backgroundColor?.resolve({}), colors.control);
    expect(
      disabledAccentedIcon.style?.foregroundColor?.resolve({
        WidgetState.disabled,
      }),
      colors.disabledForeground,
    );
    expect(
      disabledAccentedIcon.style?.backgroundColor?.resolve({
        WidgetState.disabled,
      }),
      colors.disabledControl,
    );
    expect(
      customIcon.style?.foregroundColor?.resolve({}),
      const Color(0xFF7764D8),
    );
    expect(customIcon.style?.backgroundColor?.resolve({}), colors.control);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('elevated-icon-button')),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.decoration is BoxDecoration &&
              ((widget.decoration as BoxDecoration).boxShadow?.isNotEmpty ??
                  false),
        ),
      ),
      findsNothing,
    );
  });

  testWidgets('dark header menu delegates its tooltip to YaruIconButton', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildBusyMarkTheme(
          brightness: Brightness.dark,
          accentColor: const Color(0xFF3584E4),
        ),
        home: Scaffold(
          body: Center(
            child: BusyMarkHeaderPopupMenuButton<String>(
              tooltip: 'Dark menu',
              icon: BusyMarkGlyphs.menuVertical,
              itemBuilder: (_) => [
                BusyMarkPopupMenuItem(value: 'action', label: 'Action'),
              ],
              onSelected: (_) {},
            ),
          ),
        ),
      ),
    );

    final iconButton = tester.widget<YaruIconButton>(
      find.descendant(
        of: find.byType(BusyMarkHeaderPopupMenuButton<String>),
        matching: find.byType(YaruIconButton),
      ),
    );
    expect(iconButton.tooltip, 'Dark menu');
    expect(
      find.descendant(
        of: find.byType(BusyMarkHeaderPopupMenuButton<String>),
        matching: find.byWidgetPredicate(
          (widget) => widget is Tooltip && widget.message == 'Dark menu',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('settings dropdowns use the framework tooltip', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildBusyMarkTheme(
          brightness: Brightness.dark,
          accentColor: const Color(0xFF3584E4),
        ),
        home: Scaffold(
          body: BusyMarkPopupSelector<String>(
            value: 'dark',
            label: 'Dark',
            tooltip: 'Theme',
            options: const [
              BusyMarkPopupSelectorOption(value: 'dark', label: 'Dark'),
              BusyMarkPopupSelectorOption(value: 'light', label: 'Light'),
            ],
            onSelected: (_) {},
          ),
        ),
      ),
    );

    expect(
      find.descendant(
        of: find.byType(BusyMarkPopupSelector<String>),
        matching: find.byWidgetPredicate(
          (widget) => widget is Tooltip && widget.message == 'Theme',
        ),
      ),
      findsOneWidget,
    );
  });

  for (final native in [false, true]) {
    testWidgets(
      'selector forwards effective shortcut metadata to ${native ? 'GTK' : 'fallback'}',
      (tester) async {
        const channel = MethodChannel(nativeMenuChannelName);
        Map<Object?, Object?>? arguments;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          (call) async {
            if (!native) throw MissingPluginException();
            if (call.method == 'show') {
              arguments = call.arguments as Map<Object?, Object?>;
              return 1;
            }
            return false;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            channel,
            null,
          ),
        );
        String? selected;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: BusyMarkPopupSelector<String>(
                value: 'file',
                label: 'Document Text',
                tooltip: 'Search category',
                fullWidth: true,
                options: const [
                  BusyMarkPopupSelectorOption(
                    value: 'file',
                    label: 'Document Text',
                    shortcut: 'F8',
                    gtkAccelerator: 'F8',
                  ),
                  BusyMarkPopupSelectorOption(
                    value: 'actions',
                    label: 'Actions',
                  ),
                ],
                onSelected: (v) => selected = v,
              ),
            ),
          ),
        );
        final button = tester.widget<BusyMarkMenuButton<String>>(
          find.byType(BusyMarkMenuButton<String>),
        );
        final item = button.items.first as BusyMarkPopupMenuItem<String>;
        expect(item.shortcut, 'F8');
        expect(item.gtkAccelerator, 'F8');
        await tester.tap(find.byTooltip('Search category'));
        await tester.pumpAndSettle();
        if (native) {
          final entries = arguments!['entries'] as List;
          expect((entries.first as Map)['shortcut'], 'F8');
          expect((entries.first as Map)['gtkAccelerator'], 'F8');
          expect((entries[1] as Map)['shortcut'], isNull);
          expect(selected, 'actions');
        } else {
          expect(find.text('F8'), findsOneWidget);
          expect(item.checked, isTrue);
          await tester.tap(find.text('Actions'));
          await tester.pumpAndSettle();
          expect(selected, 'actions');
        }
      },
    );
  }

  for (final brightness in Brightness.values) {
    for (final alignment in [Alignment.topLeft, Alignment.bottomRight]) {
      testWidgets(
        'long directory tooltip stays inside the window: $brightness $alignment',
        (tester) async {
          const message =
              'Git changes: 2 directly in this directory, 3 in nested directories; 1 deleted. Review paths in Git Changes.';
          await tester.pumpWidget(
            MaterialApp(
              theme: buildBusyMarkTheme(
                brightness: brightness,
                accentColor: const Color(0xFF3584E4),
              ),
              home: Scaffold(
                body: MediaQuery(
                  data: const MediaQueryData(
                    textScaler: TextScaler.linear(1.5),
                  ),
                  child: Align(
                    alignment: alignment,
                    child: SizedBox(
                      width: 120,
                      child: Builder(
                        builder: (context) => BusyMarkTooltipStyle.wrap(
                          context,
                          message: message,
                          child: const Text('topics'),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          final pointer = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await pointer.addPointer(location: const Offset(400, 300));
          await pointer.moveTo(tester.getCenter(find.text('topics')));
          await tester.pump(const Duration(milliseconds: 600));
          await tester.pump();
          final text = find.text(message);
          expect(text, findsOneWidget);
          final bounds = tester.getRect(text);
          expect(bounds.left, greaterThanOrEqualTo(0));
          expect(bounds.top, greaterThanOrEqualTo(0));
          expect(bounds.right, lessThanOrEqualTo(800));
          expect(bounds.bottom, lessThanOrEqualTo(600));
          final paragraph = tester.renderObject<RenderParagraph>(text);
          expect(paragraph.didExceedMaxLines, isFalse);
          expect(
            bounds.height,
            greaterThan(30),
            reason: 'The full explanation wraps.',
          );
          expect(tester.takeException(), isNull);
          await pointer.removePointer();
          await tester.pumpAndSettle();
        },
      );
    }
  }

  testWidgets('desktop tooltips use one explicit natural-width geometry', (
    tester,
  ) async {
    Future<({Rect surface, Rect text})> measureTooltip({
      required Brightness brightness,
      required String message,
    }) async {
      final tooltipKey = GlobalKey<TooltipState>();
      await tester.pumpWidget(
        MaterialApp(
          theme: buildBusyMarkTheme(
            brightness: brightness,
            accentColor: const Color(0xFF3584E4),
          ),
          home: Scaffold(
            body: Center(
              child: Tooltip(
                key: tooltipKey,
                message: message,
                child: const SizedBox.square(dimension: 32),
              ),
            ),
          ),
        ),
      );
      expect(tooltipKey.currentState!.ensureTooltipVisible(), isTrue);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final messageFinder = find.text(message);
      expect(messageFinder, findsOneWidget);
      final textRect = tester.getRect(messageFinder);
      Rect? surfaceRect;
      tester.element(messageFinder).visitAncestorElements((element) {
        if (element.widget case final ConstrainedBox constrained
            when constrained.constraints == BusyMarkTooltipStyle.constraints) {
          final box = element.renderObject! as RenderBox;
          surfaceRect = box.localToGlobal(Offset.zero) & box.size;
          return false;
        }
        return true;
      });
      expect(surfaceRect, isNotNull);
      return (surface: surfaceRect!, text: textRect);
    }

    for (final brightness in Brightness.values) {
      final short = await measureTooltip(
        brightness: brightness,
        message: 'Main menu',
      );
      final long = await measureTooltip(
        brightness: brightness,
        message: 'Show editing buttons',
      );

      for (final measurement in [short, long]) {
        expect(measurement.surface.height, BusyMarkSizes.tooltipMinHeight);
        expect(
          measurement.surface.width,
          moreOrLessEquals(
            measurement.text.width +
                (BusyMarkSpacing.tooltipHorizontal + BusyMarkStroke.hairline) *
                    2,
            epsilon: 0.01,
          ),
        );
      }
      expect(long.surface.width, greaterThan(short.surface.width));
    }
  });

  testWidgets(
    'popup menu rows show shortcuts without redundant hover tooltips',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BusyMarkHeaderPopupMenuButton<String>(
              tooltip: 'Main menu',
              icon: BusyMarkGlyphs.menuVertical,
              highlightWhenOpen: false,
              itemBuilder: (_) => [
                BusyMarkPopupMenuItem<String>(
                  value: 'editor',
                  label: 'Editor',
                  shortcut: 'Ctrl+1',
                  checked: true,
                  trailingCheck: true,
                ),
              ],
              onSelected: (_) {},
            ),
          ),
        ),
      );

      await tester.tap(find.byTooltip('Main menu'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<YaruIconButton>(
              find.descendant(
                of: find.byType(BusyMarkHeaderPopupMenuButton<String>),
                matching: find.byType(YaruIconButton),
              ),
            )
            .isSelected,
        isFalse,
      );
      expect(find.text('Editor'), findsOneWidget);
      expect(find.text('Ctrl+1'), findsOneWidget);
      expect(find.byIcon(BusyMarkGlyphs.check), findsOneWidget);
      expect(find.byType(Radio<String>), findsNothing);
      expect(find.byType(RadioListTile<String>), findsNothing);
      expect(find.byTooltip('Editor (Ctrl+1)'), findsNothing);
      expect(find.byTooltip('Main menu'), findsOneWidget);
      expect(
        FocusManager.instance.primaryFocus,
        isA<FocusScopeNode>(),
        reason:
            'The popup route, rather than its first row, should own initial '
            'focus so Escape works without an unwanted row focus ring.',
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Editor'), findsNothing);
    },
  );

  testWidgets(
    'header popup sends shortcuts and separators to GTK and maps selection',
    (tester) async {
      const channel = MethodChannel('busymark/test/header-native-menu');
      MethodCall? showCall;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            if (call.method == 'show') {
              showCall = call;
              return 2;
            }
            return false;
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });
      String? selection;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: BusyMarkHeaderPopupMenuButton<String>(
                tooltip: 'Native menu',
                icon: BusyMarkGlyphs.menuVertical,
                nativeMenuService: const NativeMenuService(channel: channel),
                itemBuilder: (_) => [
                  BusyMarkPopupMenuItem<String>(
                    value: 'open',
                    label: 'Open',
                    icon: BusyMarkGlyphs.folderOpen,
                    shortcut: 'Ctrl+O',
                  ),
                  const PopupMenuDivider(),
                  BusyMarkPopupMenuItem<String>(
                    value: 'preview',
                    label: 'Reading',
                    icon: BusyMarkGlyphs.previewView,
                    shortcut: 'Ctrl+3',
                    checked: true,
                    trailingCheck: true,
                  ),
                  BusyMarkPopupMenuItem<String>(
                    value: 'split',
                    label: 'Dual',
                    icon: BusyMarkGlyphs.splitView,
                    shortcut: 'Ctrl+4',
                    trailingCheck: true,
                  ),
                ],
                onSelected: (value) => selection = value,
              ),
            ),
          ),
        ),
      );

      final triggerRect = tester.getRect(find.byTooltip('Native menu'));
      await tester.tap(find.byTooltip('Native menu'));
      await tester.pumpAndSettle();

      expect(selection, 'preview');
      expect(showCall?.method, 'show');
      final arguments = showCall?.arguments as Map<Object?, Object?>;
      expect(arguments['entries'], [
        {
          'label': 'Open',
          'icon': 'folder-open-symbolic',
          'shortcut': 'Ctrl+O',
          'enabled': true,
          'checkable': false,
          'selected': false,
          'mutuallyExclusive': true,
          'separator': false,
        },
        {
          'label': '',
          'enabled': false,
          'checkable': false,
          'selected': false,
          'mutuallyExclusive': false,
          'separator': true,
        },
        {
          'label': 'Reading',
          'icon': 'view-dual-symbolic',
          'shortcut': 'Ctrl+3',
          'enabled': true,
          'checkable': true,
          'selected': true,
          'mutuallyExclusive': true,
          'separator': false,
        },
        {
          'label': 'Dual',
          'icon': 'sidebar-show-right-symbolic',
          'shortcut': 'Ctrl+4',
          'enabled': true,
          'checkable': true,
          'selected': false,
          'mutuallyExclusive': true,
          'separator': false,
        },
      ]);
      expect(arguments['anchor'], {
        'x': triggerRect.left,
        'y': triggerRect.top,
        'width': triggerRect.width,
        'height': triggerRect.height,
      });
    },
  );

  testWidgets('colored popup icons stay on the native menu path', (
    tester,
  ) async {
    const channel = MethodChannel('busymark/test/colored-popup-menu');
    MethodCall? showCall;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'show') {
            showCall = call;
            return 0;
          }
          return null;
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });
    String? selection;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BusyMarkHeaderPopupMenuButton<String>(
            tooltip: 'Colored menu',
            icon: BusyMarkGlyphs.menuVertical,
            nativeMenuService: const NativeMenuService(channel: channel),
            itemBuilder: (_) => [
              BusyMarkPopupMenuItem<String>(
                value: 'guide',
                label: 'Guide',
                icon: BusyMarkGlyphs.tree,
                iconColor: Colors.orange,
              ),
            ],
            onSelected: (value) => selection = value,
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Colored menu'));
    await tester.pumpAndSettle();

    expect(selection, 'guide');
    expect(showCall?.method, 'show');
    final arguments = showCall?.arguments as Map<Object?, Object?>;
    expect(
      (arguments['entries'] as List<Object?>).single,
      containsPair('iconColor', Colors.orange.toARGB32()),
    );
    expect(find.text('Guide'), findsNothing);
  });

  testWidgets('header popup preserves asynchronous menu loading', (
    tester,
  ) async {
    final items = Completer<List<PopupMenuEntry<String>>>();
    String? selection;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BusyMarkHeaderPopupMenuButton<String>(
            tooltip: 'Async menu',
            icon: BusyMarkGlyphs.menuVertical,
            itemBuilder: (_) => items.future,
            onSelected: (value) => selection = value,
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Async menu'));
    await tester.pump();
    expect(find.text('Loaded action'), findsNothing);

    items.complete([
      BusyMarkPopupMenuItem(value: 'loaded', label: 'Loaded action'),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('Loaded action'), findsOneWidget);

    await tester.tap(find.text('Loaded action'));
    await tester.pumpAndSettle();
    expect(selection, 'loaded');
  });

  test('semantic theme retains Yaru geometry, typography, and interaction', () {
    const accent = Color(0xFF7764D8);

    for (final brightness in Brightness.values) {
      final base = switch (brightness) {
        Brightness.light => createYaruLightTheme(primaryColor: accent),
        Brightness.dark => createYaruDarkTheme(primaryColor: accent),
      };
      final theme = buildBusyMarkTheme(
        brightness: brightness,
        accentColor: accent,
      );

      expect(theme.colorScheme.primary, accent);
      expect(theme.colorScheme.secondary, accent);
      expect(
        theme.colorScheme.primaryContainer,
        base.colorScheme.primaryContainer,
      );
      expect(
        theme.colorScheme.onPrimaryContainer,
        base.colorScheme.onPrimaryContainer,
      );
      expect(
        _contrastRatio(theme.colorScheme.onPrimary, theme.colorScheme.primary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(
          theme.colorScheme.onPrimaryContainer,
          theme.colorScheme.primaryContainer,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(theme.colorScheme.onError, theme.colorScheme.error),
        greaterThanOrEqualTo(4.5),
      );
      expect(theme.visualDensity, base.visualDensity);
      expect(theme.splashFactory.runtimeType, base.splashFactory.runtimeType);
      final tooltipDecoration = theme.tooltipTheme.decoration! as BoxDecoration;
      final tooltipBorder = tooltipDecoration.border! as Border;
      expect(tooltipDecoration.color, BusyMarkTooltipStyle.background);
      expect(tooltipDecoration.borderRadius, BusyMarkTooltipStyle.borderRadius);
      expect(tooltipBorder.top.color, BusyMarkTooltipStyle.border);
      expect(
        theme.tooltipTheme.textStyle?.color,
        BusyMarkTooltipStyle.foreground,
      );
      expect(
        theme.tooltipTheme.textStyle?.fontSize,
        BusyMarkTypography.tooltipFontSize,
      );
      expect(theme.tooltipTheme.padding, BusyMarkTooltipStyle.padding);
      expect(theme.tooltipTheme.constraints, BusyMarkTooltipStyle.constraints);
      expect(theme.tooltipTheme.waitDuration, BusyMarkMotion.tooltipWait);
      expect(
        theme.textTheme.bodyMedium?.fontFamily,
        base.textTheme.bodyMedium?.fontFamily,
      );
      expect(
        theme.textTheme.bodyMedium?.letterSpacing,
        base.textTheme.bodyMedium?.letterSpacing,
      );
      final colors = theme.extension<BusyMarkSurfaceColors>()!;
      final floatingSide = BorderSide(color: colors.floatingBorder);
      final dialogSide = BorderSide(color: colors.dialogOutline);
      _expectSameGeometryWithSide(
        theme.dialogTheme.shape,
        base.dialogTheme.shape,
        dialogSide,
      );
      _expectSameGeometryWithSide(
        theme.popupMenuTheme.shape,
        base.popupMenuTheme.shape,
        floatingSide,
      );
      expect(
        theme.menuTheme.style?.shape?.resolve({}),
        base.menuTheme.style?.shape?.resolve({}),
      );
      expect(theme.menuTheme.style?.side?.resolve({}), floatingSide);
      expect(
        theme.dropdownMenuTheme.menuStyle?.shape?.resolve({}),
        base.dropdownMenuTheme.menuStyle?.shape?.resolve({}),
      );
      expect(
        theme.dropdownMenuTheme.menuStyle?.side?.resolve({}),
        floatingSide,
      );
      expect(
        theme.listTileTheme.selectedColor,
        base.listTileTheme.selectedColor,
      );
      expect(
        theme.listTileTheme.selectedTileColor,
        base.listTileTheme.selectedTileColor,
      );
      expect(theme.colorScheme.surface, colors.view);
      expect(theme.colorScheme.onSurface, colors.foreground);
      expect(theme.colorScheme.onSurfaceVariant, colors.mutedForeground);
      expect(theme.colorScheme.surfaceContainerLowest, colors.view);
      expect(theme.colorScheme.surfaceContainerLow, colors.window);
      expect(theme.colorScheme.surfaceContainer, colors.panel);
      expect(theme.colorScheme.surfaceContainerHigh, colors.secondarySidebar);
      expect(theme.colorScheme.surfaceContainerHighest, colors.sidebar);
      final containers = [
        theme.colorScheme.surfaceContainerLowest,
        theme.colorScheme.surfaceContainerLow,
        theme.colorScheme.surfaceContainer,
        theme.colorScheme.surfaceContainerHigh,
        theme.colorScheme.surfaceContainerHighest,
      ];
      for (final color in containers) {
        expect(color.a, 1, reason: '$brightness surface containers are opaque');
      }
      final containerLuminances = [
        for (final color in containers) color.computeLuminance(),
      ];
      for (var index = 0; index < containerLuminances.length - 1; index++) {
        final current = containerLuminances[index];
        final next = containerLuminances[index + 1];
        expect(
          brightness == Brightness.light ? current >= next : current <= next,
          isTrue,
          reason: '$brightness surface containers follow elevation order',
        );
      }
      expect(theme.colorScheme.outline, colors.border);
      expect(theme.colorScheme.outlineVariant, colors.divider);
      expect(theme.colorScheme.scrim, BusyMarkLinuxPalette.black);
      expect(
        theme.inputDecorationTheme.filled,
        base.inputDecorationTheme.filled,
      );
      expect(
        theme.inputDecorationTheme.fillColor,
        base.inputDecorationTheme.fillColor,
      );
      expect(
        theme.inputDecorationTheme.border,
        base.inputDecorationTheme.border,
      );
      expect(
        theme.inputDecorationTheme.enabledBorder,
        base.inputDecorationTheme.enabledBorder,
      );
      expect(
        theme.inputDecorationTheme.focusedBorder,
        base.inputDecorationTheme.focusedBorder?.copyWith(
          borderSide: BorderSide(
            color: colors.foreground.withValues(alpha: .65),
            width: BusyMarkStroke.focus,
          ),
        ),
      );
      expect(
        theme.inputDecorationTheme.contentPadding,
        base.inputDecorationTheme.contentPadding,
      );
      expect(
        theme.dropdownMenuTheme.inputDecorationTheme,
        base.dropdownMenuTheme.inputDecorationTheme,
      );
      expect(
        theme.filledButtonTheme.style?.minimumSize?.resolve({}),
        base.filledButtonTheme.style?.minimumSize?.resolve({}),
      );
      expect(
        theme.filledButtonTheme.style?.padding?.resolve({}),
        base.filledButtonTheme.style?.padding?.resolve({}),
      );
      expect(
        theme.filledButtonTheme.style?.shape?.resolve({}),
        base.filledButtonTheme.style?.shape?.resolve({}),
      );
      expect(
        theme.filledButtonTheme.style?.overlayColor?.resolve({
          WidgetState.hovered,
        }),
        base.filledButtonTheme.style?.overlayColor?.resolve({
          WidgetState.hovered,
        }),
      );
      final segmentedShape = theme.segmentedButtonTheme.style?.shape?.resolve(
        const <WidgetState>{},
      );
      expect(segmentedShape, isA<RoundedRectangleBorder>());
      expect(segmentedShape, isNot(isA<StadiumBorder>()));
      expect(
        (segmentedShape! as RoundedRectangleBorder).borderRadius,
        BorderRadius.circular(kYaruButtonRadius),
      );
      expect(
        theme.segmentedButtonTheme.style?.padding?.resolve({}),
        base.filledButtonTheme.style?.padding?.resolve({}),
      );
      expect(
        theme.segmentedButtonTheme.style?.minimumSize?.resolve({}),
        base.filledButtonTheme.style?.minimumSize?.resolve({}),
      );
    }
  });

  test('accent controls use the native Yaru foreground and fill roles', () {
    final theme = buildBusyMarkTheme(
      brightness: Brightness.dark,
      accentColor: BusyMarkLinuxPalette.ubuntuMagentaAccent,
    );
    const selected = {WidgetState.selected};

    expect(theme.colorScheme.onPrimary, BusyMarkLinuxPalette.white);
    expect(
      theme.elevatedButtonTheme.style?.foregroundColor?.resolve({}),
      BusyMarkLinuxPalette.white,
    );
    expect(
      theme.checkboxTheme.checkColor?.resolve(selected),
      BusyMarkLinuxPalette.white,
    );
    expect(
      theme.radioTheme.fillColor?.resolve(selected),
      BusyMarkLinuxPalette.ubuntuMagentaAccent,
    );
  });

  test('semantic surfaces use one modern neutral Linux role ladder', () {
    const blue = Color(0xFF3584E4);
    const orange = Color(0xFFE95420);

    BusyMarkSurfaceColors colors(Brightness brightness, Color accent) {
      final base = switch (brightness) {
        Brightness.light => createYaruLightTheme(primaryColor: accent),
        Brightness.dark => createYaruDarkTheme(primaryColor: accent),
      };
      return BusyMarkSurfaceColors.fromTheme(base);
    }

    final light = colors(Brightness.light, blue);
    expect(light.window, const Color(0xFFFAFAFA));
    expect(light.view, const Color(0xFFFFFFFF));
    expect(light.sidebar, const Color(0xFFEBEBEB));
    expect(light.secondarySidebar, const Color(0xFFF0F0F0));
    expect(light.sidebarBorder, const Color.fromRGBO(24, 24, 24, 0.08));
    expect(light.headerbar, const Color(0xFFFAFAFA));
    expect(light.card, const Color(0xFFFFFFFF));
    expect(light.groupedSurface, const Color(0xFFFFFFFF));
    expect(light.cardShade, const Color.fromRGBO(24, 24, 24, 0.08));
    expect(light.dialog, const Color(0xFFFAFAFA));
    expect(light.popover, const Color(0xFFFAFAFA));
    expect(light.card, isNot(light.dialog));
    expect(light.groupedSurface, isNot(light.dialog));
    expect(light.control, const Color.fromRGBO(0, 0, 0, 0.10));
    expect(light.dialogOutline, const Color.fromRGBO(255, 255, 255, 0.07));
    expect(light.floatingBorder, const Color.fromRGBO(0, 0, 0, 0.14));
    expect(light.controlHover, const Color.fromRGBO(0, 0, 0, 0.14));
    expect(light.controlActive, const Color.fromRGBO(0, 0, 0, 0.18));

    final dark = colors(Brightness.dark, blue);
    expect(dark.window, const Color(0xFF2C2C2C));
    expect(dark.view, const Color(0xFF272727));
    expect(dark.sidebar, const Color(0xFF393939));
    expect(dark.secondarySidebar, const Color(0xFF323232));
    expect(dark.sidebarBorder, const Color.fromRGBO(16, 16, 16, 0.35));
    expect(dark.headerbar, const Color(0xFF393939));
    expect(dark.card, const Color(0xFF3D3D3D));
    expect(dark.groupedSurface, const Color.fromRGBO(255, 255, 255, 0.08));
    expect(dark.cardShade, const Color.fromRGBO(0, 0, 0, 0.36));
    expect(
      Color.alphaBlend(dark.groupedSurface, dark.window).toARGB32(),
      dark.card.toARGB32(),
    );
    expect(dark.dialog, const Color(0xFF3E3E3E));
    expect(dark.popover, const Color(0xFF3E3E3E));
    expect(dark.card, isNot(dark.dialog));
    expect(dark.groupedSurface, isNot(dark.dialog));
    expect(dark.control, const Color.fromRGBO(255, 255, 255, 0.10));
    expect(dark.dialogOutline, const Color.fromRGBO(255, 255, 255, 0.07));
    expect(dark.floatingBorder, const Color.fromRGBO(0, 0, 0, 0.14));
    expect(dark.controlHover, const Color.fromRGBO(255, 255, 255, 0.14));
    expect(dark.controlActive, const Color.fromRGBO(255, 255, 255, 0.18));

    final orangeLight = colors(Brightness.light, orange);
    final orangeDark = colors(Brightness.dark, orange);
    expect(orangeLight.window, light.window);
    expect(orangeLight.sidebar, light.sidebar);
    expect(orangeLight.groupedSurface, light.groupedSurface);
    expect(orangeDark.window, dark.window);
    expect(orangeDark.sidebar, dark.sidebar);
    expect(orangeDark.groupedSurface, dark.groupedSurface);
    for (final palette in [light, dark]) {
      expect(palette.mutedForeground.a, 1);
      for (final background in [
        palette.view,
        palette.window,
        palette.sidebar,
        palette.secondarySidebar,
        palette.headerbar,
        palette.headerbarFlat,
        palette.panel,
        palette.card,
        palette.dialog,
        palette.popover,
      ]) {
        expect(
          _contrastRatio(palette.mutedForeground, background),
          greaterThanOrEqualTo(4.5),
          reason: 'Muted text must remain legible on $background',
        );
      }
      expect(palette.admonitionNote, isNot(palette.card));
      expect(palette.admonitionTip, isNot(palette.card));
      expect(palette.admonitionWarning, isNot(palette.card));
    }
  });

  test('equal-choice segmented selection stays neutral', () {
    const accent = Color(0xFFED5B00);
    final theme = buildBusyMarkTheme(
      brightness: Brightness.light,
      accentColor: accent,
    );
    final colors = theme.extension<BusyMarkSurfaceColors>()!;
    final style = theme.segmentedButtonTheme.style!;

    expect(style.backgroundColor?.resolve({}), colors.control);
    expect(
      style.backgroundColor?.resolve({WidgetState.selected}),
      colors.controlActive,
    );
    expect(
      style.foregroundColor?.resolve({WidgetState.selected}),
      colors.foreground,
    );
    expect(
      style.backgroundColor?.resolve({WidgetState.selected}),
      isNot(accent),
    );
    expect(style.side?.resolve({WidgetState.selected}), BorderSide.none);
  });

  testWidgets('grouped cards use native boxed-list depth and roles', (
    tester,
  ) async {
    final theme = buildBusyMarkTheme(
      brightness: Brightness.dark,
      accentColor: const Color(0xFF3584E4),
    );
    final colors = theme.extension<BusyMarkSurfaceColors>()!;

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          backgroundColor: colors.dialog,
          body: Column(
            children: [
              const BusyMarkSurface(child: SizedBox(height: 20)),
              BusyMarkGroupedList(
                filled: true,
                children: [
                  BusyMarkActionRow(title: 'One', onTap: () {}),
                  BusyMarkActionRow(title: 'Two', onTap: () {}),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    final groupedSurface = find.byType(BusyMarkGroupedSurface);
    final groupedMaterial = tester.widget<Material>(
      find.descendant(
        of: groupedSurface,
        matching: find.byWidgetPredicate(
          (widget) => widget is Material && widget.color == colors.card,
        ),
      ),
    );
    expect(groupedMaterial.elevation, theme.cardTheme.elevation);
    expect(groupedMaterial.shadowColor, Colors.transparent);
    expect(groupedMaterial.clipBehavior, Clip.antiAlias);
    expect(
      _nativeCardDecoration(tester, groupedSurface).shadows,
      BusyMarkShadow.nativeCardShadows(theme.colorScheme.shadow),
    );
    expect(
      (groupedMaterial.shape! as RoundedRectangleBorder).borderRadius,
      BorderRadius.circular(kYaruContainerRadius),
    );

    final cardMaterial = tester.widget<Material>(
      find.descendant(
        of: find.byType(BusyMarkSurface).first,
        matching: find.byWidgetPredicate(
          (widget) => widget is Material && widget.color == colors.card,
        ),
      ),
    );
    expect(cardMaterial.elevation, theme.cardTheme.elevation);
    expect(cardMaterial.shadowColor, Colors.transparent);
    expect(
      (cardMaterial.shape! as RoundedRectangleBorder).borderRadius,
      BorderRadius.circular(kYaruContainerRadius),
    );
    expect(
      tester.widget<Divider>(find.byType(Divider)).color,
      colors.cardShade,
    );
    expect(tester.widget<Divider>(find.byType(Divider)).height, 1);
    expect(
      DefaultTextStyle.of(tester.element(find.text('One'))).style.color,
      isNot(colors.mutedForeground),
    );
  });

  testWidgets('grouped list headings use the native semantic heading style', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      final theme = buildBusyMarkTheme(
        brightness: brightness,
        accentColor: const Color(0xFF3584E4),
      );
      final colors = theme.extension<BusyMarkSurfaceColors>()!;

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          darkTheme: theme,
          themeMode: brightness == Brightness.dark
              ? ThemeMode.dark
              : ThemeMode.light,
          themeAnimationDuration: Duration.zero,
          home: const Scaffold(
            body: BusyMarkGroupedList(
              title: 'Native heading',
              description: 'Secondary description',
              children: [BusyMarkActionRow(title: 'Setting')],
            ),
          ),
        ),
      );

      final heading = tester.widget<Text>(find.text('Native heading'));
      expect(heading.style?.fontSize, theme.textTheme.bodyMedium?.fontSize);
      expect(heading.style?.fontWeight, FontWeight.w700);
      expect(heading.style?.color, colors.foreground);
      expect(heading.style?.color, isNot(colors.mutedForeground));

      final description = tester.widget<Text>(
        find.text('Secondary description'),
      );
      expect(description.style?.color, theme.colorScheme.onSurfaceVariant);
      expect(description.style?.fontWeight, isNot(FontWeight.w700));
    }
  });

  testWidgets('contextual banner uses semantic surfaces in light and dark', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      final theme = buildBusyMarkTheme(
        brightness: brightness,
        accentColor: const Color(0xFF3584E4),
      );
      final colors = theme.extension<BusyMarkSurfaceColors>()!;

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          darkTheme: theme,
          themeMode: brightness == Brightness.dark
              ? ThemeMode.dark
              : ThemeMode.light,
          themeAnimationDuration: Duration.zero,
          home: Scaffold(
            body: SizedBox(
              width: 360,
              child: BusyMarkBanner(
                title: 'Test English dictionary is not installed',
                actionLabel: 'Install dictionary',
                onAction: () {},
              ),
            ),
          ),
        ),
      );

      final title = tester.widget<Text>(
        find.text('Test English dictionary is not installed'),
      );
      final surface = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(BusyMarkBanner),
          matching: find.byType(DecoratedBox),
        ),
      );
      final decoration = surface.decoration as BoxDecoration;
      expect(title.style?.color, colors.foreground);
      expect(title.style?.fontSize, theme.textTheme.bodySmall?.fontSize);
      expect(title.style?.fontWeight, isNot(FontWeight.w700));
      expect(title.maxLines, 2);
      expect(title.softWrap, isTrue);
      expect(title.overflow, TextOverflow.ellipsis);
      expect(title.textAlign, TextAlign.start);
      expect(decoration.color, colors.panel);
      expect(decoration.border?.bottom.color, colors.divider);
      expect(
        find.descendant(
          of: find.byType(BusyMarkBanner),
          matching: find.byType(FilledButton),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(BusyMarkBanner),
          matching: find.byType(ElevatedButton),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(BusyMarkBanner),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Padding &&
                widget.padding ==
                    const EdgeInsets.symmetric(
                      horizontal: BusyMarkSpacing.md,
                      vertical: BusyMarkSpacing.xs,
                    ),
          ),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('contextual banner animates its mounted layout height', (
    tester,
  ) async {
    const bannerKey = ValueKey('animated-banner');

    Future<void> pumpBanner(bool revealed) {
      return tester.pumpWidget(
        MaterialApp(
          theme: buildBusyMarkTheme(
            brightness: Brightness.light,
            accentColor: const Color(0xFF3584E4),
          ),
          home: Scaffold(
            body: Align(
              alignment: Alignment.topCenter,
              child: BusyMarkBanner(
                key: bannerKey,
                title: 'Dictionary is not installed',
                revealed: revealed,
              ),
            ),
          ),
        ),
      );
    }

    await pumpBanner(false);
    final banner = find.byKey(bannerKey);
    expect(tester.getSize(banner).height, 0);

    await pumpBanner(true);
    final immediateRevealHeight = tester.getSize(banner).height;
    await tester.pump(const Duration(milliseconds: 125));
    final partialRevealHeight = tester.getSize(banner).height;
    await tester.pumpAndSettle();
    final fullHeight = tester.getSize(banner).height;

    expect(immediateRevealHeight, lessThan(fullHeight));
    expect(partialRevealHeight, greaterThan(0));
    expect(partialRevealHeight, lessThan(fullHeight));

    await pumpBanner(false);
    await tester.pump(const Duration(milliseconds: 125));
    final partialConcealHeight = tester.getSize(banner).height;
    expect(partialConcealHeight, greaterThan(0));
    expect(partialConcealHeight, lessThan(fullHeight));
    await tester.pumpAndSettle();
    expect(tester.getSize(banner).height, 0);
  });

  testWidgets('contextual banner reveal honors reduced motion', (tester) async {
    const bannerKey = ValueKey('reduced-motion-banner');

    Future<void> pumpBanner(bool revealed) {
      return tester.pumpWidget(
        MaterialApp(
          theme: buildBusyMarkTheme(
            brightness: Brightness.light,
            accentColor: const Color(0xFF3584E4),
          ),
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: Align(
                alignment: Alignment.topCenter,
                child: BusyMarkBanner(
                  key: bannerKey,
                  title: 'Dictionary is not installed',
                  revealed: revealed,
                ),
              ),
            ),
          ),
        ),
      );
    }

    await pumpBanner(false);
    final banner = find.byKey(bannerKey);
    expect(tester.getSize(banner).height, 0);

    await pumpBanner(true);
    expect(tester.getSize(banner).height, greaterThan(0));

    await pumpBanner(false);
    expect(tester.getSize(banner).height, 0);
  });

  testWidgets('dialog grouped cards resolve the contextual native layer', (
    tester,
  ) async {
    final theme = buildBusyMarkTheme(
      brightness: Brightness.dark,
      accentColor: const Color(0xFF3584E4),
    );
    final colors = theme.extension<BusyMarkSurfaceColors>()!;

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: BusyMarkSurfaceScope(
          role: BusyMarkSurfaceRole.dialog,
          child: const BusyMarkGroupedSurface(child: SizedBox(height: 40)),
        ),
      ),
    );

    final expected = Color.alphaBlend(colors.groupedSurface, colors.dialog);
    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(BusyMarkGroupedSurface),
        matching: find.byWidgetPredicate(
          (widget) => widget is Material && widget.color == expected,
        ),
      ),
    );
    expect(material.color, expected);
    expect(expected, isNot(colors.card));
  });

  for (final brightness in Brightness.values) {
    testWidgets('grouped rows use the native ${brightness.name} hover role', (
      tester,
    ) async {
      final baseTheme = buildBusyMarkTheme(
        brightness: brightness,
        accentColor: const Color(0xFF3584E4),
      );
      const rowHover = Color(0x1A2A7FFF);
      final theme = baseTheme.copyWith(hoverColor: rowHover);

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Column(
              children: [
                BusyMarkActionRow(title: 'Open', onTap: () {}),
                BusyMarkSwitchRow(
                  title: 'Enabled',
                  value: true,
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ),
      );

      final expectedHover = brightness == Brightness.dark
          ? rowHover
          : rowHover.withValues(
              alpha: rowHover.a * BusyMarkAlpha.groupedRowLightHoverStrength,
            );
      final actionTile = tester.widget<YaruListTile>(
        find.descendant(
          of: find.byType(BusyMarkActionRow),
          matching: find.byType(YaruListTile),
        ),
      );
      final switchTile = tester.widget<YaruListTile>(
        find.descendant(
          of: find.byType(BusyMarkSwitchRow),
          matching: find.byType(YaruListTile),
        ),
      );
      expect(actionTile.hoverColor, expectedHover);
      expect(switchTile.hoverColor, expectedHover);
    });
  }

  testWidgets('grouped row subtitles use semantic native text roles', (
    tester,
  ) async {
    final theme = buildBusyMarkTheme(
      brightness: Brightness.dark,
      accentColor: const Color(0xFF3584E4),
    );
    final colors = theme.extension<BusyMarkSurfaceColors>()!;

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const Scaffold(
          body: Column(
            children: [
              BusyMarkActionRow(title: 'Open', subtitle: 'Markdown document'),
              BusyMarkActionRow(
                title: 'Unavailable',
                subtitle: 'Disabled description',
                enabled: false,
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      DefaultTextStyle.of(
        tester.element(find.text('Markdown document')),
      ).style.color,
      colors.mutedForeground,
    );
    expect(
      DefaultTextStyle.of(
        tester.element(find.text('Disabled description')),
      ).style.color,
      colors.disabledForeground,
    );
  });

  testWidgets('dialog roles and popup selectors use real themed buttons', (
    tester,
  ) async {
    final theme = buildBusyMarkTheme(
      brightness: Brightness.dark,
      accentColor: const Color(0xFF3584E4),
    );
    String? selectedTheme;

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Column(
            children: [
              BusyMarkDialogButton(label: 'Cancel', onPressed: () {}),
              BusyMarkDialogButton(
                label: 'Save',
                suggested: true,
                onPressed: () {},
              ),
              BusyMarkDialogButton(
                label: 'Delete',
                destructive: true,
                onPressed: () {},
              ),
              BusyMarkPopupSelector<String>(
                value: 'system',
                label: 'System',
                tooltip: 'Theme',
                options: const [
                  BusyMarkPopupSelectorOption(value: 'system', label: 'System'),
                  BusyMarkPopupSelectorOption(value: 'light', label: 'Light'),
                ],
                onSelected: (value) => selectedTheme = value,
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      find.descendant(
        of: find.widgetWithText(BusyMarkDialogButton, 'Cancel'),
        matching: find.byType(FilledButton),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.widgetWithText(BusyMarkDialogButton, 'Save'),
        matching: find.byType(ElevatedButton),
      ),
      findsOneWidget,
    );
    final destructive = tester.widget<ElevatedButton>(
      find.descendant(
        of: find.widgetWithText(BusyMarkDialogButton, 'Delete'),
        matching: find.byType(ElevatedButton),
      ),
    );
    expect(
      destructive.style?.foregroundColor?.resolve({}),
      BusyMarkDestructiveButtonStyle.foreground(theme),
    );
    expect(
      destructive.style?.backgroundColor?.resolve({}),
      BusyMarkDestructiveButtonStyle.background(theme),
    );

    final menuFinder = find.descendant(
      of: find.byType(BusyMarkPopupSelector<String>),
      matching: find.byType(BusyMarkMenuButton<String>),
    );
    final selector = tester.widget<BusyMarkMenuButton<String>>(menuFinder);
    final selectorFinder = find.descendant(
      of: find.byType(BusyMarkPopupSelector<String>),
      matching: find.byType(TextButton),
    );
    final selectorButton = tester.widget<TextButton>(selectorFinder);
    expect(
      selectorButton.style?.foregroundColor,
      same(theme.outlinedButtonTheme.style?.foregroundColor),
      reason: 'The borderless selector retains the neutral themed foreground',
    );
    expect(
      selectorButton.style?.iconColor,
      same(theme.outlinedButtonTheme.style?.iconColor),
    );
    expect(selectorButton.style?.side, isNull);
    expect(selector.enabled, isTrue);
    expect(selector.items, hasLength(2));

    await tester.tap(find.byTooltip('Theme'));
    await tester.pumpAndSettle();
    expect(find.text('Light'), findsOneWidget);
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(selectedTheme, 'light');
  });

  for (final brightness in Brightness.values) {
    testWidgets('sidebar and Settings selectors share borderless theme states '
        'in ${brightness.name}', (tester) async {
      final theme = buildBusyMarkTheme(
        brightness: brightness,
        accentColor: const Color(0xFF3584E4),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Directionality(
              textDirection: TextDirection.rtl,
              child: MediaQuery(
                data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
                child: SizedBox(
                  width: 300,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Text('Search:'),
                          Expanded(
                            child: BusyMarkPopupSelector<String>(
                              key: const ValueKey('sidebar-selector'),
                              value: 'document',
                              label: 'Document Text',
                              tooltip: 'Search category',
                              fullWidth: true,
                              maxLabelLines: 2,
                              options: const [
                                BusyMarkPopupSelectorOption(
                                  value: 'document',
                                  label: 'Document Text',
                                ),
                              ],
                              onSelected: (_) {},
                            ),
                          ),
                        ],
                      ),
                      BusyMarkGroupedList(
                        filled: true,
                        children: [
                          BusyMarkActionRow(
                            title: 'Theme',
                            trailing: BusyMarkPopupSelector<String>(
                              key: const ValueKey('settings-selector'),
                              value: 'system',
                              label: 'System',
                              tooltip: 'Theme',
                              options: const [
                                BusyMarkPopupSelectorOption(
                                  value: 'system',
                                  label: 'System',
                                ),
                              ],
                              onSelected: (_) {},
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      for (final key in ['sidebar-selector', 'settings-selector']) {
        final button = find.descendant(
          of: find.byKey(ValueKey(key)),
          matching: find.byType(TextButton),
        );
        final control = tester.widget<TextButton>(button);
        final materialFinder = find.descendant(
          of: button,
          matching: find.byType(Material),
        );
        void expectBorderless() {
          final material = tester.widget<Material>(materialFinder);
          expect((material.shape! as OutlinedBorder).side, BorderSide.none);
          expect(material.color, BusyMarkLinuxPalette.transparent);
          expect(tester.takeException(), isNull);
        }

        expectBorderless();
        control.focusNode!.requestFocus();
        await tester.pumpAndSettle();
        expect(control.focusNode!.hasFocus, isTrue);
        expectBorderless();
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(tester.getCenter(button));
        await tester.pumpAndSettle();
        expectBorderless();
        await mouse.removePointer();
        await tester.pumpAndSettle();
      }
    });
  }

  for (final brightness in Brightness.values) {
    testWidgets('WYSIWYG toolbar uses accent controls in ${brightness.name}', (
      tester,
    ) async {
      const accent = Color(0xFFE95420);
      final theme = buildBusyMarkTheme(
        brightness: brightness,
        accentColor: accent,
      );
      final colors = theme.extension<BusyMarkSurfaceColors>()!;
      final boundaryKey = GlobalKey();
      var backdrop = colors.view;
      var blockCommandsEnabled = true;
      var blockCommandCalls = 0;
      var audioEnabled = true;
      var audioCalls = 0;
      late StateSetter rebuild;
      final disabledBackground = Color.alphaBlend(
        colors.disabledControl,
        colors.view,
      );
      tester.view
        ..physicalSize = const Size(900, 240)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          localizationsDelegates: busyMarkLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RepaintBoundary(
            key: boundaryKey,
            child: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  rebuild = setState;
                  return ColoredBox(
                    color: backdrop,
                    child: BusyMarkWysiwygToolbar(
                      onBlockCommand: (_) => blockCommandCalls++,
                      isBlockCommandEnabled: (_) => blockCommandsEnabled,
                      onAdmonitionCommand: (_) {},
                      admonitionsEnabled: true,
                      onInlineCommand: (_) {},
                      onLinkCommand: () {},
                      onInlineMathCommand: () {},
                      onDisplayMathCommand: () {},
                      onImageCommand: () {},
                      onInlineImageCommand: () {},
                      onAudioCommand: audioEnabled ? () => audioCalls++ : null,
                      onTableCommand: () {},
                      onHtmlCommand: () {},
                      onIndentCommand: () {},
                      onOutdentCommand: () {},
                      onToggleTaskCommand: () {},
                      onHardBreakCommand: () {},
                      onBlankLineCommand: () {},
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final toolbar = find.byType(BusyMarkWysiwygToolbar);
      final popups = tester.widgetList<BusyMarkHeaderPopupMenuButton>(
        find.descendant(
          of: toolbar,
          matching: find.byWidgetPredicate(
            (widget) => widget is BusyMarkHeaderPopupMenuButton,
          ),
        ),
      );
      expect(popups, hasLength(2));
      expect(
        popups.where((popup) => popup.tooltip == 'Writerside'),
        hasLength(1),
      );
      expect(
        popups.where((popup) => popup.tooltip == 'Semantic formatting'),
        isEmpty,
      );
      expect(popups.every((popup) => !popup.transparent), isTrue);
      expect(popups.every((popup) => !popup.elevated), isTrue);
      expect(
        popups.every(
          (popup) => popup.foregroundColor == BusyMarkLinuxPalette.white,
        ),
        isTrue,
      );
      expect(
        popups.every((popup) => popup.backgroundColor?.resolve({}) == accent),
        isTrue,
      );
      expect(
        popups.every(
          (popup) =>
              popup.backgroundColor?.resolve({WidgetState.disabled}) ==
              disabledBackground,
        ),
        isTrue,
      );
      final l10n = AppLocalizations.of(tester.element(toolbar));
      final buttons = tester
          .widgetList<BusyMarkHeaderIconButton>(
            find.descendant(
              of: toolbar,
              matching: find.byType(BusyMarkHeaderIconButton),
            ),
          )
          .toList(growable: false);
      expect(buttons.map((button) => button.tooltip), [
        l10n.textStyle,
        l10n.bold,
        l10n.italic,
        l10n.underline,
        l10n.strikethrough,
        l10n.inlineCode,
        l10n.link,
        l10n.inlineMath,
        l10n.hardLineBreak,
        l10n.insertBlankLine,
        l10n.writerside,
        l10n.blockquote,
        l10n.codeBlock,
        l10n.displayMath,
        l10n.htmlBlock,
        l10n.thematicBreak,
        l10n.unorderedList,
        l10n.orderedList,
        l10n.taskList,
        l10n.toggleTaskChecked,
        l10n.indentListItem,
        l10n.outdentListItem,
        l10n.image,
        l10n.inlineImage,
        l10n.insertAudio,
        l10n.table,
      ]);
      expect(
        buttons.any((button) => button.tooltip == l10n.codeBlockLanguage),
        isFalse,
      );
      final buttonsByTooltip = {
        for (final button in buttons) button.tooltip: button,
      };
      expect(buttonsByTooltip[l10n.codeBlock]?.icon, BusyMarkGlyphs.codeBlock);
      expect(buttonsByTooltip[l10n.htmlBlock]?.icon, BusyMarkGlyphs.htmlBlock);
      expect(
        buttonsByTooltip[l10n.insertBlankLine]?.icon,
        BusyMarkGlyphs.blankLine,
      );
      expect(
        buttonsByTooltip[l10n.codeBlock]?.icon,
        isNot(buttonsByTooltip[l10n.htmlBlock]?.icon),
      );
      expect(
        find.descendant(
          of: toolbar,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is SizedBox &&
                widget.key is ValueKey<String> &&
                (widget.key! as ValueKey<String>).value.startsWith(
                  'wysiwyg-toolbar-group-separator-',
                ),
          ),
        ),
        findsNWidgets(4),
      );

      final actions = tester.widgetList<BusyMarkHeaderIconButton>(
        find.descendant(
          of: toolbar,
          matching: find.byType(BusyMarkHeaderIconButton),
        ),
      );
      expect(actions, isNotEmpty);
      expect(actions.every((button) => !button.transparent), isTrue);
      expect(actions.every((button) => !button.elevated), isTrue);
      expect(
        actions.every(
          (button) => button.foregroundColor == BusyMarkLinuxPalette.white,
        ),
        isTrue,
      );
      expect(
        actions.every(
          (button) => button.backgroundColor?.resolve({}) == accent,
        ),
        isTrue,
      );
      expect(
        actions.every(
          (button) =>
              button.backgroundColor?.resolve({WidgetState.disabled}) ==
              disabledBackground,
        ),
        isTrue,
      );

      final renderedButtons = tester.widgetList<YaruIconButton>(
        find.descendant(of: toolbar, matching: find.byType(YaruIconButton)),
      );
      expect(renderedButtons, isNotEmpty);
      expect(
        find.descendant(
          of: toolbar,
          matching: find.byWidgetPredicate(
            (widget) => widget is PhysicalShape && widget.elevation > 0,
          ),
        ),
        findsNothing,
      );
      for (final button in renderedButtons) {
        for (final states in [
          <WidgetState>{},
          {WidgetState.hovered},
          {WidgetState.pressed},
          {WidgetState.focused},
          {WidgetState.disabled},
        ]) {
          expect(button.style?.elevation?.resolve(states), isNull);
          expect(button.style?.shadowColor?.resolve(states), isNull);
          expect(
            button.style?.backgroundColor?.resolve(states),
            states.contains(WidgetState.disabled) ? disabledBackground : accent,
          );
        }
        expect(
          button.style?.foregroundColor?.resolve({}),
          BusyMarkLinuxPalette.white,
        );
        expect(
          button.style?.backgroundColor?.resolve({WidgetState.disabled}),
          disabledBackground,
        );
      }

      final actionButton = find.ancestor(
        of: find.byIcon(BusyMarkGlyphs.unorderedList),
        matching: find.byType(YaruIconButton),
      );
      expect(actionButton, findsOneWidget);
      final buttonSize = tester.getSize(actionButton);
      expect(buttonSize, const Size.square(BusyMarkSizes.iconButton));
      final probe = Offset(5, buttonSize.height / 2);
      final restPixels = await _capturePixels(tester, boundaryKey);
      final rest = _pixelAtLocal(tester, restPixels, actionButton, probe);
      _expectColorNear(rest, accent);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(actionButton));
      await tester.pumpAndSettle();
      final hoverPixels = await _capturePixels(tester, boundaryKey);
      final hover = _pixelAtLocal(tester, hoverPixels, actionButton, probe);
      final expectedHover = Color.alphaBlend(
        theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.08),
        accent,
      );
      _expectColorNear(hover, expectedHover);
      expect(hover, isNot(rest));

      await mouse.moveTo(Offset.zero);
      rebuild(() => blockCommandsEnabled = false);
      await tester.pumpAndSettle();
      expect(tester.widget<YaruIconButton>(actionButton).onPressed, isNull);
      final disabledPixels = await _capturePixels(tester, boundaryKey);
      final disabled = _pixelAtLocal(
        tester,
        disabledPixels,
        actionButton,
        probe,
      );

      // Selection or text beneath the floating toolbar must not show through
      // a disabled button's background.
      rebuild(() {
        backdrop = Color.alphaBlend(
          accent.withValues(alpha: 0.25),
          colors.view,
        );
      });
      await tester.pumpAndSettle();
      final selectedPixels = await _capturePixels(tester, boundaryKey);
      _expectColorNear(
        _pixelAtLocal(tester, selectedPixels, actionButton, probe),
        disabled,
      );
      await tester.tap(actionButton);
      expect(blockCommandCalls, 0);

      rebuild(() => blockCommandsEnabled = true);
      await tester.pumpAndSettle();
      final restoredPixels = await _capturePixels(tester, boundaryKey);
      _expectColorNear(
        _pixelAtLocal(tester, restoredPixels, actionButton, probe),
        accent,
      );
      await tester.tap(actionButton);
      expect(blockCommandCalls, 1);

      final audioButton = find.descendant(
        of: find.byKey(const ValueKey('wysiwyg-insert-audio')),
        matching: find.byType(YaruIconButton),
      );
      expect(
        buttonsByTooltip[l10n.insertAudio]?.icon,
        BusyMarkGlyphs.audioFile,
      );
      await tester.ensureVisible(audioButton);
      await tester.pumpAndSettle();
      expect(tester.getSize(audioButton), buttonSize);
      await tester.tap(audioButton);
      expect(audioCalls, 1);
      rebuild(() => audioEnabled = false);
      await tester.pumpAndSettle();
      expect(tester.widget<YaruIconButton>(audioButton).onPressed, isNull);
      await tester.tap(audioButton);
      expect(audioCalls, 1);
    });
  }

  testWidgets('dialog title and body share a clipped surface in both themes', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildBusyMarkTheme(
            brightness: brightness,
            accentColor: const Color(0xFFE95420),
          ),
          home: const Scaffold(
            body: BusyMarkDialogShell(
              title: 'Dialog',
              children: [Text('Body')],
            ),
          ),
        ),
      );
      final shell = find.byType(BusyMarkDialogShell);
      final dialog = tester.widget<Dialog>(
        find.descendant(of: shell, matching: find.byType(Dialog)),
      );
      final titleBar = tester.widget<YaruDialogTitleBar>(
        find.descendant(of: shell, matching: find.byType(YaruDialogTitleBar)),
      );
      expect(
        dialog.backgroundColor,
        busyMarkDialogSurfaceColor(tester.element(shell)),
      );
      expect(titleBar.backgroundColor, dialog.backgroundColor);
      expect(dialog.surfaceTintColor, dialog.backgroundColor);
      expect(dialog.clipBehavior, Clip.antiAlias);
    }
  });

  testWidgets('dialog actions wrap at narrow localized text widths', (
    tester,
  ) async {
    final theme = buildBusyMarkTheme(
      brightness: Brightness.light,
      accentColor: const Color(0xFFE95420),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Center(
            child: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
              child: SizedBox(
                width: 320,
                height: 520,
                child: BusyMarkDialogShell(
                  title: 'Unsaved changes',
                  actions: [
                    BusyMarkDialogButton(
                      label: 'Keep editing',
                      onPressed: () {},
                    ),
                    BusyMarkDialogButton(
                      label: 'Discard changes',
                      destructive: true,
                      onPressed: () {},
                    ),
                    BusyMarkDialogButton(
                      label: 'Save changes',
                      suggested: true,
                      onPressed: () {},
                    ),
                  ],
                  children: const [Text('Choose how to continue.')],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(OverflowBar), findsOneWidget);
    final actionRows = {
      for (final label in ['Keep editing', 'Discard changes', 'Save changes'])
        tester.getCenter(find.text(label)).dy,
    };
    expect(actionRows.length, greaterThan(1));
  });

  testWidgets(
    'action rows use semantic destructive foreground in light and dark themes',
    (tester) async {
      for (final brightness in Brightness.values) {
        final theme = buildBusyMarkTheme(
          brightness: brightness,
          accentColor: const Color(0xFFE95420),
        );
        final colors = theme.extension<BusyMarkSurfaceColors>()!;

        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: Column(
                children: [
                  BusyMarkActionRow(
                    title: 'Enabled delete',
                    destructive: true,
                    onTap: () {},
                  ),
                  const BusyMarkActionRow(title: 'Ordinary action'),
                  const BusyMarkActionRow(
                    title: 'Disabled delete',
                    destructive: true,
                    enabled: false,
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final enabled = find.text('Enabled delete');
        final enabledContext = tester.element(enabled);
        final expected = brightness == Brightness.dark
            ? BusyMarkLinuxPalette.destructiveForegroundDark
            : BusyMarkLinuxPalette.destructiveForegroundLight;
        expect(busyMarkDestructiveForeground(enabledContext), expected);
        expect(tester.widget<Text>(enabled).style?.color, expected);
        if (brightness == Brightness.dark) {
          expect(expected, isNot(theme.colorScheme.error));
        }

        final ordinary = find.text('Ordinary action');
        expect(
          DefaultTextStyle.of(tester.element(ordinary)).style.color,
          colors.foreground,
        );
        expect(
          tester.widget<Text>(find.text('Disabled delete')).style?.color,
          colors.disabledForeground,
        );
      }
    },
  );

  testWidgets('shared text-entry group delegates fields to the framework', (
    tester,
  ) async {
    final first = TextEditingController();
    final second = TextEditingController();
    addTearDown(first.dispose);
    addTearDown(second.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildBusyMarkTheme(
          brightness: Brightness.light,
          accentColor: const Color(0xFF3584E4),
        ),
        home: Scaffold(
          body: BusyMarkFloatingTextEntryGroup(
            children: [
              BusyMarkFloatingTextEntry(label: 'Name', controller: first),
              BusyMarkFloatingTextEntry(
                label: 'Description',
                controller: second,
                errorText: 'Required',
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(AutofillGroup), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Required'), findsOneWidget);
  });

  testWidgets('grouped text entry uses the native row-owned form surface', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildBusyMarkTheme(
          brightness: Brightness.light,
          accentColor: const Color(0xFF3584E4),
        ),
        home: Scaffold(
          body: BusyMarkGroupedList(
            filled: true,
            children: [
              BusyMarkGroupedTextEntry(
                label: 'Language',
                controller: controller,
                hintText: 'dart',
                errorText: 'Required',
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(YaruListTile), findsOneWidget);
    expect(find.byType(TextFormField), findsOneWidget);
    expect(
      tester
          .widget<BusyMarkGroupedTextEntry>(
            find.byType(BusyMarkGroupedTextEntry),
          )
          .readOnly,
      isFalse,
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.readOnly, isFalse);
    final decoration = field.decoration!;
    expect(decoration.filled, isFalse);
    expect(decoration.fillColor, Colors.transparent);
    expect(decoration.hoverColor, Colors.transparent);
    expect(decoration.border, InputBorder.none);
    expect(decoration.enabledBorder, InputBorder.none);
    expect(decoration.focusedBorder, InputBorder.none);
    expect(decoration.contentPadding, EdgeInsets.zero);
    expect(decoration.labelText, 'Language');
    expect(decoration.hintText, 'dart');
    expect(find.text('Required'), findsOneWidget);
  });

  testWidgets('grouped text entry forwards readOnly without disabling input', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildBusyMarkTheme(
          brightness: Brightness.light,
          accentColor: const Color(0xFF3584E4),
        ),
        home: const Scaffold(
          body: BusyMarkGroupedList(
            filled: true,
            children: [
              BusyMarkGroupedTextEntry(
                key: ValueKey('editable-entry'),
                label: 'Editable',
              ),
              BusyMarkGroupedTextEntry(
                key: ValueKey('readonly-entry'),
                label: 'Read only',
                readOnly: true,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(YaruListTile), findsNWidgets(2));
    TextField fieldUnder(String key) => tester.widget<TextField>(
      find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(TextField),
      ),
    );

    final editable = fieldUnder('editable-entry');
    final readOnly = fieldUnder('readonly-entry');
    expect(editable.readOnly, isFalse);
    expect(editable.enabled, isTrue);
    expect(readOnly.readOnly, isTrue);
    expect(readOnly.enabled, isTrue);
    expect(readOnly.decoration?.filled, isFalse);
    expect(readOnly.decoration?.border, InputBorder.none);
    expect(readOnly.decoration?.fillColor, Colors.transparent);
  });

  testWidgets('semantic standard icon button delegates to FilledButton.icon', (
    tester,
  ) async {
    var pressed = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: buildBusyMarkTheme(
          brightness: Brightness.light,
          accentColor: const Color(0xFF3584E4),
        ),
        home: Scaffold(
          body: BusyMarkPushButton.standardIcon(
            key: const ValueKey('semantic-standard-icon-button'),
            icon: const Icon(BusyMarkGlyphs.edit),
            label: const Text('Refactor'),
            onPressed: () => pressed = true,
          ),
        ),
      ),
    );

    final button = find.byKey(const ValueKey('semantic-standard-icon-button'));
    expect(button, findsOneWidget);
    expect(find.descendant(of: button, matching: find.byType(Icon)), findsOne);
    expect(
      find.descendant(of: button, matching: find.text('Refactor')),
      findsOne,
    );

    await tester.tap(button);
    expect(pressed, isTrue);
  });

  testWidgets('sidebar surface owns one directional semantic boundary', (
    tester,
  ) async {
    final theme = buildBusyMarkTheme(
      brightness: Brightness.dark,
      accentColor: const Color(0xFF3584E4),
    );
    final colors = theme.extension<BusyMarkSurfaceColors>()!;

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: BusyMarkSidebarSurface(child: SizedBox(width: 100)),
        ),
      ),
    );

    final surface = tester.widget<ColoredBox>(
      find.descendant(
        of: find.byType(BusyMarkSidebarSurface),
        matching: find.byType(ColoredBox),
      ),
    );
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(BusyMarkSidebarSurface),
        matching: find.byType(DecoratedBox),
      ),
    );
    final decoration = box.decoration as BoxDecoration;
    expect(surface.color, colors.sidebar);
    expect(decoration.color, isNull);
    expect(box.position, DecorationPosition.foreground);
    expect(
      (decoration.border! as BorderDirectional).end.color,
      colors.sidebarBorder,
    );
  });
}

Color _expectedRadioColor(
  Color accent, {
  required Brightness brightness,
  required double stateDelta,
}) {
  final hsl = HSLColor.fromColor(accent);
  final normalDelta = brightness == Brightness.light ? 0.05 : 0.0;
  return hsl
      .withLightness((hsl.lightness + normalDelta + stateDelta).clamp(0.0, 1.0))
      .toColor();
}

double _contrastRatio(Color foreground, Color background) {
  final foregroundLuminance = foreground.computeLuminance();
  final backgroundLuminance = background.computeLuminance();
  final lighter = foregroundLuminance > backgroundLuminance
      ? foregroundLuminance
      : backgroundLuminance;
  final darker = foregroundLuminance > backgroundLuminance
      ? backgroundLuminance
      : foregroundLuminance;
  return (lighter + 0.05) / (darker + 0.05);
}

void _expectSameGeometryWithSide(
  ShapeBorder? actual,
  ShapeBorder? base,
  BorderSide expectedSide,
) {
  expect(actual.runtimeType, base.runtimeType);
  expect(_shapeSide(actual), expectedSide);
  expect(
    _shapeWithSide(actual, BorderSide.none),
    _shapeWithSide(base, BorderSide.none),
  );
}

BorderSide? _shapeSide(ShapeBorder? shape) {
  return switch (shape) {
    final InputBorder input => input.borderSide,
    final OutlinedBorder outlined => outlined.side,
    _ => null,
  };
}

ShapeBorder? _shapeWithSide(ShapeBorder? shape, BorderSide side) {
  return switch (shape) {
    final InputBorder input => input.copyWith(borderSide: side),
    final OutlinedBorder outlined => outlined.copyWith(side: side),
    _ => shape,
  };
}

ShapeDecoration _nativeCardDecoration(WidgetTester tester, Finder surface) {
  final decoratedBox = tester.widget<DecoratedBox>(
    find.descendant(
      of: surface,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is ShapeDecoration &&
            ((widget.decoration as ShapeDecoration).shadows?.isNotEmpty ??
                false),
      ),
    ),
  );
  return decoratedBox.decoration as ShapeDecoration;
}

Future<_CapturedPixels> _capturePixels(
  WidgetTester tester,
  GlobalKey boundaryKey,
) async {
  final boundary =
      boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = (await tester.binding.runAsync<ui.Image>(
    () => boundary.toImage(pixelRatio: 1),
  ))!;
  try {
    final data = (await tester.binding.runAsync<ByteData?>(
      () => image.toByteData(format: ui.ImageByteFormat.rawStraightRgba),
    ))!;
    return _CapturedPixels(
      bytes: data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      width: image.width,
      boundary: boundary,
    );
  } finally {
    image.dispose();
  }
}

Color _pixelAtLocal(
  WidgetTester tester,
  _CapturedPixels pixels,
  Finder finder,
  Offset localOffset,
) {
  final box = tester.renderObject<RenderBox>(finder);
  final globalPoint = box.localToGlobal(localOffset);
  final point = pixels.boundary.globalToLocal(globalPoint);
  final x = point.dx.floor();
  final y = point.dy.floor();
  final offset = (y * pixels.width + x) * 4;
  return Color.fromARGB(
    pixels.bytes[offset + 3],
    pixels.bytes[offset],
    pixels.bytes[offset + 1],
    pixels.bytes[offset + 2],
  );
}

void _expectColorNear(Color actual, Color expected, {int tolerance = 4}) {
  expect(
    (actual.r * 255 - expected.r * 255).abs(),
    lessThanOrEqualTo(tolerance),
  );
  expect(
    (actual.g * 255 - expected.g * 255).abs(),
    lessThanOrEqualTo(tolerance),
  );
  expect(
    (actual.b * 255 - expected.b * 255).abs(),
    lessThanOrEqualTo(tolerance),
  );
  expect(
    (actual.a * 255 - expected.a * 255).abs(),
    lessThanOrEqualTo(tolerance),
  );
}

class _CapturedPixels {
  const _CapturedPixels({
    required this.bytes,
    required this.width,
    required this.boundary,
  });

  final Uint8List bytes;
  final int width;
  final RenderRepaintBoundary boundary;
}

YaruSwitchThemeData _busyMarkSwitchTheme(
  WidgetTester tester,
  Finder switchFinder,
) {
  return tester
      .widget<YaruSwitchTheme>(
        find.descendant(
          of: switchFinder,
          matching: find.byType(YaruSwitchTheme),
        ),
      )
      .data;
}
