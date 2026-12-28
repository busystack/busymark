import 'package:flutter/widgets.dart';

import '../app/busymark_toast.dart';
import '../app/localization.dart';
import '../assets/asset_ingestion_service.dart';
import '../assets/document_media_context.dart';
import 'audio_authoring.dart';
import 'audio_dialogs.dart';
import 'document_audio_view.dart';
import 'structured_clipboard_paste.dart';

/// Capture the local file grant provider before the first asynchronous step.
/// Managed document providers ingest audio through the asset service instead.
LocalClipboardAudio? localClipboardAudio(
  BuildContext context,
  String documentPath,
  bool Function() isCurrent,
) {
  if (DocumentMediaScope.of(context) != null) return null;
  final access = DocumentAudioScope.fileAccessOf(context) ?? AudioFileAccess();
  return ({required sourcePath, required fileName, required bytes}) =>
      prepareClipboardAudioReference(
        context,
        access: access,
        documentPath: documentPath,
        sourcePath: sourcePath,
        fileName: fileName,
        bytes: bytes,
        isCurrent: isCurrent,
      );
}

Future<void> finalizeClipboardAssets(
  BuildContext? context,
  AssetIngestionService service,
  Iterable<IngestedAsset> assets, {
  bool announceAudio = false,
}) async {
  try {
    await service.commitAll(assets);
    if (context != null &&
        context.mounted &&
        announceAudio &&
        assets.any((asset) => asset.mimeType.startsWith('audio/'))) {
      BusyMarkToastOverlay.maybeShow(
        context,
        message: context.l10n.audioNoteAttachment,
      );
    }
  } on Object catch (error) {
    if (context == null || !context.mounted) return;
    BusyMarkToastOverlay.show(
      context,
      message: error is AssetIngestionException
          ? error.message
          : context.l10n.clipboardUnavailable,
      priority: BusyMarkToastPriority.high,
    );
  }
}
