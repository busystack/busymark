import '../document_edit_history.dart';
import '../../app/command_shortcuts.dart';
import '../../app/busymark_search_field.dart';
import '../link_destination.dart';
import '../editor_focus_restoration.dart';
import '../wysiwyg/writerside_editing_adapter.dart';
import '../../assets/document_media_context.dart';
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show setEquals, visibleForTesting;
import 'package:material_ui/material_ui.dart';

import '../../app/busymark_deferred_editor_focus.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:yaru/yaru.dart';

import '../../ai/ai_models.dart';
import '../../app/busymark_design.dart';
import '../../app/busymark_glyphs.dart';
import '../../app/busymark_shortcuts.dart';
import '../../app/busymark_toast.dart';
import '../../app/command_registry.dart';
import '../../app/localization.dart';
import '../../assets/asset_ingestion_service.dart';
import '../../assets/audio_asset_format.dart';
import '../../markdown/audio_media.dart';
import '../../markdown/busymark_document.dart';
import '../../markdown/markdown_parser.dart';
import '../wysiwyg/wysiwyg_document_controller.dart'
    show BusyWysiwygStyledBlock;
import '../audio_authoring.dart';
import '../audio_dialogs.dart';
import '../document_audio_view.dart';
import '../../assets/asset_input_service.dart';
import '../../clipboard/clipboard_insertion.dart';
import '../../clipboard/clipboard_models.dart';
import '../../core/diagnostic.dart';
import '../../markdown/markdown_model.dart';
import '../../platform/rich_clipboard_service.dart';
import '../../search/search_replace_service.dart';
import '../../spellcheck/spelling_coordinator.dart';
import '../../spellcheck/spelling_projection.dart';
import '../../spellcheck/spelling_replacement.dart';
import '../document_text_geometry.dart';
import '../clipboard_paste_resolver.dart';
import '../clipboard_local_image_path.dart';
import '../editor_text_context_menu.dart';
import '../wysiwyg/wysiwyg_clipboard_fragment.dart';
import '../source_folding.dart';
import 'source_commands.dart';
import 'source_controller.dart';
import 'source_autocomplete.dart';
import 'source_diagnostics.dart';
import 'source_document.dart';
import 'source_gutter.dart';
import 'source_intrinsic_width.dart';
import 'source_paste_engine.dart';
import 'source_search.dart';

export 'source_paste_engine.dart'
    show SourceDocumentFormat, debugBusyMarkSourceInlineMappingParseCount;

typedef BusyMarkSourceChanged =
    void Function(String fullText, String? sourceFilePath);

typedef BusyMarkSourceTransactionalChanged =
    void Function(
      String fullText,
      String? sourceFilePath,
      TextSelection previousSelection,
      TextSelection selection,
      String? undoGroup,
    );

typedef BusyMarkSourceSessionChanged =
    void Function(
      TextSelection selection,
      double scrollOffset,
      Set<String> foldedRegionKeys,
    );

enum SourceSymbolAction { declaration, usages, rename }

class BusyMarkSourceEditor extends StatefulWidget {
  const BusyMarkSourceEditor({
    super.key,
    required this.text,
    required this.language,
    required this.filePath,
    this.documentId,
    this.creationFocus,
    required this.diagnostics,
    required this.editorFontSize,
    required this.wordWrap,
    required this.searchActive,
    this.searchControlsVisible = true,
    required this.searchOptions,
    this.searchSnapshot,
    this.onNavigateSearch,
    this.onCancelSearchNavigation,
    this.searchReplacement = '',
    this.onSearchReplacementChanged,
    required this.onChanged,
    this.onTransactionalChanged,
    this.onUndo,
    this.onRedo,
    this.readEditBase,
    this.readSelection,
    this.undoClock,
    this.onOpenSearch,
    required this.onCloseSearch,
    this.onVisibleLineChanged,
    this.onAiEdit,
    this.editRevision = 0,
    this.initialSelection,
    this.initialScrollOffset = 0,
    this.initialFoldedRegionKeys = const {},
    this.onSessionChanged,
    this.autocompleteContext = const SourceAutocompleteContext(),
    this.onSymbolAction,
    this.clipboardService,
    this.clipboardInsertionRegistry,
    this.onClipboardCaptured,
    this.workspaceRoot,
    this.writersideRoot,
    this.imagesDir = 'images',
    this.assetWorkspaceKind,
    this.assetIngestionService = const AssetIngestionService(),
    this.assetInputService,
    this.documentFormat,
    this.markdownMode,
    this.onAssetSaveRequired,
    this.onInsertUnsavedAudioFile,
    this.saveAudioPasteDocument,
    this.prepareReadAloud,
    this.onChooseLink,
    this.spellingAnnotations = const [],
    this.onCheckSpelling,
    this.readSpellingMenuItems,
  });

  final String text;
  final SourceSyntaxLanguage language;
  final String? filePath;
  final String? documentId;
  final BusyMarkDeferredEditorFocus? creationFocus;
  final Iterable<Diagnostic> diagnostics;
  final double editorFontSize;
  final bool wordWrap;
  final bool searchActive;
  final bool searchControlsVisible;
  final SourceSearchOptions searchOptions;
  final SourceSearchSnapshot? searchSnapshot;
  final int? Function(SourceSearchNavigationRequest)? onNavigateSearch;
  final ValueChanged<int>? onCancelSearchNavigation;
  final String searchReplacement;
  final ValueChanged<String>? onSearchReplacementChanged;
  final BusyMarkSourceChanged onChanged;
  final BusyMarkSourceTransactionalChanged? onTransactionalChanged;
  final TextEditingValue? Function()? onUndo;
  final TextEditingValue? Function()? onRedo;
  final DocumentEditBaseReader? readEditBase;
  final TextSelection? Function()? readSelection;
  final DocumentUndoClock? undoClock;
  final VoidCallback? onOpenSearch;
  final VoidCallback onCloseSearch;
  final ValueChanged<int?>? onVisibleLineChanged;
  final BusyMarkAiEditCallback? onAiEdit;
  final BusyMarkReadAloudSelection? prepareReadAloud;
  final Future<String?> Function()? saveAudioPasteDocument;
  final int editRevision;
  final TextSelection? initialSelection;
  final double initialScrollOffset;
  final Set<String> initialFoldedRegionKeys;
  final BusyMarkSourceSessionChanged? onSessionChanged;
  final SourceAutocompleteContext autocompleteContext;
  final void Function(SourceSymbolAction action, int offset)? onSymbolAction;
  final RichClipboardService? clipboardService;
  final BusyMarkClipboardInsertionRegistry? clipboardInsertionRegistry;
  final ValueChanged<BusyMarkClipboardCapture>? onClipboardCaptured;
  final String? workspaceRoot;
  final String? writersideRoot;
  final String imagesDir;
  final AssetWorkspaceKind? assetWorkspaceKind;
  final AssetIngestionService assetIngestionService;
  final AssetInputService? assetInputService;
  final SourceDocumentFormat? documentFormat;
  final MarkdownMode? markdownMode;
  final VoidCallback? onAssetSaveRequired;
  final Future<bool> Function(String path, int offset)?
  onInsertUnsavedAudioFile;
  final Future<LinkDestination?> Function()? onChooseLink;
  final List<SpellingAnnotation> spellingAnnotations;
  final VoidCallback? onCheckSpelling;
  final BusyMarkEditorSpellingMenuReader? readSpellingMenuItems;

  @override
  State<BusyMarkSourceEditor> createState() => BusyMarkSourceEditorState();
}

class BusyMarkSourceEditorState extends State<BusyMarkSourceEditor> {
  late BusyMarkSourceController _controller;
  Object _editingEpoch = Object();
  late TextEditingValue _lastObservedEditingValue;
  late FocusNode _focusNode;
  late final BusyMarkCaretScrollController _scrollController;
  late final ScrollController _horizontalScrollController;
  late UndoHistoryController _undoController;
  final _sourceEditorKey = GlobalKey();
  final _searchPanelKey = GlobalKey();
  final _foldedRegionKeys = <String>{};
  final _searchController = SourceSearchController();
  final _searchWorker = SourceSearchWorker();
  final _replacementWorker = SearchReplacementWorker();
  bool _applyingSearchReplacement = false;
  ({int start, int end})? _requestedSearchRange;
  bool _searchNavigationFailed = false;
  _SharedSearchNavigation? _pendingSharedSearchNavigation;
  final _intrinsicWidthCache = SourceIntrinsicWidthCache();
  final _lineLayoutCache = SourceLineLayoutCache();
  final _autocompleteProvider = const SourceAutocompleteProvider();
  final _pasteEngine = const SourcePasteEngine();
  List<SourceFoldRegion> _foldRegions = const [];
  List<SourceAutocompleteSuggestion> _autocompleteSuggestions = const [];
  var _autocompleteSelection = 0;
  String _lastPath = '';
  bool _horizontalCaretScheduled = false;
  TextEditingValue _lastControllerValue = TextEditingValue.empty;
  bool _contentShrinkCorrectionScheduled = false;
  Timer? _searchDebounce;
  Timer? _foldRefreshDebounce;
  _ContinuousSourceEdit? _continuousSourceEdit;
  _SourceSessionSnapshot? _lastPublishedSession;
  bool _sessionPublicationScheduled = false;
  Object? _sessionRestoreRequest;
  late final DocumentUndoGrouping _undoGrouping;
  late DocumentEditBase _editBase;
  DocumentEditBase get publicationBase => _editBase;
  bool _clipboardReadOnly = false;
  late final _SourceClipboardInsertionTarget _historyInsertionTarget;

  RichClipboardService get _clipboard =>
      widget.clipboardService ?? busyMarkRichClipboardService;

  int get spellingCaretOffset => _controller.fullSelection.extentOffset
      .clamp(0, _controller.fullText.length)
      .toInt();

  void restoreSpellingFocus() => _focusNode.requestFocus();

  void revealSpellingOccurrence(SpellingOccurrence occurrence) {
    if (occurrence.run.snapshot.bufferId !=
            (widget.documentId ?? widget.filePath) ||
        occurrence.run.snapshot.contentRevision != widget.editRevision ||
        occurrence.run.target is! SpellingSourceTarget) {
      return;
    }
    final start = occurrence.sourceStart;
    final end = occurrence.sourceEnd;
    if (start == null || end == null || end > _controller.fullText.length) {
      return;
    }
    _unfoldSourceRange(start, end);
    _focusNode.requestFocus();
    scrollToOffset(start, updateSelection: false);
    _controller.fullSelection = TextSelection(
      baseOffset: start,
      extentOffset: end,
    );
  }

  bool applySpellingCorrection({
    required SpellingOccurrence occurrence,
    required String suggestion,
  }) {
    final before = spellingSourceSnapshot(occurrence);
    if (before == null) return false;
    late final SpellingReplacementPlan plan;
    late final String after;
    try {
      plan = const SpellingReplacementPlanner().build(
        occurrence: occurrence,
        suggestion: suggestion,
      );
      after = plan.applyToSource(before);
    } on Object {
      return false;
    }
    return applyPreparedSpellingCorrection(
      occurrence: occurrence,
      plan: plan,
      expectedSource: before,
      replacementSource: after,
    );
  }

  String? spellingSourceSnapshot(SpellingOccurrence occurrence) {
    final snapshot = occurrence.run.snapshot;
    final target = occurrence.run.target;
    if (snapshot.bufferId != (widget.documentId ?? widget.filePath) ||
        snapshot.contentRevision != widget.editRevision ||
        target is! SpellingSourceTarget ||
        target.filePath != (widget.filePath ?? widget.documentId) ||
        occurrence.word !=
            occurrence.run.text.substring(
              occurrence.logicalStart,
              occurrence.logicalEnd,
            )) {
      return null;
    }
    final before = _controller.fullText;
    for (final atom in occurrence.atoms) {
      if (atom.sourceStart < 0 ||
          atom.sourceEnd > before.length ||
          atom.sourceEnd < atom.sourceStart) {
        return null;
      }
    }
    return before;
  }

  bool applyPreparedSpellingCorrection({
    required SpellingOccurrence occurrence,
    required SpellingReplacementPlan plan,
    required String expectedSource,
    required String replacementSource,
  }) {
    final snapshot = occurrence.run.snapshot;
    // Final guard and mutation are synchronous; no operation is awaited here.
    if (snapshot.bufferId != (widget.documentId ?? widget.filePath) ||
        snapshot.contentRevision != widget.editRevision ||
        expectedSource != _controller.fullText) {
      return false;
    }
    if (replacementSource == expectedSource || plan.sourceEdits.isEmpty) {
      return false;
    }
    final start = plan.sourceEdits.map((edit) => edit.start).reduce(math.min);
    final selectionOffset = plan.resultingSourceCaret ?? start;
    _unfoldSourceRange(
      start,
      plan.sourceEdits.map((edit) => edit.end).reduce(math.max),
    );
    _applyFullEditingValue(
      TextEditingValue(
        text: replacementSource,
        selection: TextSelection.collapsed(
          offset: selectionOffset.clamp(0, replacementSource.length),
        ),
      ),
      origin: _SourceEditOrigin.spellingCorrection,
    );
    return true;
  }

  SourceDocumentFormat get _documentFormat =>
      widget.documentFormat ??
      switch (widget.language) {
        SourceSyntaxLanguage.markdown => SourceDocumentFormat.markdown,
        SourceSyntaxLanguage.xml => SourceDocumentFormat.genericXml,
        SourceSyntaxLanguage.plain => SourceDocumentFormat.plainText,
      };

  MarkdownMode get _destinationMarkdownMode =>
      widget.markdownMode ?? MarkdownMode.commonMark;

  StreamSubscription<List<String>>? _audioDrops;

  Future<void> _insertDroppedAudio(List<String> paths) async {
    if (!_focusNode.hasFocus ||
        _clipboardReadOnly ||
        !_formatSupportsAudio(_documentFormat)) {
      return;
    }
    for (final path in paths) {
      if (!mounted || !_focusNode.hasFocus) return;
      if (!_hasAudioExtension(path)) continue;
      final target = _captureClipboardTarget();
      await _pasteImageFile(path, target: target);
    }
  }

  @override
  void initState() {
    super.initState();
    _editBase =
        widget.readEditBase?.call() ??
        DocumentEditBase(widget.text, widget.editRevision);
    _undoGrouping = DocumentUndoGrouping(clock: widget.undoClock);
    _controller = BusyMarkSourceController(
      text: widget.text,
      language: widget.language,
    );
    _historyInsertionTarget = _SourceClipboardInsertionTarget(this);
    widget.clipboardInsertionRegistry?.register(_historyInsertionTarget);
    _focusNode = FocusNode(onKeyEvent: _handleKeyEvent);
    _audioDrops = (widget.assetInputService ?? busyMarkAssetInputService)
        .droppedFiles
        .listen((paths) => unawaited(_insertDroppedAudio(paths)));
    _scrollController = BusyMarkCaretScrollController();
    _horizontalScrollController = ScrollController();
    _undoController = UndoHistoryController();
    _lastPath = widget.documentId ?? widget.filePath ?? '';
    _recomputeFoldRegions(resetCollapsed: true);
    _restoreSessionState();
    _lastPublishedSession = _sourceSessionSnapshot();
    _syncSearchOptions();
    _lastControllerValue = _controller.value;
    _lastObservedEditingValue = _fullEditingValue();
    _controller.addListener(_handleControllerActivity);
    _scrollController.addListener(_scheduleSessionPublication);
    _scheduleCreationFocus();
  }

  void _scheduleCreationFocus() {
    final request = widget.creationFocus;
    if (request == null) return;
    final node = _focusNode;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          identical(widget.creationFocus, request) &&
          identical(_focusNode, node) &&
          node.context != null &&
          request.consume(context) &&
          node.canRequestFocus) {
        node.requestFocus();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final readOnly = DocumentReadOnlyScope.of(context);
    if (readOnly != _clipboardReadOnly) {
      _clipboardReadOnly = readOnly;
      widget.clipboardInsertionRegistry?.capabilitiesChanged(
        _historyInsertionTarget,
      );
    }
  }

