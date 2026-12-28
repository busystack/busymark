import 'package:path/path.dart' as p;

import '../document/document_buffer.dart';
import '../document/text_format_metadata.dart';
import '../document/workspace_model.dart';
import '../local_history/local_history_state.dart';
import 'document_authorizations.dart';
import 'markdown_save_relocation.dart';

/// The disk payload, history entry and new editor baseline describe the
/// same captured revision, even when the live editor has moved ahead.
final class DocumentSavePlan {
  DocumentSavePlan(
    this.target,
    this.path,
    this.normalization, {
    this.relocation,
  }) : text = relocation?.rebaseText(target.text) ?? target.text,
       format = target.format.hasMixedLineEndings && normalization != null
           ? target.format.normalized(normalization)
           : target.format;

  final ActiveDocumentSaveTarget target;
  final String path;
  final LineEndingNormalization? normalization;
  final MarkdownSaveRelocation? relocation;
  final String text;
  final TextFormatMetadata format;

  static Future<DocumentSavePlan> forDestination(
    ActiveDocumentSaveTarget target,
    String path,
    LineEndingNormalization? normalization, {
    DocumentUndoState? history,
  }) async {
    final relocation = await MarkdownSaveRelocation.prepare(
      sourcePath: target.path,
      destination: path,
      text: target.text,
      history: history,
    );
    return DocumentSavePlan(
      target,
      path,
      normalization,
      relocation: relocation,
    );
  }

  String get formattedText =>
      target.format.formattedText(text, mixedNormalization: normalization);

  LocalHistoryBufferSnapshot historyEntry({String? displayName}) =>
      LocalHistoryBufferSnapshot(
        bufferId: target.bufferId,
        displayName: displayName ?? p.basename(path),
        text: text,
        format: format,
        revision: target.editRevision,
        path: path,
      );

  LocalHistoryBufferSnapshot sourceEntry(String? untitledName) =>
      LocalHistoryBufferSnapshot(
        bufferId: target.bufferId,
        displayName: target.path == null
            ? untitledName ?? p.basename(path)
            : p.basename(target.path!),
        text: target.text,
        format: target.format,
        revision: target.editRevision,
        path: target.path,
        untitled: target.path == null,
      );

  bool unchanged(DocumentBuffer live) =>
      live.revision == target.editRevision && live.text == target.text;

  /// Only the caller can authorize publication and decide if an intervening
  /// edit that returned to the same text still needs to be checkpointed.
  DocumentBuffer apply(
    DocumentBuffer live,
    WorkspaceFileSnapshot? snapshot, {
    required bool dirty,
  }) {
    if (!identical(live.opening, target.opening)) {
      throw StateError('Save result belongs to a different opening');
    }
    final current = unchanged(live);
    final nextText = current
        ? text
        : relocation?.rebaseText(live.text) ?? live.text;
    return live.copyWith(
      filePath: path,
      untitledName: path == live.filePath ? live.untitledName : null,
      text: nextText,
      editorState: relocation?.rebaseEditor(live) ?? live.editorState,
      lastSavedText: text,
      dirty: dirty,
      diskSnapshot: snapshot,
      lastSavedFormat: format,
      saveActivity: null,
      format: current ? format : live.format,
      diskState: DocumentDiskState.present,
      diskVersionText: null,
      diskVersionSnapshot: null,
      recovered: false,
    );
  }
}
