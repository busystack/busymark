import '../../writerside/writerside_property_validation.dart';
import 'dart:convert';
import '../../core/source_span.dart';
import '../../core/uri_utils.dart';
import 'package:flutter/foundation.dart';

import '../../core/path_utils.dart';
import '../../markdown/busymark_document.dart';
import '../../markdown/document_outline.dart';
import '../../markdown/busymark_markdown_serializer.dart';
import '../../markdown/markdown_model.dart';
import '../../markdown/markdown_list_source.dart';
import '../../markdown/semantic_html_inline.dart';
import '../../markdown/markdown_source_map.dart';
import '../../markdown/markdown_parser.dart';
import '../../markdown/markdown_front_matter.dart';
import '../../markdown/math_syntax.dart';
import '../../markdown/raw_html_adapter.dart';
import '../../spellcheck/spelling_replacement.dart';
import '../inline_semantics.dart';
import 'wysiwyg_commands.dart';
import 'wysiwyg_inline_controller.dart';
import 'writerside_editing_adapter.dart';
import '../../writerside/writerside_schema.dart';
import '../../writerside/writerside_project.dart';
import '../../writerside/writerside_document_parser.dart';
import '../../writerside/writerside_document_serializer.dart';
import '../../writerside/writerside_document.dart';

BusyBlock busyMarkWysiwygImmutableBlockSnapshot(BusyBlock block) {
  BusyInline snapshotInline(BusyInline inline) {
    return BusyInline(
      kind: inline.kind,
      audio: inline.audio,
      text: inline.text,
      destination: inline.destination,
      children: List.unmodifiable([
        for (final child in inline.children) snapshotInline(child),
      ]),
      attributes: Map.unmodifiable(inline.attributes),
    );
  }

  return BusyBlock(
    id: block.id,
    kind: block.kind,
    audio: block.audio,
    inlines: List.unmodifiable([
      for (final inline in block.inlines) snapshotInline(inline),
    ]),
    children: List.unmodifiable([
      for (final child in block.children)
        busyMarkWysiwygImmutableBlockSnapshot(child),
    ]),
    attributes: Map.unmodifiable(block.attributes),
    rawSource: block.rawSource,
    sourceSpan: block.sourceSpan,
    preserveRaw: block.preserveRaw,
    isSourceOnly: block.isSourceOnly,
    isGenerated: block.isGenerated,
    isSourceProtected: block.isSourceProtected,
    dirty: block.dirty,
  );
}

enum BusyWysiwygReplacementScope { fieldContent, documentRange }

class _BlockPosition {
  const _BlockPosition(this.block, this.parent, this.rootIndex);
  final BusyBlock block;
  final _BlockPosition? parent;
  final int rootIndex;
}

class _HeadingPosition {
  const _HeadingPosition(this.block, this.parent, this.level);
  final BusyBlock block;
  final _HeadingPosition? parent;
  final int level;
}

class BusyMarkWysiwygDocumentController extends ChangeNotifier {
  BusyMarkWysiwygDocumentController({
    required BusyDocument document,
    BusyMarkMarkdownSerializer serializer = const BusyMarkMarkdownSerializer(),
  }) : _document = _ensureEditableDocument(
         busyMarkWysiwygBindMarkdownReferences(document),
       ),
       _serializer = serializer;

  BusyDocument _document;
  final BusyMarkMarkdownSerializer _serializer;
  int _generatedBlockIndex = 0;
  BusyDocument? _indexedDocument;
  final _positions = <String, _BlockPosition>{};
  final _headingsByRoot = <_HeadingPosition?>[];

  void _ensureBlockIndex() {
    if (identical(_indexedDocument, _document)) return;
    _positions.clear();
    _headingsByRoot.clear();
    void visit(BusyBlock block, _BlockPosition? parent, int rootIndex) {
      final position = _BlockPosition(block, parent, rootIndex);
      // Match the existing depth-first first-match behavior, including models
      // with duplicate IDs. Parent links use positions, rather than ID lookups.
      _positions.putIfAbsent(block.id, () => position);
      for (final child in block.children) {
        visit(child, position, rootIndex);
      }
    }

    _HeadingPosition? heading;
    final firstRootIndices = <String, int>{};
    for (var i = 0; i < _document.blocks.length; i++) {
      final block = _document.blocks[i];
      if (block.kind == BusyBlockKind.heading) {
        final level = int.tryParse(block.attributes['level'] ?? '') ?? 1;
        while (heading != null && heading.level >= level) {
          heading = heading.parent;
        }
        heading = _HeadingPosition(block, heading, level);
      }
      _headingsByRoot.add(heading);
      visit(block, null, firstRootIndices.putIfAbsent(block.id, () => i));
    }
    _indexedDocument = _document;
  }

  BusyDocument get document => _document;

  String get markdown => _document.isXmlTopic
      ? const WritersideEditingAdapter().serializeXml(_document)
      : _serializer.serialize(_document);

  void rebaseCommittedSource(String source) {
    if (_document.isXmlTopic) {
      _document = const WritersideEditingAdapter().rebaseXml(_document, source);
    } else if (_document.isWriterside) {
      // Every Writerside editing projection needs current authored positions,
      // including a topic containing only headings and paragraphs. List
      // ownership reparsing remains limited to the structural cases below.
      final current = _document;
      bool needsOwnership(List<BusyBlock> blocks, BusyBlock? owner) {
        for (final b in blocks) {
          if (_isListItemKind(b.kind) &&
              !b.attributes.containsKey('element') &&
              owner?.attributes['busymark-list-form'] != 'markdown') {
            return true;
          }
          if (b.attributes['busymark-list-form'] == 'markdown' &&
              (b.children.any((c) => !_isListItemKind(c.kind)) ||
                  b.attributes['busymark-native-members'] !=
                      jsonEncode(b.children.map((c) => c.id).toList()))) {
            return true;
          }
          if (b.dirty &&
              b.attributes.containsKey('element') &&
              b.attributes['busymark-list-form'] != 'markdown' &&
              (b.rawSource == null ||
                  b.rawSource!.trimLeft().startsWith('<'))) {
            return true;
          }
          if (needsOwnership(b.children, b)) return true;
        }
        return false;
      }

      final hasListItems = _flattenBlocks(
        current.blocks,
      ).any((b) => _isListItemKind(b.kind));
      var rebased = hasListItems && needsOwnership(current.blocks, null)
          ? _reparseNativeListOwnership(source)
          : const MarkdownParser().rebindSourceMetadata(current, source);
      final generatedAnchors = {
        for (final heading in rebased.outline)
          if (heading.editorBlockId != null) heading.editorBlockId!: heading.id,
      };
      BusyBlock commit(BusyBlock block) {
        final attrs = {...block.attributes}
          ..remove('busymark-property-edits')
          ..remove('busymark-property-line-ending');
        if (block.kind == BusyBlockKind.heading &&
            !attrs.containsKey('element') &&
            attrs['generatedId'] == 'true' &&
            generatedAnchors.containsKey(block.id)) {
          attrs['id'] = generatedAnchors[block.id]!;
        }
        if (block.attributes.containsKey(
              'busymark-writerside-source-attributes',
            ) ||
            WritersideEditingAdapter.sourceAttributes(block).isNotEmpty) {
          attrs['busymark-writerside-source-attributes'] = jsonEncode(
            WritersideEditingAdapter.sourceAttributes(block),
          );
        }
        return block.copyWith(
          attributes: attrs,
          dirty: false,
          children: block.children.map(commit).toList(),
        );
      }

      rebased = rebased.copyWith(blocks: rebased.blocks.map(commit).toList());
      _document = busyMarkWysiwygBindMarkdownReferences(rebased);
    } else if (_hasRemoteImages() || _hasAudio()) {
      _document = const MarkdownParser().rebindMediaSpans(_document, source);
    }
  }

  bool _hasAudio() => _flattenBlocks(_document.blocks).any(
    (block) =>
        block.audio != null ||
        _containsInlineKind(block.inlines, BusyInlineKind.audio),
  );

  bool _hasRemoteImages() {
    bool hasImage(BusyInline inline) =>
        (inline.kind == BusyInlineKind.image &&
            isRemoteImageSource(inline.destination)) ||
        inline.children.any(hasImage);

    return _flattenBlocks(_document.blocks).any(
      (block) =>
          (block.kind == BusyBlockKind.image &&
              isRemoteImageSource(block.attributes['src'])) ||
          block.inlines.any(hasImage),
    );
  }

  BusyDocument _reparseNativeListOwnership(String source) {
    final parsed = busyMarkWysiwygBindMarkdownReferences(
      const MarkdownParser()
          .parse(
            filePath: _document.filePath,
            source: source,
            mode: _document.mode,
            validateLocalReferences: false,
          )
          .busyDocument,
    );
    bool member(BusyBlock b) =>
        !b.isSourceOnly &&
        b.kind != BusyBlockKind.frontMatter &&
        b.attributes['busymark-list-form'] != 'markdown';
    final before = _flattenBlocks(_document.blocks).where(member).toList();
    final after = _flattenBlocks(parsed.blocks).where(member).toList();
    // Reparse our own transaction, retaining editing identities only when the
    // complete authored member sequence agrees. Replacement buffers do not use
    // this reconciliation and pending property sessions stay revision-bound.
    if (before.length != after.length ||
        Iterable.generate(before.length).any(
          (i) =>
              (before[i].kind != after[i].kind &&
                  !(_isListItemKind(before[i].kind) &&
                      _isListItemKind(after[i].kind))) ||
              WritersideEditingAdapter.tagForBlock(before[i]) !=
                  WritersideEditingAdapter.tagForBlock(after[i]) ||
              before[i].plainText != after[i].plainText,
        )) {
      return parsed;
    }
    final identities = {
      for (var i = 0; i < before.length; i++) after[i].id: before[i].id,
    };
    final owners = {
      for (final b in _flattenBlocks(_document.blocks))
        if (b.attributes['busymark-list-form'] == 'markdown')
          jsonEncode(b.children.map((c) => c.id).toList()): b.id,
    };
    BusyBlock rekey(BusyBlock b) {
      final children = b.children.map(rekey).toList();
      final native = b.attributes['busymark-list-form'] == 'markdown';
      final signature = jsonEncode(children.map((c) => c.id).toList());
      final id = native
          ? owners[signature] ?? _nextGeneratedBlockId('list')
          : identities[b.id] ?? b.id;
      return b.copyWith(
        id: id,
        children: children,
        attributes: {
          ...b.attributes,
          if (b.attributes.containsKey('busymark-native-members'))
            'busymark-native-members': signature,
        },
      );
    }

    return parsed.copyWith(blocks: parsed.blocks.map(rekey).toList());
  }

  @override
  void notifyListeners() {
    _indexedDocument = null;
    _document = _ensureEditableDocument(_document);
    super.notifyListeners();
  }

  void replaceDocument(BusyDocument document) {
    _document = _ensureEditableDocument(
      busyMarkWysiwygBindMarkdownReferences(document),
    );
    notifyListeners();
  }

  String blockText(String blockId) {
    final block = blockById(blockId);
    return block == null ? '' : busyMarkWysiwygEditableText(block);
  }

  List<BusyBlock> elementPath(String blockId) {
    _ensureBlockIndex();
    final position = _positions[blockId];
    if (position == null) return [];
    final reversed = <BusyBlock>[];
    for (var current = position; ;) {
      reversed.add(current.block);
      final parent = current.parent;
      if (parent == null) break;
      current = parent;
    }
    final path = reversed.reversed.toList();
    if (!_document.isXmlTopic && path.isNotEmpty) {
      final headings = <BusyBlock>[];
      for (
        var heading = _headingsByRoot[position.rootIndex];
        heading != null;
        heading = heading.parent
      ) {
        if (heading.block.id != blockId) headings.add(heading.block);
      }
      return [...headings.reversed, ...path];
    }
    return path;
  }

  List<String> availableVariableReferences(
    WritersideProjectIndex index,
    String moduleId,
    String blockId,
  ) {
    final target = blockById(blockId);
    if (target == null) {
      return const [];
    }
    final names = <String>{
      for (final s in index.symbols)
        if (s.moduleId == moduleId &&
            s.kind == WritersideSymbolKind.variable &&
            s.scopeSpan == null)
          s.name,
    };
    // Read local declarations from authored parents, avoiding stale index
    // offsets after structural edits. Markdown root declarations share topic
    // scope, while a declaration inside a tab/chapter remains in that parent.
    final scopes = [
      if (!_document.isXmlTopic) _document.blocks,
      for (final parent in elementPath(blockId)) parent.children,
    ];
    for (final children in scopes) {
      for (final child in children) {
        final name = child.attributes['name'];
        if (child.attributes['element'] == 'var' && name != null) {
          names.add(name);
        }
      }
    }
    return names.toList()..sort();
  }

  bool canInsertWriterside(
    BusyWritersideInsertCommand command,
    String? blockId,
  ) {
    if (!_document.isWriterside || blockId == null) return false;
    final target = blockById(blockId);
    if (target == null ||
        target.preserveRaw ||
        target.isSourceProtected ||
        target.isGenerated) {
      return false;
    }
    if (command == BusyWritersideInsertCommand.variable) {
      return !busyMarkIsWritersideContainer(target) &&
          target.kind == BusyBlockKind.paragraph;
    }
    if (command == BusyWritersideInsertCommand.convertListToProcedure) {
      return _listToProcedureSelection(blockId) != null;
    }
    final parent = _insertionParent(target);
    final tag = switch (command) {
      BusyWritersideInsertCommand.procedure => 'procedure',
      BusyWritersideInsertCommand.tabs => 'tabs',
      BusyWritersideInsertCommand.definitionList => 'deflist',
      BusyWritersideInsertCommand.include => 'include',
      BusyWritersideInsertCommand.video => 'video',
      BusyWritersideInsertCommand.tldr => 'tldr',
      _ => '',
    };
    final parentTag = parent == null
        ? 'topic'
        : parent.attributes['element'] ?? 'chapter';
    if (!WritersideSchema.childElementNames(parentTag).contains(tag)) {
      return false;
    }
    if (command == BusyWritersideInsertCommand.tldr) {
      if (!{'topic', 'chapter'}.contains(parentTag)) return false;
      final siblings = parent?.children ?? _document.blocks;
      if (_document.isXmlTopic ||
          parent != null && busyMarkIsWritersideContainer(parent)) {
        if (siblings.any((b) => b.attributes['element'] == 'tldr')) {
          return false;
        }
      } else if (_document.blocks.any(
        (b) =>
            b.attributes['element'] == 'tldr' &&
            elementPath(b.id)
                    .where((p) => p.kind == BusyBlockKind.heading)
                    .lastOrNull
                    ?.id ==
                parent?.id,
      )) {
        return false;
      }
    }
    return true;
  }

  BusyBlock? _insertionParent(BusyBlock target) {
    if (!_document.isXmlTopic && target.kind == BusyBlockKind.heading) {
      return target;
    }
    if (busyMarkIsWritersideContainer(target) &&
        !{
          'tabs',
          'deflist',
          'list',
          'procedure',
        }.contains(target.attributes['element'])) {
      return target;
    }
    final path = elementPath(target.id);
    for (final parent in path.reversed.skip(1)) {
      if (busyMarkIsWritersideContainer(parent)) return parent;
      if (!_document.isXmlTopic && parent.kind == BusyBlockKind.heading) {
        return parent;
      }
    }
    return null;
  }

  BusyBlock _newWritersideElement(
    String tag, {
    String title = '',
    Map<String, String> attributes = const {},
    List<BusyBlock> children = const [],
  }) {
    final container = WritersideEditingAdapter.containers.contains(tag);
    return BusyBlock(
      id: _nextGeneratedBlockId(tag),
      kind: switch (tag) {
        'procedure' => BusyBlockKind.writersideProcedure,
        'tabs' || 'tab' => BusyBlockKind.writersideTabs,
        'video' => BusyBlockKind.video,
        'p' => BusyBlockKind.paragraph,
        _ => BusyBlockKind.writersideRawXml,
      },
      inlines: WritersideEditingAdapter.titleElements.contains(tag)
          ? [BusyInline(kind: BusyInlineKind.text, text: title)]
          : const [],
      children: children,
      dirty: true,
      attributes: {
        'element': tag,
        ...attributes,
        if (container) busyMarkWritersideContainerAttribute: 'true',
        if (WritersideEditingAdapter.titleElements.contains(tag))
          'title': title,
      },
    );
  }

  String? insertWriterside(
    BusyWritersideInsertCommand command,
    String blockId, {
    required String title,
    Map<String, String> attributes = const {},
  }) {
    if (!canInsertWriterside(command, blockId)) return null;
    if (command == BusyWritersideInsertCommand.convertListToProcedure) {
      return convertListToProcedure(blockId, title: title);
    }
    final tag = switch (command) {
      BusyWritersideInsertCommand.procedure => 'procedure',
      BusyWritersideInsertCommand.tabs => 'tabs',
      BusyWritersideInsertCommand.definitionList => 'deflist',
      BusyWritersideInsertCommand.include => 'include',
      BusyWritersideInsertCommand.video => 'video',
      BusyWritersideInsertCommand.tldr => 'tldr',
      _ => '',
    };
    if (tag.isEmpty) return null;
    for (final required in WritersideSchema.requiredAttributesFor(tag)) {
      if ((attributes[required] ?? '').trim().isEmpty) return null;
    }
    final itemTag = switch (tag) {
      'procedure' => 'step',
      'tabs' => 'tab',
      'deflist' => 'def',
      _ => null,
    };
    final inserted = _newWritersideElement(
      tag,
      title: title,
      attributes: attributes,
      children: itemTag == null
          ? tag == 'tldr'
                ? [_newWritersideElement('p')]
                : []
          : [
              _newWritersideElement(
                itemTag,
                title: title,
                children: [_newWritersideElement('p')],
              ),
            ],
    );
    final target = blockById(blockId)!;
    final parent = _insertionParent(target);
    if (parent != null && busyMarkIsWritersideContainer(parent)) {
      _replaceBlock(parent.id, (block) {
        final children = [...block.children];
        var index = children.indexWhere((b) => b.id == target.id);
        if (tag == 'tldr') {
          index = children.indexWhere(
            (b) => !b.isSourceOnly && b.attributes['element'] != 'title',
          );
          children.insert(index < 0 ? children.length : index, inserted);
        } else {
          children.insert(index < 0 ? children.length : index + 1, inserted);
        }
        return block.copyWith(children: children, dirty: true);
      });
    } else {
      final anchor = tag == 'tldr' && parent != null ? parent.id : blockId;
      _document = _document.copyWith(
        blocks: _insertBlocksAfter(_document.blocks, anchor, [inserted]),
      );
      notifyListeners();
    }
    return inserted.id;
  }

  ({BusyBlock? list, List<BusyBlock> items, BusyBlockKind kind})?
  _listToProcedureSelection(String blockId) {
    final target = elementPath(
      blockId,
    ).where((b) => _isListItemKind(b.kind)).lastOrNull;
    if (target == null || target.kind == BusyBlockKind.taskListItem) {
      return null;
    }
    final path = elementPath(target.id);
    final list = path
        .where((b) => b.attributes['element'] == 'list')
        .lastOrNull;
    final siblings =
        list?.children ??
        (path.length > 1 && busyMarkIsWritersideContainer(path[path.length - 2])
            ? path[path.length - 2].children
            : _document.blocks);
    final index = siblings.indexWhere((b) => b.id == target.id);
    if (index < 0) return null;
    var start = index, end = index + 1;
    while (start > 0 && siblings[start - 1].kind == target.kind) {
      start--;
    }
    while (end < siblings.length && siblings[end].kind == target.kind) {
      end++;
    }
    final items = list == null
        ? siblings.sublist(start, end)
        : siblings.where((b) => !b.isSourceOnly).toList();
    if (items.any(
      (b) =>
          !_isListItemKind(b.kind) ||
          b.preserveRaw ||
          b.isSourceProtected ||
          WritersideEditingAdapter.sourceAttributes(b).keys.any(
            (a) => !WritersideSchema.attributesFor('step').contains(a),
          ),
    )) {
      return null;
    }
    if (list != null &&
        WritersideEditingAdapter.sourceAttributes(list).keys.any(
          (a) =>
              a != 'type' &&
              !WritersideSchema.attributesFor('procedure').contains(a),
        )) {
      return null;
    }
    final parentPath = elementPath(list?.id ?? target.id);
    final parent = parentPath.length > 1
        ? parentPath[parentPath.length - 2]
        : null;
    final parentTag = parent == null
        ? 'topic'
        : parent.kind == BusyBlockKind.heading && !_document.isXmlTopic
        ? 'chapter'
        : WritersideEditingAdapter.tagForBlock(parent);
    if (!WritersideSchema.childElementNames(parentTag).contains('procedure')) {
      return null;
    }
    return (list: list, items: items, kind: target.kind);
  }

  String? convertListToProcedure(String blockId, {required String title}) {
    final selection = _listToProcedureSelection(blockId);
    if (selection == null) return null;
    final list = selection.list;
    final items = selection.items;
    final steps = [
      for (final item in items)
        _newWritersideElement(
          'step',
          attributes: WritersideEditingAdapter.sourceAttributes(item),
          children: [
            if (item.inlines.isNotEmpty)
              BusyBlock(
                id: _nextGeneratedBlockId('p'),
                kind: BusyBlockKind.paragraph,
                inlines: item.inlines,
                dirty: true,
              ),
            ...item.children,
          ],
        ),
    ];
    final procedure = _newWritersideElement(
      'procedure',
      title: title,
      attributes: {
        if (list != null) ...{
          for (final e in WritersideEditingAdapter.sourceAttributes(
            list,
          ).entries)
            if (WritersideSchema.attributesFor('procedure').contains(e.key) &&
                e.key != 'type')
              e.key: e.value,
        },
        'type': selection.kind == BusyBlockKind.orderedListItem
            ? 'steps'
            : 'choices',
      },
      children: list == null
          ? steps
          : [
              for (final child in list.children)
                if (child.isSourceOnly) child else steps[items.indexOf(child)],
            ],
    );
    if (list != null) {
      _document = _document.copyWith(
        blocks: _replaceBlockWithMany(_document.blocks, list.id, [procedure]),
      );
    } else {
      var blocks = _document.blocks;
      for (final item in items) {
        blocks = _replaceBlockWithMany(
          blocks,
          item.id,
          item == items.first ? [procedure] : [],
        );
      }
      _document = _document.copyWith(blocks: blocks);
    }
    notifyListeners();
    return procedure.id;
  }

  bool updateWritersideProperty(
    String blockId,
    String attribute,
    String? value,
  ) {
    final block = blockById(blockId);
    if (!_document.isWriterside ||
        block == null ||
        block.isSourceProtected ||
        block.preserveRaw) {
      return false;
    }
    final tag = WritersideEditingAdapter.propertyTag(_document, block);
    final name = attribute == 'language' ? 'lang' : attribute;
    if (!(block.kind == BusyBlockKind.heading &&
            !_document.isXmlTopic &&
            {'id', 'title'}.contains(attribute) &&
            (value == null || value.isEmpty)) &&
        validateWritersideProperty(
              tag,
              attribute,
              value,
              attributes: block.attributes,
              applicableAttributes: WritersideEditingAdapter.propertyAttributes(
                _document,
                block,
              ),
              hasTitleChild: block.children.any(
                (b) => b.attributes['element'] == 'title',
              ),
              inlineCode: block.kind == BusyBlockKind.codeBlock
                  ? block.plainText
                  : null,
            ) !=
            null) {
      return false;
    }
    if (name == 'id' &&
        value != null &&
        value.isNotEmpty &&
        _flatten(_document.blocks).any(
          (b) =>
              b.id != blockId &&
              b.attributes['id'] == value &&
              b.attributes['generatedId'] != 'true',
        )) {
      return false;
    }
    if (block.kind == BusyBlockKind.heading &&
        !_document.isXmlTopic &&
        WritersideEditingAdapter.topicHeading(_document)?.id == block.id &&
        {'collapsible', 'default-state'}.contains(name)) {
      return false;
    }
    if (!WritersideEditingAdapter.propertyAttributes(
          _document,
          block,
        ).contains(name) ||
        tag == 'topic' && name == 'id') {
      return false;
    }
    if (value != null &&
        value.isNotEmpty &&
        WritersideSchema.invalidAttributeValue(tag, name, value) != null) {
      return false;
    }
    if ((value == null || value.isEmpty && name != 'alt') &&
        WritersideSchema.requiredAttributesFor(tag).contains(name) &&
        !(name == 'title' &&
            block.children.any((b) => b.attributes['element'] == 'title')) &&
        !(block.kind == BusyBlockKind.heading &&
            !_document.isXmlTopic &&
            {'id', 'title'}.contains(name))) {
      return false;
    }
    if (block.attributes[attribute] == value ||
        (value == null || value.isEmpty && attribute != 'alt') &&
            !block.attributes.containsKey(attribute)) {
      return true;
    }
    // Markdown's list attribute line applies to the list, never to a li.
    // An item override therefore requires the existing semantic XML form.
    if (!_document.isXmlTopic &&
        _isListItemKind(block.kind) &&
        !block.attributes.containsKey('element') &&
        !_materializeNativeList(blockId)) {
      return false;
    }
    final imageRange = block.kind == BusyBlockKind.image
        ? busyInlineReferenceRanges(
            block.inlines,
          ).where((r) => r.kind == BusyInlineKind.image).firstOrNull
        : null;
    final imageSource = imageRange == null
        ? null
        : _patchNativeReferenceProperty(block, imageRange, attribute, value);
    _replaceBlock(blockId, (block) {
      final attrs = {...block.attributes};
      if (!_document.isXmlTopic &&
          block.rawSource != null &&
          (!block.dirty ||
              block.attributes.containsKey('busymark-property-edits')) &&
          (block.attributes.containsKey('element') ||
              {
                BusyBlockKind.paragraph,
                BusyBlockKind.heading,
                BusyBlockKind.codeBlock,
                BusyBlockKind.table,
                BusyBlockKind.image,
                BusyBlockKind.blockquote,
              }.contains(block.kind))) {
        final old = block.attributes['busymark-property-edits'];
        attrs['busymark-property-line-ending'] =
            (_document.source?.contains('\r\n') ?? false) ? '\r\n' : '\n';
        attrs['busymark-property-edits'] = imageSource != null
            ? old ?? '{}'
            : jsonEncode({
                if (old != null) ...(jsonDecode(old) as Map<String, dynamic>),
                attribute: value,
              });
      }
      if (value == null || value.isEmpty && attribute != 'alt') {
        attrs.remove(attribute);
      } else {
        attrs[attribute] = value;
      }
      if (attribute == 'checked' && block.kind == BusyBlockKind.taskListItem) {
        attrs['task'] = value ?? 'false';
      }
      if (attribute == 'language' &&
          (attrs['element'] == 'code-block' || attrs.containsKey('lang'))) {
        if (value == null || value.isEmpty) {
          attrs.remove('lang');
        } else {
          attrs['lang'] = value;
        }
      }
      if (attribute == 'id' && block.kind == BusyBlockKind.heading) {
        attrs['generatedId'] = 'false';
      }
      return block.copyWith(
        rawSource: imageSource ?? block.rawSource,
        attributes: attrs,
        dirty: true,
        inlines:
            block.kind == BusyBlockKind.image &&
                WritersideSchema.attributesFor('img').contains(attribute)
            ? block.inlines
                  .map((inline) => _imageProperty(inline, attribute, value))
                  .toList()
            : attribute == 'title' && busyMarkIsWritersideContainer(block)
            ? [BusyInline(kind: BusyInlineKind.text, text: value ?? '')]
            : block.inlines,
      );
    });
    if (tag == 'def' && attribute != 'title' && !_document.isXmlTopic) {
      final list = elementPath(
        blockId,
      ).where((b) => b.attributes['element'] == 'deflist').lastOrNull;
      if (list?.attributes['busymark-definition-form'] == 'markdown') {
        _replaceBlock(
          list!.id,
          (b) => b.copyWith(
            attributes: {...b.attributes}..remove('busymark-definition-form'),
            dirty: true,
          ),
        );
      }
    }
    return true;
  }

