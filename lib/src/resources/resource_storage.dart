import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../core/keyed_task_queue.dart';
import '../core/state_file_lock.dart';
import 'resource_transfer.dart';

final _operations = KeyedTaskQueue<String>();
const _backupPrefix = '.busymark-replaced-';
const _stagePrefix = '.busymark-resource-';
final _activeStages = <String>{};

Directory managedResourceRoot({
  required String applicationSupportRoot,
  required List<String> path,
  required Map<String, String> environment,
}) {
  final common = environment['SNAP_USER_COMMON']?.trim();
  return Directory(
    p.joinAll([
      if (common != null && common.isNotEmpty)
        common
      else
        applicationSupportRoot,
      ...path,
    ]),
  );
}

Future<T> withResourceLock<T>(
  String path,
  Future<T> Function() action, {
  bool createParent = false,
  Duration budget = const Duration(seconds: 30),
  ResourceCancellation? cancellation,
}) async {
  cancellation?.throwIfCancelled();
  final key = p.normalize(p.absolute(path));
  final cancelled = Completer<T>();
  void abortWait() => cancelled.completeError(const ResourceCancelled());
  final pending = _operations.enqueue(key, () async {
    cancellation?.throwIfCancelled();
    final lock = File('$key.lock');
    if (createParent) await lock.parent.create(recursive: true);
    final type = await FileSystemEntity.type(lock.path, followLinks: false);
    if (type != FileSystemEntityType.notFound &&
        type != FileSystemEntityType.file) {
      throw FileSystemException('Unsafe resource lock', lock.path);
    }
    return withExclusiveFileLock(
      lock,
      () {
        cancellation?.throwIfCancelled();
        // After acquisition the caller must observe the transaction's result.
        cancellation?.unregister(abortWait);
        return action();
      },
      budget: budget,
      acquire: cancellation == null
          ? null
          : (handle) {
              cancellation.throwIfCancelled();
              return handle.lock(FileLock.exclusive);
            },
    );
  });
  if (cancellation == null) return pending;
  cancellation.register(abortWait);
  return Future.any([
    pending,
    cancelled.future,
  ]).whenComplete(() => cancellation.unregister(abortWait));
}

/// Operates on complete packs and uses stable lock paths readable by old builds.
final class ResourceStorage {
  const ResourceStorage();

  Directory destination(Directory root, String packId) {
    if (!RegExp(r'^[A-Za-z0-9_][A-Za-z0-9_.-]*$').hasMatch(packId)) {
      throw ArgumentError.value(packId, 'packId', 'Unsafe resource pack ID');
    }
    return Directory(p.join(p.normalize(p.absolute(root.path)), packId));
  }

  Future<List<String>> installedPaths(
    Directory root, {
    void Function(List<String>)? onListed,
  }) async {
    if (!await root.exists()) return [];
    final entries = await root.list(followLinks: false).toList();
    onListed?.call([for (final entry in entries) p.basename(entry.path)]);
    final paths = <String>{};
    for (final entry in entries) {
      final name = p.basename(entry.path);
      if (entry is Directory && !name.startsWith('.')) {
        paths.add(entry.path);
      } else if (entry is Directory && name.startsWith(_backupPrefix)) {
        final id = _backupId(name);
        if (id != null) paths.add(destination(root, id).path);
      } else if (entry is File &&
          !name.startsWith('.') &&
          name.endsWith('.lock')) {
        // A reader can list the directory while a replacement is in progress.
        paths.add(p.withoutExtension(entry.path));
      }
    }
    return paths.toList();
  }

  Future<T> inspect<T>(
    Directory target,
    Future<T> Function() action, {
    ResourceCancellation? cancellation,
  }) => withResourceLock(target.path, () async {
    await _recover(target);
    cancellation?.throwIfCancelled();
    return action();
  }, cancellation: cancellation);

  Future<T> stage<T>(
    Directory root,
    Future<T> Function(Directory) action, {
    ResourceCancellation? cancellation,
  }) async {
    cancellation?.throwIfCancelled();
    await root.create(recursive: true);
    final (staging, owner) = await withResourceLock(
      p.join(root.path, '.resource-stages'),
      () async {
        await _cleanStages(root);
        final staging = await root.createTemp(_stagePrefix);
        final owner = await File(
          '${staging.path}.lock',
        ).open(mode: FileMode.append);
        try {
          await owner.lock(FileLock.exclusive);
        } on Object {
          await owner.close();
          rethrow;
        }
        _activeStages.add(staging.absolute.path);
        return (staging, owner);
      },
      cancellation: cancellation,
    );
    try {
      cancellation?.throwIfCancelled();
      return await action(staging);
    } finally {
      try {
        await _discard(staging);
      } finally {
        await owner.close();
        _activeStages.remove(staging.absolute.path);
      }
    }
  }

  /// Leftover work from a terminated process is reclaimable after its OS lock
  /// is released. Creation and collection share the same allocator lock.
  Future<void> _cleanStages(Directory root) async {
    await for (final entry in root.list(followLinks: false)) {
      final name = p.basename(entry.path);
      if (!name.startsWith(_stagePrefix)) continue;
      if (entry is Directory && !_activeStages.contains(entry.absolute.path)) {
        final lock = File('${entry.path}.lock');
        final type = await FileSystemEntity.type(lock.path, followLinks: false);
        if (type != FileSystemEntityType.file &&
            type != FileSystemEntityType.notFound) {
          continue;
        }
        try {
          await withExclusiveFileLock(
            lock,
            () => _discard(entry),
            budget: Duration.zero,
          );
        } on FileSystemException {
          // Another BusyMark process is using this staging area.
        }
      } else if (entry is File && name.endsWith('.lock')) {
        final stage = p.withoutExtension(entry.path);
        if (!_activeStages.contains(p.absolute(stage)) &&
            !await Directory(stage).exists()) {
          // A live publisher may already have renamed its stage. Its owner
          // never consults this path again after the rename.
          await entry.delete();
        }
      }
    }
  }

