import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/busymark_design.dart';
import '../app/busymark_glyphs.dart';
import '../app/command_registry.dart';
import '../clipboard/clipboard_insertion.dart';

BusyMarkPasteMode? editorPasteShortcut(
  BusyMarkCommandRegistry commands,
  KeyEvent event,
  HardwareKeyboard keyboard,
) {
  if (commands.shortcutAccepts(
    BusyMarkCommandIds.textPastePlainText,
    event,
    keyboard,
  )) {
    return BusyMarkPasteMode.plainText;
  }
  return commands.shortcutAccepts(BusyMarkCommandIds.textPaste, event, keyboard)
      ? BusyMarkPasteMode.normal
      : null;
}

@immutable
class BusyMarkEditorTextPasteAvailability {
  const BusyMarkEditorTextPasteAvailability({
    required this.normal,
    required this.plainText,
  });

  static const unavailable = BusyMarkEditorTextPasteAvailability(
    normal: false,
    plainText: false,
  );

  final bool normal;
  final bool plainText;
}

typedef BusyMarkEditorTextPasteAvailabilityReader =
    Future<BusyMarkEditorTextPasteAvailability> Function();

@immutable
class BusyMarkEditorSpellingMenuItem {
  const BusyMarkEditorSpellingMenuItem({
    required this.label,
    required this.onSelected,
    this.enabled = true,
    this.suggestion = false,
    this.checked = false,
    this.mutuallyExclusive = false,
  }) : children = const [],
       divider = false;

  const BusyMarkEditorSpellingMenuItem.submenu({
    required this.label,
    required this.children,
    this.enabled = true,
  }) : onSelected = null,
       suggestion = false,
       checked = false,
       mutuallyExclusive = false,
       divider = false;

  const BusyMarkEditorSpellingMenuItem.divider()
    : label = '',
      onSelected = null,
      enabled = false,
      suggestion = false,
      checked = false,
      mutuallyExclusive = false,
      children = const [],
      divider = true;

  final String label;
  final VoidCallback? onSelected;
  final bool enabled;
  final bool suggestion;
  final bool checked;
  final bool mutuallyExclusive;
  final List<BusyMarkEditorSpellingMenuItem> children;
  final bool divider;
}

typedef BusyMarkEditorSpellingMenuReader =
    Future<List<BusyMarkEditorSpellingMenuItem>> Function(int offset);

typedef BusyMarkReadAloudSelection =
    Future<VoidCallback?> Function(TextSelection selection);

Widget buildBusyMarkEditorTextContextMenu(
  BuildContext context,
  EditableTextState editableTextState, {
  required String refineWithAiLabel,
  VoidCallback? onRefineWithAi,
  BusyMarkReadAloudSelection? prepareReadAloud,
  VoidCallback? onCut,
  VoidCallback? onCopy,
  VoidCallback? onPaste,
  VoidCallback? onPastePlainText,
  BusyMarkEditorTextPasteAvailabilityReader? readPasteAvailability,
  VoidCallback? onCopyPlainText,
  List<PopupMenuEntry<VoidCallback>> additionalItems = const [],
  BusyMarkEditorSpellingMenuReader? readSpellingItems,
  VoidCallback? onCheckSpelling,
}) {
  return _BusyMarkEditorTextContextMenu(
    editableTextState: editableTextState,
    refineWithAiLabel: refineWithAiLabel,
    onRefineWithAi: onRefineWithAi,
    prepareReadAloud: prepareReadAloud,
    onCut: onCut,
    onCopy: onCopy,
    onPaste: onPaste,
    onPastePlainText: onPastePlainText,
    readPasteAvailability: readPasteAvailability,
    onCopyPlainText: onCopyPlainText,
    additionalItems: additionalItems,
    readSpellingItems: readSpellingItems,
    onCheckSpelling: onCheckSpelling,
  );
}

/// Opens the focused editable's existing menu without requiring pointer-created
/// selection handles. Keep keyboard presentation independent of the toolbar
/// overlay, which Flutter removes when a fallback menu takes keyboard focus.
Future<void> showBusyMarkEditableContextMenu(
  EditableTextState editable, {
  required BusyMarkMenuSession session,
}) async {
  if (!editable.mounted || session.dismissed) return;
  final menu = editable.widget.contextMenuBuilder?.call(
    editable.context,
    editable,
  );
  if (menu is _BusyMarkEditorTextContextMenu) {
    editable.hideToolbar();
    await _BusyMarkEditorTextMenuPresentation(
      menu,
      session,
    ).present(focusFirst: true);
  } else {
    editable.toggleToolbar();
  }
}