  bool _materializeNativeList(String blockId) {
    final path = elementPath(blockId);
    // Markdown chapter ancestry is structural navigation, not child ownership.
    final parent = path
        .where((b) => b.children.any((child) => child.id == blockId))
        .lastOrNull;
    final nativeList = parent?.attributes['busymark-list-form'] == 'markdown';
    if (nativeList &&
        WritersideEditingAdapter.nativeListHasMixedMarkers(parent!)) {
      return false;
    }
    final siblings = parent?.children ?? _document.blocks;
    final index = siblings.indexWhere((b) => b.id == blockId);
    if (index < 0) return false;
    var start = index, end = index + 1;
    if (nativeList) {
      // The parser's owner includes mixed task/non-task and loose items.
      start = 0;
      end = siblings.length;
    } else {
      // Adjacency cannot establish an authored list boundary.
      return false;
    }
    final items = siblings.sublist(start, end);
    bool convertible(BusyBlock b) =>
        !b.isSourceProtected &&
        !b.preserveRaw &&
        (_isListItemKind(b.kind) ||
            b.kind == BusyBlockKind.paragraph ||
            b.kind == BusyBlockKind.codeBlock ||
            busyMarkIsWritersideContainer(b)) &&
        (b.attributes['busymark-list-form'] == 'markdown' ||
            !b.children.any((child) => _isListItemKind(child.kind))) &&
        b.children.every(convertible);
    if (!items.every(convertible)) return false;

    Map<String, String> listAttributes(
      List<BusyBlock> members, [
      Map<String, String> authored = const {},
    ]) {
      final first = members.first;
      final markerStart = RegExp(
        r'^([0-9]+)[.)]$',
      ).firstMatch(first.attributes['marker'] ?? '')?.group(1);
      return {
        ...authored,
        'type':
            authored['type'] ??
            (first.kind == BusyBlockKind.orderedListItem
                ? 'decimal'
                : first.kind == BusyBlockKind.taskListItem
                ? 'checkbox'
                : 'bullet'),
        // An explicit Writerside start overrides Markdown marker numbering.
        // Infer only an absent override, separately for each list level.
        if (!authored.containsKey('start') &&
            first.kind == BusyBlockKind.orderedListItem &&
            markerStart != null &&
            markerStart != '1')
          'start': markerStart,
      };
    }

    BusyBlock convert(BusyBlock b) {
      if (b.attributes['busymark-list-form'] == 'markdown') {
        return _newWritersideElement(
          'list',
          attributes: listAttributes(
            b.children,
            WritersideEditingAdapter.sourceAttributes(b),
          ),
          children: b.children.map(convert).toList(),
        ).copyWith(id: b.id);
      }
      if (busyMarkIsWritersideContainer(b)) return b;
      final children = <BusyBlock>[];
      if (_isListItemKind(b.kind) && b.inlines.isNotEmpty) {
        children.add(
          BusyBlock(
            id: _nextGeneratedBlockId('p'),
            kind: BusyBlockKind.paragraph,
            inlines: b.inlines,
            attributes: const {'element': 'p'},
            dirty: true,
          ),
        );
      }
      children.addAll(b.children.map(convert));
      return BusyBlock(
        id: b.id,
        kind: b.kind,
        inlines: _isListItemKind(b.kind) ? const [] : b.inlines,
        children: children,
        dirty: true,
        attributes: {
          ...b.attributes,
          if (b.kind == BusyBlockKind.taskListItem &&
              b.attributes['task'] == 'true')
            'checked': 'true',
          'element': WritersideEditingAdapter.tagForBlock(b),
          if (_isListItemKind(b.kind))
            busyMarkWritersideContainerAttribute: 'true',
          if (b.kind == BusyBlockKind.codeBlock &&
              b.attributes['language'] != null)
            'lang': b.attributes['language']!,
        },
      );
    }

    final source = _document.source;
    final first = items.first.sourceSpan, last = items.last.sourceSpan;
    final span = source == null || first == null || last == null
        ? null
        : SourceSpan.fromOffsets(
            filePath: _document.filePath,
            source: source,
            startOffset: first.startOffset,
            endOffset: last.endOffset,
          );
    final list = _newWritersideElement(
      'list',
      attributes: listAttributes(
        items,
        nativeList
            ? WritersideEditingAdapter.sourceAttributes(parent!)
            : const {},
      ),
      children: items.map(convert).toList(),
    ).copyWith(sourceSpan: nativeList ? parent!.sourceSpan : span);
    if (nativeList) {
      _document = _document.copyWith(
        blocks: _replaceInBlocks(
          _document.blocks,
          parent!.id,
          (_) => list.copyWith(id: parent.id),
        ),
      );
      return true;
    }
    final replacement = [...siblings.take(start), list, ...siblings.skip(end)];
    _document = _document.copyWith(
      blocks: parent == null
          ? replacement
          : _replaceInBlocks(
              _document.blocks,
              parent.id,
              (b) => b.copyWith(children: replacement, dirty: true),
            ),
    );
    return true;
  }

  BusyInline _imageProperty(BusyInline inline, String name, String? value) {
    if (inline.kind == BusyInlineKind.image) {
      final attributes = {
        ...inline.attributes,
        if (!_document.isXmlTopic) 'busymark-writerside-attributes': 'true',
      };
      if (value == null || value.isEmpty && name != 'alt') {
        attributes.remove(name);
      } else {
        attributes[name] = value;
      }
      return inline.copyWith(
        text: name == 'alt' ? value ?? '' : inline.text,
        destination: name == 'src' ? value ?? '' : inline.destination,
        attributes: attributes,
      );
    }
    return inline.copyWith(
      children: inline.children
          .map((i) => _imageProperty(i, name, value))
          .toList(),
    );
  }

  /// Reference tuples are validated together and published as one model edit.
  bool updateIncludeReference(
    String blockId, {
    required String from,
    required String elementId,
    String? origin,
  }) {
    final block = blockById(blockId);
    if (!_document.isWriterside ||
        block == null ||
        block.attributes['element'] != 'include' ||
        block.isSourceProtected ||
        block.preserveRaw ||
        from.trim().isEmpty ||
        elementId.trim().isEmpty) {
      return false;
    }
    final attrs = {...block.attributes, 'from': from, 'element-id': elementId}
      ..remove('origin');
    if (origin?.isNotEmpty == true) attrs['origin'] = origin!;
    _replaceBlock(blockId, (b) => b.copyWith(attributes: attrs, dirty: true));
    return true;
  }

  bool resetTopicNavigation() {
    if (!_document.isWriterside ||
        !WritersideEditingAdapter.topicNavigationEditable(_document)) {
      return false;
    }
    final root = _document.blocks
        .where((b) => b.attributes['element'] == 'topic')
        .firstOrNull;
    final nodes = (root?.children ?? _document.blocks)
        .where((b) => b.attributes['element'] == 'show-structure')
        .toList();
    if (nodes.isEmpty) return true;
    if (nodes.length != 1 ||
        nodes.single.attributes.keys.any(
          {'instance', 'filter', 'switcher-key'}.contains,
        )) {
      return false;
    }
    if (root != null) {
      _replaceBlock(
        root.id,
        (b) => b.copyWith(
          children: b.children.where((c) => c.id != nodes.single.id).toList(),
          dirty: true,
        ),
      );
    } else {
      // A removed block cannot mark itself dirty. The Markdown serializer's
      // unchanged-source fast path would otherwise retain the declaration.
      // Locate its authored span in the current serialized generation, then
      // reparse through the existing adapter to keep all following locations
      // and inline bindings in the same coordinate system.
      final source = markdown;
      final parsed = const MarkdownParser()
          .parse(
            filePath: _document.filePath,
            source: source,
            mode: _document.mode,
            validateLocalReferences: false,
          )
          .busyDocument;
      final declaration = parsed.blocks
          .where((b) => b.attributes['element'] == 'show-structure')
          .singleOrNull;
      final span = declaration?.sourceSpan;
      if (span == null) return false;
      final next = source.replaceRange(span.startOffset, span.endOffset, '');
      if (!_publishMarkdownNavigationSource(next, removedId: nodes.single.id)) {
        return false;
      }
      notifyListeners();
    }
    return true;
  }

  bool manageWritersideItem(
    String containerId, {
    String? itemId,
    int? direction,
    bool remove = false,
    required String title,
  }) {
    final group = blockById(containerId);
    final tag = switch (group?.attributes['element']) {
      'tabs' => 'tab',
      'procedure' => 'step',
      'deflist' => 'def',
      _ => null,
    };
    if (group == null ||
        tag == null ||
        tag == 'tab' &&
            group.children.any((b) => b.kind == BusyBlockKind.codeBlock) &&
            !group.children.any((b) => b.attributes['element'] == 'tab') ||
        group.preserveRaw ||
        group.isSourceProtected) {
      return false;
    }
    final children = [...group.children];
    if (itemId == null) {
      children.add(
        _newWritersideElement(
          tag,
          title: title,
          children: [_newWritersideElement('p')],
        ),
      );
    } else {
      final index = children.indexWhere(
        (b) => b.id == itemId && b.attributes['element'] == tag,
      );
      if (index < 0) return false;
      if (remove) {
        if (children.where((b) => b.attributes['element'] == tag).length < 2) {
          return false;
        }
        children.removeAt(index);
      } else {
        final items = children
            .where((b) => b.attributes['element'] == tag)
            .toList();
        final ordinal = items.indexWhere((b) => b.id == itemId);
        final next = ordinal + (direction ?? 0);
        if (next < 0 || next >= items.length || next == ordinal) return false;
        final other = children.indexOf(items[next]);
        children[index] = items[next];
        children[other] = items[ordinal];
      }
    }
    _replaceBlock(
      containerId,
      (b) => b.copyWith(children: children, dirty: true),
    );
    return true;
  }

  void insertVariableReference(
    String blockId,
    String name,
    int start,
    int end,
  ) {
    final block = blockById(blockId);
    if (block == null ||
        !canInsertWriterside(BusyWritersideInsertCommand.variable, blockId)) {
      return;
    }
    final value = BusyInline(
      kind: BusyInlineKind.writersideVariable,
      text: name,
      attributes: {'reference': name},
    );
    final (:before, :after) = _partitionInlinesForReplacement(
      block.inlines,
      start,
      end,
    );
    _replaceBlock(
      blockId,
      (b) => b.copyWith(inlines: [...before, value, ...after], dirty: true),
    );
  }

  bool updateTopicSwitcherLabel(String value) {
    if (_document.isXmlTopic) {
      final root = _document.blocks
          .where((b) => b.attributes['element'] == 'topic')
          .firstOrNull;
      return root != null &&
          updateWritersideProperty(root.id, 'switcher-label', value);
    }
    if (!_document.isWriterside) {
      return false;
    }
    if (_document.frontMatter['switcher-label'] == value ||
        value.isEmpty && !_document.frontMatter.containsKey('switcher-label')) {
      return true;
    }
    final raw = _document.rawFrontMatter;
    final newline = _document.source?.contains('\r\n') == true ? '\r\n' : '\n';
    final line = 'switcher-label: ${encodeWritersideSwitcherLabel(value)}';
    final labelPattern = RegExp(r'^switcher-label:[^\r\n]*', multiLine: true);
    final nextRaw = value.isEmpty
        ? (raw ?? '').replaceFirst(
            RegExp(r'^switcher-label:[^\r\n]*(?:\r?\n|$)', multiLine: true),
            '',
          )
        : raw == null
        ? '---$newline$line$newline---$newline'
        : labelPattern.hasMatch(raw)
        ? raw.replaceFirst(labelPattern, line)
        : raw.replaceFirstMapped(
            RegExp(r'^---[ \t]*\r?\n'),
            (m) => '${m[0]}$line$newline',
          );
    final source = markdown;
    final nextSource = raw == null
        ? '$nextRaw$newline$source'
        : source.replaceFirst(raw, nextRaw);
    _document = _document.copyWith(
      source: nextSource,
      rawFrontMatter: nextRaw,
      frontMatter: {
        for (final entry in _document.frontMatter.entries)
          if (entry.key != 'switcher-label') entry.key: entry.value,
        if (value.isNotEmpty) 'switcher-label': value,
      },
    );
    notifyListeners();
    return true;
  }

  bool updateTopicNavigation(String attribute, String value) {
    if (!{'for', 'depth'}.contains(attribute)) return false;
    final root = _document.blocks
        .where((b) => b.attributes['element'] == 'topic')
        .firstOrNull;
    final existing = (root?.children ?? _document.blocks)
        .where((b) => b.attributes['element'] == 'show-structure')
        .firstOrNull;
    return setTopicNavigation(
      present: true,
      forElements: attribute == 'for'
          ? value
          : existing?.attributes['for'] ?? '',
      depth: attribute == 'depth' ? value : existing?.attributes['depth'] ?? '',
    );
  }

  /// Publish a complete unscoped declaration as one document transaction.
  /// Absence, an empty declaration and an explicit configuration are distinct.
  bool setTopicNavigation({
    required bool present,
    String forElements = '',
    String depth = '',
  }) {
    if (!_document.isWriterside ||
        !WritersideEditingAdapter.topicNavigationEditable(_document) ||
        validateWritersideProperty('show-structure', 'depth', depth) != null ||
        validateWritersideProperty('show-structure', 'for', forElements) !=
            null) {
      return false;
    }
    final root = _document.blocks
        .where((b) => b.attributes['element'] == 'topic')
        .firstOrNull;
    final siblings = root?.children ?? _document.blocks;
    final declarations = siblings
        .where((b) => b.attributes['element'] == 'show-structure')
        .toList();
    if (declarations.length > 1 ||
        declarations.any(
          (b) => b.attributes.keys.any(
            {'instance', 'filter', 'switcher-key'}.contains,
          ),
        )) {
      return false;
    }
    final existing = declarations.firstOrNull;
    if (!present) return resetTopicNavigation();
    final attrs = {...?existing?.attributes}
      ..remove('for')
      ..remove('depth');
    if (forElements.isNotEmpty) attrs['for'] = forElements;
    if (depth.isNotEmpty) attrs['depth'] = depth;
    if (existing != null) {
      if (mapEquals(attrs, existing.attributes)) return true;
      _replaceBlock(
        existing.id,
        (b) => b.copyWith(attributes: attrs, dirty: true),
      );
      return true;
    }
    final node = _newWritersideElement(
      'show-structure',
      attributes: attrs,
    ).copyWith(isSourceOnly: _document.isXmlTopic);
    if (root != null) {
      _replaceBlock(
        root.id,
        (b) => b.copyWith(children: [node, ...b.children], dirty: true),
      );
    } else {
      final source = markdown;
      final parsed = const MarkdownParser()
          .parse(
            filePath: _document.filePath,
            source: source,
            mode: _document.mode,
            validateLocalReferences: false,
          )
          .busyDocument;
      final heading = WritersideEditingAdapter.topicHeading(parsed);
      final offset =
          heading?.sourceSpan?.endOffset ?? parsed.rawFrontMatter?.length ?? 0;
      final newline = source.contains('\r\n') ? '\r\n' : '\n';
      final fragment = _serializer.serializeBlock(node);
      final next = source.replaceRange(
        offset,
        offset,
        '${offset == 0 ? '' : '$newline$newline'}$fragment${offset == source.length ? newline : ''}',
      );
      if (!_publishMarkdownNavigationSource(next, inserted: node)) return false;
      notifyListeners();
    }
    return true;
  }

  /// Navigation changes one known top-level owner. Rebase locations through
  /// the existing parser while retaining the editor identities of every other
  /// block, including its nested children. Reject a changed structural shape.
  bool _publishMarkdownNavigationSource(
    String source, {
    String? removedId,
    BusyBlock? inserted,
  }) {
    final parsed = _ensureEditableDocument(
      const MarkdownParser()
          .parse(
            filePath: _document.filePath,
            source: source,
            mode: _document.mode,
            validateLocalReferences: false,
          )
          .busyDocument,
    );
    final previous = _document.blocks
        .where(
          (b) =>
              b.id != removedId && b.attributes['element'] != 'show-structure',
        )
        .toList();
    var index = 0;
    BusyBlock? retain(BusyBlock fresh, BusyBlock old) {
      if (fresh.kind != old.kind ||
          fresh.plainText != old.plainText ||
          fresh.children.length != old.children.length) {
        return null;
      }
      final children = <BusyBlock>[];
      for (var i = 0; i < fresh.children.length; i++) {
        final child = retain(fresh.children[i], old.children[i]);
        if (child == null) return null;
        children.add(child);
      }
      return fresh.copyWith(
        id: old.id,
        children: children,
        attributes: {
          ...fresh.attributes,
          if (fresh.attributes.containsKey('editorBlockId'))
            'editorBlockId': old.id,
        },
      );
    }

    final blocks = <BusyBlock>[];
    for (final block in parsed.blocks) {
      if (block.attributes['element'] == 'show-structure') {
        if (inserted == null) return false;
        blocks.add(block.copyWith(id: inserted.id));
      } else {
        if (index >= previous.length) return false;
        final retained = retain(block, previous[index++]);
        if (retained == null) return false;
        blocks.add(retained);
      }
    }
    if (index != previous.length) return false;
    _document = busyMarkWysiwygBindMarkdownReferences(
      parsed.copyWith(blocks: blocks),
    );
    return true;
  }

  bool updateInlineReference(
    String blockId,
    BusyInlineStyleRange target,
    String attribute,
    String value,
  ) {
    final block = blockById(blockId);
    if (block == null || block.preserveRaw) {
      return false;
    }
    final ranges = busyInlineReferenceRanges(block.inlines);
    final index = ranges.indexWhere(
      (r) =>
          r.start == target.start &&
          r.end == target.end &&
          r.kind == target.kind &&
          (target.referenceIndex == null ||
              r.referenceIndex == target.referenceIndex) &&
          mapEquals(r.attributes, target.attributes),
    );
    if (index < 0) return false;
    final range = ranges[index];
    if (range.kind == BusyInlineKind.writersideVariable) {
      if (value.trim().isEmpty) {
        return false;
      }
      final (:before, :after) = _partitionInlinesForReplacement(
        block.inlines,
        range.start,
        range.end,
      );
      final inlines = [
        ...before,
        BusyInline(
          kind: range.kind,
          text: value,
          attributes: {...range.attributes, 'reference': value},
        ),
        ...after,
      ];
      if (block.attributes.containsKey('busymark-native-source-map')) {
        return _publishMappedNativeReference(
          block,
          range,
          attribute,
          value,
          inlines,
        );
      }
      _replaceBlock(blockId, (b) => b.copyWith(inlines: inlines, dirty: true));
      return true;
    }
    final tag = switch (range.kind) {
      BusyInlineKind.link => 'a',
      BusyInlineKind.image => 'img',
      BusyInlineKind.writersideShortcut => 'shortcut',
      _ => null,
    };
    if (tag == null ||
        validateWritersideProperty(
              tag,
              attribute,
              value,
              attributes: range.attributes,
            ) !=
            null ||
        value.isNotEmpty &&
            WritersideSchema.invalidAttributeValue(tag, attribute, value) !=
                null ||
        attribute == 'key' && value.isEmpty && range.start == range.end) {
      return false;
    }
    if (range.attributes[attribute] == value ||
        value.isEmpty &&
            attribute != 'alt' &&
            !range.attributes.containsKey(attribute)) {
      return true;
    }
    final patchedSource =
        block.attributes.containsKey('busymark-native-source-map')
        ? null
        : _patchNativeReferenceProperty(block, range, attribute, value);
    var offset = 0;
    var replaced = false;
    var referenceIndex = 0;
    BusyInline replace(BusyInline inline) {
      final start = offset;
      final ordinal =
          {
            BusyInlineKind.link,
            BusyInlineKind.image,
            BusyInlineKind.writersideVariable,
            BusyInlineKind.writersideShortcut,
          }.contains(inline.kind)
          ? referenceIndex++
          : null;
      if (!replaced &&
          inline.kind == range.kind &&
          ordinal == range.referenceIndex &&
          start == range.start &&
          start + inline.plainText.length == range.end &&
          mapEquals(inline.attributes, range.attributes)) {
        offset += inline.plainText.length;
        replaced = true;
        final attributes = {
          ...inline.attributes,
          if (!_document.isXmlTopic) 'busymark-writerside-attributes': 'true',
        };
        if (attribute == 'href') attributes.remove('busymark-ignored-href');
        if (value.isEmpty && attribute != 'alt') {
          attributes.remove(attribute);
        } else {
          attributes[attribute] = value;
        }
        return inline.copyWith(
          attributes: attributes,
          destination: {'src', 'href'}.contains(attribute)
              ? value
              : inline.destination,
          text: attribute == 'alt' ? value : inline.text,
        );
      }
      if (inline.children.isNotEmpty) {
        return inline.copyWith(children: inline.children.map(replace).toList());
      }
      offset += inline.plainText.length;
      return inline;
    }

    final inlines = block.inlines.map(replace).toList();
    if (!replaced) return false;
    if (block.attributes.containsKey('busymark-native-source-map')) {
      return _publishMappedNativeReference(
        block,
        range,
        attribute,
        value,
        inlines,
      );
    }
    _replaceBlock(
      blockId,
      (b) => b.copyWith(
        inlines: inlines,
        dirty: true,
        rawSource: patchedSource ?? b.rawSource,
        attributes: {
          ...b.attributes,
          if (patchedSource != null)
            'busymark-property-edits':
                b.attributes['busymark-property-edits'] ?? '{}',
        },
      ),
    );
    return true;
  }

  /// A property edit in transformed list content must publish its mapped span,
  /// not serialize the containing loose list or XML island. Reuse the parser
  /// and our existing transaction rebind to retain the actual member identities.
  bool _publishMappedNativeReference(
    BusyBlock block,
    BusyInlineStyleRange range,
    String attribute,
    String value,
    List<BusyInline> inlines,
  ) {
    final source = _document.source;
    if (source == null || source != markdown) return false;
    final occurrence =
        WritersideEditingAdapter.authoredInlineRanges(_document, source, block)
            .where(
              (e) =>
                  e.range.kind == range.kind &&
                  e.range.start == range.start &&
                  e.range.end == range.end &&
                  e.range.referenceIndex == range.referenceIndex,
            )
            .singleOrNull;
    if (occurrence == null) return false;
    var begin = occurrence.begin;
    var end = occurrence.end;
    String replacement;
    if (range.kind == BusyInlineKind.writersideVariable) {
      replacement = '%$value%';
    } else if (block.attributes.containsKey('element') ||
        occurrence.xmlSource ||
        range.kind == BusyInlineKind.writersideShortcut) {
      final normalized =
          block.attributes['busymark-native-inline-source'] ?? block.rawSource;
      if (normalized == null ||
          occurrence.localBegin < 0 ||
          occurrence.localEnd > normalized.length) {
        return false;
      }
      final raw = normalized.substring(
        occurrence.localBegin,
        occurrence.localEnd,
      );
      final parsed = const WritersideDocumentParser().parseXml(
        filePath: '',
        source: raw,
      );
      final element = parsed.nodes.singleOrNull;
      if (!parsed.isWellFormed || element is! WritersideElementNode) {
        return false;
      }
      final attributes = {...element.attributes};
      if (value.isEmpty && attribute != 'alt') {
        attributes.remove(attribute);
      } else {
        attributes[attribute] = value;
      }
      final changed = const WritersideDocumentSerializer().serialize(
        parsed.copyWith(nodes: [element.copyWith(attributes: attributes)]),
      );
      if (changed == raw) return true;
      // Adding a physical line inside a transformed fragment would require a
      // new Markdown prefix with no authored mapping. Reject before staging.
      if (value.contains('\n') || value.contains('\r')) return false;
      var first = 0;
      while (first < raw.length &&
          first < changed.length &&
          raw[first] == changed[first]) {
        first++;
      }
      var suffix = 0;
      while (suffix < raw.length - first &&
          suffix < changed.length - first &&
          raw[raw.length - suffix - 1] ==
              changed[changed.length - suffix - 1]) {
        suffix++;
      }
      // Removing an attribute must retain its separating newlines (and their
      // Markdown prefixes). Narrow deletion to the authored name/value tokens.
      if (value.isEmpty &&
          attribute != 'alt' &&
          raw.substring(first, raw.length - suffix).contains('\n')) {
        while (first < raw.length - suffix &&
            RegExp(r'\s').hasMatch(raw[first])) {
          first++;
        }
      }
      final localStart = occurrence.localBegin + first;
      final localStop = occurrence.localBegin + raw.length - suffix;
      final mappedStart = markdownProjectedSourceOffset(
        block,
        localStart,
        inline: true,
      );
      final mappedStop = markdownProjectedSourceOffset(
        block,
        localStop,
        inline: true,
      );
      if (mappedStart == null || mappedStop == null) return false;
      // A lexical replacement cannot consume removed Markdown prefixes. Check
      // every interior boundary as well as both ends before publication.
      for (var i = localStart; i <= localStop; i++) {
        if (markdownProjectedSourceOffset(block, i, inline: true) !=
            mappedStart + i - localStart) {
          return false;
        }
      }
      begin = mappedStart;
      end = mappedStop;
      replacement = changed.substring(
        first.clamp(0, changed.length - suffix),
        changed.length - suffix,
      );
    } else {
      final raw =
          block.attributes['busymark-native-inline-source'] ?? block.rawSource;
      if (raw == null) return false;
      final changed = _patchNativeReferenceProperty(
        block.copyWith(rawSource: raw),
        range,
        attribute,
        value,
      );
      if (changed == null) return false;
      var first = 0;
      while (first < raw.length &&
          first < changed.length &&
          raw[first] == changed[first]) {
        first++;
      }
      var suffix = 0;
      while (suffix < raw.length - first &&
          suffix < changed.length - first &&
          raw[raw.length - suffix - 1] ==
              changed[changed.length - suffix - 1]) {
        suffix++;
      }
      final start = markdownProjectedSourceOffset(block, first, inline: true);
      final stop = markdownProjectedSourceOffset(
        block,
        raw.length - suffix,
        inline: true,
      );
      if (start == null || stop == null) return false;
      begin = start;
      end = stop;
      replacement = changed.substring(first, changed.length - suffix);
    }
    if (begin < 0 || end < begin || end > source.length) return false;
    final nextSource = source.replaceRange(begin, end, replacement);
    final previous = _document;
    _document = _document.copyWith(
      blocks: _replaceInBlocks(
        _document.blocks,
        block.id,
        (b) => b.copyWith(inlines: inlines),
      ),
    );
    final rebound = _reparseNativeListOwnership(nextSource);
    final retained = _flattenBlocks(
      rebound.blocks,
    ).where((b) => b.id == block.id).singleOrNull;
    if (retained == null ||
        retained.plainText != inlines.map((i) => i.plainText).join()) {
      _document = previous;
      return false;
    }
    _document = busyMarkWysiwygBindMarkdownReferences(rebound);
    notifyListeners();
    return true;
  }

  // Use the established positioned parser to preserve the occurrence, link
  // wrapper, reference definition and surrounding formatting. Writerside's
  // native attribute syntax permits local image src/alt overrides. Link href
  // overrides are ignored by the builder, so change only that native link.
  String? _patchNativeReferenceProperty(
    BusyBlock block,
    BusyInlineStyleRange range,
    String attribute,
    String? value,
  ) {
    if (_document.mode != MarkdownMode.writersideMarkdown ||
        _document.isXmlTopic ||
        block.attributes.containsKey('element') ||
        block.rawSource == null ||
        block.dirty &&
            !block.attributes.containsKey('busymark-property-edits') ||
        !{BusyInlineKind.image, BusyInlineKind.link}.contains(range.kind)) {
      return null;
    }
    final raw = block.rawSource!;
    final mapped = const MarkdownSourceMapper()
        .createInlineParserContext(
          documentSource: _document.source ?? markdown,
          mode: _document.mode,
        )
        .parseMapped(raw);
    final peers = busyInlineReferenceRanges(
      block.inlines,
    ).where((r) => r.kind == range.kind).toList();
    final candidates =
        mapped.ranges.entries.where((e) => e.key.kind == range.kind).toList()
          ..sort((a, b) => a.value.start.compareTo(b.value.start));
    final ordinal = peers.indexWhere(
      (r) =>
          r.start == range.start &&
          r.end == range.end &&
          r.referenceIndex == range.referenceIndex,
    );
    if (ordinal < 0 || candidates.length != peers.length) return null;
    final positioned = candidates[ordinal].value;
    final end = positioned.end;
    if (range.kind == BusyInlineKind.link &&
        attribute == 'href' &&
        value != null) {
      final destination = value
          .replaceAll('\\', '\\\\')
          .replaceAll('(', '\\(')
          .replaceAll(')', '\\)')
          .replaceAll(' ', '%20')
          .replaceAll('\r', '%0D')
          .replaceAll('\n', '%0A');
      final labelEnd = positioned.labelEnd;
      final labelStart = positioned.labelStart;
      if (labelEnd == null || labelStart == null) return null;
      var title = '';
      if (positioned.titleStart != null && positioned.titleEnd != null) {
        var start = positioned.titleStart! - 1;
        while (start > labelEnd + 2 && RegExp(r'\s').hasMatch(raw[start - 1])) {
          start--;
        }
        title = raw.substring(start, positioned.titleEnd! + 1);
      } else if (range.attributes['title']?.isNotEmpty == true) {
        final original = range.attributes['title']!.replaceAll('"', '&quot;');
        title = ' "$original"';
      }
      final label = positioned.isAutolink
          ? '[${raw.substring(labelStart, labelEnd)}]'
          : raw.substring(positioned.start, labelEnd + 1);
      final cleaned =
          _patchNativeReferenceProperty(block, range, 'href', null) ?? raw;
      return cleaned.replaceRange(
        positioned.start,
        end,
        '$label($destination$title)',
      );
    }
    final suffix = RegExp(
      r'^\{(?:\s*[\w:.-]+\s*=\s*"[^"]*"\s*)+\}',
    ).firstMatch(raw.substring(end));
    var attributes = suffix == null
        ? ''
        : suffix[0]!.substring(1, suffix.end - 1);
    final pattern = RegExp(
      '(?:^|\\s+)${RegExp.escape(attribute)}\\s*=\\s*"[^"]*"',
    );
    final escaped = (value ?? '')
        .replaceAll('&', '&amp;')
        .replaceAll('"', '&quot;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;');
    final replacement = value == null || value.isEmpty && attribute != 'alt'
        ? ''
        : '$attribute="$escaped"';
    if (pattern.hasMatch(attributes)) {
      attributes = attributes.replaceFirstMapped(
        pattern,
        (m) =>
            '${m[0]!.startsWith(' ') && replacement.isNotEmpty ? ' ' : ''}$replacement',
      );
    } else if (replacement.isNotEmpty) {
      attributes = '${attributes.trimRight()} $replacement';
    }
    final ending = attributes.trim().isEmpty ? '' : '{${attributes.trim()}}';
    return raw.replaceRange(end, end + (suffix?.end ?? 0), ending);
  }

  String _blockStructurePrefix(BusyBlock block) {
    return switch (block.kind) {
      BusyBlockKind.heading =>
        '${'#' * (int.tryParse(block.attributes['level'] ?? '') ?? 1)} ',
      BusyBlockKind.unorderedListItem =>
        '${block.attributes['marker'] ?? '-'} ',
      BusyBlockKind.orderedListItem => '${block.attributes['marker'] ?? '1.'} ',
      BusyBlockKind.taskListItem =>
        '${block.attributes['ordered'] == 'true' ? block.attributes['marker'] ?? '1.' : '-'} '
            '[${block.attributes['task'] == 'true' ? 'x' : ' '}] ',
      BusyBlockKind.blockquote => '> ',
      _ => '',
    };
  }

  String _sourceWithBlockStructure(BusyBlock block, String source) =>
      '${_blockStructurePrefix(block)}$source';

