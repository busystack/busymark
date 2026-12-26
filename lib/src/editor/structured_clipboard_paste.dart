import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../assets/asset_ingestion_service.dart';
import '../clipboard/clipboard_models.dart';
import '../markup/audio_media.dart';
import 'clipboard_paste_resolver.dart';
import 'wysiwyg/wysiwyg_clipboard_fragment.dart';

typedef LocalClipboardAudio =
    Future<String?> Function({
      required String? sourcePath,
      required String fileName,
      required Uint8List? bytes,
    });

/// One candidate from a captured clipboard. A null result lets the resolver
/// try its next representation. A stale target or cancelled audio dialog
/// always ends the paste.
final class StructuredClipboardPaste {
  StructuredClipboardPaste(this.fragment, this.snapshot)
    : _audio = fragment.audioReferences;

  final WysiwygClipboardFragment fragment;
  final BusyMarkClipboardSnapshot snapshot;
  final Set<String> _audio;

  bool get hasAudio => _audio.isNotEmpty;
  bool get hasAudioMedia => fragment.mediaPaths.keys.any(_audio.contains);
  bool get incomplete =>
      fragment.mediaPaths.isNotEmpty && !snapshot.mediaComplete;

  String? _trustedAudioPath(String path) =>
      snapshot.sessionOwned &&
          p.isAbsolute(fragment.sourcePath) &&
          p.isAbsolute(path)
      ? path
      : null;

  bool canPrepare(
    AssetIngestionService service, {
    required bool supportsAudio,
  }) {
    if (incomplete || hasAudio && !supportsAudio) return false;
    return fragment.mediaPaths.entries.every((entry) {
      final bytes = snapshot.mediaBytes[entry.key];
      if (_audio.contains(entry.key)) {
        return _trustedAudioPath(entry.value) != null ||
            (bytes != null && service.canIngestAudioBytes(bytes));
      }
      return bytes != null &&
          service.canIngestMediaBytes(
            bytes: bytes,
            suggestedFileName: p.basename(entry.value),
          );
    });
  }

  Future<ClipboardPasteResult?> run({
    required AssetIngestionService service,
    required AssetIngestionRequest request,
    required bool Function() isCurrent,
    required LocalClipboardAudio? localAudio,
    required ClipboardPasteResult? Function(WysiwygClipboardFragment) insert,
    required Future<void> Function(List<IngestedAsset>) finalize,
    required void Function(AssetIngestionException) onError,
  }) async {
    if (!isCurrent()) return ClipboardPasteResult.staleTarget;
    if (incomplete) return hasAudio ? ClipboardPasteResult.unsupported : null;
    final assets = <IngestedAsset>[];
    var inserted = false;
    AssetIngestionException? failure;
    try {
      final destinations = <String, String>{};
      if (fragment.mediaPaths.isNotEmpty) {
        var ready = false;
        try {
          ready = await _restoreMedia(
            service,
            request,
            assets,
            destinations,
            localAudio,
            isCurrent,
          );
        } on AssetIngestionException catch (error) {
          failure = error;
        } on FileSystemException {
          // The retained source disappeared or cannot be opened.
        }
        if (!isCurrent()) return ClipboardPasteResult.staleTarget;
        if (!ready) {
          return hasAudioMedia ? ClipboardPasteResult.cancelled : null;
        }
      }
      final result = insert(
        fragment.rebase(
          request.documentFilePath,
          mediaDestinations: destinations,
        ),
      );
      inserted = result == ClipboardPasteResult.inserted;
      if (inserted) await finalize(assets);
      return result;
    } finally {
      // Insertion transfers ownership to the document. A failed finalization
      // must leave its pending record and bytes available for recovery.
      if (!inserted && assets.isNotEmpty) await service.rollbackAll(assets);
      if (failure != null) onError(failure);
    }
  }

  Future<bool> _restoreMedia(
    AssetIngestionService service,
    AssetIngestionRequest request,
    List<IngestedAsset> assets,
    Map<String, String> destinations,
    LocalClipboardAudio? localAudio,
    bool Function() isCurrent,
  ) async {
    final publishedAudio = <String, String>{};
    const origin = AssetIngestionOrigin.clipboardImageFile;
    for (final entry in fragment.mediaPaths.entries) {
      if (!isCurrent()) return false;
      final resource = _audio.contains(entry.key)
          ? busyMarkAudioResourcePath(entry.key)
          : null;
      if (publishedAudio[resource] case final reference?) {
        destinations[entry.key] = reference;
        continue;
      }
      final bytes = snapshot.mediaBytes[entry.key];
      final source = resource == null ? null : _trustedAudioPath(entry.value);
      if ((bytes == null || bytes.isEmpty) && source == null) return false;
      final name = p.basename(entry.value);
      if (resource != null && localAudio != null) {
        final reference = await localAudio(
          sourcePath: source,
          fileName: name,
          bytes: bytes,
        );
        if (reference == null) return false;
        destinations[entry.key] = publishedAudio[resource] = reference;
        continue;
      }
      final IngestedAsset asset;
      if (bytes == null) {
        final canonical = await File(source!).resolveSymbolicLinks();
        if (!isCurrent() || !p.equals(canonical, source)) return false;
        asset = await service.ingestAudioFile(
          sourcePath: canonical,
          request: request,
          origin: origin,
        );
      } else {
        if (bytes.isEmpty) return false;
        final ingest = resource == null
            ? service.ingestMediaBytes
            : service.ingestAudioBytes;
        asset = await ingest(
          bytes: bytes,
          suggestedFileName: name,
          request: request,
          origin: origin,
        );
      }
      assets.add(asset);
      destinations[entry.key] = asset.markdownPath;
      if (resource != null) publishedAudio[resource] = asset.markdownPath;
    }
    return true;
  }
}
