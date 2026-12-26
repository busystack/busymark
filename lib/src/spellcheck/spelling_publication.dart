import 'dart:io';

import '../core/keyed_task_queue.dart';
import '../core/state_file_lock.dart';

String safeSpellingResourceName(String value) =>
    value.replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '_');

final _publications = KeyedTaskQueue<String>();

/// Readers and writers serialize against the same destination in this
/// isolate and take the file lock before inspecting or publishing a pair.
Future<T> withSpellingPublicationLock<T>(
  String destinationPath,
  Future<T> Function() publish, {
  bool createParent = false,
}) => _publications.enqueue(destinationPath, () async {
  if (createParent) await File(destinationPath).parent.create(recursive: true);
  return withExclusiveFileLock(
    File('$destinationPath.lock'),
    publish,
    isContention: (error) => error.osError?.errorCode == 11,
  );
});
