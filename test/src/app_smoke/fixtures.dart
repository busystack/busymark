part of '../app_smoke_test.dart';

Future<void> _waitForTabAction(
  WidgetTester tester,
  bool Function() done,
) async {
  for (var i = 0; i < 1500 && !done(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 10));
  }
  expect(done(), isTrue, reason: 'Tab action did not finish');
  await tester.pumpAndSettle();
}

Future<T> _tabOperation<T>(
  WidgetTester tester,
  Future<T> Function() operation,
) async {
  late T result;
  Object? error;
  StackTrace? stack;
  var done = false;
  unawaited(
    operation().then<void>(
      (value) {
        result = value;
        done = true;
      },
      onError: (Object caught, StackTrace trace) {
        error = caught;
        stack = trace;
        done = true;
      },
    ),
  );
  await _waitForTabAction(tester, () => done);
  if (error != null) Error.throwWithStackTrace(error!, stack!);
  return result;
}

Future<ProviderContainer> _historyApp(
  WidgetTester tester,
  DocumentViewModePreference mode, {
  WorkspaceService? service,
  WorkspaceFileMonitor? fileMonitor,
  String startupPath = '/tmp/disposable-history.md',
  String initialSource = 'abc',
}) async {
  final settings = _MemorySettingsStore()
    ..value = AppSettings.defaults()
        .copyWith(
          autoSave: false,
          validateOnEdit: false,
          documentViewMode: mode,
        )
        .toJson();
  final container = workspaceTestContainer(
    overrides: [
      ..._smokeAccentOverrides,
      localSettingsStoreProvider.overrideWithValue(settings),
      workspaceServiceProvider.overrideWithValue(
        service ?? _SearchWorkspaceService(initialSource),
      ),
      localHistoryStoreProvider.overrideWithValue(MemoryLocalHistoryStore()),
      documentSessionStoreProvider.overrideWithValue(
        MemoryDocumentSessionStore(),
      ),
      documentRecoveryStoreProvider.overrideWithValue(
        MemoryDocumentRecoveryStore(),
      ),
      startupPathProvider.overrideWithValue(startupPath),
      if (fileMonitor != null)
        workspaceFileMonitorProvider.overrideWithValue(fileMonitor),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const BusyMarkApp()),
  );
  await _pumpUntilFound(
    tester,
    find.byType(
      mode == DocumentViewModePreference.source
          ? BusyMarkSourceEditor
          : BusyMarkWysiwygEditor,
    ),
  );
  return container;
}

Finder _historyField(DocumentViewModePreference mode) => find
    .descendant(
      of: find.byType(
        mode == DocumentViewModePreference.source
            ? BusyMarkSourceEditor
            : BusyMarkWysiwygEditor,
      ),
      matching: find.byType(TextField),
    )
    .first;

RenderEditable? _findRenderEditable(RenderObject root) {
  if (root is RenderEditable) {
    return root;
  }
  RenderEditable? result;
  root.visitChildren((child) {
    result ??= _findRenderEditable(child);
  });
  return result;
}

List<int> _visualLineEndOffsets(
  String text,
  List<TextBox> Function(TextSelection selection) boxesForSelection,
) {
  final ends = <int>[];
  double? previousTop;
  for (var offset = 0; offset < text.length; offset += 1) {
    final boxes = boxesForSelection(
      TextSelection(baseOffset: offset, extentOffset: offset + 1),
    );
    if (boxes.isEmpty) {
      continue;
    }
    final top = boxes.first.top;
    final priorTop = previousTop;
    if (priorTop != null && (top - priorTop).abs() > 0.01) {
      ends.add(offset);
    }
    previousTop = top;
  }
  ends.add(text.length);
  return ends;
}

({
  Finder finder,
  Size size,
  Color? color,
  double? glyphSize,
  ValueChanged<bool>? onTaskChanged,
})
_taskMarkerVisual(WidgetTester tester, {required bool checked}) {
  final markerFinder = find.byWidgetPredicate(
    (widget) => widget is BusyMarkDocumentListMarker && widget.task == checked,
  );
  expect(markerFinder, findsOneWidget);
  final marker = tester.widget<BusyMarkDocumentListMarker>(markerFinder);
  final iconFinder = find.descendant(
    of: markerFinder,
    matching: find.byIcon(
      checked ? BusyMarkGlyphs.checkedBox : BusyMarkGlyphs.task,
    ),
  );
  expect(iconFinder, findsOneWidget);
  final icon = tester.widget<Icon>(iconFinder);
  final iconTheme = IconTheme.of(tester.element(iconFinder));
  return (
    finder: markerFinder,
    size: tester.getSize(markerFinder),
    color: icon.color ?? iconTheme.color,
    glyphSize: icon.size ?? iconTheme.size,
    onTaskChanged: marker.onTaskChanged,
  );
}

Future<void> _expectNeutralSidebarToggle(
  WidgetTester tester,
  String tooltip, {
  required bool selected,
}) => _expectNeutralHeaderControl(tester, tooltip, selected: selected);

Future<void> _expectNeutralHeaderControl(
  WidgetTester tester,
  String tooltip, {
  required bool selected,
}) async {
  final finder = _headerIconButton(tooltip);
  expect(finder, findsOneWidget);
  final button = tester.widget<IconButton>(finder);
  final context = tester.element(finder);
  final colors = BusyMarkSurfaceColors.of(context);
  Color? paintedForeground() => tester
      .widget<BusyMarkGtkHeaderIcon>(
        find.descendant(
          of: finder,
          matching: find.byType(BusyMarkGtkHeaderIcon),
        ),
      )
      .color;
  expect(button.isSelected, selected);
  expect(paintedForeground(), colors.foreground);
  final surface = tester.widget<PhysicalShape>(
    find.ancestor(of: finder, matching: find.byType(PhysicalShape)).first,
  );
  expect(
    surface.color,
    selected
        ? colors.foreground.withValues(alpha: colors.foreground.a * .10)
        : Colors.transparent,
  );
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(tester.getCenter(finder));
  await tester.pump();
  expect(
    paintedForeground(),
    colors.foreground,
    reason: 'hovered native glyph',
  );
  await mouse.down(tester.getCenter(finder));
  await tester.pump();
  expect(
    paintedForeground(),
    colors.foreground,
    reason: 'pressed native glyph',
  );
  await mouse.cancel();
  await mouse.removePointer();
  await tester.pump();
}

Finder _headerIconButton(String tooltip) => find.byWidgetPredicate(
  (widget) =>
      widget is IconButton &&
      (widget.tooltip == tooltip ||
          widget.tooltip?.startsWith('$tooltip (') == true),
);

void _expectHeaderControlGap(
  WidgetTester tester, {
  required String leftTooltip,
  required String rightTooltip,
}) {
  final left = _headerIconButton(leftTooltip);
  final right = _headerIconButton(rightTooltip);
  expect(left, findsOneWidget);
  expect(right, findsOneWidget);
  expect(
    tester.getRect(right).left - tester.getRect(left).right,
    BusyMarkSpacing.headerInset,
  );
}

void _expectHeaderGeometry(WidgetTester tester) {
  final header = find.byType(BusyMarkLinuxHeaderLayout);
  expect(header, findsOneWidget);
  final headerRect = tester.getRect(header);
  final insets = LinuxPageHeaderInsetsScope.of(tester.element(header));
  final groups = find.descendant(
    of: header,
    matching: find.byType(BusyMarkLinuxHeaderControlGroup),
  );
  expect(groups, findsNWidgets(2));
  final groupRects = groups.evaluate().map((element) {
    return tester.getRect(find.byElementPredicate((other) => other == element));
  }).toList()..sort((left, right) => left.left.compareTo(right.left));
  expect(
    groupRects.first.left - headerRect.left - insets.leftObstruction,
    BusyMarkSpacing.headerInset,
  );
  expect(
    headerRect.right - groupRects.last.right - insets.rightObstruction,
    BusyMarkSpacing.headerInset,
  );
  final title = find.descendant(
    of: header,
    matching: find.byType(BusyMarkLinuxHeaderTitle),
  );
  expect(
    tester.getCenter(title).dx,
    closeTo((groupRects.first.right + groupRects.last.left) / 2, .01),
  );
  for (final button
      in find
          .descendant(of: groups, matching: find.byType(IconButton))
          .evaluate()) {
    final finder = find.byElementPredicate((element) => element == button);
    final rect = tester.getRect(finder);
    expect(rect.size, const Size.square(BusyMarkSizes.iconButton));
    expect(rect.top - headerRect.top, BusyMarkSpacing.headerInset);
    expect(headerRect.bottom - rect.bottom, BusyMarkSpacing.headerInset);
    final icon = find.descendant(
      of: finder,
      matching: find.byType(BusyMarkGtkHeaderIcon),
    );
    expect(tester.getSize(icon), const Size.square(BusyMarkSizes.iconSm));
    expect(tester.getCenter(icon), rect.center);
  }
}

List<Object?> _inlineAnchorPositions(BusyBlock block) => [
  for (final anchor in busyInlineSemanticAnchors(block.inlines))
    [anchor.offset, _inlineAnchorTree(anchor.inline)],
];

Object _inlineAnchorTree(BusyInline inline) => [
  inline.kind,
  inline.text,
  inline.destination,
  inline.attributes,
  [for (final child in inline.children) _inlineAnchorTree(child)],
];

