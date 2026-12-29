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

/// Old sessions may contain a visual mode for a source-only file.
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
