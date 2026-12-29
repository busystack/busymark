import 'dart:async';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_svg/flutter_svg.dart';

import '../app/busymark_design.dart';
import '../app/busymark_dialogs.dart';
import '../app/busymark_glyphs.dart';
import '../app/busymark_toast.dart';
import '../app/localization.dart';
import '../visualization/visualization_providers.dart';
import 'rich_clipboard_service.dart';
import 'clipboard_history_controller.dart';
import 'clipboard_insertion.dart';
import 'clipboard_models.dart';

class ClipboardHistoryPanel extends ConsumerStatefulWidget {
  const ClipboardHistoryPanel({
    this.onEscape,
    this.onDocumentAction,
    this.richPreview,
    super.key,
  });

  final VoidCallback? onEscape;
  final String? Function(BusyMarkClipboardPayload)? richPreview;
  final Future<void> Function(
    ClipboardDocumentAction,
    List<BusyMarkClipboardPayload>,
  )?
  onDocumentAction;

  @override
  ConsumerState<ClipboardHistoryPanel> createState() =>
      _ClipboardHistoryPanelState();
}

class _ClipboardHistoryPanelState extends ConsumerState<ClipboardHistoryPanel> {
  final _listScrollController = ScrollController();
  final _listFocusNode = FocusNode(debugLabel: 'Clipboard History list');
  final _entryKeys = <String, GlobalKey>{};
  final _selection = <String>{};
  String? _anchorId, _selectedId;
  bool get _home => widget.onDocumentAction != null;

  void _select(
    BusyMarkClipboardPayload item, {
    bool contextMenu = false,
    bool arrow = false,
  }) {
    final keyboard = HardwareKeyboard.instance;
    final toggle =
        _home &&
        !contextMenu &&
        !arrow &&
        (keyboard.isControlPressed || keyboard.isMetaPressed);
    final range = _home && !contextMenu && keyboard.isShiftPressed;
    final visible = ref.read(clipboardHistoryControllerProvider).visible;
    final anchor = visible.indexWhere((e) => e.id == _anchorId);
    final index = visible.indexOf(item);
    if (index < 0) return;
    setState(() {
      _selectedId = item.id;
      if (contextMenu && _selection.contains(item.id)) return;
      if (!toggle) _selection.clear();
      if (range && anchor >= 0) {
        for (
          var i = anchor < index ? anchor : index;
          i <= (anchor > index ? anchor : index);
          i++
        ) {
          _selection.add(visible[i].id);
        }
      } else {
        _anchorId = item.id;
        if (!_selection.add(item.id)) {
          _selection.remove(item.id);
          _selectedId = _selection.lastOrNull;
        }
      }
    });
    _listFocusNode.requestFocus();
  }

