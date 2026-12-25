import 'dart:async';
import 'dart:io';

String safeSpellingResourceName(String value) =>
    value.replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '_');

final _publicationTails = <String, Future<void>>{};

/// Readers and writers serialize against the same destination in this
/// isolate and take the file lock before inspecting or publishing a pair.
Future<T> withSpellingPublicationLock<T>(
  String destinationPath,
  Future<T> Function() publish,
) async {
  final previous = _publicationTails[destinationPath] ?? Future<void>.value();
  final completed = Completer<void>();
  _publicationTails[destinationPath] = completed.future;
  try {
    await previous;
    final lock = await File(
      '$destinationPath.lock',
    ).open(mode: FileMode.append);
    try {
      final stopwatch = Stopwatch()..start();
      while (true) {
        try {
          await lock.lock(FileLock.exclusive);
          break;
        } on FileSystemException catch (error) {
          if (error.osError?.errorCode != 11 ||
              stopwatch.elapsed >= const Duration(seconds: 30)) {
            rethrow;
          }
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
      }
      try {
        return await publish();
      } finally {
        await lock.unlock();
      }
    } finally {
      await lock.close();
    }
  } finally {
    completed.complete();
    if (identical(_publicationTails[destinationPath], completed.future)) {
      _publicationTails.remove(destinationPath);
    }
  }
}