Future<void> _pumpUntilFound(WidgetTester tester, Finder finder) async {
  // Let the real file picker and filesystem continuations run before the
  // next frame. A frame first can move dialog work onto the fake clock.
  final elapsed = Stopwatch()..start();
  while (finder.evaluate().isEmpty) {
    if (elapsed.elapsed >= const Duration(seconds: 10)) {
      throw TimeoutException(
        'Waiting for ${finder.describeMatch(Plurality.one)}',
      );
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump();
  }
}

double _largestScrollableOffset(WidgetTester tester) {
  var maxExtent = double.negativeInfinity;
  var pixels = 0.0;
  for (final state in tester.stateList<ScrollableState>(
    find.byType(Scrollable),
  )) {
    final position = state.position;
    if (position.maxScrollExtent > maxExtent) {
      maxExtent = position.maxScrollExtent;
      pixels = position.pixels;
    }
  }
  return pixels;
}

Future<void> _tapLeftmostText(WidgetTester tester, String text) async {
  final finder = find.textContaining(text).hitTestable();
  expect(finder, findsAtLeastNWidgets(1));
  Finder? leftmostFinder;
  var leftmostX = double.infinity;
  for (final element in finder.evaluate()) {
    final elementFinder = find.byElementPredicate(
      (candidate) => identical(candidate, element),
    );
    final center = tester.getCenter(elementFinder);
    if (center.dx < leftmostX) {
      leftmostX = center.dx;
      leftmostFinder = elementFinder;
    }
  }
  await tester.tap(leftmostFinder!);
}

TextStyle? _textSpanStyleForText(TextSpan span, String text) {
  for (final child in _flattenTextSpans(span)) {
    if (child.text == text) {
      return child.style;
    }
  }
  throw StateError('No text span equals "$text".');
}

Iterable<TextSpan> _flattenTextSpans(InlineSpan span) sync* {
  if (span is TextSpan) {
    yield span;
    for (final child in span.children ?? const <InlineSpan>[]) {
      yield* _flattenTextSpans(child);
    }
  }
}

Rect _rightmostTextRect(WidgetTester tester, String text) {
  final finder = find.textContaining(text);
  expect(finder, findsAtLeastNWidgets(1));
  Finder? rightmostFinder;
  var rightmostX = double.negativeInfinity;
  for (final element in finder.evaluate()) {
    final elementFinder = find.byElementPredicate(
      (candidate) => identical(candidate, element),
    );
    final center = tester.getCenter(elementFinder);
    if (center.dx > rightmostX) {
      rightmostX = center.dx;
      rightmostFinder = elementFinder;
    }
  }
  return tester.getRect(rightmostFinder!);
}

String _technicalReadmeSearchSource() {
  return [
    '# Rendering Service',
    '',
    'Stateless document-rendering service exposing the **rendering API (version 1.x)** through a strict OpenAPI contract.',
    '',
    'This service performs **pure computation only**.',
    'Persistence, authentication, authorization, and rate-limiting are expected to be handled by an upstream service (e.g.',
    'a separate gateway).',
    '',
    'This service is designed to be deployed:',
    '',
    '* Behind an API gateway or reverse proxy',
    '* Without direct public exposure',
    '* Without authentication logic',
    '',
    '---',
    '',
    '## Conda Environment Setup',
    '',
    '```bash',
    'conda create -n example-service python=3.11',
    'conda activate example-service',
    'python -m pip install -e .',
    '```',
    '',
    'Install test dependencies:',
    '',
    '```bash',
    'conda install -n example-service pytest',
    '```',
    '',
    '---',
    '',
    '## Run the Service',
    '',
    '```bash',
    'uvicorn example_service.main:app --host 127.0.0.1 --port 8000',
    '```',
    '',
    'An application factory is also available:',
    '',
    '```python',
    'from example_service.main import create_app',
    '',
    'app = create_app()',
    '```',
    '',
    '---',
    '',
    '### Rendering Operations',
    '',
    '* `POST /v1/documents/validate`',
    '  Validate document syntax before rendering.',
    '',
    '* `POST /v1/documents/render`',
    '  Render a document and return:',
    '',
    '  ```json',
    '  { "document": {}, "diagnostics": {} }',
    '  ```',
    '',
    '* `POST /v1/documents/rebuild`',
    '  Rebuild document output **from source content**.',
    '',
    '  This endpoint **does not accept remote resources**.',
    '  It reads `source_blocks` to derive the document output.',
    '',
    for (var index = 0; index < 50; index += 1) ...[
      'Trailing content $index keeps the preview scrollable.',
      '',
    ],
  ].join('\n');
}

TapGestureRecognizer? _firstTapRecognizer(InlineSpan span) {
  if (span is! TextSpan) {
    return null;
  }
  final recognizer = span.recognizer;
  if (recognizer is TapGestureRecognizer) {
    return recognizer;
  }
  for (final child in span.children ?? const <InlineSpan>[]) {
    final nested = _firstTapRecognizer(child);
    if (nested != null) {
      return nested;
    }
  }
  return null;
}

class _PendingHistoryRestoreStore extends MemoryLocalHistoryStore {
  final started = Completer<void>();
  final release = Completer<void>();

  @override
  Future<LocalHistoryCaptureResult> capture(
    LocalHistoryCaptureRequest request,
    LocalHistoryPolicy policy,
  ) async {
    if (request.reason == LocalHistoryCaptureReason.beforeRestore) {
      if (!started.isCompleted) started.complete();
      await release.future;
    }
    return super.capture(request, policy);
  }
}

class _NavigationHistoryStore extends MemoryLocalHistoryStore {
  var available = false;
  var protectiveAttempts = 0;
  @override
  Future<LocalHistoryCaptureResult> capture(
    LocalHistoryCaptureRequest request,
    LocalHistoryPolicy policy,
  ) async {
    if (request.force) protectiveAttempts++;
    if (!available) {
      throw const FileSystemException(
        'injected capture contention',
        '',
        OSError('', 11),
      );
    }
    return super.capture(request, policy);
  }
}

class _HistoryTestTimer implements Timer {
  _HistoryTestTimer(this.duration, this.callback);

  final Duration duration;
  final void Function() callback;
  var _active = true;

  void fire() {
    if (!_active) return;
    _active = false;
    callback();
  }

  @override
  void cancel() => _active = false;

  @override
  bool get isActive => _active;

  @override
  int get tick => _active ? 0 : 1;
}

class _MutableWorkspaceController extends WorkspaceController {
  _MutableWorkspaceController(this.initialState);

  final WorkspaceState initialState;
  Future<bool> Function(WritersideTopicCreateRequest)? createTopic;
  int createTopicCount = 0;
  WritersideTopicCreateRequest? createdTopicRequest;
  String? createdTopicTreePath;
  WritersideTopicCreatePlacement? movedTopicPlacement;
  List<int>? movedTopicSourcePath;
  List<int>? movedTopicReferencePath;
  WritersideTopicRemovalMode? analyzedRemovalMode;
  var appliedTopicRemovalCount = 0;
  String? selectedWritersideModuleId;
  String? selectedWritersideInstanceId;
  String? openedFilePath;
  DocumentViewModePreference? requestedEditorMode;
  var topicRenamePrepareCount = 0;
  final topicRenamePlans = <String, WritersideTopicRenamePlan>{};
  Future<bool>? topicRenameApplication;
  var simulateTopicRename = false;
  var rejectTopicRename = false;
  WritersideTopicRenamePlan? appliedTopicRenamePlan;

  void markWritersideProjectBufferDirty({
    required String path,
    required String text,
    required String lastSavedText,
  }) {
    state = state.copyWith(
      documentBuffers: [
        ...state.documentBuffers,
        DocumentBuffer(
          id: 'topic-rename-dirty',
          filePath: path,
          text: text,
          lastSavedText: lastSavedText,
          dirty: true,
        ),
      ],
    );
  }

  void removeProjectDirtyBufferForTest() {
    state = state.copyWith(
      documentBuffers: [
        for (final buffer in state.documentBuffers)
          if (buffer.id != 'topic-rename-dirty') buffer,
      ],
    );
  }

  @override
  bool updateActiveEditorMode(DocumentViewModePreference mode) {
    requestedEditorMode = mode;
    final activeId = state.activeBufferId;
    if (activeId == null) return false;
    state = state.copyWith(
      documentBuffers: [
        for (final buffer in state.documentBuffers)
          if (buffer.id == activeId)
            buffer.copyWith(
              editorState: buffer.editorState.copyWith(mode: mode),
            )
          else
            buffer,
      ],
    );
    return true;
  }

  WritersideTocBatchMoveRequest? dragRequest;

  @override
  Future<WritersideTocMutationResult?> dragWritersideTocEntries({
    required String treePath,
    required WritersideTocBatchMoveRequest request,
  }) async {
    dragRequest = request;
    return null;
  }

  @override
  WorkspaceState build() {
    super.build();
    return initialState;
  }

  @override
  Future<SaveAllResult> saveAll({
    Iterable<String>? bufferIds,
    Map<String, LineEndingNormalization> mixedLineEndingNormalizations =
        const {},
  }) async {
    final included = bufferIds?.toSet();
    final saved = <String>[];
    final failed = <String>[];
    final replacements = <String, DocumentBuffer>{};
    for (final buffer in state.documentBuffers) {
      if (!buffer.isDirty ||
          buffer.filePath == null ||
          (included != null && !included.contains(buffer.id))) {
        continue;
      }
      try {
        File(buffer.filePath!).writeAsStringSync(buffer.text, flush: true);
        saved.add(buffer.id);
        replacements[buffer.id] = buffer.copyWith(
          lastSavedText: buffer.text,
          dirty: false,
          revision: buffer.revision + 1,
        );
      } on Object {
        failed.add(buffer.id);
      }
    }
    state = state.copyWith(
      documentBuffers: [
        for (final buffer in state.documentBuffers)
          replacements[buffer.id] ?? buffer,
      ],
    );
    return SaveAllResult(savedBufferIds: saved, failedBufferIds: failed);
  }

  @override
  Future<void> flushPersistence() async {}

  WritersideProjectIndex? editorIndexOverride;

  @override
  Future<WritersideProjectIndex?> writersideEditorIndex() async =>
      editorIndexOverride ?? state.workspace?.writersideProject?.index;

  @override
  Future<bool> applyWritersideRename(List<WritersideRenameEdit> edits) async {
    if (edits.isEmpty) return false;
    final activePath = state.workspace?.activeFilePath;
    if (activePath == null ||
        edits.any((edit) => edit.filePath != activePath)) {
      return false;
    }
    var source = state.activeText;
    final ordered = edits.toList()
      ..sort(
        (first, second) =>
            second.span.startOffset.compareTo(first.span.startOffset),
      );
    for (final edit in ordered) {
      final expected = edit.expectedText;
      if (expected == null ||
          edit.span.endOffset > source.length ||
          source.substring(edit.span.startOffset, edit.span.endOffset) !=
              expected) {
        return false;
      }
      source = source.replaceRange(
        edit.span.startOffset,
        edit.span.endOffset,
        edit.replacement,
      );
    }
    state = state.copyWith(
      documentBuffers: [
        for (final buffer in state.documentBuffers)
          if (buffer.id == state.activeBufferId)
            buffer.edited(source)
          else
            buffer,
      ],
    );
    return true;
  }

  @override
  Future<ValidationOutcome> validateActive() async => ValidationOutcome(
    status: ValidationStatus.published,
    workspaceId: state.workspace?.id,
    filePath: state.workspace?.activeFilePath,
    bufferId: state.activeBuffer?.id,
    revision: editRevision,
    documentRevision: 0,
  );

  @override
  Future<bool> selectWritersideContext({
    required String moduleId,
    String? instanceId,
  }) async {
    selectedWritersideModuleId = moduleId;
    selectedWritersideInstanceId = instanceId;
    return true;
  }

  @override
  Future<bool> createWritersideTopic(
    WritersideTopicCreateRequest request, {
    String? instanceTreePath,
    String? initialSource,
    bool Function()? canPublish,
    VoidCallback? onPublished,
  }) async {
    createTopicCount++;
    createdTopicRequest = request;
    createdTopicTreePath = instanceTreePath;
    return createTopic?.call(request) ?? true;
  }

  @override
  Future<WritersideTopicRenamePlan?> prepareWritersideTopicRename(
    String topicPath,
    String newFileName, {
    required String topicModuleRoot,
  }) async {
    topicRenamePrepareCount++;
    final prepared = topicRenamePlans[newFileName];
    if (prepared != null) return prepared;
    try {
      return await const WorkspaceService().prepareWritersideTopicRename(
        state.workspace!,
        topicPath: topicPath,
        newFileName: newFileName,
        topicModuleRoot: topicModuleRoot,
      );
    } on Object catch (error) {
      state = state.copyWith(
        message: WorkspaceMessage(
          WorkspaceMessageCode.fileOperationFailed,
          error: error,
        ),
      );
      return null;
    }
  }

  @override
  Future<bool> applyWritersideTopicRename(WritersideTopicRenamePlan plan) {
    final workspace = state.workspace;
    if (workspace != null &&
        state.dirtyBuffers.any(
          (buffer) =>
              buffer.filePath != null &&
              isWritersideProjectPath(workspace, buffer.filePath!),
        )) {
      state = state.copyWith(
        message: const WorkspaceMessage(
          WorkspaceMessageCode.fileOperationFailed,
          error: BusyMarkException(
            'writerside.topic-file.project-buffers-dirty',
          ),
        ),
      );
      return Future.value(false);
    }
    appliedTopicRenamePlan = plan;
    if (rejectTopicRename) {
      state = state.copyWith(
        message: WorkspaceMessage(
          WorkspaceMessageCode.fileOperationFailed,
          error: BusyMarkException(
            'writerside.topic-file.topic-inventory-changed',
            args: {'path': plan.oldTopicPath},
          ),
        ),
      );
      return Future.value(false);
    }
    if (simulateTopicRename) return Future.value(true);
    final operation = _applyWritersideTopicRename(plan);
    topicRenameApplication = operation;
    return operation;
  }

  Future<bool> _applyWritersideTopicRename(
    WritersideTopicRenamePlan plan,
  ) async {
    try {
      await const WorkspaceService().applyWritersideTopicRename(plan);
      final refreshed = await const WorkspaceService().openPath(
        state.workspace!.rootPath,
      );
      final activePath = refreshed.activeFilePath;
      state = WorkspaceState(
        workspace: refreshed,
        documentBuffers: [
          if (activePath != null)
            DocumentBuffer(
              id: 'renamed',
              filePath: activePath,
              text: File(activePath).readAsStringSync(),
              lastSavedText: File(activePath).readAsStringSync(),
              dirty: false,
            ),
        ],
        activeBufferId: activePath == null ? null : 'renamed',
      );
      return true;
    } on Object catch (error) {
      state = state.copyWith(
        message: WorkspaceMessage(
          WorkspaceMessageCode.fileOperationFailed,
          error: error,
        ),
      );
      return false;
    }
  }

  @override
  Future<bool> moveWritersideTocEntry({
    required String treePath,
    required List<int> sourcePath,
    required WritersideTopicCreatePlacement placement,
    required List<int>? referencePath,
    WritersideTocNodeIdentity? sourceIdentity,
    WritersideTocNodeIdentity? referenceIdentity,
  }) async {
    movedTopicPlacement = placement;
    movedTopicSourcePath = sourcePath;
    movedTopicReferencePath = referencePath;
    final workspace = state.workspace!;
    final module = workspace.writersideModule!;
    final instances = <WritersideInstance>[];
    for (final instance in module.instances) {
      if (!p.equals(instance.sourceTreePath, treePath)) {
        instances.add(instance);
        continue;
      }
      final roots = [...instance.tocRoots];
      final sourceIndex = sourcePath.single;
      final source = roots.removeAt(sourceIndex);
      var referenceIndex = referencePath!.single;
      if (sourceIndex < referenceIndex) {
        referenceIndex -= 1;
      }
      final reference = roots[referenceIndex];
      roots[referenceIndex] = TocNode(
        topicFileName: reference.topicFileName,
        href: reference.href,
        tocTitle: reference.tocTitle,
        id: reference.id,
        hidden: reference.hidden,
        children: [...reference.children, source],
        span: reference.span,
      );
      instances.add(
        WritersideInstance(
          id: instance.id,
          name: instance.name,
          sourceTreePath: instance.sourceTreePath,
          startPage: instance.startPage,
          status: instance.status,
          isLibrary: instance.isLibrary,
          tocRoots: roots,
          diagnostics: instance.diagnostics,
        ),
      );
    }
    final updatedModule = WritersideModule(
      rootPath: module.rootPath,
      config: module.config,
      instances: instances,
      topics: module.topics,
      variables: module.variables,
      categories: module.categories,
      diagnostics: module.diagnostics,
      validatedImageDirs: module.validatedImageDirs,
    );
    state = state.copyWith(
      workspace: workspace.copyWith(writersideModule: updatedModule),
    );
    return true;
  }

  @override
  Future<WritersideTopicRemovalAnalysis?> analyzeWritersideTopicRemoval({
    required String topicPath,
    required WritersideTopicRemovalMode mode,
    String? treePath,
    List<int>? nodePath,
  }) async {
    analyzedRemovalMode = mode;
    final workspace = state.workspace!;
    final owner =
        workspace.writersideProject?.topicOwnerForPath(topicPath) ??
        workspace.writersideModule;
    final topic = owner!.topics.singleWhere(
      (candidate) => p.equals(candidate.filePath, topicPath),
    );
    final usagePath =
        workspace.writersideProject?.modules
            .where((module) => !p.equals(module.rootPath, owner.rootPath))
            .expand((module) => module.topics)
            .firstOrNull
            ?.filePath ??
        topicPath;
    return WritersideTopicRemovalAnalysis(
      mode: mode,
      projectRoot: workspace.rootPath,
      targetModuleRoot: owner.rootPath,
      hostModuleRoot: treePath == null
          ? owner.rootPath
          : workspace.writersideProject?.modules
                    .where(
                      (module) => module.instances.any(
                        (instance) =>
                            p.equals(instance.sourceTreePath, treePath),
                      ),
                    )
                    .firstOrNull
                    ?.rootPath ??
                owner.rootPath,
      topicPath: topicPath,
      topicFileName: topic.fileName,
      topicTitle: topic.title,
      oldWebFileName: '${p.basenameWithoutExtension(topic.fileName)}.html',
      selectedTreePath: treePath,
      selectedNodePath: nodePath,
      childCount: 0,
      isStartPage: false,
      usages: [
        WritersideTopicUsage(
          kind: WritersideTopicUsageKind.topicLink,
          filePath: usagePath,
          line: 1,
          column: 1,
          reference: topic.fileName,
          relevant: true,
          canUpdateAutomatically: true,
          moduleRoot: p.dirname(p.dirname(usagePath)),
        ),
      ],
      redirectTargets: const [],
      fingerprint: 'widget-test',
      projectModuleRoots: [
        for (final module in workspace.writersideProject?.modules ?? [owner])
          module.rootPath,
      ],
    );
  }

  @override
  Future<WritersideTopicRemovalResult?> applyWritersideTopicRemoval(
    WritersideTopicRemovalRequest request,
  ) async {
    appliedTopicRemovalCount++;
    return WritersideTopicRemovalResult(
      deletedFile:
          request.analysis.mode == WritersideTopicRemovalMode.safeDeleteFile,
      orphaned: false,
      promotedChildren: 0,
      redirectAdded: false,
      updatedUsageFiles: const [],
    );
  }

  @override
  Future<bool> openActiveFile(
    String path, {
    bool Function()? acceptNavigation,
  }) async {
    if (acceptNavigation?.call() == false) return false;
    openedFilePath = path;
    if (path.endsWith('.tree')) {
      state = state.copyWith(
        workspace: state.workspace!.copyWith(activeFilePath: path),
      );
    }
    return true;
  }

  void replaceWorkspace(Workspace workspace) {
    state = state.copyWith(workspace: workspace);
  }
}

class _GatedResourceService extends _StartupWorkspaceService {
  _GatedResourceService(this.gatedPath);

  final String gatedPath;
  final entered = Completer<void>();
  final release = Completer<void>();

  @override
  Future<Workspace> openPath(String path) async {
    if (path == gatedPath) {
      entered.complete();
      await release.future;
    }
    return super.openPath(path);
  }
}

class _StartupWorkspaceService extends WorkspaceService {
  String? openedPath;
  String? savedPath;
  String? savedText;
  var untitledCount = 0;
  var saveCount = 0;

  @override
  Workspace createUntitledMarkdown({String source = ''}) {
    untitledCount++;
    return super.createUntitledMarkdown(source: source);
  }

  @override
  Future<Workspace> openPath(String path) async {
    const source = '# Basic Markdown\n';
    openedPath = path;
    final markdown = markdownParser.parse(filePath: path, source: source);
    return Workspace(
      id: path,
      rootPath: path,
      kind: WorkspaceKind.singleMarkdown,
      openedAt: DateTime(2026),
      activeFilePath: path,
      files: [
        DocumentFile(
          absolutePath: path,
          relativePath: 'basic.md',
          kind: DocumentKind.markdown,
          size: 16,
          lastModified: DateTime(2026),
        ),
      ],
      diagnostics: markdown.diagnostics,
      markdown: markdown,
    );
  }

  @override
  Future<String> loadText(String path, {int? maximumBytes}) async {
    return '# Basic Markdown\n';
  }

  @override
  Future<WorkspaceFileLoad> loadTextWithSnapshot(
    String path, {
    int? maximumBytes,
  }) async {
    return WorkspaceFileLoad(
      text: '# Basic Markdown\n',
      snapshot: WorkspaceFileSnapshot(
        modifiedAt: DateTime(2026),
        size: '# Basic Markdown\n'.length,
        contentHash: 'startup',
      ),
    );
  }

  @override
  Future<bool> fileChangedSince(
    String path,
    WorkspaceFileSnapshot? knownSnapshot,
  ) async {
    return false;
  }

  @override
  Future<bool> pathExists(String path) async => false;

  @override
  Future<WorkspaceFileSnapshot> saveText(String path, String text) async {
    saveCount++;
    savedPath = path;
    savedText = text;
    return WorkspaceFileSnapshot(
      modifiedAt: DateTime(2026, 1, 2),
      size: 0,
      contentHash: '',
    );
  }

  @override
  Future<WorkspaceFileSnapshot> saveTextIfUnchanged(
    String path,
    String text, {
    required WorkspaceFileSnapshot expectedSnapshot,
  }) => saveText(path, text);

  @override
  Future<WorkspaceFileSnapshot> saveNewFormattedText(
    String path,
    String text, {
    TextFormatMetadata? format,
    LineEndingNormalization? mixedNormalization,
    SaveDestination? authorization,
    bool Function()? stillCurrent,
    Future<void> Function()? onPublished,
  }) {
    authorization?.requireCurrent(path);
    expect(stillCurrent?.call(), isNot(false));
    return saveNewText(path, text, onPublished: onPublished);
  }

  @override
  Future<WorkspaceFileSnapshot> saveNewText(
    String path,
    String text, {
    Future<void> Function()? onPublished,
  }) async {
    final result = await saveText(path, text);
    await onPublished?.call();
    return result;
  }

  @override
  Future<WorkspaceFileSnapshot> saveTextReplacingPath(
    String path,
    String text, {
    Future<void> Function()? onPublished,
  }) async {
    final result = await saveText(path, text);
    await onPublished?.call();
    return result;
  }
}

Future<void> _replaceWorkspaceWithoutFrame(
  WidgetTester tester,
  ProviderContainer container,
  String path,
) async {
  var complete = false;
  Object? failure;
  StackTrace? failureStack;
  final pending = container
      .read(workspaceControllerProvider.notifier)
      .openPath(path)
      .then<void>(
        (_) => complete = true,
        onError: (Object error, StackTrace stack) {
          failure = error;
          failureStack = stack;
          complete = true;
        },
      );
  final elapsed = Stopwatch()..start();
  while (!complete) {
    if (elapsed.elapsed >= const Duration(seconds: 10)) {
      throw TimeoutException('Workspace replacement before a frame');
    }
    // Unlike pump, idle drains existing fake-zone microtasks and zero-time
    // timers without rendering the transient null workspace.
    await tester.idle();
    if (!complete) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1)),
      );
    }
  }
  await pending;
  if (failure != null) Error.throwWithStackTrace(failure!, failureStack!);
}

