import '../document/document_buffer.dart';
import '../document/text_format_metadata.dart';
import '../document/workspace_model.dart';

/// Identifies the exact editor revision that an asynchronous save-related
/// operation was started for.
///
/// The constructor is private so callers can only obtain a target from the
/// controller that owns the revision counters. Passing the same target through
/// disk checks and confirmation UI prevents a later active tab from inheriting
/// an earlier tab's save or discard approval.
class ActiveDocumentSaveTarget {
  const ActiveDocumentSaveTarget._({
    required this.workspaceId,
    required this.workspaceGeneration,
    required this.bufferId,
    required this.opening,
    required this.path,
    required this.documentRevision,
    required this.editRevision,
    required this.snapshot,
    required this.text,
    required this.workspaceKind,
    required this.format,
  });

  final String workspaceId;
  final int workspaceGeneration;
  final String bufferId;
  final Object opening;
  final String? path;
  final int documentRevision;
  final int editRevision;
  final WorkspaceFileSnapshot? snapshot;
  final String text;
  final WorkspaceKind workspaceKind;
  final TextFormatMetadata format;

  bool get needsSaveLocation =>
      path == null && workspaceKind != WorkspaceKind.nextcloudNotes;
}

class WindowCloseAuthorization {
  WindowCloseAuthorization._(
    this._workspaceId,
    this._workspaceGeneration,
    Iterable<DocumentBuffer> buffers,
  ) : _buffers = List.unmodifiable(buffers);

  List<DocumentBuffer> get buffers => _buffers;
  final String? _workspaceId;
  final int _workspaceGeneration;
  final List<DocumentBuffer> _buffers;
}

bool sameCleanClosingSource(DocumentBuffer before, DocumentBuffer live) =>
    !before.isDirty && !live.isDirty && sameClosingSource(before, live);

bool sameClosingSource(DocumentBuffer before, DocumentBuffer live) =>
    before.isDirty == live.isDirty &&
    identical(before.opening, live.opening) &&
    before.id == live.id &&
    before.revision == live.revision &&
    before.text == live.text &&
    before.lastSavedText == live.lastSavedText &&
    before.filePath == live.filePath &&
    before.untitledName == live.untitledName &&
    identical(before.diskSnapshot, live.diskSnapshot) &&
    identical(before.diskVersionSnapshot, live.diskVersionSnapshot) &&
    before.diskState == live.diskState &&
    before.diskVersionText == live.diskVersionText &&
    identical(before.format, live.format) &&
    before.remoteNote == live.remoteNote &&
    before.remoteTitle == live.remoteTitle &&
    // Notes notifications can rebuild the wrapper around the same captured
    // server state. Only a change to the provenance invalidates the close.
    identical(before.remoteEditBase?.state, live.remoteEditBase?.state) &&
    before.remoteEditBase?.generation == live.remoteEditBase?.generation &&
    before.readonly == live.readonly &&
    before.recovered == live.recovered;

typedef DocumentLifetime = ({
  WorkspaceState state,
  int generation,
  int revision,
});

/// Issues consent for a specific opening. A local save or a proven remote
/// acknowledgement may advance one buffer without renewing the other tabs.
final class DocumentAuthorizations {
  DocumentAuthorizations(this._read);
  final DocumentLifetime? Function() _read;
  final _remoteCloseSaves = Expando<(DocumentBuffer, DocumentBuffer)>();

  void recordRemoteSave(
    DocumentBuffer target,
    DocumentBuffer persisted, {
    required bool unchanged,
  }) {
    _remoteCloseSaves[persisted.opening] = unchanged && !persisted.isDirty
        ? (target, persisted)
        : null;
  }

  WindowCloseAuthorization captureWindowCloseAuthorization() {
    final live = _read()!;
    return WindowCloseAuthorization._(
      live.state.workspace?.id,
      live.generation,
      live.state.documentBuffers,
    );
  }

  bool allCurrent(WindowCloseAuthorization reviewed) {
    final current = _read();
    if (current == null) return false;
    final workspace = current.state.workspace;
    final buffers = current.state.documentBuffers;
    return workspace?.id == reviewed._workspaceId &&
        current.generation == reviewed._workspaceGeneration &&
        buffers.length == reviewed._buffers.length &&
        reviewed._buffers.indexed.every(
          (entry) => _sameWindowClosingSource(entry.$2, buffers[entry.$1]),
        );
  }

  bool documentCurrent(WindowCloseAuthorization reviewed, String bufferId) {
    final current = _read();
    if (current == null) return false;
    final workspace = current.state.workspace;
    final before = reviewed._buffers.where((b) => b.id == bufferId).firstOrNull;
    final live = current.state.documentBuffers
        .where((b) => b.id == bufferId)
        .firstOrNull;
    return workspace?.id == reviewed._workspaceId &&
        current.generation == reviewed._workspaceGeneration &&
        before != null &&
        live != null &&
        _sameWindowClosingSource(before, live);
  }

