import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// A failed support-directory lookup must reach the persistence error handler.
/// A temporary path here would report success but lose drafts on restart.
Future<File> documentStateFile(
  String name,
  String? filePathOverride, {
  Future<Directory> Function() supportDirectory =
      getApplicationSupportDirectory,
}) async {
  if (filePathOverride != null) return File(filePathOverride);
  return File(p.join((await supportDirectory()).path, name));
}
