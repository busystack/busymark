import 'dart:async';

import 'package:busymark/src/workspace/document_write_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DocumentWriteScheduler writes;
  setUp(() => writes = DocumentWriteScheduler());
  tearDown(() => writes.dispose());

  test(
    'a failed write releases its buffer without blocking other buffers',
    () async {
      final first = Completer<void>();
      final events = <String>[];
      final failure = writes.enqueueBufferWrite('a', () => first.future);
      final error = expectLater(failure, throwsStateError);
      final next = writes.enqueueBufferWrite(
        'a',
        () async => events.add('retry'),
      );
      await writes.enqueueBufferWrite('b', () async => events.add('other'));
      expect(events, ['other']);
      expect(writes.hasPendingWrites, isTrue);

      final drained = writes.drainBufferWrites();
      first.completeError(StateError('disk error'));
      await error;
      await drained;
      expect(writes.hasPendingWrites, isFalse);
      expect(events, ['other', 'retry']);
      await next;
    },
  );

  testWidgets('an edit supersedes an autosave already waiting for a write', (
    tester,
  ) async {
    final first = Completer<void>();
    final events = <String>[];
    final blocked = writes.enqueueBufferWrite('a', () => first.future);
    writes.scheduleAutoSave('a', () async => events.add('old'));
    await tester.pump(DocumentWriteScheduler.autoSaveDelay);
    writes.scheduleAutoSave('a', () async => events.add('new'));
    first.complete();
    await tester.pump();
    await blocked;
    expect(events, isEmpty);
    await tester.pump(DocumentWriteScheduler.autoSaveDelay);
    expect(events, ['new']);
  });

  testWidgets('cancel and dispose retire idle work without abandoning writes', (
    tester,
  ) async {
    final first = Completer<void>();
    final inFlight = writes.enqueueBufferWrite('a', () => first.future);
    final events = <String>[];
    writes.scheduleAutoSave('a', () async => events.add('a'));
    writes.scheduleAutoSave('b', () async => events.add('b'));
    writes.cancelAutoSave('a');
    await tester.pump(DocumentWriteScheduler.autoSaveDelay);
    expect(events, ['b']);
    writes.scheduleAutoSave('b', () async => events.add('closed'));
    writes.schedulePersistence(
      const Duration(seconds: 1),
      () async => events.add('timer'),
    );
    writes.dispose();
    first.complete();
    await tester.pump(DocumentWriteScheduler.autoSaveDelay);
    await inFlight;
    expect(events, ['b']);
    expect(writes.hasPendingWrites, isFalse);
  });

  test(
    'persistence barriers expose failures and serialize later snapshots',
    () async {
      final first = Completer<void>();
      final failed = writes.enqueuePersistence(() => first.future);
      expect(writes.persistenceWrites, same(failed));
      final error = expectLater(failed, throwsStateError);
      var saved = false;
      final retry = writes.enqueuePersistence(() async {
        saved = true;
      });
      await Future<void>.delayed(Duration.zero);
      expect(saved, isFalse);
      first.completeError(StateError('disk error'));
      await error;
      expect(writes.persistenceWrites, same(retry));
      await writes.persistenceWrites;
      expect(saved, isTrue);
    },
  );
}
