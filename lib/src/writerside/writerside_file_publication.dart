import 'dart:io';

import 'package:path/path.dart' as p;

import '../core/anchored_path_guard.dart';
import '../core/atomic_file_exceptions.dart';
import '../core/busymark_exception.dart';
import '../core/file_publication.dart';
import '../core/linux_atomic_file_api.dart';
import '../core/path_utils.dart';
import '../core/recoverable_file_replacement.dart';
import '../core/save_destination.dart';

Future<AnchoredPathResolution> resolveWritersideEditPath(
  CanonicalPathAnchor anchor,
  String path, {
  bool allowRoot = false,
  bool allowMissingAncestors = false,
  String unsafeCode = 'writerside.topic-file.path-unsafe',
}) async {
  try {
    return await resolveAnchoredPath(
      anchor,
      normalizePath(path),
      allowRoot: allowRoot,
      allowMissingAncestors: allowMissingAncestors,
    );
  } on AnchoredPathViolation catch (error) {
    throw BusyMarkException(unsafeCode, args: {'path': error.path});
  }
}

Future<AnchoredPathResolution> resolveWritersideTreePath(
  CanonicalPathAnchor anchor,
  String path,
) => resolveWritersideEditPath(
  anchor,
  path,
  unsafeCode: 'writerside.topic.tree-file-missing',
);

/// Each operation keeps its staging name and localized error codes.
enum WritersideFileUpdate {
  toc('toc-edit', 'writerside.toc'),
  topicCreation('topic-create', 'writerside.topic'),
  topicRename('topic-edit', 'writerside.topic-file');

  const WritersideFileUpdate(this._purpose, this._errors);

  final String _purpose;
  final String _errors;

  Future<void> replace(
    CanonicalPathAnchor anchor,
    String path,
    String source, {
    required String expectedCurrentSource,
    GuardFilePublication publish = publishDirectly,
    Future<void> Function(String)? beforePublish,
    Future<void> Function()? validateBeforePublish,
  }) async {
    Future<AnchoredPathResolution> resolve(String candidate) =>
        this == topicRename
        ? resolveWritersideEditPath(anchor, candidate, allowRoot: false)
        : resolveWritersideTreePath(anchor, candidate);

    Future<File> checkedTarget() async {
      final target = await resolve(path);
      final file = File(target.path);
      if (target.type != FileSystemEntityType.file ||
          await file.readAsString() != expectedCurrentSource) {
        throw BusyMarkException(
          '$_errors.tree-changed',
          args: {'path': target.path},
        );
      }
      return file;
    }

    final target = await checkedTarget();
    final reviewed = SaveDestination.inspect(target.path);
    if (!reviewed.replacesRegularFile) {
      throw BusyMarkException(
        '$_errors.tree-changed',
        args: {'path': target.path},
      );
    }
    final initialStat = this == topicRename ? null : await target.stat();
    final temporary = await createWritersideStagingFile(
      target.path,
      _purpose,
      resolve: resolve,
    );
    if (temporary == null) {
      throw BusyMarkException(
        '$_errors.temporary-file-failed',
        args: {'path': target.path},
      );
    }
    final api = LinuxAtomicFileApi.instance;
    int? pinned;
    SaveDestination? cleanup;
    var preserveStaging = false;
    try {
      await temporary.writeAsString(source, flush: true);
      // Rename may update references in several modules. Recheck each
      // source after staging before copying its current permissions.
      final checked = this == topicRename ? await checkedTarget() : target;
      await copyWritersideFileMode(
        initialStat ?? await checked.stat(),
        temporary,
      );
      final candidate = SaveDestination.inspect(temporary.path);
      cleanup = candidate;
      // Keep the reviewed inode alive through reconciliation, including on
      // filesystems where statx cannot distinguish reused inode numbers.
      pinned = api.pinEntry(checked.path);
      reviewed.requireCurrent(checked.path);
      await publish(
        [FilePublication.replace(checked.path, temporary.path)],
        () async {
          await beforePublish?.call(checked.path);
          await validateBeforePublish?.call();
          final current = await checkedTarget();
          candidate.requireCurrent(temporary.path);
          await replaceStagedFile(
            staged: temporary,
            target: current.path,
            authorization: reviewed,
            acceptDisplaced: (path) async =>
                await File(path).readAsString() == expectedCurrentSource,
            ownsPublished: candidate.acceptsDisplaced,
          );
          cleanup = reviewed;
        },
      );
    } on AtomicFileChangedException catch (error) {
      preserveStaging = error.recoveryPath == temporary.path;
      if (error.recoveryPath != null) rethrow;
      throw BusyMarkException(
        '$_errors.tree-changed',
        args: {'path': target.path},
      );
    } finally {
      try {
        if (!preserveStaging &&
            cleanup?.acceptsDisplaced(temporary.path) != false) {
          await temporary.delete();
        }
      } on FileSystemException {
        // Cleanup cannot undo publication or hide the original conflict.
      } finally {
        if (pinned != null) api.closeDescriptor(pinned);
      }
    }
  }
}