class _SwitchingSharedGitReadFixture extends SharedGitReadFixture {
  _SwitchingSharedGitReadFixture(String firstRoot)
    : super(_gitSidebarShortcutState(firstRoot), commits: [_sidebarCommit]);

  @override
  Future<shared.RepositoryId?> discover(
    String localPath, {
    shared.GitCancellation? cancellation,
  }) async =>
      SharedGitReadFixture(_gitSidebarShortcutState(localPath)).repository;
}

class _SwitchingTabbedWorkspaceService extends _TabbedWorkspaceService {
  _SwitchingTabbedWorkspaceService(String firstRoot)
    : super(rootPath: firstRoot, paths: ['$firstRoot/Intro.md']);

  @override
  Future<Workspace> openPath(String path) => _TabbedWorkspaceService(
    rootPath: path,
    paths: ['$path/Intro.md'],
  ).openPath(path);
}

class _TabbedWorkspaceService extends WorkspaceService {
  _TabbedWorkspaceService({
    required this.rootPath,
    required this.paths,
    this.kind = WorkspaceKind.markdownFolder,
  });

  final WorkspaceKind kind;
  final String rootPath;
  final List<String> paths;
  DateTime openedAt = DateTime(2026);
  final _sources = <String, String>{};
  String? savedPath;
  String? savedText;
  var saveCount = 0;

