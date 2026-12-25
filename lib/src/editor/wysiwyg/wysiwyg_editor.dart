import '../markdown_image_permission_scope.dart';
import '../document_edit_history.dart';
import '../../app/command_shortcuts.dart';
import 'package:flutter/foundation.dart' show listEquals;
import '../../writerside/writerside_effective_properties.dart';
import '../../writerside/writerside_model.dart';
import '../link_destination.dart';
import '../editor_focus_restoration.dart';
import '../../assets/document_media_context.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:path/path.dart' as p;
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../ai/ai_models.dart';
import '../../assets/asset_ingestion_service.dart';
import '../../assets/audio_asset_format.dart';
import '../audio_authoring.dart';
import '../audio_dialogs.dart';
import '../document_audio_view.dart';
import '../../assets/asset_input_service.dart';
import '../../clipboard/clipboard_insertion.dart';
import '../../clipboard/clipboard_models.dart';
import '../../app/app_settings.dart';
import '../../app/busymark_dialogs.dart';
import '../../app/busymark_design.dart';
import '../../app/busymark_glyphs.dart';
import '../../app/busymark_shortcuts.dart';
import '../../app/busymark_toast.dart';
import '../../app/command_registry.dart';
import '../../app/localization.dart';
import '../../core/source_span.dart';
import '../../core/local_image_resolver.dart';
import '../../markdown/busymark_document.dart';
import '../../markdown/audio_media.dart';
import '../../markdown/busymark_markdown_serializer.dart';
import '../../markdown/document_outline.dart';
import '../../markdown/markdown_model.dart';
import '../../markdown/markdown_parser.dart';
import '../../markdown/markdown_source_map.dart';
import '../../markdown/markdown_source_structure.dart';
import '../../platform/rich_clipboard_service.dart';
import '../../spellcheck/spelling_projection.dart';
import '../../spellcheck/spelling_replacement.dart';
import '../../spellcheck/spelling_coordinator.dart';
import '../document_callout.dart';
import '../document_code_block.dart';
import '../document_collapsible.dart';
import '../document_layout.dart';
import '../document_surface.dart';
import '../document_text_geometry.dart';
import '../editor_text_context_menu.dart';
import '../inline_semantics.dart';
import '../clipboard_paste_resolver.dart';
import '../clipboard_local_image_path.dart';
import '../source/source_paste_engine.dart';
import 'wysiwyg_block_widgets.dart';
import 'wysiwyg_commands.dart';
import 'wysiwyg_clipboard_fragment.dart';
import 'wysiwyg_clipboard_html.dart';
import 'wysiwyg_document_controller.dart';
import 'wysiwyg_inline_controller.dart';
import 'wysiwyg_session_state.dart';
import 'wysiwyg_toolbar.dart';
import 'writerside_editing_adapter.dart';
import 'writerside_properties.dart' show writersideElementLabel;
import '../../writerside/writerside_project.dart';
import '../../writerside/writerside_video.dart';

typedef BusyMarkWysiwygSourceChanged =
    void Function(String filePath, String source);
typedef BusyMarkWysiwygSessionChanged =
    void Function(String documentId, WysiwygEditorSessionState state);
typedef BusyMarkWysiwygTransactionalSourceChanged =
    void Function(String filePath, String source, String? undoGroup);
typedef BusyMarkWysiwygSpellingSourceChanged =
    void Function(
      String filePath,
      String source,
      WysiwygEditorSessionState beforeSession,
      WysiwygEditorSessionState afterSession,
    );
typedef BusyMarkWysiwygSpellingMenuReader =
    Future<List<BusyMarkEditorSpellingMenuItem>> Function(
      SpellingEditorTarget target,
      int offset,
    );

class BusyMarkWysiwygSourceRange {
  const BusyMarkWysiwygSourceRange({
    required this.startOffset,
    required this.endOffset,
  });

  final int startOffset;
  final int endOffset;
}

class BusyMarkWysiwygEditor extends StatefulWidget {
  const BusyMarkWysiwygEditor({
    super.key,
    required this.document,
    required this.onSourceChanged,
    this.documentId,
    this.writersideProjectIndex,
    this.writersideModuleId,
    this.writersideSettings = const WritersideSettingsConfig(),
    this.resolvedWritersideProperties = const {},
    this.initialSessionState = const WysiwygEditorSessionState(),
    this.onSessionChanged,
    this.onInspectElement,
    this.onPropertiesRequested,
    this.onVideoPropertiesRequested,
    this.onTransactionalSourceChanged,
    this.onSpellingSourceChanged,
    this.contentRevision,
    this.spellingAnnotations = const [],
    this.onCheckSpelling,
    this.readSpellingMenuItems,
    this.onDocumentChanged,
    this.workspaceRoot,
    this.writersideRoot,
    this.imagesDir = 'images',
    this.onAudioCommand,
    this.saveAudioPasteDocument,
    this.prepareReadAloud,
    this.assetWorkspaceKind,
    this.assetIngestionService = const AssetIngestionService(),
    this.assetInputService,
    this.clipboardService,
    this.clipboardInsertionRegistry,
    this.onClipboardCaptured,
    this.onAssetSaveRequired,
    this.onChooseLink,
    this.allowRemoteImages = false,
    this.toolbarPlacement = EditorToolbarPlacement.topLeft,
    this.toolbarDirection = EditorToolbarDirection.horizontal,
    this.onToolbarPlacementChanged,
    this.onToolbarDirectionChanged,
    this.scrollToHeadingId,
    this.scrollToBlockId,
    this.scrollToSearchQuery,
    this.scrollToSourceRange,
    this.scrollRequest = 0,
    this.onVisibleHeadingChanged,
    this.onOpenSearch,
    this.onCloseSearch,
    this.onUndo,
    this.onRedo,
    this.readEditBase,
    this.readSessionState,
    this.undoClock,
    this.documentLayout,
    this.visualizationRevision = 0,
    this.onAiEdit,
    this.onMathDiagnostic,
  });

  /// A revision refresh preserves the restored caret and lets the workspace
  /// retain an explicitly inspected ancestor without rebinding pending drafts.
  final void Function(
    BusyDocument document,
    String? blockId,
    BusyInlineStyleRange? inline,
    bool explicit,
    bool multiple, {
    bool revisionRefresh,
  })?
  onInspectElement;
  final VoidCallback? onPropertiesRequested;
  final void Function(BusyDocument, String)? onVideoPropertiesRequested;
  final BusyDocument document;
  final BusyMarkWysiwygSourceChanged onSourceChanged;
  final String? documentId;
  final WritersideSettingsConfig writersideSettings;
  final Map<int, Map<String, String>> resolvedWritersideProperties;
  final WritersideProjectIndex? writersideProjectIndex;
  final String? writersideModuleId;
  final WysiwygEditorSessionState initialSessionState;
  final BusyMarkWysiwygSessionChanged? onSessionChanged;
  final BusyMarkWysiwygTransactionalSourceChanged? onTransactionalSourceChanged;
  final BusyMarkWysiwygSpellingSourceChanged? onSpellingSourceChanged;
  final int? contentRevision;
  final List<SpellingAnnotation> spellingAnnotations;
  final VoidCallback? onCheckSpelling;
  final BusyMarkWysiwygSpellingMenuReader? readSpellingMenuItems;
  final ValueChanged<BusyDocument>? onDocumentChanged;
  final String? workspaceRoot;
  final String? writersideRoot;
  final String imagesDir;
  final VoidCallback? onAudioCommand;
  final AssetWorkspaceKind? assetWorkspaceKind;
  final AssetIngestionService assetIngestionService;
  final AssetInputService? assetInputService;
  final RichClipboardService? clipboardService;
  final BusyMarkClipboardInsertionRegistry? clipboardInsertionRegistry;
  final ValueChanged<BusyMarkClipboardCapture>? onClipboardCaptured;
  final VoidCallback? onAssetSaveRequired;
  final Future<LinkDestination?> Function(String initial)? onChooseLink;
  final bool allowRemoteImages;
  final EditorToolbarPlacement toolbarPlacement;
  final EditorToolbarDirection toolbarDirection;
  final ValueChanged<EditorToolbarPlacement>? onToolbarPlacementChanged;
  final ValueChanged<EditorToolbarDirection>? onToolbarDirectionChanged;
  final String? scrollToHeadingId;
  final String? scrollToBlockId;
  final String? scrollToSearchQuery;
  final BusyMarkWysiwygSourceRange? scrollToSourceRange;
  final int scrollRequest;
  final ValueChanged<DocumentOutlineHeading?>? onVisibleHeadingChanged;
  final VoidCallback? onOpenSearch;
  final VoidCallback? onCloseSearch;
  final VoidCallback? onUndo;
  final VoidCallback? onRedo;
  final DocumentEditBaseReader? readEditBase;
  final WysiwygEditorSessionState Function()? readSessionState;
  final DocumentUndoClock? undoClock;
  final BusyMarkDocumentLayoutSpec? documentLayout;
  final int visualizationRevision;
  final BusyMarkAiEditCallback? onAiEdit;
  final BusyMarkReadAloudSelection? prepareReadAloud;
  final Future<String?> Function()? saveAudioPasteDocument;
  final BusyMarkWysiwygMathDiagnosticCallback? onMathDiagnostic;

  @override
  State<BusyMarkWysiwygEditor> createState() => BusyMarkWysiwygEditorState();
}

class BusyMarkWysiwygEditorState extends State<BusyMarkWysiwygEditor> {
  late final BusyMarkWysiwygDocumentController _documentController;
  final _textControllers = <String, BusyMarkWysiwygTextController>{};
  final _textUndoControllers = <String, UndoHistoryController>{};
  final _focusNodes = <String, FocusNode>{};
  final _tableCellControllers = <String, BusyMarkWysiwygTextController>{};
  final _modelTextSelections = <String, TextSelection>{};
  final _tableCellFocusNodes = <String, FocusNode>{};
  final _tableCellKeys = <String, GlobalKey>{};
  final _spellingEditableKeys = <String, GlobalKey>{};
  final _tableCellSpellingEditableKeys = <String, GlobalKey>{};
  StreamSubscription<List<String>>? _assetDropSubscription;
  final _blockKeys = <String, GlobalKey>{};
  final _itemScrollController = ItemScrollController();
  final _itemPositionsListener = ItemPositionsListener.create();
  ScrollPosition? get _documentScrollPosition {
    for (final key in _blockKeys.values) {
      final context = key.currentContext;
      if (context == null) continue;
      final scrollable = Scrollable.maybeOf(context, axis: Axis.vertical);
      if (scrollable != null) return scrollable.position;
    }
    return null;
  }

  String? _initialEditingBlockId;
  double? _initialEditingOffset;
  double? _viewportWidth;
  String? _viewportSource;
  String? _viewportSourceHash;
  List<({int itemIndex, DocumentOutlineHeading heading})>
  _viewportOutlineStops = const [];
  List<String> _viewportBlockIds = const [];
  String? _reportedVisibleHeadingKey;
  bool _hasReportedVisibleHeading = false;
  late final FocusNode _selectionFocusNode;
  String? _activeBlockId;
  String? _propertiesTargetId;
  String? _lastInspectorSelection;
  bool _inspectorRestorePending = false;
  final _propertyHoverViewportKey = GlobalKey();
  final _propertyHoverEntries =
      <
        String,
        ({
          BusyBlock block,
          BusyBlock hovered,
          int depth,
          int generation,
          int? revision,
          TextDirection direction,
          TextDirection ambientDirection,
          RenderBox anchor,
        })
      >{};
  ({
    BusyBlock block,
    BusyBlock hovered,
    int depth,
    int generation,
    int? revision,
    TextDirection direction,
    TextDirection ambientDirection,
    RenderBox anchor,
  })?
  _propertyHoverCapture;
  String? _propertyHoverScope;
  bool _propertyMarginHovered = false;
  String? _activeCellId;
  final _collapsibleExpansion = <String, bool>{};
  late final DocumentUndoGrouping _undoGrouping;
  late DocumentEditBase _editBase;
  DocumentEditBase get publicationBase => _editBase;

  /// Serialization of the live structured document, independent of parent frames.
  String get serializedSource => _documentController.markdown;
  final _inputSelections = <String, TextSelection>{};
  _ContinuousTextEdit? _continuousTextEdit;
  _DocumentTextSelection? _documentSelection;
  _DocumentTextSelection? _documentInputSelection;
  TextEditingValue _documentInputValue = TextEditingValue.empty;
  _DocumentTextPosition? _pointerSelectionAnchor;
  String? _pointerSelectionCellId;
  int? _selectionPointer;
  int _selectionGestureGeneration = 0;
  String? _cellSelectAllTarget;
  int? _documentSelectionContextPointer;
  _DocumentTextSelection? _documentSelectionContextSnapshot;
  VerticalCaretMovementRun? _verticalCaretMovement;
  String? _verticalCaretMovementBlockId;
  TextPosition? _verticalCaretMovementPosition;
  double? _preferredVerticalCaretX;
  final _pendingInlineKindsByBlockId = <String, Set<BusyInlineKind>>{};
  int _preserveSelectionFocusCallbacks = 0;
  bool _initialFocusScheduled = false;
  var _toolbarVisible = true;
  var _documentGeneration = 0;
  bool _sessionReportScheduled = false;
  String? _sessionSource;
  String? _sessionSourceSignature;
  double? _viewportHeight;
  bool _clipboardReadOnly = false;
  late final _WysiwygClipboardInsertionTarget _historyInsertionTarget;
  _PendingTextFocus? _pendingTextFocus;
  Object? _focusRestoreRequest;
  Object? _sessionRestoreRequest;
  FocusNode? _lastNonRootFocus;
  VoidCallback? _retrySelectionExtentFocus;
  VoidCallback? _cancelSelectionExtentFocus;

  String get _documentId => widget.documentId ?? widget.document.filePath;

  RichClipboardService get _clipboard =>
      widget.clipboardService ?? busyMarkRichClipboardService;

  @visibleForTesting
  int get debugUndoControllerCount => _textUndoControllers.length;

  /// Generation that projection adapters must capture for rich targets.
  int get spellingDocumentGeneration => _documentGeneration;

  int spellingReviewStartIndex(List<SpellingOccurrence> occurrences) {
    final targetId = _activeCellId ?? _activeBlockId;
    if (targetId == null) return 0;
    final controller = _activeCellId == null
        ? _textControllers[targetId]
        : _tableCellControllers[targetId];
    final caret = controller?.selection.extentOffset ?? 0;
    final exact = occurrences.indexWhere((occurrence) {
      final target = occurrence.run.target;
      final matches = switch (target) {
        SpellingRichBlockTarget(:final blockId) =>
          _activeCellId == null && blockId == targetId,
        SpellingRichTableCellTarget(:final cellId) => cellId == targetId,
        _ => false,
      };
      return matches &&
          (occurrence.fieldEnd ?? -1) >= caret &&
          occurrence.run.snapshot.bufferId == _documentId;
    });
    return exact < 0 ? 0 : exact;
  }

  void revealSpellingOccurrence(SpellingOccurrence occurrence) {
    final target = occurrence.run.target;
    final fieldStart = occurrence.fieldStart;
    final fieldEnd = occurrence.fieldEnd;
    if (fieldStart == null || fieldEnd == null) return;
    switch (target) {
      case SpellingRichBlockTarget(:final blockId):
        _revealBlockThen(blockId, () {
          final controller = _textControllers[blockId];
          if (controller == null || fieldEnd > controller.text.length) return;
          _setActiveBlock(blockId);
          controller.selection = TextSelection(
            baseOffset: fieldStart,
            extentOffset: fieldEnd,
          );
          _focusNodes[blockId]?.requestFocus();
        });
      case SpellingRichTableCellTarget(:final tableBlockId, :final cellId):
        _revealBlockThen(tableBlockId, () {
          final controller = _tableCellControllers[cellId];
          if (controller == null || fieldEnd > controller.text.length) return;
          _setActiveTableCell(tableBlockId, cellId);
          controller.selection = TextSelection(
            baseOffset: fieldStart,
            extentOffset: fieldEnd,
          );
          _tableCellFocusNodes[cellId]?.requestFocus();
        });
      case SpellingSourceTarget():
        break;
    }
  }

  void restoreSpellingFocus() => _restoreEditingFocusAfterFrame(passive: true);

  /// Applies one already-checked occurrence as a single structured edit.
  ///
  /// Every identity is checked both before planning and immediately before
  /// the synchronous controller mutation. Stale occurrences are never
  /// recovered by searching for the same word.
  bool applySpellingCorrection({
    required SpellingOccurrence occurrence,
    required String suggestion,
  }) {
    final expectedFieldText = spellingFieldSnapshot(occurrence);
    if (expectedFieldText == null) return false;
    late final SpellingReplacementPlan plan;
    String? preparedFieldText;
    try {
      plan = const SpellingReplacementPlanner().build(
        occurrence: occurrence,
        suggestion: suggestion,
      );
      if (plan.fieldEdits.isNotEmpty) {
        preparedFieldText = plan.applyToField(expectedFieldText);
      }
    } on Object {
      return false;
    }
    return applyPreparedSpellingCorrection(
      occurrence: occurrence,
      suggestion: suggestion,
      plan: plan,
      expectedFieldText: expectedFieldText,
      preparedFieldText: preparedFieldText,
    );
  }

  String? spellingFieldSnapshot(SpellingOccurrence occurrence) {
    if (!_isSpellingOccurrenceCurrent(occurrence)) return null;
    final target = occurrence.run.target;
    if (target is! SpellingRichBlockTarget &&
        target is! SpellingRichTableCellTarget) {
      return null;
    }
    final targetId = switch (target) {
      SpellingRichBlockTarget(:final blockId) => blockId,
      SpellingRichTableCellTarget(:final cellId) => cellId,
      _ => throw StateError('Unreachable spelling target.'),
    };
    final controller = target is SpellingRichTableCellTarget
        ? _tableCellControllers[targetId]
        : _textControllers[targetId];
    final currentBlock = _documentController.blockById(targetId);
    if (controller == null || currentBlock == null) return null;
    final expectedFieldText = busyMarkWysiwygEditableText(currentBlock);
    final start = occurrence.fieldStart;
    final end = occurrence.fieldEnd;
    if (controller.text != expectedFieldText ||
        start == null ||
        end == null ||
        start < 0 ||
        end < start ||
        end > expectedFieldText.length ||
        occurrence.run.text.substring(
              occurrence.logicalStart,
              occurrence.logicalEnd,
            ) !=
            occurrence.word) {
      return null;
    }
    return expectedFieldText;
  }

  String? spellingSourceSnapshot(SpellingOccurrence occurrence) {
    if (spellingFieldSnapshot(occurrence) == null) return null;
    final source = _documentController.document.source;
    if (source == null || source != _documentController.markdown) return null;
    final start = occurrence.sourceStart;
    final end = occurrence.sourceEnd;
    if (start == null || end == null || start < 0 || end > source.length) {
      return null;
    }
    return source;
  }

  bool applyPreparedSpellingCorrection({
    required SpellingOccurrence occurrence,
    required String suggestion,
    required SpellingReplacementPlan plan,
    required String expectedFieldText,
    String? preparedFieldText,
    String? expectedSource,
    String? preparedSource,
  }) {
    if (!_isSpellingOccurrenceCurrent(occurrence)) return false;
    final target = occurrence.run.target;
    if (target is! SpellingRichBlockTarget &&
        target is! SpellingRichTableCellTarget) {
      return false;
    }
    final targetId = switch (target) {
      SpellingRichBlockTarget(:final blockId) => blockId,
      SpellingRichTableCellTarget(:final cellId) => cellId,
      _ => throw StateError('Unreachable spelling target.'),
    };
    final controller = target is SpellingRichTableCellTarget
        ? _tableCellControllers[targetId]
        : _textControllers[targetId];
    final currentBlock = _documentController.blockById(targetId);
    final start = occurrence.fieldStart;
    if (controller == null || currentBlock == null || start == null) {
      return false;
    }
    // Final guard: no asynchronous operation may occur between this check and
    // the structured mutation below.
    if (!_isSpellingOccurrenceCurrent(occurrence) ||
        _documentController.blockById(targetId) != currentBlock ||
        busyMarkWysiwygEditableText(currentBlock) != expectedFieldText ||
        controller.text != expectedFieldText) {
      return false;
    }
    if (expectedSource != null &&
        (expectedSource != _documentController.markdown ||
            _documentController.document.source != expectedSource ||
            preparedSource == null)) {
      return false;
    }
    final beforeSession = _captureSessionState();
    _continuousTextEdit = null;
    _reportLiveHistorySession();
    final changed = switch (target) {
      SpellingRichBlockTarget(:final blockId) =>
        _documentController.replaceSpellingInBlock(
          blockId: blockId,
          expectedFieldText: expectedFieldText,
          plan: plan,
          preparedFieldText: preparedFieldText,
          preparedSource: preparedSource,
        ),
      SpellingRichTableCellTarget(:final tableBlockId, :final cellId) =>
        _documentController.replaceSpellingInTableCell(
          tableBlockId: tableBlockId,
          cellId: cellId,
          expectedFieldText: expectedFieldText,
          plan: plan,
          preparedFieldText: preparedFieldText,
          preparedSource: preparedSource,
        ),
      _ => false,
    };
    if (!changed) return false;

    _clearBlockSelection();
    if (target is SpellingRichTableCellTarget) {
      _setActiveTableCell(target.tableBlockId, target.cellId);
    } else {
      _setActiveBlock(targetId);
    }
    final updatedController = target is SpellingRichTableCellTarget
        ? _tableCellControllers[targetId]
        : _textControllers[targetId];
    if (updatedController != null) {
      final caret = (plan.resultingFieldCaret ?? start + suggestion.length)
          .clamp(0, updatedController.text.length)
          .toInt();
      updatedController.selection = TextSelection.collapsed(offset: caret);
    }
    final afterSession = _captureSessionState();
    _emitMarkdown(
      beforeSpellingSession: beforeSession,
      afterSpellingSession: afterSession,
    );
    return true;
  }

  bool _isSpellingOccurrenceCurrent(SpellingOccurrence occurrence) {
    if (!mounted || occurrence.outcome != SpellingCheckOutcome.rejected) {
      return false;
    }
    final snapshot = occurrence.run.snapshot;
    if (snapshot.bufferId != _documentId ||
        (widget.contentRevision != null &&
            snapshot.contentRevision != widget.contentRevision)) {
      return false;
    }
    return switch (occurrence.run.target) {
      SpellingRichBlockTarget(:final documentGeneration) ||
      SpellingRichTableCellTarget(
        :final documentGeneration,
      ) => documentGeneration == _documentGeneration,
      _ => false,
    };
  }

  @override
  void initState() {
    super.initState();
    _editBase =
        widget.readEditBase?.call() ??
        DocumentEditBase(widget.document.source ?? '', widget.contentRevision);
    _undoGrouping = DocumentUndoGrouping(clock: widget.undoClock);
    _selectionFocusNode = FocusNode(
      debugLabel: 'BusyMark WYSIWYG document selection',
      onKeyEvent: _handleDocumentSelectionKeyEvent,
    );
    _lastNonRootFocus = FocusManager.instance.primaryFocus;
    FocusManager.instance.addListener(_handleSelectionFocusOwnerChanged);
    _documentController = BusyMarkWysiwygDocumentController(
      document: widget.document,
    )..addListener(_handleDocumentControllerChanged);
    _historyInsertionTarget = _WysiwygClipboardInsertionTarget(this);
    widget.clipboardInsertionRegistry?.register(_historyInsertionTarget);
    _listenForDroppedAssets();
    _itemPositionsListener.itemPositions.addListener(
      _handleVisibleItemsChanged,
    );
    _syncBlockControllers();
    _scheduleSessionRestore(widget.initialSessionState);
    _scheduleHeadingScroll();
    _scheduleSearchScroll();
    _scheduleVisibleHeadingReport();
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
  void didUpdateWidget(covariant BusyMarkWysiwygEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clipboardInsertionRegistry !=
        widget.clipboardInsertionRegistry) {
      oldWidget.clipboardInsertionRegistry?.unregister(_historyInsertionTarget);
      widget.clipboardInsertionRegistry?.register(_historyInsertionTarget);
    }
    if (oldWidget.assetInputService != widget.assetInputService) {
      unawaited(_assetDropSubscription?.cancel());
      _listenForDroppedAssets();
    }
    final oldDocumentId = oldWidget.documentId ?? oldWidget.document.filePath;
    final fileChanged =
        oldDocumentId != _documentId ||
        oldWidget.document.filePath != widget.document.filePath ||
        oldWidget.document.isXmlTopic != widget.document.isXmlTopic ||
        oldWidget.document.mode != widget.document.mode;
    final incoming =
        widget.readEditBase?.call() ??
        DocumentEditBase(widget.document.source ?? '', widget.contentRevision);
    final modelOnlyReplacement =
        widget.readEditBase == null &&
        widget.document.source == null &&
        !identical(oldWidget.document, widget.document);
    final acknowledged =
        !modelOnlyReplacement && incoming.sameDocumentVersion(_editBase);
    if (acknowledged) {
      if (!identical(incoming.history, _editBase.history)) {
        _continuousTextEdit = null;
      }
      _editBase = incoming;
    }
    final sourceChanged =
        widget.document.source != null || widget.readEditBase != null
        ? incoming.source != _editBase.source
        : oldWidget.document != widget.document;
    final revisionChanged =
        incoming.revision != null && incoming.revision != _editBase.revision;
    final incomingAuthority =
        widget.readEditBase != null ||
        widget.contentRevision != null ||
        !identical(oldWidget.document, widget.document);
    if (fileChanged ||
        (incomingAuthority &&
            !acknowledged &&
            (sourceChanged || revisionChanged))) {
      // An external replacement can reuse a projection ID for a different
      // authored element; discard the previous inspection target.
      _propertiesTargetId = null;
      _releaseSelectionDrag(rebuild: false);
      _pendingTextFocus = null;
      _hasReportedVisibleHeading = false;
      if (fileChanged) {
        _reportSessionNow(
          callback: oldWidget.onSessionChanged,
          documentId: oldDocumentId,
        );
        _resetPerDocumentState();
      }
      _continuousTextEdit = null;
      if (widget.readEditBase != null) {
        // The parent projection may lag an Undo, reload or replacement. Parse
        // the actual authority rather than accepting its revision with old text.
        synchronizeAuthoritativeState(force: true);
      } else {
        _editBase = incoming;
        _documentSelection = null;
        _documentController.replaceDocument(widget.document);
        _initialFocusScheduled = false;
        _scheduleSessionRestore(widget.initialSessionState);
        _scheduleVisibleHeadingReport();
      }
    } else if (oldWidget.onVisibleHeadingChanged !=
        widget.onVisibleHeadingChanged) {
      _hasReportedVisibleHeading = false;
      _scheduleVisibleHeadingReport();
    }
    if (oldWidget.scrollRequest != widget.scrollRequest) {
      _scheduleHeadingScroll();
      _scheduleSearchScroll();
    }
    if (oldWidget.contentRevision != widget.contentRevision) {
      _scheduleSessionReport();
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_handleSelectionFocusOwnerChanged);
    _releaseSelectionDrag(rebuild: false);
    _pendingTextFocus = null;
    widget.clipboardInsertionRegistry?.unregister(_historyInsertionTarget);
    unawaited(_assetDropSubscription?.cancel());
    _itemPositionsListener.itemPositions.removeListener(
      _handleVisibleItemsChanged,
    );
    _documentController.removeListener(_handleDocumentControllerChanged);
    _documentController.dispose();
    for (final controller in _textControllers.values) {
      controller.dispose();
    }
    for (final controller in _tableCellControllers.values) {
      controller.dispose();
    }
    for (final controller in _textUndoControllers.values) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes.values) {
      focusNode.dispose();
    }
    for (final focusNode in _tableCellFocusNodes.values) {
      focusNode.dispose();
    }
    _selectionFocusNode.dispose();
    super.dispose();
  }

  void _resetPerDocumentState() {
    _inputSelections.clear();
    _lastInspectorSelection = null;
    _propertiesTargetId = null;
    for (final controller in _textControllers.values) {
      controller.dispose();
    }
    for (final controller in _tableCellControllers.values) {
      controller.dispose();
    }
    for (final controller in _textUndoControllers.values) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes.values) {
      focusNode.dispose();
    }
    for (final focusNode in _tableCellFocusNodes.values) {
      focusNode.dispose();
    }
    _textControllers.clear();
    _modelTextSelections.clear();
    _tableCellControllers.clear();
    _textUndoControllers.clear();
    _focusNodes.clear();
    _tableCellFocusNodes.clear();
    _blockKeys.clear();
    _tableCellKeys.clear();
    _spellingEditableKeys.clear();
    _tableCellSpellingEditableKeys.clear();
    _pendingInlineKindsByBlockId.clear();
    _activeBlockId = null;
    _activeCellId = null;
    _collapsibleExpansion.clear();
    _continuousTextEdit = null;
    _documentSelection = null;
    _releaseSelectionDrag(rebuild: false);
    _cellSelectAllTarget = null;
    _resetVerticalCaretMovement();
  }

  void _scheduleVisibleHeadingReport() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _handleVisibleItemsChanged();
      }
    });
  }

  void _handleVisibleItemsChanged() {
    if (!mounted) {
      return;
    }
    int? firstVisible;
    for (final position in _itemPositionsListener.itemPositions.value) {
      if (position.itemTrailingEdge <= 0 || position.itemLeadingEdge >= 1) {
        continue;
      }
      if (firstVisible == null || position.index < firstVisible) {
        firstVisible = position.index;
      }
    }
    if (firstVisible == null) {
      return;
    }
    _scheduleSessionReport();
    if (_viewportOutlineStops.isEmpty) {
      return;
    }
    var low = 0;
    var high = _viewportOutlineStops.length - 1;
    DocumentOutlineHeading? heading;
    while (low <= high) {
      final middle = (low + high) >> 1;
      final candidate = _viewportOutlineStops[middle];
      if (candidate.itemIndex <= firstVisible) {
        heading = candidate.heading;
        low = middle + 1;
      } else {
        high = middle - 1;
      }
    }
    final key = heading == null
        ? null
        : '${heading.id}\u0000${heading.editorBlockId ?? ''}'
              '\u0000${heading.sourceStartOffset ?? ''}';
    if (_hasReportedVisibleHeading && _reportedVisibleHeadingKey == key) {
      return;
    }
    _hasReportedVisibleHeading = true;
    _reportedVisibleHeadingKey = key;
    widget.onVisibleHeadingChanged?.call(heading);
  }

  @override
  Widget build(BuildContext context) {
    final colors = BusyMarkSurfaceColors.of(context);
    final authoringGuard = _captureDialogTarget();
    final authoringBlockId = _activeBlockId;
    final commandRegistry =
        BusyMarkCommandRegistryScope.maybeOf(context) ??
        BusyMarkCommandCatalog.metadata;
    final entries = _editableBlockEntries(_documentController.document.blocks);
    final renderEntries = _editorRenderEntries(
      _documentController.document.blocks,
    );
    final outline = _documentController.document.outline;
    final outlineByBlockId = {
      for (final heading in outline)
        if (heading.editorBlockId case final blockId?) blockId: heading,
    };
    final outlineByHeadingId = {
      for (final heading in outline) heading.id: heading,
    };
    _viewportOutlineStops = [
      for (final (index, entry) in renderEntries.indexed)
        if (outlineByBlockId[entry.block.id] ??
                outlineByHeadingId[entry.block.attributes['id']]
            case final heading?)
          (itemIndex: index, heading: heading),
    ];
    _viewportBlockIds = [for (final entry in renderEntries) entry.block.id];
    final blocks = entries.map((entry) => entry.block).toList();
    final blockSelectionActive = _hasBlockSelection;
    final selectionRangesByBlockId = {
      for (final range in _selectedTextRanges(
        inputBlocks: blocks,
        useFieldCoordinates: true,
      ))
        range.block.id: BusyMarkWysiwygSelectionRange(
          start: range.start,
          end: range.end,
        ),
    };
    if (blockSelectionActive) {
      for (final blockId in _selectedBlockIds(blocks)) {
        selectionRangesByBlockId.putIfAbsent(
          blockId,
          () => const BusyMarkWysiwygSelectionRange(start: 0, end: 0),
        );
      }
    }
    final selectedBlockIds = _fullySelectedBlockIds(blocks);
    final editor = BusyMarkCommandShortcuts(
      isComposing: () => _hasActiveClipboardComposition,
      shortcuts: {
        ...commandRegistry.blockedDefaultIntents(const {
          BusyMarkCommandScope.textEditing,
          BusyMarkCommandScope.editor,
          BusyMarkCommandScope.wysiwyg,
        }),
        ...commandRegistry.shortcutIntents(
          scopes: const {
            BusyMarkCommandScope.editor,
            BusyMarkCommandScope.wysiwyg,
          },
          intentFor: BusyMarkContextCommandIntent.new,
        ),
        ...commandRegistry.bindingIntents(
          BusyMarkCommandIds.textPaste,
          const _PasteTextIntent(BusyMarkPasteMode.normal),
        ),
        ...commandRegistry.bindingIntents(
          BusyMarkCommandIds.textPastePlainText,
          const _PasteTextIntent(BusyMarkPasteMode.plainText),
        ),
        ...commandRegistry.bindingIntents(
          BusyMarkCommandIds.textSelectAll,
          const _SelectAllTextIntent(),
        ),
        ...commandRegistry.bindingIntents(
          'text.undo',
          const _UndoEditorIntent(),
        ),
        ...commandRegistry.bindingIntents(
          'text.redo',
          const _RedoEditorIntent(),
        ),
        if (blockSelectionActive)
          ...commandRegistry.bindingIntents(
            BusyMarkCommandIds.textCopy,
            const _CopyBlockSelectionIntent(),
          ),
        if (blockSelectionActive)
          ...commandRegistry.bindingIntents(
            BusyMarkCommandIds.textCut,
            const _CutBlockSelectionIntent(),
          ),
        if (blockSelectionActive)
          const SingleActivator(LogicalKeyboardKey.backspace):
              const _DeleteBlockSelectionIntent(),
        if (blockSelectionActive)
          const SingleActivator(LogicalKeyboardKey.delete):
              const _DeleteBlockSelectionIntent(),
        if (blockSelectionActive)
          ...commandRegistry.bindingIntents(
            'text.escape',
            const _ClearBlockSelectionIntent(),
          ),
      },
      child: Actions(
        actions: {
          BusyMarkContextCommandIntent: BusyMarkContextCommandAction(
            captureTarget: () {
              final guard = _captureDialogTarget();
              final blockId = _activeBlockId, cellId = _activeCellId;
              final target = _activeTextTarget();
              final selection = target?.controller.selection;
              final ranges = [
                for (final r in _selectedTextRanges())
                  (r.block.id, r.start, r.end),
              ];
              return BusyMarkContextCommandSnapshot(
                () =>
                    _isDialogTargetCurrent(guard) &&
                    blockId == _activeBlockId &&
                    cellId == _activeCellId &&
                    selection == _activeTextTarget()?.controller.selection &&
                    listEquals(ranges, [
                      for (final r in _selectedTextRanges())
                        (r.block.id, r.start, r.end),
                    ]),
              );
            },
            isCommandEnabled: _canApplyContextCommand,
            onCommand: _applyContextCommand,
          ),
          _EditorShortcutIntent: CallbackAction<_EditorShortcutIntent>(
            onInvoke: (intent) {
              _applyEditorShortcutAction(intent.action);
              return null;
            },
          ),
          _PasteTextIntent: CallbackAction<_PasteTextIntent>(
            onInvoke: (intent) {
              unawaited(_pasteFromSystemClipboard(intent.mode));
              return null;
            },
          ),
          _SelectAllTextIntent: CallbackAction<_SelectAllTextIntent>(
            onInvoke: (intent) {
              _selectAllForActiveBlock();
              return null;
            },
          ),
          _DeleteBlockSelectionIntent:
              CallbackAction<_DeleteBlockSelectionIntent>(
                onInvoke: (intent) {
                  _deleteBlockSelection();
                  return null;
                },
              ),
          _CopyBlockSelectionIntent: CallbackAction<_CopyBlockSelectionIntent>(
            onInvoke: (intent) {
              _copyBlockSelection();
              return null;
            },
          ),
          _CutBlockSelectionIntent: CallbackAction<_CutBlockSelectionIntent>(
            onInvoke: (intent) {
              _cutBlockSelection();
              return null;
            },
          ),
          _ClearBlockSelectionIntent:
              CallbackAction<_ClearBlockSelectionIntent>(
                onInvoke: (intent) {
                  _clearBlockSelection();
                  return null;
                },
              ),
          _UndoEditorIntent: CallbackAction<_UndoEditorIntent>(
            onInvoke: (intent) {
              _traverseDocumentHistory(redo: false);
              return null;
            },
          ),
          _RedoEditorIntent: CallbackAction<_RedoEditorIntent>(
            onInvoke: (intent) {
              _traverseDocumentHistory(redo: true);
              return null;
            },
          ),
        },
        child: DecoratedBox(
          decoration: BoxDecoration(color: colors.view),
          child: LayoutBuilder(
            builder: (context, constraints) {
              _viewportHeight = constraints.maxHeight.isFinite
                  ? constraints.maxHeight
                  : null;
              _viewportWidth = constraints.maxWidth;
              final documentLayout = _documentLayout;
              final editor = Stack(
                key: _propertyHoverViewportKey,
                children: [
                  Positioned.fill(
                    child: Listener(
                      onPointerSignal: (_) => _cancelSessionRestore(),
                      onPointerPanZoomStart: (_) => _cancelSessionRestore(),
                      onPointerDown: _handleDocumentSelectionContextPointerDown,
                      onPointerUp: _handleDocumentSelectionContextPointerUp,
                      onPointerCancel:
                          _handleDocumentSelectionContextPointerCancel,
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: () {
                          if (_selectionPointer != null) return;
                          _clearBlockSelection();
                          _focusActiveOrFirstBlock();
                        },
                        child: BusyMarkEditorFocusScope(
                          documentId: _documentId,
                          child: Focus(
                            focusNode: _selectionFocusNode,
                            child: ScrollablePositionedList.builder(
                              key: const ValueKey('wysiwyg-document-scroll'),
                              itemScrollController: _itemScrollController,
                              itemPositionsListener: _itemPositionsListener,
                              padding: documentLayout.scrollPadding,
                              itemCount: renderEntries.length,
                              initialScrollIndex: math.max(
                                0,
                                _initialEditingOffset != null &&
                                        (_initialEditingOffset! < 0 ||
                                            _initialEditingOffset! >
                                                constraints.maxHeight)
                                    ? renderEntries.indexWhere(
                                        (entry) => _renderEntryContainsBlock(
                                          entry,
                                          _initialEditingBlockId ?? '',
                                        ),
                                      )
                                    : 0,
                              ),
                              itemBuilder: (context, index) =>
                                  _buildRenderEntry(
                                    context,
                                    renderEntries[index],
                                    documentLayout: documentLayout,
                                    first: index == 0,
                                    selectedBlockIds: selectedBlockIds,
                                    selectionRangesByBlockId:
                                        selectionRangesByBlockId,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_propertyHoverControl() case final control?) control,
                  if (_documentSelection case final selection?
                      when _selectionPointer == null &&
                          _documentController
                                  .blockById(selection.extent.blockId)
                                  ?.kind ==
                              BusyBlockKind.table)
                    Positioned(
                      left: 0,
                      top: 0,
                      width: 1,
                      height: 1,
                      child: ExcludeSemantics(
                        child: IgnorePointer(
                          child: DocumentUndoActions(
                            onUndo: () => _traverseDocumentHistory(redo: false),
                            onRedo: () => _traverseDocumentHistory(redo: true),
                            child: _DocumentSelectionTextInput(
                              key:
                                  GlobalObjectKey<
                                    _DocumentSelectionTextInputState
                                  >(selection),
                              onKeyEvent: _handleDocumentSelectionKeyEvent,
                              onEditingValue: _documentSelectionInputHandler(
                                selection,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  _FloatingWysiwygToolbar(
                    placement: widget.toolbarPlacement,
                    direction: widget.toolbarDirection,
                    visible: _toolbarVisible,
                    maxWidth: math.max(
                      0,
                      constraints.maxWidth - BusyMarkSpacing.lg,
                    ),
                    maxHeight: math.max(
                      0,
                      constraints.maxHeight - BusyMarkSpacing.lg,
                    ),
                    onToggle: () =>
                        setState(() => _toolbarVisible = !_toolbarVisible),
                    onPlacementChanged: widget.onToolbarPlacementChanged,
                    onDirectionChanged: widget.onToolbarDirectionChanged,
                    child: BusyMarkWysiwygToolbar(
                      onMenuCanceled: (menuContext) {
                        if (_isDialogTargetCurrent(authoringGuard)) {
                          _restoreEditingFocusAfterFrame(
                            passive: true,
                            menuContext: menuContext,
                          );
                        }
                      },
                      axis: widget.toolbarDirection._axis,
                      alignEnd: _toolbarAlignedEnd(
                        widget.toolbarPlacement,
                        widget.toolbarDirection,
                      ),
                      onBlockCommand: _applyToolbarBlockCommand,
                      onWritersideInsert: (command) => unawaited(
                        _applyWritersideInsert(
                          command,
                          authoringGuard,
                          authoringBlockId,
                        ),
                      ),
                      isWritersideInsertEnabled: (command) =>
                          _documentController.canInsertWriterside(
                            command,
                            authoringBlockId,
                          ) &&
                          (!{
                                BusyWritersideInsertCommand.include,
                                BusyWritersideInsertCommand.variable,
                              }.contains(command) ||
                              widget.writersideProjectIndex != null),
                      isBlockCommandEnabled: _canApplyBlockCommand,
                      onAdmonitionCommand: (style) {
                        if (!_isDialogTargetCurrent(authoringGuard)) return;
                        _applyToolbarCommand(
                          () => _applyAdmonitionCommand(style),
                        );
                      },
                      admonitionCommandsEnabled: _canApplyAdmonitionCommand(),
                      inlineCommandsEnabled: _hasInlineCommandTarget,
                      semanticCommandsEnabled: _hasSemanticCommandTarget,
                      lineBreakCommandsEnabled: _activeCellId == null,
                      admonitionsEnabled:
                          _documentController.document.isWriterside,
                      onInlineCommand: (command) {
                        if (busyMarkIsSemanticInline(
                              inlineKindForCommand(command),
                            ) &&
                            !_isDialogTargetCurrent(authoringGuard)) {
                          return;
                        }
                        if (busyMarkIsSemanticInline(
                              inlineKindForCommand(command),
                            ) &&
                            _selectedTextRanges().isEmpty &&
                            _activeTextTarget()
                                    ?.controller
                                    .selection
                                    .isCollapsed ==
                                true) {
                          unawaited(_insertSemanticText(command));
                        } else {
                          _applyToolbarCommand(
                            () => _applyInlineCommand(command),
                          );
                        }
                      },
                      onLinkCommand: () =>
                          _applyAsyncToolbarCommand(_applyLinkCommand),
                      onInlineMathCommand:
                          _documentController.document.isXmlTopic
                          ? null
                          : () => _applyToolbarCommand(_applyInlineMathCommand),
                      onDisplayMathCommand:
                          _documentController.document.isXmlTopic
                          ? null
                          : () =>
                                _applyToolbarCommand(_applyDisplayMathCommand),
                      onImageCommand: () =>
                          _applyAsyncToolbarCommand(_applyImageCommand),
                      onInlineImageCommand: () =>
                          _applyAsyncToolbarCommand(_applyInlineImageCommand),
                      onAudioCommand: _supportsAudio
                          ? widget.onAudioCommand
                          : null,
                      onTableCommand: _documentController.document.isXmlTopic
                          ? null
                          : () => _applyAsyncToolbarCommand(_applyTableCommand),
                      onHtmlCommand: _documentController.document.isXmlTopic
                          ? null
                          : () => _applyAsyncToolbarCommand(_applyHtmlCommand),
                      onIndentCommand: () =>
                          _applyToolbarCommand(_applyIndentCommand),
                      onOutdentCommand: () =>
                          _applyToolbarCommand(_applyOutdentCommand),
                      onToggleTaskCommand: () =>
                          _applyToolbarCommand(_applyToggleTaskCommand),
                      onHardBreakCommand: () =>
                          _applyToolbarCommand(_applyHardBreakCommand),
                      onBlankLineCommand: () =>
                          _applyToolbarCommand(_applyBlankLineCommand),
                    ),
                  ),
                ],
              );
              return editor;
            },
          ),
        ),
      ),
    );
    return MarkdownImageProjection(
      source:
          _documentController.document.imageSource ??
          _documentController.document.source,
      child: editor,
    );
  }

  Future<void> _applyWritersideInsert(
    BusyWritersideInsertCommand command,
    _WysiwygDialogTarget guard,
    String? blockId,
  ) async {
    if (!_isDialogTargetCurrent(guard) ||
        !_documentController.canInsertWriterside(command, blockId)) {
      return;
    }
    final target = _documentController.blockById(blockId!)!;
    final capturedId = _documentId;
    final capturedSource = _documentController.markdown;
    final selection = _textControllers[blockId]?.selection;
    final index = widget.writersideProjectIndex;
    final moduleId = widget.writersideModuleId;
    bool current() =>
        capturedId == _documentId &&
        _isDialogTargetCurrent(guard) &&
        identical(widget.writersideProjectIndex, index) &&
        widget.writersideModuleId == moduleId &&
        _documentController.markdown == capturedSource &&
        identical(_documentController.blockById(blockId), target);
    var attributes = <String, String>{};
    if (command == BusyWritersideInsertCommand.video) {
      setState(() {
        _propertiesTargetId = blockId;
      });
      widget.onVideoPropertiesRequested?.call(
        _documentController.document,
        blockId,
      );
      _restoreEditingFocusAfterFrame();
      return;
    }
    if (command == BusyWritersideInsertCommand.include) {
      if (index == null || moduleId == null) return;
      final symbols = index.symbols
          .where(
            (s) =>
                s.moduleId == moduleId &&
                (s.kind == WritersideSymbolKind.element ||
                    s.kind == WritersideSymbolKind.snippet) &&
                s.filePath != _documentController.document.filePath &&
                index.modulesById[moduleId]?.topics
                        .where((t) => t.filePath == s.filePath)
                        .firstOrNull
                        ?.document
                        .elementById(s.name)
                        ?.name !=
                    'topic',
          )
          .toList();
      final files = {for (final s in symbols) s.filePath}.toList()..sort();
      final source = await showBusyMarkMenu<String>(
        context: context,
        focusFirst: true,
        items: [
          for (final file in files)
            BusyMarkPopupMenuItem(value: file, label: p.basename(file)),
        ],
      );
      if (source == null || !current() || !mounted) return;
      final candidates = symbols.where((s) => s.filePath == source).toList();
      final element = await showBusyMarkMenu<WritersideSymbol>(
        context: context,
        focusFirst: true,
        items: [
          for (final candidate in candidates)
            BusyMarkPopupMenuItem(value: candidate, label: candidate.name),
        ],
      );
      if (element == null || !current()) return;
      final topic = index.modulesById[moduleId]?.topics
          .where((t) => t.filePath == source)
          .firstOrNull;
      if (topic == null) return;
      attributes = {'from': topic.fileName, 'element-id': element.name};
    } else if (command == BusyWritersideInsertCommand.variable) {
      if (index == null || moduleId == null) return;
      final names = _documentController.availableVariableReferences(
        index,
        moduleId,
        blockId,
      );
      final name = await showBusyMarkMenu<String>(
        context: context,
        focusFirst: true,
        items: [
          for (final name in names)
            BusyMarkPopupMenuItem(value: name, label: name),
        ],
      );
      if (name == null || !current()) return;
      _reportLiveHistorySession();
      _documentController.insertVariableReference(
        blockId,
        name,
        selection?.isValid == true ? selection!.start : target.plainText.length,
        selection?.isValid == true ? selection!.end : target.plainText.length,
      );
      _emitMarkdown();
      _restoreEditingFocusAfterFrame();
      return;
    }
    if (!current() || !mounted) return;
    _reportLiveHistorySession();
    final inserted = _documentController.insertWriterside(
      command,
      blockId,
      title: busyMarkWritersideInsertLabel(context, command),
      attributes: attributes,
    );
    if (inserted == null) return;
    _emitMarkdown();
    setState(() {
      _propertiesTargetId = inserted;
    });
    final block = _documentController.blockById(inserted);
    final content = block == null
        ? null
        : _firstEditableBlockIn(_editorRenderEntries(block.children));
    if (content != null) {
      _focusBlockAfterFrame(content.id, offset: 0);
    } else {
      _restoreEditingFocusAfterFrame();
    }
  }

  Map<String, String> _publishedProperties(BusyBlock block) {
    final resolver = WritersideEffectiveProperties(
      settings: widget.writersideSettings,
      resolvedValues:
          widget.resolvedWritersideProperties[block.sourceSpan?.startOffset] ??
          const {},
    );
    final tag = WritersideEditingAdapter.tagForBlock(block);
    final list = _documentController
        .elementPath(block.id)
        .where((b) => b.attributes['element'] == 'deflist' && b.id != block.id)
        .lastOrNull;
    final parent = list == null
        ? null
        : resolver.defaultsFor('deflist', list.attributes);
    return {
      ...block.attributes,
      'busymark-effective-collapsible':
          resolver
              .resolve(
                tag,
                'collapsible',
                block.attributes,
                definitionList: parent,
              )
              .value ??
          '',
      'busymark-effective-default-state':
          resolver
              .resolve(
                tag,
                'default-state',
                block.attributes,
                definitionList: parent,
              )
              .value ??
          '',
    };
  }

  Widget _buildStructuredEntry(
    BuildContext context,
    _EditorRenderEntry entry, {
    required BusyMarkDocumentLayoutSpec documentLayout,
    required Set<String> selectedBlockIds,
    required Map<String, BusyMarkWysiwygSelectionRange>
    selectionRangesByBlockId,
  }) {
    final block = entry.block;
    final tag = block.attributes['element'];
    final title = WritersideEditingAdapter.titleElements.contains(tag);
    final published = _publishedProperties(block);
    final collapsible =
        tag != 'deflist' && busyMarkWritersideIsCollapsible(published);
    final expanded =
        !collapsible ||
        (_collapsibleExpansion[block.id] ??
            busyMarkWritersideInitiallyExpanded(published));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _propertyHoverRegion(
          block,
          Row(
            children: [
              if (collapsible)
                BusyMarkHeaderIconButton(
                  icon: expanded
                      ? BusyMarkGlyphs.downArrow
                      : BusyMarkGlyphs.upArrow,
                  tooltip: expanded
                      ? context.l10n.collapseKind(
                          writersideElementLabel(
                            context,
                            block,
                            _documentController.document,
                          ),
                        )
                      : context.l10n.expandKind(
                          writersideElementLabel(
                            context,
                            block,
                            _documentController.document,
                          ),
                        ),
                  onPressed: () => setState(
                    () => _collapsibleExpansion[block.id] = !expanded,
                  ),
                ),
              Expanded(
                child: title
                    ? _buildEditableBlockField(
                        block,
                        first: false,
                        listRunEnd: false,
                        selectedBlockIds: selectedBlockIds,
                        selectionRangesByBlockId: selectionRangesByBlockId,
                      )
                    : Text(
                        writersideElementLabel(
                          context,
                          block,
                          _documentController.document,
                        ),
                        style: busyMarkSectionHeaderStyle(context),
                      ),
              ),
            ],
          ),
          scope: 'header',
        ),
        if (expanded)
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: tag == 'topic' || tag == 'chapter'
                  ? 0
                  : BusyMarkSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final child
                    in entry.children ?? const <_EditorRenderEntry>[])
                  _buildRenderEntry(
                    context,
                    child,
                    documentLayout: documentLayout,
                    applyDocumentFrame: false,
                    selectedBlockIds: selectedBlockIds,
                    selectionRangesByBlockId: selectionRangesByBlockId,
                  ),
              ],
            ),
          ),
      ],
    );
  }

  BusyMarkDocumentLayoutSpec get _documentLayout {
    final base =
        widget.documentLayout ??
        BusyMarkDocumentLayoutSpec.standalone.withEditingToolbar(
          placement: widget.toolbarPlacement,
          direction: widget.toolbarDirection,
        );
    if (!_documentController.document.isWriterside) return base;
    // Reserve a stable margin. Pointer entry never changes content width.
    return BusyMarkDocumentLayoutSpec(
      minimumInsets: base.minimumInsets.copyWith(
        left: base.minimumInsets.left + BusyMarkSizes.iconButton,
        right: base.minimumInsets.right + BusyMarkSizes.iconButton,
      ),
      maxContentWidth: base.maxContentWidth,
    );
  }

  Widget _propertyHoverRegion(
    BusyBlock block,
    Widget child, {
    String scope = 'block',
  }) {
    if (!_documentController.document.isWriterside) return child;
    final token = '${block.id}:$scope';
    return Builder(
      builder: (regionContext) {
        void updateHover(PointerEvent _) {
          final previous = _propertyHoverEntries[token];
          final anchor = regionContext.findRenderObject();
          final ambientDirection = Directionality.of(regionContext);
          if (identical(previous?.hovered, block) &&
              identical(previous?.anchor, anchor) &&
              previous?.ambientDirection == ambientDirection &&
              previous?.generation == _documentGeneration &&
              previous?.revision == widget.contentRevision) {
            return;
          }
          if (anchor is! RenderBox || !anchor.attached) return;
          final path = _documentController.elementPath(block.id);
          final parent = path.length < 2 ? null : path[path.length - 2];
          final inspected =
              block.kind == BusyBlockKind.paragraph &&
                  parent?.attributes['element'] == 'li' &&
                  parent!.children
                          .where((b) => !b.isSourceOnly)
                          .firstOrNull
                          ?.id ==
                      block.id
              ? parent
              : block;
          _propertyHoverEntries[token] = (
            block: inspected,
            hovered: block,
            ambientDirection: ambientDirection,
            anchor: anchor,
            depth: inspected.id == block.id ? path.length : path.length - 1,
            generation: _documentGeneration,
            revision: widget.contentRevision,
            direction: busyMarkWysiwygBlockTextDirection(
              block,
              fallback: Directionality.of(context),
            ),
          );
          final active = _propertyHoverEntries.entries
              .reduce((a, b) => a.value.depth > b.value.depth ? a : b)
              .key;
          if (_propertyHoverScope != active ||
              previous?.ambientDirection != ambientDirection ||
              !identical(previous?.anchor, anchor) ||
              previous?.generation != _documentGeneration ||
              previous?.revision != widget.contentRevision ||
              !identical(previous?.block, inspected)) {
            setState(() => _propertyHoverScope = active);
          }
        }

        return MouseRegion(
          onEnter: updateHover,
          onHover: updateHover,
          onExit: (_) {
            _propertyHoverEntries.remove(token);
            _schedulePropertyHoverExit();
          },
          child: child,
        );
      },
    );
  }

  void _schedulePropertyHoverExit() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _propertyMarginHovered) return;
      final active = _propertyHoverEntries.isEmpty
          ? null
          : _propertyHoverEntries.entries
                .reduce((a, b) => a.value.depth > b.value.depth ? a : b)
                .key;
      if (_propertyHoverScope != active) {
        setState(() => _propertyHoverScope = active);
      }
    });
  }

  Widget? _propertyHoverControl() {
    final scope = _propertyHoverScope;
    if (scope == null) return null;
    // Retain the captured occurrence while crossing into its margin button.
    final capture = _propertyHoverEntries[scope] ?? _propertyHoverCapture;
    if (capture == null ||
        capture.generation != _documentGeneration ||
        capture.revision != widget.contentRevision) {
      return null;
    }
    _propertyHoverCapture = capture;
    final anchor = capture.anchor;
    final viewport = _propertyHoverViewportKey.currentContext
        ?.findRenderObject();
    if (!anchor.attached ||
        viewport is! RenderBox ||
        !viewport.hasSize ||
        !anchor.hasSize) {
      return null;
    }
    final origin = viewport.globalToLocal(anchor.localToGlobal(Offset.zero));
    final size = BusyMarkSizes.iconButton;
    final left = capture.direction == TextDirection.rtl
        ? origin.dx + anchor.size.width
        : origin.dx - size;
    final top = origin.dy
        .clamp(
          math.min(
            _documentLayout.minimumInsets.top,
            math.max(0, viewport.size.height - size),
          ),
          math.max(0, viewport.size.height - size),
        )
        .toDouble();
    return Positioned(
      left: left.clamp(0, math.max(0, viewport.size.width - size)).toDouble(),
      top: top,
      width: size,
      height: size,
      child: MouseRegion(
        onEnter: (_) => _propertyMarginHovered = true,
        onExit: (_) {
          _propertyMarginHovered = false;
          _schedulePropertyHoverExit();
        },
        child: BusyMarkHeaderIconButton(
          key: ValueKey('writerside-inspect-${capture.block.id}'),
          icon: BusyMarkGlyphs.settings,
          tooltip: context.l10n.wsElementProperties,
          onPressed: () {
            if (capture.generation != _documentGeneration ||
                capture.revision != widget.contentRevision ||
                !identical(
                  _documentController.blockById(capture.block.id),
                  capture.block,
                )) {
              return;
            }
            setState(() {
              _propertiesTargetId = capture.block.id;
            });
            _publishInspectorTarget(
              explicit: true,
              multiple: false,
              inspectInline: false,
            );
          },
        ),
      ),
    );
  }

  Widget _buildRenderEntry(
    BuildContext context,
    _EditorRenderEntry entry, {
    required BusyMarkDocumentLayoutSpec documentLayout,
    bool applyDocumentFrame = true,
    bool first = false,
    required Set<String> selectedBlockIds,
    required Map<String, BusyMarkWysiwygSelectionRange>
    selectionRangesByBlockId,
  }) {
    final block = entry.block;
    final blockTextDirection = busyMarkWysiwygBlockTextDirection(
      block,
      fallback: Directionality.of(context),
    );
    final content = busyMarkIsWritersideContainer(block)
        ? _buildStructuredEntry(
            context,
            entry,
            documentLayout: documentLayout,
            selectedBlockIds: selectedBlockIds,
            selectionRangesByBlockId: selectionRangesByBlockId,
          )
        : entry.collapsible
        ? _buildCollapsibleEntry(
            context,
            entry,
            documentLayout: documentLayout,
            first: first,
            selectedBlockIds: selectedBlockIds,
            selectionRangesByBlockId: selectionRangesByBlockId,
          )
        : entry.children == null
        ? _buildEditableBlockField(
            block,
            first: first,
            listRunEnd: entry.listRunEnd,
            selectedBlockIds: selectedBlockIds,
            selectionRangesByBlockId: selectionRangesByBlockId,
          )
        : _buildBlockquoteEntry(
            context,
            entry,
            documentLayout: documentLayout,
            blockTextDirection: blockTextDirection,
            selectedBlockIds: selectedBlockIds,
            selectionRangesByBlockId: selectionRangesByBlockId,
          );
    final indentedContent = Padding(
      padding: EdgeInsetsDirectional.only(
        start: entry.depth * BusyMarkSizes.documentListIndent,
      ).resolve(blockTextDirection),
      child: content,
    );
    if (!applyDocumentFrame) {
      return indentedContent;
    }
    return BusyMarkDocumentContentFrame(
      layout: documentLayout,
      contentKey: first ? const ValueKey('wysiwyg-document-content') : null,
      child: indentedContent,
    );
  }

  Widget _buildCollapsibleEntry(
    BuildContext context,
    _EditorRenderEntry entry, {
    required BusyMarkDocumentLayoutSpec documentLayout,
    required bool first,
    required Set<String> selectedBlockIds,
    required Map<String, BusyMarkWysiwygSelectionRange>
    selectionRangesByBlockId,
  }) {
    final block = entry.block;
    final heading = block.kind == BusyBlockKind.heading;
    final title = heading
        ? block.plainText
        : _wysiwygCollapsibleTitle(context, block);
    final header = heading
        ? _buildEditableBlockField(
            block,
            first: first,
            listRunEnd: false,
            selectedBlockIds: selectedBlockIds,
            selectionRangesByBlockId: selectionRangesByBlockId,
          )
        : Text(
            title,
            style: block.kind == BusyBlockKind.codeBlock
                ? busyMarkDocumentCodeTextStyle(context)
                : busyMarkDocumentBodyTextStyle(
                    context,
                  ).copyWith(fontWeight: FontWeight.w600),
          );
    final children = entry.children;
    final expandedChild = children == null
        ? _buildEditableBlockField(
            block,
            first: false,
            listRunEnd: entry.listRunEnd,
            selectedBlockIds: selectedBlockIds,
            selectionRangesByBlockId: selectionRangesByBlockId,
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, child) in children.indexed)
                _buildRenderEntry(
                  context,
                  child,
                  documentLayout: documentLayout,
                  applyDocumentFrame: false,
                  first: index == 0,
                  selectedBlockIds: selectedBlockIds,
                  selectionRangesByBlockId: selectionRangesByBlockId,
                ),
            ],
          );
    return BusyMarkDocumentCollapsible(
      key: ValueKey('wysiwyg-collapsible-${block.id}'),
      initiallyExpanded: busyMarkWritersideInitiallyExpanded(
        _publishedProperties(block),
      ),
      expanded:
          _collapsibleExpansion[block.id] ??
          busyMarkWritersideInitiallyExpanded(_publishedProperties(block)),
      onExpansionChanged: (expanded) {
        setState(() => _collapsibleExpansion[block.id] = expanded);
      },
      kindLabel: title,
      framed: !heading,
      toggleOnHeaderTap: false,
      margin: heading
          ? (first
                ? BusyMarkInsets.documentHeadingBlock.copyWith(top: 0)
                : BusyMarkInsets.documentHeadingBlock)
          : const EdgeInsets.symmetric(vertical: BusyMarkSpacing.xs),
      header: _propertyHoverRegion(block, header, scope: 'header'),
      child: expandedChild,
    );
  }

  String _wysiwygCollapsibleTitle(BuildContext context, BusyBlock block) {
    final configured = block
        .attributes[busyMarkWritersideCollapsedTitleAttribute]
        ?.trim();
    if (configured != null && configured.isNotEmpty) {
      return configured;
    }
    if (block.kind == BusyBlockKind.codeBlock) {
      final firstLine = block.plainText
          .split('\n')
          .map((line) => line.trim())
          .firstWhere((line) => line.isNotEmpty, orElse: () => '');
      return firstLine.isEmpty ? context.l10n.codeBlock : firstLine;
    }
    return block.attributes['title']?.trim().isNotEmpty == true
        ? block.attributes['title']!.trim()
        : block.plainText;
  }

  Widget _buildBlockquoteEntry(
    BuildContext context,
    _EditorRenderEntry entry, {
    required BusyMarkDocumentLayoutSpec documentLayout,
    required TextDirection blockTextDirection,
    required Set<String> selectedBlockIds,
    required Map<String, BusyMarkWysiwygSelectionRange>
    selectionRangesByBlockId,
  }) {
    final children = entry.children!;
    final firstEditableBlock = _firstEditableBlockIn(children);
    final onTap = firstEditableBlock == null
        ? null
        : () {
            _handleBlockFocused(firstEditableBlock.id);
            _focusNodeFor(firstEditableBlock).requestFocus();
          };
    final child = Builder(
      builder: (quoteContext) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, child) in children.indexed)
            _buildRenderEntry(
              quoteContext,
              child,
              documentLayout: documentLayout,
              applyDocumentFrame: false,
              first: index == 0,
              selectedBlockIds: selectedBlockIds,
              selectionRangesByBlockId: selectionRangesByBlockId,
            ),
        ],
      ),
    );
    final style = busyAdmonitionStyleFromName(entry.block.attributes['style']);
    final admonition =
        entry.block.attributes[busyMarkWritersideAdmonitionAttribute] ==
            'true' &&
        style != BusyAdmonitionStyle.quote;
    return Directionality(
      textDirection: blockTextDirection,
      child: admonition
          ? BusyMarkDocumentAdmonition(
              key: ValueKey('wysiwyg-blockquote-${entry.block.id}'),
              style: style?.name,
              onTap: onTap,
              child: child,
            )
          : BusyMarkDocumentCallout(
              key: ValueKey('wysiwyg-blockquote-${entry.block.id}'),
              icon: BusyMarkGlyphs.blockquote,
              onTap: onTap,
              child: child,
            ),
    );
  }

  BusyBlock? _firstEditableBlockIn(List<_EditorRenderEntry> entries) {
    for (final entry in entries) {
      final children = entry.children;
      if (children == null) {
        return entry.block;
      }
      final descendant = _firstEditableBlockIn(children);
      if (descendant != null) {
        return descendant;
      }
    }
    return null;
  }

  Widget _buildEditableBlockField(
    BusyBlock block, {
    required bool first,
    required bool listRunEnd,
    required Set<String> selectedBlockIds,
    required Map<String, BusyMarkWysiwygSelectionRange>
    selectionRangesByBlockId,
  }) {
    final documentFilePath = _documentController.document.filePath;
    return _propertyHoverRegion(
      block,
      DocumentUndoActions(
        onUndo: () => _traverseDocumentHistory(redo: false),
        onRedo: () => _traverseDocumentHistory(redo: true),
        child: BusyMarkWysiwygBlockField(
          key: _blockKeyFor(block.id),
          block: block,
          first: first,
          listRunEnd: listRunEnd,
          documentFilePath: documentFilePath,
          workspaceRoot: widget.workspaceRoot,
          writersideRoot: widget.writersideRoot,
          imagesDir: widget.imagesDir,
          allowRemoteImages: widget.allowRemoteImages,
          onMathDiagnostic: widget.onMathDiagnostic,
          controller: _textControllerFor(block),
          undoController: _textUndoControllerFor(block),
          focusNode: _focusNodeFor(block),
          selected: selectedBlockIds.contains(block.id),
          selectionRange: selectionRangesByBlockId[block.id],
          documentSelectionActive: _hasBlockSelection,
          // The originating field must stop its local drag once the document owns
          // it; otherwise EditableText refocuses and scrolls that field's caret.
          documentSelectionDragging:
              _hasBlockSelection && _pointerSelectionAnchor != null,
          onPointerDown: (event) => _handleBlockPointerDown(block.id, event),
          onPointerMove: _handleBlockPointerMove,
          onPointerUp: _handleBlockPointerUp,
          onPointerCancel: _handleBlockPointerCancel,
          onFocused: () => _handleBlockFocused(block.id),
          onCut: _cutCurrentSelection,
          onCopy: _copyCurrentSelection,
          onPaste: () =>
              unawaited(_pasteFromSystemClipboard(BusyMarkPasteMode.normal)),
          onPastePlainText: () =>
              unawaited(_pasteFromSystemClipboard(BusyMarkPasteMode.plainText)),
          readPasteAvailability: _readContextMenuPasteAvailability,
          onCopyPlainText: _copyCurrentSelectionAsPlainText,
          onRefineWithAi: widget.onAiEdit == null
              ? null
              : () => unawaited(_runAiEdit(blockId: block.id)),
          prepareReadAloud: (_) => _prepareReadAloudSelection(),
          onChanged: (value) =>
              _handleBlockTextChanged(documentFilePath, block.id, value),
          onTableCellChanged: (cellId, value) => _handleTableCellTextChanged(
            documentFilePath,
            block.id,
            cellId,
            value,
          ),
          onTableCellSourceChanged: (cellId, value) =>
              _handleTableCellSourceChanged(
                documentFilePath,
                block.id,
                cellId,
                value,
              ),
          tableCellController: _tableCellControllerFor,
          tableCellUndoController: _textUndoControllerFor,
          tableCellFocusNode: (cell) => _tableCellFocusNodeFor(block.id, cell),
          tableCellKey: _tableCellKeyFor,
          spellingRanges: _spellingRangesForBlock(block.id),
          spellingEditableKey: _spellingEditableKeyFor(block.id),
          tableCellSpellingRanges: _spellingRangesForCell,
          tableCellSpellingEditableKey: _tableCellSpellingEditableKeyFor,
          spellingMenuReader: widget.readSpellingMenuItems == null
              ? null
              : (offset) => widget.readSpellingMenuItems!(
                  SpellingRichBlockTarget(
                    blockId: block.id,
                    documentGeneration: _documentGeneration,
                  ),
                  offset,
                ),
          tableCellSpellingMenuReader: widget.readSpellingMenuItems == null
              ? null
              : (cellId) =>
                    (offset) => widget.readSpellingMenuItems!(
                      SpellingRichTableCellTarget(
                        tableBlockId: block.id,
                        cellId: cellId,
                        documentGeneration: _documentGeneration,
                      ),
                      offset,
                    ),
          onCheckSpelling: widget.onCheckSpelling,
          onTableCellFocused: (cellId) =>
              _handleTableCellFocused(block.id, cellId),
          onTableRowInserted: (rowIndex, {required after}) =>
              _handleTableRowInserted(block.id, rowIndex, after: after),
          onTableRowDeleted: (rowIndex) =>
              _handleTableRowDeleted(block.id, rowIndex),
          onTableColumnInserted: (columnIndex, {required after}) =>
              _handleTableColumnInserted(block.id, columnIndex, after: after),
          onTableColumnDeleted: (columnIndex) =>
              _handleTableColumnDeleted(block.id, columnIndex),
          onTableColumnAlignmentChanged: (columnIndex, alignment) =>
              _handleTableColumnAlignmentChanged(
                block.id,
                columnIndex,
                alignment,
              ),
          onTableDeleted: () => _handleTableDeleted(block.id),
          onImageEditRequested: () =>
              unawaited(_handleImageBlockEditRequested(block.id)),
          onHtmlEditRequested: () =>
              unawaited(_handleHtmlBlockEditRequested(block.id)),
          onTaskChanged: (checked) =>
              _handleTaskCheckedChanged(block.id, checked),
          editRevision: widget.visualizationRevision + _documentGeneration,
        ),
      ),
    );
  }

  bool _toolbarAlignedEnd(
    EditorToolbarPlacement placement,
    EditorToolbarDirection direction,
  ) {
    return direction == EditorToolbarDirection.horizontal
        ? placement._isRight
        : !placement._isTop;
  }

  void _syncBlockControllers() {
    final blocks = _editableBlocks(_documentController.document.blocks);
    final ids = {for (final block in blocks) block.id};
    final blockById = {for (final block in blocks) block.id: block};
    final tableCells = _tableCellEntries(_documentController.document.blocks);
    final cellIds = {for (final entry in tableCells) entry.cell.id};
    final cellById = {
      for (final entry in tableCells) entry.cell.id: entry.cell,
    };
    for (final entry in _textControllers.entries) {
      final block = blockById[entry.key];
      if (block != null) {
        entry.value.updateFromBlock(block);
      }
    }
    for (final id in _textControllers.keys.toList()) {
      if (!ids.contains(id)) {
        _inputSelections.remove(id);
        _textControllers.remove(id)?.dispose();
        _modelTextSelections.remove(id);
      }
    }
    for (final entry in _tableCellControllers.entries) {
      final cell = cellById[entry.key];
      if (cell != null) {
        entry.value.updateFromBlock(cell);
      }
    }
    for (final id in _tableCellControllers.keys.toList()) {
      if (!cellIds.contains(id)) {
        _inputSelections.remove(id);
        _tableCellControllers.remove(id)?.dispose();
      }
    }
    for (final id in _focusNodes.keys.toList()) {
      if (!ids.contains(id)) {
        _focusNodes.remove(id)?.dispose();
      }
    }
    for (final id in _tableCellFocusNodes.keys.toList()) {
      if (!cellIds.contains(id)) {
        _tableCellFocusNodes.remove(id)?.dispose();
      }
    }
    for (final id in _textUndoControllers.keys.toList()) {
      if (!ids.contains(id) && !cellIds.contains(id)) {
        _textUndoControllers.remove(id)?.dispose();
      }
    }
    for (final id in _blockKeys.keys.toList()) {
      if (!ids.contains(id)) {
        _blockKeys.remove(id);
      }
    }
    for (final id in _spellingEditableKeys.keys.toList()) {
      if (!ids.contains(id)) {
        _spellingEditableKeys.remove(id);
      }
    }
    for (final id in _tableCellKeys.keys.toList()) {
      if (!cellIds.contains(id)) {
        _tableCellKeys.remove(id);
      }
    }
    for (final id in _tableCellSpellingEditableKeys.keys.toList()) {
      if (!cellIds.contains(id)) {
        _tableCellSpellingEditableKeys.remove(id);
      }
    }
    for (final id in _pendingInlineKindsByBlockId.keys.toList()) {
      if (!ids.contains(id)) {
        _pendingInlineKindsByBlockId.remove(id);
      }
    }
    final documentSelection = _documentSelection;
    if (documentSelection != null &&
        (!ids.contains(documentSelection.anchor.blockId) ||
            !ids.contains(documentSelection.extent.blockId))) {
      _documentSelection = null;
    }
    if (_activeBlockId == null || !ids.contains(_activeBlockId)) {
      _activeBlockId = blocks.isEmpty ? null : blocks.first.id;
      _activeCellId = null;
    } else if (_activeCellId != null && !cellIds.contains(_activeCellId)) {
      _activeCellId = null;
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _handleDocumentControllerChanged() {
    _documentGeneration++;
    _propertyHoverEntries.clear();
    _propertyHoverScope = null;
    _propertyMarginHovered = false;
    _syncBlockControllers();
    _scheduleSessionReport();
  }

  _WysiwygDialogTarget _captureDialogTarget() {
    return _WysiwygDialogTarget(
      filePath: _documentController.document.filePath,
      generation: _documentGeneration,
    );
  }

  bool _isDialogTargetCurrent(_WysiwygDialogTarget target) {
    return mounted &&
        target.filePath == _documentController.document.filePath &&
        target.generation == _documentGeneration;
  }

  BusyMarkWysiwygTextController _textControllerFor(BusyBlock block) {
    final controller = _textControllers.putIfAbsent(block.id, () {
      final created = BusyMarkWysiwygTextController(
        text: busyMarkWysiwygEditableText(block),
        ranges: busyMarkWysiwygBlockContainsMath(block)
            ? const []
            : busyInlineStyleRanges(block.inlines),
      );
      created.addListener(
        () => _handleTextControllerActivity(block.id, created),
      );
      return created;
    });
    controller.updateFromBlock(block);
    return controller;
  }

  UndoHistoryController _textUndoControllerFor(BusyBlock block) {
    return _textUndoControllers.putIfAbsent(
      block.id,
      UndoHistoryController.new,
    );
  }

  BusyMarkWysiwygTextController _tableCellControllerFor(BusyBlock cell) {
    final controller = _tableCellControllers.putIfAbsent(cell.id, () {
      final created = BusyMarkWysiwygTextController(
        text: busyMarkWysiwygEditableText(cell),
        ranges: busyMarkWysiwygBlockContainsMath(cell)
            ? const []
            : busyInlineStyleRanges(cell.inlines),
      );
      created.addListener(
        () => _handleTextControllerActivity(cell.id, created),
      );
      return created;
    });
    controller.updateFromBlock(cell);
    return controller;
  }

  void _handleTextControllerActivity(
    String targetId,
    TextEditingController controller,
  ) {
    _rememberModelTextSelection(targetId, controller);
    if (_documentController.document.isWriterside &&
        _activeBlockId == targetId &&
        mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    }
    if (_cellSelectAllTarget == targetId) _cellSelectAllTarget = null;
    _scheduleSessionReport();
    final blockForSelection = _documentController.blockById(targetId);
    if (blockForSelection != null &&
        busyMarkWysiwygEditableText(blockForSelection) == controller.text &&
        controller.selection.isValid) {
      _inputSelections[targetId] = controller.selection;
    }
    final continuous = _continuousTextEdit;
    if (continuous == null || continuous.targetId != targetId) {
      return;
    }
    final block = _documentController.blockById(targetId);
    if (block == null ||
        busyMarkWysiwygEditableText(block) != controller.text ||
        !controller.selection.isValid) {
      return;
    }
    if (controller.selection !=
        TextSelection.collapsed(offset: continuous.caret)) {
      _continuousTextEdit = null;
    }
  }

  void _rememberModelTextSelection(
    String targetId,
    TextEditingController controller,
  ) {
    if (identical(_textControllers[targetId], controller) &&
        controller.text == _documentController.blockText(targetId) &&
        controller.selection.isValid) {
      _modelTextSelections[targetId] = controller.selection;
    }
  }

  FocusNode _tableCellFocusNodeFor(String tableBlockId, BusyBlock cell) {
    final focusNode = _tableCellFocusNodes.putIfAbsent(
      cell.id,
      () => FocusNode(
        debugLabel: 'BusyMark WYSIWYG table cell ${cell.id}',
        onKeyEvent: (node, event) =>
            _handleTableCellKeyEvent(tableBlockId, cell.id, event),
      ),
    );
    focusNode.onKeyEvent = (node, event) =>
        _handleTableCellKeyEvent(tableBlockId, cell.id, event);
    return focusNode;
  }

  GlobalKey _tableCellKeyFor(String cellId) {
    return _tableCellKeys.putIfAbsent(cellId, GlobalKey.new);
  }

  GlobalKey _tableCellSpellingEditableKeyFor(String cellId) {
    return _tableCellSpellingEditableKeys.putIfAbsent(cellId, GlobalKey.new);
  }

  List<TextRange> _spellingRangesForCell(String cellId) => [
    for (final annotation in widget.spellingAnnotations)
      if (annotation.target
          case SpellingRichTableCellTarget(
            cellId: final targetCellId,
            :final documentGeneration,
          )
          when targetCellId == cellId &&
              documentGeneration == _documentGeneration)
        TextRange(start: annotation.start, end: annotation.end),
  ];

  FocusNode _focusNodeFor(BusyBlock block) {
    final focusNode = _focusNodes.putIfAbsent(
      block.id,
      () => FocusNode(
        debugLabel: 'BusyMark WYSIWYG ${block.id}',
        onKeyEvent: (node, event) => _handleBlockKeyEvent(block.id, event),
      ),
    );
    focusNode.onKeyEvent = (node, event) =>
        _handleBlockKeyEvent(block.id, event);
    return focusNode;
  }

  List<BusyBlock> _editableBlocks(List<BusyBlock> blocks) {
    return [for (final entry in _editableBlockEntries(blocks)) entry.block];
  }

  List<_TableCellEntry> _tableCellEntries(List<BusyBlock> blocks) {
    final cells = <_TableCellEntry>[];
    void visit(List<BusyBlock> candidates) {
      for (final block in candidates) {
        if (block.kind == BusyBlockKind.table) {
          for (final row in block.children) {
            for (final cell in row.children) {
              cells.add(_TableCellEntry(table: block, cell: cell));
            }
          }
        } else {
          visit(block.children);
        }
      }
    }

    visit(blocks);
    return cells;
  }

  _TableCellEntry? _tableCellEntry(String cellId) {
    return _tableCellEntries(
      _documentController.document.blocks,
    ).where((entry) => entry.cell.id == cellId).firstOrNull;
  }

  List<_EditableBlockEntry> _editableBlockEntries(
    List<BusyBlock> blocks, [
    int depth = 0,
  ]) {
    final entries = <_EditableBlockEntry>[];
    for (final block in blocks) {
      if (block.kind == BusyBlockKind.frontMatter || block.isSourceOnly) {
        continue;
      }
      if (block.attributes['busymark-list-form'] == 'markdown') {
        entries.addAll(_editableBlockEntries(block.children, depth));
        continue;
      }
      if (_isStructuralBlockquote(block)) {
        entries.addAll(_editableBlockEntries(block.children, depth));
        continue;
      }
      entries.add(_EditableBlockEntry(block: block, depth: depth));
      if (_showsNestedEditorBlocks(block)) {
        entries.addAll(_editableBlockEntries(block.children, depth + 1));
      }
    }
    return entries;
  }

  List<_EditorRenderEntry> _editorRenderEntries(
    List<BusyBlock> blocks, [
    int depth = 0,
  ]) {
    final entries = <_EditorRenderEntry>[];
    final visibleBlocks = blocks
        .where(
          (block) =>
              block.kind != BusyBlockKind.frontMatter && !block.isSourceOnly,
        )
        .toList();
    var index = 0;
    while (index < visibleBlocks.length) {
      final block = visibleBlocks[index];
      if (block.attributes['busymark-list-form'] == 'markdown') {
        entries.addAll(_editorRenderEntries(block.children, depth));
        index++;
        continue;
      }
      if (busyMarkIsWritersideContainer(block)) {
        if ({'topic', 'chapter'}.contains(block.attributes['element']) &&
            !busyMarkWritersideIsCollapsible(_publishedProperties(block))) {
          entries.add(
            _EditorRenderEntry.blockquote(
              block: block,
              depth: depth,
              children: const [],
            ),
          );
          entries.addAll(_editorRenderEntries(block.children, depth));
          index++;
          continue;
        }
        entries.add(
          _EditorRenderEntry.blockquote(
            block: block,
            depth: depth,
            collapsible:
                block.attributes['element'] != 'deflist' &&
                (busyMarkWritersideIsCollapsible(_publishedProperties(block)) ||
                    block.attributes['element'] == 'def' &&
                        _documentController
                            .elementPath(block.id)
                            .any(
                              (b) =>
                                  b.attributes['element'] == 'deflist' &&
                                  busyMarkWritersideIsCollapsible(
                                    _publishedProperties(b),
                                  ),
                            )),
            children: _editorRenderEntries(block.children),
          ),
        );
        index++;
        continue;
      }
      if (_isWritersideCollapsibleHeading(block)) {
        final level = int.tryParse(block.attributes['level'] ?? '') ?? 6;
        var end = index + 1;
        while (end < visibleBlocks.length) {
          final candidate = visibleBlocks[end];
          if (candidate.kind == BusyBlockKind.heading &&
              (int.tryParse(candidate.attributes['level'] ?? '') ?? 6) <=
                  level) {
            break;
          }
          end += 1;
        }
        entries.add(
          _EditorRenderEntry.collapsible(
            block: block,
            depth: depth,
            children: _editorRenderEntries(
              visibleBlocks.sublist(index + 1, end),
              depth,
            ),
          ),
        );
        index = end;
        continue;
      }
      if (_isStructuralBlockquote(block)) {
        entries.add(
          _EditorRenderEntry.blockquote(
            block: block,
            depth: depth,
            children: _editorRenderEntries(block.children),
          ),
        );
        index += 1;
        continue;
      }
      final nextBlock = index + 1 < visibleBlocks.length
          ? visibleBlocks[index + 1]
          : null;
      final entry = _isWritersideCollapsibleLeaf(block)
          ? _EditorRenderEntry.collapsible(
              block: block,
              depth: depth,
              listRunEnd:
                  _isListItemBlock(block) &&
                  (nextBlock == null || !_isListItemBlock(nextBlock)),
            )
          : _EditorRenderEntry.block(
              block: block,
              depth: depth,
              listRunEnd:
                  _isListItemBlock(block) &&
                  (nextBlock == null || !_isListItemBlock(nextBlock)),
            );
      entries.add(entry);
      if (_showsNestedEditorBlocks(block)) {
        entries.addAll(_editorRenderEntries(block.children, depth + 1));
      }
      index += 1;
    }
    return entries;
  }

  bool _isWritersideCollapsibleHeading(BusyBlock block) {
    return _documentController.document.mode ==
            MarkdownMode.writersideMarkdown &&
        block.kind == BusyBlockKind.heading &&
        busyMarkWritersideIsCollapsible(_publishedProperties(block));
  }

  bool _isWritersideCollapsibleLeaf(BusyBlock block) {
    return _documentController.document.mode ==
            MarkdownMode.writersideMarkdown &&
        block.kind != BusyBlockKind.heading &&
        busyMarkWritersideIsCollapsible(_publishedProperties(block));
  }

  bool _isStructuralBlockquote(BusyBlock block) =>
      block.kind == BusyBlockKind.blockquote &&
      block.children.isNotEmpty &&
      !block.isSourceProtected;

  bool _showsNestedEditorBlocks(BusyBlock block) {
    if (block.isSourceProtected) {
      return false;
    }
    return busyMarkIsWritersideContainer(block) ||
        _isListItemBlock(block) ||
        block.kind == BusyBlockKind.blockquote;
  }

  bool _isListItemBlock(BusyBlock block) => switch (block.kind) {
    BusyBlockKind.unorderedListItem ||
    BusyBlockKind.orderedListItem ||
    BusyBlockKind.taskListItem => true,
    _ => false,
  };

  void _setActiveBlock(String blockId, {bool selectElement = false}) {
    final changed = _activeBlockId != blockId || _activeCellId != null;
    _activeBlockId = blockId;
    _activeCellId = null;
    if (changed && mounted) setState(() {});
    _scheduleSessionReport();
  }

  void _setActiveTableCell(
    String tableBlockId,
    String cellId, {
    bool selectElement = false,
  }) {
    final changed = _activeBlockId != tableBlockId || _activeCellId != cellId;
    _activeBlockId = tableBlockId;
    _activeCellId = cellId;
    if (changed && mounted) setState(() {});
    _scheduleSessionReport();
  }

  void _handleTableCellFocused(String tableBlockId, String cellId) {
    if (_selectionPointer != null && _hasBlockSelection) {
      _selectionFocusNode.requestFocus();
      return;
    }
    if (_preserveSelectionFocusCallbacks > 0 && _hasBlockSelection) {
      _preserveSelectionFocusCallbacks--;
      _setActiveBlock(tableBlockId, selectElement: true);
      return;
    }
    _cellSelectAllTarget = null;
    _clearBlockSelection();
    _collapseFieldSelections(exceptBlockId: cellId);
    _setActiveTableCell(tableBlockId, cellId, selectElement: true);
  }

  KeyEventResult _handleDocumentSelectionKeyEvent(
    FocusNode node,
    KeyEvent event,
  ) {
    final selection = _documentSelection;
    if (selection != null && isBusyMarkContextMenuKeyEvent(event)) {
      final box = _blockKeys[selection.extent.blockId]?.currentContext
          ?.findRenderObject();
      final viewport = context.findRenderObject();
      final position = box is RenderBox && box.attached && box.hasSize
          ? box.localToGlobal(Offset(0, box.size.height))
          : viewport is RenderBox && viewport.attached && viewport.hasSize
          ? viewport.localToGlobal(viewport.size.center(Offset.zero))
          : Offset.zero;
      unawaited(
        _showDocumentSelectionContextMenu(
          position,
          selection,
          focusFirst: true,
        ),
      );
      return KeyEventResult.handled;
    }
    // The selection node is also an ancestor of interactive block content.
    // Its editing keys belong to the selection input when that input owns focus.
    if (identical(node, _selectionFocusNode) && !node.hasPrimaryFocus) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (_hasDocumentInputComposition &&
        (key == LogicalKeyboardKey.backspace ||
            key == LogicalKeyboardKey.delete ||
            key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.arrowLeft ||
            key == LogicalKeyboardKey.arrowRight ||
            key == LogicalKeyboardKey.arrowUp ||
            key == LogicalKeyboardKey.arrowDown ||
            key == LogicalKeyboardKey.home ||
            key == LogicalKeyboardKey.end)) {
      // Leave composition editing to the platform IME, including its commit
      // key. Neither document commands nor Flutter shortcuts may replace it.
      return KeyEventResult.skipRemainingHandlers;
    }
    final blockId = _documentSelection?.extent.blockId ?? _activeBlockId;
    return blockId == null
        ? KeyEventResult.ignored
        : _handleBlockKeyEvent(blockId, event);
  }

  bool Function(TextEditingValue) _documentSelectionInputHandler(
    _DocumentTextSelection selection,
  ) {
    final isCurrent = _documentSelectionInputGuard(selection);
    return (value) {
      if (!isCurrent()) return false;
      _documentInputSelection = selection;
      _documentInputValue = value;
      if (_hasComposingValue(value) || value.text.isEmpty) return true;
      final accepted = _replaceDocumentSelectionWithText(value.text);
      if (!accepted) _documentInputValue = TextEditingValue.empty;
      return accepted;
    };
  }

  bool Function() _documentSelectionInputGuard(
    _DocumentTextSelection selection,
  ) {
    final generation = _documentGeneration;
    final documentId = _documentId;
    return () =>
        mounted &&
        generation == _documentGeneration &&
        documentId == _documentId &&
        identical(selection, _documentSelection) &&
        _selectionPointer == null;
  }

  void _handleBlockFocused(String blockId) {
    if (_selectionPointer != null && _hasBlockSelection) {
      _selectionFocusNode.requestFocus();
      return;
    }
    if (_preserveSelectionFocusCallbacks > 0 && _hasBlockSelection) {
      _preserveSelectionFocusCallbacks--;
      _setActiveBlock(blockId, selectElement: true);
      return;
    }
    _clearBlockSelection();
    _collapseInactiveFieldSelections(blockId);
    _setActiveBlock(blockId, selectElement: true);
  }

  void _handleBlockTextChanged(
    String documentFilePath,
    String blockId,
    String value, {
    _WysiwygTextEditOrigin origin = _WysiwygTextEditOrigin.userTyping,
  }) {
    if (documentFilePath != _documentController.document.filePath) {
      return;
    }
    final selectedDocumentText = _documentSelection;
    if (selectedDocumentText != null &&
        selectedDocumentText.extent.blockId == blockId) {
      final oldText = _documentController.blockText(blockId);
      final replacement = _replacementTextForFieldEdit(oldText, value);
      if (!_replaceDocumentSelectionWithText(replacement)) {
        // A rejected document edit must not become a local field edit.
        _textControllers[blockId]?.updateFromBlock(
          _documentController.blockById(blockId)!,
        );
      }
      return;
    }
    _clearBlockSelection();
    _setActiveBlock(blockId);
    final oldText = _documentController.blockText(blockId);
    if (oldText == value) {
      return;
    }
    final controller = _textControllers[blockId];
    _reportTextHistorySession(blockId, _inputSelections[blockId]);
    final undoGroup = origin == _WysiwygTextEditOrigin.paste
        ? null
        : _undoGroupForTextEdit(
            targetId: blockId,
            previousSelection: _inputSelections[blockId],
            oldText: oldText,
            newText: value,
            selection: controller?.selection,
          );
    if (origin == _WysiwygTextEditOrigin.paste) {
      _continuousTextEdit = null;
      if (controller?.selection.isValid == true) {
        _inputSelections[blockId] = controller!.selection;
      }
    }
    final currentBlock = _documentController.blockById(blockId);
    if (currentBlock != null &&
        busyMarkWysiwygBlockContainsMath(currentBlock)) {
      _documentController.updateMathSource(blockId, value);
      _emitMarkdown(undoGroup: undoGroup, reportEditingSession: true);
      return;
    }
    final offset =
        controller?.selection.extentOffset.clamp(0, value.length).toInt() ??
        value.length;
    final pendingInlineKinds =
        _pendingInlineKindsByBlockId[blockId]?.toList(growable: false) ??
        const <BusyInlineKind>[];
    final paragraphBreakEdit = _documentController.hasParagraphBreakEdit(
      blockId,
      value,
    );
    final previousSelection = _modelTextSelections[blockId];
    final splitResult = _documentController.replaceBlockTextWithParagraphs(
      blockId,
      value,
      offset,
      preserveTextWhitespace: origin == _WysiwygTextEditOrigin.paste,
      allowListExit: origin != _WysiwygTextEditOrigin.paste,
      replaceWholeBlock:
          previousSelection != null &&
          !previousSelection.isCollapsed &&
          previousSelection.start == 0 &&
          previousSelection.end == oldText.length,
    );
    if (splitResult != null) {
      _emitMarkdown(undoGroup: undoGroup);
      _focusBlockAfterFrame(splitResult.blockId, offset: splitResult.offset);
      return;
    }
    if (paragraphBreakEdit) {
      // Null means rejection here, not an ordinary single-block edit. Do not
      // let the platform text-input fallback bypass structural protection.
      if (controller != null) {
        controller.value = TextEditingValue(
          text: oldText,
          selection: previousSelection ?? TextSelection.collapsed(offset: 0),
        );
      }
      return;
    }
    _documentController.updateBlockText(
      blockId,
      value,
      activeInlineKinds: pendingInlineKinds,
      preserveTextWhitespace: origin == _WysiwygTextEditOrigin.paste,
      normalizePastedFormatting: origin == _WysiwygTextEditOrigin.paste,
      replacedRange: _audioTextEditRange(
        oldText,
        value,
        previousSelection,
        controller?.selection,
      ),
    );
    if (controller != null) _rememberModelTextSelection(blockId, controller);
    if (value.isNotEmpty) {
      _pendingInlineKindsByBlockId.remove(blockId);
    }
    _emitMarkdown(undoGroup: undoGroup, reportEditingSession: true);
  }

  String _replacementTextForFieldEdit(String oldText, String newText) {
    var prefixLength = 0;
    final shortestLength = math.min(oldText.length, newText.length);
    while (prefixLength < shortestLength &&
        oldText.codeUnitAt(prefixLength) == newText.codeUnitAt(prefixLength)) {
      prefixLength++;
    }
    var oldSuffixStart = oldText.length;
    var newSuffixStart = newText.length;
    while (oldSuffixStart > prefixLength &&
        newSuffixStart > prefixLength &&
        oldText.codeUnitAt(oldSuffixStart - 1) ==
            newText.codeUnitAt(newSuffixStart - 1)) {
      oldSuffixStart--;
      newSuffixStart--;
    }
    return newText.substring(prefixLength, newSuffixStart);
  }

  ({int start, int end})? _audioTextEditRange(
    String previous,
    String next,
    TextSelection? before,
    TextSelection? after,
  ) {
    if (!previous.contains(busyMarkInlineAudioPlaceholder) ||
        before == null ||
        !before.isValid) {
      return null;
    }
    if (!before.isCollapsed) return (start: before.start, end: before.end);
    if (after == null || !after.isValid || !after.isCollapsed) return null;
    final start = math.min(before.start, after.start);
    return (start: start, end: after.start + previous.length - next.length);
  }

  void _handleTableCellTextChanged(
    String documentFilePath,
    String tableBlockId,
    String cellId,
    String value,
  ) {
    _handleTableCellEdit(
      documentFilePath,
      tableBlockId,
      cellId,
      value,
      markdownSource: false,
    );
  }

  void _handleTableCellSourceChanged(
    String documentFilePath,
    String tableBlockId,
    String cellId,
    String value,
  ) {
    _handleTableCellEdit(
      documentFilePath,
      tableBlockId,
      cellId,
      value,
      markdownSource: true,
    );
  }

  void _handleTableCellEdit(
    String documentFilePath,
    String tableBlockId,
    String cellId,
    String value, {
    required bool markdownSource,
  }) {
    if (documentFilePath != _documentController.document.filePath) {
      return;
    }
    final currentCell = _documentController.blockById(cellId);
    if (currentCell == null) return;
    final currentText = markdownSource
        ? busyMarkWysiwygEditableText(currentCell)
        : currentCell.plainText;
    final accepted = busyMarkNormalizeTableCellText(
      value,
      previousText: currentText,
    );
    _clearBlockSelection();
    _setActiveTableCell(tableBlockId, cellId);
    final controller = _tableCellControllers[cellId];
    if (controller != null && controller.text != accepted) {
      final selection = controller.selection;
      controller.value = controller.value.copyWith(
        text: accepted,
        selection: TextSelection.collapsed(
          offset: selection.extentOffset.clamp(0, accepted.length).toInt(),
        ),
        composing: TextRange.empty,
      );
    }
    if (currentText == accepted) {
      return;
    }
    final previousSelection = _inputSelections[cellId];
    _reportTextHistorySession(cellId, previousSelection);
    if (markdownSource) {
      _documentController.updateTableCellMarkdownSource(
        tableBlockId,
        cellId,
        accepted,
      );
    } else {
      _documentController.updateTableCellText(
        tableBlockId,
        cellId,
        accepted,
        replacedRange: _audioTextEditRange(
          currentText,
          accepted,
          previousSelection,
          controller?.selection,
        ),
      );
    }
    _emitMarkdown(
      reportEditingSession: true,
      undoGroup: _undoGroupForTextEdit(
        targetId: cellId,
        previousSelection: previousSelection,
        oldText: currentText,
        newText: accepted,
        selection: controller?.selection,
      ),
    );
  }

  void _updateTableCellFromControllerText(
    String tableBlockId,
    String cellId,
    String text, {
    ({int start, int end})? replacedRange,
  }) {
    final cell = _documentController.blockById(cellId);
    if (cell != null && busyMarkWysiwygBlockContainsMath(cell)) {
      _documentController.updateTableCellMarkdownSource(
        tableBlockId,
        cellId,
        text,
      );
      return;
    }
    _documentController.updateTableCellText(
      tableBlockId,
      cellId,
      text,
      replacedRange: replacedRange,
    );
  }

  void _handleTableRowInserted(
    String tableBlockId,
    int rowIndex, {
    required bool after,
  }) {
    _clearBlockSelection();
    _setActiveBlock(tableBlockId);
    _reportLiveHistorySession();
    _documentController.insertTableRow(tableBlockId, rowIndex, after: after);
    _emitMarkdown();
  }

  void _handleTableRowDeleted(String tableBlockId, int rowIndex) {
    _clearBlockSelection();
    _setActiveBlock(tableBlockId);
    _reportLiveHistorySession();
    _documentController.deleteTableRow(tableBlockId, rowIndex);
    _emitMarkdown();
  }

  void _handleTableColumnInserted(
    String tableBlockId,
    int columnIndex, {
    required bool after,
  }) {
    _clearBlockSelection();
    _setActiveBlock(tableBlockId);
    _reportLiveHistorySession();
    _documentController.insertTableColumn(
      tableBlockId,
      columnIndex,
      after: after,
    );
    _emitMarkdown();
  }

  void _handleTableColumnDeleted(String tableBlockId, int columnIndex) {
    _clearBlockSelection();
    _setActiveBlock(tableBlockId);
    _reportLiveHistorySession();
    _documentController.deleteTableColumn(tableBlockId, columnIndex);
    _emitMarkdown();
  }

  void _handleTableColumnAlignmentChanged(
    String tableBlockId,
    int columnIndex,
    BusyTableAlignment alignment,
  ) {
    _clearBlockSelection();
    _setActiveBlock(tableBlockId);
    _reportLiveHistorySession();
    _documentController.setTableColumnAlignment(
      tableBlockId,
      columnIndex,
      alignment,
    );
    _emitMarkdown();
  }

  void _handleTableDeleted(String tableBlockId) {
    _clearBlockSelection();
    _reportLiveHistorySession();
    _documentController.deleteTable(tableBlockId);
    _emitMarkdown();
  }

  Future<void> _handleImageBlockEditRequested(String blockId) async {
    _clearBlockSelection();
    _setActiveBlock(blockId);
    final block = _documentController.blockById(blockId);
    if (block == null || block.kind != BusyBlockKind.image) {
      return;
    }
    final target = _captureDialogTarget();
    final assets = _ImageAssetTransaction(
      service: widget.assetIngestionService,
      request: _assetIngestionRequest,
    );
    final result = await _showImageDialog(
      context,
      title: context.l10n.image,
      initialSource: _imageSourceForBlock(block),
      initialAlt: block.plainText,
      submitLabel: context.l10n.apply,
      assets: assets,
    );
    if (!_isDialogTargetCurrent(target) ||
        result == null ||
        result.source.trim().isEmpty) {
      await assets.rollbackAll();
      return;
    }
    _reportLiveHistorySession();
    _documentController.applyImageBlock(
      blockId,
      source: result.source,
      alt: result.alt,
    );
    _emitMarkdown();
    await _finalizeAcceptedImageAssets(assets, result.asset);
  }

  Future<void> _handleHtmlBlockEditRequested(String blockId) async {
    _clearBlockSelection();
    _setActiveBlock(blockId);
    final block = _documentController.blockById(blockId);
    if (block == null || block.kind != BusyBlockKind.htmlBlock) {
      return;
    }
    final target = _captureDialogTarget();
    final source = await _showHtmlDialog(
      context,
      initialSource: block.rawSource ?? '',
      submitLabel: context.l10n.apply,
    );
    if (!_isDialogTargetCurrent(target) || source == null) {
      return;
    }
    _reportLiveHistorySession();
    _documentController.updateRawHtmlBlock(blockId, source);
    _emitMarkdown();
  }

  void _scheduleInitialFocus() {
    if (_initialFocusScheduled) {
      return;
    }
    _initialFocusScheduled = true;
    final generation = _documentGeneration;
    final request = _sessionRestoreRequest;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          generation != _documentGeneration ||
          !identical(request, _sessionRestoreRequest)) {
        return;
      }
      final firstPlainBlock = _focusableBlocks()
          .where((block) => !busyMarkWysiwygBlockContainsMath(block))
          .firstOrNull;
      if (firstPlainBlock == null || !_mayRestoreEditingFocus()) {
        _inspectorRestorePending = false;
        _scheduleSessionReport();
        return;
      }
      _activeBlockId = firstPlainBlock.id;
      _focusActiveOrFirstBlock(initialSelectionOffset: 0);
      _inspectorRestorePending = false;
      _scheduleSessionReport();
    });
  }

  void _cancelSessionRestore() {
    _sessionRestoreRequest = null;
    _inspectorRestorePending = false;
  }

  bool _mayRestoreEditingFocus({BuildContext? menuContext}) {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null && lifecycle != AppLifecycleState.resumed) {
      return false;
    }
    final owner = FocusManager.instance.primaryFocus;
    final ownerContext = owner?.context;
    if (ownerContext == null || !ownerContext.mounted) return true;
    final ownerRoute = ModalRoute.of(ownerContext);
    // Root/view scopes have no route or competing control; a recreated editor
    // may initialize focus there. A dialog's route scope is a different owner.
    if (owner is FocusScopeNode && ownerRoute == null) return true;
    if (ownerRoute != ModalRoute.of(context)) return false;
    if (menuContext?.mounted == true) {
      // Returning from this menu's own trigger is ordinary cancellation, not
      // permission for a different toolbar control to return focus as well.
      var isTrigger = identical(ownerContext, menuContext);
      if (!isTrigger) {
        ownerContext.visitAncestorElements((element) {
          isTrigger = identical(element, menuContext);
          return !isTrigger;
        });
      }
      if (isTrigger) return true;
    }
    return owner is FocusScopeNode ||
        owner == _selectionFocusNode ||
        (owner != null &&
            BusyMarkEditorFocusRestoration.ownsDocumentFocus(
              owner,
              _documentId,
            )) ||
        ownerContext
                .findAncestorStateOfType<_DocumentSelectionTextInputState>() !=
            null;
  }

  void _scheduleSessionRestore(
    WysiwygEditorSessionState session, {
    bool restoreSelectionImmediately = false,
  }) {
    final request = Object();
    _sessionRestoreRequest = request;
    _inspectorRestorePending = true;
    if (session.activeBlockId == null &&
        session.anchorBlockId == null &&
        session.viewportBlockId == null) {
      _scheduleInitialFocus();
      return;
    }
    final signature = _writersideSessionSourceSignature();
    if (signature != null && session.sourceSignature == signature) {
      Iterable<BusyBlock> walk(List<BusyBlock> blocks) sync* {
        for (final block in blocks) {
          yield block;
          yield* walk(block.children);
        }
      }

      String? locate(String? id, {bool caret = false}) {
        final binding = session.sourceBindings[id];
        if (binding == null) return id;
        final found = walk(_documentController.document.blocks)
            .where(
              (b) =>
                  b.sourceSpan?.startOffset == binding.start &&
                  b.sourceSpan?.endOffset == binding.end &&
                  b.kind.name == binding.kind &&
                  WritersideEditingAdapter.tagForBlock(b) == binding.tag,
            )
            .singleOrNull;
        // A newly transformed native quote has one inline field in the editing
        // model. Reparsing the exact same source gives that text its paragraph
        // child. Restore the caret to this sole authored text owner, while
        // keeping the viewport bound to the quote container.
        if (caret &&
            found != null &&
            _isStructuralBlockquote(found) &&
            found.children.length == 1) {
          final child = found.children.single;
          if (child.kind == BusyBlockKind.paragraph &&
              child.children.isEmpty &&
              !child.isSourceProtected &&
              !child.preserveRaw) {
            return child.id;
          }
        }
        return found?.id;
      }

      session = WysiwygEditorSessionState(
        activeBlockId: locate(session.activeBlockId, caret: true),
        activeCellId: locate(session.activeCellId),
        anchorBlockId: locate(session.anchorBlockId, caret: true),
        anchorOffset: session.anchorOffset,
        extentBlockId: locate(session.extentBlockId, caret: true),
        extentOffset: session.extentOffset,
        viewportBlockId: locate(session.viewportBlockId),
        viewportAlignment: session.viewportAlignment,
        viewportOffset: session.viewportOffset,
        viewportEditingOffset: session.viewportEditingOffset,
        viewportLayoutSignature: session.viewportLayoutSignature,
      );
    }
    bool applySelection() {
      var applied = false;
      _documentSelection = null;
      final activeBlock = session.activeBlockId == null
          ? null
          : _documentController.blockById(session.activeBlockId!);
      _activeBlockId = activeBlock?.id ?? _focusableBlocks().firstOrNull?.id;
      final restoredCell = session.activeCellId == null
          ? null
          : _tableCellEntry(session.activeCellId!);
      _activeCellId = restoredCell?.table.id == _activeBlockId
          ? restoredCell?.cell.id
          : null;
      final anchorBlockId = session.anchorBlockId;
      final extentBlockId = session.extentBlockId;
      if (anchorBlockId != null && extentBlockId != null) {
        final anchor = _documentController.blockById(anchorBlockId);
        final extent = _documentController.blockById(extentBlockId);
        if (anchor != null && extent != null) {
          if (anchorBlockId == extentBlockId &&
              anchor.kind != BusyBlockKind.table) {
            final controller =
                _tableCellControllers[anchorBlockId] ??
                _textControllers[anchorBlockId];
            if (controller != null) {
              controller.selection = TextSelection(
                baseOffset: session.anchorOffset
                    .clamp(0, controller.text.length)
                    .toInt(),
                extentOffset: session.extentOffset
                    .clamp(0, controller.text.length)
                    .toInt(),
              );
              applied = true;
            }
          } else {
            final start = _clampDocumentPosition(
              _DocumentTextPosition(
                blockId: anchorBlockId,
                offset: session.anchorOffset,
              ),
            );
            final end = _clampDocumentPosition(
              _DocumentTextPosition(
                blockId: extentBlockId,
                offset: session.extentOffset,
              ),
            );
            if (start != null && end != null) {
              _documentSelection = _DocumentTextSelection(
                anchor: start,
                extent: end,
              );
              applied = true;
            }
          }
        }
      }
      return applied;
    }

    WysiwygEditorSessionState? immediatelyRestored;
    Object selectionKey(WysiwygEditorSessionState value) => (
      value.activeBlockId,
      value.activeCellId,
      value.anchorBlockId,
      value.anchorOffset,
      value.extentBlockId,
      value.extentOffset,
    );
    if (restoreSelectionImmediately) {
      final applied = applySelection();
      final restoreFocus = _mayRestoreEditingFocus();
      if (restoreFocus && _hasBlockSelection) {
        _selectionFocusNode.requestFocus();
      } else if (restoreFocus) {
        final focus = _activeCellId == null
            ? _focusNodes[_activeBlockId]
            : _tableCellFocusNodes[_activeCellId];
        focus?.requestFocus();
      }
      if (applied) immediatelyRestored = _captureSessionState();
    }
    _initialFocusScheduled = true;
    _initialEditingBlockId = session.activeBlockId;
    _initialEditingOffset = session.viewportEditingOffset;
    final generation = _documentGeneration;
    final documentId = _documentId;
    final navigation = widget.scrollRequest;
    final gesture = _selectionGestureGeneration;
    final focusOwner = FocusManager.instance.primaryFocus;
    final selectionAtRequest = _activeTextTarget()?.controller.selection;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          !identical(request, _sessionRestoreRequest) ||
          generation != _documentGeneration ||
          documentId != _documentId ||
          navigation != widget.scrollRequest ||
          (!restoreSelectionImmediately &&
              gesture != _selectionGestureGeneration) ||
          (!restoreSelectionImmediately &&
              selectionAtRequest != null &&
              selectionAtRequest !=
                  _activeTextTarget()?.controller.selection) ||
          (FocusManager.instance.primaryFocus != focusOwner &&
              FocusManager.instance.primaryFocus is! FocusScopeNode &&
              FocusManager.instance.primaryFocus?.context?.mounted == true &&
              FocusManager.instance.primaryFocus?.context
                      ?.findAncestorStateOfType<BusyMarkWysiwygEditorState>() !=
                  this)) {
        if (mounted && identical(request, _sessionRestoreRequest)) {
          _cancelSessionRestore();
        }
        return;
      }
      _sessionRestoreRequest = null;
      if (immediatelyRestored != null &&
          selectionKey(immediatelyRestored) !=
              selectionKey(_captureSessionState())) {
        // A newer caret/focus move owns the view, even without a source edit.
        _inspectorRestorePending = false;
        _scheduleSessionReport();
        return;
      }
      if (immediatelyRestored == null) applySelection();
      final viewportBlockId = session.viewportBlockId;
      final savedEditingOffset = session.viewportEditingOffset;
      final editingOffset = _editingBlockViewportOffset();
      if (savedEditingOffset != null &&
          savedEditingOffset.isFinite &&
          editingOffset != null &&
          session.viewportLayoutSignature == _viewportLayoutSignature()) {
        final position = _documentScrollPosition;
        if (position != null) {
          position.jumpTo(position.pixels + editingOffset - savedEditingOffset);
        }
      } else if (viewportBlockId != null) {
        var alignment = session.viewportAlignment.isFinite
            ? session.viewportAlignment.clamp(0.0, 1.0).toDouble()
            : 0.0;
        var offset = session.viewportOffset.isFinite
            ? math.max(0.0, session.viewportOffset)
            : 0.0;
        final firstViewportBlockId = _editorRenderEntries(
          _documentController.document.blocks,
        ).firstOrNull?.block.id;
        final viewportHeight = _viewportHeight;
        if (viewportBlockId == firstViewportBlockId &&
            viewportHeight != null &&
            viewportHeight > 0) {
          // ItemPosition includes the leading scroll padding for item zero,
          // while jumpTo applies that padding again during restoration.
          final leading = alignment * viewportHeight - offset;
          final padding = _documentLayout.scrollPadding.top;
          alignment = math.max(0, (leading - padding) / viewportHeight);
          offset = math.max(0, padding - leading);
        }
        if (_jumpToBlock(viewportBlockId, alignment: alignment) && offset > 0) {
          // jumpTo's alignment stays in its documented range. Apply the pixel
          // offset to the actual document ScrollPosition in the same operation,
          // before the next layout/paint; never jump then compensate in a later
          // frame. Layout clamps against the current document's real bounds.
          _documentScrollPosition?.jumpTo(offset);
        }
      }
      final activeCellId = _activeCellId;
      final restoreFocus = _mayRestoreEditingFocus();
      if (_hasBlockSelection) {
        _collapseFieldSelections();
        // Keep command focus until the restored extent's editable field or
        // table input client is mounted, preserving the document range.
        if (restoreFocus) _selectionFocusNode.requestFocus();
        _activeBlockId = _documentSelection!.extent.blockId;
        _activeCellId = null;
        if (restoreFocus) _scheduleDocumentSelectionExtentFocus();
        _scheduleSessionReport();
      } else if (restoreFocus && activeCellId != null) {
        final controller = _tableCellControllers[activeCellId];
        final focusNode = _tableCellFocusNodes[activeCellId];
        if (controller != null && focusNode != null) {
          focusNode.requestFocus();
        }
      } else if (restoreFocus) {
        _focusActiveOrFirstBlock(reveal: false);
      }
      if (mounted) {
        setState(() {});
      }
      _inspectorRestorePending = false;
      _scheduleSessionReport();
    });
  }

  void _scheduleSessionReport() {
    if (_sessionReportScheduled ||
        widget.onSessionChanged == null && widget.onInspectElement == null) {
      return;
    }
    _sessionReportScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _sessionReportScheduled = false;
      if (mounted && !_inspectorRestorePending) {
        _reportSessionNow();
        _publishInspectorTarget();
      }
    });
  }

  void _publishInspectorTarget({
    bool explicit = false,
    bool? multiple,
    bool inspectInline = true,
  }) {
    if (_inspectorRestorePending) return;
    // Session reporting still tracks the caret. Inspection notifications only
    // select explicitly or refresh the pinned owner after a model change.
    final signature =
        '$_documentId|$_documentGeneration|${widget.contentRevision}';
    if (!explicit && _lastInspectorSelection == signature) return;
    if (!explicit) _lastInspectorSelection = signature;
    final revisionRefresh = !explicit;
    final targetId = explicit ? _propertiesTargetId : _activeBlockId;
    final block = targetId == null
        ? null
        : _documentController.blockById(targetId);
    BusyInlineStyleRange? inline;
    if (inspectInline && block != null && targetId == _activeBlockId) {
      final selection = _textControllers[targetId]?.selection;
      if (selection?.isValid == true) {
        inline = busyInlineReferenceRanges(block.inlines)
            .where(
              (r) =>
                  {
                    BusyInlineKind.link,
                    BusyInlineKind.image,
                    BusyInlineKind.writersideVariable,
                    BusyInlineKind.writersideShortcut,
                  }.contains(r.kind) &&
                  selection!.start >= r.start &&
                  selection.end <= r.end,
            )
            .firstOrNull;
      }
    }
    widget.onInspectElement?.call(
      _documentController.document,
      targetId,
      inline,
      explicit,
      multiple ?? _hasBlockSelection,
      revisionRefresh: revisionRefresh,
    );
    if (explicit) widget.onPropertiesRequested?.call();
  }

  void restoreEditingFocus() => _restoreEditingFocusAfterFrame();

  void focusNewDocument() =>
      _focusActiveOrFirstBlock(initialSelectionOffset: 0);

  void inspectCurrentSelection() {
    if (!_documentController.document.isWriterside) return;
    setState(() {
      _propertiesTargetId = _activeBlockId;
    });
    _publishInspectorTarget(explicit: true);
  }

  void _reportSessionNow({
    BusyMarkWysiwygSessionChanged? callback,
    String? documentId,
    WysiwygEditorSessionState? editingSession,
  }) {
    final report = callback ?? widget.onSessionChanged;
    if (report == null) {
      return;
    }
    final session = editingSession ?? _captureSessionState();
    final targetDocumentId = documentId ?? _documentId;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          report(targetDocumentId, session);
        }
      });
      return;
    }
    report(targetDocumentId, session);
  }

  void _reportTextHistorySession(String targetId, TextSelection? selection) {
    if (selection?.isValid != true ||
        !mounted ||
        DocumentReadOnlyScope.of(context)) {
      return;
    }
    final live = widget.readEditBase?.call();
    if (widget.readEditBase != null &&
        live?.sameDocumentVersion(_editBase) != true) {
      return;
    }
    final session = _captureSessionState();
    _reportSessionNow(
      editingSession: WysiwygEditorSessionState(
        activeBlockId: session.activeBlockId,
        activeCellId: session.activeCellId,
        anchorBlockId: targetId,
        anchorOffset: selection!.baseOffset,
        extentBlockId: targetId,
        extentOffset: selection.extentOffset,
        viewportBlockId: session.viewportBlockId,
        viewportAlignment: session.viewportAlignment,
        viewportOffset: session.viewportOffset,
        viewportEditingOffset: session.viewportEditingOffset,
        viewportLayoutSignature: session.viewportLayoutSignature,
        sourceSignature: session.sourceSignature,
        sourceBindings: session.sourceBindings,
      ),
    );
  }

  void _reportLiveHistorySession() {
    if (_pendingTextFocus != null ||
        !mounted ||
        DocumentReadOnlyScope.of(context) ||
        SchedulerBinding.instance.schedulerPhase ==
            SchedulerPhase.persistentCallbacks) {
      return;
    }
    final live = widget.readEditBase?.call();
    if (widget.readEditBase == null ||
        live?.sameDocumentVersion(_editBase) == true) {
      _reportSessionNow();
    }
  }

  String? _writersideSessionSourceSignature() {
    final source = _documentController.document.source;
    if (!_documentController.document.isWriterside || source == null) {
      return null;
    }
    if (_sessionSource != source) {
      _sessionSource = source;
      _sessionSourceSignature = sha256.convert(utf8.encode(source)).toString();
    }
    return _sessionSourceSignature;
  }

  double? _editingBlockViewportOffset() {
    final block = _blockKeys[_activeBlockId]?.currentContext
        ?.findRenderObject();
    final viewport = _propertyHoverViewportKey.currentContext
        ?.findRenderObject();
    if (block is! RenderBox ||
        !block.hasSize ||
        viewport is! RenderBox ||
        !viewport.hasSize) {
      return null;
    }
    final painted = block.localToGlobal(Offset.zero, ancestor: viewport).dy;
    if (painted.isFinite) return painted;
    // Kept-alive sliver children outside the layout cache have a zero paint
    // transform. Use the viewport's supported logical reveal coordinates, not
    // that non-invertible transform, to retain their content position.
    final documentViewport = RenderAbstractViewport.maybeOf(block);
    final position = _documentScrollPosition;
    final viewportBox = documentViewport is RenderBox
        ? documentViewport as RenderBox
        : null;
    if (documentViewport == null || viewportBox == null || position == null) {
      return null;
    }
    final logical =
        viewportBox.localToGlobal(Offset.zero, ancestor: viewport).dy +
        documentViewport.getOffsetToReveal(block, 0).offset -
        position.pixels;
    return logical.isFinite ? logical : null;
  }

  String _viewportLayoutSignature() {
    final source =
        _documentController.document.source ?? _documentController.markdown;
    if (_viewportSource != source) {
      _viewportSource = source;
      _viewportSourceHash = sha256.convert(utf8.encode(source)).toString();
    }
    final layout = _documentLayout;
    final style = busyMarkDocumentBodyTextStyle(context);
    final scaler = MediaQuery.textScalerOf(context);
    final fontGeometry = [
      style.fontFamily,
      style.fontFamilyFallback,
      style.fontSize,
      style.fontWeight?.value,
      style.fontStyle?.index,
      style.letterSpacing,
      style.wordSpacing,
      style.height,
      style.textBaseline?.index,
      style.leadingDistribution?.index,
      style.locale?.toLanguageTag(),
      [
        for (final feature in style.fontFeatures ?? const [])
          [feature.feature, feature.value],
      ],
      [
        for (final variation in style.fontVariations ?? const [])
          [variation.axis, variation.value],
      ],
      scaler.scale(style.fontSize ?? 14),
      for (var level = 1; level <= 6; level++)
        scaler.scale(
          busyMarkDocumentHeadingTextStyle(context, level).fontSize!,
        ),
    ];
    return sha256
        .convert(
          utf8.encode(
            '$_viewportSourceHash|$_viewportWidth|$_viewportHeight|${layout.maxContentWidth}|${layout.minimumInsets}|${MediaQuery.devicePixelRatioOf(context)}|${Directionality.of(context)}|${jsonEncode(fontGeometry)}',
          ),
        )
        .toString();
  }

  WysiwygEditorSessionState _captureSessionState() {
    String? anchorBlockId;
    String? extentBlockId;
    var anchorOffset = 0;
    var extentOffset = 0;
    final documentSelection = _documentSelection;
    if (documentSelection != null) {
      anchorBlockId = documentSelection.anchor.blockId;
      anchorOffset = documentSelection.anchor.offset;
      extentBlockId = documentSelection.extent.blockId;
      extentOffset = documentSelection.extent.offset;
    } else if (_activeBlockId case final blockId?) {
      final selection = _activeCellId == null
          ? _textControllers[blockId]?.selection
          : _tableCellControllers[_activeCellId]?.selection;
      if (selection != null && selection.isValid) {
        final selectionTargetId = _activeCellId ?? blockId;
        anchorBlockId = selectionTargetId;
        anchorOffset = selection.baseOffset;
        extentBlockId = selectionTargetId;
        extentOffset = selection.extentOffset;
      }
    }
    final pending = _pendingTextFocus;
    if (_documentController.document.isXmlTopic &&
        anchorBlockId == null &&
        pending != null &&
        pending.targetId == (_activeCellId ?? _activeBlockId) &&
        _documentController.blockById(pending.targetId) != null) {
      anchorBlockId = extentBlockId = pending.targetId;
      anchorOffset = extentOffset = pending.offset;
    }
    String? viewportBlockId;
    var viewportAlignment = 0.0;
    var viewportOffset = 0.0;
    final positions =
        _itemPositionsListener.itemPositions.value
            .where(
              (position) =>
                  position.itemTrailingEdge > 0 && position.itemLeadingEdge < 1,
            )
            .toList()
          ..sort((left, right) => left.index.compareTo(right.index));
    if (positions.isNotEmpty &&
        positions.first.index < _viewportBlockIds.length) {
      viewportBlockId = _viewportBlockIds[positions.first.index];
      viewportAlignment = positions.first.itemLeadingEdge.clamp(0.0, 1.0);
      viewportOffset = math.max(
        0,
        -positions.first.itemLeadingEdge * (_viewportHeight ?? 0),
      );
    }
    return WysiwygEditorSessionState(
      activeBlockId: _activeBlockId,
      activeCellId: _activeCellId,
      anchorBlockId: anchorBlockId,
      anchorOffset: anchorOffset,
      extentBlockId: extentBlockId,
      extentOffset: extentOffset,
      viewportBlockId: viewportBlockId,
      viewportAlignment: viewportAlignment,
      viewportOffset: viewportOffset,
      viewportEditingOffset: _editingBlockViewportOffset(),
      viewportLayoutSignature: _viewportLayoutSignature(),
      sourceSignature: _writersideSessionSourceSignature(),
      sourceBindings: {
        if (_documentController.document.isWriterside)
          for (final id in {
            _activeBlockId,
            _activeCellId,
            anchorBlockId,
            extentBlockId,
            viewportBlockId,
          })
            if (_documentController.blockById(id ?? '') case final block?
                when block.sourceSpan != null)
              id!: (
                start: block.sourceSpan!.startOffset,
                end: block.sourceSpan!.endOffset,
                kind: block.kind.name,
                tag: WritersideEditingAdapter.tagForBlock(block),
              ),
      },
    );
  }

  void _scheduleHeadingScroll() {
    final headingId = widget.scrollToHeadingId;
    final editorBlockId = widget.scrollToBlockId;
    if (widget.scrollRequest == 0 ||
        ((headingId == null || headingId.isEmpty) &&
            (editorBlockId == null || editorBlockId.isEmpty))) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      var block = editorBlockId == null
          ? null
          : _documentController.blockById(editorBlockId);
      if (block == null && headingId != null) {
        block =
            _headingBlockForId(headingId) ??
            _clipboardAnchorBlock(
              _documentController.document.blocks,
              headingId,
            );
      }
      if (block == null) {
        return;
      }
      final blockId = block.id;
      _revealBlockThen(blockId, () {
        _jumpToBlockAndAlign(blockId, alignment: 0);
      });
    });
  }

  BusyBlock? _clipboardAnchorBlock(Iterable<BusyBlock> blocks, String id) {
    bool contains(BusyInline inline) =>
        inline.attributes['id'] == id || inline.children.any(contains);
    for (final block in blocks) {
      if (block.attributes['id'] == id || block.inlines.any(contains)) {
        return block;
      }
      if (_clipboardAnchorBlock(block.children, id) case final nested?) {
        return block.preserveRaw || block.kind == BusyBlockKind.table
            ? block
            : nested;
      }
    }
    return null;
  }

  void _revealBlockThen(String blockId, VoidCallback action) {
    final ancestors = _collapsibleAncestorsFor(blockId);
    final needsRebuild = ancestors.any(
      (id) =>
          !(_collapsibleExpansion[id] ??
              busyMarkWritersideInitiallyExpanded(
                _documentController.blockById(id)?.attributes ?? const {},
              )),
    );
    if (!needsRebuild) {
      action();
      return;
    }
    setState(() {
      for (final id in ancestors) {
        _collapsibleExpansion[id] = true;
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        action();
      }
    });
  }

  List<String> _collapsibleAncestorsFor(String blockId) {
    List<String>? find(
      List<_EditorRenderEntry> entries,
      List<String> ancestors,
    ) {
      for (final entry in entries) {
        final hidesOwnContent =
            entry.collapsible &&
            entry.block.id == blockId &&
            entry.block.kind != BusyBlockKind.heading;
        if (entry.block.id == blockId) {
          return [...ancestors, if (hidesOwnContent) entry.block.id];
        }
        final children = entry.children;
        if (children == null) {
          continue;
        }
        final result = find(children, [
          ...ancestors,
          if (entry.collapsible) entry.block.id,
        ]);
        if (result != null) {
          return result;
        }
      }
      return null;
    }

    return find(
          _editorRenderEntries(_documentController.document.blocks),
          const [],
        ) ??
        const [];
  }

  void _scheduleSearchScroll() {
    final sourceRange = widget.scrollToSourceRange;
    final query = widget.scrollToSearchQuery?.trim();
    if (widget.scrollRequest == 0 ||
        (sourceRange == null && (query == null || query.isEmpty))) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (sourceRange != null) {
        final target = _targetForSourceRange(sourceRange);
        if (target != null) {
          _navigateToSourceTarget(target);
        }
        return;
      }
      final target = _blockForSearchQuery(query!);
      if (target == null) {
        return;
      }
      final controller = _textControllerFor(target);
      final matchStart = controller.text.toLowerCase().indexOf(
        query.toLowerCase(),
      );
      if (matchStart >= 0) {
        _activeBlockId = target.id;
        BusyMarkEditorFocusRestoration.reveal(_focusNodeFor(target));
        _focusNodeFor(target).requestFocus();
        controller.selection = TextSelection(
          baseOffset: matchStart,
          extentOffset: matchStart + query.length,
        );
      }
      _revealBlockThen(target.id, () {
        _jumpToBlockAndAlign(target.id, alignment: 0.04);
      });
    });
  }

  _WysiwygSourceTarget? _targetForSourceRange(
    BusyMarkWysiwygSourceRange requested,
  ) {
    final source = _documentController.markdown;
    final start = requested.startOffset.clamp(0, source.length).toInt();
    final end = requested.endOffset.clamp(start, source.length).toInt();
    final candidates = <_WysiwygSourceTarget>[];
    BusyDocument sourceDocument;
    try {
      sourceDocument = _documentController.document.isXmlTopic
          ? const WritersideEditingAdapter().parseXml(
              filePath: _documentController.document.filePath,
              source: source,
            )!
          : const MarkdownParser()
                .parse(
                  filePath: _documentController.document.filePath,
                  source: source,
                  mode: _documentController.document.mode,
                  validateLocalReferences: false,
                )
                .busyDocument;
    } on Object {
      sourceDocument = _documentController.document;
    }

    void visit(
      List<BusyBlock> liveBlocks,
      List<BusyBlock> sourceBlocks,
      SourceSpan? inheritedSpan,
    ) {
      final length = math.min(liveBlocks.length, sourceBlocks.length);
      for (var index = 0; index < length; index++) {
        final block = liveBlocks[index];
        final sourceBlock = sourceBlocks[index];
        final span = sourceBlock.sourceSpan ?? inheritedSpan;
        if (span == null ||
            start < span.startOffset ||
            start > span.endOffset) {
          continue;
        }
        if (block.kind == BusyBlockKind.table &&
            sourceBlock.kind == BusyBlockKind.table) {
          candidates.addAll(
            _tableSourceTargets(block, span, source, start, end),
          );
          continue;
        }
        if (block.kind != BusyBlockKind.frontMatter && !block.isSourceOnly) {
          final visibleRange = _visibleRangeForSourceRange(
            source: source,
            block: block,
            span: span,
            sourceStart: start,
            sourceEnd: end,
          );
          if (visibleRange != null) {
            candidates.add(
              _WysiwygSourceTarget(
                block: block,
                outerBlockId: block.id,
                span: span,
                visibleStart: visibleRange.start,
                visibleEnd: visibleRange.end,
              ),
            );
          }
        }
        visit(block.children, sourceBlock.children, span);
      }
    }

    visit(_documentController.document.blocks, sourceDocument.blocks, null);
    final containing =
        candidates
            .where(
              (candidate) =>
                  start >= candidate.span.startOffset &&
                  start <= candidate.span.endOffset,
            )
            .toList()
          ..sort((left, right) {
            final leftLength = left.span.endOffset - left.span.startOffset;
            final rightLength = right.span.endOffset - right.span.startOffset;
            return leftLength.compareTo(rightLength);
          });
    return containing.firstOrNull;
  }

  List<_WysiwygSourceTarget> _tableSourceTargets(
    BusyBlock table,
    SourceSpan tableSpan,
    String source,
    int sourceStart,
    int sourceEnd,
  ) {
    final targets = <_WysiwygSourceTarget>[];
    for (final region in busyMarkMarkdownTableCellRegions(
      source: source,
      table: table.copyWith(sourceSpan: tableSpan),
    )) {
      final visibleRange = _visibleRangeForSourceRange(
        source: source,
        block: region.cell,
        span: region.span,
        sourceStart: sourceStart,
        sourceEnd: sourceEnd,
      );
      targets.add(
        _WysiwygSourceTarget(
          block: region.cell,
          outerBlockId: table.id,
          cellId: region.cell.id,
          span: region.span,
          visibleStart: visibleRange?.start ?? 0,
          visibleEnd: visibleRange?.end ?? region.cell.plainText.length,
        ),
      );
    }
    return targets;
  }

  ({int start, int end})? _visibleRangeForSourceRange({
    required String source,
    required BusyBlock block,
    required SourceSpan span,
    required int sourceStart,
    required int sourceEnd,
  }) {
    final text = busyMarkWysiwygEditableText(block);
    if (text.isEmpty) {
      return (start: 0, end: 0);
    }
    final linkSyntax = _positionedLinkSyntax(source, block, span);
    if (linkSyntax == null) return null;
    int? first;
    var last = 0;
    for (var index = 0; index < text.length; index++) {
      final charStart = _visibleOffsetToSource(
        source,
        block,
        index,
        sourceSpan: span,
        endBoundary: false,
        visibleText: text,
        linkSyntax: linkSyntax,
      );
      final charEnd = _visibleOffsetToSource(
        source,
        block,
        index + 1,
        sourceSpan: span,
        endBoundary: true,
        visibleText: text,
        linkSyntax: linkSyntax,
      );
      if (charStart == null || charEnd == null) {
        continue;
      }
      if (charEnd > sourceStart && charStart < sourceEnd) {
        first ??= index;
        last = index + 1;
      }
    }
    if (first != null) {
      return (start: first, end: last);
    }
    final rawOffset = sourceStart.clamp(span.startOffset, span.endOffset);
    final nearest =
        [
          for (var index = 0; index <= text.length; index++)
            (
              index: index,
              sourceOffset:
                  _visibleOffsetToSource(
                    source,
                    block,
                    index,
                    sourceSpan: span,
                    endBoundary: false,
                    visibleText: text,
                    linkSyntax: linkSyntax,
                  ) ??
                  span.startOffset,
            ),
        ]..sort(
          (left, right) => (left.sourceOffset - rawOffset).abs().compareTo(
            (right.sourceOffset - rawOffset).abs(),
          ),
        );
    final offset = nearest.first.index;
    return (start: offset, end: offset);
  }

  void _navigateToSourceTarget(_WysiwygSourceTarget target) {
    _revealBlockThen(target.outerBlockId, () {
      _jumpToBlockAndAlign(target.outerBlockId, alignment: 0.04);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        final cellId = target.cellId;
        if (cellId != null) {
          _setActiveTableCell(target.outerBlockId, cellId);
          final controller = _tableCellControllers[cellId];
          final focusNode = _tableCellFocusNodes[cellId];
          if (focusNode != null) {
            BusyMarkEditorFocusRestoration.reveal(focusNode);
          }
          focusNode?.requestFocus();
          if (controller != null) {
            controller.selection = TextSelection(
              baseOffset: target.visibleStart
                  .clamp(0, controller.text.length)
                  .toInt(),
              extentOffset: target.visibleEnd
                  .clamp(0, controller.text.length)
                  .toInt(),
            );
          }
          final context = _tableCellKeys[cellId]?.currentContext;
          if (context != null) {
            Scrollable.ensureVisible(
              context,
              duration: BusyMarkMotion.scroll,
              curve: Curves.easeOutCubic,
              alignment: 0.04,
            );
          }
          return;
        }
        final block = target.block;
        final controller = _textControllers[block.id];
        if (controller != null && _focusNodes[block.id] != null) {
          _setActiveBlock(block.id);
          BusyMarkEditorFocusRestoration.reveal(_focusNodes[block.id]!);
          _focusNodes[block.id]!.requestFocus();
          controller.selection = TextSelection(
            baseOffset: target.visibleStart
                .clamp(0, controller.text.length)
                .toInt(),
            extentOffset: target.visibleEnd
                .clamp(0, controller.text.length)
                .toInt(),
          );
        }
      });
    });
  }

  BusyBlock? _blockForSearchQuery(String query) {
    final normalizedQuery = query.toLowerCase();
    for (final entry in _editableBlockEntries(
      _documentController.document.blocks,
    )) {
      if (entry.block.plainText.toLowerCase().contains(normalizedQuery)) {
        return entry.block;
      }
    }
    return null;
  }

  bool _ensureBlockVisible(String blockId, {required double alignment}) {
    final targetContext = _blockKeys[blockId]?.currentContext;
    if (targetContext == null) {
      return false;
    }
    Scrollable.ensureVisible(
      targetContext,
      duration: BusyMarkMotion.scroll,
      curve: Curves.easeOutCubic,
      alignment: alignment,
    );
    return true;
  }

  void _jumpToBlockAndAlign(String blockId, {required double alignment}) {
    final request = widget.scrollRequest;
    if (!_jumpToBlock(blockId, alignment: alignment)) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.scrollRequest == request) {
        _ensureBlockVisible(blockId, alignment: alignment);
      }
    });
  }

  bool _jumpToBlock(String blockId, {required double alignment}) {
    if (!_itemScrollController.isAttached) {
      return false;
    }
    final entries = _editorRenderEntries(_documentController.document.blocks);
    final index = entries.indexWhere(
      (entry) => _renderEntryContainsBlock(entry, blockId),
    );
    if (index < 0) {
      return false;
    }
    _itemScrollController.jumpTo(index: index, alignment: alignment);
    return true;
  }

  bool _renderEntryContainsBlock(_EditorRenderEntry entry, String blockId) {
    if (entry.block.id == blockId) {
      return true;
    }
    return entry.children?.any(
          (child) => _renderEntryContainsBlock(child, blockId),
        ) ??
        false;
  }

  BusyBlock? _headingBlockForId(String headingId) {
    for (final heading in _documentController.document.outline) {
      if (heading.id != headingId) {
        continue;
      }
      final blockId = heading.editorBlockId;
      if (blockId != null) {
        return _documentController.blockById(blockId);
      }
    }
    return null;
  }

  void _focusActiveOrFirstBlock({
    int? initialSelectionOffset,
    bool reveal = true,
  }) {
    final blocks = _focusableBlocks();
    final activeBlock = _activeBlockId == null
        ? null
        : _documentController.blockById(_activeBlockId!);
    if (activeBlock?.kind == BusyBlockKind.table || blocks.isEmpty) {
      final cells = _tableCellEntries(_documentController.document.blocks);
      final cell =
          cells.where((entry) => entry.cell.id == _activeCellId).firstOrNull ??
          cells
              .where((entry) => entry.table.id == activeBlock?.id)
              .firstOrNull ??
          (blocks.isEmpty ? cells.firstOrNull : null);
      if (cell != null) {
        final selection = _tableCellControllers[cell.cell.id]?.selection;
        _focusTextTargetAfterFrame(
          cell.cell.id,
          offset:
              initialSelectionOffset ??
              (selection?.isValid == true ? selection!.extentOffset : 0),
        );
        return;
      }
    }
    if (blocks.isEmpty) {
      final first = _editableBlocks(
        _documentController.document.blocks,
      ).firstOrNull;
      if (first != null) {
        _activeBlockId = first.id;
        _activeCellId = null;
        _selectionFocusNode.requestFocus();
      }
      return;
    }
    final content =
        activeBlock == null || blocks.any((block) => block.id == activeBlock.id)
        ? null
        : _firstEditableBlockIn(_editorRenderEntries(activeBlock.children));
    final blockId = blocks.any((block) => block.id == _activeBlockId)
        ? _activeBlockId!
        : content != null && blocks.any((block) => block.id == content.id)
        ? content.id
        : blocks.first.id;
    final focusNode = _focusNodes[blockId];
    final controller = _textControllers[blockId];
    if (focusNode == null || controller == null) {
      return;
    }
    _activeBlockId = blockId;
    _activeCellId = null;
    if (!focusNode.hasFocus) {
      if (reveal) BusyMarkEditorFocusRestoration.reveal(focusNode);
      focusNode.requestFocus();
    }
    final selection = controller.selection;
    if (!selection.isValid || selection.baseOffset < 0) {
      controller.selection = TextSelection.collapsed(
        offset:
            initialSelectionOffset?.clamp(0, controller.text.length).toInt() ??
            controller.text.length,
      );
    }
  }

  KeyEventResult _handleBlockKeyEvent(String blockId, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final keyboard = HardwareKeyboard.instance;
    final key = event.logicalKey;
    if (DocumentReadOnlyScope.of(context) &&
        {
          LogicalKeyboardKey.enter,
          LogicalKeyboardKey.backspace,
          LogicalKeyboardKey.delete,
          LogicalKeyboardKey.tab,
        }.contains(key)) {
      return KeyEventResult.ignored;
    }
    final commands =
        BusyMarkCommandRegistryScope.read(context) ??
        BusyMarkCommandCatalog.metadata;
    if ((event is KeyDownEvent || event is KeyRepeatEvent) &&
        key == LogicalKeyboardKey.tab &&
        !_hasCommandModifierPressed()) {
      _activeBlockId = blockId;
      final block = _documentController.blockById(blockId);
      if (block != null && _isListItemBlock(block)) {
        if (keyboard.isShiftPressed) {
          _applyOutdentCommand();
        } else {
          _applyIndentCommand();
        }
        return KeyEventResult.handled;
      }
    }
    if ((event is KeyDownEvent || event is KeyRepeatEvent) &&
        commands.shortcutAccepts(
          BusyMarkCommandIds.textInsertIndentation,
          event,
          keyboard,
        )) {
      _activeBlockId = blockId;
      return _insertTabIntoBlock(blockId)
          ? KeyEventResult.handled
          : KeyEventResult.ignored;
    }
    final isRepeatedArrowKey =
        event is KeyRepeatEvent &&
        (key == LogicalKeyboardKey.arrowUp ||
            key == LogicalKeyboardKey.arrowDown ||
            key == LogicalKeyboardKey.arrowLeft ||
            key == LogicalKeyboardKey.arrowRight);
    if (event is! KeyDownEvent && !isRepeatedArrowKey) {
      return KeyEventResult.ignored;
    }
    _activeBlockId = blockId;
    if (commands.shortcutAccepts(
      BusyMarkCommandIds.textSelectAll,
      event,
      keyboard,
    )) {
      _selectAllForActiveBlock();
      return KeyEventResult.handled;
    }
    if (commands.shortcutAccepts(
          BusyMarkCommandIds.textCopy,
          event,
          keyboard,
        ) &&
        _copyCurrentSelection()) {
      return KeyEventResult.handled;
    }
    if (commands.shortcutAccepts(BusyMarkCommandIds.textCut, event, keyboard) &&
        _cutCurrentSelection()) {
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
      BusyMarkCommandIds.textRedo,
      event,
      keyboard,
    )) {
      _traverseDocumentHistory(redo: true);
      return KeyEventResult.handled;
    }
    if (commands.shortcutAccepts(
      BusyMarkCommandIds.textUndo,
      event,
      keyboard,
    )) {
      _traverseDocumentHistory(redo: false);
      return KeyEventResult.handled;
    }
    if (widget.onOpenSearch != null &&
        commands.shortcutAccepts(BusyMarkCommandIds.search, event, keyboard)) {
      widget.onOpenSearch?.call();
      return KeyEventResult.handled;
    }
    if (commands.shortcutAccepts(
      BusyMarkCommandIds.textEscape,
      event,
      keyboard,
    )) {
      widget.onCloseSearch?.call();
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
          (widget.onAiEdit == null || _currentSelectionRanges().isEmpty)) {
        return KeyEventResult.ignored;
      }
      _applyEditorShortcutAction(shortcutAction);
      return KeyEventResult.handled;
    }
    if (commands.blocksReplacedDefault(event, keyboard, const {
      BusyMarkCommandScope.editor,
      BusyMarkCommandScope.wysiwyg,
      BusyMarkCommandScope.textEditing,
    })) {
      return KeyEventResult.handled;
    }
    if (event is KeyDownEvent &&
        key == LogicalKeyboardKey.enter &&
        keyboard.isControlPressed &&
        !keyboard.isAltPressed &&
        !keyboard.isMetaPressed &&
        !keyboard.isShiftPressed) {
      final block = _documentController.blockById(blockId);
      if (block?.kind == BusyBlockKind.codeBlock) {
        final paragraphId = _documentController.exitCodeBlock(blockId);
        if (paragraphId != null) {
          _focusBlockAfterFrame(paragraphId, offset: 0);
          return KeyEventResult.handled;
        }
      }
    }
    if (keyboard.isControlPressed &&
        !keyboard.isAltPressed &&
        !keyboard.isMetaPressed &&
        (key == LogicalKeyboardKey.arrowLeft ||
            key == LogicalKeyboardKey.arrowRight)) {
      if (_hasBlockSelection && !keyboard.isShiftPressed) {
        return _collapseDocumentSelectionForArrow(key);
      }
      final boundaryResult = keyboard.isShiftPressed
          ? _extendKeyboardSelectionByWord(blockId, key)
          : _moveWordCaretAcrossBlockBoundary(blockId, key);
      if (boundaryResult == KeyEventResult.handled) {
        return boundaryResult;
      }
    }
    if (_hasCommandModifierPressed()) {
      return KeyEventResult.ignored;
    }
    if ((key == LogicalKeyboardKey.backspace ||
            key == LogicalKeyboardKey.delete) &&
        _hasBlockSelection) {
      _deleteBlockSelection();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter && _hasBlockSelection) {
      _replaceDocumentSelectionWithText('\n');
      return KeyEventResult.handled;
    }
    final shiftPressed = HardwareKeyboard.instance.isShiftPressed;
    final isArrowKey =
        key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight;
    final isVerticalArrow =
        key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.arrowDown;
    if (!isVerticalArrow) {
      _resetVerticalCaretMovement();
    }
    if (shiftPressed && isArrowKey) {
      return _extendKeyboardSelection(blockId, key);
    }
    if (!shiftPressed && isArrowKey && _hasBlockSelection) {
      return _collapseDocumentSelectionForArrow(key);
    }
    final controller = _textControllers[blockId];
    if (controller == null || !controller.selection.isValid) {
      return KeyEventResult.ignored;
    }
    final selection = controller.selection;
    if (!selection.isCollapsed) {
      if (key == LogicalKeyboardKey.enter && !shiftPressed) {
        final start = math
            .min(selection.start, selection.end)
            .clamp(0, controller.text.length)
            .toInt();
        final end = math
            .max(selection.start, selection.end)
            .clamp(start, controller.text.length)
            .toInt();
        final activeInlineKinds = _activeInlineKindsAt(blockId, start);
        _reportLiveHistorySession();
        final result = _documentController.applyEnterAt(
          blockId,
          start,
          selectionEnd: end,
        );
        if (result == null) {
          return KeyEventResult.handled;
        }
        if (_documentController.blockText(result.blockId).isEmpty) {
          _setPendingInlineKinds(result.blockId, activeInlineKinds);
        }
        _emitMarkdown();
        _focusBlockAfterFrame(result.blockId, offset: result.offset);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    final offset = controller.selection.extentOffset
        .clamp(0, controller.text.length)
        .toInt();
    final block = _documentController.blockById(blockId);
    if (block == null) {
      return KeyEventResult.ignored;
    }
    final textDirection = busyMarkWysiwygBlockTextDirection(
      block,
      fallback: Directionality.of(context),
    );
    final previousBlockKey = textDirection == TextDirection.rtl
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;
    final nextBlockKey = textDirection == TextDirection.rtl
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    if (key == LogicalKeyboardKey.enter) {
      final activeInlineKinds = _activeInlineKindsAt(blockId, offset);
      _reportLiveHistorySession();
      final result = _documentController.applyEnterAt(blockId, offset);
      if (result == null) {
        return KeyEventResult.handled;
      }
      if (_documentController.blockText(result.blockId).isEmpty) {
        _setPendingInlineKinds(result.blockId, activeInlineKinds);
      }
      _emitMarkdown();
      _focusBlockAfterFrame(result.blockId, offset: result.offset);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.backspace && offset == 0) {
      _reportLiveHistorySession();
      final result = _documentController.applyBackspaceAtStart(blockId);
      if (result == null) {
        return KeyEventResult.ignored;
      }
      _emitMarkdown();
      _focusBlockAfterFrame(result.blockId, offset: result.offset);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      return _moveCaretVertically(blockId, -1);
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      if (block.kind == BusyBlockKind.codeBlock &&
          offset == controller.text.length &&
          _relativeFocusableBlock(blockId, 1) == null) {
        final paragraphId = _documentController.exitCodeBlock(blockId);
        if (paragraphId != null) {
          _focusBlockAfterFrame(paragraphId, offset: 0);
          return KeyEventResult.handled;
        }
      }
      return _moveCaretVertically(blockId, 1);
    }
    if (key == previousBlockKey && offset == 0) {
      return _focusRelativeBlock(blockId, -1, desiredOffset: _MoveToBlockEnd());
    }
    if (key == nextBlockKey && offset == controller.text.length) {
      return _focusRelativeBlock(blockId, 1, desiredOffset: 0);
    }
    return KeyEventResult.ignored;
  }

  KeyEventResult _handleTableCellKeyEvent(
    String tableBlockId,
    String cellId,
    KeyEvent event,
  ) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    _setActiveTableCell(tableBlockId, cellId);
    final keyboard = HardwareKeyboard.instance;
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.tab &&
        !_hasCommandModifierPressed()) {
      return _moveTableCellFocus(
        tableBlockId,
        cellId,
        backwards: keyboard.isShiftPressed,
      );
    }
    final commands =
        BusyMarkCommandRegistryScope.read(context) ??
        BusyMarkCommandCatalog.metadata;
    if (commands.shortcutAccepts(
      BusyMarkCommandIds.textSelectAll,
      event,
      keyboard,
    )) {
      _selectAllForActiveBlock();
      return KeyEventResult.handled;
    }
    if (commands.shortcutAccepts(
      BusyMarkCommandIds.textCopy,
      event,
      keyboard,
    )) {
      return _copyCurrentSelection()
          ? KeyEventResult.handled
          : KeyEventResult.ignored;
    }
    if (commands.shortcutAccepts(BusyMarkCommandIds.textCut, event, keyboard)) {
      return _cutCurrentSelection()
          ? KeyEventResult.handled
          : KeyEventResult.ignored;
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
      _traverseDocumentHistory(redo: false);
      return KeyEventResult.handled;
    }
    if (commands.shortcutAccepts(
      BusyMarkCommandIds.textRedo,
      event,
      keyboard,
    )) {
      _traverseDocumentHistory(redo: true);
      return KeyEventResult.handled;
    }
    if (widget.onOpenSearch != null &&
        commands.shortcutAccepts(BusyMarkCommandIds.search, event, keyboard)) {
      widget.onOpenSearch?.call();
      return KeyEventResult.handled;
    }
    final commandId = commands.matchingCommandId(
      event,
      keyboard,
      scope: BusyMarkCommandScope.editor,
    );
    final action = commandId == null
        ? null
        : BusyMarkEditorShortcutAction.values
              .where((candidate) => commandId == 'editor.${candidate.name}')
              .firstOrNull;
    if (action != null) {
      _applyEditorShortcutAction(action);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  KeyEventResult _moveTableCellFocus(
    String tableBlockId,
    String cellId, {
    required bool backwards,
  }) {
    final table = _documentController.blockById(tableBlockId);
    if (table == null || table.kind != BusyBlockKind.table) {
      return KeyEventResult.ignored;
    }
    final cells = [
      for (final row in table.children)
        for (final cell in row.children) cell,
    ];
    final currentIndex = cells.indexWhere((cell) => cell.id == cellId);
    if (currentIndex < 0) {
      return KeyEventResult.ignored;
    }

    final targetIndex = currentIndex + (backwards ? -1 : 1);
    if (targetIndex >= 0 && targetIndex < cells.length) {
      final target = cells[targetIndex];
      final controller = _tableCellControllers[target.id];
      final focusNode = _tableCellFocusNodes[target.id];
      if (controller == null || focusNode == null) {
        return KeyEventResult.ignored;
      }
      _setActiveTableCell(tableBlockId, target.id);
      controller.selection = TextSelection.collapsed(
        offset: backwards ? controller.text.length : 0,
      );
      BusyMarkEditorFocusRestoration.reveal(focusNode);
      focusNode.requestFocus();
      return KeyEventResult.handled;
    }
    if (backwards || table.children.isEmpty) {
      return KeyEventResult.ignored;
    }

    _clearBlockSelection();
    _reportLiveHistorySession();
    _documentController.insertTableRow(
      tableBlockId,
      table.children.length - 1,
      after: true,
    );
    final updatedTable = _documentController.blockById(tableBlockId);
    final newRow = updatedTable?.children.lastOrNull;
    final firstNewCell = newRow?.children.firstOrNull;
    if (firstNewCell == null) {
      return KeyEventResult.ignored;
    }
    _setActiveTableCell(tableBlockId, firstNewCell.id);
    _emitMarkdown();
    _focusTextTargetAfterFrame(firstNewCell.id, offset: 0);
    return KeyEventResult.handled;
  }

  bool _hasCommandModifierPressed() {
    final keyboard = HardwareKeyboard.instance;
    return keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed;
  }

  KeyEventResult _moveWordCaretAcrossBlockBoundary(
    String blockId,
    LogicalKeyboardKey key,
  ) {
    if (_hasBlockSelection) {
      return KeyEventResult.ignored;
    }
    final controller = _textControllers[blockId];
    final selection = controller?.selection;
    if (controller == null ||
        selection == null ||
        !selection.isValid ||
        !selection.isCollapsed) {
      return KeyEventResult.ignored;
    }
    final position = _DocumentTextPosition(
      blockId: blockId,
      offset: selection.extentOffset.clamp(0, controller.text.length).toInt(),
      affinity: selection.affinity,
    );
    final target = _horizontalCaretTarget(position, key);
    if (target == null || target.blockId == blockId) {
      return KeyEventResult.ignored;
    }
    _resetVerticalCaretMovement();
    _applyKeyboardSelection(
      _DocumentTextSelection(anchor: target, extent: target),
      collapse: true,
      towardStart: target.offset == 0,
    );
    return KeyEventResult.handled;
  }

  KeyEventResult _focusRelativeBlock(
    String blockId,
    int direction, {
    required Object desiredOffset,
  }) {
    final blocks = _focusableBlocks();
    final index = blocks.indexWhere((block) => block.id == blockId);
    if (index == -1) {
      return KeyEventResult.ignored;
    }
    final nextIndex = index + direction;
    if (nextIndex < 0 || nextIndex >= blocks.length) {
      return KeyEventResult.ignored;
    }
    final nextBlock = blocks[nextIndex];
    final controller = _textControllerFor(nextBlock);
    final focusNode = _focusNodeFor(nextBlock);
    _activeBlockId = nextBlock.id;
    BusyMarkEditorFocusRestoration.reveal(focusNode);
    focusNode.requestFocus();
    final offset = desiredOffset is _MoveToBlockEnd
        ? controller.text.length
        : (desiredOffset as int).clamp(0, controller.text.length).toInt();
    controller.selection = TextSelection.collapsed(offset: offset);
    return KeyEventResult.handled;
  }

  KeyEventResult _extendKeyboardSelection(
    String blockId,
    LogicalKeyboardKey key,
  ) {
    final selection = _keyboardSelectionFor(blockId);
    if (selection == null) {
      return KeyEventResult.ignored;
    }
    final extent = selection.extent;
    final _DocumentTextPosition? target;
    if (key == LogicalKeyboardKey.arrowUp) {
      target = _verticalCaretTarget(extent, -1, selecting: true);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      target = _verticalCaretTarget(extent, 1, selecting: true);
    } else if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight) {
      target = _horizontalCaretTarget(extent, key, selecting: true);
    } else {
      target = null;
    }
    if (target == null) {
      return KeyEventResult.handled;
    }
    _applyKeyboardSelection(
      _DocumentTextSelection(anchor: selection.anchor, extent: target),
    );
    return KeyEventResult.handled;
  }

  KeyEventResult _extendKeyboardSelectionByWord(
    String blockId,
    LogicalKeyboardKey key,
  ) {
    final selection = _keyboardSelectionFor(blockId);
    if (selection == null) {
      return KeyEventResult.ignored;
    }
    final target = _wordCaretTarget(selection.extent, key);
    if (target == null) {
      return KeyEventResult.ignored;
    }
    _resetVerticalCaretMovement();
    _applyKeyboardSelection(
      _DocumentTextSelection(anchor: selection.anchor, extent: target),
    );
    return KeyEventResult.handled;
  }

  _DocumentTextSelection? _keyboardSelectionFor(String fallbackBlockId) {
    final documentSelection = _documentSelection;
    if (documentSelection != null) {
      return documentSelection;
    }
    final controller = _textControllers[fallbackBlockId];
    final selection = controller?.selection;
    if (controller == null || selection == null || !selection.isValid) {
      return null;
    }
    return _DocumentTextSelection(
      anchor: _DocumentTextPosition(
        blockId: fallbackBlockId,
        offset: selection.baseOffset.clamp(0, controller.text.length).toInt(),
      ),
      extent: _DocumentTextPosition(
        blockId: fallbackBlockId,
        offset: selection.extentOffset.clamp(0, controller.text.length).toInt(),
        affinity: selection.affinity,
      ),
    );
  }

  _DocumentTextPosition? _horizontalCaretTarget(
    _DocumentTextPosition position,
    LogicalKeyboardKey key, {
    bool selecting = false,
  }) {
    final block = _documentController.blockById(position.blockId);
    final controller = _textControllers[position.blockId];
    if (block == null || controller == null) {
      return null;
    }
    final textDirection = busyMarkWysiwygBlockTextDirection(
      block,
      fallback: Directionality.of(context),
    );
    final forwardKey = textDirection == TextDirection.rtl
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    final forward = key == forwardKey;
    final offset = position.offset.clamp(0, controller.text.length).toInt();
    final boundary = CharacterBoundary(controller.text);
    if (forward && offset < controller.text.length) {
      return _DocumentTextPosition(
        blockId: position.blockId,
        offset:
            boundary.getTrailingTextBoundaryAt(offset) ??
            controller.text.length,
      );
    }
    if (!forward && offset > 0) {
      return _DocumentTextPosition(
        blockId: position.blockId,
        offset: boundary.getLeadingTextBoundaryAt(offset - 1) ?? 0,
      );
    }
    final nextBlock = selecting
        ? _relativeSelectionBlock(position.blockId, forward ? 1 : -1)
        : _relativeFocusableBlock(position.blockId, forward ? 1 : -1);
    if (nextBlock == null) {
      return position;
    }
    return _DocumentTextPosition(
      blockId: nextBlock.id,
      offset: forward || nextBlock.kind == BusyBlockKind.table
          ? 0
          : _textControllerFor(nextBlock).text.length,
    );
  }

  _DocumentTextPosition? _wordCaretTarget(
    _DocumentTextPosition position,
    LogicalKeyboardKey key,
  ) {
    final block = _documentController.blockById(position.blockId);
    final controller = _textControllers[position.blockId];
    if (block == null || controller == null) {
      return null;
    }
    final textDirection = busyMarkWysiwygBlockTextDirection(
      block,
      fallback: Directionality.of(context),
    );
    final forwardKey = textDirection == TextDirection.rtl
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    final forward = key == forwardKey;
    final offset = position.offset.clamp(0, controller.text.length).toInt();
    if ((forward && offset < controller.text.length) ||
        (!forward && offset > 0)) {
      final wordBoundary = _renderEditableForBlock(
        position.blockId,
      )?.wordBoundaries.moveByWordBoundary;
      if (wordBoundary == null) {
        return null;
      }
      final editableOffset = controller
          .editablePosition(
            TextPosition(
              offset: offset,
              affinity: forward
                  ? TextAffinity.downstream
                  : TextAffinity.upstream,
            ),
          )
          .offset;
      final boundary = forward
          ? wordBoundary.getTrailingTextBoundaryAt(editableOffset)
          : wordBoundary.getLeadingTextBoundaryAt(editableOffset - 1);
      return _DocumentTextPosition(
        blockId: position.blockId,
        offset: boundary == null
            ? (forward ? controller.text.length : 0)
            : controller.documentOffset(boundary),
      );
    }
    final nextBlock = _relativeSelectionBlock(
      position.blockId,
      forward ? 1 : -1,
    );
    if (nextBlock == null) {
      return position;
    }
    return _DocumentTextPosition(
      blockId: nextBlock.id,
      offset: forward || nextBlock.kind == BusyBlockKind.table
          ? 0
          : _textControllerFor(nextBlock).text.length,
    );
  }

  KeyEventResult _moveCaretVertically(String blockId, int direction) {
    final controller = _textControllers[blockId];
    final selection = controller?.selection;
    if (controller == null || selection == null || !selection.isValid) {
      return KeyEventResult.ignored;
    }
    final target = _verticalCaretTarget(
      _DocumentTextPosition(
        blockId: blockId,
        offset: selection.extentOffset.clamp(0, controller.text.length).toInt(),
        affinity: selection.affinity,
      ),
      direction,
    );
    if (target == null) {
      return KeyEventResult.ignored;
    }
    _applyKeyboardSelection(
      _DocumentTextSelection(anchor: target, extent: target),
    );
    return KeyEventResult.handled;
  }

  _DocumentTextPosition? _verticalCaretTarget(
    _DocumentTextPosition position,
    int direction, {
    bool selecting = false,
  }) {
    final block = _documentController.blockById(position.blockId);
    if (block?.kind == BusyBlockKind.table) {
      final next = _relativeSelectionBlock(position.blockId, direction);
      return next == null
          ? position
          : _DocumentTextPosition(
              blockId: next.id,
              offset: direction < 0 ? next.plainText.length : 0,
            );
    }
    final controller = _textControllers[position.blockId];
    if (controller == null) {
      return null;
    }
    final currentPosition = controller.editablePosition(
      TextPosition(
        offset: position.offset.clamp(0, controller.text.length).toInt(),
        affinity: position.affinity,
      ),
    );
    final renderEditable = _renderEditableForBlock(position.blockId);
    if (renderEditable != null && renderEditable.hasSize) {
      final runMatches =
          _verticalCaretMovementBlockId == position.blockId &&
          _verticalCaretMovementPosition == currentPosition &&
          (_verticalCaretMovement?.isValid ?? false);
      if (!runMatches) {
        _verticalCaretMovement = renderEditable.startVerticalCaretMovement(
          currentPosition,
        );
        _verticalCaretMovementBlockId = position.blockId;
        _verticalCaretMovementPosition = currentPosition;
        final caret = renderEditable.getLocalRectForCaret(currentPosition);
        _preferredVerticalCaretX = renderEditable
            .localToGlobal(caret.topLeft)
            .dx;
      }
      final run = _verticalCaretMovement!;
      final moved = direction < 0 ? run.movePrevious() : run.moveNext();
      if (moved) {
        final target = run.current;
        _verticalCaretMovementPosition = target;
        return _DocumentTextPosition(
          blockId: position.blockId,
          offset: controller.documentOffset(target.offset),
          affinity: target.affinity,
        );
      }
    }

    final nextBlock = selecting
        ? _relativeSelectionBlock(position.blockId, direction)
        : _relativeFocusableBlock(position.blockId, direction);
    if (nextBlock == null) {
      final boundaryOffset = direction < 0 ? 0 : controller.text.length;
      final target = _DocumentTextPosition(
        blockId: position.blockId,
        offset: boundaryOffset,
      );
      _verticalCaretMovementPosition = controller.editablePosition(
        TextPosition(offset: boundaryOffset),
      );
      return target;
    }
    if (nextBlock.kind == BusyBlockKind.table) {
      _resetVerticalCaretMovement();
      return _DocumentTextPosition(blockId: nextBlock.id, offset: 0);
    }
    final nextController = _textControllerFor(nextBlock);
    final nextRenderEditable = _renderEditableForBlock(nextBlock.id);
    var targetPosition = nextController.editablePosition(
      TextPosition(
        offset: position.offset.clamp(0, nextController.text.length).toInt(),
      ),
    );
    if (nextRenderEditable != null && nextRenderEditable.hasSize) {
      final edgePosition = nextController.editablePosition(
        TextPosition(
          offset: direction < 0 ? nextController.text.length : 0,
          affinity: direction < 0
              ? TextAffinity.upstream
              : TextAffinity.downstream,
        ),
      );
      final edgeCaret = nextRenderEditable.getLocalRectForCaret(edgePosition);
      final edgeGlobal = nextRenderEditable.localToGlobal(edgeCaret.center);
      targetPosition = nextRenderEditable.getPositionForPoint(
        Offset(_preferredVerticalCaretX ?? edgeGlobal.dx, edgeGlobal.dy),
      );
      _verticalCaretMovement = nextRenderEditable.startVerticalCaretMovement(
        targetPosition,
      );
    } else {
      _verticalCaretMovement = null;
    }
    _verticalCaretMovementBlockId = nextBlock.id;
    _verticalCaretMovementPosition = targetPosition;
    return _DocumentTextPosition(
      blockId: nextBlock.id,
      offset: nextController
          .documentOffset(targetPosition.offset)
          .clamp(0, nextController.text.length)
          .toInt(),
      affinity: targetPosition.affinity,
    );
  }

  BusyBlock? _relativeFocusableBlock(String blockId, int direction) {
    final blocks = _focusableBlocks();
    final index = blocks.indexWhere((block) => block.id == blockId);
    if (index == -1) {
      return null;
    }
    final targetIndex = index + direction;
    return targetIndex < 0 || targetIndex >= blocks.length
        ? null
        : blocks[targetIndex];
  }

  BusyBlock? _relativeSelectionBlock(String blockId, int direction) {
    final blocks = _editableBlocks(_documentController.document.blocks)
        .where(
          (block) =>
              _isFocusableTextBlock(block) ||
              block.kind == BusyBlockKind.image ||
              block.kind == BusyBlockKind.video ||
              block.kind == BusyBlockKind.table,
        )
        .toList();
    final index = blocks.indexWhere((block) => block.id == blockId);
    final target = index + direction;
    return index < 0 || target < 0 || target >= blocks.length
        ? null
        : blocks[target];
  }

  RenderEditable? _renderEditableForBlock(String blockId) {
    final renderObject = _blockKeys[blockId]?.currentContext
        ?.findRenderObject();
    return renderObject == null ? null : _findRenderEditable(renderObject);
  }

  RenderEditable? _findRenderEditable(RenderObject renderObject) {
    if (renderObject is RenderEditable) {
      return renderObject;
    }
    RenderEditable? result;
    renderObject.visitChildren((child) {
      result ??= _findRenderEditable(child);
    });
    return result;
  }

  void _applyKeyboardSelection(
    _DocumentTextSelection selection, {
    bool collapse = false,
    bool towardStart = true,
  }) {
    final anchor = _clampDocumentPosition(selection.anchor);
    final extent = _clampDocumentPosition(selection.extent);
    if (anchor == null || extent == null) {
      return;
    }
    final nextSelection = _DocumentTextSelection(
      anchor: anchor,
      extent: extent,
    );
    final extentBlock = _documentController.blockById(extent.blockId);
    if (extentBlock == null) {
      return;
    }
    _activeBlockId = extent.blockId;
    if (collapse && extentBlock.kind == BusyBlockKind.table) {
      _clearBlockSelection();
      final cells = [for (final row in extentBlock.children) ...row.children];
      final cell = towardStart ? cells.firstOrNull : cells.lastOrNull;
      if (cell != null) {
        _focusTextTargetAfterFrame(
          cell.id,
          offset: towardStart ? 0 : cell.plainText.length,
        );
      }
      return;
    }
    if (anchor.blockId == extent.blockId &&
        _isFocusableTextBlock(extentBlock)) {
      final controller = _textControllerFor(extentBlock);
      final focusNode = _focusNodeFor(extentBlock);
      if (_documentSelection != null) {
        setState(() => _documentSelection = null);
      }
      BusyMarkEditorFocusRestoration.reveal(focusNode);
      focusNode.requestFocus();
      controller.selection = TextSelection(
        baseOffset: anchor.offset,
        extentOffset: extent.offset,
        affinity: extent.affinity,
      );
      _collapseInactiveFieldSelections(extent.blockId);
      return;
    }
    setState(() => _documentSelection = nextSelection);
    if (!_isFocusableTextBlock(extentBlock)) {
      _focusDocumentSelectionExtent();
    } else {
      final controller = _textControllerFor(extentBlock);
      final focusNode = _focusNodeFor(extentBlock);
      if (!_selectionFocusNode.hasPrimaryFocus) {
        BusyMarkEditorFocusRestoration.reveal(focusNode);
        focusNode.requestFocus();
      }
      controller.selection = TextSelection.collapsed(
        offset: extent.offset,
        affinity: extent.affinity,
      );
      _collapseInactiveFieldSelections(extent.blockId);
    }
  }

  _DocumentTextPosition? _clampDocumentPosition(
    _DocumentTextPosition position,
  ) {
    final block = _editableBlocks(
      _documentController.document.blocks,
    ).where((block) => block.id == position.blockId).firstOrNull;
    if (block == null) {
      return null;
    }
    return _DocumentTextPosition(
      blockId: position.blockId,
      offset: block.kind == BusyBlockKind.table
          ? 0
          : position.offset
                .clamp(0, _textControllerFor(block).text.length)
                .toInt(),
      affinity: position.affinity,
    );
  }

  KeyEventResult _collapseDocumentSelectionForArrow(LogicalKeyboardKey key) {
    final selection = _documentSelection;
    if (selection == null) {
      return KeyEventResult.ignored;
    }
    final ordered = _orderedDocumentSelection(selection);
    if (ordered == null) {
      return KeyEventResult.ignored;
    }
    final extentBlock = _documentController.blockById(selection.extent.blockId);
    if (extentBlock == null) {
      return KeyEventResult.ignored;
    }
    final textDirection = busyMarkWysiwygBlockTextDirection(
      extentBlock,
      fallback: Directionality.of(context),
    );
    final towardStartKey = textDirection == TextDirection.rtl
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;
    final towardStart =
        key == LogicalKeyboardKey.arrowUp || key == towardStartKey;
    final target = towardStart ? ordered.start : ordered.end;
    _resetVerticalCaretMovement();
    _applyKeyboardSelection(
      _DocumentTextSelection(anchor: target, extent: target),
      collapse: true,
      towardStart: towardStart,
    );
    return KeyEventResult.handled;
  }

  _OrderedDocumentSelection? _orderedDocumentSelection(
    _DocumentTextSelection selection,
  ) {
    final blocks = _editableBlocks(_documentController.document.blocks);
    final anchorIndex = blocks.indexWhere(
      (block) => block.id == selection.anchor.blockId,
    );
    final extentIndex = blocks.indexWhere(
      (block) => block.id == selection.extent.blockId,
    );
    if (anchorIndex == -1 || extentIndex == -1) {
      return null;
    }
    final anchorFirst =
        anchorIndex < extentIndex ||
        (anchorIndex == extentIndex &&
            selection.anchor.offset <= selection.extent.offset);
    return _OrderedDocumentSelection(
      start: anchorFirst ? selection.anchor : selection.extent,
      end: anchorFirst ? selection.extent : selection.anchor,
    );
  }

  void _resetVerticalCaretMovement() {
    _verticalCaretMovement = null;
    _verticalCaretMovementBlockId = null;
    _verticalCaretMovementPosition = null;
    _preferredVerticalCaretX = null;
  }

  void _focusBlockAfterFrame(String blockId, {required int offset}) {
    _activeBlockId = blockId;
    final pending = _PendingTextFocus(targetId: blockId, offset: offset);
    _pendingTextFocus = pending;
    final generation = _documentGeneration;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          !identical(_pendingTextFocus, pending) ||
          generation != _documentGeneration) {
        return;
      }
      _pendingTextFocus = null;
      final block = _documentController.blockById(blockId);
      if (block == null) {
        return;
      }
      final focusNode = _focusNodeFor(block);
      final controller = _textControllerFor(block);
      BusyMarkEditorFocusRestoration.reveal(focusNode);
      focusNode.requestFocus();
      controller.selection = TextSelection.collapsed(
        offset: offset.clamp(0, controller.text.length).toInt(),
      );
    });
  }

  void _focusTextTargetAfterFrame(String targetId, {required int offset}) {
    final cellEntry = _tableCellEntry(targetId);
    if (cellEntry == null) {
      _focusBlockAfterFrame(targetId, offset: offset);
      return;
    }
    _activeBlockId = cellEntry.table.id;
    _activeCellId = targetId;
    final pending = _PendingTextFocus(targetId: targetId, offset: offset);
    _pendingTextFocus = pending;
    final generation = _documentGeneration;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          !identical(_pendingTextFocus, pending) ||
          generation != _documentGeneration) {
        return;
      }
      _pendingTextFocus = null;
      final controller = _tableCellControllers[targetId];
      final focusNode = _tableCellFocusNodes[targetId];
      if (controller == null || focusNode == null) {
        return;
      }
      BusyMarkEditorFocusRestoration.reveal(focusNode);
      focusNode.requestFocus();
      controller.selection = TextSelection.collapsed(
        offset: offset.clamp(0, controller.text.length).toInt(),
      );
    });
  }

  void _requestEditorFocusAfterHistoryPaste() {
    final pending = _pendingTextFocus;
    if (pending != null) {
      _focusTextTargetAfterFrame(pending.targetId, offset: pending.offset);
      return;
    }
    final target = _activeTextTarget();
    final targetId = target?.targetId ?? _activeBlockId;
    if (targetId == null) return;
    _focusTextTargetAfterFrame(
      targetId,
      offset:
          target?.controller.selection.extentOffset ??
          target?.controller.text.length ??
          0,
    );
  }

  List<BusyBlock> _focusableBlocks() {
    return [
      for (final block in _editableBlocks(_documentController.document.blocks))
        if (_isFocusableTextBlock(block)) block,
    ];
  }

  bool _isFocusableTextBlock(BusyBlock block) {
    return !block.preserveRaw &&
        (!busyMarkIsWritersideContainer(block) ||
            WritersideEditingAdapter.titleElements.contains(
              block.attributes['element'],
            )) &&
        !{
          'include',
          'video',
          'show-structure',
        }.contains(block.attributes['element']) &&
        block.kind != BusyBlockKind.image &&
        block.kind != BusyBlockKind.video &&
        block.kind != BusyBlockKind.thematicBreak &&
        block.kind != BusyBlockKind.table;
  }

  bool get _hasSemanticCommandTarget {
    final target = _activeTextTarget();
    return _hasInlineCommandTarget &&
        _documentController.document.isWriterside &&
        !DocumentReadOnlyScope.of(context) &&
        target != null &&
        !target.block.isSourceProtected &&
        !target.block.preserveRaw &&
        !{
          BusyBlockKind.codeBlock,
          BusyBlockKind.math,
        }.contains(target.block.kind);
  }

  bool get _hasInlineCommandTarget {
    if (_activeCellId != null) {
      return _documentController.blockById(_activeCellId!) != null;
    }
    final blockId = _activeBlockId;
    final block = blockId == null
        ? null
        : _documentController.blockById(blockId);
    return block != null &&
        _isFocusableTextBlock(block) &&
        (!_documentController.document.isXmlTopic ||
            block.kind == BusyBlockKind.paragraph);
  }

  ({
    BusyBlock block,
    TextEditingController controller,
    FocusNode focusNode,
    String targetId,
  })?
  _activeTextTarget() {
    final cellId = _activeCellId;
    if (cellId != null) {
      final cell = _documentController.blockById(cellId);
      final controller = _tableCellControllers[cellId];
      final focusNode = _tableCellFocusNodes[cellId];
      if (cell != null && controller != null && focusNode != null) {
        return (
          block: cell,
          controller: controller,
          focusNode: focusNode,
          targetId: cellId,
        );
      }
    }
    final blockId = _activeBlockId;
    if (blockId == null) {
      return null;
    }
    final block = _documentController.blockById(blockId);
    final controller = _textControllers[blockId];
    final focusNode = _focusNodes[blockId];
    if (block == null ||
        controller == null ||
        focusNode == null ||
        !_isFocusableTextBlock(block)) {
      return null;
    }
    return (
      block: block,
      controller: controller,
      focusNode: focusNode,
      targetId: blockId,
    );
  }

  bool _canApplyBlockCommand(BusyWysiwygBlockCommand command) {
    final selected = _selectedBlocks();
    final active = _activeBlockId == null
        ? null
        : _documentController.blockById(_activeBlockId!);
    final targets = selected.isNotEmpty
        ? selected
        : [if (active != null) active];
    return targets.isNotEmpty &&
        targets.every(
          (block) => _documentController.canApplyBlockCommand(block, command),
        );
  }

  bool _canApplyAdmonitionCommand() {
    final selected = _selectedBlocks();
    final active = _activeBlockId == null
        ? null
        : _documentController.blockById(_activeBlockId!);
    final targets = selected.isNotEmpty
        ? selected
        : [if (active != null) active];
    return targets.isNotEmpty &&
        targets.every(busyMarkWysiwygCanApplyAdmonitionStyle);
  }

  void _applyToolbarBlockCommand(BusyWysiwygBlockCommand command) {
    final selectedBlocks = _selectedBlocks();
    final activeBlock = _activeBlockId == null
        ? null
        : _documentController.blockById(_activeBlockId!);
    final commandTargets = selectedBlocks.isNotEmpty
        ? selectedBlocks
        : [if (activeBlock != null) activeBlock];
    final opensCodeLanguageDialog =
        command == BusyWysiwygBlockCommand.codeBlock &&
        commandTargets.isNotEmpty &&
        commandTargets.every((block) => block.kind == BusyBlockKind.codeBlock);
    if (opensCodeLanguageDialog) {
      _applyAsyncToolbarCommand(_applyCodeLanguageCommand);
      return;
    }
    _applyToolbarCommand(() => _applyBlockCommand(command));
  }

  void _applyToolbarCommand(VoidCallback command) {
    command();
    _restoreEditingFocusAfterFrame();
  }

  void _applyAsyncToolbarCommand(Future<void> Function() command) {
    unawaited(
      command().whenComplete(() {
        // The surface may have finished releasing after a different control
        // acquired focus. Completion is not a new request to return to editing.
        _restoreEditingFocusAfterFrame(passive: true);
      }),
    );
  }

  void _restoreEditingFocusAfterFrame({
    bool passive = false,
    BuildContext? menuContext,
  }) {
    // Passive completions must not capture a newer owner as authorization.
    // Purposeful editing/navigation callers retain their existing behavior.
    if (!mounted ||
        (passive && !_mayRestoreEditingFocus(menuContext: menuContext))) {
      return;
    }
    final documentId = _documentId;
    final generation = _documentGeneration;
    final request = Object();
    _focusRestoreRequest = request;
    final gesture = _selectionGestureGeneration;
    final selection = _documentSelection;
    final target = _activeTextTarget();
    final value = target?.controller.value;
    final owner = FocusManager.instance.primaryFocus;
    final navigation = widget.scrollRequest;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // A newer post-frame focus request may not be primaryFocus yet.
      FocusManager.instance.applyFocusChangesIfNeeded();
      final currentOwner = FocusManager.instance.primaryFocus;
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      if (!mounted ||
          (lifecycle != null && lifecycle != AppLifecycleState.resumed) ||
          _documentId != documentId ||
          generation != _documentGeneration ||
          !identical(request, _focusRestoreRequest) ||
          gesture != _selectionGestureGeneration ||
          !identical(selection, _documentSelection) ||
          navigation != widget.scrollRequest ||
          target?.controller.value != value ||
          (passive && !_mayRestoreEditingFocus(menuContext: menuContext)) ||
          (currentOwner != owner &&
              currentOwner != target?.focusNode &&
              currentOwner != FocusManager.instance.rootScope)) {
        return;
      }
      _focusRestoreRequest = null;
      if (_documentSelection != null) {
        _selectionFocusNode.requestFocus();
        return;
      }
      final activeCellId = _activeCellId;
      final cellFocusNode = activeCellId == null
          ? null
          : _tableCellFocusNodes[activeCellId];
      if (cellFocusNode != null) {
        cellFocusNode.requestFocus();
        return;
      }
      final activeBlockId = _activeBlockId;
      final blockFocusNode = activeBlockId == null
          ? null
          : _focusNodes[activeBlockId];
      if (blockFocusNode?.context != null) {
        blockFocusNode!.requestFocus();
        return;
      }
      _focusActiveOrFirstBlock();
    });
  }

  void _applyBlockCommand(BusyWysiwygBlockCommand command) {
    final selectedBlocks = _selectedBlocks();
    final activeBlock = _activeBlockId == null
        ? null
        : _documentController.blockById(_activeBlockId!);
    final commandTargets = selectedBlocks.isNotEmpty
        ? selectedBlocks
        : [if (activeBlock != null) activeBlock];
    if (commandTargets.isEmpty ||
        !commandTargets.every(
          (block) => _documentController.canApplyBlockCommand(block, command),
        )) {
      return;
    }
    if (command == BusyWysiwygBlockCommand.codeBlock &&
        commandTargets.isNotEmpty &&
        commandTargets.every(
          (block) => block.kind == BusyBlockKind.codeBlock,
        )) {
      unawaited(_applyCodeLanguageCommand());
      return;
    }
    if (selectedBlocks.isNotEmpty) {
      _reportLiveHistorySession();
      _documentController.applyBlockCommandToBlocks(
        selectedBlocks.map((block) => block.id),
        command,
      );
      _clearBlockSelection();
      _emitMarkdown();
      return;
    }
    final blockId = _activeBlockId;
    if (blockId == null) {
      return;
    }
    if (command == BusyWysiwygBlockCommand.thematicBreak) {
      _reportLiveHistorySession();
      final nextBlockId = _documentController.insertThematicBreakAfter(blockId);
      _emitMarkdown();
      if (nextBlockId != null) {
        _focusBlockAfterFrame(nextBlockId, offset: 0);
      }
      return;
    }
    _reportLiveHistorySession();
    _documentController.applyBlockCommand(blockId, command);
    _emitMarkdown();
  }

  void _applyAdmonitionCommand(BusyAdmonitionStyle style) {
    if (_documentController.document.mode != MarkdownMode.writersideMarkdown) {
      return;
    }
    final selectedBlocks = _selectedBlocks();
    final activeBlock = _activeBlockId == null
        ? null
        : _documentController.blockById(_activeBlockId!);
    final selection = activeBlock == null
        ? null
        : _textControllers[activeBlock.id]?.selection;
    void focusContent() {
      if (!_documentController.document.isXmlTopic) return;
      final transformed = _activeBlockId == null
          ? null
          : _documentController.blockById(_activeBlockId!);
      if (transformed?.kind != BusyBlockKind.writersideAdmonition) return;
      // XML transforms replace the paragraph's field with a container. Its
      // original text now belongs to the child paragraph, so restore focus
      // there through the established structural-edit helper.
      final content = _firstEditableBlockIn(
        _editorRenderEntries(transformed!.children),
      );
      if (content != null) {
        _focusTextTargetAfterFrame(
          content.id,
          offset: selection?.isValid == true ? selection!.extentOffset : 0,
        );
      }
    }

    final targets = selectedBlocks.isNotEmpty
        ? selectedBlocks
        : [if (activeBlock != null) activeBlock];
    if (targets.isEmpty ||
        !targets.every(busyMarkWysiwygCanApplyAdmonitionStyle)) {
      return;
    }
    if (selectedBlocks.isNotEmpty) {
      _reportLiveHistorySession();
      _documentController.applyAdmonitionStyleToBlocks(
        selectedBlocks
            .map((block) => _documentController.admonitionTargetId(block.id))
            .toSet(),
        style,
      );
      _clearBlockSelection();
      focusContent();
      _emitMarkdown();
      if (_documentController.document.isXmlTopic) _reportSessionNow();
      return;
    }
    final blockId = _activeBlockId;
    if (blockId == null) {
      return;
    }
    _reportLiveHistorySession();
    _documentController.applyAdmonitionStyle(
      _documentController.admonitionTargetId(blockId),
      style,
    );
    focusContent();
    _emitMarkdown();
    if (_documentController.document.isXmlTopic) _reportSessionNow();
  }

  void _applyInlineCommand(BusyWysiwygInlineCommand command) {
    final selectedRanges = _selectedTextRanges();
    if (selectedRanges.isNotEmpty) {
      _reportLiveHistorySession();
      for (final range in selectedRanges) {
        _documentController.applyInlineCommand(
          range.block.id,
          command,
          range.start,
          range.end,
        );
      }
      _clearBlockSelection();
      _emitMarkdown();
      return;
    }
    final target = _activeTextTarget();
    if (target == null) {
      return;
    }
    final blockId = target.targetId;
    final controller = target.controller;
    final selection = controller.selection;
    if (selection.isCollapsed) {
      if (busyMarkIsSemanticInline(inlineKindForCommand(command))) {
        unawaited(_insertSemanticText(command));
      } else {
        _togglePendingInlineKind(blockId, inlineKindForCommand(command));
      }
      return;
    }
    _reportLiveHistorySession();
    _documentController.applyInlineCommand(
      blockId,
      command,
      selection.start,
      selection.end,
    );
    _emitMarkdown();
  }

  Future<void> _insertSemanticText(BusyWysiwygInlineCommand command) async {
    final target = _activeTextTarget();
    if (target == null ||
        !_documentController.document.isWriterside ||
        DocumentReadOnlyScope.of(context)) {
      return;
    }
    final guard = _captureDialogTarget();
    final revision = widget.contentRevision;
    final documentId = _documentId;
    final selection = target.controller.selection;
    final original = target.controller.text;
    if (!selection.isValid || !selection.isCollapsed) return;
    var text = '';
    final inserted = await _showEditorDialog<String>(
      context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => BusyMarkModalEditorScaffold(
          title: busyMarkSemanticInlineLabel(context, command),
          cancelLabel: context.l10n.cancel,
          saveLabel: context.l10n.insert,
          onCancel: () => Navigator.pop(context),
          onSave: text.trim().isEmpty
              ? null
              : () => Navigator.pop(context, text),
          children: [
            BusyMarkGroupedList(
              filled: true,
              children: [
                BusyMarkGroupedTextEntry(
                  key: const ValueKey('wysiwyg-semantic-text'),
                  label: context.l10n.wsSemanticText,
                  initialValue: '',
                  autofocus: true,
                  onChanged: (value) => update(() => text = value),
                  onSubmitted: (value) {
                    if (value.trim().isNotEmpty) Navigator.pop(context, value);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (inserted == null || inserted.trim().isEmpty) {
      // Canceling the surface is not a new request to return to editing.
      if (_isDialogTargetCurrent(guard)) {
        _restoreEditingFocusAfterFrame(passive: true);
      }
      return;
    }
    if (!mounted) return;
    if (!_isDialogTargetCurrent(guard) ||
        revision != widget.contentRevision ||
        documentId != _documentId ||
        DocumentReadOnlyScope.of(context) ||
        _activeTextTarget()?.targetId != target.targetId ||
        target.controller.text != original ||
        target.controller.selection != selection) {
      return;
    }
    // The existing text mutation and semantic wrapping serialize and escape the
    // element for both document formats. One snapshot covers the whole insert.
    _reportLiveHistorySession();
    _documentController.updateBlockText(
      target.targetId,
      original.replaceRange(selection.start, selection.end, inserted),
    );
    _documentController.applyInlineCommand(
      target.targetId,
      command,
      selection.start,
      selection.start + inserted.length,
    );
    target.controller.selection = TextSelection.collapsed(
      offset: selection.start + inserted.length,
    );
    _emitMarkdown();
    _restoreEditingFocusAfterFrame();
  }

  void _applyEditorShortcutAction(BusyMarkEditorShortcutAction action) {
    switch (action) {
      case BusyMarkEditorShortcutAction.refineWithAi:
        unawaited(_runAiEdit());
        break;
      case BusyMarkEditorShortcutAction.copyPlainText:
        _copyCurrentSelectionAsPlainText();
        break;
      case BusyMarkEditorShortcutAction.bold:
        _applyInlineCommand(BusyWysiwygInlineCommand.bold);
        break;
      case BusyMarkEditorShortcutAction.italic:
        _applyInlineCommand(BusyWysiwygInlineCommand.italic);
        break;
      case BusyMarkEditorShortcutAction.underline:
        _applyInlineCommand(BusyWysiwygInlineCommand.underline);
        break;
      case BusyMarkEditorShortcutAction.strikethrough:
        _applyInlineCommand(BusyWysiwygInlineCommand.strikethrough);
        break;
      case BusyMarkEditorShortcutAction.inlineCode:
        _applyInlineCommand(BusyWysiwygInlineCommand.code);
        break;
      case BusyMarkEditorShortcutAction.link:
        unawaited(_applyLinkCommand());
        break;
      case BusyMarkEditorShortcutAction.paragraph:
        _applyBlockCommand(BusyWysiwygBlockCommand.paragraph);
        break;
      case BusyMarkEditorShortcutAction.heading1:
        _applyBlockCommand(BusyWysiwygBlockCommand.heading1);
        break;
      case BusyMarkEditorShortcutAction.heading2:
        _applyBlockCommand(BusyWysiwygBlockCommand.heading2);
        break;
      case BusyMarkEditorShortcutAction.heading3:
        _applyBlockCommand(BusyWysiwygBlockCommand.heading3);
        break;
      case BusyMarkEditorShortcutAction.heading4:
        _applyBlockCommand(BusyWysiwygBlockCommand.heading4);
        break;
      case BusyMarkEditorShortcutAction.heading5:
        _applyBlockCommand(BusyWysiwygBlockCommand.heading5);
        break;
      case BusyMarkEditorShortcutAction.heading6:
        _applyBlockCommand(BusyWysiwygBlockCommand.heading6);
        break;
      case BusyMarkEditorShortcutAction.orderedList:
        _applyBlockCommand(BusyWysiwygBlockCommand.orderedList);
        break;
      case BusyMarkEditorShortcutAction.unorderedList:
        _applyBlockCommand(BusyWysiwygBlockCommand.unorderedList);
        break;
      case BusyMarkEditorShortcutAction.taskList:
        _applyBlockCommand(BusyWysiwygBlockCommand.taskList);
        break;
      case BusyMarkEditorShortcutAction.toggleTask:
        _applyToggleTaskCommand();
        break;
      case BusyMarkEditorShortcutAction.indent:
        _applyIndentCommand();
        break;
      case BusyMarkEditorShortcutAction.outdent:
        _applyOutdentCommand();
        break;
      case BusyMarkEditorShortcutAction.blockquote:
        _applyBlockCommand(BusyWysiwygBlockCommand.blockquote);
        break;
      case BusyMarkEditorShortcutAction.codeBlock:
        _applyBlockCommand(BusyWysiwygBlockCommand.codeBlock);
        break;
      case BusyMarkEditorShortcutAction.codeBlockLanguage:
        unawaited(_applyCodeLanguageCommand());
        break;
      case BusyMarkEditorShortcutAction.image:
        unawaited(_applyImageCommand());
        break;
      case BusyMarkEditorShortcutAction.inlineImage:
        unawaited(_applyInlineImageCommand());
        break;
      case BusyMarkEditorShortcutAction.table:
        unawaited(_applyTableCommand());
        break;
      case BusyMarkEditorShortcutAction.htmlBlock:
        unawaited(_applyHtmlCommand());
        break;
      case BusyMarkEditorShortcutAction.thematicBreak:
        _applyBlockCommand(BusyWysiwygBlockCommand.thematicBreak);
        break;
      case BusyMarkEditorShortcutAction.hardLineBreak:
        _applyHardBreakCommand();
        break;
    }
  }

  bool _canApplyContextCommand(String commandId) {
    if (DocumentReadOnlyScope.of(context) &&
        !{
          BusyMarkCommandIds.textSelectAll,
          BusyMarkCommandIds.textCopy,
          BusyMarkCommandIds.editorCopyPlainText,
          BusyMarkCommandIds.checkSpelling,
        }.contains(commandId)) {
      return false;
    }
    final writerside = writersideCommands[commandId];
    if (writerside != null) {
      if (DocumentReadOnlyScope.of(context) ||
          !_documentController.document.isWriterside) {
        return false;
      }
      return switch (writerside) {
        BusyWritersideToolbarInsert(:final command) =>
          _documentController.canInsertWriterside(command, _activeBlockId) &&
              (!{
                    BusyWritersideInsertCommand.include,
                    BusyWritersideInsertCommand.variable,
                  }.contains(command) ||
                  widget.writersideProjectIndex != null),
        BusyWritersideToolbarAdmonition() => _canApplyAdmonitionCommand(),
        BusyWritersideToolbarSemantic() => _hasSemanticCommandTarget,
      };
    }
    if ((commandId == BusyMarkCommandIds.textPaste ||
            commandId == BusyMarkCommandIds.textPastePlainText) &&
        _hasActiveClipboardComposition) {
      return false;
    }
    if (commandId.startsWith('editor.')) {
      final name = commandId.substring('editor.'.length);
      final action = BusyMarkEditorShortcutAction.values
          .where((a) => a.name == name)
          .firstOrNull;
      if (action == null) return false;
      return switch (action) {
        BusyMarkEditorShortcutAction.bold ||
        BusyMarkEditorShortcutAction.italic ||
        BusyMarkEditorShortcutAction.underline ||
        BusyMarkEditorShortcutAction.strikethrough ||
        BusyMarkEditorShortcutAction.inlineCode ||
        BusyMarkEditorShortcutAction.link => _hasInlineCommandTarget,
        BusyMarkEditorShortcutAction.paragraph => _canApplyBlockCommand(
          BusyWysiwygBlockCommand.paragraph,
        ),
        BusyMarkEditorShortcutAction.heading1 => _canApplyBlockCommand(
          BusyWysiwygBlockCommand.heading1,
        ),
        BusyMarkEditorShortcutAction.heading2 => _canApplyBlockCommand(
          BusyWysiwygBlockCommand.heading2,
        ),
        BusyMarkEditorShortcutAction.heading3 => _canApplyBlockCommand(
          BusyWysiwygBlockCommand.heading3,
        ),
        BusyMarkEditorShortcutAction.heading4 => _canApplyBlockCommand(
          BusyWysiwygBlockCommand.heading4,
        ),
        BusyMarkEditorShortcutAction.heading5 => _canApplyBlockCommand(
          BusyWysiwygBlockCommand.heading5,
        ),
        BusyMarkEditorShortcutAction.heading6 => _canApplyBlockCommand(
          BusyWysiwygBlockCommand.heading6,
        ),
        BusyMarkEditorShortcutAction.orderedList => _canApplyBlockCommand(
          BusyWysiwygBlockCommand.orderedList,
        ),
        BusyMarkEditorShortcutAction.unorderedList => _canApplyBlockCommand(
          BusyWysiwygBlockCommand.unorderedList,
        ),
        BusyMarkEditorShortcutAction.blockquote => _canApplyBlockCommand(
          BusyWysiwygBlockCommand.blockquote,
        ),
        _ => true,
      };
    }
    if (commandId == BusyMarkCommandIds.checkSpelling) {
      return widget.onCheckSpelling != null;
    }
    return switch (commandId) {
      BusyMarkCommandIds.textSelectAll ||
      BusyMarkCommandIds.textCut ||
      BusyMarkCommandIds.textCopy ||
      BusyMarkCommandIds.textPaste ||
      BusyMarkCommandIds.textPastePlainText ||
      'text.undo' ||
      'text.redo' => true,
      _ => false,
    };
  }

  void _applyContextCommand(String commandId) {
    final writerside = writersideCommands[commandId];
    if (writerside != null) {
      if (!_canApplyContextCommand(commandId)) return;
      switch (writerside) {
        case BusyWritersideToolbarInsert(:final command):
          unawaited(
            _applyWritersideInsert(
              command,
              _captureDialogTarget(),
              _activeBlockId,
            ),
          );
        case BusyWritersideToolbarAdmonition(:final style):
          _applyToolbarCommand(() => _applyAdmonitionCommand(style));
        case BusyWritersideToolbarSemantic(:final command):
          if (_selectedTextRanges().isEmpty &&
              _activeTextTarget()?.controller.selection.isCollapsed == true) {
            unawaited(_insertSemanticText(command));
          } else {
            _applyToolbarCommand(() => _applyInlineCommand(command));
          }
      }
      return;
    }
    if (commandId == BusyMarkCommandIds.checkSpelling) {
      widget.onCheckSpelling?.call();
      return;
    }
    if (commandId.startsWith('editor.')) {
      final name = commandId.substring('editor.'.length);
      final action = BusyMarkEditorShortcutAction.values
          .where((candidate) => candidate.name == name)
          .firstOrNull;
      if (action != null) {
        _applyEditorShortcutAction(action);
      }
      return;
    }
    switch (commandId) {
      case BusyMarkCommandIds.textSelectAll:
        _selectAllForActiveBlock();
      case BusyMarkCommandIds.textCut:
        _cutCurrentSelection();
      case BusyMarkCommandIds.textCopy:
        _copyCurrentSelection();
      case BusyMarkCommandIds.textPaste:
        unawaited(_pasteFromSystemClipboard(BusyMarkPasteMode.normal));
      case BusyMarkCommandIds.textPastePlainText:
        unawaited(_pasteFromSystemClipboard(BusyMarkPasteMode.plainText));
      case 'text.undo':
        _traverseDocumentHistory(redo: false);
      case 'text.redo':
        _traverseDocumentHistory(redo: true);
    }
  }

  Set<BusyInlineKind> _activeInlineKindsAt(String blockId, int offset) {
    final block = _documentController.blockById(blockId);
    final active = <BusyInlineKind>{...?_pendingInlineKindsByBlockId[blockId]};
    if (block == null) {
      return active;
    }
    final safeOffset = offset.clamp(0, block.plainText.length).toInt();
    for (final range in busyInlineStyleRanges(block.inlines)) {
      if (_isTypingInlineKind(range.kind) &&
          range.start <= safeOffset &&
          range.end >= safeOffset) {
        active.add(range.kind);
      }
    }
    return active;
  }

  void _setPendingInlineKinds(
    String blockId,
    Iterable<BusyInlineKind> inlineKinds,
  ) {
    final next = {
      for (final kind in inlineKinds)
        if (_isTypingInlineKind(kind)) kind,
    };
    if (next.isEmpty) {
      _pendingInlineKindsByBlockId.remove(blockId);
    } else {
      _pendingInlineKindsByBlockId[blockId] = next;
    }
  }

  void _togglePendingInlineKind(String blockId, BusyInlineKind inlineKind) {
    if (!_isTypingInlineKind(inlineKind)) {
      return;
    }
    final active = _activeInlineKindsAt(
      blockId,
      (_tableCellControllers[blockId] ?? _textControllers[blockId])
              ?.selection
              .extentOffset ??
          0,
    );
    if (active.contains(inlineKind)) {
      active.remove(inlineKind);
    } else {
      active.add(inlineKind);
    }
    _setPendingInlineKinds(blockId, active);
  }

  bool _isTypingInlineKind(BusyInlineKind kind) {
    return switch (kind) {
      BusyInlineKind.strong ||
      BusyInlineKind.emphasis ||
      BusyInlineKind.underline ||
      BusyInlineKind.strikethrough ||
      BusyInlineKind.code => true,
      _ => false,
    };
  }

  Future<void> _applyLinkCommand() async {
    final selectedRanges = _selectedTextRanges();
    if (selectedRanges.isNotEmpty) {
      final existingLink = selectedRanges.length == 1
          ? _linkCoveringRange(selectedRanges.single)
          : null;
      final rangesToApply = existingLink == null
          ? selectedRanges
          : [
              _SelectedTextRange(
                block: selectedRanges.single.block,
                start: existingLink.start,
                end: existingLink.end,
              ),
            ];
      final target = _captureDialogTarget();
      final destination = await _showLinkDialog(
        context,
        initialDestination: existingLink?.destination ?? '',
      );
      if (!_isDialogTargetCurrent(target) ||
          destination == null ||
          destination.href.trim().isEmpty) {
        return;
      }
      _reportLiveHistorySession();
      for (final range in rangesToApply) {
        _documentController.applyInlineCommand(
          range.block.id,
          BusyWysiwygInlineCommand.link,
          range.start,
          range.end,
          destination: destination.href.trim(),
          linkAttributes: destination.origin == null
              ? const {}
              : {'origin': destination.origin!},
        );
      }
      _clearBlockSelection();
      _emitMarkdown();
      return;
    }
    final target = _activeTextTarget();
    if (target == null || !target.controller.selection.isValid) {
      return;
    }
    final blockId = target.targetId;
    final controller = target.controller;
    final selection = controller.selection;
    final block = target.block;
    final start = math
        .min(selection.start, selection.end)
        .clamp(0, controller.text.length)
        .toInt();
    final end = math
        .max(selection.start, selection.end)
        .clamp(start, controller.text.length)
        .toInt();
    final selectedRange = _SelectedTextRange(
      block: block,
      start: start,
      end: end,
    );
    final existingLink = _linkCoveringRange(selectedRange);
    if (selection.isCollapsed && existingLink == null) {
      return;
    }
    final rangeToApply = existingLink == null
        ? selectedRange
        : _SelectedTextRange(
            block: block,
            start: existingLink.start,
            end: existingLink.end,
          );
    final dialogTarget = _captureDialogTarget();
    final destination = await _showLinkDialog(
      context,
      initialDestination: existingLink?.destination ?? '',
    );
    if (!_isDialogTargetCurrent(dialogTarget) ||
        destination == null ||
        destination.href.trim().isEmpty) {
      return;
    }
    _reportLiveHistorySession();
    _documentController.applyInlineCommand(
      blockId,
      BusyWysiwygInlineCommand.link,
      rangeToApply.start,
      rangeToApply.end,
      destination: destination.href.trim(),
      linkAttributes: destination.origin == null
          ? const {}
          : {'origin': destination.origin!},
    );
    _emitMarkdown();
  }

  BusyInlineStyleRange? _linkCoveringRange(_SelectedTextRange selection) {
    final textLength = selection.block.plainText.length;
    final start = selection.start.clamp(0, textLength).toInt();
    final end = selection.end.clamp(start, textLength).toInt();
    for (final link in _linkRanges(selection.block.inlines)) {
      if (link.start <= start && link.end >= end) {
        return link;
      }
    }
    return null;
  }

  List<BusyInlineStyleRange> _linkRanges(List<BusyInline> inlines) {
    final ranges = <BusyInlineStyleRange>[];
    var offset = 0;

    void visit(BusyInline inline) {
      final start = offset;
      if (inline.children.isEmpty) {
        offset += inline.plainText.length;
      } else {
        for (final child in inline.children) {
          visit(child);
        }
      }
      if (inline.kind == BusyInlineKind.link && offset > start) {
        ranges.add(
          BusyInlineStyleRange(
            start: start,
            end: offset,
            kind: BusyInlineKind.link,
            destination: inline.destination,
          ),
        );
      }
    }

    for (final inline in inlines) {
      visit(inline);
    }
    return ranges;
  }

  void _applyInlineMathCommand() {
    if (_documentController.document.isXmlTopic) return;
    final target = _activeTextTarget();
    if (target == null) {
      return;
    }
    final blockId = target.targetId;
    final controller = target.controller;
    final selection = controller.selection.isValid
        ? controller.selection
        : TextSelection.collapsed(offset: controller.text.length);
    final start = math.min(selection.start, selection.end);
    final end = math.max(selection.start, selection.end);
    final selected = controller.text.substring(start, end);
    final expression = selected.isEmpty ? 'x' : selected;
    final currentBlock = _documentController.blockById(blockId);
    if (currentBlock != null &&
        !busyMarkWysiwygBlockContainsMath(currentBlock)) {
      _reportLiveHistorySession();
      final insertion = _documentController.insertInlineMath(
        blockId,
        start,
        end,
        fallbackExpression: expression,
      );
      if (insertion == null) {
        return;
      }
      _emitMarkdown();
      _focusTextTargetAfterFrame(blockId, offset: insertion.selectionEnd);
      return;
    }
    final insertion = _documentController.buildInlineMathSourceInsertion(
      blockId,
      controller.text,
      start,
      end,
      fallbackExpression: expression,
    );
    if (insertion == null) {
      return;
    }
    _reportLiveHistorySession();
    controller.value = TextEditingValue(
      text: insertion.source,
      selection: TextSelection(
        baseOffset: insertion.selectionStart,
        extentOffset: insertion.selectionEnd,
      ),
    );
    _documentController.updateMathSource(blockId, insertion.source);
    _emitMarkdown();
    _focusTextTargetAfterFrame(blockId, offset: insertion.selectionEnd);
  }

  void _applyDisplayMathCommand() {
    if (_documentController.document.isXmlTopic) return;
    final blockId = _activeBlockId;
    if (blockId == null) {
      return;
    }
    _reportLiveHistorySession();
    final mathId = _documentController.insertDisplayMathAfter(blockId);
    if (mathId == null) {
      return;
    }
    _emitMarkdown();
    _focusBlockAfterFrame(mathId, offset: 4);
  }

  Future<void> _applyImageCommand() async {
    final blockId = _activeBlockId;
    if (blockId == null) {
      return;
    }
    final block = _documentController.blockById(blockId);
    if (block == null ||
        !busyMarkWysiwygCanApplyBlockCommand(
          block,
          BusyWysiwygBlockCommand.image,
        )) {
      return;
    }
    final target = _captureDialogTarget();
    final assets = _ImageAssetTransaction(
      service: widget.assetIngestionService,
      request: _assetIngestionRequest,
    );
    final result = await _showImageDialog(
      context,
      title: context.l10n.image,
      submitLabel: context.l10n.insert,
      assets: assets,
    );
    if (!_isDialogTargetCurrent(target) ||
        result == null ||
        result.source.trim().isEmpty) {
      await assets.rollbackAll();
      return;
    }
    _reportLiveHistorySession();
    _documentController.applyImageBlock(
      blockId,
      source: result.source,
      alt: result.alt,
    );
    _emitMarkdown();
    await _finalizeAcceptedImageAssets(assets, result.asset);
  }

  Future<ClipboardPasteResult> _pasteFromSystemClipboard(
    BusyMarkPasteMode mode,
  ) async {
    if (_clipboardReadOnly) return ClipboardPasteResult.unavailable;
    if (_hasActiveClipboardComposition) {
      return ClipboardPasteResult.staleTarget;
    }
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
    if (_clipboardReadOnly) {
      return BusyMarkEditorTextPasteAvailability.unavailable;
    }
    final target = _captureClipboardTarget();
    final first = await _clipboard.read();
    if (!_isClipboardTargetCurrent(target)) {
      return BusyMarkEditorTextPasteAvailability.unavailable;
    }
    final snapshot = BusyMarkClipboardSnapshot.fromSystem(first);
    const resolver = BusyMarkClipboardPasteResolver();
    final plainText = resolver
        .resolve(
          snapshot: snapshot,
          mode: BusyMarkPasteMode.plainText,
          destination: BusyMarkPasteDestination.editor,
          markdownMode: _documentController.document.mode,
        )
        .candidates
        .isNotEmpty;
    final normalPlan = resolver.resolve(
      snapshot: snapshot,
      mode: BusyMarkPasteMode.normal,
      destination: BusyMarkPasteDestination.editor,
      markdownMode: _documentController.document.mode,
    );
    var normal = normalPlan.candidates.any(
      (candidate) =>
          candidate is! BusyMarkNativeImagePasteCandidate &&
          _canPrepareSystemPasteCandidate(snapshot, candidate, target),
    );
    if (!normal &&
        normalPlan.candidates.any(
          (candidate) => candidate is BusyMarkNativeImagePasteCandidate,
        )) {
      final input = widget.assetInputService ?? busyMarkAssetInputService;
      final files = await input.readClipboardImageFiles();
      Uint8List? png;
      if (files.isEmpty) png = await input.readClipboardImagePng();
      final audio = files.isEmpty && png == null && _supportsAudio
          ? await input.readClipboardAudio()
          : null;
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

  bool _canPrepareSystemPasteCandidate(
    BusyMarkClipboardSnapshot snapshot,
    BusyMarkPasteCandidate candidate,
    _ClipboardTarget target,
  ) {
    if (candidate is BusyMarkImagePasteCandidate) {
      return widget.assetIngestionService.canIngestMediaBytes(
        bytes: candidate.bytes,
        suggestedFileName: candidate.displayName ?? 'clipboard-image.png',
      );
    }
    if (candidate is! BusyMarkStructuredPasteCandidate) {
      return true;
    }
    if (candidate.fragment.externalHtml) {
      return hasUsableClipboardHtmlContent(
        _prepareExternalPaste(candidate.fragment, target),
      );
    }
    if (candidate.fragment.mediaPaths.isEmpty) return true;
    final audio = candidate.fragment.audioReferences;
    if (audio.isNotEmpty && !_supportsAudio) return false;
    final canReuseAudio =
        snapshot.sessionOwned && p.isAbsolute(candidate.fragment.sourcePath);
    return snapshot.mediaComplete &&
        candidate.fragment.mediaPaths.entries.every((entry) {
          final bytes = snapshot.mediaBytes[entry.key];
          final service = widget.assetIngestionService;
          if (audio.contains(entry.key)) {
            return (canReuseAudio && p.isAbsolute(entry.value)) ||
                (bytes != null && service.canIngestAudioBytes(bytes));
          }
          return bytes != null &&
              service.canIngestMediaBytes(
                bytes: bytes,
                suggestedFileName: p.basename(entry.value),
              );
        });
  }

  Future<({ClipboardPasteResult result, BusyMarkClipboardCapture? capture})>
  _pasteClipboardSnapshot(
    BusyMarkClipboardSnapshot snapshot, {
    required BusyMarkPasteMode mode,
    required _ClipboardTarget target,
    RichClipboardData? systemIdentity,
  }) async {
    final plan = const BusyMarkClipboardPasteResolver().resolve(
      snapshot: snapshot,
      mode: mode,
      destination: BusyMarkPasteDestination.editor,
      markdownMode: _documentController.document.mode,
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
        final audioReferences = decoded.audioReferences;
        final hasAudioMedia = decoded.mediaPaths.keys.any(
          audioReferences.contains,
        );
        if (audioReferences.isNotEmpty && !_supportsAudio) continue;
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
        final service = widget.assetIngestionService;
        var fragment = decoded.rebase(_documentController.document.filePath);
        var assets = const <IngestedAsset>[];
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
        if (!_isClipboardTargetCurrent(target)) {
          await service.rollbackAll(assets);
          return (result: ClipboardPasteResult.staleTarget, capture: null);
        }
        fragment = _prepareExternalPaste(fragment, target);
        final inserted = _pasteStyledClipboardIntoActiveBlock(
          fragment.blocks,
          snapshot.text ??
              fragment.documentBlocks.map(_copyTextForBlock).join('\n\n'),
          fragment: fragment,
        );
        if (inserted) {
          await _finalizeInsertedClipboardAssets(assets, service: service);
          return (result: ClipboardPasteResult.inserted, capture: null);
        }
        await service.rollbackAll(assets);
        continue;
      }
      if (candidate is BusyMarkImagePasteCandidate) {
        final result = await _ingestExternalImageBytes(
          candidate.bytes,
          suggestedFileName: candidate.displayName ?? 'clipboard-image.png',
          origin: AssetIngestionOrigin.screenshotPaste,
          clipboardTarget: target,
        );
        if (result == ClipboardPasteResult.inserted) {
          return (result: ClipboardPasteResult.inserted, capture: null);
        }
        if (result == ClipboardPasteResult.cancelled ||
            result == ClipboardPasteResult.staleTarget) {
          return (result: result, capture: null);
        }
        continue;
      }
      if (candidate is BusyMarkNativeImagePasteCandidate) {
        final native = await _pasteNativeClipboardImage(
          target,
          systemIdentity!,
        );
        return (result: native.result, capture: native.capture);
      }
      final text = switch (candidate) {
        BusyMarkPlainTextPasteCandidate() => candidate.text,
        BusyMarkSourceTextPasteCandidate() => candidate.text,
        _ => null,
      };
      if (text == null) continue;
      if (mode == BusyMarkPasteMode.normal &&
          candidate is BusyMarkPlainTextPasteCandidate) {
        if (_supportsAudio &&
            systemIdentity != null &&
            !snapshot.sessionOwned &&
            hasClipboardAudioFileHint(text)) {
          final native = await _pasteNativeAudioFile(target, systemIdentity);
          if (native != null) return (result: native, capture: null);
        }
        final filePath = busyMarkLocalImagePathFromClipboardText(text);
        if (filePath != null) {
          final image = await _ingestExternalImageFile(
            filePath,
            AssetIngestionOrigin.clipboardImageFile,
            reportInvalidImage: false,
            clipboardTarget: target,
          );
          if (image.result == ClipboardPasteResult.inserted) {
            return (
              result: ClipboardPasteResult.inserted,
              capture: image.bytes == null
                  ? null
                  : busyMarkClipboardCaptureFromSnapshot(
                      snapshot,
                      imageBytes: image.bytes,
                      imageMimeType: _clipboardImageMimeType(filePath),
                      imageDisplayName: p.basename(filePath),
                    ),
            );
          }
          if (image.result == ClipboardPasteResult.cancelled ||
              image.result == ClipboardPasteResult.staleTarget) {
            return (result: image.result, capture: null);
          }
        }
      }
      if (await _pastePlainTextIntoActiveBlock(target, text)) {
        return (result: ClipboardPasteResult.inserted, capture: null);
      }
    }
    return (
      result: _isClipboardTargetCurrent(target)
          ? ClipboardPasteResult.unsupported
          : ClipboardPasteResult.staleTarget,
      capture: null,
    );
  }

  Future<({ClipboardPasteResult result, BusyMarkClipboardCapture? capture})>
  _pasteNativeClipboardImage(
    _ClipboardTarget target,
    RichClipboardData first,
  ) async {
    final assetInput = widget.assetInputService ?? busyMarkAssetInputService;
    final files = await assetInput.readClipboardImageFiles();
    Uint8List? png;
    if (files.isEmpty) png = await assetInput.readClipboardImagePng();
    final audio = files.isEmpty && png == null && _supportsAudio
        ? await assetInput.readClipboardAudio()
        : null;
    final second = await _clipboard.read();
    if (!_isClipboardTargetCurrent(target) ||
        !first.sameExternalIdentity(second)) {
      return (result: ClipboardPasteResult.staleTarget, capture: null);
    }
    if (files.isNotEmpty) {
      final image = await _ingestExternalImageFile(
        files.first,
        AssetIngestionOrigin.clipboardImageFile,
        clipboardTarget: target,
      );
      return (
        result: image.result,
        capture:
            image.result == ClipboardPasteResult.inserted && image.bytes != null
            ? busyMarkClipboardCaptureFromSnapshot(
                BusyMarkClipboardSnapshot.fromSystem(first),
                imageBytes: image.bytes,
                imageMimeType: _clipboardImageMimeType(files.first),
                imageDisplayName: p.basename(files.first),
              )
            : null,
      );
    }
    if (audio != null && AudioAssetFormat.identify(audio) != null) {
      return (result: await _pasteAudioBytes(audio, target), capture: null);
    }
    if (png == null || png.isEmpty) {
      return (result: ClipboardPasteResult.unsupported, capture: null);
    }
    final name = 'screenshot-${DateTime.now().millisecondsSinceEpoch}.png';
    final result = await _ingestExternalImageBytes(
      png,
      suggestedFileName: name,
      origin: AssetIngestionOrigin.screenshotPaste,
      clipboardTarget: target,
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

  Future<ClipboardPasteResult?> _pasteNativeAudioFile(
    _ClipboardTarget target,
    RichClipboardData first,
  ) async {
    final input = widget.assetInputService ?? busyMarkAssetInputService;
    final files = await input.readClipboardImageFiles();
    if (files.isEmpty) return null;
    final second = await _clipboard.read();
    if (!_isClipboardTargetCurrent(target) ||
        !first.sameExternalIdentity(second)) {
      return ClipboardPasteResult.staleTarget;
    }
    final path = files.first;
    try {
      if (await AudioAssetFormat.inspectReference(File(path)) == null) {
        return null;
      }
    } on FileSystemException {
      return null;
    }
    return (await _ingestExternalImageFile(
      path,
      AssetIngestionOrigin.clipboardImageFile,
      clipboardTarget: target,
    )).result;
  }

  Future<ClipboardPasteResult> _pasteAudioBytes(
    Uint8List bytes,
    _ClipboardTarget target,
  ) async {
    try {
      if (DocumentMediaScope.of(context) != null) {
        final service = widget.assetIngestionService;
        final asset = await service.ingestAudioBytes(
          bytes: bytes,
          suggestedFileName: 'recording',
          request: _assetIngestionRequest,
          origin: AssetIngestionOrigin.clipboardImageFile,
        );
        if (_isClipboardTargetCurrent(target) &&
            _insertAudioClipboardMarkup(
              audioReferenceMarkup(asset.markdownPath),
            )) {
          await _finalizeInsertedClipboardAssets([asset], service: service);
          if (mounted) {
            BusyMarkToastOverlay.maybeShow(
              context,
              message: context.l10n.audioNoteAttachment,
            );
          }
          return ClipboardPasteResult.inserted;
        }
        await service.rollback(asset);
        return ClipboardPasteResult.staleTarget;
      }
      if (_audioPasteNeedsDocumentPath) {
        final saved = await _saveAudioPasteTarget(target);
        if (saved == null) return ClipboardPasteResult.cancelled;
        target = saved;
      }
      if (!mounted) return ClipboardPasteResult.staleTarget;
      final saved = await saveClipboardAudioBytes(
        context,
        bytes: bytes,
        fileName: 'recording',
        isCurrent: () => _isClipboardTargetCurrent(target),
      );
      if (saved == null) return ClipboardPasteResult.cancelled;
      return (await _ingestExternalImageFile(
        saved,
        AssetIngestionOrigin.clipboardImageFile,
        clipboardTarget: target,
      )).result;
    } on IOException {
      _reportAudioCannotResolve();
      return ClipboardPasteResult.unsupported;
    } on AssetIngestionException catch (error) {
      if (mounted) BusyMarkToastOverlay.show(context, message: error.message);
      return ClipboardPasteResult.unsupported;
    }
  }

  bool _pasteStyledClipboardIntoActiveBlock(
    List<BusyWysiwygStyledBlock> blocks,
    String text, {
    WysiwygClipboardFragment? fragment,
  }) {
    if (_hasActiveClipboardComposition) return false;
    if (_hasBlockSelection) {
      return _replaceDocumentSelectionWithStyledBlocks(blocks);
    }
    if (_activeCellId != null) {
      return _replaceActiveTableCellSelection(
        text,
        styledBlocks: blocks,
        origin: _WysiwygTextEditOrigin.paste,
      );
    }
    final target = _activeTextTarget();
    if (target == null || _hasActiveComposition(target.controller)) {
      return false;
    }
    final blockId = target.targetId;
    final controller = target.controller;
    final currentText = controller.text;
    final selection = controller.selection.isValid
        ? controller.selection
        : TextSelection.collapsed(offset: currentText.length);
    final start = math
        .min(selection.start, selection.end)
        .clamp(0, currentText.length)
        .toInt();
    final end = math
        .max(selection.start, selection.end)
        .clamp(start, currentText.length)
        .toInt();
    if (busyMarkWysiwygBlockContainsMath(target.block)) {
      final sourceFragment =
          fragment ??
          WysiwygClipboardFragment(
            blocks: blocks,
            mode: _documentController.document.mode,
            sourcePath: _documentController.document.filePath,
          );
      final preparation = const SourcePasteEngine().prepareStructured(
        target: SourcePasteDocumentSnapshot(
          expectedSource: currentText,
          selection: TextSelection(baseOffset: start, extentOffset: end),
          format: SourceDocumentFormat.markdown,
          markdownMode: _documentController.document.mode,
          filePath: _documentController.document.filePath,
        ),
        fragment: sourceFragment,
      );
      if (preparation is! SourcePasteReady) return false;
      final edit = preparation.edit;
      final updatedSource = currentText.replaceRange(
        edit.start,
        edit.end,
        edit.replacement,
      );
      _reportLiveHistorySession();
      final destination = _documentController.updateMathSource(
        blockId,
        updatedSource,
        sourceCaretOffset: edit.caretOffset,
        replacementScope: BusyWysiwygReplacementScope.fieldContent,
      );
      if (destination == null) return false;
      _continuousTextEdit = null;
      _clearBlockSelection(collapseFields: false);
      if (!_emitMarkdown()) return false;
      _focusBlockAfterFrame(destination.blockId, offset: destination.offset);
      return true;
    }
    _reportLiveHistorySession();
    final result = _documentController.insertStyledBlocksAtSelection(
      blockId: blockId,
      selectionStart: start,
      selectionEnd: end,
      blocks: blocks,
      replacementScope: BusyWysiwygReplacementScope.fieldContent,
    );
    if (result == null) {
      return false;
    }
    _continuousTextEdit = null;
    _clearBlockSelection(collapseFields: false);
    if (!_emitMarkdown()) return false;
    _focusBlockAfterFrame(result.blockId, offset: result.offset);
    return true;
  }

  WysiwygClipboardFragment _prepareExternalPaste(
    WysiwygClipboardFragment fragment,
    _ClipboardTarget target,
  ) {
    if (!fragment.externalHtml) return fragment;
    final blocks = _documentController.document.blocks;

    List<BusyBlock>? pathTo(Iterable<BusyBlock> values, String id) {
      for (final block in values) {
        if (block.id == id) return [block];
        if (pathTo(block.children, id) case final nested?) {
          return [block, ...nested];
        }
      }
      return null;
    }

    bool keepScope(BusyBlock block, int start, int end) {
      final text = block.plainText;
      final left = start.clamp(0, text.length);
      final right = end.clamp(left, text.length);
      return busyMarkClipboardKeepLtrScopes(
        pathTo(blocks, block.id) ?? [block],
        text.replaceRange(left, right, ''),
      );
    }

    var keepLtrScopes = false;
    if (target.selection != null) {
      final ranges = _selectedTextRanges(includeEmptyRanges: true);
      keepLtrScopes = [
        ranges.firstOrNull,
        ranges.lastOrNull,
      ].nonNulls.any((range) => keepScope(range.block, range.start, range.end));
    } else if (_documentController.blockById(
          target.activeCellId ?? target.activeBlockId ?? '',
        )
        case final block?) {
      final selected = target.textSelection;
      keepLtrScopes = keepScope(
        block,
        selected?.start ?? block.plainText.length,
        selected?.end ?? block.plainText.length,
      );
    }
    return fragment.prepareForPaste(
      destination: blocks,
      keepLtrScopes: keepLtrScopes,
    );
  }

  Future<bool> _pastePlainTextIntoActiveBlock(
    _ClipboardTarget captured,
    String text,
  ) async {
    if (!_isClipboardTargetCurrent(captured) || text.isEmpty) {
      return false;
    }
    if (_hasBlockSelection) {
      return _replaceDocumentSelectionWithText(
        text,
        origin: _WysiwygTextEditOrigin.paste,
      );
    }
    if (_activeCellId != null) {
      return _replaceActiveTableCellSelection(
        text,
        origin: _WysiwygTextEditOrigin.paste,
      );
    }
    final target = _activeTextTarget();
    if (target == null || _hasActiveComposition(target.controller)) {
      return false;
    }
    final blockId = target.targetId;
    final controller = target.controller;
    final currentText = controller.text;
    final selection = controller.selection.isValid
        ? controller.selection
        : TextSelection.collapsed(offset: currentText.length);
    final start = math
        .min(selection.start, selection.end)
        .clamp(0, currentText.length)
        .toInt();
    final end = math
        .max(selection.start, selection.end)
        .clamp(0, currentText.length)
        .toInt();
    final nextText = currentText.replaceRange(start, end, text);
    controller.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: start + text.length),
    );
    _handleBlockTextChanged(
      _documentController.document.filePath,
      blockId,
      nextText,
      origin: _WysiwygTextEditOrigin.paste,
    );
    return true;
  }

  bool _replaceActiveTableCellSelection(
    String replacement, {
    List<BusyWysiwygStyledBlock>? styledBlocks,
    _WysiwygTextEditOrigin origin = _WysiwygTextEditOrigin.userTyping,
  }) {
    final cellId = _activeCellId;
    final tableId = _activeBlockId;
    if (cellId == null || tableId == null) {
      return false;
    }
    final controller = _tableCellControllers[cellId];
    final cell = _documentController.blockById(cellId);
    if (controller == null || cell == null) {
      return false;
    }
    final selection = controller.selection.isValid
        ? controller.selection
        : TextSelection.collapsed(offset: controller.text.length);
    final start = math
        .min(selection.start, selection.end)
        .clamp(0, controller.text.length)
        .toInt();
    final end = math
        .max(selection.start, selection.end)
        .clamp(start, controller.text.length)
        .toInt();
    if (styledBlocks != null) {
      _reportLiveHistorySession();
      final offset = _documentController.insertStyledInlinesInTableCell(
        tableBlockId: tableId,
        cellId: cellId,
        selectionStart: start,
        selectionEnd: end,
        blocks: styledBlocks,
        fieldSource: busyMarkWysiwygBlockContainsMath(cell)
            ? controller.text
            : null,
      );
      if (offset == null) return false;
      if (origin == _WysiwygTextEditOrigin.paste) {
        _continuousTextEdit = null;
      }
      if (!_emitMarkdown()) return false;
      _focusTextTargetAfterFrame(cellId, offset: offset);
      return true;
    }
    final acceptedReplacement = busyMarkNormalizeTableCellText(replacement);
    final nextText = controller.text.replaceRange(
      start,
      end,
      acceptedReplacement,
    );
    if (origin == _WysiwygTextEditOrigin.paste) {
      _continuousTextEdit = null;
    }
    _reportLiveHistorySession();
    _updateTableCellFromControllerText(tableId, cellId, nextText);
    if (!_emitMarkdown()) return false;
    _focusTextTargetAfterFrame(
      cellId,
      offset: start + acceptedReplacement.length,
    );
    return true;
  }

  bool _insertTabIntoBlock(String blockId) {
    if (_hasBlockSelection) {
      return _replaceDocumentSelectionWithText('\t');
    }
    final block = _documentController.blockById(blockId);
    if (block == null ||
        block.kind == BusyBlockKind.image ||
        !_isFocusableTextBlock(block)) {
      return false;
    }
    final controller = _textControllers[blockId];
    if (controller == null) {
      return false;
    }
    final currentText = controller.text;
    final selection = controller.selection.isValid
        ? controller.selection
        : TextSelection.collapsed(offset: currentText.length);
    final start = math
        .min(selection.start, selection.end)
        .clamp(0, currentText.length)
        .toInt();
    final end = math
        .max(selection.start, selection.end)
        .clamp(start, currentText.length)
        .toInt();
    final nextText = currentText.replaceRange(start, end, '\t');
    controller.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: start + 1),
    );
    _handleBlockTextChanged(
      _documentController.document.filePath,
      blockId,
      nextText,
    );
    return true;
  }

  Future<void> _applyInlineImageCommand() async {
    final selectedRanges = _selectedTextRanges();
    final activeTarget = _activeTextTarget();
    final activeBlockId = activeTarget?.targetId;
    final activeController = activeTarget?.controller;
    final activeSelection = activeController?.selection;
    if (selectedRanges.isEmpty &&
        (activeBlockId == null ||
            activeController == null ||
            activeSelection == null ||
            !activeSelection.isValid)) {
      return;
    }
    final initialAlt = selectedRanges.isNotEmpty
        ? selectedRanges.first.block.plainText
              .substring(selectedRanges.first.start, selectedRanges.first.end)
              .trim()
        : activeSelection == null || activeSelection.isCollapsed
        ? ''
        : activeController!.text
              .substring(activeSelection.start, activeSelection.end)
              .trim();
    final dialogTitle = context.l10n.inlineImage;
    final insertLabel = context.l10n.insert;
    final fallbackAltText = context.l10n.image;
    final target = _captureDialogTarget();
    final assets = _ImageAssetTransaction(
      service: widget.assetIngestionService,
      request: _assetIngestionRequest,
    );
    final result = await _showImageDialog(
      context,
      title: dialogTitle,
      initialAlt: initialAlt,
      submitLabel: insertLabel,
      assets: assets,
    );
    if (!_isDialogTargetCurrent(target) ||
        result == null ||
        result.source.trim().isEmpty) {
      await assets.rollbackAll();
      return;
    }
    if (selectedRanges.isNotEmpty) {
      _reportLiveHistorySession();
      for (final range in selectedRanges) {
        _documentController.insertInlineImage(
          range.block.id,
          selectionStart: range.start,
          selectionEnd: range.end,
          source: result.source,
          alt: result.alt,
          fallbackAltText: fallbackAltText,
        );
      }
      _clearBlockSelection();
      _emitMarkdown();
      await _finalizeAcceptedImageAssets(assets, result.asset);
      return;
    }
    final selection = activeSelection!;
    _reportLiveHistorySession();
    _documentController.insertInlineImage(
      activeBlockId!,
      selectionStart: selection.start,
      selectionEnd: selection.end,
      source: result.source,
      alt: result.alt,
      fallbackAltText: fallbackAltText,
    );
    _emitMarkdown();
    await _finalizeAcceptedImageAssets(assets, result.asset);
  }

  Future<void> _applyTableCommand() async {
    if (_documentController.document.isXmlTopic) return;
    final blockId = _activeBlockId;
    if (blockId == null) {
      return;
    }
    final block = _documentController.blockById(blockId);
    final l10n = context.l10n;
    String headerTextForColumn(int columnNumber) {
      return l10n.tableHeaderNumber(columnNumber);
    }

    final cellText = l10n.tableCellDefault;
    final target = _captureDialogTarget();
    final result = await _showTableDialog(
      context,
      initialColumns: block == null ? 2 : _tableColumnCount(block),
      initialRows: block == null ? 2 : _tableBodyRowCount(block),
    );
    if (!_isDialogTargetCurrent(target) || result == null) {
      return;
    }
    if (block?.kind == BusyBlockKind.table) {
      _reportLiveHistorySession();
      _documentController.replaceTable(
        blockId,
        columns: result.columns,
        rows: result.rows,
        headerTextForColumn: headerTextForColumn,
        cellText: cellText,
      );
      _emitMarkdown();
      return;
    }
    _reportLiveHistorySession();
    final paragraphId = _documentController.insertTableAfter(
      blockId,
      columns: result.columns,
      rows: result.rows,
      headerTextForColumn: headerTextForColumn,
      cellText: cellText,
    );
    _emitMarkdown();
    if (paragraphId != null) {
      _focusBlockAfterFrame(paragraphId, offset: 0);
    }
  }

  Future<void> _applyHtmlCommand() async {
    if (_documentController.document.isXmlTopic) return;
    final blockId = _activeBlockId;
    if (blockId == null) {
      return;
    }
    final block = _documentController.blockById(blockId);
    if (block?.kind == BusyBlockKind.htmlBlock) {
      await _handleHtmlBlockEditRequested(blockId);
      return;
    }
    final target = _captureDialogTarget();
    final source = await _showHtmlDialog(
      context,
      initialSource:
          '<div>\n  <p>${context.l10n.htmlContentDefault}</p>\n</div>',
      submitLabel: context.l10n.insert,
    );
    if (!_isDialogTargetCurrent(target) ||
        source == null ||
        source.trim().isEmpty) {
      return;
    }
    _reportLiveHistorySession();
    final paragraphId = _documentController.insertRawHtmlBlockAfter(
      blockId,
      source,
    );
    _emitMarkdown();
    if (paragraphId != null) {
      _focusBlockAfterFrame(paragraphId, offset: 0);
    }
  }

  int _tableColumnCount(BusyBlock block) {
    if (block.kind != BusyBlockKind.table || block.children.isEmpty) {
      return 2;
    }
    return block.children.first.children.length
        .clamp(BusyMarkSizes.tableMinColumns, BusyMarkSizes.tableMaxColumns)
        .toInt();
  }

  int _tableBodyRowCount(BusyBlock block) {
    if (block.kind != BusyBlockKind.table) {
      return 2;
    }
    return (block.children.length - 1)
        .clamp(BusyMarkSizes.tableMinRows, BusyMarkSizes.tableMaxRows)
        .toInt();
  }

  bool _applyIndentCommand() {
    final blockIds = _commandTargetBlockIds();
    if (blockIds.isEmpty) {
      return false;
    }
    _reportLiveHistorySession();
    if (!_documentController.indentListItems(blockIds)) {
      return false;
    }
    _clearBlockSelection();
    _emitMarkdown();
    return true;
  }

  bool _applyOutdentCommand() {
    final blockIds = _commandTargetBlockIds();
    if (blockIds.isEmpty) {
      return false;
    }
    _reportLiveHistorySession();
    if (!_documentController.outdentListItems(blockIds)) {
      return false;
    }
    _clearBlockSelection();
    _emitMarkdown();
    return true;
  }

  void _applyToggleTaskCommand() {
    final blockIds = _commandTargetBlockIds();
    if (blockIds.isEmpty) {
      return;
    }
    _reportLiveHistorySession();
    _documentController.toggleTaskChecked(blockIds);
    _clearBlockSelection();
    _emitMarkdown();
  }

  void _handleTaskCheckedChanged(String blockId, bool checked) {
    final block = _documentController.blockById(blockId);
    if (block == null ||
        block.kind != BusyBlockKind.taskListItem ||
        (block.attributes['task'] == 'true') == checked) {
      return;
    }
    _handleBlockFocused(blockId);
    _reportLiveHistorySession();
    _documentController.toggleTaskChecked([blockId]);
    _emitMarkdown();
  }

  void _applyHardBreakCommand() {
    if (DocumentReadOnlyScope.of(context)) return;
    final target = _activeTextTarget();
    if (target == null || _activeCellId != null) {
      return;
    }
    final blockId = target.targetId;
    final controller = target.controller;
    final block = target.block;
    final selection = controller.selection;
    final offset = selection.isValid
        ? selection.extentOffset.clamp(0, controller.text.length).toInt()
        : block.plainText.length;
    _reportLiveHistorySession();
    _documentController.insertHardBreak(blockId, offset);
    _emitMarkdown();
    _focusBlockAfterFrame(blockId, offset: offset + 1);
  }

  void _applyBlankLineCommand() {
    if (DocumentReadOnlyScope.of(context)) return;
    final target = _activeTextTarget();
    if (target == null || _activeCellId != null) {
      return;
    }
    final blockId = target.targetId;
    final controller = target.controller;
    final block = target.block;
    final selection = controller.selection;
    final offset = selection.isValid
        ? selection.extentOffset.clamp(0, controller.text.length).toInt()
        : block.plainText.length;
    _reportLiveHistorySession();
    _documentController.insertBlankLine(blockId, offset);
    _emitMarkdown();
    _focusBlockAfterFrame(blockId, offset: offset + 2);
  }

  Future<void> _applyCodeLanguageCommand() async {
    final blockIds = _commandTargetBlockIds();
    if (blockIds.isEmpty) {
      return;
    }
    final firstBlock = _documentController.blockById(blockIds.first);
    if (_documentController.document.isWriterside &&
        blockIds.length == 1 &&
        firstBlock?.kind == BusyBlockKind.codeBlock) {
      setState(() {
        _propertiesTargetId = firstBlock!.id;
      });
      _publishInspectorTarget(explicit: true, multiple: false);
      return;
    }
    final target = _captureDialogTarget();
    final language = await _showCodeLanguageDialog(
      context,
      initialLanguage: firstBlock?.attributes['language'] ?? '',
    );
    if (!_isDialogTargetCurrent(target) || language == null) {
      return;
    }
    _reportLiveHistorySession();
    for (final blockId in blockIds) {
      _documentController.applyCodeBlockLanguage(blockId, language);
    }
    _clearBlockSelection();
    _emitMarkdown();
  }

  List<String> _commandTargetBlockIds() {
    final selectedBlocks = _selectedBlocks();
    if (selectedBlocks.isNotEmpty) {
      return selectedBlocks.map((block) => block.id).toSet().toList();
    }
    final selectedRanges = _selectedTextRanges();
    if (selectedRanges.isNotEmpty) {
      return selectedRanges.map((range) => range.block.id).toSet().toList();
    }
    final blockId = _activeBlockId;
    return blockId == null ? const [] : [blockId];
  }

  Future<T?> _showEditorDialog<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    double maxWidth = BusyMarkSizes.dialogCompact,
  }) {
    return showBusyMarkModalEditorDialog<T>(
      context,
      maxWidth: maxWidth,
      builder: builder,
    );
  }

  Future<LinkDestination?> _showLinkDialog(
    BuildContext context, {
    String initialDestination = '',
  }) {
    if (widget.onChooseLink != null) {
      return widget.onChooseLink!(initialDestination);
    }
    var destination = initialDestination;
    return _showEditorDialog<LinkDestination>(
      context,
      builder: (context) => BusyMarkModalEditorScaffold(
        title: context.l10n.link,
        cancelLabel: context.l10n.cancel,
        saveLabel: context.l10n.apply,
        onCancel: () => Navigator.pop(context),
        onSave: () => Navigator.pop(context, LinkDestination(destination)),
        children: [
          BusyMarkGroupedList(
            filled: true,
            children: [
              BusyMarkGroupedTextEntry(
                key: const ValueKey('wysiwyg-link-destination-field'),
                label: context.l10n.source,
                initialValue: initialDestination,
                autofocus: true,
                textDirection: TextDirection.ltr,
                onChanged: (value) => destination = value,
                textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontFamily: BusyMarkTypography.monoFontFamily,
                  fontFamilyFallback: BusyMarkTypography.monoFontFamilyFallback,
                ),
                hintText: 'https://example.com',
                onSubmitted: (value) =>
                    Navigator.pop(context, LinkDestination(value)),
              ),
            ],
          ),
          const SizedBox(height: BusyMarkSpacing.lg),
        ],
      ),
    );
  }

  Future<_ImageDialogResult?> _showImageDialog(
    BuildContext context, {
    required String title,
    String initialSource = '',
    String initialAlt = '',
    required String submitLabel,
    required _ImageAssetTransaction assets,
    IngestedAsset? initialAsset,
  }) {
    if (initialAsset != null) assets.register(initialAsset);
    return _showEditorDialog<_ImageDialogResult>(
      context,
      builder: (context) => _ImageDialog(
        title: title,
        initialSource: initialSource,
        initialAlt: initialAlt,
        submitLabel: submitLabel,
        initialAsset: initialAsset,
        ingestSelectedImage: assets.ingestSelectedImage,
        findSelectedAsset: assets.assetForMarkdownPath,
        onSaveRequired: widget.onAssetSaveRequired,
      ),
    );
  }

  Future<void> _finalizeAcceptedImageAssets(
    _ImageAssetTransaction assets,
    IngestedAsset? selected,
  ) async {
    try {
      await assets.commitSelected(selected);
    } on Object catch (error) {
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

  AssetIngestionRequest get _assetIngestionRequest => AssetIngestionRequest(
    documentFilePath: _documentController.document.filePath,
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

  bool get _supportsAudio =>
      !_clipboardReadOnly && !_documentController.document.isWriterside;

  bool get _audioPasteNeedsDocumentPath =>
      DocumentMediaScope.of(context) == null &&
      !p.isAbsolute(_documentController.document.filePath);

  Future<_ClipboardTarget?> _saveAudioPasteTarget(
    _ClipboardTarget captured,
  ) async {
    if (!_isClipboardTargetCurrent(captured)) return null;
    final base = _editBase;
    final previous = _documentController.document;
    final session = _captureSessionState();
    _reportLiveHistorySession();
    final path = await widget.saveAudioPasteDocument?.call();
    if (path == null || !mounted) return null;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return null;
    final current = _documentController.document;
    if (current.filePath != path ||
        _documentId != captured.documentId ||
        !base.sameDocumentVersion(_editBase) ||
        _clipboardReadOnly) {
      return null;
    }
    // First Save As reparses the document at the final path. The new parse
    // assigns IDs to blocks that the untitled editor created in memory.
    final rebound = _rebindAudioPasteSession(session, previous, current);
    if (rebound == null) return null;
    _scheduleSessionRestore(rebound, restoreSelectionImmediately: true);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !base.sameDocumentVersion(_editBase)) return null;
    final saved = _captureClipboardTarget();
    return saved.document.filePath == path &&
            saved.documentId == captured.documentId &&
            saved.activeBlockId == rebound.activeBlockId &&
            saved.activeCellId == rebound.activeCellId &&
            (captured.selection != null
                ? saved.selection?.anchor.blockId == rebound.anchorBlockId &&
                      saved.selection?.anchor.offset == rebound.anchorOffset &&
                      saved.selection?.extent.blockId ==
                          rebound.extentBlockId &&
                      saved.selection?.extent.offset == rebound.extentOffset
                : saved.textSelection == captured.textSelection) &&
            _isClipboardTargetCurrent(saved)
        ? saved
        : null;
  }

  WysiwygEditorSessionState? _rebindAudioPasteSession(
    WysiwygEditorSessionState session,
    BusyDocument previous,
    BusyDocument current,
  ) {
    final ids = <String, String>{};
    bool bind(List<BusyBlock> before, List<BusyBlock> after) {
      if (before.length != after.length) return false;
      for (var index = 0; index < before.length; index++) {
        final old = before[index];
        final next = after[index];
        if (old.kind != next.kind ||
            old.plainText != next.plainText ||
            !bind(old.children, next.children)) {
          return false;
        }
        ids[old.id] = next.id;
      }
      return true;
    }

    if (!bind(previous.blocks, current.blocks)) return null;
    return WysiwygEditorSessionState(
      activeBlockId: ids[session.activeBlockId],
      activeCellId: ids[session.activeCellId],
      anchorBlockId: ids[session.anchorBlockId],
      anchorOffset: session.anchorOffset,
      extentBlockId: ids[session.extentBlockId],
      extentOffset: session.extentOffset,
      viewportBlockId: ids[session.viewportBlockId],
      viewportAlignment: session.viewportAlignment,
      viewportOffset: session.viewportOffset,
      viewportEditingOffset: session.viewportEditingOffset,
      viewportLayoutSignature: session.viewportLayoutSignature,
    );
  }

  void _listenForDroppedAssets() {
    final input = widget.assetInputService ?? busyMarkAssetInputService;
    _assetDropSubscription = input.droppedFiles.listen((paths) {
      unawaited(_ingestDroppedAssetFiles(paths));
    });
  }

  Future<void> _ingestDroppedAssetFiles(List<String> paths) async {
    for (final path in paths) {
      if (!mounted) {
        return;
      }
      await _ingestExternalImageFile(path, AssetIngestionOrigin.dragAndDrop);
    }
  }

  Future<({ClipboardPasteResult result, Uint8List? bytes})>
  _ingestExternalImageFile(
    String sourcePath,
    AssetIngestionOrigin origin, {
    bool reportInvalidImage = true,
    _ClipboardTarget? clipboardTarget,
  }) async {
    try {
      var captured = clipboardTarget ?? _captureClipboardTarget();
      final media = DocumentMediaScope.of(context);
      if (_supportsAudio &&
          await AudioAssetFormat.inspectReference(File(sourcePath)) != null) {
        if (!mounted || !_isClipboardTargetCurrent(captured)) {
          return (result: ClipboardPasteResult.staleTarget, bytes: null);
        }
        if (media == null) {
          if (_audioPasteNeedsDocumentPath) {
            final saved = await _saveAudioPasteTarget(captured);
            if (saved == null) {
              return (result: ClipboardPasteResult.cancelled, bytes: null);
            }
            captured = saved;
          }
          if (!mounted) {
            return (result: ClipboardPasteResult.staleTarget, bytes: null);
          }
          final access =
              DocumentAudioScope.fileAccessOf(context) ?? AudioFileAccess();
          final reference = await access.referenceForFile(
            selectedPath: sourcePath,
            documentPath: captured.document.filePath,
            rootPath: widget.workspaceRoot,
            remember: true,
            isCurrent: () => _isClipboardTargetCurrent(captured),
          );
          if (!_isClipboardTargetCurrent(captured)) {
            return (result: ClipboardPasteResult.staleTarget, bytes: null);
          }
          final inserted =
              reference != null &&
              _insertAudioClipboardMarkup(
                audioReferenceMarkup(reference, localPath: true),
              );
          if (reference == null) _reportAudioCannotResolve();
          return (
            result: inserted
                ? ClipboardPasteResult.inserted
                : ClipboardPasteResult.unsupported,
            bytes: null,
          );
        }
        final service = widget.assetIngestionService;
        final asset = await service.ingestAudioFile(
          sourcePath: sourcePath,
          request: _assetIngestionRequest,
          origin: origin,
        );
        if (!_isClipboardTargetCurrent(captured)) {
          await service.rollback(asset);
          return (result: ClipboardPasteResult.staleTarget, bytes: null);
        }
        final inserted = _insertAudioClipboardMarkup(
          audioReferenceMarkup(asset.markdownPath),
        );
        if (inserted) {
          await _finalizeInsertedClipboardAssets([asset], service: service);
          if (mounted) {
            BusyMarkToastOverlay.maybeShow(
              context,
              message: context.l10n.audioNoteAttachment,
            );
          }
        } else {
          await service.rollback(asset);
        }
        return (
          result: inserted
              ? ClipboardPasteResult.inserted
              : ClipboardPasteResult.unsupported,
          bytes: null,
        );
      }
      final snapshot = await widget.assetIngestionService.ingestFileSnapshot(
        sourcePath: sourcePath,
        request: _assetIngestionRequest,
        origin: origin,
      );
      final result = await _requestAltAndInsertAsset(
        snapshot.asset,
        suggestedAlt: p.basenameWithoutExtension(sourcePath),
        clipboardTarget: clipboardTarget,
      );
      return (
        result: result,
        bytes: result == ClipboardPasteResult.inserted ? snapshot.bytes : null,
      );
    } on AssetSaveRequiredException {
      widget.onAssetSaveRequired?.call();
      return (
        result:
            clipboardTarget != null &&
                !_isClipboardTargetCurrent(clipboardTarget)
            ? ClipboardPasteResult.staleTarget
            : ClipboardPasteResult.unsupported,
        bytes: null,
      );
    } on AssetIngestionException catch (error) {
      if (reportInvalidImage && mounted) {
        BusyMarkToastOverlay.show(
          context,
          message: error.message,
          priority: BusyMarkToastPriority.high,
        );
      }
      return (
        result:
            clipboardTarget != null &&
                !_isClipboardTargetCurrent(clipboardTarget)
            ? ClipboardPasteResult.staleTarget
            : ClipboardPasteResult.unsupported,
        bytes: null,
      );
    } on FileSystemException {
      return (
        result:
            clipboardTarget != null &&
                !_isClipboardTargetCurrent(clipboardTarget)
            ? ClipboardPasteResult.staleTarget
            : ClipboardPasteResult.unsupported,
        bytes: null,
      );
    }
  }

  bool _insertAudioClipboardMarkup(String markup) {
    final block = const MarkdownParser()
        .parse(
          filePath: _documentController.document.filePath,
          source: markup,
          mode: _documentController.document.mode,
          validateLocalReferences: false,
        )
        .busyDocument
        .blocks
        .singleOrNull;
    return block != null &&
        _pasteStyledClipboardIntoActiveBlock([
          BusyWysiwygStyledBlock(
            kind: block.kind,
            text: block.plainText,
            ranges: const [],
            attributes: block.attributes,
            completeBlock: block,
          ),
        ], markup);
  }

  void _reportAudioCannotResolve() {
    if (mounted) {
      BusyMarkToastOverlay.maybeShow(
        context,
        message: context.l10n.audioCannotResolve,
      );
    }
  }

  Future<ClipboardPasteResult> _ingestExternalImageBytes(
    Uint8List bytes, {
    required String suggestedFileName,
    required AssetIngestionOrigin origin,
    _ClipboardTarget? clipboardTarget,
  }) async {
    final suggestedAlt = context.l10n.image;
    try {
      final asset = await widget.assetIngestionService.ingestBytes(
        bytes: bytes,
        suggestedFileName: suggestedFileName,
        request: _assetIngestionRequest,
        origin: origin,
      );
      return await _requestAltAndInsertAsset(
        asset,
        suggestedAlt: suggestedAlt,
        clipboardTarget: clipboardTarget,
      );
    } on AssetSaveRequiredException {
      widget.onAssetSaveRequired?.call();
      return clipboardTarget != null &&
              !_isClipboardTargetCurrent(clipboardTarget)
          ? ClipboardPasteResult.staleTarget
          : ClipboardPasteResult.unsupported;
    } on AssetIngestionException catch (error) {
      if (mounted) {
        BusyMarkToastOverlay.show(
          context,
          message: error.message,
          priority: BusyMarkToastPriority.high,
        );
      }
      return clipboardTarget != null &&
              !_isClipboardTargetCurrent(clipboardTarget)
          ? ClipboardPasteResult.staleTarget
          : ClipboardPasteResult.unsupported;
    } on FileSystemException {
      if (mounted) {
        BusyMarkToastOverlay.show(
          context,
          message: context.l10n.clipboardUnavailable,
          priority: BusyMarkToastPriority.high,
        );
      }
      return clipboardTarget != null &&
              !_isClipboardTargetCurrent(clipboardTarget)
          ? ClipboardPasteResult.staleTarget
          : ClipboardPasteResult.unsupported;
    }
  }

  Future<ClipboardPasteResult> _requestAltAndInsertAsset(
    IngestedAsset asset, {
    required String suggestedAlt,
    _ClipboardTarget? clipboardTarget,
  }) async {
    if (!mounted ||
        (clipboardTarget != null &&
            !_isClipboardTargetCurrent(clipboardTarget))) {
      await _deleteUncommittedClipboardAsset(asset);
      return ClipboardPasteResult.staleTarget;
    }
    final fallbackAltText = context.l10n.image;
    final target = _captureDialogTarget();
    final assets = _ImageAssetTransaction(
      service: widget.assetIngestionService,
      request: _assetIngestionRequest,
    );
    final result = await _showImageDialog(
      context,
      title: context.l10n.image,
      initialSource: asset.markdownPath,
      initialAlt: suggestedAlt,
      submitLabel: context.l10n.insert,
      assets: assets,
      initialAsset: asset,
    );
    if (!_isDialogTargetCurrent(target) ||
        (clipboardTarget != null &&
            !_isClipboardTargetCurrent(clipboardTarget))) {
      await assets.rollbackAll();
      return ClipboardPasteResult.staleTarget;
    }
    if (result == null) {
      await assets.rollbackAll();
      return ClipboardPasteResult.cancelled;
    }
    final alt = result.alt.trim().isEmpty ? fallbackAltText : result.alt.trim();
    final inserted = _pasteStyledClipboardIntoActiveBlock([
      BusyWysiwygStyledBlock(
        kind: BusyBlockKind.paragraph,
        text: alt,
        ranges: [
          BusyInlineStyleRange(
            start: 0,
            end: alt.length,
            kind: BusyInlineKind.image,
            destination: result.source,
          ),
        ],
      ),
    ], alt);
    if (!inserted) {
      await assets.rollbackAll();
      return ClipboardPasteResult.unsupported;
    }
    unawaited(_finalizeAcceptedImageAssets(assets, result.asset));
    return ClipboardPasteResult.inserted;
  }

  Future<void> _deleteUncommittedClipboardAsset(IngestedAsset asset) async {
    await widget.assetIngestionService.rollback(asset);
  }

  Future<void> _finalizeInsertedClipboardAssets(
    Iterable<IngestedAsset> assets, {
    required AssetIngestionService service,
  }) async {
    try {
      await service.commitAll(assets);
    } on Object catch (error) {
      // The document already references these paths. Leave any failed pending
      // record in place so the bytes remain protected from reuse or rollback.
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

  Future<_TableDialogResult?> _showTableDialog(
    BuildContext context, {
    required int initialColumns,
    required int initialRows,
  }) {
    return _showEditorDialog<_TableDialogResult>(
      context,
      maxWidth: BusyMarkSizes.tableDialogWidth,
      builder: (context) => _TableDialog(
        initialColumns: initialColumns,
        initialRows: initialRows,
      ),
    );
  }

  Future<String?> _showHtmlDialog(
    BuildContext context, {
    required String initialSource,
    required String submitLabel,
  }) {
    var source = initialSource;
    return _showEditorDialog<String>(
      context,
      maxWidth: BusyMarkSizes.dialogNarrow,
      builder: (context) => BusyMarkModalEditorScaffold(
        title: context.l10n.editHtml,
        cancelLabel: context.l10n.cancel,
        saveLabel: submitLabel,
        onCancel: () => Navigator.pop(context),
        onSave: () => Navigator.pop(context, source),
        children: [
          BusyMarkGroupedList(
            filled: true,
            children: [
              BusyMarkGroupedTextEntry(
                key: const ValueKey('wysiwyg-html-source-field'),
                label: context.l10n.htmlSource,
                initialValue: initialSource,
                onChanged: (value) => source = value,
                autofocus: true,
                minLines: 8,
                maxLines: 16,
                textInputAction: TextInputAction.newline,
                textDirection: TextDirection.ltr,
                textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontFamily: BusyMarkTypography.monoFontFamily,
                  fontFamilyFallback: BusyMarkTypography.monoFontFamilyFallback,
                ),
                alignLabelWithHint: true,
              ),
            ],
          ),
          const SizedBox(height: BusyMarkSpacing.lg),
        ],
      ),
    );
  }

  Future<String?> _showCodeLanguageDialog(
    BuildContext context, {
    required String initialLanguage,
  }) {
    var language = initialLanguage;
    return _showEditorDialog<String>(
      context,
      builder: (context) => BusyMarkModalEditorScaffold(
        title: context.l10n.codeBlockLanguage,
        cancelLabel: context.l10n.cancel,
        saveLabel: context.l10n.apply,
        onCancel: () => Navigator.pop(context),
        onSave: () => Navigator.pop(context, language),
        children: [
          BusyMarkGroupedList(
            filled: true,
            children: [
              BusyMarkGroupedTextEntry(
                key: const ValueKey('wysiwyg-code-language-field'),
                label: context.l10n.language,
                initialValue: initialLanguage,
                onChanged: (value) => language = value,
                autofocus: true,
                textDirection: TextDirection.ltr,
                textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontFamily: BusyMarkTypography.monoFontFamily,
                  fontFamilyFallback: BusyMarkTypography.monoFontFamilyFallback,
                ),
                onSubmitted: (value) => Navigator.pop(context, value),
              ),
            ],
          ),
          const SizedBox(height: BusyMarkSpacing.lg),
        ],
      ),
    );
  }

  String? _undoGroupForTextEdit({
    required String targetId,
    required String oldText,
    required String newText,
    required TextSelection? selection,
    TextSelection? previousSelection,
  }) {
    final live = widget.readEditBase?.call();
    if (live?.sameDocumentVersion(_editBase) == true &&
        !identical(live!.history, _editBase.history)) {
      _continuousTextEdit = null;
    }
    if (selection?.isValid == true) _inputSelections[targetId] = selection!;
    final kind = documentSimpleEditKind(
      before: oldText,
      after: newText,
      previousSelection:
          previousSelection ?? const TextSelection.collapsed(offset: -1),
      selection: selection ?? const TextSelection.collapsed(offset: -1),
    );
    if (kind == null) {
      _continuousTextEdit = null;
      return null;
    }
    final caret = selection!.extentOffset;
    final previous = _continuousTextEdit;
    final continuous =
        previous != null &&
        previous.kind == kind &&
        previous.targetId == targetId &&
        previous.newText == oldText &&
        previous.caret == previousSelection!.extentOffset;
    final group = _undoGrouping.next(
      owner: 'wysiwyg-$_documentId',
      continues: continuous,
      size: 1,
    );
    _continuousTextEdit = _ContinuousTextEdit(
      targetId: targetId,
      kind: kind,
      newText: newText,
      caret: caret,
      group: group,
    );
    return group;
  }

  bool _emitMarkdown({
    String? undoGroup,
    bool reportEditingSession = false,
    WysiwygEditorSessionState? beforeSpellingSession,
    WysiwygEditorSessionState? afterSpellingSession,
  }) {
    if (DocumentReadOnlyScope.of(context)) {
      _documentController.replaceDocument(widget.document);
      setState(() {});
      return false;
    }
    if (undoGroup == null) {
      _continuousTextEdit = null;
    }
    final live = widget.readEditBase?.call();
    if (live?.sameDocumentVersion(_editBase) == true) _editBase = live!;
    if (widget.readEditBase != null && live != _editBase) {
      synchronizeAuthoritativeState();
      return false;
    }
    final markdown = _documentController.markdown;
    _documentController.rebaseCommittedSource(markdown);
    _lastInspectorSelection = null;
    widget.onDocumentChanged?.call(
      _documentController.document.copyWith(source: markdown),
    );
    final spellingCallback = widget.onSpellingSourceChanged;
    if (spellingCallback != null &&
        beforeSpellingSession != null &&
        afterSpellingSession != null) {
      spellingCallback(
        _documentController.document.filePath,
        markdown,
        beforeSpellingSession,
        afterSpellingSession,
      );
    } else {
      final transactionalCallback = widget.onTransactionalSourceChanged;
      if (transactionalCallback != null) {
        transactionalCallback(
          _documentController.document.filePath,
          markdown,
          undoGroup,
        );
      } else {
        widget.onSourceChanged(_documentController.document.filePath, markdown);
      }
    }
    final committed = widget.readEditBase?.call();
    if (widget.readEditBase != null && committed != null) {
      // The shared buffer retains its final-newline policy for rich edits.
      final expected = _editBase.source.endsWith('\n')
          ? (markdown.endsWith('\n') ? markdown : '$markdown\n')
          : markdown.replaceFirst(RegExp(r'\n+$'), '');
      if (committed.source != expected) {
        synchronizeAuthoritativeState(force: true);
        return false;
      }
    }
    _editBase = committed ?? DocumentEditBase(markdown, widget.contentRevision);
    if (_editBase.source != markdown) {
      _documentController.rebaseCommittedSource(_editBase.source);
    }
    // An accepted edit supersedes a deferred traversal restore. Keep its caret
    // in the shared session now, before another edit/traversal can arrive.
    _inspectorRestorePending = false;
    if (reportEditingSession) _reportSessionNow();
    return true;
  }

  /// Read the document authority synchronously after traversal. A parent frame
  /// can be delayed, or its source can equal the previous widget's source.
  void synchronizeAuthoritativeState({bool force = false}) {
    final live = widget.readEditBase?.call();
    if (live == null) return;
    if (!force && live.sameDocumentVersion(_editBase)) {
      if (!identical(live.history, _editBase.history)) {
        _continuousTextEdit = null;
      }
      _editBase = live;
      return;
    }
    final document = widget.document.isXmlTopic
        ? const WritersideEditingAdapter().parseXml(
            filePath: widget.document.filePath,
            source: live.source,
          )
        : const MarkdownParser()
              .parse(
                filePath: widget.document.filePath,
                source: live.source,
                mode: widget.document.mode,
                workspaceRoot: widget.workspaceRoot,
                validateLocalReferences: false,
              )
              .busyDocument;
    if (document == null) return;
    _continuousTextEdit = null;
    _editBase = live;
    _releaseSelectionDrag(rebuild: false);
    _pendingTextFocus = null;
    _documentSelection = null;
    _propertiesTargetId = null;
    _documentController.replaceDocument(document);
    _initialFocusScheduled = false;
    _scheduleSessionRestore(
      widget.readSessionState?.call() ?? widget.initialSessionState,
      restoreSelectionImmediately: true,
    );
    _scheduleVisibleHeadingReport();
    if (mounted) setState(() {});
  }

  void _traverseDocumentHistory({required bool redo}) {
    if (_hasActiveClipboardComposition || DocumentReadOnlyScope.of(context)) {
      return;
    }
    _reportLiveHistorySession();
    (redo ? widget.onRedo : widget.onUndo)?.call();
    synchronizeAuthoritativeState();
  }

  Future<void> _runAiEdit({String? blockId}) async {
    final callback = widget.onAiEdit;
    if (callback == null) {
      return;
    }
    if (blockId != null) {
      _setActiveBlock(blockId);
    }
    final originalSource = _documentController.markdown;
    if (_currentSelectionRanges().isEmpty) {
      return;
    }
    final snapshot = _aiEditorSnapshot(originalSource);
    if (snapshot == null) {
      return;
    }
    final result = await callback(snapshot);
    if (!mounted || result == null) {
      return;
    }
    if (_documentController.markdown != originalSource) {
      BusyMarkToastOverlay.show(
        context,
        message: context.l10n.aiStaleProposal,
        priority: BusyMarkToastPriority.high,
      );
      return;
    }
    final invocation = result.invocation;
    final start = invocation.replacementStart;
    final end = invocation.replacementEnd;
    if (invocation.documentSource != originalSource ||
        start == null ||
        end == null ||
        start < 0 ||
        end < start ||
        end > originalSource.length) {
      BusyMarkToastOverlay.show(
        context,
        message: context.l10n.aiStaleProposal,
        priority: BusyMarkToastPriority.high,
      );
      return;
    }
    final candidate = originalSource.replaceRange(
      start,
      end,
      result.replacement,
    );
    final parsed = const MarkdownParser().parse(
      filePath: _documentController.document.filePath,
      source: candidate,
      mode: _documentController.document.mode,
      validateLocalReferences: false,
    );
    _reportLiveHistorySession();
    _clearBlockSelection();
    _documentController.replaceDocument(parsed.busyDocument);
    _emitMarkdown();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusActiveOrFirstBlock();
      }
    });
  }

  AiEditorSnapshot? narrationSelection() =>
      _aiEditorSnapshot(_documentController.markdown, narration: true);

  bool get hasNarrationSelection =>
      _hasBlockSelection || _activeTextSelectionRange() != null;

  Future<VoidCallback?> _prepareReadAloudSelection() async {
    final prepare = widget.prepareReadAloud;
    if (prepare == null) return null;
    final selection = narrationSelection();
    if (selection == null || !selection.hasSelection) return null;
    return prepare(
      TextSelection(
        baseOffset: selection.selectionStart,
        extentOffset: selection.selectionEnd,
      ),
    );
  }

  AiEditorSnapshot? _aiEditorSnapshot(String source, {bool narration = false}) {
    final activeBlockId = _activeBlockId;
    if (activeBlockId == null) {
      return null;
    }
    final liveBlocks = _editableBlocks(_documentController.document.blocks);
    final parsedDocument = busyMarkWysiwygBindMarkdownReferences(
      const MarkdownParser()
          .parse(
            filePath: _documentController.document.filePath,
            source: source,
            mode: _documentController.document.mode,
            validateLocalReferences: false,
          )
          .busyDocument,
    );
    final parsedBlocks = _editableBlocks(parsedDocument.blocks);
    final ranges = _currentSelectionRanges();
    if (ranges.isEmpty && !narration) {
      return null;
    }
    final parsedMatches = _matchAiSourceBlocks(
      liveBlocks: liveBlocks,
      parsedBlocks: parsedBlocks,
      parsedRoots: parsedDocument.blocks,
    );
    if (_activeCellId case final cellId? when narration) {
      final table = _tableCellEntry(cellId)?.table;
      final parsedTable = parsedMatches[table?.id]?.block;
      if (table != null &&
          parsedTable != null &&
          parsedTable.attributes['sourceFormat'] != 'html') {
        final cell =
            busyMarkMarkdownTableCellRegions(source: source, table: parsedTable)
                .where(
                  (region) =>
                      region.row < table.children.length &&
                      region.column <
                          table.children[region.row].children.length &&
                      table.children[region.row].children[region.column].id ==
                          cellId,
                )
                .singleOrNull;
        if (cell != null) {
          parsedMatches[cellId] = (block: cell.cell, span: cell.span);
        }
      }
    }
    if (ranges.isEmpty) {
      final field = _activeTextTarget();
      final caret = field?.controller.selection;
      final match = parsedMatches[field?.targetId];
      if (caret == null || !caret.isValid || match == null) return null;
      final anchor = _visibleOffsetToSource(
        source,
        match.block,
        caret.extentOffset,
        sourceSpan: match.span,
        endBoundary: false,
      );
      if (anchor == null) return null;
      return AiEditorSnapshot(
        documentSource: source,
        selectionStart: anchor,
        selectionEnd: anchor,
        anchorOffset: anchor,
        sourceRevision: widget.visualizationRevision,
        targetId: _documentId,
        documentPath: _documentController.document.filePath,
      );
    }
    final firstMatch = parsedMatches[ranges.first.block.id];
    final lastMatch = parsedMatches[ranges.last.block.id];
    if (firstMatch == null || lastMatch == null) {
      return null;
    }
    for (final range in ranges) {
      if (parsedMatches[range.block.id] == null) {
        return null;
      }
    }

    final selectionStart = ranges.first.coversWholeBlock
        ? firstMatch.span.startOffset
        : _visibleOffsetToSource(
            source,
            firstMatch.block,
            ranges.first.start,
            sourceSpan: firstMatch.span,
            endBoundary: false,
            visibleText: ranges.first.block.plainText,
          );
    final selectionEnd = ranges.last.coversWholeBlock
        ? lastMatch.span.endOffset
        : _visibleOffsetToSource(
            source,
            lastMatch.block,
            ranges.last.end,
            sourceSpan: lastMatch.span,
            endBoundary: true,
            visibleText: ranges.last.block.plainText,
          );
    if (selectionStart == null ||
        selectionEnd == null ||
        selectionEnd <= selectionStart) {
      return null;
    }

    final activeLiveBlock = liveBlocks
        .where((block) => block.id == activeBlockId)
        .firstOrNull;
    final activeMatch = parsedMatches[activeBlockId];
    final activeSelection = _textControllers[activeBlockId]?.selection;
    final mappedAnchor = activeLiveBlock == null || activeMatch == null
        ? null
        : _visibleOffsetToSource(
            source,
            activeMatch.block,
            activeSelection?.isValid == true
                ? activeSelection!.extentOffset
                      .clamp(0, activeLiveBlock.plainText.length)
                      .toInt()
                : ranges.last.end,
            sourceSpan: activeMatch.span,
            endBoundary: false,
            visibleText: activeLiveBlock.plainText,
          );
    return AiEditorSnapshot(
      documentSource: source,
      selectionStart: selectionStart,
      selectionEnd: selectionEnd,
      anchorOffset: mappedAnchor ?? selectionStart,
      sourceRevision: widget.visualizationRevision,
      targetId: widget.documentId ?? _documentController.document.filePath,
      documentPath: _documentController.document.filePath,
    );
  }

  Map<String, ({BusyBlock block, SourceSpan span})> _matchAiSourceBlocks({
    required List<BusyBlock> liveBlocks,
    required List<BusyBlock> parsedBlocks,
    required List<BusyBlock> parsedRoots,
  }) {
    final matches = <String, ({BusyBlock block, SourceSpan span})>{};
    var parsedIndex = 0;
    for (final liveBlock in liveBlocks) {
      if (liveBlock.plainText.isEmpty && !liveBlock.isAtomicSelectionBlock) {
        continue;
      }
      var candidateIndex = parsedIndex;
      while (candidateIndex < parsedBlocks.length) {
        final parsedBlock = parsedBlocks[candidateIndex];
        if (parsedBlock.kind != liveBlock.kind ||
            parsedBlock.plainText != liveBlock.plainText) {
          candidateIndex += 1;
          continue;
        }
        final span =
            parsedBlock.sourceSpan ??
            _aiSourceSpanForBlock(parsedRoots, parsedBlock);
        if (span != null) {
          matches[liveBlock.id] = (block: parsedBlock, span: span);
        }
        parsedIndex = candidateIndex + 1;
        break;
      }
    }
    return matches;
  }

  SourceSpan? _aiSourceSpanForBlock(
    List<BusyBlock> blocks,
    BusyBlock target, [
    SourceSpan? inheritedSpan,
  ]) {
    for (final block in blocks) {
      final sourceSpan = block.sourceSpan ?? inheritedSpan;
      if (identical(block, target)) {
        return sourceSpan;
      }
      final childSpan = _aiSourceSpanForBlock(
        block.children,
        target,
        sourceSpan,
      );
      if (childSpan != null) {
        return childSpan;
      }
    }
    return null;
  }

  /// The display uses a link's label. The source mapping also covers the
  /// destination, title and closing syntax, which must supply no characters
  /// to either endpoint of a visible selection.
  List<({int start, int end})>? _positionedLinkSyntax(
    String source,
    BusyBlock block,
    SourceSpan span,
  ) {
    Iterable<BusyInline> links(List<BusyInline> inlines) sync* {
      for (final inline in inlines) {
        if (inline.kind == BusyInlineKind.link) yield inline;
        yield* links(inline.children);
      }
    }

    final expected = links(block.inlines).length;
    if (expected == 0 || _documentController.document.isXmlTopic) {
      return const [];
    }
    if (span.startOffset < 0 || span.endOffset > source.length) return null;
    final context = const MarkdownSourceMapper().createInlineParserContext(
      documentSource: source,
      mode: _documentController.document.mode,
      mapWritersideReferences: true,
    );
    final parts = context.parsePositionedBlocks(
      source.substring(span.startOffset, span.endOffset),
      requireUnambiguousPositions: true,
    );
    final syntax = <({int start, int end})>[];
    var found = 0;
    for (final part in parts) {
      if (!part.positionRecordsComplete) return null;
      for (final link in links(part.inlines)) {
        found++;
        final occurrence = part.ranges[link];
        // Raw HTML links have their destination in the opening tag, which
        // the text mapper already skips. Bare URLs have no hidden destination.
        if (occurrence == null || occurrence.labelStart == null) continue;
        final labelStart = occurrence.labelStart!;
        final labelEnd = occurrence.labelEnd;
        if (labelEnd == null ||
            labelStart < occurrence.start ||
            labelEnd < labelStart ||
            labelEnd > occurrence.end) {
          return null;
        }
        if (occurrence.start < labelStart) {
          syntax.add((start: occurrence.start, end: labelStart));
        }
        if (labelEnd < occurrence.end) {
          syntax.add((start: labelEnd, end: occurrence.end));
        }
      }
    }
    if (found != expected) return null;
    return syntax..sort((a, b) => a.start.compareTo(b.start));
  }

  int? _visibleOffsetToSource(
    String source,
    BusyBlock block,
    int visibleOffset, {
    SourceSpan? sourceSpan,
    required bool endBoundary,
    String? visibleText,
    List<({int start, int end})>? linkSyntax,
  }) {
    if (_documentController.document.isXmlTopic) {
      return const WritersideEditingAdapter().xmlTextSourceOffset(
        _documentController.document,
        block,
        visibleOffset,
        endBoundary: endBoundary,
      );
    }
    final span = sourceSpan ?? block.sourceSpan;
    if (span == null ||
        span.startOffset < 0 ||
        span.endOffset > source.length) {
      return null;
    }
    final plainText = visibleText ?? block.plainText;
    final safeOffset = visibleOffset.clamp(0, plainText.length).toInt();
    if (plainText.isEmpty) {
      return span.startOffset;
    }
    final requiredCharacters = endBoundary
        ? safeOffset
        : math.min(plainText.length, safeOffset + 1);
    final raw = source.substring(span.startOffset, span.endOffset);
    final syntax = linkSyntax ?? _positionedLinkSyntax(source, block, span);
    if (syntax == null) return null;
    var syntaxIndex = 0;
    int skipHiddenLinkSyntax(int offset) {
      while (syntaxIndex < syntax.length &&
          syntax[syntaxIndex].start <= offset) {
        offset = math.max(offset, syntax[syntaxIndex].end);
        syntaxIndex++;
      }
      return offset;
    }

    final inlineAudio = busyMarkWysiwygInlineAudio(block.inlines);
    final sourceStarts = <int>[];
    final sourceEnds = <int>[];
    var rawOffset = _aiBlockContentStart(raw);
    var textOffset = 0;
    while (textOffset < requiredCharacters) {
      if (inlineAudio[textOffset] case final audio?) {
        final position = audio.sourceSpan;
        if (position == null ||
            position.startOffset < span.startOffset + rawOffset ||
            position.endOffset > span.endOffset) {
          return null;
        }
        sourceStarts.add(position.startOffset);
        sourceEnds.add(position.endOffset);
        rawOffset = position.endOffset - span.startOffset;
        textOffset++;
        continue;
      }
      final codeUnit = plainText.codeUnitAt(textOffset);
      if (_aiMappingWhitespace(codeUnit)) {
        final visibleRunStart = textOffset;
        while (textOffset < plainText.length &&
            _aiMappingWhitespace(plainText.codeUnitAt(textOffset))) {
          textOffset += 1;
        }
        final visibleRunLength = textOffset - visibleRunStart;
        int? rawRunStart;
        int? rawRunEnd;
        while (rawOffset < raw.length) {
          rawOffset = skipHiddenLinkSyntax(rawOffset);
          if (rawOffset >= raw.length) break;
          final breakEnd = _aiBreakTagEnd(raw, rawOffset);
          if (breakEnd != null) {
            rawRunStart = rawOffset;
            rawRunEnd = breakEnd;
            break;
          }
          if (_aiMappingWhitespace(raw.codeUnitAt(rawOffset))) {
            rawRunStart = rawOffset;
            while (rawOffset < raw.length &&
                _aiMappingWhitespace(raw.codeUnitAt(rawOffset))) {
              rawOffset += 1;
            }
            rawRunEnd = rawOffset;
            break;
          }
          final tagEnd = _aiMarkupTagEnd(raw, rawOffset);
          rawOffset = tagEnd ?? rawOffset + 1;
        }
        if (rawRunStart == null || rawRunEnd == null) {
          return null;
        }
        final rawRunLength = rawRunEnd - rawRunStart;
        for (var index = 0; index < visibleRunLength; index += 1) {
          if (rawRunLength == visibleRunLength) {
            sourceStarts.add(span.startOffset + rawRunStart + index);
            sourceEnds.add(span.startOffset + rawRunStart + index + 1);
          } else {
            sourceStarts.add(span.startOffset + rawRunStart);
            sourceEnds.add(span.startOffset + rawRunEnd);
          }
        }
        rawOffset = rawRunEnd;
        continue;
      }

      var matched = false;
      while (rawOffset < raw.length) {
        rawOffset = skipHiddenLinkSyntax(rawOffset);
        if (rawOffset >= raw.length) break;
        final tagEnd = _aiMarkupTagEnd(raw, rawOffset);
        if (tagEnd != null) {
          rawOffset = tagEnd;
          continue;
        }
        final entity = _aiEntityAt(raw, rawOffset);
        if (entity != null &&
            !plainText.startsWith(entity.raw, textOffset) &&
            plainText.startsWith(entity.decoded, textOffset)) {
          for (var index = 0; index < entity.decoded.length; index += 1) {
            sourceStarts.add(span.startOffset + rawOffset);
            sourceEnds.add(span.startOffset + entity.end);
          }
          textOffset += entity.decoded.length;
          rawOffset = entity.end;
          matched = true;
          break;
        }
        if (raw.codeUnitAt(rawOffset) == codeUnit) {
          sourceStarts.add(span.startOffset + rawOffset);
          rawOffset += 1;
          sourceEnds.add(span.startOffset + rawOffset);
          textOffset += 1;
          matched = true;
          break;
        }
        rawOffset += 1;
      }
      if (!matched) {
        return null;
      }
    }
    if (sourceStarts.isEmpty) {
      return span.startOffset;
    }
    if (safeOffset == 0) {
      return sourceStarts.first;
    }
    if (safeOffset >= sourceStarts.length) {
      return sourceEnds.last;
    }
    return endBoundary ? sourceEnds[safeOffset - 1] : sourceStarts[safeOffset];
  }

  int _aiBlockContentStart(String raw) {
    var offset = 0;
    final quotePrefix = RegExp(r'^(?:[ \t]{0,3}>[ \t]?)+').firstMatch(raw);
    if (quotePrefix != null) {
      offset = quotePrefix.end;
    }
    final remainder = raw.substring(offset);
    final structuralPrefix = RegExp(
      r'^(?:[ \t]{0,3}#{1,6}[ \t]+|[ \t]{0,3}[-+*][ \t]+(?:\[[ xX]\][ \t]+)?|[ \t]{0,3}\d{1,9}[.)][ \t]+)',
    ).firstMatch(remainder);
    return offset + (structuralPrefix?.end ?? 0);
  }

  bool _aiMappingWhitespace(int codeUnit) =>
      codeUnit == 0x09 ||
      codeUnit == 0x0a ||
      codeUnit == 0x0d ||
      codeUnit == 0x20;

  int? _aiBreakTagEnd(String raw, int offset) {
    if (raw.codeUnitAt(offset) != 0x3c) {
      return null;
    }
    final match = RegExp(
      r'^<br\s*/?>',
      caseSensitive: false,
    ).firstMatch(raw.substring(offset));
    return match == null ? null : offset + match.end;
  }

  int? _aiMarkupTagEnd(String raw, int offset) {
    if (raw.codeUnitAt(offset) != 0x3c) {
      return null;
    }
    final match = RegExp(
      r'^</?[A-Za-z][A-Za-z0-9-]*(?:\s[^<>]*?)?/?>',
    ).firstMatch(raw.substring(offset));
    return match == null ? null : offset + match.end;
  }

  ({String raw, String decoded, int end})? _aiEntityAt(String raw, int offset) {
    if (raw.codeUnitAt(offset) != 0x26) {
      return null;
    }
    final semicolon = raw.indexOf(';', offset + 1);
    if (semicolon < 0 || semicolon - offset > 32) {
      return null;
    }
    final encoded = raw.substring(offset, semicolon + 1);
    final decoded = html_parser.parseFragment(encoded).text;
    if (decoded == null || decoded.isEmpty || decoded == encoded) {
      return null;
    }
    return (raw: encoded, decoded: decoded, end: semicolon + 1);
  }

  bool get _hasBlockSelection => _documentSelection != null;

  GlobalKey _blockKeyFor(String blockId) {
    return _blockKeys.putIfAbsent(blockId, GlobalKey.new);
  }

  GlobalKey _spellingEditableKeyFor(String blockId) {
    return _spellingEditableKeys.putIfAbsent(blockId, GlobalKey.new);
  }

  List<TextRange> _spellingRangesForBlock(String blockId) => [
    for (final annotation in widget.spellingAnnotations)
      if (annotation.target
          case SpellingRichBlockTarget(
            blockId: final targetBlockId,
            :final documentGeneration,
          )
          when targetBlockId == blockId &&
              documentGeneration == _documentGeneration)
        TextRange(start: annotation.start, end: annotation.end),
  ];

  Set<String> _selectedBlockIds(List<BusyBlock> blocks) {
    final selection = _documentSelection;
    if (selection == null) {
      return const {};
    }
    final startIndex = blocks.indexWhere(
      (block) => block.id == selection.anchor.blockId,
    );
    final endIndex = blocks.indexWhere(
      (block) => block.id == selection.extent.blockId,
    );
    if (startIndex == -1 || endIndex == -1) {
      return const {};
    }
    final lower = math.min(startIndex, endIndex);
    final upper = math.max(startIndex, endIndex);
    return {for (var index = lower; index <= upper; index++) blocks[index].id};
  }

  Set<String> _fullySelectedBlockIds(List<BusyBlock> blocks) {
    return {
      for (final range in _selectedTextRanges(
        inputBlocks: blocks,
        useFieldCoordinates: true,
      ))
        if (range.coversWholeBlock) range.block.id,
    };
  }

  List<_SelectedTextRange> _selectedTextRanges({
    List<BusyBlock>? inputBlocks,
    bool includeEmptyRanges = false,
    bool useFieldCoordinates = false,
  }) {
    final selection = _documentSelection;
    if (selection == null) return const [];
    final blocks =
        inputBlocks ?? _editableBlocks(_documentController.document.blocks);
    final anchorIndex = blocks.indexWhere(
      (block) => block.id == selection.anchor.blockId,
    );
    final extentIndex = blocks.indexWhere(
      (block) => block.id == selection.extent.blockId,
    );
    if (anchorIndex < 0 || extentIndex < 0) return const [];
    final forward =
        anchorIndex < extentIndex ||
        (anchorIndex == extentIndex &&
            selection.anchor.offset <= selection.extent.offset);
    final lower = math.min(anchorIndex, extentIndex);
    final upper = math.max(anchorIndex, extentIndex);
    final start = forward ? selection.anchor : selection.extent;
    final end = forward ? selection.extent : selection.anchor;
    final ranges = <_SelectedTextRange>[];
    for (var index = lower; index <= upper; index++) {
      final block = blocks[index];
      final fieldSource =
          useFieldCoordinates && busyMarkWysiwygBlockContainsMath(block)
          ? busyMarkWysiwygEditableText(block)
          : null;
      final length = fieldSource?.length ?? block.plainText.length;
      final from = index == lower ? start.offset.clamp(0, length) : 0;
      final range = _SelectedTextRange(
        block: block,
        start: from,
        end: index == upper ? end.offset.clamp(from, length) : length,
        sourceFieldText: fieldSource,
      );
      if (includeEmptyRanges || !range.isEmpty) ranges.add(range);
    }
    return ranges;
  }

  List<BusyBlock> _selectedBlocks() {
    final blocks = _editableBlocks(_documentController.document.blocks);
    final selectedIds = _selectedBlockIds(blocks);
    if (selectedIds.isEmpty) {
      return const [];
    }
    return [
      for (final block in blocks)
        if (selectedIds.contains(block.id)) block,
    ];
  }

  _DocumentTextPosition? _selectionAnchorForBlock(String fallbackBlockId) {
    final documentSelection = _documentSelection;
    if (documentSelection != null) {
      return documentSelection.anchor;
    }
    final controller = _textControllers[fallbackBlockId];
    final selection = controller?.selection;
    if (controller == null || selection == null || !selection.isValid) {
      return null;
    }
    return _DocumentTextPosition(
      blockId: fallbackBlockId,
      offset: selection.baseOffset.clamp(0, controller.text.length).toInt(),
    );
  }

  void _handleBlockPointerDown(String blockId, PointerDownEvent event) {
    if (event.buttons != kPrimaryMouseButton || _selectionPointer != null) {
      return;
    }
    _resetVerticalCaretMovement();
    _selectionGestureGeneration++;
    _selectionPointer = event.pointer;
    _pendingTextFocus = null;
    _pointerSelectionCellId = _tableCellIdAtGlobalPosition(event.position);
    final offset = _textOffsetAtGlobalPosition(blockId, event.position);
    if (HardwareKeyboard.instance.isShiftPressed) {
      final anchor = _selectionAnchorForBlock(_activeBlockId ?? blockId);
      if (anchor != null) {
        _pointerSelectionAnchor = anchor;
        _activeBlockId = blockId;
        setState(() {
          _documentSelection = _DocumentTextSelection(
            anchor: anchor,
            extent: _DocumentTextPosition(blockId: blockId, offset: offset),
          );
        });
        _preserveSelectionFocusCallbacks = 2;
        _collapseFieldSelections();
        _selectionFocusNode.requestFocus();
        return;
      }
    }
    _clearBlockSelection(releaseDrag: false);
    _collapseInactiveFieldSelections(blockId);
    _pointerSelectionAnchor = _DocumentTextPosition(
      blockId: blockId,
      offset: offset,
    );
  }

  void _handleDocumentSelectionContextPointerDown(PointerDownEvent event) {
    _cancelSessionRestore();
    _documentSelectionContextPointer = null;
    _documentSelectionContextSnapshot = null;
    if (event.buttons != kSecondaryMouseButton || !_hasBlockSelection) {
      return;
    }
    _documentSelectionContextPointer = event.pointer;
    _documentSelectionContextSnapshot = _documentSelection;
    _preserveSelectionFocusCallbacks = math.max(
      _preserveSelectionFocusCallbacks,
      2,
    );
  }

  void _handleDocumentSelectionContextPointerUp(PointerUpEvent event) {
    if (_documentSelectionContextPointer != event.pointer) {
      return;
    }
    final snapshot = _documentSelectionContextSnapshot;
    _documentSelectionContextPointer = null;
    _documentSelectionContextSnapshot = null;
    if (snapshot == null || snapshot != _documentSelection) {
      return;
    }
    unawaited(_showDocumentSelectionContextMenu(event.position, snapshot));
  }

  void _handleDocumentSelectionContextPointerCancel(PointerCancelEvent event) {
    _handleBlockPointerCancel(event);
    if (_documentSelectionContextPointer == event.pointer) {
      _documentSelectionContextPointer = null;
      _documentSelectionContextSnapshot = null;
    }
  }

  Future<void> _showDocumentSelectionContextMenu(
    Offset position,
    _DocumentTextSelection snapshot, {
    bool focusFirst = false,
  }) async {
    final target = _captureDialogTarget();
    _preserveSelectionFocusCallbacks = math.max(
      _preserveSelectionFocusCallbacks,
      4,
    );
    final selectionSpeech = _prepareReadAloudSelection();
    final pasteAvailability = await _readContextMenuPasteAvailability();
    final readAloud = await selectionSpeech;
    if (!mounted ||
        !_isDialogTargetCurrent(target) ||
        snapshot != _documentSelection) {
      return;
    }
    final commands =
        BusyMarkCommandRegistryScope.maybeOf(context) ??
        BusyMarkCommandCatalog.metadata;
    BusyMarkPopupMenuItem<_DocumentSelectionMenuAction> item(
      _DocumentSelectionMenuAction action,
      String commandId,
      IconData icon,
    ) {
      final command = commands[commandId]!;
      return BusyMarkPopupMenuItem(
        value: action,
        label: command.label(context),
        icon: icon,
        shortcut: command.shortcut?.label,
        gtkAccelerator: command.shortcut?.gtkAccelerator,
      );
    }

    final action = await showBusyMarkMenu<_DocumentSelectionMenuAction>(
      context: context,
      anchorPoint: position,
      focusFirst: focusFirst,
      width: BusyMarkSizes.editorContextMenuWidth,
      items: [
        item(
          _DocumentSelectionMenuAction.cut,
          BusyMarkCommandIds.textCut,
          BusyMarkGlyphs.cut,
        ),
        item(
          _DocumentSelectionMenuAction.copy,
          BusyMarkCommandIds.textCopy,
          BusyMarkGlyphs.copy,
        ),
        item(
          _DocumentSelectionMenuAction.copyPlainText,
          BusyMarkCommandIds.editorCopyPlainText,
          BusyMarkGlyphs.copy,
        ),
        if (pasteAvailability.normal)
          item(
            _DocumentSelectionMenuAction.paste,
            BusyMarkCommandIds.textPaste,
            BusyMarkGlyphs.paste,
          ),
        if (pasteAvailability.plainText)
          item(
            _DocumentSelectionMenuAction.pastePlainText,
            BusyMarkCommandIds.textPastePlainText,
            BusyMarkGlyphs.paste,
          ),
        item(
          _DocumentSelectionMenuAction.selectAll,
          BusyMarkCommandIds.textSelectAll,
          BusyMarkGlyphs.selectAll,
        ),
        if (widget.onAiEdit != null)
          item(
            _DocumentSelectionMenuAction.refineWithAi,
            BusyMarkCommandIds.editorRefineWithAi,
            BusyMarkGlyphs.ai,
          ),
        if (readAloud != null)
          item(
            _DocumentSelectionMenuAction.readAloud,
            BusyMarkCommandIds.readAloud,
            BusyMarkGlyphs.speaker,
          ),
        const PopupMenuDivider(height: BusyMarkSpacing.sm),
        item(
          _DocumentSelectionMenuAction.clipboardHistory,
          BusyMarkCommandIds.clipboardHistory,
          BusyMarkGlyphs.copy,
        ),
        item(
          _DocumentSelectionMenuAction.localHistory,
          BusyMarkCommandIds.localHistory,
          BusyMarkGlyphs.documentHistory,
        ),
      ],
    );
    if (!_isDialogTargetCurrent(target) ||
        action == null ||
        snapshot != _documentSelection) {
      return;
    }
    switch (action) {
      case _DocumentSelectionMenuAction.cut:
        _cutBlockSelection();
      case _DocumentSelectionMenuAction.copy:
        _copyBlockSelection();
      case _DocumentSelectionMenuAction.copyPlainText:
        _copyCurrentSelectionAsPlainText();
      case _DocumentSelectionMenuAction.paste:
        unawaited(_pasteFromSystemClipboard(BusyMarkPasteMode.normal));
      case _DocumentSelectionMenuAction.pastePlainText:
        unawaited(_pasteFromSystemClipboard(BusyMarkPasteMode.plainText));
      case _DocumentSelectionMenuAction.selectAll:
        _selectWholeDocumentText();
      case _DocumentSelectionMenuAction.refineWithAi:
        unawaited(_runAiEdit());
      case _DocumentSelectionMenuAction.readAloud:
        readAloud?.call();
      case _DocumentSelectionMenuAction.clipboardHistory:
        unawaited(commands.execute(BusyMarkCommandIds.clipboardHistory));
      case _DocumentSelectionMenuAction.localHistory:
        unawaited(commands.execute(BusyMarkCommandIds.localHistory));
    }
  }

  void _handleBlockPointerMove(PointerMoveEvent event) {
    if (event.pointer != _selectionPointer ||
        _pointerSelectionAnchor == null ||
        event.buttons != kPrimaryMouseButton) {
      return;
    }
    _updateBlockSelectionDrag(event.position);
  }

  bool _updateBlockSelectionDrag(Offset position) {
    final anchor = _pointerSelectionAnchor;
    if (anchor == null) {
      return false;
    }
    final targetBlockId = _blockIdAtGlobalPosition(position);
    if (targetBlockId == null) {
      return false;
    }
    final crossesTableCells =
        _pointerSelectionCellId != null &&
        _tableCellIdAtGlobalPosition(position) != _pointerSelectionCellId;
    if (targetBlockId == anchor.blockId &&
        _documentSelection == null &&
        !crossesTableCells) {
      return false;
    }
    final endOffset = _textOffsetAtGlobalPosition(targetBlockId, position);
    final nextSelection = _DocumentTextSelection(
      anchor: anchor,
      extent: _DocumentTextPosition(blockId: targetBlockId, offset: endOffset),
    );
    if (_documentSelection == nextSelection) {
      return false;
    }
    setState(() {
      _documentSelection = nextSelection;
    });
    _collapseFieldSelections();
    _selectionFocusNode.requestFocus();
    return true;
  }

  void _handleBlockPointerUp(PointerUpEvent event) {
    if (event.pointer != _selectionPointer) return;
    _updateBlockSelectionDrag(event.position);
    final focusCallbacks = _preserveSelectionFocusCallbacks;
    _releaseSelectionDrag();
    if (_collapseEmptyDocumentSelection()) return;
    if (_hasBlockSelection) {
      // The field's tap callback is dispatched after pointer-up. Preserve a
      // Shift-click range through that callback, then release the tap guard.
      _preserveSelectionFocusCallbacks = focusCallbacks;
      _scheduleDocumentSelectionExtentFocus();
    }
  }

  void _handleBlockPointerCancel(PointerCancelEvent event) {
    if (event.pointer != _selectionPointer) return;
    // Cancellation preserves the last valid endpoint; its position is not a
    // selection update.
    _releaseSelectionDrag();
    if (!_collapseEmptyDocumentSelection()) {
      _scheduleDocumentSelectionExtentFocus();
    }
  }

  void _scheduleDocumentSelectionExtentFocus() {
    _cancelSelectionExtentFocus?.call();
    final selection = _documentSelection;
    if (selection == null) return;
    final manager = FocusManager.instance;
    manager.applyFocusChangesIfNeeded();
    final inactive =
        WidgetsBinding.instance.lifecycleState != null &&
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed;
    final owner = inactive && manager.primaryFocus == manager.rootScope
        ? _lastNonRootFocus
        : manager.primaryFocus;
    final ownerContext = owner?.context;
    final editorOwnsFocus =
        ownerContext?.mounted == true &&
        identical(
          ownerContext!.findAncestorStateOfType<BusyMarkWysiwygEditorState>(),
          this,
        );
    if (!editorOwnsFocus && (inactive || !_mayRestoreEditingFocus())) {
      _preserveSelectionFocusCallbacks = 0;
      return;
    }
    final gesture = _selectionGestureGeneration;
    final generation = _documentGeneration;
    final documentId = _documentId;
    final navigation = widget.scrollRequest;
    var canceled = false;
    var framePending = false;
    final extentNode = _focusNodes[selection.extent.blockId];
    final releaseTarget = extentNode == null
        ? null
        : BusyMarkEditorFocusRestoration.retainPendingTarget(extentNode);
    bool isCurrent() =>
        mounted &&
        !canceled &&
        gesture == _selectionGestureGeneration &&
        generation == _documentGeneration &&
        documentId == _documentId &&
        navigation == widget.scrollRequest &&
        identical(selection, _documentSelection);
    bool owns(FocusNode? current) =>
        current == owner ||
        current == _selectionFocusNode ||
        current == _focusNodes[selection.extent.blockId] ||
        current ==
            GlobalObjectKey<_DocumentSelectionTextInputState>(
              selection,
            ).currentState?._focusNode;
    void cancel() {
      if (canceled) return;
      canceled = true;
      _retrySelectionExtentFocus = null;
      _cancelSelectionExtentFocus = null;
      releaseTarget?.call();
    }

    void schedule() {
      if (!isCurrent()) {
        cancel();
        return;
      }
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      if (lifecycle != null && lifecycle != AppLifecycleState.resumed) {
        // Keep the handoff only while the desktop has suspended its owner.
        // FocusManager's real restoration wakes it; no timer/frame retry does.
        if (manager.primaryFocus != manager.rootScope &&
            !owns(manager.primaryFocus)) {
          cancel();
        }
        return;
      }
      if (!owns(manager.primaryFocus) || !_mayRestoreEditingFocus()) {
        cancel();
        return;
      }
      if (framePending) return;
      framePending = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        framePending = false;
        if (!isCurrent()) {
          cancel();
          return;
        }
        final lifecycle = WidgetsBinding.instance.lifecycleState;
        if (lifecycle != null && lifecycle != AppLifecycleState.resumed) return;
        manager.applyFocusChangesIfNeeded();
        if (!isCurrent() ||
            !owns(manager.primaryFocus) ||
            !_mayRestoreEditingFocus()) {
          cancel();
          return;
        }
        cancel();
        _focusDocumentSelectionExtent();
        _preserveSelectionFocusCallbacks = 0;
      });
      WidgetsBinding.instance.scheduleFrame();
    }

    _cancelSelectionExtentFocus = cancel;
    _retrySelectionExtentFocus = schedule;
    schedule();
  }

  void _handleSelectionFocusOwnerChanged() {
    final owner = FocusManager.instance.primaryFocus;
    if (owner != null && owner != FocusManager.instance.rootScope) {
      // Root focus during inactivity is not evidence of editor ownership.
      _lastNonRootFocus = owner;
    }
    _retrySelectionExtentFocus?.call();
  }

  bool _collapseEmptyDocumentSelection() {
    final ranges = _selectedTextRanges(
      includeEmptyRanges: true,
      useFieldCoordinates: true,
    );
    if (ranges.length != 1 || !ranges.single.isEmpty) return false;
    _applyKeyboardSelection(_documentSelection!);
    return true;
  }

  void _releaseSelectionDrag({bool rebuild = true}) {
    _cancelSelectionExtentFocus?.call();
    final active = _selectionPointer != null;
    _selectionPointer = null;
    _pointerSelectionAnchor = null;
    _pointerSelectionCellId = null;
    _preserveSelectionFocusCallbacks = 0;
    _selectionGestureGeneration++;
    if (active && rebuild && mounted) setState(() {});
  }

  String? _blockIdAtGlobalPosition(Offset position) {
    String? nearestBlockId;
    var nearestDistance = double.infinity;
    for (final entry in _blockKeys.entries) {
      final context = entry.value.currentContext;
      final renderObject = context?.findRenderObject();
      if (renderObject is! RenderBox || !renderObject.hasSize) {
        continue;
      }
      final topLeft = renderObject.localToGlobal(Offset.zero);
      final rect = topLeft & renderObject.size;
      if (position.dy >= rect.top && position.dy <= rect.bottom) {
        return entry.key;
      }
      final distance = position.dy < rect.top
          ? rect.top - position.dy
          : position.dy - rect.bottom;
      if (distance < nearestDistance) {
        nearestDistance = distance;
        nearestBlockId = entry.key;
      }
    }
    return nearestDistance <= 80 ? nearestBlockId : null;
  }

  String? _tableCellIdAtGlobalPosition(Offset position) {
    for (final entry in _tableCellKeys.entries) {
      final render = entry.value.currentContext?.findRenderObject();
      if (render is RenderBox &&
          render.hasSize &&
          (render.localToGlobal(Offset.zero) & render.size).contains(
            position,
          )) {
        return entry.key;
      }
    }
    return null;
  }

  void _collapseInactiveFieldSelections(String activeBlockId) {
    _collapseFieldSelections(exceptBlockId: activeBlockId);
  }

  void _collapseFieldSelections({String? exceptBlockId}) {
    for (final entry in <String, TextEditingController>{
      ..._textControllers,
      ..._tableCellControllers,
    }.entries) {
      if (entry.key == exceptBlockId) {
        continue;
      }
      final controller = entry.value;
      if (!controller.selection.isValid) {
        continue;
      }
      final offset = controller.selection.extentOffset
          .clamp(0, controller.text.length)
          .toInt();
      controller.selection = TextSelection.collapsed(offset: offset);
    }
  }

  void _clearBlockSelection({
    bool collapseFields = true,
    bool releaseDrag = true,
  }) {
    if (!_hasBlockSelection) {
      _documentSelection = null;
      return;
    }
    if (releaseDrag) _releaseSelectionDrag(rebuild: false);
    setState(() {
      _documentSelection = null;
    });
    if (collapseFields) {
      _collapseFieldSelections();
    }
  }

  void _selectAllForActiveBlock() {
    if (_hasBlockSelection) {
      _selectWholeDocumentText();
      return;
    }
    final target = _activeTextTarget();
    if (target == null) {
      final blocks = _focusableBlocks();
      if (blocks.isEmpty) {
        _selectWholeDocumentText();
      } else {
        _selectAllForBlock(blocks.first.id);
      }
      return;
    }
    if (_activeCellId != null) {
      final selection = target.controller.selection;
      if (_cellSelectAllTarget == _activeCellId &&
          selection.isValid &&
          selection.start == 0 &&
          selection.end == target.controller.text.length) {
        _selectWholeDocumentText();
        return;
      }
      _clearBlockSelection();
      target.focusNode.requestFocus();
      target.controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: target.controller.text.length,
      );
      _cellSelectAllTarget = _activeCellId;
      return;
    }
    _selectAllForBlock(target.targetId);
  }

  void _selectAllForBlock(String blockId) {
    final controller = _textControllers[blockId];
    final focusNode = _focusNodes[blockId];
    if (controller == null || focusNode == null) {
      return;
    }
    _activeBlockId = blockId;
    if (_hasBlockSelection || _isWholeBlockSelected(blockId)) {
      _selectWholeDocumentText();
      return;
    }
    _clearBlockSelection();
    focusNode.requestFocus();
    controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: controller.text.length,
    );
  }

  bool _isWholeBlockSelected(String blockId) {
    if (_hasBlockSelection) {
      final ranges = _selectedTextRanges(useFieldCoordinates: true);
      return ranges.length == 1 &&
          ranges.single.block.id == blockId &&
          ranges.single.coversWholeBlock;
    }
    final controller = _textControllers[blockId];
    final selection = controller?.selection;
    if (controller == null || selection == null || !selection.isValid) {
      return false;
    }
    return math.min(selection.start, selection.end) == 0 &&
        math.max(selection.start, selection.end) == controller.text.length;
  }

  void _selectWholeDocumentText() {
    final blocks = _editableBlocks(_documentController.document.blocks);
    if (blocks.isEmpty) {
      return;
    }
    final first = blocks.first;
    final last = blocks.last;
    setState(() {
      _documentSelection = _DocumentTextSelection(
        anchor: _DocumentTextPosition(blockId: first.id, offset: 0),
        extent: _DocumentTextPosition(
          blockId: last.id,
          offset: busyMarkWysiwygEditableText(last).length,
        ),
      );
    });
    _collapseFieldSelections();
    _focusDocumentSelectionExtent();
  }

  void _focusDocumentSelectionExtent() {
    final selection = _documentSelection;
    final extent = selection?.extent;
    if (extent == null || !_mayRestoreEditingFocus()) {
      return;
    }
    final block = _documentController.blockById(extent.blockId);
    if (block == null) {
      return;
    }
    if (!_isFocusableTextBlock(block)) {
      _setActiveBlock(block.id);
      final input = GlobalObjectKey<_DocumentSelectionTextInputState>(
        selection!,
      ).currentState;
      // The same guarded handoff owns table input too; the child must not
      // request focus independently after a newer control/lifecycle change.
      if (input != null) {
        input._focusNode.requestFocus();
      } else {
        _selectionFocusNode.requestFocus();
        // Only a table mounts the auxiliary text input. Other non-editable
        // endpoints retain command focus without waiting for a missing field.
        if (block.kind == BusyBlockKind.table) {
          _scheduleDocumentSelectionExtentFocus();
        }
      }
      _scheduleSessionReport();
      return;
    }
    final controller = _textControllerFor(block);
    _activeBlockId = extent.blockId;
    _focusNodeFor(block).requestFocus();
    controller.selection = TextSelection.collapsed(
      offset: extent.offset.clamp(0, controller.text.length).toInt(),
      affinity: extent.affinity,
    );
    _collapseInactiveFieldSelections(extent.blockId);
  }

  bool _deleteBlockSelection([List<_SelectedTextRange>? capturedRanges]) {
    final ranges =
        capturedRanges ??
        _selectedTextRanges(
          includeEmptyRanges: true,
          useFieldCoordinates: true,
        );
    if (ranges.isEmpty) {
      return false;
    }
    final first = ranges.first;
    final last = ranges.last;
    if (ranges.length == 1 && first.isEmpty) {
      return false;
    }
    _reportLiveHistorySession();
    final result = _documentController.deleteTextSelection(
      firstBlockId: first.block.id,
      firstStartOffset: first.start,
      firstFieldSource: first.sourceFieldText,
      lastBlockId: last.block.id,
      lastEndOffset: last.end,
      lastFieldSource: last.sourceFieldText,
      removedBlockIds: ranges.map((range) => range.block.id),
      returnFieldOffset: true,
    );
    if (result == null) {
      return false;
    }
    _clearBlockSelection(collapseFields: false);
    _emitMarkdown();
    _focusBlockAfterFrame(result.blockId, offset: result.offset);
    return true;
  }

  bool _replaceDocumentSelectionWithText(
    String replacementText, {
    _WysiwygTextEditOrigin origin = _WysiwygTextEditOrigin.userTyping,
  }) {
    final ranges = _selectedTextRanges(
      includeEmptyRanges: true,
      useFieldCoordinates: true,
    );
    if (ranges.isEmpty) {
      return false;
    }
    final first = ranges.first;
    final last = ranges.last;
    if (ranges.length == 1 && first.isEmpty) {
      return false;
    }
    final normalizedReplacement = replacementText
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n');
    final firstTextOffset = first.sourceFieldText == null
        ? first.start
        : busyMarkWysiwygTextOffsetForSourceOffset(first.block, first.start);
    final activeInlineKinds = _activeInlineKindsAt(
      first.block.id,
      firstTextOffset,
    );
    _reportLiveHistorySession();
    final result = _documentController.replaceTextSelectionWithText(
      firstBlockId: first.block.id,
      firstStartOffset: first.start,
      firstFieldSource: first.sourceFieldText,
      lastBlockId: last.block.id,
      lastEndOffset: last.end,
      lastFieldSource: last.sourceFieldText,
      removedBlockIds: ranges.map((range) => range.block.id),
      replacementText: normalizedReplacement,
      activeInlineKinds: activeInlineKinds,
      preserveTextWhitespace: origin == _WysiwygTextEditOrigin.paste,
      replacementScope: BusyWysiwygReplacementScope.documentRange,
    );
    if (result == null) {
      return false;
    }
    if (origin == _WysiwygTextEditOrigin.paste) {
      _continuousTextEdit = null;
    }
    if (_documentController.blockText(result.blockId).isEmpty) {
      _setPendingInlineKinds(result.blockId, activeInlineKinds);
    }
    _clearBlockSelection(collapseFields: false);
    if (!_emitMarkdown()) return false;
    _focusBlockAfterFrame(result.blockId, offset: result.offset);
    return true;
  }

  bool _replaceDocumentSelectionWithStyledBlocks(
    List<BusyWysiwygStyledBlock> blocks,
  ) {
    if (blocks.isEmpty) {
      return false;
    }
    final ranges = _selectedTextRanges(
      includeEmptyRanges: true,
      useFieldCoordinates: true,
    );
    if (ranges.isEmpty) {
      return false;
    }
    final first = ranges.first;
    final last = ranges.last;
    if (ranges.length == 1 && first.isEmpty) {
      return false;
    }
    _reportLiveHistorySession();
    final result = _documentController.replaceTextSelectionWithStyledBlocks(
      firstBlockId: first.block.id,
      firstStartOffset: first.start,
      firstFieldSource: first.sourceFieldText,
      lastBlockId: last.block.id,
      lastEndOffset: last.end,
      lastFieldSource: last.sourceFieldText,
      removedBlockIds: ranges.map((range) => range.block.id),
      blocks: blocks,
      replacementScope: BusyWysiwygReplacementScope.documentRange,
    );
    if (result == null) {
      return false;
    }
    _continuousTextEdit = null;
    _clearBlockSelection(collapseFields: false);
    if (!_emitMarkdown()) return false;
    _focusBlockAfterFrame(result.blockId, offset: result.offset);
    return true;
  }

  void _copyBlockSelection() {
    _copyCurrentSelection();
  }

  bool _cutBlockSelection() {
    return _cutCurrentSelection();
  }

  bool _copyCurrentSelection() => _copyOrCutSelection(cut: false);

  bool _copyCurrentSelectionAsPlainText() {
    final documentSelection = _hasBlockSelection;
    final allRanges = documentSelection
        ? _selectedTextRanges(
            includeEmptyRanges: true,
            useFieldCoordinates: true,
          )
        : _currentSelectionRanges();
    if (allRanges.isEmpty) return false;
    final ranges = documentSelection
        ? _withoutEmptySelectionEndpoints(allRanges)
        : allRanges.where((range) => range.start != range.end).toList();
    if (ranges.isEmpty) return false;
    final text = ranges.map(_copyTextForRange).join('\n\n');
    if (text.isEmpty) return false;
    unawaited(_writePlainClipboard(text));
    return true;
  }

  bool _cutCurrentSelection() => _copyOrCutSelection(cut: true);

  bool _copyOrCutSelection({required bool cut}) {
    final documentSelection = _hasBlockSelection;
    final allRanges = documentSelection
        ? _selectedTextRanges(
            includeEmptyRanges: true,
            useFieldCoordinates: true,
          )
        : _currentSelectionRanges();
    if (allRanges.isEmpty) return false;
    final ranges = documentSelection
        ? _withoutEmptySelectionEndpoints(allRanges)
        : allRanges.where((range) => range.start != range.end).toList();
    if (ranges.isEmpty) return false;
    final target = _captureClipboardTarget();
    void finishCut() {
      if (!cut || !_isClipboardTargetCurrent(target)) return;
      if (documentSelection) {
        _deleteBlockSelection(ranges);
      } else {
        _deleteActiveTextSelection(ranges.single);
      }
    }

    // A source slice can contain incomplete Markdown syntax. Publish the
    // selected characters without interpreting source offsets as inline offsets.
    final selectedSource = documentSelection
        ? null
        : ranges.single.selectedSourceText;
    if (selectedSource case final source?) {
      unawaited(_writePlainClipboard(source, onWritten: finishCut));
      return true;
    }
    final blocks = _clipboardBlocksForRanges(ranges);
    final fragment = WysiwygClipboardFragment(
      mode: _documentController.document.mode,
      sourcePath: _documentController.document.filePath,
      blocks: blocks,
    );
    final text = ranges.map(_copyTextForRange).join('\n\n');
    unawaited(
      _writeClipboardSelection(
        fragment: fragment,
        text: text,
        onWritten: finishCut,
      ),
    );
    return true;
  }

  Future<void> _writePlainClipboard(
    String text, {
    VoidCallback? onWritten,
  }) async {
    final origin = _clipboardOrigin;
    final success = await _clipboard.write(
      RichClipboardData(text: text, sourceText: text, origin: origin),
    );
    if (!mounted) return;
    if (success) {
      widget.onClipboardCaptured?.call(
        BusyMarkClipboardCapture(
          kind: BusyMarkClipboardContentKind.text,
          text: text,
          sourceText: text,
          origin: origin,
        ),
      );
      onWritten?.call();
      return;
    }
    BusyMarkToastOverlay.show(
      context,
      message: context.l10n.clipboardCopyFailed,
    );
  }

  Future<void> _writeClipboardSelection({
    required WysiwygClipboardFragment fragment,
    required String text,
    required VoidCallback onWritten,
  }) async {
    final origin = _clipboardOrigin;
    final clipboard = _clipboard;
    var success = false;
    String? html;
    String? encodedFragment;
    final retainedMedia = await _captureClipboardMedia(fragment);
    if (!mounted) return;
    fragment = WysiwygClipboardFragment(
      mode: fragment.mode,
      sourcePath: fragment.sourcePath,
      blocks: fragment.blocks,
      mediaPaths: retainedMedia.paths,
    );
    try {
      try {
        html = const WysiwygClipboardHtml().encode(fragment);
      } on FormatException {
        // Large selections can still transfer their native structure and text.
      }
      encodedFragment = fragment.encode();
      success = await clipboard.write(
        RichClipboardData(
          text: text,
          html: html,
          sourceText: fragment.markdown,
          richFragment: encodedFragment,
          origin: origin,
          mediaBytes: retainedMedia.bytes,
          mediaComplete: retainedMedia.complete,
        ),
      );
    } on FormatException {
      success = false;
    }
    if (!mounted) return;
    if (success) {
      widget.onClipboardCaptured?.call(
        BusyMarkClipboardCapture(
          kind: BusyMarkClipboardContentKind.richText,
          text: text,
          sourceText: fragment.markdown,
          html: html,
          richFragment: encodedFragment,
          origin: origin,
          mediaBytes: retainedMedia.bytes,
          mediaComplete: retainedMedia.complete,
        ),
      );
      if (retainedMedia.complete) onWritten();
    } else {
      BusyMarkToastOverlay.show(
        context,
        message: context.l10n.clipboardCopyFailed,
      );
    }
  }

  BusyMarkClipboardOrigin get _clipboardOrigin => BusyMarkClipboardOrigin(
    documentId: _documentId,
    documentName: p.basename(_documentController.document.filePath).isEmpty
        ? _documentId
        : p.basename(_documentController.document.filePath),
    documentPath: _documentController.document.filePath.isEmpty
        ? null
        : _documentController.document.filePath,
  );

  Future<ClipboardPasteResult> _pasteHistoryPayload(
    BusyMarkClipboardPayload payload, {
    required BusyMarkPasteMode mode,
  }) async {
    if (_clipboardReadOnly) return ClipboardPasteResult.unavailable;
    if (_hasActiveClipboardComposition) {
      return ClipboardPasteResult.staleTarget;
    }
    final onCaptured = widget.onClipboardCaptured;
    final captured = _captureClipboardTarget();
    if (!_isClipboardTargetCurrent(captured)) {
      return ClipboardPasteResult.staleTarget;
    }
    final outcome = await _pasteClipboardSnapshot(
      BusyMarkClipboardSnapshot.fromPayload(payload),
      mode: mode,
      target: captured,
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

  Future<({WysiwygClipboardFragment fragment, List<IngestedAsset> assets})?>
  _prepareRetainedClipboardMedia(
    WysiwygClipboardFragment fragment,
    BusyMarkClipboardSnapshot snapshot,
    _ClipboardTarget target,
    AssetIngestionService service,
  ) async {
    final destinations = <String, String>{};
    final publishedAudio = <String, String>{};
    final assets = <IngestedAsset>[];
    final audio = fragment.audioReferences;
    final media = DocumentMediaScope.of(context);
    final access =
        DocumentAudioScope.fileAccessOf(context) ?? AudioFileAccess();
    final document = _documentController.document.filePath;
    final request = _assetIngestionRequest;
    final trustedPaths =
        snapshot.sessionOwned && p.isAbsolute(fragment.sourcePath);
    try {
      for (final entry in fragment.mediaPaths.entries) {
        if (!mounted || !_isClipboardTargetCurrent(target)) {
          await service.rollbackAll(assets);
          return null;
        }
        final bytes = snapshot.mediaBytes[entry.key];
        final resource = audio.contains(entry.key)
            ? busyMarkAudioResourcePath(entry.key)
            : null;
        if (publishedAudio[resource] case final reference?) {
          destinations[entry.key] = reference;
          continue;
        }
        final source = trustedPaths && p.isAbsolute(entry.value)
            ? entry.value
            : null;
        if (resource != null && media == null) {
          final reference = await prepareClipboardAudioReference(
            context,
            access: access,
            documentPath: document,
            sourcePath: source,
            fileName: p.basename(entry.value),
            bytes: bytes,
            isCurrent: () => _isClipboardTargetCurrent(target),
          );
          if (reference == null) {
            await service.rollbackAll(assets);
            return null;
          }
          destinations[entry.key] = publishedAudio[resource] = reference;
          continue;
        }
        final IngestedAsset asset;
        if (resource != null && bytes == null && source != null) {
          final canonical = await File(source).resolveSymbolicLinks();
          if (!p.equals(canonical, source) ||
              !_isClipboardTargetCurrent(target)) {
            await service.rollbackAll(assets);
            return null;
          }
          asset = await service.ingestAudioFile(
            sourcePath: source,
            request: request,
            origin: AssetIngestionOrigin.clipboardImageFile,
          );
        } else {
          if (bytes == null || bytes.isEmpty) {
            await service.rollbackAll(assets);
            return null;
          }
          final ingest = resource == null
              ? service.ingestMediaBytes
              : service.ingestAudioBytes;
          asset = await ingest(
            bytes: bytes,
            suggestedFileName: p.basename(entry.value),
            request: request,
            origin: AssetIngestionOrigin.clipboardImageFile,
          );
        }
        assets.add(asset);
        destinations[entry.key] = asset.markdownPath;
        if (resource != null) publishedAudio[resource] = asset.markdownPath;
      }
      return (
        fragment: fragment.rebase(
          _documentController.document.filePath,
          mediaDestinations: destinations,
        ),
        assets: List<IngestedAsset>.unmodifiable(assets),
      );
    } on AssetSaveRequiredException {
      await service.rollbackAll(assets);
      if (mounted) widget.onAssetSaveRequired?.call();
      return null;
    } on AssetIngestionException catch (error) {
      await service.rollbackAll(assets);
      if (mounted) {
        BusyMarkToastOverlay.show(
          context,
          message: error.message,
          priority: BusyMarkToastPriority.high,
        );
      }
      return null;
    } on FileSystemException {
      await service.rollbackAll(assets);
      return null;
    }
  }

  List<BusyWysiwygStyledBlock> _clipboardBlocksForRanges(
    List<_SelectedTextRange> ranges,
  ) {
    final selected = {for (final range in ranges) range.block.id: range};
    final editable = _editableBlocks(
      _documentController.document.blocks,
    ).map((block) => block.id).toSet();
    final included = <String>{};
    final containers = <String, BusyBlock>{};
    void preserveQuotes(List<BusyBlock> blocks) {
      for (final block in blocks) {
        if (_isStructuralBlockquote(block)) {
          final descendants = _editableBlocks(block.children);
          if (descendants.isNotEmpty &&
              descendants.every(
                (child) => selected[child.id]?.coversWholeBlock == true,
              )) {
            for (final child in descendants) {
              containers.putIfAbsent(child.id, () => block);
            }
          }
        }
        preserveQuotes(block.children);
      }
    }

    preserveQuotes(_documentController.document.blocks);
    BusyBlock? snapshot(BusyBlock block) {
      final range = selected[block.id];
      if (editable.contains(block.id) && range == null) return null;
      included.add(block.id);
      if (range != null && !range.coversWholeBlock) {
        return busyMarkWysiwygClipboardBlock(_styledBlockForRange(range));
      }
      return busyMarkWysiwygImmutableBlockSnapshot(
        block.copyWith(
          children: [
            for (final child in block.children)
              if (snapshot(child) case final copied?) copied,
          ],
        ),
      );
    }

    final result = <BusyWysiwygStyledBlock>[];
    for (final range in ranges) {
      if (included.contains(range.block.id)) continue;
      final block = containers[range.block.id] ?? range.block;
      if (range.coversWholeBlock) {
        final copied = snapshot(block)!;
        result.add(
          BusyWysiwygStyledBlock(
            kind: copied.kind,
            text: copied.plainText,
            ranges: busyInlineStyleRanges(copied.inlines),
            attributes: copied.attributes,
            completeBlock: copied,
          ),
        );
      } else {
        result.add(_styledBlockForRange(range));
      }
    }
    return result;
  }

  Future<
    ({Map<String, String> paths, Map<String, Uint8List> bytes, bool complete})
  >
  _captureClipboardMedia(WysiwygClipboardFragment fragment) async {
    final audio = fragment.audioReferences;
    final references = {...audio};

    void inline(BusyInline value) {
      if (value.kind == BusyInlineKind.image && value.destination != null) {
        references.add(value.destination!);
      }
      value.children.forEach(inline);
    }

    void block(BusyBlock value) {
      final mediaAttributes = switch (value.kind) {
        BusyBlockKind.video => busyMarkVideoMediaAttributes,
        BusyBlockKind.image => const {'src'},
        _ => const <String>{},
      };
      for (final name in mediaAttributes) {
        if (value.attributes[name] case final reference?) {
          references.add(reference);
        }
      }
      value.inlines.forEach(inline);
      value.children.forEach(block);
    }

    fragment.documentBlocks.forEach(block);
    final media = DocumentMediaScope.of(context);
    final audioAccess = DocumentAudioScope.fileAccessOf(context);
    final workspaceRoot = widget.workspaceRoot;
    final writersideRoot = widget.writersideRoot;
    final imagesDir = widget.imagesDir;
    final paths = <String, String>{};
    final bytes = <String, Uint8List>{};
    final localMedia = LocalMediaIndex(maxEntries: 1000);
    final resolvedResources = <String, String?>{};
    var remaining = maxRichClipboardOwnershipBytes;
    var complete = true;
    var examined = 0;
    for (final value in references) {
      final uri = Uri.tryParse(value);
      if (uri?.hasAuthority == true ||
          uri?.scheme == 'http' ||
          uri?.scheme == 'https') {
        continue;
      }
      if (media == null && uri?.hasScheme == true) continue;
      if (examined++ == maxClipboardFragmentMediaPaths) {
        complete = false;
        break;
      }
      try {
        final isAudio = audio.contains(value);
        final resource = isAudio ? busyMarkAudioResourcePath(value) : value;
        if (!resolvedResources.containsKey(resource)) {
          resolvedResources[resource] = media != null
              ? await media.resolve(resource)
              : isAudio
              ? await resolveDocumentAudioPath(
                  resource,
                  documentPath: fragment.sourcePath,
                  access: audioAccess,
                  rootPath:
                      workspaceRoot ??
                      writersideRoot ??
                      p.dirname(fragment.sourcePath),
                )
              : await localMedia.resolve(
                  activeFilePath: fragment.sourcePath,
                  destination: value,
                  workspaceRoot: workspaceRoot,
                  writersideRoot: writersideRoot,
                  imagesDir: imagesDir,
                );
        }
        final path = resolvedResources[resource];
        if (path == null) {
          if (media != null || isAudio) complete = false;
          continue;
        }
        final file = File(path);
        if (isAudio &&
            media == null &&
            await AudioAssetFormat.inspectReference(file) == null) {
          complete = false;
          continue;
        }
        final length = await file.length();
        if (isAudio && media == null && length > 0) {
          paths[value] = path;
          if (length > remaining) continue;
        }
        if (length <= 0 || length > remaining) {
          complete = false;
          continue;
        }
        final handle = await file.open();
        try {
          final retained = await handle.read(length + 1);
          if (retained.length != length) {
            complete = false;
            continue;
          }
          paths[value] = path;
          bytes[value] = retained;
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
    return (paths: paths, bytes: bytes, complete: complete);
  }

  bool _hasActiveComposition(TextEditingController controller) {
    return _hasComposingValue(controller.value);
  }

  bool _hasComposingValue(TextEditingValue value) {
    final composing = value.composing;
    return composing.isValid &&
        composing.isNormalized &&
        !composing.isCollapsed &&
        composing.end <= value.text.length;
  }

  bool get _hasDocumentInputComposition =>
      _documentSelection != null &&
      identical(_documentInputSelection, _documentSelection) &&
      _hasComposingValue(_documentInputValue);

  bool get _hasActiveClipboardComposition {
    if (_hasDocumentInputComposition) {
      return true;
    }
    final targetIds = <String>{
      if (_activeBlockId case final id?) id,
      if (_activeCellId case final id?) id,
      if (_documentSelection?.anchor.blockId case final id?) id,
      if (_documentSelection?.extent.blockId case final id?) id,
    };
    for (final id in targetIds) {
      final controller = _tableCellControllers[id] ?? _textControllers[id];
      if (controller != null && _hasActiveComposition(controller)) {
        return true;
      }
    }
    return false;
  }

  _ClipboardTarget _captureClipboardTarget() {
    final textTarget = _activeTextTarget();
    return _ClipboardTarget(
      document: _captureDialogTarget(),
      documentId: _documentId,
      activeBlockId: _activeBlockId,
      activeCellId: _activeCellId,
      selection: _documentSelection,
      textSelection: textTarget?.controller.selection,
      composing: textTarget?.controller.value.composing,
    );
  }

  bool _isClipboardTargetCurrent(_ClipboardTarget target) =>
      !_clipboardReadOnly &&
      _isDialogTargetCurrent(target.document) &&
      target.documentId == _documentId &&
      target.activeBlockId == _activeBlockId &&
      target.activeCellId == _activeCellId &&
      target.selection == _documentSelection &&
      target.textSelection == _activeTextTarget()?.controller.selection &&
      target.composing == _activeTextTarget()?.controller.value.composing &&
      !_hasActiveClipboardComposition;

  List<_SelectedTextRange> _withoutEmptySelectionEndpoints(
    List<_SelectedTextRange> ranges,
  ) {
    var start = 0;
    var end = ranges.length;
    while (start < end && ranges[start].isEmpty) {
      start++;
    }
    while (end > start && ranges[end - 1].isEmpty) {
      end--;
    }
    return ranges.sublist(start, end);
  }

  List<_SelectedTextRange> _currentSelectionRanges() {
    final selectedRanges = _selectedTextRanges();
    if (selectedRanges.isNotEmpty) {
      return selectedRanges;
    }
    final activeRange = _activeTextSelectionRange();
    return activeRange == null ? const [] : [activeRange];
  }

  _SelectedTextRange? _activeTextSelectionRange() {
    final target = _activeTextTarget();
    if (target == null ||
        !target.controller.selection.isValid ||
        target.controller.selection.isCollapsed) {
      return null;
    }
    final block = target.block;
    final controller = target.controller;
    final selection = controller.selection;
    final start = math
        .min(selection.start, selection.end)
        .clamp(0, controller.text.length)
        .toInt();
    final end = math
        .max(selection.start, selection.end)
        .clamp(start, controller.text.length)
        .toInt();
    if (end <= start) {
      return null;
    }
    return _SelectedTextRange(
      block: block,
      start: start,
      end: end,
      sourceFieldText: busyMarkWysiwygBlockContainsMath(block)
          ? controller.text
          : null,
    );
  }

  BusyWysiwygStyledBlock _styledBlockForRange(_SelectedTextRange range) {
    if (range.selectedSourceText case final source?) {
      final inlines = const MarkdownParser().parseInlineFragment(
        source: source,
        mode: _documentController.document.mode,
      );
      // Reuse the parsed semantics only if the source slice stands on its own.
      final stable =
          const BusyMarkMarkdownSerializer().serializeInlineFragment(inlines) ==
          source;
      final block = BusyBlock(
        id: 'clipboard-source-slice',
        kind: BusyBlockKind.paragraph,
        inlines: stable
            ? inlines
            : [BusyInline(kind: BusyInlineKind.text, text: source)],
        dirty: true,
      );
      return BusyWysiwygStyledBlock(
        kind: block.kind,
        text: block.plainText,
        ranges: const [],
        completeBlock: block,
      );
    }
    final text = range.block.plainText;
    final start = range.start.clamp(0, text.length).toInt();
    final end = range.end.clamp(start, text.length).toInt();
    return BusyWysiwygStyledBlock(
      kind: range.coversWholeBlock ? range.block.kind : BusyBlockKind.paragraph,
      text: text.substring(start, end),
      ranges: _inlineRangesForSlice(
        busyInlineStyleRanges(range.block.inlines),
        start,
        end,
      ),
      attributes: range.coversWholeBlock ? range.block.attributes : const {},
      completeBlock: range.coversWholeBlock
          ? busyMarkWysiwygImmutableBlockSnapshot(range.block)
          : BusyBlock(
              id: 'clipboard-slice',
              kind: BusyBlockKind.paragraph,
              inlines: busyMarkWysiwygClipboardInlineSlice(
                range.block.inlines,
                start,
                end,
              ),
              dirty: true,
            ),
    );
  }

  bool _deleteActiveTextSelection(_SelectedTextRange range) {
    final blockId = range.block.id;
    final controller =
        _tableCellControllers[blockId] ?? _textControllers[blockId];
    if (controller == null) {
      return false;
    }
    final text = controller.text;
    final sourceFieldText = range.sourceFieldText;
    if (sourceFieldText != null && text != sourceFieldText) return false;
    final start = range.start.clamp(0, text.length).toInt();
    final end = range.end.clamp(start, text.length).toInt();
    if (end <= start) {
      return false;
    }
    _reportLiveHistorySession();
    final nextText = text.replaceRange(start, end, '');
    final cellEntry = _tableCellEntry(blockId);
    if (cellEntry != null) {
      _updateTableCellFromControllerText(
        cellEntry.table.id,
        blockId,
        nextText,
        replacedRange: (start: start, end: end),
      );
    } else if (sourceFieldText != null) {
      final destination = _documentController.updateMathSource(
        blockId,
        nextText,
        sourceCaretOffset: start,
      );
      if (destination == null) return false;
      _emitMarkdown();
      _focusBlockAfterFrame(destination.blockId, offset: destination.offset);
      return true;
    } else {
      _documentController.updateBlockText(
        blockId,
        nextText,
        replacedRange: (start: start, end: end),
      );
    }
    _emitMarkdown();
    _focusTextTargetAfterFrame(blockId, offset: start);
    return true;
  }

  String _copyTextForBlock(BusyBlock block) {
    final text = block.plainTextWithFallback.trimRight();
    return switch (block.kind) {
      BusyBlockKind.unorderedListItem => '• $text',
      BusyBlockKind.orderedListItem =>
        '${block.attributes['marker'] ?? '1.'} $text',
      BusyBlockKind.taskListItem =>
        '${block.attributes['task'] == 'true' ? '[x]' : '[ ]'} $text',
      BusyBlockKind.thematicBreak => '---',
      BusyBlockKind.image =>
        text.isNotEmpty
            ? text
            : (block.attributes['src'] ?? block.rawSource ?? ''),
      BusyBlockKind.video => block.attributes['src'] ?? block.rawSource ?? '',
      BusyBlockKind.htmlBlock when block.children.isNotEmpty =>
        block.children.map(_copyTextForHtmlChild).join('\n\n'),
      BusyBlockKind.table =>
        block.children
            .map((row) => row.children.map(_copyTextForHtmlChild).join('\t'))
            .join('\n'),
      _ => text.isNotEmpty ? text : (block.rawSource ?? ''),
    };
  }

  String _copyTextForHtmlChild(BusyBlock block) {
    if (block.kind == BusyBlockKind.htmlBlock ||
        block.kind == BusyBlockKind.table) {
      return _copyTextForBlock(block);
    }
    return [
      _copyTextForBlock(block),
      ...block.children.map(_copyTextForHtmlChild),
    ].where((text) => text.isNotEmpty).join('\n\n');
  }

  String _copyTextForRange(_SelectedTextRange range) {
    if (range.selectedSourceText case final source?) return source;
    if (range.coversWholeBlock) {
      return _copyTextForBlock(range.block);
    }
    final text = range.block.plainText;
    if (text.isEmpty) {
      return '';
    }
    return busyMarkWysiwygClipboardInlineSlice(
      range.block.inlines,
      range.start.clamp(0, text.length).toInt(),
      range.end.clamp(0, text.length).toInt(),
    ).map((inline) => inline.plainTextWithFallback).join();
  }

  List<BusyInlineStyleRange> _inlineRangesForSlice(
    List<BusyInlineStyleRange> ranges,
    int start,
    int end,
  ) {
    if (end <= start) {
      return const [];
    }
    return [
      for (final range in ranges)
        if (range.end > start && range.start < end)
          BusyInlineStyleRange(
            start: (range.start < start ? start : range.start) - start,
            end: (range.end > end ? end : range.end) - start,
            kind: range.kind,
            destination: range.destination,
            attributes: range.attributes,
          ),
    ];
  }

  int _textOffsetAtGlobalPosition(String blockId, Offset globalPosition) {
    final block = _documentController.blockById(blockId);
    final controller = _textControllers[blockId];
    if (block == null || controller == null || controller.text.isEmpty) {
      return 0;
    }
    final editable = _renderEditableForBlock(blockId);
    if (editable != null && editable.hasSize) {
      return controller
          .documentOffset(editable.getPositionForPoint(globalPosition).offset)
          .clamp(0, controller.text.length)
          .toInt();
    }
    final keyContext = _blockKeys[blockId]?.currentContext;
    final renderObject = keyContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      final selection = controller.selection;
      if (selection.isValid) {
        return selection.extentOffset.clamp(0, controller.text.length).toInt();
      }
      return 0;
    }
    final local = renderObject.globalToLocal(globalPosition);
    final outerPadding = busyMarkWysiwygOuterPadding(
      block,
      first: _isFirstRootBlock(block.id),
    );
    final contentPadding = busyMarkWysiwygTextLayoutInsets(block);
    final prefixWidth = busyMarkWysiwygPrefixExtent(block);
    final textDirection = busyMarkWysiwygBlockTextDirection(
      block,
      fallback: Directionality.of(context),
    );
    final maxWidth =
        (renderObject.size.width -
                prefixWidth -
                contentPadding.horizontal -
                outerPadding.horizontal)
            .clamp(1.0, double.infinity)
            .toDouble();
    final textLayoutWidth =
        (maxWidth - BusyMarkDocumentTextGeometry.editableLayoutInset)
            .clamp(1.0, double.infinity)
            .toDouble();
    final physicalLeftInset =
        outerPadding.left +
        contentPadding.left +
        (textDirection == TextDirection.ltr ? prefixWidth : 0.0);
    final textX = (local.dx - physicalLeftInset)
        .clamp(0.0, textLayoutWidth)
        .toDouble();
    final textY = (local.dy - outerPadding.top - contentPadding.top)
        .clamp(0.0, renderObject.size.height)
        .toDouble();
    final textPainter = TextPainter(
      text: controller.editableController.buildTextSpan(
        context: context,
        style: _textStyleForBlock(block),
        withComposing: false,
      ),
      textDirection: textDirection,
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    )..layout(maxWidth: textLayoutWidth);
    return controller
        .documentOffset(
          textPainter.getPositionForOffset(Offset(textX, textY)).offset,
        )
        .clamp(0, controller.text.length)
        .toInt();
  }

  TextStyle _textStyleForBlock(BusyBlock block) {
    final level = int.tryParse(block.attributes['level'] ?? '') ?? 0;
    return switch (block.kind) {
      BusyBlockKind.heading => busyMarkDocumentHeadingTextStyle(context, level),
      BusyBlockKind.codeBlock => busyMarkDocumentCodeTextStyle(context),
      _ => busyMarkDocumentBodyTextStyle(context),
    };
  }

  bool _isFirstRootBlock(String blockId) {
    final entries = _editorRenderEntries(_documentController.document.blocks);
    return entries.isNotEmpty &&
        entries.first.children == null &&
        entries.first.block.id == blockId;
  }
}

/// Supplies a real IME client while a complete table is the document extent.
/// Its preedit stays outside the document and only committed text replaces the
/// captured range. A new selection gets a new client and closes the old one.
class _DocumentSelectionTextInput extends StatefulWidget {
  const _DocumentSelectionTextInput({
    super.key,
    required this.onEditingValue,
    required this.onKeyEvent,
  });

  final bool Function(TextEditingValue) onEditingValue;
  final KeyEventResult Function(FocusNode, KeyEvent) onKeyEvent;

  @override
  State<_DocumentSelectionTextInput> createState() =>
      _DocumentSelectionTextInputState();
}

class _DocumentSelectionTextInputState
    extends State<_DocumentSelectionTextInput> {
  final _controller = TextEditingController();
  late final _focusNode = FocusNode(
    debugLabel: 'BusyMark WYSIWYG document selection input',
    onKeyEvent: (node, event) => widget.onKeyEvent(node, event),
  );
  bool _resetting = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleEditingValue);
  }

  void _handleEditingValue() {
    if (_resetting || widget.onEditingValue(_controller.value)) return;
    _resetting = true;
    _controller.value = TextEditingValue.empty;
    _resetting = false;
  }

  @override
  void dispose() {
    _controller.removeListener(_handleEditingValue);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EditableText(
    readOnly: DocumentReadOnlyScope.of(context),
    controller: _controller,
    focusNode: _focusNode,
    style: const TextStyle(
      fontSize: 1,
      color: BusyMarkLinuxPalette.transparent,
    ),
    cursorColor: BusyMarkLinuxPalette.transparent,
    backgroundCursorColor: BusyMarkLinuxPalette.transparent,
    showCursor: false,
    enableInteractiveSelection: false,
    maxLines: null,
    keyboardType: TextInputType.multiline,
  );
}

class _SelectedTextRange {
  const _SelectedTextRange({
    required this.block,
    required this.start,
    required this.end,
    this.sourceFieldText,
  });

  final BusyBlock block;
  final int start;
  final int end;
  // Active math fields edit Markdown source. Other ranges use semantic text.
  final String? sourceFieldText;

  String? get selectedSourceText => sourceFieldText?.substring(start, end);

  // Atomic document blocks can have content without any field-local offsets.
  bool get isEmpty =>
      start == end &&
      !(block.plainText.isEmpty && block.isAtomicSelectionBlock);

  bool get coversWholeBlock =>
      start <= 0 && end >= (sourceFieldText?.length ?? block.plainText.length);
}

class _WysiwygDialogTarget {
  const _WysiwygDialogTarget({
    required this.filePath,
    required this.generation,
  });

  final String filePath;
  final int generation;
}

class _DocumentTextPosition {
  const _DocumentTextPosition({
    required this.blockId,
    required this.offset,
    this.affinity = TextAffinity.downstream,
  });

  final String blockId;
  final int offset;
  final TextAffinity affinity;

  @override
  bool operator ==(Object other) {
    return other is _DocumentTextPosition &&
        other.blockId == blockId &&
        other.offset == offset &&
        other.affinity == affinity;
  }

  @override
  int get hashCode => Object.hash(blockId, offset, affinity);
}

class _DocumentTextSelection {
  const _DocumentTextSelection({required this.anchor, required this.extent});

  final _DocumentTextPosition anchor;
  final _DocumentTextPosition extent;

  @override
  bool operator ==(Object other) {
    return other is _DocumentTextSelection &&
        other.anchor == anchor &&
        other.extent == extent;
  }

  @override
  int get hashCode => Object.hash(anchor, extent);
}

class _OrderedDocumentSelection {
  const _OrderedDocumentSelection({required this.start, required this.end});

  final _DocumentTextPosition start;
  final _DocumentTextPosition end;
}

class _ClipboardTarget {
  const _ClipboardTarget({
    required this.document,
    required this.documentId,
    required this.activeBlockId,
    required this.activeCellId,
    required this.selection,
    required this.textSelection,
    required this.composing,
  });
  final _WysiwygDialogTarget document;
  final String documentId;
  final String? activeBlockId;
  final String? activeCellId;
  final _DocumentTextSelection? selection;
  final TextSelection? textSelection;
  final TextRange? composing;
}

class _WysiwygClipboardInsertionTarget
    implements
        BusyMarkClipboardInsertionTarget,
        BusyMarkClipboardInsertionCapabilities {
  const _WysiwygClipboardInsertionTarget(this.state);

  final BusyMarkWysiwygEditorState state;

  @override
  String get documentId => state._documentId;

  @override
  String get documentName {
    final path = state._documentController.document.filePath;
    return p.basename(path).isEmpty ? documentId : p.basename(path);
  }

  @override
  String? get documentPath {
    final path = state._documentController.document.filePath;
    return path.isEmpty ? null : path;
  }

  @override
  bool get editable =>
      state.mounted &&
      !state._clipboardReadOnly &&
      !state._hasActiveClipboardComposition;

  @override
  bool canPaste(
    BusyMarkClipboardPayload payload, {
    required BusyMarkPasteMode mode,
  }) {
    if (!editable) return false;
    final target = state._captureClipboardTarget();
    final snapshot = BusyMarkClipboardSnapshot.fromPayload(payload);
    final plan = const BusyMarkClipboardPasteResolver().resolve(
      snapshot: snapshot,
      mode: mode,
      destination: BusyMarkPasteDestination.editor,
      markdownMode: state._documentController.document.mode,
    );
    return plan.candidates.any(
      (candidate) =>
          state._canPrepareSystemPasteCandidate(snapshot, candidate, target),
    );
  }

  @override
  Future<ClipboardPasteResult> paste(
    BusyMarkClipboardPayload payload, {
    required BusyMarkPasteMode mode,
  }) => state._pasteHistoryPayload(payload, mode: mode);

  @override
  void requestEditorFocus() => state._requestEditorFocusAfterHistoryPaste();
}

class _PendingTextFocus {
  const _PendingTextFocus({required this.targetId, required this.offset});

  final String targetId;
  final int offset;
}

String _clipboardImageMimeType(String path) =>
    switch (p.extension(path).toLowerCase()) {
      '.jpg' || '.jpeg' => 'image/jpeg',
      '.gif' => 'image/gif',
      '.webp' => 'image/webp',
      '.bmp' => 'image/bmp',
      '.svg' => 'image/svg+xml',
      _ => 'image/png',
    };

enum _DocumentSelectionMenuAction {
  cut,
  copy,
  copyPlainText,
  paste,
  pastePlainText,
  selectAll,
  refineWithAi,
  readAloud,
  clipboardHistory,
  localHistory,
}

class _ContinuousTextEdit {
  const _ContinuousTextEdit({
    required this.targetId,
    required this.kind,
    required this.newText,
    required this.caret,
    required this.group,
  });

  final String targetId;
  final DocumentSimpleEditKind kind;
  final String newText;
  final int caret;
  final String group;
}

enum _WysiwygTextEditOrigin { userTyping, paste }

class _WysiwygSourceTarget {
  const _WysiwygSourceTarget({
    required this.block,
    required this.outerBlockId,
    required this.span,
    required this.visibleStart,
    required this.visibleEnd,
    this.cellId,
  });

  final BusyBlock block;
  final String outerBlockId;
  final String? cellId;
  final SourceSpan span;
  final int visibleStart;
  final int visibleEnd;
}

class _EditableBlockEntry {
  const _EditableBlockEntry({required this.block, required this.depth});

  final BusyBlock block;
  final int depth;
}

class _TableCellEntry {
  const _TableCellEntry({required this.table, required this.cell});

  final BusyBlock table;
  final BusyBlock cell;
}

class _EditorRenderEntry {
  const _EditorRenderEntry.block({
    required this.block,
    required this.depth,
    required this.listRunEnd,
  }) : children = null,
       collapsible = false;

  const _EditorRenderEntry.blockquote({
    required this.block,
    required this.depth,
    required this.children,
    this.collapsible = false,
  }) : listRunEnd = false;

  const _EditorRenderEntry.collapsible({
    required this.block,
    required this.depth,
    this.listRunEnd = false,
    this.children,
  }) : collapsible = true;

  final BusyBlock block;
  final int depth;
  final bool listRunEnd;
  final List<_EditorRenderEntry>? children;
  final bool collapsible;
}

class _FloatingWysiwygToolbar extends StatelessWidget {
  const _FloatingWysiwygToolbar({
    required this.placement,
    required this.direction,
    required this.visible,
    required this.maxWidth,
    required this.maxHeight,
    required this.onToggle,
    this.onPlacementChanged,
    this.onDirectionChanged,
    required this.child,
  });

  final EditorToolbarPlacement placement;
  final EditorToolbarDirection direction;
  final bool visible;
  final double maxWidth;
  final double maxHeight;
  final VoidCallback onToggle;
  final ValueChanged<EditorToolbarPlacement>? onPlacementChanged;
  final ValueChanged<EditorToolbarDirection>? onDirectionChanged;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final axis = direction._axis;
    final alignedEnd = axis == Axis.horizontal
        ? placement._isRight
        : !placement._isTop;
    final toolbar = visible
        ? Flexible(fit: FlexFit.loose, child: child)
        : const SizedBox.shrink();
    final configurable =
        onPlacementChanged != null || onDirectionChanged != null;
    final toggle = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onSecondaryTapUp: configurable
          ? (details) =>
                unawaited(_showSettingsMenu(context, details.globalPosition))
          : null,
      child: BusyMarkHeaderIconButton(
        tooltip: visible
            ? context.l10n.hideEditingButtons
            : context.l10n.showEditingButtons,
        icon: visible ? BusyMarkGlyphs.hide : BusyMarkGlyphs.edit,
        onPressed: onToggle,
        accented: true,
        foregroundColor: BusyMarkLinuxPalette.white,
      ),
    );
    final gap = visible
        ? SizedBox(
            width: axis == Axis.horizontal ? BusyMarkSpacing.xs : null,
            height: axis == Axis.vertical ? BusyMarkSpacing.xs : null,
          )
        : const SizedBox.shrink();
    final toolbarChildren = alignedEnd
        ? [toolbar, gap, toggle]
        : [toggle, gap, toolbar];
    return Positioned(
      top: placement._isTop ? BusyMarkSpacing.sm : null,
      bottom: placement._isTop ? null : BusyMarkSpacing.sm,
      left: placement._isRight ? null : BusyMarkSpacing.sm,
      right: placement._isRight ? BusyMarkSpacing.sm : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
        child: SizedBox(
          width: axis == Axis.vertical ? _floatingWysiwygToolbarExtent : null,
          height: axis == Axis.horizontal
              ? _floatingWysiwygToolbarExtent
              : null,
          child: Flex(
            direction: axis,
            textDirection: TextDirection.ltr,
            mainAxisSize: MainAxisSize.min,
            children: toolbarChildren,
          ),
        ),
      ),
    );
  }

  Future<void> _showSettingsMenu(BuildContext context, Offset position) async {
    final placementCallback = onPlacementChanged;
    final directionCallback = onDirectionChanged;
    final action = await showBusyMarkContextMenu<_EditorToolbarMenuAction>(
      context,
      position,
      items: [
        if (placementCallback != null)
          for (final value in EditorToolbarPlacement.values)
            BusyMarkPopupMenuItem(
              value: _EditorToolbarMenuAction.forPlacement(value),
              label: _editorToolbarPlacementLabel(context, value),
              checked: placement == value,
              trailingCheck: true,
            ),
        if (placementCallback != null && directionCallback != null)
          const PopupMenuDivider(height: BusyMarkSpacing.sm),
        if (directionCallback != null)
          for (final value in EditorToolbarDirection.values)
            BusyMarkPopupMenuItem(
              value: _EditorToolbarMenuAction.forDirection(value),
              label: _editorToolbarDirectionLabel(context, value),
              checked: direction == value,
              trailingCheck: true,
            ),
      ],
    );
    if (action == null) {
      return;
    }
    final selectedPlacement = action.placement;
    if (selectedPlacement != null) {
      placementCallback?.call(selectedPlacement);
      return;
    }
    final selectedDirection = action.direction;
    if (selectedDirection != null) {
      directionCallback?.call(selectedDirection);
    }
  }
}

const double _floatingWysiwygToolbarExtent =
    BusyMarkSizes.wysiwygToolbarReserve;

class _EditorToolbarMenuAction {
  const _EditorToolbarMenuAction.forPlacement(this.placement)
    : direction = null;

  const _EditorToolbarMenuAction.forDirection(this.direction)
    : placement = null;

  final EditorToolbarPlacement? placement;
  final EditorToolbarDirection? direction;
}

String _editorToolbarPlacementLabel(
  BuildContext context,
  EditorToolbarPlacement placement,
) {
  return switch (placement) {
    EditorToolbarPlacement.topLeft => context.l10n.topLeft,
    EditorToolbarPlacement.topRight => context.l10n.topRight,
    EditorToolbarPlacement.bottomLeft => context.l10n.bottomLeft,
    EditorToolbarPlacement.bottomRight => context.l10n.bottomRight,
  };
}

String _editorToolbarDirectionLabel(
  BuildContext context,
  EditorToolbarDirection direction,
) {
  return switch (direction) {
    EditorToolbarDirection.horizontal => context.l10n.horizontal,
    EditorToolbarDirection.vertical => context.l10n.vertical,
  };
}

extension _EditorToolbarPlacementX on EditorToolbarPlacement {
  bool get _isTop {
    return this == EditorToolbarPlacement.topLeft ||
        this == EditorToolbarPlacement.topRight;
  }

  bool get _isRight {
    return this == EditorToolbarPlacement.topRight ||
        this == EditorToolbarPlacement.bottomRight;
  }
}

extension _EditorToolbarDirectionX on EditorToolbarDirection {
  Axis get _axis {
    return switch (this) {
      EditorToolbarDirection.horizontal => Axis.horizontal,
      EditorToolbarDirection.vertical => Axis.vertical,
    };
  }
}

class _EditorShortcutIntent extends Intent {
  const _EditorShortcutIntent(this.action);

  final BusyMarkEditorShortcutAction action;
}

class _PasteTextIntent extends Intent {
  const _PasteTextIntent(this.mode);

  final BusyMarkPasteMode mode;
}

class _SelectAllTextIntent extends Intent {
  const _SelectAllTextIntent();
}

class _DeleteBlockSelectionIntent extends Intent {
  const _DeleteBlockSelectionIntent();
}

class _CopyBlockSelectionIntent extends Intent {
  const _CopyBlockSelectionIntent();
}

class _CutBlockSelectionIntent extends Intent {
  const _CutBlockSelectionIntent();
}

class _ClearBlockSelectionIntent extends Intent {
  const _ClearBlockSelectionIntent();
}

class _UndoEditorIntent extends Intent {
  const _UndoEditorIntent();
}

class _RedoEditorIntent extends Intent {
  const _RedoEditorIntent();
}

class _MoveToBlockEnd {
  const _MoveToBlockEnd();
}

String _imageSourceForBlock(BusyBlock block) {
  final attributeSource = block.attributes['src'];
  if (attributeSource != null && attributeSource.trim().isNotEmpty) {
    return attributeSource.trim();
  }
  for (final inline in block.inlines) {
    final source = _imageSourceFromInline(inline);
    if (source != null) {
      return source;
    }
  }
  return '';
}

String? _imageSourceFromInline(BusyInline inline) {
  if (inline.kind == BusyInlineKind.image &&
      inline.destination != null &&
      inline.destination!.trim().isNotEmpty) {
    return inline.destination!.trim();
  }
  for (final child in inline.children) {
    final source = _imageSourceFromInline(child);
    if (source != null) {
      return source;
    }
  }
  return null;
}

class _ImageDialogResult {
  const _ImageDialogResult({
    required this.source,
    required this.alt,
    this.asset,
  });

  final String source;
  final String alt;
  final IngestedAsset? asset;
}

class _ImageAssetTransaction {
  _ImageAssetTransaction({required this.service, required this.request});

  final AssetIngestionService service;
  final AssetIngestionRequest request;
  final List<IngestedAsset> _assets = [];
  bool _closed = false;

  void register(IngestedAsset asset) {
    if (_assets.any((candidate) => identical(candidate, asset))) return;
    if (_closed) {
      unawaited(service.rollback(asset));
      return;
    }
    _assets.add(asset);
  }

  IngestedAsset? assetForMarkdownPath(String markdownPath) {
    for (final asset in _assets.reversed) {
      if (asset.markdownPath == markdownPath) return asset;
    }
    return null;
  }

  Future<IngestedAsset> ingestSelectedImage(String sourcePath) async {
    final asset = await service.ingestFile(
      sourcePath: sourcePath,
      request: request,
      origin: AssetIngestionOrigin.imagePicker,
    );
    if (_closed) {
      await service.rollback(asset);
      return asset;
    }
    register(asset);
    return asset;
  }

  Future<void> rollbackAll() async {
    if (_closed) return;
    _closed = true;
    await service.rollbackAll(_assets);
  }

  Future<void> commitSelected(IngestedAsset? selected) async {
    if (_closed) return;
    _closed = true;
    Object? finalizationError;
    StackTrace? finalizationStack;
    if (selected != null &&
        _assets.any((asset) => identical(asset, selected))) {
      try {
        await service.commit(selected);
      } on Object catch (error, stack) {
        // The document already references this file. Preserve the file and
        // its pending record; only unused alternatives remain rollback-safe.
        finalizationError = error;
        finalizationStack = stack;
      }
    }
    await service.rollbackAll(
      _assets.where((asset) => !identical(asset, selected)),
    );
    if (finalizationError != null) {
      Error.throwWithStackTrace(finalizationError, finalizationStack!);
    }
  }
}

abstract final class BusyMarkImageDialogKeys {
  static const source = ValueKey<String>('wysiwyg-image-source-field');
  static const alt = ValueKey<String>('wysiwyg-image-alt-field');
  static const choose = ValueKey<String>('wysiwyg-image-choose');
  static const cancel = ValueKey<String>('wysiwyg-image-cancel');
  static const submit = ValueKey<String>('wysiwyg-image-submit');
}

class _ImageDialog extends StatefulWidget {
  const _ImageDialog({
    required this.title,
    this.initialSource = '',
    this.initialAlt = '',
    required this.submitLabel,
    required this.ingestSelectedImage,
    required this.findSelectedAsset,
    this.initialAsset,
    this.onSaveRequired,
  });

  final String title;
  final String initialSource;
  final String initialAlt;
  final String submitLabel;
  final IngestedAsset? initialAsset;
  final Future<IngestedAsset> Function(String sourcePath) ingestSelectedImage;
  final IngestedAsset? Function(String markdownPath) findSelectedAsset;
  final VoidCallback? onSaveRequired;

  @override
  State<_ImageDialog> createState() => _ImageDialogState();
}

class _ImageDialogState extends State<_ImageDialog> {
  final _sourceController = TextEditingController();
  final _altController = TextEditingController();
  String? _errorMessage;
  IngestedAsset? _selectedAsset;

  @override
  void initState() {
    super.initState();
    _sourceController.text = widget.initialSource;
    _altController.text = widget.initialAlt;
    _selectedAsset = widget.initialAsset;
    _sourceController.addListener(_handleSourceChanged);
  }

  @override
  void dispose() {
    _sourceController.removeListener(_handleSourceChanged);
    _sourceController.dispose();
    _altController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BusyMarkModalEditorScaffold(
      title: widget.title,
      cancelLabel: context.l10n.cancel,
      saveLabel: widget.submitLabel,
      cancelKey: BusyMarkImageDialogKeys.cancel,
      saveKey: BusyMarkImageDialogKeys.submit,
      onCancel: () => Navigator.pop(context),
      onSave: _canSubmit ? _submit : null,
      children: [
        BusyMarkGroupedList(
          filled: true,
          children: [
            BusyMarkGroupedTextEntry(
              key: BusyMarkImageDialogKeys.source,
              label: context.l10n.source,
              controller: _sourceController,
              hintText: 'images/example.png',
              autofocus: true,
              textDirection: TextDirection.ltr,
              textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontFamily: BusyMarkTypography.monoFontFamily,
                fontFamilyFallback: BusyMarkTypography.monoFontFamilyFallback,
              ),
              textInputAction: TextInputAction.next,
              trailing: BusyMarkPushButton.standardIcon(
                key: BusyMarkImageDialogKeys.choose,
                icon: const Icon(BusyMarkGlyphs.folderOpen),
                label: Text(context.l10n.choose),
                onPressed: _chooseImage,
              ),
            ),
            if (_errorMessage case final message?)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  BusyMarkSpacing.md,
                  BusyMarkSpacing.xs,
                  BusyMarkSpacing.md,
                  BusyMarkSpacing.sm,
                ),
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
            BusyMarkGroupedTextEntry(
              key: BusyMarkImageDialogKeys.alt,
              label: context.l10n.altText,
              controller: _altController,
              hintText: context.l10n.describeTheImage,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
          ],
        ),
        const SizedBox(height: BusyMarkSpacing.lg),
      ],
    );
  }

  bool get _canSubmit => _sourceController.text.trim().isNotEmpty;

  void _handleSourceChanged() {
    final source = _sourceController.text.trim();
    if (source != _selectedAsset?.markdownPath) {
      _selectedAsset = widget.findSelectedAsset(source);
    }
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _chooseImage() async {
    final file = await openFile(
      acceptedTypeGroups: [
        XTypeGroup(
          label: context.l10n.fileTypeImages,
          extensions: const ['png', 'jpg', 'jpeg', 'gif', 'svg', 'webp'],
        ),
      ],
    );
    if (file == null || !mounted) {
      return;
    }
    try {
      final asset = await widget.ingestSelectedImage(file.path);
      if (!mounted) {
        return;
      }
      _selectedAsset = asset;
      _sourceController.text = asset.markdownPath;
      if (_altController.text.trim().isEmpty) {
        _altController.text = p.basenameWithoutExtension(file.name);
      }
      setState(() => _errorMessage = null);
    } on AssetSaveRequiredException {
      if (!mounted) {
        return;
      }
      Navigator.pop(context);
      widget.onSaveRequired?.call();
    } on AssetIngestionException catch (error) {
      if (mounted) {
        setState(() => _errorMessage = error.message);
      }
    }
  }

  void _submit() {
    final source = _sourceController.text.trim();
    if (source.isEmpty) {
      return;
    }
    Navigator.pop(
      context,
      _ImageDialogResult(
        source: source,
        alt: _altController.text.trim(),
        asset: source == _selectedAsset?.markdownPath ? _selectedAsset : null,
      ),
    );
  }
}

class _TableDialogResult {
  const _TableDialogResult({required this.columns, required this.rows});

  final int columns;
  final int rows;
}

abstract final class BusyMarkTableDialogKeys {
  static const grid = ValueKey<String>('wysiwyg-table-size-grid');
  static const columns = ValueKey<String>('wysiwyg-table-columns-field');
  static const rows = ValueKey<String>('wysiwyg-table-rows-field');
  static const submit = ValueKey<String>('wysiwyg-table-submit');

  static ValueKey<String> gridCell({required int columns, required int rows}) =>
      ValueKey<String>('wysiwyg-table-size-$columns-$rows');
}

class _TableDialog extends StatefulWidget {
  const _TableDialog({required this.initialColumns, required this.initialRows});

  final int initialColumns;
  final int initialRows;

  @override
  State<_TableDialog> createState() => _TableDialogState();
}

class _TableDialogState extends State<_TableDialog> {
  late final TextEditingController _columnsController;
  late final TextEditingController _rowsController;
  late final FocusNode _rowsFocusNode;
  late final FocusNode _gridFocusNode;
  late final ScrollController _gridScrollController;
  late int _selectedColumns;
  late int _selectedRows;
  int? _hoveredColumns;
  int? _hoveredRows;
  bool _gridFocused = false;

  @override
  void initState() {
    super.initState();
    _selectedColumns = widget.initialColumns
        .clamp(BusyMarkSizes.tableMinColumns, BusyMarkSizes.tableMaxColumns)
        .toInt();
    _selectedRows = widget.initialRows
        .clamp(BusyMarkSizes.tableMinRows, BusyMarkSizes.tableMaxRows)
        .toInt();
    _columnsController = TextEditingController(text: '$_selectedColumns');
    _rowsController = TextEditingController(text: '$_selectedRows');
    _rowsFocusNode = FocusNode(debugLabel: 'BusyMark table rows');
    _gridFocusNode = FocusNode(debugLabel: 'BusyMark table size grid');
    _gridScrollController = ScrollController();
  }

  @override
  void dispose() {
    _columnsController.dispose();
    _rowsController.dispose();
    _rowsFocusNode.dispose();
    _gridFocusNode.dispose();
    _gridScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final columns = _validDimension(
      _columnsController,
      min: BusyMarkSizes.tableMinColumns,
      max: BusyMarkSizes.tableMaxColumns,
    );
    final rows = _validDimension(
      _rowsController,
      min: BusyMarkSizes.tableMinRows,
      max: BusyMarkSizes.tableMaxRows,
    );
    final previewColumns = _hoveredColumns ?? _selectedColumns;
    final previewRows = _hoveredRows ?? _selectedRows;
    return BusyMarkModalEditorScaffold(
      title: context.l10n.table,
      cancelLabel: context.l10n.cancel,
      saveLabel: context.l10n.insert,
      onCancel: () => Navigator.pop(context),
      saveKey: BusyMarkTableDialogKeys.submit,
      onSave: columns != null && rows != null ? _submit : null,
      children: [
        _buildSizeGrid(
          context,
          previewColumns: previewColumns,
          previewRows: previewRows,
        ),
        const SizedBox(height: BusyMarkSpacing.lg),
        BusyMarkGroupedList(
          filled: true,
          children: [
            BusyMarkGroupedTextEntry(
              key: BusyMarkTableDialogKeys.columns,
              label: context.l10n.columns,
              controller: _columnsController,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              hintText: '2',
              errorText: columns == null
                  ? '${BusyMarkSizes.tableMinColumns}–${BusyMarkSizes.tableMaxColumns}'
                  : null,
              textInputAction: TextInputAction.next,
              onChanged: _handleColumnsChanged,
              onSubmitted: (_) => _rowsFocusNode.requestFocus(),
            ),
            BusyMarkGroupedTextEntry(
              key: BusyMarkTableDialogKeys.rows,
              label: context.l10n.rows,
              controller: _rowsController,
              focusNode: _rowsFocusNode,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              hintText: '2',
              errorText: rows == null
                  ? '${BusyMarkSizes.tableMinRows}–${BusyMarkSizes.tableMaxRows}'
                  : null,
              textInputAction: TextInputAction.done,
              onChanged: _handleRowsChanged,
              onSubmitted: (_) {
                if (_canSubmit) {
                  _submit();
                }
              },
            ),
          ],
        ),
        const SizedBox(height: BusyMarkSpacing.lg),
      ],
    );
  }

  Widget _buildSizeGrid(
    BuildContext context, {
    required int previewColumns,
    required int previewRows,
  }) {
    final theme = Theme.of(context);
    final colors = BusyMarkSurfaceColors.of(context);
    return Semantics(
      label: context.l10n.table,
      value:
          '${context.l10n.columns}: $_selectedColumns, '
          '${context.l10n.rows}: $_selectedRows',
      child: Focus(
        focusNode: _gridFocusNode,
        onFocusChange: (focused) => setState(() => _gridFocused = focused),
        onKeyEvent: _handleGridKeyEvent,
        child: MouseRegion(
          onExit: (_) => _clearGridPreview(),
          child: DecoratedBox(
            key: BusyMarkTableDialogKeys.grid,
            decoration: BoxDecoration(
              color: busyMarkGroupedSurfaceColor(context),
              border: Border.all(
                color: _gridFocused ? theme.colorScheme.primary : colors.border,
                width: _gridFocused
                    ? BusyMarkStroke.focus
                    : BusyMarkStroke.hairline,
              ),
              borderRadius: BorderRadius.circular(BusyMarkRadius.lg),
            ),
            child: Padding(
              padding: const EdgeInsets.all(BusyMarkSpacing.sm),
              child: SizedBox(
                height: BusyMarkSizes.tablePickerHeight,
                child: Scrollbar(
                  controller: _gridScrollController,
                  thumbVisibility: true,
                  child: GridView.builder(
                    controller: _gridScrollController,
                    primary: false,
                    padding: const EdgeInsetsDirectional.only(
                      end: BusyMarkSpacing.sm,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: BusyMarkSizes.tableMaxColumns,
                          mainAxisSpacing: BusyMarkSpacing.xs,
                          crossAxisSpacing: BusyMarkSpacing.xs,
                        ),
                    itemCount:
                        BusyMarkSizes.tableMaxColumns *
                        BusyMarkSizes.tableMaxRows,
                    itemBuilder: (context, index) {
                      final row = index ~/ BusyMarkSizes.tableMaxColumns + 1;
                      final column = index % BusyMarkSizes.tableMaxColumns + 1;
                      final highlighted =
                          column <= previewColumns && row <= previewRows;
                      final selected =
                          column == _selectedColumns && row == _selectedRows;
                      final label =
                          '${context.l10n.columns}: $column, '
                          '${context.l10n.rows}: $row';
                      return Semantics(
                        button: true,
                        selected: selected,
                        label: label,
                        onTap: () => _selectGridSize(column, row),
                        child: ExcludeSemantics(
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            onEnter: (_) => _previewGridSize(column, row),
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                _gridFocusNode.requestFocus();
                                _selectGridSize(column, row);
                              },
                              child: DecoratedBox(
                                key: BusyMarkTableDialogKeys.gridCell(
                                  columns: column,
                                  rows: row,
                                ),
                                decoration: BoxDecoration(
                                  color: highlighted
                                      ? theme.colorScheme.primary
                                      : colors.dialog,
                                  border: Border.all(
                                    color: highlighted
                                        ? theme.colorScheme.primary
                                        : colors.border,
                                    width: BusyMarkStroke.hairline,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    BusyMarkRadius.sm,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  int? _validDimension(
    TextEditingController controller, {
    required int min,
    required int max,
  }) {
    final value = int.tryParse(controller.text.trim());
    return value != null && value >= min && value <= max ? value : null;
  }

  bool get _canSubmit =>
      _validDimension(
            _columnsController,
            min: BusyMarkSizes.tableMinColumns,
            max: BusyMarkSizes.tableMaxColumns,
          ) !=
          null &&
      _validDimension(
            _rowsController,
            min: BusyMarkSizes.tableMinRows,
            max: BusyMarkSizes.tableMaxRows,
          ) !=
          null;

  void _handleColumnsChanged(String _) {
    final columns = _validDimension(
      _columnsController,
      min: BusyMarkSizes.tableMinColumns,
      max: BusyMarkSizes.tableMaxColumns,
    );
    setState(() {
      _hoveredColumns = null;
      _hoveredRows = null;
      if (columns != null) {
        _selectedColumns = columns;
      }
    });
  }

  void _handleRowsChanged(String _) {
    final rows = _validDimension(
      _rowsController,
      min: BusyMarkSizes.tableMinRows,
      max: BusyMarkSizes.tableMaxRows,
    );
    setState(() {
      _hoveredColumns = null;
      _hoveredRows = null;
      if (rows != null) {
        _selectedRows = rows;
      }
    });
  }

  void _previewGridSize(int columns, int rows) {
    if (_hoveredColumns == columns && _hoveredRows == rows) {
      return;
    }
    setState(() {
      _hoveredColumns = columns;
      _hoveredRows = rows;
    });
  }

  void _clearGridPreview() {
    if (_hoveredColumns == null && _hoveredRows == null) {
      return;
    }
    setState(() {
      _hoveredColumns = null;
      _hoveredRows = null;
    });
  }

  void _selectGridSize(int columns, int rows) {
    _columnsController.text = '$columns';
    _rowsController.text = '$rows';
    setState(() {
      _selectedColumns = columns;
      _selectedRows = rows;
      _hoveredColumns = null;
      _hoveredRows = null;
    });
  }

  KeyEventResult _handleGridKeyEvent(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    var columns = _selectedColumns;
    var rows = _selectedRows;
    if (key == LogicalKeyboardKey.arrowLeft) {
      columns = math.max(BusyMarkSizes.tableMinColumns, columns - 1);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      columns = math.min(BusyMarkSizes.tableMaxColumns, columns + 1);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      rows = math.max(BusyMarkSizes.tableMinRows, rows - 1);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      rows = math.min(BusyMarkSizes.tableMaxRows, rows + 1);
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      return KeyEventResult.handled;
    } else {
      return KeyEventResult.ignored;
    }
    _selectGridSize(columns, rows);
    return KeyEventResult.handled;
  }

  void _submit() {
    final columns = _validDimension(
      _columnsController,
      min: BusyMarkSizes.tableMinColumns,
      max: BusyMarkSizes.tableMaxColumns,
    );
    final rows = _validDimension(
      _rowsController,
      min: BusyMarkSizes.tableMinRows,
      max: BusyMarkSizes.tableMaxRows,
    );
    if (columns == null || rows == null) {
      return;
    }
    Navigator.pop(context, _TableDialogResult(columns: columns, rows: rows));
  }
}
