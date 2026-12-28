import 'package:path/path.dart' as p;

import '../../document/workspace_model.dart';
import '../../writerside/writerside_model.dart';
import '../../writerside/writerside_topic_creator.dart';

/// Rows use projected paths for display and authored paths for mutations.
/// Resolve both against the current tree after an asynchronous menu action.
class TocTreeEntry {
  const TocTreeEntry({
    required this.node,
    required this.depth,
    required this.path,
  });

  final TocNode node;
  final int depth;
  final List<int> path;

  String get pathKey => path.join('/');

  List<int>? get editPath => node.sourceTocPath;

  bool canEditStructureIn(String treePath) {
    return node.canEditStructure &&
        node.sourceTreePath != null &&
        p.equals(node.sourceTreePath!, treePath);
  }
}

List<TocTreeEntry> visibleTocTreeEntries(
  List<TocNode> nodes,
  Set<String> expandedNodeKeys,
) {
  final entries = <TocTreeEntry>[];
  void visit(TocNode node, int depth, List<int> path) {
    entries.add(TocTreeEntry(node: node, depth: depth, path: path));
    if (!expandedNodeKeys.contains(path.join('/'))) {
      return;
    }
    for (var index = 0; index < node.children.length; index += 1) {
      visit(node.children[index], depth + 1, [...path, index]);
    }
  }

  for (var index = 0; index < nodes.length; index += 1) {
    visit(nodes[index], 0, [index]);
  }
  return entries;
}

WritersideInstance? tocInstanceForTreePath(
  WritersideModule module,
  String? treePath,
) {
  if (treePath == null) {
    return null;
  }
  for (final instance in module.instances) {
    if (p.equals(instance.sourceTreePath, treePath)) {
      return instance;
    }
  }
  return null;
}

class TocTreeClipboardEntry {
  TocTreeClipboardEntry({
    required this.treePath,
    required List<int> nodePath,
    required this.nodeFingerprint,
    required this.nodeIdentity,
  }) : nodePath = List.unmodifiable(nodePath);

  final String treePath;
  final List<int> nodePath;
  final String nodeFingerprint;
  final WritersideTocNodeIdentity nodeIdentity;
}

List<TocTreeEntry> topLevelTocEntries(List<TocTreeEntry> entries) {
  final result = <TocTreeEntry>[];
  for (final entry in entries) {
    if (result.any(
      (candidate) => tocPathContains(candidate.path, entry.path),
    )) {
      continue;
    }
    result.add(entry);
  }
  return result;
}

bool _canPasteTocTreeEntry(
  TocTreeClipboardEntry source,
  String targetTreePath,
  List<int> targetPath,
) {
  if (!p.equals(source.treePath, targetTreePath) ||
      sameTocPath(source.nodePath, targetPath)) {
    return false;
  }
  return !tocPathContains(source.nodePath, targetPath);
}

bool canPasteTocTreeEntries(
  List<TocTreeClipboardEntry> sources,
  String targetTreePath,
  List<int> targetPath,
) => sources.every(
  (source) => _canPasteTocTreeEntry(source, targetTreePath, targetPath),
);

bool tocClipboardEntryStillMatches(
  Workspace workspace,
  TocTreeClipboardEntry source,
) {
  return _tocPathStillMatches(
    workspace,
    source.treePath,
    source.nodePath,
    source.nodeFingerprint,
  );
}

bool tocTreeEntryStillMatches(
  Workspace workspace,
  String treePath,
  TocTreeEntry entry,
) {
  if (!entry.canEditStructureIn(treePath)) {
    final module = workspace.writersideModule;
    final instance = module == null
        ? null
        : tocInstanceForTreePath(module, treePath);
    final current = instance == null
        ? null
        : _tocNodeAtPath(instance.navigationTocRoots, entry.path);
    return current != null &&
        tocNodeFingerprint(current) == tocNodeFingerprint(entry.node);
  }
  final rawNode = rawTocNodeForEntry(workspace, treePath, entry);
  return rawNode != null && _sameTocNodeAttributes(rawNode, entry.node);
}

TocNode? rawTocNodeForEntry(
  Workspace workspace,
  String treePath,
  TocTreeEntry entry,
) {
  final editPath = entry.editPath;
  for (final module in {
    if (workspace.writersideModule != null) workspace.writersideModule!,
    ...?workspace.writersideProject?.modulesByOrigin.values,
  }) {
    final instance = tocInstanceForTreePath(module, treePath);
    if (instance == null) continue;
    if (editPath != null) return _tocNodeAtPath(instance.tocRoots, editPath);
    final xmlPath = entry.node.sourceXmlPath;
    if (xmlPath == null) return null;
    Iterable<TocNode> authored(Iterable<WritersideTreeEntry> entries) sync* {
      for (final item in entries) {
        if (item is TocNode) {
          yield item;
          yield* authored(item.childEntries);
        } else if (item is WritersideTocSnippet) {
          yield* authored(item.entries);
        }
      }
    }

    return authored(instance.treeEntries)
        .where(
          (node) =>
              node.sourceXmlPath != null &&
              sameTocPath(node.sourceXmlPath!, xmlPath),
        )
        .firstOrNull;
  }
  return null;
}

