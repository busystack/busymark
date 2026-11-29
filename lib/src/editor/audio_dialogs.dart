import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../app/busymark_design.dart';
import '../app/busymark_glyphs.dart';
import '../app/localization.dart';
import '../app/save_destination_picker.dart';
import '../assets/asset_ingestion_service.dart';
import '../assets/asset_limits.dart';
import '../assets/audio_asset_format.dart';
import '../core/atomic_file_writer.dart';
import '../markdown/audio_media.dart';
import 'audio_authoring.dart';

Future<String?> pickLocalAudioFile(
  BuildContext context, {
  String? initialDirectory,
}) => pickLocalReferenceFile(
  context,
  filterLabel: context.l10n.audio,
  patterns: [
    for (final extension in AudioAssetFormat.extensions) ...[
      '*.$extension',
      '*.${extension.toUpperCase()}',
    ],
  ],
  initialDirectory: initialDirectory,
);

/// Restore an audio reference from a trusted clipboard file, or let the user
/// explicitly save retained bytes when there is no longer a reusable file.
Future<String?> prepareClipboardAudioReference(
  BuildContext context, {
  required AudioFileAccess access,
  required String documentPath,
  required String? sourcePath,
  required String fileName,
  required Uint8List? bytes,
  required bool Function() isCurrent,
}) async {
  if (!p.isAbsolute(documentPath)) throw const AssetSaveRequiredException();
  if (sourcePath != null) {
    try {
      final relative = await access.referenceForFile(
        selectedPath: sourcePath,
        documentPath: documentPath,
        expectedPath: sourcePath,
        isCurrent: isCurrent,
      );
      if (relative != null && isCurrent()) {
        return encodeAudioReferencePath(relative);
      }
    } on FileSystemException {
      // A retained snapshot remains usable with an explicit save location.
    }
  }
  if (!context.mounted || !isCurrent() || bytes == null) return null;
  final savedPath = await saveClipboardAudioBytes(
    context,
    bytes: bytes,
    fileName: fileName,
    isCurrent: isCurrent,
  );
  if (savedPath == null || !isCurrent()) return null;
  final relative = await access.referenceForFile(
    selectedPath: savedPath,
    documentPath: documentPath,
    remember: true,
    isCurrent: isCurrent,
  );
  return relative == null ? null : encodeAudioReferencePath(relative);
}

Future<String?> saveClipboardAudioBytes(
  BuildContext context, {
  required Uint8List bytes,
  required String fileName,
  required bool Function() isCurrent,
}) async {
  if (bytes.length > maximumManagedAssetBytes) return null;
  final format = AudioAssetFormat.identify(bytes);
  if (format == null) return null;
  final suffix = '.${format.extension}';
  final l10n = context.l10n;
  final destination = await pickSaveDestination(
    context,
    suggestedName: p.setExtension(p.basename(fileName), suffix),
    actionLabel: l10n.speechSaveAudio,
    acceptLabel: l10n.save,
    filterLabel: l10n.audioChooseFile,
    patterns: ['*$suffix'],
    suffix: suffix,
    isCurrent: isCurrent,
  );
  if (destination == null || !isCurrent()) return null;
  await const AtomicFileWriter().writeBytes(
    destination.path,
    bytes,
    overwrite: destination.replacesExisting,
    authorization: destination,
    checkBeforeCommit: () {
      if (!isCurrent()) {
        throw const FileSystemException('Audio paste target changed.');
      }
    },
  );
  return isCurrent() ? destination.path : null;
}

class AudioInsertion {
  const AudioInsertion.file() : url = null;
  const AudioInsertion.remote(this.url);

  final String? url;
}

class InsertAudioDialog extends StatefulWidget {
  const InsertAudioDialog({super.key, this.attachToNote = false});

  final bool attachToNote;

  @override
  State<InsertAudioDialog> createState() => _InsertAudioDialogState();
}

class _InsertAudioDialogState extends State<InsertAudioDialog> {
  final _url = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  void _insertUrl() {
    final url = Uri.tryParse(_url.text.trim());
    if (url == null ||
        url.scheme != 'https' ||
        !url.hasAuthority ||
        url.host.isEmpty ||
        url.userInfo.isNotEmpty) {
      setState(() => _error = context.l10n.audioInvalidUrl);
      return;
    }
    Navigator.pop(context, AudioInsertion.remote(url.toString()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BusyMarkDialogShell(
      title: l10n.insertAudio,
      maxWidth: BusyMarkSizes.dialogNarrow,
      actions: [
        BusyMarkDialogButton(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context),
        ),
        BusyMarkDialogButton(
          label: l10n.insertAudio,
          onPressed: _insertUrl,
          suggested: true,
        ),
      ],
      children: [
        BusyMarkGroupedList(
          filled: true,
          children: [
            BusyMarkActionRow(
              title: l10n.audioChooseFile,
              leading: const Icon(BusyMarkGlyphs.audioFile),
              onTap: () => Navigator.pop(context, const AudioInsertion.file()),
            ),
          ],
        ),
        if (widget.attachToNote) ...[
          const SizedBox(height: BusyMarkSpacing.sm),
          Text(l10n.audioNoteAttachment),
        ],
        const SizedBox(height: BusyMarkSpacing.md),
        BusyMarkGroupedList(
          filled: true,
          children: [
            BusyMarkGroupedTextEntry(
              label: l10n.audioUrl,
              controller: _url,
              errorText: _error,
              keyboardType: TextInputType.url,
              autocorrect: false,
              enableSuggestions: false,
              onChanged: (_) => setState(() => _error = null),
              onSubmitted: (_) => _insertUrl(),
            ),
          ],
        ),
      ],
    );
  }
}

class AudioEditHtmlDialog extends StatefulWidget {
  const AudioEditHtmlDialog({super.key, required this.audio});

  final BusyAudio audio;

  @override
  State<AudioEditHtmlDialog> createState() => _AudioEditHtmlDialogState();
}

class _AudioEditHtmlDialogState extends State<AudioEditHtmlDialog> {
  late final _markup = TextEditingController(text: widget.audio.rawSource);
  String? _error;

  @override
  void dispose() {
    _markup.dispose();
    super.dispose();
  }

  void _apply() {
    if (_markup.text == widget.audio.rawSource) {
      Navigator.pop(context, widget.audio.rawSource);
      return;
    }
    final markup = _markup.text.trim();
    if (parseAuthoredAudio(markup) == null) {
      setState(() => _error = context.l10n.audioInvalidMarkup);
      return;
    }
    Navigator.pop(context, markup);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BusyMarkDialogShell(
      title: l10n.editHtml,
      maxWidth: BusyMarkSizes.dialogWide,
      actions: [
        BusyMarkDialogButton(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context),
        ),
        BusyMarkDialogButton(
          label: l10n.apply,
          onPressed: _apply,
          suggested: true,
        ),
      ],
      children: [
        BusyMarkGroupedList(
          filled: true,
          children: [
            BusyMarkGroupedTextEntry(
              label: l10n.audioMarkup,
              controller: _markup,
              minLines: 3,
              maxLines: 10,
              errorText: _error,
              autocorrect: false,
              enableSuggestions: false,
              onChanged: (_) => setState(() => _error = null),
            ),
          ],
        ),
      ],
    );
  }
}
