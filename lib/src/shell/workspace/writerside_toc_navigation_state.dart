import 'package:path/path.dart' as p;

import '../../document/workspace_model.dart';
import '../../writerside/writerside_model.dart';
import 'tree_selection.dart';
import 'writerside_toc_tree.dart';

/// Owns positional navigation state for one Writerside sidebar. Focus,
/// scrolling, preferences and commands stay with the mounted view.
final class TocTreeNavigation {
  TocTreeNavigation(Workspace workspace, {String? storedInstanceId})
    : _structure = tocStructureSignature(workspace) {
    selectInstance(
      workspace,
      _preferredTocInstanceTreePath(
        workspace,
        storedInstanceId: storedInstanceId,
      ),
    );
  }

  String _structure;
  String? _treePath;
  String? _activeKey;
  String? _anchor;
  Set<String> _selected = const {};
  final _expanded = <String>{};
  List<TocTreeClipboardEntry> _cut = const [];
  WritersideInstance? _visibleInstance;
  List<TocTreeEntry>? _visible;

  List<TocTreeClipboardEntry> get cutEntries => _cut;

  void cut(List<TocTreeClipboardEntry> entries) {
    _cut = List.unmodifiable(entries);
  }

  void cancelCut() => _cut = const [];

  String? get treePath => _treePath;
  String? get activeKey => _activeKey;
  Set<String> get selectedKeys => _selected;

  WritersideInstance instanceFor(WritersideModule module) =>
      tocInstanceForTreePath(module, _treePath) ??
      _defaultWritersideInstance(module);

  List<TocTreeEntry> visibleEntries(WritersideInstance instance) {
    if (!identical(instance, _visibleInstance)) {
      _visibleInstance = instance;
      _visible = null;
    }
    return _visible ??= List.unmodifiable(
      visibleTocTreeEntries(instance.navigationTocRoots, _expanded),
    );
  }

  bool isExpanded(String key) => _expanded.contains(key);

  void setExpanded(String key, bool expanded) {
    final changed = expanded ? _expanded.add(key) : _expanded.remove(key);
    if (changed) _visible = null;
  }

  void clearSelection() {
    cancelCut();
    _activeKey = null;
    _selected = const {};
    _anchor = null;
  }

  void selectInstance(Workspace workspace, String? path) {
    clearSelection();
    _treePath = path;
    _followActiveTopic(workspace, resetExpansion: true);
  }

  void activateCreatedInstance(String path) {
    clearSelection();
    _treePath = path;
  }

  void update(
    Workspace previous,
    Workspace workspace, {
    String? storedInstanceId,
  }) {
    final replaced = workspace.id != previous.id;
    // Editing text and switching tabs reuse the parsed instance inventory.
    final sameTrees = identical(
      previous.writersideModule?.instances,
      workspace.writersideModule?.instances,
    );
    final next = sameTrees ? _structure : tocStructureSignature(workspace);
    if (replaced || _structure != next) {
      // Insertions and moves can invalidate otherwise unrelated positional keys.
      _structure = next;
      selectInstance(
        workspace,
        _preferredTocInstanceTreePath(
          workspace,
          currentTreePath: replaced ? null : _treePath,
          storedInstanceId: storedInstanceId,
        ),
      );
      if (replaced) return;
    }
    if (workspace.activeFilePath == previous.activeFilePath) return;
    final path = tocInstanceTreePathForActiveFile(
      workspace,
      preferredTreePath: _treePath,
    );
    final switched =
        path != null && (_treePath == null || !p.equals(path, _treePath!));
    _treePath = path ?? _treePath;
    _followActiveTopic(workspace, resetExpansion: switched);
  }

  void _followActiveTopic(Workspace workspace, {required bool resetExpansion}) {
    _activeKey = null;
    if (resetExpansion) {
      _expanded.clear();
      _visible = null;
    }
    final module = workspace.writersideModule;
    final active = workspace.activeFilePath;
    if (module == null ||
        module.instances.isEmpty ||
        (active == null && !resetExpansion)) {
      return;
    }

    // Highlight the first projected occurrence. Automatic expansion follows
    // only the first local occurrence under each root, excluding imported topics.
    bool visit(TocNode node, String key) {
      if (resetExpansion && node.children.isNotEmpty) _expanded.add(key);
      final reference = node.topicReference;
      final matches =
          (!resetExpansion || _activeKey == null) &&
          active != null &&
          reference != null &&
          module.topicByReference(reference)?.filePath == active;
      if (matches) _activeKey ??= key;
      if (!resetExpansion && matches && node.origin == null) return true;
      for (var i = 0; i < node.children.length; i++) {
        if (visit(node.children[i], '$key/$i')) {
          setExpanded(key, true);
          return true;
        }
      }
      return false;
    }

    final roots = instanceFor(module).navigationTocRoots;
    for (var i = 0; i < roots.length; i++) {
      visit(roots[i], '$i');
    }
  }

  void select(String key) {
    _activeKey = _anchor = key;
    _selected = Set.unmodifiable([key]);
  }

  void selectRow(
    List<TocTreeEntry> entries,
    int index,
    TreeSelectionModifiers modifiers,
  ) {
    final update = updatedTreeSelection(
      visibleKeys: [for (final entry in entries) entry.pathKey],
      selectedKeys: _selected,
      anchorKey: _anchor,
      clickedIndex: index,
      modifiers: modifiers,
    );
    _activeKey = entries[index].pathKey;
    _selected = Set.unmodifiable(update.selectedKeys);
    _anchor = update.anchorKey;
  }

  void reveal(List<List<int>> paths, {bool expandTargets = false}) {
    if (paths.isEmpty) return;
    _activeKey = _anchor = paths.first.join('/');
    _selected = Set.unmodifiable(paths.map((path) => path.join('/')));
    for (final path in paths) {
      final depth = expandTargets ? path.length : path.length - 1;
      for (var i = 1; i <= depth; i++) {
        setExpanded(path.take(i).join('/'), true);
      }
    }
  }
}

String? _preferredTocInstanceTreePath(
  Workspace workspace, {
  String? currentTreePath,
  String? storedInstanceId,
}) {
  final module = workspace.writersideModule;
  if (module == null || module.instances.isEmpty) {
    return null;
  }
  if (currentTreePath == null && storedInstanceId != null) {
    final stored = module.instances
        .where((instance) => instance.id == storedInstanceId)
        .firstOrNull;
    if (stored != null) return stored.sourceTreePath;
  }
  final current = tocInstanceForTreePath(module, currentTreePath);
  if (current != null) {
    return current.sourceTreePath;
  }
  return tocInstanceTreePathForActiveFile(workspace) ??
      _defaultWritersideInstance(module).sourceTreePath;
}

WritersideInstance _defaultWritersideInstance(WritersideModule module) {
  return module.instances
          .where((instance) => !instance.isLibrary)
          .firstOrNull ??
      module.instances.first;
}