  BusyWysiwygTextSplitResult? updateMathSource(
    String blockId,
    String source, {
    int? sourceCaretOffset,
    BusyWysiwygReplacementScope replacementScope =
        BusyWysiwygReplacementScope.fieldContent,
  }) {
    final current = blockById(blockId);
    if (current == null) {
      return null;
    }
    List<BusyBlock> fieldBlocks(BusyDocument parsed) {
      final blocks = parsed.blocks
          .where((b) => b.kind != BusyBlockKind.frontMatter && !b.isSourceOnly)
          .toList();
      // The source fragment's first parser-owned list represents the existing
      // item's owner, which remains in the destination tree. Replace members
      // of that owner, rather than nesting an artificial copy inside the item.
      if (_isListItemKind(current.kind) &&
          blocks.firstOrNull?.attributes['busymark-list-form'] == 'markdown') {
        return [...blocks.first.children, ...blocks.skip(1)];
      }
      return blocks;
    }

    final structuralPrefix = _blockStructurePrefix(current);
    final parsed = const MarkdownParser().parse(
      filePath: _document.filePath,
      source: '$structuralPrefix$source',
      mode: _document.mode,
      validateLocalReferences: false,
    );
    final parsedBlocks = fieldBlocks(parsed.busyDocument);
    List<int>? descendantOwnerPath;
    if (replacementScope == BusyWysiwygReplacementScope.fieldContent &&
        current.children.isNotEmpty) {
      var ownerMarker = '\ue018';
      while (source.contains(ownerMarker)) {
        ownerMarker = '${ownerMarker}x';
      }
      final anchored = const MarkdownParser().parse(
        filePath: _document.filePath,
        source: '$structuralPrefix$ownerMarker$source',
        mode: _document.mode,
        validateLocalReferences: false,
      );
      final anchoredBlocks = fieldBlocks(anchored.busyDocument);
      descendantOwnerPath = _blockPathContainingText(
        anchoredBlocks,
        ownerMarker,
      )?.path;
      if (descendantOwnerPath == null) return null;
    }
    var replacements = parsedBlocks.isEmpty
        ? [
            BusyBlock(
              id: current.id,
              kind: BusyBlockKind.paragraph,
              inlines: [BusyInline(kind: BusyInlineKind.text, text: source)],
              sourceSpan: current.sourceSpan,
              dirty: true,
            ),
          ]
        : [
            for (final (index, parsedBlock) in parsedBlocks.indexed)
              BusyBlock(
                id: index == 0
                    ? current.id
                    : _nextGeneratedBlockId('math-edit'),
                kind: parsedBlock.kind,
                inlines: parsedBlock.inlines,
                children: parsedBlock.children,
                attributes: _mathEditedBlockAttributes(
                  current,
                  parsedBlock,
                  firstReplacement: index == 0,
                ),
                rawSource: parsedBlock.rawSource,
                sourceSpan: index == 0 ? current.sourceSpan : null,
                preserveRaw: false,
                dirty: true,
              ),
          ];
    if (descendantOwnerPath != null) {
      final owner = _blockAtPath(replacements, descendantOwnerPath);
      if (owner == null || owner.kind != current.kind) return null;
      replacements = _replaceBlockAtPath(
        replacements,
        descendantOwnerPath,
        owner.copyWith(children: [...owner.children, ...current.children]),
      );
    }

    var destinationPath = const <int>[0];
    var destinationOffset = replacements.firstOrNull?.plainText.length ?? 0;
    if (sourceCaretOffset != null && parsedBlocks.isNotEmpty) {
      var marker = '\ue019';
      while (source.contains(marker)) {
        marker = '${marker}x';
      }
      final caret = sourceCaretOffset.clamp(0, source.length).toInt();
      final marked = const MarkdownParser().parse(
        filePath: _document.filePath,
        source: '$structuralPrefix${source.replaceRange(caret, caret, marker)}',
        mode: _document.mode,
        validateLocalReferences: false,
      );
      final markedBlocks = fieldBlocks(marked.busyDocument);
      final located = _blockPathContainingText(markedBlocks, marker);
      if (located != null) {
        destinationPath = located.path;
        final markedDestination = _blockAtPath(markedBlocks, located.path);
        final editableOffset = markedDestination == null
            ? -1
            : busyMarkWysiwygEditableText(markedDestination).indexOf(marker);
        destinationOffset = editableOffset < 0
            ? located.offset
            : editableOffset;
      }
    }
    _document = _document.copyWith(
      blocks: _replaceBlockWithMany(_document.blocks, blockId, replacements),
    );
    notifyListeners();
    final destination = _blockAtPath(replacements, destinationPath);
    final fallback = replacements.firstOrNull;
    if (destination == null && fallback == null) return null;
    final resolved = destination ?? fallback!;
    final destinationText = busyMarkWysiwygEditableText(resolved);
    return BusyWysiwygTextSplitResult(
      blockId: resolved.id,
      offset: destinationOffset.clamp(0, destinationText.length).toInt(),
    );
  }

  ({int selectionStart, int selectionEnd})? insertInlineMath(
    String blockId,
    int selectionStart,
    int selectionEnd, {
    String fallbackExpression = 'x',
  }) {
    final current = blockById(blockId);
    if (current == null || busyMarkWysiwygBlockContainsMath(current)) {
      return null;
    }
    final text = current.plainText;
    final rawStart = selectionStart < selectionEnd
        ? selectionStart
        : selectionEnd;
    final rawEnd = selectionStart < selectionEnd
        ? selectionEnd
        : selectionStart;
    final start = rawStart.clamp(0, text.length).toInt();
    final end = rawEnd.clamp(start, text.length).toInt();
    final rawExpression = start == end
        ? fallbackExpression
        : text.substring(start, end);
    final parts = _inlineMathExpressionParts(rawExpression);
    if (parts == null) {
      return null;
    }
    final collapsed = start == end;
    final contentStart = collapsed ? start : start + parts.leading.length;
    final contentEnd = collapsed ? end : end - parts.trailing.length;
    final partition = _partitionInlinesForReplacement(
      current.inlines,
      contentStart,
      contentEnd,
    );
    final before = [
      ...partition.before,
      if (collapsed && parts.leading.isNotEmpty)
        BusyInline(kind: BusyInlineKind.text, text: parts.leading),
    ];
    final after = [
      if (collapsed && parts.trailing.isNotEmpty)
        BusyInline(kind: BusyInlineKind.text, text: parts.trailing),
      ...partition.after,
    ];
    BusyInline? math;
    List<BusyInline>? inlines;
    for (final form in const [
      BusyMathSourceForm.dollarInline,
      BusyMathSourceForm.githubDollarBacktick,
    ]) {
      final candidate = _inlineMath(parts.expression, form);
      final candidateInlines = [...before, candidate, ...after];
      if (_serializedInlineMathParses(
        candidateInlines,
        mode: _document.mode,
        serializer: _serializer,
      )) {
        math = candidate;
        inlines = candidateInlines;
        break;
      }
    }
    if (math == null || inlines == null) {
      return null;
    }
    final updated = current.copyWith(
      inlines: inlines,
      attributes: _attributesAfterInlineMathEdit(current, inlines),
      preserveRaw: false,
      dirty: true,
    );
    _document = _document.copyWith(
      blocks: _replaceInBlocks(_document.blocks, blockId, (_) => updated),
    );
    final prefixSource = _serializer.serializeBlock(
      BusyBlock(
        id: 'wysiwyg-math-prefix',
        kind: BusyBlockKind.paragraph,
        inlines: before,
        dirty: true,
      ),
    );
    final form = busyMathSourceFormFromName(
      math.attributes[busyMarkMathSourceFormAttribute],
    );
    final openingLength = form == BusyMathSourceForm.githubDollarBacktick
        ? 2
        : 1;
    notifyListeners();
    return (
      selectionStart: prefixSource.length + openingLength,
      selectionEnd:
          prefixSource.length + openingLength + parts.expression.length,
    );
  }

  ({String source, int selectionStart, int selectionEnd})?
  buildInlineMathSourceInsertion(
    String blockId,
    String source,
    int selectionStart,
    int selectionEnd, {
    String fallbackExpression = 'x',
  }) {
    final current = blockById(blockId);
    if (current == null) {
      return null;
    }
    final rawStart = selectionStart < selectionEnd
        ? selectionStart
        : selectionEnd;
    final rawEnd = selectionStart < selectionEnd
        ? selectionEnd
        : selectionStart;
    final start = rawStart.clamp(0, source.length).toInt();
    final end = rawEnd.clamp(start, source.length).toInt();
    final collapsed = start == end;
    final rawExpression = collapsed
        ? fallbackExpression
        : source.substring(start, end);
    final parts = _inlineMathExpressionParts(rawExpression);
    if (parts == null) {
      return null;
    }
    final replaceStart = collapsed ? start : start + parts.leading.length;
    final replaceEnd = collapsed ? end : end - parts.trailing.length;
    final existing = _parseMathEditSource(current, source);
    final existingMath = _mathInlineCount(existing);
    for (final form in const [
      BusyMathSourceForm.dollarInline,
      BusyMathSourceForm.githubDollarBacktick,
    ]) {
      final mathSource = _inlineMathSource(parts.expression, form);
      final replacement = collapsed
          ? '${parts.leading}$mathSource${parts.trailing}'
          : mathSource;
      final candidate = source.replaceRange(
        replaceStart,
        replaceEnd,
        replacement,
      );
      final parsed = _parseMathEditSource(current, candidate);
      final validationExpression = _uniqueMathValidationExpression(
        source,
        parts.expression,
      );
      final validationSource = _inlineMathSource(validationExpression, form);
      final validationReplacement = collapsed
          ? '${parts.leading}$validationSource${parts.trailing}'
          : validationSource;
      final validationCandidate = source.replaceRange(
        replaceStart,
        replaceEnd,
        validationReplacement,
      );
      final validationParsed = _parseMathEditSource(
        current,
        validationCandidate,
      );
      final expectedInlines = _singleEditableBlockInlines(validationParsed);
      final actualInlines = _singleEditableBlockInlines(parsed);
      if (_mathInlineCount(validationParsed) != existingMath + 1 ||
          _matchingMathInlineCount(
                validationParsed,
                expression: validationExpression,
                form: form,
              ) !=
              1 ||
          expectedInlines == null ||
          actualInlines == null ||
          !_inlineListsSemanticallyEqual(
            _replaceValidationMath(
              expectedInlines,
              validationExpression: validationExpression,
              expression: parts.expression,
              form: form,
            ),
            actualInlines,
          )) {
        continue;
      }
      final expressionStart =
          replaceStart +
          (collapsed ? parts.leading.length : 0) +
          (form == BusyMathSourceForm.githubDollarBacktick ? 2 : 1);
      return (
        source: candidate,
        selectionStart: expressionStart,
        selectionEnd: expressionStart + parts.expression.length,
      );
    }
    return null;
  }

  BusyDocument _parseMathEditSource(BusyBlock current, String source) {
    return const MarkdownParser()
        .parse(
          filePath: _document.filePath,
          source: _sourceWithBlockStructure(current, source),
          mode: _document.mode,
          validateLocalReferences: false,
        )
        .busyDocument;
  }

  String? insertDisplayMathAfter(String blockId, {String expression = 'x'}) {
    if (_document.isXmlTopic) return null;
    if (blockById(blockId) == null) {
      return null;
    }
    final mathId = _nextGeneratedBlockId('math');
    final paragraphId = _nextGeneratedBlockId('paragraph');
    _document = _document.copyWith(
      blocks: _insertBlocksAfter(_document.blocks, blockId, [
        BusyBlock(
          id: mathId,
          kind: BusyBlockKind.math,
          inlines: [
            BusyInline(
              kind: BusyInlineKind.math,
              text: expression,
              attributes: {
                busyMarkMathExpressionAttribute: expression,
                busyMarkMathDisplayAttribute: 'true',
                busyMarkMathSourceFormAttribute:
                    BusyMathSourceForm.doubleDollarDisplay.name,
              },
            ),
          ],
          attributes: {
            busyMarkMathExpressionAttribute: expression,
            busyMarkMathDisplayAttribute: 'true',
            busyMarkMathSourceFormAttribute:
                BusyMathSourceForm.doubleDollarDisplay.name,
          },
          rawSource: '\$\$\n$expression\n\$\$',
          preserveRaw: false,
          dirty: true,
        ),
        BusyBlock(
          id: paragraphId,
          kind: BusyBlockKind.paragraph,
          inlines: _textInlines(''),
          attributes: const {busyMarkPreserveEmptyParagraphAttribute: 'true'},
          dirty: true,
        ),
      ]),
    );
    notifyListeners();
    return mathId;
  }

  BusyBlock? blockById(String blockId) {
    _ensureBlockIndex();
    return _positions[blockId]?.block;
  }

  String admonitionTargetId(String blockId) {
    String? target;

    void visit(List<BusyBlock> blocks, BusyBlock? enclosingAdmonition) {
      for (final block in blocks) {
        final isAdmonition =
            block.kind == BusyBlockKind.writersideAdmonition ||
            block.attributes[busyMarkWritersideAdmonitionAttribute] == 'true';
        final nextEnclosing = isAdmonition ? block : enclosingAdmonition;
        if (block.id == blockId) {
          target = nextEnclosing?.id ?? blockId;
          return;
        }
        visit(block.children, nextEnclosing);
        if (target != null) {
          return;
        }
      }
    }

    visit(_document.blocks, null);
    return target ?? blockId;
  }

  void updateBlockText(
    String blockId,
    String text, {
    Iterable<BusyInlineKind> activeInlineKinds = const [],
    bool preserveTextWhitespace = false,
    bool normalizePastedFormatting = false,
    ({int start, int end})? replacedRange,
  }) {
    _replaceBlock(
      blockId,
      (block) => _blockWithEditedText(
        block,
        text,
        activeInlineKinds: activeInlineKinds,
        preserveTextWhitespace: preserveTextWhitespace,
        normalizePastedFormatting: normalizePastedFormatting,
        replacedRange: replacedRange,
      ),
    );
  }

  void updateTableCellText(
    String tableBlockId,
    String cellId,
    String text, {
    ({int start, int end})? replacedRange,
  }) {
    _updateTableCellText(
      tableBlockId,
      cellId,
      text,
      parseMarkdownSource: false,
      replacedRange: replacedRange,
    );
  }

  void updateTableCellMarkdownSource(
    String tableBlockId,
    String cellId,
    String source,
  ) {
    _updateTableCellText(
      tableBlockId,
      cellId,
      source,
      parseMarkdownSource: true,
    );
  }

  /// Applies a verified spelling plan directly to the owning inline leaves.
  /// This intentionally bypasses whole-string style-range inference.
  bool replaceSpellingInBlock({
    required String blockId,
    required String expectedFieldText,
    required SpellingReplacementPlan plan,
    String? preparedFieldText,
    String? preparedSource,
  }) {
    final current = blockById(blockId);
    if (current == null ||
        current.isSourceProtected ||
        busyMarkWysiwygEditableText(current) != expectedFieldText) {
      return false;
    }
    final sourceResult = _replaceSpellingUsingSource(
      blockId: blockId,
      current: current,
      plan: plan,
      preparedSource: preparedSource,
    );
    if (sourceResult != null) return sourceResult;
    if (busyMarkWysiwygBlockContainsMath(current)) {
      late final String updatedSource;
      if (preparedFieldText != null) {
        if (preparedFieldText == expectedFieldText) return false;
        updatedSource = preparedFieldText;
      } else {
        try {
          updatedSource = plan.applyToField(expectedFieldText);
        } on StateError {
          return false;
        }
      }
      updateMathSource(blockId, updatedSource);
      return true;
    }
    final updatedInlines = _applySpellingLeafEdits(
      current.inlines,
      plan.richLeafEdits,
    );
    if (updatedInlines == null) return false;
    final updatedText = updatedInlines.map((inline) => inline.plainText).join();
    _replaceBlock(
      blockId,
      (block) => block.copyWith(
        inlines: updatedInlines,
        attributes: _attributesAfterInlineMathEdit(block, updatedInlines),
        preserveRaw: false,
        dirty: true,
      ),
    );
    return updatedText != current.plainText;
  }

  bool replaceSpellingInTableCell({
    required String tableBlockId,
    required String cellId,
    required String expectedFieldText,
    required SpellingReplacementPlan plan,
    String? preparedFieldText,
    String? preparedSource,
  }) {
    final table = blockById(tableBlockId);
    final current = blockById(cellId);
    if (table?.kind != BusyBlockKind.table ||
        current == null ||
        current.isSourceProtected ||
        busyMarkWysiwygEditableText(current) != expectedFieldText) {
      return false;
    }
    final sourceResult = _replaceSpellingUsingSource(
      blockId: cellId,
      current: current,
      plan: plan,
      preparedSource: preparedSource,
    );
    if (sourceResult != null) return sourceResult;
    if (busyMarkWysiwygBlockContainsMath(current)) {
      late final String updatedSource;
      if (preparedFieldText != null) {
        if (preparedFieldText == expectedFieldText) return false;
        updatedSource = preparedFieldText;
      } else {
        try {
          updatedSource = plan.applyToField(expectedFieldText);
        } on StateError {
          return false;
        }
      }
      updateTableCellMarkdownSource(tableBlockId, cellId, updatedSource);
      return true;
    }
    final updatedInlines = _applySpellingLeafEdits(
      current.inlines,
      plan.richLeafEdits,
    );
    if (updatedInlines == null) return false;
    var changed = false;
    _document = _document.copyWith(
      blocks: _replaceInBlocks(_document.blocks, tableBlockId, (block) {
        if (block.kind != BusyBlockKind.table) return block;
        final children = _replaceInBlocks(block.children, cellId, (cell) {
          changed = true;
          return cell.copyWith(
            inlines: updatedInlines,
            preserveRaw: false,
            dirty: true,
          );
        });
        return changed
            ? block.copyWith(
                children: children,
                preserveRaw: false,
                dirty: true,
              )
            : block;
      }),
    );
    if (!changed) return false;
    notifyListeners();
    return true;
  }

  bool? _replaceSpellingUsingSource({
    required String blockId,
    required BusyBlock current,
    required SpellingReplacementPlan plan,
    required String? preparedSource,
  }) {
    final source = _document.source;
    if (source == null || source != markdown) return null;
    if (plan.sourceEdits.isEmpty) return false;
    try {
      final replacement = plan.applyToSource(source);
      if (preparedSource != null && preparedSource != replacement) return false;
      late final String expectedField;
      if (busyMarkWysiwygBlockContainsMath(current)) {
        // Math fields expose Markdown source as their editable field. Their
        // spelling atoms have field offsets, not inline-leaf paths.
        expectedField = plan.applyToField(busyMarkWysiwygEditableText(current));
      } else {
        final updatedInlines = _applySpellingLeafEdits(
          current.inlines,
          plan.richLeafEdits,
        );
        if (updatedInlines == null) return false;
        expectedField = busyMarkWysiwygEditableText(
          current.copyWith(inlines: updatedInlines),
        );
      }
      final parsed = const MarkdownParser()
          .parse(
            filePath: _document.filePath,
            source: replacement,
            mode: _document.mode,
            validateLocalReferences: false,
          )
          .busyDocument;
      BusyBlock? find(Iterable<BusyBlock> blocks) {
        for (final block in blocks) {
          if (block.id == blockId) return block;
          final child = find(block.children);
          if (child != null) return child;
        }
        return null;
      }

      final updated = find(parsed.blocks);
      if (updated == null ||
          busyMarkWysiwygEditableText(updated) != expectedField ||
          _serializer.serialize(parsed) != replacement) {
        return false;
      }
      replaceDocument(parsed);
      return true;
    } on Object {
      return false;
    }
  }

  /// A table cell accepts inline formatting; block boundaries become spaces.
  int? insertStyledInlinesInTableCell({
    required String tableBlockId,
    required String cellId,
    required int selectionStart,
    required int selectionEnd,
    required List<BusyWysiwygStyledBlock> blocks,
    String? fieldSource,
  }) {
    final cell = blockById(cellId);
    final table = blockById(tableBlockId);
    if (cell == null || table?.kind != BusyBlockKind.table || blocks.isEmpty) {
      return null;
    }
    final inserted = busyMarkTableCellInlinesFromBlocks([
      for (final block in blocks) busyMarkWysiwygClipboardBlock(block),
    ]);
    if (fieldSource != null) {
      if (fieldSource != busyMarkWysiwygEditableText(cell)) return null;
      final start = selectionStart.clamp(0, fieldSource.length);
      final end = selectionEnd.clamp(start, fieldSource.length);
      final inlineSource = _serializer.serializeInlineFragment(inserted);
      final next = fieldSource.replaceRange(start, end, inlineSource);
      updateTableCellMarkdownSource(tableBlockId, cellId, next);
      final updated = blockById(cellId)!;
      final caret = start + inlineSource.length;
      return busyMarkWysiwygBlockContainsMath(updated)
          ? caret
          : const MarkdownParser()
                .parseInlineFragment(
                  source: next.substring(0, caret),
                  mode: _document.mode,
                )
                .fold<int>(
                  0,
                  (length, inline) => length + inline.plainText.length,
                );
    }
    final start = selectionStart.clamp(0, cell.plainText.length);
    final end = selectionEnd.clamp(start, cell.plainText.length);
    final partition = _partitionInlinesForReplacement(cell.inlines, start, end);
    _replaceBlock(
      tableBlockId,
      (table) => table.copyWith(
        children: _replaceInBlocks(
          table.children,
          cellId,
          (cell) => cell.copyWith(
            inlines: [...partition.before, ...inserted, ...partition.after],
            preserveRaw: false,
            dirty: true,
          ),
        ),
        preserveRaw: false,
        dirty: true,
      ),
    );
    return start +
        inserted.fold<int>(
          0,
          (length, inline) => length + inline.plainText.length,
        );
  }

  void _updateTableCellText(
    String tableBlockId,
    String cellId,
    String text, {
    required bool parseMarkdownSource,
    ({int start, int end})? replacedRange,
  }) {
    var changed = false;
    _document = _document.copyWith(
      blocks: _replaceInBlocks(_document.blocks, tableBlockId, (block) {
        if (block.kind != BusyBlockKind.table) {
          return block;
        }
        final rows = <BusyBlock>[];
        for (final row in block.children) {
          var rowChanged = false;
          final cells = <BusyBlock>[];
          for (final cell in row.children) {
            if (cell.id == cellId) {
              final acceptedText = busyMarkNormalizeTableCellText(
                text,
                previousText: parseMarkdownSource
                    ? busyMarkWysiwygEditableText(cell)
                    : cell.plainText,
              );
              cells.add(
                parseMarkdownSource
                    ? _tableCellWithEditedSource(cell, acceptedText)
                    : _blockWithEditedText(
                        cell,
                        acceptedText,
                        replacedRange: replacedRange,
                      ),
              );
              rowChanged = true;
              changed = true;
            } else {
              cells.add(cell);
            }
          }
          rows.add(
            rowChanged ? row.copyWith(children: cells, dirty: true) : row,
          );
        }
        if (!changed) {
          return block;
        }
        return block.copyWith(children: rows, preserveRaw: false, dirty: true);
      }),
    );
    if (changed) {
      notifyListeners();
    }
  }

  BusyBlock _tableCellWithEditedSource(BusyBlock cell, String source) {
    final inlines = const MarkdownParser().parseInlineFragment(
      source: source,
      mode: _document.mode,
    );
    return cell.copyWith(
      inlines: inlines.isEmpty ? _textInlines(source) : inlines,
      preserveRaw: false,
      dirty: true,
    );
  }

  bool hasParagraphBreakEdit(String blockId, String text) {
    final block = blockById(blockId);
    return block != null &&
        _shouldSplitNewlines(block.kind) &&
        _paragraphBreakEdit(
          _normalizeLineEndings(block.plainText),
          _normalizeLineEndings(text),
        ).breaks.isNotEmpty;
  }

  BusyWysiwygTextSplitResult? replaceBlockTextWithParagraphs(
    String blockId,
    String text,
    int cursorOffset, {
    bool preserveTextWhitespace = false,
    bool allowListExit = true,
    bool replaceWholeBlock = false,
  }) {
    final block = blockById(blockId);
    if (block == null ||
        !_canStructurallyEdit(blockId) ||
        !_shouldSplitNewlines(block.kind)) {
      return null;
    }
    final normalizedText = _normalizeLineEndings(text);
    final previousText = _normalizeLineEndings(block.plainText);
    final edit = _paragraphBreakEdit(previousText, normalizedText);
    final paragraphBreaks = edit.breaks;
    if (paragraphBreaks.isEmpty) {
      return null;
    }
    if (allowListExit &&
        _isListItemKind(block.kind) &&
        normalizedText.trim().isEmpty &&
        _canExitEmptyListItem(
          _blockWithEditedText(block, normalizedText.replaceAll('\n', '')),
        )) {
      if (_wouldDiscardNativeListOwner(blockId)) return null;
      _replaceBlockWithParagraph(blockId);
      return BusyWysiwygTextSplitResult(blockId: blockId, offset: 0);
    }
    final rawOffset = cursorOffset.clamp(0, text.length).toInt();
    final safeOffset = _normalizeLineEndings(
      text.substring(0, rawOffset),
    ).length;
    final focusIndex = paragraphBreaks
        .where((match) => match.start < safeOffset)
        .length
        .clamp(0, paragraphBreaks.length)
        .toInt();
    final focusStart = focusIndex == 0
        ? 0
        : paragraphBreaks[focusIndex - 1].end;
    final focusOffset = safeOffset - focusStart;
    // Rebuild once, including semantic objects, then partition the actual
    // inline tree. Text/style ranges alone cannot represent empty-alt images.
    final retainRight = _retainsOriginalAfterLeadingBreak(
      block,
      paragraphBreaks.first.start,
      normalizedText.substring(paragraphBreaks.first.end),
    );
    var remaining = _blockWithEditedText(
      block,
      normalizedText,
      leadingAnchorsAfterEdit: retainRight,
    ).inlines;
    final parts = <List<BusyInline>>[];
    var partStart = 0;
    for (final lineBreak in paragraphBreaks) {
      final length = lineBreak.start - partStart;
      final partition = _partitionInlinesForReplacement(
        remaining,
        length,
        length + 1,
      );
      parts.add(partition.before);
      remaining = partition.after;
      partStart = lineBreak.end;
    }
    parts.add(remaining);
    // A whole textual heading replaced by newlines is a replacement, not an
    // insertion before an untouched heading. Prefix replacements retain it.
    final replacedHeading =
        block.kind == BusyBlockKind.heading &&
        (replaceWholeBlock ||
            previousText.isNotEmpty && edit.prefix == 0 && edit.suffix == 0);
    final replacements = _blocksForSplit(
      replacedHeading
          ? block.copyWith(kind: BusyBlockKind.paragraph, attributes: const {})
          : block,
      parts,
      retainRight: retainRight && !replacedHeading,
      preserveTextWhitespace: preserveTextWhitespace,
    );
    _document = _document.copyWith(
      blocks: _replaceBlockWithMany(_document.blocks, blockId, replacements),
    );
    notifyListeners();
    return BusyWysiwygTextSplitResult(
      blockId: replacements[focusIndex].id,
      offset: focusOffset
          .clamp(0, replacements[focusIndex].plainText.length)
          .toInt(),
    );
  }

  void applyBlockCommand(String blockId, BusyWysiwygBlockCommand command) {
    final block = blockById(blockId);
    if (block == null || !canApplyBlockCommand(block, command)) {
      return;
    }
    if (_document.isXmlTopic) {
      _replaceBlock(blockId, (b) => _xmlBlockWithCommand(b, command));
      return;
    }
    if (command == BusyWysiwygBlockCommand.thematicBreak) {
      insertThematicBreakAfter(blockId);
      return;
    }
    final blocks = _replaceInBlocks(
      _document.blocks,
      blockId,
      (block) => _blockWithCommand(
        block,
        command,
        nextId: () => _nextGeneratedBlockId('paragraph'),
      ),
    );
    _document = _document.copyWith(
      blocks: command == BusyWysiwygBlockCommand.orderedList
          ? _normalizeOrderedListMarkers(blocks)
          : blocks,
    );
    notifyListeners();
  }

  void applyBlockCommandToBlocks(
    Iterable<String> blockIds,
    BusyWysiwygBlockCommand command,
  ) {
    final ids = blockIds.toList();
    if (ids.isEmpty) {
      return;
    }
    final eligibleIds = ids.where((id) {
      final block = blockById(id);
      return block != null && canApplyBlockCommand(block, command);
    }).toList();
    if (eligibleIds.isEmpty) {
      return;
    }
    if (command == BusyWysiwygBlockCommand.thematicBreak) {
      insertThematicBreakAfter(eligibleIds.last);
      return;
    }
    final idSet = eligibleIds.toSet();
    if (!_isListItemKind(blockKindForCommand(command)) &&
        _flattenBlocks(_document.blocks).any(
          (b) =>
              b.attributes['busymark-list-form'] == 'markdown' &&
              WritersideEditingAdapter.sourceAttributes(b).isNotEmpty &&
              b.children.every((child) => idSet.contains(child.id)),
        )) {
      return;
    }
    final replaced = _replaceBlocksByIds(_document.blocks, idSet, (block) {
      if (_document.isXmlTopic) return _xmlBlockWithCommand(block, command);
      return _blockWithCommand(
        block,
        command,
        nextId: () => _nextGeneratedBlockId('paragraph'),
      );
    });
    _document = _document.copyWith(
      blocks: command == BusyWysiwygBlockCommand.orderedList
          ? _normalizeOrderedListMarkers(replaced)
          : replaced,
    );
    notifyListeners();
  }

  bool canApplyBlockCommand(BusyBlock block, BusyWysiwygBlockCommand command) {
    if (!busyMarkWysiwygCanApplyBlockCommand(block, command)) return false;
    if (!_isListItemKind(blockKindForCommand(command)) &&
        _wouldDiscardNativeListOwner(block.id)) {
      return false;
    }
    if (!_document.isXmlTopic) return true;
    final tag = switch (blockKindForCommand(command)) {
      BusyBlockKind.heading => 'chapter',
      BusyBlockKind.codeBlock => 'code-block',
      BusyBlockKind.unorderedListItem ||
      BusyBlockKind.orderedListItem ||
      BusyBlockKind.taskListItem => 'list',
      BusyBlockKind.blockquote => 'quote',
      BusyBlockKind.paragraph => 'p',
      BusyBlockKind.image => 'img',
      _ => '',
    };
    final parent = elementPath(block.id).reversed.skip(1).firstOrNull;
    if (parent == null ||
        !WritersideSchema.childElementNames(
          parent.attributes['element'] ?? '',
        ).contains(tag)) {
      return false;
    }
    if (tag == 'chapter' &&
        block.inlines.any(
          (i) =>
              i.kind != BusyInlineKind.text &&
              i.kind != BusyInlineKind.softBreak,
        )) {
      return false;
    }
    return true;
  }

