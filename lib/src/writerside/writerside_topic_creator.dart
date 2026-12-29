import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

import 'writerside_file_publication.dart';
import '../core/anchored_path_guard.dart';
import '../core/busymark_exception.dart';
import '../core/path_utils.dart';
import 'writerside_model.dart';
import 'writerside_text.dart';
import 'writerside_topic_file_name.dart';

enum WritersideTopicCreatePlacement { root, sibling, child }

/// Applies one guarded TOC placement to an already-loaded tree document.
///
/// This helper deliberately performs no I/O. Callers retain ownership of the
/// tree snapshot and publish the returned source with their existing atomic
/// mutation boundary.
String insertWritersideTopicReferences({
  required String treePath,
  required String source,
  required List<String> topicReferences,
  required WritersideTopicCreatePlacement placement,
  String? referenceTopic,
  List<int>? referenceTocPath,
  WritersideTocNodeIdentity? referenceTocIdentity,
}) {
  final document = XmlDocument.parse(source);
  final root = document.rootElement;
  if (root.name.local != 'instance-profile') {
    throw FormatException('.tree root must be <instance-profile>.', treePath);
  }
  if (topicReferences.isEmpty) {
    return source;
  }
  initializeWritersideFirstTopicHomePage(root, topicReferences.first);
  final elements = [
    for (final topicReference in topicReferences)
      XmlElement(XmlName.parts('toc-element'), [
        XmlAttribute(XmlName.parts('topic'), topicReference),
      ]),
  ];
  if (placement == WritersideTopicCreatePlacement.root) {
    root.children.addAll(elements);
    return _writersideTreeXml(document);
  }

  if (referenceTocPath != null) {
    final reference = _writersideTocElementAtPath(root, referenceTocPath);
    if (reference == null ||
        !(referenceTocIdentity?.matches(reference) ?? true)) {
      throw BusyMarkException(
        'writerside.topic.reference-missing',
        args: {'topic': referenceTocPath.join('/')},
      );
    }
    switch (placement) {
      case WritersideTopicCreatePlacement.child:
        reference.children.addAll(elements);
      case WritersideTopicCreatePlacement.sibling:
        _insertWritersideElementsAfter(reference, elements);
      case WritersideTopicCreatePlacement.root:
        break;
    }
    return _writersideTreeXml(document);
  }

  final topic = referenceTopic?.trim();
  if (topic == null || topic.isEmpty) {
    throw const BusyMarkException(
      'writerside.topic.reference-missing',
      args: {'topic': ''},
    );
  }
  final inserted = switch (placement) {
    WritersideTopicCreatePlacement.child => _appendWritersideTopics(
      root,
      topic,
      elements,
    ),
    WritersideTopicCreatePlacement.sibling => _insertWritersideTopicsAfter(
      root,
      topic,
      elements,
    ),
    WritersideTopicCreatePlacement.root => true,
  };
  if (!inserted) {
    throw BusyMarkException(
      'writerside.topic.reference-missing',
      args: {'topic': topic},
    );
  }
  return _writersideTreeXml(document);
}

XmlElement? _writersideTocElementAtPath(XmlElement root, List<int> path) {
  if (path.isEmpty || path.any((index) => index < 0)) return null;
  var parent = root;
  for (final index in path) {
    final children = parent.childElements
        .where((element) => element.name.local == 'toc-element')
        .toList();
    if (index >= children.length) return null;
    parent = children[index];
  }
  return parent;
}

void _insertWritersideElementsAfter(
  XmlElement reference,
  List<XmlElement> elements,
) {
  final parent = reference.parent;
  if (parent is! XmlElement) {
    throw const BusyMarkException(
      'writerside.topic.reference-missing',
      args: {'topic': ''},
    );
  }
  final index = parent.children.indexOf(reference);
  if (index < 0) {
    throw const BusyMarkException(
      'writerside.topic.reference-missing',
      args: {'topic': ''},
    );
  }
  parent.children.insertAll(index + 1, elements);
}