  void _reveal() {
    if (!mounted) return;
    final id = ref
        .read(clipboardHistoryOpenRequestProvider.notifier)
        .takeRevealId();
    if (id != null) {
      final item = ref
          .read(clipboardHistoryControllerProvider)
          .visible
          .where((e) => e.id == id)
          .firstOrNull;
      if (item != null) {
        _listFocusNode.requestFocus();
        setState(() {
          _selectedId = id;
          _selection
            ..clear()
            ..add(id);
          _anchorId = id;
        });
        _ensureSelectionVisible(id);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _reveal();
        unawaited(
          ref
              .read(clipboardHistoryControllerProvider.notifier)
              .refreshCurrentClipboard(),
        );
      }
    });
  }

  @override
  void dispose() {
    _listScrollController.dispose();
    _listFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(clipboardHistoryControllerProvider);
    final controller = ref.read(clipboardHistoryControllerProvider.notifier);
    final registry = ref.watch(clipboardInsertionRegistryProvider);
    final current = state.currentClipboard;
    ref.listen(clipboardHistoryOpenRequestProvider, (_, _) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    });
    final visible = state.visible;
    if (_selectedId != null &&
        !visible.any((entry) => entry.id == _selectedId)) {
      _selectedId = visible
          .where((e) => _selection.contains(e.id))
          .firstOrNull
          ?.id;
    }
    final visibleIds = visible.map((entry) => entry.id).toSet();
    _selection.retainAll(visibleIds);
    _entryKeys.removeWhere((id, _) => !visibleIds.contains(id));
    return Focus(
      focusNode: _listFocusNode,
      onKeyEvent: (_, event) => _handleKey(event, visible, registry),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BusyMarkSidebarHeader(
            title: context.l10n.clipboardHistory,
            leading: const Icon(BusyMarkGlyphs.paste),
            actions: [
              BusyMarkHeaderPopupMenuButton<_ClipboardHistoryAction>.native(
                key: const ValueKey('clipboard-history-actions-menu'),
                tooltip: context.l10n.actions,
                icon: BusyMarkGlyphs.menuVertical,
                transparent: true,
                borderRadius: BusyMarkRadius.nativeHeaderButton,
                highlightWhenOpen: false,
                itemBuilder: (context) => [
                  BusyMarkPopupMenuItem(
                    value: _ClipboardHistoryAction.refresh,
                    label: MaterialLocalizations.of(
                      context,
                    ).refreshIndicatorSemanticLabel,
                    icon: BusyMarkGlyphs.refresh,
                    enabled: !state.refreshing,
                  ),
                  const PopupMenuDivider(height: BusyMarkSpacing.sm),
                  BusyMarkPopupMenuItem(
                    value: _ClipboardHistoryAction.clear,
                    label: context.l10n.clipboardClearAll,
                    icon: BusyMarkGlyphs.clearAll,
                    enabled: state.entries.isNotEmpty,
                  ),
                ],
                onSelected: (action) {
                  switch (action) {
                    case _ClipboardHistoryAction.refresh:
                      unawaited(controller.refreshCurrentClipboard());
                    case _ClipboardHistoryAction.clear:
                      controller.clear();
                  }
                },
              ),
            ],
          ),
          if (!controller.collectionEnabled)
            _PanelNotice(
              icon: BusyMarkGlyphs.info,
              text: context.l10n.clipboardDisabled,
            )
          else if (state.lastRetentionResult ==
              ClipboardRetentionResult.oversized)
            _PanelNotice(
              icon: BusyMarkGlyphs.warning,
              text: context.l10n.clipboardTooLarge,
            ),
          Expanded(
            child: visible.isEmpty
                ? _PanelEmpty(
                    text: state.clipboardAvailable
                        ? context.l10n.clipboardNoItems
                        : context.l10n.clipboardUnavailable,
                  )
                : SingleChildScrollView(
                    key: const ValueKey('clipboard-history-list'),
                    controller: _listScrollController,
                    padding: BusyMarkInsets.sidebarList,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final payload in visible)
                          _ClipboardEntryTile(
                            key: ValueKey(payload.id),
                            geometryKey: _entryKeys.putIfAbsent(
                              payload.id,
                              () => GlobalKey(
                                debugLabel: 'Clipboard entry ${payload.id}',
                              ),
                            ),
                            payload: payload,
                            current: identical(payload, current),
                            selected: _selection.contains(payload.id),
                            homeMenu: !_home
                                ? null
                                : (context) => _menu(
                                    _selection.contains(payload.id)
                                        ? _ordered(visible)
                                        : [payload],
                                    current,
                                  ),
                            onMenuOpening: () =>
                                _select(payload, contextMenu: true),
                            homeAction: !_home
                                ? null
                                : () {
                                    final selection = _ordered(visible);
                                    return (action) =>
                                        unawaited(_perform(action, selection));
                                  },
                            canPaste: registry.canPaste(
                              payload,
                              mode: BusyMarkPasteMode.normal,
                            ),
                            onSelect: () => _select(payload),
                            onPaste: () =>
                                _paste(payload, mode: BusyMarkPasteMode.normal),
                            onPastePlain:
                                registry.canPaste(
                                  payload,
                                  mode: BusyMarkPasteMode.plainText,
                                )
                                ? () => _paste(
                                    payload,
                                    mode: BusyMarkPasteMode.plainText,
                                  )
                                : null,
                            onRemove: identical(payload, current)
                                ? null
                                : () => controller.remove(payload.id),
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  KeyEventResult _handleKey(
    KeyEvent event,
    List<BusyMarkClipboardPayload> visible,
    BusyMarkClipboardInsertionRegistry registry,
  ) {
    if (_listFocusNode.hasPrimaryFocus &&
        handleBusyMarkContextMenuKey(event, () {
          final selected = visible
              .where((entry) => entry.id == _selectedId)
              .firstOrNull;
          final entryContext = _entryKeys[selected?.id]?.currentContext;
          if (entryContext != null && entryContext.mounted) {
            Actions.invoke(
              entryContext,
              const BusyMarkSidebarContextMenuIntent(),
            );
          }
        })) {
      return KeyEventResult.handled;
    }
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      widget.onEscape?.call();
      return KeyEventResult.handled;
    }
    // Descendant controls and popups own their keys. List navigation,
    // activation and deletion require primary focus on the list itself.
    if (!_listFocusNode.hasPrimaryFocus) return KeyEventResult.ignored;
    if (visible.isEmpty) return KeyEventResult.ignored;
    if (_home &&
        HardwareKeyboard.instance.isControlPressed &&
        event.logicalKey == LogicalKeyboardKey.keyA) {
      setState(() {
        _selection.addAll(visible.map((e) => e.id));
        _selectedId ??= visible.first.id;
        _anchorId = _selectedId;
      });
      return KeyEventResult.handled;
    }
    final index = visible.indexWhere((entry) => entry.id == _selectedId);
    if (event.logicalKey == LogicalKeyboardKey.arrowDown ||
        event.logicalKey == LogicalKeyboardKey.arrowUp) {
      final delta = event.logicalKey == LogicalKeyboardKey.arrowDown ? 1 : -1;
      final nextIndex = (index < 0 ? 0 : index + delta).clamp(
        0,
        visible.length - 1,
      );
      final nextId = visible[nextIndex].id;
      _select(visible[nextIndex], arrow: true);
      _ensureSelectionVisible(nextId);
      return KeyEventResult.handled;
    }
    final selected = index < 0 ? visible.first : visible[index];
    if (event.logicalKey == LogicalKeyboardKey.enter && _home) {
      if (_selection.length == 1) unawaited(_view(selected));
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter &&
        registry.canPaste(selected, mode: BusyMarkPasteMode.normal)) {
      unawaited(_paste(selected, mode: BusyMarkPasteMode.normal));
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.delete &&
        _selection.isNotEmpty) {
      ref
          .read(clipboardHistoryControllerProvider.notifier)
          .removeSelection(_ordered(visible));
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  List<BusyMarkClipboardPayload> _ordered(
    List<BusyMarkClipboardPayload> visible,
  ) => visible
      .where((item) => _selection.contains(item.id))
      .toList(growable: false);

  List<PopupMenuEntry<_ClipboardEntryAction>> _menu(
    List<BusyMarkClipboardPayload> items,
    BusyMarkClipboardPayload? current,
  ) {
    final l = context.l10n;
    final single = items.length == 1;
    final compatible = items.every((item) => item.mediaComplete);
    final needsAssets = items.any(
      (item) => item.imageBytes != null || item.mediaBytes.isNotEmpty,
    );
    BusyMarkPopupMenuItem<_ClipboardEntryAction> action(
      _ClipboardEntryAction value,
      String label, {
      bool enabled = true,
    }) => BusyMarkPopupMenuItem(value: value, label: label, enabled: enabled);
    return [
      action(_RecordAction.view, l.clipboardView, enabled: single),
      const PopupMenuDivider(height: BusyMarkSpacing.sm),
      BusyMarkSubmenuItem(
        label: l.create,
        enabled: compatible,
        items: [
          action(
            ClipboardDocumentAction.newMarkdown,
            l.clipboardMarkdownFile,
            enabled: !needsAssets,
          ),
          action(ClipboardDocumentAction.newNote, l.clipboardNote),
          action(ClipboardDocumentAction.newTopic, '${l.clipboardTopic}…'),
          action(ClipboardDocumentAction.newProject, '${l.clipboardProject}…'),
        ],
      ),
      BusyMarkSubmenuItem(
        label: l.clipboardAddExisting,
        enabled: compatible,
        items: [
          action(
            ClipboardDocumentAction.addMarkdown,
            '${l.clipboardMarkdownFile}…',
          ),
          action(ClipboardDocumentAction.addNote, '${l.clipboardNote}…'),
          action(ClipboardDocumentAction.addTopic, '${l.clipboardTopic}…'),
        ],
      ),
      const PopupMenuDivider(height: BusyMarkSpacing.sm),
      action(_RecordAction.copy, l.clipboardCopy, enabled: single),
      action(
        _RecordAction.remove,
        l.clipboardRemove,
        enabled: !items.contains(current),
      ),
    ];
  }

  Future<void> _perform(
    _ClipboardEntryAction action,
    List<BusyMarkClipboardPayload> items,
  ) async {
    if (!mounted ||
        !ref
            .read(clipboardHistoryControllerProvider)
            .containsSelection(items)) {
      return;
    }
    switch (action) {
      case _RecordAction.view:
        if (items.length == 1) await _view(items.single);
      case _RecordAction.remove:
        ref
            .read(clipboardHistoryControllerProvider.notifier)
            .removeSelection(items);
      case _RecordAction.copy:
        if (items.length == 1) await _copy(items.single);
      case _RecordAction.paste:
      case _RecordAction.pastePlain:
        return;
      case ClipboardDocumentAction():
        await widget.onDocumentAction!(action, items);
    }
  }

  Future<ui.Image> _decodeImage(BusyMarkClipboardPayload item) async {
    final bytes = item.imageBytes!;
    if (item.imageMimeType == 'image/svg+xml') {
      final info = await vg.loadPicture(SvgBytesLoader(bytes), null);
      try {
        final width = info.size.width.ceil();
        final height = info.size.height.ceil();
        if (width <= 0 || height <= 0 || width * height > 16000000) {
          throw const FormatException();
        }
        return await info.picture.toImage(width, height);
      } finally {
        info.picture.dispose();
      }
    }
    final codec = await ui.instantiateImageCodec(bytes);
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  Future<void> _copy(BusyMarkClipboardPayload item) async {
    try {
      if (item.imageBytes != null) {
        final host = ref.read(webRenderHostProvider);
        final image = await _decodeImage(item);
        try {
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          if (!mounted ||
              !ref.read(clipboardHistoryControllerProvider).containsSelection([
                item,
              ])) {
            return;
          }
          await host.copyPngToClipboard(png!.buffer.asUint8List());
        } finally {
          image.dispose();
        }
      } else if (!await ref
          .read(richClipboardServiceProvider)
          .write(
            RichClipboardData(
              text: item.text ?? item.sourceText,
              sourceText: item.sourceText,
              html: item.html,
              richFragment: item.richFragment,
              mediaBytes: item.mediaBytes,
              mediaComplete: item.mediaComplete,
              origin: item.origin,
            ),
          )) {
        throw const FormatException();
      }
      if (mounted) {
        await ref
            .read(clipboardHistoryControllerProvider.notifier)
            .refreshCurrentClipboard();
      }
    } on Object {
      if (mounted) {
        BusyMarkToastOverlay.show(
          context,
          message: context.l10n.clipboardCopyFailed,
        );
      }
    }
  }

  Future<void> _view(BusyMarkClipboardPayload item) async {
    final bytes = item.imageBytes;
    final text = widget.richPreview?.call(item) ?? item.displayText;
    await showBusyMarkModalDialog<void>(
      context,
      builder: (context) => BusyMarkDialogShell(
        title: item.imageDisplayName ?? context.l10n.clipboardHistory,
        maxWidth: BusyMarkSizes.dialogWide,
        expanded: true,
        body: Padding(
          padding: const EdgeInsets.all(BusyMarkSpacing.lg),
          child: bytes == null
              ? SelectableText(
                  text ?? item.html ?? context.l10n.clipboardUnavailable,
                  autofocus: true,
                  maxLines: null,
                )
              : InteractiveViewer(
                  child: item.imageMimeType == 'image/svg+xml'
                      ? SvgPicture.memory(
                          bytes,
                          errorBuilder: (context, error, stack) =>
                              Text(context.l10n.clipboardUnavailable),
                        )
                      : Image.memory(
                          bytes,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stack) =>
                              Text(context.l10n.clipboardUnavailable),
                        ),
                ),
        ),
      ),
    );
  }

  void _ensureSelectionVisible(String id) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final entryContext = _entryKeys[id]?.currentContext;
      if (!mounted || entryContext == null || !entryContext.mounted) return;
      unawaited(
        Scrollable.ensureVisible(
          entryContext,
          duration: const Duration(milliseconds: 120),
          alignment: 0,
          alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
        ),
      );
    });
  }

  Future<void> _paste(
    BusyMarkClipboardPayload payload, {
    required BusyMarkPasteMode mode,
  }) async {
    final registry = ref.read(clipboardInsertionRegistryProvider);
    final result = await registry.paste(payload, mode: mode);
    if ((result == ClipboardPasteResult.unsupported ||
            result == ClipboardPasteResult.unavailable) &&
        mounted) {
      BusyMarkToastOverlay.show(
        context,
        message: context.l10n.clipboardUnavailable,
        priority: BusyMarkToastPriority.high,
      );
    }
  }
}

