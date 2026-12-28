import 'package:flutter/foundation.dart';

import '../assets/document_media_context.dart';
import '../core/save_destination.dart';
import '../markup/busymark_document.dart';
import '../markup/markdown_model.dart';
import '../preferences/export_options.dart';
import 'pdf_export_models.dart';
import 'pdf_title_page.dart';

export '../preferences/export_options.dart';
export 'pdf_export_models.dart';
export 'pdf_title_page.dart';

@immutable
class MarkdownPdfExportRequest {
  const MarkdownPdfExportRequest({
    required this.source,
    required this.filePath,
    required this.workspaceRoot,
    required this.destinationPath,
    required this.options,
    required this.overwrite,
    this.authorization,
    this.mode = MarkdownMode.commonMark,
    this.document,
    this.titlePage,
    this.media,
  });

  final DocumentMediaContext? media;
  final String source;
  final String filePath;
  final String workspaceRoot;
  final String destinationPath;
  final PdfExportOptions options;
  final bool overwrite;
  final SaveDestination? authorization;
  final MarkdownMode mode;

  /// A pre-parsed semantic document. When present, PDF export consumes this
  /// tree directly and [source] is not reparsed.
  final BusyDocument? document;

  /// Resolved export-specific text, or null to use this request's snapshot.
  final PdfTitlePageData? titlePage;
}

enum MarkdownPdfFailureCode {
  compilerUnavailable,
  compilerFailed,
  timedOut,
  cancelled,
  invalidOutput,
  destinationExists,
  fileSystem,
}

class MarkdownPdfExportException implements Exception {
  const MarkdownPdfExportException(this.code, {this.detail = '', this.cause});

  final MarkdownPdfFailureCode code;
  final String detail;
  final Object? cause;

  @override
  String toString() => detail.isEmpty
      ? 'Markdown PDF export failed: ${code.name}'
      : 'Markdown PDF export failed: ${code.name}: $detail';
}

class MarkdownPdfCancellationToken extends PdfCancellationToken {
  @override
  Exception get cancellationError =>
      const MarkdownPdfExportException(MarkdownPdfFailureCode.cancelled);
}
