import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';

import '../app/busymark_design.dart';
import '../app/busymark_dialogs.dart';
import '../app/busymark_toast.dart';
import '../app/localization.dart';
import '../math/math_providers.dart';
import '../visualization/visualization_providers.dart';
import 'markdown_math_export.dart';
import 'markdown_pdf_export_service.dart';
import 'markdown_visualization_export.dart';
import 'pdf_export_models.dart';

final markdownPdfExportServiceProvider = Provider<MarkdownPdfExportService>(
  (ref) => MarkdownPdfExportService(
    visualizationRenderer: MarkdownVisualizationExportRenderer(
      coordinator: ref.watch(visualizationCoordinatorProvider),
    ),
    mathRenderer: MarkdownMathExportRenderer(
      coordinator: ref.watch(mathCoordinatorProvider),
    ),
  ),
);

Future<void> runPdfExport(
  BuildContext context, {
  required String title,
  required double maxWidth,
  required PdfCancellationToken token,
  required Future<PdfExportResult> Function() operation,
  required Future<void> Function(Object failure) onFailure,
}) async {
  final outcome = await showBusyMarkModalDialog<AsyncValue<PdfExportResult>>(
    context,
    barrierDismissible: false,
    builder: (_) => _PdfProgressDialog(
      title: title,
      maxWidth: maxWidth,
      token: token,
      operation: operation,
    ),
  );
  if (outcome == null || !context.mounted) return;
  if (outcome.error case final error?) {
    await onFailure(error);
    return;
  }
  final result = outcome.requireValue;
  final fileName = p.basename(result.destinationPath);
  final message = result.warnings.isEmpty
      ? context.l10n.pdfExported(fileName)
      : context.l10n.pdfExportedWithWarnings(fileName, result.warnings.length);
  BusyMarkToastOverlay.show(
    context,
    message: message,
    actionLabel: context.l10n.open,
    onAction: () => unawaited(
      launchUrl(
        Uri.file(result.destinationPath),
        mode: LaunchMode.externalApplication,
      ),
    ),
  );
}

class _PdfProgressDialog extends StatefulWidget {
  const _PdfProgressDialog({
    required this.title,
    required this.maxWidth,
    required this.token,
    required this.operation,
  });

  final String title;
  final double maxWidth;
  final PdfCancellationToken token;
  final Future<PdfExportResult> Function() operation;

  @override
  State<_PdfProgressDialog> createState() => _PdfProgressDialogState();
}

class _PdfProgressDialogState extends State<_PdfProgressDialog> {
  bool _running = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final route = ModalRoute.of(context)!;
      if (!route.isActive) return;
      _running = true;
      final outcome = await AsyncValue.guard(widget.operation);
      _running = false;
      if (mounted) completeBusyMarkDialog(context, outcome);
    });
  }

  @override
  void dispose() {
    if (_running) widget.token.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: BusyMarkDialogShell(
      title: widget.title,
      closable: false,
      maxWidth: widget.maxWidth,
      actions: [
        BusyMarkDialogButton(
          label: context.l10n.cancel,
          onPressed: widget.token.isCancelled
              ? null
              : () => setState(widget.token.cancel),
        ),
      ],
      children: const [
        BusyMarkProgressIndicator(),
        SizedBox(height: BusyMarkSpacing.md),
      ],
    ),
  );
}

Future<void> showPdfExportError(
  BuildContext context, {
  required String title,
  required String message,
  required String detail,
}) => showBusyMarkModalDialog<void>(
  context,
  builder: (context) => BusyMarkDialogShell(
    title: title,
    maxWidth: BusyMarkSizes.dialog,
    actions: [
      BusyMarkDialogButton(
        label: MaterialLocalizations.of(context).okButtonLabel,
        suggested: true,
        onPressed: () => Navigator.pop(context),
      ),
    ],
    children: [
      Text(message),
      if (detail.trim().isNotEmpty) ...[
        const SizedBox(height: BusyMarkSpacing.md),
        SelectionArea(
          child: Text(detail, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    ],
  ),
);
