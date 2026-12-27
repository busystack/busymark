import '../document/document_buffer.dart';
import '../document/workspace_model.dart';

const int maxWorkspaceSearchFileBytes = 1024 * 1024;

/// The project text documents eligible for both search and replacement.
/// Opening a tab does not expand this scope.
bool isSearchableWorkspaceDocument(DocumentFile file) => switch (file.kind) {
  DocumentKind.markdown ||
  DocumentKind.writersideMarkdownTopic ||
  DocumentKind.writersideXmlTopic ||
  DocumentKind.tree ||
  DocumentKind.config ||
  DocumentKind.variables ||
  DocumentKind.categories ||
  DocumentKind.gitIgnore ||
  DocumentKind.resource => true,
  DocumentKind.image || DocumentKind.unknown => false,
};

/// Prefer live text for known files, preserving WorkspaceState.bufferForPath's
/// first-opening rule. A separate index belongs to each search snapshot.
Map<String, DocumentBuffer> searchBuffersByPath(WorkspaceState state) {
  final buffers = <String, DocumentBuffer>{};
  for (final buffer in state.documentBuffers) {
    if (buffer.filePath case final path?) {
      buffers.putIfAbsent(path, () => buffer);
    }
  }
  return buffers;
}
