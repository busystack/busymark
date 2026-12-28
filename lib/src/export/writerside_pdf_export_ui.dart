import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../app/localization.dart';
import '../app/save_destination_picker.dart';
import '../document/workspace_model.dart';
import '../workspace/workspace_controller.dart';
import '../workspace/workspace_safety.dart';
import '../writerside/writerside_model.dart';
import 'export_options_editor.dart';
import 'pdf_export_ui.dart';
import 'writerside_pdf_export_service.dart';
import 'writerside_pdf_models.dart';

final writersidePdfExportServiceProvider = Provider<WritersidePdfExportService>(
  (ref) => WritersidePdfExportService(
    markdownExporter: ref.watch(markdownPdfExportServiceProvider),
  ),
);

bool canExportWritersidePdf(WorkspaceState state) {
  final workspace = state.workspace;
  final module = workspace?.writersideModule;
  return workspace?.kind == WorkspaceKind.writersideModule &&
      module != null &&
      module.instances.any((instance) => !instance.isLibrary);
}

String defaultWritersideModuleName(WritersideModule module) {
  final configured = module.config.moduleName?.trim();
  return configured == null || configured.isEmpty
      ? p.basename(p.normalize(module.rootPath))
      : configured;
}

Future<void> exportWritersideModuleToPdf(
  BuildContext context,
  WidgetRef ref, {
  ExportOptionsSelection? configuredSelection,
}) async {
  if (!canExportWritersidePdf(ref.read(workspaceControllerProvider))) {
    return;
  }
  if (!await confirmSafeToContinue(context, ref) || !context.mounted) {
    return;
  }
  final snapshot = ref.read(workspaceControllerProvider);
  final workspace = snapshot.workspace;
  final module = workspace?.writersideModule;
  if (workspace == null || module == null) {
    return;
  }
  final instances = module.instances
      .where((instance) => !instance.isLibrary)
      .toList(growable: false);
  final selected =
      configuredSelection ??
      await showExportOptions(
        context,
        ref,
        canExportHtml: false,
        instances: instances,
        workspaceRoot: workspace.rootPath,
      );
  if (selected == null ||
      selected.pdf == null ||
      selected.instance == null ||
      !context.mounted) {
    return;
  }
  final destination = await pickSaveDestination(
    context,
    suggestedName: '${selected.instance!.id}.pdf',
    initialDirectory: module.rootPath,
    actionLabel: context.l10n.export,
    suffix: '.pdf',
    filterLabel: context.l10n.fileTypePdf,
    patterns: const ['*.[pP][dD][fF]'],
  );
  if (destination == null || !context.mounted) return;

  final token = WritersidePdfCancellationToken();
  final request = WritersidePdfExportRequest(
    moduleRoot: module.rootPath,
    projectRoot: workspace.rootPath,
    instanceId: selected.instance!.id,
    destinationPath: destination.path,
    overwrite: destination.replacesExisting,
    authorization: destination,
    options: selected.pdf!,
    titlePage: selected.titlePage,
  );
  final service = ref.read(writersidePdfExportServiceProvider);
  await runPdfExport(
    context,
    title: context.l10n.exportingWritersidePdf,
    maxWidth: 440,
    token: token,
    operation: () => service.export(request, cancellationToken: token),
    onFailure: (error) async {
      final failure = error is WritersidePdfExportException
          ? error
          : WritersidePdfExportException(
              WritersidePdfFailureCode.fileSystem,
              cause: error,
            );
      if (failure.code != WritersidePdfFailureCode.cancelled) {
        await _showWritersidePdfError(context, failure);
      }
    },
  );
}

Future<void> _showWritersidePdfError(
  BuildContext context,
  WritersidePdfExportException failure,
) {
  final message = switch (failure.code) {
    WritersidePdfFailureCode.exporterUnavailable =>
      context.l10n.pdfExportUnavailable,
    WritersidePdfFailureCode.timedOut => context.l10n.pdfExportTimedOut,
    WritersidePdfFailureCode.destinationExists =>
      context.l10n.errorPathAlreadyExists(failure.detail),
    WritersidePdfFailureCode.invalidRequest ||
    WritersidePdfFailureCode.buildFailed ||
    WritersidePdfFailureCode.invalidOutput ||
    WritersidePdfFailureCode.fileSystem ||
    WritersidePdfFailureCode.cancelled => context.l10n.pdfExportFailed,
  };
  return showPdfExportError(
    context,
    title: context.l10n.exportWritersideAsPdf,
    message: message,
    detail: failure.code == WritersidePdfFailureCode.destinationExists
        ? ''
        : failure.detail,
  );
}
