import 'package:path/path.dart' as p;

import '../app/app_settings.dart';
import '../document/document_buffer.dart';
import '../document/text_format_metadata.dart';
import '../document/workspace_model.dart';
import 'recovery_persistence.dart';
import 'session_persistence.dart';
import 'workspace_service.dart';

typedef RestoredWorkspace = ({
  Workspace workspace,
  List<DocumentBuffer> buffers,
  DocumentBuffer active,
});

/// Reconstructs a session without mutating the current workspace or taking
/// ownership of recovery entries. The caller commits or releases adoptions.
final class SessionBufferLoader {
  const SessionBufferLoader(this._service);
  final WorkspaceService _service;

  Future<RestoredWorkspace?> load({
    required WorkspaceSessionSnapshot? session,
    required String? persistedWorkspacePath,
    required List<DocumentSessionEntry> sessionEntries,
    required List<DocumentRecoveryEntry> recoverEntries,
    required bool Function() isCurrent,
  }) async {
    if (!isCurrent()) return null;
    final workspace = await _loadWorkspace(
      persistedWorkspacePath,
      session?.activeBufferId,
      sessionEntries,
      recoverEntries,
    );
    final buffers = <DocumentBuffer>[];
    final index = _RecoveryIndex(recoverEntries);
    final consumedRecoveries = <(String?, String)>{};
    Future<({DocumentBuffer? buffer, DocumentRecoveryEntry? recovery})>
    loadSessionEntry(DocumentSessionEntry entry) async {
      final recovered = index.match(entry);
      final buffer = await _restoreSessionBuffer(entry, recovered);
      return (buffer: buffer, recovery: recovered);
    }

    // Bound file reads/decoding while preserving session order. A failed
    // batch drains every admitted read before recovery can be released;
    // no partial batch is published or left running after failure.
    const readBatchSize = 4;
    for (
      var offset = 0;
      offset < sessionEntries.length;
      offset += readBatchSize
    ) {
      if (!isCurrent()) return null;
      final end = offset + readBatchSize < sessionEntries.length
          ? offset + readBatchSize
          : sessionEntries.length;
      final loaded = await Future.wait([
        for (var index = offset; index < end; index++)
          loadSessionEntry(sessionEntries[index]),
      ], eagerError: false);
      for (final item in loaded) {
        final buffer = item.buffer;
        if (buffer != null) {
          buffers.add(buffer);
          final recovered = item.recovery;
          if (recovered != null) {
            consumedRecoveries.add((recovered.ownerId, recovered.id));
          }
        }
      }
    }
    final ids = {for (final buffer in buffers) buffer.id};
    final paths = {
      for (final buffer in buffers)
        if (buffer.filePath case final path?) p.normalize(path),
    };
    for (final recovered in recoverEntries) {
      if (!isCurrent()) return null;

      if (consumedRecoveries.contains((recovered.ownerId, recovered.id))) {
        continue;
      }
      var restoredId = recovered.id;
      var suffix = 1;
      while (!ids.add(restoredId)) {
        restoredId = '${recovered.id}:recovered:${suffix++}';
      }
      final path = recovered.filePath;
      final pathAlreadyOpen = path != null && !paths.add(p.normalize(path));
      final buffer = await _restoreRecoveryBuffer(
        recovered,
        idOverride: restoredId,
        detachFromPath: pathAlreadyOpen,
      );
      if (buffer != null) {
        buffers.add(buffer);
      }
    }
    if (buffers.isEmpty) {
      return null;
    }
    final activeId =
        buffers.any((buffer) => buffer.id == session?.activeBufferId)
        ? session!.activeBufferId!
        : buffers.first.id;
    final active = buffers.firstWhere((buffer) => buffer.id == activeId);

    return (
      workspace: workspace,
      buffers: List<DocumentBuffer>.unmodifiable(buffers),
      active: active,
    );
  }

  Future<Workspace> _loadWorkspace(
    String? persistedWorkspacePath,
    String? activeBufferId,
    List<DocumentSessionEntry> sessionEntries,
    List<DocumentRecoveryEntry> recoverEntries,
  ) async {
    final workspacePath =
        persistedWorkspacePath ??
        recoverEntries
            .map((entry) => entry.workspacePath)
            .whereType<String>()
            .firstOrNull ??
        recoverEntries
            .map((entry) => entry.filePath)
            .whereType<String>()
            .firstOrNull;
    late final Workspace workspace;
    if (workspacePath == null) {
      workspace = _service.createUntitledMarkdown();
    } else if (await _service.pathExists(workspacePath)) {
      workspace = await _service.openPath(workspacePath);
    } else {
      final activeEntry = sessionEntries
          .where((entry) => entry.id == activeBufferId)
          .firstOrNull;
      final activeRecovery = recoverEntries
          .where((entry) => entry.id == activeBufferId)
          .firstOrNull;
      final activePath =
          activeEntry?.filePath ??
          activeRecovery?.filePath ??
          sessionEntries
              .map((entry) => entry.filePath)
              .whereType<String>()
              .firstOrNull ??
          recoverEntries
              .map((entry) => entry.filePath)
              .whereType<String>()
              .firstOrNull;
      final seedText = activeRecovery?.text ?? '';
      final parsed = _service.createUntitledMarkdown(source: seedText);
      final standalone = p.extension(workspacePath).isNotEmpty;
      workspace = Workspace(
        id: 'missing:$workspacePath',
        rootPath: workspacePath,
        kind: standalone
            ? WorkspaceKind.singleMarkdown
            : WorkspaceKind.markdownFolder,
        openedAt: DateTime.now(),
        activeFilePath: activePath,
        openFilePaths: [
          for (final entry in sessionEntries)
            if (entry.filePath != null) entry.filePath!,
          for (final entry in recoverEntries)
            if (entry.filePath != null) entry.filePath!,
        ],
        files: const [],
        diagnostics: parsed.diagnostics,
        markdown: parsed.markdown,
      );
    }

    return workspace;
  }