  BusyBlock _xmlBlockWithCommand(
    BusyBlock block,
    BusyWysiwygBlockCommand command,
  ) {
    final kind = blockKindForCommand(command);
    if (_isListItemKind(kind)) {
      return _newWritersideElement(
        'list',
        attributes: {
          'type': kind == BusyBlockKind.orderedListItem
              ? 'decimal'
              : kind == BusyBlockKind.taskListItem
              ? 'checkbox'
              : 'bullet',
        },
        children: [
          _newWritersideElement('li', children: [block]).copyWith(
            kind: kind,
            attributes: {
              'element': 'li',
              busyMarkWritersideContainerAttribute: 'true',
              'marker': kind == BusyBlockKind.orderedListItem ? '1.' : '-',
            },
          ),
        ],
      );
    }
    if (kind == BusyBlockKind.blockquote) {
      return _xmlAdmonitionStyle(block, BusyAdmonitionStyle.quote);
    }
    final attrs = {
      ...block.attributes,
      'element': kind == BusyBlockKind.heading
          ? 'chapter'
          : kind == BusyBlockKind.codeBlock
          ? 'code-block'
          : 'p',
    }..remove(busyMarkWritersideContainerAttribute);
    if (kind == BusyBlockKind.heading) {
      attrs.addAll({
        busyMarkWritersideContainerAttribute: 'true',
        'title': block.plainText,
        'level': '2',
      });
    }
    return block.copyWith(kind: kind, attributes: attrs, dirty: true);
  }

  void applyAdmonitionStyle(String blockId, BusyAdmonitionStyle style) {
    final block = blockById(blockId);
    if (block == null || !busyMarkWysiwygCanApplyAdmonitionStyle(block)) {
      return;
    }
    _document = _document.copyWith(
      blocks: _replaceInBlocks(
        _document.blocks,
        blockId,
        (block) => _document.isXmlTopic
            ? _xmlAdmonitionStyle(block, style)
            : _blockWithAdmonitionStyle(
                block,
                style,
                nextId: () => _nextGeneratedBlockId('paragraph'),
              ),
      ),
    );
    notifyListeners();
  }

  BusyBlock _xmlAdmonitionStyle(BusyBlock block, BusyAdmonitionStyle style) =>
      block.copyWith(
        kind: BusyBlockKind.writersideAdmonition,
        attributes: {
          ...block.attributes,
          'element': style.name,
          'style': style.name,
          busyMarkWritersideContainerAttribute: 'true',
          busyMarkWritersideAdmonitionAttribute: 'true',
          busyMarkWritersideAdmonitionSourceFormAttribute: 'element',
        },
        inlines: const [],
        children: busyMarkIsWritersideContainer(block)
            ? block.children
            : [
                if (block.inlines.isNotEmpty)
                  BusyBlock(
                    id: _nextGeneratedBlockId('p'),
                    kind: BusyBlockKind.paragraph,
                    inlines: block.inlines,
                    dirty: true,
                  ),
                ...block.children,
              ],
        dirty: true,
        preserveRaw: false,
      );

  void applyAdmonitionStyleToBlocks(
    Iterable<String> blockIds,
    BusyAdmonitionStyle style,
  ) {
    final ids = {
      for (final id in blockIds)
        if (blockById(id) case final block?
            when busyMarkWysiwygCanApplyAdmonitionStyle(block))
          id,
    };
    if (ids.isEmpty) {
      return;
    }
    _document = _document.copyWith(
      blocks: _replaceBlocksByIds(
        _document.blocks,
        ids,
        (block) => _document.isXmlTopic
            ? _xmlAdmonitionStyle(block, style)
            : _blockWithAdmonitionStyle(
                block,
                style,
                nextId: () => _nextGeneratedBlockId('paragraph'),
              ),
      ),
    );
    notifyListeners();
  }

  void applyImageBlock(
    String blockId, {
    required String source,
    required String alt,
  }) {
    final block = blockById(blockId);
    if (block == null ||
        !busyMarkWysiwygCanApplyBlockCommand(
          block,
          BusyWysiwygBlockCommand.image,
        )) {
      return;
    }
    final trimmedSource = source.trim();
    final trimmedAlt = alt.trim();
    if (trimmedSource.isEmpty) {
      return;
    }
    _replaceBlock(
      blockId,
      (block) => block.copyWith(
        kind: BusyBlockKind.image,
        inlines: [
          BusyInline(
            kind: BusyInlineKind.image,
            text: trimmedAlt,
            destination: trimmedSource,
            attributes: {'src': trimmedSource, 'alt': trimmedAlt},
          ),
        ],
        attributes: {
          ...block.attributes,
          'src': trimmedSource,
          if (_document.isXmlTopic) ...{'element': 'img', 'alt': trimmedAlt},
        },
        dirty: true,
      ),
    );
  }

  void insertInlineImage(
    String blockId, {
    required int selectionStart,
    required int selectionEnd,
    required String source,
    required String alt,
    required String fallbackAltText,
  }) {
    if (_document.isXmlTopic &&
        blockById(blockId)?.kind != BusyBlockKind.paragraph) {
      return;
    }
    final trimmedSource = source.trim();
    if (trimmedSource.isEmpty) {
      return;
    }
    _replaceBlock(blockId, (block) {
      final text = block.plainText;
      final start = selectionStart
          .clamp(0, text.length)
          .toInt()
          .clamp(0, text.length);
      final end = selectionEnd
          .clamp(start, text.length)
          .toInt()
          .clamp(start, text.length);
      final selectedText = text.substring(start, end).trim();
      final altText = alt.trim().isNotEmpty
          ? alt.trim()
          : selectedText.isNotEmpty
          ? selectedText
          : fallbackAltText;
      final nextText = text.replaceRange(start, end, altText);
      final ranges =
          _styleRangesForReplacement(
            ranges: busyInlineStyleRanges(block.inlines),
            selectionStart: start,
            selectionEnd: end,
            replacementLength: altText.length,
          )..add(
            BusyInlineStyleRange(
              start: start,
              end: start + altText.length,
              kind: BusyInlineKind.image,
              destination: trimmedSource,
            ),
          );
      return block.copyWith(
        inlines: _inlinesFromStyleRangesWithHardBreaks(nextText, ranges),
        preserveRaw: false,
        dirty: true,
      );
    });
  }

  void insertHardBreak(String blockId, int offset) {
    _insertHardBreaks(blockId, offset, count: 1);
  }

  void insertBlankLine(String blockId, int offset) {
    _insertHardBreaks(blockId, offset, count: 2);
  }

  void _insertHardBreaks(String blockId, int offset, {required int count}) {
    if (!_canStructurallyEdit(blockId)) return;
    _replaceBlock(blockId, (block) {
      final text = block.plainText;
      final safeOffset = offset.clamp(0, text.length).toInt();
      final nextText = text.replaceRange(safeOffset, safeOffset, '\n' * count);
      final ranges = _styleRangesForReplacement(
        ranges: busyInlineStyleRanges(block.inlines),
        selectionStart: safeOffset,
        selectionEnd: safeOffset,
        replacementLength: count,
      );
      return block.copyWith(
        inlines: _restoreSemanticInlineAnchors(
          originalInlines: block.inlines,
          oldText: text,
          newText: nextText,
          insertion: (offset: safeOffset, length: count),
          rebuiltInlines: _inlinesFromStyleRangesWithHardBreaks(
            nextText,
            ranges,
          ),
        ),
        preserveRaw: false,
        dirty: true,
      );
    });
  }

  String? insertTableAfter(
    String blockId, {
    required int columns,
    required int rows,
    required String Function(int columnNumber) headerTextForColumn,
    required String cellText,
  }) {
    if (_document.isXmlTopic) return null;
    if (blockById(blockId) == null) {
      return null;
    }
    final paragraphId = _nextGeneratedBlockId('paragraph');
    final tableBlock = _generatedTableBlock(
      id: _nextGeneratedBlockId('table'),
      columns: columns,
      rows: rows,
      headerTextForColumn: headerTextForColumn,
      cellText: cellText,
    );
    _document = _document.copyWith(
      blocks: _insertBlocksAfter(_document.blocks, blockId, [
        tableBlock,
        BusyBlock(
          id: paragraphId,
          kind: BusyBlockKind.paragraph,
          inlines: _textInlines(''),
          dirty: true,
        ),
      ]),
    );
    notifyListeners();
    return paragraphId;
  }

  String? insertRawHtmlBlockAfter(String blockId, String rawSource) {
    if (_document.isXmlTopic) return null;
    if (blockById(blockId) == null) {
      return null;
    }
    final paragraphId = _nextGeneratedBlockId('paragraph');
    _document = _document.copyWith(
      blocks: _insertBlocksAfter(_document.blocks, blockId, [
        _rawHtmlBlock(
          id: _nextGeneratedBlockId('html'),
          rawSource: rawSource,
          dirty: true,
        ),
        BusyBlock(
          id: paragraphId,
          kind: BusyBlockKind.paragraph,
          inlines: _textInlines(''),
          dirty: true,
        ),
      ]),
    );
    notifyListeners();
    return paragraphId;
  }

  void updateRawHtmlBlock(String blockId, String rawSource) {
    _replaceBlock(blockId, (block) {
      if (block.kind != BusyBlockKind.htmlBlock) {
        return block;
      }
      return _rawHtmlBlock(
        id: block.id,
        rawSource: rawSource,
        dirty: true,
      ).copyWith(sourceSpan: block.sourceSpan);
    });
  }

  void replaceTable(
    String blockId, {
    required int columns,
    required int rows,
    required String Function(int columnNumber) headerTextForColumn,
    required String cellText,
  }) {
    _replaceBlock(blockId, (block) {
      if (block.kind != BusyBlockKind.table) {
        return block;
      }
      return _generatedTableBlock(
        id: block.id,
        columns: columns,
        rows: rows,
        headerTextForColumn: headerTextForColumn,
        cellText: cellText,
        template: block,
      );
    });
  }

  void insertTableRow(
    String tableBlockId,
    int rowIndex, {
    required bool after,
  }) {
    _replaceBlock(tableBlockId, (block) {
      if (block.kind != BusyBlockKind.table) {
        return block;
      }
      final rows = block.children;
      final columnCount = _tableColumnCount(block);
      final safeRow = rows.isEmpty
          ? 0
          : rowIndex.clamp(0, rows.length - 1).toInt();
      final insertIndex = rows.isEmpty ? 0 : safeRow + (after ? 1 : 0);
      final alignments = [
        for (var column = 0; column < columnCount; column++)
          _tableColumnAlignment(block, column),
      ];
      final nextRows = [...rows]
        ..insert(
          insertIndex.clamp(0, rows.length).toInt(),
          _newTableRow(columnCount, alignments: alignments),
        );
      return block.copyWith(
        children: _normalizedTableRows(nextRows),
        preserveRaw: false,
        dirty: true,
      );
    });
  }

  void deleteTableRow(String tableBlockId, int rowIndex) {
    final table = blockById(tableBlockId);
    if (table == null || table.kind != BusyBlockKind.table) {
      return;
    }
    final rows = table.children;
    if (rows.length <= 1) {
      deleteTable(tableBlockId);
      return;
    }
    _replaceBlock(tableBlockId, (block) {
      if (block.kind != BusyBlockKind.table) {
        return block;
      }
      final safeRow = rowIndex.clamp(0, block.children.length - 1).toInt();
      final nextRows = [
        for (final (index, row) in block.children.indexed)
          if (index != safeRow) row,
      ];
      return block.copyWith(
        children: _normalizedTableRows(nextRows),
        preserveRaw: false,
        dirty: true,
      );
    });
  }

  void insertTableColumn(
    String tableBlockId,
    int columnIndex, {
    required bool after,
  }) {
    _replaceBlock(tableBlockId, (block) {
      if (block.kind != BusyBlockKind.table) {
        return block;
      }
      final columnCount = _tableColumnCount(block);
      final safeColumn = columnIndex.clamp(0, columnCount - 1).toInt();
      final insertIndex = safeColumn + (after ? 1 : 0);
      final rows = [
        for (final row in block.children)
          row.copyWith(
            children: _cellsPaddedTo(row, columnCount)
              ..insert(
                insertIndex.clamp(0, columnCount).toInt(),
                _newTableCell(),
              ),
            dirty: true,
          ),
      ];
      return block.copyWith(
        children: _normalizedTableRows(rows),
        preserveRaw: false,
        dirty: true,
      );
    });
  }

  void deleteTableColumn(String tableBlockId, int columnIndex) {
    final table = blockById(tableBlockId);
    if (table == null || table.kind != BusyBlockKind.table) {
      return;
    }
    final columnCount = _tableColumnCount(table);
    if (columnCount <= 1) {
      deleteTable(tableBlockId);
      return;
    }
    _replaceBlock(tableBlockId, (block) {
      if (block.kind != BusyBlockKind.table) {
        return block;
      }
      final safeColumn = columnIndex.clamp(0, columnCount - 1).toInt();
      final rows = [
        for (final row in block.children)
          row.copyWith(
            children: [
              for (final (index, cell) in _cellsPaddedTo(
                row,
                columnCount,
              ).indexed)
                if (index != safeColumn) cell,
            ],
            dirty: true,
          ),
      ];
      return block.copyWith(
        children: _normalizedTableRows(rows),
        preserveRaw: false,
        dirty: true,
      );
    });
  }

  BusyTableAlignment tableColumnAlignment(
    String tableBlockId,
    int columnIndex,
  ) {
    final table = blockById(tableBlockId);
    if (table == null || table.kind != BusyBlockKind.table) {
      return BusyTableAlignment.unspecified;
    }
    return _tableColumnAlignment(table, columnIndex);
  }

  void setTableColumnAlignment(
    String tableBlockId,
    int columnIndex,
    BusyTableAlignment alignment,
  ) {
    _replaceBlock(tableBlockId, (block) {
      if (block.kind != BusyBlockKind.table) {
        return block;
      }
      final columnCount = _tableColumnCount(block);
      final safeColumn = columnIndex.clamp(0, columnCount - 1).toInt();
      final attribute = busyTableAlignmentAttribute(alignment);
      return block.copyWith(
        children: [
          for (final row in block.children)
            row.copyWith(
              children: [
                for (final (index, cell) in _cellsPaddedTo(
                  row,
                  columnCount,
                ).indexed)
                  if (index == safeColumn)
                    cell.copyWith(
                      attributes: {
                        for (final entry in cell.attributes.entries)
                          if (entry.key != 'align') entry.key: entry.value,
                        if (attribute != null) 'align': attribute,
                      },
                      dirty: true,
                    )
                  else
                    cell,
              ],
              dirty: true,
            ),
        ],
        preserveRaw: false,
        dirty: true,
      );
    });
  }

  void deleteTable(String tableBlockId) {
    final nextDocument = BusyDocument(
      filePath: _document.filePath,
      mode: _document.mode,
      title: _document.title,
      blocks: _removeBlockById(_document.blocks, tableBlockId),
      diagnostics: _document.diagnostics,
      frontMatter: _document.frontMatter,
      rawFrontMatter: _document.rawFrontMatter,
    );
    _document = nextDocument.copyWith(
      source: _serializer.serialize(nextDocument),
    );
    notifyListeners();
  }

  BusyBlock _rawHtmlBlock({
    required String id,
    required String rawSource,
    required bool dirty,
  }) {
    final result = const RawHtmlAdapter().parseRawHtmlBlock(
      rawSource,
      () => _nextGeneratedBlockId('html'),
    );
    return BusyBlock(
      id: id,
      kind: BusyBlockKind.htmlBlock,
      children: result?.safe == true ? result!.blocks : const [],
      attributes: const {'sourceFormat': 'html'},
      rawSource: rawSource,
      preserveRaw: true,
      dirty: dirty,
    );
  }

  BusyBlock _generatedTableBlock({
    required String id,
    required int columns,
    required int rows,
    required String Function(int columnNumber) headerTextForColumn,
    required String cellText,
    BusyBlock? template,
  }) {
    final safeColumns = columns.clamp(1, 12).toInt();
    final safeRows = rows.clamp(1, 50).toInt();
    BusyBlock tableRow(int rowIndex) {
      final header = rowIndex == 0;
      return BusyBlock(
        id: _nextGeneratedBlockId('table-row'),
        kind: BusyBlockKind.table,
        attributes: {'header': '$header'},
        children: [
          for (var column = 0; column < safeColumns; column++)
            BusyBlock(
              id: _nextGeneratedBlockId('table-cell'),
              kind: BusyBlockKind.paragraph,
              inlines: _textInlines(
                _tableCellText(template, rowIndex, column) ??
                    (header ? headerTextForColumn(column + 1) : cellText),
              ),
              attributes: {
                'cell': header ? 'th' : 'td',
                if (template != null)
                  if (busyTableAlignmentAttribute(
                        _tableColumnAlignment(template, column),
                      )
                      case final alignment?)
                    'align': alignment,
              },
              dirty: true,
            ),
        ],
        dirty: true,
      );
    }

    final tableBlock = BusyBlock(
      id: id,
      kind: BusyBlockKind.table,
      children: [
        tableRow(0),
        for (var row = 0; row < safeRows; row++) tableRow(row + 1),
      ],
      dirty: true,
    );
    return tableBlock.copyWith(
      rawSource: _serializer.serializeBlock(tableBlock),
    );
  }

  BusyBlock _newTableRow(
    int columns, {
    List<BusyTableAlignment> alignments = const [],
  }) {
    return BusyBlock(
      id: _nextGeneratedBlockId('table-row'),
      kind: BusyBlockKind.table,
      children: [
        for (var column = 0; column < columns; column++)
          _newTableCell(
            alignment: column < alignments.length
                ? alignments[column]
                : BusyTableAlignment.unspecified,
          ),
      ],
      dirty: true,
    );
  }

  BusyBlock _newTableCell({
    BusyTableAlignment alignment = BusyTableAlignment.unspecified,
  }) {
    return BusyBlock(
      id: _nextGeneratedBlockId('table-cell'),
      kind: BusyBlockKind.paragraph,
      inlines: _textInlines(''),
      attributes: {
        if (busyTableAlignmentAttribute(alignment) case final value?)
          'align': value,
      },
      dirty: true,
    );
  }

  BusyTableAlignment _tableColumnAlignment(BusyBlock table, int column) {
    for (final row in table.children) {
      if (column >= row.children.length) {
        continue;
      }
      final alignment = busyTableAlignmentFromAttribute(
        row.children[column].attributes['align'],
      );
      if (alignment != BusyTableAlignment.unspecified) {
        return alignment;
      }
    }
    return BusyTableAlignment.unspecified;
  }

  int _tableColumnCount(BusyBlock table) {
    var count = 1;
    for (final row in table.children) {
      if (row.children.length > count) {
        count = row.children.length;
      }
    }
    return count;
  }

  List<BusyBlock> _cellsPaddedTo(BusyBlock row, int columnCount) {
    return [
      ...row.children,
      for (var index = row.children.length; index < columnCount; index++)
        _newTableCell(),
    ];
  }

  List<BusyBlock> _normalizedTableRows(List<BusyBlock> rows) {
    return [
      for (final (rowIndex, row) in rows.indexed)
        row.copyWith(
          attributes: {...row.attributes, 'header': '${rowIndex == 0}'},
          children: [
            for (final cell in row.children)
              cell.copyWith(
                attributes: {
                  ...cell.attributes,
                  'cell': rowIndex == 0 ? 'th' : 'td',
                },
                dirty: true,
              ),
          ],
          dirty: true,
        ),
    ];
  }

  void applyCodeBlockLanguage(String blockId, String language) {
    final trimmedLanguage = language.trim();
    if (_document.isWriterside &&
        blockById(blockId)?.kind == BusyBlockKind.codeBlock) {
      updateWritersideProperty(blockId, 'language', trimmedLanguage);
      return;
    }
    _replaceBlock(blockId, (block) {
      final attributes = {...block.attributes}
        ..remove('level')
        ..remove('id')
        ..remove('generatedId');
      if (trimmedLanguage.isEmpty) {
        attributes.remove('language');
      } else {
        attributes['language'] = trimmedLanguage;
      }
      return block.copyWith(
        kind: BusyBlockKind.codeBlock,
        attributes: attributes,
        preserveRaw: false,
        dirty: true,
      );
    });
  }

  void toggleTaskChecked(Iterable<String> blockIds) {
    final ids = blockIds.toSet();
    if (ids.isEmpty) {
      return;
    }
    _document = _document.copyWith(
      blocks: _replaceBlocksByIds(_document.blocks, ids, (block) {
        if (block.kind != BusyBlockKind.taskListItem) {
          return block;
        }
        final checked = block.attributes['task'] == 'true';
        return block.copyWith(
          attributes: {
            ...block.attributes,
            'task': '${!checked}',
            if (block.attributes['element'] == 'li') 'checked': '${!checked}',
            if (block.attributes['element'] == 'li' &&
                block.attributes['busymark-property-edits'] != null)
              'busymark-property-edits': jsonEncode({
                ...(jsonDecode(block.attributes['busymark-property-edits']!)
                    as Map<String, dynamic>),
                'checked': '${!checked}',
              }),
          },
          dirty: true,
        );
      }),
    );
    notifyListeners();
  }

  bool indentListItems(Iterable<String> blockIds) {
    final ids = blockIds.toSet();
    if (ids.any(
      (id) => elementPath(
        id,
      ).any((b) => b.attributes['busymark-list-form'] == 'markdown'),
    )) {
      return _indentNativeListItems(ids);
    }
    if (ids.isEmpty) {
      return false;
    }
    var changed = false;
    List<BusyBlock> visit(List<BusyBlock> blocks) {
      final result = <BusyBlock>[];
      for (final block in blocks) {
        if (block.isSourceProtected) {
          result.add(block);
          continue;
        }
        final updated = block.copyWith(children: visit(block.children));
        if (ids.contains(updated.id) &&
            _isListItemKind(updated.kind) &&
            result.isNotEmpty &&
            _isListItemKind(result.last.kind) &&
            !result.last.isSourceProtected) {
          final parent = result.removeLast();
          final indented = _numberIndentedListItem(
            _moveOrderedListItem(
              updated.copyWith(dirty: true),
              parent.children.lastOrNull,
            ),
            parent.children,
          );
          result.add(
            parent.copyWith(
              children: [...parent.children, indented],
              dirty: true,
            ),
          );
          changed = true;
        } else {
          result.add(updated);
        }
      }
      return result;
    }

    final blocks = visit(_document.blocks);
    if (!changed) {
      return false;
    }
    _document = _document.copyWith(
      blocks: _normalizeOrderedListMarkers(blocks),
    );
    notifyListeners();
    return true;
  }

  bool outdentListItems(Iterable<String> blockIds) {
    final ids = blockIds.toSet();
    if (ids.any(
      (id) => elementPath(
        id,
      ).any((b) => b.attributes['busymark-list-form'] == 'markdown'),
    )) {
      return _outdentNativeListItems(ids);
    }
    if (ids.isEmpty) {
      return false;
    }
    var changed = false;

    _OutdentResult visitChildren(List<BusyBlock> blocks) {
      final kept = <BusyBlock>[];
      final outdented = <BusyBlock>[];
      for (final block in blocks) {
        if (block.isSourceProtected) {
          kept.add(block);
          continue;
        }
        final childResult = visitChildren(block.children);
        final updated = block.copyWith(children: childResult.kept);
        if (ids.contains(updated.id) && _isListItemKind(updated.kind)) {
          outdented.add(updated.copyWith(dirty: true));
          outdented.addAll(childResult.outdented);
          changed = true;
        } else {
          kept.add(updated);
          kept.addAll(
            childResult.outdented.map(
              (item) => _moveOrderedListItem(item, updated),
            ),
          );
        }
      }
      return _OutdentResult(kept: kept, outdented: outdented);
    }

    final result = <BusyBlock>[];
    for (final block in _document.blocks) {
      if (block.isSourceProtected) {
        result.add(block);
        continue;
      }
      final childResult = visitChildren(block.children);
      result.add(
        block.copyWith(
          children: childResult.kept,
          dirty: childResult.outdented.isEmpty ? block.dirty : true,
        ),
      );
      result.addAll(
        childResult.outdented.map((item) => _moveOrderedListItem(item, block)),
      );
    }
    if (!changed) {
      return false;
    }
    _document = _document.copyWith(
      blocks: _normalizeOrderedListMarkers(result),
    );
    notifyListeners();
    return true;
  }

  bool _indentNativeListItems(Set<String> ids) {
    var changed = false;
    List<BusyBlock> visit(List<BusyBlock> blocks) => [
      for (final block in blocks)
        (() {
          if (block.isSourceProtected) return block;
          var children = visit(block.children);
          if (block.attributes['busymark-list-form'] == 'markdown') {
            final members = <BusyBlock>[];
            for (final item in children) {
              if (!ids.contains(item.id) ||
                  item.isSourceProtected ||
                  members.isEmpty ||
                  !_isListItemKind(item.kind) ||
                  members.last.isSourceProtected) {
                members.add(item);
                continue;
              }
              final parent = members.removeLast();
              final last = parent.children.lastOrNull;
              final sameList =
                  last?.attributes['busymark-list-form'] == 'markdown' &&
                  last!.children.firstOrNull?.attributes['ordered'] ==
                      item.attributes['ordered'];
              if (sameList && last.isSourceProtected) {
                members.addAll([parent, item]);
                continue;
              }
              final nestedMembers = sameList ? last.children : <BusyBlock>[];
              final nested = _numberIndentedListItem(
                item.copyWith(dirty: true),
                nestedMembers,
              );
              final owner = sameList
                  ? last.copyWith(
                      children: [...nestedMembers, nested],
                      dirty: true,
                    )
                  : BusyBlock(
                      id: _nextGeneratedBlockId('list-indent'),
                      kind: BusyBlockKind.writersideRawXml,
                      children: [nested],
                      attributes: {
                        'element': 'list',
                        busyMarkWritersideContainerAttribute: 'true',
                        'busymark-list-form': 'markdown',
                        'busymark-native-list-type':
                            item.attributes['ordered'] == 'true'
                            ? 'decimal'
                            : 'bullet',
                        'busymark-native-list-start': '1',
                      },
                      dirty: true,
                    );
              members.add(
                parent.copyWith(
                  children: [
                    ...parent.children.take(
                      parent.children.length - (sameList ? 1 : 0),
                    ),
                    owner,
                  ],
                  dirty: true,
                ),
              );
              changed = true;
            }
            children = members;
          }
          return listEquals(children, block.children)
              ? block
              : block.copyWith(children: children, dirty: true);
        })(),
    ];
    final blocks = visit(_document.blocks);
    if (!changed) return false;
    _document = _document.copyWith(
      blocks: _normalizeOrderedListMarkers(blocks),
    );
    notifyListeners();
    return true;
  }

  bool _outdentNativeListItems(Set<String> ids) {
    // Work on a staged tree so any protected owner rejects the entire action.
    var blocks = _document.blocks;
    var changed = false;
    final selected = _flattenBlocks(
      blocks,
    ).where((b) => ids.contains(b.id)).toList();
    for (final id in selected.reversed.map((b) => b.id)) {
      final path = _actualElementPath(blocks, id);
      if (path.length < 4) continue;
      final owner = path[path.length - 2];
      final parent = path[path.length - 3];
      final outer = path[path.length - 4];
      if (owner.attributes['busymark-list-form'] != 'markdown' ||
          !_isListItemKind(parent.kind) ||
          outer.attributes['busymark-list-form'] != 'markdown') {
        continue;
      }
      if (path.any((b) => b.isSourceProtected)) return false;
      final kept = owner.children.where((b) => b.id != id).toList();
      // An empty owner cannot retain authored list properties in native source.
      if (kept.isEmpty &&
          WritersideEditingAdapter.sourceAttributes(owner).isNotEmpty) {
        return false;
      }
      final item = path.last.copyWith(dirty: true);
      final updatedParent = parent.copyWith(
        children: [
          for (final child in parent.children)
            if (child.id != owner.id)
              child
            else if (kept.isNotEmpty)
              owner.copyWith(children: kept, dirty: true),
        ],
        dirty: true,
      );
      blocks = _replaceInBlocks(
        blocks,
        outer.id,
        (b) => b.copyWith(
          children: [
            for (final child in b.children)
              if (child.id != parent.id) child else ...[updatedParent, item],
          ],
          dirty: true,
        ),
      );
      changed = true;
    }
    if (!changed) return false;
    _document = _document.copyWith(
      blocks: _normalizeOrderedListMarkers(blocks),
    );
    notifyListeners();
    return true;
  }

  List<BusyBlock> _actualElementPath(List<BusyBlock> blocks, String id) {
    for (final b in blocks) {
      if (b.id == id) return [b];
      final path = _actualElementPath(b.children, id);
      if (path.isNotEmpty) return [b, ...path];
    }
    return [];
  }

  String? splitBlockAt(String blockId, int offset) =>
      _splitBlockAt(blockId, offset);

  String? _splitBlockAt(
    String blockId,
    int offset, {
    bool recognizeUrls = false,
  }) {
    final block = blockById(blockId);
    if (block == null || !_canStructurallyEdit(blockId)) {
      return null;
    }
    final text = block.plainText;
    final safeOffset = offset.clamp(0, text.length).toInt();
    final rightText = text.substring(safeOffset);
    final inlinePartition = _partitionInlinesForReplacement(
      block.inlines,
      safeOffset,
      safeOffset,
    );
    final retainRight = _retainsOriginalAfterLeadingBreak(
      block,
      safeOffset,
      rightText,
    );
    final before = retainRight ? _textInlines('') : inlinePartition.before;
    final replacements = _blocksForSplit(block, [
      recognizeUrls && _supportsBareUrlRecognition(block)
          ? _recognizeBareUrls(before, mode: _document.mode)
          : before,
      retainRight ? block.inlines : inlinePartition.after,
    ], retainRight: retainRight);
    _document = _document.copyWith(
      blocks: _replaceBlockWithMany(_document.blocks, blockId, replacements),
    );
    notifyListeners();
    return replacements.last.id;
  }

