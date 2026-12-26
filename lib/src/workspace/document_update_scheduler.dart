import 'dart:async';

import '../document/workspace_model.dart';

enum DocumentUpdate {
  outline(validate: false, preview: false),
  previewOnly(validate: false, preview: true),
  diagnostics(validate: true, preview: false),
  diagnosticsAndPreview(validate: true, preview: true);

  const DocumentUpdate({required this.validate, required this.preview});
  final bool validate;
  final bool preview;
}

/// Coalesces automatic updates while keeping explicit validation responsive.
/// A manual pass consumes earlier requests. Edits arriving after it starts
/// belong to the next automatic pass, even if that validation fails.
final class DocumentUpdateScheduler {
  DocumentUpdateScheduler({
    required this.validateOnEdit,
    required this.refresh,
  });

  final bool Function() validateOnEdit;
  final Future<void> Function(DocumentUpdate) refresh;
  ({bool preview, bool outline})? _pending;
  bool _running = false;
  bool _manual = false;
  bool _disposed = false;
  (String, Object, int)? _preview;

  (String, Object, int)? _previewFor(WorkspaceState state) {
    final workspace = state.workspace;
    final buffer = state.activeBuffer;
    if (workspace == null || buffer == null || state.preview == null) {
      return null;
    }
    return (workspace.id, buffer.opening, buffer.revision);
  }

  bool previewIsStale(WorkspaceState state) =>
      _preview == null || _preview != _previewFor(state);

  void recordPreview(WorkspaceState state) => _preview = _previewFor(state);
  void invalidatePreview() => _preview = null;

  void request({required bool rebuildPreview, bool refreshOutline = false}) {
    if (_disposed ||
        (!rebuildPreview && !refreshOutline && !validateOnEdit())) {
      return;
    }
    _pending = (
      preview: rebuildPreview || _pending?.preview == true,
      outline: refreshOutline || _pending?.outline == true,
    );
    unawaited(_drain());
  }

  Future<void> _drain() async {
    if (_running || _manual || _disposed) return;
    _running = true;
    try {
      while (_pending != null && !_manual && !_disposed) {
        final request = _pending!;
        _pending = null;
        if (validateOnEdit()) {
          await refresh(
            request.preview
                ? DocumentUpdate.diagnosticsAndPreview
                : DocumentUpdate.diagnostics,
          );
        } else if (request.preview) {
          await refresh(DocumentUpdate.previewOnly);
        } else if (request.outline) {
          await refresh(DocumentUpdate.outline);
        }
      }
    } finally {
      _running = false;
      if (_pending != null && !_manual) unawaited(_drain());
    }
  }

  Future<T> validateNow<T>(Future<T> Function() run, {required T busy}) async {
    if (_manual || _disposed) return busy;
    _manual = true;
    cancelPending();
    try {
      return await run();
    } finally {
      _manual = false;
      if (_pending != null) unawaited(_drain());
    }
  }

  void cancelPending() => _pending = null;

  void dispose() {
    _disposed = true;
    cancelPending();
    invalidatePreview();
  }
}
