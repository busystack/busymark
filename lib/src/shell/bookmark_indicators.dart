import 'dart:async';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart'
    show Divider, MaterialLocalizations, Theme, TimeOfDay, Tooltip;

import '../app/busymark_design.dart';
import '../app/busymark_dialogs.dart';
import '../app/busymark_glyphs.dart';
import '../app/localization.dart';
import '../bookmarks/bookmark.dart';
import '../bookmarks/bookmark_store.dart';
import '../document/document_buffer.dart';
import '../editor/editor_markers.dart';
import '../markdown/document_outline.dart';
import '../nextcloud_notes/application/nextcloud_connection.dart';
import '../workspace/bookmark_resolution.dart';
import '../workspace/workspace_controller.dart';
import 'bookmark_actions.dart';
import 'bookmark_icons.dart';

typedef _Match = ({String list, Bookmark item});
typedef _Destination = ({Object resource, bool anchored});

final bookmarkNoteChanges = StreamProvider.autoDispose<int>((ref) async* {
  final notes = await ref.watch(nextcloudNotesRepositoryProvider.future);
  var revision = 0;
  yield revision;
  yield* notes.changes.map((_) => ++revision);
});

/// The lookup key narrows the candidates. Only the resolver can certify the
/// filesystem identity (including the owner) or the account and local ID.
final _index = Provider((ref) {
  final catalog = ref.watch(bookmarksProvider).value;
  final index = <_Destination, List<_Match>>{};
  if (catalog != null) {
    for (final list in catalog.lists) {
      for (final item in list.entries) {
        final t = item.target;
        final key = (resource: t.note ?? t.path, anchored: t.anchor != null);
        (index[key] ??= []).add((list: catalog.listLabel(list), item: item));
      }
    }
  }
  return index;
});

Object? bufferResource(DocumentBuffer? buffer) =>
    buffer?.remoteNote ?? buffer?.filePath;

/// Discard derived labels, resolved markers and their widget builders.
/// Rebuild them from the existing catalog and current (possibly dirty) text.
void refreshBookmarkIndicators(WidgetRef ref) => ref.invalidate(_index);

/// One subscription per mounted destination, shared by all its representations.
/// Periodic checks only test availability. Resolve text once per revision or
/// when a previously inaccessible destination comes back.
final _matches = StreamProvider.autoDispose.family<_Resolved, _Destination>((
  ref,
  key,
) {
  final candidates = ref.watch(_index.select((index) => index[key]));
  if (candidates == null) return const Stream.empty();
  if (key.resource is NextcloudNoteReference) {
    ref.watch(bookmarkNoteChanges);
  }
  final buffer = key.anchored
      ? ref.watch(
          workspaceControllerProvider.select((s) {
            final b = s.activeBuffer;
            return bufferResource(b) == key.resource && b != null
                ? (b.opening, b.revision, b.text, b.diskState, b.diskSnapshot)
                : null;
          }),
        )
      : null;
  if (key.anchored && buffer == null) return const Stream.empty();
  final stream = StreamController<_Resolved>();
  List<_Match>? available;
  bool busy = false;
  Future<void> check() async {
    if (busy || !ref.mounted) return;
    busy = true;
    try {
      final resolver = bookmarkResolver(ref.container);
      final current = await resolver.resolveMany(
        candidates.map((m) => m.item),
        missingOnly: true,
        isCurrent: () => ref.mounted,
      );
      if (!ref.mounted) return;
      final next = candidates
          .where((m) => current[m.item.id] == BookmarkStatus.available)
          .toList();
      if (listEquals(available, next)) return;
      final resolved = _Resolved();
      if (buffer != null && next.isNotEmpty) {
        final byId = {for (final m in next) m.item.id: m};
        final offsets = await resolver.resolveAnchors(
          next.map((m) => m.item),
          buffer.$3,
          isCurrent: () => ref.mounted,
        );
        if (!ref.mounted) return;
        final validated = <Object, bool>{};
        for (final item in offsets.keys) {
          final t = item.target;
          final target = bookmarkResolutionKey(t);
          if (!validated.putIfAbsent(target, () => resolver.current(t))) {
            continue;
          }
          final value = offsets[item]!;
          resolved.add(byId[item.id]!, value.offset, value.line);
        }
        resolved.seal(buffer.$3);
      } else {
        resolved.resources.addAll(next);
      }
      available = next;
      stream.add(resolved);
    } on Object catch (error, stack) {
      available = null;
      if (ref.mounted) stream.addError(error, stack);
    } finally {
      busy = false;
    }
  }

  final retry = Timer.periodic(const Duration(seconds: 8), (_) => check());
  // Coalesce typing bursts. Disposing a revision cancels the pending parse.
  final initial = Timer(
    key.anchored ? const Duration(milliseconds: 100) : Duration.zero,
    check,
  );
  ref.onDispose(() {
    retry.cancel();
    initial.cancel();
    unawaited(stream.close());
  });
  return stream.stream;
}, retry: (_, _) => null);

