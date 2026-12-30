import 'dart:async';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart'
    show Divider, MaterialLocalizations, Theme, TimeOfDay;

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
  // Trim only the square button's horizontal padding. The gutter can still
  // scale the whole stack down when a diagnostic shares this line.
  return SizedBox(
    width: BusyMarkSizes.compactIcon,
    height: BusyMarkSizes.sidebarTreeControl,
    child: FittedBox(
      fit: BoxFit.none,
      clipBehavior: Clip.hardEdge,
      child: marker,
    ),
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

class BookmarkIndicator extends ConsumerWidget {
  const BookmarkIndicator(this._matches, {super.key});
  final List<_Match> _matches;
  String _label(_Match match) => '${match.list} · ${match.item.name}';
  String _choiceLabel(int index) => '${index + 1}. ${_label(_matches[index])}';

  Future<_Choice?> _inspect(BuildContext context) async {
    var index = 0;
    late Future<void> dismissed;
    final choice = await showBusyMarkModalDialog<_Choice>(
      context,
      captureDismissal: (done) => dismissed = done,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) {
          final l = context.l10n;
          final match = _matches[index];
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
            body: _BookmarkSummary(
              key: ValueKey(match.item.id),
              match: match,
              switcher: _matches.length == 1
                  ? null
                  : BusyMarkMenuButton<int>(
                      tooltip: l.bookmarks,
                      items: [
                        for (final (i, _) in _matches.indexed)
                          BusyMarkPopupMenuItem(
                            value: i,
                            label: _choiceLabel(i),
                            checked: i == index,
                            trailingCheck: true,
                          ),
                      ],
                      onSelected: (i) => setState(() => index = i),
                      triggerBuilder: (context, trigger) => trigger.anchor(
                        child: BusyMarkCompactIconButton(
                          tooltip: l.bookmarks,
                          icon: BusyMarkGlyphs.downArrow,
                          focusNode: trigger.focusNode,
                          onPressed: trigger.onPressed,
                        ),
                      ),
                    ),
            ),
          );
        },
      ),
    );
    // Navigator.pop returns before the modal barrier and its focus scope
    // are removed. Finish that transition before auto-focusing another dialog.
    if (choice != null) await dismissed;
    return choice;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final label = [
      l.bookmarks,
      for (final match in _matches) _label(match),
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
    Future<void> apply(_Choice? choice) async {
      if (choice != null && context.mounted) {
        await editBookmarkDetails(ref, choice.item, remove: choice.remove);
      }
    }

    Future<void> menu([Offset? position]) async {
      final choice = await showBusyMarkNativeContextMenu<_Choice>(
        context,
        position,
        items: [
          if (_matches.length == 1)
            ...actions(_matches.single.item)
          else
            for (final (i, m) in _matches.indexed)
              BusyMarkSubmenuItem<_Choice>(
                label: _choiceLabel(i),
                icon: bookmarkIcon(m.item.target),
                items: actions(m.item),
              ),
        ],
      );
      await apply(choice);
    }

    return Focus(
      canRequestFocus: false,
      onKeyEvent: (_, event) => handleBusyMarkContextMenuKey(event, menu)
          ? KeyEventResult.handled
          : KeyEventResult.ignored,
      child: GestureDetector(
        onSecondaryTapUp: (details) => menu(details.globalPosition),
        child: BusyMarkCompactIconButton(
          size: BusyMarkSizes.sidebarTreeControl,
          glyphSize: BusyMarkSizes.sidebarTreeControl,
          tooltip: label,
          semanticLabel: label,
          icon: BusyMarkGlyphs.bookmarked,
          foregroundColor: Theme.of(context).colorScheme.primary,
          overlayColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.hovered)
                ? BusyMarkLinuxPalette.transparent
                : null,
          ),
          onPressed: () async => apply(await _inspect(context)),
        ),
      ),
    );
  }
}

class _BookmarkSummary extends StatelessWidget {
  const _BookmarkSummary({super.key, required this.match, this.switcher});

  final _Match match;
  final Widget? switcher;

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
                liveRegion: switcher != null,
                child: Text(item.name, style: text.titleLarge),
              ),
            ),
            ?switcher,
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
