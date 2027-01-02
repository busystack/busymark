import 'package:busystack_git_flutter/busystack_git_flutter.dart' as shared;
import '../core/debug_log.dart';
import 'busymark_toast_scope.dart';
import 'busymark_focus.dart';
export 'busymark_focus.dart';
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:yaru/yaru.dart';

import '../platform/native_menu_service.dart';
import 'linux/gtk_header_icon_service.dart';
import 'busymark_glyphs.dart';
import 'path_label.dart';
import 'localization.dart';

/// Resolve an explicit six-digit RGB color chosen in a document/export control.
/// This does not inherit the application's theme accent.
Color busyMarkRgbHexColor(String value) {
  if (!RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(value)) {
    throw ArgumentError.value(value, 'value');
  }
  return Color(int.parse(value.substring(1), radix: 16) | 0xff000000);
}

abstract final class BusyMarkSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double headerInset = 6;
  static const double sm = 8;
  static const double smPlus = 10;
  static const double md = 12;
  static const double mdPlus = 14;
  static const double lg = 16;
  static const double lgPlus = 18;
  static const double xl = 24;
  static const double xxl = 32;
  static const double tooltipHorizontal = 10;
  static const double tooltipVertical = 6;
}

abstract final class BusyMarkRadius {
  static const double sm = 4;
  static const double tooltip = kYaruButtonRadius;
  static const double md = 8;
  static const double lg = kYaruContainerRadius;
  static const double headerButton = kYaruButtonRadius;
  // Compatibility name for sidebar callers; geometry remains Yaru-owned.
  static const double nativeHeaderButton = kYaruButtonRadius;
  static const double window = kYaruWindowRadius;
  static const double pill = 999;
}

abstract final class BusyMarkSizes {
  static const double contentWidth = 760;
  static const double documentContentWidth = contentWidth;
  static const double sidebarWidth = 300;
  // The workspace header also needs room for document actions and window controls.
  static const double workspaceSidebarBreakpoint = sidebarWidth + 480;
  static const double sidebarRowHeight = 36;
  static const double sidebarComfortableRecordHeight = 54;
  static const double settingsWidth = 760;
  static const double settingsSidebarBreakpoint = sidebarWidth + 520;
  static const double toolbarHeight = kYaruTitleBarHeight;
  static const double paneHeaderHeight = 38;
  static const double documentStatusBarHeight = 28;
  static const double iconButton = kYaruTitleBarItemHeight;
  static const double compactIconButton = 24;
  static const double compactIcon = 13;
  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double tooltipMinHeight = 30;
  static const double previewMinWidth = 320;
  static const double modalMaxWidth = 860;
  static const double modalHorizontalInset = 40;
  static const double modalVerticalInset = 24;
  static const double modalMaxHeightFraction = 0.86;
  static const double dialog = 520;
  static const double dialogNarrow = 480;
  static const double dialogCompact = 460;
  static const double dialogWide = 560;

  static double compactEditorWidth(BuildContext context) {
    final size = Theme.of(context).textTheme.titleMedium!.fontSize!;
    final scale = MediaQuery.textScalerOf(context).scale(size) / size;
    return (dialogCompact * scale).clamp(dialogCompact, modalMaxWidth);
  }

  static const double popupMenuMinWidth = 180;
  static const double editorContextMenuWidth = 260;
  static const double languagePopupMinWidth = 220;
  static const double languagePopupMaxWidth = 280;
  static const double languageButtonMaxWidth = 256;
  static const double aboutLogoViewport = 136;
  static const double aboutLogoAsset = 216;
  static const double sidebarSeparatorHeight = 22;
  // The surrounding hairline insets bring tree rows to the same outer height
  // as sidebar header controls.
  static const double sidebarTreeRowHeight =
      iconButton - BusyMarkStroke.hairline * 2;
  static const double sidebarTreeDepthBase = 4;
  static const double sidebarTreeDepthIndent = 14;
  static const double sidebarTreeControl = 18;
  static const double sidebarTreeArrow = 14;
  static const double problemsListWidth = 700;
  static const double problemsListHeight = 420;
  static const double sourceGutterWidth = 50;
  static const double sourceFoldButton = 16;
  static const double sourceFoldButtonRightInset = 1;
  static const double documentHeadingTop = 18;
  static const double documentHeadingBottom = 6;
  static const double documentListMarkerWidth = 28;
  static const double documentListMarkerTopInset = 0;
  static const double documentListIndent =
      documentListMarkerWidth + BusyMarkSpacing.sm;
  static const double documentImageMinWidth = 80;
  static const double documentImageMaxWidth = documentContentWidth;
  static const double documentImageMinHeight = iconButton;
  static const double previewInlineImageMaxHeight = 180;
  static const double previewInlineImageHeight = 96;
  static const double wysiwygToolbarReserve =
      iconButton + BusyMarkSpacing.xs * 2;
  static const double wysiwygToolbarClearance =
      BusyMarkSpacing.sm + wysiwygToolbarReserve + BusyMarkSpacing.sm;
  static const double wysiwygPrefixWidth = 30;
  static const double tableDialogWidth = 360;
  static const double tablePickerHeight = 224;
  static const double tableMinWidth = 360;
  static const double markerDot = 6;
  static const double listMarkerTopInset = 7;
  static const double thematicBreakHandleWidth = 44;
  static const double controlRowWidth = 256;
  static const double sliderRowWidth = 260;
  static const double toolbarPlacementRowWidth = 430;
  static const double settingsControlBreakpoint = 560;
  static const double toolbarPlacementBreakpoint = 620;
  static const int tableMinColumns = 1;
  static const int tableMaxColumns = 12;
  static const int tableMinRows = 1;
  static const int tableMaxRows = 50;
}

abstract final class BusyMarkFormLayout {
  static const double comboInlineMaxFraction = 0.46;
}

abstract final class BusyMarkElevation {
  static const double none = 0;
  static const double surface = 2;
}

abstract final class BusyMarkStroke {
  static const double hairline = 1;
  static const double tableGrid = 0.5;
  static const double focus = kYaruFocusBorderWidth;
  static const double sourceCursor = 1.4;
  static const double thematicBreak = 1.6;
}

abstract final class BusyMarkAlpha {
  static const double groupedRowLightHoverStrength = 0.50;
  static const double tooltipBackground = 0.80;
  static const double tooltipBorder = 0.10;
  static const double textSelection = 0.32;
  static const double sourceCollapsedLine = 0.045;
  static const double sourceCursor = 0.82;
  static const double sourceSyntaxBackground = 0.10;
  static const double syntaxCommentDark = 0.82;
  static const double syntaxCommentLight = 0.76;
  static const double previewHighlight = 0.24;
  static const double thematicBreak = 0.34;
  static const double thematicBreakHandle = 0.24;
  static const double thematicBreakSelected = 0.72;
}

/// Native libadwaita/Yaru shadow layers shared by grouped card surfaces.
abstract final class BusyMarkShadow {
  static List<BoxShadow> nativeCardShadows(Color semanticShadow) {
    Color layer(double opacity) {
      return semanticShadow.withValues(alpha: semanticShadow.a * opacity);
    }

    // ShapeDecoration paints later shadows over earlier ones. Keep the
    // perimeter last so the compact native edge remains above the broad layer.
    return [
      BoxShadow(
        color: layer(0.03),
        blurRadius: 6,
        spreadRadius: 2,
        offset: const Offset(0, 2),
      ),
      BoxShadow(
        color: layer(0.07),
        blurRadius: 3,
        spreadRadius: 1,
        offset: const Offset(0, 1),
      ),
      BoxShadow(color: layer(0.03), spreadRadius: 1),
    ];
  }

  static List<BoxShadow> nativeCardShadowsFor(BuildContext context) {
    final theme = Theme.of(context);
    return nativeCardShadows(
      CardTheme.of(context).shadowColor ?? theme.colorScheme.shadow,
    );
  }
}

abstract final class BusyMarkTypography {
  static const String fontFamily = 'Ubuntu';
  static const String monoFontFamily = 'Ubuntu Mono';
  static const List<String> fontFamilyFallback = [
    'Noto Sans Arabic',
    'Noto Sans',
    'DejaVu Sans',
  ];
  static const List<String> monoFontFamilyFallback = [
    'Noto Sans Arabic',
    'Noto Sans Mono',
    'DejaVu Sans Mono',
    'DejaVu Sans',
  ];
  static const double codeLineHeight = 1.45;
  static const double sourceEditorLineHeight = 1.6;
  static const double bodyLineHeight = 1.5;
  static const double defaultFontSize = 14;
  static const double tooltipFontSize = defaultFontSize;
  static const double sourceCursorHeightScale = 1.34;
  static const double sourceLineNumberScale = 0.92;
  static const double hiddenLayoutFontSize = 0.01;
  static const double hiddenLayoutHeight = 0.01;

  static double markdownHeadingScale(int level) {
    return switch (level) {
      1 => 1.55,
      2 => 1.36,
      3 => 1.22,
      4 => 1.10,
      5 => 1.08,
      _ => 1.06,
    };
  }

  static double markdownHeadingLineHeight(int level) {
    return switch (level) {
      1 => 1.20,
      2 => 1.23,
      3 => 1.28,
      4 => 1.37,
      5 => 1.39,
      _ => 1.42,
    };
  }
}

/// Keeps a known left-to-right value stable inside surrounding RTL text.
String busyMarkLtrIsolate(Object value) => '\u2066$value\u2069';

/// Isolates a machine value only when the surrounding interface is RTL.
String busyMarkLtrIsolateFor(BuildContext context, Object value) {
  return Directionality.maybeOf(context) == TextDirection.rtl
      ? busyMarkLtrIsolate(value)
      : value.toString();
}

/// Lets the first strong character choose direction without affecting neighbors.
String busyMarkBidiIsolate(Object value) => '\u2068$value\u2069';

/// Applies first-strong isolation only inside an RTL interface.
String busyMarkBidiIsolateFor(BuildContext context, Object value) {
  return Directionality.maybeOf(context) == TextDirection.rtl
      ? busyMarkBidiIsolate(value)
      : value.toString();
}

abstract final class BusyMarkMotion {
  static const Duration fast = Duration(milliseconds: 100);
  static const Duration sidebar = Duration(milliseconds: 200);
  static const Duration search = Duration(milliseconds: 160);
  static const Duration crossfade = Duration(milliseconds: 140);
  static const Curve presentationCurve = Curves.easeOutCubic;
  static const Duration dialogInsets = Duration(milliseconds: 160);
  static const Duration bannerReveal = Duration(milliseconds: 250);
  static const Duration sidebarExpand = Duration(milliseconds: 120);
  static const Duration scroll = Duration(milliseconds: 180);
  static const Duration previewSearchDelay = Duration(milliseconds: 80);
  static const Duration tooltipWait = Duration(milliseconds: 450);
  static const Curve dialogInsetsCurve = Curves.easeOutCubic;
  static const Curve bannerRevealCurve = Curves.easeOutCubic;
}

abstract final class BusyMarkInsets {
  static const input = EdgeInsets.symmetric(
    horizontal: BusyMarkSpacing.md,
    vertical: BusyMarkSpacing.smPlus,
  );
  static const listTile = EdgeInsets.symmetric(horizontal: BusyMarkSpacing.md);
  static const settingsPage = EdgeInsets.fromLTRB(
    BusyMarkSpacing.xl,
    BusyMarkSpacing.mdPlus,
    BusyMarkSpacing.xl,
    BusyMarkSpacing.xxl,
  );
  static const welcomePage = EdgeInsets.fromLTRB(
    BusyMarkSpacing.xl,
    BusyMarkSpacing.lgPlus,
    BusyMarkSpacing.xl,
    BusyMarkSpacing.xxl,
  );
  static const sidebarTabs = EdgeInsets.fromLTRB(
    BusyMarkSpacing.smPlus,
    0,
    BusyMarkSpacing.smPlus,
    BusyMarkSpacing.sm,
  );
  static const sidebarHeader = EdgeInsetsDirectional.fromSTEB(
    BusyMarkSpacing.md,
    BusyMarkSpacing.mdPlus,
    BusyMarkSpacing.md,
    BusyMarkSpacing.sm - BusyMarkSpacing.xxs,
  );
  static const sidebarViewHeader = EdgeInsetsDirectional.fromSTEB(
    BusyMarkSpacing.md,
    BusyMarkSpacing.sm,
    BusyMarkSpacing.md,
    BusyMarkSpacing.sm,
  );
  static const sidebarList = EdgeInsets.fromLTRB(
    BusyMarkSpacing.sm,
    BusyMarkSpacing.xxs,
    BusyMarkSpacing.sm,
    BusyMarkSpacing.smPlus,
  );
  static const documentCodeBlock = EdgeInsets.symmetric(
    vertical: BusyMarkSpacing.sm,
  );
  static const documentCodeContent = EdgeInsets.all(BusyMarkSpacing.mdPlus);
  static const documentCalloutBlock = EdgeInsets.symmetric(
    vertical: BusyMarkSpacing.sm,
  );
  static const documentCalloutContent = EdgeInsets.all(BusyMarkSpacing.md);
  static const documentTableCell = EdgeInsets.all(BusyMarkSpacing.smPlus);
  static const sectionLabel = EdgeInsets.fromLTRB(
    BusyMarkSpacing.md,
    BusyMarkSpacing.mdPlus,
    BusyMarkSpacing.md,
    6,
  );
  static const documentHeadingBlock = EdgeInsets.only(
    top: BusyMarkSizes.documentHeadingTop,
    bottom: BusyMarkSizes.documentHeadingBottom,
  );
  static const documentParagraphBlock = EdgeInsets.symmetric(
    vertical: BusyMarkSizes.documentHeadingBottom,
  );
  static const documentImageBlock = EdgeInsets.symmetric(
    vertical: BusyMarkSpacing.smPlus,
  );
  static const documentThematicBreakBlock = EdgeInsets.symmetric(
    vertical: BusyMarkSpacing.mdPlus,
  );
  static const wysiwygContainerBlock = documentCalloutBlock;
  static const wysiwygTableBlock = EdgeInsets.symmetric(
    vertical: BusyMarkSpacing.md,
  );
  static const wysiwygDefaultBlock = EdgeInsets.symmetric(
    vertical: BusyMarkSpacing.xs,
  );
  static const wysiwygContainerContent = documentCalloutContent;
  static const sourceEditor = EdgeInsets.fromLTRB(
    BusyMarkSourceEditorMetrics.paddingLeft,
    BusyMarkSourceEditorMetrics.paddingTop,
    BusyMarkSourceEditorMetrics.paddingRight,
    BusyMarkSourceEditorMetrics.paddingBottom,
  );
  static const searchResultRow = EdgeInsets.symmetric(
    horizontal: BusyMarkSpacing.lg,
    vertical: BusyMarkSpacing.sm,
  );
}

abstract final class BusyMarkSourceEditorMetrics {
  static const double paddingTop = BusyMarkSpacing.lg;
  static const double paddingBottom = BusyMarkSpacing.lg;
  static const double paddingLeft = BusyMarkSpacing.md;
  static const double paddingRight = BusyMarkSpacing.lg;
}

abstract final class BusyMarkLinuxPalette {
  static Color fromArgb(int value) => Color(value);

  static const transparent = Color(0x00000000);
  static const white = Color(0xFFFFFFFF);
  static const blueAccent = Color(0xFF3584E4);
  static const ubuntuBlueAccent = Color(0xFF0073E5);
  static const ubuntuTealAccent = Color(0xFF2190A4);
  static const ubuntuGreenAccent = Color(0xFF3A944A);
  static const ubuntuYellowAccent = Color(0xFFC88800);
  static const ubuntuOrangeAccent = Color(0xFFED5B00);
  static const ubuntuRedAccent = Color(0xFFDA3450);
  static const ubuntuPinkAccent = Color(0xFFD56199);
  static const ubuntuPurpleAccent = Color(0xFF7764D8);
  static const ubuntuSlateAccent = Color(0xFF6F8396);
  static const ubuntuBrownAccent = Color(0xFF986A44);
  static const ubuntuMagentaAccent = Color(0xFFB34CB3);
  static const ubuntuOliveAccent = Color(0xFF4B8501);
  static const ubuntuPrussianGreenAccent = Color(0xFF308280);
  static const ubuntuSageAccent = Color(0xFF657B69);
  static const ubuntuWartyBrownAccent = Color(0xFFB39169);
  static const destructiveForegroundLight = Color(0xFFC30000);
  static const destructiveForegroundDark = Color(0xFFFF938C);
  static const red = Color(0xFFC01C28);
  static const yellow = Color(0xFFE5A50A);
  static const green = Color(0xFF2EC27E);
  static const light2 = Color(0xFFF6F5F4);
  static const light4 = Color(0xFFC0BFBC);
  static const dark4 = Color(0xFF242424);
  static const black = Color(0xFF000000);
}

/// Cross-toolkit tooltip visuals.
///
/// Flutter and the native GTK header bar render their own tooltip widgets.
/// Keeping the palette and shape here lets each toolkit retain its native
/// layout, positioning, focus, and motion while presenting the same surface.
abstract final class BusyMarkTooltipStyle {
  static Widget wrap(
    BuildContext context, {
    required String message,
    required Widget child,
  }) => _BusyMarkNativeTooltip(message: message, child: child);

  static final Color background = BusyMarkLinuxPalette.black.withValues(
    alpha: BusyMarkAlpha.tooltipBackground,
  );
  static const Color foreground = BusyMarkLinuxPalette.white;
  static final Color border = BusyMarkLinuxPalette.white.withValues(
    alpha: BusyMarkAlpha.tooltipBorder,
  );
  static const EdgeInsets padding = EdgeInsets.symmetric(
    horizontal: BusyMarkSpacing.tooltipHorizontal,
    vertical: BusyMarkSpacing.tooltipVertical,
  );
  static const BorderRadius borderRadius = BorderRadius.all(
    Radius.circular(BusyMarkRadius.tooltip),
  );
  static const BoxConstraints constraints = BoxConstraints(
    minHeight: BusyMarkSizes.tooltipMinHeight,
  );
}

/// BusyMark-owned desktop tooltip presentation without a stock Material
/// tooltip in the first-party rendering chain.
///
/// The overlay uses the existing BusyMark tooltip tokens and exposes the same
/// information through semantics. Official Flutter overlay/compositing APIs
/// own placement and lifecycle; no alternate menu or window is introduced.
class _BusyMarkNativeTooltip extends StatelessWidget {
  const _BusyMarkNativeTooltip({required this.message, required this.child});

  final String message;
  final Widget child;

  @override
  Widget build(BuildContext context) => RawTooltip(
    semanticsTooltip: message,
    hoverDelay: const Duration(milliseconds: 500),
    dismissDelay: Duration.zero,
    animationStyle: AnimationStyle.noAnimation,
    ignorePointer: true,
    positionDelegate: (position) => positionDependentBox(
      size: position.overlaySize,
      childSize: position.tooltipSize,
      target: position.target,
      verticalOffset: position.targetSize.height / 2 + BusyMarkSpacing.xs,
      preferBelow: true,
    ),
    tooltipBuilder: (context, animation) => ConstrainedBox(
      // Keep long explanations readable without changing short tooltips' natural
      // width. RawTooltip positions the measured surface inside the overlay.
      constraints: const BoxConstraints(maxWidth: 360),
      child: ConstrainedBox(
        constraints: BusyMarkTooltipStyle.constraints,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: BusyMarkTooltipStyle.background,
            borderRadius: BusyMarkTooltipStyle.borderRadius,
            border: Border.all(color: BusyMarkTooltipStyle.border),
          ),
          child: Padding(
            padding: BusyMarkTooltipStyle.padding,
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: BusyMarkTooltipStyle.foreground,
              ),
            ),
          ),
        ),
      ),
    ),
    child: child,
  );
}

/// Filled destructive actions use Yaru's dark red button treatment.
///
/// The dark theme's generic error role is intentionally a light tint with
/// black content, which is appropriate for error text but not for destructive
/// push buttons.
abstract final class BusyMarkDestructiveButtonStyle {
  static Color background(ThemeData theme) =>
      theme.brightness == Brightness.dark
      ? BusyMarkLinuxPalette.red
      : theme.colorScheme.error;

  static Color foreground(ThemeData theme) =>
      theme.brightness == Brightness.dark
      ? BusyMarkLinuxPalette.white
      : theme.colorScheme.onError;
}

@immutable
class BusyMarkSyntaxColors extends ThemeExtension<BusyMarkSyntaxColors> {
  const BusyMarkSyntaxColors({
    required this.heading,
    required this.keyword,
    required this.tag,
    required this.attribute,
    required this.string,
    required this.literal,
    required this.link,
    required this.comment,
    required this.punctuation,
  });

  factory BusyMarkSyntaxColors.fromSurfaceColors(
    Brightness brightness,
    BusyMarkSurfaceColors colors,
  ) {
    final dark = brightness == Brightness.dark;
    return BusyMarkSyntaxColors(
      heading: dark ? _darkHeading : _lightHeading,
      keyword: dark ? _darkKeyword : _lightKeyword,
      tag: dark ? _darkTag : _lightTag,
      attribute: dark ? _darkAttribute : _lightAttribute,
      string: dark ? _darkString : _lightString,
      literal: dark ? _darkLiteral : _lightLiteral,
      link: dark ? _darkLink : _lightLink,
      comment: colors.mutedForeground.withValues(
        alpha: dark
            ? BusyMarkAlpha.syntaxCommentDark
            : BusyMarkAlpha.syntaxCommentLight,
      ),
      punctuation: colors.mutedForeground,
    );
  }

