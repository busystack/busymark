import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:path/path.dart' as p;

import '../core/anchored_path_guard.dart';
import '../core/atomic_file_writer.dart';
import '../core/save_destination.dart';
import '../core/busymark_exception.dart';
import '../core/debug_log.dart';
import '../core/diagnostic.dart';
import '../core/linux_atomic_file_api.dart';
import '../core/linux_file_identity.dart';
import '../core/recoverable_file_replacement.dart';
import '../core/local_image_resolver.dart';
import '../core/path_utils.dart';
import '../markup/busymark_document.dart';
import '../markdown/document_outline.dart';
import '../markup/markdown_model.dart';
import '../markdown/markdown_parser.dart';
import '../preview/preview_model.dart';
import '../writerside/writerside_module_service.dart';
import '../writerside/writerside_document_renderer.dart';
import '../writerside/writerside_document_resolver.dart';
import '../writerside/writerside_instance_service.dart';
import '../writerside/writerside_model.dart';
import '../writerside/writerside_project_creator.dart';
import '../writerside/writerside_project.dart';
import '../writerside/writerside_input_snapshot.dart';
import '../writerside/writerside_toc_editor.dart';
import '../writerside/writerside_topic_creator.dart';
import '../writerside/writerside_topic_file_editor.dart';
import '../writerside/writerside_topic_removal_service.dart';
import '../document/workspace_model.dart';
import '../document/text_format_metadata.dart';
import '../writerside/writerside_toc_presentation.dart';
import '../writerside/writerside_title_editor.dart';
import '../writerside/writerside_parsers.dart';
import '../markdown/writerside_document_parser.dart';
import '../document/document_buffer.dart';

class WritersideTitleEditSession {
  const WritersideTitleEditSession({
    required this.topic,
    required this.topicModuleRoot,
    required this.instanceId,
    required this.treePath,
    required this.tocPath,
    required this.identity,
    required this.topicLoad,
    required this.treeLoad,
  });
  final WritersideTopic topic;
  final String topicModuleRoot;
  final String instanceId;
  final String treePath;
  final List<int> tocPath;
  final WritersideTocNodeIdentity identity;
  final WorkspaceFileLoad topicLoad;
  final WorkspaceFileLoad treeLoad;
}

class WorkspaceFileTooLarge implements Exception {
  const WorkspaceFileTooLarge();
}

class WorkspaceBatchTextWrite {
  const WorkspaceBatchTextWrite({
    required this.path,
    required this.text,
    required this.expectedSnapshot,
    required this.format,
    this.mixedNormalization,
  });

  final String path;
  final String text;
  final WorkspaceFileSnapshot expectedSnapshot;
  final TextFormatMetadata format;
  final LineEndingNormalization? mixedNormalization;
}

class WorkspaceBatchWriteConflict implements Exception {
  const WorkspaceBatchWriteConflict(this.path);

  final String path;
}

class WorkspaceBatchPartialApplicationFile {
  const WorkspaceBatchPartialApplicationFile({
    required this.targetPath,
    required this.preservedPath,
  });

  final String targetPath;
  final String preservedPath;
}

class WorkspaceBatchPartialApplicationConflict implements Exception {
  const WorkspaceBatchPartialApplicationConflict({
    required this.files,
    required this.cause,
  });

  final List<WorkspaceBatchPartialApplicationFile> files;
  final Object cause;
}

bool _sameStringList(List<String> first, List<String> second) {
  if (first.length != second.length) return false;
  for (var index = 0; index < first.length; index += 1) {
    if (first[index] != second[index]) return false;
  }
  return true;
}

class WorkspaceService {
  const WorkspaceService({
    this.markdownParser = const MarkdownParser(),
    this.previewBuilder = const MarkdownPreviewBuilder(),
    WritersideModuleService? writersideService,
    this.writersideProjectCreator = const WritersideProjectCreator(),
    this.writersideInstanceService = const WritersideInstanceService(),
    this.writersideTopicCreator = const WritersideTopicCreator(),
    this.writersideTocEditor = const WritersideTocEditor(),
    this.writersideTopicFileEditor = const WritersideTopicFileEditor(),
    this.writersideTopicRemovalService = const WritersideTopicRemovalService(),
    this.writersideDocumentResolver = const WritersideDocumentResolver(),
    this.writersideDocumentRenderer = const WritersideDocumentRenderer(),
    this.scanOptions = const WorkspaceScanOptions(),
    this.directoryLister,
    Future<void> Function(String targetPath)? beforeNewFilePublish,
    this.beforeDisplacedValidation,
    this.onFileReplacement,
    Future<void> Function(String targetPath, int committedCount)?
    afterBatchFileCommit,
  }) : writersideService = writersideService ?? const WritersideModuleService(),
       _useWorkspaceScanOptionsForWriterside = writersideService == null,
       _beforeNewFilePublish = beforeNewFilePublish,
       _afterBatchFileCommit = afterBatchFileCommit;

  final Future<void> Function(String targetPath, String displacedPath)?
  beforeDisplacedValidation;

  /// Only a successful, verified exchange continues the previous file identity.
  final Future<void> Function(String path, String previous, String published)?
  onFileReplacement;

  String? _identity(String path) {
    if (onFileReplacement == null) return null;
    try {
      return LinuxFileIdentity.read(path);
    } on FileSystemException {
      return null;
    }
  }

  Future<void> _notifyReplacement(
    String path,
    String? previous,
    String? published,
  ) async {
    if (previous == null || published == null || _identity(path) != published) {
      return;
    }
    try {
      await onFileReplacement?.call(path, previous, published);
    } on Object catch (error, stack) {
      busyMarkDebugLogError(
        '[BusyMark] File identity update failed',
        error,
        stack,
      );
    }
  }

  final MarkdownParser markdownParser;
  final MarkdownPreviewBuilder previewBuilder;
  final WritersideModuleService writersideService;
  final WritersideProjectCreator writersideProjectCreator;
  final WritersideInstanceService writersideInstanceService;
  final WritersideTopicCreator writersideTopicCreator;
  final WritersideTocEditor writersideTocEditor;
  final WritersideTopicFileEditor writersideTopicFileEditor;
  final WritersideTopicRemovalService writersideTopicRemovalService;
  final WritersideDocumentResolver writersideDocumentResolver;
  final WritersideDocumentRenderer writersideDocumentRenderer;
  final WorkspaceScanOptions scanOptions;
  final WorkspaceDirectoryLister? directoryLister;
  final bool _useWorkspaceScanOptionsForWriterside;
  final Future<void> Function(String targetPath)? _beforeNewFilePublish;
  final Future<void> Function(String targetPath, int committedCount)?
  _afterBatchFileCommit;

  Workspace createUntitledMarkdown({String source = ''}) {
    const fileName = '';
    final now = DateTime.now();
    final markdown = markdownParser.parse(filePath: fileName, source: source);
    return Workspace(
      id: 'untitled:${now.microsecondsSinceEpoch}',
      rootPath: '',
      kind: WorkspaceKind.untitledMarkdown,
      openedAt: now,
      files: const [],
      diagnostics: markdown.diagnostics,
      markdown: markdown,
    );
  }

  Future<Workspace> openPath(String inputPath) async {
    final path = normalizePath(inputPath);
    final fileType = await FileSystemEntity.type(path);
    _logOpenPathDiagnostics(inputPath, path, fileType);
    if (fileType == FileSystemEntityType.file) {
      final canonicalPath = p.normalize(
        await File(path).resolveSymbolicLinks(),
      );
      return _openSingleMarkdown(canonicalPath);
    }
    if (fileType != FileSystemEntityType.directory) {
      throw BusyMarkException(
        'workspace.path-does-not-exist',
        args: {'path': path},
      );
    }
    final canonicalPath = p.normalize(
      await Directory(path).resolveSymbolicLinks(),
    );
    return _openDirectory(canonicalPath, preferredModuleRoot: canonicalPath);
  }

  Future<DocumentFile?> resolveWorkspaceDocument(
    Workspace workspace,
    String candidatePath,
  ) async {
    final anchor = await _workspacePathAnchor(workspace);
    final resolution = await _resolveWorkspacePath(
      anchor,
      candidatePath,
      allowRoot: false,
    );
    if (resolution.type != FileSystemEntityType.file) {
      return null;
    }
    final relativePath = p.relative(resolution.path, from: anchor.rootPath);
    if (p
        .split(relativePath)
        .any(versionControlMetadataDirectoryNames.contains)) {
      throw BusyMarkException(
        'workspace.file-operation-outside-root',
        args: {'path': resolution.path},
      );
    }
    return _documentFile(resolution.path, anchor.rootPath);
  }

  Future<Workspace> createWritersideProject(
    WritersideProjectCreateRequest request,
  ) async => (await publishWritersideProject(
    request,
    authorize: () async => true,
    canPublish: () => true,
    accept: (workspace, _) async => workspace,
  ))!;

  Future<T?> publishWritersideProject<T>(
    WritersideProjectCreateRequest request, {
    required Future<bool> Function() authorize,
    required bool Function() canPublish,
    required Future<T?> Function(Workspace, bool Function() isCurrent) accept,
  }) => writersideProjectCreator.createTransaction(
    request,
    authorize: authorize,
    canPublish: canPublish,
    accept: (project, isCurrent) async {
      final workspace = await _openDirectory(
        project.rootPath,
        activeFilePath: project.startTopicPath,
      );
      return isCurrent() ? accept(workspace, isCurrent) : null;
    },
  );

  Future<WritersideTopicCreateResult> createWritersideTopic(
    Workspace workspace,
    WritersideTopicCreateRequest request, {
    String? instanceTreePath,
    String? initialSource,
    Future<void> Function()? validateBeforePublish,
  }) async {
    if (workspace.kind != WorkspaceKind.writersideModule ||
        workspace.writersideModule == null) {
      throw const BusyMarkException('writerside.topic.module-not-open');
    }
    final module = await _currentWritersideModule(workspace);
    if (module.instances.isEmpty) {
      throw const BusyMarkException('writerside.topic.instance-tree-missing');
    }
    final instance = _writersideInstanceForTree(module, instanceTreePath);
    var topicsRootDir = module.config.topicsDir;
    if (request.placement != WritersideTopicCreatePlacement.root) {
      final referenceTopic = request.referenceTopic;
      final topic = referenceTopic == null
          ? null
          : module.topicByReference(referenceTopic);
      if (topic != null) {
        final relativeRoot = p.relative(topic.topicRoot, from: module.rootPath);
        if (relativeRoot != '.' && !relativeRoot.startsWith('../')) {
          topicsRootDir = relativeRoot;
        }
      }
    }
    final result = await writersideTopicCreator.create(
      WritersideTopicCreateTarget(
        rootPath: module.rootPath,
        treePath: instance.sourceTreePath,
        topicsRootDir: topicsRootDir,
        existingTopicIds: module.reservedTopicIds,
        topicDiscoveryComplete: module.topicDiscoveryComplete,
      ),
      request,
      initialSource: initialSource,
      validateBeforePublish: validateBeforePublish,
      validateTopicIdentityBeforePublish: (validation) =>
          _validateCreatedTopicIdentity(module.rootPath, validation),
    );
    return result;
  }

  Future<List<WritersideMarkdownImportCandidate>>
  discoverWritersideMarkdownImport(String sourceDirectoryPath) {
    return writersideInstanceService.discoverMarkdownFiles(sourceDirectoryPath);
  }

  Future<WritersideInstanceMutationResult> createWritersideInstance(
    Workspace workspace,
    WritersideInstanceCreateRequest request,
  ) async {
    final module = await _currentWritersideModule(workspace);
    return writersideInstanceService.create(
      module: module,
      request: request,
      reloadModule: () => _loadWritersideModule(module.rootPath),
    );
  }