  Future<DocumentBuffer?> _restoreSessionBuffer(
    DocumentSessionEntry session,
    DocumentRecoveryEntry? recovery,
  ) async {
    if (recovery != null) {
      return _restoreRecoveryBuffer(recovery, editorState: session.editorState);
    }
    final path = session.filePath;
    if (path == null) {
      return null;
    }
    if (!await _service.pathExists(path)) {
      const text = '';
      return DocumentBuffer(
        id: session.id,
        filePath: path,
        text: text,
        lastSavedText: text,
        dirty: false,
        format: TextFormatMetadata.utf8Lf,
        editorState: session.editorState,
        diskState: DocumentDiskState.deleted,
      );
    }
    final load = await _service.loadTextWithSnapshot(path);
    return loadedFileBuffer(
      path,
      load,
      id: session.id,
    ).copyWith(editorState: session.editorState);
  }

  Future<DocumentBuffer?> _restoreRecoveryBuffer(
    DocumentRecoveryEntry recovery, {
    DocumentEditorState? editorState,
    String? idOverride,
    bool detachFromPath = false,
  }) async {
    final bufferId = idOverride ?? recovery.id;
    final path = detachFromPath ? null : recovery.filePath;
    if (path == null) {
      return DocumentBuffer.untitled(
        id: bufferId,
        name:
            recovery.untitledName ??
            (recovery.filePath == null
                ? 'Untitled'
                : '${p.basename(recovery.filePath!)} (Recovered)'),
        text: recovery.text,
        mode: (editorState ?? recovery.editorState).mode,
      ).copyWith(
        editorState: editorState ?? recovery.editorState,
        lastSavedText: recovery.lastSavedText,
        // Recovery ownership itself is unsaved state. Even an empty payload
        // may represent an edited-empty document and must pass through the
        // protective-discard boundary before it can be removed.
        dirty: true,
        format: recovery.format,
        revision: recovery.revision,
        recovered: true,
      );
    }
    if (!await _service.pathExists(path)) {
      return DocumentBuffer(
        id: bufferId,
        filePath: path,
        text: recovery.text,
        lastSavedText: recovery.lastSavedText,
        dirty: true,
        diskSnapshot: recovery.diskSnapshot,
        format: recovery.format,
        editorState: editorState ?? recovery.editorState,
        revision: recovery.revision,
        diskState: DocumentDiskState.deleted,
        recovered: true,
      );
    }
    final disk = await _service.loadTextWithSnapshot(path);
    final conflict =
        recovery.diskSnapshot == null ||
        disk.snapshot.differsFrom(recovery.diskSnapshot!);
    return DocumentBuffer(
      id: bufferId,
      filePath: path,
      text: recovery.text,
      lastSavedText: recovery.lastSavedText,
      dirty: true,
      diskSnapshot: recovery.diskSnapshot,
      lastSavedFormat: conflict ? null : disk.format,
      format: recovery.format,
      editorState: editorState ?? recovery.editorState,
      revision: recovery.revision,
      diskState: conflict
          ? DocumentDiskState.conflict
          : DocumentDiskState.present,
      diskVersionText: conflict ? disk.text : null,
      diskVersionSnapshot: conflict ? disk.snapshot : null,
      recovered: true,
    );
  }
}

/// Preserve ambiguity. A duplicate recovery ID cannot fall through to a path
/// match. A session may only take entries from its recorded owner.
final class _RecoveryIndex {
  _RecoveryIndex(Iterable<DocumentRecoveryEntry> entries) {
    for (final entry in entries) {
      (_byId[entry.id] ??= []).add(entry);
      if (entry.filePath case final path?) (_byPath[path] ??= []).add(entry);
    }
  }

  final _byId = <String, List<DocumentRecoveryEntry>>{};
  final _byPath = <String, List<DocumentRecoveryEntry>>{};

  DocumentRecoveryEntry? match(DocumentSessionEntry tab) {
    List<DocumentRecoveryEntry> owned(
      List<DocumentRecoveryEntry>? candidates,
    ) =>
        candidates
            ?.where(
              (entry) =>
                  tab.recoveryOwnerId == null ||
                  entry.ownerId == tab.recoveryOwnerId,
            )
            .take(2)
            .toList() ??
        const [];
    final ids = owned(_byId[tab.id]);
    if (ids.isNotEmpty) return ids.length == 1 ? ids.single : null;
    final paths = owned(_byPath[tab.filePath]);
    return paths.length == 1 ? paths.single : null;
  }
}

DocumentBuffer loadedFileBuffer(
  String path,
  WorkspaceFileLoad load, {
  String? id,
  DocumentViewModePreference mode = DocumentViewModePreference.editor,
}) {
  final format =
      load.format.lfCount == 0 &&
          load.format.crlfCount == 0 &&
          load.format.crCount == 0 &&
          load.text.endsWith('\n')
      ? load.format.copyWith(
          lineEnding: DocumentLineEnding.lf,
          hasFinalNewline: true,
        )
      : load.format;
  return DocumentBuffer.file(
    id: id ?? 'file:$path',
    filePath: path,
    text: load.text,
    snapshot: load.snapshot,
    format: format,
    mode: mode,
  );
}
