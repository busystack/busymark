import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../app/localization.dart';
import '../app/save_destination_picker.dart';
import '../document/workspace_model.dart';
import '../markdown/markdown_parser.dart';
import '../markup/busymark_document.dart';
import '../nextcloud_notes/application/nextcloud_connection.dart';
import '../nextcloud_notes/application/notes_media.dart';
import '../workspace/workspace_controller.dart';
import 'export_options_editor.dart';
import 'markdown_pdf_models.dart';
import 'pdf_export_ui.dart';
import 'writerside_pdf_export_ui.dart';

export 'pdf_export_ui.dart' show markdownPdfExportServiceProvider;

bool canExportActiveMarkdown(WorkspaceState state) {
  final workspace = state.workspace;
  if (workspace == null ||
      workspace.kind == WorkspaceKind.writersideModule ||
      workspace.markdown == null) {
    return false;
  }
  return switch (workspace.kind) {
    WorkspaceKind.untitledMarkdown ||
    WorkspaceKind.singleMarkdown ||
    WorkspaceKind.nextcloudNotes => true,
    WorkspaceKind.markdownFolder =>
      workspace.activeFilePath != null &&
          workspace.fileByPath(workspace.activeFilePath!)?.kind ==
              DocumentKind.markdown,
    WorkspaceKind.writersideModule => false,
  };
}

bool canExportWorkspacePdf(WorkspaceState state) {
  return canExportActiveMarkdown(state) || canExportWritersidePdf(state);
}

Future<void> exportWorkspaceToPdf(
  BuildContext context,
  WidgetRef ref, {
  ExportOptionsSelection? configuredSelection,
  WorkspaceState? exportSnapshot,
  BusyDocument? documentSnapshot,
}) {
  final WorkspaceState snapshot =
      exportSnapshot ?? ref.read(workspaceControllerProvider);
  final workspace = snapshot.workspace;
  if (workspace?.kind == WorkspaceKind.writersideModule) {
    return exportWritersideModuleToPdf(
      context,
      ref,
      configuredSelection: configuredSelection,
    );
  }
  return exportActiveMarkdownToPdf(
    context,
    ref,
    configuredSelection: configuredSelection,
    exportSnapshot: exportSnapshot,
    documentSnapshot: documentSnapshot,
  );
}

Future<void> exportActiveMarkdownToPdf(
  BuildContext context,
  WidgetRef ref, {
  ExportOptionsSelection? configuredSelection,
  WorkspaceState? exportSnapshot,
  BusyDocument? documentSnapshot,
}) async {
  final WorkspaceState snapshot =
      exportSnapshot ?? ref.read(workspaceControllerProvider);
  if (!canExportActiveMarkdown(snapshot)) {
    return;
  }
  final workspace = snapshot.workspace!;
  final remoteRef = snapshot.activeBuffer?.remoteNote;
  final media = remoteRef == null
      ? null
      : NextcloudDocumentMedia(
          await ref.read(nextcloudNotesRepositoryProvider.future),
          remoteRef.accountId,
          remoteRef.localId,
        ).context;
  if (!context.mounted) return;

  final document =
      documentSnapshot ?? await prepareMarkdownPdfSnapshot(snapshot);
  if (!context.mounted) return;
  final selected =
      configuredSelection ??
      await showExportOptions(
        context,
        ref,
        canExportHtml: false,
        pdfTitlePageDefaults: PdfTitlePageData.fromDocument(document),
      );
  if (selected == null || selected.pdf == null || !context.mounted) return;
  final options = selected.pdf!;

  final activePath = workspace.activeFilePath ?? workspace.markdown?.filePath;
  final baseName = remoteRef != null
      ? snapshot.activeBuffer!.displayName
      : activePath == null || activePath.isEmpty
      ? context.l10n.untitledMarkdownFileName
      : p.basename(activePath);
  final destination = await pickSaveDestination(
    context,
    suggestedName: '${p.basenameWithoutExtension(baseName)}.pdf',
    initialDirectory: _initialDirectory(workspace, activePath),
    actionLabel: context.l10n.export,
    suffix: '.pdf',
    filterLabel: context.l10n.fileTypePdf,
    patterns: const ['*.[pP][dD][fF]'],
  );
  if (destination == null || !context.mounted) return;

  final token = MarkdownPdfCancellationToken();
  final request = MarkdownPdfExportRequest(
    source: snapshot.activeText,
    media: media,
    filePath: activePath ?? '',
    workspaceRoot: (workspace.filesystemRootPath ?? ''),
    destinationPath: destination.path,
    options: options,
    overwrite: destination.replacesExisting,
    authorization: destination,
    document: document,
    titlePage: selected.titlePage,
  );
  final service = ref.read(markdownPdfExportServiceProvider);
  await runPdfExport(
    context,
    title: context.l10n.exportingPdf,
    maxWidth: 420,
    token: token,
    operation: () => service.export(request, cancellationToken: token),
    onFailure: (error) async {
      final failure = error is MarkdownPdfExportException
          ? error
          : MarkdownPdfExportException(
              MarkdownPdfFailureCode.fileSystem,
              cause: error,
            );
      if (failure.code != MarkdownPdfFailureCode.cancelled) {
        await showMarkdownPdfExportError(context, failure);
      }
    },
  );
}

/// One immutable snapshot supplies both the cover defaults and exported body.
Future<BusyDocument> prepareMarkdownPdfSnapshot(WorkspaceState snapshot) async {
  final workspace = snapshot.workspace!;
  return (await const MarkdownParser().parseAsync(
    source: snapshot.activeText,
    filePath: workspace.activeFilePath ?? workspace.markdown?.filePath ?? '',
    workspaceRoot: (workspace.filesystemRootPath ?? '').isEmpty
        ? null
        : (workspace.filesystemRootPath ?? ''),
    mode: workspace.markdown!.mode,
    validateLocalReferences: false,
  )).busyDocument;
}

String? _initialDirectory(Workspace workspace, String? activePath) {
  if (activePath != null && activePath.isNotEmpty) {
    return p.dirname(activePath);
  }
  return (workspace.filesystemRootPath ?? '').isEmpty
      ? null
      : (workspace.filesystemRootPath ?? '');
}

@visibleForTesting
Future<void> showMarkdownPdfExportError(
  BuildContext context,
  MarkdownPdfExportException failure,
) {
  final message = switch (failure.code) {
    MarkdownPdfFailureCode.compilerUnavailable =>
      context.l10n.pdfExportUnavailable,
    MarkdownPdfFailureCode.timedOut => context.l10n.pdfExportTimedOut,
    MarkdownPdfFailureCode.destinationExists =>
      context.l10n.errorPathAlreadyExists(failure.detail),
    MarkdownPdfFailureCode.compilerFailed ||
    MarkdownPdfFailureCode.invalidOutput ||
    MarkdownPdfFailureCode.fileSystem ||
    MarkdownPdfFailureCode.cancelled => context.l10n.pdfExportFailed,
  };
  return showPdfExportError(
    context,
    title: context.l10n.exportAsPdf,
    message: message,
    detail: failure.code == MarkdownPdfFailureCode.destinationExists
        ? ''
        : failure.detail,
  );
}
