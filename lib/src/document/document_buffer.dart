import 'dart:math' as math;

import 'package:flutter/services.dart';

import '../app/app_settings.dart';
import 'wysiwyg_session_state.dart';
import '../preferences/spelling_language.dart';
import '../nextcloud_notes/domain/notes_models.dart';
import 'text_format_metadata.dart';
import 'workspace_file_snapshot.dart';
import 'workspace_message.dart';
import 'document_origin.dart';

export 'document_origin.dart';

const Object _bufferUnset = Object();

enum DocumentDiskState { present, changed, deleted, conflict }

enum DocumentSavePhase { saving, failed, conflict, missing }

/// A transient observation of one revision at its current destination.
typedef DocumentSaveActivity = ({
  DocumentSavePhase phase,
  int revision,
  String? path,
  TextFormatMetadata format,
  WorkspaceFileSnapshot? snapshot,
  WorkspaceMessage? message,
});

class DocumentHistoryState {
  const DocumentHistoryState({
    required this.text,
    required this.selection,
    this.wysiwygState = const WysiwygEditorSessionState(),
    this.format,
  });

  final String text;
  final TextFormatMetadata? format;
  final TextSelection selection;
  final WysiwygEditorSessionState wysiwygState;
}

class DocumentUndoState {
  const DocumentUndoState({
    this.undo = const [],
    this.redo = const [],
    this.activeGroup,
    this.restoredEntry,
  });

  static const historyLimit = 100;

  final List<DocumentHistoryState> undo;
  final List<DocumentHistoryState> redo;
  final String? activeGroup;
  final DocumentHistoryState? restoredEntry;

  /// Identify an actual Undo/Redo traversal by the retained history objects.
  /// Equal text, a new edit, or a grouped edit does not establish restoration.
  DocumentHistoryState? restoredEntryFrom(DocumentUndoState previous) {
    bool same(List<DocumentHistoryState> a, List<DocumentHistoryState> b) =>
        a.length == b.length &&
        Iterable.generate(a.length).every((i) => identical(a[i], b[i]));
    bool appended(
      List<DocumentHistoryState> before,
      List<DocumentHistoryState> after,
    ) =>
        after.isNotEmpty &&
        same(
          before.skip(math.max(0, before.length + 1 - historyLimit)).toList(),
          after.take(after.length - 1).toList(),
        ) &&
        !before.any((entry) => identical(entry, after.last));
    if (previous.undo.isNotEmpty &&
        identical(restoredEntry, previous.undo.last) &&
        same(previous.undo.take(previous.undo.length - 1).toList(), undo) &&
        appended(previous.redo, redo)) {
      return previous.undo.last;
    }
    if (previous.redo.isNotEmpty &&
        identical(restoredEntry, previous.redo.last) &&
        same(previous.redo.take(previous.redo.length - 1).toList(), redo) &&
        appended(previous.undo, undo)) {
      return previous.redo.last;
    }
    return null;
  }

  DocumentUndoState closeGroup() => activeGroup == null
      ? this
      : DocumentUndoState(undo: undo, redo: redo, restoredEntry: restoredEntry);

  DocumentUndoState push(DocumentHistoryState state, {String? group}) {
    if (group != null && group == activeGroup && undo.isNotEmpty) {
      return DocumentUndoState(undo: undo, redo: const [], activeGroup: group);
    }
    return DocumentUndoState(
      undo: List.unmodifiable(
        [...undo, state].skip(math.max(0, undo.length + 1 - historyLimit)),
      ),
      redo: const [],
      activeGroup: group,
    );
  }

  DocumentUndoState afterUndo(DocumentHistoryState current) =>
      DocumentUndoState(
        restoredEntry: undo.last,
        undo: List.unmodifiable(undo.take(undo.length - 1)),
        redo: List.unmodifiable(
          [...redo, current].skip(math.max(0, redo.length + 1 - historyLimit)),
        ),
        activeGroup: null,
      );

  DocumentUndoState afterRedo(DocumentHistoryState current) =>
      DocumentUndoState(
        restoredEntry: redo.last,
        undo: List.unmodifiable(
          [...undo, current].skip(math.max(0, undo.length + 1 - historyLimit)),
        ),
        redo: List.unmodifiable(redo.take(redo.length - 1)),
        activeGroup: null,
      );
}

