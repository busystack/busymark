import 'dart:async';

import '../document/document_buffer.dart';
import '../document/workspace_model.dart';
import '../preview/preview_model.dart';
import '../writerside/writerside_input_snapshot.dart';
import 'workspace_service.dart';

/// Order-independent parse inputs. Cursor, selection and viewport changes do
/// not invalidate a parse. Comparing a snapshot with the live tabs is linear.
final class DocumentSources {
  DocumentSources(Iterable<DocumentBuffer> buffers)
    : _inputs = {
        for (final b in buffers) b.id: (b.filePath, b.revision, b.text),
      };

  final Map<String, (String?, int, String)> _inputs;

  bool matches(Iterable<DocumentBuffer> buffers) {
    final seen = <String>{};
    for (final b in buffers) {
      if (_inputs[b.id] != (b.filePath, b.revision, b.text)) return false;
      if (!seen.add(b.id)) return false;
    }
    return seen.length == _inputs.length;
  }
}

List<String> documentPaths(Iterable<DocumentBuffer> buffers) => [
  for (final buffer in buffers) ?buffer.filePath,
];

typedef PreparationContext = ({WorkspaceState state, int navigation, int disk});

final class _PreparedDocumentInputs {
  _PreparedDocumentInputs(
    Iterable<DocumentBuffer> buffers,
    PreparationContext context,
  ) : sources = DocumentSources(buffers),
      disk = context.disk,
      navigation = context.navigation,
      workspaceId = context.state.workspace?.id;

  final DocumentSources sources;
  final int disk;
  final int navigation;
  final String? workspaceId;

  bool sameContext(
    PreparationContext context, {
    bool includeNavigation = true,
  }) =>
      disk == context.disk &&
      (!includeNavigation || navigation == context.navigation) &&
      workspaceId == context.state.workspace?.id;
}

/// Owns the bounded preparation queue and provenance of parsed workspaces.
/// A model only authorizes publication while its source and context match.
final class DocumentPreparation {
  DocumentPreparation(this._service, this._read);
  final WorkspaceService _service;
  final PreparationContext? Function() _read;
  final _preparedInputs = Expando<_PreparedDocumentInputs>();
  static const _capacity = 2;
  int _preparationsRunning = 0;
  _PendingPreparation? _pendingPreparation;

  bool isCurrent(Workspace workspace, Iterable<DocumentBuffer> buffers) {
    final inputs = _preparedInputs[workspace];
    final live = _read();
    return inputs != null &&
        live != null &&
        inputs.sameContext(live) &&
        inputs.sources.matches(buffers);
  }

  /// While files are quarantined, tab navigation may reuse an accepted
  /// display but cannot treat it as freshly validated for the new navigation.
  bool canReuseDisplay(Workspace workspace, Iterable<DocumentBuffer> buffers) {
    final inputs = _preparedInputs[workspace];
    final live = _read();
    return inputs != null &&
        live != null &&
        inputs.sameContext(live, includeNavigation: false) &&
        inputs.sources.matches(buffers) &&
        inputs.sources.matches(live.state.documentBuffers);
  }

  void inheritInputs(Workspace original, Workspace copy) {
    _preparedInputs[copy] = _preparedInputs[original];
  }

  void dispose() {
    final pending = _pendingPreparation;
    _pendingPreparation = null;
    if (pending != null) {
      pending.completion.complete(pending.fallback.copyWith());
    }
  }

