import 'package:busymark/src/assets/asset_input_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('busymark.test/asset_input_audio');
  final messenger = binding.defaultBinaryMessenger;
  late AssetInputService service;

  setUp(() => service = AssetInputService(channel: channel));
  tearDown(() async {
    messenger.setMockMethodCallHandler(channel, null);
    await service.dispose();
  });

  test(
    'clipboard media prefer files, then PNG, then supported audio',
    () async {
      final calls = <String>[];
      var files = <String>['/a.png'];
      var png = Uint8List.fromList([1]);
      final audio = Uint8List.fromList([2]);
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        return switch (call.method) {
          'readClipboardImageFiles' => files,
          'readClipboardImagePng' => png,
          'readClipboardAudio' => audio,
          _ => fail('Unexpected clipboard read'),
        };
      });
      final fromFile = await service.readClipboardMedia(supportsAudio: true);
      expect(fromFile.files, files);
      expect(hasPasteableMedia(fromFile), isTrue);
      expect(calls, ['readClipboardImageFiles']);

      calls.clear();
      files = [];
      final image = await service.readClipboardMedia(supportsAudio: true);
      expect(image.png, png);
      expect(calls, ['readClipboardImageFiles', 'readClipboardImagePng']);

      calls.clear();
      png = Uint8List(0);
      final empty = await service.readClipboardMedia(supportsAudio: false);
      expect(hasPasteableMedia(empty), isFalse);
      expect(calls, isNot(contains('readClipboardAudio')));
      final sound = await service.readClipboardMedia(supportsAudio: true);
      expect(sound.audio, audio);
      expect(hasPasteableMedia(sound), isFalse, reason: 'Malformed audio');
      expect(calls.last, 'readClipboardAudio');
    },
  );

  test('raw clipboard audio uses the separate binary channel method', () async {
    final bytes = Uint8List.fromList([0x4f, 0x67, 0x67, 0x53, 0x00, 0xff]);
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'readClipboardAudio');
      expect(call.arguments, isNull);
      return bytes;
    });

    expect(await service.readClipboardAudio(), orderedEquals(bytes));
  });

  test('raw clipboard audio ignores empty and nonbinary responses', () async {
    for (final response in [
      null,
      Uint8List(0),
      ['file:///tmp/clip.wav'],
    ]) {
      messenger.setMockMethodCallHandler(channel, (_) async => response);
      expect(await service.readClipboardAudio(), isNull);
    }
  });

  test(
    'an unavailable raw clipboard does not stop other paste paths',
    () async {
      expect(await service.readClipboardAudio(), isNull);
      messenger.setMockMethodCallHandler(channel, (_) async {
        throw PlatformException(code: 'clipboard-unavailable');
      });
      expect(await service.readClipboardAudio(), isNull);
    },
  );
}