  WindowCloseAuthorization? afterSave(
    WindowCloseAuthorization reviewed,
    ActiveDocumentSaveTarget saved,
  ) {
    final current = _read();
    if (current == null ||
        saved.workspaceId != reviewed._workspaceId ||
        saved.workspaceGeneration != reviewed._workspaceGeneration ||
        current.generation != reviewed._workspaceGeneration) {
      return null;
    }
    final workspace = current.state.workspace;
    if (workspace == null) return null;
    if (workspace.id != reviewed._workspaceId &&
        (saved.workspaceKind != WorkspaceKind.untitledMarkdown ||
            !saved.needsSaveLocation ||
            workspace.kind != WorkspaceKind.singleMarkdown)) {
      return null;
    }
    final before = reviewed._buffers
        .where((buffer) => buffer.id == saved.bufferId)
        .firstOrNull;
    final live = current.state.documentBuffers
        .where((buffer) => buffer.id == saved.bufferId)
        .firstOrNull;
    if (before == null ||
        live == null ||
        !identical(before.opening, saved.opening) ||
        !identical(live.opening, saved.opening) ||
        live.isDirty) {
      return null;
    }
    if (live.isRemote) {
      if (!_sameWindowClosingSource(before, live)) return null;
    } else if (live.filePath == null ||
        (saved.path != null && live.filePath != saved.path) ||
        !workspace.openFilePaths.contains(live.filePath) ||
        live.diskSnapshot == null ||
        live.revision != saved.editRevision ||
        live.text != saved.text ||
        live.lastSavedText != saved.text) {
      return null;
    }
    // Advance consent only for the opening explicitly saved by this close.
    return WindowCloseAuthorization._(
      workspace.id,
      reviewed._workspaceGeneration,
      reviewed._buffers.map((buffer) => buffer == before ? live : buffer),
    );
  }

  bool _sameWindowClosingSource(DocumentBuffer before, DocumentBuffer live) {
    if (before.isRemote && live.isRemote) {
      if (before.isDirty && !live.isDirty) {
        final save = _remoteCloseSaves[live.opening];
        return save != null &&
            sameClosingSource(before, save.$1) &&
            sameClosingSource(save.$2, live) &&
            sameClosingSource(
              before.copyWith(
                dirty: false,
                lastSavedText: before.text,
                revision: live.revision,
              ),
              live,
            );
      }
      return sameClosingSource(before, live);
    }
    if (before.isDirty || live.isDirty) return sameClosingSource(before, live);
    // Disk refresh can rebuild a saved buffer's snapshot and format while
    // keeping the same opening, destination and editor revision.
    return identical(before.opening, live.opening) &&
        before.id == live.id &&
        before.filePath == live.filePath &&
        before.remoteNote == live.remoteNote &&
        before.revision == live.revision &&
        before.text == live.text;
  }

  ActiveDocumentSaveTarget captureSave(
    Workspace workspace,
    DocumentBuffer buffer,
  ) {
    final current = _read()!;
    return ActiveDocumentSaveTarget._(
      workspaceId: workspace.id,
      workspaceGeneration: current.generation,
      bufferId: buffer.id,
      opening: buffer.opening,
      path: buffer.filePath,
      documentRevision: current.revision,
      editRevision: buffer.revision,
      snapshot: buffer.diskSnapshot,
      text: buffer.text,
      workspaceKind: workspace.kind,
      format: buffer.format,
    );
  }

  DocumentBuffer? boundBuffer(ActiveDocumentSaveTarget target) {
    final current = _read();
    if (current == null) return null;
    final workspace = current.state.workspace;
    if (workspace?.id != target.workspaceId ||
        current.generation != target.workspaceGeneration ||
        workspace?.kind != target.workspaceKind) {
      return null;
    }
    return current.state.documentBuffers
        .where(
          (buffer) =>
              buffer.id == target.bufferId &&
              identical(buffer.opening, target.opening) &&
              buffer.filePath == target.path,
        )
        .firstOrNull;
  }

  bool saveCurrent(ActiveDocumentSaveTarget target) {
    final buffer = boundBuffer(target);
    return buffer != null &&
        buffer.revision == target.editRevision &&
        buffer.text == target.text &&
        buffer.format.sameEncoding(target.format) &&
        sameFileSnapshot(buffer.diskSnapshot, target.snapshot);
  }

  ActiveDocumentSaveTarget? refreshSave(ActiveDocumentSaveTarget target) {
    final buffer = boundBuffer(target);
    if (buffer == null ||
        buffer.revision != target.editRevision ||
        buffer.text != target.text ||
        !buffer.format.sameEncoding(target.format)) {
      return null;
    }
    return ActiveDocumentSaveTarget._(
      workspaceId: target.workspaceId,
      workspaceGeneration: target.workspaceGeneration,
      bufferId: target.bufferId,
      opening: target.opening,
      path: target.path,
      documentRevision: target.documentRevision,
      editRevision: target.editRevision,
      snapshot: buffer.diskSnapshot,
      text: target.text,
      workspaceKind: target.workspaceKind,
      format: buffer.format,
    );
  }
}