bool _appendWritersideTopics(
  XmlElement current,
  String referenceTopic,
  List<XmlElement> elements,
) {
  for (final child in current.childElements) {
    if (child.name.local == 'toc-element' &&
        child.getAttribute('topic') == referenceTopic) {
      child.children.addAll(elements);
      return true;
    }
    if (_appendWritersideTopics(child, referenceTopic, elements)) return true;
  }
  return false;
}

bool _insertWritersideTopicsAfter(
  XmlElement current,
  String referenceTopic,
  List<XmlElement> elements,
) {
  for (var index = 0; index < current.children.length; index++) {
    final child = current.children[index];
    if (child is! XmlElement) continue;
    if (child.name.local == 'toc-element' &&
        child.getAttribute('topic') == referenceTopic) {
      current.children.insertAll(index + 1, elements);
      return true;
    }
    if (_insertWritersideTopicsAfter(child, referenceTopic, elements)) {
      return true;
    }
  }
  return false;
}

String _writersideTreeXml(XmlDocument document) =>
    '${document.toXmlString(pretty: true, indent: '  ')}\n';

/// Shared by creation and linking, before inserting the first topic into a
/// guarded tree snapshot. Empty groups do not count as existing topics.
void initializeWritersideFirstTopicHomePage(
  XmlElement root,
  String topicReference,
) {
  final isFirstTopic = !root.descendants.whereType<XmlElement>().any(
    (element) =>
        element.name.local == 'toc-element' &&
        element.getAttribute('topic')?.trim().isNotEmpty == true,
  );
  if (isFirstTopic &&
      root.getAttribute('start-page') == null &&
      root.getAttribute('is-library') != 'true') {
    root.setAttribute('start-page', topicReference);
  }
}

/// Semantic identity of a TOC subtree captured when the user selects it.
///
/// Structural index paths can become stale when another writer inserts or
/// removes an entry. Mutations compare this snapshot with the element found at
/// the requested path before changing the tree.
class WritersideTocNodeIdentity {
  const WritersideTocNodeIdentity({
    required this.hidden,
    this.topicFileName,
    this.referenceTopicFileName,
    this.referenceInstanceId,
    this.href,
    this.tocTitle,
    this.id,
    this.acceptsWebFileNames,
    this.acceptsWebFileNamesRef,
    this.targetForAcceptWebFileNames,
    this.instanceCondition,
    this.customFilter,
    this.origin,
    this.workInProgress = false,
    this.children = const [],
  });

  factory WritersideTocNodeIdentity.fromNode(TocNode node) {
    return WritersideTocNodeIdentity(
      topicFileName: node.topicFileName,
      referenceTopicFileName: node.referenceTopicFileName,
      referenceInstanceId: node.referenceInstanceId,
      href: node.href,
      tocTitle: node.tocTitle,
      id: node.id,
      acceptsWebFileNames: node.acceptsWebFileNames,
      acceptsWebFileNamesRef: node.acceptsWebFileNamesRef,
      targetForAcceptWebFileNames: node.targetForAcceptWebFileNames,
      instanceCondition: node.instanceCondition,
      customFilter: node.customFilter,
      origin: node.origin,
      hidden: node.hidden,
      workInProgress: node.workInProgress,
      children: [
        for (final child in node.children)
          WritersideTocNodeIdentity.fromNode(child),
      ],
    );
  }

  final String? topicFileName;
  final String? referenceTopicFileName;
  final String? referenceInstanceId;
  final String? href;
  final String? tocTitle;
  final String? id;
  final String? acceptsWebFileNames;
  final String? acceptsWebFileNamesRef;
  final String? targetForAcceptWebFileNames;
  final String? instanceCondition;
  final String? customFilter;
  final String? origin;
  final bool hidden;
  final bool workInProgress;
  final List<WritersideTocNodeIdentity> children;

