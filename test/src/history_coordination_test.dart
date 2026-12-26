import 'dart:async';

import 'package:busymark/src/core/keyed_task_queue.dart';
import 'package:busymark/src/local_history/history_capture_failures.dart';
import 'package:busymark/src/local_history/history_operation_owner.dart';
import 'package:busymark/src/local_history/history_work_queue.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late KeyedTaskQueue<String> queue;
  late List<String> retired;
  setUp(() {
    retired = [];
    queue = KeyedTaskQueue(onIdle: retired.add);
  });

  test(
    'an owner can recover after failure while peers make progress',
    () async {
      final gate = Completer<void>();
      final first = queue.enqueue('a', () async {
        await gate.future;
        throw StateError('write failed');
      });
      final failed = expectLater(first, throwsStateError);
      final second = queue.enqueue('a', () async => 2);
      expect(await queue.enqueue('b', () async => 1), 1);
      expect(queue.pending('a'), isNotNull);
      gate.complete();
      await failed;
      expect(await second, 2);
      await queue.drain();
      expect(retired, ['b', 'a']);
    },
  );

  test('drain includes owners added by an active write', () async {
    final gate = Completer<void>();
    final first = queue.enqueue('a', () async {
      unawaited(queue.enqueue('b', () => gate.future));
    });
    final drained = queue.drain();
    await first;
    await Future<void>.delayed(Duration.zero);
    expect(queue.keys, ['b']);
    gate.complete();
    await drained;
    expect(queue.keys, isEmpty);
  });

  test('overlapping barriers release every owner on error', () async {
    final events = <String>[];
    final first = withHistoryBarrier(['a', 'b', 'a'], () async {
      events.add('first');
      throw StateError('clear failed');
    }, enqueue: queue.enqueue<void>);
    final failed = expectLater(first, throwsStateError);
    final second = withHistoryBarrier(['b', 'a'], () async {
      events.add('second');
    }, enqueue: queue.enqueue<void>);
    await queue.enqueue('a', () async => events.add('last'));
    await Future.wait([failed, second]);
    await queue.drain();
    expect(events, ['first', 'second', 'last']);
    expect(queue.keys, isEmpty);
  });

  test('failed barrier admission releases owners already waiting', () async {
    await expectLater(
      withHistoryBarrier(
        ['a', 'b'],
        () async {
          fail('operation entered without every reservation');
        },
        enqueue: (id, task) => queue.enqueue(id, () async {
          if (id == 'b') throw StateError('checkpoint unavailable');
          await task();
        }),
      ),
      throwsStateError,
    );
    await queue.drain();
    expect(queue.keys, isEmpty);
  });

  test('late timer callbacks cannot consume a newer checkpoint', () {
    final callbacks = <void Function()>[];
    final events = <int>[];
    final work = HistoryCheckpointTimers((delay, callback) {
      callbacks.add(callback);
      return Timer(delay, callback)..cancel();
    });
    void schedule(int id) =>
        work.schedule('a', Duration.zero, () => events.add(id));
    schedule(1);
    schedule(2);
    work.cancel('a');
    schedule(3);
    expect(callbacks, hasLength(2));
    callbacks.first();
    callbacks.last();
    callbacks.last();
    expect(events, [3]);
  });

  test('operation tokens distinguish two sessions in the same process', () {
    final first = HistoryOperationOwner();
    final second = HistoryOperationOwner();
    addTearDown(second.dispose);
    final id = first.nextOperationId();
    final capture = first.nextDetachedId('history-capture:closed:a:b');
    expect(detachedClosedSourceId(capture), 'a:b');
    expect(first.isLiveOtherProcess(id), isFalse);
    expect(second.isLiveOtherProcess(id), isTrue);
    expect(second.isDefinitelyDead(capture), isFalse);
    first.dispose();
    expect(second.isDefinitelyDead(id), isTrue);
    expect(second.isDefinitelyDead(capture), isTrue);
    expect(second.isDefinitelyDead('unknown'), isFalse);
  });

  test('detached failures retain stage priority and revision ownership', () {
    final failures = HistoryCaptureFailures();
    const owner = 'history-capture:closed:buffer:1:lh1_1_1:2';
    for (final stage in [
      HistoryFailureStage.protection,
      HistoryFailureStage.checkpoint,
    ]) {
      failures.record(
        'buffer:1',
        HistoryCaptureFailure(
          stage: stage,
          revision: 3,
          detail: stage.name,
          retryable: true,
        ),
      );
    }
    failures.transfer('buffer:1', owner);
    failures.clearStage(owner, HistoryFailureStage.protection, 4);
    failures.clearStage(owner, HistoryFailureStage.checkpoint, 2);
    expect(failures.firstWarning?.ownerBufferId, 'buffer:1');
    expect(failures.warningFor('buffer:1')?.detail, 'protection');
    failures.clearStage(owner, HistoryFailureStage.protection, 3);
    expect(failures.firstWarning?.detail, 'checkpoint');
    failures.clearStage(owner, HistoryFailureStage.checkpoint, 4);
    expect(failures.firstWarning, isNull);
  });
}