class _Resolved {
  final resources = <_Match>[];
  final _lines = <int, List<_Match>>{};
  final _offsets = <int, List<_Match>>{};
  final _headings = <int, List<_Match>>{};
  final _positions = <int, Set<int>>{};
  EditorMarkers? editor;
  void add(_Match match, int offset, int line) {
    (_lines[line] ??= []).add(match);
    (_offsets[offset] ??= []).add(match);
    if (match.item.target.anchor?.headingId != null) {
      (_headings[offset] ??= []).add(match);
    } else {
      (_positions[line] ??= {}).add(offset);
    }
  }

  void seal(String source) {
    if (_offsets.isEmpty) return;
    editor = EditorMarkers(
      source: source,
      offsets: _offsets.keys.toList()..sort(),
      positionsByLine: _positions,
      byLine: (line) => _gutterMarker(_lines[line]),
      buildForOffsets: (offsets) =>
          BookmarkIndicator([for (final at in offsets) ..._offsets[at]!]),
    );
  }
}

final _active = Provider.autoDispose((ref) {
  final key = ref.watch(
    workspaceControllerProvider.select((s) => bufferResource(s.activeBuffer)),
  );
  if (key == null) return null;
  return ref.watch(_matches((resource: key, anchored: true))).asData?.value;
});

final editorBookmarkMarkers = Provider.autoDispose(
  (ref) => ref.watch(_active)?.editor,
);

Widget? _marker(List<_Match>? hits) =>
    hits == null || hits.isEmpty ? null : BookmarkIndicator(hits);

Widget? _gutterMarker(List<_Match>? hits) {
  final marker = _marker(hits);
  if (marker == null) return null;
  // Constrain the control itself so the full state background fits the slot.
  return SizedBox(
    width: BusyMarkSizes.compactIcon,
    height: BusyMarkSizes.sidebarTreeControl,
    child: marker,
  );
}

Widget? Function(DocumentOutlineHeading) outlineBookmarkMarkers(WidgetRef ref) {
  final active = ref.watch(_active);
  return (heading) => _marker(active?._headings[heading.sourceStartOffset]);
}

class ResourceBookmarks extends ConsumerWidget {
  const ResourceBookmarks(this.resource, {super.key});
  final Object resource;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = (resource: resource, anchored: false);
    final present = ref.watch(_index.select((index) => index.containsKey(key)));
    if (!present) return const SizedBox.shrink();
    return _marker(ref.watch(_matches(key)).asData?.value.resources) ??
        const SizedBox.shrink();
  }
}

typedef _Choice = ({Bookmark item, bool remove});

class BookmarkIndicator extends ConsumerStatefulWidget {
  const BookmarkIndicator(this._matches, {super.key});
  final List<_Match> _matches;

  @override
  ConsumerState<BookmarkIndicator> createState() => _BookmarkIndicatorState();
}

class _BookmarkIndicatorState extends ConsumerState<BookmarkIndicator> {
  final _focus = FocusNode(debugLabel: 'Bookmark indicator');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  String _label(_Match match) => '${match.list} · ${match.item.name}';

  Future<void> _open() async {
    if (ModalRoute.of(context)?.isCurrent == false) return;
    final matches = widget._matches;
    _focus.requestFocus();
    FocusManager.instance.applyFocusChangesIfNeeded();
    Tooltip.dismissAllToolTips();
    final id = matches.length == 1
        ? matches.single.item.id
        : await showBusyMarkAnchoredPopover<String>(
            context,
            label: context.l10n.bookmarks,
            builder: (context) => _BookmarkChoices(matches: matches),
          );
    if (!mounted || id == null || ModalRoute.of(context)?.isCurrent == false) {
      return;
    }
    final match = widget._matches.where((m) => m.item.id == id).firstOrNull;
    if (match != null) await _apply(await _inspect(match));
  }

  Future<_Choice?> _inspect(_Match match) async {
    late Future<void> dismissed;
    final choice = await showBusyMarkModalDialog<_Choice>(
      context,
      captureDismissal: (done) => dismissed = done,
      builder: (context) {
        final l = context.l10n;
        return BusyMarkDialogShell(
          title: l.bookmarkDetails,
          maxWidth: BusyMarkSizes.compactEditorWidth(context),
          actions: [
            BusyMarkDialogButton(
              label: l.delete,
              destructive: true,
              onPressed: () =>
                  Navigator.pop(context, (item: match.item, remove: true)),
            ),
            BusyMarkDialogButton(
              label: l.editAction,
              suggested: true,
              onPressed: () =>
                  Navigator.pop(context, (item: match.item, remove: false)),
            ),
          ],
          body: _BookmarkSummary(match: match),
        );
      },
    );
    // Navigator.pop returns before the modal barrier and its focus scope
    // are removed. Finish that transition before auto-focusing another dialog.
    if (choice != null) await dismissed;
    return choice;
  }

