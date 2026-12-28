import 'dart:io';

import 'package:busymark/src/core/atomic_file_exceptions.dart';
import 'package:busymark/src/core/busymark_exception.dart';
import 'package:busymark/src/document/workspace_file_snapshot.dart';
import 'package:busymark/src/workspace/save_as_publication.dart';
import 'package:busymark/src/workspace/workspace_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late File destination;
  late SaveAsPublication publication;
  late List<String> commits;
  bool? committedAfterFailure;

  setUp(() async {
    final root = await Directory.systemTemp.createTemp('busymark-publication');
    addTearDown(() => root.delete(recursive: true));
    destination = File(p.join(root.path, 'target.md'));
    commits = [];
    committedAfterFailure = null;
    publication = SaveAsPublication(
      operationId: 'fork',
      commitHistory: (id) async {
        commits.add('history $id');
        throw StateError('history unavailable');
      },
      commitSession: (id) async {
        commits.add('session $id');
        if (commits.length == 2) throw StateError('session unavailable');
        return true;
      },
    );
  });

  Future<WorkspaceFileSnapshot> write({
    bool overwrite = false,
    WorkspaceService service = const WorkspaceService(),
  }) => publication.write(
    service: service,
    path: destination.path,
    text: 'published',
    overwriteExisting: overwrite,
    protectedDestinationSnapshot: null,
    authorization: null,
    stillCurrent: () => true,
    stageCreation:
        ({
          required path,
          required recursive,
          required filesystemOperation,
          required didCommit,
          required committedAfterError,
          required commitEvidenceOperationId,
          required onOperationStaged,
        }) async {
          expect(path, destination.path);
          expect(recursive, isFalse);
          expect(commitEvidenceOperationId, 'fork');
          onOperationStaged('cleanup');
          try {
            final snapshot = await filesystemOperation();
            expect(didCommit(snapshot), isTrue);
            return snapshot;
          } on Object {
            committedAfterFailure = await committedAfterError();
            rethrow;
          }
        },
  );

  test(
    'a journal failure after publication reloads the snapshot and permits retry',
    () async {
      final snapshot = await write();
      expect(publication.published, isTrue);
      expect(publication.cleanupOperationId, 'cleanup');
      expect(committedAfterFailure, isTrue);
      expect(publication.historyCommitted, isFalse);
      final disk = await const WorkspaceService().loadTextWithSnapshot(
        destination.path,
      );
      expect(disk.text, 'published');
      expect(snapshot.differsFrom(disk.snapshot), isFalse);
      expect(await publication.recordCommit(), isTrue);
      expect(publication.historyCommitted, isTrue);
      expect(await publication.recordCommit(), isTrue);
      expect(commits, [
        'history fork',
        'session fork',
        'history fork',
        'session fork',
      ]);
    },
  );

  test('creation losing a race never commits the fork', () async {
    final racingService = WorkspaceService(
      beforeNewFilePublish: (path) async {
        await File(path).writeAsString('other');
      },
    );
    await expectLater(
      write(service: racingService),
      throwsA(
        isA<BusyMarkException>().having(
          (error) => error.code,
          'code',
          'workspace.path-already-exists',
        ),
      ),
    );
    expect(committedAfterFailure, isFalse);
    expect(publication.published, isFalse);
    expect(await publication.recordCommit(), isFalse);
    expect(commits, isEmpty);
    expect(await destination.readAsString(), 'other');
  });

  test(
    'overwrite without its protected snapshot cannot stage or publish',
    () async {
      await destination.writeAsString('other');
      await expectLater(
        write(overwrite: true),
        throwsA(isA<AtomicFileChangedException>()),
      );
      expect(publication.cleanupOperationId, isNull);
      expect(publication.published, isFalse);
      expect(commits, isEmpty);
      expect(await destination.readAsString(), 'other');
    },
  );
}