  @override
  Future<Workspace> openPath(String path) async {
    final files = [
      for (final filePath in paths)
        DocumentFile(
          absolutePath: filePath,
          relativePath: _workspaceRelativePath(rootPath, filePath),
          kind: DocumentKind.markdown,
          size: _sourceFor(filePath).length,
          lastModified: DateTime(2026),
        ),
    ];
    return Workspace(
      id: rootPath,
      rootPath: rootPath,
      kind: kind,
      openedAt: openedAt,
      activeFilePath: paths.first,
      openFilePaths: [paths.first],
      files: files,
      diagnostics: const [],
    );
  }

  @override
  Future<WorkspaceFileLoad> loadTextWithSnapshot(
    String path, {
    int? maximumBytes,
  }) async {
    final text = _sources[path] ?? _sourceFor(path);
    final decoded = decodeUtf8Document(utf8.encode(text));
    return WorkspaceFileLoad(
      text: decoded.text,
      format: decoded.format,
      snapshot: WorkspaceFileSnapshot(
        modifiedAt: DateTime(2026),
        size: text.length,
        contentHash: path,
      ),
    );
  }

  @override
  Future<Workspace> reparseDocument(
    Workspace workspace,
    DocumentBuffer buffer,
  ) async {
    return workspace.copyWith(diagnostics: const []);
  }

  @override
  Future<bool> fileChangedSince(
    String path,
    WorkspaceFileSnapshot? knownSnapshot,
  ) async {
    return false;
  }

  @override
  Future<WorkspaceFileSnapshot> saveText(String path, String text) async {
    saveCount++;
    savedPath = path;
    savedText = text;
    _sources[path] = text;
    return WorkspaceFileSnapshot(
      modifiedAt: DateTime(2026, 1, 2),
      size: text.length,
      contentHash: text,
    );
  }

  @override
  Future<WorkspaceFileSnapshot> saveTextIfUnchanged(
    String path,
    String text, {
    required WorkspaceFileSnapshot expectedSnapshot,
  }) => saveText(path, text);