  Future<T> transfer<T>(
    Directory target,
    Future<T> Function() action, {
    ResourceCancellation? cancellation,
  }) => withResourceLock(
    p.join(target.parent.path, '.${p.basename(target.path)}-transfer'),
    action,
    createParent: true,
    budget: const Duration(minutes: 15),
    cancellation: cancellation,
  );

  /// Copy a legacy pack once. Its original stays readable by older revisions.
  /// The marker also prevents a deliberately removed pack from reappearing.
  Future<Directory> migrate(
    Directory source,
    Directory target, {
    required Future<bool> Function(Directory source, Directory staging) prepare,
    ResourceCancellation? cancellation,
  }) async {
    if (!await source.exists() || p.equals(source.path, target.path)) {
      return target;
    }
    final marker = File(
      p.join(target.parent.path, '.${p.basename(target.path)}-migrated'),
    );
    if (await marker.exists()) return target;
    try {
      return await transfer(target, () async {
        if (await marker.exists()) return target;
        final exists = await inspect(
          target,
          () => _isDirectory(target),
          cancellation: cancellation,
        );
        if (!exists) {
          final copied = await stage(target.parent, (staging) async {
            final valid = await inspect(
              source,
              () async =>
                  await _isDirectory(source) && await prepare(source, staging),
              cancellation: cancellation,
            );
            if (!valid) return false;
            await publish(
              staging,
              target,
              mayReplace: (_) async => false,
              cancellation: cancellation,
            );
            return true;
          }, cancellation: cancellation);
          if (!copied) return source;
        }
        await marker.writeAsString('', flush: true);
        return target;
      }, cancellation: cancellation);
    } on FileSystemException {
      // Leave the old pack available if the new storage cannot be written.
      return await target.exists() ? target : source;
    }
  }

  Future<bool> publish(
    Directory staged,
    Directory target, {
    Future<bool> Function(Directory current)? mayReplace,
    void Function()? guard,
    bool requireExisting = false,
    Future<void> Function()? onReplacementMoved,
    ResourceCancellation? cancellation,
  }) => inspect(target, () async {
    void checkCancellation() {
      cancellation?.throwIfCancelled();
      guard?.call();
    }

    checkCancellation();
    Directory? backup;
    if (await _isDirectory(target)) {
      if (mayReplace == null) {
        throw FileSystemException(
          'Resource pack is already installed',
          target.path,
        );
      }
      if (!await mayReplace(target)) return false;
      checkCancellation();
      backup = await target.rename(
        p.join(
          target.parent.path,
          '$_backupPrefix${p.basename(target.path)}-recovery',
        ),
      );
    } else if (requireExisting) {
      throw FileSystemException('Resource pack was removed', target.path);
    }
    try {
      if (backup != null) await onReplacementMoved?.call();
      checkCancellation();
      await staged.rename(target.path);
    } on Object {
      if (backup != null) await backup.rename(target.path);
      rethrow;
    }
    if (backup != null) await _discard(backup);
    return true;
  }, cancellation: cancellation);

  /// Rename out of the inventory before deleting any member of the pack.
  Future<void> remove(
    Directory target, {
    required Future<void> Function() verifyIdentity,
    ResourceCancellation? cancellation,
  }) => inspect(target, () async {
    if (!await _isDirectory(target)) return;
    await verifyIdentity();
    await stage(target.parent, (trash) async {
      await target.rename(p.join(trash.path, 'removed'));
    }, cancellation: cancellation);
  }, cancellation: cancellation);

  Future<String> identity(Directory directory) async {
    final entries = await directory.list(followLinks: false).toList();
    entries.sort((a, b) => a.path.compareTo(b.path));
    final parts = <Object>[directory.path, (await directory.stat()).changed];
    for (final entry in entries) {
      final stat = await entry.stat();
      parts.addAll([
        p.basename(entry.path),
        stat.type,
        stat.size,
        stat.changed,
      ]);
    }
    return parts.join('\u0000');
  }

  Future<int> installedBytes(Directory directory) async {
    var total = 0;
    await for (final entry in directory.list(followLinks: false)) {
      if (entry is File) total += await entry.length();
    }
    return total;
  }

  Future<void> _recover(Directory target) async {
    var installed = await _isDirectory(target);
    final id = p.basename(target.path);
    await for (final entry in target.parent.list(followLinks: false)) {
      if (entry is! Directory || _backupId(p.basename(entry.path)) != id) {
        continue;
      }
      if (installed) {
        await _discard(entry);
      } else {
        await entry.rename(target.path);
        installed = true;
      }
    }
  }

  String? _backupId(String name) => RegExp(
    r'^\.busymark-replaced-([A-Za-z0-9_][A-Za-z0-9_.-]*)-[^-]+$',
  ).firstMatch(name)?.group(1);

  Future<bool> _isDirectory(Directory directory) async {
    final type = await FileSystemEntity.type(
      directory.path,
      followLinks: false,
    );
    if (type == FileSystemEntityType.notFound) return false;
    if (type == FileSystemEntityType.directory) return true;
    throw FileSystemException('Unsafe resource directory', directory.path);
  }
}

Future<void> _discard(Directory directory) async {
  try {
    if (await directory.exists()) await directory.delete(recursive: true);
  } on FileSystemException {
    // A cleanup failure must not turn a committed publication into a retry.
  }
}