  @override
  void didUpdateWidget(covariant BusyMarkSourceEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clipboardInsertionRegistry !=
        widget.clipboardInsertionRegistry) {
      oldWidget.clipboardInsertionRegistry?.unregister(_historyInsertionTarget);
      widget.clipboardInsertionRegistry?.register(_historyInsertionTarget);
    }
    if (widget.text != oldWidget.text ||
        widget.searchActive != oldWidget.searchActive ||
        widget.searchOptions != oldWidget.searchOptions ||
        widget.searchReplacement != oldWidget.searchReplacement) {
      _replacementWorker.cancel();
    }
    final path = widget.documentId ?? widget.filePath ?? '';
    final pathChanged = path != _lastPath;
    final languageChanged = widget.language != oldWidget.language;
    if (pathChanged ||
        languageChanged ||
        widget.searchActive != oldWidget.searchActive ||
        widget.searchOptions != oldWidget.searchOptions ||
        (_pendingSharedSearchNavigation != null &&
            widget.text != _pendingSharedSearchNavigation!.request.source)) {
      _cancelSharedSearchNavigation();
    }
    final nextBase =
        widget.readEditBase?.call() ??
        DocumentEditBase(widget.text, widget.editRevision);
    final incomingText = nextBase.source;
    final authorityChanged = !nextBase.sameDocumentVersion(_editBase);
    if (!identical(nextBase.history, _editBase.history)) {
      _continuousSourceEdit = null;
    }
    _editBase = nextBase;
    var authoritativeDocumentChanged = false;
    if (pathChanged) {
      authoritativeDocumentChanged = true;
      _lastPath = path;
      _foldedRegionKeys.clear();
      _withoutSessionPublication(() {
        _replaceController(text: incomingText, language: widget.language);
        _recomputeFoldRegions(resetCollapsed: true);
        _restoreSessionState();
      });
      _lastPublishedSession = _sourceSessionSnapshot();
    } else if (incomingText != _controller.fullText ||
        languageChanged ||
        authorityChanged) {
      authoritativeDocumentChanged = true;
      _continuousSourceEdit = null;
      _withoutSessionPublication(() {
        _controller.replaceFullTextAndLanguage(
          text: incomingText,
          language: widget.language,
        );
        final selection =
            widget.readSelection?.call() ?? widget.initialSelection;
        if (selection != null && selection.isValid) {
          _controller.fullSelection = TextSelection(
            baseOffset: selection.baseOffset.clamp(0, incomingText.length),
            extentOffset: selection.extentOffset.clamp(0, incomingText.length),
          );
        }
        _recomputeFoldRegions(resetCollapsed: languageChanged);
      });
    }
    if (widget.searchActive != oldWidget.searchActive ||
        widget.searchOptions != oldWidget.searchOptions ||
        authoritativeDocumentChanged) {
      _requestedSearchRange = null;
      _searchNavigationFailed = false;
      _syncSearchOptions();
    } else if (widget.searchSnapshot?.result !=
            oldWidget.searchSnapshot?.result ||
        widget.searchSnapshot?.source != oldWidget.searchSnapshot?.source) {
      _syncSearchOptions();
    }
    if (widget.searchSnapshot?.navigationRequest !=
            oldWidget.searchSnapshot?.navigationRequest ||
        widget.searchSnapshot?.appliedNavigation !=
            oldWidget.searchSnapshot?.appliedNavigation ||
        widget.searchSnapshot?.searching !=
            oldWidget.searchSnapshot?.searching) {
      _syncSearchOptions();
    }
    if (oldWidget.creationFocus != widget.creationFocus) {
      oldWidget.creationFocus?.cancel();
      _scheduleCreationFocus();
    }
    if (widget.wordWrap && !oldWidget.wordWrap) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_horizontalScrollController.hasClients) {
          _horizontalScrollController.jumpTo(0);
        }
      });
    }
  }

  @override
  void dispose() {
    widget.creationFocus?.cancel();
    widget.clipboardInsertionRegistry?.unregister(_historyInsertionTarget);
    _searchDebounce?.cancel();
    _foldRefreshDebounce?.cancel();
    unawaited(_audioDrops?.cancel());
    _searchWorker.dispose();
    _replacementWorker.dispose();
    _controller.removeListener(_handleControllerActivity);
    _scrollController.dispose();
    _horizontalScrollController.dispose();
    _focusNode.dispose();
    _undoController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleControllerActivity() {
    final visibleValue = _controller.value;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final passiveCompositionChange =
        visibleValue.text == _lastControllerValue.text &&
        visibleValue.selection == _lastControllerValue.selection &&
        visibleValue.composing != _lastControllerValue.composing &&
        (!_focusNode.hasFocus ||
            (lifecycle != null && lifecycle != AppLifecycleState.resumed));
    _lastControllerValue = visibleValue;
    final value = _fullEditingValue();
    if (value != _lastObservedEditingValue) {
      _lastObservedEditingValue = value;
      _editingEpoch = Object();
    }
    final continuous = _continuousSourceEdit;
    if (continuous != null &&
        continuous.newText == _controller.fullText &&
        continuous.selection != _controller.fullSelection) {
      // Observe the move itself: leaving and returning to the same caret must
      // not reconnect typing on either side of that navigation.
      _continuousSourceEdit = null;
    }
    final pending = _pendingSharedSearchNavigation;
    if (pending != null &&
        (pending.request.source != _controller.fullText ||
            pending.selection != _controller.fullSelection)) {
      _cancelSharedSearchNavigation();
    }
    _scheduleSessionPublication();
    if (passiveCompositionChange ||
        widget.wordWrap ||
        _horizontalCaretScheduled) {
      return;
    }
    _horizontalCaretScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _horizontalCaretScheduled = false;
      _ensureCaretHorizontallyVisible();
    });
  }

  void _ensureCaretHorizontallyVisible() {
    if (!mounted ||
        widget.wordWrap ||
        !_horizontalScrollController.hasClients ||
        !_controller.selection.isValid) {
      return;
    }
    final editorRenderObject = _sourceEditorKey.currentContext
        ?.findRenderObject();
    if (editorRenderObject is! RenderBox) {
      return;
    }
    final editable = _findSourceRenderEditable(editorRenderObject);
    if (editable == null) {
      return;
    }
    final caret = editable.getLocalRectForCaret(
      TextPosition(offset: _controller.selection.extentOffset),
    );
    final caretX = editable
        .localToGlobal(caret.topLeft, ancestor: editorRenderObject)
        .dx;
    final position = _horizontalScrollController.position;
    const margin = BusyMarkSpacing.lg;
    var target = position.pixels;
    if (caretX < position.pixels + margin) {
      target = caretX - margin;
    } else if (caretX > position.pixels + position.viewportDimension - margin) {
      target = caretX - position.viewportDimension + margin;
    }
    target = target.clamp(0.0, position.maxScrollExtent).toDouble();
    if ((target - position.pixels).abs() > 0.5) {
      position.jumpTo(target);
    }
  }

  void scrollToLine(int line) {
    scrollToOffset(_textOffsetForLine(_controller.fullText, line));
  }

  /// Reveals a full-document offset, including a destination inside a fold.
  void scrollToOffset(int offset, {bool updateSelection = true}) {
    BusyMarkEditorFocusRestoration.reveal(_focusNode);
    final textOffset = offset.clamp(0, _controller.fullText.length);
    final line =
        '\n'.allMatches(_controller.fullText.substring(0, textOffset)).length +
        1;
    _unfoldSourceLine(line);
    _focusNode.requestFocus();
    if (updateSelection) {
      _controller.fullSelection = TextSelection.collapsed(offset: textOffset);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _animateScrollToLine(line);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _jumpScrollToLine(line);
      });
      unawaited(
        Future<void>.delayed(BusyMarkMotion.previewSearchDelay, () {
          _jumpScrollToLine(line);
        }),
      );
    });
  }

  void scrollToSearchRange({
    required int line,
    required int startOffset,
    required int endOffset,
  }) {
    BusyMarkEditorFocusRestoration.reveal(_focusNode);
    _cancelSharedSearchNavigation();
    _unfoldSourceRange(startOffset, endOffset);
    final start = startOffset.clamp(0, _controller.fullText.length).toInt();
    final end = endOffset.clamp(start, _controller.fullText.length).toInt();
    _replacementWorker.cancel();
    _requestedSearchRange = start < end ? (start: start, end: end) : null;
    _searchNavigationFailed = false;
    _focusNode.requestFocus();
    _controller.fullSelection = TextSelection(
      baseOffset: start,
      extentOffset: end,
    );
    final result = _searchController.result;
    final localIndex = result.matches.indexWhere(
      (match) => match.fullStart == start && match.fullEnd == end,
    );
    if (localIndex >= 0) {
      _requestedSearchRange = null;
      _searchController.setCurrentMatchIndex(
        result.firstMatchIndex + localIndex,
      );
      _controller.setSearchResult(_searchController.result);
      if (widget.searchSnapshot != null && widget.onNavigateSearch != null) {
        _requestSharedSearchNavigation(
          matchIndex: result.firstMatchIndex + localIndex,
          reveal: false,
        );
      }
      setState(() {});
    } else if (start < end) {
      _scheduleSearch(
        minimumFullOffset: start,
        revealCurrentAfterRefresh: true,
        wrapIfOffsetMissing: false,
      );
    } else {
      _searchController.setCurrentMatchIndex(null);
      _controller.setSearchResult(_searchController.result);
    }
    final source = _controller.fullText;
    final documentId = widget.documentId ?? widget.filePath;
    final options = widget.searchOptions;
    final sourceRevision = widget.searchSnapshot?.sourceRevision;
    final sessionRevision = widget.searchSnapshot?.sessionRevision;
    bool current() =>
        mounted &&
        _controller.fullText == source &&
        (widget.documentId ?? widget.filePath) == documentId &&
        widget.searchOptions == options &&
        widget.searchSnapshot?.sourceRevision == sourceRevision &&
        widget.searchSnapshot?.sessionRevision == sessionRevision &&
        _controller.fullSelection ==
            TextSelection(baseOffset: start, extentOffset: end);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!current()) return;
      _animateSearchToLine(line, current);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (current()) {
          _jumpScrollToLine(line);
          _ensureSearchCaretVisible();
        }
      });
      unawaited(
        Future<void>.delayed(BusyMarkMotion.previewSearchDelay, () {
          if (current()) {
            _jumpScrollToLine(line);
            _ensureSearchCaretVisible();
          }
        }),
      );
    });
  }

  void _moveSourceLines({required bool down}) {
    final before = _fullEditingValue();
    final after = SourceCommands.moveLines(before, down: down);
    if (after == before) return;
    var start = 0;
    while (start < before.text.length &&
        start < after.text.length &&
        before.text.codeUnitAt(start) == after.text.codeUnitAt(start)) {
      start++;
    }
    var end = before.text.length;
    var nextEnd = after.text.length;
    while (end > start &&
        nextEnd > start &&
        before.text.codeUnitAt(end - 1) == after.text.codeUnitAt(nextEnd - 1)) {
      end--;
      nextEnd--;
    }
    _unfoldSourceRange(start, end);
    _applyFullEditingValue(after);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (_hasActiveComposition) {
      // Keep Source shortcuts and focus traversal out of an active platform
      // composition while leaving the key unhandled for the input method.
      return KeyEventResult.skipRemainingHandlers;
    }
    final keyboard = HardwareKeyboard.instance;
    final key = event.logicalKey;
    final unmodified =
        !keyboard.isControlPressed &&
        !keyboard.isAltPressed &&
        !keyboard.isMetaPressed &&
        !keyboard.isShiftPressed;
    if (_autocompleteSuggestions.isNotEmpty) {
      if (key == LogicalKeyboardKey.arrowDown) {
        _moveAutocompleteSelection(1);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowUp) {
        _moveAutocompleteSelection(-1);
        return KeyEventResult.handled;
      }
      if (unmodified &&
          (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.tab)) {
        _applyAutocomplete(_autocompleteSuggestions[_autocompleteSelection]);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.escape) {
        _closeAutocomplete();
        return KeyEventResult.handled;
      }
    }
    if (key == LogicalKeyboardKey.space &&
        keyboard.isControlPressed &&
        !keyboard.isAltPressed) {
      _showAutocomplete();
      return KeyEventResult.handled;
    }
    final commands =
        BusyMarkCommandRegistryScope.read(context) ??
        BusyMarkCommandCatalog.metadata;
    if (widget.onSymbolAction != null) {
      for (final entry in sourceSymbolCommands.entries) {
        if (commands.shortcutAccepts(entry.value, event, keyboard)) {
          widget.onSymbolAction!(
            entry.key,
            _controller.fullSelection.extentOffset,
          );
          return KeyEventResult.handled;
        }
      }
    }
    if (widget.filePath?.toLowerCase().endsWith('.tree') == true) {
      final up = commands.shortcutAccepts(
        BusyMarkCommandIds.treeMoveLineUp,
        event,
        keyboard,
      );
      final down = commands.shortcutAccepts(
        BusyMarkCommandIds.treeMoveLineDown,
        event,
        keyboard,
      );
      if (up || down) {
        _moveSourceLines(down: down);
        return KeyEventResult.handled;
      }
    }
    if (widget.onOpenSearch != null &&
        commands.shortcutAccepts(BusyMarkCommandIds.search, event, keyboard)) {
      widget.onOpenSearch!();
      return KeyEventResult.handled;
    }
    if (commands.shortcutAccepts(
      BusyMarkCommandIds.textCopy,
      event,
      keyboard,
    )) {
      unawaited(_copyOrCutSource(cut: false));
      return KeyEventResult.handled;
    }
    if (commands.shortcutAccepts(BusyMarkCommandIds.textCut, event, keyboard)) {
      unawaited(_copyOrCutSource(cut: true));
      return KeyEventResult.handled;
    }
    if (commands.shortcutAccepts(
      BusyMarkCommandIds.textPastePlainText,
      event,
      keyboard,
    )) {
      unawaited(_pasteFromSystemClipboard(BusyMarkPasteMode.plainText));
      return KeyEventResult.handled;
    }
    if (commands.shortcutAccepts(
      BusyMarkCommandIds.textPaste,
      event,
      keyboard,
    )) {
      unawaited(_pasteFromSystemClipboard(BusyMarkPasteMode.normal));
      return KeyEventResult.handled;
    }
    if (commands.shortcutAccepts(
      BusyMarkCommandIds.textUndo,
      event,
      keyboard,
    )) {
      if (widget.onUndo != null) {
        _performDocumentHistory(redo: false);
        return KeyEventResult.handled;
      }
    }
    if (commands.shortcutAccepts(
      BusyMarkCommandIds.textRedo,
      event,
      keyboard,
    )) {
      if (widget.onRedo != null) {
        _performDocumentHistory(redo: true);
        return KeyEventResult.handled;
      }
    }
    if (commands.shortcutAccepts(
      BusyMarkCommandIds.textInsertIndentation,
      event,
      keyboard,
    )) {
      _insertTab();
      return KeyEventResult.handled;
    }
    if (commands.shortcutAccepts(
      BusyMarkCommandIds.textOutdentSource,
      event,
      keyboard,
    )) {
      _outdentSelection();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter && unmodified) {
      _applyFullEditingValue(SourceCommands.smartEnter(_fullEditingValue()));
      return KeyEventResult.handled;
    }
    if (commands.shortcutAccepts(
      BusyMarkCommandIds.textEscape,
      event,
      keyboard,
    )) {
      widget.onCloseSearch();
      return KeyEventResult.handled;
    }
    final commandId = commands.matchingCommandId(
      event,
      keyboard,
      scope: BusyMarkCommandScope.editor,
    );
    final shortcutAction = commandId == null
        ? null
        : BusyMarkEditorShortcutAction.values
              .where((action) => commandId == 'editor.${action.name}')
              .firstOrNull;
    if (shortcutAction != null) {
      if (shortcutAction == BusyMarkEditorShortcutAction.refineWithAi &&
          !_canRefineWithAi) {
        return KeyEventResult.ignored;
      }
      _applyShortcutAction(shortcutAction);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final colors = BusyMarkSurfaceColors.of(context);
    final sourceStrutStyle = _sourceStrutStyle(
      folded: _foldedRegionKeys.isNotEmpty,
    );
    final sourceLineHeight = _sourceLineHeight(context, sourceStrutStyle);
    final markers = widget.filePath == null
        ? const <SourceDiagnosticMarker>[]
        : sourceDiagnosticMarkers(
            document: _controller.document,
            diagnostics: widget.diagnostics,
            filePath: widget.filePath!,
          );
    return DecoratedBox(
      decoration: BoxDecoration(color: colors.view),
      child: Stack(
        children: [
          Positioned.fill(
            child: _SourceEditorFrame(
              controller: _controller,
              focusNode: _focusNode,
              scrollController: _scrollController,
              horizontalScrollController: _horizontalScrollController,
              wordWrap: widget.wordWrap,
              lineHeight: sourceLineHeight,
              textStyle: _sourceTextStyle,
              strutStyle: sourceStrutStyle,
              collapsedRegionKeys: _foldedRegionKeys,
              foldRegions: _foldRegions,
              diagnosticMarkers: markers,
              spellingAnnotations: widget.spellingAnnotations,
              layoutCache: _lineLayoutCache,
              intrinsicWidthCache: _intrinsicWidthCache,
              onToggleFold: _toggleFold,
              onVisibleLineChanged: widget.onVisibleLineChanged,
              child: SizedBox(
                key: _sourceEditorKey,
                child: KeyedSubtree(
                  key: ValueKey(widget.documentId ?? widget.filePath),
                  child: BusyMarkCommandShortcuts(
                    isComposing: () => _controller.value.composing.isValid,
                    shortcuts: {
                      // Other text-editing bindings are dispatched by the
                      // source input handler. Select All uses the existing
                      // full-source action, including folded content.
                      for (final activator
                          in (BusyMarkCommandRegistryScope.maybeOf(context) ??
                                  BusyMarkCommandCatalog.metadata)
                              .activators(BusyMarkCommandIds.textSelectAll))
                        activator: const BusyMarkContextCommandIntent(
                          BusyMarkCommandIds.textSelectAll,
                        ),
                      ...(BusyMarkCommandRegistryScope.maybeOf(context) ??
                              BusyMarkCommandCatalog.metadata)
                          .blockedDefaultIntents({
                            BusyMarkCommandScope.textEditing,
                            BusyMarkCommandScope.editor,
                            if (widget.onSymbolAction != null)
                              BusyMarkCommandScope.sourceSymbol,
                            if (widget.filePath?.toLowerCase().endsWith(
                                  '.tree',
                                ) ==
                                true)
                              BusyMarkCommandScope.tree,
                          }),
                      ...(BusyMarkCommandRegistryScope.maybeOf(context) ??
                              BusyMarkCommandCatalog.metadata)
                          .shortcutIntents(
                            scopes: {
                              BusyMarkCommandScope.editor,
                              if (widget.onSymbolAction != null)
                                BusyMarkCommandScope.sourceSymbol,
                            },
                            intentFor: BusyMarkContextCommandIntent.new,
                          ),
                    },
                    child: Actions(
                      actions: {
                        BusyMarkContextCommandIntent:
                            BusyMarkContextCommandAction(
                              captureTarget: () {
                                final source = _controller.fullText;
                                final selection = _controller.fullSelection;
                                return BusyMarkContextCommandSnapshot(
                                  () =>
                                      mounted &&
                                      !_hasActiveComposition &&
                                      _controller.fullText == source &&
                                      _controller.fullSelection == selection,
                                );
                              },
                              isCommandEnabled: (commandId) =>
                                  !_hasActiveComposition &&
                                  (!DocumentReadOnlyScope.of(context) ||
                                      {
                                        BusyMarkCommandIds.textCopy,
                                        BusyMarkCommandIds.textSelectAll,
                                        BusyMarkCommandIds.editorCopyPlainText,
                                        BusyMarkCommandIds.checkSpelling,
                                      }.contains(commandId)) &&
                                  ((widget.onSymbolAction != null &&
                                          sourceSymbolCommands.containsValue(
                                            commandId,
                                          )) ||
                                      commandId ==
                                          BusyMarkCommandIds.checkSpelling ||
                                      commandId.startsWith('editor.') ||
                                      (widget.filePath?.toLowerCase().endsWith(
                                                '.tree',
                                              ) ==
                                              true &&
                                          {
                                            BusyMarkCommandIds.treeMoveLineUp,
                                            BusyMarkCommandIds.treeMoveLineDown,
                                          }.contains(commandId)) ||
                                      {
                                        BusyMarkCommandIds.textSelectAll,
                                        BusyMarkCommandIds.textUndo,
                                        BusyMarkCommandIds.textRedo,
                                        BusyMarkCommandIds.textCopy,
                                        BusyMarkCommandIds.textCut,
                                        BusyMarkCommandIds.textPaste,
                                        BusyMarkCommandIds.textPastePlainText,
                                      }.contains(commandId)),
                              onCommand: (commandId) {
                                final symbol = sourceSymbolCommands.entries
                                    .where((e) => e.value == commandId)
                                    .firstOrNull;
                                if (symbol != null &&
                                    widget.onSymbolAction != null) {
                                  widget.onSymbolAction!(
                                    symbol.key,
                                    _controller.fullSelection.extentOffset,
                                  );
                                  return;
                                }
                                if (commandId ==
                                    BusyMarkCommandIds.textSelectAll) {
                                  _controller.fullSelection = TextSelection(
                                    baseOffset: 0,
                                    extentOffset: _controller.fullText.length,
                                  );
                                  return;
                                }
                                if (commandId == BusyMarkCommandIds.textUndo ||
                                    commandId == BusyMarkCommandIds.textRedo) {
                                  final undo =
                                      commandId == BusyMarkCommandIds.textUndo;
                                  final callback = undo
                                      ? widget.onUndo
                                      : widget.onRedo;
                                  if (callback != null) {
                                    _performDocumentHistory(redo: !undo);
                                  } else if (undo) {
                                    _undoController.undo();
                                  } else {
                                    _undoController.redo();
                                  }
                                  return;
                                }
                                if (commandId ==
                                    BusyMarkCommandIds.checkSpelling) {
                                  widget.onCheckSpelling?.call();
                                  return;
                                }
                                if (commandId ==
                                        BusyMarkCommandIds.treeMoveLineUp ||
                                    commandId ==
                                        BusyMarkCommandIds.treeMoveLineDown) {
                                  _moveSourceLines(
                                    down:
                                        commandId ==
                                        BusyMarkCommandIds.treeMoveLineDown,
                                  );
                                  return;
                                }
                                if (commandId == BusyMarkCommandIds.textCopy) {
                                  unawaited(_copyOrCutSource(cut: false));
                                  return;
                                }
                                if (commandId == BusyMarkCommandIds.textCut) {
                                  unawaited(_copyOrCutSource(cut: true));
                                  return;
                                }
                                if (commandId == BusyMarkCommandIds.textPaste) {
                                  unawaited(
                                    _pasteFromSystemClipboard(
                                      BusyMarkPasteMode.normal,
                                    ),
                                  );
                                  return;
                                }
                                if (commandId ==
                                    BusyMarkCommandIds.textPastePlainText) {
                                  unawaited(
                                    _pasteFromSystemClipboard(
                                      BusyMarkPasteMode.plainText,
                                    ),
                                  );
                                  return;
                                }
                                final name = commandId.substring(
                                  'editor.'.length,
                                );
                                final action = BusyMarkEditorShortcutAction
                                    .values
                                    .where(
                                      (candidate) => candidate.name == name,
                                    )
                                    .firstOrNull;
                                if (action != null) {
                                  _applyShortcutAction(action);
                                }
                              },
                            ),
                        _SourceEditorShortcutIntent:
                            CallbackAction<_SourceEditorShortcutIntent>(
                              onInvoke: (intent) {
                                _applyShortcutAction(intent.action);
                                return null;
                              },
                            ),
                      },
                      child: DefaultTextHeightBehavior(
                        textHeightBehavior: sourceTextHeightBehavior,
                        child: BusyMarkEditorFocusScope(
                          documentId: _lastPath,
                          child: BusyMarkEditorFocusRestoration(
                            readOnly: DocumentReadOnlyScope.of(context),
                            focusNode: _focusNode,
                            controller: _controller,
                            scrollController: _scrollController,
                            builder: (context, caretScrollController) => DocumentUndoActions(
                              onUndo: widget.onUndo == null
                                  ? null
                                  : () => _performDocumentHistory(redo: false),
                              onRedo: widget.onRedo == null
                                  ? null
                                  : () => _performDocumentHistory(redo: true),
                              child: TextField(
                                readOnly: DocumentReadOnlyScope.of(context),
                                controller: _controller,
                                undoController: _undoController,
                                focusNode: _focusNode,
                                scrollController: caretScrollController,
                                textDirection: TextDirection.ltr,
                                keyboardType: TextInputType.multiline,
                                autocorrect: false,
                                enableSuggestions: false,
                                smartDashesType: SmartDashesType.disabled,
                                smartQuotesType: SmartQuotesType.disabled,
                                maxLines: null,
                                expands: true,
                                textAlignVertical: TextAlignVertical.top,
                                style: _sourceTextStyle,
                                strutStyle: sourceStrutStyle,
                                selectionHeightStyle:
                                    BusyMarkDocumentTextGeometry
                                        .sourceSelectionHeightStyle,
                                selectionWidthStyle:
                                    BusyMarkDocumentTextGeometry
                                        .selectionWidthStyle,
                                cursorColor: colors.foreground.withValues(
                                  alpha: BusyMarkAlpha.sourceCursor,
                                ),
                                cursorHeight:
                                    widget.editorFontSize *
                                    BusyMarkTypography.sourceCursorHeightScale,
                                cursorWidth: BusyMarkStroke.sourceCursor,
                                decoration: const InputDecoration(
                                  isCollapsed: true,
                                  filled: false,
                                  fillColor: BusyMarkLinuxPalette.transparent,
                                  hoverColor: BusyMarkLinuxPalette.transparent,
                                  focusColor: BusyMarkLinuxPalette.transparent,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: BusyMarkInsets.sourceEditor,
                                ),
                                contextMenuBuilder:
                                    (
                                      context,
                                      editableTextState,
                                    ) => buildBusyMarkEditorTextContextMenu(
                                      context,
                                      editableTextState,
                                      refineWithAiLabel:
                                          context.l10n.aiRefineWithAi,
                                      prepareReadAloud:
                                          widget.prepareReadAloud == null
                                          ? null
                                          : (_) => widget.prepareReadAloud!(
                                              _controller.fullSelection,
                                            ),
                                      readSpellingItems:
                                          widget.readSpellingMenuItems == null
                                          ? null
                                          : (
                                              visibleOffset,
                                            ) => widget.readSpellingMenuItems!(
                                              _controller
                                                  .visibleOffsetToFullOffset(
                                                    visibleOffset,
                                                  ),
                                            ),
                                      onCheckSpelling: widget.onCheckSpelling,
                                      additionalItems: [
                                        if (widget.onSymbolAction != null)
                                          for (final action
                                              in SourceSymbolAction.values)
                                            BusyMarkPopupMenuItem<VoidCallback>(
                                              value: () =>
                                                  widget.onSymbolAction!(
                                                    action,
                                                    _controller
                                                        .fullSelection
                                                        .extentOffset,
                                                  ),
                                              label: switch (action) {
                                                SourceSymbolAction
                                                    .declaration =>
                                                  context.l10n.goToDeclaration,
                                                SourceSymbolAction.usages =>
                                                  context.l10n.findUsages,
                                                SourceSymbolAction.rename =>
                                                  context.l10n.rename,
                                              },
                                              shortcut:
                                                  (BusyMarkCommandRegistryScope.read(
                                                            context,
                                                          ) ??
                                                          BusyMarkCommandCatalog
                                                              .metadata)[sourceSymbolCommands[action]!]
                                                      ?.shortcut
                                                      ?.label,
                                              gtkAccelerator:
                                                  (BusyMarkCommandRegistryScope.read(
                                                            context,
                                                          ) ??
                                                          BusyMarkCommandCatalog
                                                              .metadata)[sourceSymbolCommands[action]!]
                                                      ?.shortcut
                                                      ?.gtkAccelerator,
                                            ),
                                      ],
                                      onRefineWithAi: widget.onAiEdit == null
                                          ? null
                                          : () => unawaited(_runAiEdit()),
                                      onCopy: () => unawaited(
                                        _copyOrCutSource(cut: false),
                                      ),
                                      onCut: () => unawaited(
                                        _copyOrCutSource(cut: true),
                                      ),
                                      onPaste: () => unawaited(
                                        _pasteFromSystemClipboard(
                                          BusyMarkPasteMode.normal,
                                        ),
                                      ),
                                      onPastePlainText: () => unawaited(
                                        _pasteFromSystemClipboard(
                                          BusyMarkPasteMode.plainText,
                                        ),
                                      ),
                                      readPasteAvailability:
                                          _readContextMenuPasteAvailability,
                                    ),
                                onChanged: (_) => _handleSourceChanged(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (_controller.sourceFeaturesDegraded)
            const Positioned(
              top: BusyMarkSpacing.sm,
              left: BusyMarkSpacing.sm,
              child: _SourceLargeFileBanner(),
            ),
          if (widget.searchActive && widget.searchControlsVisible)
            Positioned(
              top: BusyMarkSpacing.sm,
              right: BusyMarkSpacing.sm,
              child: _SourceSearchPanel(
                key: _searchPanelKey,
                result: _searchController.result,
                truncated: widget.searchSnapshot?.truncated ?? false,
                onPrevious: _previousSearchMatch,
                onNext: _nextSearchMatch,
                replacement: widget.searchReplacement,
                canReplaceCurrent:
                    !DocumentReadOnlyScope.of(context) &&
                    _requestedSearchRange == null &&
                    !_searchNavigationFailed,
                canReplaceAll: !DocumentReadOnlyScope.of(context),
                onReplacementChanged:
                    widget.onSearchReplacementChanged ?? (_) {},
                onReplaceCurrent: () => unawaited(_replaceCurrentSearchMatch()),
                onReplaceAndFindNext: () =>
                    unawaited(_replaceCurrentSearchMatch(findNext: true)),
                onReplaceAll: () => unawaited(_replaceAllSearchMatches()),
                onClose: widget.onCloseSearch,
              ),
            ),
          if (_autocompleteSuggestions.isNotEmpty)
            Positioned(
              right: BusyMarkSpacing.sm,
              bottom: BusyMarkSpacing.sm,
              child: _SourceAutocompletePopup(
                suggestions: _autocompleteSuggestions,
                selectedIndex: _autocompleteSelection,
                onSelected: _applyAutocomplete,
              ),
            ),
        ],
      ),
    );
  }

  bool get _canRefineWithAi {
    final selection = _controller.fullSelection;
    return widget.onAiEdit != null &&
        selection.isValid &&
        !selection.isCollapsed;
  }

  Future<void> _runAiEdit() async {
    final callback = widget.onAiEdit;
    if (callback == null) {
      return;
    }
    final value = _fullEditingValue();
    final rawSelection = value.selection;
    final anchorOffset = rawSelection.isValid
        ? rawSelection.extentOffset.clamp(0, value.text.length).toInt()
        : value.text.length;
    final selection = rawSelection.isValid
        ? TextSelection(
            baseOffset: rawSelection.start.clamp(0, value.text.length).toInt(),
            extentOffset: rawSelection.end.clamp(0, value.text.length).toInt(),
          )
        : TextSelection.collapsed(offset: value.text.length);
    if (selection.isCollapsed) {
      return;
    }
    final originalText = value.text;
    final result = await callback(
      AiEditorSnapshot(
        documentSource: originalText,
        selectionStart: selection.start,
        selectionEnd: selection.end,
        anchorOffset: anchorOffset,
        sourceRevision: widget.editRevision,
        targetId: widget.documentId ?? widget.filePath ?? 'untitled',
        documentPath: widget.filePath,
      ),
    );
    if (!mounted || result == null) {
      return;
    }
    final invocation = result.invocation;
    final replacementStart = invocation.replacementStart;
    final replacementEnd = invocation.replacementEnd;
    if (replacementStart == null || replacementEnd == null) {
      return;
    }
    if (_controller.fullText != originalText) {
      BusyMarkToastOverlay.show(
        context,
        message: context.l10n.aiStaleProposal,
        priority: BusyMarkToastPriority.high,
      );
      return;
    }
    final replacement = result.replacement;
    _applyFullEditingValue(
      TextEditingValue(
        text: originalText.replaceRange(
          replacementStart,
          replacementEnd,
          replacement,
        ),
        selection: replacementStart == replacementEnd
            ? TextSelection.collapsed(
                offset: replacementStart + replacement.length,
              )
            : TextSelection(
                baseOffset: replacementStart,
                extentOffset: replacementStart + replacement.length,
              ),
      ),
    );
  }

  void _syncSearchOptions() {
    _scheduleSearch();
  }

  void _scheduleSearch({
    int? currentIndex,
    int? firstMatchIndex,
    int? minimumFullOffset,
    bool revealCurrentAfterRefresh = false,
    bool wrapIfOffsetMissing = true,
  }) {
    _searchDebounce?.cancel();
    _searchWorker.cancel();
    if (!widget.searchActive) {
      _searchController.stageOptions(const SourceSearchOptions());
      _controller.setSearchResult(SourceSearchResult.empty);
      return;
    }
    final options = widget.searchOptions;
    final previousResult = _searchController.result;
    final shared = widget.searchSnapshot;
    if (shared != null) {
      if (revealCurrentAfterRefresh &&
          widget.onNavigateSearch != null &&
          (minimumFullOffset != null || currentIndex != null)) {
        _requestSharedSearchNavigation(
          matchIndex: currentIndex,
          minimumFullOffset: minimumFullOffset,
        );
        _searchController.stageOptions(options);
        _controller.setSearchResult(_searchController.result);
        return;
      }
      _searchController.stageOptions(options);
      if (shared.source != _controller.fullText ||
          shared.result.options != options) {
        _controller.setSearchResult(_searchController.result);
        return;
      }
      final document = _controller.document;
      // Only project the authoritative window through the local folding map.
      final projected = SourceSearchResult(
        options: options,
        totalMatchCount: shared.result.totalMatchCount,
        firstMatchIndex: shared.result.firstMatchIndex,
        currentMatchIndex: shared.result.currentMatchIndex,
        matches: [
          for (final match in shared.result.matches)
            if (match.fullEnd <= document.fullText.length)
              _projectSearchMatch(document, match),
        ],
      );
      _searchController.acceptResult(projected);
      final requested = _requestedSearchRange;
      if (requested != null && !shared.searching) {
        final index = projected.matches.indexWhere(
          (match) =>
              match.fullStart == requested.start &&
              match.fullEnd == requested.end,
        );
        _searchController.setCurrentMatchIndex(
          index < 0 ? null : projected.firstMatchIndex + index,
        );
        _searchNavigationFailed = index < 0;
        _requestedSearchRange = null;
      } else if (widget.onNavigateSearch == null) {
        _searchController.setCurrentMatchIndex(
          currentIndex ??
              (previousResult.options == options
                  ? previousResult.currentMatchIndex
                  : null),
        );
      }
      _controller.setSearchResult(_searchController.result);
      _applySharedSearchNavigation(shared);
      return;
    }
    final requestedFirstMatchIndex =
        firstMatchIndex ??
        (previousResult.options == options
            ? previousResult.firstMatchIndex
            : 0);
    _searchController.stageOptions(options);
    _controller.setSearchResult(_searchController.result);
    if (options.query.isEmpty) {
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 120), () {
      final document = _controller.document;
      unawaited(
        _searchWorker
            .search(
              document,
              options,
              currentMatchIndex: currentIndex,
              firstMatchIndex: requestedFirstMatchIndex,
              minimumFullOffset: minimumFullOffset,
            )
            .then((result) {
              if (!mounted ||
                  result == null ||
                  !identical(document, _controller.document) ||
                  options != widget.searchOptions ||
                  !widget.searchActive) {
                return;
              }
              if (minimumFullOffset != null &&
                  result.matches.isEmpty &&
                  result.totalMatchCount > 0 &&
                  wrapIfOffsetMissing) {
                _scheduleSearch(
                  currentIndex: 0,
                  firstMatchIndex: 0,
                  revealCurrentAfterRefresh: revealCurrentAfterRefresh,
                  wrapIfOffsetMissing: false,
                );
                return;
              }
              _searchController.acceptResult(result);
              final requestedRange = _requestedSearchRange;
              if (requestedRange != null) {
                _requestedSearchRange = null;
                final localIndex = result.matches.indexWhere(
                  (match) =>
                      match.fullStart == requestedRange.start &&
                      match.fullEnd == requestedRange.end,
                );
                _searchNavigationFailed = localIndex < 0;
                if (localIndex >= 0) {
                  _searchController.setCurrentMatchIndex(
                    result.firstMatchIndex + localIndex,
                  );
                } else {
                  // A completed lookup with no exact match must not silently
                  // turn Replace Current into replacement of the first result.
                  _searchController.setCurrentMatchIndex(null);
                }
              } else if (minimumFullOffset != null &&
                  result.matches.isNotEmpty) {
                _searchController.setCurrentMatchIndex(result.firstMatchIndex);
              } else if (revealCurrentAfterRefresh &&
                  _searchController.result.currentMatch == null &&
                  result.matches.isNotEmpty) {
                _searchController.setCurrentMatchIndex(result.firstMatchIndex);
              }
              _controller.setSearchResult(_searchController.result);
              setState(() {});
              if (revealCurrentAfterRefresh) {
                _revealSearchMatch(_searchController.result.currentMatch);
              }
            }),
      );
    });
  }

  SourceSearchMatch _projectSearchMatch(
    SourceDocument document,
    SourceSearchMatch match,
  ) {
    final visible = document.fullRangeToVisibleRange(
      match.fullStart,
      match.fullEnd,
    );
    return SourceSearchMatch(
      fullStart: match.fullStart,
      fullEnd: match.fullEnd,
      visibleStart: visible.range.start,
      visibleEnd: visible.range.end,
      hidden:
          visible.clippedByHiddenRange ||
          visible.range.start == visible.range.end,
    );
  }

  void _requestSharedSearchNavigation({
    int? matchIndex,
    int? minimumFullOffset,
    bool reveal = true,
  }) {
    final request = SourceSearchNavigationRequest(
      documentId: widget.documentId ?? widget.filePath,
      source: _controller.fullText,
      options: widget.searchOptions,
      matchIndex: matchIndex,
      minimumFullOffset: minimumFullOffset,
      reveal: reveal,
    );
    final id = widget.onNavigateSearch?.call(request);
    if (id != null && reveal) {
      _pendingSharedSearchNavigation = _SharedSearchNavigation(
        id,
        request,
        _controller.fullSelection,
      );
    }
  }

  void _cancelSharedSearchNavigation() {
    final pending = _pendingSharedSearchNavigation;
    _pendingSharedSearchNavigation = null;
    if (pending != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onCancelSearchNavigation?.call(pending.id);
      });
    }
  }

  void _applySharedSearchNavigation(SourceSearchSnapshot snapshot) {
    final pending = _pendingSharedSearchNavigation;
    if (pending == null) return;
    if (snapshot.navigationRequest != pending.id) {
      _cancelSharedSearchNavigation();
      return;
    }
    if (snapshot.searching ||
        snapshot.appliedNavigation != pending.id ||
        pending.scheduled) {
      return;
    }
    pending.scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      pending.scheduled = false;
      if (!mounted ||
          !identical(_pendingSharedSearchNavigation, pending) ||
          !widget.searchActive ||
          widget.searchSnapshot?.navigationRequest != pending.id ||
          widget.searchSnapshot?.appliedNavigation != pending.id ||
          pending.request.documentId !=
              (widget.documentId ?? widget.filePath) ||
          pending.request.options != widget.searchOptions ||
          pending.request.source != _controller.fullText ||
          pending.selection != _controller.fullSelection) {
        return;
      }
      _pendingSharedSearchNavigation = null;
      if (!_searchNavigationFailed) {
        _revealSearchMatch(_searchController.result.currentMatch);
        final index = _searchController.result.currentMatchIndex;
        if (index != null) {
          _requestSharedSearchNavigation(matchIndex: index, reveal: false);
        }
      }
    });
  }

  void _refreshSearch({
    int? currentIndex,
    int? firstMatchIndex,
    int? minimumFullOffset,
    bool revealCurrentAfterRefresh = false,
  }) {
    if (!widget.searchActive) {
      _controller.setSearchResult(SourceSearchResult.empty);
      return;
    }
    _scheduleSearch(
      currentIndex: currentIndex,
      firstMatchIndex: firstMatchIndex,
      minimumFullOffset: minimumFullOffset,
      revealCurrentAfterRefresh: revealCurrentAfterRefresh,
    );
  }

  void _nextSearchMatch() {
    _requestedSearchRange = null;
    _searchNavigationFailed = false;
    final result = _searchController.result;
    if (result.totalMatchCount == 0) {
      _revealSearchMatch(null);
      return;
    }
    final index = result.currentMatchIndex == null
        ? 0
        : (result.currentMatchIndex! + 1) % result.totalMatchCount;
    _selectSearchMatchIndex(index, loadPreviousWindow: false);
  }

  void _previousSearchMatch() {
    _requestedSearchRange = null;
    _searchNavigationFailed = false;
    final result = _searchController.result;
    if (result.totalMatchCount == 0) {
      _revealSearchMatch(null);
      return;
    }
    final index = result.currentMatchIndex == null
        ? result.totalMatchCount - 1
        : (result.currentMatchIndex! - 1 + result.totalMatchCount) %
              result.totalMatchCount;
    _selectSearchMatchIndex(index, loadPreviousWindow: true);
  }

  void _selectSearchMatchIndex(int index, {required bool loadPreviousWindow}) {
    if (widget.searchSnapshot != null && widget.onNavigateSearch != null) {
      _requestSharedSearchNavigation(matchIndex: index);
      return;
    }
    final result = _searchController.result;
    final storedEnd = result.firstMatchIndex + result.matches.length;
    if (index >= result.firstMatchIndex && index < storedEnd) {
      _searchController.setCurrentMatchIndex(index);
      _revealSearchMatch(_searchController.result.currentMatch);
      return;
    }
    final firstMatchIndex = loadPreviousWindow
        ? math.max(0, index - sourceInteractiveSearchMatchLimit + 1)
        : index;
    _scheduleSearch(
      currentIndex: index,
      firstMatchIndex: firstMatchIndex,
      revealCurrentAfterRefresh: true,
    );
  }

  Future<void> _replaceCurrentSearchMatch({bool findNext = false}) async {
    if (DocumentReadOnlyScope.of(context) ||
        _requestedSearchRange != null ||
        _searchNavigationFailed) {
      return;
    }
    if (_searchController.result.currentMatchIndex == null) {
      _searchController.next(_controller.document);
    }
    final currentIndex = _searchController.result.currentMatchIndex;
    final currentMatch = _searchController.result.currentMatch;
    if (currentIndex == null || currentMatch == null) {
      return;
    }
    final document = _controller.document;
    final options = widget.searchOptions;
    final replacement = widget.searchReplacement;
    final selection = _controller.fullSelection;
    final preview = await _replacementWorker.previewText(
      source: document.fullText,
      options: options,
      replacement: replacement,
      targetStart: currentMatch.fullStart,
      targetEnd: currentMatch.fullEnd,
    );
    if (!mounted ||
        DocumentReadOnlyScope.of(context) ||
        preview == null ||
        !identical(document, _controller.document) ||
        options != widget.searchOptions ||
        replacement != widget.searchReplacement ||
        selection != _controller.fullSelection ||
        _searchController.result.currentMatchIndex != currentIndex ||
        preview.matches.isEmpty) {
      return;
    }
    final match = preview.matches.single;
    final nextText = preview.source.replaceRange(
      match.start,
      match.end,
      match.replacement,
    );
    _applyingSearchReplacement = true;
    try {
      _applyFullEditingValue(
        TextEditingValue(
          text: nextText,
          selection: TextSelection(
            baseOffset: match.start,
            extentOffset: match.start + match.replacement.length,
          ),
        ),
      );
    } finally {
      _applyingSearchReplacement = false;
    }
    final replacementEnd = match.start + match.replacement.length;
    _refreshSearch(
      minimumFullOffset: findNext ? replacementEnd : match.start,
      revealCurrentAfterRefresh: true,
    );
  }

  Future<void> _replaceAllSearchMatches() async {
    if (DocumentReadOnlyScope.of(context)) return;
    final document = _controller.document;
    final options = widget.searchOptions;
    final replacement = widget.searchReplacement;
    final preview = await _replacementWorker.previewText(
      source: document.fullText,
      options: options,
      replacement: replacement,
    );
    if (!mounted ||
        DocumentReadOnlyScope.of(context) ||
        preview == null ||
        !identical(document, _controller.document) ||
        options != widget.searchOptions ||
        replacement != widget.searchReplacement ||
        preview.matches.isEmpty) {
      return;
    }
    if (preview.truncated) {
      BusyMarkToastOverlay.show(
        context,
        message: context.l10n.workspaceReplaceIssueTruncated,
        priority: BusyMarkToastPriority.high,
      );
      return;
    }
    final nextText = preview.apply();
    final selectionOffset = _controller.fullSelection.extentOffset
        .clamp(0, nextText.length)
        .toInt();
    _applyFullEditingValue(
      TextEditingValue(
        text: nextText,
        selection: TextSelection.collapsed(offset: selectionOffset),
      ),
    );
    _refreshSearch();
  }

  void _revealSearchMatch(SourceSearchMatch? initialMatch) {
    var match = initialMatch;
    if (match == null) {
      setState(() {
        _controller.setSearchResult(_searchController.result);
      });
      return;
    }
    BusyMarkEditorFocusRestoration.reveal(_focusNode);
    if (match.hidden) {
      _unfoldSourceRange(match.fullStart, match.fullEnd);
    }
    final line = _controller.document.lineIndex.lineNumberAtOffset(
      match.fullStart,
    );
    _controller.fullSelection = TextSelection(
      baseOffset: match.fullStart,
      extentOffset: match.fullEnd,
    );
    _focusNode.requestFocus();
    _controller.setSearchResult(_searchController.result);
    setState(() {});
    final source = _controller.fullText;
    final documentId = widget.documentId ?? widget.filePath;
    final options = widget.searchOptions;
    final selection = _controller.fullSelection;
    final sourceRevision = widget.searchSnapshot?.sourceRevision;
    final sessionRevision = widget.searchSnapshot?.sessionRevision;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          source != _controller.fullText ||
          documentId != (widget.documentId ?? widget.filePath) ||
          options != widget.searchOptions ||
          sourceRevision != widget.searchSnapshot?.sourceRevision ||
          sessionRevision != widget.searchSnapshot?.sessionRevision ||
          !widget.searchActive ||
          selection != _controller.fullSelection) {
        return;
      }
      _animateSearchToLine(
        line,
        () =>
            mounted &&
            source == _controller.fullText &&
            documentId == (widget.documentId ?? widget.filePath) &&
            options == widget.searchOptions &&
            sourceRevision == widget.searchSnapshot?.sourceRevision &&
            sessionRevision == widget.searchSnapshot?.sessionRevision &&
            selection == _controller.fullSelection,
      );
    });
  }

  void _animateSearchToLine(int line, bool Function() current) {
    if (!_scrollController.hasClients || !current()) return;
    unawaited(
      _scrollController
          .animateTo(
            _scrollOffsetForLine(line),
            duration: BusyMarkMotion.scroll,
            curve: Curves.easeOutCubic,
          )
          .then((_) {
            if (current()) _ensureSearchCaretVisible();
          }),
    );
  }

  void _ensureSearchCaretVisible() {
    if (!mounted || !_scrollController.hasClients) return;
    final root = _sourceEditorKey.currentContext?.findRenderObject();
    final editable = root == null ? null : _findSourceRenderEditable(root);
    if (editable == null || !_controller.selection.isValid) return;
    final caret = editable.getLocalRectForCaret(
      TextPosition(offset: _controller.selection.extentOffset),
    );
    final position = _scrollController.position;
    const margin = BusyMarkSpacing.sm;
    final height = math.min(editable.size.height, position.viewportDimension);
    var topMargin = margin;
    final panel = _searchPanelKey.currentContext?.findRenderObject();
    if (panel is RenderBox && panel.hasSize) {
      final panelBounds =
          editable.globalToLocal(panel.localToGlobal(Offset.zero)) & panel.size;
      if (caret.right > panelBounds.left && caret.left < panelBounds.right) {
        topMargin = math.max(
          margin,
          math.min(panelBounds.bottom + margin, height - caret.height - margin),
        );
      }
    }
    final delta = caret.top < topMargin
        ? caret.top - topMargin
        : caret.bottom > height - margin
        ? caret.bottom - height + margin
        : 0.0;
    if (delta != 0) {
      position.jumpTo(
        (position.pixels + delta).clamp(0.0, position.maxScrollExtent),
      );
    }
  }

  void _recomputeFoldRegions({bool resetCollapsed = false}) {
    final next = _controller.sourceFeaturesDegraded
        ? const <SourceFoldRegion>[]
        : sourceFoldRegions(_controller.fullText, _controller.language);
    final validKeys = {for (final region in next) region.key};
    if (resetCollapsed) {
      _foldedRegionKeys.clear();
    } else {
      final preservedKeys = {
        for (final region in _controller.foldedRegions)
          if (validKeys.contains(region.key)) region.key,
      };
      if (preservedKeys.isNotEmpty) {
        _foldedRegionKeys
          ..clear()
          ..addAll(preservedKeys);
      } else {
        _foldedRegionKeys.removeWhere((key) => !validKeys.contains(key));
      }
    }
    _foldRegions = next;
    _applyFoldedRegions();
  }

  void _applyFoldedRegions() {
    _controller.setFoldedRegions([
      for (final region in _foldRegions)
        if (_foldedRegionKeys.contains(region.key)) region,
    ]);
  }

  void _toggleFold(SourceFoldRegion region) {
    setState(() {
      if (_foldedRegionKeys.contains(region.key)) {
        _foldedRegionKeys.remove(region.key);
      } else {
        _foldedRegionKeys.add(region.key);
      }
      _applyFoldedRegions();
      _refreshSearch(currentIndex: _searchController.result.currentMatchIndex);
    });
    _publishSessionState();
  }

  void _unfoldSourceLine(int line) {
    final region = collapsedRegionContainingLine(
      _controller.fullText,
      _controller.language,
      _foldedRegionKeys,
      line,
    );
    if (region == null) {
      return;
    }
    setState(() {
      _foldedRegionKeys.remove(region.key);
      _applyFoldedRegions();
      _refreshSearch(currentIndex: _searchController.result.currentMatchIndex);
    });
  }

  void _unfoldSourceRange(int start, int end) {
    final before = _foldedRegionKeys.length;
    _foldedRegionKeys.removeWhere((key) {
      return _controller.foldedRegions.any((region) {
        if (region.key != key) {
          return false;
        }
        return region.hiddenStartOffset <= end &&
            start <= region.hiddenEndOffset;
      });
    });
    if (_foldedRegionKeys.length == before) {
      return;
    }
    setState(() {
      _applyFoldedRegions();
      _refreshSearch(currentIndex: _searchController.result.currentMatchIndex);
    });
  }

  bool _handleSourceChanged({
    _SourceEditOrigin origin = _SourceEditOrigin.userTyping,
  }) {
    if (DocumentReadOnlyScope.of(context)) {
      _controller.setFullText(widget.text);
      return false;
    }
    final live = widget.readEditBase?.call();
    if (live?.sameDocumentVersion(_editBase) == true) {
      if (!identical(live!.history, _editBase.history)) {
        _continuousSourceEdit = null;
      }
      _editBase = live;
    }
    if (widget.readEditBase != null && live != _editBase) {
      if (live != null) {
        _editBase = live;
        _applyOwnedUndoValue(
          TextEditingValue(
            text: live.source,
            selection:
                widget.readSelection?.call() ??
                TextSelection.collapsed(
                  offset: _controller.fullSelection.extentOffset.clamp(
                    0,
                    live.source.length,
                  ),
                ),
          ),
        );
      }
      return false;
    }
    _replacementWorker.cancel();
    // Sidebar offsets belong to the pre-edit document. Once the user edits,
    // resume normal search on the new text instead of awaiting the old range.
    _requestedSearchRange = null;
    _searchNavigationFailed = false;
    final visibleEdit = _controller.lastVisibleEdit;
    final selection = _controller.fullSelection;
    final previousSelection =
        _controller.lastFullSelectionBeforeEdit ?? selection;
    final undoGroup =
        origin == _SourceEditOrigin.paste ||
            origin == _SourceEditOrigin.spellingCorrection ||
            origin == _SourceEditOrigin.command
        ? null
        : _undoGroupForSourceEdit(
            visibleEdit,
            previousSelection: previousSelection,
            selection: selection,
          );
    if (origin == _SourceEditOrigin.paste ||
        origin == _SourceEditOrigin.spellingCorrection ||
        origin == _SourceEditOrigin.command) {
      _continuousSourceEdit = null;
    }
    final currentSearchIndex = _searchController.result.currentMatchIndex;
    final firstMatchIndex = _searchController.result.firstMatchIndex;
    _scheduleFoldRefresh();
    if (!_applyingSearchReplacement) {
      _refreshSearch(
        currentIndex: currentSearchIndex,
        firstMatchIndex: firstMatchIndex,
      );
    }
    final transactionalCallback = widget.onTransactionalChanged;
    if (transactionalCallback == null) {
      widget.onChanged(_controller.fullText, widget.filePath);
    } else {
      transactionalCallback(
        _controller.fullText,
        widget.filePath,
        previousSelection,
        selection,
        undoGroup,
      );
    }
    final committed = widget.readEditBase?.call();
    if (widget.readEditBase != null &&
        committed != null &&
        committed.source != _controller.fullText) {
      _editBase = committed;
      _applyOwnedUndoValue(
        TextEditingValue(
          text: committed.source,
          selection:
              widget.readSelection?.call() ??
              TextSelection.collapsed(
                offset: selection.extentOffset.clamp(
                  0,
                  committed.source.length,
                ),
              ),
        ),
      );
      return false;
    }
    _editBase =
        committed ??
        DocumentEditBase(_controller.fullText, widget.editRevision);
    if (_autocompleteSuggestions.isNotEmpty) {
      _refreshAutocomplete();
    }
    if (mounted) {
      setState(() {});
    }
    if (visibleEdit != null && visibleEdit.fullDelta < 0) {
      _scheduleContentShrinkCorrection();
    }
    _publishSessionState();
    return true;
  }

  void _scheduleContentShrinkCorrection() {
    if (_contentShrinkCorrectionScheduled) {
      return;
    }
    _contentShrinkCorrectionScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _contentShrinkCorrectionScheduled = false;
      if (!mounted || !_scrollController.hasClients) {
        return;
      }
      final position = _scrollController.position;
      final target = position.pixels
          .clamp(position.minScrollExtent, position.maxScrollExtent)
          .toDouble();
      if ((target - position.pixels).abs() > 0.5) {
        position.jumpTo(target);
      }
    });
  }

  void _scheduleFoldRefresh() {
    _foldRefreshDebounce?.cancel();
    _foldRefreshDebounce = Timer(const Duration(milliseconds: 100), () {
      if (!mounted) {
        return;
      }
      setState(_recomputeFoldRegions);
      _publishSessionState();
    });
  }

  void _showAutocomplete() {
    final suggestions = _autocompleteProvider.suggestions(
      document: _controller.document,
      fullOffset: _controller.fullSelection.extentOffset,
      context: widget.autocompleteContext,
      limit: 12,
    );
    setState(() {
      _autocompleteSuggestions = suggestions;
      _autocompleteSelection = 0;
    });
  }

  void _refreshAutocomplete() {
    final suggestions = _autocompleteProvider.suggestions(
      document: _controller.document,
      fullOffset: _controller.fullSelection.extentOffset,
      context: widget.autocompleteContext,
      limit: 12,
    );
    setState(() {
      _autocompleteSuggestions = suggestions;
      _autocompleteSelection = suggestions.isEmpty
          ? 0
          : _autocompleteSelection.clamp(0, suggestions.length - 1);
    });
  }

  void _moveAutocompleteSelection(int delta) {
    setState(() {
      _autocompleteSelection =
          (_autocompleteSelection + delta) % _autocompleteSuggestions.length;
    });
  }

  void _closeAutocomplete() {
    if (_autocompleteSuggestions.isEmpty) {
      return;
    }
    setState(() {
      _autocompleteSuggestions = const [];
      _autocompleteSelection = 0;
    });
  }

  void _applyAutocomplete(SourceAutocompleteSuggestion suggestion) {
    final value = _fullEditingValue();
    final offset = value.selection.extentOffset.clamp(0, value.text.length);
    final range = sourceAutocompleteReplacementRange(value.text, offset);
    final nextText = value.text.replaceRange(
      range.start,
      range.end,
      suggestion.insertText,
    );
    final nextOffset = range.start + suggestion.insertText.length;
    _autocompleteSuggestions = const [];
    _autocompleteSelection = 0;
    _applyFullEditingValue(
      TextEditingValue(
        text: nextText,
        selection: TextSelection.collapsed(offset: nextOffset),
      ),
    );
  }

  void _restoreSessionState() {
    final request = Object();
    _sessionRestoreRequest = request;
    final validKeys = {for (final region in _foldRegions) region.key};
    _foldedRegionKeys
      ..clear()
      ..addAll(widget.initialFoldedRegionKeys.where(validKeys.contains));
    _applyFoldedRegions();
    final selection = widget.initialSelection;
    if (selection != null) {
      _controller.fullSelection = TextSelection(
        baseOffset: selection.baseOffset
            .clamp(0, _controller.fullText.length)
            .toInt(),
        extentOffset: selection.extentOffset
            .clamp(0, _controller.fullText.length)
            .toInt(),
      );
    }
    final documentId = _lastPath;
    final controller = _controller;
    final value = controller.value;
    final source = controller.fullText;
    final offset = widget.initialScrollOffset;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          !identical(request, _sessionRestoreRequest) ||
          documentId != _lastPath ||
          !identical(controller, _controller) ||
          controller.fullText != source ||
          controller.selection != value.selection ||
          !_scrollController.hasClients) {
        return;
      }
      _sessionRestoreRequest = null;
      _scrollController.jumpTo(
        offset.clamp(0, _scrollController.position.maxScrollExtent).toDouble(),
      );
    });
  }

  void _publishSessionState() {
    if (_suppressSessionPublication) {
      return;
    }
    final snapshot = _sourceSessionSnapshot();
    if (snapshot.sameAs(_lastPublishedSession)) {
      return;
    }
    _lastPublishedSession = snapshot;
    widget.onSessionChanged?.call(
      snapshot.selection,
      snapshot.scrollOffset,
      snapshot.foldedRegionKeys,
    );
  }

  void _scheduleSessionPublication() {
    if (_scrollController.hasClients &&
        _scrollController.position.userScrollDirection !=
            ScrollDirection.idle) {
      _sessionRestoreRequest = null;
    }
    if (_suppressSessionPublication || _sessionPublicationScheduled) {
      return;
    }
    _sessionPublicationScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _sessionPublicationScheduled = false;
      if (mounted) {
        _publishSessionState();
      }
    });
  }

  _SourceSessionSnapshot _sourceSessionSnapshot() {
    return _SourceSessionSnapshot(
      selection: _controller.fullSelection,
      scrollOffset: _scrollController.hasClients ? _scrollController.offset : 0,
      foldedRegionKeys: Set.unmodifiable(_foldedRegionKeys),
    );
  }

  bool _suppressSessionPublication = false;

  void _withoutSessionPublication(VoidCallback callback) {
    final wasSuppressed = _suppressSessionPublication;
    _suppressSessionPublication = true;
    try {
      callback();
    } finally {
      _suppressSessionPublication = wasSuppressed;
    }
  }

  TextEditingValue _fullEditingValue() {
    return TextEditingValue(
      text: _controller.fullText,
      selection: _controller.fullSelection,
      composing: _controller.fullComposing,
    );
  }

  bool get _hasActiveComposition {
    final value = _controller.value;
    final composing = value.composing;
    return composing.isValid &&
        composing.isNormalized &&
        !composing.isCollapsed &&
        composing.end <= value.text.length;
  }

  bool _applyFullEditingValue(
    TextEditingValue value, {
    _SourceEditOrigin origin = _SourceEditOrigin.command,
  }) {
    BusyMarkEditorFocusRestoration.reveal(_focusNode);
    _controller.setFullEditingValue(value);
    _focusNode.requestFocus();
    return _handleSourceChanged(origin: origin);
  }

  void _performDocumentHistory({required bool redo}) {
    if (_hasActiveComposition || DocumentReadOnlyScope.of(context)) return;
    final value = (redo ? widget.onRedo : widget.onUndo)?.call();
    if (value != null) {
      _applyOwnedUndoValue(value);
      _editBase =
          widget.readEditBase?.call() ??
          DocumentEditBase(value.text, widget.editRevision);
    }
  }

  void _applyOwnedUndoValue(TextEditingValue value) {
    _continuousSourceEdit = null;
    _controller.setFullEditingValue(value);
    _recomputeFoldRegions();
    _refreshSearch();
    setState(() {});
  }

  String? _undoGroupForSourceEdit(
    SourceVisibleEdit? edit, {
    required TextSelection previousSelection,
    required TextSelection selection,
  }) {
    if (edit == null ||
        !previousSelection.isValid ||
        !previousSelection.isCollapsed ||
        !selection.isValid ||
        !selection.isCollapsed) {
      _continuousSourceEdit = null;
      return null;
    }
    final currentText = _controller.fullText;
    final oldText = currentText.replaceRange(
      edit.fullStart,
      edit.fullStart + edit.replacement.length,
      edit.replacedFullText,
    );
    final kind = documentSimpleEditKind(
      before: oldText,
      after: currentText,
      previousSelection: previousSelection,
      selection: selection,
    );
    if (kind == null) {
      _continuousSourceEdit = null;
      return null;
    }
    final previous = _continuousSourceEdit;
    final continuous =
        previous != null &&
        previous.kind == kind &&
        previous.newText == oldText &&
        previous.selection == previousSelection;
    final group = _undoGrouping.next(
      owner: 'source-${widget.documentId ?? widget.filePath ?? 'document'}',
      continues: continuous,
      size: 1,
    );
    _continuousSourceEdit = _ContinuousSourceEdit(
      kind: kind,
      newText: currentText,
      selection: selection,
      group: group,
    );
    return group;
  }

  void _applyShortcutAction(BusyMarkEditorShortcutAction action) {
    switch (action) {
      case BusyMarkEditorShortcutAction.refineWithAi:
        unawaited(_runAiEdit());
        break;
      case BusyMarkEditorShortcutAction.copyPlainText:
        unawaited(_copyOrCutSource(cut: false));
        break;
      case BusyMarkEditorShortcutAction.bold:
        _applyInlineCommand(SourceInlineCommand.bold);
        break;
      case BusyMarkEditorShortcutAction.italic:
        _applyInlineCommand(SourceInlineCommand.italic);
        break;
      case BusyMarkEditorShortcutAction.underline:
        _applyInlineCommand(SourceInlineCommand.underline);
        break;
      case BusyMarkEditorShortcutAction.strikethrough:
        _applyInlineCommand(SourceInlineCommand.strikethrough);
        break;
      case BusyMarkEditorShortcutAction.inlineCode:
        _applyInlineCommand(SourceInlineCommand.code);
        break;
      case BusyMarkEditorShortcutAction.link:
        _applyInlineCommand(SourceInlineCommand.link);
        break;
      case BusyMarkEditorShortcutAction.paragraph:
        _applyBlockCommand(SourceBlockCommand.paragraph);
        break;
      case BusyMarkEditorShortcutAction.heading1:
        _applyBlockCommand(SourceBlockCommand.heading1);
        break;
      case BusyMarkEditorShortcutAction.heading2:
        _applyBlockCommand(SourceBlockCommand.heading2);
        break;
      case BusyMarkEditorShortcutAction.heading3:
        _applyBlockCommand(SourceBlockCommand.heading3);
        break;
      case BusyMarkEditorShortcutAction.heading4:
        _applyBlockCommand(SourceBlockCommand.heading4);
        break;
      case BusyMarkEditorShortcutAction.heading5:
        _applyBlockCommand(SourceBlockCommand.heading5);
        break;
      case BusyMarkEditorShortcutAction.heading6:
        _applyBlockCommand(SourceBlockCommand.heading6);
        break;
      case BusyMarkEditorShortcutAction.orderedList:
        _applyBlockCommand(SourceBlockCommand.orderedList);
        break;
      case BusyMarkEditorShortcutAction.unorderedList:
        _applyBlockCommand(SourceBlockCommand.unorderedList);
        break;
      case BusyMarkEditorShortcutAction.taskList:
        _applyBlockCommand(SourceBlockCommand.taskList);
        break;
      case BusyMarkEditorShortcutAction.toggleTask:
        _applyFullEditingValue(
          SourceCommands.toggleTaskChecked(_fullEditingValue()),
        );
        break;
      case BusyMarkEditorShortcutAction.indent:
        _indentSelection();
        break;
      case BusyMarkEditorShortcutAction.outdent:
        _outdentSelection();
        break;
      case BusyMarkEditorShortcutAction.blockquote:
        _applyFullEditingValue(
          SourceCommands.applyLinePrefix(_fullEditingValue(), '> '),
        );
        break;
      case BusyMarkEditorShortcutAction.codeBlock:
        _insertCodeBlock();
        break;
      case BusyMarkEditorShortcutAction.codeBlockLanguage:
        _insertCodeBlock(language: 'language');
        break;
      case BusyMarkEditorShortcutAction.image:
        _applyFullEditingValue(
          SourceCommands.insertImage(
            _fullEditingValue(),
            block: true,
            altPlaceholder: context.l10n.editorPlaceholderAltText,
          ),
        );
        break;
      case BusyMarkEditorShortcutAction.inlineImage:
        _applyFullEditingValue(
          SourceCommands.insertImage(
            _fullEditingValue(),
            block: false,
            altPlaceholder: context.l10n.editorPlaceholderAltText,
          ),
        );
        break;
      case BusyMarkEditorShortcutAction.table:
        _applyFullEditingValue(
          SourceCommands.insertTable(
            _fullEditingValue(),
            headerTextForColumn: context.l10n.tableHeaderNumber,
            cellText: context.l10n.tableCellDefault,
          ),
        );
        break;
      case BusyMarkEditorShortcutAction.htmlBlock:
        _applyFullEditingValue(
          SourceCommands.insertHtmlBlock(
            _fullEditingValue(),
            defaultContent: context.l10n.htmlContentDefault,
          ),
        );
        break;
      case BusyMarkEditorShortcutAction.thematicBreak:
        _applyFullEditingValue(
          SourceCommands.insertBlock(_fullEditingValue(), '\n---\n'),
        );
        break;
      case BusyMarkEditorShortcutAction.hardLineBreak:
        _applyFullEditingValue(
          SourceCommands.insertBlock(_fullEditingValue(), '  \n'),
        );
        break;
    }
  }

  _SourceClipboardOperationTarget _captureClipboardTarget() =>
      _SourceClipboardOperationTarget(
        documentId: widget.documentId ?? widget.filePath ?? '',
        filePath: widget.filePath,
        language: widget.language,
        format: _documentFormat,
        markdownMode: _destinationMarkdownMode,
        text: _controller.fullText,
        selection: _controller.fullSelection,
        composing: _controller.fullComposing,
        epoch: _editingEpoch,
        base: _editBase,
      );

  bool _isClipboardTargetCurrent(_SourceClipboardOperationTarget target) {
    final live = widget.readEditBase == null
        ? _editBase
        : widget.readEditBase!.call();
    return mounted &&
        !_clipboardReadOnly &&
        identical(target.epoch, _editingEpoch) &&
        live != null &&
        target.base.sameDocumentVersion(live) &&
        target.documentId == (widget.documentId ?? widget.filePath ?? '') &&
        target.filePath == widget.filePath &&
        target.language == widget.language &&
        target.format == _documentFormat &&
        target.markdownMode == _destinationMarkdownMode &&
        target.text == _controller.fullText &&
        target.selection == _controller.fullSelection &&
        target.composing == _controller.fullComposing &&
        !_hasActiveComposition;
  }

  SourcePasteDocumentSnapshot _sourcePasteSnapshot(
    _SourceClipboardOperationTarget target,
  ) => SourcePasteDocumentSnapshot(
    expectedSource: target.text,
    selection: target.selection,
    format: target.format,
    markdownMode: target.markdownMode,
    filePath: target.filePath,
  );

  Future<RichClipboardData> _captureSourceAudio(
    _SourceClipboardOperationTarget target,
    String selected,
    BusyMarkClipboardOrigin origin,
    int start,
    int end,
  ) async {
    final plain = RichClipboardData(
      text: selected,
      sourceText: selected,
      origin: origin,
    );
    if (target.format != SourceDocumentFormat.markdown ||
        !selected.toLowerCase().contains('<audio')) {
      return plain;
    }
    final filePath = widget.filePath;
    if (filePath == null) return plain;
    final media = DocumentMediaScope.of(context);
    final workspaceRoot = widget.workspaceRoot ?? p.dirname(filePath);
    final access = DocumentAudioScope.fileAccessOf(context);
    final document = const MarkdownParser()
        .parse(
          filePath: filePath,
          source: target.text,
          mode: target.markdownMode,
          validateLocalReferences: false,
        )
        .busyDocument;
    final authorized = <String>{};
    void collect(BusyAudio? audio) {
      if (audio == null) return;
      final span = audio.sourceSpan;
      if (span != null && span.startOffset >= start && span.endOffset <= end) {
        authorized.addAll(authoredAudioClipboardReferences(audio));
      }
    }

    void inline(BusyInline value) {
      collect(value.audio);
      value.children.forEach(inline);
    }

    void block(BusyBlock value) {
      collect(value.audio);
      value.inlines.forEach(inline);
      value.children.forEach(block);
    }

    document.blocks.forEach(block);
    if (authorized.isEmpty) return plain;
    final parsed = const MarkdownParser()
        .parse(
          filePath: filePath,
          source: selected,
          mode: target.markdownMode,
          validateLocalReferences: false,
        )
        .busyDocument;
    final blocks = [
      for (final block in parsed.blocks)
        BusyWysiwygStyledBlock(
          kind: block.kind,
          text: block.plainText,
          ranges: const [],
          attributes: block.attributes,
          completeBlock: block,
        ),
    ];
    final fragment = WysiwygClipboardFragment(
      blocks: blocks,
      mode: target.markdownMode,
      sourcePath: filePath,
    );
    final destinations = fragment.audioReferences;
    if (destinations.isEmpty || !authorized.containsAll(destinations)) {
      return plain;
    }
    final paths = <String, String>{};
    final bytes = <String, Uint8List>{};
    var remaining = maxRichClipboardOwnershipBytes;
    var complete = true;
    for (final destination in destinations) {
      final uri = Uri.tryParse(destination);
      if (uri?.hasAuthority == true ||
          uri?.scheme == 'http' ||
          uri?.scheme == 'https') {
        continue;
      }
      try {
        final path = media != null
            ? await media.resolve(busyMarkAudioResourcePath(destination))
            : await resolveDocumentAudioPath(
                destination,
                documentPath: filePath,
                rootPath: workspaceRoot,
                access: access,
              );
        if (path == null || paths.length >= maxClipboardFragmentMediaPaths) {
          complete = false;
          continue;
        }
        final file = File(path);
        if (media == null) {
          if (await AudioAssetFormat.inspectReference(file) == null) {
            complete = false;
            continue;
          }
          // A local reference can survive independently of the bounded bytes
          // retained for transfers to attachment-backed notes.
          paths[destination] = path;
        }
        final length = await file.length();
        if (length <= 0 || length > remaining) {
          if (media != null) complete = false;
          continue;
        }
        final handle = await file.open();
        try {
          final captured = await handle.read(length + 1);
          if (captured.length != length) {
            if (media != null) complete = false;
            continue;
          }
          paths[destination] = path;
          bytes[destination] = captured;
          remaining -= length;
        } finally {
          await handle.close();
        }
      } on IOException {
        complete = false;
      } on FormatException {
        complete = false;
      }
    }
    final model = WysiwygClipboardFragment(
      blocks: blocks,
      mode: target.markdownMode,
      sourcePath: filePath,
      mediaPaths: paths,
    );
    return RichClipboardData(
      text: selected,
      sourceText: selected,
      origin: origin,
      richFragment: model.encode(),
      mediaBytes: bytes,
      mediaComplete: complete,
    );
  }

  Future<bool> _copyOrCutSource({required bool cut}) async {
    if (_hasActiveComposition) return false;
    final target = _captureClipboardTarget();
    final selection = target.selection;
    if (!selection.isValid || selection.isCollapsed) return false;
    final start = selection.start.clamp(0, target.text.length).toInt();
    final end = selection.end.clamp(start, target.text.length).toInt();
    final selected = target.text.substring(start, end);
    final origin = _clipboardOrigin;
    final data = await _captureSourceAudio(
      target,
      selected,
      origin,
      start,
      end,
    );
    if (!mounted) return false;
    final success = await _clipboard.write(data);
    if (!success) {
      if (mounted) {
        BusyMarkToastOverlay.show(
          context,
          message: context.l10n.clipboardCopyFailed,
        );
      }
      return false;
    }
    widget.onClipboardCaptured?.call(
      BusyMarkClipboardCapture(
        kind: data.richFragment == null
            ? BusyMarkClipboardContentKind.text
            : BusyMarkClipboardContentKind.richText,
        text: selected,
        sourceText: selected,
        richFragment: data.richFragment,
        mediaBytes: data.mediaBytes,
        mediaComplete: data.mediaComplete,
        origin: origin,
      ),
    );
    if (cut && data.mediaComplete && _isClipboardTargetCurrent(target)) {
      _applyFullEditingValue(
        TextEditingValue(
          text: target.text.replaceRange(start, end, ''),
          selection: TextSelection.collapsed(offset: start),
        ),
      );
    }
    return true;
  }

  Future<ClipboardPasteResult> _pasteFromSystemClipboard(
    BusyMarkPasteMode mode,
  ) async {
    if (_clipboardReadOnly) return ClipboardPasteResult.unavailable;
    if (_hasActiveComposition) return ClipboardPasteResult.staleTarget;
    final onCaptured = widget.onClipboardCaptured;
    final target = _captureClipboardTarget();
    final data = await _clipboard.read(
      plainTextOnly: mode == BusyMarkPasteMode.plainText,
    );
    if (!_isClipboardTargetCurrent(target)) {
      return ClipboardPasteResult.staleTarget;
    }
    final snapshot = BusyMarkClipboardSnapshot.fromSystem(data);
    final outcome = await _pasteClipboardSnapshot(
      snapshot,
      mode: mode,
      target: target,
      systemIdentity: data,
    );
    if (outcome.result == ClipboardPasteResult.inserted && snapshot.external) {
      onCaptured?.call(
        outcome.capture ?? busyMarkClipboardCaptureFromSnapshot(snapshot),
      );
    }
    return outcome.result;
  }

  Future<BusyMarkEditorTextPasteAvailability>
  _readContextMenuPasteAvailability() async {
    if (_clipboardReadOnly || _hasActiveComposition) {
      return BusyMarkEditorTextPasteAvailability.unavailable;
    }
    final target = _captureClipboardTarget();
    final first = await _clipboard.read();
    if (!_isClipboardTargetCurrent(target)) {
      return BusyMarkEditorTextPasteAvailability.unavailable;
    }
    final snapshot = BusyMarkClipboardSnapshot.fromSystem(first);
    final destination = switch (target.format) {
      SourceDocumentFormat.markdown => BusyMarkPasteDestination.markdownSource,
      SourceDocumentFormat.writersideXmlTopic =>
        BusyMarkPasteDestination.writersideXmlSource,
      SourceDocumentFormat.genericXml =>
        BusyMarkPasteDestination.genericXmlSource,
      SourceDocumentFormat.plainText => BusyMarkPasteDestination.plainSource,
    };
    const resolver = BusyMarkClipboardPasteResolver();
    final plainText = resolver
        .resolve(
          snapshot: snapshot,
          mode: BusyMarkPasteMode.plainText,
          destination: destination,
          markdownMode: target.markdownMode,
        )
        .candidates
        .isNotEmpty;
    final normalPlan = resolver.resolve(
      snapshot: snapshot,
      mode: BusyMarkPasteMode.normal,
      destination: destination,
      markdownMode: target.markdownMode,
    );
    var normal = false;
    var inspectNativeImage = false;
    candidates:
    for (final candidate in normalPlan.candidates) {
      if (candidate is BusyMarkStructuredPasteCandidate) {
        final preparation = _pasteEngine.prepareStructured(
          target: _sourcePasteSnapshot(target),
          fragment: candidate.fragment,
        );
        if (preparation is SourcePasteStop) break candidates;
        if (preparation is SourcePasteTryNext) continue;
        if (!_structuredMediaCanBePrepared(snapshot, candidate.fragment)) {
          continue;
        }
        normal = true;
        break candidates;
      }
      if (candidate is BusyMarkImagePasteCandidate) {
        normal = _canPasteMediaBytes(
          candidate.bytes,
          candidate.displayName ?? 'clipboard-image.png',
        );
        if (normal) break candidates;
        continue;
      }
      if (candidate is BusyMarkNativeImagePasteCandidate) {
        inspectNativeImage = true;
        break candidates;
      }
      normal = true;
      break candidates;
    }
    if (!normal && inspectNativeImage) {
      final (:files, :png, :audio) = await _readNativeClipboardAsset(
        target.format,
      );
      if (!_isClipboardTargetCurrent(target)) {
        return BusyMarkEditorTextPasteAvailability.unavailable;
      }
      final second = await _clipboard.read();
      if (!_isClipboardTargetCurrent(target)) {
        return BusyMarkEditorTextPasteAvailability.unavailable;
      }
      normal =
          first.sameExternalIdentity(second) &&
          (files.isNotEmpty ||
              (png != null && png.isNotEmpty) ||
              (audio != null && AudioAssetFormat.identify(audio) != null));
    }
    return BusyMarkEditorTextPasteAvailability(
      normal: normal,
      plainText: plainText,
    );
  }

  bool _structuredMediaCanBePrepared(
    BusyMarkClipboardSnapshot snapshot,
    WysiwygClipboardFragment fragment,
  ) {
    final audio = fragment.audioReferences;
    if (audio.isNotEmpty && !_formatSupportsAudio(_documentFormat)) {
      return false;
    }
    if (fragment.mediaPaths.isEmpty) return true;
    return snapshot.mediaComplete &&
        fragment.mediaPaths.entries.every((entry) {
          final bytes = snapshot.mediaBytes[entry.key];
          final service = widget.assetIngestionService;
          if (audio.contains(entry.key)) {
            return _trustedClipboardAudioPath(
                      snapshot,
                      fragment,
                      entry.value,
                    ) !=
                    null ||
                (bytes != null && service.canIngestAudioBytes(bytes));
          }
          return bytes != null &&
              service.canIngestMediaBytes(
                bytes: bytes,
                suggestedFileName: p.basename(entry.value),
              );
        });
  }

  String? _trustedClipboardAudioPath(
    BusyMarkClipboardSnapshot snapshot,
    WysiwygClipboardFragment fragment,
    String path,
  ) =>
      snapshot.sessionOwned &&
          p.isAbsolute(fragment.sourcePath) &&
          p.isAbsolute(path)
      ? path
      : null;

  Future<ClipboardPasteResult> _pasteHistoryPayload(
    BusyMarkClipboardPayload payload, {
    required BusyMarkPasteMode mode,
  }) async {
    if (_clipboardReadOnly) return ClipboardPasteResult.unavailable;
    if (_hasActiveComposition) {
      return ClipboardPasteResult.staleTarget;
    }
    final onCaptured = widget.onClipboardCaptured;
    final target = _captureClipboardTarget();
    final outcome = await _pasteClipboardSnapshot(
      BusyMarkClipboardSnapshot.fromPayload(payload),
      mode: mode,
      target: target,
    );
    if (outcome.result == ClipboardPasteResult.inserted && payload.external) {
      onCaptured?.call(
        outcome.capture ??
            busyMarkClipboardCaptureFromSnapshot(
              BusyMarkClipboardSnapshot.fromPayload(payload),
            ),
      );
    }
    return outcome.result;
  }

  Future<({ClipboardPasteResult result, BusyMarkClipboardCapture? capture})>
  _pasteClipboardSnapshot(
    BusyMarkClipboardSnapshot snapshot, {
    required BusyMarkPasteMode mode,
    required _SourceClipboardOperationTarget target,
    RichClipboardData? systemIdentity,
  }) async {
    final destination = switch (target.format) {
      SourceDocumentFormat.markdown => BusyMarkPasteDestination.markdownSource,
      SourceDocumentFormat.writersideXmlTopic =>
        BusyMarkPasteDestination.writersideXmlSource,
      SourceDocumentFormat.genericXml =>
        BusyMarkPasteDestination.genericXmlSource,
      SourceDocumentFormat.plainText => BusyMarkPasteDestination.plainSource,
    };
    final plan = const BusyMarkClipboardPasteResolver().resolve(
      snapshot: snapshot,
      mode: mode,
      destination: destination,
      markdownMode: target.markdownMode,
    );
    if (plan.isEmpty) {
      return (result: ClipboardPasteResult.unsupported, capture: null);
    }
    for (final candidate in plan.candidates) {
      if (!_isClipboardTargetCurrent(target)) {
        return (result: ClipboardPasteResult.staleTarget, capture: null);
      }
      if (candidate is BusyMarkStructuredPasteCandidate) {
        final decoded = candidate.fragment;
        if (!_formatSupportsAudio(target.format) &&
            decoded.audioReferences.isNotEmpty) {
          continue;
        }
        final audioReferences = decoded.audioReferences;
        final hasAudioMedia = decoded.mediaPaths.keys.any(
          audioReferences.contains,
        );
        if (decoded.mediaPaths.isNotEmpty && !snapshot.mediaComplete) {
          if (audioReferences.isNotEmpty) {
            return (result: ClipboardPasteResult.unsupported, capture: null);
          }
          continue;
        }
        if (hasAudioMedia && _audioPasteNeedsDocumentPath) {
          final saved = await _saveAudioPasteTarget(target);
          if (saved == null) {
            return (result: ClipboardPasteResult.cancelled, capture: null);
          }
          target = saved;
        }
        var fragment = decoded.rebase(target.filePath ?? '');
        var assets = const <IngestedAsset>[];
        final service = widget.assetIngestionService;
        if (decoded.mediaPaths.isNotEmpty) {
          final prepared = await _prepareRetainedClipboardMedia(
            decoded,
            snapshot,
            target,
            service,
          );
          if (prepared == null) {
            if (!_isClipboardTargetCurrent(target)) {
              return (result: ClipboardPasteResult.staleTarget, capture: null);
            }
            if (hasAudioMedia) {
              return (result: ClipboardPasteResult.cancelled, capture: null);
            }
            continue;
          }
          fragment = prepared.fragment;
          assets = prepared.assets;
        }
        final preparation = _pasteEngine.prepareStructured(
          target: _sourcePasteSnapshot(target),
          fragment: fragment,
        );
        if (preparation is SourcePasteTryNext) {
          await _deleteUncommittedClipboardAssets(assets, service: service);
          continue;
        }
        if (preparation is SourcePasteStop) {
          await _deleteUncommittedClipboardAssets(assets, service: service);
          return (result: ClipboardPasteResult.unsupported, capture: null);
        }
        final edit = (preparation as SourcePasteReady).edit;
        final result = _insertClipboardText(
          target,
          edit.replacement,
          replacementStart: edit.start,
          replacementEnd: edit.end,
          resultingSelectionOffset: edit.caretOffset,
        );
        if (result != ClipboardPasteResult.inserted) {
          await _deleteUncommittedClipboardAssets(assets, service: service);
        }
        if (result == ClipboardPasteResult.inserted) {
          await _finalizeInsertedAssets(assets, service: service);
          return (result: result, capture: null);
        }
        return (result: result, capture: null);
      }
      if (candidate is BusyMarkImagePasteCandidate) {
        final audio = AudioAssetFormat.identify(candidate.bytes);
        final result = audio != null && _formatSupportsAudio(target.format)
            ? await _pasteAudioBytes(
                candidate.bytes,
                candidate.displayName ?? 'recording.${audio.extension}',
                target,
              )
            : await _pasteImageBytes(
                candidate.bytes,
                suggestedFileName:
                    candidate.displayName ?? 'clipboard-image.png',
                target: target,
              );
        if (result == ClipboardPasteResult.inserted) {
          return (result: result, capture: null);
        }
        if (result == ClipboardPasteResult.staleTarget ||
            result == ClipboardPasteResult.cancelled) {
          return (result: result, capture: null);
        }
        continue;
      }
      if (candidate is BusyMarkNativeImagePasteCandidate) {
        final native = await _pasteNativeClipboardAsset(
          target,
          systemIdentity!,
        );
        return (result: native.result, capture: native.capture);
      }
      final text = switch (candidate) {
        BusyMarkPlainTextPasteCandidate(:final text) => text,
        BusyMarkSourceTextPasteCandidate(:final text) => text,
        _ => null,
      };
      if (text == null) continue;
      if (mode == BusyMarkPasteMode.normal &&
          candidate is BusyMarkPlainTextPasteCandidate &&
          _formatSupportsImages(target.format)) {
        // Some file managers provide both the local file list and a textual
        // filename. Ask the native clipboard for the file before pasting the
        // filename as text. The MIME-owned selection supplies authorization.
        if (_formatSupportsAudio(target.format) &&
            systemIdentity != null &&
            snapshot.external &&
            hasClipboardAudioFileHint(text)) {
          final input = widget.assetInputService ?? busyMarkAssetInputService;
          final files = await input.readClipboardImageFiles();
          final audio = files.where(_hasAudioExtension).firstOrNull;
          if (audio != null) {
            if (!_isClipboardTargetCurrent(target)) {
              return (result: ClipboardPasteResult.staleTarget, capture: null);
            }
            final second = await _clipboard.read();
            if (!_isClipboardTargetCurrent(target) ||
                !systemIdentity.sameExternalIdentity(second)) {
              return (result: ClipboardPasteResult.staleTarget, capture: null);
            }
            return (
              result: await _pasteImageFile(audio, target: target),
              capture: null,
            );
          }
        }
        final path = busyMarkLocalImagePathFromClipboardText(text);
        if (path != null) {
          Uint8List? retainedBytes;
          final result = await _pasteImageFile(
            path,
            target: target,
            onInserted: (value) => retainedBytes = value,
          );
          if (result == ClipboardPasteResult.inserted) {
            return (
              result: result,
              capture: retainedBytes == null
                  ? null
                  : busyMarkClipboardCaptureFromSnapshot(
                      snapshot,
                      imageBytes: retainedBytes,
                      imageMimeType: _sourceClipboardImageMimeType(path),
                      imageDisplayName: p.basename(path),
                    ),
            );
          }
          if (result == ClipboardPasteResult.staleTarget) {
            return (result: result, capture: null);
          }
        }
      }
      final result = _insertClipboardText(target, text);
      return (result: result, capture: null);
    }
    return (
      result: _isClipboardTargetCurrent(target)
          ? ClipboardPasteResult.unsupported
          : ClipboardPasteResult.staleTarget,
      capture: null,
    );
  }

  bool _formatSupportsImages(SourceDocumentFormat format) =>
      format == SourceDocumentFormat.markdown ||
      format == SourceDocumentFormat.writersideXmlTopic;

  bool _formatSupportsAudio(SourceDocumentFormat format) =>
      format == SourceDocumentFormat.markdown && widget.writersideRoot == null;

  bool get _audioPasteNeedsDocumentPath =>
      DocumentMediaScope.of(context) == null &&
      !p.isAbsolute(widget.filePath ?? '');

  Future<_SourceClipboardOperationTarget?> _saveAudioPasteTarget(
    _SourceClipboardOperationTarget captured,
  ) async {
    if (!_isClipboardTargetCurrent(captured)) return null;
    final path = await widget.saveAudioPasteDocument?.call();
    if (path == null || !mounted) return null;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return null;
    final saved = _captureClipboardTarget();
    return saved.filePath == path &&
            saved.documentId == captured.documentId &&
            saved.base.sameDocumentVersion(captured.base) &&
            saved.format == captured.format &&
            saved.markdownMode == captured.markdownMode &&
            saved.selection == captured.selection &&
            _isClipboardTargetCurrent(saved)
        ? saved
        : null;
  }

  bool _hasAudioExtension(String path) => AudioAssetFormat.extensions.contains(
    p.extension(path).toLowerCase().replaceFirst('.', ''),
  );

  Future<ClipboardPasteResult> _pasteImageFile(
    String sourcePath, {
    required _SourceClipboardOperationTarget target,
    ValueChanged<Uint8List>? onInserted,
  }) async {
    try {
      if (_formatSupportsAudio(target.format) &&
          await AudioAssetFormat.inspectReference(File(sourcePath)) != null) {
        if (!_isClipboardTargetCurrent(target)) {
          return ClipboardPasteResult.staleTarget;
        }
        return await _pasteAudioFile(sourcePath, target);
      }
      final snapshot = await widget.assetIngestionService.ingestFileSnapshot(
        sourcePath: sourcePath,
        request: _assetIngestionRequest,
        origin: AssetIngestionOrigin.clipboardImageFile,
      );
      final result = await _insertIngestedImage(snapshot.asset, target);
      if (result == ClipboardPasteResult.inserted) {
        onInserted?.call(snapshot.bytes);
      }
      return result;
    } on AssetSaveRequiredException {
      if (mounted) widget.onAssetSaveRequired?.call();
      return _isClipboardTargetCurrent(target)
          ? ClipboardPasteResult.unsupported
          : ClipboardPasteResult.staleTarget;
    } on AssetIngestionException {
      return _isClipboardTargetCurrent(target)
          ? ClipboardPasteResult.unsupported
          : ClipboardPasteResult.staleTarget;
    } on FileSystemException {
      return _isClipboardTargetCurrent(target)
          ? ClipboardPasteResult.unsupported
          : ClipboardPasteResult.staleTarget;
    }
  }

  Future<ClipboardPasteResult> _pasteAudioFile(
    String path,
    _SourceClipboardOperationTarget target,
  ) async {
    if (DocumentMediaScope.of(context) != null) {
      final service = widget.assetIngestionService;
      return _insertAudioAttachment(
        target,
        service,
        service.ingestAudioFile(
          sourcePath: path,
          request: _assetIngestionRequest,
          origin: AssetIngestionOrigin.clipboardImageFile,
        ),
      );
    }
    final document = target.filePath;
    if (document == null || !p.isAbsolute(document)) {
      final insertAfterSave = widget.onInsertUnsavedAudioFile;
      if (insertAfterSave == null) throw const AssetSaveRequiredException();
      final offset = target.selection.isValid
          ? target.selection.end
          : target.text.length;
      return await insertAfterSave(path, offset)
          ? ClipboardPasteResult.inserted
          : ClipboardPasteResult.cancelled;
    }
    final access =
        DocumentAudioScope.fileAccessOf(context) ?? AudioFileAccess();
    final relative = await access.referenceForFile(
      selectedPath: path,
      documentPath: document,
      rootPath: widget.workspaceRoot,
      remember: true,
      isCurrent: () => _isClipboardTargetCurrent(target),
    );
    if (!mounted || !_isClipboardTargetCurrent(target)) {
      return ClipboardPasteResult.staleTarget;
    }
    if (relative == null) {
      BusyMarkToastOverlay.maybeShow(
        context,
        message: context.l10n.audioCannotResolve,
      );
      return ClipboardPasteResult.unsupported;
    }
    return _insertClipboardText(
      target,
      audioReferenceMarkup(relative, localPath: true),
    );
  }

  Future<ClipboardPasteResult> _pasteAudioBytes(
    Uint8List bytes,
    String name,
    _SourceClipboardOperationTarget target,
  ) async {
    try {
      if (DocumentMediaScope.of(context) != null) {
        final service = widget.assetIngestionService;
        return await _insertAudioAttachment(
          target,
          service,
          service.ingestAudioBytes(
            bytes: bytes,
            suggestedFileName: name,
            request: _assetIngestionRequest,
            origin: AssetIngestionOrigin.clipboardImageFile,
          ),
        );
      }
      if (_audioPasteNeedsDocumentPath) {
        final saved = await _saveAudioPasteTarget(target);
        if (saved == null) return ClipboardPasteResult.cancelled;
        target = saved;
      }
      if (!mounted) return ClipboardPasteResult.staleTarget;
      final path = await saveClipboardAudioBytes(
        context,
        fileName: name,
        bytes: bytes,
        isCurrent: () => _isClipboardTargetCurrent(target),
      );
      if (!_isClipboardTargetCurrent(target)) {
        return ClipboardPasteResult.staleTarget;
      }
      if (path == null) return ClipboardPasteResult.cancelled;
      return await _pasteAudioFile(path, target);
    } on AssetSaveRequiredException {
      widget.onAssetSaveRequired?.call();
    } on AssetIngestionException {
      // Keep the clipboard result available for another paste.
    } on FileSystemException {
      if (mounted) {
        BusyMarkToastOverlay.maybeShow(
          context,
          message: context.l10n.audioCannotResolve,
        );
      }
    }
    return _isClipboardTargetCurrent(target)
        ? ClipboardPasteResult.unsupported
        : ClipboardPasteResult.staleTarget;
  }

  Future<ClipboardPasteResult> _insertAudioAttachment(
    _SourceClipboardOperationTarget target,
    AssetIngestionService service,
    Future<IngestedAsset> pending,
  ) async {
    final asset = await pending;
    final result = _insertClipboardText(
      target,
      audioReferenceMarkup(asset.markdownPath),
    );
    if (result == ClipboardPasteResult.inserted) {
      await _finalizeInsertedAssets([asset], service: service);
    } else {
      await service.rollback(asset);
    }
    return result;
  }

  bool _canPasteMediaBytes(Uint8List bytes, String name) {
    final service = widget.assetIngestionService;
    if (_formatSupportsAudio(_documentFormat) &&
        AudioAssetFormat.identify(bytes) != null) {
      return service.canIngestAudioBytes(bytes);
    }
    return service.canIngestMediaBytes(bytes: bytes, suggestedFileName: name);
  }

  Future<ClipboardPasteResult> _pasteImageBytes(
    Uint8List bytes, {
    required String suggestedFileName,
    required _SourceClipboardOperationTarget target,
  }) async {
    try {
      final asset = await widget.assetIngestionService.ingestBytes(
        bytes: bytes,
        suggestedFileName: suggestedFileName,
        request: _assetIngestionRequest,
        origin: AssetIngestionOrigin.screenshotPaste,
      );
      return await _insertIngestedImage(asset, target);
    } on AssetSaveRequiredException {
      widget.onAssetSaveRequired?.call();
      return _isClipboardTargetCurrent(target)
          ? ClipboardPasteResult.unsupported
          : ClipboardPasteResult.staleTarget;
    } on AssetIngestionException {
      return _isClipboardTargetCurrent(target)
          ? ClipboardPasteResult.unsupported
          : ClipboardPasteResult.staleTarget;
    } on FileSystemException {
      return _isClipboardTargetCurrent(target)
          ? ClipboardPasteResult.unsupported
          : ClipboardPasteResult.staleTarget;
    }
  }

  Future<ClipboardPasteResult> _insertIngestedImage(
    IngestedAsset asset,
    _SourceClipboardOperationTarget target,
  ) async {
    if (!_isClipboardTargetCurrent(target)) {
      await _deleteUncommittedClipboardAssets([asset]);
      return ClipboardPasteResult.staleTarget;
    }
    final reference = switch (target.format) {
      SourceDocumentFormat.markdown => SourceCommands.imageReference(
        alt: context.l10n.image,
        sourceReference: asset.markdownPath,
      ),
      SourceDocumentFormat.writersideXmlTopic =>
        SourceCommands.writersideImageReference(
          alt: context.l10n.image,
          sourceReference: asset.markdownPath,
        ),
      SourceDocumentFormat.genericXml || SourceDocumentFormat.plainText => null,
    };
    if (reference == null) {
      await _deleteUncommittedClipboardAssets([asset]);
      return ClipboardPasteResult.unsupported;
    }
    final result = _insertClipboardText(target, reference);
    if (result != ClipboardPasteResult.inserted) {
      await _deleteUncommittedClipboardAssets([asset]);
    } else {
      await _finalizeInsertedAssets([asset]);
    }
    return result;
  }

  Future<({ClipboardPasteResult result, BusyMarkClipboardCapture? capture})>
  _pasteNativeClipboardAsset(
    _SourceClipboardOperationTarget target,
    RichClipboardData first,
  ) async {
    final (:files, :png, :audio) = await _readNativeClipboardAsset(
      target.format,
    );
    if (!_isClipboardTargetCurrent(target)) {
      return (result: ClipboardPasteResult.staleTarget, capture: null);
    }
    final second = await _clipboard.read();
    if (!_isClipboardTargetCurrent(target) ||
        !first.sameExternalIdentity(second)) {
      return (result: ClipboardPasteResult.staleTarget, capture: null);
    }
    if (files.isNotEmpty) {
      Uint8List? bytes;
      final result = await _pasteImageFile(
        files.first,
        target: target,
        onInserted: (value) => bytes = value,
      );
      return (
        result: result,
        capture: result == ClipboardPasteResult.inserted && bytes != null
            ? busyMarkClipboardCaptureFromSnapshot(
                BusyMarkClipboardSnapshot.fromSystem(first),
                imageBytes: bytes,
                imageMimeType: _sourceClipboardImageMimeType(files.first),
                imageDisplayName: p.basename(files.first),
              )
            : null,
      );
    }
    if (png == null || png.isEmpty) {
      final format = audio == null ? null : AudioAssetFormat.identify(audio);
      if (format != null) {
        return (
          result: await _pasteAudioBytes(
            audio!,
            'recording.${format.extension}',
            target,
          ),
          capture: null,
        );
      }
      return (result: ClipboardPasteResult.unsupported, capture: null);
    }
    final name = 'screenshot-${DateTime.now().millisecondsSinceEpoch}.png';
    final result = await _pasteImageBytes(
      png,
      suggestedFileName: name,
      target: target,
    );
    return (
      result: result,
      capture: result == ClipboardPasteResult.inserted
          ? busyMarkClipboardCaptureFromSnapshot(
              BusyMarkClipboardSnapshot.fromSystem(first),
              imageBytes: png,
              imageMimeType: 'image/png',
              imageDisplayName: name,
            )
          : null,
    );
  }

  Future<({List<String> files, Uint8List? png, Uint8List? audio})>
  _readNativeClipboardAsset(SourceDocumentFormat format) async {
    final input = widget.assetInputService ?? busyMarkAssetInputService;
    final audioSupported = _formatSupportsAudio(format);
    final files = await input.readClipboardImageFiles();
    if (files.isNotEmpty) return (files: files, png: null, audio: null);
    final png = await input.readClipboardImagePng();
    final audio = (png == null || png.isEmpty) && audioSupported
        ? await input.readClipboardAudio()
        : null;
    return (files: files, png: png, audio: audio);
  }

  Future<({WysiwygClipboardFragment fragment, List<IngestedAsset> assets})?>
  _prepareRetainedClipboardMedia(
    WysiwygClipboardFragment fragment,
    BusyMarkClipboardSnapshot snapshot,
    _SourceClipboardOperationTarget target,
    AssetIngestionService service,
  ) async {
    final destinations = <String, String>{};
    final publishedAudio = <String, String>{};
    final assets = <IngestedAsset>[];
    final audio = fragment.audioReferences;
    final local = DocumentMediaScope.of(context) == null;
    final access =
        DocumentAudioScope.fileAccessOf(context) ?? AudioFileAccess();
    final request = _assetIngestionRequest;
    Future<void> rollback() =>
        _deleteUncommittedClipboardAssets(assets, service: service);
    try {
      for (final entry in fragment.mediaPaths.entries) {
        if (!mounted || !_isClipboardTargetCurrent(target)) {
          await rollback();
          return null;
        }
        final bytes = snapshot.mediaBytes[entry.key];
        final isAudio = audio.contains(entry.key);
        final sourcePath = isAudio
            ? _trustedClipboardAudioPath(snapshot, fragment, entry.value)
            : null;
        if ((bytes == null || bytes.isEmpty) && sourcePath == null) {
          await rollback();
          return null;
        }
        final resource = isAudio ? busyMarkAudioResourcePath(entry.key) : null;
        if (publishedAudio[resource] case final reference?) {
          destinations[entry.key] = reference;
          continue;
        }
        if (isAudio && local) {
          final reference = await prepareClipboardAudioReference(
            context,
            access: access,
            documentPath: target.filePath ?? '',
            sourcePath: sourcePath,
            fileName: p.basename(entry.value),
            bytes: bytes,
            isCurrent: () => _isClipboardTargetCurrent(target),
          );
          if (reference == null) {
            await rollback();
            return null;
          }
          destinations[entry.key] = reference;
          publishedAudio[resource!] = reference;
          continue;
        }
        final IngestedAsset asset;
        if (isAudio && bytes == null) {
          final canonical = await File(sourcePath!).resolveSymbolicLinks();
          if (!p.equals(canonical, sourcePath) ||
              !_isClipboardTargetCurrent(target)) {
            await rollback();
            return null;
          }
          asset = await service.ingestAudioFile(
            sourcePath: canonical,
            request: request,
            origin: AssetIngestionOrigin.clipboardImageFile,
          );
        } else {
          final ingest = isAudio
              ? service.ingestAudioBytes
              : service.ingestMediaBytes;
          asset = await ingest(
            bytes: bytes!,
            suggestedFileName: p.basename(entry.value),
            request: request,
            origin: AssetIngestionOrigin.clipboardImageFile,
          );
        }
        assets.add(asset);
        if (!_isClipboardTargetCurrent(target)) {
          await rollback();
          return null;
        }
        destinations[entry.key] = asset.markdownPath;
        if (resource != null) {
          publishedAudio[resource] = asset.markdownPath;
        }
      }
      return (
        fragment: fragment.rebase(
          target.filePath ?? '',
          mediaDestinations: destinations,
        ),
        assets: List<IngestedAsset>.unmodifiable(assets),
      );
    } on AssetSaveRequiredException {
      await rollback();
      if (mounted) widget.onAssetSaveRequired?.call();
      return null;
    } on AssetIngestionException {
      await rollback();
      return null;
    } on FileSystemException {
      await rollback();
      return null;
    }
  }

  AssetIngestionRequest get _assetIngestionRequest => AssetIngestionRequest(
    documentFilePath: widget.filePath ?? '',
    workspaceKind:
        widget.assetWorkspaceKind ??
        (widget.writersideRoot != null
            ? AssetWorkspaceKind.writerside
            : widget.workspaceRoot != null
            ? AssetWorkspaceKind.markdownWorkspace
            : AssetWorkspaceKind.standalone),
    workspaceRoot: widget.workspaceRoot,
    writersideRoot: widget.writersideRoot,
    imagesDir: widget.imagesDir,
  );

  Future<void> _deleteUncommittedClipboardAssets(
    Iterable<IngestedAsset> assets, {
    AssetIngestionService? service,
  }) async {
    await (service ?? widget.assetIngestionService).rollbackAll(assets);
  }

  Future<void> _finalizeInsertedAssets(
    Iterable<IngestedAsset> assets, {
    AssetIngestionService? service,
  }) async {
    try {
      await (service ?? widget.assetIngestionService).commitAll(assets);
      if (mounted &&
          assets.any((asset) => asset.mimeType.startsWith('audio/'))) {
        BusyMarkToastOverlay.maybeShow(
          context,
          message: context.l10n.audioNoteAttachment,
        );
      }
    } on Object catch (error) {
      // Insertion already succeeded. A stale pending record safely protects
      // the referenced file; rolling it back would corrupt document content.
      if (!mounted) return;
      BusyMarkToastOverlay.show(
        context,
        message: error is AssetIngestionException
            ? error.message
            : context.l10n.clipboardUnavailable,
        priority: BusyMarkToastPriority.high,
      );
    }
  }

  ClipboardPasteResult _insertClipboardText(
    _SourceClipboardOperationTarget target,
    String text, {
    int? replacementStart,
    int? replacementEnd,
    int? resultingSelectionOffset,
  }) {
    if (!_isClipboardTargetCurrent(target)) {
      return ClipboardPasteResult.staleTarget;
    }
    final selection = target.selection.isValid
        ? target.selection
        : TextSelection.collapsed(offset: target.text.length);
    final start = (replacementStart ?? selection.start)
        .clamp(0, target.text.length)
        .toInt();
    final end = (replacementEnd ?? selection.end)
        .clamp(start, target.text.length)
        .toInt();
    final committed = _applyFullEditingValue(
      TextEditingValue(
        text: target.text.replaceRange(start, end, text),
        selection: TextSelection.collapsed(
          offset: resultingSelectionOffset ?? start + text.length,
        ),
      ),
      origin: _SourceEditOrigin.paste,
    );
    return committed
        ? ClipboardPasteResult.inserted
        : ClipboardPasteResult.staleTarget;
  }

  BusyMarkClipboardOrigin get _clipboardOrigin {
    final path = widget.filePath;
    final documentId = widget.documentId ?? path ?? 'untitled';
    return BusyMarkClipboardOrigin(
      documentId: documentId,
      documentName: path == null || p.basename(path).isEmpty
          ? documentId
          : p.basename(path),
      documentPath: path,
    );
  }

  void _applyInlineCommand(SourceInlineCommand command) {
    if (command == SourceInlineCommand.link && widget.onChooseLink != null) {
      unawaited(_chooseLink());
      return;
    }
    _applyFullEditingValue(
      SourceCommands.applyInlineCommand(
        _fullEditingValue(),
        command,
        placeholder: command == SourceInlineCommand.code
            ? context.l10n.editorPlaceholderCode
            : context.l10n.editorPlaceholderText,
      ),
    );
  }

  Future<void> _chooseLink() async {
    if (DocumentReadOnlyScope.of(context)) return;
    final target = _fullEditingValue();
    final origin = _captureClipboardTarget();
    final path = origin.filePath;
    final destination = await widget.onChooseLink!();
    if (!mounted ||
        !_isClipboardTargetCurrent(origin) ||
        _fullEditingValue() != target ||
        destination == null ||
        DocumentReadOnlyScope.of(context) ||
        destination.href.trim().isEmpty) {
      return;
    }
    if (_documentFormat == SourceDocumentFormat.writersideXmlTopic) {
      final result = const WritersideEditingAdapter().insertSourceLink(
        filePath: path ?? '',
        source: target.text,
        start: target.selection.start,
        end: target.selection.end,
        destination: destination.href.trim(),
        origin: destination.origin,
        placeholder: context.l10n.editorPlaceholderText,
      );
      if (result != null) {
        _applyFullEditingValue(
          TextEditingValue(
            text: result,
            selection: TextSelection.collapsed(offset: target.selection.start),
          ),
        );
      }
      return;
    }
    _applyFullEditingValue(
      SourceCommands.insertLink(
        target,
        labelPlaceholder: context.l10n.editorPlaceholderText,
        destination: destination.href.trim(),
        origin: destination.origin,
      ),
    );
  }

  void _applyBlockCommand(SourceBlockCommand command) {
    _applyFullEditingValue(
      SourceCommands.applyBlockCommand(_fullEditingValue(), command),
    );
  }

  void _indentSelection() {
    _applyFullEditingValue(SourceCommands.indentSelection(_fullEditingValue()));
  }

  void _outdentSelection() {
    _applyFullEditingValue(
      SourceCommands.outdentSelection(_fullEditingValue()),
    );
  }

  void _insertCodeBlock({String language = ''}) {
    _applyFullEditingValue(
      SourceCommands.insertCodeFence(
        _fullEditingValue(),
        language: language,
        contentPlaceholder: context.l10n.editorPlaceholderCode,
      ),
    );
  }

  void _insertTab() {
    _applyFullEditingValue(SourceCommands.insertTab(_fullEditingValue()));
  }

  void _replaceController({
    required String text,
    required SourceSyntaxLanguage language,
  }) {
    _continuousSourceEdit = null;
    final previous = _controller;
    final previousFocus = _focusNode;
    _controller = BusyMarkSourceController(text: text, language: language);
    // The document-keyed field is recreated here. Its focus node must have the
    // same lifetime, so the new EditableText receives a fresh keyboard token
    // instead of inheriting focus after the old field cleared its input client.
    _focusNode = FocusNode(onKeyEvent: _handleKeyEvent);
    _editingEpoch = Object();
    _lastObservedEditingValue = _fullEditingValue();
    _lastControllerValue = _controller.value;
    _controller.addListener(_handleControllerActivity);
    _resetUndoHistory();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      previous.dispose();
      previousFocus.dispose();
    });
  }

  void _resetUndoHistory() {
    final previous = _undoController;
    _undoController = UndoHistoryController();
    previous.dispose();
  }

  TextStyle get _sourceTextStyle => TextStyle(
    fontFamily: BusyMarkTypography.monoFontFamily,
    fontFamilyFallback: BusyMarkTypography.monoFontFamilyFallback,
    fontSize: widget.editorFontSize,
    height: BusyMarkTypography.sourceEditorLineHeight,
    leadingDistribution: TextLeadingDistribution.even,
  );

  StrutStyle? _sourceStrutStyle({required bool folded}) {
    if (folded) {
      return null;
    }
    return StrutStyle.fromTextStyle(_sourceTextStyle);
  }

  double _sourceLineHeight(BuildContext context, StrutStyle? strutStyle) {
    final painter = TextPainter(
      text: TextSpan(text: ' ', style: _sourceTextStyle),
      strutStyle: strutStyle,
      textDirection: Directionality.of(context),
      textHeightBehavior: sourceTextHeightBehavior,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final metrics = painter.computeLineMetrics();
    painter.dispose();
    return metrics.isEmpty
        ? widget.editorFontSize * 1.45
        : metrics.first.height;
  }

  void _animateScrollToLine(int line) {
    if (!mounted || !_scrollController.hasClients) {
      return;
    }
    _scrollController.animateTo(
      _scrollOffsetForLine(line),
      duration: BusyMarkMotion.scroll,
      curve: Curves.easeOutCubic,
    );
  }

  void _jumpScrollToLine(int line) {
    if (!mounted || !_scrollController.hasClients) {
      return;
    }
    _scrollController.jumpTo(_scrollOffsetForLine(line));
  }

  double _scrollOffsetForLine(int line) {
    final textWidth = _textLayoutWidth();
    final strutStyle = _sourceStrutStyle(folded: _foldedRegionKeys.isNotEmpty);
    final lineHeight = _sourceLineHeight(context, strutStyle);
    final layouts = sourceLineLayoutEntries(
      context,
      controller: _controller,
      foldRegions: _foldRegions,
      collapsedRegionKeys: _foldedRegionKeys,
      textStyle: _sourceTextStyle,
      strutStyle: strutStyle,
      lineHeight: lineHeight,
      textWidth: textWidth,
    );
    final targetOffset = layouts
        .firstWhere(
          (entry) => entry.gutterLine.fullLine >= line,
          orElse: () => layouts.isEmpty
              ? const SourceLineLayoutEntry.empty()
              : layouts.last,
        )
        .top;
    return targetOffset
        .clamp(0.0, safeMaxScrollExtent(_scrollController))
        .toDouble();
  }

  double _textLayoutWidth() {
    final renderBox =
        _sourceEditorKey.currentContext?.findRenderObject() as RenderBox?;
    final editorWidth = renderBox?.size.width ?? 800;
    return math.max(
      1,
      editorWidth -
          _SourceEditorFrame.editorPaddingLeft -
          _SourceEditorFrame.editorPaddingRight,
    );
  }
}