  static BusyMarkSyntaxColors of(BuildContext context) {
    return Theme.of(context).extension<BusyMarkSyntaxColors>() ??
        BusyMarkSyntaxColors.fromSurfaceColors(
          Theme.of(context).brightness,
          BusyMarkSurfaceColors.of(context),
        );
  }

  static const _darkHeading = Color(0xFF99C1F1);
  static const _lightHeading = Color(0xFF1A5FB4);
  static const _darkKeyword = Color(0xFFFFBE6F);
  static const _lightKeyword = Color(0xFF9C6B00);
  static const _darkTag = Color(0xFF8FF0A4);
  static const _lightTag = Color(0xFF2A7B43);
  static const _darkAttribute = Color(0xFFF9F06B);
  static const _lightAttribute = Color(0xFF865E00);
  static const _darkString = Color(0xFFF66151);
  static const _lightString = Color(0xFFC01C28);
  static const _darkLiteral = Color(0xFFDC8ADD);
  static const _lightLiteral = Color(0xFF813D9C);
  static const _darkLink = Color(0xFF62A0EA);
  static const _lightLink = Color(0xFF1C71D8);

  final Color heading;
  final Color keyword;
  final Color tag;
  final Color attribute;
  final Color string;
  final Color literal;
  final Color link;
  final Color comment;
  final Color punctuation;

  @override
  BusyMarkSyntaxColors copyWith({
    Color? heading,
    Color? keyword,
    Color? tag,
    Color? attribute,
    Color? string,
    Color? literal,
    Color? link,
    Color? comment,
    Color? punctuation,
  }) {
    return BusyMarkSyntaxColors(
      heading: heading ?? this.heading,
      keyword: keyword ?? this.keyword,
      tag: tag ?? this.tag,
      attribute: attribute ?? this.attribute,
      string: string ?? this.string,
      literal: literal ?? this.literal,
      link: link ?? this.link,
      comment: comment ?? this.comment,
      punctuation: punctuation ?? this.punctuation,
    );
  }

  @override
  BusyMarkSyntaxColors lerp(covariant BusyMarkSyntaxColors? other, double t) {
    if (other == null) {
      return this;
    }
    return BusyMarkSyntaxColors(
      heading: Color.lerp(heading, other.heading, t)!,
      keyword: Color.lerp(keyword, other.keyword, t)!,
      tag: Color.lerp(tag, other.tag, t)!,
      attribute: Color.lerp(attribute, other.attribute, t)!,
      string: Color.lerp(string, other.string, t)!,
      literal: Color.lerp(literal, other.literal, t)!,
      link: Color.lerp(link, other.link, t)!,
      comment: Color.lerp(comment, other.comment, t)!,
      punctuation: Color.lerp(punctuation, other.punctuation, t)!,
    );
  }
}

Color busyMarkDestructiveForeground(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark
      ? BusyMarkLinuxPalette.destructiveForegroundDark
      : BusyMarkLinuxPalette.destructiveForegroundLight;
}

BusyMarkSurfaceColors _busyMarkSemanticSurfaceColors(Brightness brightness) {
  final window = switch (brightness) {
    Brightness.light => const Color(0xFFFAFAFA),
    Brightness.dark => const Color(0xFF2C2C2C),
  };
  final view = switch (brightness) {
    Brightness.light => const Color(0xFFFFFFFF),
    Brightness.dark => const Color(0xFF272727),
  };
  final floatingSurface = switch (brightness) {
    // Installed Yaru/libadwaita owns this neutral role independently from the
    // window and content-view elevation ladder.
    Brightness.light => const Color(0xFFFAFAFA),
    Brightness.dark => const Color(0xFF3E3E3E),
  };
  final foreground = switch (brightness) {
    Brightness.light => const Color(0xFF3D3D3D),
    Brightness.dark => const Color(0xFFF7F7F7),
  };
  // These colors are used by non-disabled 10–14 px labels. Keep them opaque so
  // their contrast is stable across every neutral surface instead of stacking
  // a dim-label alpha on whichever view happens to be underneath.
  final mutedForeground = switch (brightness) {
    Brightness.light => const Color(0xFF666666),
    Brightness.dark => const Color(0xFFB5B5B5),
  };
  final card = switch (brightness) {
    Brightness.light => const Color(0xFFFFFFFF),
    Brightness.dark => const Color(0xFF3D3D3D),
  };
  final groupedSurface = switch (brightness) {
    Brightness.light => const Color(0xFFFFFFFF),
    Brightness.dark => const Color.fromRGBO(255, 255, 255, 0.08),
  };
  // Yaru renders the split-view boundary as a recessed divider in both
  // brightness modes. A foreground tint in dark mode produces a light seam.
  final sidebarBorder = switch (brightness) {
    Brightness.light => const Color.fromRGBO(24, 24, 24, 0.08),
    Brightness.dark => const Color.fromRGBO(16, 16, 16, 0.35),
  };

  Color tintedSurface(Color tint) {
    final alpha = brightness == Brightness.dark ? 0.16 : 0.08;
    return Color.alphaBlend(tint.withValues(alpha: alpha), card);
  }

  return switch (brightness) {
    Brightness.light => BusyMarkSurfaceColors(
      // Modern Yaru/libadwaita semantic roles. Flutter's Yaru theme exposes
      // geometry and interaction behavior, but not every contemporary
      // surface role, so these neutral fallbacks live in one resolver.
      window: window,
      view: view,
      sidebar: const Color(0xFFEBEBEB),
      secondarySidebar: const Color(0xFFF0F0F0),
      headerbar: const Color(0xFFFAFAFA),
      headerbarFlat: const Color(0xFFFFFFFF),
      panel: const Color(0xFFF0F0F0),
      card: card,
      groupedSurface: groupedSurface,
      dialog: floatingSurface,
      popover: floatingSurface,
      control: const Color.fromRGBO(0, 0, 0, 0.10),
      controlHover: const Color.fromRGBO(0, 0, 0, 0.14),
      controlActive: const Color.fromRGBO(0, 0, 0, 0.18),
      foreground: foreground,
      mutedForeground: mutedForeground,
      disabledForeground: foreground.withValues(alpha: 0.38),
      disabledControl: const Color.fromRGBO(0, 0, 0, 0.04),
      border: const Color.fromRGBO(0, 0, 0, 0.18),
      subtleBorder: const Color.fromRGBO(0, 0, 0, 0.10),
      divider: const Color.fromRGBO(0, 0, 0, 0.10),
      cardShade: const Color.fromRGBO(24, 24, 24, 0.08),
      // Dialogs use libadwaita's restrained inside highlight. This is
      // intentionally distinct from the darker popover perimeter.
      dialogOutline: const Color.fromRGBO(255, 255, 255, 0.07),
      floatingBorder: const Color.fromRGBO(0, 0, 0, 0.14),
      sidebarBorder: sidebarBorder,
      shade: const Color.fromRGBO(0, 0, 0, 0.07),
      muted: mutedForeground,
      admonitionNote: tintedSurface(BusyMarkLinuxPalette.ubuntuBlueAccent),
      admonitionTip: tintedSurface(BusyMarkLinuxPalette.ubuntuGreenAccent),
      admonitionWarning: tintedSurface(BusyMarkLinuxPalette.ubuntuYellowAccent),
    ),
    Brightness.dark => BusyMarkSurfaceColors(
      window: window,
      view: view,
      sidebar: const Color(0xFF393939),
      secondarySidebar: const Color(0xFF323232),
      headerbar: const Color(0xFF393939),
      headerbarFlat: const Color(0xFF272727),
      panel: const Color(0xFF323232),
      card: card,
      groupedSurface: groupedSurface,
      dialog: floatingSurface,
      popover: floatingSurface,
      control: const Color.fromRGBO(255, 255, 255, 0.10),
      controlHover: const Color.fromRGBO(255, 255, 255, 0.14),
      controlActive: const Color.fromRGBO(255, 255, 255, 0.18),
      foreground: foreground,
      mutedForeground: mutedForeground,
      disabledForeground: foreground.withValues(alpha: 0.38),
      disabledControl: const Color.fromRGBO(255, 255, 255, 0.06),
      border: const Color.fromRGBO(0, 0, 0, 0.75),
      subtleBorder: const Color.fromRGBO(255, 255, 255, 0.10),
      divider: const Color.fromRGBO(255, 255, 255, 0.10),
      cardShade: const Color.fromRGBO(0, 0, 0, 0.36),
      dialogOutline: const Color.fromRGBO(255, 255, 255, 0.07),
      floatingBorder: const Color.fromRGBO(0, 0, 0, 0.14),
      sidebarBorder: sidebarBorder,
      shade: const Color.fromRGBO(0, 0, 0, 0.25),
      muted: mutedForeground,
      admonitionNote: tintedSurface(BusyMarkLinuxPalette.ubuntuBlueAccent),
      admonitionTip: tintedSurface(BusyMarkLinuxPalette.ubuntuGreenAccent),
      admonitionWarning: tintedSurface(BusyMarkLinuxPalette.ubuntuYellowAccent),
    ),
  };
}

@immutable
class BusyMarkSurfaceColors extends ThemeExtension<BusyMarkSurfaceColors> {
  const BusyMarkSurfaceColors({
    required this.window,
    required this.view,
    required this.sidebar,
    required this.secondarySidebar,
    required this.headerbar,
    required this.headerbarFlat,
    required this.panel,
    required this.card,
    required this.groupedSurface,
    required this.dialog,
    required this.popover,
    required this.control,
    required this.controlHover,
    required this.controlActive,
    required this.foreground,
    required this.mutedForeground,
    required this.disabledForeground,
    required this.disabledControl,
    required this.border,
    required this.subtleBorder,
    required this.divider,
    required this.cardShade,
    required this.dialogOutline,
    required this.floatingBorder,
    required this.sidebarBorder,
    required this.shade,
    required this.muted,
    required this.admonitionNote,
    required this.admonitionTip,
    required this.admonitionWarning,
  });

  factory BusyMarkSurfaceColors.fromTheme(ThemeData theme) {
    return _busyMarkSemanticSurfaceColors(theme.brightness);
  }

  static BusyMarkSurfaceColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<BusyMarkSurfaceColors>() ??
        BusyMarkSurfaceColors.fromTheme(theme);
  }

  final Color window;
  final Color view;
  final Color sidebar;
  final Color secondarySidebar;
  final Color headerbar;
  final Color headerbarFlat;
  final Color panel;
  final Color card;
  final Color groupedSurface;
  final Color dialog;
  final Color popover;
  final Color control;
  final Color controlHover;
  final Color controlActive;
  final Color foreground;
  final Color mutedForeground;
  final Color disabledForeground;
  final Color disabledControl;
  final Color border;
  final Color subtleBorder;
  final Color divider;
  final Color cardShade;
  final Color dialogOutline;
  final Color floatingBorder;
  final Color sidebarBorder;
  final Color shade;
  final Color muted;
  final Color admonitionNote;
  final Color admonitionTip;
  final Color admonitionWarning;

  @override
  BusyMarkSurfaceColors copyWith({
    Color? window,
    Color? view,
    Color? sidebar,
    Color? secondarySidebar,
    Color? headerbar,
    Color? headerbarFlat,
    Color? panel,
    Color? card,
    Color? groupedSurface,
    Color? dialog,
    Color? popover,
    Color? control,
    Color? controlHover,
    Color? controlActive,
    Color? foreground,
    Color? mutedForeground,
    Color? disabledForeground,
    Color? disabledControl,
    Color? border,
    Color? subtleBorder,
    Color? divider,
    Color? cardShade,
    Color? dialogOutline,
    Color? floatingBorder,
    Color? sidebarBorder,
    Color? shade,
    Color? muted,
    Color? admonitionNote,
    Color? admonitionTip,
    Color? admonitionWarning,
  }) {
    return BusyMarkSurfaceColors(
      window: window ?? this.window,
      view: view ?? this.view,
      sidebar: sidebar ?? this.sidebar,
      secondarySidebar: secondarySidebar ?? this.secondarySidebar,
      headerbar: headerbar ?? this.headerbar,
      headerbarFlat: headerbarFlat ?? this.headerbarFlat,
      panel: panel ?? this.panel,
      card: card ?? this.card,
      groupedSurface: groupedSurface ?? this.groupedSurface,
      dialog: dialog ?? this.dialog,
      popover: popover ?? this.popover,
      control: control ?? this.control,
      controlHover: controlHover ?? this.controlHover,
      controlActive: controlActive ?? this.controlActive,
      foreground: foreground ?? this.foreground,
      mutedForeground: mutedForeground ?? this.mutedForeground,
      disabledForeground: disabledForeground ?? this.disabledForeground,
      disabledControl: disabledControl ?? this.disabledControl,
      border: border ?? this.border,
      subtleBorder: subtleBorder ?? this.subtleBorder,
      divider: divider ?? this.divider,
      cardShade: cardShade ?? this.cardShade,
      dialogOutline: dialogOutline ?? this.dialogOutline,
      floatingBorder: floatingBorder ?? this.floatingBorder,
      sidebarBorder: sidebarBorder ?? this.sidebarBorder,
      shade: shade ?? this.shade,
      muted: muted ?? this.muted,
      admonitionNote: admonitionNote ?? this.admonitionNote,
      admonitionTip: admonitionTip ?? this.admonitionTip,
      admonitionWarning: admonitionWarning ?? this.admonitionWarning,
    );
  }

  @override
  BusyMarkSurfaceColors lerp(covariant BusyMarkSurfaceColors? other, double t) {
    if (other == null) {
      return this;
    }
    return BusyMarkSurfaceColors(
      window: Color.lerp(window, other.window, t)!,
      view: Color.lerp(view, other.view, t)!,
      sidebar: Color.lerp(sidebar, other.sidebar, t)!,
      secondarySidebar: Color.lerp(
        secondarySidebar,
        other.secondarySidebar,
        t,
      )!,
      headerbar: Color.lerp(headerbar, other.headerbar, t)!,
      headerbarFlat: Color.lerp(headerbarFlat, other.headerbarFlat, t)!,
      panel: Color.lerp(panel, other.panel, t)!,
      card: Color.lerp(card, other.card, t)!,
      groupedSurface: Color.lerp(groupedSurface, other.groupedSurface, t)!,
      dialog: Color.lerp(dialog, other.dialog, t)!,
      popover: Color.lerp(popover, other.popover, t)!,
      control: Color.lerp(control, other.control, t)!,
      controlHover: Color.lerp(controlHover, other.controlHover, t)!,
      controlActive: Color.lerp(controlActive, other.controlActive, t)!,
      foreground: Color.lerp(foreground, other.foreground, t)!,
      mutedForeground: Color.lerp(mutedForeground, other.mutedForeground, t)!,
      disabledForeground: Color.lerp(
        disabledForeground,
        other.disabledForeground,
        t,
      )!,
      disabledControl: Color.lerp(disabledControl, other.disabledControl, t)!,
      border: Color.lerp(border, other.border, t)!,
      subtleBorder: Color.lerp(subtleBorder, other.subtleBorder, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      cardShade: Color.lerp(cardShade, other.cardShade, t)!,
      dialogOutline: Color.lerp(dialogOutline, other.dialogOutline, t)!,
      floatingBorder: Color.lerp(floatingBorder, other.floatingBorder, t)!,
      sidebarBorder: Color.lerp(sidebarBorder, other.sidebarBorder, t)!,
      shade: Color.lerp(shade, other.shade, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      admonitionNote: Color.lerp(admonitionNote, other.admonitionNote, t)!,
      admonitionTip: Color.lerp(admonitionTip, other.admonitionTip, t)!,
      admonitionWarning: Color.lerp(
        admonitionWarning,
        other.admonitionWarning,
        t,
      )!,
    );
  }
}

ButtonStyle busyMarkHeaderIconButtonStyle({
  Color? foregroundColor,
  Color? disabledForegroundColor,
  WidgetStateProperty<Color?>? backgroundColor,
  WidgetStateProperty<Color?>? overlayColor,
  double borderRadius = BusyMarkRadius.headerButton,
}) {
  return ButtonStyle(
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    foregroundColor: foregroundColor == null
        ? null
        : WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled) &&
                disabledForegroundColor != null) {
              return disabledForegroundColor;
            }
            return foregroundColor;
          }),
    backgroundColor: backgroundColor,
    overlayColor: overlayColor,
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
    ),
  );
}

WidgetStateProperty<Color?> busyMarkHeaderButtonBackground(
  BuildContext context,
) {
  return Theme.of(context).filledButtonTheme.style?.backgroundColor ??
      WidgetStatePropertyAll(BusyMarkSurfaceColors.of(context).control);
}

/// Resolves a contained control state against its semantic host surface.
///
/// Yaru control fills are translucent state layers, which is appropriate when
/// a parent control surface owns the background. Free-floating controls, such
/// as the editing toolbar over a document, have no such parent and must resolve
/// that layer once so document content cannot show through the button.
WidgetStateProperty<Color?> busyMarkContainedControlBackground(
  BuildContext context, {
  required Color surface,
}) {
  final background = busyMarkHeaderButtonBackground(context);
  return WidgetStateProperty.resolveWith((states) {
    final stateColor = background.resolve(states);
    return stateColor == null ? null : Color.alphaBlend(stateColor, surface);
  });
}

WidgetStateProperty<Color?> busyMarkTransparentHeaderButtonBackground(
  BuildContext _,
) {
  return const WidgetStatePropertyAll(BusyMarkLinuxPalette.transparent);
}

Color busyMarkSelectedBackground(BuildContext context) {
  return BusyMarkSurfaceColors.of(context).controlActive;
}

Color busyMarkRowHoverColor(BuildContext context) {
  final theme = Theme.of(context);
  final hover = theme.hoverColor;
  if (theme.platform == TargetPlatform.linux ||
      theme.colorScheme.isHighContrast ||
      theme.colorScheme.brightness == Brightness.dark) {
    return hover;
  }
  return hover.withValues(
    alpha: hover.a * BusyMarkAlpha.groupedRowLightHoverStrength,
  );
}

TextStyle? busyMarkSectionHeaderStyle(BuildContext context) {
  final theme = Theme.of(context);
  return theme.textTheme.bodyMedium?.copyWith(
    color: BusyMarkSurfaceColors.of(context).foreground,
    fontWeight: FontWeight.w700,
  );
}

Widget _busyMarkGroupedRowSubtitle(
  BuildContext context,
  Widget child, {
  bool enabled = true,
}) {
  final colors = BusyMarkSurfaceColors.of(context);
  return DefaultTextStyle.merge(
    style: TextStyle(
      color: enabled ? colors.mutedForeground : colors.disabledForeground,
    ),
    child: child,
  );
}

class BusyMarkHeaderControlStyleScope extends InheritedWidget {
  const BusyMarkHeaderControlStyleScope({
    super.key,
    required this.foregroundColor,
    required this.disabledForegroundColor,
    required this.backgroundColor,
    required this.overlayColor,
    required super.child,
  });

  final Color foregroundColor;
  final Color disabledForegroundColor;
  final WidgetStateProperty<Color?> backgroundColor;
  final WidgetStateProperty<Color?> overlayColor;

  static BusyMarkHeaderControlStyleScope? maybeOf(
    BuildContext context,
  ) => context
      .dependOnInheritedWidgetOfExactType<BusyMarkHeaderControlStyleScope>();

  @override
  bool updateShouldNotify(BusyMarkHeaderControlStyleScope oldWidget) =>
      foregroundColor != oldWidget.foregroundColor ||
      disabledForegroundColor != oldWidget.disabledForegroundColor ||
      backgroundColor != oldWidget.backgroundColor ||
      overlayColor != oldWidget.overlayColor;
}