bool _sameTocNodeAttributes(TocNode first, TocNode second) {
  return first.topicFileName == second.topicFileName &&
      first.referenceTopicFileName == second.referenceTopicFileName &&
      first.referenceInstanceId == second.referenceInstanceId &&
      first.href == second.href &&
      first.tocTitle == second.tocTitle &&
      first.id == second.id &&
      first.acceptsWebFileNames == second.acceptsWebFileNames &&
      first.acceptsWebFileNamesRef == second.acceptsWebFileNamesRef &&
      first.targetForAcceptWebFileNames == second.targetForAcceptWebFileNames &&
      first.instanceCondition == second.instanceCondition &&
      first.customFilter == second.customFilter &&
      first.origin == second.origin &&
      first.hidden == second.hidden &&
      first.workInProgress == second.workInProgress;
}

bool _tocPathStillMatches(
  Workspace workspace,
  String treePath,
  List<int> nodePath,
  String nodeFingerprint,
) {
  final module = workspace.writersideModule;
  if (module == null) {
    return false;
  }
  for (final instance in module.instances) {
    if (!p.equals(instance.sourceTreePath, treePath)) {
      continue;
    }
    final node = _tocNodeAtPath(instance.tocRoots, nodePath);
    return node != null && tocNodeFingerprint(node) == nodeFingerprint;
  }
  return false;
}

TocNode? _tocNodeAtPath(List<TocNode> roots, List<int> path) {
  if (path.isEmpty) {
    return null;
  }
  var siblings = roots;
  TocNode? node;
  for (final index in path) {
    if (index < 0 || index >= siblings.length) {
      return null;
    }
    node = siblings[index];
    siblings = node.children;
  }
  return node;
}

bool sameTocPath(List<int> first, List<int> second) {
  if (first.length != second.length) {
    return false;
  }
  for (var index = 0; index < first.length; index += 1) {
    if (first[index] != second[index]) {
      return false;
    }
  }
  return true;
}

bool tocPathContains(List<int> parent, List<int> candidate) {
  if (candidate.length <= parent.length) {
    return false;
  }
  for (var index = 0; index < parent.length; index += 1) {
    if (parent[index] != candidate[index]) {
      return false;
    }
  }
  return true;
}

void _writeField(StringBuffer buffer, String? value) {
  if (value == null) {
    buffer.write('-1:');
    return;
  }
  buffer
    ..write(value.length)
    ..write(':')
    ..write(value);
}

String tocStructureSignature(Workspace workspace) {
  final buffer = StringBuffer();
  final module = workspace.writersideModule;
  if (module == null) {
    return '';
  }
  for (final instance in module.instances) {
    _writeField(buffer, instance.sourceTreePath);
    buffer
      ..write(instance.navigationTocRoots.length)
      ..write(':');
    for (final node in instance.navigationTocRoots) {
      _writeField(buffer, tocNodeFingerprint(node));
    }
  }
  return buffer.toString();
}

String tocNodeFingerprint(TocNode node) {
  final buffer = StringBuffer();
  _writeField(buffer, node.id);
  _writeField(buffer, node.topicFileName);
  _writeField(buffer, node.referenceTopicFileName);
  _writeField(buffer, node.referenceInstanceId);
  _writeField(buffer, node.href);
  _writeField(buffer, node.tocTitle);
  _writeField(buffer, node.acceptsWebFileNames);
  _writeField(buffer, node.acceptsWebFileNamesRef);
  _writeField(buffer, node.targetForAcceptWebFileNames);
  _writeField(buffer, node.instanceCondition);
  _writeField(buffer, node.customFilter);
  _writeField(buffer, node.origin);
  _writeField(buffer, node.includeFrom);
  _writeField(buffer, node.includeElementId);
  _writeField(buffer, node.includeResolutionError);
  _writeField(buffer, node.span.filePath);
  buffer
    ..write(node.hidden ? '1:' : '0:')
    ..write(node.workInProgress ? '1:' : '0:')
    ..write(node.included ? '1:' : '0:')
    ..write(node.span.startOffset)
    ..write(':')
    ..write(node.span.endOffset)
    ..write(':')
    ..write(node.children.length)
    ..write(':');
  for (final child in node.children) {
    _writeField(buffer, tocNodeFingerprint(child));
  }
  return buffer.toString();
}

String? tocInstanceTreePathForActiveFile(
  Workspace workspace, {
  String? preferredTreePath,
}) {
  final module = workspace.writersideModule;
  final activeFilePath = workspace.activeFilePath;
  if (module == null || activeFilePath == null) {
    return null;
  }
  String? firstMatch;
  for (final instance in module.instances) {
    final matches = instance.navigationTocRoots
        .expand((node) => node.flatten())
        .any((node) {
          final reference = node.topicReference;
          return reference != null &&
              module.topicByReference(reference)?.filePath == activeFilePath;
        });
    if (!matches) {
      continue;
    }
    if (preferredTreePath != null &&
        p.equals(instance.sourceTreePath, preferredTreePath)) {
      return instance.sourceTreePath;
    }
    firstMatch ??= instance.sourceTreePath;
  }
  return firstMatch;
}
