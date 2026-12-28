import 'dart:async';

import 'package:busymark/src/workspace/file_event_queue.dart';
import 'package:busymark/src/workspace/workspace_file_monitor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('deferred moves retain order and their original generation', () async {
    var generation = 1;
    var blocked = true;
    final handled = <WorkspaceFileMonitorEvent>[];
    final queue = FileEventQueue(
      isCurrent: (value) => value == generation,
      blocked: () => blocked,
      handle: (event, _) async => handled.add(event),
    );
    addTearDown(queue.clear);
    void move(String from, String to) => queue.add(
      WorkspaceFileMonitorEvent(
        kind: WorkspaceFileEventKind.moved,
        path: from,
        destinationPath: to,
      ),
      generation,
    );
    move('discard', 'stale');
    await Future<void>.delayed(Duration.zero);
    generation++;
    move('a', 'b');
    move('x', 'y');
    move('b', 'c');
    queue.add(
      const WorkspaceFileMonitorEvent(
        kind: WorkspaceFileEventKind.deleted,
        path: 'c',
      ),
      generation,
    );
    await Future<void>.delayed(Duration.zero);
    expect(handled, isEmpty);
    blocked = false;
    move('later', 'last');
    queue.resume();
    await Future<void>.delayed(Duration.zero);
    expect(handled.map((e) => e.path), ['a', 'x', 'later']);
    expect(handled.first.kind, WorkspaceFileEventKind.deleted);
    expect(handled[1].destinationPath, 'y');
  });

  test('a failed transition cannot race or poison the next one', () async {
    final queue = FileEventQueue(
      isCurrent: (_) => true,
      blocked: () => false,
      handle: (_, _) async {},
    );
    final started = Completer<void>();
    final calls = <String>[];
    final first = queue.transition(() async {
      calls.add('start');
      await started.future;
      throw StateError('watch failed');
    });
    final next = queue.transition(() async => calls.add('stop'));
    expect(calls, ['start']);
    started.complete();
    await expectLater(first, throwsStateError);
    await next;
    expect(calls, ['start', 'stop']);
  });
}