class BusyMarkHeaderIconButton extends StatelessWidget {
  const BusyMarkHeaderIconButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.nativeIcon,
    this.focusNode,
    this.selected = false,
    this.accented = false,
    this.transparent = true,
    this.elevated = false,
    this.shortcut,
    this.foregroundColor,
    this.disabledForegroundColor,
    this.backgroundColor,
    this.overlayColor,
    this.applyHeaderStateColors = false,
    this.borderRadius = BusyMarkRadius.headerButton,
    this.focusBorderRadius = BusyMarkRadius.headerButton,
  });

  final FocusNode? focusNode;
  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  final BusyMarkLinuxHeaderIcon? nativeIcon;
  final bool selected;
  final bool accented;
  final bool transparent;

  /// Uses the theme's physical button elevation without drawing a custom
  /// shadow surface around the control.
  final bool elevated;
  final String? shortcut;
  final Color? foregroundColor;
  final Color? disabledForegroundColor;
  final WidgetStateProperty<Color?>? backgroundColor;
  final WidgetStateProperty<Color?>? overlayColor;
  final bool applyHeaderStateColors;
  final double borderRadius;
  final double focusBorderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final colors = BusyMarkSurfaceColors.of(context);
    final inheritedStyle = accented
        ? null
        : BusyMarkHeaderControlStyleScope.maybeOf(context);
    final semanticStyle = busyMarkHeaderIconButtonStyle(
      foregroundColor:
          foregroundColor ??
          (accented ? colorScheme.onPrimary : inheritedStyle?.foregroundColor),
      disabledForegroundColor:
          disabledForegroundColor ??
          inheritedStyle?.disabledForegroundColor ??
          colors.disabledForeground,
      backgroundColor:
          backgroundColor ??
          (accented
              ? WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.disabled)) {
                    return colors.disabledControl;
                  }
                  return colorScheme.primary;
                })
              : inheritedStyle?.backgroundColor ??
                    (elevated || !transparent
                        ? busyMarkHeaderButtonBackground(context)
                        : null)),
      overlayColor: overlayColor ?? inheritedStyle?.overlayColor,
      borderRadius: borderRadius,
    );
    final style = elevated
        ? semanticStyle.copyWith(
            elevation: WidgetStatePropertyAll(
              theme.cardTheme.elevation ?? BusyMarkElevation.surface,
            ),
            shadowColor: WidgetStatePropertyAll(colorScheme.shadow),
            surfaceTintColor: const WidgetStatePropertyAll(
              BusyMarkLinuxPalette.transparent,
            ),
          )
        : semanticStyle;
    final states = <WidgetState>{
      if (selected) WidgetState.selected,
      if (onPressed == null) WidgetState.disabled,
    };
    final shape =
        style.shape?.resolve(states) ??
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        );
    final foreground =
        style.foregroundColor?.resolve(states) ?? colors.foreground;
    final label = shortcut == null ? tooltip : '$tooltip ($shortcut)';
    final artwork = BusyMarkGtkHeaderIcon(
      icon,
      nativeIcon: nativeIcon,
      color: foreground,
    );
    final button = applyHeaderStateColors
        ? _BusyMarkStateIconButton(
            focusNode: focusNode,
            isSelected: selected,
            tooltip: label,
            icon: artwork,
            style: style,
            onPressed: onPressed,
          )
        : YaruIconButton(
            focusNode: focusNode,
            isSelected: selected,
            tooltip: label,
            icon: artwork,
            iconSize: BusyMarkSizes.iconButton,
            padding: EdgeInsets.zero,
            style: style,
            hasFocusBorder: false,
            onPressed: onPressed,
          );
    final painted = PhysicalShape(
      clipper: ShapeBorderClipper(shape: shape),
      color:
          style.backgroundColor?.resolve(states) ??
          BusyMarkLinuxPalette.transparent,
      elevation: style.elevation?.resolve(states) ?? 0,
      shadowColor:
          style.shadowColor?.resolve(states) ??
          BusyMarkLinuxPalette.transparent,
      child: button,
    );
    final content = YaruTheme.maybeOf(context)?.focusBorders == true
        ? BusyMarkFocusIndicator(
            borderRadius: BorderRadius.circular(focusBorderRadius),
            child: painted,
          )
        : painted;
    // The Linux accessibility bridge exposes the semantic label as the
    // control's name; IconButton's tooltip alone is not a native name.
    return MergeSemantics(
      child: Semantics(label: label, child: content),
    );
  }
}

class _BusyMarkStateIconButton extends YaruIconButton {
  const _BusyMarkStateIconButton({
    required super.focusNode,
    super.isSelected,
    super.iconSize = BusyMarkSizes.iconButton,
    super.constraints,
    required super.tooltip,
    required super.icon,
    required super.style,
    required super.onPressed,
  }) : super(padding: EdgeInsets.zero, hasFocusBorder: false);

  @override
  // Yaru's default-first merge fills only missing properties. Give explicit
  // state colors precedence while retaining Yaru's size and input behavior.
  ButtonStyle defaultStyleOf(BuildContext context) =>
      style!.merge(super.defaultStyleOf(context));
}

/// A compact icon action that keeps Yaru's interaction and focus behavior.
///
/// Compact controls are appropriate inside dense editor affordances, where a
/// full title-bar item would consume too much document space.
class BusyMarkCompactIconButton extends StatelessWidget {
  const BusyMarkCompactIconButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.size = BusyMarkSizes.compactIconButton,
    this.glyphSize = BusyMarkSizes.compactIcon,
    this.foregroundColor,
    this.flat = false,
    this.focusNode,
    this.selected,
    this.semanticLabel,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final double glyphSize;
  final Color? foregroundColor;
  final bool flat;
  final FocusNode? focusNode;
  final bool? selected;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = BusyMarkSurfaceColors.of(context);
    final semanticStyle = ButtonStyle(
      backgroundColor: flat || selected == true
          ? WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return selected == true
                    ? colors.disabledControl
                    : BusyMarkLinuxPalette.transparent;
              }
              if (selected == true || states.contains(WidgetState.pressed)) {
                return colors.controlActive;
              }
              return states.contains(WidgetState.hovered)
                  ? colors.controlHover
                  : BusyMarkLinuxPalette.transparent;
            })
          : null,
      foregroundColor: foregroundColor == null
          ? null
          : WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return colors.disabledForeground;
              }
              return foregroundColor;
            }),
    );
    final artwork = Icon(
      icon,
      semanticLabel: semanticLabel,
      size: glyphSize,
      color: onPressed == null ? colors.disabledForeground : foregroundColor,
    );
    final constraints = BoxConstraints.tightFor(width: size, height: size);
    final radius = BorderRadius.circular(
      flat ? BusyMarkRadius.sm : BusyMarkRadius.pill,
    );
    Widget button = flat
        ? _BusyMarkStateIconButton(
            tooltip: tooltip,
            // Center the glyph's ink in narrow slots without clipping the
            // button's rounded state background or its focus indicator.
            icon: FittedBox(fit: BoxFit.none, child: artwork),
            iconSize: size,
            constraints: constraints,
            style: semanticStyle.copyWith(
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(borderRadius: radius),
              ),
              overlayColor: const WidgetStatePropertyAll(
                BusyMarkLinuxPalette.transparent,
              ),
              splashFactory: NoSplash.splashFactory,
            ),
            focusNode: focusNode,
            onPressed: onPressed,
          )
        : YaruIconButton(
            tooltip: tooltip,
            icon: artwork,
            iconSize: size,
            constraints: constraints,
            padding: EdgeInsets.zero,
            style: semanticStyle,
            hasFocusBorder: false,
            focusNode: focusNode,
            onPressed: onPressed,
          );
    if (selected != null) {
      button = Semantics(selected: selected, child: button);
    }
    // Flat buttons suppress the ink overlay, including its focus state.
    // Supply the standard outline even without an explicit YaruTheme.
    final focusBorders = YaruTheme.maybeOf(context)?.focusBorders ?? flat;
    return focusBorders
        ? BusyMarkFocusIndicator(borderRadius: radius, child: button)
        : button;
  }
}

/// A continuous or stepped range control using the desktop focus convention.
class BusyMarkRangeSlider extends StatelessWidget {
  const BusyMarkRangeSlider({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.formatValue,
    this.compact = false,
  });

  final String label;
  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final int? divisions;
  final String Function(double)? formatValue;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    Widget control = Slider(
      value: value,
      min: min,
      max: max,
      divisions: divisions,
      label: formatValue?.call(value),
      semanticFormatterCallback: formatValue,
      onChanged: onChanged,
      padding: compact
          ? const EdgeInsetsDirectional.symmetric(
              horizontal: BusyMarkSpacing.sm,
            )
          : null,
    );
    if (compact) {
      control = SizedBox(
        height: BusyMarkSizes.compactIconButton,
        child: SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: BusyMarkSpacing.xxs,
            thumbShape: const RoundSliderThumbShape(
              enabledThumbRadius: BusyMarkSpacing.headerInset,
            ),
            overlayShape: const RoundSliderOverlayShape(
              overlayRadius: BusyMarkSpacing.smPlus,
            ),
          ),
          child: control,
        ),
      );
    }
    return BusyMarkFocusIndicator(
      enabled:
          onChanged != null &&
          YaruTheme.maybeOf(context)?.focusBorders != false,
      borderRadius: BorderRadius.circular(BusyMarkRadius.md),
      child: Semantics(label: label, child: control),
    );
  }
}

/// Determinate or indeterminate progress for dialogs and compact controls.
class BusyMarkProgressIndicator extends StatelessWidget {
  const BusyMarkProgressIndicator({
    super.key,
    this.value,
    this.semanticsLabel,
    this.compact = false,
  });

  final double? value;
  final String? semanticsLabel;
  final bool compact;

  @override
  Widget build(BuildContext context) => compact
      ? SizedBox.square(
          dimension: BusyMarkSizes.iconSm,
          child: CircularProgressIndicator(
            value: value,
            semanticsLabel: semanticsLabel,
            strokeWidth: BusyMarkStroke.hairline * 2,
          ),
        )
      : LinearProgressIndicator(
          value: value,
          semanticsLabel: semanticsLabel,
          minHeight: BusyMarkSpacing.xs,
          borderRadius: BorderRadius.circular(BusyMarkRadius.sm),
        );
}

/// Opens a header menu as soon as its trigger has been laid out.
class BusyMarkHeaderMenuController {
  BusyMarkHeaderMenuController({this.debugLabel});

  final String? debugLabel;
  VoidCallback? _show;
  bool _pending = false;

  void open({bool allowPending = true}) {
    if (!allowPending && _show == null) return;
    if (debugLabel != null) {
      busyMarkViewSelectorTrace('controller-open', {
        'command': debugLabel,
        'attached': _show != null,
      });
    }
    _pending = true;
    _tryOpen();
  }

  void _tryOpen() {
    if (!_pending || _show == null) return;
    _pending = false;
    _show!();
  }

  void dispose() {
    _pending = false;
    _show = null;
  }
}

class BusyMarkHeaderPopupMenuButton<T> extends StatefulWidget {
  const BusyMarkHeaderPopupMenuButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.itemBuilder,
    required this.onSelected,
    this.onCanceled,
    this.controller,
    this.transparent = true,
    this.elevated = false,
    this.shortcut,
    this.foregroundColor,
    this.backgroundColor,
    this.borderRadius = BusyMarkRadius.headerButton,
    this.highlightWhenOpen = true,
    this.compact = false,
    this.nativeMenuService = const NativeMenuService(),
  }) : _requiresNative = false;

  const BusyMarkHeaderPopupMenuButton.native({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.itemBuilder,
    required this.onSelected,
    this.onCanceled,
    this.controller,
    this.transparent = true,
    this.elevated = false,
    this.shortcut,
    this.foregroundColor,
    this.backgroundColor,
    this.borderRadius = BusyMarkRadius.headerButton,
    this.highlightWhenOpen = true,
    this.compact = false,
    this.nativeMenuService = const NativeMenuService(),
  }) : _requiresNative = true;

  final String tooltip;
  final IconData icon;
  final FutureOr<List<PopupMenuEntry<T>>> Function(BuildContext context)
  itemBuilder;
  final ValueChanged<T> onSelected;
  final BusyMarkHeaderMenuController? controller;

  /// Identifies this presentation's trigger subtree for focus-return policy.
  final ValueChanged<BuildContext>? onCanceled;
  final bool transparent;

  /// Uses the theme's physical button elevation.
  final bool elevated;
  final String? shortcut;
  final Color? foregroundColor;
  final WidgetStateProperty<Color?>? backgroundColor;
  final double borderRadius;
  final bool highlightWhenOpen;
  final bool compact;
  final NativeMenuService nativeMenuService;
  final bool _requiresNative;

  @override
  State<BusyMarkHeaderPopupMenuButton<T>> createState() =>
      _BusyMarkHeaderPopupMenuButtonState<T>();
}

class _BusyMarkHeaderPopupMenuButtonState<T>
    extends State<BusyMarkHeaderPopupMenuButton<T>> {
  final _triggerKey = GlobalKey();
  BusyMarkMenuSession? _activeMenuSession;
  var _loading = false;
  var _open = false;

  @override
  void initState() {
    super.initState();
    _attachController();
  }

  void _openFromKeyboard() => unawaited(_loadAndShowMenu(focusFirst: true));

  void _attachController() {
    widget.controller?._show = _openFromKeyboard;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.controller?._tryOpen();
    });
  }

  @override
  void didUpdateWidget(covariant BusyMarkHeaderPopupMenuButton<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _detachController(oldWidget.controller);
      _attachController();
    }
  }

  void _detachController(BusyMarkHeaderMenuController? controller) {
    if (controller != null && controller._show == _openFromKeyboard) {
      controller._show = null;
    }
  }

  @override
  void dispose() {
    _detachController(widget.controller);
    final session = _activeMenuSession;
    _activeMenuSession = null;
    if (session != null) {
      unawaited(session.dismiss());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.highlightWhenOpen && (_loading || _open);
    return KeyedSubtree(
      key: _triggerKey,
      child: Semantics(
        expanded: _open,
        child: widget.compact
            ? BusyMarkCompactIconButton(
                tooltip: widget.tooltip,
                semanticLabel: widget.tooltip,
                icon: widget.icon,
                selected: selected,
                foregroundColor: widget.foregroundColor,
                onPressed: _loadAndShowMenu,
              )
            : BusyMarkHeaderIconButton(
                tooltip: widget.tooltip,
                icon: widget.icon,
                shortcut: widget.shortcut,
                selected: selected,
                transparent: widget.transparent,
                elevated: widget.elevated,
                foregroundColor: widget.foregroundColor,
                backgroundColor: widget.backgroundColor,
                borderRadius: widget.borderRadius,
                onPressed: _loadAndShowMenu,
              ),
      ),
    );
  }

  Future<void> _loadAndShowMenu({bool focusFirst = false}) async {
    if (_loading || _open) {
      return;
    }
    setState(() => _loading = true);
    // A menu response belongs to the context in which it was opened. A
    // rebuilt caller may now represent another buffer or element.
    final onSelected = widget.onSelected;
    final onCanceled = widget.onCanceled;
    final previousFocus = FocusManager.instance.primaryFocus;
    var restoreFocus = widget.controller != null;
    final owningRoute = ModalRoute.of(context);
    try {
      final items = await widget.itemBuilder(context);
      if (!mounted || items.isEmpty) {
        return;
      }
      final triggerContext = _triggerKey.currentContext;
      if (triggerContext == null || !triggerContext.mounted) {
        return;
      }
      final session = BusyMarkMenuSession();
      _activeMenuSession = session;
      setState(() => _open = true);
      if (widget.controller?.debugLabel case final label?) {
        busyMarkViewSelectorTrace('menu-present', {
          'command': label,
          'items': items.length,
          'focusFirst': focusFirst,
          'requireNative': widget._requiresNative,
        });
      }
      T? selection;
      try {
        selection = await showBusyMarkMenu<T>(
          context: triggerContext,
          anchorContext: triggerContext,
          items: List.unmodifiable(items),
          nativeMenuService: widget.nativeMenuService,
          session: session,
          requireNative: widget._requiresNative,
          focusFirst: focusFirst,
        );
      } finally {
        if (mounted && identical(_activeMenuSession, session)) {
          setState(() {
            _activeMenuSession = null;
            _open = false;
          });
        }
      }
      restoreFocus = restoreFocus && !session.dismissed;
      if (mounted && !session.dismissed) {
        if (selection != null) {
          restoreFocus = false;
          onSelected(selection);
        } else {
          onCanceled?.call(context);
        }
      }
    } on _BusyMarkNativeMenuUnavailable {
      if (mounted) {
        BusyMarkToastScope.maybeShow(
          context,
          message: context.l10n.gitUiNativeMenuUnavailable,
        );
      }
    } finally {
      if (restoreFocus &&
          mounted &&
          (owningRoute?.isCurrent ?? true) &&
          previousFocus?.context?.mounted == true) {
        previousFocus!.requestFocus();
      }
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }
}

final class _BusyMarkNativeMenuUnavailable implements Exception {
  const _BusyMarkNativeMenuUnavailable();
}

/// Owns one native or Flutter fallback menu presentation.
final class BusyMarkMenuSession {
  BusyMarkMenuSession() : _nativeSession = NativeMenuSession();

  final NativeMenuSession _nativeSession;
  final GlobalKey _fallbackRouteKey = GlobalKey();
  NativeMenuService _nativeMenuService = const NativeMenuService();
  Route<dynamic>? _fallbackRoute;
  var _started = false;
  var _dismissed = false;

  bool get dismissed => _dismissed;

  Future<void> dismiss() async {
    if (_dismissed) {
      return;
    }
    _dismissed = true;
    _removeFallbackRoute();
    await _nativeMenuService.dismiss(_nativeSession);
  }

  void _beginPresentation(NativeMenuService nativeMenuService) {
    if (_started) {
      throw StateError('A BusyMarkMenuSession can present only one menu.');
    }
    _started = true;
    _nativeMenuService = nativeMenuService;
  }

  void _captureFallbackRoute() {
    final routeContext = _fallbackRouteKey.currentContext;
    final route = routeContext == null ? null : ModalRoute.of(routeContext);
    if (route == null) {
      return;
    }
    _fallbackRoute = route;
    if (_dismissed) {
      _removeFallbackRoute();
    }
  }

  void _releaseFallbackRoute() {
    _fallbackRoute = null;
  }

  void _removeFallbackRoute() {
    final route = _fallbackRoute;
    final navigator = route?.navigator;
    if (route != null && navigator != null && route.isActive) {
      navigator.removeRoute(route);
    }
    _fallbackRoute = null;
  }
}

/// Presents menus, including nested submenus, through the desktop toolkit.
/// A themed fallback is only used when no native host is available.
Future<T?> showBusyMarkMenu<T>({
  required BuildContext context,
  required List<PopupMenuEntry<T>> items,
  BuildContext? anchorContext,
  Offset? anchorPoint,
  Rect? anchorRect,
  NativeMenuService nativeMenuService = const NativeMenuService(),
  BusyMarkMenuSession? session,
  bool focusFirst = false,
  bool preferAbove = false,
  double? width,
  bool requireNative = false,
}) async {
  assert(
    anchorRect == null || (anchorContext == null && anchorPoint == null),
    'anchorRect cannot be combined with anchorContext or anchorPoint.',
  );
  if (items.isEmpty) {
    return null;
  }
  final itemSnapshot = List<PopupMenuEntry<T>>.unmodifiable(items);
  final presentation = session ?? BusyMarkMenuSession();
  if (presentation.dismissed) {
    return null;
  }
  presentation._beginPresentation(nativeMenuService);
  final anchor =
      anchorRect ??
      _busyMarkMenuAnchorRect(anchorContext ?? context, anchorPoint);
  final nativeEntries = _busyMarkNativeMenuEntries(itemSnapshot);
  if (nativeEntries != null) {
    final nativeResult = await nativeMenuService.show(
      session: presentation._nativeSession,
      anchor: anchor,
      entries: nativeEntries,
      focusFirst: focusFirst,
      preferAbove: preferAbove,
      textDirection: Directionality.of(context),
    );
    if (presentation.dismissed) {
      return null;
    }
    if (nativeResult.available) {
      return _busyMarkMenuValueAt(itemSnapshot, nativeResult.selectedIndex);
    }
  }
  if (requireNative ||
      itemSnapshot.any((item) => item is BusyMarkNativeMenuSeparator<T>)) {
    throw const _BusyMarkNativeMenuUnavailable();
  }
  if (!context.mounted) {
    return null;
  }
  if (itemSnapshot.any((item) => item is BusyMarkSubmenuItem<T>)) {
    final navigator = Navigator.of(context, rootNavigator: true);
    if (!navigator.mounted || navigator.overlay?.mounted != true) return null;
    final previousFocus = FocusManager.instance.primaryFocus;
    final overlay = navigator.overlay?.context.findRenderObject();
    final localAnchor = overlay is RenderBox
        ? Rect.fromPoints(
            overlay.globalToLocal(anchor.topLeft),
            overlay.globalToLocal(anchor.bottomRight),
          )
        : anchor;
    final route = _BusyMarkNestedMenuRoute<T>(
      anchor: localAnchor,
      items: itemSnapshot,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
      direction: Directionality.of(context),
      focusFirst: focusFirst,
      routeKey: presentation._fallbackRouteKey,
      dismissLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    );
    final result = navigator.push<T>(route);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => presentation._captureFallbackRoute(),
    );
    try {
      final value = await result;
      return presentation.dismissed ? null : value;
    } finally {
      presentation._releaseFallbackRoute();
      if (previousFocus?.context?.mounted == true) {
        previousFocus!.requestFocus();
      }
    }
  }
  final selection = await _showBusyMarkFallbackMenu<T>(
    context: context,
    anchor: anchor,
    items: itemSnapshot,
    session: presentation,
    width: width,
  );
  return presentation.dismissed ? null : selection;
}

Rect _busyMarkMenuAnchorRect(BuildContext anchorContext, Offset? anchorPoint) {
  if (anchorPoint != null) {
    return Rect.fromLTWH(anchorPoint.dx, anchorPoint.dy, 0, 0);
  }
  final renderObject = anchorContext.findRenderObject();
  if (renderObject is! RenderBox || !renderObject.hasSize) {
    return Rect.zero;
  }
  return renderObject.localToGlobal(Offset.zero) & renderObject.size;
}

List<NativeMenuEntry>? _busyMarkNativeMenuEntries<T>(
  List<PopupMenuEntry<T>> items,
) {
  final entries = <NativeMenuEntry>[];
  for (final item in items) {
    if (item is BusyMarkPopupMenuItem<T>) {
      entries.add(
        NativeMenuEntry.command(
          label: item.label,
          iconName: BusyMarkGlyphs.nativeMenuIconName(item.icon),
          iconColorArgb: item.iconColor?.toARGB32(),
          shortcut: item.shortcut,
          gtkAccelerator: item.gtkAccelerator,
          mnemonic: item.mnemonic,
          enabled: item.enabled,
          checkable: item.trailingCheck,
          selected: item.trailingCheck && item.checked,
          mutuallyExclusive: item.mutuallyExclusive,
        ),
      );
    } else if (item is BusyMarkSubmenuItem<T>) {
      final children = _busyMarkNativeMenuEntries(item.items);
      if (children == null) return null;
      entries.add(
        NativeMenuEntry.submenu(
          label: item.label,
          iconName: BusyMarkGlyphs.nativeMenuIconName(item.icon),
          enabled: item.enabled,
          children: children,
        ),
      );
    } else if (item is PopupMenuDivider ||
        item is BusyMarkNativeMenuSeparator<T>) {
      entries.add(const NativeMenuEntry.separator());
    } else {
      return null;
    }
  }
  return entries;
}

