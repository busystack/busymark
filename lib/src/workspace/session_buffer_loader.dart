import 'package:path/path.dart' as p;

import '../app/app_settings.dart';
import '../navigation/document_view_availability.dart';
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
    final recoveries = _RecoveryIndex(recoverEntries).assign(sessionEntries);
    final sessionPaths = {
      for (final tab in sessionEntries)
        if (tab.filePath case final path?) p.normalize(path),
    };
    Future<DocumentBuffer?> loadSessionEntry(DocumentSessionEntry entry) {
      final recovered = recoveries[entry];
      // A recovery may predate a move and refer to a path now owned by
      // another tab. Keep the draft detached so saving cannot clobber it.
      final path = recovered?.filePath;
      return _restoreSessionBuffer(
        entry,
        recovered,
        detachFromPath:
            path != null &&
            (entry.filePath == null || !p.equals(path, entry.filePath!)) &&
            !sessionPaths.add(p.normalize(path)),
      );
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
      buffers.addAll(
        loaded.whereType<DocumentBuffer>().map(
          (buffer) => withAvailableDocumentView(workspace, buffer),
        ),
      );
    }
    final consumedRecoveries = recoveries.values.toSet();
    final ids = {for (final buffer in buffers) buffer.id};
    final paths = {
      for (final buffer in buffers)
        if (buffer.filePath case final path?) p.normalize(path),
    };
    for (final recovered in recoverEntries) {
      if (!isCurrent()) return null;

      if (consumedRecoveries.contains(recovered)) {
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
        buffers.add(withAvailableDocumentView(workspace, buffer));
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
    DocumentRecoveryEntry? recovery, {
    required bool detachFromPath,
  }) async {
    if (recovery != null) {
      return _restoreRecoveryBuffer(
        recovery,
        editorState: session.editorState,
        detachFromPath: detachFromPath,
      );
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

  /// Reserve exact identities before considering any path fallback. Reads
  /// run in batches, so a per-read check would make ownership depend on order.
  Map<DocumentSessionEntry, DocumentRecoveryEntry> assign(
    List<DocumentSessionEntry> tabs,
  ) {
    final assigned = <DocumentSessionEntry, DocumentRecoveryEntry>{};
    final taken = <DocumentRecoveryEntry>{};
    final fallback = <DocumentSessionEntry>[];
    final sessionIds = {for (final tab in tabs) tab.id};
    bool tryMatch(
      DocumentSessionEntry tab,
      List<DocumentRecoveryEntry>? entries,
    ) {
      if (entries == null) return false;
      final matches = entries
          .where(
            (entry) =>
                tab.recoveryOwnerId == null ||
                entry.ownerId == tab.recoveryOwnerId,
          )
          .take(2)
          .toList();
      if (matches.length == 1) {
        final candidate = matches.single;
        // A path fallback cannot borrow the ID of a different session tab,
        // even if that tab belongs to another recovery owner.
        if ((candidate.id == tab.id || !sessionIds.contains(candidate.id)) &&
            taken.add(candidate)) {
          assigned[tab] = candidate;
        }
      }
      return matches.isNotEmpty;
    }

    for (final tab in tabs) {
      if (!tryMatch(tab, _byId[tab.id])) fallback.add(tab);
    }
    for (final tab in fallback) {
      tryMatch(tab, _byPath[tab.filePath]);
    }
    return assigned;
  }
}

/// A move or Save As preserves the old tab's identity for history and undo.
/// Reserve a fresh ID if another opening still owns the usual path-based ID.
String _reserveFileBufferId(String path, Set<String>? reserved) {
  final preferred = 'file:$path';
  if (reserved == null) return preferred;
  var candidate = preferred;
  var serial = 1;
  while (!reserved.add(candidate)) {
    candidate = 'opening:${serial++}:$path';
  }
  return candidate;
}

DocumentBuffer loadedFileBuffer(
  String path,
  WorkspaceFileLoad load, {
  String? id,
  Set<String>? reservedIds,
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
    id: id ?? _reserveFileBufferId(path, reservedIds),
    filePath: path,
    text: load.text,
    snapshot: load.snapshot,
    format: format,
    mode: mode,
  );
}