  String _sourceFor(String path) => '# ${path.split('/').last}\n';
}

String _workspaceRelativePath(String rootPath, String filePath) {
  final prefix = '$rootPath/';
  return filePath.startsWith(prefix)
      ? filePath.substring(prefix.length)
      : filePath.split('/').last;
}

void _expectTextWithVcsColor(
  WidgetTester tester,
  String text,
  shared.GitFileStatus color,
) {
  final elements = find.text(text).evaluate().toList();
  expect(elements, isNotEmpty);
  final expected = shared.gitFilenameStyle(elements.first, color).color;
  expect(
    elements.where((element) {
      final widget = element.widget;
      return widget is Text && widget.style?.color == expected;
    }),
    isNotEmpty,
  );
}

Future<void> _waitForSearchCondition(
  WidgetTester tester,
  bool Function() condition, {
  int attempts = 300,
  String Function()? debugState,
}) async {
  for (var attempt = 0; attempt < attempts; attempt++) {
    await tester.pump(const Duration(milliseconds: 20));
    if (condition()) return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
  }
  fail('Timed out waiting for workspace search. ${debugState?.call() ?? ''}');
}

BusyMarkSourceEditingController _searchSourceController(WidgetTester tester) =>
    tester
        .widgetList<TextField>(find.byType(TextField))
        .map((field) => field.controller)
        .whereType<BusyMarkSourceEditingController>()
        .single;

Future<({ProviderContainer container})> _pumpSearchRegression(
  WidgetTester tester,
  Map<String, String> sources, {
  Set<String> oversized = const {},
  Set<String> unreadable = const {},
  DocumentViewModePreference mode = DocumentViewModePreference.source,
  LocalHistoryStore? historyStore,
  DocumentRecoveryStore? recoveryStore,
}) async {
  final settings = _MemorySettingsStore()
    ..value = AppSettings.defaults()
        .copyWith(autoSave: false, documentViewMode: mode)
        .toJson();
  final container = workspaceTestContainer(
    overrides: [
      ..._smokeAccentOverrides,
      systemAccentColorProvider.overrideWith((ref) => const Stream.empty()),
      workspaceFileMonitorProvider.overrideWith(
        (ref) => _SearchTestFileMonitor(),
      ),
      localSettingsStoreProvider.overrideWithValue(settings),
      if (recoveryStore != null)
        documentRecoveryStoreProvider.overrideWithValue(recoveryStore),
      if (historyStore != null)
        localHistoryStoreProvider.overrideWithValue(historyStore),
      workspaceServiceProvider.overrideWithValue(
        _SearchRegressionService(
          sources,
          oversized: oversized,
          unreadable: unreadable,
        ),
      ),
      startupPathProvider.overrideWithValue(
        '${_SearchRegressionService.root}/a.md',
      ),
    ],
  );
  addTearDown(() {
    container.dispose();
  });
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const BusyMarkApp()),
  );
  await _waitForSearchCondition(
    tester,
    () =>
        container.read(workspaceControllerProvider).activeBuffer != null &&
        find
            .byKey(const ValueKey('workspace-page-frame'))
            .evaluate()
            .isNotEmpty,
  );
  container
      .read(searchSessionProvider.notifier)
      .open(category: SearchCategory.workspace);
  await tester.pump();
  return (container: container);
}

class _SearchTestFileMonitor extends WorkspaceFileMonitor {
  @override
  Future<void> start({
    required String rootPath,
    required Iterable<String> openFilePaths,
  }) async {}
}

class _SearchRegressionService extends WorkspaceService {
  _SearchRegressionService(
    this.sources, {
    this.oversized = const {},
    this.unreadable = const {},
  });
  static const root = '/tmp/busymark-search-regression';
  final Map<String, String> sources;
  final Set<String> oversized;
  final Set<String> unreadable;
  Future<void> Function(String path)? beforeLoad;

  @override
  Future<Workspace> openPath(String path) async => Workspace(
    id: root,
    rootPath: root,
    kind: WorkspaceKind.markdownFolder,
    openedAt: DateTime(2026),
    activeFilePath: path,
    files: [
      for (final entry in sources.entries)
        DocumentFile(
          absolutePath: '$root/${entry.key}',
          relativePath: entry.key,
          kind: entry.key.endsWith('.cfg')
              ? DocumentKind.config
              : DocumentKind.markdown,
          size: entry.value.length,
          lastModified: DateTime(2026),
        ),
    ],
    diagnostics: const [],
    markdown: markdownParser.parse(
      filePath: path,
      source: sources[p.basename(path)]!,
    ),
  );

  @override
  Future<String> loadText(String path, {int? maximumBytes}) async {
    final name = p.basename(path);
    if (unreadable.contains(name)) {
      throw FileSystemException('unreadable', path);
    }
    // Simulate growth after the workspace scan, visible only at read time.
    if (maximumBytes != null && oversized.contains(name)) {
      throw const WorkspaceFileTooLarge();
    }
    return sources[name]!;
  }

  @override
  Future<WorkspaceFileLoad> loadTextWithSnapshot(
    String path, {
    int? maximumBytes,
  }) async {
    await beforeLoad?.call(path);
    final text = await loadText(path, maximumBytes: maximumBytes);
    return WorkspaceFileLoad(
      text: text,
      snapshot: WorkspaceFileSnapshot(
        modifiedAt: DateTime(2026),
        size: text.length,
        contentHash: text,
      ),
    );
  }
}

class _SearchWorkspaceService extends WorkspaceService {
  const _SearchWorkspaceService(this.source);

  final String source;

  @override
  Future<Workspace> openPath(String path) async {
    final markdown = markdownParser.parse(
      filePath: path,
      source: source,
      mode: MarkdownMode.commonMark,
    );
    return Workspace(
      id: path,
      rootPath: path,
      kind: WorkspaceKind.singleMarkdown,
      openedAt: DateTime(2026),
      activeFilePath: path,
      files: [
        DocumentFile(
          absolutePath: path,
          relativePath: 'search-scroll.md',
          kind: DocumentKind.markdown,
          size: source.length,
          lastModified: DateTime(2026),
        ),
      ],
      diagnostics: markdown.diagnostics,
      markdown: markdown,
    );
  }

  @override
  Future<String> loadText(String path, {int? maximumBytes}) async => source;

  @override
  Future<WorkspaceFileLoad> loadTextWithSnapshot(
    String path, {
    int? maximumBytes,
  }) async {
    return WorkspaceFileLoad(
      text: source,
      snapshot: WorkspaceFileSnapshot(
        modifiedAt: DateTime(2026),
        size: source.length,
        contentHash: 'search',
      ),
    );
  }
}

class _DeferredWorkspaceSearchService extends WorkspaceService {
  _DeferredWorkspaceSearchService();

  static const activePath = '/tmp/busymark-search-active.md';
  static const secondaryPath = '/tmp/busymark-search-secondary.md';
  static const _activeSource = '# Active document\n';

  final Completer<String> _searchRead = Completer<String>();
  int searchReadCount = 0;

  @override
  Future<Workspace> openPath(String path) async {
    final markdown = markdownParser.parse(
      filePath: activePath,
      source: _activeSource,
    );
    return Workspace(
      id: '/tmp/busymark-search-workspace',
      rootPath: '/tmp',
      kind: WorkspaceKind.singleMarkdown,
      openedAt: DateTime(2026),
      activeFilePath: activePath,
      files: [
        DocumentFile(
          absolutePath: activePath,
          relativePath: 'active.md',
          kind: DocumentKind.markdown,
          size: _activeSource.length,
          lastModified: DateTime(2026),
        ),
        DocumentFile(
          absolutePath: secondaryPath,
          relativePath: 'secondary.md',
          kind: DocumentKind.markdown,
          size: 64,
          lastModified: DateTime(2026),
        ),
      ],
      diagnostics: markdown.diagnostics,
      markdown: markdown,
    );
  }

  @override
  Future<String> loadText(String path, {int? maximumBytes}) {
    if (path == secondaryPath) {
      searchReadCount += 1;
      return _searchRead.future;
    }
    return Future.value(_activeSource);
  }

  @override
  Future<WorkspaceFileLoad> loadTextWithSnapshot(
    String path, {
    int? maximumBytes,
  }) async {
    return WorkspaceFileLoad(
      text: _activeSource,
      snapshot: WorkspaceFileSnapshot(
        modifiedAt: DateTime(2026),
        size: _activeSource.length,
        contentHash: 'deferred-search-active',
      ),
    );
  }

  void completeSearchRead(String source) {
    _searchRead.complete(source);
  }
}

shared.GitSnapshot _gitFileHistoryDiffState(String rootPath) =>
    _gitSidebarShortcutState(rootPath);
final _historyCommit = shared.GitCommit(
  oid: shared.GitOid('45a2b81a41822ad4171f62205ef996f5752a3bbd'),
  parents: [shared.GitOid('30af618a6e962623a0098ad6a33b468f33dc49c7')],
  subject: 'File history test commit',
  author: 'BusyMark Test',
  email: 'test@example.invalid',
  date: DateTime(2026),
);
final _sidebarCommit = shared.GitCommit(
  oid: shared.GitOid('21e982c772a5cf43f4a99de6d7db9fb1283f50d1'),
  parents: [],
  subject: 'Sidebar history shortcut commit',
  author: 'BusyMark Test',
  email: 'test@example.invalid',
  date: DateTime(2026),
);
final shared.Json _historyEntry = {
  'commit': _historyCommit.toJson(),
  'pathAtCommit': shared.RepoPath.text('README.md').toJson(),
  'pathInParent': shared.RepoPath.text('README.md').toJson(),
};