T? _busyMarkMenuValueAt<T>(List<PopupMenuEntry<T>> items, int? index) {
  if (index == null || index < 0) return null;
  // GTK and Dart use the same preorder, including headings and separators.
  // Only enabled leaves (with enabled ancestors) can return an action.
  var position = 0;
  T? visit(List<PopupMenuEntry<T>> entries, bool ancestorsEnabled) {
    for (final item in entries) {
      final current = position++;
      if (item is BusyMarkSubmenuItem<T>) {
        final value = visit(item.items, ancestorsEnabled && item.enabled);
        if (value != null) return value;
      } else if (current == index &&
          ancestorsEnabled &&
          item is BusyMarkPopupMenuItem<T> &&
          item.enabled) {
        return item.menuValue;
      }
    }
    return null;
  }

  return visit(items, true);
}

Future<T?> _showBusyMarkFallbackMenu<T>({
  required BuildContext context,
  required Rect anchor,
  required List<PopupMenuEntry<T>> items,
  required BusyMarkMenuSession session,
  required double? width,
}) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final overlay = navigator.overlay?.context.findRenderObject();
  if (overlay is! RenderBox || !overlay.hasSize) {
    return null;
  }
  final localAnchor = Rect.fromPoints(
    overlay.globalToLocal(anchor.topLeft),
    overlay.globalToLocal(anchor.bottomRight),
  );
  final menuAnchor = Rect.fromLTWH(
    localAnchor.left,
    localAnchor.bottom,
    localAnchor.width,
    0,
  );
  final fallbackItems = _busyMarkFallbackItems(
    items,
    session._fallbackRouteKey,
  );
  final selection = showMenu<T>(
    context: context,
    useRootNavigator: true,
    position: RelativeRect.fromRect(menuAnchor, Offset.zero & overlay.size),
    items: fallbackItems,
    constraints: width == null ? null : BoxConstraints.tightFor(width: width),
    requestFocus: true,
  );
  WidgetsBinding.instance.addPostFrameCallback((_) {
    session._captureFallbackRoute();
    if (items.any(
      (item) => item is BusyMarkPopupMenuItem<T> && item.mnemonic != null,
    )) {
      final itemContext = session._fallbackRouteKey.currentContext;
      if (itemContext != null &&
          itemContext.mounted &&
          (ModalRoute.of(itemContext)?.isCurrent ?? false)) {
        // The route's focus scope alone cannot deliver letters to the menu
        // entries. Focus the first enabled row through its existing InkWell.
        Focus.of(itemContext).requestFocus();
      }
    }
  });
  try {
    return await selection;
  } finally {
    session._releaseFallbackRoute();
  }
}

List<PopupMenuEntry<T>> _busyMarkFallbackItems<T>(
  List<PopupMenuEntry<T>> items,
  GlobalKey routeKey,
) {
  final fallbackItems = <PopupMenuEntry<T>>[];
  var routeKeyPending = true;
  final hasMnemonics = items.any(
    (item) => item is BusyMarkPopupMenuItem<T> && item.mnemonic != null,
  );
  final focusEnabledRow =
      hasMnemonics &&
      items.any((item) => item is BusyMarkPopupMenuItem<T> && item.enabled);
  for (final item in items) {
    if (item is BusyMarkPopupMenuItem<T>) {
      final useRouteKey = routeKeyPending && (!focusEnabledRow || item.enabled);
      final menuItem = BusyMarkPopupMenuItem<T>(
        value: item.menuValue,
        label: item.label,
        icon: item.icon,
        iconColor: item.iconColor,
        shortcut: item.shortcut,
        enabled: item.enabled,
        checked: item.checked,
        trailingCheck: item.trailingCheck,
        mutuallyExclusive: item.mutuallyExclusive,
        routeKey: useRouteKey ? routeKey : null,
        mnemonic: item.mnemonic,
      );
      fallbackItems.add(
        hasMnemonics
            ? _BusyMarkMnemonicMenuEntry<T>(items: items, item: menuItem)
            : menuItem,
      );
      if (useRouteKey) routeKeyPending = false;
    } else {
      fallbackItems.add(item);
    }
  }
  return fallbackItems;
}

class _BusyMarkMnemonicMenuEntry<T> extends PopupMenuEntry<T> {
  const _BusyMarkMnemonicMenuEntry({required this.item, required this.items});
  final BusyMarkPopupMenuItem<T> item;
  final List<PopupMenuEntry<T>> items;
  @override
  double get height => item.height;
  @override
  bool represents(T? value) => item.represents(value);
  @override
  State<_BusyMarkMnemonicMenuEntry<T>> createState() =>
      _BusyMarkMnemonicMenuEntryState<T>();
}

class _BusyMarkMnemonicMenuEntryState<T>
    extends State<_BusyMarkMnemonicMenuEntry<T>> {
  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: (_, event) {
      final keyboard = HardwareKeyboard.instance;
      if (keyboard.isControlPressed ||
          keyboard.isAltPressed ||
          keyboard.isMetaPressed) {
        return KeyEventResult.ignored;
      }
      for (final item in widget.items.whereType<BusyMarkPopupMenuItem<T>>()) {
        if (item.mnemonic == null ||
            event.logicalKey.keyLabel.toUpperCase() != item.mnemonic) {
          continue;
        }
        if (event is KeyDownEvent && item.enabled) {
          Navigator.of(context).pop(item.menuValue);
        }
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    },
    child: widget.item,
  );
}

/// Shows a BusyMark context menu at a global pointer position.
///
/// The menu opens away from the pointer's reading-direction edge and stays
/// inside the root overlay. Use [BusyMarkPopupMenuItem] entries to keep menu
/// rows consistent with the rest of the application.
Future<T?> showBusyMarkContextMenu<T>(
  BuildContext context,
  Offset globalPosition, {
  required List<PopupMenuEntry<T>> items,
  double width = BusyMarkSizes.popupMenuMinWidth,
}) {
  if (items.isEmpty) {
    return Future<T?>.value();
  }
  return showBusyMarkMenu<T>(
    context: context,
    anchorPoint: globalPosition,
    items: items,
    width: width,
  );
}

/// Context menus use the existing GTK service without a Flutter route.
/// Metadata entries never render; the service owns positioning and dismissal.
Future<T?> showBusyMarkNativeContextMenu<T>(
  BuildContext context,
  Offset? position, {
  required List<PopupMenuEntry<T>> items,
  NativeMenuSession? session,
  NativeMenuService nativeMenuService = const NativeMenuService(),
}) async {
  if (items.isEmpty || !context.mounted) return null;
  final snapshot = List<PopupMenuEntry<T>>.unmodifiable(items);
  final entries = _busyMarkNativeMenuEntries(snapshot);
  if (entries == null) {
    throw StateError('Context menus require supported native menu entries.');
  }
  final previousFocus = FocusManager.instance.primaryFocus;
  final owner = session ?? NativeMenuSession();
  try {
    final result = await nativeMenuService.show(
      session: owner,
      anchor: _busyMarkMenuAnchorRect(context, position),
      entries: entries,
      focusFirst: true,
      textDirection: Directionality.of(context),
    );
    if (!context.mounted) return null;
    if (!result.available) {
      BusyMarkToastScope.maybeShow(
        context,
        message: context.l10n.gitUiNativeMenuUnavailable,
      );
      return null;
    }
    return _busyMarkMenuValueAt(snapshot, result.selectedIndex);
  } finally {
    if (context.mounted &&
        previousFocus?.context?.mounted == true &&
        previousFocus!.canRequestFocus) {
      previousFocus.requestFocus();
    }
  }
}

/// A real nested menu; its label is never a selectable command.
class BusyMarkSubmenuItem<T> extends PopupMenuEntry<T> {
  const BusyMarkSubmenuItem({
    super.key,
    required this.label,
    required this.items,
    this.icon,
    this.enabled = true,
  });
  final String label;
  final IconData? icon;
  final List<PopupMenuEntry<T>> items;
  final bool enabled;
  @override
  double get height => kMinInteractiveDimension;
  @override
  bool represents(T? value) => false;
  @override
  State<BusyMarkSubmenuItem<T>> createState() => _BusyMarkSubmenuItemState<T>();
}

class _BusyMarkSubmenuItemState<T> extends State<BusyMarkSubmenuItem<T>> {
  @override
  Widget build(BuildContext context) => Text(widget.label);
}

class _BusyMarkNestedMenuRoute<T> extends PopupRoute<T> {
  _BusyMarkNestedMenuRoute({
    required this.anchor,
    required this.items,
    required this.themes,
    required this.direction,
    required this.routeKey,
    required this.dismissLabel,
    required this.focusFirst,
  });
  final bool focusFirst;
  final Rect anchor;
  final List<PopupMenuEntry<T>> items;
  final CapturedThemes themes;
  final TextDirection direction;
  final GlobalKey routeKey;
  final String dismissLabel;
  @override
  Color? get barrierColor => null;
  @override
  bool get barrierDismissible => true;
  @override
  String? get barrierLabel => dismissLabel;
  @override
  Duration get transitionDuration => Duration.zero;
  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => themes.wrap(
    Directionality(
      textDirection: direction,
      child: _BusyMarkNestedMenu<T>(route: this),
    ),
  );
}

class _BusyMarkNestedMenu<T> extends StatefulWidget {
  const _BusyMarkNestedMenu({required this.route});
  final _BusyMarkNestedMenuRoute<T> route;
  @override
  State<_BusyMarkNestedMenu<T>> createState() => _BusyMarkNestedMenuState<T>();
}

class _BusyMarkNestedMenuState<T> extends State<_BusyMarkNestedMenu<T>> {
  final _controller = MenuController();
  final _firstFocus = FocusNode(debugLabel: 'First nested menu item');
  bool _selected = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _controller.open();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.route.focusFirst) _firstFocus.requestFocus();
      });
    });
  }

  @override
  void dispose() {
    _firstFocus.dispose();
    super.dispose();
  }

  List<Widget> _children(
    List<PopupMenuEntry<T>> items, {
    bool root = false,
  }) => [
    for (final item in items)
      if (item is BusyMarkSubmenuItem<T>)
        SubmenuButton(
          focusNode: root && identical(item, items.first) ? _firstFocus : null,
          leadingIcon: item.icon == null
              ? null
              : Icon(item.icon, size: BusyMarkSizes.iconSm),
          menuChildren: item.enabled ? _children(item.items) : const [],
          child: Text(item.label),
        )
      else if (item is BusyMarkPopupMenuItem<T>)
        Semantics(
          checked: item.trailingCheck ? item.checked : null,
          inMutuallyExclusiveGroup:
              item.trailingCheck && item.mutuallyExclusive,
          child: MenuItemButton(
            focusNode: root && identical(item, items.first)
                ? _firstFocus
                : null,
            closeOnActivate: false,
            onPressed: item.enabled
                ? () {
                    _selected = true;
                    Navigator.of(context).pop(item.menuValue);
                  }
                : null,
            leadingIcon: item.icon == null
                ? null
                : Icon(
                    item.icon,
                    size: BusyMarkSizes.iconSm,
                    color: item.iconColor,
                  ),
            trailingIcon: item.trailingCheck
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (item.shortcut case final shortcut?) ...[
                        Text(shortcut),
                        const SizedBox(width: BusyMarkSpacing.sm),
                      ],
                      Visibility.maintain(
                        visible: item.checked,
                        child: const Icon(
                          BusyMarkGlyphs.check,
                          size: BusyMarkSizes.iconSm,
                        ),
                      ),
                    ],
                  )
                : item.shortcut == null
                ? null
                : Text(item.shortcut!),
            child: Text(item.label),
          ),
        )
      else if (item is PopupMenuDivider)
        const Divider(height: BusyMarkSpacing.sm),
  ];

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned(
        left: widget.route.anchor.left,
        top: widget.route.anchor.bottom,
        child: MenuAnchor(
          key: widget.route.routeKey,
          controller: _controller,
          consumeOutsideTap: true,
          onClose: () {
            if (!_selected && mounted && widget.route.isCurrent) {
              Navigator.of(context).pop();
            }
          },
          menuChildren: _children(widget.route.items, root: true),
          child: const SizedBox.shrink(),
        ),
      ),
    ],
  );
}

/// Semantic separator for menus that must be rendered by the native toolkit.
/// It has no Flutter/Material rendering path.
class BusyMarkNativeMenuSeparator<T> extends PopupMenuEntry<T> {
  const BusyMarkNativeMenuSeparator({super.key});

  @override
  double get height => 0;
  @override
  bool represents(T? value) => false;
  @override
  State<BusyMarkNativeMenuSeparator<T>> createState() =>
      _BusyMarkNativeMenuSeparatorState<T>();
}

class _BusyMarkNativeMenuSeparatorState<T>
    extends State<BusyMarkNativeMenuSeparator<T>> {
  @override
  Widget build(BuildContext context) =>
      throw StateError('Native menu separators require the host menu service');
}

class BusyMarkPopupMenuItem<T> extends PopupMenuItem<T> {
  BusyMarkPopupMenuItem({
    super.key,
    required T value,
    required String label,
    IconData? icon,
    Color? iconColor,
    String? shortcut,
    this.gtkAccelerator,
    this.mnemonic,
    super.enabled = true,
    bool checked = false,
    bool trailingCheck = false,
    bool mutuallyExclusive = true,
    Key? routeKey,
  }) : label = label,
       menuValue = value,
       icon = icon,
       iconColor = iconColor,
       shortcut = shortcut,
       checked = checked,
       trailingCheck = trailingCheck,
       mutuallyExclusive = mutuallyExclusive,
       super(
         value: value,
         child: KeyedSubtree(
           key: routeKey,
           child: _BusyMarkPopupMenuItemContent(
             label: label,
             icon: icon,
             iconColor: iconColor,
             shortcut: shortcut,
             checked: checked,
             trailingCheck: trailingCheck,
             mutuallyExclusive: mutuallyExclusive,
           ),
         ),
       );

  final String label;
  final T menuValue;
  final IconData? icon;
  final Color? iconColor;
  final String? shortcut;
  final String? gtkAccelerator;

  /// Fixed Latin selector mnemonic; independent of translation and row order.
  final String? mnemonic;
  final bool checked;
  final bool trailingCheck;
  final bool mutuallyExclusive;
}

class _BusyMarkPopupMenuItemContent extends StatelessWidget {
  const _BusyMarkPopupMenuItemContent({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.shortcut,
    required this.checked,
    required this.trailingCheck,
    required this.mutuallyExclusive,
  });

