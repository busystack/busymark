import 'dart:io';

import 'package:busymark/src/workspace/workspace_file_monitor.dart';
import 'package:busymark/src/workspace/workspace_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late WorkspaceFileMonitor monitor;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('busymark-nested-monitor-');
    monitor = WorkspaceFileMonitor(debounce: const Duration(milliseconds: 20));
  });
  tearDown(() async {
    await monitor.dispose();
    await root.delete(recursive: true);
  });

  Future<WorkspaceFileMonitorEvent> eventFor(String path) => monitor.events
      .firstWhere(
        (event) => event.path == path || event.destinationPath == path,
      )
      .timeout(const Duration(seconds: 5));

  test(
    'tab changes and private saves do not walk the workspace again',
    () async {
      await monitor.dispose();
      var listings = 0;
      monitor = WorkspaceFileMonitor(
        debounce: const Duration(milliseconds: 20),
        directoryLister: (directory, {required followLinks}) {
          listings++;
          expect(followLinks, isFalse);
          return directory.list(followLinks: followLinks);
        },
      );
      final child = await root.createTemp('nested-');
      final inside = File(p.join(child.path, 'one.md'));
      final outside = await Directory.systemTemp.createTemp('external-');
      addTearDown(() => outside.delete(recursive: true));
      final other = File(p.join(outside.path, 'two.md'));
      await monitor.start(rootPath: root.path, openFilePaths: const []);
      expect(listings, Platform.isLinux ? 2 : 0);
      final initial = listings;
      for (var i = 0; i < 20; i++) {
        monitor.updateOpenFilePaths([if (i.isEven) inside.path]);
      }
      monitor.updateOpenFilePaths([inside.path, other.path]);
      final internal = eventFor(inside.path);
      final staging = await root.createTemp('.busymark-save-');
      await staging.delete();
      await inside.writeAsString('inside');
      expect((await internal).kind, WorkspaceFileEventKind.changed);
      final external = eventFor(other.path);
      await other.writeAsString('outside');
      expect((await external).kind, WorkspaceFileEventKind.changed);
      monitor.updateOpenFilePaths([]);
      final closed = eventFor(inside.path);
      await inside.writeAsString('closed');
      expect((await closed).kind, WorkspaceFileEventKind.workspaceChanged);
      expect(listings, initial);
    },
  );

  test('Linux directory moves leave sibling watches intact', () async {
    await monitor.dispose();
    final listed = <String>[];
    monitor = WorkspaceFileMonitor(
      debounce: const Duration(milliseconds: 40),
      directoryLister: (directory, {required followLinks}) {
        listed.add(directory.path);
        return directory.list(followLinks: followLinks);
      },
    );
    final sibling = await Directory(
      p.join(root.path, 'other', 'nested'),
    ).create(recursive: true);
    final source = await root.createTemp('original-');
    await Directory(p.join(source.path, 'inside')).create();
    await monitor.start(rootPath: root.path, openFilePaths: const []);
    expect(listed, contains(sibling.path));
    listed.clear();
    final renamed = eventFor(source.path);
    final target = await source.rename(p.join(root.path, 'renamed'));
    await renamed;
    for (final directory in [p.join(target.path, 'inside'), sibling.path]) {
      final file = File(p.join(directory, 'updated.md'));
      final change = eventFor(file.path);
      await file.writeAsString('new');
      await change;
    }
    expect(listed, contains(p.join(target.path, 'inside')));
    expect(
      listed,
      everyElement(anyOf(target.path, p.join(target.path, 'inside'))),
    );
  }, skip: !Platform.isLinux);

  test('stop can supersede a start waiting for the previous watches', () async {
    final start = monitor.start(rootPath: root.path, openFilePaths: const []);
    await monitor.stop();
    await start;
    expect(monitor.isRunning, isFalse);
  });

  test('conditional exchange keeps staging descendants private', () async {
    final file = await File(p.join(root.path, 'note.md')).writeAsString('old');
    final events = <WorkspaceFileMonitorEvent>[];
    final subscription = monitor.events.listen(events.add);
    addTearDown(subscription.cancel);
    final service = WorkspaceService(
      beforeNewFilePublish: (target) =>
          monitor.start(rootPath: root.path, openFilePaths: [target]),
    );
    final published = eventFor(file.path);
    await service.saveTextIfUnchanged(
      file.path,
      'saved',
      expectedSnapshot: await service.fileSnapshot(file.path),
    );
    await published;
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(await file.readAsString(), 'saved');
    expect(events, isNotEmpty);
    for (final event in events) {
      expect(event.path, file.path);
      expect(event.destinationPath, isNull);
      expect(event.kind, isNot(WorkspaceFileEventKind.moved));
    }
  });

  test(
    'nested closed files report edits, deletion and atomic replacement',
    () async {
      final directory = await Directory(
        p.join(root.path, 'topics', 'nested'),
      ).create(recursive: true);
      final file = await File(
        p.join(directory.path, 'document.md'),
      ).writeAsString('a');
      await monitor.start(rootPath: root.path, openFilePaths: const []);

      var next = eventFor(file.path);
      await file.writeAsString('modified');
      expect((await next).kind, WorkspaceFileEventKind.workspaceChanged);

      next = eventFor(file.path);
      await file.delete();
      expect((await next).kind, WorkspaceFileEventKind.deleted);

      next = eventFor(file.path);
      await File(
        p.join(directory.path, '.replacement'),
      ).writeAsString('replacement');
      await File(p.join(directory.path, '.replacement')).rename(file.path);
      expect(
        (await next).path,
        anyOf(file.path, p.join(directory.path, '.replacement')),
      );
    },
  );

  test(
    'new and renamed directories acquire watches and removed paths retire',
    () async {
      await monitor.start(rootPath: root.path, openFilePaths: const []);
      final directory = Directory(p.join(root.path, 'new'));
      var next = eventFor(directory.path);
      await directory.create();
      expect((await next).isDirectory, isTrue);
      final file = File(p.join(directory.path, 'new.md'));
      next = eventFor(file.path);
      await file.writeAsString('created');
      await next;

      final renamedPath = p.join(root.path, 'renamed');
      next = eventFor(directory.path);
      await directory.rename(renamedPath);
      await next;
      final renamedFile = File(p.join(renamedPath, 'new.md'));
      next = eventFor(renamedFile.path);
      await renamedFile.writeAsString('modified after rename');
      await next;

      next = eventFor(renamedPath);
      await Directory(renamedPath).delete(recursive: true);
      await next;
      next = eventFor(directory.path);
      await directory.create();
      await next;
      next = eventFor(file.path);
      await file.writeAsString('recreated');
      await next;
    },
  );

  test(
    'switching workspaces retires old watches and does not follow symlinks',
    () async {
      final other = await Directory.systemTemp.createTemp(
        'busymark-other-monitor-',
      );
      addTearDown(() => other.delete(recursive: true));
      final outside = await File(
        p.join(other.path, 'outside.md'),
      ).writeAsString('a');
      await Link(p.join(root.path, 'outside')).create(other.path);
      final oldFile = await File(
        p.join(root.path, 'old.md'),
      ).writeAsString('a');
      final events = <WorkspaceFileMonitorEvent>[];
      final subscription = monitor.events.listen(events.add);
      addTearDown(subscription.cancel);
      await monitor.start(rootPath: root.path, openFilePaths: const []);
      await outside.writeAsString('not a workspace file');
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(events, isEmpty);

      await monitor.start(rootPath: other.path, openFilePaths: const []);
      final next = eventFor(outside.path);
      await oldFile.writeAsString('old workspace');
      await outside.writeAsString('new workspace');
      await next;
      expect(events.any((event) => event.path == oldFile.path), isFalse);
    },
  );
}
