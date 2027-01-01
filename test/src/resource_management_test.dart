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

  test(
    'pack discovery restores a writer killed between the two renames',
    () async {
      final target = storage.destination(root, 'pack');
      await storage.stage(root, (stage) async {
        await File(p.join(stage.path, 'first')).writeAsString('original');
        await File(p.join(stage.path, 'second')).writeAsString('original');
        await storage.publish(stage, target);
      });
      final process = await Process.start(
        p.join(
          Platform.environment['FLUTTER_ROOT']!,
          'bin/cache/dart-sdk/bin/dart',
        ),
        [
          '--packages=.dart_tool/package_config.json',
          'test/support/resource_publication_process.dart',
          root.path,
        ],
      );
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
      final (model, _, _) = await createVoice(
        Directory(p.join(legacy.path, 'favorite')),
        'favorite',
      );
      PiperVoiceStore openStore() => PiperVoiceStore(
        directory: () async => common,
        legacyDirectory: () async => legacy,
        client: () => fail('Migration and discovery must work offline'),
      );
      final first = openStore();
      final installed = (await first.inventory()).single;
      expect(installed.id, 'favorite');
      expect(installed.directory.parent.path, common.path);
      expect(await model.exists(), isTrue);
      expect(
        await first.resolve('favorite').then((file) => file.readAsBytes()),
        [1, 2, 3],
      );
      final restarted = openStore();
      expect((await restarted.inventory()).single.bytes, installed.bytes);
      await restarted.remove((await restarted.inventory()).single);
      expect(await openStore().list(), isEmpty);
      expect(await model.exists(), isTrue);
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