  final String label;
  final IconData? icon;
  final Color? iconColor;
  final String? shortcut;
  final bool checked;
  final bool trailingCheck;
  final bool mutuallyExclusive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelText = Text(label, maxLines: 1, overflow: TextOverflow.ellipsis);
    final shortcutText = shortcut == null || shortcut!.isEmpty
        ? null
        : Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              shortcut!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall,
            ),
          );
    return Semantics(
      checked: trailingCheck ? checked : null,
      inMutuallyExclusiveGroup: trailingCheck && mutuallyExclusive,
      child: IconTheme.merge(
        data: const IconThemeData(size: BusyMarkSizes.iconSm),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: iconColor),
              const SizedBox(width: BusyMarkSpacing.sm),
            ],
            Expanded(child: labelText),
            if (shortcutText != null) ...[
              const SizedBox(width: BusyMarkSpacing.sm),
              shortcutText,
            ],
            if (trailingCheck) ...[
              const SizedBox(width: BusyMarkSpacing.sm),
              Visibility.maintain(
                visible: checked,
                child: const Icon(BusyMarkGlyphs.check),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

typedef BusyMarkMenuTriggerBuilder =
    Widget Function(BuildContext context, BusyMarkMenuTriggerDetails trigger);

@immutable
class BusyMarkMenuTriggerDetails {
  const BusyMarkMenuTriggerDetails._({
    required this.onPressed,
    required this.focusNode,
    required this.isOpen,
    required GlobalKey anchorKey,
  }) : _anchorKey = anchorKey;

  final VoidCallback? onPressed;
  final FocusNode focusNode;
  final bool isOpen;
  final GlobalKey _anchorKey;

  Widget anchor({required Widget child}) {
    return KeyedSubtree(key: _anchorKey, child: child);
  }
}

/// A shared trigger that presents GTK menus with a Flutter fallback.
class BusyMarkMenuButton<T> extends StatefulWidget {
  const BusyMarkMenuButton({
    super.key,
    required this.tooltip,
    required this.items,
    required this.onSelected,
    required this.triggerBuilder,
    this.enabled = true,
    this.nativeMenuService = const NativeMenuService(),
    this.fallbackMenuWidth,
    this.selectionForSession,
  }) : _requiresNative = false;

  const BusyMarkMenuButton.native({
    super.key,
    required this.tooltip,
    required this.items,
    required this.onSelected,
    required this.triggerBuilder,
    this.enabled = true,
    this.nativeMenuService = const NativeMenuService(),
    this.selectionForSession,
  }) : _requiresNative = true,
       fallbackMenuWidth = null;

  final bool _requiresNative;
  final String tooltip;
  final List<PopupMenuEntry<T>> items;
  final ValueChanged<T> onSelected;
  final BusyMarkMenuTriggerBuilder triggerBuilder;
  final bool enabled;
  final NativeMenuService nativeMenuService;
  final double? fallbackMenuWidth;

  /// Captures the reviewed targets once, for every input path that opens a menu.
  /// The returned callback belongs to this opening, even if the trigger rebuilds.
  final ValueChanged<T> Function()? selectionForSession;

  @override
  State<BusyMarkMenuButton<T>> createState() => _BusyMarkMenuButtonState<T>();
}

class _BusyMarkMenuButtonState<T> extends State<BusyMarkMenuButton<T>> {
  final _triggerKey = GlobalKey();
  final _anchorKey = GlobalKey();
  late final FocusNode _focusNode;
  BusyMarkMenuSession? _activeMenuSession;
  var _open = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode(
      debugLabel: 'BusyMark menu trigger',
      onKeyEvent: _handleKeyEvent,
    );
  }

  @override
  void didUpdateWidget(covariant BusyMarkMenuButton<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled && !widget.enabled && _open) {
      _closeMenu();
    }
  }

  @override
  void dispose() {
    final session = _activeMenuSession;
    _activeMenuSession = null;
    if (session != null) {
      unawaited(session.dismiss());
    }
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final trigger = BusyMarkMenuTriggerDetails._(
      onPressed: widget.enabled ? _toggleMenu : null,
      focusNode: _focusNode,
      isOpen: _open,
      anchorKey: _anchorKey,
    );
    return KeyedSubtree(
      key: _triggerKey,
      child: widget.triggerBuilder(context, trigger),
    );
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (!widget.enabled || event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    if (isBusyMarkContextMenuKeyEvent(event) ||
        event.logicalKey == LogicalKeyboardKey.arrowDown ||
        event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.space) {
      if (!_open) {
        unawaited(_openMenu(focusFirst: true));
      }
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape && _open) {
      _closeMenu();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _toggleMenu() {
    if (_open) {
      _closeMenu();
      return;
    }
    unawaited(_openMenu());
  }

  Future<void> _openMenu({bool focusFirst = false}) async {
    final triggerContext = _triggerKey.currentContext;
    if (!widget.enabled ||
        _open ||
        triggerContext == null ||
        widget.items.isEmpty) {
      return;
    }
    final items = List<PopupMenuEntry<T>>.unmodifiable(widget.items);
    final onSelected = widget.selectionForSession?.call() ?? widget.onSelected;
    final session = BusyMarkMenuSession();
    _activeMenuSession = session;
    setState(() => _open = true);

    T? selection;
    try {
      final anchorContext = _anchorKey.currentContext ?? triggerContext;
      if (widget._requiresNative) {
        session._beginPresentation(widget.nativeMenuService);
        selection = await showBusyMarkNativeContextMenu<T>(
          anchorContext,
          null,
          items: items,
          session: session._nativeSession,
          nativeMenuService: widget.nativeMenuService,
        );
      } else {
        selection = await showBusyMarkMenu<T>(
          context: triggerContext,
          anchorContext: anchorContext,
          items: items,
          nativeMenuService: widget.nativeMenuService,
          session: session,
          focusFirst: focusFirst,
          width: widget.fallbackMenuWidth,
        );
      }
    } finally {
      if (mounted && identical(_activeMenuSession, session)) {
        setState(() {
          _activeMenuSession = null;
          _open = false;
        });
      }
    }
    if (mounted && !session.dismissed && selection != null) {
      onSelected(selection);
    }
  }

  void _closeMenu() {
    final session = _activeMenuSession;
    if (session == null) {
      return;
    }
    setState(() {
      _activeMenuSession = null;
      _open = false;
    });
    unawaited(session.dismiss());
  }
}

/// Whether [event] is the standard desktop request for an item context menu.
///
/// Linux applications conventionally support both the Menu key and Shift+F10.
bool isBusyMarkContextMenuKeyEvent(KeyEvent event) {
  if (event is! KeyDownEvent) {
    return false;
  }
  final keyboard = HardwareKeyboard.instance;
  return !keyboard.isControlPressed &&
      !keyboard.isAltPressed &&
      !keyboard.isMetaPressed &&
      (event.logicalKey == LogicalKeyboardKey.contextMenu &&
              !keyboard.isShiftPressed ||
          event.logicalKey == LogicalKeyboardKey.f10 &&
              keyboard.isShiftPressed);
}

bool handleBusyMarkContextMenuKey(KeyEvent event, VoidCallback? open) {
  if (open == null || !isBusyMarkContextMenuKeyEvent(event)) return false;
  open();
  return true;
}

class BusyMarkPopupSelectorOption<T> {
  const BusyMarkPopupSelectorOption({
    required this.value,
    required this.label,
    this.icon,
    this.iconColor,
    this.shortcut,
    this.gtkAccelerator,
  });

  final T value;
  final String label;
  final IconData? icon;
  final Color? iconColor;
  final String? shortcut;
  final String? gtkAccelerator;
}

/// The shared desktop selector used by Settings-style control rows.
class BusyMarkPopupSelector<T> extends StatelessWidget {
  const BusyMarkPopupSelector({
    super.key,
    required this.value,
    required this.label,
    required this.tooltip,
    required this.options,
    required this.onSelected,
    this.enabled = true,
    this.popupMinWidth = BusyMarkSizes.languagePopupMinWidth,
    this.popupMaxWidth = BusyMarkSizes.languagePopupMaxWidth,
    this.buttonMaxWidth = BusyMarkSizes.languageButtonMaxWidth,
    this.leading,
    this.fullWidth = false,
    this.shrinkWrap = false,
    this.maxLabelLines = 1,
  });

  final T? value;
  final String label;
  final String tooltip;
  final List<BusyMarkPopupSelectorOption<T>> options;
  final ValueChanged<T> onSelected;
  final bool enabled;
  final double popupMinWidth;
  final double popupMaxWidth;
  final double buttonMaxWidth;
  final Widget? leading;
  final bool fullWidth;
  final bool shrinkWrap;
  final int maxLabelLines;
  @override
  Widget build(BuildContext context) {
    // Inherit borderless button geometry and interaction states while keeping
    // the neutral control foreground rather than an action-link accent.
    final neutralButtonStyle = Theme.of(context).outlinedButtonTheme.style;
    final selectorEnabled = enabled && options.isNotEmpty;
    final fallbackMenuWidth = (fullWidth ? popupMaxWidth : buttonMaxWidth)
        .clamp(popupMinWidth, popupMaxWidth);
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      widthFactor: shrinkWrap ? 1 : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: fullWidth ? double.infinity : buttonMaxWidth,
        ),
        child: BusyMarkMenuButton<T>(
          tooltip: tooltip,
          enabled: selectorEnabled,
          fallbackMenuWidth: fallbackMenuWidth,
          onSelected: onSelected,
          items: [
            for (final option in options)
              BusyMarkPopupMenuItem<T>(
                value: option.value,
                label: option.label,
                icon: option.icon,
                iconColor: option.iconColor,
                shortcut: option.shortcut,
                gtkAccelerator: option.gtkAccelerator,
                checked: option.value == value,
                trailingCheck: true,
              ),
          ],
          triggerBuilder: (context, trigger) {
            return trigger.anchor(
              child: Tooltip(
                message: tooltip,
                child: Semantics(
                  expanded: trigger.isOpen,
                  child: TextButton(
                    style: ButtonStyle(
                      foregroundColor: neutralButtonStyle?.foregroundColor,
                      iconColor: neutralButtonStyle?.iconColor,
                    ),
                    onPressed: trigger.onPressed,
                    focusNode: trigger.focusNode,
                    child: Row(
                      mainAxisSize: fullWidth
                          ? MainAxisSize.max
                          : MainAxisSize.min,
                      children: [
                        if (leading != null) ...[
                          leading!,
                          const SizedBox(width: BusyMarkSpacing.sm),
                        ],
                        if (fullWidth)
                          Expanded(
                            child: Text(
                              label,
                              maxLines: maxLabelLines,
                              overflow: TextOverflow.ellipsis,
                              softWrap: maxLabelLines > 1,
                            ),
                          )
                        else
                          Flexible(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: math.max(
                                  0,
                                  buttonMaxWidth -
                                      BusyMarkSizes.iconButton -
                                      BusyMarkSpacing.smPlus,
                                ),
                              ),
                              child: Text(
                                label,
                                maxLines: maxLabelLines,
                                overflow: TextOverflow.ellipsis,
                                softWrap: maxLabelLines > 1,
                              ),
                            ),
                          ),
                        const SizedBox(width: BusyMarkSpacing.sm),
                        const Icon(
                          BusyMarkGlyphs.downArrow,
                          size: BusyMarkSizes.iconSm,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Input decoration inherited by controls hosted in a grouped-list row.
///
/// The grouped list owns the surface, outline, padding, and separators. Yaru
/// and Flutter continue to own editing behavior without painting a second
/// Material input surface inside the native desktop row.
InputDecorationThemeData busyMarkGroupedInputDecorationTheme(
  BuildContext context,
) {
  final theme = Theme.of(context);
  final labelColor = theme.colorScheme.onSurfaceVariant;
  final labelStyle = theme.textTheme.bodyMedium?.copyWith(color: labelColor);

  return theme.inputDecorationTheme.copyWith(
    filled: false,
    fillColor: Colors.transparent,
    hoverColor: Colors.transparent,
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    disabledBorder: InputBorder.none,
    errorBorder: InputBorder.none,
    focusedErrorBorder: InputBorder.none,
    errorMaxLines: 3,
    contentPadding: EdgeInsets.zero,
    labelStyle: labelStyle,
    floatingLabelStyle: labelStyle,
    floatingLabelBehavior: FloatingLabelBehavior.auto,
  );
}

InputDecoration busyMarkGroupedTextFieldDecoration(
  BuildContext context, {
  required String labelText,
  String? hintText,
  String? errorText,
  bool alignLabelWithHint = false,
}) {
  final decoration = InputDecoration(
    labelText: labelText,
    hintText: hintText,
    errorText: errorText,
    alignLabelWithHint: alignLabelWithHint,
  );
  final defaults = busyMarkGroupedInputDecorationTheme(context);
  final resolved = decoration.applyDefaults(defaults);
  if (errorText == null) {
    return resolved;
  }
  final errorLabelStyle = Theme.of(
    context,
  ).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error);
  return resolved.copyWith(
    labelStyle: errorLabelStyle,
    floatingLabelStyle: errorLabelStyle,
  );
}

/// A text entry hosted by the native grouped-list form surface.
///
/// The row owns the background, outline, padding, and separators while
/// [TextFormField] continues to own editing, validation, and focus behavior.
class BusyMarkGroupedTextEntry extends StatefulWidget {
  const BusyMarkGroupedTextEntry({
    super.key,
    required this.label,
    this.controller,
    this.initialValue,
    this.errorText,
    this.hintText,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.focusNode,
    this.contextMenuBuilder,
    this.expands = false,
    this.scrollController,
    this.undoController,
    this.textAlign = TextAlign.start,
    this.textAlignVertical,
    this.keyboardType,
    this.inputFormatters,
    this.minLines = 1,
    this.maxLines = 1,
    this.textInputAction,
    this.textDirection,
    this.textStyle,
    this.alignLabelWithHint = false,
    this.obscureText = false,
    this.enableSuggestions = true,
    this.autocorrect = true,
    this.trailing,
    this.onChanged,
    this.onSubmitted,
  }) : assert(controller == null || initialValue == null),
       assert(minLines == null || minLines > 0),
       assert(maxLines == null || minLines == null || maxLines >= minLines);

  final String label;
  final TextEditingController? controller;
  final String? initialValue;
  final String? errorText;
  final String? hintText;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final FocusNode? focusNode;
  final EditableTextContextMenuBuilder? contextMenuBuilder;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int? minLines;
  final int? maxLines;
  final bool expands;
  final ScrollController? scrollController;
  final UndoHistoryController? undoController;
  final TextAlign textAlign;
  final TextAlignVertical? textAlignVertical;
  final TextInputAction? textInputAction;
  final TextDirection? textDirection;
  final TextStyle? textStyle;
  final bool alignLabelWithHint;
  final bool obscureText;
  final bool enableSuggestions;
  final bool autocorrect;
  final Widget? trailing;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<BusyMarkGroupedTextEntry> createState() =>
      _BusyMarkGroupedTextEntryState();
}

class _BusyMarkGroupedTextEntryState extends State<BusyMarkGroupedTextEntry> {
  final _fieldKey = GlobalKey<FormFieldState<String>>();

  @override
  Widget build(BuildContext context) {
    final row = _buildRow(context);
    if (!widget.enabled || widget.onSubmitted == null) {
      return row;
    }
    // Linux physical key events are not always translated into the text-input
    // action that drives TextFormField.onFieldSubmitted. Keep that callback for
    // IME actions and bind the desktop Enter keys explicitly as well.
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter): _submit,
        const SingleActivator(LogicalKeyboardKey.numpadEnter): _submit,
      },
      child: row,
    );
  }

  Widget _buildRow(BuildContext context) {
    final field = TextFormField(
      key: _fieldKey,
      controller: widget.controller,
      initialValue: widget.initialValue,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      focusNode: widget.focusNode,
      contextMenuBuilder:
          widget.contextMenuBuilder ?? _busyMarkExistingTextMenu,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      minLines: widget.expands ? null : widget.minLines,
      expands: widget.expands,
      scrollController: widget.scrollController,
      undoController: widget.undoController,
      textAlign: widget.textAlign,
      textAlignVertical: widget.textAlignVertical,
      maxLines: widget.maxLines,
      textInputAction: widget.textInputAction,
      textDirection: widget.textDirection,
      obscureText: widget.obscureText,
      enableSuggestions: widget.enableSuggestions,
      autocorrect: widget.autocorrect,
      style: widget.textStyle,
      onChanged: widget.enabled ? widget.onChanged : null,
      onFieldSubmitted: widget.enabled ? widget.onSubmitted : null,
      decoration: busyMarkGroupedTextFieldDecoration(
        context,
        labelText: widget.label,
        hintText: widget.hintText,
        errorText: widget.errorText,
        alignLabelWithHint: widget.alignLabelWithHint,
      ),
    );
    if (widget.expands) {
      return BusyMarkGroupedSurface(
        child: Padding(
          padding: const EdgeInsets.all(BusyMarkSpacing.sm),
          child: Theme.of(context).platform == TargetPlatform.linux
              ? BusyMarkFocusIndicator(
                  enabled:
                      widget.enabled &&
                      YaruTheme.maybeOf(context)?.focusBorders != false,
                  editing: true,
                  child: field,
                )
              : field,
        ),
      );
    }
    return BusyMarkListTile.square(title: field, trailing: widget.trailing);
  }

  void _submit() {
    if (widget.controller?.value.composing.isValid == true &&
        !widget.controller!.value.composing.isCollapsed) {
      return;
    }
    final value =
        widget.controller?.text ??
        _fieldKey.currentState?.value ??
        widget.initialValue ??
        '';
    widget.onSubmitted?.call(value);
  }
}

class BusyMarkClamp extends StatelessWidget {
  const BusyMarkClamp({
    super.key,
    required this.child,
    this.maxWidth = 680,
    this.scrollable = true,
    this.center = true,
    this.padding = EdgeInsets.zero,
    this.margin = const EdgeInsets.all(BusyMarkSpacing.lg),
    this.controller,
  });

  final Widget child;
  final double maxWidth;
  final bool scrollable;
  final bool center;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final clamped = Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      margin: margin,
      padding: padding,
      child: child,
    );

    final body = center
        ? Align(alignment: Alignment.topCenter, child: clamped)
        : clamped;

    return scrollable
        ? SingleChildScrollView(controller: controller, child: body)
        : body;
  }
}

/// Semantic parent surfaces that can contain a grouped card.
enum BusyMarkSurfaceRole { window, view, sidebar, dialog, popover }

class BusyMarkSurfaceScope extends InheritedWidget {
  const BusyMarkSurfaceScope({
    super.key,
    required this.role,
    required super.child,
  });

  final BusyMarkSurfaceRole role;

  static BusyMarkSurfaceRole roleOf(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<BusyMarkSurfaceScope>()
            ?.role ??
        BusyMarkSurfaceRole.window;
  }

  @override
  bool updateShouldNotify(BusyMarkSurfaceScope oldWidget) {
    return role != oldWidget.role;
  }
}

Color busyMarkGroupedSurfaceColor(
  BuildContext context, {
  BusyMarkSurfaceRole? parentRole,
}) {
  final colors = BusyMarkSurfaceColors.of(context);
  final role = parentRole ?? BusyMarkSurfaceScope.roleOf(context);
  if (role == BusyMarkSurfaceRole.window) {
    return colors.card;
  }
  final parent = switch (role) {
    BusyMarkSurfaceRole.window => colors.window,
    BusyMarkSurfaceRole.view => colors.view,
    BusyMarkSurfaceRole.sidebar => colors.sidebar,
    BusyMarkSurfaceRole.dialog => colors.dialog,
    BusyMarkSurfaceRole.popover => colors.popover,
  };
  return Color.alphaBlend(colors.groupedSurface, parent);
}

class BusyMarkSurface extends StatelessWidget {
  const BusyMarkSurface({
    super.key,
    required this.child,
    this.filled = true,
    this.color,
    this.side,
    this.clipBehavior = Clip.antiAlias,
  });

  final Widget child;
  final bool filled;
  final Color? color;
  final BorderSide? side;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final cardTheme = CardTheme.of(context);
    final surfaceColors = BusyMarkSurfaceColors.of(context);
    final fallbackShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(BusyMarkRadius.lg),
    );
    final themedShape = cardTheme.shape;
    final ShapeBorder shape;
    if (themedShape is OutlinedBorder) {
      shape = side == null ? themedShape : themedShape.copyWith(side: side);
    } else if (themedShape != null && side == null) {
      shape = themedShape;
    } else {
      shape = fallbackShape.copyWith(side: side ?? BorderSide.none);
    }
    final surfaceColor = filled
        ? color ?? cardTheme.color ?? surfaceColors.card
        : Colors.transparent;
    if (filled) {
      final shadowShape = shape is OutlinedBorder
          ? shape.copyWith(side: BorderSide.none)
          : shape;
      return DecoratedBox(
        decoration: ShapeDecoration(
          shape: shadowShape,
          shadows: BusyMarkShadow.nativeCardShadowsFor(context),
        ),
        child: Card(
          margin: EdgeInsets.zero,
          semanticContainer: false,
          color: surfaceColor,
          shadowColor: Colors.transparent,
          shape: shape,
          clipBehavior: clipBehavior,
          child: child,
        ),
      );
    }
    return Material(
      color: Colors.transparent,
      elevation: 0,
      surfaceTintColor: cardTheme.surfaceTintColor ?? Colors.transparent,
      shape: shape,
      clipBehavior: clipBehavior,
      child: child,
    );
  }
}

/// The single semantic raised surface for grouped rows and cards.
class BusyMarkGroupedSurface extends StatelessWidget {
  const BusyMarkGroupedSurface({
    super.key,
    required this.child,
    this.clipBehavior = Clip.antiAlias,
    this.focused = false,
  });

  final Widget child;
  final Clip clipBehavior;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final highContrast = MediaQuery.highContrastOf(context);
    return BusyMarkSurface(
      color: busyMarkGroupedSurfaceColor(context),
      side: focused
          ? BorderSide(
              color: BusyMarkFocusStyle.color(
                Theme.of(context).colorScheme,
                highContrast: highContrast,
              ),
              width: BusyMarkStroke.focus,
            )
          : highContrast
          ? BorderSide(color: Theme.of(context).colorScheme.outline)
          : null,
      clipBehavior: clipBehavior,
      child: child,
    );
  }
}

/// Shared split-view sidebar surface and reading-direction boundary.
class BusyMarkSidebarSurface extends StatelessWidget {
  const BusyMarkSidebarSurface({
    super.key,
    required this.child,
    this.showEndBorder = true,
  });

  final Widget child;
  final bool showEndBorder;

  @override
  Widget build(BuildContext context) {
    final colors = BusyMarkSurfaceColors.of(context);
    return ColoredBox(
      color: colors.sidebar,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: !showEndBorder
              ? null
              : BorderDirectional(
                  end: BorderSide(
                    color: colors.sidebarBorder,
                    width: BusyMarkStroke.hairline,
                  ),
                ),
        ),
        child: child,
      ),
    );
  }
}

/// A GTK-style navigation list for a persistent desktop sidebar.
class BusyMarkSidebarNavigation extends StatelessWidget {
  const BusyMarkSidebarNavigation({
    super.key,
    required this.children,
    this.surfaceColor,
  });

  final List<Widget> children;
  final Color? surfaceColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = BusyMarkSurfaceColors.of(context);
    final masterDetailTheme = YaruMasterDetailTheme.of(context);

    return Theme(
      data: theme.copyWith(
        listTileTheme: theme.listTileTheme.copyWith(
          selectedColor: colors.foreground,
          selectedTileColor: Color.alphaBlend(
            colors.control,
            surfaceColor ?? colors.sidebar,
          ),
          tileColor: Colors.transparent,
          iconColor: colors.mutedForeground,
          textColor: colors.foreground,
          titleTextStyle: theme.textTheme.bodyMedium,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: BusyMarkSpacing.sm,
          ),
          horizontalTitleGap: BusyMarkSpacing.sm,
          minVerticalPadding: 0,
          minLeadingWidth: BusyMarkSizes.iconSm,
          minTileHeight: BusyMarkSizes.sidebarRowHeight,
          visualDensity: VisualDensity.standard,
          titleAlignment: ListTileTitleAlignment.center,
        ),
      ),
      child: ListView.separated(
        padding:
            masterDetailTheme.listPadding ??
            const EdgeInsets.symmetric(vertical: BusyMarkSpacing.sm),
        itemCount: children.length,
        itemBuilder: (context, index) => children[index],
        separatorBuilder: (context, index) => SizedBox(
          height: masterDetailTheme.tileSpacing ?? BusyMarkSpacing.xxs,
        ),
      ),
    );
  }
}

/// A selectable row for [BusyMarkSidebarNavigation].
class BusyMarkSidebarNavigationTile extends StatelessWidget {
  const BusyMarkSidebarNavigationTile({
    super.key,
    required this.selected,
    required this.leading,
    required this.title,
    required this.onTap,
  });

  final bool selected;
  final Widget leading;
  final Widget title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BusyMarkMasterTile(
      selected: selected,
      leading: IconTheme.merge(
        data: const IconThemeData(size: BusyMarkSizes.iconSm),
        child: leading,
      ),
      title: title,
      onTap: onTap,
    );
  }
}

typedef BusyMarkSidebarRecordMenuBuilder<T> =
    List<PopupMenuEntry<T>> Function(BuildContext context);

enum BusyMarkListRole { navigation, resource }

class _NavigationFocusForeground extends InheritedWidget {
  const _NavigationFocusForeground({required this.color, required super.child});

  final Color? color;

  static Color? of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_NavigationFocusForeground>()
      ?.color;

  @override
  bool updateShouldNotify(_NavigationFocusForeground oldWidget) =>
      color != oldWidget.color;
}

/// The interactive record surface used by persistent sidebar lists.
///
/// This is the shared form of the Recent-workspace row: a transparent rounded
/// surface with native hover treatment and, when supplied, one overflow and
/// context-menu action model. Callers can use the standard title/subtitle
/// identity layout or provide domain-specific [content].
/// Invokes an entry's existing native menu from a collection-owned focus node.
/// The target context must be the record's [BusyMarkSidebarRecordRow.geometryKey].
class BusyMarkSidebarContextMenuIntent extends Intent {
  const BusyMarkSidebarContextMenuIntent();
}

enum BusyMarkRecordDensity { standard, compact, comfortable }

class _TreePrefix extends StatelessWidget {
  const _TreePrefix({
    required this.depth,
    required this.expanded,
    required this.foreground,
    required this.onToggle,
  });
  final int depth;
  final bool? expanded;
  final Color foreground;
  final VoidCallback? onToggle;
  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    const expanderGap = BusyMarkSpacing.xs;
    const expanderWidth = BusyMarkSizes.sidebarTreeControl;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width:
              BusyMarkSizes.sidebarTreeDepthBase +
              depth * BusyMarkSizes.sidebarTreeDepthIndent,
        ),
        SizedBox.square(
          dimension: expanderWidth,
          child: expanded != null
              ? GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onToggle,
                  child: AnimatedRotation(
                    turns: expanded!
                        ? direction == TextDirection.rtl
                              ? -0.25
                              : 0.25
                        : 0,
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : BusyMarkMotion.sidebarExpand,
                    child: Icon(
                      BusyMarkGlyphs.collapsedTreeArrowFor(direction),
                      size: BusyMarkSizes.sidebarTreeArrow,
                      color: foreground,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        SizedBox(width: expanderGap),
      ],
    );
  }
}

class BusyMarkSidebarRecordRow<T> extends StatefulWidget {
  const BusyMarkSidebarRecordRow({
    super.key,
    required this.icon,
    required this.onTap,
    this.title,
    this.subtitle,
    this.pathSubtitle = false,
    this.content,
    this.role = BusyMarkListRole.resource,
    this.selected = false,
    this.compact = false,
    this.treeDepth,
    this.expanded,
    this.density,
    this.uniformLineHeight = false,
    this.focusNode,
    this.collectionFocusNode,
    this.autofocus = false,
    this.geometryKey,
    this.onFocusChange,
    this.trailing,
    this.onDoubleTap,
    this.semanticsLabel,
    this.tooltip,
    this.menuTooltip,
    this.menuItemsBuilder,
    this.onMenuSelected,
    this.onMenuOpening,
    this.menuSelectionForSession,
  }) : assert(
         (title == null) != (content == null),
         'Supply either the standard title or custom content.',
       ),
       assert(
         (menuItemsBuilder == null) ==
             (onMenuSelected == null && menuSelectionForSession == null),
         'Menu items and selection handling must be supplied together.',
       ),
       assert(
         menuItemsBuilder == null || menuTooltip != null,
         'Rows with a context menu need an accessible action description.',
       );