  Future<Workspace> addWritersideMarkdownTopics(
    Workspace workspace,
    WritersideMarkdownTopicImportRequest request, {
    Future<void> Function()? validateBeforePublish,
  }) async {
    final module = await _currentWritersideModule(workspace);
    final result = await writersideInstanceService.addMarkdownTopics(
      module: module,
      request: request,
      reloadModule: () => _loadWritersideModule(module.rootPath),
      validateBeforePublish: validateBeforePublish,
    );
    return _openDirectory(
      module.rootPath,
      activeFilePath: result.firstTopicPath,
    );
  }

  Future<WritersideInstanceMutationResult> updateWritersideInstance(
    Workspace workspace,
    WritersideInstanceUpdateRequest request,
  ) async {
    final module = await _currentWritersideModule(workspace);
    return writersideInstanceService.update(module: module, request: request);
  }

  Future<void> moveWritersideTocEntry(
    Workspace workspace, {
    required String treePath,
    required List<int> sourcePath,
    required WritersideTopicCreatePlacement placement,
    required List<int>? referencePath,
    WritersideTocNodeIdentity? sourceIdentity,
    WritersideTocNodeIdentity? referenceIdentity,
    Future<void> Function()? validateBeforePublish,
  }) async {
    final module = await _currentWritersideModule(workspace);
    final instance = _writersideInstanceForTree(module, treePath);
    await writersideTocEditor.moveSubtree(
      WritersideTocEditTarget(
        rootPath: module.rootPath,
        treePath: instance.sourceTreePath,
      ),
      WritersideTocMoveRequest(
        sourcePath: sourcePath,
        placement: placement,
        referencePath: referencePath,
        sourceIdentity: sourceIdentity,
        referenceIdentity: referenceIdentity,
      ),
      validateBeforePublish: validateBeforePublish,
    );
  }

  Future<void> setWritersideHomePage(
    Workspace workspace, {
    required String treePath,
    required List<int> nodePath,
    required WritersideTocNodeIdentity expectedIdentity,
    Future<void> Function()? validateBeforePublish,
  }) async {
    final module = await _currentWritersideModule(workspace);
    final instance = _writersideInstanceForTree(module, treePath);
    final reference = expectedIdentity.topicFileName;
    final topic = reference == null ? null : module.topicByReference(reference);
    if (instance.isLibrary ||
        topic == null ||
        !await File(topic.filePath).exists()) {
      throw const BusyMarkException('writerside.toc.path-invalid');
    }
    await writersideTocEditor.setHomePage(
      WritersideTocEditTarget(
        rootPath: module.rootPath,
        treePath: instance.sourceTreePath,
      ),
      nodePath: nodePath,
      expectedIdentity: expectedIdentity,
      topicReference: reference!,
      validateBeforePublish: () async {
        await validateBeforePublish?.call();
        if (!await File(topic.filePath).exists()) {
          throw const BusyMarkException('writerside.toc.path-invalid');
        }
      },
    );
  }

  Future<WritersideTitleEditSession> prepareWritersideTitleEdit(
    Workspace workspace, {
    required String treePath,
    required List<int> tocPath,
    required WritersideTocNodeIdentity identity,
    required String topicModuleRoot,
    required String topicPath,
  }) async {
    final module = await _currentWritersideModule(workspace);
    final instance = _writersideInstanceForTree(module, treePath);
    final projectModule = workspace.writersideProject?.modules
        .where((candidate) => p.equals(candidate.rootPath, topicModuleRoot))
        .singleOrNull;
    if (identity.topicFileName == null || projectModule == null) {
      throw const BusyMarkException('writerside.toc.path-invalid');
    }
    final owningModule = p.equals(module.rootPath, topicModuleRoot)
        ? module
        : await _loadWritersideModule(topicModuleRoot);
    final topic = owningModule.topics
        .where((candidate) => p.equals(candidate.filePath, topicPath))
        .singleOrNull;
    if (topic == null) {
      throw const BusyMarkException('writerside.toc.path-invalid');
    }
    final topicLoad = await loadTextWithSnapshot(topic.filePath);
    final treeLoad = await loadTextWithSnapshot(treePath);
    final parsed = topic.format == WritersideTopicFormat.xml
        ? const WritersideTopicParser().parseXml(
            filePath: topic.filePath,
            source: topicLoad.text,
            topicsRoot: topic.topicRoot,
          )
        : const WritersideTopicParser().parseMarkdown(
            filePath: topic.filePath,
            source: topicLoad.text,
            topicsRoot: topic.topicRoot,
          );
    return WritersideTitleEditSession(
      topic: parsed,
      topicModuleRoot: owningModule.rootPath,
      instanceId: instance.id,
      treePath: treePath,
      tocPath: List.unmodifiable(tocPath),
      identity: identity,
      topicLoad: topicLoad,
      treeLoad: treeLoad,
    );
  }

  Future<String> duplicateWritersideTopic(
    Workspace workspace, {
    required String treePath,
    required List<int> tocPath,
    required WritersideTocNodeIdentity identity,
    required String topicPath,
    required String expectedSource,
    required String newName,
    required Future<void> Function() validateBeforePublish,
  }) async {
    final module = await _currentWritersideModule(workspace);
    final instance = _writersideInstanceForTree(module, treePath);
    final topic = module.topics
        .where((topic) => p.equals(topic.filePath, topicPath))
        .singleOrNull;
    if (topic == null || topic.document.source != expectedSource) {
      throw const BusyMarkException('writerside.toc.tree-changed');
    }
    var source = expectedSource;
    if (topic.format == WritersideTopicFormat.xml) {
      final root = const WritersideDocumentParser()
          .parseXml(filePath: topicPath, source: source)
          .rootElement;
      final idSpan = root?.attributeSpans['id'];
      if (idSpan == null) {
        throw const BusyMarkException('writerside.toc.path-invalid');
      }
      source = source.replaceRange(
        idSpan.startOffset,
        idSpan.endOffset,
        p.basenameWithoutExtension(newName),
      );
    }
    final anchor = await captureCanonicalDirectoryAnchor(module.rootPath);
    Future<void> validate() async {
      await validateBeforePublish();
      final original = await resolveAnchoredPath(
        anchor,
        topicPath,
        allowRoot: false,
      );
      if (original.type != FileSystemEntityType.file ||
          await File(original.path).readAsString() != expectedSource) {
        throw const BusyMarkException('writerside.toc.tree-changed');
      }
    }

    final result = await writersideTopicCreator.create(
      WritersideTopicCreateTarget(
        rootPath: module.rootPath,
        treePath: instance.sourceTreePath,
        topicsRootDir: p.relative(p.dirname(topicPath), from: module.rootPath),
        existingTopicIds: module.reservedTopicIds,
        topicDiscoveryComplete: module.topicDiscoveryComplete,
      ),
      WritersideTopicCreateRequest(
        title: topic.title ?? topic.id,
        fileName: newName,
        format: topic.format,
        placement: WritersideTopicCreatePlacement.sibling,
        referenceTocPath: tocPath,
        referenceTocIdentity: identity,
      ),
      initialSource: source,
      validateBeforePublish: validate,
      validateTopicIdentityBeforePublish: (validation) =>
          _validateCreatedTopicIdentity(module.rootPath, validation),
    );
    return result.topicPath;
  }

  Future<Map<String, WorkspaceBatchTextWrite>> editWritersideTitles(
    WritersideTitleEditSession session,
    WritersideTitleEdit edit, {
    required void Function() validateBeforeCommit,
    required void Function(
      Map<String, WorkspaceBatchTextWrite>,
      Map<String, WorkspaceFileSnapshot>,
    )
    onCommitted,
  }) async {
    final currentOwner = await _loadWritersideModule(session.topicModuleRoot);
    final currentTopic = currentOwner.topics
        .where(
          (candidate) => p.equals(candidate.filePath, session.topic.filePath),
        )
        .singleOrNull;
    if (currentTopic == null) {
      throw const BusyMarkException('writerside.toc.tree-changed');
    }
    final result = const WritersideTitleEditor().prepare(
      topic: session.topic,
      instanceId: session.instanceId,
      treePath: session.treePath,
      treeSource: session.treeLoad.text,
      tocPath: session.tocPath,
      tocIdentity: session.identity,
      edit: edit,
    );
    // Both inputs are checked even if only one field/file changes.
    for (final entry in {
      session.topic.filePath: session.topicLoad,
      session.treePath: session.treeLoad,
    }.entries) {
      if ((await fileSnapshot(entry.key)).differsFrom(entry.value.snapshot)) {
        throw WorkspaceBatchWriteConflict(entry.key);
      }
    }
    final writes = <String, WorkspaceBatchTextWrite>{
      if (result.topicSource != session.topicLoad.text)
        session.topic.filePath: WorkspaceBatchTextWrite(
          path: session.topic.filePath,
          text: result.topicSource,
          expectedSnapshot: session.topicLoad.snapshot,
          format: session.topicLoad.format,
        ),
      if (result.treeSource != session.treeLoad.text)
        session.treePath: WorkspaceBatchTextWrite(
          path: session.treePath,
          text: result.treeSource,
          expectedSnapshot: session.treeLoad.snapshot,
          format: session.treeLoad.format,
        ),
    };
    await saveFormattedTextBatch(
      writes.values.toList(),
      validateBeforeCommit: () {
        validateBeforeCommit();
        for (final entry in {
          session.topic.filePath: session.topicLoad,
          session.treePath: session.treeLoad,
        }.entries) {
          if (!writes.containsKey(entry.key)) {
            final file = File(entry.key);
            if (_snapshotFromBytes(
              file.statSync(),
              file.readAsBytesSync(),
            ).differsFrom(entry.value.snapshot)) {
              throw WorkspaceBatchWriteConflict(entry.key);
            }
          }
        }
      },
      onCommitted: (snapshots) => onCommitted(writes, snapshots),
    );
    return writes;
  }

  Future<WritersideTocMutationResult> insertWritersideTocElement(
    Workspace workspace, {
    required String treePath,
    required WritersideTocInsertRequest request,
    String? expectedTopicPath,
    String? expectedTopicSource,
    Future<void> Function()? validateBeforePublish,
  }) async {
    final module = await _currentWritersideModule(workspace);
    final instance = _writersideInstanceForTree(module, treePath);
    Future<void> validate() async {
      await validateBeforePublish?.call();
      if (request.topicReference != null) {
        final latest = await _currentWritersideModule(workspace);
        final currentInstance = _writersideInstanceForTree(latest, treePath);
        final topic = latest.topicByReference(request.topicReference!);
        final presenter = WritersideTocPresenter(
          module: latest,
          instance: currentInstance,
          modulesByOrigin:
              workspace.writersideProject?.modulesByOrigin ?? const {},
        );
        if (topic == null ||
            expectedTopicPath == null ||
            !p.equals(topic.filePath, expectedTopicPath) ||
            topic.document.source != expectedTopicSource ||
            !await File(topic.filePath).exists() ||
            currentInstance.navigationTocRoots
                .expand((node) => node.flatten())
                .any(
                  (node) =>
                      presenter.present(node).topic?.filePath == topic.filePath,
                )) {
          throw const BusyMarkException('writerside.toc.tree-changed');
        }
      }
    }

    await validate();
    return writersideTocEditor.insertElement(
      WritersideTocEditTarget(
        rootPath: module.rootPath,
        treePath: instance.sourceTreePath,
      ),
      request,
      validateBeforePublish: validate,
    );
  }

  Future<WritersideTocMutationResult> groupWritersideTocElements(
    Workspace workspace, {
    required String treePath,
    required List<WritersideTocMoveEntry> entries,
    required String title,
    Future<void> Function()? validateBeforePublish,
  }) async {
    final module = await _currentWritersideModule(workspace);
    final instance = _writersideInstanceForTree(module, treePath);
    return writersideTocEditor.groupElements(
      WritersideTocEditTarget(
        rootPath: module.rootPath,
        treePath: instance.sourceTreePath,
      ),
      entries: entries,
      title: title,
      validateBeforePublish: validateBeforePublish,
    );
  }