  /// The retained fragment owns the original editing identity, authored
  /// attributes and subtree. A leading split inserts a sibling *before* an
  /// existing heading/list parent; other splits retain the original on the left.
  List<BusyBlock> _blocksForSplit(
    BusyBlock block,
    List<List<BusyInline>> parts, {
    required bool retainRight,
    bool preserveTextWhitespace = false,
  }) {
    var retained = 0;
    if (retainRight) {
      retained = 1;
      while (retained < parts.length - 1 &&
          parts[retained].every(_isEmptyTextInline)) {
        retained++;
      }
    }
    return [
      for (var index = 0; index < parts.length; index++)
        BusyBlock(
          id: index == retained
              ? block.id
              : _nextGeneratedBlockId(_newBlockPrefixFor(block.kind)),
          kind: index == retained ? block.kind : _splitKindFor(block.kind),
          inlines: parts[index].isEmpty ? _textInlines('') : parts[index],
          children: index == retained ? block.children : const [],
          attributes: _attributesForText(
            _sourceBackedSplitAttributes(
              index == retained
                  ? block.kind == BusyBlockKind.orderedListItem
                        ? {
                            ...block.attributes,
                            'marker': _incrementOrderedMarker(
                              block.attributes['marker'],
                              index,
                            ),
                          }
                        : block.attributes
                  : _splitAttributesFor(
                      block,
                      _splitKindFor(block.kind),
                      orderedOffset: index,
                    ),
            ),
            index == retained ? block.kind : _splitKindFor(block.kind),
            parts[index].map((inline) => inline.plainText).join(),
            preserveTextWhitespace: preserveTextWhitespace,
          ),
          dirty: true,
        ),
    ];
  }

  bool _canStructurallyEdit(String blockId) {
    final path = _actualElementPath(_document.blocks, blockId);
    return path.isNotEmpty &&
        !path.any(
          (b) =>
              b.isSourceProtected ||
              b.isSourceOnly ||
              b.isGenerated ||
              b.preserveRaw ||
              b.kind == BusyBlockKind.table,
        ) &&
        !_isReadOnlySelectionEndpoint(path.last);
  }

  BusyWysiwygTextSplitResult? applyEnterAt(
    String blockId,
    int offset, {
    int? selectionEnd,
  }) {
    final block = blockById(blockId);
    if (block == null || !_canStructurallyEdit(blockId)) {
      return null;
    }
    final start = offset.clamp(0, block.plainText.length).toInt();
    final end = (selectionEnd ?? start)
        .clamp(start, block.plainText.length)
        .toInt();
    if (end > start) {
      // Stage both operations: rejection of list exit must not publish the
      // selection deletion, change the field, or create an undo entry.
      final staged = BusyMarkWysiwygDocumentController(document: _document);
      try {
        staged.updateBlockText(
          blockId,
          block.plainText.replaceRange(start, end, ''),
        );
        if (block.kind == BusyBlockKind.heading &&
            start == 0 &&
            end == block.plainText.length) {
          staged._replaceBlock(
            blockId,
            (b) =>
                b.copyWith(kind: BusyBlockKind.paragraph, attributes: const {}),
          );
        }
        final result = staged.applyEnterAt(blockId, start);
        if (result != null) {
          _document = staged.document;
          notifyListeners();
        }
        return result;
      } finally {
        staged.dispose();
      }
    }
    if (_document.isXmlTopic &&
        busyMarkIsWritersideContainer(block) &&
        WritersideEditingAdapter.titleElements.contains(
          block.attributes['element'],
        )) {
      final paragraph = _newWritersideElement('p');
      _replaceBlock(
        blockId,
        (b) => b.copyWith(children: [...b.children, paragraph], dirty: true),
      );
      return BusyWysiwygTextSplitResult(blockId: paragraph.id, offset: 0);
    }
    if (block.kind == BusyBlockKind.codeBlock) {
      final text = block.plainText;
      final safeOffset = offset.clamp(0, text.length).toInt();
      if (safeOffset == text.length && text.endsWith('\n\n')) {
        final updated = _blockWithEditedText(
          block,
          text.substring(0, text.length - 2),
        );
        final paragraphId = _exitCodeBlockAfter(block, replacement: updated);
        return BusyWysiwygTextSplitResult(blockId: paragraphId, offset: 0);
      }
      final updated = _blockWithEditedText(
        block,
        text.replaceRange(safeOffset, safeOffset, '\n'),
      );
      _document = _document.copyWith(
        blocks: _replaceInBlocks(_document.blocks, blockId, (_) => updated),
      );
      notifyListeners();
      return BusyWysiwygTextSplitResult(
        blockId: blockId,
        offset: safeOffset + 1,
      );
    }
    if (_isListItemKind(block.kind) && _canExitEmptyListItem(block)) {
      if (_wouldDiscardNativeListOwner(blockId)) return null;
      _replaceBlockWithParagraph(blockId);
      return BusyWysiwygTextSplitResult(blockId: blockId, offset: 0);
    }
    final nextBlockId = _splitBlockAt(blockId, offset, recognizeUrls: true);
    if (nextBlockId == null) {
      return null;
    }
    return BusyWysiwygTextSplitResult(blockId: nextBlockId, offset: 0);
  }

  /// Creates a normal caret target after a code block without changing the
  /// serialized Markdown until the user types into it.
  String? exitCodeBlock(String blockId) {
    final block = blockById(blockId);
    if (block == null || block.kind != BusyBlockKind.codeBlock) {
      return null;
    }
    return _exitCodeBlockAfter(block);
  }

  String _exitCodeBlockAfter(BusyBlock block, {BusyBlock? replacement}) {
    final following = _followingSibling(_document.blocks, block.id);
    if (following != null &&
        following.kind == BusyBlockKind.paragraph &&
        following.plainText.isEmpty) {
      if (replacement != null) {
        _document = _document.copyWith(
          blocks: _replaceInBlocks(
            _document.blocks,
            block.id,
            (_) => replacement,
          ),
        );
        notifyListeners();
      }
      return following.id;
    }
    final paragraph = _transientTrailingParagraph(
      _nextGeneratedBlockId('paragraph'),
    );
    _document = _document.copyWith(
      blocks: _replaceBlockWithMany(_document.blocks, block.id, [
        replacement ?? block,
        paragraph,
      ]),
    );
    notifyListeners();
    return paragraph.id;
  }

  BusyWysiwygTextSplitResult? applyBackspaceAtStart(String blockId) {
    if (!_canStructurallyEdit(blockId)) return null;
    final path = _actualElementPath(_document.blocks, blockId);
    final owner = path.length < 2 ? null : path[path.length - 2];
    final blocks = owner?.children ?? _document.blocks;
    void publish(List<BusyBlock> members) {
      _document = _document.copyWith(
        blocks: owner != null
            ? _replaceInBlocks(
                _document.blocks,
                owner.id,
                (b) => b.copyWith(children: members, dirty: true),
              )
            : members,
      );
    }

    final index = blocks.indexWhere((block) => block.id == blockId);
    if (index <= 0) {
      return null;
    }
    final previous = blocks[index - 1];
    final current = blocks[index];
    if (!_canStructurallyEdit(previous.id)) return null;
    if (_isSafelyRemovableParagraph(previous)) {
      // Removing a sibling invalidates the source gap even when the retained
      // heading itself is unchanged. A committed Writerside heading is clean;
      // retaining its old span would let source patching keep the deleted gap.
      final retained = _withoutSourceSpan(current, dirty: true);
      publish([...blocks.take(index - 1), retained, ...blocks.skip(index + 1)]);
      notifyListeners();
      return BusyWysiwygTextSplitResult(blockId: current.id, offset: 0);
    }
    if (!_isMergeableTextBlock(previous) || !_isMergeableTextBlock(current)) {
      return null;
    }
    if (!_canMergeBlockStructures(previous, current)) {
      return null;
    }
    final previousText = previous.plainText;
    final currentText = current.plainText;
    final mergedChildren = [...previous.children, ...current.children];
    var mergedInlines = _mergeAdjacentInlineStyles([
      ...previous.inlines,
      ...current.inlines,
    ]);
    if (_supportsBareUrlRecognition(previous) &&
        _supportsBareUrlRecognition(current)) {
      mergedInlines = _rejoinBareUrls(
        mergedInlines,
        previousText.length,
        mode: _document.mode,
      );
    }
    if (currentText.isEmpty) {
      final updatedPrevious = _withoutSourceSpan(
        previous.copyWith(inlines: mergedInlines, children: mergedChildren),
        dirty: true,
      );
      publish([
        ...blocks.take(index - 1),
        updatedPrevious,
        ...blocks.skip(index + 1),
      ]);
      notifyListeners();
      return BusyWysiwygTextSplitResult(
        blockId: previous.id,
        offset: previousText.length,
      );
    }
    final merged = BusyBlock(
      id: previous.id,
      kind: previous.kind,
      inlines: mergedInlines,
      children: mergedChildren,
      attributes: previous.attributes,
      dirty: true,
    );
    publish([...blocks.take(index - 1), merged, ...blocks.skip(index + 1)]);
    notifyListeners();
    return BusyWysiwygTextSplitResult(
      blockId: merged.id,
      offset: previousText.length,
    );
  }

  bool _wouldDiscardNativeListOwner(String blockId) {
    final path = elementPath(blockId);
    final owner = path.length < 2 ? null : path[path.length - 2];
    return owner?.attributes['busymark-list-form'] == 'markdown' &&
        owner!.children.length == 1 &&
        WritersideEditingAdapter.sourceAttributes(owner).isNotEmpty;
  }

  /// An endpoint offset indexes its captured field source when provided and
  /// the block's semantic text otherwise. Staged insertion uses a semantic
  /// result. Direct deletion can request an editable field position.
  BusyWysiwygTextSplitResult? deleteTextSelection({
    required String firstBlockId,
    required int firstStartOffset,
    required String lastBlockId,
    required int lastEndOffset,
    required Iterable<String> removedBlockIds,
    String? firstFieldSource,
    String? lastFieldSource,
    bool returnFieldOffset = false,
  }) {
    final firstBlock = blockById(firstBlockId);
    final lastBlock = blockById(lastBlockId);
    if (firstBlock == null || lastBlock == null) {
      return null;
    }
    if ((firstFieldSource != null &&
            firstFieldSource != busyMarkWysiwygEditableText(firstBlock)) ||
        (lastFieldSource != null &&
            lastFieldSource != busyMarkWysiwygEditableText(lastBlock))) {
      return null;
    }
    final firstText = firstFieldSource ?? firstBlock.plainText;
    final lastText = lastFieldSource ?? lastBlock.plainText;
    List<BusyInline> authored(String source) => const MarkdownParser()
        .parseInlineFragment(source: source, mode: _document.mode);

    final firstStart = firstStartOffset.clamp(0, firstText.length).toInt();
    final lastEnd = lastEndOffset.clamp(0, lastText.length).toInt();
    final removedIds = removedBlockIds.toSet();
    final firstReadOnly = _isReadOnlySelectionEndpoint(firstBlock);
    final lastReadOnly = _isReadOnlySelectionEndpoint(lastBlock);
    if (firstBlockId == lastBlockId) {
      if (firstReadOnly &&
          firstStart == 0 &&
          lastEnd == firstText.length &&
          removedIds.contains(firstBlockId) &&
          !firstBlock.isSourceProtected) {
        _document = _document.copyWith(
          blocks: _replaceInBlocks(
            _document.blocks,
            firstBlockId,
            (block) => BusyBlock(
              id: block.id,
              kind: BusyBlockKind.paragraph,
              inlines: _textInlines(''),
              attributes: const {
                busyMarkPreserveEmptyParagraphAttribute: 'true',
              },
              dirty: true,
            ),
          ),
        );
        notifyListeners();
        return BusyWysiwygTextSplitResult(blockId: firstBlockId, offset: 0);
      }
      if (firstReadOnly) {
        return null;
      }
      if (lastEnd <= firstStart) {
        return null;
      }
      final nextText =
          firstText.substring(0, firstStart) + firstText.substring(lastEnd);
      final inlines = firstFieldSource == null ? null : authored(nextText);
      final updated = inlines == null
          ? _blockWithEditedText(firstBlock, nextText)
          : firstBlock.copyWith(
              inlines: inlines,
              preserveRaw: false,
              dirty: true,
            );
      _document = _document.copyWith(
        blocks: _replaceInBlocks(
          _document.blocks,
          firstBlockId,
          (_) => updated,
        ),
      );
      notifyListeners();
      return BusyWysiwygTextSplitResult(
        blockId: firstBlockId,
        offset:
            firstFieldSource == null ||
                (returnFieldOffset && busyMarkWysiwygBlockContainsMath(updated))
            ? firstStart
            : authored(firstText.substring(0, firstStart)).fold<int>(
                0,
                (length, inline) => length + inline.plainText.length,
              ),
      );
    }

    final completeFirstReadOnly =
        firstReadOnly &&
        firstStart == 0 &&
        removedIds.contains(firstBlockId) &&
        !firstBlock.isSourceProtected;
    final completeLastReadOnly =
        lastReadOnly &&
        lastEnd == lastText.length &&
        removedIds.contains(lastBlockId) &&
        !lastBlock.isSourceProtected;
    if ((firstReadOnly && !completeFirstReadOnly) ||
        (lastReadOnly && !completeLastReadOnly)) {
      return null;
    }

    final before = firstFieldSource != null
        ? (firstStart == firstText.length
              ? firstBlock.inlines
              : authored(firstText.substring(0, firstStart)))
        : _partitionInlinesForReplacement(
            firstBlock.inlines,
            firstStart,
            firstText.length,
          ).before;
    final after = lastFieldSource != null
        ? (lastEnd == 0
              ? lastBlock.inlines
              : authored(lastText.substring(lastEnd)))
        : _partitionInlinesForReplacement(lastBlock.inlines, 0, lastEnd).after;
    final mergedInlines = _mergeAdjacentInlineStyles([...before, ...after]);
    final mergedText = mergedInlines.map((inline) => inline.plainText).join();
    final removeIds = removedIds.where((id) => id != firstBlockId).toSet();
    _document = _document.copyWith(
      blocks: _removeBlocksByIds(
        _replaceInBlocks(
          _document.blocks,
          firstBlockId,
          (block) => completeFirstReadOnly
              ? BusyBlock(
                  id: block.id,
                  kind: BusyBlockKind.paragraph,
                  inlines: mergedInlines,
                  attributes: _attributesForText(
                    const {},
                    BusyBlockKind.paragraph,
                    mergedText,
                  ),
                  dirty: true,
                )
              : block.copyWith(
                  inlines: mergedInlines,
                  preserveRaw: false,
                  dirty: true,
                ),
        ),
        removeIds,
      ),
    );
    notifyListeners();
    final position = BusyWysiwygTextSplitResult(
      blockId: firstBlockId,
      offset: firstFieldSource == null
          ? firstStart
          : before.fold<int>(
              0,
              (length, inline) => length + inline.plainText.length,
            ),
    );
    return returnFieldOffset
        ? _fieldPositionForSemanticCaret(position)
        : position;
  }

  BusyWysiwygTextSplitResult _fieldPositionForSemanticCaret(
    BusyWysiwygTextSplitResult position,
  ) {
    final block = blockById(position.blockId)!;
    return BusyWysiwygTextSplitResult(
      blockId: position.blockId,
      offset: busyMarkWysiwygFieldOffsetForTextOffset(block, position.offset),
    );
  }

  BusyWysiwygTextSplitResult? insertStyledBlocksAtSelection({
    required String blockId,
    required int selectionStart,
    required int selectionEnd,
    required List<BusyWysiwygStyledBlock> blocks,
    BusyWysiwygReplacementScope replacementScope =
        BusyWysiwygReplacementScope.fieldContent,
    bool destinationBlockFullySelected = false,
  }) {
    if (blocks.isEmpty) {
      return null;
    }
    final block = blockById(blockId);
    if (block == null || block.preserveRaw) {
      return null;
    }
    if (_document.isXmlTopic) {
      if (block.kind != BusyBlockKind.paragraph) return null;
      bool supportedInline(BusyInline inline) =>
          inline.kind != BusyInlineKind.math &&
          (inline.kind != BusyInlineKind.html ||
              inline.attributes.containsKey('xml-raw')) &&
          inline.children.every(supportedInline);
      bool supportedBlock(BusyBlock block) {
        if (block.preserveRaw || block.isSourceProtected) {
          final raw = block.rawSource?.trimLeft();
          return raw != null &&
              (raw.startsWith('<') || block.isSourceOnly && raw.isEmpty);
        }
        if ({
              BusyBlockKind.table,
              BusyBlockKind.math,
              BusyBlockKind.htmlBlock,
            }.contains(block.kind) ||
            !busyMarkIsWritersideContainer(block) &&
                {
                  BusyBlockKind.heading,
                  BusyBlockKind.orderedListItem,
                  BusyBlockKind.unorderedListItem,
                  BusyBlockKind.taskListItem,
                }.contains(block.kind)) {
          return false;
        }
        return block.inlines.every(supportedInline) &&
            block.children.every(supportedBlock);
      }

      if (blocks.any(
        (b) => !supportedBlock(busyMarkWysiwygClipboardBlock(b)),
      )) {
        return null;
      }
      for (final styled in blocks) {
        final command = switch (styled.completeBlock?.attributes['element']) {
          'procedure' => BusyWritersideInsertCommand.procedure,
          'tabs' => BusyWritersideInsertCommand.tabs,
          'deflist' => BusyWritersideInsertCommand.definitionList,
          'tldr' => BusyWritersideInsertCommand.tldr,
          'include' => BusyWritersideInsertCommand.include,
          'video' => BusyWritersideInsertCommand.video,
          _ => null,
        };
        if (command != null && !canInsertWriterside(command, blockId)) {
          return null;
        }
      }
    }
    final text = block.plainText;
    final start = selectionStart.clamp(0, text.length).toInt();
    final end = selectionEnd.clamp(start, text.length).toInt();
    final beforeText = text.substring(0, start);
    final afterText = text.substring(end);
    final completeInsertion = blocks.any(
      busyMarkClipboardRequiresCompleteBlockInsertion,
    );
    final partition = _partitionInlinesForReplacement(
      block.inlines,
      start,
      end,
      // Compose an inline replacement before deriving its updated URL. Repair
      // individual slices immediately for structural block insertion.
      refreshUrls: blocks.length != 1 || completeInsertion,
    );
    final ownsDestinationStructure =
        replacementScope == BusyWysiwygReplacementScope.documentRange &&
        destinationBlockFullySelected;

    if (completeInsertion) {
      return _insertCompleteBlocksAtSelection(
        block: block,
        blockId: blockId,
        beforeText: beforeText,
        afterText: afterText,
        beforeInlines: partition.before,
        afterInlines: partition.after,
        blocks: blocks,
        replaceDestinationStructure: ownsDestinationStructure,
      );
    }

    final replacements = <BusyBlock>[];
    if (blocks.length == 1) {
      final inserted = blocks.single;
      final clipboardBlock = busyMarkWysiwygClipboardBlock(inserted);
      final insertedInlines = ownsDestinationStructure
          ? clipboardBlock.inlines
          : _applyInlineReplacementContext(
              clipboardBlock.inlines,
              _inlineContextForReplacement(block.inlines, start, end),
            );
      var mergedInlines = _mergeAdjacentInlineStyles([
        ...partition.before,
        ...insertedInlines,
        ...partition.after,
      ]);
      if (!ownsDestinationStructure) {
        mergedInlines = _normalizePastedFormatting(
          mergedInlines,
          start,
          start + inserted.text.length,
        );
      }
      mergedInlines = _refreshBareUrlLinks(mergedInlines);
      if (ownsDestinationStructure) {
        final structural = _styledBlockToBusyBlock(inserted, rootId: block.id);
        final retainsDescendants = _isBlockContentContainer(structural.kind);
        replacements.add(
          structural.copyWith(
            inlines: mergedInlines,
            children: retainsDescendants
                ? [...structural.children, ...block.children]
                : structural.children,
            preserveRaw: false,
            dirty: true,
          ),
        );
        if (!retainsDescendants) replacements.addAll(block.children);
      } else {
        replacements.add(
          block.copyWith(
            // A text-field selection never owns the destination block itself.
            // In particular, selecting all of a list item's own text does not
            // select its descendants. Keep the destination structure and only
            // replace its inline content.
            kind: block.kind,
            attributes: _attributesForText(
              block.attributes,
              block.kind,
              beforeText + inserted.text + afterText,
              preserveTextWhitespace: true,
            ),
            inlines: mergedInlines,
            preserveRaw: false,
            dirty: true,
          ),
        );
      }
      _document = _document.copyWith(
        blocks: _replaceBlockWithMany(_document.blocks, blockId, replacements),
      );
      notifyListeners();
      return BusyWysiwygTextSplitResult(
        blockId: blockId,
        offset: beforeText.length + inserted.text.length,
      );
    }

    if (_isBlockContentContainer(block.kind) && !ownsDestinationStructure) {
      return _insertParagraphBlocksInsideContainer(
        block: block,
        beforeInlines: partition.before,
        afterInlines: partition.after,
        blocks: blocks,
      );
    }

    final first = blocks.first;
    final adoptIncomingStructure =
        beforeText.isEmpty &&
        (replacementScope == BusyWysiwygReplacementScope.documentRange ||
            start == end);
    if (adoptIncomingStructure) {
      final structural = _styledBlockToBusyBlock(first, rootId: block.id);
      final retainsDescendants = _isBlockContentContainer(structural.kind);
      replacements.add(
        structural.copyWith(
          inlines: [
            ...partition.before,
            ...busyMarkWysiwygClipboardBlock(first).inlines,
          ],
          children: retainsDescendants
              ? [...structural.children, ...block.children]
              : structural.children,
          preserveRaw: false,
          dirty: true,
        ),
      );
    } else {
      replacements.add(
        block.copyWith(
          inlines: [
            ...partition.before,
            ...busyMarkWysiwygClipboardBlock(first).inlines,
          ],
          preserveRaw: false,
          dirty: true,
        ),
      );
    }

    for (final inserted in blocks.skip(1).take(blocks.length - 2)) {
      replacements.add(_styledBlockToBusyBlock(inserted));
    }

    final last = blocks.last;
    final lastBlock = _styledBlockToBusyBlock(last).copyWith(
      inlines: [
        ...busyMarkWysiwygClipboardBlock(last).inlines,
        ...partition.after,
      ],
      dirty: true,
    );
    replacements.add(lastBlock);
    if (adoptIncomingStructure &&
        !_isBlockContentContainer(replacements.first.kind)) {
      replacements.addAll(block.children);
    }

    _document = _document.copyWith(
      blocks: _replaceBlockWithMany(_document.blocks, blockId, replacements),
    );
    notifyListeners();
    return BusyWysiwygTextSplitResult(
      blockId: lastBlock.id,
      offset: last.text.length,
    );
  }

  BusyWysiwygTextSplitResult _insertCompleteBlocksAtSelection({
    required BusyBlock block,
    required String blockId,
    required String beforeText,
    required String afterText,
    required List<BusyInline> beforeInlines,
    required List<BusyInline> afterInlines,
    required List<BusyWysiwygStyledBlock> blocks,
    required bool replaceDestinationStructure,
  }) {
    blocks = _localizeClipboardListOwners(blocks);
    if (_isBlockContentContainer(block.kind) && !replaceDestinationStructure) {
      return _insertCompleteBlocksInsideContainer(
        block: block,
        blockId: blockId,
        beforeText: beforeText,
        afterText: afterText,
        beforeInlines: beforeInlines,
        afterInlines: afterInlines,
        blocks: blocks,
      );
    }
    final replacements = <BusyBlock>[];
    var originalIdAvailable = true;
    if (beforeText.isNotEmpty) {
      replacements.add(
        block.copyWith(
          inlines: beforeInlines,
          attributes: _attributesForText(
            block.attributes,
            block.kind,
            beforeText,
          ),
          preserveRaw: false,
          dirty: true,
        ),
      );
      originalIdAvailable = false;
    }
    for (final styled in blocks) {
      replacements.add(
        _styledBlockToBusyBlock(
          styled,
          rootId: originalIdAvailable ? block.id : null,
        ),
      );
      originalIdAvailable = false;
    }
    if (replaceDestinationStructure && block.children.isNotEmpty) {
      final firstInsertedIndex = beforeText.isEmpty ? 0 : 1;
      final firstInserted = replacements[firstInsertedIndex];
      if (_isBlockContentContainer(firstInserted.kind)) {
        replacements[firstInsertedIndex] = firstInserted.copyWith(
          children: [...firstInserted.children, ...block.children],
        );
      } else {
        replacements.addAll(block.children);
      }
    }
    late final BusyBlock focusBlock;
    late final int focusOffset;
    if (afterText.isNotEmpty) {
      focusBlock = BusyBlock(
        id: originalIdAvailable ? block.id : _nextGeneratedBlockId('paragraph'),
        kind: BusyBlockKind.paragraph,
        inlines: afterInlines,
        dirty: true,
      );
      replacements.add(focusBlock);
      focusOffset = 0;
    } else if (beforeText.isEmpty &&
        block.kind != BusyBlockKind.paragraph &&
        replacements.isNotEmpty) {
      focusBlock = replacements.last;
      focusOffset = focusBlock.plainText.length;
    } else {
      focusBlock = BusyBlock(
        id: _nextGeneratedBlockId('paragraph'),
        kind: BusyBlockKind.paragraph,
        inlines: _textInlines(''),
        attributes: const {busyMarkPreserveEmptyParagraphAttribute: 'true'},
        dirty: true,
      );
      replacements.add(focusBlock);
      focusOffset = 0;
    }
    _document = _document.copyWith(
      blocks: busyMarkDistinguishAdjacentOrderedLists(
        _replaceBlockWithMany(_document.blocks, blockId, replacements),
        markDirty: true,
      ),
    );
    notifyListeners();
    return BusyWysiwygTextSplitResult(
      blockId: focusBlock.id,
      offset: focusOffset,
    );
  }

  bool _isBlockContentContainer(BusyBlockKind kind) =>
      kind == BusyBlockKind.unorderedListItem ||
      kind == BusyBlockKind.orderedListItem ||
      kind == BusyBlockKind.taskListItem ||
      kind == BusyBlockKind.blockquote;

  BusyWysiwygTextSplitResult _insertParagraphBlocksInsideContainer({
    required BusyBlock block,
    required List<BusyInline> beforeInlines,
    required List<BusyInline> afterInlines,
    required List<BusyWysiwygStyledBlock> blocks,
  }) {
    final first = busyMarkWysiwygClipboardBlock(blocks.first);
    final insertedChildren = <BusyBlock>[
      for (final styled in blocks.skip(1).take(blocks.length - 2))
        _styledBlockToBusyBlock(styled),
    ];
    final lastStyled = blocks.last;
    final last = _styledBlockToBusyBlock(lastStyled).copyWith(
      inlines: [
        ...busyMarkWysiwygClipboardBlock(lastStyled).inlines,
        ...afterInlines,
      ],
      dirty: true,
    );
    insertedChildren.add(last);
    final updated = block.copyWith(
      inlines: _mergeAdjacentInlineStyles([...beforeInlines, ...first.inlines]),
      children: [...insertedChildren, ...block.children],
      preserveRaw: false,
      dirty: true,
    );
    _document = _document.copyWith(
      blocks: _replaceBlockWithMany(_document.blocks, block.id, [updated]),
    );
    notifyListeners();
    return BusyWysiwygTextSplitResult(
      blockId: last.id,
      offset: lastStyled.text.length,
    );
  }

  BusyWysiwygTextSplitResult _insertCompleteBlocksInsideContainer({
    required BusyBlock block,
    required String blockId,
    required String beforeText,
    required String afterText,
    required List<BusyInline> beforeInlines,
    required List<BusyInline> afterInlines,
    required List<BusyWysiwygStyledBlock> blocks,
  }) {
    final inserted = [
      for (final styled in blocks) _styledBlockToBusyBlock(styled),
    ];
    BusyBlock? trailing;
    if (afterText.isNotEmpty) {
      trailing = BusyBlock(
        id: _nextGeneratedBlockId('paragraph'),
        kind: BusyBlockKind.paragraph,
        inlines: afterInlines,
        dirty: true,
      );
    } else if (beforeText.isNotEmpty) {
      trailing = BusyBlock(
        id: _nextGeneratedBlockId('paragraph'),
        kind: BusyBlockKind.paragraph,
        inlines: _textInlines(''),
        attributes: const {busyMarkPreserveEmptyParagraphAttribute: 'true'},
        dirty: true,
      );
    }
    final updated = block.copyWith(
      inlines: beforeInlines,
      children: [
        ...inserted,
        if (trailing != null) trailing,
        ...block.children,
      ],
      preserveRaw: false,
      dirty: true,
    );
    _document = _document.copyWith(
      blocks: busyMarkDistinguishAdjacentOrderedLists(
        _replaceBlockWithMany(_document.blocks, blockId, [updated]),
        markDirty: true,
      ),
    );
    notifyListeners();
    final focus = trailing ?? inserted.last;
    return BusyWysiwygTextSplitResult(
      blockId: focus.id,
      offset: trailing == null ? focus.plainText.length : 0,
    );
  }

  BusyWysiwygTextSplitResult? replaceTextSelectionWithStyledBlocks({
    required String firstBlockId,
    required int firstStartOffset,
    required String lastBlockId,
    required int lastEndOffset,
    required Iterable<String> removedBlockIds,
    String? firstFieldSource,
    String? lastFieldSource,
    required List<BusyWysiwygStyledBlock> blocks,
    BusyWysiwygReplacementScope replacementScope =
        BusyWysiwygReplacementScope.documentRange,
  }) {
    final firstBlock = blockById(firstBlockId);
    final selectedIds = removedBlockIds.toSet();
    final destinationBlockFullySelected =
        firstBlock != null &&
        selectedIds.contains(firstBlockId) &&
        firstStartOffset <= 0 &&
        (firstBlockId != lastBlockId ||
            lastEndOffset >=
                (firstFieldSource?.length ?? firstBlock.plainText.length));
    final staged = BusyMarkWysiwygDocumentController(document: _document);
    final deletion = staged.deleteTextSelection(
      firstBlockId: firstBlockId,
      firstStartOffset: firstStartOffset,
      firstFieldSource: firstFieldSource,
      lastBlockId: lastBlockId,
      lastEndOffset: lastEndOffset,
      lastFieldSource: lastFieldSource,
      removedBlockIds: removedBlockIds,
    );
    if (deletion == null) {
      staged.dispose();
      return null;
    }
    final result = staged.insertStyledBlocksAtSelection(
      blockId: deletion.blockId,
      selectionStart: deletion.offset,
      selectionEnd: deletion.offset,
      blocks: blocks,
      replacementScope: replacementScope,
      destinationBlockFullySelected: destinationBlockFullySelected,
    );
    if (result == null) {
      staged.dispose();
      return null;
    }
    final fieldPosition = staged._fieldPositionForSemanticCaret(result);
    _document = staged.document;
    staged.dispose();
    notifyListeners();
    return fieldPosition;
  }

