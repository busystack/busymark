import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../../assets/audio_asset_format.dart';
import '../../assets/document_media_resolver.dart';
import '../../clipboard/rich_clipboard_service.dart';
import '../../core/local_image_resolver.dart';
import '../../markup/audio_media.dart';
import '../../markup/busymark_document.dart';
import '../../markup/writerside_video.dart';
import '../audio_authoring.dart';
import '../clipboard_local_image_path.dart';
import 'wysiwyg_clipboard_fragment.dart';

/// Retain local media within the clipboard limits. An incomplete capture can
/// be copied, but must never authorize deletion of the original selection.
Future<
  ({Map<String, String> paths, Map<String, Uint8List> bytes, bool complete})
>
captureWysiwygClipboardMedia(
  WysiwygClipboardFragment fragment, {
  required DocumentMediaContext? media,
  required AudioFileAccess? audioAccess,
  required String? workspaceRoot,
  required String? writersideRoot,
  required String imagesDir,
}) async {
  final audio = fragment.audioReferences;
  final references = {...audio};

  void inline(BusyInline value) {
    if (value.kind == BusyInlineKind.image && value.destination != null) {
      references.add(value.destination!);
    }
    value.children.forEach(inline);
  }

  void block(BusyBlock value) {
    final mediaAttributes = switch (value.kind) {
      BusyBlockKind.video => busyMarkVideoMediaAttributes,
      BusyBlockKind.image => const {'src'},
      _ => const <String>{},
    };
    for (final name in mediaAttributes) {
      if (value.attributes[name] case final reference?) {
        references.add(reference);
      }
    }
    value.inlines.forEach(inline);
    value.children.forEach(block);
  }

  fragment.documentBlocks.forEach(block);
  final paths = <String, String>{};
  final bytes = <String, Uint8List>{};
  final localMedia = LocalMediaIndex(maxEntries: 1000);
  final resolvedResources = <String, String?>{};
  var remaining = maxRichClipboardOwnershipBytes;
  var complete = true;
  var examined = 0;
  for (final value in references) {
    final uri = Uri.tryParse(value);
    if (uri?.hasAuthority == true ||
        uri?.scheme == 'http' ||
        uri?.scheme == 'https') {
      continue;
    }
    if (media == null && uri?.hasScheme == true) continue;
    if (examined++ == maxClipboardFragmentMediaPaths) {
      complete = false;
      break;
    }
    try {
      final isAudio = audio.contains(value);
      final resource = isAudio ? busyMarkAudioResourcePath(value) : value;
      if (!resolvedResources.containsKey(resource)) {
        resolvedResources[resource] = media != null
            ? await media.resolve(resource)
            : isAudio
            ? await resolveDocumentAudioPath(
                resource,
                documentPath: fragment.sourcePath,
                access: audioAccess,
                rootPath:
                    workspaceRoot ??
                    writersideRoot ??
                    p.dirname(fragment.sourcePath),
              )
            : await localMedia.resolve(
                activeFilePath: fragment.sourcePath,
                destination: value,
                workspaceRoot: workspaceRoot,
                writersideRoot: writersideRoot,
                imagesDir: imagesDir,
              );
      }
      final path = resolvedResources[resource];
      if (path == null) {
        if (media != null || isAudio) complete = false;
        continue;
      }
      final file = File(path);
      if (isAudio &&
          media == null &&
          await AudioAssetFormat.inspectReference(file) == null) {
        complete = false;
        continue;
      }
      final length = await file.length();
      if (isAudio && media == null && length > 0) {
        paths[value] = path;
        if (length > remaining) continue;
      }
      if (length <= 0 || length > remaining) {
        complete = false;
        continue;
      }
      final retained = await readClipboardMediaBytes(file, length);
      if (retained == null) {
        complete = false;
        continue;
      }
      paths[value] = path;
      bytes[value] = retained;
      remaining -= length;
    } on IOException {
      complete = false;
    } on FormatException {
      complete = false;
    }
  }
  return (paths: paths, bytes: bytes, complete: complete);
}
