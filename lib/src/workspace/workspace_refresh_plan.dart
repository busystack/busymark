import 'package:path/path.dart' as p;

import '../document/document_buffer.dart';
import '../document/workspace_model.dart';
import 'workspace_service.dart';

/// A single disk refresh. Candidate replacements are never written over a
/// different opening, a newer edit, or a file that changed during parsing.
final class WorkspaceRefreshPlan {
  WorkspaceRefreshPlan._(this.service, this.workspace, this._replacements);
  final WorkspaceService service;
  final Workspace workspace;
  final Map<String, _BufferReplacement> _replacements;

  static Future<WorkspaceRefreshPlan?> load({
    required WorkspaceService service,
    required Workspace workspace,
    required Workspace refreshed,
    required List<DocumentBuffer> requestedBuffers,
    required bool Function() isCurrent,
    required bool Function(DocumentBuffer) isRemoved,
  }) async {
    final refreshedWorkspace = workspace.kind == WorkspaceKind.singleMarkdown
        ? workspace.copyWith(
            files: _mergedDocumentFiles(workspace.files, refreshed.files),
            mediaIndex: refreshed.mediaIndex,
            diagnostics: refreshed.diagnostics,
            markdown: refreshed.markdown,
          )
        : refreshed.copyWith(openedAt: workspace.openedAt);
    final existingFiles = {
      for (final file in refreshed.files) file.absolutePath: file,
    };
    final replacements = <String, _BufferReplacement>{};
    for (final requested in requestedBuffers) {
      if (!isCurrent()) {
        return null;
      }
      final path = requested.filePath;
      if (path == null) {
        continue;
      }
      if (isRemoved(requested)) {
        continue;
      }
      final exists =
          existingFiles.containsKey(path) || await service.pathExists(path);
      if (!isCurrent()) {
        return null;
      }
      if (!exists) {
        replacements[requested.id] = _BufferReplacement(
          requested: requested,
          replacement: requested.copyWith(diskState: DocumentDiskState.deleted),
        );
        continue;
      }
      if (requested.isDirty) {
        continue;
      }
      final load = await service.loadTextWithSnapshot(path);
      if (!isCurrent()) {
        return null;
      }
      final sourceChanged = requested.text != load.text;
      replacements[requested.id] = _BufferReplacement(
        requested: requested,
        replacement: requested
            .replaced(load.text)
            .copyWith(
              lastSavedText: load.text,
              dirty: false,
              diskSnapshot: load.snapshot,
              format: load.format,
              revision: sourceChanged
                  ? requested.revision + 1
                  : requested.revision,
              diskState: DocumentDiskState.present,
            ),
      );
    }
    if (!isCurrent()) {
      return null;
    }
    return WorkspaceRefreshPlan._(service, refreshedWorkspace, replacements);
  }

  Future<void> discardChangedFiles() async {
    for (final entry in _replacements.entries.toList(growable: false)) {
      final replacement = entry.value.replacement;
      final path = replacement.filePath;
      final snapshot = replacement.diskSnapshot;
      if (replacement.diskState != DocumentDiskState.present ||
          path == null ||
          snapshot == null) {
        continue;
      }
      if (await service.fileChangedSince(path, snapshot)) {
        _replacements.remove(entry.key);
      }
    }
  }

  List<DocumentBuffer> reconcile(List<DocumentBuffer> liveBuffers) {
    return List.unmodifiable([
      for (final live in liveBuffers)
        if (_replacements[live.id] case final result?)
          if (matchesRefreshRequest(live, result.requested))
            result.replacement.copyWith(
              editorState: live.replaced(result.replacement.text).editorState,
            )
          else
            live
        else
          live,
    ]);
  }
}

class _BufferReplacement {
  const _BufferReplacement({
    required this.requested,
    required this.replacement,
  });

  final DocumentBuffer requested;
  final DocumentBuffer replacement;
}

bool matchesRefreshRequest(DocumentBuffer live, DocumentBuffer requested) {
  return identical(live.opening, requested.opening) &&
      live.id == requested.id &&
      live.filePath == requested.filePath &&
      live.text == requested.text &&
      live.lastSavedText == requested.lastSavedText &&
      live.dirty == requested.dirty &&
      live.revision == requested.revision &&
      live.diskState == requested.diskState &&
      sameFileSnapshot(live.diskSnapshot, requested.diskSnapshot);
}

DocumentBuffer? selectRefreshBuffer(
  List<DocumentBuffer> buffers,
  String? activeBufferId,
  String? refreshedActivePath,
) {
  final active = activeBufferId == null
      ? null
      : buffers.where((buffer) => buffer.id == activeBufferId).firstOrNull;
  if (active != null) return active;
  final refreshed = refreshedActivePath == null
      ? null
      : buffers
            .where(
              (buffer) =>
                  buffer.filePath != null &&
                  p.equals(buffer.filePath!, refreshedActivePath),
            )
            .firstOrNull;
  return refreshed ?? buffers.firstOrNull;
}

List<DocumentFile> _mergedDocumentFiles(
  List<DocumentFile> current,
  List<DocumentFile> refreshed,
) {
  final refreshedPaths = {for (final file in refreshed) file.absolutePath};
  return List.unmodifiable([
    for (final file in current)
      if (!refreshedPaths.contains(file.absolutePath)) file,
    ...refreshed,
  ]);
}