  Future<Workspace> prepare(
    Workspace workspace,
    DocumentBuffer target, {
    Iterable<DocumentBuffer>? buffers,
    bool priority = false,
  }) async {
    final context = _read();
    if (context == null) return workspace.copyWith();
    final state = context.state;
    final sourceBuffers = List<DocumentBuffer>.of(
      buffers ?? state.documentBuffers,
    );
    sourceBuffers.removeWhere(
      (b) =>
          b.id == target.id ||
          target.filePath != null && b.filePath == target.filePath,
    );
    sourceBuffers.add(target);
    final inputs = _PreparedDocumentInputs(sourceBuffers, context);
    final baseline = DocumentSources(state.documentBuffers);
    Future<Workspace> load() async {
      // A queued request must still belong to the editor that admitted it.
      // The target can be a tab not yet present in that editor.
      final current = _read();
      if (current == null ||
          !inputs.sameContext(current) ||
          !baseline.matches(current.state.documentBuffers)) {
        return workspace.copyWith();
      }
      try {
        final prepared = await _service.prepareDocument(workspace, target, {
          for (final buffer in sourceBuffers)
            if (buffer.filePath != null) buffer.filePath!: buffer.text,
        });
        if (prepared.writersideProject != null &&
            !await prepared.writersideProject!.observedInputsMatchDisk()) {
          return workspace.copyWith();
        }
        _preparedInputs[prepared] = inputs;
        return prepared;
      } on WritersideInputsChanged {
        return workspace.copyWith();
      }
    }

    final pending = _PendingPreparation(load, workspace);
    if (_preparationsRunning < _capacity || priority) {
      _startPreparation(pending);
    } else {
      _pendingPreparation?.completion.complete(
        _pendingPreparation!.fallback.copyWith(),
      );
      _pendingPreparation = pending;
    }
    return pending.completion.future;
  }

  void _startPreparation(_PendingPreparation pending) {
    _preparationsRunning++;
    unawaited(() async {
      try {
        pending.completion.complete(await pending.run());
      } on Object catch (error, stack) {
        pending.completion.completeError(error, stack);
      } finally {
        _preparationsRunning--;
        if (_pendingPreparation case final next?
            when _preparationsRunning < _capacity) {
          _pendingPreparation = null;
          _startPreparation(next);
        }
      }
    }());
  }

  Future<Workspace> prepareRefresh(
    Workspace refreshedWorkspace,
    List<DocumentBuffer> buffers,
    DocumentBuffer? activeBuffer,
  ) async {
    // Use the live selection: another context can be selected while the disk
    // model is loading. Existing input/revision guards still govern publication.
    final context = _read();
    if (context == null) return refreshedWorkspace.copyWith();
    final live = context.state.workspace;
    if (live != null && live.id == refreshedWorkspace.id) {
      refreshedWorkspace = _service.preserveWritersideContext(
        refreshedWorkspace,
        live,
      );
    }
    final nextWorkspace = refreshedWorkspace.copyWith(
      activeFilePath: activeBuffer?.filePath,
      openFilePaths: documentPaths(buffers),
    );
    if (activeBuffer != null) {
      return prepare(nextWorkspace, activeBuffer, buffers: buffers);
    }
    final inputs = _PreparedDocumentInputs(buffers, context);
    final prepared = await _service.withDocumentSources(nextWorkspace, {
      for (final buffer in buffers)
        if (buffer.filePath != null) buffer.filePath!: buffer.text,
    });
    if (prepared.writersideProject != null &&
        !await prepared.writersideProject!.observedInputsMatchDisk()) {
      return nextWorkspace.copyWith();
    }
    _preparedInputs[prepared] = inputs;
    return prepared;
  }

  bool writersideSourceMismatch(Workspace workspace, DocumentBuffer buffer) {
    final context = resolveWorkspaceDocumentContext(workspace, buffer);
    final topic = context.writersideModule?.topics
        .where((topic) => topic.filePath == context.diskPath)
        .firstOrNull;
    return topic != null && topic.document.source != buffer.text;
  }

  PreviewDocument? safePreview(Workspace workspace, DocumentBuffer buffer) {
    try {
      if (writersideSourceMismatch(workspace, buffer)) return null;
      return _service.buildDocumentPreview(workspace, buffer);
    } on Object {
      return PreviewDocument(
        title: '',
        modeLabel: '',
        compatibility: '',
        blocks: [PreviewBlock(kind: PreviewBlockKind.code, text: buffer.text)],
      );
    }
  }
}

class _PendingPreparation {
  _PendingPreparation(this.run, this.fallback);
  final Future<Workspace> Function() run;
  final Workspace fallback;
  final completion = Completer<Workspace>();
}
