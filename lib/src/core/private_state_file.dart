import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'linux_private_permissions.dart';

Future<void> writeAtomicJson(File target, Map<String, Object?> json) async {
  await target.parent.create(recursive: true);
  await restrictStateFilePermissions(target.parent, directory: true);
  final staging = await target.parent.createTemp('.busymark-state-');
  final staged = File(p.join(staging.path, p.basename(target.path)));
  try {
    await restrictStateFilePermissions(staging, directory: true);
    await staged.writeAsString(
      const JsonEncoder.withIndent('  ').convert(json),
      flush: true,
    );
    await restrictStateFilePermissions(staged, directory: false);
    await staged.rename(target.path);
    // Rename publishes the already-private inode, preserving its permissions.
  } finally {
    try {
      if (await staged.exists()) {
        await staged.delete();
      }
    } on Object {
      // Cleanup must not hide the persistence result.
    }
    try {
      if (await staging.exists()) {
        await staging.delete(recursive: true);
      }
    } on Object {
      // Cleanup must not hide the persistence result.
    }
  }
}

Future<void> restrictStateFilePermissions(
  FileSystemEntity entity, {
  required bool directory,
}) async {
  if (Platform.isWindows) {
    return;
  }
  if (Platform.isLinux) {
    await LinuxPrivatePermissions.instance.restrict(
      entity.path,
      directory: directory,
    );
    return;
  }
  final result = await Process.run('chmod', [
    directory ? '700' : '600',
    entity.path,
  ]);
  if (result.exitCode != 0) {
    throw FileSystemException(
      'Could not restrict application state permissions: ${result.stderr}',
      entity.path,
    );
  }
}