  Future<WritersideTocMutationResult> sortWritersideTocChildren(
    Workspace workspace, {
    required String treePath,
    required List<int> nodePath,
    required WritersideTocNodeIdentity identity,
    Future<void> Function()? validateBeforePublish,
  }) async {
    final module = await _currentWritersideModule(workspace);
    final instance = _writersideInstanceForTree(module, treePath);
    var children = instance.tocRoots;
    TocNode? node;
    for (final index in nodePath) {
      if (index < 0 || index >= children.length) {
        throw const BusyMarkException('writerside.toc.path-invalid');
      }
      node = children[index];
      children = node.children;
    }
    if (node == null) {
      throw const BusyMarkException('writerside.toc.path-invalid');
    }
    final presenter = WritersideTocPresenter(
      module: module,
      instance: instance,
      modulesByOrigin: workspace.writersideProject?.modulesByOrigin ?? const {},
    );
    final labels = [
      for (final child in children) presenter.present(child).label,
    ];
    final permutation = List<int>.generate(children.length, (index) => index)
      ..sort((a, b) {
        final comparison = labels[a].compareTo(labels[b]);
        return comparison == 0 ? a.compareTo(b) : comparison;
      });
    Future<void> validate() async {
      await validateBeforePublish?.call();
      final current = await _currentWritersideModule(workspace);
      final currentInstance = _writersideInstanceForTree(current, treePath);
      var currentChildren = currentInstance.tocRoots;
      for (final index in nodePath) {
        if (index < 0 || index >= currentChildren.length) {
          throw const BusyMarkException('writerside.toc.tree-changed');
        }
        currentChildren = currentChildren[index].children;
      }
      final currentPresenter = WritersideTocPresenter(
        module: current,
        instance: currentInstance,
        modulesByOrigin:
            workspace.writersideProject?.modulesByOrigin ?? const {},
      );
      if (currentChildren.length != labels.length ||
          List.generate(labels.length, (index) => index).any(
            (index) =>
                currentPresenter.present(currentChildren[index]).label !=
                labels[index],
          )) {
        throw const BusyMarkException('writerside.toc.tree-changed');
      }
      await validateBeforePublish?.call();
    }

    return writersideTocEditor.reorderChildren(
      WritersideTocEditTarget(
        rootPath: module.rootPath,
        treePath: instance.sourceTreePath,
      ),
      nodePath: nodePath,
      identity: identity,
      permutation: permutation,
      validateBeforePublish: validate,
    );
  }

  Future<WritersideTocMutationResult> dragWritersideTocEntries(
    Workspace workspace, {
    required String treePath,
    required WritersideTocBatchMoveRequest request,
    required Future<void> Function() validateBeforePublish,
  }) async {
    final module = await _currentWritersideModule(workspace);
    final instance = _writersideInstanceForTree(module, treePath);
    return writersideTocEditor.moveSubtrees(
      WritersideTocEditTarget(
        rootPath: module.rootPath,
        treePath: instance.sourceTreePath,
      ),
      request,
      validateBeforePublish: validateBeforePublish,
    );
  }

  Future<void> moveWritersideTocEntries(
    Workspace workspace, {
    required String treePath,
    required List<WritersideTocMoveEntry> sources,
    required WritersideTopicCreatePlacement placement,
    required List<int>? referencePath,
    WritersideTocNodeIdentity? referenceIdentity,
    Future<void> Function()? validateBeforePublish,
  }) async {
    final module = await _currentWritersideModule(workspace);
    final instance = _writersideInstanceForTree(module, treePath);
    await writersideTocEditor.moveSubtrees(
      WritersideTocEditTarget(
        rootPath: module.rootPath,
        treePath: instance.sourceTreePath,
      ),
      WritersideTocBatchMoveRequest(
        sources: sources,
        placement: placement,
        referencePath: referencePath,
        referenceIdentity: referenceIdentity,
      ),
      validateBeforePublish: validateBeforePublish,
    );
  }

  Future<void> removeWritersideTocEntry(
    Workspace workspace, {
    required String treePath,
    required List<int> nodePath,
    WritersideTocNodeIdentity? expectedIdentity,
    Future<void> Function()? validateBeforePublish,
  }) async {
    final module = await _currentWritersideModule(workspace);
    final instance = _writersideInstanceForTree(module, treePath);
    await writersideTocEditor.removeEntry(
      WritersideTocEditTarget(
        rootPath: module.rootPath,
        treePath: instance.sourceTreePath,
      ),
      nodePath,
      expectedIdentity: expectedIdentity,
      validateBeforePublish: validateBeforePublish,
    );
  }

  Future<void> removeWritersideTocEntries(
    Workspace workspace, {
    required String treePath,
    required List<WritersideTocRemovalRequest> requests,
    Future<void> Function()? validateBeforePublish,
  }) async {
    final module = await _currentWritersideModule(workspace);
    final instance = _writersideInstanceForTree(module, treePath);
    await writersideTocEditor.removeEntries(
      WritersideTocEditTarget(
        rootPath: module.rootPath,
        treePath: instance.sourceTreePath,
      ),
      requests,
      validateBeforePublish: validateBeforePublish,
    );
  }

  Future<String> renameWritersideTopicFile(
    Workspace workspace,
    String topicPath,
    String newFileName, {
    String? topicModuleRoot,
    void Function(Iterable<String>)? validateBeforePublish,
  }) async {
    final plan = await prepareWritersideTopicRename(
      workspace,
      topicPath: topicPath,
      newFileName: newFileName,
      topicModuleRoot:
          topicModuleRoot ?? workspace.writersideModule?.rootPath ?? '',
    );
    final result = await applyWritersideTopicRename(
      plan,
      validateBeforePublish: validateBeforePublish,
    );
    return result.newTopicPath;
  }

  Future<WritersideTopicRenamePlan> prepareWritersideTopicRename(
    Workspace workspace, {
    required String topicPath,
    required String newFileName,
    required String topicModuleRoot,
  }) async {
    final ownerRoot = topicModuleRoot.isEmpty
        ? workspace.writersideModule?.rootPath
        : topicModuleRoot;
    if (ownerRoot == null) {
      throw const BusyMarkException('writerside.topic.module-not-open');
    }
    final project = await _writersideProjectService.load(
      workspace.rootPath,
      preferredModuleRoot: ownerRoot,
    );
    if (!project.moduleDiscoveryComplete) {
      throw BusyMarkException(
        'writerside.topic-file.project-discovery-incomplete',
        args: {'path': project.rootPath},
      );
    }
    final module = project.modules
        .where((candidate) => p.equals(candidate.rootPath, ownerRoot))
        .singleOrNull;
    if (module == null) {
      throw const BusyMarkException('writerside.topic.module-not-open');
    }
    final topic = _writersideTopicForPath(module, topicPath);
    return writersideTopicFileEditor.prepareRename(
      module: module,
      topic: topic,
      newFileName: newFileName,
      projectModules: project.modules,
      projectRoot: project.rootPath,
      projectModuleRoots: project.modules
          .map((module) => module.rootPath)
          .toList(),
    );
  }

  Future<WritersideTopicFileRenameResult> applyWritersideTopicRename(
    WritersideTopicRenamePlan plan, {
    void Function(Iterable<String>)? validateBeforePublish,
  }) async {
    final projectRoot = plan.projectRoot;
    if (projectRoot != null) {
      final discovery = await _writersideProjectService.discoverModuleRoots(
        projectRoot,
      );
      if (!discovery.complete) {
        throw BusyMarkException(
          'writerside.topic-file.project-discovery-incomplete',
          args: {'path': projectRoot},
        );
      }
      final normalizedCurrent =
          discovery.roots.map(normalizePath).toSet().toList()..sort();
      if (!_sameStringList(normalizedCurrent, plan.projectModuleRoots)) {
        throw BusyMarkException(
          'writerside.topic-file.project-inventory-changed',
          args: {'path': projectRoot},
        );
      }
    }
    return writersideTopicFileEditor.applyRename(
      plan,
      validateBeforePublish: validateBeforePublish,
    );
  }

  Future<void> deleteWritersideTopicFile(
    Workspace workspace,
    String topicPath,
  ) async {
    final project = await _writersideProjectService.load(
      workspace.rootPath,
      preferredModuleRoot: workspace.writersideModule?.rootPath,
    );
    final module = project.topicOwnerForPath(topicPath);
    if (module == null) {
      throw const BusyMarkException('writerside.topic.module-not-open');
    }
    final topic = _writersideTopicForPath(module, topicPath);
    final analysis = await writersideTopicRemovalService.analyze(
      project: project,
      projectRoot: workspace.rootPath,
      topicPath: topic.filePath,
      mode: WritersideTopicRemovalMode.safeDeleteFile,
    );
    await writersideTopicRemovalService.apply(
      WritersideTopicRemovalRequest(
        analysis: analysis,
        updateUsagesAutomatically: analysis.canUpdateUsagesAutomatically,
      ),
    );
  }

  Future<WritersideTopicRemovalAnalysis> analyzeWritersideTopicRemoval(
    Workspace workspace, {
    required String topicPath,
    required WritersideTopicRemovalMode mode,
    String? treePath,
    List<int>? nodePath,
  }) async {
    final project = await _writersideProjectService.load(
      workspace.rootPath,
      preferredModuleRoot: workspace.writersideModule?.rootPath,
    );
    final module = project.topicOwnerForPath(topicPath);
    if (module == null) {
      throw const BusyMarkException('writerside.topic.module-not-open');
    }
    final topic = _writersideTopicForPath(module, topicPath);
    return writersideTopicRemovalService.analyze(
      project: project,
      projectRoot: workspace.rootPath,
      topicPath: topic.filePath,
      mode: mode,
      selectedTreePath: treePath,
      selectedNodePath: nodePath,
    );
  }

  Future<WritersideTopicRemovalResult> applyWritersideTopicRemoval(
    Workspace workspace,
    WritersideTopicRemovalRequest request, {
    void Function(Iterable<String>)? validateBeforeCommit,
  }) async {
    final project = await _writersideProjectService.load(
      workspace.rootPath,
      preferredModuleRoot: request.analysis.targetModuleRoot,
    );
    final module = project.topicOwnerForPath(request.analysis.topicPath);
    if (module == null ||
        !p.equals(module.rootPath, request.analysis.targetModuleRoot)) {
      throw const BusyMarkException('writerside.topic.module-not-open');
    }
    return writersideTopicRemovalService.apply(
      request,
      project: project,
      validateBeforeCommit: validateBeforeCommit,
    );
  }

  WritersideModule _writersideModule(Workspace workspace) {
    if (workspace.kind != WorkspaceKind.writersideModule ||
        workspace.writersideModule == null) {
      throw const BusyMarkException('writerside.topic.module-not-open');
    }
    return workspace.writersideModule!;
  }

  Future<Workspace> selectWritersideContext(
    Workspace workspace, {
    required String moduleId,
    String? instanceId,
  }) async {
    final project = workspace.writersideProject;
    if (project == null) {
      throw const BusyMarkException('writerside.topic.module-not-open');
    }
    final selectedProject = project.withSelection(
      moduleId: moduleId,
      instanceId: instanceId,
    );
    final module = selectedProject.activeModule;
    if (module == null ||
        (instanceId != null &&
            !module.instances.any((instance) => instance.id == instanceId))) {
      throw const BusyMarkException('writerside.topic.module-not-open');
    }
    final selectedInstance = selectedProject.activeInstance;
    final activeFile =
        (selectedInstance?.startPage == null
            ? null
            : module
                  .topicByReference(selectedInstance!.startPage!)
                  ?.filePath) ??
        _startTopicPath(module) ??
        (module.topics.isEmpty ? null : module.topics.first.filePath);
    return workspace.copyWith(
      activeFilePath: activeFile,
      openFilePaths: activeFile == null
          ? workspace.openFilePaths
          : [...workspace.openFilePaths, activeFile],
      diagnostics: selectedProject.diagnostics,
      markdown: module.topics
          .where((topic) => topic.filePath == activeFile)
          .map((topic) => topic.markdown)
          .whereType<ParsedMarkdownDocument>()
          .firstOrNull,
      writersideModule: module,
      writersideProject: selectedProject,
    );
  }

