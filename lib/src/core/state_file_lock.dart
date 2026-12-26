import 'dart:io';

import 'package:path/path.dart' as p;

import 'keyed_task_queue.dart';
import 'private_state_file.dart';

final _writers = KeyedTaskQueue<String>();

/// Serialize read-modify-replace operations on one state file. Linux record
/// locks are process-scoped, so writers in the UI isolate also need a queue.
/// The sidecar remains in place when the data file is atomically replaced.
Future<T> withStateFileLock<T>(
  File file,
  Future<T> Function() body, {
  Duration budget = const Duration(seconds: 30),
  Duration retryDelay = const Duration(milliseconds: 25),
  bool privateDirectory = false,
}) {
  final path = p.normalize(file.absolute.path);
  return _writers.enqueue(path, () async {
    await file.parent.create(recursive: true);
    if (privateDirectory) {
      await restrictStateFilePermissions(file.parent, directory: true);
    }
    final lockFile = File('${file.path}.lock');
    return withExclusiveFileLock(
      lockFile,
      body,
      budget: budget,
      retryDelay: retryDelay,
      privateFile: true,
      onTimeout: (error) => FileSystemException(
        'Timed out waiting for the BusyMark state file lock.',
        lockFile.path,
        error.osError,
      ),
    );
  });
}

/// Holds an OS lock for one transaction. Callers serialize operations on
/// the same path within the isolate before opening the lock file.
/// Only acquisition can retry. The body and cleanup each run at most once.
Future<T> withExclusiveFileLock<T>(
  File lockFile,
  Future<T> Function() body, {
  Duration budget = const Duration(seconds: 30),
  Duration retryDelay = const Duration(milliseconds: 10),
  bool privateFile = false,
  bool retryAtDeadline = true,
  Future<void> Function(RandomAccessFile)? acquire,
  bool Function(FileSystemException) isContention = _isLockContention,
  FileSystemException Function(FileSystemException)? onTimeout,
}) async {
  final handle = await lockFile.open(mode: FileMode.append);
  var acquired = false;
  Object? primaryError;
  try {
    if (privateFile) {
      await restrictStateFilePermissions(lockFile, directory: false);
    }
    final elapsed = Stopwatch()..start();
    while (true) {
      try {
        if (acquire == null) {
          await handle.lock(FileLock.exclusive);
        } else {
          await acquire(handle);
        }
        acquired = true;
        break;
      } on FileSystemException catch (error) {
        if (!isContention(error)) rethrow;
        final remaining = budget - elapsed.elapsed;
        if (remaining > Duration.zero) {
          await Future<void>.delayed(
            remaining < retryDelay ? remaining : retryDelay,
          );
          if (retryAtDeadline || elapsed.elapsed < budget) continue;
        }
        if (onTimeout == null) rethrow;
        throw onTimeout(error);
      }
    }
    return await body();
  } on Object catch (error) {
    primaryError = error;
    rethrow;
  } finally {
    Object? cleanupError;
    StackTrace? cleanupStack;
    try {
      if (acquired) await handle.unlock();
    } on Object catch (error, stack) {
      cleanupError = error;
      cleanupStack = stack;
    }
    try {
      await handle.close();
    } on Object catch (error, stack) {
      cleanupError ??= error;
      cleanupStack ??= stack;
    }
    if (primaryError == null && cleanupError != null) {
      Error.throwWithStackTrace(cleanupError, cleanupStack!);
    }
  }
}

bool _isLockContention(FileSystemException error) {
  final code = error.osError?.errorCode;
  if (Platform.isLinux) return code == 11 || code == 13;
  if (Platform.isWindows) return code == 33;
  return false;
}