  BusyWysiwygTextSplitResult? replaceTextSelectionWithText({
    required String firstBlockId,
    required int firstStartOffset,
    required String lastBlockId,
    required int lastEndOffset,
    required Iterable<String> removedBlockIds,
    String? firstFieldSource,
    String? lastFieldSource,
    required String replacementText,
    required Iterable<BusyInlineKind> activeInlineKinds,
    required bool preserveTextWhitespace,
    BusyWysiwygReplacementScope replacementScope =
        BusyWysiwygReplacementScope.documentRange,
  }) {
    final firstBlock = blockById(firstBlockId);
    final selectedIds = removedBlockIds.toSet();
    final destinationBlockFullySelected =
        firstBlock != null &&
        (replacementScope == BusyWysiwygReplacementScope.documentRange ||
            firstBlock.kind == BusyBlockKind.heading &&
                replacementText.contains(RegExp(r'[\r\n]'))) &&
        selectedIds.contains(firstBlockId) &&
        firstStartOffset <= 0 &&
        (firstBlockId != lastBlockId ||
            lastEndOffset >=
                (firstFieldSource?.length ?? firstBlock.plainText.length));
    final staged = BusyMarkWysiwygDocumentController(document: _document);
    final deletion = staged.deleteTextSelection(
      firstBlockId: firstBlockId,
      firstStartOffset: firstStartOffset,
      firstFieldSource: firstFieldSource,
      lastBlockId: lastBlockId,
      lastEndOffset: lastEndOffset,
      lastFieldSource: lastFieldSource,
      removedBlockIds: selectedIds,
    );
    if (deletion == null) {
      staged.dispose();
      return null;
    }
    if (destinationBlockFullySelected) {
      staged._replaceBlock(
        deletion.blockId,
        (block) => BusyBlock(
          id: block.id,
          kind: BusyBlockKind.paragraph,
          inlines: block.inlines,
          children: block.children,
          attributes: _attributesForText(
            const {},
            BusyBlockKind.paragraph,
            block.plainText,
            preserveTextWhitespace: preserveTextWhitespace,
          ),
          dirty: true,
        ),
      );
    }
    final mergedBlock = staged.blockById(deletion.blockId)!;
    if (busyMarkWysiwygBlockContainsMath(mergedBlock)) {
      // The deletion boundary is semantic. Insert plain inline content at
      // that boundary to keep the surviving formula and its source syntax.
      final inserted = staged.insertStyledBlocksAtSelection(
        blockId: deletion.blockId,
        selectionStart: deletion.offset,
        selectionEnd: deletion.offset,
        blocks: [
          for (final line in replacementText.split('\n'))
            BusyWysiwygStyledBlock(
              kind: BusyBlockKind.paragraph,
              text: line,
              ranges: const [],
            ),
        ],
        replacementScope: replacementScope,
      );
      if (inserted == null) {
        staged.dispose();
        return null;
      }
      final fieldPosition = staged._fieldPositionForSemanticCaret(inserted);
      _document = staged.document;
      staged.dispose();
      notifyListeners();
      return fieldPosition;
    }
    final mergedText = mergedBlock.plainText;
    final insertionOffset = deletion.offset.clamp(0, mergedText.length).toInt();
    final nextText = mergedText.replaceRange(
      insertionOffset,
      insertionOffset,
      replacementText,
    );
    final split = staged.replaceBlockTextWithParagraphs(
      deletion.blockId,
      nextText,
      insertionOffset + replacementText.length,
      preserveTextWhitespace: preserveTextWhitespace,
      allowListExit: false,
    );
    final result =
        split ??
        BusyWysiwygTextSplitResult(
          blockId: deletion.blockId,
          offset: insertionOffset + replacementText.length,
        );
    if (split == null) {
      staged.updateBlockText(
        deletion.blockId,
        nextText,
        activeInlineKinds: activeInlineKinds,
        preserveTextWhitespace: preserveTextWhitespace,
      );
    }
    _document = staged.document;
    staged.dispose();
    notifyListeners();
    return result;
  }

  String? insertThematicBreakAfter(String blockId) {
    if (blockById(blockId) == null) {
      return null;
    }
    final paragraphId = _nextGeneratedBlockId('paragraph');
    final breakBlock = BusyBlock(
      id: _nextGeneratedBlockId('thematic-break'),
      kind: BusyBlockKind.thematicBreak,
      dirty: true,
    );
    final paragraphBlock = BusyBlock(
      id: paragraphId,
      kind: BusyBlockKind.paragraph,
      inlines: _textInlines(''),
      dirty: true,
    );
    _document = _document.copyWith(
      blocks: _insertBlocksAfter(_document.blocks, blockId, [
        breakBlock,
        paragraphBlock,
      ]),
    );
    notifyListeners();
    return paragraphId;
  }

  void applyInlineCommand(
    String blockId,
    BusyWysiwygInlineCommand command,
    int selectionStart,
    int selectionEnd, {
    String? destination,
    Map<String, String> linkAttributes = const {},
  }) {
    if (_document.isXmlTopic &&
        blockById(blockId)?.kind != BusyBlockKind.paragraph) {
      return;
    }
    if (selectionStart == selectionEnd) {
      return;
    }
    final start = selectionStart < selectionEnd ? selectionStart : selectionEnd;
    final end = selectionStart < selectionEnd ? selectionEnd : selectionStart;
    _replaceBlock(
      blockId,
      (block) => _blockWithInlineCommand(
        block,
        command,
        start,
        end,
        destination: destination,
        linkAttributes: linkAttributes,
      ),
    );
  }

  void applyInlineCommandToBlocks(
    Iterable<String> blockIds,
    BusyWysiwygInlineCommand command, {
    String? destination,
  }) {
    final idSet = blockIds.toSet();
    if (idSet.isEmpty) {
      return;
    }
    _document = _document.copyWith(
      blocks: _replaceBlocksByIds(_document.blocks, idSet, (block) {
        if (_document.isXmlTopic && block.kind != BusyBlockKind.paragraph) {
          return block;
        }
        final length = block.plainText.length;
        if (length == 0) {
          return block;
        }
        return _blockWithInlineCommand(
          block,
          command,
          0,
          length,
          destination: destination,
        );
      }),
    );
    notifyListeners();
  }

  void _replaceBlock(String blockId, BusyBlock Function(BusyBlock) replace) {
    _document = _document.copyWith(
      blocks: _replaceInBlocks(_document.blocks, blockId, (block) {
        final next = replace(block);
        if (next.attributes['busymark-property-edits'] != null &&
            next.rawSource == block.rawSource &&
            next.attributes['busymark-property-edits'] ==
                block.attributes['busymark-property-edits'] &&
            (!identical(next.inlines, block.inlines) ||
                !identical(next.children, block.children) ||
                next.kind != block.kind)) {
          return next.copyWith(
            attributes: {...next.attributes}..remove('busymark-property-edits'),
          );
        }
        return next;
      }),
    );
    notifyListeners();
  }

  void _replaceBlockWithParagraph(String blockId) {
    _replaceBlock(
      blockId,
      (block) => BusyBlock(
        id: block.id,
        kind: BusyBlockKind.paragraph,
        inlines: _textInlines(''),
        attributes: const {busyMarkPreserveEmptyParagraphAttribute: 'true'},
        dirty: true,
      ),
    );
  }

  List<BusyBlock> _replaceInBlocks(
    List<BusyBlock> blocks,
    String blockId,
    BusyBlock Function(BusyBlock) replace,
  ) {
    for (var index = 0; index < blocks.length; index += 1) {
      final block = blocks[index];
      if (block.isSourceProtected) {
        continue;
      }
      if (block.id == blockId) {
        return [
          ...blocks.take(index),
          replace(block),
          ...blocks.skip(index + 1),
        ];
      }
      if (block.children.isEmpty) {
        continue;
      }
      final children = _replaceInBlocks(block.children, blockId, replace);
      if (identical(children, block.children)) {
        continue;
      }
      return [
        ...blocks.take(index),
        block.copyWith(
          children: children,
          attributes: {...block.attributes}..remove('busymark-property-edits'),
        ),
        ...blocks.skip(index + 1),
      ];
    }
    return blocks;
  }

  List<BusyBlock> _replaceBlockWithMany(
    List<BusyBlock> blocks,
    String blockId,
    List<BusyBlock> replacements,
  ) {
    return [
      for (final block in blocks)
        if (block.isSourceProtected)
          block
        else if (block.id == blockId)
          ...replacements
        else
          block.copyWith(
            children: _replaceBlockWithMany(
              block.children,
              blockId,
              replacements,
            ),
          ),
    ];
  }

  List<BusyBlock> _removeBlockById(List<BusyBlock> blocks, String blockId) {
    return _removeBlocksByIds(blocks, {blockId});
  }

  List<BusyBlock> _removeBlocksByIds(List<BusyBlock> blocks, Set<String> ids) {
    if (ids.isEmpty) {
      return blocks;
    }
    var changed = false;
    final result = <BusyBlock>[];
    for (final block in blocks) {
      if (block.isSourceProtected) {
        result.add(block);
        continue;
      }
      if (ids.contains(block.id)) {
        changed = true;
        continue;
      }
      final children = _removeBlocksByIds(block.children, ids);
      if (identical(children, block.children)) {
        result.add(block);
        continue;
      }
      changed = true;
      if ((block.kind == BusyBlockKind.blockquote ||
              block.attributes['busymark-list-form'] == 'markdown') &&
          block.children.isNotEmpty &&
          children.isEmpty &&
          block.inlines.isEmpty) {
        continue;
      }
      result.add(
        block.copyWith(children: children, preserveRaw: false, dirty: true),
      );
    }
    return changed ? result : blocks;
  }

  List<BusyBlock> _insertBlocksAfter(
    List<BusyBlock> blocks,
    String blockId,
    List<BusyBlock> insertedBlocks,
  ) {
    return [
      for (final block in blocks) ...[
        if (block.isSourceProtected)
          block
        else ...[
          block.copyWith(
            children: _insertBlocksAfter(
              block.children,
              blockId,
              insertedBlocks,
            ),
          ),
          if (block.id == blockId) ...insertedBlocks,
        ],
      ],
    ];
  }

  List<BusyBlock> _replaceBlocksByIds(
    List<BusyBlock> blocks,
    Set<String> blockIds,
    BusyBlock Function(BusyBlock) replace,
  ) {
    final result = <BusyBlock>[];
    for (final block in blocks) {
      if (block.isSourceProtected) {
        result.add(block);
        continue;
      }
      var updated = blockIds.contains(block.id) ? replace(block) : block;
      final children = _replaceBlocksByIds(updated.children, blockIds, replace);
      if (!identical(children, updated.children)) {
        updated = updated.copyWith(children: children);
      }
      result.add(updated);
    }
    return result;
  }

  Iterable<BusyBlock> _flatten(List<BusyBlock> blocks) sync* {
    for (final block in blocks) {
      yield block;
      yield* _flatten(block.children);
    }
  }

  bool _isReadOnlySelectionEndpoint(BusyBlock block) {
    return block.preserveRaw ||
        block.isSourceOnly ||
        block.isGenerated ||
        block.isSourceProtected ||
        block.isAtomicSelectionBlock;
  }

  String _nextGeneratedBlockId(String prefix) {
    final existingIds = {
      for (final block in _flatten(_document.blocks)) block.id,
    };
    late String id;
    do {
      _generatedBlockIndex++;
      id = '$prefix-$_generatedBlockIndex';
    } while (existingIds.contains(id));
    return id;
  }

  BusyBlock _styledBlockToBusyBlock(
    BusyWysiwygStyledBlock styled, {
    String? text,
    List<BusyInlineStyleRange>? ranges,
    String? rootId,
  }) {
    final completeBlock = styled.completeBlock;
    if (completeBlock != null && text == null && ranges == null) {
      return _cloneClipboardBlock(completeBlock, rootId: rootId);
    }
    final kind = styled.kind;
    final blockText = text ?? styled.text;
    return BusyBlock(
      id: rootId ?? _nextGeneratedBlockId(_newBlockPrefixFor(kind)),
      kind: kind,
      inlines: _inlinesFromStyleRanges(blockText, ranges ?? styled.ranges),
      attributes: _attributesForText(styled.attributes, kind, blockText),
      preserveRaw: false,
      dirty: true,
    );
  }

  List<BusyWysiwygStyledBlock> _localizeClipboardListOwners(
    List<BusyWysiwygStyledBlock> blocks,
  ) {
    final owners = <String, String>{};
    BusyBlock localize(BusyBlock block) {
      final owner = block.attributes['listId'];
      final children = block.children.map(localize).toList(growable: false);
      if (owner == null && listEquals(children, block.children)) return block;
      return block.copyWith(
        children: children,
        attributes: owner == null
            ? block.attributes
            : {
                ...block.attributes,
                'listId': owners.putIfAbsent(
                  owner,
                  () => _nextGeneratedBlockId('clipboard-list'),
                ),
              },
      );
    }

    return [
      for (final block in blocks)
        if (block.completeBlock case final complete?)
          BusyWysiwygStyledBlock(
            kind: block.kind,
            text: block.text,
            ranges: block.ranges,
            attributes: block.attributes,
            completeBlock: localize(complete),
          )
        else
          block,
    ];
  }

  BusyBlock _cloneClipboardBlock(BusyBlock block, {String? rootId}) {
    return BusyBlock(
      id: rootId ?? _nextGeneratedBlockId(_newBlockPrefixFor(block.kind)),
      kind: block.kind,
      inlines: List.unmodifiable(block.inlines),
      children: List.unmodifiable([
        for (final child in block.children) _cloneClipboardBlock(child),
      ]),
      attributes: Map.unmodifiable(
        {...block.attributes}..remove(busyMarkXmlBindingAttribute),
      ),
      rawSource: block.rawSource,
      preserveRaw: block.preserveRaw,
      isSourceOnly: block.isSourceOnly,
      isGenerated: block.isGenerated,
      isSourceProtected: block.isSourceProtected,
      dirty: true,
    );
  }
}

({List<int> path, int offset})? _blockPathContainingText(
  List<BusyBlock> blocks,
  String marker,
) {
  for (final (index, block) in blocks.indexed) {
    final ownOffset = block.plainText.indexOf(marker);
    if (ownOffset >= 0) return (path: [index], offset: ownOffset);
    final child = _blockPathContainingText(block.children, marker);
    if (child != null) {
      return (path: [index, ...child.path], offset: child.offset);
    }
  }
  return null;
}

BusyBlock? _blockAtPath(List<BusyBlock> blocks, List<int> path) {
  var current = blocks;
  BusyBlock? result;
  for (final index in path) {
    if (index < 0 || index >= current.length) return null;
    result = current[index];
    current = result.children;
  }
  return result;
}

List<BusyBlock> _replaceBlockAtPath(
  List<BusyBlock> blocks,
  List<int> path,
  BusyBlock replacement,
) {
  if (path.isEmpty) return blocks;
  final index = path.first;
  if (index < 0 || index >= blocks.length) return blocks;
  final updated = [...blocks];
  if (path.length == 1) {
    updated[index] = replacement;
  } else {
    final current = blocks[index];
    updated[index] = current.copyWith(
      children: _replaceBlockAtPath(
        current.children,
        path.sublist(1),
        replacement,
      ),
    );
  }
  return updated;
}

class BusyWysiwygTextSplitResult {
  const BusyWysiwygTextSplitResult({
    required this.blockId,
    required this.offset,
  });

  final String blockId;
  final int offset;
}

class BusyWysiwygStyledBlock {
  const BusyWysiwygStyledBlock({
    required this.kind,
    required this.text,
    required this.ranges,
    this.attributes = const {},
    this.completeBlock,
  });

  final BusyBlockKind kind;
  final String text;
  final List<BusyInlineStyleRange> ranges;
  final Map<String, String> attributes;
  final BusyBlock? completeBlock;
}

/// Materializes a clipboard slice without inserting it into a document.
BusyBlock busyMarkWysiwygClipboardBlock(BusyWysiwygStyledBlock styled) {
  return styled.completeBlock ??
      BusyBlock(
        id: 'clipboard-slice',
        kind: styled.kind,
        inlines: _inlinesFromStyleRanges(styled.text, styled.ranges),
        attributes: styled.attributes,
        dirty: true,
      );
}

/// HTML decoding uses the same run boundaries as insertion, after all inline
/// wrappers are available. Trimming individual HTML text leaves would turn
/// internal spaces in nested formatting into unformatted boundary spaces.
List<BusyInline> busyMarkWysiwygNormalizeClipboardFormatting(
  List<BusyInline> inlines,
) => _normalizePastedFormatting(
  _mergeAdjacentInlineStyles(inlines),
  0,
  inlines.fold<int>(0, (length, inline) => length + inline.plainText.length),
);

List<BusyInline> busyMarkWysiwygClipboardInlineSlice(
  List<BusyInline> inlines,
  int start,
  int end,
) {
  final result = <BusyInline>[];
  var offset = 0;
  for (final inline in inlines) {
    if (offset >= end) break;
    final length = inline.plainText.length;
    final inlineEnd = offset + length;
    if (offset >= start && inlineEnd <= end) {
      result.add(inline);
    } else if (length > 0 && inlineEnd > start) {
      final localStart = (start - offset).clamp(0, length);
      final localEnd = (end - offset).clamp(localStart, length);
      final children = busyMarkWysiwygClipboardInlineSlice(
        inline.children,
        localStart,
        localEnd,
      );
      result.addAll(
        _refreshBareUrlLinks([
          inline.copyWith(
            text: inline.plainText.substring(localStart, localEnd),
            children: children,
            attributes: localStart != 0 && inline.attributes.containsKey('id')
                ? ({...inline.attributes}..remove('id'))
                : inline.attributes,
          ),
        ]),
      );
    }
    offset = inlineEnd;
  }
  return result;
}

bool busyMarkClipboardRequiresCompleteBlockInsertion(
  BusyWysiwygStyledBlock styled,
) {
  final block = styled.completeBlock;
  return block != null && block.kind != BusyBlockKind.paragraph;
}

class _OutdentResult {
  const _OutdentResult({required this.kept, required this.outdented});

  final List<BusyBlock> kept;
  final List<BusyBlock> outdented;
}

List<BusyInline>? _applySpellingLeafEdits(
  List<BusyInline> inlines,
  List<SpellingRichLeafEdit> edits,
) {
  if (edits.isEmpty) return null;
  final byPath = <String, List<SpellingRichLeafEdit>>{};
  for (final edit in edits) {
    byPath.putIfAbsent(edit.path.join('.'), () => []).add(edit);
  }
  var fieldOffset = 0;
  var applied = 0;

  BusyInline? visit(BusyInline inline, List<int> path) {
    if (inline.audio != null) {
      fieldOffset += inline.plainText.length;
      return inline;
    }
    if (inline.children.isNotEmpty) {
      final children = <BusyInline>[];
      for (final (index, child) in inline.children.indexed) {
        final updated = visit(child, [...path, index]);
        if (updated != null) children.add(updated);
      }
      final text = children.map((child) => child.plainText).join();
      if (text.isEmpty &&
          _removableEmptyFormattingKinds.contains(inline.kind)) {
        return null;
      }
      return inline.copyWith(text: text, children: children);
    }
    final leafStart = fieldOffset;
    final leafEnd = leafStart + inline.text.length;
    fieldOffset = leafEnd;
    final leafEdits = byPath[path.join('.')];
    if (leafEdits == null || leafEdits.isEmpty) return inline;
    var text = inline.text;
    final descending = [...leafEdits]
      ..sort((left, right) => right.start.compareTo(left.start));
    for (final edit in descending) {
      if (edit.start < leafStart ||
          edit.end < edit.start ||
          edit.end > leafEnd) {
        throw StateError('Spelling leaf edit escaped its verified leaf.');
      }
      text = text.replaceRange(
        edit.start - leafStart,
        edit.end - leafStart,
        edit.replacement,
      );
      applied++;
    }
    return inline.copyWith(text: text);
  }

  try {
    final result = <BusyInline>[];
    for (final (index, inline) in inlines.indexed) {
      final updated = visit(inline, [index]);
      if (updated != null) result.add(updated);
    }
    return applied == edits.length ? result : null;
  } on StateError {
    return null;
  }
}

const _removableEmptyFormattingKinds = {
  BusyInlineKind.strong,
  BusyInlineKind.emphasis,
  BusyInlineKind.underline,
  BusyInlineKind.strikethrough,
};

List<BusyInline> _textInlines(String text) {
  return [BusyInline(kind: BusyInlineKind.text, text: text)];
}

String? _tableCellText(BusyBlock? table, int row, int column) {
  if (table == null || row < 0 || column < 0 || row >= table.children.length) {
    return null;
  }
  final rowBlock = table.children[row];
  if (column >= rowBlock.children.length) {
    return null;
  }
  final text = rowBlock.children[column].plainText;
  return text.isEmpty ? null : text;
}

List<BusyInline> _nonEmptyInlines(List<BusyInline> inlines) {
  return [
    for (final inline in inlines)
      if (inline.kind != BusyInlineKind.text || inline.text.isNotEmpty) inline,
  ];
}

List<BusyInline> _inlinesFromStyleRangesWithHardBreaks(
  String text,
  List<BusyInlineStyleRange> ranges,
) {
  if (!text.contains('\n')) {
    return _inlinesFromStyleRanges(text, ranges);
  }
  final inlines = <BusyInline>[];
  var offset = 0;
  for (final match in RegExp(r'\n').allMatches(text)) {
    if (match.start > offset) {
      inlines.addAll(
        _nonEmptyInlines(
          _inlinesFromStyleRanges(
            text.substring(offset, match.start),
            _styleRangesForSlice(ranges, offset, match.start),
          ),
        ),
      );
    }
    inlines.add(const BusyInline(kind: BusyInlineKind.hardBreak, text: '\n'));
    offset = match.end;
  }
  if (offset < text.length) {
    inlines.addAll(
      _nonEmptyInlines(
        _inlinesFromStyleRanges(
          text.substring(offset),
          _styleRangesForSlice(ranges, offset, text.length),
        ),
      ),
    );
  }
  return inlines.isEmpty ? _textInlines('') : inlines;
}

List<BusyInlineStyleRange> _styleRangesForReplacement({
  required List<BusyInlineStyleRange> ranges,
  required int selectionStart,
  required int selectionEnd,
  required int replacementLength,
}) {
  final selectedLength = selectionEnd - selectionStart;
  final delta = replacementLength - selectedLength;
  final replacementEnd = selectionStart + replacementLength;
  return [
    for (final range in ranges) ...[
      if (range.end <= selectionStart)
        range
      else if (range.start >= selectionEnd)
        BusyInlineStyleRange(
          start: range.start + delta,
          end: range.end + delta,
          kind: range.kind,
          destination: range.destination,
          attributes: range.attributes,
        )
      else ...[
        if (range.start < selectionStart)
          BusyInlineStyleRange(
            start: range.start,
            end: selectionStart,
            kind: range.kind,
            destination: range.destination,
            attributes: range.attributes,
          ),
        if (range.end > selectionEnd)
          BusyInlineStyleRange(
            start: replacementEnd,
            end: range.end + delta,
            kind: range.kind,
            destination: range.destination,
            attributes: range.attributes,
          ),
      ],
    ],
  ];
}

Map<String, String> _splitAttributesFor(
  BusyBlock block,
  BusyBlockKind kind, {
  int orderedOffset = 0,
}) {
  // New paragraphs do not own any of their heading's authored properties or
  // projection/source bindings. The retained heading keeps the complete map.
  if (block.kind == BusyBlockKind.heading && kind == BusyBlockKind.paragraph) {
    return {};
  }
  final attributes = {...block.attributes};
  if (kind != BusyBlockKind.heading) {
    attributes.remove('level');
    attributes.remove('id');
    attributes.remove('generatedId');
  }
  if (kind == BusyBlockKind.orderedListItem) {
    attributes['ordered'] = 'true';
    attributes['marker'] = _incrementOrderedMarker(
      block.attributes['marker'],
      orderedOffset,
    );
  }
  return attributes;
}

Map<String, String> _attributesForText(
  Map<String, String> attributes,
  BusyBlockKind kind,
  String text, {
  bool preserveTextWhitespace = false,
}) {
  final updated = {...attributes}
    ..remove(busyMarkPreserveEmptyParagraphAttribute);

  final wasPreservingTextWhitespace =
      updated[busyMarkPreserveTextWhitespaceAttribute] == 'true';
  final hasTrailingWhitespace = text.isNotEmpty && text.trimRight() != text;

  if (hasTrailingWhitespace &&
      (preserveTextWhitespace || wasPreservingTextWhitespace)) {
    updated[busyMarkPreserveTextWhitespaceAttribute] = 'true';
  } else {
    updated.remove(busyMarkPreserveTextWhitespaceAttribute);
  }

  if (text.isNotEmpty) {
    updated.remove(busyMarkTransientTrailingParagraphAttribute);
  }
  if (kind == BusyBlockKind.paragraph && text.isEmpty) {
    updated[busyMarkPreserveEmptyParagraphAttribute] = 'true';
  }
  return updated;
}

Map<String, String> _sourceBackedSplitAttributes(
  Map<String, String> attributes,
) {
  return {...attributes}..remove(busyMarkTransientTrailingParagraphAttribute);
}

Map<String, String> _mathEditedBlockAttributes(
  BusyBlock current,
  BusyBlock parsed, {
  required bool firstReplacement,
}) {
  final attributes = {...parsed.attributes};
  if (firstReplacement &&
      current.kind == BusyBlockKind.heading &&
      parsed.kind == BusyBlockKind.heading &&
      current.attributes['generatedId'] == 'false') {
    final explicitId = current.attributes['id'];
    if (explicitId != null && explicitId.isNotEmpty) {
      attributes['id'] = explicitId;
      attributes['generatedId'] = 'false';
    }
  }
  return attributes;
}

Map<String, String> _attributesAfterInlineMathEdit(
  BusyBlock block,
  List<BusyInline> inlines,
) {
  final attributes = {...block.attributes};
  if (block.kind == BusyBlockKind.heading &&
      attributes['generatedId'] != 'false') {
    attributes['id'] = slugForHeading(
      inlines.map((inline) => inline.plainTextWithFallback).join().trim(),
    );
    attributes['generatedId'] = 'true';
  }
  return attributes;
}

({List<BusyInline> before, List<BusyInline> after})
_partitionInlinesForReplacement(
  List<BusyInline> inlines,
  int start,
  int end, {
  bool refreshUrls = true,
}) {
  final before = <BusyInline>[];
  final after = <BusyInline>[];
  var offset = 0;
  for (final inline in inlines) {
    final length = inline.plainText.length;
    final inlineEnd = offset + length;
    if (length == 0) {
      // Text selections cannot address zero-width semantic nodes. Keep each
      // one on a deterministic side of the replacement instead of silently
      // treating it as selected content.
      (offset <= start ? before : after).add(inline);
    } else if (inlineEnd <= start) {
      before.add(inline);
    } else if (offset >= end) {
      after.add(inline);
    } else {
      final localStart = (start - offset).clamp(0, length).toInt();
      final localEnd = (end - offset).clamp(localStart, length).toInt();
      final partition = _partitionInlineForReplacement(
        inline,
        localStart,
        localEnd,
        refreshUrls: refreshUrls,
      );
      if (partition.before != null) {
        before.addAll(
          refreshUrls
              ? _refreshBareUrlLinks([partition.before!])
              : [partition.before!],
        );
      }
      if (partition.after != null) {
        after.addAll(
          refreshUrls
              ? _refreshBareUrlLinks([partition.after!])
              : [partition.after!],
        );
      }
    }
    offset = inlineEnd;
  }
  return (before: before, after: after);
}

({BusyInline? before, BusyInline? after}) _partitionInlineForReplacement(
  BusyInline inline,
  int start,
  int end, {
  required bool refreshUrls,
}) {
  if (inline.audio != null) return (before: null, after: null);
  final length = inline.plainText.length;
  if (inline.children.isNotEmpty) {
    final partition = _partitionInlinesForReplacement(
      inline.children,
      start,
      end,
      refreshUrls: refreshUrls,
    );
    return (
      before: partition.before.isEmpty
          ? null
          : inline.copyWith(
              text: partition.before.map((child) => child.plainText).join(),
              children: partition.before,
            ),
      after: partition.after.isEmpty
          ? null
          : inline.copyWith(
              text: partition.after.map((child) => child.plainText).join(),
              children: partition.after,
              attributes:
                  partition.before.isNotEmpty &&
                      inline.attributes.containsKey('id')
                  ? ({...inline.attributes}..remove('id'))
                  : inline.attributes,
            ),
    );
  }
  return (
    before: start == 0
        ? null
        : inline.copyWith(text: inline.text.substring(0, start)),
    after: end == length
        ? null
        : inline.copyWith(
            text: inline.text.substring(end),
            attributes: start > 0 && inline.attributes.containsKey('id')
                ? ({...inline.attributes}..remove('id'))
                : inline.attributes,
          ),
  );
}

List<BusyInline> _inlineContextForReplacement(
  List<BusyInline> inlines,
  int start,
  int end,
) {
  var offset = 0;
  for (final inline in inlines) {
    final length = inline.plainText.length;
    final inlineEnd = offset + length;
    final contains =
        start >= offset &&
        end <= inlineEnd &&
        (start < inlineEnd || start == offset);
    if (contains &&
        inline.children.isNotEmpty &&
        busyMarkIsInheritedInlineContext(inline.kind)) {
      return [
        inline,
        ..._inlineContextForReplacement(
          inline.children,
          (start - offset).clamp(0, length).toInt(),
          (end - offset).clamp(0, length).toInt(),
        ),
      ];
    }
    offset = inlineEnd;
  }
  return const [];
}