  final int? treeDepth;
  final bool? expanded;
  final IconData icon;
  final String? title;
  final String? subtitle;
  final bool pathSubtitle;
  final Widget? content;
  final BusyMarkListRole role;
  final bool selected, compact;
  final BusyMarkRecordDensity? density;

  /// Keeps the standard text lines the same height across fallback fonts.
  final bool uniformLineHeight;
  final FocusNode? focusNode;
  final FocusNode? collectionFocusNode;
  final bool autofocus;

  /// Optional measured anchor; the public row key remains its resource identity.
  final GlobalKey? geometryKey;
  final ValueChanged<bool>? onFocusChange;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;
  final String? semanticsLabel;
  final String? tooltip;
  final String? menuTooltip;
  final BusyMarkSidebarRecordMenuBuilder<T>? menuItemsBuilder;
  final ValueChanged<T>? onMenuSelected;
  final VoidCallback? onMenuOpening;

  /// Freezes this opening's targets independently of later row rebuilds.
  final ValueChanged<T> Function()? menuSelectionForSession;

  @override
  State<BusyMarkSidebarRecordRow<T>> createState() =>
      _BusyMarkSidebarRecordRowState<T>();
}

class _BusyMarkSidebarRecordRowState<T>
    extends State<BusyMarkSidebarRecordRow<T>> {
  final _rowKey = GlobalKey();
  late final FocusNode _rowFocusNode;
  var _contextMenuOpen = false;
  DateTime? _lastTapAt;
  NativeMenuSession? _menuSession;

  bool get _hasMenu =>
      widget.menuItemsBuilder != null &&
      (widget.onMenuSelected != null || widget.menuSelectionForSession != null);

  @override
  void initState() {
    super.initState();
    _rowFocusNode = FocusNode(debugLabel: 'BusyMark sidebar record row');
  }

  @override
  void dispose() {
    if (_menuSession case final session?) {
      unawaited(const NativeMenuService().dismiss(session));
    }
    _rowFocusNode.dispose();
    super.dispose();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    return handleBusyMarkContextMenuKey(
          event,
          _hasMenu ? () => unawaited(_showContextMenu()) : null,
        )
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  void _handleTap() {
    final onDoubleTap = widget.onDoubleTap;
    if (onDoubleTap == null) {
      widget.onTap?.call();
      return;
    }
    final now = DateTime.now();
    final previous = _lastTapAt;
    final doubleTap =
        previous != null && now.difference(previous) <= kDoubleTapTimeout;
    _lastTapAt = doubleTap ? null : now;
    widget.onTap?.call();
    if (doubleTap) onDoubleTap();
  }

  Future<void> _showContextMenu([Offset? position]) async {
    if (!_hasMenu || _contextMenuOpen) return;
    final rowContext = _rowKey.currentContext;
    if (rowContext == null) return;
    final items = widget.menuItemsBuilder!(rowContext);
    if (items.isEmpty) return;

    widget.onMenuOpening?.call();
    final onSelected =
        widget.menuSelectionForSession?.call() ?? widget.onMenuSelected!;
    setState(() => _contextMenuOpen = true);
    T? action;
    try {
      final session = _menuSession = NativeMenuSession();
      action = await showBusyMarkNativeContextMenu<T>(
        rowContext,
        position,
        items: items,
        session: session,
      );
    } finally {
      _menuSession = null;
      if (mounted) setState(() => _contextMenuOpen = false);
    }
    if (mounted && action != null) onSelected(action);
  }

  @override
  Widget build(BuildContext context) {
    final density =
        widget.density ??
        (widget.compact
            ? BusyMarkRecordDensity.compact
            : BusyMarkRecordDensity.standard);
    final comfortable = density == BusyMarkRecordDensity.comfortable;
    final vertical = comfortable
        ? BusyMarkSpacing.sm
        : density == BusyMarkRecordDensity.compact
        ? BusyMarkSpacing.xxs
        : BusyMarkSpacing.xs;
    final enabled = widget.onTap != null || _hasMenu;
    final row = KeyedSubtree(
      key: _rowKey,
      child: BusyMarkSidebarRowSurface(
        role: widget.role,
        focusNode: widget.focusNode ?? _rowFocusNode,
        collectionFocusNode: widget.collectionFocusNode,
        autofocus: widget.autofocus,
        enabled: enabled,
        clickable: enabled,
        selected: widget.selected,
        menuOpen: _contextMenuOpen,
        onKeyEvent: _handleKeyEvent,
        onFocusChange: widget.onFocusChange,
        onTap: widget.onTap == null ? null : _handleTap,
        onSecondaryTapUp: !_hasMenu
            ? null
            : (details) => unawaited(_showContextMenu(details.globalPosition)),
        child: Builder(
          builder: (context) => _buildContent(
            context,
            comfortable: comfortable,
            enabled: enabled,
            vertical: vertical,
          ),
        ),
      ),
    );
    final semanticRow = Semantics(
      container: true,
      selected: widget.role == BusyMarkListRole.navigation && !widget.selected
          ? null
          : widget.selected,
      expanded: widget.expanded,
      button: true,
      label: widget.semanticsLabel,
      enabled: enabled,
      customSemanticsActions: !_hasMenu
          ? null
          : {
              CustomSemanticsAction(
                label: widget.menuTooltip ?? context.l10n.actions,
              ): () =>
                  unawaited(_showContextMenu()),
            },
      onTap: widget.onTap == null ? null : _handleTap,
      child: row,
    );
    final tooltip = widget.tooltip;
    final presented = tooltip == null || tooltip.isEmpty
        ? semanticRow
        : BusyMarkTooltipStyle.wrap(
            context,
            message: _contextMenuOpen ? '' : tooltip,
            child: semanticRow,
          );
    final anchored = widget.geometryKey == null
        ? presented
        : KeyedSubtree(key: widget.geometryKey, child: presented);
    return Actions(
      actions: {
        if (_hasMenu)
          BusyMarkSidebarContextMenuIntent:
              CallbackAction<BusyMarkSidebarContextMenuIntent>(
                onInvoke: (_) {
                  unawaited(_showContextMenu());
                  return null;
                },
              ),
      },
      child: anchored,
    );
  }

  Widget _buildContent(
    BuildContext context, {
    required bool comfortable,
    required bool enabled,
    required double vertical,
  }) {
    final colors = BusyMarkSurfaceColors.of(context);
    final subtitle = widget.subtitle?.trim();
    final customContent = widget.content;
    final focusForeground = _NavigationFocusForeground.of(context);
    final foreground = enabled
        ? focusForeground ?? colors.foreground
        : colors.disabledForeground;
    final secondaryForeground = enabled
        ? focusForeground ?? colors.mutedForeground
        : colors.disabledForeground;
    final textTheme = Theme.of(context).textTheme;
    StrutStyle? strutFor(TextStyle? style) =>
        widget.uniformLineHeight && style != null
        ? StrutStyle.fromTextStyle(style, forceStrutHeight: true)
        : null;
    final content =
        customContent ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              strutStyle: strutFor(textTheme.bodyMedium),
            ),
            if (subtitle != null && subtitle.isNotEmpty) ...[
              const SizedBox(height: BusyMarkSpacing.xxs),
              DefaultTextStyle.merge(
                style: textTheme.bodySmall?.copyWith(
                  color: secondaryForeground,
                ),
                child: widget.pathSubtitle
                    ? BusyMarkPathLabel(path: subtitle)
                    : Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        strutStyle: strutFor(textTheme.bodySmall),
                      ),
              ),
            ],
          ],
        );
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: comfortable
            ? BusyMarkSizes.sidebarComfortableRecordHeight
            : 0,
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          widget.treeDepth != null
              ? 0
              : comfortable
              ? BusyMarkSpacing.md
              : BusyMarkSizes.sidebarTreeDepthBase,
          vertical,
          comfortable ? BusyMarkSpacing.md : BusyMarkSpacing.xs,
          vertical,
        ),
        child: Row(
          children: [
            if (widget.treeDepth case final depth?)
              _TreePrefix(
                depth: depth,
                expanded: widget.expanded,
                foreground: focusForeground ?? colors.mutedForeground,
                onToggle: widget.onTap,
              ),
            SizedBox.square(
              dimension: BusyMarkSizes.sidebarTreeControl,
              child: Icon(
                widget.icon,
                size: BusyMarkSizes.iconSm,
                color: secondaryForeground,
              ),
            ),
            SizedBox(
              width: comfortable ? BusyMarkSpacing.md : BusyMarkSpacing.sm,
            ),
            Expanded(
              child: DefaultTextStyle.merge(
                style: textTheme.bodyMedium?.copyWith(color: foreground),
                child: content,
              ),
            ),
            if (widget.trailing != null) widget.trailing!,
          ],
        ),
      ),
    );
  }
}

/// A native contextual information bar embedded in the surrounding layout.
///
/// This mirrors Libadwaita's banner pattern: the host decides when the banner
/// is revealed, while the banner owns semantic surface, typography, and
/// native action-control presentation without floating over content.
class BusyMarkBanner extends StatelessWidget {
  const BusyMarkBanner({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.suggestedAction = false,
    this.revealed = true,
  }) : assert(actionLabel != null || onAction == null);

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool suggestedAction;
  final bool revealed;

  @override
  Widget build(BuildContext context) {
    final colors = BusyMarkSurfaceColors.of(context);
    final actionLabel = this.actionLabel;
    final action = actionLabel == null
        ? null
        : suggestedAction
        ? BusyMarkPushButton.suggested(
            onPressed: onAction,
            child: Text(actionLabel),
          )
        : BusyMarkPushButton.standard(
            onPressed: onAction,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: BusyMarkSpacing.sm,
              ),
              visualDensity: VisualDensity.compact,
            ),
            child: Text(actionLabel),
          );
    final banner = Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.panel,
          border: Border(bottom: BorderSide(color: colors.divider)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: BusyMarkSpacing.md,
            vertical: BusyMarkSpacing.xs,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  softWrap: true,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: colors.foreground),
                  textAlign: TextAlign.start,
                ),
              ),
              if (action != null) ...[
                const SizedBox(width: BusyMarkSpacing.md),
                action,
              ],
            ],
          ),
        ),
      ),
    );
    final revealDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : BusyMarkMotion.bannerReveal;
    if (revealDuration == Duration.zero) {
      return ClipRect(child: revealed ? banner : const SizedBox.shrink());
    }
    return ClipRect(
      child: AnimatedSize(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.hardEdge,
        duration: revealDuration,
        reverseDuration: revealDuration,
        curve: BusyMarkMotion.bannerRevealCurve,
        child: revealed ? banner : const SizedBox.shrink(),
      ),
    );
  }
}

class BusyMarkGroupedList extends StatelessWidget {
  const BusyMarkGroupedList({
    super.key,
    this.title,
    this.description,
    required this.children,
    this.padding = const EdgeInsets.symmetric(horizontal: BusyMarkSpacing.xs),
    this.filled = false,
  });

  final String? title;
  final String? description;
  final List<Widget> children;
  final EdgeInsetsGeometry padding;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(
        top: title == null && (description == null || description!.isEmpty)
            ? BusyMarkSpacing.md
            : BusyMarkSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Padding(
              padding: padding,
              child: Semantics(
                header: true,
                child: Text(title!, style: busyMarkSectionHeaderStyle(context)),
              ),
            ),
            if (description != null && description!.isNotEmpty) ...[
              const SizedBox(height: BusyMarkSpacing.xs),
              Padding(
                padding: padding,
                child: Text(
                  description!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
            const SizedBox(height: BusyMarkSpacing.sm),
          ],
          _BusyMarkGroupedListSurface(filled: filled, children: children),
        ],
      ),
    );
  }
}

class _BusyMarkGroupedListSurface extends StatelessWidget {
  const _BusyMarkGroupedListSurface({
    required this.filled,
    required this.children,
  });

  final bool filled;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = BusyMarkSurfaceColors.of(context);
    final list = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < children.length; index++) ...[
          children[index],
          if (index < children.length - 1)
            Divider(height: 1, thickness: 1, color: colors.cardShade),
        ],
      ],
    );

    if (!filled) {
      return list;
    }

    return BusyMarkGroupedSurface(child: list);
  }
}

/// A single-selection row following the native AdwComboRow interaction model.
///
/// The complete row owns hover, focus, and activation. Menu presentation is
/// delegated to BusyMark's GTK menu bridge on Linux.
class BusyMarkComboRow<T> extends StatelessWidget {
  BusyMarkComboRow({
    super.key,
    required this.title,
    required List<T> values,
    required this.selected,
    required this.labelFor,
    required this.onSelected,
    this.subtitle,
    this.errorText,
    this.leading,
    this.enabled = true,
    this.tooltip,
    this.width = BusyMarkSizes.controlRowWidth,
  }) : values = List<T>.unmodifiable(values) {
    if (this.values.isEmpty) {
      throw ArgumentError.value(
        values,
        'values',
        'A combo row requires at least one value.',
      );
    }
    if (this.values.toSet().length != this.values.length) {
      throw ArgumentError.value(
        values,
        'values',
        'A combo row requires unique values.',
      );
    }
    if (!this.values.contains(selected)) {
      throw ArgumentError.value(
        selected,
        'selected',
        'The selected value must be present in values.',
      );
    }
    if (!width.isFinite || width <= 0) {
      throw ArgumentError.value(
        width,
        'width',
        'The maximum value width must be finite and positive.',
      );
    }
  }

  final String title;
  final List<T> values;
  final T selected;
  final String Function(T value) labelFor;
  final ValueChanged<T> onSelected;
  final String? subtitle;
  final String? errorText;
  final Widget? leading;
  final bool enabled;
  final String? tooltip;
  final double width;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final hasError = errorText?.isNotEmpty ?? false;
        final subtitleWidget = hasError
            ? Text(
                errorText!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              )
            : subtitle == null
            ? null
            : Text(subtitle!);
        final styledSubtitle = subtitleWidget == null
            ? null
            : _busyMarkGroupedRowSubtitle(
                context,
                subtitleWidget,
                enabled: enabled,
              );
        final availableWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : width + BusyMarkSpacing.md * 2;
        final maximumValueWidth =
            (availableWidth * BusyMarkFormLayout.comboInlineMaxFraction)
                .clamp(0.0, width)
                .toDouble();

        return BusyMarkMenuButton<int>(
          tooltip: tooltip ?? title,
          enabled: enabled,
          onSelected: (index) {
            final value = values[index];
            if (value != selected) {
              onSelected(value);
            }
          },
          items: [
            for (var index = 0; index < values.length; index++)
              BusyMarkPopupMenuItem<int>(
                value: index,
                label: labelFor(values[index]),
                checked: values[index] == selected,
                trailingCheck: true,
              ),
          ],
          triggerBuilder: (context, trigger) {
            final colors = BusyMarkSurfaceColors.of(context);
            final valueForeground = enabled
                ? colors.foreground
                : colors.disabledForeground;
            final value = ExcludeSemantics(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maximumValueWidth),
                child: DefaultTextStyle.merge(
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: valueForeground),
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color: valueForeground,
                      size: BusyMarkSizes.iconSm,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            labelFor(selected),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: BusyMarkSpacing.sm),
                        trigger.anchor(
                          child: const Icon(BusyMarkGlyphs.downArrow),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
            final row = BusyMarkListTile.square(
              leading: leading == null
                  ? null
                  : ExcludeSemantics(child: leading!),
              title: ExcludeSemantics(child: Text(title)),
              subtitle: styledSubtitle == null
                  ? null
                  : ExcludeSemantics(child: styledSubtitle),
              trailing: value,
              onTap: trigger.onPressed,
              focusNode: trigger.focusNode,
              hoverColor: busyMarkRowHoverColor(context),
              enabled: enabled,
            );
            final semanticRow = Semantics(
              container: true,
              button: true,
              enabled: enabled,
              expanded: trigger.isOpen,
              onTap: enabled ? trigger.onPressed : null,
              label: subtitle == null || subtitle!.isEmpty
                  ? title
                  : '$title, $subtitle',
              value: labelFor(selected),
              hint: hasError ? errorText : null,
              liveRegion: hasError,
              validationResult: hasError
                  ? ui.SemanticsValidationResult.invalid
                  : ui.SemanticsValidationResult.valid,
              child: ExcludeSemantics(child: row),
            );
            final statefulRow = ColoredBox(
              color: trigger.isOpen
                  ? busyMarkRowHoverColor(context)
                  : Colors.transparent,
              child: semanticRow,
            );
            final boundedRow = constraints.hasBoundedWidth
                ? statefulRow
                : SizedBox(width: availableWidth, child: statefulRow);
            return tooltip == null
                ? boundedRow
                : Tooltip(
                    message: tooltip!,
                    excludeFromSemantics: true,
                    child: boundedRow,
                  );
          },
        );
      },
    );
  }
}

typedef BusyMarkRowActivationCallback =
    void Function(BuildContext context, Offset? globalPosition);

class BusyMarkActionRow extends StatefulWidget {
  const BusyMarkActionRow({
    super.key,
    required this.title,
    this.subtitle,
    this.titleWidget,
    this.subtitleWidget,
    this.leading,
    this.trailing,
    this.onTap,
    this.onActivated,
    this.enabled = true,
    this.tooltip,
    this.destructive = false,
    this.autofocus = false,
    this.hoverColor,
  }) : assert(onTap == null || onActivated == null);

  final String title;
  final String? subtitle;
  final Widget? titleWidget;
  final Widget? subtitleWidget;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final BusyMarkRowActivationCallback? onActivated;
  final bool enabled;
  final String? tooltip;
  final bool destructive;
  final bool autofocus;
  final Color? hoverColor;

  @override
  State<BusyMarkActionRow> createState() => _BusyMarkActionRowState();
}

class _BusyMarkActionRowState extends State<BusyMarkActionRow> {
  int? _primaryPointer;
  Offset? _pointerDownPosition;

  @override
  void didUpdateWidget(covariant BusyMarkActionRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled || widget.onActivated == null) {
      _clearPointer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = BusyMarkSurfaceColors.of(context);
    final titleStyle = widget.destructive
        ? TextStyle(
            color: widget.enabled
                ? busyMarkDestructiveForeground(context)
                : colors.disabledForeground,
          )
        : null;
    final subtitle =
        widget.subtitleWidget ??
        (widget.subtitle == null || widget.subtitle!.isEmpty
            ? null
            : Text(
                widget.subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ));
    final hasAction = widget.onTap != null || widget.onActivated != null;
    final interactive = widget.enabled && hasAction;
    final row = BusyMarkListTile.square(
      leading: widget.leading,
      title:
          widget.titleWidget ??
          Text(
            widget.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: titleStyle,
          ),
      subtitle: subtitle == null
          ? null
          : _busyMarkGroupedRowSubtitle(
              context,
              subtitle,
              enabled: widget.enabled,
            ),
      trailing: widget.trailing,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      hoverColor: widget.hoverColor ?? busyMarkRowHoverColor(context),
      onTap: interactive ? _activate : null,
    );

    final trackedRow = widget.onActivated == null
        ? row
        : Listener(
            onPointerDown: widget.enabled ? _handlePointerDown : null,
            onPointerUp: widget.enabled ? _handlePointerUp : null,
            onPointerCancel: widget.enabled ? _handlePointerCancel : null,
            child: row,
          );

    final semanticRow = hasAction
        ? Semantics(button: true, enabled: widget.enabled, child: trackedRow)
        : trackedRow;
    if (widget.enabled || widget.tooltip == null) {
      return semanticRow;
    }

    return Tooltip(
      message: widget.tooltip!,
      child: Opacity(opacity: 0.6, child: IgnorePointer(child: semanticRow)),
    );
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (event.buttons != kPrimaryButton) {
      return;
    }
    _primaryPointer = event.pointer;
    _pointerDownPosition = event.position;
  }

  void _handlePointerUp(PointerUpEvent event) {
    if (_primaryPointer != event.pointer) {
      return;
    }
    final pointer = event.pointer;
    scheduleMicrotask(() {
      if (mounted && _primaryPointer == pointer) {
        _clearPointer();
      }
    });
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    if (_primaryPointer == event.pointer) {
      _clearPointer();
    }
  }

  void _activate() {
    final onActivated = widget.onActivated;
    if (onActivated == null) {
      widget.onTap?.call();
      return;
    }
    final globalPosition = _pointerDownPosition;
    _clearPointer();
    onActivated(context, globalPosition);
  }

  void _clearPointer() {
    _primaryPointer = null;
    _pointerDownPosition = null;
  }
}

/// A Yaru switch with Libadwaita-style state colors and no external halo.
class BusyMarkSwitch extends StatefulWidget {
  const BusyMarkSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.focusNode,
    this.autofocus = false,
    this.mouseCursor,
    this.onOffShapes,
    this.hasFocusBorder,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final FocusNode? focusNode;
  final bool autofocus;
  final MouseCursor? mouseCursor;
  final bool? onOffShapes;
  final bool? hasFocusBorder;

