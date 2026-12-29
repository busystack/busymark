import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:busymark/src/editor/clipboard_document_content.dart';
import 'dart:typed_data';

import 'package:busymark/src/assets/asset_ingestion_service.dart';
import 'package:busymark/src/clipboard/clipboard_models.dart';
import 'package:busymark/src/editor/audio_authoring.dart';
import 'package:busymark/src/editor/clipboard_paste_resolver.dart';
import 'package:busymark/src/editor/structured_clipboard_paste.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_clipboard_fragment.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_document_controller.dart';
import 'package:busymark/src/markup/busymark_document.dart';
import 'package:busymark/src/markup/markdown_mode.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'Home media staging rolls back earlier images on unsupported selection',
    () async {
      final root = await Directory.systemTemp.createTemp('clipboard-assets-');
      addTearDown(() => root.delete(recursive: true));
      final image = BusyMarkClipboardPayload(
        id: '1',
        acquiredAt: DateTime.now(),
        kind: BusyMarkClipboardContentKind.image,
        imageBytes: base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
        ),
      );
      final draft = ClipboardDocumentContent(
        request: AssetIngestionRequest(
          documentFilePath: '${root.path}/saved.md',
        ),
        imageLabel: 'Image',
        isCurrent: () => true,
      );
      await expectLater(
        draft.prepare([
          image,
          BusyMarkClipboardPayload(
            id: '2',
            acquiredAt: DateTime.now(),
            kind: BusyMarkClipboardContentKind.richText,
            mediaComplete: false,
          ),
        ]),
        throwsFormatException,
      );
      final path = draft.assets.single.absolutePath;
      expect(File(path).existsSync(), true);
      await draft.rollback();
      expect(File(path).existsSync(), false);
    },
  );

  late _Assets service;
  late bool current;
  late List<String> events;
  setUp(() {
    service = _Assets();
    current = true;
    events = service.events;
  });

  StructuredClipboardPaste paste({
    List<String> images = const ['a.png'],
    bool audio = false,
    bool owned = true,
  }) {
    final clip = WysiwygClipboardFragment(
      mode: MarkdownMode.gfm,
      sourcePath: '/src/from.md',
      mediaPaths: {
        for (final image in images) image: '/src/$image',
        if (audio) ...{
          'clip.ogg?t=1': '/src/clip.ogg',
          'clip.ogg#t=2': '/src/clip.ogg',
        },
      },
      blocks: [
        for (final image in images)
          BusyWysiwygStyledBlock(
            kind: BusyBlockKind.image,
            text: '',
            ranges: const [],
            attributes: {'src': image},
          ),
        if (audio)
          BusyWysiwygStyledBlock(
            kind: BusyBlockKind.audio,
            text: '',
            ranges: const [],
            completeBlock: BusyBlock(
              id: 'audio',
              kind: BusyBlockKind.audio,
              audio: parseAuthoredAudio(
                '<audio><source src="clip.ogg?t=1"><source src="clip.ogg#t=2"></audio>',
              )!,
            ),
          ),
      ],
    );
    return StructuredClipboardPaste(
      clip,
      BusyMarkClipboardSnapshot(
        external: !owned,
        sessionOwned: owned,
        fromSystemClipboard: true,
        mediaBytes: {
          for (final image in images) image: Uint8List.fromList([1]),
        },
      ),
    );
  }

  Future<ClipboardPasteResult?> run(
    StructuredClipboardPaste paste, {
    ClipboardPasteResult? result = ClipboardPasteResult.inserted,
    LocalClipboardAudio? audio,
    bool failFinalize = false,
  }) => paste.run(
    service: service,
    request: const AssetIngestionRequest(documentFilePath: '/dst/note.md'),
    localAudio: audio,
    isCurrent: () => current,
    onError: (error) => events.add(error.code),
    insert: (fragment) {
      events.add('insert');
      if (fragment.blocks.first.kind == BusyBlockKind.image) {
        expect(fragment.documentBlocks.first.attributes['src'], 'assets/a.png');
      }
      return result;
    },
    finalize: (assets) async {
      events.add('finalize');
      if (failFinalize) throw StateError('commit failed');
    },
  );

  test(
    'invalidation during ingestion rolls back without trying the next entry',
    () async {
      final gate = Completer<void>();
      service.gate = gate.future;
      final result = run(paste(images: ['a.png', 'b.png']));
      await service.started.future;
      current = false;
      gate.complete();
      expect(await result, ClipboardPasteResult.staleTarget);
      expect(events, ['stage a.png', 'rollback a.png']);
    },
  );

  test(
    'ingestion failures roll back earlier assets before notifying the view',
    () async {
      service.reject = 'b.png';
      expect(await run(paste(images: ['a.png', 'b.png'])), isNull);
      expect(events, [
        'stage a.png',
        'stage b.png',
        'rollback a.png',
        'rejected',
      ]);
    },
  );

  test(
    'declining insertion releases the assets for the next candidate',
    () async {
      expect(await run(paste(), result: null), isNull);
      expect(events, ['stage a.png', 'insert', 'rollback a.png']);
    },
  );

  test(
    'failed finalization preserves files referenced by the inserted fragment',
    () async {
      await expectLater(run(paste(), failFinalize: true), throwsStateError);
      expect(events, ['stage a.png', 'insert', 'finalize']);
    },
  );

  test(
    'only session-owned audio can use a retained path and aliases resolve once',
    () async {
      final external = paste(images: [], audio: true, owned: false);
      expect(external.canPrepare(service, supportsAudio: true), isFalse);
      final trusted = paste(images: [], audio: true);
      expect(trusted.canPrepare(service, supportsAudio: false), isFalse);
      expect(trusted.canPrepare(service, supportsAudio: true), isTrue);
      Future<String?> resolve({
        required String? sourcePath,
        required String fileName,
        required Uint8List? bytes,
      }) async {
        events.add('resolve $sourcePath');
        return 'audio/clip.ogg';
      }

      expect(
        await run(external, audio: resolve),
        ClipboardPasteResult.cancelled,
      );
      expect(events, isEmpty);
      expect(await run(trusted, audio: resolve), ClipboardPasteResult.inserted);
      expect(events, ['resolve /src/clip.ogg', 'insert', 'finalize']);
    },
  );
}

class _Assets extends AssetIngestionService {
  final started = Completer<void>();
  final events = <String>[];
  Future<void>? gate;
  String? reject;

  @override
  Future<IngestedAsset> ingestMediaBytes({
    required Uint8List bytes,
    required String suggestedFileName,
    required AssetIngestionRequest request,
    required AssetIngestionOrigin origin,
  }) async {
    events.add('stage $suggestedFileName');
    if (!started.isCompleted) started.complete();
    await gate;
    if (suggestedFileName == reject) {
      throw const AssetIngestionException('rejected', 'Media unavailable');
    }
    return IngestedAsset(
      absolutePath: '/dst/assets/$suggestedFileName',
      markdownPath: 'assets/$suggestedFileName',
      mimeType: 'image/png',
      reusedExisting: false,
      origin: origin,
    );
  }

  @override
  Future<void> rollbackAll(Iterable<IngestedAsset> assets) async {
    for (final asset in assets) {
      events.add('rollback ${asset.markdownPath.split('/').last}');
    }
  }
}
