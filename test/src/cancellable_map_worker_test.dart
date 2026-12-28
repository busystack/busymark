import 'dart:isolate';

import 'package:busymark/src/core/cancellable_map_worker.dart';
import 'package:flutter_test/flutter_test.dart';

int _count = 0;
WorkerMessage _handle(WorkerMessage request) {
  if (request['exit'] == true) Isolate.exit();
  if (request['error'] == true) throw StateError('failed');
  return {'count': ++_count};
}

void main() {
  for (final failure in ['error', 'exit']) {
    test(
      'a reused worker completes after $failure and can start again',
      () async {
        final worker = CancellableMapWorker(_handle, debugName: 'worker test');
        addTearDown(worker.cancel);
        expect(await worker.run({}, reuse: true), {'count': 1});
        expect(await worker.run({}, reuse: true), {'count': 2});
        expect(await worker.run({failure: true}, reuse: true), isNull);
        expect(await worker.run({}, reuse: true), {'count': 1});
      },
    );
  }

  test('replacement during spawn only cancels the previous request', () async {
    final worker = CancellableMapWorker(_handle, debugName: 'worker test');
    addTearDown(worker.cancel);
    final first = worker.run({}, reuse: true);
    final second = worker.run({});
    expect(await first, isNull);
    expect(await second, {'count': 1});
  });
}