class _BusyMarkEditorTextContextMenu extends StatefulWidget {
  const _BusyMarkEditorTextContextMenu({
    required this.editableTextState,
    required this.refineWithAiLabel,
    required this.onRefineWithAi,
    required this.prepareReadAloud,
    required this.onCut,
    required this.onCopy,
    required this.onPaste,
    required this.onPastePlainText,
    required this.readPasteAvailability,
    required this.onCopyPlainText,
    required this.additionalItems,
    required this.readSpellingItems,
    required this.onCheckSpelling,
  });

  final EditableTextState editableTextState;
  final String refineWithAiLabel;
  final VoidCallback? onRefineWithAi;
  final BusyMarkReadAloudSelection? prepareReadAloud;
  final VoidCallback? onCut;
  final VoidCallback? onCopy;
  final VoidCallback? onPaste;
  final VoidCallback? onPastePlainText;
  final BusyMarkEditorTextPasteAvailabilityReader? readPasteAvailability;
  final VoidCallback? onCopyPlainText;
  final List<PopupMenuEntry<VoidCallback>> additionalItems;
  final BusyMarkEditorSpellingMenuReader? readSpellingItems;
  final VoidCallback? onCheckSpelling;

  @override
  State<_BusyMarkEditorTextContextMenu> createState() =>
      _BusyMarkEditorTextContextMenuState();
}

