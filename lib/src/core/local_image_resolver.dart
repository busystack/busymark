import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;

import 'path_utils.dart';

String? debugLocalImageHomeDirectoryOverride;
Map<String, String>? debugLocalImageEnvironmentOverride;

typedef _ByName = Map<String, List<String>>;

_ByName _groupPaths(List<String> paths) {
  final result = <String, List<String>>{};
  for (final path in paths..sort()) {
    (result[p.basename(path)] ??= []).add(path);
  }
  return result;
}

/// Stop the listing itself at the budget. Directories and links also count.
Future<Map<String, List<String>>> indexLocalMediaEntries(
  Stream<FileSystemEntity> entries, {
  required int limit,
}) async {
  if (limit <= 0) return const {};
  final paths = <String>[];
  try {
    await for (final entry in entries.take(limit)) {
      if (entry is File) paths.add(entry.path);
    }
  } on FileSystemException {
    return const {};
  }
  return _groupPaths(paths);
}

Future<_ByName> _scanImages(String root, int limit) => Isolate.run(
  () => indexLocalMediaEntries(
    Directory(root).list(recursive: true, followLinks: false),
    limit: limit,
  ),
  debugName: 'BusyMark local media',
);

Future<_ByName> _indexInventory(List<String> paths) => Isolate.run(
  () => _groupPaths(paths),
  debugName: 'BusyMark media inventory',
);

/// A directory snapshot shared by diagnostics and document views. Store only
/// candidate names: a hit must still pass canonical file and root checks.
class LocalMediaIndex {
  LocalMediaIndex({
    this.maxEntries = defaultLimit,
    Future<Map<String, List<String>>> Function(String, int) scan = _scanImages,
  }) : _scan = scan;

  static const defaultLimit = 10000;
  final int maxEntries;
  final Future<_ByName> Function(String, int) _scan;
  _ByName? _inventory;
  final _roots = <String, _ByName>{};
  final _loading = <String, Future<_ByName>>{};

  static Future<LocalMediaIndex> fromScan(WorkspaceScanResult result) async {
    final index = LocalMediaIndex();
    if (result.traversalComplete && result.entities.length <= defaultLimit) {
      index._inventory = await _indexInventory([
        for (final file in result.entities.whereType<File>()) file.path,
      ]);
    }
    return index;
  }

  /// Direct candidates and indexed hits are immediately available. Only a
  /// bare name missing from an unindexed root needs a background traversal.
  FutureOr<String?> resolve({
    required String activeFilePath,
    required String destination,
    String? workspaceRoot,
    String? writersideRoot,
    String imagesDir = 'images',
  }) => _resolve(
    activeFilePath: activeFilePath,
    destination: destination,
    workspaceRoot: workspaceRoot,
    writersideRoot: writersideRoot,
    imagesDir: imagesDir,
    index: this,
    discover: true,
  );

  Future<_ByName> _load(String root) => _loading.putIfAbsent(root, () async {
    try {
      return _roots[root] = await _scan(root, maxEntries);
    } finally {
      _loading.remove(root);
    }
  });
}

/// Expands the home-directory syntax accepted by BusyMark's local-media
/// resolver while leaving all other paths unchanged.
///
/// Callers must still validate the resulting path against their own allowed
/// roots before reading it.
String expandLocalMediaHomePath(String value) => _expandHomeDirectory(value);

/// Synchronous callers can use direct paths and an existing snapshot. They
/// never enumerate directories. Use LocalMediaIndex.resolve for discovery.
String? resolveLocalMediaPath({
  required String activeFilePath,
  required String destination,
  String? workspaceRoot,
  String? writersideRoot,
  String imagesDir = 'images',
  LocalMediaIndex? index,
}) =>
    _resolve(
          activeFilePath: activeFilePath,
          destination: destination,
          workspaceRoot: workspaceRoot,
          writersideRoot: writersideRoot,
          imagesDir: imagesDir,
          index: index,
          discover: false,
        )
        as String?;