shared.GitSnapshot _gitDiffState(String rootPath) =>
    testGitSnapshot(testGitRepository(rootPath), [testGitChange('README.md')]);

shared.GitSnapshot _gitSidebarShortcutState(String rootPath) =>
    testGitSnapshot(testGitRepository(rootPath));

SharedGitReadFixture _shellGitClient(shared.GitSnapshot? snapshot) =>
    SharedGitReadFixture(
      snapshot,
      commits: [_sidebarCommit],
      fileHistory: [_historyEntry],
    );

Future<({String bundle, String storage})> _createSettingsSpellingFixture(
  Directory temporary,
) async {
  final bundle = await createSpellingTestBundle(temporary);
  final storage = p.join(temporary.path, 'dictionary-storage');
  final catalogFile = File(p.join(bundle, 'dictionaries.json'));
  final catalog =
      jsonDecode(await catalogFile.readAsString()) as Map<String, Object?>;
  final dictionaries = catalog['dictionaries']! as List<Object?>;
  final english = Map<String, Object?>.from(
    dictionaries.single! as Map<Object?, Object?>,
  );
  dictionaries.add({
    ...english,
    'resourceId': 'fr-Test',
    'id': 'fr-Test',
    'locales': ['fr-Test'],
    'label': 'Test French',
  });
  await catalogFile.writeAsString(jsonEncode(catalog));

  final downloaded = Directory(p.join(storage, 'downloaded', 'en-Test'));
  final installedManifest =
      jsonDecode(
            await File(p.join(downloaded.path, 'manifest.json')).readAsString(),
          )
          as Map<String, Object?>;
  final imported = Directory(p.join(storage, 'imported', 'local-Test'));
  await imported.create(recursive: true);
  await File(
    p.join(downloaded.path, 'dictionary.aff'),
  ).copy(p.join(imported.path, 'dictionary.aff'));
  await File(
    p.join(downloaded.path, 'dictionary.dic'),
  ).copy(p.join(imported.path, 'dictionary.dic'));
  await File(p.join(imported.path, 'manifest.json')).writeAsString(
    jsonEncode({
      ...installedManifest,
      'kind': 'imported',
      'resourceId': 'local-Test',
      'id': 'local-Test',
      'locales': ['local-Test'],
      'label': 'Local Test English',
      'sourceRevision': 'local-import',
    }),
  );

  final invalid = Directory(p.join(storage, 'imported', 'xx-Test'));
  await invalid.create(recursive: true);
  await File(p.join(invalid.path, 'manifest.json')).writeAsString(
    jsonEncode({
      ...installedManifest,
      'kind': 'imported',
      'resourceId': 'xx-Test',
      'id': 'xx-Test',
      'locales': ['xx-Test'],
      'label': 'Broken import',
      'sourceRevision': 'local-import',
    }),
  );
  return (bundle: bundle, storage: storage);
}

class _SettingsSpellingHarness {
  _SettingsSpellingHarness({
    required this.temporary,
    required this.container,
    required this.spelling,
    this.projectSpellingPath,
  });

  final Directory temporary;
  final ProviderContainer container;
  final SpellingSessionController spelling;
  final String? projectSpellingPath;

  Future<void> dispose() async {
    container.dispose();
    if (await temporary.exists()) {
      await temporary.delete(recursive: true);
    }
  }
}

Future<_SettingsSpellingHarness> _pumpSettingsSpellingHarness(
  WidgetTester tester, {
  required _MemorySettingsStore settingsStore,
  required SpellingDictionaryFileDownload downloadFile,
  String? projectLanguage,
  SpellingCatalogLoader? catalogLoader,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(800, 900);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);

  late Directory temporary;
  late SpellingSessionController spelling;
  Workspace? workspace;
  String? projectSpellingPath;
  await tester.runAsync(() async {
    temporary = await Directory.systemTemp.createTemp(
      'busymark-settings-language-transaction-',
    );
    final fixture = await _createSettingsSpellingFixture(temporary);
    if (projectLanguage != null) {
      final projectRoot = Directory(p.join(temporary.path, 'project'));
      await projectRoot.create(recursive: true);
      await File(
        p.join(projectRoot.path, 'document.md'),
      ).writeAsString('# Project\n');
      projectSpellingPath = p.join(
        projectRoot.path,
        '.busymark',
        'spelling.json',
      );
      final projectFile = File(projectSpellingPath!);
      await projectFile.parent.create(recursive: true);
      await projectFile.writeAsString(
        jsonEncode({
          'schemaVersion': 1,
          'revision': 1,
          'projectLanguage': projectLanguage,
          'words': <String, Object?>{},
        }),
      );
      workspace = await const WorkspaceService().openPath(projectRoot.path);
    }
    spelling = SpellingSessionController(
      catalogLoader: catalogLoader ?? SpellingDictionaryCatalog.load,
      bundledRoot: fixture.bundle,
      applicationSupportRoot: p.join(temporary.path, 'support'),
      dictionaryStorageRoot: fixture.storage,
      verifyDictionaryChecksums: false,
      dictionaryDownloader: SpellingDictionaryDownloader(
        downloadFile: downloadFile,
      ),
    );
    await spelling.prepareSettings(workspace);
  });

  final container = workspaceTestContainer(
    overrides: [
      ..._smokeAccentOverrides,
      localSettingsStoreProvider.overrideWithValue(settingsStore),
      systemAccentColorProvider.overrideWith((ref) => const Stream.empty()),
      spellingSessionControllerProvider.overrideWith((ref) => spelling),
      if (workspace != null)
        startupPathProvider.overrideWithValue(workspace!.rootPath),
    ],
  );
  final preparedWorkspace = workspace;
  if (preparedWorkspace != null) {
    await tester.runAsync(
      () => container
          .read(workspaceControllerProvider.notifier)
          .openPath(preparedWorkspace.rootPath),
    );
    expect(
      container.read(workspaceControllerProvider).workspace?.rootPath,
      preparedWorkspace.rootPath,
    );
  }
  container.read(appRouterProvider).go('/settings?page=editor');
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const BusyMarkApp()),
  );
  await tester.pump();
  for (var attempt = 0; attempt < 20; attempt += 1) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  container.read(appRouterProvider).go('/settings?page=editor');
  await tester.pump();
  for (var attempt = 0; attempt < 10; attempt += 1) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  final l10n = AppLocalizationsEn();
  await _pumpUntilFound(tester, find.byTooltip(l10n.defaultSpellingLanguage));
  if (preparedWorkspace != null) {
    expect(
      container.read(workspaceControllerProvider).workspace?.rootPath,
      preparedWorkspace.rootPath,
    );
  }

  return _SettingsSpellingHarness(
    temporary: temporary,
    container: container,
    spelling: spelling,
    projectSpellingPath: projectSpellingPath,
  );
}

Future<void> _selectSpellingLanguage(
  WidgetTester tester, {
  required String selectorTooltip,
  required String languageLabel,
}) async {
  await tester.ensureVisible(find.byTooltip(selectorTooltip));
  await _pumpSettingsUi(tester);
  final selector = _spellingLanguageSelector(tester, selectorTooltip);
  final languageId = selector.options
      .singleWhere((option) => option.label == languageLabel)
      .value;
  // The selection can start a dictionary transaction after dialog confirmation.
  // Its real filesystem work must not wait for a widget pump after every await.
  await tester.runAsync(() async => selector.onSelected(languageId));
  await _pumpSettingsUi(tester);
}

Future<void> _openImportDictionaryPrompt(WidgetTester tester) async {
  final import = find.byKey(const ValueKey('import-spelling-dictionary'));
  if (import.evaluate().isEmpty) {
    final dictionariesNavigation = find.byKey(
      const ValueKey('settings-spelling-dictionaries'),
    );
    await tester.ensureVisible(dictionariesNavigation);
    await tester.tap(dictionariesNavigation);
    await _pumpUntilFound(tester, import);
  }
  await tester.ensureVisible(import);
  await _pumpSettingsUi(tester);
  // The async import flow resumes after the native picker and modal dialog.
  // Start it in the real zone so I/O continuations do not require fake frames.
  await tester.runAsync(() => tester.tap(import));
  await _pumpUntilFound(tester, find.byType(BusyMarkDialogShell));
}

BusyMarkPopupSelector<String> _spellingLanguageSelector(
  WidgetTester tester,
  String tooltip,
) {
  return tester.widget<BusyMarkPopupSelector<String>>(
    find.byWidgetPredicate(
      (widget) =>
          widget is BusyMarkPopupSelector<String> && widget.tooltip == tooltip,
    ),
  );
}

Future<void> _pumpUntilCondition(
  WidgetTester tester,
  bool Function() condition, {
  Duration timeout = const Duration(seconds: 5),
  String Function()? diagnostics,
}) async {
  final deadline = DateTime.now().add(timeout);

  while (!condition() && DateTime.now().isBefore(deadline)) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    // I/O progresses in runAsync; UI transitions and retry timers need the
    // test frame clock to advance as well. A zero-duration pump freezes them.
    await tester.pump(const Duration(milliseconds: 25));
  }
  expect(
    condition(),
    isTrue,
    reason: 'deadline exceeded. ${diagnostics?.call() ?? ''}',
  );
  await _pumpSettingsUi(tester);
}