class DocumentEditorState {
  const DocumentEditorState({
    this.mode = DocumentViewModePreference.editor,
    this.selection = const TextSelection.collapsed(offset: 0),
    this.scrollOffset = 0,
    this.foldedRegionKeys = const {},
    this.searchReplacement = '',
    this.undoState = const DocumentUndoState(),
    this.wysiwygState = const WysiwygEditorSessionState(),
    this.spellingLanguage = const SpellingLanguageOverride.inherit(),
  });

  final DocumentViewModePreference mode;
  final TextSelection selection;
  final double scrollOffset;
  final Set<String> foldedRegionKeys;
  final String searchReplacement;
  final DocumentUndoState undoState;
  final WysiwygEditorSessionState wysiwygState;
  final SpellingLanguageOverride spellingLanguage;

  DocumentEditorState copyWith({
    DocumentViewModePreference? mode,
    TextSelection? selection,
    double? scrollOffset,
    Set<String>? foldedRegionKeys,
    String? searchReplacement,
    DocumentUndoState? undoState,
    WysiwygEditorSessionState? wysiwygState,
    SpellingLanguageOverride? spellingLanguage,
  }) {
    return DocumentEditorState(
      mode: mode ?? this.mode,
      selection: selection ?? this.selection,
      scrollOffset: scrollOffset ?? this.scrollOffset,
      foldedRegionKeys: Set.unmodifiable(
        foldedRegionKeys ?? this.foldedRegionKeys,
      ),
      searchReplacement: searchReplacement ?? this.searchReplacement,
      undoState: undoState ?? this.undoState,
      wysiwygState: wysiwygState ?? this.wysiwygState,
      spellingLanguage: spellingLanguage ?? this.spellingLanguage,
    );
  }

  Map<String, Object?> toJson() => {
    'mode': mode.name,
    'selectionBase': selection.baseOffset,
    'selectionExtent': selection.extentOffset,
    'scrollOffset': scrollOffset,
    'foldedRegionKeys': foldedRegionKeys.toList(),
    'wysiwygState': wysiwygState.toJson(),
    'spellingLanguage': spellingLanguage.toJson(),
  };

  factory DocumentEditorState.fromJson(Map<String, Object?> json) {
    return DocumentEditorState(
      mode: DocumentViewModePreference.values.firstWhere(
        (value) => value.name == json['mode'],
        orElse: () => DocumentViewModePreference.editor,
      ),
      selection: TextSelection(
        baseOffset: (json['selectionBase'] as num?)?.toInt() ?? 0,
        extentOffset: (json['selectionExtent'] as num?)?.toInt() ?? 0,
      ),
      scrollOffset: (json['scrollOffset'] as num?)?.toDouble() ?? 0,
      foldedRegionKeys:
          (json['foldedRegionKeys'] as List?)
              ?.map((value) => value.toString())
              .toSet() ??
          const {},
      searchReplacement: json['searchReplacement']?.toString() ?? '',
      wysiwygState: WysiwygEditorSessionState.fromJson(
        (json['wysiwygState'] as Map?)?.cast<String, Object?>() ?? const {},
      ),
      spellingLanguage: SpellingLanguageOverride.fromJson(
        json['spellingLanguage'],
      ),
    );
  }
}

class DocumentBuffer {
  DocumentBuffer({
    Object? opening,
    required this.id,
    required this.text,
    required this.lastSavedText,
    required this.dirty,
    this.filePath,
    this.untitledName,
    this.diskSnapshot,
    TextFormatMetadata? lastSavedFormat,
    this.saveActivity,
    this.format = TextFormatMetadata.utf8Lf,
    this.editorState = const DocumentEditorState(),
    this.revision = 0,
    this.diskState = DocumentDiskState.present,
    this.diskVersionText,
    this.diskVersionSnapshot,
    this.recovered = false,
    this.remoteNote,
    this.remoteTitle,
    this.remoteEditBase,
    this.readonly = false,
  }) : opening = opening ?? Object(),
       lastSavedFormat =
           lastSavedFormat ?? (diskSnapshot == null ? null : format),
       assert(remoteNote == null || filePath == null);

  factory DocumentBuffer.file({
    required String id,
    required String filePath,
    required String text,
    required WorkspaceFileSnapshot snapshot,
    required TextFormatMetadata format,
    DocumentViewModePreference mode = DocumentViewModePreference.editor,
  }) {
    return DocumentBuffer(
      id: id,
      filePath: filePath,
      text: text,
      lastSavedText: text,
      dirty: false,
      diskSnapshot: snapshot,
      format: format,
      editorState: DocumentEditorState(mode: mode),
    );
  }

