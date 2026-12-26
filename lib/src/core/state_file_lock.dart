import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'private_state_file.dart';

final _writers = <String, Future<void>>{};

/// Serialize read-modify-replace operations on one state file. Linux record
/// locks are process-scoped, so writers in the UI isolate also need a queue.
/// The sidecar remains in place when the data file is atomically replaced.
Future<T> withStateFileLock<T>(
  File file,
  Future<T> Function() body, {
  Duration budget = const Duration(seconds: 30),
  Duration retryDelay = const Duration(milliseconds: 25),
  bool privateDirectory = false,
}) async {
  final path = p.normalize(file.absolute.path);
  final previous = _writers[path];
  final done = Completer<void>();
  _writers[path] = done.future;
  try {
    await previous;
    return await _withProcessLock(
      file,
      body,
      budget: budget,
      retryDelay: retryDelay,
      privateDirectory: privateDirectory,
    );
  } finally {
    if (identical(_writers[path], done.future)) _writers.remove(path);
    done.complete();
  }
}

Future<T> _withProcessLock<T>(
  File file,
  Future<T> Function() body, {
  required bool privateDirectory,
  required Duration budget,
  required Duration retryDelay,
}) async {
  await file.parent.create(recursive: true);
  if (privateDirectory) {
    await restrictStateFilePermissions(file.parent, directory: true);
  }
  final lockFile = File('${file.path}.lock');
  final handle = await lockFile.open(mode: FileMode.append);
  var acquired = false;
  Object? primaryError;
  try {
    await restrictStateFilePermissions(lockFile, directory: false);
    final elapsed = Stopwatch()..start();
    while (true) {
      try {
        await handle.lock(FileLock.exclusive);
        acquired = true;
        break;
      } on FileSystemException catch (error) {
        if (!_isLockContention(error)) rethrow;

        final remaining = budget - elapsed.elapsed;
        if (remaining <= Duration.zero) {
          throw FileSystemException(
            'Timed out waiting for the BusyMark state file lock.',
            lockFile.path,
            error.osError,
          );
        }
        await Future<void>.delayed(
          remaining < retryDelay ? remaining : retryDelay,
        );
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