Future<void> _pumpSettingsUi(WidgetTester tester) async {
  await tester.pump();
  for (var attempt = 0; attempt < 6; attempt += 1) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _copySettingsDictionaryDownload({
  required Uri source,
  required File destination,
  required int expectedBytes,
  required SpellingDictionaryDownloadCancellation cancellation,
  required void Function(int receivedBytes) onProgress,
}) async {
  cancellation.throwIfCancelled();
  final fileName = source.path.endsWith('.aff') ? 'test.aff' : 'test.dic';
  final sourceFile = File(
    p.join(
      Directory.current.path,
      'packages',
      'busymark_spellcheck_native',
      'test',
      'fixtures',
      fileName,
    ),
  );
  final bytes = await sourceFile.readAsBytes();
  if (bytes.length != expectedBytes) {
    throw StateError('Test dictionary size does not match its catalog.');
  }
  await destination.writeAsBytes(bytes, flush: true);
  onProgress(bytes.length);
}

class _MemorySettingsStore implements LocalSettingsStore {
  bool failSaves = false;
  Map<String, Object?> value = <String, Object?>{};

  @override
  Future<Map<String, Object?>> load() async => value;

  @override
  Future<void> save(Map<String, Object?> json) async {
    if (failSaves) throw const FileSystemException('Fixture save failed');
    value = json;
  }
}

class _GatedRecentSettingsStore extends _MemorySettingsStore {
  _GatedRecentSettingsStore({required this.fail});
  final bool fail;
  final entered = Completer<void>();
  final release = Completer<void>();
  @override
  Future<void> save(Map<String, Object?> json) async {
    if ((json['recentWorkspaces'] as List?)?.isNotEmpty == true) {
      if (!entered.isCompleted) entered.complete();
      await release.future;
      if (fail) {
        throw StateError('injected recent-workspace persistence failure');
      }
    }
    await super.save(json);
  }
}

class _WindowDiscardSessionGate extends MemoryDocumentSessionStore {
  bool arm = false;
  final started = Completer<void>();
  final resume = Completer<void>();

  @override
  Future<void> save(WorkspaceSessionSnapshot snapshot) async {
    if (arm) {
      arm = false;
      started.complete();
      await resume.future;
    }
    await super.save(snapshot);
  }
}

class _FakeNativeWindowController implements NativeWindowController {
  final preventCloseValues = <bool>[];
  final fullScreenValues = <bool>[];
  final listeners = <WindowListener>[];
  var closeCount = 0;
  var fullScreen = false;

  @override
  Future<void> setPreventClose(bool value) async {
    preventCloseValues.add(value);
  }

  @override
  Future<void> close() async {
    closeCount++;
  }

  @override
  Future<bool> isFullScreen() async => fullScreen;

  @override
  Future<void> setFullScreen(bool value) async {
    fullScreen = value;
    fullScreenValues.add(value);
  }

  @override
  void addListener(WindowListener listener) {
    listeners.add(listener);
  }

  @override
  void removeListener(WindowListener listener) {
    listeners.remove(listener);
  }
}

// Smoke tests exercise application behavior with deterministic external accent
// I/O. The production coordinator/provider still run; readiness, deadline and
// GTK/portal event behavior are covered by the focused Linux accent tests.
final _smokeAccentOverrides = [
  sharedGitDraftStoreProvider.overrideWith((_) => shared.MemoryGitDraftStore()),
  sharedGitClientFactoryProvider.overrideWithValue(
    ({required authorize, prompts}) => _shellGitClient(null),
  ),
  linuxGtkAccentSourceProvider.overrideWithValue(
    const _UnavailableAccentSource(),
  ),
  linuxPortalAccentSourceProvider.overrideWithValue(
    const _UnavailableAccentSource(),
  ),
];

class _SearchableGitReadFixture extends SharedGitReadFixture {
  _SearchableGitReadFixture(super.state)
    : super(commits: [_sidebarCommit], fileHistory: [_historyEntry]);
  Completer<void>? discoveryGate;
  shared.GitException? discoveryError;
  final discoveryEntered = Completer<void>();
  @override
  Future<shared.RepositoryId?> discover(
    String localPath, {
    shared.GitCancellation? cancellation,
  }) async {
    if (!discoveryEntered.isCompleted) discoveryEntered.complete();
    await discoveryGate?.future;
    final error = discoveryError;
    discoveryError = null;
    if (error != null) throw error;
    return repository;
  }

  @override
  Future<shared.GitContent> content(
    shared.RepositoryId repository,
    shared.RepoPath path,
    shared.ContentVersion version, {
    shared.GitCancellation? cancellation,
  }) async => shared.GitContent(
    path: path,
    version: version,
    availability: shared.ContentAvailability.present,
    token: version.kind.name,
    mode: '100644',
    bytes: utf8.encode(
      version.kind == shared.ContentKind.indexVersion
          ? '# Before\nold text\n'
          : '# After\nneedle comparison\n',
    ),
  );
}

class _FilesStagingFixture extends _SearchableGitReadFixture {
  _FilesStagingFixture(super.state);

  late bool Function(shared.RepositoryId) authorize;
  shared.StagePaths? staged;

  @override
  Future<shared.GitOutcome> mutate(
    shared.RepositoryId repository,
    shared.GitMutation request, {
    shared.GitCancellation? cancellation,
    void Function(shared.GitProgress)? onProgress,
  }) async {
    expect(authorize(repository), isTrue);
    staged = request as shared.StagePaths;
    final change = shared.GitChange(
      path: staged!.paths.single,
      index: 'M',
      worktree: '.',
    );
    state = testGitSnapshot(repository, [change]);
    return shared.GitOutcome(
      phase: shared.GitOperationPhase.completed,
      snapshot: await status(repository),
    );
  }
}

class _UnavailableAccentSource implements LinuxAccentSource {
  const _UnavailableAccentSource();
  @override
  Stream<Color?> watchAccentColor() => Stream.value(null);
}

Future<void> _selectShortcutSettingsPage(WidgetTester tester) async {
  final nav = find.byKey(
    const ValueKey('settings-navigation-keyboardShortcuts'),
  );
  if (nav.evaluate().isNotEmpty) {
    await tester.tap(nav);
  } else {
    final l10n = AppLocalizations.of(
      tester.element(find.byType(SettingsScreen)),
    );
    await tester.tap(find.byKey(const ValueKey('settings-page-selector')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.keyboardShortcuts).last);
  }
  await tester.pumpAndSettle();
}

Future<void> _revealShortcutRow(WidgetTester tester, String id) async {
  final list = find.byKey(const ValueKey('settings-shortcut-list'));
  final scrollable = find
      .descendant(of: list, matching: find.byType(Scrollable))
      .first;
  await tester.drag(scrollable, const Offset(0, 20000));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    find.byKey(ValueKey('shortcut-edit-$id')),
    300,
    scrollable: scrollable,
    maxScrolls: 100,
  );
  await tester.pumpAndSettle();
}

Future<void> _browseShortcutRow(WidgetTester tester, String id) async {
  await _revealShortcutRow(tester, id);
  await tester.tap(find.byKey(ValueKey('shortcut-edit-$id')));
  await tester.pumpAndSettle();
}

class _GatedRecoveryAdoptionStore extends MemoryDocumentRecoveryStore {
  final adopted = Completer<void>();
  final release = Completer<void>();
  @override
  Future<List<DocumentRecoveryAdoption>> adoptEntries(
    List<DocumentRecoveryEntry> entries,
  ) async {
    final result = await super.adoptEntries(entries);
    adopted.complete();
    await release.future;
    return result;
  }
}

class _WindowCloseRecoveryStore extends MemoryDocumentRecoveryStore {
  Future<void> Function()? afterCheckpoint;
  bool failWrites = false;

  @override
  Future<void> writeEntries(List<DocumentRecoveryEntry> entries) {
    if (failWrites) throw const FileSystemException('disk full');
    return super.writeEntries(entries);
  }

  @override
  Future<void> markCleanShutdown() async {
    await super.markCleanShutdown();
    await afterCheckpoint?.call();
  }
}

class _DraftDuringShutdownController extends WorkspaceController {
  VoidCallback? onBeforeCloseFreeze;
  @override
  Future<void> markCleanShutdown({Future<bool> Function()? beginClose}) =>
      super.markCleanShutdown(
        beginClose: beginClose == null
            ? null
            : () {
                onBeforeCloseFreeze?.call();
                return beginClose();
              },
      );
}

class _ComparisonTabReadFixture extends _SearchableGitReadFixture {
  _ComparisonTabReadFixture(super.state);
  @override
  Future<shared.GitContent> content(
    shared.RepositoryId repository,
    shared.RepoPath path,
    shared.ContentVersion version, {
    shared.GitCancellation? cancellation,
  }) => version.kind == shared.ContentKind.absent
      ? Future.value(
          shared.GitContent(
            path: path,
            version: version,
            availability: shared.ContentAvailability.absent,
            token: 'absence',
          ),
        )
      : super.content(repository, path, version, cancellation: cancellation);
  @override
  Future<List<shared.GitChange>> changedFiles(
    shared.RepositoryId repository,
    shared.GitOid revision, {
    shared.GitOid? parent,
  }) async => [
    shared.GitChange(
      path: shared.RepoPath.text('README.md'),
      index: 'M',
      worktree: '.',
    ),
  ];
}