  bool matches(XmlElement element, {bool normalizedText = false}) {
    // Editor buffers normalize CRLF/CR to LF; raw disk mutations keep exact
    // identity matching. Snapshot checks still protect the original bytes.
    String? value(String? text) => normalizedText
        ? text?.replaceAll('\r\n', '\n').replaceAll('\r', '\n')
        : text;
    bool attribute(String name, String? expected) =>
        value(element.getAttribute(name)) == value(expected);
    if (element.name.local != 'toc-element' ||
        !attribute('topic', topicFileName) ||
        !attribute('ref', referenceTopicFileName) ||
        !attribute('in', referenceInstanceId) ||
        !attribute('href', href) ||
        !attribute('toc-title', tocTitle) ||
        !attribute('id', id) ||
        !attribute('accepts-web-file-names', acceptsWebFileNames) ||
        !attribute('accepts-web-file-names-ref', acceptsWebFileNamesRef) ||
        !attribute(
          'target-for-accept-web-file-names',
          targetForAcceptWebFileNames,
        ) ||
        !attribute('instance', instanceCondition) ||
        !attribute('filter', customFilter) ||
        !attribute('origin', origin) ||
        (element.getAttribute('wip') == 'true') != workInProgress ||
        (element.getAttribute('hidden') == 'true') != hidden) {
      return false;
    }
    final elementChildren = element.childElements
        .where((child) => child.name.local == 'toc-element')
        .toList();
    if (elementChildren.length != children.length) {
      return false;
    }
    for (var index = 0; index < children.length; index += 1) {
      if (!children[index].matches(
        elementChildren[index],
        normalizedText: normalizedText,
      )) {
        return false;
      }
    }
    return true;
  }
}

class WritersideTopicCreateRequest {
  const WritersideTopicCreateRequest({
    required this.title,
    required this.fileName,
    this.format = WritersideTopicFormat.markdown,
    this.placement = WritersideTopicCreatePlacement.root,
    this.referenceTopic,
    this.referenceTocPath,
    this.referenceTocIdentity,
    this.initialBody,
  });

  final String? initialBody;
  final String title;
  final String fileName;
  final WritersideTopicFormat format;
  final WritersideTopicCreatePlacement placement;
  final String? referenceTopic;

  /// Zero-based indexes among the `toc-element` children at each level.
  ///
  /// When provided, this identifies the exact reference node for a sibling or
  /// child insertion. It takes precedence over [referenceTopic], which remains
  /// available for compatibility with callers that only know a topic filename.
  final List<int>? referenceTocPath;

  /// Expected node at [referenceTocPath], used to reject stale UI paths.
  final WritersideTocNodeIdentity? referenceTocIdentity;
}

class WritersideTopicCreateTarget {
  const WritersideTopicCreateTarget({
    required this.rootPath,
    required this.treePath,
    required this.topicsRootDir,
    required this.existingTopicIds,
    this.topicDiscoveryComplete = true,
  });

  final String rootPath;
  final String treePath;
  final String topicsRootDir;
  final Set<String> existingTopicIds;
  final bool topicDiscoveryComplete;
}

class WritersideTopicCreateResult {
  const WritersideTopicCreateResult({
    required this.topicPath,
    required this.treePath,
    required this.topicFileName,
  });

  final String topicPath;
  final String treePath;
  final String topicFileName;
}

class WritersideTopicIdentityValidation {
  const WritersideTopicIdentityValidation({
    required this.topicId,
    required this.candidateTopicPath,
  });

  final String topicId;
  final String candidateTopicPath;
}

class WritersideTopicCreator {
  const WritersideTopicCreator({
    Future<void> Function(String treePath)? beforeTreePublish,
  }) : _beforeTreePublish = beforeTreePublish;

  /// Test seam invoked after the replacement tree is staged but immediately
  /// before its final compare-and-publish check.
  ///
  /// Production callers should leave this unset. The source comparison still
  /// runs after the callback, so using the seam cannot bypass the disk-change
  /// guard.
  final Future<void> Function(String treePath)? _beforeTreePublish;