enum _ClipboardHistoryAction { refresh, clear }

sealed class _ClipboardEntryAction {}

enum ClipboardDocumentAction implements _ClipboardEntryAction {
  newMarkdown,
  newNote,
  newTopic,
  newProject,
  addMarkdown,
  addNote,
  addTopic,
}

enum _RecordAction implements _ClipboardEntryAction {
  paste,
  pastePlain,
  remove,
  view,
  copy,
}

class _ClipboardEntryTile extends StatelessWidget {
  const _ClipboardEntryTile({
    super.key,
    required this.geometryKey,
    required this.payload,
    required this.current,
    required this.selected,
    required this.canPaste,
    required this.onSelect,
    required this.onMenuOpening,
    required this.homeMenu,
    required this.homeAction,
    required this.onPaste,
    required this.onPastePlain,
    required this.onRemove,
  });

  final BusyMarkClipboardPayload payload;
  final GlobalKey geometryKey;
  final bool current;
  final bool selected;
  final bool canPaste;
  final VoidCallback onSelect, onMenuOpening;
  final BusyMarkSidebarRecordMenuBuilder<_ClipboardEntryAction>? homeMenu;
  final ValueChanged<_ClipboardEntryAction> Function()? homeAction;
  final VoidCallback onPaste;
  final VoidCallback? onPastePlain;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kindLabel = switch (payload.kind) {
      BusyMarkClipboardContentKind.text => l10n.clipboardEntryText,
      BusyMarkClipboardContentKind.richText => l10n.clipboardEntryRichText,
      BusyMarkClipboardContentKind.image => l10n.clipboardEntryImage,
    };
    final status = current && payload.external
        ? l10n.clipboardCurrentExternal
        : current
        ? l10n.clipboardCurrent
        : kindLabel;
    final preview = _clipboardEntryPreview(payload, kindLabel);
    final metadata = '$status · ${_timestamp(context, payload.acquiredAt)}';
    final origin = payload.origin;
    final originPath = origin?.documentPath?.trim();
    final colors = BusyMarkSurfaceColors.of(context);
    return BusyMarkSidebarRecordRow<_ClipboardEntryAction>(
      geometryKey: geometryKey,
      icon: payload.kind == BusyMarkClipboardContentKind.image
          ? BusyMarkGlyphs.image
          : BusyMarkGlyphs.copy,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            preview,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: colors.foreground),
          ),
          const SizedBox(height: BusyMarkSpacing.xxs),
          Text(
            metadata,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: colors.mutedForeground),
          ),
          if (origin != null) ...[
            const SizedBox(height: BusyMarkSpacing.xxs),
            Text(
              l10n.clipboardOrigin(origin.documentName),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: colors.mutedForeground),
            ),
          ],
          if (originPath != null && originPath.isNotEmpty)
            Text(
              busyMarkLtrIsolateFor(context, originPath),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: colors.mutedForeground),
            ),
        ],
      ),
      selected: selected,
      semanticsLabel: [
        preview,
        metadata,
        if (origin != null) l10n.clipboardOrigin(origin.documentName),
        if (originPath != null && originPath.isNotEmpty) originPath,
      ].join('\n'),
      onTap: onSelect,
      onDoubleTap: homeMenu == null && canPaste ? onPaste : null,
      menuTooltip: l10n.actions,
      menuItemsBuilder:
          homeMenu ??
          (context) => [
            BusyMarkPopupMenuItem(
              value: _RecordAction.paste,
              label: context.l10n.paste,
              icon: BusyMarkGlyphs.paste,
              enabled: canPaste,
            ),
            if (onPastePlain != null)
              BusyMarkPopupMenuItem(
                value: _RecordAction.pastePlain,
                label: context.l10n.clipboardPastePlainText,
                icon: BusyMarkGlyphs.text,
              ),
            if (onRemove != null) ...[
              const PopupMenuDivider(height: BusyMarkSpacing.sm),
              BusyMarkPopupMenuItem(
                value: _RecordAction.remove,
                label: context.l10n.removeAction,
                icon: BusyMarkGlyphs.delete,
              ),
            ],
          ],
      onMenuOpening: onMenuOpening,
      menuSelectionForSession: homeAction,
      onMenuSelected: (action) {
        switch (action) {
          case _RecordAction.paste:
            onPaste();
          case _RecordAction.pastePlain:
            onPastePlain?.call();
          case _RecordAction.remove:
            onRemove?.call();
          default:
            return;
        }
      },
    );
  }
}

String _clipboardEntryPreview(
  BusyMarkClipboardPayload payload,
  String fallback,
) {
  final value =
      payload.imageDisplayName ??
      payload.displayText ??
      payload.text ??
      payload.html ??
      fallback;
  // Limit shaping work in the sidebar. The modal and search use the snapshot.
  final preview = (value.length > 1024 ? value.substring(0, 1024) : value)
      .trim();
  return preview.isEmpty ? fallback : preview;
}

class _PanelNotice extends StatelessWidget {
  const _PanelNotice({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(BusyMarkSpacing.md),
    child: Row(
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: BusyMarkSpacing.sm),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    ),
  );
}

class _PanelEmpty extends StatelessWidget {
  const _PanelEmpty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(BusyMarkSpacing.lg),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );
}

String _timestamp(BuildContext context, DateTime timestamp) {
  final local = timestamp.toLocal();
  final material = MaterialLocalizations.of(context);
  return '${material.formatShortDate(local)} ${material.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
}