  @override
  State<BusyMarkSwitch> createState() => _BusyMarkSwitchState();
}

class _BusyMarkSwitchState extends State<BusyMarkSwitch> {
  bool _hovered = false;
  int? _pressedPointer;

  bool get _pressed => _pressedPointer != null;

  @override
  void didUpdateWidget(BusyMarkSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onChanged == null) {
      _pressedPointer = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inheritedSwitchTheme = YaruSwitchTheme.of(context);
    final checkedTrackColor = _busyMarkCheckedSwitchColor(
      theme.colorScheme.primary,
      brightness: theme.brightness,
      hovered: _hovered,
      pressed: _pressed,
    );

    final control = MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: Listener(
        onPointerDown: widget.onChanged == null ? null : _handlePointerDown,
        onPointerUp: widget.onChanged == null ? null : _handlePointerUp,
        onPointerCancel: widget.onChanged == null ? null : _handlePointerCancel,
        child: YaruSwitchTheme(
          data: inheritedSwitchTheme.copyWith(
            indicatorColor: const WidgetStatePropertyAll<Color?>(
              Colors.transparent,
            ),
          ),
          child: YaruSwitch(
            value: widget.value,
            onChanged: widget.onChanged,
            selectedColor: checkedTrackColor,
            focusNode: widget.focusNode,
            autofocus: widget.autofocus,
            mouseCursor: widget.mouseCursor,
            onOffShapes: widget.onOffShapes,
            hasFocusBorder: false,
          ),
        ),
      ),
    );
    return (widget.hasFocusBorder ??
            (YaruTheme.maybeOf(context)?.focusBorders != false))
        ? BusyMarkFocusIndicator(child: control)
        : control;
  }

  void _setHovered(bool hovered) {
    if (_hovered != hovered) {
      setState(() => _hovered = hovered);
    }
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (_pressedPointer != null || event.buttons != kPrimaryButton) {
      return;
    }
    setState(() => _pressedPointer = event.pointer);
  }

  void _handlePointerUp(PointerUpEvent event) {
    if (_pressedPointer == event.pointer) {
      setState(() => _pressedPointer = null);
    }
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    if (_pressedPointer == event.pointer) {
      setState(() => _pressedPointer = null);
    }
  }
}

Color _busyMarkCheckedSwitchColor(
  Color accent, {
  required Brightness brightness,
  required bool hovered,
  required bool pressed,
}) {
  final normalLightnessDelta = brightness == Brightness.light ? 0.05 : 0.0;
  final stateLightnessDelta = pressed ? -0.07 : (hovered ? 0.07 : 0.0);
  final hsl = HSLColor.fromColor(accent);
  return hsl
      .withLightness(
        (hsl.lightness + normalLightnessDelta + stateLightnessDelta).clamp(
          0.0,
          1.0,
        ),
      )
      .toColor();
}

class BusyMarkSwitchRow extends StatelessWidget {
  const BusyMarkSwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.leading,
    this.enabled = true,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget? leading;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final switchControl = BusyMarkSwitch(
      value: value,
      onChanged: enabled ? onChanged : null,
      hasFocusBorder: false,
    );
    return BusyMarkFocusIndicator(
      enabled: enabled && YaruTheme.maybeOf(context)?.focusBorders != false,
      child: YaruSwitchListTile(
        hasFocusBorder: false,
        value: value,
        onChanged: enabled ? onChanged : null,
        control: switchControl,
        secondary: leading,
        title: Text(title),
        subtitle: subtitle == null
            ? null
            : _busyMarkGroupedRowSubtitle(
                context,
                Text(subtitle!),
                enabled: enabled,
              ),
        shape: const RoundedRectangleBorder(),
        hoverColor: busyMarkRowHoverColor(context),
      ),
    );
  }
}

/// A Yaru radio button with GTK-style state colors and no external halo.
class BusyMarkRadioButton<T> extends StatefulWidget {
  const BusyMarkRadioButton({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    required this.title,
    this.subtitle,
    this.contentPadding,
    this.autofocus = false,
    this.focusNode,
    this.mouseCursor,
    this.hasFocusBorder,
  });

  final T value;
  final T? groupValue;
  final ValueChanged<T?>? onChanged;
  final Widget title;
  final Widget? subtitle;
  final EdgeInsetsGeometry? contentPadding;
  final bool autofocus;
  final FocusNode? focusNode;
  final MouseCursor? mouseCursor;
  final bool? hasFocusBorder;

  @override
  State<BusyMarkRadioButton<T>> createState() => _BusyMarkRadioButtonState<T>();
}

class _BusyMarkRadioButtonState<T> extends State<BusyMarkRadioButton<T>> {
  bool _hovered = false;
  int? _pressedPointer;

  bool get _pressed => _pressedPointer != null;

  @override
  void didUpdateWidget(BusyMarkRadioButton<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onChanged == null) {
      _pressedPointer = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inheritedRadioTheme = YaruRadioTheme.of(context);
    final checkedColor = _busyMarkCheckedRadioColor(
      theme.colorScheme.primary,
      brightness: theme.brightness,
      hovered: _hovered,
      pressed: _pressed,
    );

    final control = MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: Listener(
        onPointerDown: widget.onChanged == null ? null : _handlePointerDown,
        onPointerUp: widget.onChanged == null ? null : _handlePointerUp,
        onPointerCancel: widget.onChanged == null ? null : _handlePointerCancel,
        child: YaruRadioTheme(
          data: inheritedRadioTheme.copyWith(
            color: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return inheritedRadioTheme.color?.resolve(states);
              }
              if (states.contains(WidgetState.selected)) {
                return checkedColor;
              }
              return inheritedRadioTheme.color?.resolve(states);
            }),
            indicatorColor: const WidgetStatePropertyAll(Colors.transparent),
          ),
          child: YaruRadioButton<T>(
            value: widget.value,
            groupValue: widget.groupValue,
            onChanged: widget.onChanged,
            title: widget.title,
            subtitle: widget.subtitle,
            contentPadding: widget.contentPadding,
            autofocus: widget.autofocus,
            focusNode: widget.focusNode,
            mouseCursor: widget.mouseCursor,
            hasFocusBorder: false,
          ),
        ),
      ),
    );
    return (widget.hasFocusBorder ??
            (YaruTheme.maybeOf(context)?.focusBorders != false))
        ? BusyMarkFocusIndicator(child: control)
        : control;
  }

  void _setHovered(bool hovered) {
    if (_hovered != hovered) {
      setState(() => _hovered = hovered);
    }
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (_pressedPointer != null || event.buttons != kPrimaryButton) {
      return;
    }
    setState(() => _pressedPointer = event.pointer);
  }

  void _handlePointerUp(PointerUpEvent event) {
    if (_pressedPointer == event.pointer) {
      setState(() => _pressedPointer = null);
    }
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    if (_pressedPointer == event.pointer) {
      setState(() => _pressedPointer = null);
    }
  }
}

Color _busyMarkCheckedRadioColor(
  Color accent, {
  required Brightness brightness,
  required bool hovered,
  required bool pressed,
}) {
  final normalLightnessDelta = brightness == Brightness.light ? 0.05 : 0.0;
  final stateLightnessDelta = pressed ? -0.07 : (hovered ? 0.07 : 0.0);
  final hsl = HSLColor.fromColor(accent);
  return hsl
      .withLightness(
        (hsl.lightness + normalLightnessDelta + stateLightnessDelta).clamp(
          0.0,
          1.0,
        ),
      )
      .toColor();
}

class BusyMarkCheckbox extends StatelessWidget {
  const BusyMarkCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tooltip,
    this.tristate = false,
    this.label,
  });

  final String? label;
  final bool? value;
  final bool tristate;
  final String? tooltip;
  final ValueChanged<bool?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final Widget control = label == null
        ? YaruCheckbox(
            value: value,
            tristate: tristate,
            onChanged: onChanged,
            hasFocusBorder: false,
          )
        : YaruCheckButton(
            title: Text(label!),
            value: value,
            tristate: tristate,
            onChanged: onChanged,
            contentPadding: EdgeInsets.zero,
            hasFocusBorder: false,
          );
    final checkbox = YaruTheme.maybeOf(context)?.focusBorders == false
        ? control
        : BusyMarkFocusIndicator(child: control);
    final message = tooltip;
    if (message == null || message.isEmpty) {
      return checkbox;
    }
    return BusyMarkTooltipStyle.wrap(
      context,
      message: message,
      child: checkbox,
    );
  }
}

enum BusyMarkStatusKind { information, success, warning, error }

Color busyMarkStatusColor(BuildContext context, BusyMarkStatusKind kind) {
  final colors = YaruColors.of(context);
  return switch (kind) {
    BusyMarkStatusKind.information => colors.link,
    BusyMarkStatusKind.success => colors.success,
    BusyMarkStatusKind.warning => colors.warning,
    BusyMarkStatusKind.error => colors.error,
  };
}

class BusyMarkStatusBox extends StatelessWidget {
  const BusyMarkStatusBox({
    super.key,
    required this.message,
    this.kind = BusyMarkStatusKind.information,
  });

  final String message;
  final BusyMarkStatusKind kind;

  @override
  Widget build(BuildContext context) {
    return YaruInfoBox(
      yaruInfoType: switch (kind) {
        BusyMarkStatusKind.information => YaruInfoType.information,
        BusyMarkStatusKind.success => YaruInfoType.success,
        BusyMarkStatusKind.warning => YaruInfoType.warning,
        BusyMarkStatusKind.error => YaruInfoType.danger,
      },
      subtitle: Text(message),
    );
  }
}

Color busyMarkDialogSurfaceColor(BuildContext context) {
  return DialogTheme.of(context).backgroundColor ??
      BusyMarkSurfaceColors.of(context).dialog;
}

class BusyMarkEditorHeader extends StatelessWidget {
  const BusyMarkEditorHeader({
    super.key,
    required this.title,
    required this.cancelLabel,
    required this.saveLabel,
    required this.onCancel,
    required this.onSave,
    this.saving = false,
    this.cancelEnabled = true,
    this.cancelKey,
    this.saveKey,
  });

  final String title;
  final String cancelLabel;
  final String saveLabel;
  final VoidCallback onCancel;
  final VoidCallback? onSave;
  final bool saving;
  final bool cancelEnabled;
  final Key? cancelKey;
  final Key? saveKey;

  @override
  Widget build(BuildContext context) {
    final actionStyle = ButtonStyle(
      textStyle: WidgetStatePropertyAll(Theme.of(context).textTheme.titleSmall),
    );
    return Padding(
      padding: const EdgeInsets.all(BusyMarkSpacing.headerInset),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: BusyMarkPushButton.standard(
                key: cancelKey,
                onPressed: cancelEnabled ? onCancel : null,
                style: actionStyle,
                child: Text(cancelLabel, overflow: TextOverflow.ellipsis),
              ),
            ),
          ),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              heightFactor: 1,
              child: BusyMarkPushButton.suggested(
                key: saveKey,
                onPressed: onSave,
                style: actionStyle,
                child: saving
                    ? const ExcludeSemantics(
                        child: SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : Text(saveLabel, overflow: TextOverflow.ellipsis),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BusyMarkEditorScrollBody extends StatelessWidget {
  const BusyMarkEditorScrollBody({
    super.key,
    required this.child,
    this.maxWidth = 640,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return YaruScrollViewUndershoot.builder(
      endUndershoot: false,
      builder: (context, controller) => BusyMarkClamp(
        maxWidth: maxWidth,
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.fromLTRB(
          BusyMarkSpacing.lg,
          BusyMarkSpacing.headerInset,
          BusyMarkSpacing.lg,
          0,
        ),
        controller: controller,
        child: child,
      ),
    );
  }
}

class BusyMarkModalEditorScaffold extends StatelessWidget {
  const BusyMarkModalEditorScaffold({
    super.key,
    required this.title,
    required this.cancelLabel,
    required this.saveLabel,
    required this.onCancel,
    required this.onSave,
    required this.children,
    this.saving = false,
    this.cancelEnabled = true,
    this.contentMaxWidth = 640,
    this.cancelKey,
    this.saveKey,
  });

  final String title;
  final String cancelLabel;
  final String saveLabel;
  final VoidCallback onCancel;
  final VoidCallback? onSave;
  final bool saving;
  final bool cancelEnabled;
  final double contentMaxWidth;
  final List<Widget> children;
  final Key? cancelKey;
  final Key? saveKey;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BusyMarkEditorHeader(
            title: title,
            cancelLabel: cancelLabel,
            saveLabel: saveLabel,
            onCancel: onCancel,
            onSave: onSave,
            saving: saving,
            cancelEnabled: cancelEnabled,
            cancelKey: cancelKey,
            saveKey: saveKey,
          ),
          Flexible(
            child: BusyMarkEditorScrollBody(
              maxWidth: contentMaxWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BusyMarkDialogTitleBar extends StatelessWidget {
  const BusyMarkDialogTitleBar({
    super.key,
    this.title,
    this.centerTitle = true,
    this.leading,
    this.closeSemanticLabel,
    this.closable = true,
    this.showDividerInHighContrast = true,
  });

  final Widget? title;
  final bool centerTitle;
  final Widget? leading;
  final String? closeSemanticLabel;
  final bool closable;
  final bool showDividerInHighContrast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = BusyMarkSurfaceColors.of(context);
    final dialogSurface = busyMarkDialogSurfaceColor(context);
    return Theme(
      data: theme.copyWith(
        appBarTheme: theme.appBarTheme.copyWith(
          backgroundColor: dialogSurface,
          surfaceTintColor: dialogSurface,
          shadowColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
      ),
      child: YaruDialogTitleBar(
        leading: leading,
        title: title,
        centerTitle: centerTitle,
        isClosable: closable,
        isActive: true,
        backgroundColor: dialogSurface,
        border: showDividerInHighContrast && theme.colorScheme.isHighContrast
            ? BorderSide(color: colors.divider)
            : BorderSide.none,
        closeSemanticLabel:
            closeSemanticLabel ??
            MaterialLocalizations.of(context).closeButtonTooltip,
        onClose: (routeContext) async {
          if (ModalRoute.of(routeContext)?.isCurrent == true) {
            await Navigator.of(routeContext).maybePop();
          }
        },
        heroTag: null,
      ),
    );
  }
}

class BusyMarkDialogShell extends StatelessWidget {
  const BusyMarkDialogShell({
    super.key,
    required this.title,
    this.children = const [],
    this.body,
    this.expanded = false,
    this.maxWidth = BusyMarkSizes.dialog,
    this.header,
    this.footer,
    this.actions = const [],
    this.closable = true,
  });

  final String title;
  final List<Widget> children;
  final Widget? body;
  final bool expanded;
  final double maxWidth;
  final Widget? header;

  /// Content that stays visible between the scrollable body and the actions.
  final Widget? footer;
  final List<Widget> actions;
  final bool closable;

  @override
  Widget build(BuildContext context) {
    final dialogSurface = busyMarkDialogSurfaceColor(context);
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: BusyMarkSurfaceScope(
        role: BusyMarkSurfaceRole.dialog,
        child: Dialog(
          backgroundColor: dialogSurface,
          surfaceTintColor: dialogSurface,
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            width: maxWidth,
            height: expanded
                ? MediaQuery.sizeOf(context).height *
                      BusyMarkSizes.modalMaxHeightFraction
                : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header ??
                      BusyMarkDialogTitleBar(
                        title: Text(title),
                        closable: closable,
                      ),
                  if (expanded && body != null)
                    Expanded(child: body!)
                  else
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(BusyMarkSpacing.lg),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [if (body != null) body!, ...children],
                        ),
                      ),
                    ),
                  if (footer != null)
                    Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        BusyMarkSpacing.lg,
                        0,
                        BusyMarkSpacing.lg,
                        actions.isEmpty ? BusyMarkSpacing.lg : 0,
                      ),
                      child: footer,
                    ),
                  if (actions.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(BusyMarkSpacing.lg),
                      child: OverflowBar(
                        alignment: MainAxisAlignment.end,
                        overflowAlignment: OverflowBarAlignment.end,
                        spacing: BusyMarkSpacing.sm,
                        overflowSpacing: BusyMarkSpacing.sm,
                        children: actions,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Semantic desktop push-button roles backed by real Yaru-themed controls.
abstract final class BusyMarkPushButton {
  static TextButton flat({
    required BuildContext context,
    required Widget child,
    required VoidCallback? onPressed,
  }) => TextButton(
    onPressed: onPressed,
    style: ButtonStyle(
      foregroundColor: Theme.of(
        context,
      ).outlinedButtonTheme.style?.foregroundColor,
      iconColor: Theme.of(context).outlinedButtonTheme.style?.iconColor,
    ),
    child: child,
  );

  static FilledButton standard({
    required Widget child,
    required VoidCallback? onPressed,
    ButtonStyle? style,
    FocusNode? focusNode,
    bool autofocus = false,
    WidgetStatesController? statesController,
    Key? key,
  }) {
    return FilledButton(
      key: key,
      onPressed: onPressed,
      style: style,
      focusNode: focusNode,
      autofocus: autofocus,
      statesController: statesController,
      child: child,
    );
  }

  static FilledButton standardIcon({
    required Widget icon,
    required Widget label,
    required VoidCallback? onPressed,
    ButtonStyle? style,
    FocusNode? focusNode,
    bool autofocus = false,
    WidgetStatesController? statesController,
    Key? key,
  }) {
    return FilledButton.icon(
      key: key,
      onPressed: onPressed,
      style: style,
      focusNode: focusNode,
      autofocus: autofocus,
      statesController: statesController,
      icon: icon,
      label: label,
    );
  }

  static ElevatedButton suggested({
    required Widget child,
    required VoidCallback? onPressed,
    ButtonStyle? style,
    FocusNode? focusNode,
    bool autofocus = false,
    WidgetStatesController? statesController,
    Key? key,
  }) {
    return ElevatedButton(
      key: key,
      onPressed: onPressed,
      style: style,
      focusNode: focusNode,
      autofocus: autofocus,
      statesController: statesController,
      child: child,
    );
  }

  static ElevatedButton destructive({
    required BuildContext context,
    required Widget child,
    required VoidCallback? onPressed,
    ButtonStyle? style,
    FocusNode? focusNode,
    bool autofocus = false,
    WidgetStatesController? statesController,
    Key? key,
  }) {
    return ElevatedButton(
      key: key,
      onPressed: onPressed,
      style: _destructiveButtonStyle(context).merge(style),
      focusNode: focusNode,
      autofocus: autofocus,
      statesController: statesController,
      child: child,
    );
  }
}

// Public host names remain source-compatible for app trust/dialog integration;
// Git rendering and editing primitives have one shared implementation.
class BusyMarkDialogButton extends StatelessWidget {
  const BusyMarkDialogButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.suggested = false,
    this.destructive = false,
  }) : assert(!suggested || !destructive);

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool suggested;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final child = _BusyMarkDialogButtonContent(label: label, icon: icon);
    if (destructive) {
      return BusyMarkPushButton.destructive(
        context: context,
        onPressed: onPressed,
        child: child,
      );
    }
    if (suggested) {
      return BusyMarkPushButton.suggested(onPressed: onPressed, child: child);
    }
    return BusyMarkPushButton.standard(onPressed: onPressed, child: child);
  }
}

ButtonStyle _destructiveButtonStyle(BuildContext context) {
  final theme = Theme.of(context);
  final colors = BusyMarkSurfaceColors.of(context);
  Color? background(Set<WidgetState> states) =>
      states.contains(WidgetState.disabled)
      ? colors.disabledControl
      : BusyMarkDestructiveButtonStyle.background(theme);
  Color? foreground(Set<WidgetState> states) =>
      states.contains(WidgetState.disabled)
      ? colors.disabledForeground
      : BusyMarkDestructiveButtonStyle.foreground(theme);
  return ButtonStyle(
    backgroundColor: WidgetStateProperty.resolveWith(background),
    foregroundColor: WidgetStateProperty.resolveWith(foreground),
    iconColor: WidgetStateProperty.resolveWith(foreground),
  );
}

class _BusyMarkDialogButtonContent extends StatelessWidget {
  const _BusyMarkDialogButtonContent({required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final text = Text(label, maxLines: 1, overflow: TextOverflow.ellipsis);
    final icon = this.icon;
    if (icon == null) {
      return Center(widthFactor: 1, child: text);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: BusyMarkSizes.iconSm),
        const SizedBox(width: BusyMarkSpacing.sm),
        Flexible(child: text),
      ],
    );
  }
}

class BusyMarkFloatingTextEntryGroup extends StatelessWidget {
  const BusyMarkFloatingTextEntryGroup({super.key, required this.children})
    : assert(children.length > 1);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < children.length; index++) ...[
            if (index > 0) const SizedBox(height: BusyMarkSpacing.sm),
            children[index],
          ],
        ],
      ),
    );
  }
}

class BusyMarkFloatingTextEntry extends StatelessWidget {
  const BusyMarkFloatingTextEntry({
    super.key,
    required this.label,
    required this.controller,
    this.errorText,
    this.hintText,
    this.enabled = true,
    this.autofocus = false,
    this.keyboardType,
    this.minLines = 1,
    this.maxLines = 1,
    this.textInputAction,
    this.textDirection,
    this.textStyle,
    this.onSubmitted,
  }) : assert(minLines > 0),
       assert(maxLines >= minLines);

