import 'dart:io';

import 'package:busymark/src/resources/resource_storage.dart';
import 'package:path/path.dart' as p;

Future<void> main(List<String> arguments) async {
  const store = ResourceStorage();
  final root = Directory(arguments.first);
  final target = store.destination(root, 'pack');
  if (arguments.contains('--hold-transfer')) {
    await store.transfer(target, () => hold('transfer locked'));
    return;
  }
  await store.stage(root, (staging) async {
    await File(p.join(staging.path, 'first')).writeAsString('replacement');
    await File(p.join(staging.path, 'second')).writeAsString('replacement');
    await store.publish(
      staging,
      target,
      mayReplace: (_) async => true,
      onReplacementMoved: () => hold('backup ready'),
    );
  });
}

Future<void> hold(String message) async {
  stdout.writeln(message);
  await stdout.flush();
  await stdin.drain<void>();
}