  factory DocumentBuffer.untitled({
    required String id,
    required String name,
    String text = '',
    DocumentViewModePreference mode = DocumentViewModePreference.editor,
  }) {
    return DocumentBuffer(
      id: id,
      untitledName: name,
      text: text,
      lastSavedText: '',
      dirty: true,
      editorState: DocumentEditorState(mode: mode),
    );
  }

  factory DocumentBuffer.nextcloud({
    required NextcloudNoteReference reference,
    required String title,
    required String content,
    int revision = 0,
    NotesEditorBase? editBase,
    bool readonly = false,
    DocumentEditorState editorState = const DocumentEditorState(),
  }) => DocumentBuffer(
    id: reference.identity,
    remoteNote: reference,
    remoteTitle: title,
    remoteEditBase: editBase,
    text: content,
    lastSavedText: content,
    dirty: false,
    revision: revision,
    readonly: readonly,
    editorState: editorState,
  );

  final Object opening;
  final String id;
  final String? filePath;
  final String? untitledName;
  final String text;
  final String lastSavedText;
  final bool dirty;
  final WorkspaceFileSnapshot? diskSnapshot;
  final TextFormatMetadata? lastSavedFormat;
  final DocumentSaveActivity? saveActivity;
  final TextFormatMetadata format;
  final DocumentEditorState editorState;
  final int revision;
  final DocumentDiskState diskState;
  final String? diskVersionText;
  final WorkspaceFileSnapshot? diskVersionSnapshot;
  final bool recovered;
  final NextcloudNoteReference? remoteNote;
  final String? remoteTitle;
  final NotesEditorBase? remoteEditBase;
  final bool readonly;

  DocumentOrigin get origin => remoteNote != null
      ? DocumentOrigin.nextcloudNote
      : filePath != null
      ? DocumentOrigin.localFile
      : DocumentOrigin.untitled;
  bool get isRemote => origin == DocumentOrigin.nextcloudNote;

  bool get isUntitled => origin == DocumentOrigin.untitled;
  bool get isDirty =>
      dirty ||
      (lastSavedFormat != null && !format.sameEncoding(lastSavedFormat!));

  bool get canAutoSave =>
      isDirty &&
      !isUntitled &&
      diskState == DocumentDiskState.present &&
      !format.hasMixedLineEndings;

  DocumentSaveActivity? get currentSaveActivity {
    final activity = saveActivity;
    if (activity == null ||
        revision != activity.revision ||
        filePath != activity.path ||
        !format.sameEncoding(activity.format) ||
        diskSnapshot != activity.snapshot) {
      return null;
    }
    return activity;
  }

  bool get hasConflict => diskState == DocumentDiskState.conflict;
  bool get deletedOnDisk => diskState == DocumentDiskState.deleted;
  String get identity => remoteNote?.identity ?? filePath ?? id;
  String get displayName =>
      remoteTitle ?? untitledName ?? filePath?.split('/').last ?? id;

  DocumentBuffer edited(
    String nextText, {
    String? undoGroup,
    TextSelection? previousSelection,
    TextSelection? nextSelection,
    WysiwygEditorSessionState? previousWysiwygState,
    WysiwygEditorSessionState? nextWysiwygState,
  }) {
    if (nextText == text || (isRemote && readonly)) {
      return this;
    }
    final historicalSelection = _selectionForText(
      previousSelection ?? editorState.selection,
      text,
    );
    final updatedSelection = _selectionForText(
      nextSelection ?? editorState.selection,
      nextText,
    );
    return copyWith(
      text: nextText,
      dirty: nextText != lastSavedText || isUntitled,
      format: format.copyWith(hasFinalNewline: nextText.endsWith('\n')),
      revision: revision + 1,
      editorState: editorState.copyWith(
        selection: updatedSelection,
        wysiwygState: nextWysiwygState ?? editorState.wysiwygState,
        undoState: editorState.undoState.push(
          DocumentHistoryState(
            text: text,
            format: format,
            selection: historicalSelection,
            wysiwygState: previousWysiwygState ?? editorState.wysiwygState,
          ),
          group: undoGroup,
        ),
      ),
    );
  }

  DocumentHistoryState get historyState => DocumentHistoryState(
    text: text,
    format: format,
    selection: _selectionForText(editorState.selection, text),
    wysiwygState: editorState.wysiwygState,
  );

