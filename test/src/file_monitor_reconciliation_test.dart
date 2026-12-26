import 'package:busymark/src/document/document_buffer.dart';
import 'package:busymark/src/document/workspace_file_snapshot.dart';
import 'package:busymark/src/workspace/file_monitor_reconciliation.dart';
import 'package:busymark/src/workspace/workspace_file_monitor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const move = WorkspaceFileMonitorEvent(
    kind: WorkspaceFileEventKind.moved,
    path: '/notes/from',
    destinationPath: '/external/to',
    isDirectory: true,
  );
  WorkspaceFileSnapshot snapshot(String hash) => WorkspaceFileSnapshot(
    modifiedAt: DateTime.utc(2026),
    size: 5,
    contentHash: hash,
  );
  DocumentBuffer buffer(String? path) => DocumentBuffer(
    id: path ?? 'untitled',
    filePath: path,
    text: 'saved',
    lastSavedText: 'saved',
    dirty: false,
    diskSnapshot: snapshot('old'),
  );
  const source = '/notes/from/a.md';
  const destination = '/external/to/a.md';
  final disk = WorkspaceFileLoad(text: 'other', snapshot: snapshot('new'));

  test('a directory move matches both branches and excludes siblings', () {
    final from = buffer(source);
    final to = buffer(destination);
    expect(move.touchesWorkspace('/external'), isTrue);
    expect(move.touchesWorkspace('/notes'), isTrue);
    expect(move.touchesWorkspace('/note'), isFalse);
    expect(
      move.matchingBuffers([
        from,
        buffer(null),
        buffer('/notes/fromage/a.md'),
        to,
        buffer('/external/top/a.md'),
      ]),
      [from, to],
    );
  });

  test(
    'a valid move requires a missing source and an existing target',
    () async {
      for (final oldExists in [false, true]) {
        for (final newExists in [false, true]) {
          expect(
            await move.verifyPathChange(
              exists: (path) async => path == move.path ? oldExists : newExists,
              isCurrent: () => true,
            ),
            !oldExists && newExists,
          );
        }
      }
      const deletion = WorkspaceFileMonitorEvent(
        kind: WorkspaceFileEventKind.deleted,
        path: source,
      );
      expect(
        await deletion.verifyPathChange(
          exists: (path) async => path != source,
          isCurrent: () => true,
        ),
        isTrue,
      );
    },
  );

  test(
    'a workspace switch stops verification after either disk read',
    () async {
      for (final stop in [1, 2]) {
        final reads = <String>[];
        final valid = await move.verifyPathChange(
          exists: (path) async {
            reads.add(path);
            return path == move.destinationPath;
          },
          isCurrent: () => reads.length < stop,
        );
        expect(valid, isFalse);
        expect(reads, [move.path, if (stop == 2) move.destinationPath]);
      }
    },
  );

  test(
    'only edits to the same opening and disk baseline can follow a move',
    () {
      final original = buffer(source);
      final edit = original.edited('mine');
      expect(currentMonitoredBuffer([edit], original), same(edit));
      expect(currentMonitoredBuffer([buffer(source)], original), isNull);
      expect(
        currentMonitoredBuffer([
          edit.copyWith(diskSnapshot: disk.snapshot),
        ], original),
        isNull,
      );
      expect(
        currentMonitoredBuffer([
          edit.copyWith(filePath: destination),
        ], original),
        isNull,
      );
    },
  );

  test('a changed destination reloads clean text and conflicts with edits', () {
    final saved = buffer(source);
    final reloaded = movedBuffer(saved, destination, disk);
    expect(reloaded.filePath, destination);
    expect(reloaded.text, disk.text);
    expect(reloaded.lastSavedText, disk.text);
    expect(reloaded.revision, saved.revision + 1);
    expect(reloaded.isDirty, isFalse);
    final edit = saved.edited('mine');
    final conflict = movedBuffer(edit, destination, disk);
    expect(conflict.diskState, DocumentDiskState.conflict);
    expect(conflict.text, 'mine');
    expect(conflict.revision, edit.revision);
    expect(conflict.diskSnapshot, saved.diskSnapshot);
    expect(conflict.diskVersionText, disk.text);
    expect(conflict.diskVersionSnapshot, disk.snapshot);
  });

  test(
    'an unreadable moved file retains the edit and discards stale disk data',
    () {
      final conflict = movedBuffer(
        buffer(source).edited('mine'),
        destination,
        disk,
      );
      final moved = movedBuffer(conflict, '/elsewhere/a.md', null);
      expect(moved.filePath, '/elsewhere/a.md');
      expect(moved.text, 'mine');
      expect(moved.isDirty, isTrue);
      expect(moved.diskState, DocumentDiskState.changed);
      expect(moved.diskSnapshot, isNull);
      expect(moved.diskVersionText, isNull);
      expect(moved.diskVersionSnapshot, isNull);
    },
  );
}