class _BusyMarkEditorTextContextMenuState
    extends State<_BusyMarkEditorTextContextMenu> {
  late final _presentation = _BusyMarkEditorTextMenuPresentation(
    widget,
    BusyMarkMenuSession(),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_presentation.present());
    });
  }

  @override
  void dispose() {
    unawaited(_presentation._menuSession.dismiss());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _BusyMarkEditorTextMenuPresentation {
  _BusyMarkEditorTextMenuPresentation(this.widget, this._menuSession);

  final _BusyMarkEditorTextContextMenu widget;
  final BusyMarkMenuSession _menuSession;
  var _presented = false;
  var _pasteAvailability = BusyMarkEditorTextPasteAvailability.unavailable;
  List<BusyMarkEditorSpellingMenuItem> _spellingItems = const [];
  var _spellingPreparationTimedOut = false;
  VoidCallback? _readAloud;

  Future<void> present({bool focusFirst = false}) async {
    if (!widget.editableTextState.mounted ||
        _menuSession.dismissed ||
        _presented) {
      return;
    }
    _presented = true;
    final selection = widget.editableTextState.textEditingValue.selection;
    final offset = selection.isValid ? selection.extentOffset : 0;
    await Future.wait([
      _preparePaste(),
      _prepareSpelling(offset),
      if (selection.isValid && !selection.isCollapsed)
        _prepareReadAloud(selection),
    ]);
    if (!widget.editableTextState.mounted || _menuSession.dismissed) {
      return;
    }
    // Flutter builds the toolbar in its root overlay, above the Navigator.
    // Anchor our existing menu in the editable's context so fallback routes
    // retain the document's Navigator and command/localization scopes.
    final editorContext = widget.editableTextState.context;
    if (!editorContext.mounted) return;
    final action = await showBusyMarkMenu<VoidCallback>(
      context: editorContext,
      anchorPoint: widget.editableTextState.contextMenuAnchors.primaryAnchor,
      items: _menuItems(editorContext),
      session: _menuSession,
      focusFirst: focusFirst,
      width: widget.onCopyPlainText == null && widget.onPastePlainText == null
          ? BusyMarkSizes.popupMenuMinWidth
          : BusyMarkSizes.editorContextMenuWidth,
    );
    if (!widget.editableTextState.mounted || _menuSession.dismissed) {
      return;
    }
    widget.editableTextState.hideToolbar();
    if (_readAloud == null ||
        action != _readAloud ||
        selection == widget.editableTextState.textEditingValue.selection) {
      action?.call();
    }
  }

  Future<void> _prepareReadAloud(TextSelection selection) async {
    _readAloud = await widget.prepareReadAloud?.call(selection);
  }

  Future<void> _preparePaste() async {
    final availabilityReader = widget.readPasteAvailability;
    if (availabilityReader != null) {
      try {
        _pasteAvailability = await availabilityReader();
      } on Object {
        _pasteAvailability = BusyMarkEditorTextPasteAvailability.unavailable;
      }
      return;
    }
    final clipboardStatus = widget.editableTextState.clipboardStatus;
    if (clipboardStatus.value == ClipboardStatus.unknown) {
      await clipboardStatus.update().timeout(
        const Duration(milliseconds: 500),
        onTimeout: () {},
      );
    }
    final textAvailable = clipboardStatus.value == ClipboardStatus.pasteable;
    _pasteAvailability = BusyMarkEditorTextPasteAvailability(
      normal: textAvailable,
      plainText: textAvailable,
    );
  }

  Future<void> _prepareSpelling(int offset) async {
    final reader = widget.readSpellingItems;
    if (reader == null) return;
    try {
      _spellingItems = await reader(offset).timeout(
        const Duration(milliseconds: 350),
        onTimeout: () {
          _spellingPreparationTimedOut = true;
          return const [];
        },
      );
    } on Object {
      _spellingItems = const [];
    }
  }

  List<PopupMenuEntry<VoidCallback>> _menuItems(BuildContext context) {
    final editable = widget.editableTextState;
    final commands =
        BusyMarkCommandRegistryScope.maybeOf(context) ??
        BusyMarkCommandCatalog.metadata;
    final selection = editable.textEditingValue.selection;
    final hasSelection = selection.isValid && !selection.isCollapsed;
    final items = <PopupMenuEntry<VoidCallback>>[];
    var addedBusyMarkPaste = false;
    final spellingFallback = widget.onCheckSpelling;

    if (_spellingItems.isNotEmpty) {
      for (final item in _spellingItems) {
        items.add(_spellingMenuEntry(item));
      }
      items.add(const PopupMenuDivider(height: BusyMarkSpacing.sm));
    } else if (_spellingPreparationTimedOut && spellingFallback != null) {
      final command = commands[BusyMarkCommandIds.checkSpelling];
      items.add(
        BusyMarkPopupMenuItem<VoidCallback>(
          value: spellingFallback,
          label: command?.label(context) ?? '',
          shortcut: command?.shortcut?.label,
          gtkAccelerator: command?.shortcut?.gtkAccelerator,
        ),
      );
      items.add(const PopupMenuDivider(height: BusyMarkSpacing.sm));
    }

    void addBusyMarkPasteItems() {
      if (addedBusyMarkPaste) return;
      addedBusyMarkPaste = true;
      final paste = widget.onPaste;
      if (paste != null && _pasteAvailability.normal) {
        final command = commands[BusyMarkCommandIds.textPaste]!;
        items.add(
          BusyMarkPopupMenuItem<VoidCallback>(
            value: paste,
            label: command.label(context),
            icon: BusyMarkGlyphs.paste,
            shortcut: command.shortcut?.label,
            gtkAccelerator: command.shortcut?.gtkAccelerator,
          ),
        );
      }
      final pastePlainText = widget.onPastePlainText;
      if (pastePlainText != null && _pasteAvailability.plainText) {
        final command = commands[BusyMarkCommandIds.textPastePlainText]!;
        items.add(
          BusyMarkPopupMenuItem<VoidCallback>(
            value: pastePlainText,
            label: command.label(context),
            icon: BusyMarkGlyphs.paste,
            shortcut: command.shortcut?.label,
            gtkAccelerator: command.shortcut?.gtkAccelerator,
          ),
        );
      }
    }

    for (final item in editable.contextMenuButtonItems) {
      if (widget.onPaste != null && item.type == ContextMenuButtonType.paste) {
        addBusyMarkPasteItems();
        continue;
      }
      if (widget.onPaste != null &&
          item.type == ContextMenuButtonType.selectAll) {
        addBusyMarkPasteItems();
      }
      final callback = switch (item.type) {
        ContextMenuButtonType.cut => widget.onCut ?? item.onPressed,
        ContextMenuButtonType.copy => widget.onCopy ?? item.onPressed,
        ContextMenuButtonType.paste => widget.onPaste ?? item.onPressed,
        _ => item.onPressed,
      };
      if (_commandIdFor(item.type) case final commandId?) {
        items.add(
          BusyMarkPopupMenuItem<VoidCallback>(
            value: callback ?? () {},
            label: commands[commandId]!.label(context),
            icon: _iconFor(item.type),
            shortcut: commands[commandId]!.shortcut?.label,
            gtkAccelerator: commands[commandId]!.shortcut?.gtkAccelerator,
            enabled: callback != null,
          ),
        );
      } else {
        items.add(
          BusyMarkPopupMenuItem<VoidCallback>(
            value: callback ?? () {},
            label: AdaptiveTextSelectionToolbar.getButtonLabel(context, item),
            icon: _iconFor(item.type),
            enabled: callback != null,
          ),
        );
      }
      final copyPlainText = widget.onCopyPlainText;
      if (item.type == ContextMenuButtonType.copy &&
          copyPlainText != null &&
          hasSelection) {
        final command = commands[BusyMarkCommandIds.editorCopyPlainText]!;
        items.add(
          BusyMarkPopupMenuItem<VoidCallback>(
            value: copyPlainText,
            label: command.label(context),
            icon: BusyMarkGlyphs.copy,
            shortcut: command.shortcut?.label,
            gtkAccelerator: command.shortcut?.gtkAccelerator,
          ),
        );
      }
    }
    if (widget.onPaste != null) addBusyMarkPasteItems();
    final refineWithAi = widget.onRefineWithAi;
    if (refineWithAi != null && hasSelection) {
      items.add(
        BusyMarkPopupMenuItem<VoidCallback>(
          value: refineWithAi,
          label:
              commands[BusyMarkCommandIds.editorRefineWithAi]?.label(context) ??
              widget.refineWithAiLabel,
          icon: BusyMarkGlyphs.ai,
          shortcut:
              commands[BusyMarkCommandIds.editorRefineWithAi]?.shortcut?.label,
          gtkAccelerator: commands[BusyMarkCommandIds.editorRefineWithAi]
              ?.shortcut
              ?.gtkAccelerator,
        ),
      );
    }
    final speech = commands[BusyMarkCommandIds.readAloud];
    if (hasSelection && _readAloud != null && speech != null) {
      items.add(
        BusyMarkPopupMenuItem<VoidCallback>(
          value: _readAloud!,
          label: speech.label(context),
          icon: BusyMarkGlyphs.speaker,
          shortcut: speech.shortcut?.label,
          gtkAccelerator: speech.shortcut?.gtkAccelerator,
        ),
      );
    }
    items.add(const PopupMenuDivider(height: BusyMarkSpacing.sm));
    for (final entry in [
      if (commands[BusyMarkCommandIds.bookmarkPosition]?.canExecute == true)
        (BusyMarkCommandIds.bookmarkPosition, BusyMarkGlyphs.bookmark),
      (BusyMarkCommandIds.clipboardHistory, BusyMarkGlyphs.copy),
      (BusyMarkCommandIds.localHistory, BusyMarkGlyphs.documentHistory),
    ]) {
      final command = commands[entry.$1];
      if (command != null) {
        items.add(
          BusyMarkPopupMenuItem<VoidCallback>(
            value: () => unawaited(commands.execute(entry.$1)),
            label: command.label(context),
            icon: entry.$2,
            shortcut: command.shortcut?.label,
            gtkAccelerator: command.shortcut?.gtkAccelerator,
            enabled: command.enabled(),
          ),
        );
      }
    }
    items.addAll(widget.additionalItems);
    return items;
  }

  PopupMenuEntry<VoidCallback> _spellingMenuEntry(
    BusyMarkEditorSpellingMenuItem item,
  ) {
    if (item.divider) {
      return const PopupMenuDivider(height: BusyMarkSpacing.sm);
    }
    if (item.children.isNotEmpty) {
      return BusyMarkSubmenuItem<VoidCallback>(
        label: item.label,
        enabled: item.enabled,
        items: [for (final child in item.children) _spellingMenuEntry(child)],
      );
    }
    return BusyMarkPopupMenuItem<VoidCallback>(
      value: item.onSelected ?? _noOp,
      label: item.label,
      enabled: item.enabled,
      checked: item.checked,
      trailingCheck: item.mutuallyExclusive,
      mutuallyExclusive: item.mutuallyExclusive,
    );
  }

  static void _noOp() {}
}

IconData? _iconFor(ContextMenuButtonType type) {
  return switch (type) {
    ContextMenuButtonType.cut => BusyMarkGlyphs.cut,
    ContextMenuButtonType.copy => BusyMarkGlyphs.copy,
    ContextMenuButtonType.paste => BusyMarkGlyphs.paste,
    ContextMenuButtonType.selectAll => BusyMarkGlyphs.selectAll,
    ContextMenuButtonType.delete => BusyMarkGlyphs.delete,
    ContextMenuButtonType.lookUp ||
    ContextMenuButtonType.searchWeb => BusyMarkGlyphs.search,
    ContextMenuButtonType.share => BusyMarkGlyphs.externalLink,
    ContextMenuButtonType.liveTextInput => BusyMarkGlyphs.text,
    ContextMenuButtonType.custom => null,
  };
}

String? _commandIdFor(ContextMenuButtonType type) {
  return switch (type) {
    ContextMenuButtonType.cut => BusyMarkCommandIds.textCut,
    ContextMenuButtonType.copy => BusyMarkCommandIds.textCopy,
    ContextMenuButtonType.paste => BusyMarkCommandIds.textPaste,
    ContextMenuButtonType.selectAll => BusyMarkCommandIds.textSelectAll,
    ContextMenuButtonType.delete => null,
    ContextMenuButtonType.lookUp ||
    ContextMenuButtonType.searchWeb ||
    ContextMenuButtonType.share ||
    ContextMenuButtonType.liveTextInput ||
    ContextMenuButtonType.custom => null,
  };
}