List<BusyInline> _applyInlineReplacementContext(
  List<BusyInline> inserted,
  List<BusyInline> context,
) {
  var result = inserted;
  for (final wrapper in context.reversed) {
    if (wrapper.kind == BusyInlineKind.link &&
        _containsInlineKind(result, BusyInlineKind.link)) {
      continue;
    }
    if (result.length == 1 &&
        busyMarkSameInlineSemantics(wrapper, result.single)) {
      continue;
    }
    if (_isMarkdownEmphasis(wrapper.kind)) {
      // The inherited wrapper already supplies this style, including through
      // differently styled children. Do not nest an incoming copy inside it.
      result = _withoutInlineContext(result, wrapper);
    }
    result = [
      wrapper.copyWith(
        text: result.map((inline) => inline.plainText).join(),
        children: result,
      ),
    ];
  }
  return result;
}

List<BusyInline> _withoutInlineContext(
  List<BusyInline> inlines,
  BusyInline wrapper,
) => [
  for (final inline in inlines)
    if (inline.children.isEmpty)
      inline
    else if (busyMarkSameInlineSemantics(inline, wrapper))
      ..._withoutInlineContext(inline.children, wrapper)
    else
      inline.copyWith(
        children: _withoutInlineContext(inline.children, wrapper),
      ),
];

bool _isMarkdownEmphasis(BusyInlineKind kind) =>
    kind == BusyInlineKind.strong || kind == BusyInlineKind.emphasis;

// Normalize only runs touched by paste, after merging the surviving and
// inserted content. Whitespace between surviving formatted characters stays
// inside the run; boundary whitespace remains text outside its delimiters.
List<BusyInline> _normalizePastedFormatting(
  List<BusyInline> inlines,
  int start,
  int end,
) {
  final text = inlines.map((inline) => inline.plainText).join();
  final ranges = busyInlineStyleRanges(inlines);
  final runs =
      <({BusyInlineKind kind, int start, int end, int first, int last})>[];
  for (final kind in [BusyInlineKind.strong, BusyInlineKind.emphasis]) {
    final styled = ranges.where((range) => range.kind == kind).toList();
    for (var index = 0; index < styled.length; index++) {
      final runStart = styled[index].start;
      var runEnd = styled[index].end;
      // A single visual run can cross link or other wrapper boundaries.
      while (index + 1 < styled.length && styled[index + 1].start <= runEnd) {
        index++;
        if (styled[index].end > runEnd) runEnd = styled[index].end;
      }
      if (runStart >= end || runEnd <= start) continue;
      var first = runStart;
      var last = runEnd;
      while (first < last && _formattingWhitespace.hasMatch(text[first])) {
        first++;
      }
      while (last > first && _formattingWhitespace.hasMatch(text[last - 1])) {
        last--;
      }
      runs.add((
        kind: kind,
        start: runStart,
        end: runEnd,
        first: first,
        last: last,
      ));
    }
  }

  List<BusyInline> normalize(List<BusyInline> values, int offset) {
    final result = <BusyInline>[];
    for (final inline in values) {
      final inlineStart = offset;
      final length = inline.plainText.length;
      offset += length;
      if (inline.children.isEmpty) {
        result.add(inline);
        continue;
      }
      final children = normalize(inline.children, inlineStart);
      final run = runs
          .where(
            (run) =>
                run.kind == inline.kind &&
                run.start <= inlineStart &&
                run.end >= offset,
          )
          .firstOrNull;
      final first = run == null
          ? 0
          : (run.first - inlineStart).clamp(0, length);
      final last = run == null
          ? length
          : (run.last - inlineStart).clamp(first, length);
      if (first == 0 && last == length) {
        result.add(inline.copyWith(children: children));
        continue;
      }
      final leading = _partitionInlinesForReplacement(
        children,
        first,
        first,
        refreshUrls: false,
      );
      final trailing = _partitionInlinesForReplacement(
        leading.after,
        last - first,
        last - first,
        refreshUrls: false,
      );
      result.addAll([
        ...leading.before,
        if (last > first)
          inline.copyWith(
            text: inline.plainText.substring(first, last),
            children: trailing.before,
          ),
        ...trailing.after,
      ]);
    }
    return _mergeAdjacentInlineStyles(result);
  }

  return normalize(inlines, 0);
}

final _formattingWhitespace = RegExp(r'\s', unicode: true);

bool _containsInlineKind(List<BusyInline> inlines, BusyInlineKind kind) {
  for (final inline in inlines) {
    if (inline.kind == kind || _containsInlineKind(inline.children, kind)) {
      return true;
    }
  }
  return false;
}

({String expression, String leading, String trailing})?
_inlineMathExpressionParts(String value) {
  if (value.contains('\n') || value.contains('\r')) {
    return null;
  }
  final withoutLeading = value.trimLeft();
  final leadingLength = value.length - withoutLeading.length;
  final expression = withoutLeading.trimRight();
  if (expression.isEmpty) {
    return null;
  }
  return (
    expression: expression,
    leading: value.substring(0, leadingLength),
    trailing: withoutLeading.substring(expression.length),
  );
}

BusyInline _inlineMath(String expression, BusyMathSourceForm form) {
  return BusyInline(
    kind: BusyInlineKind.math,
    text: expression,
    attributes: {
      busyMarkMathExpressionAttribute: expression,
      busyMarkMathDisplayAttribute: 'false',
      busyMarkMathSourceFormAttribute: form.name,
    },
  );
}

String _inlineMathSource(String expression, BusyMathSourceForm form) {
  return form == BusyMathSourceForm.githubDollarBacktick
      ? '\$`$expression`\$'
      : '\$$expression\$';
}

bool _serializedInlineMathParses(
  List<BusyInline> inlines, {
  required MarkdownMode mode,
  required BusyMarkMarkdownSerializer serializer,
}) {
  final source = serializer.serializeBlock(
    BusyBlock(
      id: 'wysiwyg-inline-math-validation',
      kind: BusyBlockKind.paragraph,
      inlines: inlines,
      dirty: true,
    ),
  );
  final parsed = const MarkdownParser()
      .parse(
        filePath: 'wysiwyg-inline-math-validation.md',
        source: source,
        mode: mode,
        validateLocalReferences: false,
      )
      .busyDocument;
  final parsedInlines = _singleEditableBlockInlines(parsed);
  return parsedInlines != null &&
      _inlineListsSemanticallyEqual(inlines, parsedInlines);
}

List<BusyInline>? _singleEditableBlockInlines(BusyDocument document) {
  final blocks = document.blocks
      .where(
        (block) =>
            block.kind != BusyBlockKind.frontMatter && !block.isSourceOnly,
      )
      .toList(growable: false);
  return blocks.length == 1 ? blocks.single.inlines : null;
}

String _uniqueMathValidationExpression(String source, String expression) {
  var value = 'BusyMarkMathValidationToken';
  while (source.contains(value) || expression.contains(value)) {
    value += 'X';
  }
  return value;
}

List<BusyInline> _replaceValidationMath(
  List<BusyInline> inlines, {
  required String validationExpression,
  required String expression,
  required BusyMathSourceForm form,
}) {
  return [
    for (final inline in inlines)
      if (inline.kind == BusyInlineKind.math &&
          inline.text == validationExpression &&
          inline.attributes[busyMarkMathSourceFormAttribute] == form.name)
        _inlineMath(expression, form)
      else if (inline.children.isNotEmpty)
        inline.copyWith(
          children: _replaceValidationMath(
            inline.children,
            validationExpression: validationExpression,
            expression: expression,
            form: form,
          ),
        )
      else
        inline,
  ];
}

bool _inlineListsSemanticallyEqual(
  List<BusyInline> expected,
  List<BusyInline> actual,
) {
  final expectedNodes = _coalescedInlineNodes(expected);
  final actualNodes = _coalescedInlineNodes(actual);
  if (expectedNodes.length != actualNodes.length) {
    return false;
  }
  for (var index = 0; index < expectedNodes.length; index++) {
    final left = expectedNodes[index];
    final right = actualNodes[index];
    if (left.kind != right.kind ||
        left.text != right.text ||
        left.destination != right.destination ||
        !_inlineListsSemanticallyEqual(left.children, right.children)) {
      return false;
    }
    if (left.kind == BusyInlineKind.math &&
        left.attributes[busyMarkMathSourceFormAttribute] !=
            right.attributes[busyMarkMathSourceFormAttribute]) {
      return false;
    }
  }
  return true;
}

List<BusyInline> _coalescedInlineNodes(List<BusyInline> inlines) {
  final result = <BusyInline>[];
  for (final inline in inlines) {
    if (inline.kind == BusyInlineKind.text &&
        inline.children.isEmpty &&
        result.isNotEmpty &&
        result.last.kind == BusyInlineKind.text &&
        result.last.children.isEmpty) {
      result[result.length - 1] = result.last.copyWith(
        text: '${result.last.text}${inline.text}',
      );
    } else {
      result.add(inline);
    }
  }
  return result;
}

int _mathInlineCount(BusyDocument document) {
  return _walkInlines(
    document.blocks,
  ).where((inline) => inline.kind == BusyInlineKind.math).length;
}

int _matchingMathInlineCount(
  BusyDocument document, {
  required String expression,
  BusyMathSourceForm? form,
}) {
  return _walkInlines(document.blocks).where((inline) {
    return inline.kind == BusyInlineKind.math &&
        inline.text == expression &&
        (form == null ||
            inline.attributes[busyMarkMathSourceFormAttribute] == form.name);
  }).length;
}

Iterable<BusyInline> _walkInlines(Iterable<BusyBlock> blocks) sync* {
  for (final block in blocks) {
    yield* _walkInlineNodes(block.inlines);
    yield* _walkInlines(block.children);
  }
}

Iterable<BusyInline> _walkInlineNodes(Iterable<BusyInline> inlines) sync* {
  for (final inline in inlines) {
    yield inline;
    yield* _walkInlineNodes(inline.children);
  }
}

bool _shouldSplitNewlines(BusyBlockKind kind) {
  return switch (kind) {
    BusyBlockKind.paragraph ||
    BusyBlockKind.heading ||
    BusyBlockKind.unorderedListItem ||
    BusyBlockKind.orderedListItem ||
    BusyBlockKind.taskListItem => true,
    _ => false,
  };
}

BusyBlockKind _splitKindFor(BusyBlockKind kind) {
  return switch (kind) {
    BusyBlockKind.heading => BusyBlockKind.paragraph,
    _ => kind,
  };
}

bool _isEmptyTextInline(BusyInline inline) =>
    inline.kind == BusyInlineKind.text &&
    inline.text.isEmpty &&
    inline.attributes.isEmpty &&
    inline.children.every(_isEmptyTextInline);

bool _retainsOriginalAfterLeadingBreak(
  BusyBlock block,
  int offset,
  String rightText,
) =>
    offset == 0 &&
    (block.kind == BusyBlockKind.heading || _isListItemKind(block.kind)) &&
    (block.plainText.isNotEmpty && rightText.isNotEmpty ||
        block.children.isNotEmpty ||
        busyInlineSemanticAnchors(block.inlines).isNotEmpty);

bool _canExitEmptyListItem(BusyBlock block) =>
    block.plainText.trim().isEmpty &&
    block.children.isEmpty &&
    block.inlines.every(
      (inline) =>
          inline.kind == BusyInlineKind.text &&
          inline.attributes.isEmpty &&
          inline.children.isEmpty,
    ) &&
    WritersideEditingAdapter.sourceAttributes(block).isEmpty;

bool _isSafelyRemovableParagraph(BusyBlock block) =>
    block.kind == BusyBlockKind.paragraph &&
    block.children.isEmpty &&
    block.inlines.every(_isEmptyTextInline) &&
    WritersideEditingAdapter.sourceAttributes(block).isEmpty;

String _newBlockPrefixFor(BusyBlockKind kind) {
  return switch (kind) {
    BusyBlockKind.unorderedListItem => 'unordered-list-item',
    BusyBlockKind.orderedListItem => 'ordered-list-item',
    BusyBlockKind.taskListItem => 'task-list-item',
    _ => 'paragraph',
  };
}

bool _isListItemKind(BusyBlockKind kind) {
  return switch (kind) {
    BusyBlockKind.unorderedListItem ||
    BusyBlockKind.orderedListItem ||
    BusyBlockKind.taskListItem => true,
    _ => false,
  };
}

bool _isMergeableTextBlock(BusyBlock block) {
  if (block.preserveRaw) {
    return false;
  }
  return switch (block.kind) {
    BusyBlockKind.paragraph ||
    BusyBlockKind.heading ||
    BusyBlockKind.unorderedListItem ||
    BusyBlockKind.orderedListItem ||
    BusyBlockKind.taskListItem ||
    BusyBlockKind.blockquote => true,
    _ => false,
  };
}

bool _canMergeBlockStructures(BusyBlock previous, BusyBlock current) {
  if (previous.children.isNotEmpty && !_isListItemKind(previous.kind)) {
    return false;
  }
  if (current.children.isNotEmpty &&
      (!_isListItemKind(previous.kind) || !_isListItemKind(current.kind))) {
    return false;
  }
  return true;
}

bool _supportsBareUrlRecognition(BusyBlock block) =>
    !block.isSourceOnly &&
    !block.isSourceProtected &&
    !busyMarkWysiwygBlockContainsMath(block) &&
    switch (block.kind) {
      BusyBlockKind.paragraph ||
      BusyBlockKind.heading ||
      BusyBlockKind.unorderedListItem ||
      BusyBlockKind.orderedListItem ||
      BusyBlockKind.taskListItem => true,
      _ => false,
    };

/// Wrap only parser-recognized URL slices, preserving the inline tree itself.
List<BusyInline> _recognizeBareUrls(
  List<BusyInline> inlines, {
  MarkdownMode mode = MarkdownMode.commonMark,
  Map<String, String> attributes = const {},
  List<BusyInlineStyleRange>? existingUrls,
}) {
  final text = inlines.map((inline) => inline.plainText).join();
  final excluded = <({int start, int end})>[];
  var offset = 0;
  void visit(BusyInline inline) {
    final start = offset;
    if (switch (inline.kind) {
      BusyInlineKind.code ||
      BusyInlineKind.link ||
      BusyInlineKind.image ||
      BusyInlineKind.math ||
      BusyInlineKind.html ||
      BusyInlineKind.unknown ||
      BusyInlineKind.writersideVariable => true,
      _ => false,
    }) {
      offset += inline.plainText.length;
      excluded.add((start: start, end: offset));
    } else if (inline.children.isNotEmpty) {
      for (final child in inline.children) {
        visit(child);
      }
    } else {
      offset += inline.plainText.length;
    }
  }

  for (final inline in inlines) {
    visit(inline);
  }
  final matches = busyMarkBareUrlRanges(text, mode: mode).where(
    (match) =>
        (existingUrls == null ||
            existingUrls.any(
              (range) => range.start < match.end && range.end > match.start,
            )) &&
        !excluded.any(
          (range) => range.start == range.end
              ? range.start > match.start && range.start <= match.end
              : range.start < match.end && range.end > match.start,
        ),
  );
  var result = inlines;
  // Work backwards so earlier slices retain their original coordinates.
  for (final match in matches.toList().reversed) {
    result = _wrapBareUrlRange(
      result,
      match.start,
      match.end,
      match.destination,
      existingUrls
              ?.firstWhere(
                (range) => range.start < match.end && range.end > match.start,
              )
              .attributes ??
          attributes,
    );
  }
  return result;
}

/// Joining a paragraph can extend an already recognized URL into its former
/// text sibling. Only links touching the join seed recognition; other text
/// retains its existing semantics.
List<BusyInline> _rejoinBareUrls(
  List<BusyInline> inlines,
  int joinOffset, {
  required MarkdownMode mode,
}) {
  final text = inlines.map((inline) => inline.plainText).join();
  bool protected(BusyInline inline) => switch (inline.kind) {
    BusyInlineKind.link =>
      inline.attributes[busyMarkBareUrlAttribute] != 'true',
    BusyInlineKind.code ||
    BusyInlineKind.image ||
    BusyInlineKind.math ||
    BusyInlineKind.html ||
    BusyInlineKind.unknown ||
    BusyInlineKind.writersideVariable => true,
    _ => inline.children.any(protected),
  };
  final candidates = busyMarkBareUrlRanges(text, mode: mode).where((range) {
    if (range.start >= joinOffset || range.end <= joinOffset) return false;
    final prefix = _partitionInlinesForReplacement(
      inlines,
      range.start,
      range.start,
      refreshUrls: false,
    );
    final slice = _partitionInlinesForReplacement(
      prefix.after,
      range.end - range.start,
      range.end - range.start,
      refreshUrls: false,
    );
    return !slice.before.any(protected);
  }).toList();
  if (candidates.isEmpty) return inlines;
  final existing = <BusyInlineStyleRange>[];
  var offset = 0;
  List<BusyInline> visit(BusyInline inline) {
    final start = offset;
    final end = start + inline.plainText.length;
    if (inline.kind == BusyInlineKind.link) {
      offset = end;
      if (inline.attributes[busyMarkBareUrlAttribute] == 'true' &&
          start <= joinOffset &&
          end >= joinOffset &&
          candidates.any((range) => range.start < end && range.end > start)) {
        existing.add(
          BusyInlineStyleRange(
            start: start,
            end: end,
            kind: BusyInlineKind.link,
            destination: inline.destination,
            attributes: inline.attributes,
          ),
        );
        return inline.children.isEmpty
            ? _textInlines(inline.text)
            : inline.children;
      }
      return [inline];
    }
    if (inline.children.isNotEmpty) {
      return [
        inline.copyWith(
          children: [for (final child in inline.children) ...visit(child)],
        ),
      ];
    }
    offset = end;
    return [inline];
  }

  final unwrapped = [for (final inline in inlines) ...visit(inline)];
  if (existing.isEmpty) return inlines;
  return _mergeAdjacentInlineStyles(
    _recognizeBareUrls(unwrapped, mode: mode, existingUrls: existing),
  );
}

List<BusyInline> _wrapBareUrlRange(
  List<BusyInline> inlines,
  int start,
  int end,
  String destination,
  Map<String, String> attributes,
) {
  var offset = 0;
  for (var index = 0; index < inlines.length; index++) {
    final inline = inlines[index];
    final inlineEnd = offset + inline.plainText.length;
    if (inline.children.isNotEmpty && start >= offset && end <= inlineEnd) {
      return [
        ...inlines.take(index),
        inline.copyWith(
          children: _wrapBareUrlRange(
            inline.children,
            start - offset,
            end - offset,
            destination,
            attributes,
          ),
        ),
        ...inlines.skip(index + 1),
      ];
    }
    offset = inlineEnd;
  }
  final prefix = _partitionInlinesForReplacement(inlines, start, start);
  final url = _partitionInlinesForReplacement(
    prefix.after,
    end - start,
    end - start,
  );
  // Interior formatting requires an explicit Markdown label. Commit that
  // source form in the live model too, so later label edits have the same
  // destination semantics before and after saving/reopening.
  bool plainUrlText(BusyInline inline) =>
      inline.kind == BusyInlineKind.text && inline.children.every(plainUrlText);
  final bare = url.before.every(plainUrlText);
  return [
    ...prefix.before,
    BusyInline(
      kind: BusyInlineKind.link,
      text: url.before.map((inline) => inline.plainText).join(),
      destination: destination,
      children: url.before,
      attributes: {
        for (final entry in attributes.entries)
          if (entry.key != busyMarkBareUrlAttribute) entry.key: entry.value,
        if (bare) busyMarkBareUrlAttribute: 'true',
        if (attributes.containsKey('href')) 'href': destination,
      },
    ),
    ...url.after,
  ];
}

/// Commit explicit source forms required by surrounding formatting, after
/// reconstruction has merged wrappers. Serialization itself stays read-only.
List<BusyInline> _commitBareUrlSourceForms(
  List<BusyInline> inlines, {
  bool insideFormatting = false,
}) {
  const serializer = BusyMarkMarkdownSerializer();
  return [
    for (var index = 0; index < inlines.length; index++)
      _commitBareUrlSourceForm(
        inlines[index],
        explicit: serializer.bareUrlNeedsExplicitSource(
          inlines[index],
          index + 1 < inlines.length ? inlines[index + 1] : null,
          insideFormatting: insideFormatting,
        ),
        insideFormatting: insideFormatting,
      ),
  ];
}

BusyInline _commitBareUrlSourceForm(
  BusyInline inline, {
  required bool explicit,
  required bool insideFormatting,
}) {
  final children = inline.children.isEmpty
      ? inline.children
      : _commitBareUrlSourceForms(
          inline.children,
          insideFormatting:
              insideFormatting ||
              switch (inline.kind) {
                BusyInlineKind.strong ||
                BusyInlineKind.emphasis ||
                BusyInlineKind.strikethrough ||
                BusyInlineKind.underline => true,
                _ => false,
              },
        );
  if (!explicit && listEquals(children, inline.children)) return inline;
  return inline.copyWith(
    children: children,
    attributes: explicit
        ? {
            for (final entry in inline.attributes.entries)
              if (entry.key != busyMarkBareUrlAttribute) entry.key: entry.value,
          }
        : inline.attributes,
  );
}

/// Existing bare links derive their destination from their current text. Edits
/// and splits may shorten a URL or leave trailing punctuation outside it.
/// Explicit links keep their independently authored destinations.
List<BusyInline> _refreshBareUrlLinks(List<BusyInline> inlines) => [
  for (final inline in inlines)
    if (inline.kind == BusyInlineKind.link &&
        inline.attributes[busyMarkBareUrlAttribute] == 'true')
      ..._recognizeBareUrls(
        inline.children.isEmpty ? _textInlines(inline.text) : inline.children,
        attributes: inline.attributes,
      )
    else if (inline.children.isNotEmpty)
      _refreshBareUrlChildren(inline)
    else
      inline,
];

BusyInline _refreshBareUrlChildren(BusyInline inline) {
  final children = _refreshBareUrlLinks(inline.children);
  if (listEquals(children, inline.children)) return inline;
  return inline.copyWith(children: children);
}

bool _hasModeledHtmlInlines(List<BusyInline> inlines) => inlines.any(
  (inline) =>
      busyMarkHasModeledInlineHtml(inline) ||
      _hasModeledHtmlInlines(inline.children),
);

List<BusyInline> _editModeledInlineTree(
  List<BusyInline> original,
  int start,
  int end,
  List<BusyInline> inserted,
) {
  var offset = 0;
  for (final (index, inline) in original.indexed) {
    final length = inline.plainText.length;
    final localStart = start - offset;
    final localEnd = end - offset;
    if (inline.audio == null &&
        localStart >= 0 &&
        localEnd <= length &&
        (localStart < localEnd || localStart > 0 && localEnd < length)) {
      if (inline.kind == BusyInlineKind.code &&
          busyMarkHasModeledInlineHtml(inline)) {
        final text = inline.text.replaceRange(
          localStart,
          localEnd,
          inserted.map((child) => child.plainText).join(),
        );
        return [
          ...original.take(index),
          if (text.isNotEmpty) inline.copyWith(text: text),
          ...original.skip(index + 1),
        ];
      }
      if (inline.children.isEmpty) break;
      final edited = _editModeledInlineTree(
        inline.children,
        localStart,
        localEnd,
        _withoutInlineContext(inserted, inline),
      );
      return [
        ...original.take(index),
        if (edited.isNotEmpty)
          inline.copyWith(
            text: edited.map((child) => child.plainText).join(),
            children: edited,
          ),
        ...original.skip(index + 1),
      ];
    }
    offset += length;
  }
  final preserved = _partitionInlinesForReplacement(original, start, end);
  return _mergeAdjacentInlineStyles([
    ...preserved.before,
    ...inserted,
    ...preserved.after,
  ]);
}

BusyBlock _blockWithEditedText(
  BusyBlock block,
  String nextText, {
  Iterable<BusyInlineKind> activeInlineKinds = const [],
  bool preserveTextWhitespace = false,
  bool normalizePastedFormatting = false,
  bool leadingAnchorsAfterEdit = false,
  ({int start, int end})? replacedRange,
}) {
  final oldText = block.plainText;
  final audio = busyMarkWysiwygInlineAudio(block.inlines);
  // Adjacent players use the same placeholder. The actual editing range
  // distinguishes removing the first one from removing the second one.
  final knownRange =
      replacedRange != null &&
      replacedRange.start >= 0 &&
      replacedRange.end >= replacedRange.start &&
      replacedRange.end <= oldText.length &&
      replacedRange.start + oldText.length - replacedRange.end <=
          nextText.length &&
      nextText.startsWith(oldText.substring(0, replacedRange.start)) &&
      nextText.endsWith(oldText.substring(replacedRange.end));
  final prefix = knownRange
      ? replacedRange.start
      : _commonPrefixLength(oldText, nextText);
  final suffix = knownRange
      ? oldText.length - replacedRange.end
      : _commonSuffixLength(oldText, nextText, prefix);
  final newEditEnd = nextText.length - suffix;
  final nextRanges = _remapRangesForTextEdit(
    oldText: oldText,
    newText: nextText,
    prefix: prefix,
    suffix: suffix,
    ranges: busyInlineStyleRanges(block.inlines),
  );
  if (oldText.isEmpty && nextText.isNotEmpty) {
    for (final kind in _typingInlineKinds(activeInlineKinds)) {
      nextRanges.add(
        BusyInlineStyleRange(start: 0, end: nextText.length, kind: kind),
      );
    }
  }
  final rebuiltInlines = _inlinesFromStyleRangesWithHardBreaks(
    nextText,
    nextRanges,
  );
  var inlines = audio.isNotEmpty
      ? _editInlineAudioText(
          block.inlines,
          rebuiltInlines,
          nextText,
          prefix,
          oldText.length - suffix,
          newEditEnd,
          audio.keys,
        )
      : _hasModeledHtmlInlines(block.inlines)
      // Style ranges describe the visible formatting, but cannot reconstruct
      // nested semantic wrappers. Keep the original tree around the edit.
      ? _editModeledInlineTree(
          block.inlines,
          prefix,
          oldText.length - suffix,
          busyMarkWysiwygClipboardInlineSlice(
            rebuiltInlines,
            prefix,
            newEditEnd,
          ),
        )
      : _restoreSemanticInlineAnchors(
          originalInlines: block.inlines,
          oldText: oldText,
          newText: nextText,
          rebuiltInlines: rebuiltInlines,
          leadingAnchorsAfterEdit: leadingAnchorsAfterEdit,
        );
  if (normalizePastedFormatting) {
    inlines = _normalizePastedFormatting(inlines, prefix, newEditEnd);
  }
  return block.copyWith(
    inlines: inlines,
    attributes: _attributesForText(
      block.attributes,
      block.kind,
      nextText,
      preserveTextWhitespace: preserveTextWhitespace,
    ),
    preserveRaw: false,
    dirty: true,
  );
}

List<BusyInline> _editInlineAudioText(
  List<BusyInline> original,
  List<BusyInline> rebuilt,
  String text,
  int start,
  int oldEnd,
  int newEnd,
  Iterable<int> audioOffsets,
) {
  final originalSlots = audioOffsets
      .where((i) => start <= i && i < oldEnd)
      .toList();
  final nextSlots = busyMarkInlineAudioPlaceholder
      .allMatches(text, start)
      .takeWhile((match) => match.start < newEnd)
      .map((match) => match.start)
      .toList();
  if (originalSlots.length != nextSlots.length || originalSlots.isEmpty) {
    return _editModeledInlineTree(
      original,
      start,
      oldEnd,
      busyMarkWysiwygClipboardInlineSlice(rebuilt, start, newEnd),
    );
  }

  // An input method can change prose on both sides of an unchanged player
  // in one update. Edit each gap without rebuilding the audio or its fallback.
  var inlines = original;
  var oldRight = oldEnd;
  var newRight = newEnd;
  for (var index = originalSlots.length - 1; index >= 0; index--) {
    final oldLeft = originalSlots[index] + 1;
    final newLeft = nextSlots[index] + 1;
    inlines = _editModeledInlineTree(
      inlines,
      oldLeft,
      oldRight,
      busyMarkWysiwygClipboardInlineSlice(rebuilt, newLeft, newRight),
    );
    oldRight = oldLeft - 1;
    newRight = newLeft - 1;
  }
  return _editModeledInlineTree(
    inlines,
    start,
    oldRight,
    busyMarkWysiwygClipboardInlineSlice(rebuilt, start, newRight),
  );
}

String _normalizeLineEndings(String text) {
  return text.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
}

({int prefix, int suffix, List<Match> breaks}) _paragraphBreakEdit(
  String oldText,
  String newText,
) {
  final prefix = _commonPrefixLength(oldText, newText);
  final suffix = _commonSuffixLength(oldText, newText, prefix);
  return (
    prefix: prefix,
    suffix: suffix,
    breaks: [
      for (final match in '\n'.allMatches(newText))
        if (match.start >= prefix && match.start < newText.length - suffix)
          match,
    ],
  );
}

List<BusyInline> _restoreSemanticInlineAnchors({
  required List<BusyInline> originalInlines,
  required String oldText,
  required String newText,
  required List<BusyInline> rebuiltInlines,
  bool leadingAnchorsAfterEdit = false,
  ({int offset, int length})? insertion,
}) {
  final anchors = busyInlineSemanticAnchors(originalInlines);
  if (anchors.isEmpty) {
    return rebuiltInlines;
  }
  final int prefix;
  final int oldEditEnd;
  final int newEditEnd;
  final int delta;
  if (insertion != null) {
    // Repeated characters (especially existing hard breaks) make a text diff
    // ambiguous. Commands with a known insertion must retain that position.
    prefix = oldEditEnd = insertion.offset;
    newEditEnd = insertion.offset + insertion.length;
    delta = insertion.length;
  } else {
    prefix = _commonPrefixLength(oldText, newText);
    final suffix = _commonSuffixLength(oldText, newText, prefix);
    oldEditEnd = oldText.length - suffix;
    newEditEnd = newText.length - suffix;
    delta = newText.length - oldText.length;
  }
  var result = rebuiltInlines;
  for (final anchor in anchors) {
    final offset = switch (anchor.offset) {
      0 when leadingAnchorsAfterEdit && prefix == 0 => newEditEnd,
      final value when value <= prefix => value,
      final value when value >= oldEditEnd => value + delta,
      _ => newEditEnd,
    }.clamp(0, newText.length).toInt();
    final partition = _partitionInlinesForReplacement(result, offset, offset);
    result = [...partition.before, anchor.inline, ...partition.after];
  }
  // Reinsertion splits enclosing wrappers. Rejoin equivalent adjacent runs so
  // serialization does not emit invalid repeated emphasis delimiters around
  // zero-width objects (and thereby lose their formatting on reparse).
  return _mergeAdjacentInlineStyles(result);
}