class _SourceEditorFrame extends StatelessWidget {
  const _SourceEditorFrame({
    required this.controller,
    required this.focusNode,
    required this.scrollController,
    required this.horizontalScrollController,
    required this.wordWrap,
    required this.lineHeight,
    required this.textStyle,
    required this.strutStyle,
    required this.foldRegions,
    required this.collapsedRegionKeys,
    required this.diagnosticMarkers,
    required this.spellingAnnotations,
    required this.layoutCache,
    required this.intrinsicWidthCache,
    required this.onToggleFold,
    this.onVisibleLineChanged,
    required this.child,
  });

  static const double editorPaddingTop = BusyMarkSourceEditorMetrics.paddingTop;
  static const double editorPaddingLeft =
      BusyMarkSourceEditorMetrics.paddingLeft;
  static const double editorPaddingRight =
      BusyMarkSourceEditorMetrics.paddingRight;
  static const double _gutterWidth = BusyMarkSizes.sourceGutterWidth;

  final BusyMarkSourceEditingController controller;
  final FocusNode focusNode;
  final ScrollController scrollController;
  final ScrollController horizontalScrollController;
  final bool wordWrap;
  final double lineHeight;
  final TextStyle textStyle;
  final StrutStyle? strutStyle;
  final List<SourceFoldRegion> foldRegions;
  final Set<String> collapsedRegionKeys;
  final List<SourceDiagnosticMarker> diagnosticMarkers;
  final List<SpellingAnnotation> spellingAnnotations;
  final SourceLineLayoutCache layoutCache;
  final SourceIntrinsicWidthCache intrinsicWidthCache;
  final ValueChanged<SourceFoldRegion> onToggleFold;
  final ValueChanged<int?>? onVisibleLineChanged;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = BusyMarkSurfaceColors.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final editorWidth = math
            .max(
              BusyMarkStroke.hairline,
              constraints.maxWidth - _gutterWidth - BusyMarkStroke.hairline,
            )
            .toDouble();
        final viewportTextWidth = math
            .max(1, editorWidth - editorPaddingLeft - editorPaddingRight)
            .toDouble();
        final textWidth = wordWrap
            ? viewportTextWidth
            : math.max(
                viewportTextWidth,
                intrinsicWidthCache.resolve(
                  context,
                  controller: controller,
                  textStyle: textStyle,
                  strutStyle: strutStyle,
                ),
              );
        final editorContentWidth =
            textWidth + editorPaddingLeft + editorPaddingRight;
        int? visibleLineAt(double scrollOffset) {
          final layouts = layoutCache.resolve(
            context,
            controller: controller,
            foldRegions: foldRegions,
            collapsedRegionKeys: collapsedRegionKeys,
            textStyle: textStyle,
            strutStyle: strutStyle,
            lineHeight: lineHeight,
            textWidth: textWidth,
            diagnostics: diagnosticMarkers,
          );
          if (layouts.isEmpty) {
            return null;
          }
          final anchor = scrollOffset + lineHeight * 0.25;
          var low = 0;
          var high = layouts.length - 1;
          var result = 0;
          while (low <= high) {
            final middle = (low + high) >> 1;
            if (layouts[middle].top <= anchor) {
              result = middle;
              low = middle + 1;
            } else {
              high = middle - 1;
            }
          }
          return layouts[result].gutterLine.fullLine;
        }