  Future<WritersideModule> _currentWritersideModule(Workspace workspace) async {
    final openedModule = _writersideModule(workspace);
    return _loadWritersideModule(openedModule.rootPath);
  }

  Future<void> _validateCreatedTopicIdentity(
    String moduleRoot,
    WritersideTopicIdentityValidation validation,
  ) async {
    final current = await _loadWritersideModule(moduleRoot);
    if (!current.topicDiscoveryComplete) {
      throw const BusyMarkException('writerside.topic.discovery-incomplete');
    }
    final candidatePath = p.normalize(validation.candidateTopicPath);
    final matchingTopics = current.topics
        .where((topic) => topic.id == validation.topicId)
        .toList();
    final unparsedConflict = current.unparsedTopicReferences.any(
      (reference) =>
          p.basenameWithoutExtension(reference) == validation.topicId,
    );
    if (unparsedConflict ||
        matchingTopics.length != 1 ||
        !p.equals(matchingTopics.single.filePath, candidatePath)) {
      throw BusyMarkException(
        'writerside.topic.id-exists',
        args: {'topicId': validation.topicId},
      );
    }
  }

  Future<WritersideModule> _loadWritersideModule(String rootPath) {
    return writersideService.load(
      rootPath,
      options: _useWorkspaceScanOptionsForWriterside ? scanOptions : null,
    );
  }

  WritersideInstance _writersideInstanceForTree(
    WritersideModule module,
    String? treePath,
  ) {
    if (module.instances.isEmpty) {
      throw const BusyMarkException('writerside.topic.instance-tree-missing');
    }
    if (treePath == null) {
      return module.instances
              .where((instance) => !instance.isLibrary)
              .firstOrNull ??
          module.instances.first;
    }
    for (final instance in module.instances) {
      if (p.equals(instance.sourceTreePath, treePath)) {
        return instance;
      }
    }
    throw const BusyMarkException('writerside.topic.instance-tree-missing');
  }

  WritersideTopic _writersideTopicForPath(
    WritersideModule module,
    String topicPath,
  ) {
    for (final topic in module.topics) {
      if (p.equals(topic.filePath, topicPath)) {
        return topic;
      }
    }
    throw BusyMarkException(
      'writerside.topic-file.topic-not-resolved',
      args: {'path': topicPath},
    );
  }

  void _logOpenPathDiagnostics(
    String rawPath,
    String normalizedPath,
    FileSystemEntityType fileType,
  ) {
    busyMarkDebugLogLines([
      '[BusyMark] Open path requested',
      '[BusyMark]   raw: ${busyMarkLogPath(rawPath)}',
      '[BusyMark]   normalized: ${busyMarkLogPath(normalizedPath)}',
      '[BusyMark]   raw startsWith file://: ${isFileUriPath(rawPath)}',
      '[BusyMark]   raw startsWith /run/user/: ${rawPath.startsWith('/run/user/')}',
      '[BusyMark]   normalized startsWith /run/user/: ${normalizedPath.startsWith('/run/user/')}',
      '[BusyMark]   entity type: ${_fileTypeLabel(fileType)}',
    ]);
  }

  String _fileTypeLabel(FileSystemEntityType type) {
    if (type == FileSystemEntityType.file) {
      return 'file';
    }
    if (type == FileSystemEntityType.directory) {
      return 'directory';
    }
    if (type == FileSystemEntityType.link) {
      return 'link';
    }
    if (type == FileSystemEntityType.notFound) {
      return 'notFound';
    }
    return type.toString();
  }

  Future<String> loadText(String path, {int? maximumBytes}) async {
    return (await loadTextWithSnapshot(path, maximumBytes: maximumBytes)).text;
  }

  Future<WorkspaceFileLoad> loadTextWithSnapshot(
    String path, {
    int? maximumBytes,
  }) async {
    final (bytes, stat) = await _readRegularFile(
      path,
      followLinks: true,
      maximumBytes: maximumBytes,
    );
    final snapshot = _snapshotFromBytes(stat, bytes);
    final DecodedUtf8Document decoded;
    try {
      decoded = decodeUtf8Document(bytes);
    } on FormatException catch (error) {
      throw WorkspaceFileDecodingException(error, snapshot);
    }
    return WorkspaceFileLoad(
      text: decoded.text,
      snapshot: snapshot,
      format: decoded.format,
    );
  }

  Future<WorkspaceFileSnapshot> fileSnapshot(String path) async {
    final (bytes, stat) = await _readRegularFile(path, followLinks: true);
    return _snapshotFromBytes(stat, bytes);
  }

  Future<(List<int>, FileStat)> _readRegularFile(
    String path, {
    required bool followLinks,
    int? maximumBytes,
  }) async {
    final descriptor = Platform.isLinux
        ? await Isolate.run(
            () => LinuxAtomicFileApi.instance.pinEntry(
              path,
              followLinks: followLinks,
            ),
          )
        : null;
    try {
      // O_PATH pins the entry without opening it for I/O. Stat and read the
      // same inode so replacing the name cannot interpose a pipe or device.
      final file = File(
        descriptor == null ? path : '/proc/self/fd/$descriptor',
      );
      final stat = await file.stat();
      if (stat.type != FileSystemEntityType.file ||
          (Platform.isLinux && stat.mode & 0xf000 != 0x8000)) {
        throw FileSystemException('Expected a regular file', path);
      }
      if (maximumBytes == null) {
        return (await file.readAsBytes(), await file.stat());
      }
      if (stat.size > maximumBytes) throw const WorkspaceFileTooLarge();
      // Bound the actual read, including when the pinned file grows after
      // stat. The extra byte distinguishes an exact fit from a truncated hit.
      final bytes = BytesBuilder(copy: false);
      await for (final chunk in file.openRead(0, maximumBytes + 1)) {
        if (bytes.length + chunk.length > maximumBytes) {
          throw const WorkspaceFileTooLarge();
        }
        bytes.add(chunk);
      }
      final current = await file.stat();
      if (current.size > maximumBytes) throw const WorkspaceFileTooLarge();
      return (bytes.takeBytes(), current);
    } finally {
      if (descriptor != null) {
        LinuxAtomicFileApi.instance.closeDescriptor(descriptor);
      }
    }
  }

  Future<bool> fileChangedSince(
    String path,
    WorkspaceFileSnapshot? knownSnapshot,
  ) async {
    if (knownSnapshot == null) {
      return true;
    }
    try {
      final current = await fileSnapshot(path);
      return current.differsFrom(knownSnapshot);
    } on Object {
      return true;
    }
  }

  Future<bool> pathExists(String path) async {
    return await FileSystemEntity.type(path, followLinks: false) !=
        FileSystemEntityType.notFound;
  }

  /// Saves a newly named file without replacing any existing filesystem
  /// entity at [path].
  ///
  /// The complete contents are staged in a private temporary directory, then
  /// published with Linux's atomic no-replace rename operation (or an atomic
  /// hard-link fallback). It fails if any filesystem entity already has the
  /// final name.
  Future<WorkspaceFileSnapshot> saveNewText(
    String path,
    String text, {
    Future<void> Function()? onPublished,
  }) {
    return saveNewFormattedText(path, text, onPublished: onPublished);
  }

  Future<WorkspaceFileSnapshot> saveNewFormattedText(
    String path,
    String text, {
    TextFormatMetadata? format,
    LineEndingNormalization? mixedNormalization,
    SaveDestination? authorization,
    bool Function()? stillCurrent,
    Future<void> Function()? onPublished,
  }) async {
    final bytes = _encodeDocumentText(
      text,
      format: format,
      mixedNormalization: mixedNormalization,
    );
    final staged = await _stageNewSave(path, bytes);
    try {
      final stat = await staged.file.stat();
      await _beforeNewFilePublish?.call(path);
      if (stillCurrent?.call() == false ||
          authorization?.replacesExisting == true) {
        throw AtomicFileChangedException(path);
      }
      authorization?.requireCurrent(path);
      await _publishNewFileWithoutReplace(staged.file, path);
      await onPublished?.call();
      return _snapshotFromBytes(stat, bytes);
    } finally {
      await _deleteStagedSaveBestEffort(staged);
    }
  }

  /// Replaces the exact final directory entry at [path] without following a
  /// final symlink. This is used only after the user confirms a Save As
  /// overwrite for that displayed path.
  Future<WorkspaceFileSnapshot> saveTextReplacingPath(
    String path,
    String text, {
    Future<void> Function()? onPublished,
  }) {
    return saveFormattedTextReplacingPath(path, text, onPublished: onPublished);
  }

  Future<WorkspaceFileSnapshot> saveTextReplacingPathIfUnchanged(
    String path,
    String text, {
    required WorkspaceFileSnapshot expectedSnapshot,
    Future<void> Function()? onPublished,
  }) => saveFormattedTextReplacingPath(
    path,
    text,
    expectedSnapshot: expectedSnapshot,
    onPublished: onPublished,
  );

  Future<WorkspaceFileSnapshot> saveFormattedTextReplacingPath(
    String path,
    String text, {
    TextFormatMetadata? format,
    LineEndingNormalization? mixedNormalization,
    WorkspaceFileSnapshot? expectedSnapshot,
    SaveDestination? authorization,
    bool Function()? stillCurrent,
    Future<void> Function()? onPublished,
  }) async {
    final bytes = _encodeDocumentText(
      text,
      format: format,
      mixedNormalization: mixedNormalization,
    );
    if (authorization != null &&
        (!authorization.replacesExisting || expectedSnapshot == null)) {
      throw ArgumentError('A replacement requires an approved existing entry');
    }
    final staged = await _stageNewSave(path, bytes);
    var preserveStagedFile = false;
    try {
      final publishedIdentity = _identity(staged.file.path);
      final targetType = await FileSystemEntity.type(path, followLinks: false);
      final expectedLinkTarget = targetType == FileSystemEntityType.link
          ? await Link(path).target()
          : null;
      final expectedLinkResolvedPath = targetType == FileSystemEntityType.link
          ? await Link(path).resolveSymbolicLinks()
          : null;
      final reviewed =
          authorization ??
          (expectedSnapshot != null &&
                  Platform.isLinux &&
                  targetType == FileSystemEntityType.file
              ? SaveDestination.inspect(path)
              : null);
      if (targetType == FileSystemEntityType.file) {
        await _copyFileMode(await File(path).stat(), staged.file);
      }
      await _validateExpectedSnapshot(path, expectedSnapshot);
      final target = File(p.absolute(path));
      await _beforeNewFilePublish?.call(path);
      if (stillCurrent?.call() == false) throw AtomicFileChangedException(path);
      authorization?.requireCurrent(path);
      if (expectedSnapshot != null) {
        final atomicApi = LinuxAtomicFileApi.instance;
        if (!Platform.isLinux) {
          throw UnsupportedError(
            'Conflict-safe replacement requires Linux renameat2.',
          );
        }
        final exchangeError = atomicApi.exchange(
          staged.file.absolute.path,
          target.absolute.path,
        );
        if (exchangeError != null) {
          if (exchangeError == LinuxAtomicFileApi.fileMissingError) {
            throw AtomicFileChangedException(path);
          }
          if (reviewed != null &&
              atomicApi.exchangeUnsupported(
                exchangeError,
                p.dirname(target.path),
              )) {
            final previousIdentity = _identity(path);
            await replaceFileWithoutExchange(
              staged: staged.file,
              destination: reviewed,
              acceptDisplaced: (displaced) => _displacedEntryMatchesExpected(
                displaced,
                targetPath: target.path,
                expectedType: targetType,
                expectedLinkTarget: expectedLinkTarget,
                expectedLinkResolvedPath: expectedLinkResolvedPath,
                expectedSnapshot: expectedSnapshot,
              ),
              checkBeforeCommit: () {
                if (stillCurrent?.call() == false) {
                  throw AtomicFileChangedException(path);
                }
              },
            );
            await onPublished?.call();
            if (authorization == null) {
              await _notifyReplacement(
                path,
                previousIdentity,
                publishedIdentity,
              );
            }
            return _snapshotFromBytes(await target.stat(), bytes);
          }
          throw FileSystemException(
            'Could not commit conditional file replacement',
            path,
            OSError('atomic exchange failed', exchangeError),
          );
        }
        // Retain displaced state even if an injected or real validation fails.
        preserveStagedFile = true;
        if (authorization?.acceptsDisplaced(staged.file.path) == false ||
            !await _displacedEntryMatchesExpected(
              staged.file.path,
              targetPath: target.path,
              expectedType: targetType,
              expectedLinkTarget: expectedLinkTarget,
              expectedLinkResolvedPath: expectedLinkResolvedPath,
              expectedSnapshot: expectedSnapshot,
            )) {
          preserveStagedFile = !await _rollbackConditionalReplacement(
            staged: staged.file,
            target: target,
            publishedBytes: bytes,
          );
          throw AtomicFileChangedException(
            path,
            recoveryPath: preserveStagedFile ? staged.file.path : null,
          );
        }
      } else {
        await staged.file.rename(target.path);
      }
      preserveStagedFile = false;
      await onPublished?.call();
      if (expectedSnapshot != null && authorization == null) {
        await _notifyReplacement(
          path,
          _identity(staged.file.path),
          publishedIdentity,
        );
      }
      return _snapshotFromBytes(await target.stat(), bytes);
    } finally {
      if (!preserveStagedFile) await _deleteStagedSaveBestEffort(staged);
    }
  }