Future<File?> createWritersideStagingFile(
  String targetPath,
  String purpose, {
  Future<AnchoredPathResolution> Function(String path)? resolve,
}) async {
  for (var attempt = 0; attempt < 100; attempt += 1) {
    final name =
        '.${p.basename(targetPath)}.busymark-$purpose-'
        '$pid-${DateTime.now().microsecondsSinceEpoch}-$attempt';
    final candidatePath = p.join(p.dirname(targetPath), name);
    final resolution = resolve == null ? null : await resolve(candidatePath);
    if (resolution != null &&
        resolution.type != FileSystemEntityType.notFound) {
      continue;
    }
    try {
      return await File(
        resolution?.path ?? candidatePath,
      ).create(exclusive: true);
    } on FileSystemException {
      continue;
    }
  }
  return null;
}

Future<void> copyWritersideFileMode(FileStat sourceStat, File target) async {
  if (Platform.isWindows) {
    return;
  }
  final mode = (sourceStat.mode & 0xfff).toRadixString(8);
  final result = await Process.run('chmod', [mode, target.path]);
  if (result.exitCode != 0) {
    throw FileSystemException(
      'Failed to apply file mode $mode: ${result.stderr}',
      target.path,
    );
  }
}

/// Exclusive creation and rollback are scoped to the owning operation.
/// A failed create must never delete a file installed by another writer.
Future<void> createWritersideTopicFile(
  CanonicalPathAnchor anchor,
  String path,
  String source, {
  FileStat? renameSource,
  Future<void> Function(String)? beforeCreate,
}) async {
  final renaming = renameSource != null;
  Future<AnchoredPathResolution> resolve(String candidate) => renaming
      ? resolveWritersideEditPath(anchor, candidate, allowRoot: false)
      : resolveWritersideEditPath(
          anchor,
          candidate,
          unsafeCode: 'writerside.topic.file-exists',
        );
  final target = await resolve(path);
  if (target.type != FileSystemEntityType.notFound) {
    throw BusyMarkException(
      renaming
          ? 'writerside.topic-file.target-exists'
          : 'writerside.topic.file-exists',
      args: {'path': target.path},
    );
  }
  final file = File(target.path);
  await beforeCreate?.call(file.path);
  await file.create(exclusive: true);
  try {
    final created = await resolve(file.path);
    if (created.type != FileSystemEntityType.file) {
      throw BusyMarkException(
        renaming
            ? 'writerside.topic-file.target-unsafe'
            : 'writerside.topic.file-exists',
        args: {'path': created.path},
      );
    }
    final destination = File(created.path);
    if (renaming) await copyWritersideFileMode(renameSource, destination);
    await destination.writeAsString(source, flush: true);
  } on Object {
    await rollbackCreatedTopic(anchor, file.path, source);
    rethrow;
  }
}

Future<void> rollbackCreatedTopic(
  CanonicalPathAnchor anchor,
  String path,
  String expectedSource,
) async {
  try {
    final target = await resolveAnchoredPath(anchor, path, allowRoot: false);
    if (target.type == FileSystemEntityType.file &&
        await File(target.path).readAsString() == expectedSource) {
      await File(target.path).delete();
    }
  } on Object {
    // Keep the original failure and leave uncertain contents in place.
  }
}
