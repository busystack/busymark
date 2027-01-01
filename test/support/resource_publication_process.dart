import 'dart:io';

import 'package:busymark/src/resources/resource_storage.dart';
import 'package:path/path.dart' as p;

Future<void> main(List<String> arguments) async {
  const store = ResourceStorage();
  final root = Directory(arguments.single);
  final target = store.destination(root, 'pack');
  await store.stage(root, (staging) async {
    await File(p.join(staging.path, 'first')).writeAsString('replacement');
    await File(p.join(staging.path, 'second')).writeAsString('replacement');
    await store.publish(
      staging,
      target,
      mayReplace: (_) async => true,
      onReplacementMoved: () async {
        stdout.writeln('backup ready');
        await stdout.flush();
        await stdin.drain<void>();
      },
    );
  });
}
