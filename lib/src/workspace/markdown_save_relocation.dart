import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../core/path_utils.dart';
import '../document/document_buffer.dart';
import '../markdown/audio_syntax.dart';
import 'markdown_move_service.dart';

/// A per-save plan shared by publication, the live editor and both undo stacks.
/// The worker sees only path and text values. No editor or storage owner crosses
/// the isolate boundary.
final class MarkdownSaveRelocation {
  MarkdownSaveRelocation._(this._sourcePath, this._destination);
  final String _sourcePath;
  final String _destination;
  final _planned = <String, List<MarkdownDestinationEdit>>{};

  static Future<MarkdownSaveRelocation?> prepare({
    required String? sourcePath,
    required String destination,
    required String text,
    DocumentUndoState? history,
  }) async {
    if (sourcePath == null ||
        !isMarkdownPath(sourcePath) ||
        !isMarkdownPath(destination)) {
      return null;
    }
    final sources = {
      text,
      ...?history?.undo.map((entry) => entry.text),
      ...?history?.redo.map((entry) => entry.text),
      if (history?.restoredEntry case final restored?) restored.text,
    }.where(authoredAudioOpening.hasMatch).toList(growable: false);
    if (sources.isEmpty) {
      return MarkdownSaveRelocation._(sourcePath, destination);
    }
    return _prepareAudio(sourcePath, destination, sources);
  }

  static Future<MarkdownSaveRelocation> _prepareAudio(
    String path,
    String destination,
    List<String> sources,
  ) => Isolate.run(() {
    final plan = MarkdownSaveRelocation._(path, destination);
    for (final source in sources) {
      plan._editsFor(source);
    }
    return plan;
  });

  // Ordinary documents need no filesystem resolution. A newer edit may add
  // the first audio reference after the write was already dispatched.
  late final _from = _resolveParent(_sourcePath);
  late final _to = _resolveParent(_destination);

  static String _resolveParent(String path) {
    final directory = p.dirname(p.absolute(path));
    try {
      return Directory(directory).resolveSymbolicLinksSync();
    } on FileSystemException {
      // A Save As can recover a draft whose former directory disappeared.
      return directory;
    }
  }

  List<MarkdownDestinationEdit> _editsFor(String source) =>
      _planned.putIfAbsent(source, () {
        if (!authoredAudioOpening.hasMatch(source)) return const [];
        return audioReferenceRelocationEdits(
          source: source,
          sourcePath: _sourcePath,
          fromDirectory: _from,
          toDirectory: _to,
        );
      });

  String rebaseText(String source) =>
      applyMarkdownDestinationEdits(source, _editsFor(source));

  DocumentEditorState rebaseEditor(DocumentBuffer buffer) {
    TextSelection mapSelection(
      TextSelection selection,
      List<MarkdownDestinationEdit> edits,
    ) {
      if (!selection.isValid || edits.isEmpty) return selection;
      int move(int offset) {
        var delta = 0;
        for (final edit in edits) {
          if (offset < edit.start) break;
          if (offset < edit.end) {
            return edit.start +
                delta +
                math.min(offset - edit.start, edit.after.length);
          }
          delta += edit.after.length - edit.before.length;
        }
        return offset + delta;
      }

      return selection.copyWith(
        baseOffset: move(selection.baseOffset),
        extentOffset: move(selection.extentOffset),
      );
    }

    final relocated = <DocumentHistoryState, DocumentHistoryState>{};
    DocumentHistoryState mapEntry(DocumentHistoryState entry) =>
        relocated.putIfAbsent(entry, () {
          final edits = _editsFor(entry.text);
          if (edits.isEmpty) return entry;
          return DocumentHistoryState(
            text: applyMarkdownDestinationEdits(entry.text, edits),
            selection: mapSelection(entry.selection, edits),
            format: entry.format,
            wysiwygState: entry.wysiwygState,
          );
        });

    final editor = buffer.editorState;
    final history = editor.undoState;
    final selection = mapSelection(editor.selection, _editsFor(buffer.text));
    final undo = history.undo.map(mapEntry).toList();
    final redo = history.redo.map(mapEntry).toList();
    final restored = history.restoredEntry == null
        ? null
        : mapEntry(history.restoredEntry!);
    if (selection == editor.selection &&
        relocated.entries.every((entry) => identical(entry.key, entry.value))) {
      return editor;
    }
    return editor.copyWith(
      selection: selection,
      undoState: DocumentUndoState(
        undo: List.unmodifiable(undo),
        redo: List.unmodifiable(redo),
        restoredEntry: restored,
      ),
    );
  }
}