SharedGitTabs _comparisonTabs(ProviderContainer container) =>
    container.read(sharedGitReviewProvider)[container
        .read(workspaceControllerProvider)
        .workspace
        ?.id] ??
    const SharedGitTabs();

Future<void> _chooseInspectorCommit(WidgetTester tester, String subject) async {
  await tester.tap(find.byKey(const ValueKey('git-select-another-commit')));
  await pumpUntil(
    tester,
    () => find.text(subject).evaluate().isNotEmpty,
    operation: 'load the existing history selector',
  );
  await tester.tap(find.text(subject).last);
  await tester.pumpAndSettle();
  final confirm = find.widgetWithText(
    shared.GitButton,
    shared.GitMessages.selectThisCommit,
  );
  expect(confirm, findsOneWidget);
  expect(tester.widget<shared.GitButton>(confirm).onPressed, isNotNull);
  await tester.tap(confirm);
  await tester.pumpAndSettle();
}

Future<void> _chooseNativeSidebar(WidgetTester tester, String label) async {
  const channel = MethodChannel('busymark/native_menus');
  var selected = false;
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
    call,
  ) async {
    if (call.method == 'dismiss') return true;
    final entries = (call.arguments as Map)['entries'] as List;
    final index = entries.indexWhere(
      (entry) => (entry as Map)['label'] == label,
    );
    expect(index, greaterThanOrEqualTo(0));
    expect((entries[index] as Map)['enabled'], isTrue);
    selected = true;
    return index;
  });
  try {
    await tester.tap(find.byKey(const ValueKey('workspace-sidebar-view-menu')));
    await tester.pump();
    expect(selected, isTrue);
    // Finish the menu callback without waiting for the newly opened view
    // to stop animating during real filesystem/Git loading. Callers wait for
    // the domain state they need.
    await tester.pump();
  } finally {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      null,
    );
  }
}

Future<void> _chooseNativeGitMenu(
  WidgetTester tester,
  Finder trigger,
  String label, {
  int buttons = kPrimaryButton,
}) async {
  const channel = MethodChannel('busymark/native_menus');
  var selected = false;
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
    call,
  ) async {
    if (call.method == 'dismiss') return true;
    final entries = (call.arguments as Map)['entries'] as List;
    final index = entries.indexWhere(
      (entry) => (entry as Map)['label'] == label,
    );
    expect(index, greaterThanOrEqualTo(0));
    selected = true;
    return index;
  });
  try {
    await tester.tap(trigger, buttons: buttons);
    await pumpUntil(
      tester,
      () => selected,
      operation: 'choose native Git action $label',
    );
  } finally {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      null,
    );
  }
}

class _HistoryComparisonReadFixture extends _ComparisonTabReadFixture {
  _HistoryComparisonReadFixture(super.state);
  @override
  List<shared.GitCommit> get commits => [_historyCommit];
  @override
  List<shared.Json> get fileHistory => [_historyEntry];
  @override
  Future<shared.GitContent> content(
    shared.RepositoryId repository,
    shared.RepoPath path,
    shared.ContentVersion version, {
    shared.GitCancellation? cancellation,
  }) async {
    if (version.kind == shared.ContentKind.absent) {
      return super.content(
        repository,
        path,
        version,
        cancellation: cancellation,
      );
    }
    final entry = _historyCommit;
    return shared.GitContent(
      path: path,
      version: version,
      availability: shared.ContentAvailability.present,
      token: version.label,
      mode: '100644',
      bytes: utf8.encode(
        version.revision?.value == entry.parents.single.value
            ? '# Before\nold text\n'
            : '# After\nneedle comparison\n',
      ),
    );
  }
}

// View navigation in lifecycle/geometry tests uses the same command registry as
// the palette. Selector keyboard dispatch has its own regression coverage.
Future<void> _executeViewCommand(WidgetTester tester, String id) async {
  final context = tester.element(find.byType(WorkspaceScreen));
  final container = ProviderScope.containerOf(context, listen: false);
  await container.read(busyMarkCommandRegistryProvider).execute(id);
}

Future<void> _withControlledImageClient(
  Future<void> Function(ControlledImageHttpClient) run,
) async {
  final previous = debugNetworkImageHttpClientProvider;
  final client = ControlledImageHttpClient();
  final cache = PaintingBinding.instance.imageCache;
  cache.clear();
  cache.clearLiveImages();
  debugNetworkImageHttpClientProvider = () => client;
  try {
    await run(client);
  } finally {
    debugNetworkImageHttpClientProvider = previous;
    cache.clear();
    cache.clearLiveImages();
  }
}

Future<
  ({
    ProviderContainer container,
    WorkspaceController controller,
    _TabbedWorkspaceService service,
    _SearchableGitReadFixture sharedClient,
    List<String> paths,
  })
>
_tabWorkspace(
  WidgetTester tester, {
  int count = 3,
  bool git = false,
  bool openGitComparisons = true,
  bool trustGit = true,
  bool descendantWorkspace = false,
  bool switchingWorkspace = false,
  bool delayDiscovery = false,
  bool hasRepository = true,
  shared.GitException? discoveryError,
  bool nestedRepository = false,
  WorkspaceKind kind = WorkspaceKind.markdownFolder,
}) async {
  final temp = Directory.systemTemp.createTempSync('busymark_tab_actions_');
  addTearDown(() => temp.deleteSync(recursive: true));
  final workspaceRoot = descendantWorkspace ? '${temp.path}/docs' : temp.path;
  Directory(workspaceRoot).createSync(recursive: true);
  final paths = [
    for (var i = 0; i < count; i++)
      '$workspaceRoot/${['a space 文.md', 'b.md', 'c.md'][i]}',
  ];
  for (final path in paths) {
    File(path).writeAsStringSync('# Original\n');
  }
  final service = switchingWorkspace
      ? _SwitchingTabbedWorkspaceService(temp.path)
      : _TabbedWorkspaceService(
          rootPath: workspaceRoot,
          paths: paths,
          kind: kind,
        );
  final repositoryRoot = nestedRepository ? '${temp.path}/nested' : temp.path;
  Directory(repositoryRoot).createSync(recursive: true);
  final gitState = _gitDiffState(repositoryRoot);
  final sharedClient = _SearchableGitReadFixture(
    hasRepository ? gitState : null,
  );
  if (delayDiscovery) sharedClient.discoveryGate = Completer<void>();
  sharedClient.discoveryError = discoveryError;
  final container = workspaceTestContainer(
    overrides: [
      ..._smokeAccentOverrides.skip(git ? 2 : 0),
      bookmarkStoreProvider.overrideWithValue(
        BookmarkStore(file: File(p.join(temp.path, 'data', 'bookmarks.json'))),
      ),
      if (git)
        sharedGitDraftStoreProvider.overrideWithValue(
          shared.MemoryGitDraftStore(),
        ),
      if (git)
        sharedGitClientFactoryProvider.overrideWithValue(
          ({required authorize, prompts}) => sharedClient,
        ),
      localSettingsStoreProvider.overrideWithValue(
        _MemorySettingsStore()
          ..value = AppSettings.defaults()
              .copyWith(
                autoSave: false,
                validateOnEdit: false,
                documentViewMode: DocumentViewModePreference.source,
              )
              .toJson(),
      ),
      workspaceServiceProvider.overrideWithValue(service),
      startupPathProvider.overrideWithValue(workspaceRoot),
    ],
  );
  if (git && trustGit) {
    await container
        .read(appSettingsControllerProvider.notifier)
        .trustGitWorkspace(temp.path);
  }
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const BusyMarkApp()),
  );
  // Workspace identity is published before asynchronous monitor setup ends.
  // Finish that real I/O before opening more tabs; a fake-clock settle cannot
  // complete it and would keep animating the startup loading indicator.
  await _waitForTabAction(tester, () {
    final state = container.read(workspaceControllerProvider);
    return state.workspace != null && !state.isLoading;
  });
  final controller = container.read(workspaceControllerProvider.notifier);
  await _tabOperation(tester, () async {
    for (final path in paths.skip(1)) {
      await controller.openActiveFile(path);
    }
  });
  await tester.pumpAndSettle();
  if (git && openGitComparisons) {
    final workspace = container.read(workspaceControllerProvider).workspace!;
    final comparisons = [
      for (final path in ['README.md', 'guide.md'])
        shared.GitComparison(
          shared.RepoPath.text(path),
          const shared.ContentVersion.index(),
          const shared.ContentVersion.working(),
        ),
    ];
    for (final comparison in comparisons) {
      container
          .read(sharedGitReviewProvider.notifier)
          .open(
            workspace.id,
            SharedGitReview(
              sharedClient.repository!,
              comparison: comparison,
              reviewedFiles: comparisons,
              reviewToken: sharedClient.snapshotToken,
            ),
          );
    }
    await pumpUntil(
      tester,
      () => find
          .descendant(
            of: find.byType(shared.GitDiffView),
            matching: find.byType(SelectableRegion),
          )
          .evaluate()
          .isNotEmpty,
      operation: 'attach first-class comparison tabs',
    );
  }
  return (
    container: container,
    controller: controller,
    service: service,
    sharedClient: sharedClient,
    paths: paths,
  );
}