        void reportVisibleLine(double scrollOffset) {
          onVisibleLineChanged?.call(visibleLineAt(scrollOffset));
        }

        if (onVisibleLineChanged != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              reportVisibleLine(safeScrollOffset(scrollController));
            }
          });
        }
        return DecoratedBox(
          decoration: BoxDecoration(color: colors.view),
          child: Row(
            textDirection: TextDirection.ltr,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: _gutterWidth,
                child: BusyMarkSourceGutter(
                  controller: controller,
                  scrollController: scrollController,
                  lineHeight: lineHeight,
                  textStyle: textStyle,
                  strutStyle: strutStyle,
                  textWidth: textWidth,
                  foldRegions: foldRegions,
                  collapsedRegionKeys: collapsedRegionKeys,
                  diagnosticMarkers: diagnosticMarkers,
                  onToggleFold: onToggleFold,
                  layoutCache: layoutCache,
                ),
              ),
              VerticalDivider(
                width: BusyMarkStroke.hairline,
                color: colors.subtleBorder,
              ),
              Expanded(
                child: ClipRect(
                  child: Scrollbar(
                    controller: horizontalScrollController,
                    thumbVisibility: !wordWrap,
                    notificationPredicate: (notification) =>
                        notification.metrics.axis == Axis.horizontal,
                    child: SingleChildScrollView(
                      key: const ValueKey('source-horizontal-scroll-view'),
                      controller: horizontalScrollController,
                      scrollDirection: Axis.horizontal,
                      physics: wordWrap
                          ? const NeverScrollableScrollPhysics()
                          : null,
                      child: SizedBox(
                        width: editorContentWidth,
                        height: constraints.maxHeight,
                        child: Stack(
                          children: [
                            if (collapsedRegionKeys.isNotEmpty)
                              Positioned.fill(
                                child: _CollapsedSourceLineOverlay(
                                  controller: controller,
                                  scrollController: scrollController,
                                  lineHeight: lineHeight,
                                  textWidth: textWidth,
                                  textStyle: textStyle,
                                  strutStyle: strutStyle,
                                  foldRegions: foldRegions,
                                  collapsedRegionKeys: collapsedRegionKeys,
                                  diagnosticMarkers: diagnosticMarkers,
                                  spellingAnnotations: spellingAnnotations,
                                  layoutCache: layoutCache,
                                ),
                              ),
                            Positioned.fill(
                              child: _SourceRenderedTextLayer(
                                controller: controller,
                                focusNode: focusNode,
                                scrollController: scrollController,
                                textStyle: textStyle,
                                strutStyle: strutStyle,
                                textWidth: textWidth,
                                spellingAnnotations: spellingAnnotations,
                              ),
                            ),
                            Positioned.fill(
                              child: NotificationListener<ScrollNotification>(
                                onNotification: (notification) {
                                  if (notification.metrics.axis ==
                                      Axis.vertical) {
                                    reportVisibleLine(
                                      notification.metrics.pixels,
                                    );
                                  }
                                  return false;
                                },
                                child: DefaultSelectionStyle.merge(
                                  selectionColor:
                                      BusyMarkLinuxPalette.transparent,
                                  child: child,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

RenderEditable? _findSourceRenderEditable(RenderObject root) {
  if (root is RenderEditable) {
    return root;
  }
  RenderEditable? result;
  root.visitChildren((child) {
    result ??= _findSourceRenderEditable(child);
  });
  return result;
}

class _SourceRenderedTextLayer extends StatefulWidget {
  const _SourceRenderedTextLayer({
    required this.controller,
    required this.focusNode,
    required this.scrollController,
    required this.textStyle,
    required this.strutStyle,
    required this.textWidth,
    required this.spellingAnnotations,
  });

  final BusyMarkSourceEditingController controller;
  final FocusNode focusNode;
  final ScrollController scrollController;
  final TextStyle textStyle;
  final StrutStyle? strutStyle;
  final double textWidth;
  final List<SpellingAnnotation> spellingAnnotations;

  @override
  State<_SourceRenderedTextLayer> createState() =>
      _SourceRenderedTextLayerState();
}

class _SourceRenderedTextLayerState extends State<_SourceRenderedTextLayer> {
  final _paragraphKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final renderedText = RichText(
      key: _paragraphKey,
      textDirection: TextDirection.ltr,
      text: widget.controller.buildSourceTextSpan(
        context: context,
        style: widget.textStyle,
        hideCollapsedStartLines: true,
      ),
      strutStyle: widget.strutStyle,
      textHeightBehavior: sourceTextHeightBehavior,
      textScaler: MediaQuery.textScalerOf(context),
      textWidthBasis: TextWidthBasis.parent,
    );
    return IgnorePointer(
      child: ClipRect(
        child: AnimatedBuilder(
          animation: Listenable.merge([
            widget.controller,
            widget.scrollController,
          ]),
          child: renderedText,
          builder: (context, child) {
            final scrollOffset = safeScrollOffset(widget.scrollController);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: _SourceEditorFrame.editorPaddingTop - scrollOffset,
                  left: _SourceEditorFrame.editorPaddingLeft,
                  width: widget.textWidth,
                  child: CustomPaint(
                    foregroundPainter: _SourceTextPainter(
                      paragraphKey: _paragraphKey,
                      controller: widget.controller,
                      focusNode: widget.focusNode,
                      selectionColor:
                          DefaultSelectionStyle.of(context).selectionColor ??
                          Theme.of(context).colorScheme.primary.withValues(
                            alpha: BusyMarkDocumentTextGeometry
                                .fallbackSelectionAlpha,
                          ),
                      document: widget.controller.document,
                      annotations: widget.spellingAnnotations,
                      color: busyMarkStatusColor(
                        context,
                        BusyMarkStatusKind.error,
                      ),
                    ),
                    child: child!,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CollapsedSourceLineOverlay extends StatelessWidget {
  const _CollapsedSourceLineOverlay({
    required this.controller,
    required this.scrollController,
    required this.lineHeight,
    required this.textWidth,
    required this.textStyle,
    required this.strutStyle,
    required this.foldRegions,
    required this.collapsedRegionKeys,
    required this.diagnosticMarkers,
    required this.layoutCache,
    required this.spellingAnnotations,
  });

  final BusyMarkSourceEditingController controller;
  final ScrollController scrollController;
  final double lineHeight;
  final double textWidth;
  final TextStyle textStyle;
  final StrutStyle? strutStyle;
  final List<SourceFoldRegion> foldRegions;
  final Set<String> collapsedRegionKeys;
  final List<SourceDiagnosticMarker> diagnosticMarkers;
  final SourceLineLayoutCache layoutCache;
  final List<SpellingAnnotation> spellingAnnotations;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ClipRect(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return AnimatedBuilder(
              animation: Listenable.merge([controller, scrollController]),
              builder: (context, _) {
                final layouts = layoutCache.resolve(
                  context,
                  controller: controller,
                  foldRegions: foldRegions,
                  collapsedRegionKeys: collapsedRegionKeys,
                  textStyle: textStyle,
                  strutStyle: strutStyle,
                  lineHeight: lineHeight,
                  textWidth: textWidth,
                  diagnostics: diagnosticMarkers,
                );
                final scrollOffset = safeScrollOffset(scrollController);
                final children = <Widget>[];
                final visibleRange = sourceVisibleLayoutRange(
                  layouts,
                  scrollOffset: scrollOffset,
                  viewportHeight: constraints.maxHeight,
                  overscan: lineHeight,
                );
                for (final layout in layouts.sublist(
                  visibleRange.start,
                  visibleRange.end,
                )) {
                  final line = layout.gutterLine;
                  if (!line.collapsed) {
                    continue;
                  }
                  final top = layout.top - scrollOffset;
                  if (line.fullLine < 1 ||
                      line.fullLine > controller.document.lineIndex.lineCount) {
                    continue;
                  }
                  final fullLine = controller.document.lineIndex.lineAt(
                    line.fullLine,
                  );
                  children.add(
                    Positioned(
                      top: top,
                      left: 0,
                      right: 0,
                      height: layout.height,
                      child: _CollapsedSourceLine(
                        text: _collapsedLineText(fullLine.text),
                        authoredLength: fullLine.text.trimRight().length,
                        sourceStart: fullLine.startOffset,
                        spellingAnnotations: spellingAnnotations,
                        height: lineHeight,
                        textStyle: textStyle,
                      ),
                    ),
                  );
                }
                return Stack(children: children);
              },
            );
          },
        ),
      ),
    );
  }
}

class _SourceTextPainter extends CustomPainter {
  _SourceTextPainter({
    required this.paragraphKey,
    required this.controller,
    required this.focusNode,
    required this.selectionColor,
    required this.document,
    required this.annotations,
    required this.color,
  }) : super(repaint: Listenable.merge([controller, focusNode]));

  final GlobalKey paragraphKey;
  final BusyMarkSourceEditingController controller;
  final FocusNode focusNode;
  final Color selectionColor;
  final SourceDocument document;
  final List<SpellingAnnotation> annotations;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paragraph = paragraphKey.currentContext?.findRenderObject();
    if (paragraph is! RenderParagraph) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = BusyMarkStroke.hairline
      ..style = PaintingStyle.stroke;
    for (final annotation in annotations) {
      if (annotation.target is! SpellingSourceTarget ||
          annotation.end <= annotation.start ||
          busyMarkSourceSpellingUnderlineSuppressed(
            controller,
            TextRange(start: annotation.start, end: annotation.end),
          )) {
        continue;
      }
      final mapped = document.fullRangeToVisibleRange(
        annotation.start,
        annotation.end,
      );
      if (mapped.clippedByHiddenRange || mapped.range.isCollapsed) continue;
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(
          baseOffset: mapped.range.start,
          extentOffset: mapped.range.end,
        ),
        boxHeightStyle: BusyMarkDocumentTextGeometry.selectionHeightStyle,
        boxWidthStyle: BusyMarkDocumentTextGeometry.selectionWidthStyle,
      );
      for (final box in boxes) {
        _paintSpellingWave(canvas, box.toRect(), paint);
      }
    }
    final selection = controller.selection;
    if (!focusNode.hasFocus || !selection.isValid || selection.isCollapsed) {
      return;
    }
    // The transparent editable can have a different origin when a real
    // fallback font overhangs the first line. Paint with the text that is
    // actually displayed, while the editable still owns caret and selection.
    final highlight = Paint()..color = selectionColor;
    for (final box in paragraph.getBoxesForSelection(
      selection,
      boxHeightStyle:
          BusyMarkDocumentTextGeometry.sourceSelectionPaintHeightStyle,
      boxWidthStyle: BusyMarkDocumentTextGeometry.selectionWidthStyle,
    )) {
      canvas.drawRect(box.toRect(), highlight);
    }
  }

  @override
  bool shouldRepaint(covariant _SourceTextPainter oldDelegate) =>
      oldDelegate.document != document ||
      oldDelegate.annotations != annotations ||
      oldDelegate.controller != controller ||
      oldDelegate.focusNode != focusNode ||
      oldDelegate.selectionColor != selectionColor ||
      oldDelegate.color != color;
}

@visibleForTesting
bool busyMarkSourceSpellingUnderlineSuppressed(
  BusyMarkSourceEditingController controller,
  TextRange range,
) {
  final composing = controller.fullComposing;
  return composing.isValid &&
      !composing.isCollapsed &&
      range.start < composing.end &&
      range.end > composing.start;
}

void _paintSpellingWave(Canvas canvas, Rect rect, Paint paint) {
  if (rect.width <= 0) return;
  final y = rect.bottom - 1;
  const halfWave = 2.0;
  final path = Path()..moveTo(rect.left, y);
  var x = rect.left;
  var up = true;
  while (x < rect.right) {
    x = math.min(rect.right, x + halfWave);
    path.lineTo(x, y + (up ? -1.25 : 1.25));
    up = !up;
  }
  canvas.drawPath(path, paint);
}

class _CollapsedSourceLine extends StatelessWidget {
  const _CollapsedSourceLine({
    required this.text,
    required this.height,
    required this.textStyle,
    required this.authoredLength,
    required this.sourceStart,
    required this.spellingAnnotations,
  });

  final String text;
  final double height;
  final TextStyle textStyle;
  final int authoredLength;
  final int sourceStart;
  final List<SpellingAnnotation> spellingAnnotations;

  @override
  Widget build(BuildContext context) {
    final colors = BusyMarkSurfaceColors.of(context);
    final background = Color.alphaBlend(
      colors.foreground.withValues(alpha: BusyMarkAlpha.sourceCollapsedLine),
      colors.view,
    );
    return DecoratedBox(
      decoration: BoxDecoration(color: background),
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.only(
              left: _SourceEditorFrame.editorPaddingLeft,
              right: _SourceEditorFrame.editorPaddingRight,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: CustomPaint(
                foregroundPainter: _CollapsedSpellingPainter(
                  text: text,
                  authoredLength: authoredLength,
                  sourceStart: sourceStart,
                  annotations: spellingAnnotations,
                  style: textStyle,
                  color: busyMarkStatusColor(context, BusyMarkStatusKind.error),
                  textScaler: MediaQuery.textScalerOf(context),
                ),
                child: Text(
                  text,
                  textDirection: TextDirection.ltr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle.copyWith(color: colors.mutedForeground),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CollapsedSpellingPainter extends CustomPainter {
  const _CollapsedSpellingPainter({
    required this.text,
    required this.authoredLength,
    required this.sourceStart,
    required this.annotations,
    required this.style,
    required this.color,
    required this.textScaler,
  });

  final String text;
  final int authoredLength;
  final int sourceStart;
  final List<SpellingAnnotation> annotations;
  final TextStyle style;
  final Color color;
  final TextScaler textScaler;

  @override
  void paint(Canvas canvas, Size size) {
    if (authoredLength <= 0 || size.width <= 0) return;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: size.width);
    final wave = Paint()
      ..color = color
      ..strokeWidth = BusyMarkStroke.hairline
      ..style = PaintingStyle.stroke;
    for (final annotation in annotations) {
      if (annotation.target is! SpellingSourceTarget ||
          annotation.start < sourceStart ||
          annotation.end > sourceStart + authoredLength) {
        continue;
      }
      final boxes = painter.getBoxesForSelection(
        TextSelection(
          baseOffset: annotation.start - sourceStart,
          extentOffset: annotation.end - sourceStart,
        ),
      );
      for (final box in boxes) {
        _paintSpellingWave(canvas, box.toRect(), wave);
      }
    }
    painter.dispose();
  }

  @override
  bool shouldRepaint(covariant _CollapsedSpellingPainter oldDelegate) =>
      oldDelegate.text != text ||
      oldDelegate.authoredLength != authoredLength ||
      oldDelegate.sourceStart != sourceStart ||
      oldDelegate.annotations != annotations ||
      oldDelegate.style != style ||
      oldDelegate.color != color ||
      oldDelegate.textScaler != textScaler;
}

class _SharedSearchNavigation {
  _SharedSearchNavigation(this.id, this.request, this.selection);
  final int id;
  final SourceSearchNavigationRequest request;
  final TextSelection selection;
  bool scheduled = false;
}

class _SourceSearchPanel extends StatefulWidget {
  const _SourceSearchPanel({
    super.key,
    required this.result,
    this.truncated = false,
    required this.onPrevious,
    required this.onNext,
    required this.replacement,
    required this.canReplaceCurrent,
    this.canReplaceAll = true,
    required this.onReplacementChanged,
    required this.onReplaceCurrent,
    required this.onReplaceAndFindNext,
    required this.onReplaceAll,
    required this.onClose,
  });

  final SourceSearchResult result;
  final bool truncated;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final String replacement;
  final bool canReplaceCurrent;
  final bool canReplaceAll;
  final ValueChanged<String> onReplacementChanged;
  final VoidCallback onReplaceCurrent;
  final VoidCallback onReplaceAndFindNext;
  final VoidCallback onReplaceAll;
  final VoidCallback onClose;

  @override
  State<_SourceSearchPanel> createState() => _SourceSearchPanelState();
}

class _SourceSearchPanelState extends State<_SourceSearchPanel> {
  late final TextEditingController _replacementController;
  final _replacementFocus = BusyMarkSearchFocusNode();

  @override
  void initState() {
    super.initState();
    _replacementController = TextEditingController(text: widget.replacement);
  }

  @override
  void didUpdateWidget(covariant _SourceSearchPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.replacement != oldWidget.replacement &&
        widget.replacement != _replacementController.text) {
      _replacementController.text = widget.replacement;
    }
  }

  @override
  void dispose() {
    _replacementController.dispose();
    _replacementFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = BusyMarkSurfaceColors.of(context);
    final result = widget.result;
    final status = result.totalMatchCount == 0
        ? '0 / 0'
        : result.currentMatchIndex == null
        ? '– / ${result.totalMatchCount}'
        : '${result.currentMatchIndex! + 1} / ${result.totalMatchCount}';
    return BusyMarkSurface(
      color: colors.panel,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: BusyMarkSpacing.xs,
          vertical: BusyMarkSpacing.xxs,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.truncated ? '$status+' : status,
                  textDirection: TextDirection.ltr,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.mutedForeground,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: BusyMarkSpacing.xs),
                _SearchPanelIconButton(
                  tooltip: context.l10n.sourceSearchPreviousMatch,
                  icon: YaruIcons.pan_up,
                  onPressed: result.totalMatchCount == 0
                      ? null
                      : widget.onPrevious,
                ),
                _SearchPanelIconButton(
                  tooltip: context.l10n.sourceSearchNextMatch,
                  icon: YaruIcons.pan_down,
                  onPressed: result.totalMatchCount == 0 ? null : widget.onNext,
                ),
                _SearchPanelIconButton(
                  tooltip: context.l10n.close,
                  icon: YaruIcons.window_close,
                  onPressed: widget.onClose,
                ),
              ],
            ),
            const SizedBox(height: BusyMarkSpacing.xxs),
            SizedBox(
              width: 410,
              height: 30,
              child: Row(
                children: [
                  Expanded(
                    child: BusyMarkLocalTextEditingShortcuts(
                      child: TextField(
                        key: const ValueKey('source-search-replacement'),
                        controller: _replacementController,
                        focusNode: _replacementFocus,
                        onChanged: widget.onReplacementChanged,
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: context.l10n.sourceSearchReplacement,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: BusyMarkSpacing.sm,
                            vertical: BusyMarkSpacing.xs,
                          ),
                        ),
                      ),
                    ),
                  ),
                  _SearchPanelIconButton(
                    tooltip: context.l10n.sourceSearchReplaceCurrent,
                    icon: BusyMarkGlyphs.edit,
                    onPressed:
                        result.totalMatchCount == 0 || !widget.canReplaceCurrent
                        ? null
                        : widget.onReplaceCurrent,
                  ),
                  _SearchPanelIconButton(
                    tooltip: context.l10n.sourceSearchReplaceAndFindNext,
                    icon: BusyMarkGlyphs.forwardFor(Directionality.of(context)),
                    onPressed:
                        result.totalMatchCount == 0 || !widget.canReplaceCurrent
                        ? null
                        : widget.onReplaceAndFindNext,
                  ),
                  _SearchPanelIconButton(
                    tooltip: context.l10n.sourceSearchReplaceAll,
                    icon: BusyMarkGlyphs.searchUnavailable,
                    onPressed:
                        !widget.canReplaceAll || result.options.query.isEmpty
                        ? null
                        : widget.onReplaceAll,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchPanelIconButton extends StatelessWidget {
  const _SearchPanelIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return BusyMarkCompactIconButton(
      tooltip: tooltip,
      size: 28,
      glyphSize: 14,
      onPressed: onPressed,
      icon: icon,
    );
  }
}

class _SourceAutocompletePopup extends StatelessWidget {
  const _SourceAutocompletePopup({
    required this.suggestions,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<SourceAutocompleteSuggestion> suggestions;
  final int selectedIndex;
  final ValueChanged<SourceAutocompleteSuggestion> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = BusyMarkSurfaceColors.of(context);
    return Material(
      key: const ValueKey('source-autocomplete-popup'),
      color: colors.popover,
      elevation: BusyMarkElevation.surface,
      borderRadius: BorderRadius.circular(BusyMarkRadius.nativeHeaderButton),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: BusyMarkSizes.popupMenuMinWidth,
          maxWidth: BusyMarkSizes.languagePopupMaxWidth,
          maxHeight: 280,
        ),
        child: ListView.builder(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: BusyMarkSpacing.xs),
          itemCount: suggestions.length,
          itemBuilder: (context, index) {
            final suggestion = suggestions[index];
            final selected = index == selectedIndex;
            return InkWell(
              key: ValueKey(
                'source-autocomplete-${suggestion.kind.name}-${suggestion.label}',
              ),
              onTap: () => onSelected(suggestion),
              child: ColoredBox(
                color: selected
                    ? colors.controlActive
                    : BusyMarkLinuxPalette.transparent,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: BusyMarkSpacing.md,
                    vertical: BusyMarkSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          suggestion.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textDirection: TextDirection.ltr,
                        ),
                      ),
                      const SizedBox(width: BusyMarkSpacing.sm),
                      Text(
                        suggestion.kind.name,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SourceLargeFileBanner extends StatelessWidget {
  const _SourceLargeFileBanner();

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: BusyMarkSizes.dialogCompact),
      child: BusyMarkStatusBox(
        message: context.l10n.sourceLargeFileFeaturesPaused,
      ),
    );
  }
}

class _ContinuousSourceEdit {
  const _ContinuousSourceEdit({
    required this.kind,
    required this.newText,
    required this.selection,
    required this.group,
  });

  final DocumentSimpleEditKind kind;
  final String newText;
  final TextSelection selection;
  final String group;
}

class _SourceSessionSnapshot {
  const _SourceSessionSnapshot({
    required this.selection,
    required this.scrollOffset,
    required this.foldedRegionKeys,
  });

  final TextSelection selection;
  final double scrollOffset;
  final Set<String> foldedRegionKeys;

  bool sameAs(_SourceSessionSnapshot? other) {
    return other != null &&
        selection == other.selection &&
        scrollOffset == other.scrollOffset &&
        setEquals(foldedRegionKeys, other.foldedRegionKeys);
  }
}

class _SourceClipboardOperationTarget {
  const _SourceClipboardOperationTarget({
    required this.documentId,
    required this.filePath,
    required this.language,
    required this.format,
    required this.markdownMode,
    required this.text,
    required this.selection,
    required this.composing,
    required this.epoch,
    required this.base,
  });

  final String documentId;
  final String? filePath;
  final SourceSyntaxLanguage language;
  final SourceDocumentFormat format;
  final MarkdownMode markdownMode;
  final String text;
  final TextSelection selection;
  final TextRange composing;
  final Object epoch;
  final DocumentEditBase base;
}

enum _SourceEditOrigin { userTyping, paste, spellingCorrection, command }

class _SourceClipboardInsertionTarget
    implements
        BusyMarkClipboardInsertionTarget,
        BusyMarkClipboardInsertionCapabilities {
  const _SourceClipboardInsertionTarget(this.state);

  final BusyMarkSourceEditorState state;

  @override
  String get documentId =>
      state.widget.documentId ?? state.widget.filePath ?? 'untitled';

  @override
  String get documentName {
    final path = state.widget.filePath;
    return path == null || p.basename(path).isEmpty
        ? documentId
        : p.basename(path);
  }

  @override
  String? get documentPath => state.widget.filePath;

  @override
  bool get editable =>
      state.mounted &&
      !state._clipboardReadOnly &&
      !state._hasActiveComposition;

  @override
  bool canPaste(
    BusyMarkClipboardPayload payload, {
    required BusyMarkPasteMode mode,
  }) {
    if (!editable) return false;
    final snapshot = BusyMarkClipboardSnapshot.fromPayload(payload);
    final destination = switch (state._documentFormat) {
      SourceDocumentFormat.markdown => BusyMarkPasteDestination.markdownSource,
      SourceDocumentFormat.writersideXmlTopic =>
        BusyMarkPasteDestination.writersideXmlSource,
      SourceDocumentFormat.genericXml =>
        BusyMarkPasteDestination.genericXmlSource,
      SourceDocumentFormat.plainText => BusyMarkPasteDestination.plainSource,
    };
    final plan = const BusyMarkClipboardPasteResolver().resolve(
      snapshot: snapshot,
      mode: mode,
      destination: destination,
      markdownMode: state._destinationMarkdownMode,
    );
    final target = state._captureClipboardTarget();
    for (final candidate in plan.candidates) {
      if (candidate is BusyMarkStructuredPasteCandidate) {
        final preparation = state._pasteEngine.prepareStructured(
          target: state._sourcePasteSnapshot(target),
          fragment: candidate.fragment,
        );
        if (preparation is SourcePasteStop) return false;
        if (preparation is SourcePasteTryNext) continue;
        if (!state._structuredMediaCanBePrepared(
          snapshot,
          candidate.fragment,
        )) {
          continue;
        }
        return true;
      }
      if (candidate is BusyMarkImagePasteCandidate) {
        if (state._canPasteMediaBytes(
          candidate.bytes,
          candidate.displayName ?? 'clipboard-image.png',
        )) {
          return true;
        }
        continue;
      }
      if (candidate is BusyMarkNativeImagePasteCandidate) return false;
      return true;
    }
    return false;
  }

  @override
  Future<ClipboardPasteResult> paste(
    BusyMarkClipboardPayload payload, {
    required BusyMarkPasteMode mode,
  }) => state._pasteHistoryPayload(payload, mode: mode);

  @override
  void requestEditorFocus() => state._focusNode.requestFocus();
}

String _sourceClipboardImageMimeType(String path) =>
    switch (p.extension(path).toLowerCase()) {
      '.jpg' || '.jpeg' => 'image/jpeg',
      '.gif' => 'image/gif',
      '.webp' => 'image/webp',
      '.bmp' => 'image/bmp',
      '.svg' => 'image/svg+xml',
      _ => 'image/png',
    };

class _SourceEditorShortcutIntent extends Intent {
  const _SourceEditorShortcutIntent(this.action);

  final BusyMarkEditorShortcutAction action;
}

int _textOffsetForLine(String source, int lineNumber) {
  if (lineNumber <= 1) {
    return 0;
  }
  var currentLine = 1;
  for (var index = 0; index < source.length; index++) {
    if (source.codeUnitAt(index) == 10) {
      currentLine += 1;
      if (currentLine == lineNumber) {
        return index + 1;
      }
    }
  }
  return source.length;
}

String _collapsedLineText(String text) {
  final trimmed = text.trimRight();
  if (trimmed.isEmpty) {
    return '...';
  }
  return '$trimmed ...';
}

const sourceSymbolCommands = <SourceSymbolAction, String>{
  SourceSymbolAction.declaration: BusyMarkCommandIds.sourceDeclaration,
  SourceSymbolAction.usages: BusyMarkCommandIds.sourceUsages,
  SourceSymbolAction.rename: BusyMarkCommandIds.sourceRename,
};
