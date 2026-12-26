import 'package:path/path.dart' as p;

import '../document/workspace_model.dart';

typedef WorkspaceFileTreeEntry = ({WorkspaceFileTreeNode node, int depth});

class WorkspaceFileTreeNode {
  const WorkspaceFileTreeNode._(
    this.name,
    this.relativePath,
    this.absolutePath,
    this.file,
    this.children,
  );

  final String name;
  final String relativePath;
  final String absolutePath;
  final DocumentFile? file;
  final List<WorkspaceFileTreeNode> children;

  bool get isFolder => file == null;
}

/// One Files tab owns this projection. Workspace copies made for typing,
/// diagnostics and selection share the inventory lists. Never retain the whole
/// workspace, its editor sources or its rendered document here.
class WorkspaceFileTree {
  String? _id;
  String? _root;
  String? _active;
  List<DocumentFile>? _files;
  List<WorkspaceDirectory>? _directories;
  final _expanded = <String>{};
  List<WorkspaceFileTreeNode> _roots = const [];
  List<WorkspaceFileTreeEntry>? _visible;
  final _byPath = <String, WorkspaceFileTreeEntry>{};

  String? get workspaceId => _id;
  String? get activeFilePath => _active;

  static Object? inputs(WorkspaceState state) {
    final workspace = state.workspace;
    return workspace == null
        ? null
        : (
            workspace.id,
            workspace.filesystemRootPath,
            workspace.files,
            workspace.directories,
            workspace.activeFilePath,
          );
  }

  void update(Workspace workspace) {
    final reset = _id != workspace.id || _root != workspace.filesystemRootPath;
    final changed =
        reset ||
        !identical(_files, workspace.files) ||
        !identical(_directories, workspace.directories);
    if (changed) {
      _id = workspace.id;
      _root = workspace.filesystemRootPath;
      _files = workspace.files;
      _directories = workspace.directories;
      if (reset) _expanded.clear();
      final root = _Branch('', '');
      void insert(String path, String relative, [DocumentFile? file]) {
        final parts = _parts(path, relative);
        if (reset && file != null && parts.length > 1) {
          _expanded.add(parts.first);
        }
        var parent = root;
        for (final name in parts) {
          final prefix = parent.relativePath;
          parent = parent.children.putIfAbsent(
            name,
            () => _Branch(name, prefix.isEmpty ? name : '$prefix/$name'),
          );
        }
        if (file != null) parent.file = file;
      }

      for (final directory in workspace.directories) {
        insert(directory.absolutePath, directory.relativePath);
      }
      for (final file in workspace.files) {
        insert(file.absolutePath, file.relativePath, file);
      }
      _roots = root.sortedChildren(_root ?? '');
      _visible = null;
      _byPath.clear();
    }
    final path = workspace.activeFilePath;
    if ((reset || path != _active) && path != null) {
      final file = workspace.fileByPath(path);
      if (file != null) {
        final parts = _parts(file.absolutePath, file.relativePath);
        if (parts.length > 1) _expand(parts.take(parts.length - 1));
      }
    }
    _active = path;
  }

  List<String> _parts(String absolutePath, String relativePath) {
    final root = _root;
    if (root != null && p.isWithin(root, absolutePath)) {
      return p.split(p.relative(absolutePath, from: root));
    }
    return relativePath.split('/').where((part) => part.isNotEmpty).toList();
  }

  void revealDirectory(String directory) {
    final root = _root;
    if (root != null && p.isWithin(root, directory)) {
      _expand(p.split(p.relative(directory, from: root)));
    }
  }

  void _expand(Iterable<String> parts) {
    var path = '';
    for (final part in parts) {
      path = path.isEmpty ? part : '$path/$part';
      if (_expanded.add(path)) _visible = null;
    }
  }

  bool isExpanded(String path) => _expanded.contains(path);

  void toggle(String path) {
    if (!_expanded.remove(path)) _expanded.add(path);
    _visible = null;
  }

  List<WorkspaceFileTreeEntry> get visibleEntries => _visible ??= _flatten();

  WorkspaceFileTreeEntry? visibleEntryForPath(String path) {
    _visible ??= _flatten();
    return _byPath[p.normalize(path)];
  }

  List<WorkspaceFileTreeEntry> _flatten() {
    final entries = <WorkspaceFileTreeEntry>[];
    _byPath.clear();
    void visit(WorkspaceFileTreeNode node, int depth) {
      final entry = (node: node, depth: depth);
      entries.add(entry);
      _byPath[p.normalize(node.absolutePath)] = entry;
      if (node.isFolder && isExpanded(node.relativePath)) {
        for (final child in node.children) {
          visit(child, depth + 1);
        }
      }
    }

    for (final node in _roots) {
      visit(node, 0);
    }
    return List.unmodifiable(entries);
  }
}

class _Branch {
  _Branch(this.name, this.relativePath);

  final String name;
  final String relativePath;
  DocumentFile? file;
  final children = <String, _Branch>{};

  List<WorkspaceFileTreeNode> sortedChildren(String root) {
    if (children.isEmpty) return const [];
    final nodes = [
      for (final child in children.values)
        WorkspaceFileTreeNode._(
          child.name,
          child.relativePath,
          child.file?.absolutePath ?? p.join(root, child.relativePath),
          child.file,
          child.sortedChildren(root),
        ),
    ];
    nodes.sort((a, b) {
      if (a.isFolder != b.isFolder) return a.isFolder ? -1 : 1;
      final order = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      return order == 0 ? a.name.compareTo(b.name) : order;
    });
    return List.unmodifiable(nodes);
  }
}
