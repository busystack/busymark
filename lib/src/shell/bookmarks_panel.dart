import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../app/busymark_design.dart';
import '../app/busymark_dialogs.dart';
import '../app/busymark_glyphs.dart';
import '../app/busymark_toast.dart';
import '../app/localization.dart';
import '../bookmarks/bookmark.dart';
import '../bookmarks/bookmark_store.dart';
import '../nextcloud_notes/application/nextcloud_connection.dart';
import '../search/search_session.dart';
import '../workspace/workspace_controller.dart';
import 'bookmark_actions.dart';
import 'bookmark_dialogs.dart';
import 'bookmark_icons.dart';
import 'bookmark_indicators.dart';
import 'recent_navigation.dart';
import 'workspace/tree_selection.dart';

enum _Action {
  add,
  create,
  edit,
  remove,
  up,
  down,
  makeDefault,
  goTo,
  openInFiles,
  copyFileName,
  copyPath,
  change,
  missing,
  refresh,
}

typedef _Drag = ({String? group, Set<String> ids});

class BookmarksPanel extends ConsumerStatefulWidget {
  const BookmarksPanel({super.key});
  @override
  ConsumerState<BookmarksPanel> createState() => _BookmarksPanelState();
}

class _BookmarksPanelState extends ConsumerState<BookmarksPanel> {
  Set<String> selection = {};
  String? anchor;
  Timer? timer, debounce;
  int generation = 0;
  bool resolving = false;
  Map<String, BookmarkStatus> statuses = {};
  Map<String, int> lines = {};
  final nodes = <String, FocusNode>{};
  final scroll = ScrollController();
  final mountedItems = <String, Bookmark>{};
  int focusRequest = 0;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 8), (_) => _refresh());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refresh();
    });
  }

  @override
  void dispose() {
    scroll.dispose();
    timer?.cancel();
    debounce?.cancel();
    for (final node in nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  Future<Map<String, BookmarkStatus>> _missing(Iterable<Bookmark> items) =>
      bookmarkResolver(
        ref.container,
      ).resolveMany(items, isCurrent: () => mounted, missingOnly: true);

  // Called after lazy rows have attached or detached. Keep focused/dragged
  // rows alive while Flutter still owns them, and release discarded pages.
  void _releaseDetached() {
    for (final id in nodes.keys.toList()) {
      if (nodes[id]!.context?.mounted != true) {
        nodes.remove(id)!.dispose();
        mountedItems.remove(id);
      }
    }
  }

  Future<void> _refresh() async {
    if (resolving || ref.read(bookmarksProvider).value == null) return;
    resolving = true;
    await ref.read(bookmarksProvider.notifier).retryReconciliation();
    if (!mounted) return;
    final request = ++generation;
    _releaseDetached();
    final resolvedLines = <String, int>{};
    final next = await bookmarkResolver(ref.container).resolveMany(
      mountedItems.values.toList(),
      onResolved: (item, offset, line) => resolvedLines[item.id] = line,
      isCurrent: () => mounted && request == generation,
    );
    resolving = false;
    if (!mounted) return;
    if (request != generation) {
      _schedule();
      return;
    }
    if (!mapEquals(statuses, next) || !mapEquals(lines, resolvedLines)) {
      setState(() {
        statuses = next;
        lines = resolvedLines;
      });
    }
  }

  void _schedule() {
    generation++;
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 250), _refresh);
  }

  Future<void> _apply(
    Bookmarks reviewed,
    Bookmarks Function(Bookmarks) change,
  ) => editBookmarks(ref, (catalog) {
    if (jsonEncode(reviewed) != jsonEncode(catalog)) {
      throw StateError('Bookmarks changed');
    }
    return change(catalog);
  });

  Future<void> _action(
    Object action,
    Bookmarks catalog, {
    BookmarkList? list,
    Bookmark? item,
    Set<String> ids = const {},
  }) async {
    final l = context.l10n;
    try {
      switch (action) {
        case _Action.refresh:
          ref.invalidate(bookmarksProvider);
          _schedule();
        case _Action.makeDefault:
          await _apply(catalog, (c) => c.setDefault(list!.id));
        case _Action.goTo:
          await openBookmark(ref, item!);
        case _Action.openInFiles:
          final target = item!.target;
          await openResourceInFiles(
            context,
            target.path,
            isCurrent: () => bookmarkResolver(ref.container).current(target),
          );
        case _Action.copyFileName || _Action.copyPath:
          final path = item!.target.path;
          await Clipboard.setData(
            ClipboardData(
              text: action == _Action.copyFileName ? p.basename(path) : path,
            ),
          );
        case _Action.add || _Action.change:
          final select = await chooseBookmarkTarget(
            ref,
            item: item,
            catalog: catalog,
          );
          if (!mounted || select == null) return;
          if (item != null) {
            await _apply(catalog, (c) {
              if (!mounted) throw StateError('Closed panel');
              final target = select();
              if (!bookmarkResolver(ref.container).current(target)) {
                throw StateError('Target changed');
              }
              return c.replace(item.copyWith(target: target));
            });
            return;
          }
          final target = select();
          final resolver = bookmarkResolver(ref.container);
          if (!resolver.current(target)) throw StateError('Unavailable');
          final title = target.note == null
              ? p.basename(target.path)
              : resolver.repository
                    ?.availableRecentNote(
                      target.note!.accountId,
                      target.note!.localId,
                    )
                    ?.title;
          await addBookmark(
            ref,
            () => Bookmark(
              target,
              title == null || title.isEmpty ? l.nextcloudNotes : title,
            ),
          );
        case _Action.create || _Action.edit:
          if (item != null) {
            await editBookmarkDetails(ref, item);
            return;
          }
          final name = await showBusyMarkModalEditorDialog<String>(
            context,
            maxWidth: BusyMarkSizes.compactEditorWidth(context),
            builder: (_) => BusyMarkResourceNameDialog(
              title: list == null ? l.bookmarkListNew : l.rename,
              label: l.resourceName,
              actionLabel: list == null ? l.create : l.rename,
              initialValue: list?.name ?? '',
              validate: (name) =>
                  catalog.lists.any(
                    (other) =>
                        other.id != list?.id &&
                        (other.name == name ||
                            catalog.listLabel(other) == name),
                  )
                  ? l.bookmarkNameConflict
                  : null,
            ),
          );
          if (!mounted || name == null) return;
          await _apply(
            catalog,
            (c) => list == null
                ? c.addList(BookmarkList(name))
                : c.updateList(list.id, (g) => g.copyWith(name: name)),
          );
        case _Action.remove || _Action.missing:
          final deletingList = action == _Action.remove && item == null;
          final removing = action == _Action.missing
              ? (await _missing(catalog.entries)).entries
                    .where((e) => e.value == BookmarkStatus.missing)
                    .map((e) => e.key)
                    .toSet()
              : ids;
          if (!mounted) return;
          if (action == _Action.missing && removing.isEmpty) {
            BusyMarkToastOverlay.show(context, message: l.noResults);
            return;
          }
          final names = deletingList
              ? [catalog.listLabel(list!), ...list.entries.map((b) => b.name)]
              : [
                  for (final b in catalog.entries)
                    if (removing.contains(b.id)) b.name,
                ];
          if (names.isEmpty ||
              !await confirmBookmarkRemoval(
                context,
                action == _Action.missing
                    ? l.bookmarkRemoveMissing
                    : deletingList
                    ? l.delete
                    : l.bookmarkRemove,
                names,
              ) ||
              !mounted) {
            return;
          }
          if (action == _Action.missing) {
            final latest = await _missing(
              catalog.entries.where((b) => removing.contains(b.id)),
            );
            removing.removeWhere((id) => latest[id] != BookmarkStatus.missing);
            if (!mounted) return;
          }
          await _apply(
            catalog,
            (c) => deletingList ? c.deleteList(list!.id) : c.remove(removing),
          );
        case _Action.up || _Action.down:
          final up = action == _Action.up;
          if (item == null) {
            final index = catalog.lists.indexOf(list!);
            await _apply(
              catalog,
              (c) => c.moveList(list.id, index + (up ? -1 : 1)),
            );
          } else {
            final index = list!.entries.indexOf(item);
            await _apply(
              catalog,
              (c) =>
                  c.transfer({item.id}, list.id, index: index + (up ? -1 : 2)),
            );
          }
        case (copyTo: String target):
          await _apply(catalog, (c) => c.transfer(ids, target, copy: true));
      }
    } on Object {
      if (mounted) {
        BusyMarkToastOverlay.show(context, message: l.bookmarkFailure);
      }
    }
  }

  List<String> visible(Bookmarks c) => [
    for (final g in c.lists)
      if (g.expanded)
        for (final b in g.entries) b.id,
  ];
  Set<String> targets(String id) => selection.contains(id) ? selection : {id};
  void _select(Bookmarks c, String id, {bool plain = false}) {
    final keys = visible(c);
    final keyboard = HardwareKeyboard.instance;
    final result = updatedTreeSelection(
      visibleKeys: keys,
      selectedKeys: selection.intersection(keys.toSet()),
      anchorKey: anchor,
      clickedIndex: keys.indexOf(id),
      modifiers: (
        control: !plain && keyboard.isControlPressed,
        shift: !plain && keyboard.isShiftPressed,
      ),
    );
    setState(() {
      selection = result.selectedKeys;
      anchor = result.anchorKey;
    });
  }

  Future<void> _focus(String id, Bookmarks catalog, {bool down = false}) async {
    final request = ++focusRequest;
    // A list header can be far above its focused child. Use the actual
    // viewport and measured rows, including when desktop text is enlarged.
    while (mounted &&
        scroll.hasClients &&
        request == focusRequest &&
        identical(ref.read(bookmarksProvider).value, catalog)) {
      final node = nodes[id];
      if (node?.context?.mounted == true) {
        node!.requestFocus();
        return;
      }
      final position = scroll.position;
      final offset =
          (position.pixels + position.viewportDimension * (down ? .8 : -.8))
              .clamp(0.0, position.maxScrollExtent);
      if (offset == position.pixels) return;
      scroll.jumpTo(offset);
      await WidgetsBinding.instance.endOfFrame;
    }
  }

  Future<void> _focusList(
    Bookmarks catalog,
    BookmarkList list,
    bool expanded,
  ) async {
    if (list.expanded != expanded) {
      await _apply(
        catalog,
        (c) => c.updateList(list.id, (g) => g.copyWith(expanded: expanded)),
      );
      await WidgetsBinding.instance.endOfFrame;
    }
    if (!mounted) return;
    final latest = ref.read(bookmarksProvider).value;
    if (latest != null && latest.lists.any((l) => l.id == list.id)) {
      await _focus(list.id, latest);
    }
  }

  KeyEventResult _key(Bookmarks catalog, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final keyboard = HardwareKeyboard.instance;
    final current = nodes.entries
        .where((e) => e.value.hasPrimaryFocus)
        .firstOrNull
        ?.key;
    final item = current == null ? null : catalog.find(current);
    final list = catalog.lists
        .where((g) => g.id == current || g.entries.contains(item))
        .firstOrNull;
    if (keyboard.isControlPressed && key == LogicalKeyboardKey.keyA) {
      setState(() => selection = visible(catalog).toSet());
    } else if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowUp) {
      final ids = [
        for (final g in catalog.lists) ...[
          if (!keyboard.isShiftPressed) g.id,
          if (g.expanded)
            for (final b in g.entries) b.id,
        ],
      ];
      if (ids.isEmpty) return KeyEventResult.ignored;
      final id =
          ids[(ids.indexOf(current ?? '') +
                  (key == LogicalKeyboardKey.arrowUp ? -1 : 1))
              .clamp(0, ids.length - 1)];
      unawaited(_focus(id, catalog, down: key == LogicalKeyboardKey.arrowDown));
      if (catalog.find(id) != null) _select(catalog, id);
    } else if (list != null &&
        (key == LogicalKeyboardKey.arrowLeft ||
            key == LogicalKeyboardKey.arrowRight)) {
      final expanded =
          key ==
          (Directionality.of(context) == TextDirection.rtl
              ? LogicalKeyboardKey.arrowLeft
              : LogicalKeyboardKey.arrowRight);
      unawaited(_focusList(catalog, list, expanded));
    } else if (list != null &&
        (key == LogicalKeyboardKey.delete || key == LogicalKeyboardKey.f2)) {
      if (item != null ||
          catalog.lists.length > 1 ||
          key == LogicalKeyboardKey.f2) {
        unawaited(
          _action(
            key == LogicalKeyboardKey.delete ? _Action.remove : _Action.edit,
            catalog,
            list: list,
            item: item,
            ids: item == null ? {} : targets(item.id),
          ),
        );
      }
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  List<PopupMenuEntry<Object>> _menu(
    Bookmarks c,
    BookmarkList list,
    Bookmark? item,
  ) {
    final l = context.l10n;
    final single = item == null || targets(item.id).length == 1;
    final index = item == null
        ? c.lists.indexOf(list)
        : list.entries.indexOf(item);
    const divider = PopupMenuDivider(height: BusyMarkSpacing.sm);
    final local = item != null && item.target.note == null;
    return [
      if (item != null && single) ...[
        BusyMarkPopupMenuItem(
          value: _Action.goTo,
          label: l.bookmarkGoTo,
          icon: BusyMarkGlyphs.bookmark,
        ),
        if (local)
          BusyMarkPopupMenuItem(
            value: _Action.openInFiles,
            label: l.openInFiles,
            icon: BusyMarkGlyphs.folderOpen,
          ),
        divider,
      ],
      if (single)
        BusyMarkPopupMenuItem(
          value: _Action.edit,
          label: item == null ? l.rename : l.bookmarkEdit,
          icon: BusyMarkGlyphs.edit,
        ),
      if (item == null)
        BusyMarkPopupMenuItem(
          value: _Action.makeDefault,
          label: l.bookmarkSetDefault,
          icon: BusyMarkGlyphs.check,
          enabled: list.id != c.defaultId,
        )
      else ...[
        if (single)
          BusyMarkPopupMenuItem(
            value: _Action.change,
            label: l.bookmarkChange,
            icon: BusyMarkGlyphs.link,
          ),
        BusyMarkSubmenuItem(
          label: l.bookmarkCopy,
          icon: BusyMarkGlyphs.copy,
          items: [
            for (final dest in c.lists)
              BusyMarkPopupMenuItem(
                value: (copyTo: dest.id),
                label: c.listLabel(dest),
                icon: BusyMarkGlyphs.unorderedList,
              ),
          ],
        ),
      ],
      if (single && local) ...[
        divider,
        BusyMarkPopupMenuItem(
          value: _Action.copyFileName,
          label: l.copyFileName,
          icon: BusyMarkGlyphs.copy,
        ),
        BusyMarkPopupMenuItem(
          value: _Action.copyPath,
          label: l.copyPath,
          icon: BusyMarkGlyphs.copy,
        ),
      ],
      if (single) ...[
        divider,
        BusyMarkPopupMenuItem(
          value: _Action.up,
          label: l.moveUp,
          enabled: index > 0,
          icon: BusyMarkGlyphs.upArrow,
        ),
        BusyMarkPopupMenuItem(
          value: _Action.down,
          label: l.moveDown,
          enabled: index < (item == null ? c.lists : list.entries).length - 1,
          icon: BusyMarkGlyphs.downArrow,
        ),
      ],
      divider,
      BusyMarkPopupMenuItem(
        value: _Action.remove,
        label: item == null ? l.delete : l.bookmarkRemove,
        enabled: item != null || c.lists.length > 1,
        icon: BusyMarkGlyphs.delete,
      ),
    ];
  }

  Widget _row(Bookmarks catalog, BookmarkList group, [Bookmark? b]) {
    final id = b?.id ?? group.id;
    final status = statuses[id] ?? BookmarkStatus.available;
    final node = nodes.putIfAbsent(id, () {
      _schedule();
      return FocusNode(debugLabel: 'Bookmark row');
    });
    if (b != null) mountedItems[id] = b;
    final t = b?.target;
    final l = context.l10n;
    final title = b?.name ?? catalog.listLabel(group);
    final note = t?.note;
    final repo = note == null
        ? null
        : ref.read(nextcloudNotesRepositoryProvider).value;
    final location = note == null
        ? t?.path
        : [
            l.nextcloudNotes,
            ?repo?.accountById(note.accountId)?.server.host,
            ?repo?.availableRecentNote(note.accountId, note.localId)?.title,
          ].join(' · ');
    final line = lines[id] ?? t?.anchor?.line;
    final details = [
      if (line != null && t?.anchor?.headingId == null) l.bookmarkLine(line),
      if (status != BookmarkStatus.available)
        bookmarkStatusText(context, status),
      if (b != null && b.description.isNotEmpty) b.description,
      if (title != t?.anchor?.headingText) ?t?.anchor?.headingText,
    ];
    final owner = t?.owner;
    final path = switch (location) {
      null => null,
      _ when note != null => location,
      _ when title == p.basename(location) => p.dirname(location),
      _ when owner != null && p.isWithin(owner, location) => p.relative(
        location,
        from: owner,
      ),
      _ => location,
    };
    final detail = b == null ? null : [...details, ?path].join(' · ');
    final row = BusyMarkSidebarRecordRow<Object>(
      focusNode: node,
      // Reserve the same disclosure space on both rows to align their icons.
      treeDepth: 0,
      expanded: b == null ? group.expanded : null,
      icon: t == null ? BusyMarkGlyphs.unorderedList : bookmarkIcon(t),
      title: title,
      subtitle: detail,
      pathSubtitle: note == null && details.isEmpty,
      onFocusChange: (focused) {
        final row = node.context;
        if (focused && row != null && row.mounted) {
          unawaited(
            Scrollable.ensureVisible(
              row,
              alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
            ),
          );
          unawaited(
            Scrollable.ensureVisible(
              row,
              alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
            ),
          );
        }
      },
      tooltip: [title, ...details, ?location].join('\n'),
      trailing: b == null && group.id == catalog.defaultId
          ? BusyMarkTooltipStyle.wrap(
              context,
              message: l.bookmarkDefault,
              child: Icon(
                BusyMarkGlyphs.check,
                semanticLabel: l.bookmarkDefault,
                size: BusyMarkSizes.iconSm,
              ),
            )
          : status == BookmarkStatus.available
          ? null
          : Icon(
              switch (status) {
                BookmarkStatus.missing => BusyMarkGlyphs.error,
                BookmarkStatus.unresolved => BusyMarkGlyphs.searchUnavailable,
                _ => BusyMarkGlyphs.warning,
              },
              size: BusyMarkSizes.iconSm,
              semanticLabel: bookmarkStatusText(context, status),
            ),
      selected: b != null && selection.contains(id),
      onTap: () {
        node.requestFocus();
        if (b == null) {
          unawaited(
            _apply(
              catalog,
              (c) => c.updateList(id, (g) => g.copyWith(expanded: !g.expanded)),
            ),
          );
        } else {
          _select(catalog, id);
          final keyboard = HardwareKeyboard.instance;
          if ((!keyboard.isControlPressed && !keyboard.isShiftPressed) ||
              keyboard.isLogicalKeyPressed(LogicalKeyboardKey.enter)) {
            unawaited(openBookmark(ref, b));
          }
        }
      },
      menuTooltip: l.actions,
      menuItemsBuilder: (_) => _menu(catalog, group, b),
      onMenuOpening: () {
        if (b != null && !selection.contains(id)) {
          _select(catalog, id, plain: true);
        }
      },
      menuSelectionForSession: () {
        final ids = b == null ? <String>{} : targets(id);
        return (action) =>
            unawaited(_action(action, catalog, list: group, item: b, ids: ids));
      },
    );
    return DragTarget<_Drag>(
      key: ValueKey('bookmark-$id'),
      onWillAcceptWithDetails: (details) => details.data.group != null
          ? b == null && details.data.group != id
          : !details.data.ids.contains(id),
      onAcceptWithDetails: (details) {
        final data = details.data;
        final copy = HardwareKeyboard.instance.isControlPressed;
        unawaited(
          _apply(
            catalog,
            (c) => data.group != null
                ? c.moveList(data.group!, catalog.lists.indexOf(group))
                : c.transfer(
                    data.ids,
                    group.id,
                    copy: copy,
                    index: b == null ? null : group.entries.indexOf(b),
                  ),
          ),
        );
      },
      builder: (context, candidates, rejected) => ColoredBox(
        color: candidates.isEmpty
            ? BusyMarkLinuxPalette.transparent
            : Theme.of(context).colorScheme.secondaryContainer,
        child: Draggable<_Drag>(
          data: (
            group: b == null ? id : null,
            ids: b == null ? <String>{} : targets(id),
          ),
          feedback: BusyMarkSurface(
            color: BusyMarkSurfaceColors.of(context).popover,
            child: Padding(
              padding: const EdgeInsets.all(BusyMarkSpacing.sm),
              child: Text(title, style: Theme.of(context).textTheme.bodyMedium),
            ),
          ),
          child: row,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(bookmarksProvider);
    final catalog = data.value;
    ref.listen(bookmarksProvider, (_, latest) {
      if (latest.value case final next?) {
        selection = selection.intersection(visible(next).toSet());
        statuses.clear();
        lines.clear();
        if (!selection.contains(anchor)) anchor = null;
      }
      _schedule();
    });
    if (catalog?.entries.any((b) => b.target.note != null) == true) {
      ref.listen(bookmarkNoteChanges, (_, _) {
        setState(_schedule);
      });
    }
    ref.listen(
      workspaceControllerProvider.select((s) => s.documentBuffers),
      (_, _) => _schedule(),
    );
    final rows = [
      if (catalog != null)
        for (final group in catalog.lists) ...[
          (group, null),
          if (group.expanded)
            for (final item in group.entries) (group, item),
        ],
    ];
    final addRow = catalog != null && catalog.entries.isEmpty;
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BusyMarkSidebarHeader(
          key: const ValueKey('workspace-sidebar-first-content'),
          title: l.bookmarks,
          leading: const Icon(BusyMarkGlyphs.bookmark),
          actions: [
            if (catalog != null) ...[
              BusyMarkHeaderIconButton(
                tooltip: l.bookmarkListNew,
                icon: BusyMarkGlyphs.add,
                onPressed: () => _action(_Action.create, catalog),
              ),
              BusyMarkHeaderIconButton(
                tooltip: l.bookmarkSearch,
                icon: BusyMarkGlyphs.search,
                onPressed: () => ref
                    .read(searchSessionProvider.notifier)
                    .openCategory(SearchCategory.bookmarks),
              ),
              BusyMarkHeaderPopupMenuButton<_Action>.native(
                tooltip: l.actions,
                icon: BusyMarkGlyphs.menuVertical,
                itemBuilder: (_) => [
                  bookmarkMenuItem(context, _Action.add),
                  BusyMarkPopupMenuItem(
                    value: _Action.refresh,
                    label: l.refreshAction,
                    icon: BusyMarkGlyphs.refresh,
                  ),
                  BusyMarkPopupMenuItem(
                    value: _Action.missing,
                    label: l.bookmarkRemoveMissing,
                    icon: BusyMarkGlyphs.delete,
                    enabled: catalog.entries.isNotEmpty,
                  ),
                ],
                onSelected: (a) => _action(a, catalog),
              ),
            ],
          ],
        ),
        if (data.hasError)
          BusyMarkActionRow(
            title: l.bookmarkFailure,
            subtitle: l.workspaceRecoveryRetry,
            leading: const Icon(BusyMarkGlyphs.warning),
            onTap: () => ref.invalidate(bookmarksProvider),
          ),
        if (catalog != null)
          Expanded(
            child: Focus(
              canRequestFocus: false,
              onKeyEvent: (_, event) => _key(catalog, event),
              child: ListView.builder(
                controller: scroll,
                padding: BusyMarkInsets.sidebarList,
                itemCount: rows.length + (addRow ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == rows.length) {
                    return BusyMarkActionRow(
                      title: l.addBookmark,
                      leading: const Icon(BusyMarkGlyphs.add),
                      onTap: () => _action(_Action.add, catalog),
                    );
                  }
                  final (group, item) = rows[index];
                  return _row(catalog, group, item);
                },
              ),
            ),
          ),
      ],
    );
  }
}
