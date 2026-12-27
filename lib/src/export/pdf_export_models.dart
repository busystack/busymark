import 'package:flutter/foundation.dart';

enum MarkdownPdfWarningCode {
  remoteImageSkipped,
  imageNotFound,
  imageUnsupported,
  imageTooLarge,
  imageLimitReached,
  imageReadFailed,
  visualizationRenderFailed,
  visualizationLimitReached,
  mathRenderFailed,
  mathLimitReached,
  writersideResolution,
}

@immutable
class MarkdownPdfWarning {
  const MarkdownPdfWarning(this.code, this.destination);

  final MarkdownPdfWarningCode code;
  final String destination;
}

@immutable
class PdfExportResult {
  const PdfExportResult({
    required this.destinationPath,
    required this.pageCount,
    required this.warnings,
  });

  final String destinationPath;
  final int? pageCount;
  final List<MarkdownPdfWarning> warnings;
}

/// PDF stages run sequentially. The current stage can stop its own renderer,
/// compiler, or nested Markdown export when the user cancels.
abstract class PdfCancellationToken {
  bool _cancelled = false;
  void Function()? _onCancel;

  bool get isCancelled => _cancelled;
  Exception get cancellationError;

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    _onCancel?.call();
  }

  void throwIfCancelled() {
    if (_cancelled) throw cancellationError;
  }

  void attach(void Function() onCancel) {
    _onCancel = onCancel;
    if (_cancelled) onCancel();
  }

  void detach() => _onCancel = null;
}