  Future<bool> _displacedEntryMatchesExpected(
    String path, {
    required String targetPath,
    required FileSystemEntityType expectedType,
    required String? expectedLinkTarget,
    required String? expectedLinkResolvedPath,
    required WorkspaceFileSnapshot expectedSnapshot,
  }) async {
    try {
      await beforeDisplacedValidation?.call(targetPath, path);
      final displacedType = await FileSystemEntity.type(
        path,
        followLinks: false,
      );
      if (expectedType == FileSystemEntityType.link) {
        return displacedType == FileSystemEntityType.link &&
            expectedLinkTarget != null &&
            expectedLinkResolvedPath != null &&
            await Link(path).target() == expectedLinkTarget &&
            !(await fileSnapshot(
              expectedLinkResolvedPath,
            )).differsFrom(expectedSnapshot);
      }
      if (expectedType != FileSystemEntityType.file ||
          displacedType != FileSystemEntityType.file) {
        return false;
      }
      return await _regularFileMatchesSnapshot(path, expectedSnapshot);
    } on Object {
      return false;
    }
  }

  Future<bool> _rollbackConditionalReplacement({
    required File staged,
    required File target,
    required List<int> publishedBytes,
  }) async {
    if (!await _fileMatchesBytes(target, publishedBytes)) return false;
    final atomicApi = LinuxAtomicFileApi.instance;
    final rollbackError = atomicApi.exchange(
      staged.absolute.path,
      target.absolute.path,
    );
    if (rollbackError != null) return false;
    if (await _fileMatchesBytes(staged, publishedBytes)) return true;

    // A third writer changed the target after validation but before rollback.
    // Restore that latest entry and retain the originally displaced one.
    atomicApi.exchange(staged.absolute.path, target.absolute.path);
    return false;
  }

  Future<WorkspaceFileSnapshot> saveText(String path, String text) {
    return saveFormattedText(path, text);
  }

  Future<WorkspaceFileSnapshot> saveTextIfUnchanged(
    String path,
    String text, {
    required WorkspaceFileSnapshot expectedSnapshot,
  }) => saveFormattedText(path, text, expectedSnapshot: expectedSnapshot);

  Future<WorkspaceFileSnapshot> saveFormattedText(
    String path,
    String text, {
    TextFormatMetadata? format,
    LineEndingNormalization? mixedNormalization,
    WorkspaceFileSnapshot? expectedSnapshot,
  }) async {
    final savePath = await _saveTargetPath(path);
    if (expectedSnapshot != null) {
      return saveFormattedTextReplacingPath(
        savePath,
        text,
        format: format,
        mixedNormalization: mixedNormalization,
        expectedSnapshot: expectedSnapshot,
      );
    }
    final target = File(savePath);
    final existingStat = await target.stat();
    final bytes = _encodeDocumentText(
      text,
      format: format,
      mixedNormalization: mixedNormalization,
    );
    final temp = _temporarySaveFile(savePath);
    var renamed = false;
    try {
      await temp.writeAsBytes(bytes, flush: true);
      if (existingStat.type != FileSystemEntityType.notFound) {
        await _copyFileMode(existingStat, temp);
      }
      await _validateExpectedSnapshot(savePath, expectedSnapshot);
      await temp.rename(savePath);
      renamed = true;
      final stat = await target.stat();
      return _snapshotFromBytes(stat, bytes);
    } on Object {
      if (!renamed) {
        await _deleteSaveArtifactBestEffort(temp);
      }
      rethrow;
    }
  }

  Future<void> _validateExpectedSnapshot(
    String path,
    WorkspaceFileSnapshot? expected,
  ) async {
    if (expected == null) return;
    final current = await fileSnapshot(path);
    if (current.differsFrom(expected)) {
      throw AtomicFileChangedException(path);
    }
  }

  /// Replaces a group of existing files as one recoverable transaction.
  ///
  /// Every source snapshot is checked before any target is changed. Staged
  /// files are atomically exchanged with their targets; if a later exchange
  /// fails, already-exchanged files are rolled back.
  Future<Map<String, WorkspaceFileSnapshot>> saveFormattedTextBatch(
    List<WorkspaceBatchTextWrite> writes, {
    void Function()? validateBeforeCommit,
    void Function(Map<String, WorkspaceFileSnapshot>)? onCommitted,
  }) async {
    if (writes.isEmpty) {
      return const {};
    }
    if (!Platform.isLinux || !LinuxAtomicFileApi.instance.isAvailable) {
      throw UnsupportedError(
        'Transactional workspace replacement requires Linux renameat2.',
      );
    }
    final paths = <String>{};
    final staged = <_StagedBatchTextWrite>[];
    final committed = <_StagedBatchTextWrite>[];
    final preservedArtifacts = <String>{};
    try {
      for (final write in writes) {
        final savePath = await _saveTargetPath(write.path);
        if (!paths.add(p.normalize(p.absolute(savePath)))) {
          throw ArgumentError('Duplicate batch write path: ${write.path}');
        }
        final target = File(savePath);
        final (originalBytes, originalStat) = await _readRegularFile(
          target.path,
          followLinks: false,
        );
        final originalSnapshot = _snapshotFromBytes(
          originalStat,
          originalBytes,
        );
        if (originalSnapshot.differsFrom(write.expectedSnapshot)) {
          throw WorkspaceBatchWriteConflict(write.path);
        }
        final bytes = _encodeDocumentText(
          write.text,
          format: write.format,
          mixedNormalization: write.mixedNormalization,
        );
        final directory = await target.parent.createTemp(
          '.busymark-save-batch-',
        );
        final stagedFile = File(p.join(directory.path, 'contents'));
        await stagedFile.writeAsBytes(bytes, flush: true);
        await _copyFileMode(originalStat, stagedFile);
        staged.add(
          _StagedBatchTextWrite(
            requestPath: write.path,
            target: target,
            directory: directory,
            stagedFile: stagedFile,
            expectedSnapshot: write.expectedSnapshot,
            bytes: bytes,
          ),
        );
      }
      // Close the validation/staging race before the first exchange.
      for (final write in staged) {
        final current = await fileSnapshot(write.target.path);
        if (current.differsFrom(write.expectedSnapshot)) {
          throw WorkspaceBatchWriteConflict(write.requestPath);
        }
      }
      final published = {
        for (final w in staged) w: _identity(w.stagedFile.path),
      };
      for (final write in staged) {
        validateBeforeCommit?.call();
        final error = LinuxAtomicFileApi.instance.exchange(
          write.stagedFile.absolute.path,
          write.target.absolute.path,
        );
        if (error != null) {
          throw FileSystemException(
            'Could not commit workspace replacement batch',
            write.requestPath,
            OSError('atomic exchange failed', error),
          );
        }
        // The temporary path owns displaced user data as soon as exchange
        // succeeds, including when the following read or stat fails.
        committed.add(write);
        await beforeDisplacedValidation?.call(
          write.target.path,
          write.stagedFile.path,
        );
        if (!await _regularFileMatchesSnapshot(
          write.stagedFile.path,
          write.expectedSnapshot,
        )) {
          throw WorkspaceBatchWriteConflict(write.requestPath);
        }
        await _afterBatchFileCommit?.call(write.target.path, committed.length);
        validateBeforeCommit?.call();
      }
      final snapshots = {
        for (final write in staged)
          write.requestPath: _snapshotFromBytes(
            await write.target.stat(),
            write.bytes,
          ),
      };
      validateBeforeCommit?.call();
      onCommitted?.call(snapshots);
      for (final w in staged) {
        await _notifyReplacement(
          w.target.path,
          _identity(w.stagedFile.path),
          published[w],
        );
      }
      return snapshots;
    } on Object catch (error, stackTrace) {
      final conflicts = <WorkspaceBatchPartialApplicationFile>[
        if (error case WorkspaceBatchPartialApplicationConflict partial)
          ...partial.files,
      ];
      preservedArtifacts.addAll(
        conflicts.map((conflict) => conflict.preservedPath),
      );
      for (final write in committed.reversed) {
        final conflict = await _rollbackBatchWrite(write);
        if (conflict != null) {
          conflicts.add(conflict);
          preservedArtifacts.add(conflict.preservedPath);
        }
      }
      if (conflicts.isNotEmpty) {
        throw WorkspaceBatchPartialApplicationConflict(
          files: List.unmodifiable(conflicts),
          cause: error is WorkspaceBatchPartialApplicationConflict
              ? error.cause
              : error,
        );
      }
      Error.throwWithStackTrace(error, stackTrace);
    } finally {
      for (final write in staged) {
        if (preservedArtifacts.contains(write.stagedFile.path)) {
          continue;
        }
        await _deleteSaveArtifactBestEffort(write.stagedFile);
        try {
          if (await write.directory.exists()) {
            await write.directory.delete();
          }
        } on Object {
          // Cleanup must not hide a commit or rollback result.
        }
      }
    }
  }

  Future<WorkspaceBatchPartialApplicationFile?> _rollbackBatchWrite(
    _StagedBatchTextWrite write,
  ) async {
    final conflict = WorkspaceBatchPartialApplicationFile(
      targetPath: write.requestPath,
      preservedPath: write.stagedFile.path,
    );
    if (!await _fileMatchesBytes(write.target, write.bytes)) {
      return conflict;
    }
    final rollbackError = LinuxAtomicFileApi.instance.exchange(
      write.stagedFile.absolute.path,
      write.target.absolute.path,
    );
    if (rollbackError != null) {
      return conflict;
    }
    if (await _fileMatchesBytes(write.stagedFile, write.bytes)) {
      return null;
    }

    // The target changed after validation but before the exchange. Put that
    // concurrent version back when possible, and preserve the displaced data.
    LinuxAtomicFileApi.instance.exchange(
      write.stagedFile.absolute.path,
      write.target.absolute.path,
    );
    return conflict;
  }

  Future<bool> _fileMatchesBytes(File file, List<int> expected) async {
    try {
      final (actual, _) = await _readRegularFile(file.path, followLinks: false);
      return actual.length == expected.length &&
          crypto.sha256.convert(actual) == crypto.sha256.convert(expected);
    } on Object {
      return false;
    }
  }

  Future<bool> _regularFileMatchesSnapshot(
    String path,
    WorkspaceFileSnapshot expected,
  ) async {
    try {
      final (bytes, stat) = await _readRegularFile(path, followLinks: false);
      return !_snapshotFromBytes(stat, bytes).differsFrom(expected);
    } on FileSystemException {
      return false;
    }
  }