  final String label;
  final TextEditingController controller;
  final String? errorText;
  final String? hintText;
  final bool enabled;
  final bool autofocus;
  final TextInputType? keyboardType;
  final int minLines;
  final int maxLines;
  final TextInputAction? textInputAction;
  final TextDirection? textDirection;
  final TextStyle? textStyle;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      autofocus: autofocus,
      keyboardType: keyboardType,
      minLines: minLines,
      maxLines: maxLines,
      textInputAction: textInputAction,
      textDirection: textDirection,
      style: textStyle,
      onFieldSubmitted: enabled ? onSubmitted : null,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        errorText: errorText,
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: BusyMarkInsets.sectionLabel,
      child: Text(text, style: busyMarkSectionHeaderStyle(context)),
    );
  }
}

typedef BusyMarkSidebarTreeMenuRequest =
    void Function(BuildContext anchorContext, Offset globalPosition);

class BusyMarkSidebarRowSurface extends StatefulWidget {
  const BusyMarkSidebarRowSurface({
    super.key,
    required this.child,
    required this.enabled,
    required this.clickable,
    this.role = BusyMarkListRole.resource,
    this.selected = false,
    this.menuOpen = false,
    this.focusNode,
    this.collectionFocusNode,
    this.autofocus = false,
    this.onKeyEvent,
    this.onTap,
    this.onDoubleTap,
    this.onSecondaryTapUp,
    this.onHoverChanged,
    this.onFocusChange,
  });

  final Widget child;
  final bool enabled;
  final bool clickable;
  final BusyMarkListRole role;
  final bool selected;
  final bool menuOpen;
  final FocusNode? focusNode;

  /// The collection's focus node, supplied only by the current cursor row.
  final FocusNode? collectionFocusNode;
  final bool autofocus;
  final FocusOnKeyEventCallback? onKeyEvent;
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;
  final GestureTapUpCallback? onSecondaryTapUp;
  final ValueChanged<bool>? onHoverChanged;
  final ValueChanged<bool>? onFocusChange;

  @override
  State<BusyMarkSidebarRowSurface> createState() =>
      BusyMarkSidebarRowSurfaceState();
}

class BusyMarkSidebarRowSurfaceState extends State<BusyMarkSidebarRowSurface> {
  FocusNode? _ownedFocusNode;
  var _hovered = false;
  var _pressed = false;
  var _focused = false;

  FocusNode get _focusNode =>
      widget.focusNode ??
      (_ownedFocusNode ??= FocusNode(debugLabel: 'BusyMark sidebar row'));

  @override
  void dispose() {
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (Theme.of(context).platform == TargetPlatform.linux &&
        !node.hasPrimaryFocus) {
      return KeyEventResult.ignored;
    }
    final result = widget.onKeyEvent?.call(node, event);
    if (result != null && result != KeyEventResult.ignored) return result;
    if (widget.enabled &&
        widget.clickable &&
        event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.space)) {
      widget.onTap?.call();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _hover(bool hovered) {
    if (_hovered != hovered || !hovered && _pressed) {
      setState(() {
        _hovered = hovered;
        if (!hovered) _pressed = false;
      });
    }
    widget.onHoverChanged?.call(hovered);
  }

  void _focus(bool focused) {
    if (_focused != focused) setState(() => _focused = focused);
    widget.onFocusChange?.call(focused);
  }

  Color _background(BuildContext context) {
    final colors = BusyMarkSurfaceColors.of(context);
    final interactive = widget.enabled && widget.clickable;
    if (Theme.of(context).platform != TargetPlatform.linux) {
      if (widget.selected || widget.menuOpen) {
        return busyMarkSelectedBackground(context);
      }
      if (interactive && _pressed) return colors.controlActive;
      if (interactive && (_hovered || _focused)) {
        return busyMarkRowHoverColor(context);
      }
      return Colors.transparent;
    }
    final selection = widget.selected ? colors.control : Colors.transparent;
    final hover = widget.role == BusyMarkListRole.navigation
        ? colors.controlHover
        : Theme.of(context).hoverColor;
    final overlay = !interactive
        ? Colors.transparent
        : _pressed
        ? colors.controlActive
        : _hovered || widget.menuOpen
        ? hover
        : Colors.transparent;
    return Color.alphaBlend(overlay, selection);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final linux = theme.platform == TargetPlatform.linux;
    final navigation = linux && widget.role == BusyMarkListRole.navigation;
    final focusVisible = YaruTheme.maybeOf(context)?.focusBorders != false;
    final radius = BorderRadius.circular(
      linux ? kYaruButtonRadius : BusyMarkRadius.md,
    );
    final child = ClipRRect(
      borderRadius: radius,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: BusyMarkSizes.sidebarTreeRowHeight,
        ),
        child: widget.child,
      ),
    );
    Widget paintRow(BuildContext context, bool keyboardFocus, Widget child) {
      final scheme = theme.colorScheme;
      var background = _background(context);
      if (navigation) {
        final colors = BusyMarkSurfaceColors.of(context);
        final foreground = keyboardFocus ? scheme.onInverseSurface : null;
        if (keyboardFocus) {
          background = BusyMarkFocusStyle.navigationFill(
            scheme,
            sidebar: colors.sidebar,
            selected: Color.alphaBlend(colors.control, colors.sidebar),
          );
        }
        child = _NavigationFocusForeground(
          color: foreground,
          child: DefaultTextStyle.merge(
            style: TextStyle(color: foreground),
            child: IconTheme.merge(
              data: IconThemeData(color: foreground),
              child: child,
            ),
          ),
        );
      }
      return DecoratedBox(
        decoration: BoxDecoration(color: background, borderRadius: radius),
        child: child,
      );
    }

    final row = navigation
        ? BusyMarkFocusIndicator.fill(
            focusNode: _focusNode,
            enabled: focusVisible && widget.enabled && widget.clickable,
            builder: paintRow,
            child: child,
          )
        : paintRow(context, false, child);
    final surface = MouseRegion(
      cursor: widget.enabled && widget.clickable
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => _hover(true),
      onExit: (_) => _hover(false),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: BusyMarkStroke.hairline),
        child: Focus(
          focusNode: _focusNode,
          autofocus: widget.autofocus,
          canRequestFocus: widget.enabled && widget.clickable,
          onKeyEvent: _handleKeyEvent,
          onFocusChange: _focus,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.enabled && widget.onTap != null
                ? () {
                    if (widget.clickable) _focusNode.requestFocus();
                    widget.onTap?.call();
                  }
                : null,
            onDoubleTap: widget.enabled ? widget.onDoubleTap : null,
            onSecondaryTapUp: widget.enabled && widget.onSecondaryTapUp != null
                ? (details) {
                    if (widget.clickable) _focusNode.requestFocus();
                    widget.onSecondaryTapUp!(details);
                  }
                : null,
            onTapDown: widget.enabled && widget.clickable
                ? (_) {
                    if (!_pressed) setState(() => _pressed = true);
                  }
                : null,
            onTapUp: widget.enabled && widget.clickable
                ? (_) {
                    if (_pressed) setState(() => _pressed = false);
                  }
                : null,
            onTapCancel: widget.enabled && widget.clickable
                ? () {
                    if (_pressed) setState(() => _pressed = false);
                  }
                : null,
            child: row,
          ),
        ),
      ),
    );
    return !navigation && focusVisible && widget.clickable
        ? BusyMarkFocusIndicator(
            borderRadius: radius,
            borderStrokeAlign: BorderSide.strokeAlignInside,
            enabled: widget.enabled,
            focusNode: linux ? _focusNode : null,
            collectionFocusNode: linux ? widget.collectionFocusNode : null,
            child: surface,
          )
        : surface;
  }
}

class BusyMarkSidebarTreeRow extends StatefulWidget {
  const BusyMarkSidebarTreeRow({
    super.key,
    required this.title,
    required this.depth,
    this.icon,
    this.leading,
    this.trailing,
    this.tooltip,
    this.focusNode,
    this.collectionFocusNode,
    this.role = BusyMarkListRole.resource,
    this.traverseWithArrows = false,
    this.onFocusChange,
    this.hasChildren = false,
    this.onNavigationKeyEvent,
    this.expanded = false,
    this.selected = false,
    this.enabled = true,
    this.muted = false,
    this.separateTrailingAction = false,
    this.leadingExtent = BusyMarkSizes.sidebarTreeControl,
    this.gitDecoration,
    this.titleStyle,
    this.onToggle,
    this.onTap,
    this.onDoubleTap,
    this.onMenuRequested,
    this.onSecondaryTapUp,
  });

  final String title;
  final int depth;
  final IconData? icon;
  final Widget? leading;
  final Widget? trailing;
  final String? tooltip;
  final FocusNode? focusNode;
  final FocusNode? collectionFocusNode;
  final BusyMarkListRole role;
  final bool traverseWithArrows;
  final ValueChanged<bool>? onFocusChange;

  /// Owners can keep selection and reveal policy instead of generic traversal.
  final FocusOnKeyEventCallback? onNavigationKeyEvent;
  final bool hasChildren;
  final bool expanded;
  final bool selected;
  final bool enabled;
  final bool muted;

  /// A sibling action column outside the native selection/activation surface.
  final bool separateTrailingAction;
  final double leadingExtent;
  final shared.GitTreeDecoration? gitDecoration;
  final TextStyle? titleStyle;
  final VoidCallback? onToggle;
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;
  final BusyMarkSidebarTreeMenuRequest? onMenuRequested;
  final GestureTapUpCallback? onSecondaryTapUp;

  @override
  State<BusyMarkSidebarTreeRow> createState() => BusyMarkSidebarTreeRowState();
}

class BusyMarkSidebarTreeRowState extends State<BusyMarkSidebarTreeRow> {
  void showMenuFromKeyboard() {
    final onMenuRequested = widget.onMenuRequested;
    if (!widget.enabled || onMenuRequested == null) {
      return;
    }
    onMenuRequested(context, _busyMarkSidebarTreeMenuAnchor(context));
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    final navigation = widget.enabled
        ? widget.onNavigationKeyEvent?.call(node, event)
        : null;
    if (navigation != null && navigation != KeyEventResult.ignored) {
      return navigation;
    }
    if (widget.enabled && event is KeyDownEvent) {
      final rtl = Directionality.of(context) == TextDirection.rtl;
      final expand = rtl
          ? LogicalKeyboardKey.arrowLeft
          : LogicalKeyboardKey.arrowRight;
      final collapse = rtl
          ? LogicalKeyboardKey.arrowRight
          : LogicalKeyboardKey.arrowLeft;
      if (widget.hasChildren &&
          ((event.logicalKey == expand && !widget.expanded) ||
              (event.logicalKey == collapse && widget.expanded))) {
        widget.onToggle?.call();
        return KeyEventResult.handled;
      }
      if (widget.traverseWithArrows &&
          event.logicalKey == LogicalKeyboardKey.arrowDown) {
        node.nextFocus();
        return KeyEventResult.handled;
      }
      if (widget.traverseWithArrows &&
          event.logicalKey == LogicalKeyboardKey.arrowUp) {
        node.previousFocus();
        return KeyEventResult.handled;
      }
    }
    return handleBusyMarkContextMenuKey(
          event,
          widget.enabled && widget.onMenuRequested != null
              ? showMenuFromKeyboard
              : null,
        )
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final clickable =
        widget.enabled &&
        (widget.onTap != null || widget.onMenuRequested != null);
    final surface = BusyMarkSidebarRowSurface(
      role: widget.role,
      focusNode: widget.focusNode,
      collectionFocusNode: widget.collectionFocusNode,
      enabled: widget.enabled,
      clickable: clickable,
      selected: widget.selected,
      onKeyEvent: _handleKeyEvent,
      onTap: widget.onTap,
      onDoubleTap: widget.onDoubleTap,
      onSecondaryTapUp:
          widget.onSecondaryTapUp ??
          (widget.onMenuRequested == null
              ? null
              : (details) =>
                    widget.onMenuRequested!(context, details.globalPosition)),
      onFocusChange: widget.onFocusChange,
      child: Builder(builder: _buildContent),
    );
    final row = widget.separateTrailingAction && widget.trailing != null
        ? Row(
            children: [
              Expanded(child: surface),
              const SizedBox(width: BusyMarkSpacing.xs),
              SizedBox(width: BusyMarkSizes.iconButton, child: widget.trailing),
              const SizedBox(width: BusyMarkSpacing.xs),
            ],
          )
        : surface;
    return Semantics(
      selected: widget.selected,
      customSemanticsActions: !widget.enabled || widget.onMenuRequested == null
          ? null
          : {
              CustomSemanticsAction(label: context.l10n.actions):
                  showMenuFromKeyboard,
            },
      expanded: widget.hasChildren ? widget.expanded : null,
      enabled: widget.enabled,
      child: widget.tooltip == null || widget.tooltip!.isEmpty
          ? row
          : BusyMarkTooltipStyle.wrap(
              context,
              message: widget.tooltip!,
              child: row,
            ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final colors = BusyMarkSurfaceColors.of(context);
    final focusForeground = _NavigationFocusForeground.of(context);
    final gitStyle = widget.gitDecoration == null
        ? null
        : shared.gitTreeDecorationStyle(
            context,
            widget.gitDecoration!,
            selected: widget.selected,
          );
    final vcsForeground = gitStyle?.color;
    final foreground = !widget.enabled || widget.muted
        ? colors.disabledForeground
        : focusForeground ??
              vcsForeground ??
              (widget.selected ? colors.foreground : colors.mutedForeground);
    final titleColor = !widget.enabled || widget.muted
        ? colors.disabledForeground
        : focusForeground ?? vcsForeground ?? colors.foreground;
    final titleStyle = Theme.of(
      context,
    ).textTheme.bodyMedium?.merge(gitStyle).copyWith(color: titleColor);
    return Row(
      children: [
        _TreePrefix(
          depth: widget.depth,
          expanded: widget.hasChildren ? widget.expanded : null,
          foreground: foreground,
          onToggle: widget.enabled ? widget.onToggle ?? widget.onTap : null,
        ),
        if (widget.leading != null || widget.icon != null) ...[
          SizedBox.square(
            dimension: widget.leadingExtent,
            child: Center(
              child:
                  widget.leading ??
                  Icon(
                    widget.icon,
                    size: BusyMarkSizes.iconSm,
                    color: foreground,
                  ),
            ),
          ),
          const SizedBox(width: BusyMarkSpacing.sm),
        ],
        Expanded(
          child: Text(
            widget.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:
                widget.titleStyle?.copyWith(color: focusForeground) ??
                titleStyle,
          ),
        ),
        if (widget.trailing != null && !widget.separateTrailingAction)
          widget.trailing!,
        const SizedBox(width: BusyMarkSpacing.xs),
      ],
    );
  }
}

Offset _busyMarkSidebarTreeMenuAnchor(BuildContext context) {
  final renderObject = context.findRenderObject();
  if (renderObject is! RenderBox || !renderObject.hasSize) {
    return Offset.zero;
  }
  final direction = Directionality.of(context);
  return renderObject.localToGlobal(
    Offset(
      direction == TextDirection.rtl ? renderObject.size.width : 0,
      renderObject.size.height,
    ),
  );
}

Widget _busyMarkExistingTextMenu(
  BuildContext context,
  EditableTextState editable,
) => AdaptiveTextSelectionToolbar.editableText(editableTextState: editable);

class BusyMarkSidebarHeader extends StatelessWidget {
  const BusyMarkSidebarHeader({
    super.key,
    required this.title,
    this.contextLine,
    this.actions = const [],
    this.leading,
    this.padding = BusyMarkInsets.sidebarViewHeader,
  });
  final String title;
  final Widget? contextLine, leading;
  final List<Widget> actions;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      child: Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: BusyMarkSizes.iconButton,
              ),
              child: Row(
                children: [
                  if (leading != null) ...[
                    IconTheme.merge(
                      data: const IconThemeData(size: BusyMarkSizes.iconSm),
                      child: leading!,
                    ),
                    const SizedBox(width: BusyMarkSpacing.sm),
                  ],
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  for (final action in actions) ...[
                    const SizedBox(width: BusyMarkSpacing.xs),
                    action,
                  ],
                ],
              ),
            ),
            if (contextLine != null) ...[
              const SizedBox(height: BusyMarkSpacing.xs),
              DefaultTextStyle.merge(
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                child: contextLine!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Existing Yaru grouped-row geometry with the common first-party focus policy.
/// This is for form/action rows; sidebar records retain their native surface.
class BusyMarkListTile extends StatefulWidget {
  const BusyMarkListTile.square({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.focusNode,
    this.onFocusChange,
    this.enabled = true,
    this.autofocus = false,
    this.hoverColor,
    this.contentPadding,
    this.verticalGap = BusyMarkSpacing.sm,
    this.horizontalGap = BusyMarkSpacing.md,
    this.centerTitle = false,
    this.mouseCursor,
    this.enableFeedback = true,
    this.customBorder,
  });
  final Widget title;
  final Widget? subtitle, leading, trailing;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final ValueChanged<bool>? onFocusChange;
  final bool enabled, autofocus, centerTitle, enableFeedback;
  final Color? hoverColor;
  final EdgeInsetsGeometry? contentPadding;
  final double verticalGap, horizontalGap;
  final MouseCursor? mouseCursor;
  final ShapeBorder? customBorder;

  @override
  State<BusyMarkListTile> createState() => _BusyMarkListTileState();
}

class _BusyMarkListTileState extends State<BusyMarkListTile> {
  FocusNode? _ownedFocusNode;

  @override
  void dispose() {
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final linux = Theme.of(context).platform == TargetPlatform.linux;
    final borders = YaruTheme.maybeOf(context)?.focusBorders != false;
    final field = widget.title;
    final editing = field is TextField || field is TextFormField;
    final fieldOwnsBorder =
        field is TextField &&
        field.decoration?.focusedBorder != InputBorder.none;
    final focusNode =
        widget.focusNode ??
        (linux && widget.onTap != null
            ? _ownedFocusNode ??= FocusNode(debugLabel: 'BusyMark action row')
            : null);
    final control = YaruListTile.square(
      title:
          linux &&
              borders &&
              editing &&
              !fieldOwnsBorder &&
              widget.onTap == null
          ? BusyMarkFocusIndicator(editing: true, child: field)
          : field,
      subtitle: widget.subtitle,
      leading: widget.leading,
      trailing: widget.trailing,
      onTap: widget.onTap,
      focusNode: focusNode,
      onFocusChange: widget.onFocusChange,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      hoverColor: widget.hoverColor,
      contentPadding: widget.contentPadding,
      verticalGap: widget.verticalGap,
      horizontalGap: widget.horizontalGap,
      centerTitle: widget.centerTitle,
      mouseCursor: widget.mouseCursor,
      enableFeedback: widget.enableFeedback,
      customBorder: widget.customBorder,
      hasFocusBorder: false,
    );
    return !borders || widget.onTap == null && (linux || fieldOwnsBorder)
        ? control
        : BusyMarkFocusIndicator(
            borderRadius: BorderRadius.circular(
              linux ? kYaruButtonRadius : BusyMarkRadius.md,
            ),
            enabled: widget.enabled,
            editing: !linux && editing,
            focusNode: linux ? focusNode : null,
            child: control,
          );
  }
}

class BusyMarkMasterTile extends StatelessWidget {
  const BusyMarkMasterTile({
    super.key,
    required this.title,
    this.selected,
    this.leading,
    this.subtitle,
    this.trailing,
    this.onTap,
  });
  final Widget? title, leading, subtitle, trailing;
  final bool? selected;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final scope = YaruMasterTileScope.maybeOf(context);
    final isSelected = selected ?? scope?.selected ?? false;
    final action = onTap ?? scope?.onTap;
    final child = Theme.of(context).platform == TargetPlatform.linux
        ? MergeSemantics(
            child: BusyMarkSidebarRowSurface(
              role: BusyMarkListRole.navigation,
              enabled: true,
              clickable: action != null,
              selected: isSelected,
              onTap: action,
              child: Material(
                type: MaterialType.transparency,
                child: Builder(
                  builder: (context) {
                    final foreground = _NavigationFocusForeground.of(context);
                    return ListTile(
                      textColor: foreground,
                      iconColor: foreground,
                      leading: leading,
                      // Expose the tile label and the row's activation as
                      // one button.
                      title: Semantics(
                        button: action != null,
                        selected: isSelected,
                        child: title,
                      ),
                      subtitle: subtitle,
                      trailing: trailing,
                    );
                  },
                ),
              ),
            ),
          )
        : BusyMarkFocusIndicator(
            borderRadius: BorderRadius.circular(BusyMarkRadius.headerButton),
            enabled: YaruTheme.maybeOf(context)?.focusBorders != false,
            child: YaruMasterTile(
              title: title,
              subtitle: subtitle,
              leading: leading,
              trailing: trailing,
              selected: selected,
              onTap: onTap,
              padding: EdgeInsets.zero,
              hasFocusBorder: false,
            ),
          );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: BusyMarkSpacing.sm),
      child: child,
    );
  }
}

class BusyMarkCheckboxListTile extends StatelessWidget {
  const BusyMarkCheckboxListTile({
    super.key,
    required this.value,
    required this.onChanged,
    this.title,
    this.subtitle,
    this.shape,
    this.tristate = false,
  });
  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final Widget? title, subtitle;
  final ShapeBorder? shape;
  final bool tristate;
  @override
  Widget build(BuildContext context) => BusyMarkFocusIndicator(
    enabled:
        YaruTheme.maybeOf(context)?.focusBorders != false && onChanged != null,
    child: YaruCheckboxListTile(
      value: value,
      onChanged: onChanged,
      title: title,
      subtitle: subtitle,
      shape: shape,
      tristate: tristate,
      hasFocusBorder: false,
    ),
  );
}