BusyBlock _withoutSourceSpan(BusyBlock block, {required bool dirty}) {
  return BusyBlock(
    id: block.id,
    kind: block.kind,
    inlines: block.inlines,
    children: block.children,
    attributes: block.attributes,
    rawSource: block.rawSource,
    preserveRaw: block.preserveRaw,
    isSourceOnly: block.isSourceOnly,
    isGenerated: block.isGenerated,
    isSourceProtected: block.isSourceProtected,
    dirty: dirty,
  );
}

BusyBlock _blockWithCommand(
  BusyBlock block,
  BusyWysiwygBlockCommand command, {
  required String Function() nextId,
}) {
  final kind = blockKindForCommand(command);
  final structured = _blockWithStructureForKind(block, kind, nextId);
  final attributes = {...block.attributes}
    ..remove('ordered')
    ..remove('marker')
    ..remove('task')
    ..remove(busyMarkWritersideAdmonitionAttribute)
    ..remove(busyMarkWritersideAdmonitionSourceFormAttribute)
    ..remove('style')
    ..remove(busyMarkPreserveEmptyParagraphAttribute)
    ..remove(busyMarkTransientTrailingParagraphAttribute);
  if (block.kind == BusyBlockKind.writersideAdmonition) {
    attributes.remove('element');
  }
  if (command == BusyWysiwygBlockCommand.heading1) {
    attributes['level'] = '1';
  } else if (command == BusyWysiwygBlockCommand.heading2) {
    attributes['level'] = '2';
  } else if (command == BusyWysiwygBlockCommand.heading3) {
    attributes['level'] = '3';
  } else if (command == BusyWysiwygBlockCommand.heading4) {
    attributes['level'] = '4';
  } else if (command == BusyWysiwygBlockCommand.heading5) {
    attributes['level'] = '5';
  } else if (command == BusyWysiwygBlockCommand.heading6) {
    attributes['level'] = '6';
  } else {
    attributes
      ..remove('level')
      ..remove('id')
      ..remove('generatedId');
  }
  if (kind == BusyBlockKind.heading) {
    final text = block.plainTextWithFallback.trim();
    attributes['id'] = slugForHeading(text);
    attributes['generatedId'] = 'true';
  }
  if (kind == BusyBlockKind.orderedListItem) {
    attributes['ordered'] = 'true';
    attributes['marker'] = _orderedMarker(block) ?? '1.';
  }
  if (kind == BusyBlockKind.unorderedListItem) {
    attributes['ordered'] = 'false';
    attributes['marker'] = '-';
  }
  if (kind == BusyBlockKind.taskListItem) {
    attributes['ordered'] = 'false';
    attributes['marker'] = '-';
    attributes['task'] = block.attributes['task'] ?? 'false';
  }
  return structured.copyWith(kind: kind, attributes: attributes, dirty: true);
}

BusyBlock _blockWithAdmonitionStyle(
  BusyBlock block,
  BusyAdmonitionStyle style, {
  required String Function() nextId,
}) {
  final semanticElement = block.kind == BusyBlockKind.writersideAdmonition;
  final structured = semanticElement
      ? block
      : _blockWithStructureForKind(block, BusyBlockKind.blockquote, nextId);
  final attributes = {...block.attributes}
    ..remove('ordered')
    ..remove('marker')
    ..remove('task')
    ..remove('level')
    ..remove('id')
    ..remove('generatedId')
    ..remove(busyMarkPreserveEmptyParagraphAttribute)
    ..[busyMarkWritersideAdmonitionAttribute] = 'true'
    ..[busyMarkWritersideAdmonitionSourceFormAttribute] = semanticElement
        ? 'element'
        : 'blockquote'
    ..['style'] = style.name;
  if (semanticElement) {
    attributes['element'] = style.name;
    if (block.attributes['id'] case final id?) attributes['id'] = id;
  } else {
    attributes.remove('element');
  }
  return structured.copyWith(
    kind: semanticElement
        ? BusyBlockKind.writersideAdmonition
        : BusyBlockKind.blockquote,
    attributes: attributes,
    preserveRaw: false,
    dirty: true,
  );
}

BusyBlock _blockWithStructureForKind(
  BusyBlock block,
  BusyBlockKind destinationKind,
  String Function() nextId,
) {
  if (_isListItemKind(block.kind) &&
      destinationKind == BusyBlockKind.blockquote &&
      block.children.isNotEmpty) {
    return block.copyWith(
      inlines: const [],
      children: [
        if (block.inlines.isNotEmpty)
          BusyBlock(
            id: nextId(),
            kind: BusyBlockKind.paragraph,
            inlines: block.inlines,
            dirty: true,
          ),
        ...block.children,
      ],
    );
  }
  if (block.kind == BusyBlockKind.blockquote &&
      _isListItemKind(destinationKind) &&
      block.children.isNotEmpty) {
    final leading = block.children.first;
    if (block.inlines.isEmpty &&
        leading.kind == BusyBlockKind.paragraph &&
        leading.children.isEmpty &&
        !leading.preserveRaw &&
        !leading.isSourceOnly &&
        !leading.isGenerated &&
        !leading.isSourceProtected) {
      return block.copyWith(
        inlines: leading.inlines,
        children: block.children.skip(1).toList(growable: false),
      );
    }
  }
  return block;
}

BusyBlock _moveOrderedListItem(BusyBlock block, BusyBlock? sibling) {
  if (!_isOrderedListBlock(block)) return block;
  final continuesList = sibling != null && _isOrderedListBlock(sibling);
  final owner = continuesList
      ? sibling.attributes['listId']
      : 'list-${block.id}';
  final suffix = continuesList
      ? _orderedMarkerParts(sibling.attributes['marker'])?.suffix ?? '.'
      : '.';
  final number = _orderedMarkerParts(block.attributes['marker'])?.number ?? 1;
  final attributes = {...block.attributes, 'marker': '$number$suffix'}
    ..remove('listId');
  if (owner != null) attributes['listId'] = owner;
  return block.copyWith(attributes: attributes);
}

BusyBlock _numberIndentedListItem(
  BusyBlock block,
  List<BusyBlock> existingSiblings,
) {
  if (!_isOrderedListBlock(block)) {
    return block;
  }
  final previous = existingSiblings.lastOrNull;
  final previousMarker = previous == null || !_isOrderedListBlock(previous)
      ? null
      : _orderedMarkerParts(previous.attributes['marker']);
  final marker = previousMarker == null
      ? '1.'
      : '${previousMarker.number + 1}${previousMarker.suffix}';
  return _withOrderedMarker(block, marker);
}

List<BusyBlock> _normalizeOrderedListMarkers(List<BusyBlock> blocks) {
  var changed = false;
  var nextNumber = 0;
  var suffix = '.';
  BusyBlock? previous;
  final result = <BusyBlock>[];
  for (final block in blocks) {
    var updated = block;
    if (!block.preserveRaw && !block.isSourceProtected) {
      final children = _normalizeOrderedListMarkers(block.children);
      if (!identical(children, block.children)) {
        updated = block.copyWith(children: children);
        changed = true;
      }
    }
    if (updated.preserveRaw || updated.isSourceProtected) {
      nextNumber = 0;
      previous = null;
      suffix = '.';
      result.add(updated);
      continue;
    }
    if (_isOrderedListBlock(updated)) {
      final separate =
          previous != null &&
          busyMarkStartsSeparateOrderedList(previous, updated);
      if (previous == null || separate) {
        final firstMarker = _orderedMarkerParts(updated.attributes['marker']);
        nextNumber = firstMarker?.number ?? 1;
        final proposed = firstMarker?.suffix ?? '.';
        suffix = separate && proposed == suffix
            ? (suffix == '.' ? ')' : '.')
            : proposed;
      }
      previous = updated;
      final marker = '$nextNumber$suffix';
      if (updated.attributes['marker'] != marker ||
          updated.attributes['ordered'] != 'true') {
        updated = _withOrderedMarker(updated, marker);
        changed = true;
      }
      nextNumber += 1;
    } else {
      nextNumber = 0;
      previous = null;
      suffix = '.';
    }
    result.add(updated);
  }
  return changed ? result : blocks;
}

BusyBlock _withOrderedMarker(BusyBlock block, String marker) {
  return block.copyWith(
    attributes: {...block.attributes, 'ordered': 'true', 'marker': marker},
    preserveRaw: false,
    dirty: true,
  );
}

bool _isOrderedListBlock(BusyBlock block) {
  return block.kind == BusyBlockKind.orderedListItem ||
      (block.kind == BusyBlockKind.taskListItem &&
          block.attributes['ordered'] == 'true');
}

String? _orderedMarker(BusyBlock block) {
  if (!_isOrderedListBlock(block)) {
    return null;
  }
  final marker = _orderedMarkerParts(block.attributes['marker']);
  return marker == null ? null : '${marker.number}${marker.suffix}';
}

({int number, String suffix})? _orderedMarkerParts(String? marker) {
  final match = RegExp(r'^(\d+)([.)])$').firstMatch(marker?.trim() ?? '');
  if (match == null) {
    return null;
  }
  final number = int.tryParse(match.group(1) ?? '');
  if (number == null) {
    return null;
  }
  return (number: number, suffix: match.group(2) ?? '.');
}

BusyBlock _blockWithInlineCommand(
  BusyBlock block,
  BusyWysiwygInlineCommand command,
  int selectionStart,
  int selectionEnd, {
  String? destination,
  Map<String, String> linkAttributes = const {},
}) {
  final text = block.plainText;
  final safeStart = selectionStart.clamp(0, text.length).toInt();
  final safeEnd = selectionEnd.clamp(safeStart, text.length).toInt();
  final inlineKind = inlineKindForCommand(command);
  final existingRanges = busyInlineStyleRanges(block.inlines);
  final removeExistingStyle =
      command != BusyWysiwygInlineCommand.link &&
      _selectionCoveredByKind(existingRanges, inlineKind, safeStart, safeEnd);
  final ranges = [
    for (final range in existingRanges)
      ..._preservedRangeParts(
        range,
        removeKind:
            removeExistingStyle || command == BusyWysiwygInlineCommand.link
            ? inlineKind
            : null,
        selectionStart: safeStart,
        selectionEnd: safeEnd,
      ),
    if (!removeExistingStyle)
      BusyInlineStyleRange(
        start: safeStart,
        end: safeEnd,
        kind: inlineKind,
        attributes: command == BusyWysiwygInlineCommand.link
            ? linkAttributes
            : const {},
        destination: command == BusyWysiwygInlineCommand.link
            ? destination
            : null,
      ),
  ];
  final rebuiltInlines = _inlinesFromStyleRangesWithHardBreaks(text, ranges);
  return block.copyWith(
    inlines: _restoreSemanticInlineAnchors(
      originalInlines: block.inlines,
      oldText: text,
      newText: text,
      rebuiltInlines: rebuiltInlines,
    ),
    dirty: true,
  );
}

List<BusyInlineStyleRange> _remapRangesForTextEdit({
  required String oldText,
  required String newText,
  required int prefix,
  required int suffix,
  required List<BusyInlineStyleRange> ranges,
}) {
  if (oldText == newText) {
    return ranges;
  }
  final oldEditStart = prefix;
  final oldEditEnd = oldText.length - suffix;
  final newEditEnd = newText.length - suffix;
  final delta = newText.length - oldText.length;
  final mapped = <BusyInlineStyleRange>[];

  for (final range in ranges) {
    if (range.end < oldEditStart) {
      mapped.add(range);
      continue;
    }
    if (range.start > oldEditEnd) {
      mapped.add(
        BusyInlineStyleRange(
          start: range.start + delta,
          end: range.end + delta,
          kind: range.kind,
          destination: range.destination,
          attributes: range.attributes,
        ),
      );
      continue;
    }

    final insertionTouchesRange =
        oldEditStart == oldEditEnd &&
        range.start <= oldEditStart &&
        range.end >= oldEditStart &&
        (!(range.start == oldEditStart || range.end == oldEditStart) ||
            !range.attributes.containsKey('dir') &&
                !range.attributes.containsKey('id'));
    final overlapsReplacedText =
        oldEditStart < oldEditEnd &&
        range.start < oldEditEnd &&
        range.end > oldEditStart;
    if (!insertionTouchesRange && !overlapsReplacedText) {
      if (range.end <= oldEditStart) {
        mapped.add(range);
      } else {
        mapped.add(
          BusyInlineStyleRange(
            start: range.start + delta,
            end: range.end + delta,
            kind: range.kind,
            destination: range.destination,
            attributes: range.attributes,
          ),
        );
      }
      continue;
    }

    final start = range.start < oldEditStart ? range.start : oldEditStart;
    final end = range.end > oldEditEnd ? range.end + delta : newEditEnd;
    if (end > start) {
      mapped.add(
        BusyInlineStyleRange(
          start: start,
          end: end,
          kind: range.kind,
          destination: range.destination,
          attributes: range.attributes,
        ),
      );
    }
  }
  return mapped;
}

Set<BusyInlineKind> _typingInlineKinds(Iterable<BusyInlineKind> kinds) {
  return {
    for (final kind in kinds)
      if (_isTypingInlineKind(kind)) kind,
  };
}

bool _isTypingInlineKind(BusyInlineKind kind) {
  return switch (kind) {
    BusyInlineKind.strong ||
    BusyInlineKind.emphasis ||
    BusyInlineKind.underline ||
    BusyInlineKind.strikethrough ||
    BusyInlineKind.code ||
    BusyInlineKind.writersideControl ||
    BusyInlineKind.writersidePath ||
    BusyInlineKind.writersideUiPath ||
    BusyInlineKind.writersideShortcut => true,
    _ => false,
  };
}

int _commonPrefixLength(String left, String right) {
  final limit = left.length < right.length ? left.length : right.length;
  var index = 0;
  while (index < limit && left.codeUnitAt(index) == right.codeUnitAt(index)) {
    index++;
  }
  return index;
}

int _commonSuffixLength(String left, String right, int prefixLength) {
  final leftRemaining = left.length - prefixLength;
  final rightRemaining = right.length - prefixLength;
  final limit = leftRemaining < rightRemaining ? leftRemaining : rightRemaining;
  var count = 0;
  while (count < limit &&
      left.codeUnitAt(left.length - count - 1) ==
          right.codeUnitAt(right.length - count - 1)) {
    count++;
  }
  return count;
}

String _incrementOrderedMarker(String? marker, int offset) {
  final match = RegExp(r'^(\d+)([.)])?$').firstMatch(marker?.trim() ?? '');
  if (match == null) {
    return '${offset + 1}.';
  }
  final value = int.tryParse(match.group(1) ?? '') ?? 1;
  final suffix = match.group(2) ?? '.';
  return '${value + offset}$suffix';
}

// The authored Markdown parser retains interpolation tokens for the preview
// resolver. Bind those tokens to the editor's reference representation on
// loading, without changing source, dirty flags, or the preview projection.
BusyDocument busyMarkWysiwygBindMarkdownReferences(BusyDocument document) {
  if (document.mode != MarkdownMode.writersideMarkdown || document.isXmlTopic) {
    return document;
  }
  bool ignores(Map<String, String> attributes, bool inherited) =>
      switch (attributes['ignore-vars']) {
        'true' => true,
        'false' => false,
        _ => inherited,
      };
  List<BusyInline> bind(List<BusyInline> inlines, bool inherited) {
    final result = <BusyInline>[];
    for (final inline in inlines) {
      final ignore = ignores(inline.attributes, inherited);
      if (ignore ||
          {
            BusyInlineKind.code,
            BusyInlineKind.math,
            BusyInlineKind.html,
            BusyInlineKind.writersideVariable,
          }.contains(inline.kind)) {
        result.add(inline);
      } else if (inline.kind == BusyInlineKind.text) {
        final parts = const WritersideEditingAdapter().textInlines(inline.text);
        if (!parts.any((p) => p.kind == BusyInlineKind.writersideVariable)) {
          result.add(inline);
        } else {
          result.addAll(
            parts.map(
              (part) => part.kind == BusyInlineKind.writersideVariable
                  ? part.copyWith(
                      attributes: {...inline.attributes, ...part.attributes},
                    )
                  : inline.copyWith(text: part.text),
            ),
          );
        }
      } else if (inline.children.isNotEmpty) {
        final children = bind(inline.children, ignore);
        result.add(
          listEquals(children, inline.children)
              ? inline
              : inline.copyWith(children: children),
        );
      } else {
        result.add(inline);
      }
    }
    return result;
  }

  BusyBlock visit(BusyBlock block, bool inherited) {
    if (block.isSourceProtected || block.preserveRaw || block.isSourceOnly) {
      return block;
    }
    final ignore = ignores(block.attributes, inherited);
    final inlines =
        {
              BusyBlockKind.paragraph,
              BusyBlockKind.heading,
              BusyBlockKind.unorderedListItem,
              BusyBlockKind.orderedListItem,
              BusyBlockKind.taskListItem,
            }.contains(block.kind) &&
            !WritersideEditingAdapter.titleElements.contains(
              block.attributes['element'],
            )
        ? bind(block.inlines, ignore)
        : block.inlines;
    final children = block.children.map((b) => visit(b, ignore)).toList();
    if (listEquals(inlines, block.inlines) &&
        listEquals(children, block.children)) {
      return block;
    }
    return block.copyWith(
      inlines: inlines,
      children: children,
      dirty: block.dirty,
    );
  }

  final blocks = document.blocks.map((b) => visit(b, false)).toList();
  return listEquals(blocks, document.blocks)
      ? document
      : document.copyWith(blocks: blocks);
}

BusyDocument _ensureEditableDocument(BusyDocument document) {
  if (document.isXmlTopic) return document;
  if (document.isWriterside) {
    // Split only an existing parser-owned container when an explicit editing
    // operation promotes a member to ordinary content. Never join neighbors
    // merely because their kinds happen to agree.
    List<BusyBlock> owners(List<BusyBlock> blocks) {
      final result = <BusyBlock>[];
      for (final block in blocks) {
        final children = owners(block.children);
        if (block.attributes['busymark-list-form'] != 'markdown' ||
            children.every((b) => _isListItemKind(b.kind))) {
          result.add(
            listEquals(children, block.children)
                ? block
                : block.copyWith(children: children),
          );
          continue;
        }
        var first = true;
        final run = <BusyBlock>[];
        void flush() {
          if (run.isEmpty) return;
          result.add(
            BusyBlock(
              id: first ? block.id : 'list-part-${run.first.id}',
              kind: block.kind,
              children: [...run],
              attributes: first
                  ? block.attributes
                  : const {
                      'element': 'list',
                      busyMarkWritersideContainerAttribute: 'true',
                      'busymark-list-form': 'markdown',
                    },
              dirty: true,
            ),
          );
          run.clear();
          first = false;
        }

        for (final child in children) {
          if (_isListItemKind(child.kind)) {
            run.add(child);
          } else {
            flush();
            result.add(child);
          }
        }
        flush();
      }
      return result;
    }

    final normalized = owners(document.blocks);
    if (!listEquals(normalized, document.blocks)) {
      document = document.copyWith(blocks: normalized);
    }
  }
  // Commit source-form changes before notifying listeners, within the edit's
  // existing transaction. Include dirty imported fragments as well as newly
  // reconstructed prose; untouched source-backed blocks retain their source.
  BusyBlock visit(BusyBlock block) {
    final children = block.children.map(visit).toList();
    final inlines = block.dirty && _supportsBareUrlRecognition(block)
        ? _commitBareUrlSourceForms(block.inlines)
        : block.inlines;
    if (listEquals(children, block.children) &&
        listEquals(inlines, block.inlines)) {
      return block;
    }
    return block.copyWith(children: children, inlines: inlines, dirty: true);
  }

  final blocks = document.blocks.map(visit).toList();
  if (!listEquals(blocks, document.blocks)) {
    document = document.copyWith(blocks: blocks);
  }
  // Source whitespace remains in BusyDocument.source. The Markdown parser,
  // rather than the rich editor, owns whether that whitespace creates blocks.
  final hasEditableBlock = document.blocks.any(
    (block) =>
        block.kind != BusyBlockKind.frontMatter &&
        !block.isSourceOnly &&
        !block.isSourceProtected,
  );
  if (!hasEditableBlock) {
    return document.copyWith(
      blocks: [
        ...document.blocks,
        const BusyBlock(
          id: 'empty-paragraph',
          kind: BusyBlockKind.paragraph,
          inlines: [BusyInline(kind: BusyInlineKind.text, text: '')],
        ),
      ],
    );
  }
  final visibleBlocks = document.blocks
      .where(
        (block) =>
            block.kind != BusyBlockKind.frontMatter && !block.isSourceOnly,
      )
      .toList(growable: false);
  if (visibleBlocks.isEmpty ||
      visibleBlocks.last.kind != BusyBlockKind.codeBlock) {
    return document;
  }
  final ids = {for (final block in _flattenBlocks(document.blocks)) block.id};
  var suffix = 0;
  var id = 'trailing-paragraph';
  while (ids.contains(id)) {
    suffix++;
    id = 'trailing-paragraph-$suffix';
  }
  return document.copyWith(
    blocks: [...document.blocks, _transientTrailingParagraph(id)],
  );
}

BusyBlock _transientTrailingParagraph(String id) {
  return BusyBlock(
    id: id,
    kind: BusyBlockKind.paragraph,
    inlines: const [BusyInline(kind: BusyInlineKind.text, text: '')],
    attributes: const {busyMarkTransientTrailingParagraphAttribute: 'true'},
  );
}

Iterable<BusyBlock> _flattenBlocks(Iterable<BusyBlock> blocks) sync* {
  for (final block in blocks) {
    yield block;
    yield* _flattenBlocks(block.children);
  }
}

BusyBlock? _followingSibling(List<BusyBlock> blocks, String blockId) {
  for (var index = 0; index < blocks.length; index++) {
    final block = blocks[index];
    if (block.id == blockId) {
      return index + 1 < blocks.length ? blocks[index + 1] : null;
    }
    final childResult = _followingSibling(block.children, blockId);
    if (childResult != null) {
      return childResult;
    }
  }
  return null;
}

bool _selectionCoveredByKind(
  List<BusyInlineStyleRange> ranges,
  BusyInlineKind kind,
  int start,
  int end,
) {
  if (end <= start) {
    return false;
  }
  var offset = start;
  final matching =
      ranges
          .where(
            (range) =>
                range.kind == kind && range.end > start && range.start < end,
          )
          .toList()
        ..sort((a, b) => a.start.compareTo(b.start));
  for (final range in matching) {
    if (range.start > offset) {
      return false;
    }
    if (range.end > offset) {
      offset = range.end;
    }
    if (offset >= end) {
      return true;
    }
  }
  return false;
}

List<BusyInlineStyleRange> _preservedRangeParts(
  BusyInlineStyleRange range, {
  required BusyInlineKind? removeKind,
  required int selectionStart,
  required int selectionEnd,
}) {
  if (removeKind == null ||
      range.kind != removeKind ||
      range.end <= selectionStart ||
      range.start >= selectionEnd) {
    return [range];
  }
  return [
    if (range.start < selectionStart)
      BusyInlineStyleRange(
        start: range.start,
        end: selectionStart,
        kind: range.kind,
        destination: range.destination,
        attributes: range.attributes,
      ),
    if (range.end > selectionEnd)
      BusyInlineStyleRange(
        start: selectionEnd,
        end: range.end,
        kind: range.kind,
        destination: range.destination,
        attributes: range.attributes,
      ),
  ];
}

List<BusyInline> _inlinesFromStyleRanges(
  String text,
  List<BusyInlineStyleRange> ranges,
) {
  if (text.isEmpty) {
    return const [BusyInline(kind: BusyInlineKind.text, text: '')];
  }
  final normalized = _normalizedStyleRanges(ranges, text.length);
  final boundaries = <int>{0, text.length};
  for (final range in normalized) {
    boundaries
      ..add(range.start)
      ..add(range.end);
  }
  final sortedBoundaries = boundaries.toList()..sort();
  final segments = [
    for (var index = 0; index < sortedBoundaries.length - 1; index++)
      if (sortedBoundaries[index + 1] > sortedBoundaries[index])
        _inlineForSegment(
          text.substring(sortedBoundaries[index], sortedBoundaries[index + 1]),
          _activeStyleRangesForSegment(
            normalized,
            sortedBoundaries[index],
            sortedBoundaries[index + 1],
          ),
        ),
  ];
  return _mergeAdjacentInlineStyles(
    _refreshBareUrlLinks(_mergeAdjacentInlineStyles(segments)),
  );
}

List<BusyInline> _mergeAdjacentInlineStyles(List<BusyInline> inlines) {
  final merged = <BusyInline>[];
  BusyInline? formatting(BusyInline? inline) {
    if (inline?.kind == BusyInlineKind.link && inline!.children.length == 1) {
      inline = inline.children.single;
    }
    return inline?.kind == BusyInlineKind.strong ||
            inline?.kind == BusyInlineKind.emphasis
        ? inline
        : null;
  }

  for (var index = 0; index < inlines.length; index++) {
    final sourceInline = inlines[index];
    var inline = sourceInline.audio != null || sourceInline.children.isEmpty
        ? sourceInline
        : sourceInline.copyWith(
            children: _mergeAdjacentInlineStyles(sourceInline.children),
          );
    if (inline.kind == BusyInlineKind.link) {
      final before = formatting(merged.lastOrNull);
      final after = formatting(
        index + 1 < inlines.length ? inlines[index + 1] : null,
      );
      var children = inline.children;
      while (children.length == 1 &&
          _isMarkdownEmphasis(children.single.kind)) {
        final wrapper = children.single;
        if ((before == null || !_canMergeInlineStyles(before, wrapper)) &&
            (after == null || !_canMergeInlineStyles(wrapper, after))) {
          children = wrapper.children;
          continue;
        }
        // A fully styled label belongs to the adjoining visual run. Lift its
        // wrapper so merging can enclose the intact link in one delimiter pair,
        // including whitespace internal to that run (e.g. "hello [world]").
        inline = wrapper.copyWith(
          text: inline.plainText,
          children: [
            inline.copyWith(
              children: _withoutInlineContext(inline.children, wrapper),
            ),
          ],
        );
        break;
      }
    }
    if (merged.isEmpty || !_canMergeInlineStyles(merged.last, inline)) {
      merged.add(inline);
      continue;
    }
    final previous = merged.removeLast();
    if (inline.kind == BusyInlineKind.text) {
      merged.add(previous.copyWith(text: previous.text + inline.text));
      continue;
    }
    final children = _mergeAdjacentInlineStyles([
      ...previous.children,
      ...inline.children,
    ]);
    merged.add(
      previous.copyWith(
        text: children.map((child) => child.plainText).join(),
        children: children,
      ),
    );
  }
  return merged;
}

bool _canMergeInlineStyles(BusyInline left, BusyInline right) {
  if (left.kind != right.kind ||
      left.destination != right.destination ||
      !mapEquals(left.attributes, right.attributes)) {
    return false;
  }
  if (left.kind == BusyInlineKind.text) {
    return left.children.isEmpty && right.children.isEmpty;
  }
  return left.children.isNotEmpty &&
      right.children.isNotEmpty &&
      switch (left.kind) {
        BusyInlineKind.strong ||
        BusyInlineKind.emphasis ||
        BusyInlineKind.underline ||
        BusyInlineKind.strikethrough ||
        BusyInlineKind.link ||
        BusyInlineKind.writersideControl ||
        BusyInlineKind.writersidePath ||
        BusyInlineKind.writersideUiPath ||
        BusyInlineKind.writersideShortcut => true,
        _ => false,
      };
}

List<BusyInlineStyleRange> _styleRangesForSlice(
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

List<BusyInlineStyleRange> _normalizedStyleRanges(
  List<BusyInlineStyleRange> ranges,
  int textLength,
) {
  return [
    for (final range in ranges)
      if (range.end > range.start)
        BusyInlineStyleRange(
          start: range.start.clamp(0, textLength).toInt(),
          end: range.end.clamp(0, textLength).toInt(),
          kind: range.kind,
          destination: range.destination,
          attributes: range.attributes,
        ),
  ].where((range) => range.end > range.start).toList();
}

List<BusyInlineStyleRange> _activeStyleRangesForSegment(
  List<BusyInlineStyleRange> ranges,
  int start,
  int end,
) {
  final byKind = <BusyInlineKind, BusyInlineStyleRange>{};
  for (final range in ranges) {
    if (range.start <= start && range.end >= end) {
      byKind[range.kind] = range;
    }
  }
  return byKind.values.toList()..sort(_compareStyleRanges);
}

BusyInline _inlineForSegment(String text, List<BusyInlineStyleRange> styles) {
  var inline = BusyInline(kind: BusyInlineKind.text, text: text);
  for (final style in styles.reversed) {
    inline = BusyInline(
      kind: style.kind,
      text: inline.plainText,
      destination: style.destination,
      attributes: style.attributes,
      children:
          style.kind == BusyInlineKind.code ||
              style.kind == BusyInlineKind.image
          ? const []
          : [inline],
    );
  }
  return inline;
}

int _compareStyleRanges(BusyInlineStyleRange a, BusyInlineStyleRange b) {
  // Keep links whole across interior formatting boundaries. Refreshing a
  // bare URL subsequently restores any formatting enclosing its entire text.
  return _stylePriority(a.kind).compareTo(_stylePriority(b.kind));
}

int _stylePriority(BusyInlineKind kind) {
  return switch (kind) {
    BusyInlineKind.link => 0,
    BusyInlineKind.strong => 1,
    BusyInlineKind.emphasis => 2,
    BusyInlineKind.underline => 3,
    BusyInlineKind.strikethrough => 4,
    BusyInlineKind.code => 5,
    BusyInlineKind.image => 6,
    _ => 7,
  };
}
