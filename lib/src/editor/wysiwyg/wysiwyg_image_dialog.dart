import 'package:file_selector/file_selector.dart';
import 'package:path/path.dart' as p;
import 'package:material_ui/material_ui.dart';

import '../../app/busymark_design.dart';
import '../../app/busymark_glyphs.dart';
import '../../app/localization.dart';
import '../../assets/asset_ingestion_service.dart';

class WysiwygImageDialogResult {
  const WysiwygImageDialogResult({
    required this.source,
    required this.alt,
    this.asset,
  });

  final String source;
  final String alt;
  final IngestedAsset? asset;
}

abstract final class BusyMarkImageDialogKeys {
  static const source = ValueKey<String>('wysiwyg-image-source-field');
  static const alt = ValueKey<String>('wysiwyg-image-alt-field');
  static const choose = ValueKey<String>('wysiwyg-image-choose');
  static const cancel = ValueKey<String>('wysiwyg-image-cancel');
  static const submit = ValueKey<String>('wysiwyg-image-submit');
}

class WysiwygImageDialog extends StatefulWidget {
  const WysiwygImageDialog({
    super.key,
    required this.title,
    this.initialSource = '',
    this.initialAlt = '',
    required this.submitLabel,
    required this.ingestSelectedImage,
    required this.findSelectedAsset,
    this.initialAsset,
    this.onSaveRequired,
  });

  final String title;
  final String initialSource;
  final String initialAlt;
  final String submitLabel;
  final IngestedAsset? initialAsset;
  final Future<IngestedAsset> Function(String sourcePath) ingestSelectedImage;
  final IngestedAsset? Function(String markdownPath) findSelectedAsset;
  final VoidCallback? onSaveRequired;

  @override
  State<WysiwygImageDialog> createState() => _ImageDialogState();
}

class _ImageDialogState extends State<WysiwygImageDialog> {
  final _sourceController = TextEditingController();
  final _altController = TextEditingController();
  String? _errorMessage;
  IngestedAsset? _selectedAsset;

  @override
  void initState() {
    super.initState();
    _sourceController.text = widget.initialSource;
    _altController.text = widget.initialAlt;
    _selectedAsset = widget.initialAsset;
    _sourceController.addListener(_handleSourceChanged);
  }

  @override
  void dispose() {
    _sourceController.removeListener(_handleSourceChanged);
    _sourceController.dispose();
    _altController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BusyMarkModalEditorScaffold(
      title: widget.title,
      cancelLabel: context.l10n.cancel,
      saveLabel: widget.submitLabel,
      cancelKey: BusyMarkImageDialogKeys.cancel,
      saveKey: BusyMarkImageDialogKeys.submit,
      onCancel: () => Navigator.pop(context),
      onSave: _canSubmit ? _submit : null,
      children: [
        BusyMarkGroupedList(
          filled: true,
          children: [
            BusyMarkGroupedTextEntry(
              key: BusyMarkImageDialogKeys.source,
              label: context.l10n.source,
              controller: _sourceController,
              hintText: 'images/example.png',
              autofocus: true,
              textDirection: TextDirection.ltr,
              textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontFamily: BusyMarkTypography.monoFontFamily,
                fontFamilyFallback: BusyMarkTypography.monoFontFamilyFallback,
              ),
              textInputAction: TextInputAction.next,
              trailing: BusyMarkPushButton.standardIcon(
                key: BusyMarkImageDialogKeys.choose,
                icon: const Icon(BusyMarkGlyphs.folderOpen),
                label: Text(context.l10n.choose),
                onPressed: _chooseImage,
              ),
            ),
            if (_errorMessage case final message?)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  BusyMarkSpacing.md,
                  BusyMarkSpacing.xs,
                  BusyMarkSpacing.md,
                  BusyMarkSpacing.sm,
                ),
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
            BusyMarkGroupedTextEntry(
              key: BusyMarkImageDialogKeys.alt,
              label: context.l10n.altText,
              controller: _altController,
              hintText: context.l10n.describeTheImage,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
          ],
        ),
        const SizedBox(height: BusyMarkSpacing.lg),
      ],
    );
  }

  bool get _canSubmit => _sourceController.text.trim().isNotEmpty;

  void _handleSourceChanged() {
    final source = _sourceController.text.trim();
    if (source != _selectedAsset?.markdownPath) {
      _selectedAsset = widget.findSelectedAsset(source);
    }
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _chooseImage() async {
    final file = await openFile(
      acceptedTypeGroups: [
        XTypeGroup(
          label: context.l10n.fileTypeImages,
          extensions: const ['png', 'jpg', 'jpeg', 'gif', 'svg', 'webp'],
        ),
      ],
    );
    if (file == null || !mounted) {
      return;
    }
    try {
      final asset = await widget.ingestSelectedImage(file.path);
      if (!mounted) {
        return;
      }
      _selectedAsset = asset;
      _sourceController.text = asset.markdownPath;
      if (_altController.text.trim().isEmpty) {
        _altController.text = p.basenameWithoutExtension(file.name);
      }
      setState(() => _errorMessage = null);
    } on AssetSaveRequiredException {
      if (!mounted) {
        return;
      }
      Navigator.pop(context);
      widget.onSaveRequired?.call();
    } on AssetIngestionException catch (error) {
      if (mounted) {
        setState(() => _errorMessage = error.message);
      }
    }
  }

  void _submit() {
    final source = _sourceController.text.trim();
    if (source.isEmpty) {
      return;
    }
    Navigator.pop(
      context,
      WysiwygImageDialogResult(
        source: source,
        alt: _altController.text.trim(),
        asset: source == _selectedAsset?.markdownPath ? _selectedAsset : null,
      ),
    );
  }
}