  Future<String> createFile(
    Workspace workspace,
    String directoryPath,
    String fileName,
  ) async {
    final anchor = await _workspacePathAnchor(workspace);
    final directory = await _safeWorkspaceDirectory(anchor, directoryPath);
    final target = await _safeWorkspaceChildPath(
      anchor,
      p.join(directory, _safeEntityName(fileName)),
      allowRoot: false,
    );
    await _ensurePathAvailable(anchor, target);
    await File(target).create(exclusive: true);
    return target;
  }

  Future<String> renameEntity(
    Workspace workspace,
    String sourcePath,
    String newName,
  ) async {
    final anchor = await _workspacePathAnchor(workspace);
    final source = await _safeWorkspaceChildPath(
      anchor,
      sourcePath,
      allowRoot: false,
      allowFinalSymlink: true,
      allowMissingAncestors: true,
    );
    final target = await _safeWorkspaceChildPath(
      anchor,
      p.join(p.dirname(source), _safeEntityName(newName)),
      allowRoot: false,
      allowMissingAncestors: true,
    );
    if (p.equals(source, target)) {
      return source;
    }
    await _renameEntity(anchor, source, target);
    return target;
  }

  Future<String> moveEntity(
    Workspace workspace,
    String sourcePath,
    String targetDirectoryPath,
  ) async {
    final anchor = await _workspacePathAnchor(workspace);
    final source = await _safeWorkspaceChildPath(
      anchor,
      sourcePath,
      allowRoot: false,
      allowFinalSymlink: true,
      allowMissingAncestors: true,
    );
    final directory = await _safeWorkspaceDirectory(
      anchor,
      targetDirectoryPath,
    );
    if (p.equals(p.dirname(source), directory)) {
      return source;
    }
    if (p.isWithin(source, directory)) {
      throw BusyMarkException(
        'workspace.file-operation-invalid-target',
        args: {'path': directory},
      );
    }
    final target = await _safeWorkspaceChildPath(
      anchor,
      p.join(directory, p.basename(source)),
      allowRoot: false,
    );
    await _renameEntity(anchor, source, target);
    return target;
  }

  Future<void> deleteEntity(Workspace workspace, String sourcePath) async {
    final anchor = await _workspacePathAnchor(workspace);
    final source = await _safeWorkspaceChildPath(
      anchor,
      sourcePath,
      allowRoot: false,
      allowFinalSymlink: true,
      allowMissingAncestors: true,
    );
    final resolution = await _resolveWorkspacePath(
      anchor,
      source,
      allowRoot: false,
      allowFinalSymlink: true,
      allowMissingAncestors: true,
    );
    final type = resolution.type;
    if (workspace.kind == WorkspaceKind.writersideModule &&
        await _containsWritersideTopic(workspace, source, type)) {
      throw const BusyMarkException(
        'writerside.topic-removal.safe-delete-required',
      );
    }
    if (type == FileSystemEntityType.directory) {
      await Directory(source).delete(recursive: true);
      return;
    }
    if (type == FileSystemEntityType.file) {
      await File(source).delete();
      return;
    }
    if (type == FileSystemEntityType.link) {
      await Link(source).delete();
      return;
    }
    throw BusyMarkException(
      'workspace.path-does-not-exist',
      args: {'path': source},
    );
  }

  Future<bool> _containsWritersideTopic(
    Workspace workspace,
    String sourcePath,
    FileSystemEntityType type,
  ) async {
    final project = await _writersideProjectService.load(
      workspace.rootPath,
      preferredModuleRoot: workspace.writersideModule?.rootPath,
    );
    if (!project.moduleDiscoveryComplete &&
        (type == FileSystemEntityType.directory ||
            isWritersideTopicSourcePath(sourcePath))) {
      // An incomplete module inventory cannot prove that a Markdown/XML topic
      // (or a recursively deleted directory) belongs only to ordinary files.
      // Keep the operation on the Safe Delete side of the guard.
      return true;
    }
    return project.deletionTouchesTopics(
      sourcePath,
      isDirectory: type == FileSystemEntityType.directory,
    );
  }

  Future<CanonicalPathAnchor> _workspacePathAnchor(Workspace workspace) async {
    try {
      final anchor = await captureCanonicalDirectoryAnchor(workspace.rootPath);
      if (!p.equals(anchor.requestedRootPath, anchor.rootPath)) {
        throw AnchoredPathViolation(
          reason: AnchoredPathViolationReason.rootReplacement,
          path: anchor.requestedRootPath,
        );
      }
      return anchor;
    } on AnchoredPathViolation catch (error) {
      throw BusyMarkException(
        'workspace.file-operation-outside-root',
        args: {'path': error.path},
      );
    }
  }

  Future<String> _safeWorkspaceChildPath(
    CanonicalPathAnchor anchor,
    String path, {
    required bool allowRoot,
    bool allowFinalSymlink = false,
    bool allowMissingAncestors = false,
  }) async {
    return (await _resolveWorkspacePath(
      anchor,
      path,
      allowRoot: allowRoot,
      allowFinalSymlink: allowFinalSymlink,
      allowMissingAncestors: allowMissingAncestors,
    )).path;
  }

  Future<AnchoredPathResolution> _resolveWorkspacePath(
    CanonicalPathAnchor anchor,
    String path, {
    required bool allowRoot,
    bool allowFinalSymlink = false,
    bool allowMissingAncestors = false,
  }) async {
    final normalized = normalizePath(path);
    final isRoot =
        p.equals(normalized, anchor.requestedRootPath) ||
        p.equals(normalized, anchor.rootPath);
    if (!allowRoot && isRoot) {
      throw BusyMarkException(
        'workspace.file-operation-root',
        args: {'path': normalized},
      );
    }
    try {
      return await resolveAnchoredPath(
        anchor,
        normalized,
        allowRoot: allowRoot,
        allowFinalSymlink: allowFinalSymlink,
        allowMissingAncestors: allowMissingAncestors,
      );
    } on AnchoredPathViolation catch (error) {
      throw BusyMarkException(
        'workspace.file-operation-outside-root',
        args: {'path': error.path},
      );
    }
  }

  Future<String> _safeWorkspaceDirectory(
    CanonicalPathAnchor anchor,
    String path,
  ) async {
    final resolution = await _resolveWorkspacePath(
      anchor,
      path,
      allowRoot: true,
      allowMissingAncestors: true,
    );
    if (resolution.type != FileSystemEntityType.directory) {
      throw BusyMarkException(
        'workspace.directory-missing',
        args: {'path': resolution.path},
      );
    }
    return resolution.path;
  }

