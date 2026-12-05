import 'dart:io';
import 'dart:typed_data';

import 'package:busymark/src/assets/asset_ingestion_service.dart';
import 'package:busymark/src/assets/asset_limits.dart';
import 'package:busymark/src/assets/audio_asset_format.dart';
import 'package:busymark/src/assets/provider_asset_ingestion_service.dart';
import 'package:busymark/src/editor/audio_authoring.dart';
import 'package:busymark/src/markdown/busymark_document.dart';
import 'package:busymark/src/markdown/markdown_parser.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_clipboard_fragment.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_document_controller.dart';
import 'package:busymark/src/speech/speech_pcm.dart';
import 'package:busymark/src/speech/speech_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  final wave = encodeSpeechWave(SpeechPcm(Uint8List(4800), sampleRate: 24000));

  test(
    'selected local recording retains its location and URI characters',
    () async {
      final root = await Directory.systemTemp.createTemp('audio-reference-');
      addTearDown(() => root.delete(recursive: true));
      final document = await File(
        p.join(root.path, 'notes.md'),
      ).writeAsString('Note');
      final folder = await Directory(
        p.join(root.path, 'nested', 'recordings'),
      ).create(recursive: true);
      final file = await File(
        p.join(folder.path, "Récit #1? & ' % (live).wav"),
      ).writeAsBytes(wave);
      final access = AudioFileAccess();
      final reference = await access.referenceForFile(
        selectedPath: file.path,
        documentPath: document.path,
      );
      expect(reference, p.relative(file.path, from: root.path));
      final markup = audioReferenceMarkup(reference!, localPath: true);
      expect(markup, contains('nested/recordings/R%C3%A9cit%20%231%3F%20%26'));
      final destination = parseAuthoredAudio(markup)!.directSource!.destination;
      expect(
        await resolveDocumentAudioPath(
          '$destination?clip=1#t=3',
          documentPath: document.path,
          rootPath: root.path,
        ),
        await file.resolveSymbolicLinks(),
      );
      expect(await file.readAsBytes(), wave);
      expect(
        await root
            .list(recursive: true)
            .where((entry) => entry is File)
            .map((entry) => entry.path)
            .toList(),
        unorderedEquals([document.path, file.path]),
      );
      expect(AudioAssetFormat.identify([0, 9, 64, 5]), isNull);
    },
  );

  test(
    'only an explicit exact-file grant opens an external audio reference',
    () async {
      final root = await Directory.systemTemp.createTemp('audio-root-');
      final outside = await Directory.systemTemp.createTemp('audio-outside-');
      addTearDown(() async {
        await root.delete(recursive: true);
        await outside.delete(recursive: true);
      });
      final document = await File(
        p.join(root.path, 'test.md'),
      ).writeAsString('test');
      final recording = await File(
        p.join(outside.path, 'recording.wav'),
      ).writeAsBytes(wave);
      final second = await File(
        p.join(outside.path, 'other.wav'),
      ).writeAsBytes(wave);
      final link = await Link(
        p.join(root.path, 'hidden.wav'),
      ).create(recording.path);
      final access = AudioFileAccess();

      Future<String?> resolve(String reference, [AudioFileAccess? authority]) =>
          resolveDocumentAudioPath(
            reference,
            documentPath: document.path,
            rootPath: root.path,
            access: authority,
          );

      final relative = p.relative(recording.path, from: root.path);
      final uri = encodeAudioReferencePath(relative);
      expect(await resolve(uri), isNull);
      expect(await resolve('hidden.wav'), isNull);
      expect(
        await access.referenceForFile(
          selectedPath: second.path,
          documentPath: document.path,
          expectedPath: recording.path,
        ),
        isNull,
      );
      expect(
        await access.referenceForFile(
          selectedPath: recording.path,
          documentPath: document.path,
        ),
        relative,
      );
      expect(await resolve(uri, access), recording.path);
      expect(await resolve(uri, AudioFileAccess()), isNull);
      expect(await resolve(p.basename(link.path), access), isNull);
      await recording.delete();
      await Link(recording.path).create(second.path);
      expect(await resolve(uri, access), isNull);
    },
  );

  test(
    'large recordings can be referenced but cannot be managed assets',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'audio-large-reference-',
      );
      addTearDown(() => root.delete(recursive: true));
      final document = await File(
        p.join(root.path, 'notes.md'),
      ).writeAsString('');
      final recording = File(p.join(root.path, 'long recording.wav'));
      final bytes = ByteData.sublistView(wave);
      const length = maximumManagedAssetBytes + 4096;
      bytes.setUint32(4, length - 8, Endian.little);
      bytes.setUint32(40, length - 44, Endian.little);
      final output = await recording.open(mode: FileMode.write);
      await output.writeFrom(wave);
      await output.truncate(length);
      await output.close();
      bytes.setUint32(4, wave.length - 8, Endian.little);
      bytes.setUint32(40, wave.length - 44, Endian.little);
      expect(await AudioAssetFormat.inspect(recording), isNull);
      expect(
        await AudioAssetFormat.inspectReference(recording),
        AudioAssetFormat.wav,
      );
      final reference = await AudioFileAccess().referenceForFile(
        selectedPath: recording.path,
        documentPath: document.path,
      );
      expect(reference, 'long recording.wav');
      await document.writeAsString(
        audioReferenceMarkup(reference!, localPath: true),
      );
      final reopened = parseAuthoredAudio(await document.readAsString())!;
      expect(
        await resolveDocumentAudioPath(
          reopened.directSource!.destination,
          documentPath: document.path,
          rootPath: root.path,
        ),
        recording.path,
      );
      expect(await recording.length(), length);
      expect(
        await root.list().map((entry) => entry.path).toList(),
        unorderedEquals([document.path, recording.path]),
      );
    },
  );

  test(
    'a picker remembers only the exact document and recording after reopening',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'audio-remembered-reference-',
      );
      addTearDown(() => root.delete(recursive: true));
      final documents = await Directory(p.join(root.path, 'project')).create();
      final document = await File(
        p.join(documents.path, 'notes.md'),
      ).writeAsString('');
      final otherDocument = await File(
        p.join(documents.path, 'unrelated.md'),
      ).writeAsString('');
      final recording = await File(
        p.join(root.path, 'recording.wav'),
      ).writeAsBytes(wave);
      final otherRecording = await File(
        p.join(root.path, 'other.wav'),
      ).writeAsBytes(wave);
      final permissions = Directory(p.join(root.path, 'private'));
      AudioFileAccess newOpening() =>
          AudioFileAccess(permissionsDirectory: permissions);
      final grant = newOpening();
      await grant.referenceForFile(
        selectedPath: recording.path,
        documentPath: document.path,
        remember: true,
      );
      await grant.referenceForFile(
        selectedPath: otherRecording.path,
        documentPath: document.path,
      );
      // A regular document save may replace the Markdown inode.
      await (await File(p.join(documents.path, 'saved')).writeAsString(
        '<audio controls src="../recording.wav"></audio>',
      )).rename(document.path);

      Future<String?> reopen(File doc, String reference) =>
          resolveDocumentAudioPath(
            reference,
            documentPath: doc.path,
            rootPath: documents.path,
            access: newOpening(),
          );
      expect(
        await reopen(document, '../recording.wav?take=1#t=1'),
        recording.path,
      );
      expect(await reopen(otherDocument, '../recording.wav'), isNull);
      expect(await reopen(document, '../other.wav'), isNull);
      expect(await newOpening().selectedFilesFor(document.path), {
        recording.path,
      });
      await recording.delete();
      final symlink = await Link(recording.path).create(otherRecording.path);
      expect(await reopen(document, '../recording.wav'), isNull);
      await symlink.delete();
      await otherRecording.rename(recording.path);
      expect(await reopen(document, '../recording.wav'), isNull);
      expect(await newOpening().selectedFilesFor(document.path), isEmpty);
    },
  );

  test(
    'audio attachment publication keeps captured bytes and provider ownership',
    () async {
      final captured = <Uint8List>[];
      final cancelled = <String>[];
      final service = ProviderAssetIngestionService(
        publish: (bytes, filename) async {
          expect(filename, 'Récit (1) #é.wav');
          captured.add(bytes);
          return const ManagedAssetPublication(
            id: 'id',
            reference: 'recording.wav',
            cachedPath: '/cache/recording',
          );
        },
        cancelPublication: (reference) async => cancelled.add(reference),
      );
      const request = AssetIngestionRequest(
        documentFilePath: '',
        workspaceKind: AssetWorkspaceKind.standalone,
      );
      final bytes = Uint8List.fromList(wave);
      final pending = service.ingestAudioBytes(
        bytes: bytes,
        suggestedFileName: 'Récit (1) #é.wav',
        request: request,
        origin: AssetIngestionOrigin.audioPicker,
      );
      bytes.fillRange(0, bytes.length, 63);
      final result = await pending;
      expect(captured.single, wave);
      expect(result.markdownPath, 'recording.wav');
      expect(result.mimeType, 'audio/wav');
      await service.rollback(result);
      expect(cancelled, [result.markdownPath]);
      await expectLater(
        const AssetIngestionService().ingestAudioBytes(
          bytes: wave,
          suggestedFileName: 'recording.wav',
          request: request,
          origin: AssetIngestionOrigin.audioPicker,
        ),
        throwsA(isA<AssetIngestionException>()),
      );
    },
  );

  test(
    'rich clipboard rebases audio and transcript links with separate ownership',
    () {
      const markup = """<audio controls='false' data-extra='preserved'>
<source src=first.ogg type='audio/ogg'>
<source src="second.wav?take=8&amp;sample=1">
<span data-extra='Keep'><a href=second.wav#download>Recording</a></span>
<a data-extra='original' href="../transcripts/R%C3%A9cit%20(1).md?view=full&amp;lang=fr#part%202">Transcript</a>
<a href=transcript.vtt?lang&#61;fr#cue>Captions</a>
<a href='https://example.invalid/transcript?x=1&amp;y=2#part'>Online</a></audio>""";
      final parsed = const MarkdownParser()
          .parse(
            filePath: '/docs/session/source.md',
            source: markup,
            validateLocalReferences: false,
          )
          .busyDocument;
      final block = parsed.blocks.single;
      final fragment = WysiwygClipboardFragment(
        blocks: [
          BusyWysiwygStyledBlock(
            kind: block.kind,
            text: block.plainText,
            ranges: const [],
            attributes: block.attributes,
            completeBlock: block,
          ),
        ],
        mode: parsed.mode,
        sourcePath: parsed.filePath,
      );
      final decoded = WysiwygClipboardFragment.decode(fragment.encode())!;
      expect(decoded.documentBlocks.single.kind, BusyBlockKind.audio);
      expect(decoded.audioReferences, {
        'first.ogg',
        'second.wav?take=8&sample=1',
        'second.wav#download',
      });
      final pasted = decoded.rebase(
        '/docs/published/voice/target.md',
        mediaDestinations: {
          'first.ogg': 'audio/rebased.ogg',
          'second.wav?take=8&sample=1': 'audio/other.wav',
          // Only owned audio may consume a media destination.
          '../transcripts/R%C3%A9cit%20(1).md?view=full&lang=fr#part%202':
              'audio/not-a-recording.wav',
        },
      );
      final result = pasted.documentBlocks.single.audio!;
      expect(
        result.rawSource,
        markup
            .replaceFirst('first.ogg', 'audio/rebased.ogg')
            .replaceFirst('second.wav?', 'audio/other.wav?')
            .replaceFirst('second.wav#download', 'audio/other.wav#download')
            .replaceFirst('../transcripts/', '../../transcripts/')
            .replaceFirst(
              'href=transcript.vtt',
              'href=../../session/transcript.vtt',
            ),
      );
      expect(result.controls, isTrue);
    },
  );

  test('inline audio keeps its transcript link when copied across folders', () {
    const markup =
        "Before <audio controls src='clip.wav'>"
        "<a href='text/transcript.md?v=2#first'><em>Read</em></a>"
        '</audio> after.';
    final document = const MarkdownParser()
        .parse(
          filePath: '/docs/session/source.md',
          source: markup,
          validateLocalReferences: false,
        )
        .busyDocument;
    final block = document.blocks.single;
    final clipboard = WysiwygClipboardFragment(
      blocks: [
        BusyWysiwygStyledBlock(
          kind: block.kind,
          text: block.plainText,
          ranges: const [],
          completeBlock: block,
        ),
      ],
      mode: document.mode,
      sourcePath: document.filePath,
    );
    expect(clipboard.audioReferences, {'clip.wav'});
    final pasted = clipboard.rebase(
      '/docs/published/target.md',
      mediaDestinations: {'clip.wav': 'audio/copied.wav'},
    );
    expect(
      pasted.markdown.trim(),
      markup
          .replaceFirst('clip.wav', 'audio/copied.wav')
          .replaceFirst('text/transcript.md', '../session/text/transcript.md'),
    );
  });

  test('rebases authored transcript links inside an HTML container', () {
    const markup = """<div data-extra='keep'>
<audio controls src='clip.wav'><a href=notes.vtt?v&#61;3#cue>Read</a></audio>
</div>""";
    final document = const MarkdownParser()
        .parse(
          filePath: '/docs/session/source.md',
          source: markup,
          validateLocalReferences: false,
        )
        .busyDocument;
    final block = document.blocks.single;
    expect(block.kind, BusyBlockKind.htmlBlock);
    final clipboard = WysiwygClipboardFragment(
      blocks: [
        BusyWysiwygStyledBlock(
          kind: block.kind,
          text: block.plainText,
          ranges: const [],
          completeBlock: block,
        ),
      ],
      mode: document.mode,
      sourcePath: document.filePath,
    );
    expect(clipboard.audioReferences, {'clip.wav'});
    final pasted = clipboard.rebase(
      '/docs/published/target.md',
      mediaDestinations: {'clip.wav': 'audio/copied.wav'},
    );
    expect(
      pasted.markdown.trim(),
      markup
          .replaceFirst('clip.wav', 'audio/copied.wav')
          .replaceFirst('notes.vtt', '../session/notes.vtt'),
    );
  });
}