  Future<WritersideTopicCreateResult> create(
    WritersideTopicCreateTarget target,
    WritersideTopicCreateRequest request, {
    String? initialSource,
    Future<void> Function()? validateBeforePublish,
    Future<void> Function(WritersideTopicIdentityValidation validation)?
    validateTopicIdentityBeforePublish,
  }) async {
    if (!target.topicDiscoveryComplete) {
      throw const BusyMarkException('writerside.topic.discovery-incomplete');
    }
    final rootPath = normalizePath(target.rootPath);
    final CanonicalPathAnchor rootAnchor;
    try {
      rootAnchor = await captureCanonicalDirectoryAnchor(rootPath);
      if (!p.equals(rootAnchor.requestedRootPath, rootAnchor.rootPath)) {
        throw AnchoredPathViolation(
          reason: AnchoredPathViolationReason.rootReplacement,
          path: rootAnchor.requestedRootPath,
        );
      }
    } on AnchoredPathViolation catch (error) {
      throw BusyMarkException(
        'writerside.topic.module-root-missing',
        args: {'path': error.path},
      );
    }
    final treeResolution = await resolveWritersideTreePath(
      rootAnchor,
      target.treePath,
    );
    if (treeResolution.type != FileSystemEntityType.file) {
      throw BusyMarkException(
        'writerside.topic.tree-file-missing',
        args: {'path': treeResolution.path},
      );
    }
    final treePath = treeResolution.path;
    final topicsRootDir = _safeRelativeDirectory(target.topicsRootDir);
    final topicsRootResolution = await _topicsRootPath(
      rootAnchor,
      p.join(rootAnchor.rootPath, topicsRootDir),
    );
    if (topicsRootResolution.type != FileSystemEntityType.directory &&
        topicsRootResolution.type != FileSystemEntityType.notFound) {
      throw const BusyMarkException('writerside.topic.topics-root-unsafe');
    }
    final topicsRootPath = topicsRootResolution.path;
    final topicFileName = _topicFileName(request.fileName, request.format);
    final topicId = p.basenameWithoutExtension(topicFileName);
    if (target.existingTopicIds.contains(topicId)) {
      throw BusyMarkException(
        'writerside.topic.id-exists',
        args: {'topicId': topicId},
      );
    }
    final title = request.title.trim();
    if (title.isEmpty) {
      throw const BusyMarkException('writerside.topic.title-required');
    }
    final topicSource =
        initialSource ??
        _topicSource(request.format, topicId, title, request.initialBody);
    if (request.format == WritersideTopicFormat.xml) {
      _validateXmlTopicSource(topicSource, expectedId: topicId);
    }

    final topicResolution = await resolveWritersideEditPath(
      rootAnchor,
      p.join(topicsRootPath, topicFileName),
      allowMissingAncestors: true,
      unsafeCode: 'writerside.topic.file-exists',
    );
    final topicPath = topicResolution.path;
    if (topicResolution.type != FileSystemEntityType.notFound) {
      throw BusyMarkException(
        'writerside.topic.file-exists',
        args: {'path': topicPath},
      );
    }

    final treeSource = await File(treePath).readAsString();
    final updatedTree = _updatedTree(
      treePath: treePath,
      source: treeSource,
      topicFileName: topicFileName,
      request: request,
    );

    final checkedTopicsRoot = await _topicsRootPath(rootAnchor, topicsRootPath);
    if (checkedTopicsRoot.type == FileSystemEntityType.notFound) {
      await Directory(checkedTopicsRoot.path).create(recursive: true);
    } else if (checkedTopicsRoot.type != FileSystemEntityType.directory) {
      throw const BusyMarkException('writerside.topic.topics-root-unsafe');
    }
    final createdTopicsRoot = await _topicsRootPath(rootAnchor, topicsRootPath);
    if (createdTopicsRoot.type != FileSystemEntityType.directory) {
      throw const BusyMarkException('writerside.topic.topics-root-unsafe');
    }
    var topicCreated = false;
    try {
      await validateBeforePublish?.call();
      await createWritersideTopicFile(rootAnchor, topicPath, topicSource);
      topicCreated = true;
      await WritersideFileUpdate.topicCreation.replace(
        rootAnchor,
        treePath,
        updatedTree,
        expectedCurrentSource: treeSource,
        beforePublish: _beforeTreePublish,
        validateBeforePublish: () async {
          if (validateTopicIdentityBeforePublish != null) {
            await validateTopicIdentityBeforePublish(
              WritersideTopicIdentityValidation(
                topicId: topicId,
                candidateTopicPath: topicPath,
              ),
            );
          }
          await validateBeforePublish?.call();
        },
      );
    } on Object {
      if (topicCreated) {
        await rollbackCreatedTopic(rootAnchor, topicPath, topicSource);
      }
      rethrow;
    }

    return WritersideTopicCreateResult(
      topicPath: topicPath,
      treePath: treePath,
      topicFileName: topicFileName,
    );
  }