  String _safeEntityName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const BusyMarkException('workspace.file-name-required');
    }
    if (trimmed == '.' ||
        trimmed == '..' ||
        trimmed.contains('/') ||
        trimmed.contains(r'\') ||
        p.basename(trimmed) != trimmed) {
      throw BusyMarkException(
        'workspace.file-name-unsafe',
        args: {'name': trimmed},
      );
    }
    return trimmed;
  }

  Future<void> _ensurePathAvailable(
    CanonicalPathAnchor anchor,
    String path,
  ) async {
    final resolution = await _resolveWorkspacePath(
      anchor,
      path,
      allowRoot: false,
    );
    if (resolution.type != FileSystemEntityType.notFound) {
      throw BusyMarkException(
        'workspace.path-already-exists',
        args: {'path': resolution.path},
      );
    }
  }

  Future<void> _renameEntity(
    CanonicalPathAnchor anchor,
    String source,
    String target,
  ) async {
    final sourceResolution = await _resolveWorkspacePath(
      anchor,
      source,
      allowRoot: false,
      allowFinalSymlink: true,
      allowMissingAncestors: true,
    );
    final type = sourceResolution.type;
    if (type != FileSystemEntityType.directory &&
        type != FileSystemEntityType.file &&
        type != FileSystemEntityType.link) {
      throw BusyMarkException(
        'workspace.path-does-not-exist',
        args: {'path': sourceResolution.path},
      );
    }
    await _ensurePathAvailable(anchor, target);
    if (type == FileSystemEntityType.directory) {
      await Directory(sourceResolution.path).rename(target);
      return;
    }
    if (type == FileSystemEntityType.file) {
      await File(sourceResolution.path).rename(target);
      return;
    }
    if (type == FileSystemEntityType.link) {
      await Link(sourceResolution.path).rename(target);
      return;
    }
    throw StateError('Unsupported workspace entity type: $type');
  }

  Future<String> _saveTargetPath(String path) async {
    final type = await FileSystemEntity.type(path, followLinks: false);
    if (type != FileSystemEntityType.link) {
      return path;
    }
    return Link(path).resolveSymbolicLinks();
  }

  Future<void> _copyFileMode(FileStat sourceStat, File target) async {
    if (Platform.isWindows) {
      return;
    }
    final permissions = sourceStat.mode & 0xfff;
    if (((await target.stat()).mode & 0xfff) == permissions) return;
    final mode = permissions.toRadixString(8);
    final result = await Process.run('chmod', [mode, target.path]);
    if (result.exitCode != 0) {
      throw FileSystemException(
        'Failed to apply file mode $mode: ${result.stderr}',
        target.path,
      );
    }
  }

  WorkspaceFileSnapshot _snapshotFromBytes(FileStat stat, List<int> bytes) {
    return WorkspaceFileSnapshot(
      modifiedAt: stat.modified,
      size: stat.size,
      contentHash: crypto.sha256.convert(bytes).toString(),
    );
  }

  Future<_StagedSave> _stageNewSave(String path, List<int> bytes) async {
    final directory = await Directory(
      p.dirname(p.absolute(path)),
    ).createTemp('.busymark-save-');
    final staged = _StagedSave(
      directory: directory,
      file: File(p.join(directory.path, 'contents')),
    );
    try {
      await staged.file.writeAsBytes(bytes, flush: true);
      return staged;
    } on Object {
      await _deleteStagedSaveBestEffort(staged);
      rethrow;
    }
  }

  Future<void> _publishNewFileWithoutReplace(
    File stagedFile,
    String targetPath,
  ) async {
    if (!Platform.isLinux) {
      throw UnsupportedError(
        'Atomic no-replace publication is currently supported on Linux only.',
      );
    }
    final errorNumber = LinuxAtomicFileApi.instance.publishNoReplace(
      stagedFile.absolute.path,
      File(targetPath).absolute.path,
    );
    if (errorNumber == null) {
      return;
    }
    if (errorNumber == LinuxAtomicFileApi.fileExistsError) {
      throw BusyMarkException(
        'workspace.path-already-exists',
        args: {'path': targetPath},
      );
    }
    throw FileSystemException(
      'Failed to atomically publish the new file',
      targetPath,
      OSError('no-replace publication failed', errorNumber),
    );
  }

  Future<void> _deleteStagedSaveBestEffort(_StagedSave staged) async {
    await _deleteSaveArtifactBestEffort(staged.file);
    try {
      if (await staged.directory.exists()) {
        await staged.directory.delete();
      }
    } on Object {
      // Best-effort cleanup; preserve the original save result or error.
    }
  }

  File _temporarySaveFile(String path) {
    final directory = p.dirname(path);
    final basename = p.basename(path);
    final stamp = DateTime.now().microsecondsSinceEpoch;
    return File(p.join(directory, '.$basename.busymark-save-$pid-$stamp.tmp'));
  }

  Future<void> _deleteSaveArtifactBestEffort(File file) async {
    try {
      final type = await FileSystemEntity.type(file.path, followLinks: false);
      if (type == FileSystemEntityType.link) {
        await Link(file.path).delete();
      } else if (type == FileSystemEntityType.file) {
        await file.delete();
      }
    } on Object {
      // Best-effort cleanup; preserve the original save error.
    }
  }

  Future<Workspace> withDocumentSources(
    Workspace workspace,
    Map<String, String> sources,
  ) async {
    // This is a complete buffer snapshot. A missing entry has relinquished
    // editor ownership and must be read from disk again, including dependencies.
    sources = {
      for (final entry in sources.entries)
        normalizePath(entry.key): entry.value,
    };
    final project = workspace.writersideProject;
    if (project == null) {
      return workspace.copyWith(sourceOverrides: Map.unmodifiable(sources));
    }
    // A discovery change can introduce another owning module or file symbol.
    // Reopen only when the recorded discovery inputs changed, never merely
    // because the active tab changed. Buffer overlays are reapplied below.
    var updated = project;
    if (!await _canPresentWritersideInputs(project.inputSnapshot)) {
      updated = await _writersideProjectService.load(
        project.rootPath,
        preferredModuleRoot: project.activeModule?.rootPath,
      );
      updated = _preserveProjectSelection(updated, project);
    }
    for (final module in List<WritersideModule>.of(updated.modules)) {
      final overrides = {
        for (final entry in sources.entries)
          if (p.isWithin(module.rootPath, entry.key)) entry.key: entry.value,
      };
      if (overrides.length == module.sourceOverrides.length &&
          overrides.entries.every(
            (entry) => module.sourceOverrides[entry.key] == entry.value,
          ) &&
          await _canPresentWritersideInputs(module.inputSnapshot)) {
        continue;
      }
      final loaded = await writersideService.load(
        module.rootPath,
        options: _useWorkspaceScanOptionsForWriterside ? scanOptions : null,
        sourceOverrides: overrides,
      );
      final configChanged =
          module.inputSnapshot?.reads[module.config.filePath] !=
          loaded.inputSnapshot?.reads[loaded.config.filePath];
      updated = await _writersideProjectService.replaceModule(
        updated,
        loaded,
        rediscoverFileSymbols: configChanged,
      );
    }
    return workspace.copyWith(
      sourceOverrides: Map.unmodifiable(sources),
      writersideProject: updated,
      writersideModule: updated.activeModule,
      diagnostics: sortDiagnostics([
        ...updated.diagnostics,
        for (final diagnostic in workspace.diagnostics)
          if (!_isProjectDiagnostic(project, diagnostic)) diagnostic,
      ]),
    );
  }

  /// A disk reconciliation is not a user context selection. Keep a surviving
  /// module/instance without changing the active document or reading it again.
  Workspace preserveWritersideContext(Workspace workspace, Workspace previous) {
    final project = workspace.writersideProject;
    final before = previous.writersideProject;
    if (project == null ||
        before == null ||
        !p.equals(project.rootPath, before.rootPath)) {
      return workspace;
    }
    final selected = _preserveProjectSelection(project, before);
    return workspace.copyWith(
      writersideProject: selected,
      writersideModule: selected.activeModule,
    );
  }

  WritersideProject _preserveProjectSelection(
    WritersideProject next,
    WritersideProject previous,
  ) {
    final root = previous.activeModule?.rootPath;
    final owner = next.modulesByOrigin.entries
        .where((entry) => p.equals(entry.value.rootPath, root ?? ''))
        .firstOrNull;
    if (owner == null) return next;
    final instance =
        owner.value.instances.any(
          (instance) => instance.id == previous.activeInstanceId,
        )
        ? previous.activeInstanceId
        : owner.value.instances
              .where((instance) => !instance.isLibrary)
              .firstOrNull
              ?.id;
    return next.withSelection(moduleId: owner.key, instanceId: instance);
  }

  Future<bool> _canPresentWritersideInputs(
    WritersideInputSnapshot? inputs,
  ) async {
    if (inputs == null) return false;
    if (inputs.discoveryComplete) return inputs.isCurrent();
    final options = _useWorkspaceScanOptionsForWriterside
        ? scanOptions
        : writersideService.scanOptions;
    // A stable limit can present the observed portion without reparsing on
    // every tab switch. A changed limit must rediscover, including recovery
    // to a complete inventory. Full freshness remains false for this result.
    return inputs.treeEntryLimit == options.maxTreeEntries &&
        await inputs.observedInputsCurrent();
  }

  /// Applies the complete editor snapshot once and selects its already-built
  /// document. Ownership, config-driven symbols and cross-module references
  /// are prepared by withDocumentSources, rather than a second module load.
  Future<Workspace> prepareDocument(
    Workspace workspace,
    DocumentBuffer buffer,
    Map<String, String> sources,
  ) async {
    final prepared = await withDocumentSources(workspace, sources);
    return selectPreparedWritersideDocument(prepared, buffer) ??
        await reparseDocument(prepared, buffer);
  }

  /// Selects a document from a previously prepared display model. This performs
  /// no freshness check and cannot authorize publication or a filesystem write.
  Workspace? selectPreparedWritersideDocument(
    Workspace prepared,
    DocumentBuffer buffer,
  ) {
    final context = resolveWorkspaceDocumentContext(prepared, buffer);
    final module = context.writersideModule;
    if (context.diskPath == null ||
        module == null ||
        !context.isWritersideOwned) {
      return null;
    }
    var project = prepared.writersideProject!;
    final owner = project.modulesByOrigin.entries.firstWhere(
      (entry) => p.equals(entry.value.rootPath, module.rootPath),
    );
    if (!p.equals(project.activeModule?.rootPath ?? '', module.rootPath)) {
      project = project.withSelection(moduleId: owner.key);
    }
    final selected = project.activeModule!;
    return prepared.copyWith(
      writersideProject: project,
      writersideModule: selected,
      markdown: selected.topics
          .where((topic) => p.equals(topic.filePath, context.diskPath!))
          .firstOrNull
          ?.markdown,
    );
  }

  Future<Workspace> reparseDocument(
    Workspace workspace,
    DocumentBuffer buffer,
  ) async {
    final context = resolveWorkspaceDocumentContext(workspace, buffer);
    final active = context.diskPath;
    final module = context.writersideModule;
    if (active != null && module != null && context.isWritersideOwned) {
      final project = workspace.writersideProject;
      final owner = project?.modulesByOrigin.entries
          .where((entry) => p.equals(entry.value.rootPath, module.rootPath))
          .firstOrNull;
      if (owner != null &&
          !p.equals(
            owner.value.rootPath,
            workspace.writersideModule?.rootPath ?? '',
          )) {
        workspace = workspace.copyWith(
          writersideModule: owner.value,
          writersideProject: project!.withSelection(moduleId: owner.key),
        );
      }
      final selectedModule = workspace.writersideModule ?? module;
      final updatedModule = await writersideService.load(
        selectedModule.rootPath,
        options: _useWorkspaceScanOptionsForWriterside ? scanOptions : null,
        sourceOverrides: {
          ...selectedModule.sourceOverrides,
          normalizePath(active): buffer.text,
        },
      );
      return _workspaceWithReparsedWritersideModule(
        workspace,
        selectedModule,
        updatedModule,
        activePath: active,
        rediscoverFileSymbols: p.equals(active, selectedModule.config.filePath),
      );
    }
    if (context.kind != DocumentKind.markdown) {
      return workspace.copyWith(markdown: null);
    }
    final markdown = await markdownParser.parseAsync(
      filePath: context.parserPath,
      source: buffer.text,
      mode: context.markdownMode,
      workspaceRoot: workspace.filesystemRootPath,
      validateLocalReferences: !buffer.isRemote,
      mediaIndex: workspace.mediaIndex,
      sourceOverrides: workspace.sourceOverrides,
    );
    return workspace.copyWith(
      markdown: markdown,
      diagnostics: sortDiagnostics([
        for (final diagnostic in workspace.diagnostics)
          if (!p.equals(diagnostic.filePath, context.parserPath) ||
              !diagnostic.code.startsWith('markdown.'))
            diagnostic,
        ...markdown.diagnostics,
      ]),
    );
  }

  Future<Workspace> _workspaceWithReparsedWritersideModule(
    Workspace workspace,
    WritersideModule previousModule,
    WritersideModule updatedModule, {
    required String activePath,
    required bool rediscoverFileSymbols,
  }) async {
    final previousProject = workspace.writersideProject;
    final updatedProject = previousProject == null
        ? null
        : await _writersideProjectService.replaceModule(
            previousProject,
            updatedModule,
            rediscoverFileSymbols: rediscoverFileSymbols,
          );
    final preservedWorkspaceDiagnostics = [
      for (final diagnostic in workspace.diagnostics)
        if (!_isProjectDiagnostic(previousProject, diagnostic) &&
            !previousModule.diagnostics.any(
              (candidate) => identical(candidate, diagnostic),
            ))
          diagnostic,
    ];
    return workspace.copyWith(
      markdown: updatedModule.topics
          .where((topic) => p.equals(topic.filePath, activePath))
          .firstOrNull
          ?.markdown,
      writersideModule: updatedProject?.activeModule ?? updatedModule,
      writersideProject: updatedProject,
      diagnostics: sortDiagnostics([
        ...?updatedProject?.diagnostics,
        if (updatedProject == null) ...updatedModule.diagnostics,
        ...preservedWorkspaceDiagnostics,
      ]),
    );
  }

  bool _isProjectDiagnostic(
    WritersideProject? project,
    Diagnostic diagnostic,
  ) =>
      project?.diagnostics.any(
        (candidate) => identical(candidate, diagnostic),
      ) ??
      false;

  Future<BusyDocument?> buildNarrationDocument(
    Workspace workspace,
    DocumentBuffer buffer,
  ) async {
    final context = resolveWorkspaceDocumentContext(workspace, buffer);
    if (context.isWritersideOwned) {
      return _buildWritersideDocument(
        workspace,
        context,
        buffer.text,
        forNarration: true,
      );
    }
    if (context.kind != DocumentKind.markdown) return null;
    final parsed = await markdownParser.parseAsync(
      filePath: context.parserPath,
      source: buffer.text,
      mode: context.markdownMode,
      workspaceRoot: workspace.filesystemRootPath,
      validateLocalReferences: false,
    );
    return parsed.busyDocument;
  }

  PreviewDocument? buildDocumentPreview(
    Workspace workspace,
    DocumentBuffer buffer,
  ) {
    final context = resolveWorkspaceDocumentContext(workspace, buffer);
    if (context.isWritersideOwned) {
      return _buildWritersidePreview(workspace, context, buffer.text);
    }
    if (context.kind != DocumentKind.markdown) {
      return null;
    }
    final currentMarkdown = workspace.markdown;
    if (currentMarkdown != null &&
        p.equals(currentMarkdown.filePath, context.parserPath) &&
        currentMarkdown.source == buffer.text &&
        currentMarkdown.mode == context.markdownMode) {
      return previewBuilder.build(currentMarkdown);
    }
    final parsed = markdownParser.parse(
      filePath: context.parserPath,
      source: buffer.text,
      mode: context.markdownMode,
      workspaceRoot: workspace.filesystemRootPath,
      validateLocalReferences: false,
    );
    return previewBuilder.build(parsed);
  }

  List<DocumentOutlineHeading> documentOutline(
    Workspace workspace,
    DocumentBuffer buffer,
  ) {
    final context = resolveWorkspaceDocumentContext(workspace, buffer);
    final markdown = workspace.markdown;
    if (context.kind == DocumentKind.markdown &&
        markdown != null &&
        p.equals(markdown.filePath, context.parserPath) &&
        markdown.source == buffer.text &&
        markdown.mode == context.markdownMode) {
      return List.unmodifiable([
        for (final heading in markdown.headings)
          DocumentOutlineHeading.fromMarkdown(heading),
      ]);
    }
    if (context.kind == DocumentKind.markdown) {
      final parsed = markdownParser.parse(
        filePath: context.parserPath,
        source: buffer.text,
        mode: context.markdownMode,
        workspaceRoot: workspace.filesystemRootPath,
        validateLocalReferences: false,
      );
      return List.unmodifiable([
        for (final heading in parsed.headings)
          DocumentOutlineHeading.fromMarkdown(heading),
      ]);
    }
    if (context.writersideTopic == null) {
      return const [];
    }
    return _buildWritersideDocument(workspace, context, buffer.text)?.outline ??
        const [];
  }

  /// Builds preview data without running Markdown parsing on Flutter's UI
  /// isolate. An already-current workspace parse is reused when available.
  Future<PreviewDocument?> buildDocumentPreviewAsync(
    Workspace workspace,
    DocumentBuffer buffer,
  ) async {
    final context = resolveWorkspaceDocumentContext(workspace, buffer);
    if (context.isWritersideOwned) {
      return _buildWritersidePreview(workspace, context, buffer.text);
    }
    if (context.kind != DocumentKind.markdown) {
      return null;
    }
    final currentMarkdown = workspace.markdown;
    if (currentMarkdown != null &&
        p.equals(currentMarkdown.filePath, context.parserPath) &&
        currentMarkdown.source == buffer.text &&
        currentMarkdown.mode == context.markdownMode) {
      return previewBuilder.build(currentMarkdown);
    }
    final parsed = await markdownParser.parseAsync(
      filePath: context.parserPath,
      source: buffer.text,
      mode: context.markdownMode,
      workspaceRoot: workspace.filesystemRootPath,
      validateLocalReferences: false,
    );
    return previewBuilder.build(parsed);
  }

  PreviewDocument? _buildWritersidePreview(
    Workspace workspace,
    WorkspaceDocumentContext context,
    String source,
  ) {
    final document = _buildWritersideDocument(workspace, context, source);
    if (document != null) {
      return const BusyMarkPreviewBuilder().build(document);
    }
    return PreviewDocument(
      title: p.basename(context.parserPath),
      modeLabel: '',
      compatibility: '',
      blocks: [PreviewBlock(kind: PreviewBlockKind.code, text: source)],
    );
  }

  BusyDocument? _buildWritersideDocument(
    Workspace workspace,
    WorkspaceDocumentContext context,
    String source, {
    bool forNarration = false,
  }) {
    final module = context.writersideModule;
    final originalTopic = context.writersideTopic;
    final active = context.diskPath;
    if (module == null || originalTopic == null || active == null) {
      return null;
    }
    final topic = originalTopic.document.source == source
        ? originalTopic
        : originalTopic.format == WritersideTopicFormat.markdown
        ? writersideService.topicParser.parseMarkdown(
            filePath: active,
            source: source,
            topicsRoot: originalTopic.topicRoot,
          )
        : writersideService.topicParser.parseXml(
            filePath: active,
            source: source,
            topicsRoot: originalTopic.topicRoot,
          );
    final project = workspace.writersideProject;
    final selectedProjectInstance =
        project != null &&
            p.equals(project.activeModule?.rootPath ?? '', module.rootPath)
        ? project.activeInstance
        : null;
    final instance =
        selectedProjectInstance ??
        module.instances
            .where(
              (candidate) =>
                  !candidate.isLibrary &&
                  candidate.topicFileSet.any(
                    (reference) =>
                        module.topicByReference(reference)?.filePath == active,
                  ),
            )
            .firstOrNull ??
        module.instances.where((candidate) => !candidate.isLibrary).firstOrNull;
    final resolved = writersideDocumentResolver.resolve(
      topic.document,
      WritersideResolveContext(
        module: module,
        topic: topic,
        instance: instance,
        modulesByOrigin:
            project?.modulesByOrigin ??
            {if (module.config.moduleName case final name?) name: module},
      ),
    );
    return writersideDocumentRenderer.toBusyDocument(
      resolved.document,
      title: resolved.title ?? topic.title ?? topic.fileName,
      forNarration: forNarration,
    );
  }

  Future<Workspace> _openSingleMarkdown(String filePath) async {
    final load = await loadTextWithSnapshot(filePath);
    final rootPath = p.dirname(filePath);
    final media = LocalMediaIndex();
    final markdown = await markdownParser.parseAsync(
      mediaIndex: media,
      filePath: filePath,
      source: load.text,
      workspaceRoot: rootPath,
    );
    return Workspace(
      id: filePath,
      rootPath: rootPath,
      kind: WorkspaceKind.singleMarkdown,
      mediaIndex: media,
      openedAt: DateTime.now(),
      activeFilePath: filePath,
      openFilePaths: [filePath],
      files: [await _documentFile(filePath, rootPath)],
      diagnostics: markdown.diagnostics,
      markdown: markdown,
    );
  }

  Future<Workspace> _openMarkdownFolder(
    String rootPath,
    WorkspaceScanResult scan,
    LocalMediaIndex media,
  ) async {
    final entities = scan.entities;
    final files = <DocumentFile>[];
    final directories = _workspaceDirectories(entities, rootPath);
    final diagnostics = <Diagnostic>[...scan.diagnostics];
    ParsedMarkdownDocument? firstMarkdown;
    var parsedDocuments = 0;
    for (final entity in entities.whereType<File>()) {
      final document = await _safeDocumentFile(
        entity.path,
        rootPath,
        diagnostics,
      );
      if (document == null) {
        continue;
      }
      files.add(document);
      if (isMarkdownPath(entity.path)) {
        final parsed = await _parseMarkdownFileIfSafe(
          document,
          rootPath,
          diagnostics,
          parsedDocuments,
          media,
        );
        if (parsed == null) {
          continue;
        }
        parsedDocuments++;
        diagnostics.addAll(parsed.diagnostics);
        firstMarkdown ??= parsed;
      }
    }
    return Workspace(
      id: rootPath,
      rootPath: rootPath,
      kind: WorkspaceKind.markdownFolder,
      mediaIndex: media,
      openedAt: DateTime.now(),
      activeFilePath: firstMarkdown?.filePath,
      openFilePaths: firstMarkdown == null
          ? const []
          : [firstMarkdown.filePath],
      files: files,
      directories: directories,
      diagnostics: sortDiagnostics(diagnostics),
      markdown: firstMarkdown,
    );
  }

  Future<Workspace> _openDirectory(
    String rootPath, {
    String? activeFilePath,
    String? preferredModuleRoot,
  }) async {
    final opened = await _writersideProjectService.openDirectory(
      rootPath,
      preferredModuleRoot: preferredModuleRoot ?? rootPath,
    );
    // A caller requesting link traversal or a different display budget needs
    // a distinct inventory. Module discovery must never follow links.
    final scan =
        scanOptions.followLinks ||
            scanOptions.maxTreeEntries !=
                _writersideProjectService.scanOptions.maxTreeEntries
        ? await scanWorkspaceEntities(
            rootPath,
            options: _workspaceDisplayScanOptions,
            directoryLister: directoryLister,
          )
        : opened.scan;
    final project = opened.project;
    if (project == null) {
      return _openMarkdownFolder(rootPath, scan, opened.media);
    }
    final module =
        project.activeModule ?? await _loadWritersideModule(rootPath);
    final entities = scan.entities;
    final files = <DocumentFile>[];
    final directories = _workspaceDirectories(entities, rootPath);
    final diagnostics = <Diagnostic>[
      ...project.diagnostics,
      if (!identical(scan, opened.scan)) ...scan.diagnostics,
    ];
    for (final entity in entities.whereType<File>()) {
      final file = await _safeDocumentFile(entity.path, rootPath, diagnostics);
      if (file != null) {
        files.add(file);
      }
    }
    final firstTopic =
        activeFilePath ??
        _startTopicPath(module) ??
        (module.topics.isEmpty ? null : module.topics.first.filePath);
    final workspace = Workspace(
      id: rootPath,
      rootPath: rootPath,
      mediaIndex: opened.media,
      kind: WorkspaceKind.writersideModule,
      openedAt: DateTime.now(),
      activeFilePath: firstTopic,
      openFilePaths: firstTopic == null ? const [] : [firstTopic],
      files: files,
      directories: directories,
      diagnostics: sortDiagnostics(diagnostics),
      writersideModule: module,
      writersideProject: project,
      markdown: module.topics
          .where((topic) => topic.filePath == firstTopic)
          .map((topic) => topic.markdown)
          .whereType<ParsedMarkdownDocument>()
          .firstOrNull,
    );
    return workspace;
  }

  WritersideProjectService get _writersideProjectService =>
      WritersideProjectService(
        moduleService: writersideService,
        moduleDirectoryLister: directoryLister,
        scanOptions: _useWorkspaceScanOptionsForWriterside
            ? scanOptions
            : writersideService.scanOptions,
      );

  String? _startTopicPath(WritersideModule module) {
    for (final instance in module.instances) {
      if (instance.isLibrary || instance.startPage == null) {
        continue;
      }
      final topic = module.topicByReference(instance.startPage!);
      if (topic != null) {
        return topic.filePath;
      }
    }
    return null;
  }

  Future<DocumentFile> _documentFile(String path, String rootPath) async {
    final stat = await File(path).stat();
    return DocumentFile(
      absolutePath: path,
      relativePath: normalizedRelative(rootPath, path),
      kind: documentKindForPath(path),
      size: stat.size,
      lastModified: stat.modified,
    );
  }

  Future<DocumentFile?> _safeDocumentFile(
    String path,
    String rootPath,
    List<Diagnostic> diagnostics,
  ) async {
    try {
      return await _documentFile(path, rootPath);
    } on Object catch (error) {
      diagnostics.add(
        Diagnostic(
          code: 'workspace.file.stat-failed',
          severity: DiagnosticSeverity.warning,
          filePath: path,
          args: {'error': '$error'},
        ),
      );
      return null;
    }
  }

  Future<ParsedMarkdownDocument?> _parseMarkdownFileIfSafe(
    DocumentFile document,
    String workspaceRoot,
    List<Diagnostic> diagnostics,
    int parsedDocuments,
    LocalMediaIndex media,
  ) async {
    final file = File(document.absolutePath);
    if (parsedDocuments >= scanOptions.maxParsedDocuments) {
      diagnostics.add(
        Diagnostic(
          code: 'workspace.scan.document-limit',
          severity: DiagnosticSeverity.warning,
          filePath: file.path,
        ),
      );
      return null;
    }
    if (document.size > scanOptions.maxParsedFileBytes) {
      diagnostics.add(
        Diagnostic(
          code: 'workspace.file.too-large',
          severity: DiagnosticSeverity.warning,
          filePath: file.path,
        ),
      );
      return null;
    }
    try {
      return await markdownParser.parseAsync(
        filePath: file.path,
        source: await file.readAsString(),
        workspaceRoot: workspaceRoot,
        mediaIndex: media,
      );
    } on Object catch (error) {
      diagnostics.add(
        Diagnostic(
          code: 'workspace.file.read-failed',
          severity: DiagnosticSeverity.warning,
          filePath: file.path,
          args: {'error': '$error'},
        ),
      );
      return null;
    }
  }

  WorkspaceScanOptions get _workspaceDisplayScanOptions => WorkspaceScanOptions(
    maxParsedFileBytes: scanOptions.maxParsedFileBytes,
    maxParsedDocuments: scanOptions.maxParsedDocuments,
    maxTreeEntries: scanOptions.maxTreeEntries,
    followLinks: scanOptions.followLinks,
    includeUnsupportedFiles: true,
    includeDirectories: true,
    includeHiddenDirectories: true,
    includeExcludedDirectories: true,
  );

  List<WorkspaceDirectory> _workspaceDirectories(
    List<FileSystemEntity> entities,
    String rootPath,
  ) {
    return [
      for (final entity in entities.whereType<Directory>())
        WorkspaceDirectory(
          absolutePath: entity.path,
          relativePath: normalizedRelative(rootPath, entity.path),
        ),
    ];
  }
}

List<int> _encodeDocumentText(
  String text, {
  TextFormatMetadata? format,
  LineEndingNormalization? mixedNormalization,
}) {
  return format == null
      ? utf8.encode(text)
      : format.encode(text, mixedNormalization: mixedNormalization);
}

class _StagedSave {
  const _StagedSave({required this.directory, required this.file});

  final Directory directory;
  final File file;
}

class _StagedBatchTextWrite {
  const _StagedBatchTextWrite({
    required this.requestPath,
    required this.target,
    required this.directory,
    required this.stagedFile,
    required this.expectedSnapshot,
    required this.bytes,
  });

  final String requestPath;
  final File target;
  final Directory directory;
  final File stagedFile;
  final WorkspaceFileSnapshot expectedSnapshot;
  final List<int> bytes;
}
