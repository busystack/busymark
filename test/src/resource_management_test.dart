import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:busymark/src/resources/resource_storage.dart';
import 'package:busymark/src/resources/resource_transfer.dart';
import 'package:busymark/src/speech/speech.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;

void main() {
  const storage = ResourceStorage();
  late Directory root;
  late AiCancellationToken token;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('busymark-pack-test-');
    token = AiCancellationToken();
  });

  tearDown(() async {
    await token.dispose();
    await root.delete(recursive: true);
  });

  Future<Process> startWriter([List<String> arguments = const []]) =>
      Process.start(
        p.join(
          Platform.environment['FLUTTER_ROOT']!,
          'bin/cache/dart-sdk/bin/dart',
        ),
        [
          '--packages=.dart_tool/package_config.json',
          'test/support/resource_publication_process.dart',
          root.path,
          ...arguments,
        ],
      );

  test(
    'pack discovery restores a writer killed between the two renames',
    () async {
      final target = storage.destination(root, 'pack');
      await storage.stage(root, (stage) async {
        await File(p.join(stage.path, 'first')).writeAsString('original');
        await File(p.join(stage.path, 'second')).writeAsString('original');
        await storage.publish(stage, target);
      });
      final process = await startWriter();
      addTearDown(() => process.kill(ProcessSignal.sigkill));
      final errors = process.stderr.transform(utf8.decoder).join();
      expect(
        await process.stdout
            .transform(utf8.decoder)
            .transform(const LineSplitter())
            .first,
        'backup ready',
      );
      expect(await target.exists(), isFalse);
      expect(process.kill(ProcessSignal.sigkill), isTrue);
      expect(await process.exitCode, -9, reason: await errors);
      expect(await storage.installedPaths(root), [target.path]);
      await storage.inspect(target, () async {
        expect(
          await File(p.join(target.path, 'first')).readAsString(),
          'original',
        );
        expect(
          await File(p.join(target.path, 'second')).readAsString(),
          'original',
        );
        expect(await storage.installedBytes(target), 16);
      });
      await storage.remove(target, verifyIdentity: () async {});
      expect(
        await root.list().where((entry) => entry is Directory).toList(),
        isEmpty,
      );
    },
  );

  test('cancelling an in-process lock wait skips the queued action', () async {
    final target = storage.destination(root, 'pack');
    final entered = Completer<void>();
    final release = Completer<void>();
    final holder = storage.transfer(target, () async {
      entered.complete();
      await release.future;
      return 'committed';
    });
    await entered.future;
    final cancellation = ResourceCancellation();
    try {
      final rejected = expectLater(
        storage.transfer(
          target,
          () async => fail('The cancelled waiter entered the lock'),
          cancellation: cancellation,
        ),
        throwsA(isA<ResourceCancelled>()),
      );
      cancellation.cancel();
      await rejected.timeout(const Duration(seconds: 2));
    } finally {
      release.complete();
      expect(await holder, 'committed');
    }
    expect(await storage.transfer(target, () async => 'retried'), 'retried');
  });

  test(
    'cancelling an OS lock wait returns while the other process holds it',
    () async {
      final target = storage.destination(root, 'pack');
      final process = await startWriter(['--hold-transfer']);
      final errors = process.stderr.transform(utf8.decoder).join();
      final cancellation = ResourceCancellation();
      try {
        expect(
          await process.stdout
              .transform(utf8.decoder)
              .transform(const LineSplitter())
              .first,
          'transfer locked',
        );
        final rejected = expectLater(
          storage.transfer(
            target,
            () async => fail('The cancelled waiter entered the lock'),
            cancellation: cancellation,
          ),
          throwsA(isA<ResourceCancelled>()),
        );
        // Let the contender reach the OS lock while the holder waits for stdin.
        await Future<void>.delayed(const Duration(milliseconds: 50));
        cancellation.cancel();
        await rejected.timeout(const Duration(seconds: 2));
      } finally {
        await process.stdin.close();
        expect(await process.exitCode, 0, reason: await errors);
      }
      expect(await storage.transfer(target, () async => 'retried'), 'retried');
    },
  );

  test(
    'cancellation wakes a stalled transfer immediately and allows retry',
    () async {
      final cancellation = ResourceCancellation();
      final response = StreamController<List<int>>();
      final subscribed = Completer<void>();
      response.onListen = subscribed.complete;
      final destination = File(p.join(root.path, 'body'));
      final capture = expectLater(
        receiveResourceFile(
          bytes: response.stream,
          destination: destination,
          maximumBytes: 2,
          expectedBytes: 2,
          cancellation: cancellation,
        ),
        throwsA(isA<ResourceCancelled>()),
      );
      await subscribed.future;
      cancellation.cancel();
      await capture.timeout(const Duration(seconds: 2));
      await response.close();
      await receiveResourceFile(
        bytes: Stream.value([1, 2]),
        destination: destination,
        maximumBytes: 2,
        expectedBytes: 2,
        cancellation: ResourceCancellation(),
      );
      expect(await destination.readAsBytes(), [1, 2]);
    },
  );

  Future<(File, File, File)> createVoice(Directory directory, String id) async {
    await directory.create(recursive: true);
    final model = await File(
      p.join(directory.path, '$id.onnx'),
    ).writeAsBytes([1, 2, 3]);
    final config = await File(
      '${model.path}.json',
    ).writeAsString('{"audio":{"sample_rate":22050}}');
    final license = await File(
      p.join(directory.path, 'MODEL_CARD'),
    ).writeAsString('Local model terms');
    return (model, config, license);
  }

  test(
    'legacy Piper pack migrates offline and removal survives revision restart',
    () async {
      final legacy = Directory(p.join(root.path, 'revision-data'));
      final common = Directory(p.join(root.path, 'common'));
      final (model, config, card) = await createVoice(
        Directory(p.join(legacy.path, 'favorite')),
        'favorite',
      );
      var validations = 0;
      PiperVoiceStore openStore() => PiperVoiceStore(
        directory: () async => common,
        legacyDirectory: () async => legacy,
        client: () => fail('Migration and discovery must work offline'),
        validateVoice: (staged, _) async {
          validations++;
          expect(staged.parent.parent.path, common.path);
          expect(staged.parent.path, isNot(p.join(common.path, 'favorite')));
          expect(await staged.readAsBytes(), await model.readAsBytes());
        },
      );
      final first = openStore();
      final installed = (await first.inventory()).single;
      expect(installed.id, 'favorite');
      expect(installed.directory.parent.path, common.path);
      expect(await model.exists(), isTrue);
      final manifest =
          jsonDecode(
                await File(
                  p.join(installed.directory.path, 'PROVENANCE.json'),
                ).readAsString(),
              )
              as Map<String, Object?>;
      expect(manifest['kind'], 'imported');
      expect(manifest['sizes'], {
        for (final file in [model, config, card])
          p.basename(file.path): await file.length(),
      });
      expect(manifest['sha256'], {
        for (final file in [model, config, card])
          p.basename(file.path): await resourceFileDigest(file),
      });
      expect(
        await File(p.join(model.parent.path, 'PROVENANCE.json')).exists(),
        isFalse,
      );
      expect(
        await first.resolve('favorite').then((file) => file.readAsBytes()),
        [1, 2, 3],
      );
      final restarted = openStore();
      expect((await restarted.inventory()).single.bytes, installed.bytes);
      expect(validations, 1);
      await restarted.remove((await restarted.inventory()).single);
      expect(await openStore().list(), isEmpty);
      expect(await model.exists(), isTrue);
    },
  );

  test(
    'an incompatible legacy Piper pack stays out of managed storage',
    () async {
      final legacy = Directory(p.join(root.path, 'revision-data'));
      final common = Directory(p.join(root.path, 'common'));
      final (model, _, _) = await createVoice(
        Directory(p.join(legacy.path, 'bad')),
        'bad',
      );
      final store = PiperVoiceStore(
        directory: () async => common,
        legacyDirectory: () async => legacy,
        validateVoice: (_, _) async => throw const AiException(
          AiFailureCode.rejected,
          'Incompatible model',
        ),
      );
      expect(
        (await store.inventory()).single.state,
        PiperVoiceState.incompatible,
      );
      await expectLater(store.resolve('bad'), throwsA(isA<AiException>()));
      expect(await storage.destination(common, 'bad').exists(), isFalse);
      expect(
        await File(p.join(common.path, '.bad-migrated')).exists(),
        isFalse,
      );
      expect(await model.readAsBytes(), [1, 2, 3]);
    },
  );

  test(
    'a manifestless Piper pack already in managed storage is verified once',
    () async {
      final pack = storage.destination(root, 'favorite');
      final (model, _, _) = await createVoice(pack, 'favorite');
      var validations = 0;
      final store = PiperVoiceStore(
        directory: () async => root,
        validateVoice: (voice, _) async {
          expect(voice.path, model.path);
          validations++;
        },
      );
      expect((await store.inventory()).single.state, PiperVoiceState.installed);
      expect(await File(p.join(pack.path, 'PROVENANCE.json')).exists(), isTrue);
      await model.writeAsBytes([3, 2, 1]);
      expect(
        (await store.inventory()).single.state,
        PiperVoiceState.incompatible,
      );
      expect(validations, 1);
    },
  );

  test(
    'Piper import and lookup can be cancelled while waiting for legacy migration',
    () async {
      final legacy = Directory(p.join(root.path, 'revision-data'));
      final common = Directory(p.join(root.path, 'common'));
      final (model, config, card) = await createVoice(
        storage.destination(legacy, 'waiting'),
        'waiting',
      );
      final target = storage.destination(common, 'waiting');
      final entered = Completer<void>();
      final release = Completer<void>();
      final holder = storage.transfer(target, () async {
        entered.complete();
        await release.future;
      });
      await entered.future;
      final store = PiperVoiceStore(
        directory: () async => common,
        legacyDirectory: () async => legacy,
        validateVoice: (_, _) async =>
            fail('Cancelled import started validation'),
      );
      try {
        final cancelled = throwsA(
          isA<AiException>().having(
            (error) => error.code,
            'code',
            AiFailureCode.cancelled,
          ),
        );
        final import = expectLater(
          store.importVoice(model, config, card, cancellationToken: token),
          cancelled,
        );
        final lookup = expectLater(
          store.withVoice(
            'waiting',
            (_) async => fail('Cancelled lookup opened the model'),
            cancellationToken: token,
          ),
          cancelled,
        );
        await Future<void>.delayed(const Duration(milliseconds: 50));
        token.cancel();
        await Future.wait([import, lookup]).timeout(const Duration(seconds: 2));
      } finally {
        release.complete();
        await holder;
      }
      expect(await target.exists(), isFalse);
    },
  );

  test(
    'Piper import validates staged data and reports later corruption',
    () async {
      final common = Directory(p.join(root.path, 'common'));
      final (model, config, card) = await createVoice(
        Directory(p.join(root.path, 'input')),
        'test',
      );
      var compatible = false;
      var validations = 0;
      final store = PiperVoiceStore(
        directory: () async => common,
        client: () => fail('Import must work offline'),
        validateVoice: (staged, _) async {
          validations++;
          expect(staged.parent.parent.path, common.path);
          if (!compatible) {
            throw const AiException(
              AiFailureCode.rejected,
              'Incompatible model',
            );
          }
        },
      );
      await expectLater(
        store.importVoice(model, config, card, cancellationToken: token),
        throwsA(isA<AiException>()),
      );
      expect(await store.inventory(), isEmpty);
      compatible = true;
      final first = store.importVoice(
        model,
        config,
        card,
        cancellationToken: token,
      );
      final duplicate = expectLater(
        store.importVoice(model, config, card, cancellationToken: token),
        throwsA(isA<AiException>()),
      );
      await Future.wait([first, duplicate]);
      expect(validations, 2);
      final available = (await store.inventory()).single;
      expect(available.state, PiperVoiceState.installed);
      expect(available.bytes, greaterThan(await model.length()));
      await File(
        p.join(available.directory.path, 'test.onnx'),
      ).writeAsBytes([3, 2, 1]);
      expect(
        (await store.inventory()).single.state,
        PiperVoiceState.incompatible,
      );
      expect(await store.list(), isEmpty);
      await expectLater(store.remove(available), throwsA(isA<AiException>()));
      await store.remove((await store.inventory()).single);
      await store.importVoice(model, config, card, cancellationToken: token);
      expect((await store.list()).single.id, 'test');
    },
  );

  test('Piper rejects a redirect outside the pinned source hosts', () async {
    var requests = 0;
    final store = PiperVoiceStore(
      directory: () async => root,
      client: () => MockClient((request) async {
        requests++;
        return http.Response(
          '',
          302,
          headers: {'location': 'https://unapproved.example/model'},
        );
      }),
    );
    await expectLater(
      store.install(PiperVoiceStore.downloads.first, cancellationToken: token),
      throwsA(
        isA<AiException>().having(
          (error) => error.code,
          'code',
          AiFailureCode.validation,
        ),
      ),
    );
    expect(requests, 1);
    expect(await store.list(), isEmpty);
  });
}