  void _validateXmlTopicSource(String source, {required String expectedId}) {
    final XmlElement root;
    try {
      final document = XmlDocument.parse(source);
      root = document.rootElement;
      if (root.name.local != 'topic') {
        throw const FormatException('Expected a topic root');
      }
    } on Object {
      throw const BusyMarkException('writerside.toc.path-invalid');
    }
    final id = root.getAttribute('id');
    if (id == null || id.isEmpty) {
      throw const BusyMarkException('writerside.topic-file.missing-root-id');
    }
    if (id != expectedId) {
      throw BusyMarkException(
        'writerside.topic-file.root-id-mismatch',
        args: {'id': id, 'expectedId': expectedId},
      );
    }
  }

  Future<AnchoredPathResolution> _topicsRootPath(
    CanonicalPathAnchor anchor,
    String path,
  ) async {
    try {
      return await resolveAnchoredPath(
        anchor,
        path,
        allowRoot: false,
        allowMissingAncestors: true,
      );
    } on AnchoredPathViolation {
      throw const BusyMarkException('writerside.topic.topics-root-unsafe');
    }
  }

  String _updatedTree({
    required String treePath,
    required String source,
    required String topicFileName,
    required WritersideTopicCreateRequest request,
  }) {
    return insertWritersideTopicReferences(
      treePath: treePath,
      source: source,
      topicReferences: [topicFileName],
      placement: request.placement,
      referenceTopic: request.referenceTopic,
      referenceTocPath: request.referenceTocPath,
      referenceTocIdentity: request.referenceTocIdentity,
    );
  }

  String _safeRelativeDirectory(String value) {
    final directory = value.trim();
    if (directory.isEmpty ||
        directory == '.' ||
        directory == '..' ||
        p.isAbsolute(directory) ||
        directory.split(RegExp(r'[/\\]+')).contains('..')) {
      throw const BusyMarkException('writerside.topic.topics-root-unsafe');
    }
    return p.normalize(directory).replaceAll(r'\', '/');
  }

  String _topicFileName(String value, WritersideTopicFormat format) {
    final trimmed = value.trim();
    final expectedExtension = switch (format) {
      WritersideTopicFormat.markdown => '.md',
      WritersideTopicFormat.xml => '.topic',
    };
    final extension = p.extension(trimmed).toLowerCase();
    final fileName = extension.isEmpty ? '$trimmed$expectedExtension' : trimmed;
    return validateWritersideTopicFileName(
      fileName,
      requiredExtension: expectedExtension,
      unsafeCode: 'writerside.topic.file-name-unsafe',
      invalidCode: 'writerside.topic.file-name-invalid',
      extensionCode: 'writerside.topic.file-extension-mismatch',
    );
  }

  String _topicSource(
    WritersideTopicFormat format,
    String id,
    String title,
    String? body,
  ) {
    return switch (format) {
      WritersideTopicFormat.markdown =>
        '${writersideMarkdownHeading(title)}\n\n${body ?? ''}',
      WritersideTopicFormat.xml =>
        '<?xml version="1.0" encoding="UTF-8"?>\n'
            '<topic xsi:noNamespaceSchemaLocation="https://resources.jetbrains.com/writerside/1.0/topic.v2.xsd" '
            'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" '
            'title="${escapeWritersideXmlAttribute(title)}" id="${escapeWritersideXmlAttribute(id)}">\n'
            "  ${body ?? '<p>Start writing here.</p>'}\n"
            '</topic>\n',
    };
  }
}