  Future<void> _apply(_Choice? choice) async {
    if (choice != null && mounted) {
      await editBookmarkDetails(ref, choice.item, remove: choice.remove);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final matches = widget._matches;
    final label = [
      l.bookmarks,
      for (final match in matches) _label(match),
    ].join('\n');
    List<BusyMarkPopupMenuItem<_Choice>> actions(Bookmark item) => [
      BusyMarkPopupMenuItem(
        value: (item: item, remove: false),
        label: l.bookmarkEdit,
        icon: BusyMarkGlyphs.edit,
      ),
      BusyMarkPopupMenuItem(
        value: (item: item, remove: true),
        label: l.bookmarkRemove,
        icon: BusyMarkGlyphs.delete,
      ),
    ];
    Future<void> menu([Offset? position]) async {
      final choice = await showBusyMarkNativeContextMenu<_Choice>(
        context,
        position,
        items: [
          if (matches.length == 1)
            ...actions(matches.single.item)
          else
            for (final (i, m) in matches.indexed)
              BusyMarkSubmenuItem<_Choice>(
                label: '${i + 1}. ${_label(m)}',
                icon: bookmarkIcon(m.item.target),
                items: actions(m.item),
              ),
        ],
      );
      await _apply(choice);
    }

    return Focus(
      canRequestFocus: false,
      onKeyEvent: (_, event) => handleBusyMarkContextMenuKey(event, menu)
          ? KeyEventResult.handled
          : KeyEventResult.ignored,
      child: GestureDetector(
        onSecondaryTapUp: (details) => menu(details.globalPosition),
        child: BusyMarkCompactIconButton(
          flat: true,
          size: BusyMarkSizes.sidebarTreeControl,
          glyphSize: BusyMarkSizes.iconSm,
          tooltip: label,
          semanticLabel: label,
          icon: BusyMarkGlyphs.bookmarked,
          foregroundColor: Theme.of(context).colorScheme.primary,
          focusNode: _focus,
          onPressed: _open,
        ),
      ),
    );
  }
}

class _BookmarkChoices extends StatelessWidget {
  const _BookmarkChoices({required this.matches});

  final List<_Match> matches;

  @override
  Widget build(BuildContext context) {
    final colors = BusyMarkSurfaceColors.of(context);
    final direction = Directionality.of(context);
    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.arrowDown): NextFocusIntent(),
        SingleActivator(LogicalKeyboardKey.arrowUp): PreviousFocusIntent(),
      },
      child: Focus(
        autofocus: true,
        skipTraversal: true,
        includeSemantics: false,
        child: ListView.separated(
          primary: false,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemCount: matches.length,
          separatorBuilder: (_, _) => Divider(
            height: BusyMarkStroke.hairline,
            thickness: BusyMarkStroke.hairline,
            color: colors.cardShade,
          ),
          itemBuilder: (context, index) {
            final match = matches[index];
            return BusyMarkActionRow(
              title: match.item.name,
              titleWidget: Text(match.item.name),
              subtitleWidget: Text(match.list),
              trailing: Icon(
                BusyMarkGlyphs.forwardFor(direction),
                size: BusyMarkSizes.iconSm,
                color: colors.mutedForeground,
              ),
              onTap: () => Navigator.pop(context, match.item.id),
            );
          },
        ),
      ),
    );
  }
}

class _BookmarkSummary extends StatelessWidget {
  const _BookmarkSummary({required this.match});

  final _Match match;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = BusyMarkSurfaceColors.of(context);
    final item = match.item;

    String timestamp(DateTime? value) {
      if (value == null) return l.bookmarkDateUnknown;
      final date = value.toLocal();
      final material = MaterialLocalizations.of(context);
      final time = material.formatTimeOfDay(
        TimeOfDay.fromDateTime(date),
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      );
      return '${material.formatShortDate(date)} · $time';
    }

    Widget detail(String label, String value) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: text.bodySmall?.copyWith(color: colors.mutedForeground),
        ),
        const SizedBox(height: BusyMarkSpacing.xxs),
        Text(value, style: text.bodyMedium),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(BusyMarkGlyphs.bookmarked, color: theme.colorScheme.primary),
            const SizedBox(width: BusyMarkSpacing.sm),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(item.name, style: text.titleLarge),
              ),
            ),
          ],
        ),
        if (item.description.isNotEmpty) ...[
          const SizedBox(height: BusyMarkSpacing.md),
          Text(item.description, style: text.bodyMedium),
        ],
        const Divider(height: BusyMarkSpacing.xxl),
        detail(l.bookmarkList, match.list),
        const SizedBox(height: BusyMarkSpacing.lg),
        LayoutBuilder(
          builder: (context, constraints) {
            final fullWidth =
                BusyMarkSizes.compactEditorWidth(context) -
                2 * BusyMarkSpacing.lg;
            final width = constraints.maxWidth < fullWidth
                ? constraints.maxWidth
                : (constraints.maxWidth - BusyMarkSpacing.lg) / 2;
            return Wrap(
              spacing: BusyMarkSpacing.lg,
              runSpacing: BusyMarkSpacing.md,
              children: [
                SizedBox(
                  width: width,
                  child: detail(l.bookmarkCreated, timestamp(item.createdAt)),
                ),
                SizedBox(
                  width: width,
                  child: detail(l.bookmarkUpdated, timestamp(item.updatedAt)),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