  /// Restore the entry and its selection as one revision, keeping the saved
  /// baseline and moving the current entry onto the opposite stack.
  DocumentBuffer? traverseHistory({required bool redo}) {
    final history = editorState.undoState;
    if ((redo ? history.redo : history.undo).isEmpty) return null;
    final updated = redo
        ? history.afterRedo(historyState)
        : history.afterUndo(historyState);
    final target = updated.restoredEntry!;
    return copyWith(
      text: target.text,
      dirty: target.text != lastSavedText || isUntitled,
      format: (target.format ?? format).copyWith(
        hasFinalNewline: target.text.endsWith('\n'),
      ),
      revision: revision + 1,
      editorState: editorState.copyWith(
        selection: target.selection,
        wysiwygState: target.wysiwygState,
        undoState: updated,
      ),
    );
  }

  /// An authoritative content replacement is a discrete, undoable transaction.
  /// Metadata-only refreshes leave the history and its redo branch intact.
  /// Remote readonly content may still be replaced by its authority.
  DocumentBuffer replaced(String source) {
    if (source == text) return this;
    return copyWith(
      text: source,
      dirty: source != lastSavedText || isUntitled,
      format: format.copyWith(hasFinalNewline: source.endsWith('\n')),
      revision: revision + 1,
      editorState: editorState.copyWith(
        selection: _selectionForText(editorState.selection, source),
        undoState: editorState.undoState.push(historyState),
      ),
    );
  }

  DocumentBuffer copyWith({
    Object? filePath = _bufferUnset,
    Object? untitledName = _bufferUnset,
    String? text,
    String? lastSavedText,
    bool? dirty,
    Object? diskSnapshot = _bufferUnset,
    TextFormatMetadata? lastSavedFormat,
    Object? saveActivity = _bufferUnset,
    TextFormatMetadata? format,
    DocumentEditorState? editorState,
    int? revision,
    DocumentDiskState? diskState,
    Object? diskVersionText = _bufferUnset,
    Object? diskVersionSnapshot = _bufferUnset,
    bool? recovered,
    Object? remoteNote = _bufferUnset,
    Object? remoteTitle = _bufferUnset,
    NotesEditorBase? remoteEditBase,
    bool? readonly,
  }) {
    final publishesBaseline =
        (lastSavedText != null && dirty == false) ||
        !identical(diskSnapshot, _bufferUnset);
    return DocumentBuffer(
      opening: opening,
      id: id,
      filePath: identical(filePath, _bufferUnset)
          ? this.filePath
          : filePath as String?,
      untitledName: identical(untitledName, _bufferUnset)
          ? this.untitledName
          : untitledName as String?,
      text: text ?? this.text,
      lastSavedText: lastSavedText ?? this.lastSavedText,
      dirty: dirty ?? this.dirty,
      diskSnapshot: identical(diskSnapshot, _bufferUnset)
          ? this.diskSnapshot
          : diskSnapshot as WorkspaceFileSnapshot?,
      lastSavedFormat:
          lastSavedFormat ??
          (publishesBaseline ? format ?? this.format : this.lastSavedFormat),
      saveActivity: identical(saveActivity, _bufferUnset)
          ? this.saveActivity
          : saveActivity as DocumentSaveActivity?,
      format: format ?? this.format,
      editorState: editorState ?? this.editorState,
      revision: revision ?? this.revision,
      diskState: diskState ?? this.diskState,
      diskVersionText: identical(diskVersionText, _bufferUnset)
          ? this.diskVersionText
          : diskVersionText as String?,
      diskVersionSnapshot: identical(diskVersionSnapshot, _bufferUnset)
          ? this.diskVersionSnapshot
          : diskVersionSnapshot as WorkspaceFileSnapshot?,
      recovered: recovered ?? this.recovered,
      remoteNote: identical(remoteNote, _bufferUnset)
          ? this.remoteNote
          : remoteNote as NextcloudNoteReference?,
      remoteTitle: identical(remoteTitle, _bufferUnset)
          ? this.remoteTitle
          : remoteTitle as String?,
      remoteEditBase: remoteEditBase ?? this.remoteEditBase,
      readonly: readonly ?? this.readonly,
    );
  }
}

TextSelection _selectionForText(TextSelection selection, String text) {
  if (!selection.isValid) {
    return TextSelection.collapsed(offset: text.length);
  }
  return selection.copyWith(
    baseOffset: selection.baseOffset.clamp(0, text.length).toInt(),
    extentOffset: selection.extentOffset.clamp(0, text.length).toInt(),
  );
}
