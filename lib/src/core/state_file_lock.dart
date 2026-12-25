import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'linux_private_permissions.dart';

final _writers = <String, Future<void>>{};

/// Serialize read-modify-replace operations on one state file. Linux record
/// locks are process-scoped, so writers in the UI isolate also need a queue.
/// The sidecar remains in place when the data file is atomically replaced.
Future<T> withStateFileLock<T>(File file, Future<T> Function() body) async {
  final path = p.normalize(file.absolute.path);
  final previous = _writers[path];
  final done = Completer<void>();
  _writers[path] = done.future;
  try {
    await previous;
    return await _withProcessLock(file, body);
  } finally {
    if (identical(_writers[path], done.future)) _writers.remove(path);
    done.complete();
  }
}

Future<T> _withProcessLock<T>(File file, Future<T> Function() body) async {
  await file.parent.create(recursive: true);
  final lockFile = File('${file.path}.lock');
  final lock = await lockFile.open(mode: FileMode.append);
  final deadline = DateTime.now().add(const Duration(seconds: 30));
  var acquired = false;
  try {
    // Protect a newly created lock before releasing its first handle. Otherwise
    // an owner-read-stripping creation mask prevents subsequent checkpoints.
    if (Platform.isLinux) {
      await LinuxPrivatePermissions.instance.restrict(
        lockFile.path,
        directory: false,
      );
    }
    while (!acquired) {
      try {
        await lock.lock(FileLock.exclusive);
        acquired = true;
      } on FileSystemException catch (error) {
        final code = error.osError?.errorCode;
        final contention = Platform.isLinux
            ? code == 11 || code == 13
            : Platform.isWindows
            ? code == 33
            : false;
        if (!contention || !DateTime.now().isBefore(deadline)) rethrow;

        await Future<void>.delayed(const Duration(milliseconds: 25));
      }
    }
    return await body();
  } finally {
    await lock.close();
  }
}