FutureOr<String?> _resolve({
  required String activeFilePath,
  required String destination,
  required String? workspaceRoot,
  required String? writersideRoot,
  required String imagesDir,
  required LocalMediaIndex? index,
  required bool discover,
}) {
  final decoded = _decodeImageDestination(destination.trim());
  if (decoded.isEmpty) {
    return null;
  }
  final expanded = _expandHomeDirectory(decoded);
  if (p.isAbsolute(expanded)) {
    return _canonicalExistingFile(expanded);
  }
  final allowedRoots = _canonicalAllowedImageRoots(
    workspaceRoot: workspaceRoot,
    writersideRoot: writersideRoot,
    imagesDir: imagesDir,
  );
  if (allowedRoots.isEmpty) {
    return null;
  }
  final candidates = <String>[];
  candidates.add(p.normalize(p.join(p.dirname(activeFilePath), expanded)));
  if (workspaceRoot != null) {
    candidates
      ..add(p.normalize(p.join(workspaceRoot, expanded)))
      ..add(p.normalize(p.join(workspaceRoot, imagesDir, expanded)));
  }
  if (writersideRoot != null) {
    candidates.addAll(
      _writersideImageCandidates(
        rootPath: writersideRoot,
        imagesDir: imagesDir,
        activeFilePath: activeFilePath,
        destination: expanded,
      ),
    );
  }

  for (final candidate in candidates.toSet()) {
    final resolved = _canonicalExistingFileWithinAllowedRoots(
      candidate,
      allowedRoots,
    );
    if (resolved != null) {
      return resolved;
    }
  }

  if (index == null || index.maxEntries <= 0 || p.split(expanded).length != 1) {
    return null;
  }
  final root = writersideRoot ?? workspaceRoot;
  if (root == null) return null;
  final imagesRoot = _canonicalExistingDirectory(p.join(root, imagesDir));
  if (imagesRoot == null || !_isWithinAnyRoot(imagesRoot, allowedRoots)) {
    return null;
  }
  String? find(_ByName names) {
    for (final path in names[expanded] ?? const <String>[]) {
      if (!p.isWithin(imagesRoot, path)) continue;
      final resolved = _canonicalExistingFileWithinAllowedRoots(
        path,
        allowedRoots,
      );
      if (resolved != null) return resolved;
    }
    return null;
  }

  final names = index._inventory ?? index._roots[imagesRoot];
  if (names != null) return find(names);
  return discover ? index._load(imagesRoot).then(find) : null;
}

List<String> _canonicalAllowedImageRoots({
  required String? workspaceRoot,
  required String? writersideRoot,
  required String imagesDir,
}) {
  final roots = <String>[];
  if (workspaceRoot != null) {
    final canonical = _canonicalExistingDirectory(workspaceRoot);
    if (canonical != null) {
      roots.add(canonical);
    }
  }
  if (writersideRoot != null) {
    final canonical = _canonicalExistingDirectory(
      p.join(writersideRoot, imagesDir),
    );
    if (canonical != null) {
      roots.add(canonical);
    }
  }
  return roots.toSet().toList();
}

String? _canonicalExistingDirectory(String path) {
  try {
    final directory = Directory(p.normalize(p.absolute(path)));
    if (!directory.existsSync()) {
      return null;
    }
    return p.normalize(directory.resolveSymbolicLinksSync());
  } on FileSystemException {
    return null;
  }
}

String? _canonicalExistingFile(String path) {
  try {
    final file = File(p.normalize(p.absolute(path)));
    if (!file.existsSync()) {
      return null;
    }
    final canonical = p.normalize(file.resolveSymbolicLinksSync());
    final type = FileSystemEntity.typeSync(canonical, followLinks: false);
    return type == FileSystemEntityType.file ? canonical : null;
  } on FileSystemException {
    return null;
  }
}

String? _canonicalExistingFileWithinAllowedRoots(
  String path,
  List<String> allowedRoots,
) {
  try {
    final canonical = _canonicalExistingFile(path);
    if (canonical == null) {
      return null;
    }
    if (!_isWithinAnyRoot(canonical, allowedRoots)) {
      return null;
    }
    return canonical;
  } on FileSystemException {
    return null;
  }
}

List<String> _writersideImageCandidates({
  required String rootPath,
  required String imagesDir,
  required String activeFilePath,
  required String destination,
}) {
  final imagesRoot = p.normalize(p.join(rootPath, imagesDir));
  final activeStem = p.basenameWithoutExtension(activeFilePath);
  final sluggedStem = slugForHeading(activeStem);
  return [
    p.normalize(p.join(imagesRoot, destination)),
    p.normalize(p.join(imagesRoot, activeStem, destination)),
    p.normalize(p.join(imagesRoot, activeStem.toLowerCase(), destination)),
    p.normalize(p.join(imagesRoot, sluggedStem, destination)),
  ];
}

bool _isWithinAnyRoot(String candidate, Iterable<String> roots) {
  return roots.any(
    (root) => p.equals(root, candidate) || p.isWithin(root, candidate),
  );
}

String _decodeImageDestination(String value) {
  final suffix = value.indexOf(RegExp(r'[?#]'));
  final path = suffix == -1 ? value : value.substring(0, suffix);
  try {
    return Uri.decodeComponent(path);
  } on FormatException {
    return path;
  }
}

String _expandHomeDirectory(String value) {
  if (value != '~' && !value.startsWith('~/') && !value.startsWith(r'~\')) {
    return value;
  }
  final environment =
      debugLocalImageEnvironmentOverride ?? Platform.environment;
  final home =
      debugLocalImageHomeDirectoryOverride ??
      _firstNonEmpty([
        environment['SNAP_REAL_HOME'],
        environment['HOME'],
        environment['USERPROFILE'],
      ]);
  if (home == null || home.trim().isEmpty) {
    return value;
  }
  if (value == '~') {
    return p.normalize(home);
  }
  return p.normalize(p.join(home, value.substring(2)));
}

String? _firstNonEmpty(Iterable<String?> values) {
  for (final value in values) {
    if (value != null && value.trim().isNotEmpty) {
      return value;
    }
  }
  return null;
}
