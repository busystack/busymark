import '../document/document_buffer.dart';
import '../document/workspace_model.dart';
import '../app/app_settings.dart';

/// Reuse the renderer's document capabilities for menu and command availability.
bool busyMarkDocumentViewAvailable(
  Workspace? workspace,
  DocumentBuffer? buffer,
  DocumentViewModePreference mode,
) =>
    workspace != null &&
    buffer != null &&
    (mode == DocumentViewModePreference.source ||
        resolveWorkspaceDocumentContext(
          workspace,
          buffer,
        ).kind.supportsVisualEditing);

/// A restored session or a path change can leave a visual mode on a
/// source-only document. Preserve the rest of the tab state when correcting it.
DocumentBuffer withAvailableDocumentView(
  Workspace workspace,
  DocumentBuffer buffer,
) {
  if (busyMarkDocumentViewAvailable(
    workspace,
    buffer,
    buffer.editorState.mode,
  )) {
    return buffer;
  }
  return buffer.copyWith(
    editorState: buffer.editorState.copyWith(
      mode: DocumentViewModePreference.source,
    ),
  );
}
