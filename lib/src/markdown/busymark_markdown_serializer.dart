import 'package:html/dom.dart' as dom;

import '../core/source_span.dart';
import '../markup/writerside_schema.dart';
import '../markup/writerside_document.dart';
import 'writerside_document_parser.dart';
import '../markup/writerside_document_serializer.dart';
import 'dart:convert';
import '../markup/busymark_document.dart';
import '../markup/writerside_editing_adapter.dart';
import 'math_syntax.dart';
import '../markup/markdown_model.dart';
import 'markdown_list_source.dart';
import '../markup/raw_html_policy.dart';
import 'semantic_html_inline.dart';

final _htmlSourceAttributeSpecial = RegExp(r'[|\t\r\n]');

class BusyMarkSerializedInlineFragment {
  const BusyMarkSerializedInlineFragment({
    required this.source,
    required this.sourceOffset,
    this.lineBreakSourceOffsets = const {},
    this.textAtoms = const [],
  });

  final String source;
  final int sourceOffset;
  final Map<BusyMarkInlineLineBreakOffset, int> lineBreakSourceOffsets;
  final List<BusyMarkSerializedTextAtom> textAtoms;
}

class BusyMarkSerializedTextAtom {
  const BusyMarkSerializedTextAtom({
    required this.inlinePath,
    required this.text,
    required this.textStart,
    required this.textEnd,
    required this.sourceStart,
    required this.sourceEnd,
    required this.escaped,
  });

  final List<int> inlinePath;
  final String text;
  final int textStart;
  final int textEnd;
  final int sourceStart;
  final int sourceEnd;
  final bool escaped;
}

class BusyMarkInlineLineBreakOffset {
  const BusyMarkInlineLineBreakOffset({required this.textOffset});

  final int textOffset;
}

/// Reports one callback per complete metadata-producing inline traversal.
///
/// The value is the emitted source length and is useful for deterministic
/// regression checks that traversal work remains proportional to the fragment.
void Function(int emittedCharacters)? debugBusyMarkInlineSerializationTraversal;
void Function(int visitedNodes)? debugBusyMarkInlineSerializationVisitedNodes;

class BusyMarkInlineDelimiter {
  const BusyMarkInlineDelimiter({required this.opening, required this.closing});

  final String opening;
  final String closing;
}

class BusyMarkMarkdownSerializer {
  const BusyMarkMarkdownSerializer();

  /// Formatting delimiters beside literal URL punctuation require an explicit
  /// label. Editing operations must commit that source form in the model so
  /// subsequent label edits agree with saving and reopening.
  bool bareUrlNeedsExplicitSource(
    BusyInline inline,
    BusyInline? following, {
    required bool insideFormatting,
  }) {
    if (!_canEmitBareUrl(inline) || following == null) return false;
    // A following formatting subtree emits its delimiters before the visible
    // suffix. Those delimiters and the suffix's escapes can enter the URL.
    // Use its effective content, including nested wrappers, for the boundary.
    final text = following.plainText;
    if (_urlFormattingKind(following.kind)) {
      return text.isNotEmpty && !RegExp(r'^\s').hasMatch(text);
    }
    if (following.kind != BusyInlineKind.text || text.isEmpty) return false;
    if (_bareUrlLiteralSuffixLength(inline, text) > 0) {
      return insideFormatting;
    }
    // Normal literal escaping is still required (especially for '&copy;').
    // If that source extends the autolink, protect the semantic boundary with
    // an explicit label rather than expose an escape or decode an entity.
    final ranges = busyMarkBareUrlRanges(
      '${inline.plainText}${_escapeInlineText(text)}',
    );
    return ranges.isEmpty ||
        ranges.first.start != 0 ||
        ranges.first.end != inline.plainText.length ||
        ranges.first.destination != inline.destination;
  }

  /// Serializes an inline fragment without document-level trimming or a final
  /// newline. This is also the single entry point for context-sensitive inline
  /// escaping used by clipboard insertion.
  String serializeInlineFragment(
    List<BusyInline> inlines, {
    bool tableCell = false,
    bool atBlockStart = false,
    bool readableHardBreakRuns = true,
  }) {
    final source = _inlineMarkdown(
      inlines,
      tableCell: tableCell,
      atBlockStart: atBlockStart,
      readableHardBreakRuns: readableHardBreakRuns,
    );
    return tableCell ? source.replaceAll('|', r'\|') : source;
  }

  /// Serializes [inlines] without altering their semantic adjacency and maps
  /// a plain-text boundary to its resulting source offset.
  BusyMarkSerializedInlineFragment serializeInlineFragmentAtTextOffset(
    List<BusyInline> inlines, {
    required int textOffset,
    bool tableCell = false,
    bool atBlockStart = false,
    bool readableHardBreakRuns = true,
    Map<BusyInlineKind, BusyMarkInlineDelimiter> delimiterOverrides = const {},
  }) {
    return serializeInlineFragmentWithOffsets(
      inlines,
      textOffset: textOffset,
      tableCell: tableCell,
      atBlockStart: atBlockStart,
      readableHardBreakRuns: readableHardBreakRuns,
      delimiterOverrides: delimiterOverrides,
    );
  }

  BusyMarkSerializedInlineFragment serializeInlineFragmentWithOffsets(
    List<BusyInline> inlines, {
    required int textOffset,
    Iterable<BusyMarkInlineLineBreakOffset> lineBreakOffsets = const [],
    bool tableCell = false,
    bool atBlockStart = false,
    bool readableHardBreakRuns = true,
    Map<BusyInlineKind, BusyMarkInlineDelimiter> delimiterOverrides = const {},
  }) {
    final requestedOffsets = <int>{textOffset};
    final lineBreaksByBoundary = <int, List<BusyMarkInlineLineBreakOffset>>{};
    for (final lineBreak in lineBreakOffsets) {
      final boundary = lineBreak.textOffset + 1;
      requestedOffsets.add(boundary);
      lineBreaksByBoundary.putIfAbsent(boundary, () => []).add(lineBreak);
    }
    final metrics = _InlineTraversalMetrics();
    var result = _inlineMarkdownAtTextOffsets(
      inlines,
      textOffsets: requestedOffsets,
      tableCell: tableCell,
      atBlockStart: atBlockStart,
      readableHardBreakRuns: readableHardBreakRuns,
      delimiterOverrides: delimiterOverrides,
      metrics: metrics,
    );
    if (tableCell) {
      result = _escapeTablePipesWithOffsets(result);
    }
    final mappedLineBreaks = <BusyMarkInlineLineBreakOffset, int>{};
    for (final entry in lineBreaksByBoundary.entries) {
      final sourceOffset = result.lineBreakSourceOffsets[entry.key];
      if (sourceOffset == null) continue;
      for (final lineBreak in entry.value) {
        mappedLineBreaks[lineBreak] = sourceOffset;
      }
    }
    debugBusyMarkInlineSerializationTraversal?.call(result.source.length);
    debugBusyMarkInlineSerializationVisitedNodes?.call(metrics.visitedNodes);
    return BusyMarkSerializedInlineFragment(
      source: result.source,
      sourceOffset: result.sourceOffsets[textOffset] ?? result.source.length,
      lineBreakSourceOffsets: Map.unmodifiable(mappedLineBreaks),
      textAtoms: List.unmodifiable(result.textAtoms),
    );
  }

  _InlineSerialization _escapeTablePipesWithOffsets(
    _InlineSerialization serialization,
  ) {
    final requested = <int>{
      ...serialization.sourceOffsets.values,
      ...serialization.lineBreakSourceOffsets.values,
      for (final atom in serialization.textAtoms) ...[
        atom.sourceStart,
        atom.sourceEnd,
      ],
    };
    final translated = <int, int>{};
    final source = StringBuffer();
    for (var index = 0; index <= serialization.source.length; index++) {
      if (requested.contains(index)) translated[index] = source.length;
      if (index == serialization.source.length) break;
      final character = serialization.source[index];
      if (character == '|') source.write(r'\');
      source.write(character);
    }
    return _InlineSerialization(
      source: source.toString(),
      sourceOffsets: {
        for (final entry in serialization.sourceOffsets.entries)
          entry.key: translated[entry.value]!,
      },
      lineBreakSourceOffsets: {
        for (final entry in serialization.lineBreakSourceOffsets.entries)
          entry.key: translated[entry.value]!,
      },
      textAtoms: [
        for (final atom in serialization.textAtoms)
          BusyMarkSerializedTextAtom(
            inlinePath: atom.inlinePath,
            text: atom.text,
            textStart: atom.textStart,
            textEnd: atom.textEnd,
            sourceStart: translated[atom.sourceStart]!,
            sourceEnd: translated[atom.sourceEnd]!,
            escaped:
                atom.escaped ||
                translated[atom.sourceEnd]! - translated[atom.sourceStart]! !=
                    atom.sourceEnd - atom.sourceStart,
          ),
      ],
    );
  }

  String serialize(BusyDocument document) {
    final patched = _serializeByPatchingSource(document);
    if (patched != null) {
      return patched;
    }
    final chunks = <String>[];
    if (document.rawFrontMatter != null &&
        document.rawFrontMatter!.trim().isNotEmpty) {
      chunks.add(document.rawFrontMatter!.trimRight());
    }
    for (final block in document.blocks) {
      if (!_isSourceBackedBlock(block)) {
        continue;
      }
      if (_isPreservedEmptyParagraph(block)) {
        chunks.add('');
        continue;
      }
      final source = serializeBlock(block);
      final preserveWhitespace = _requiresTextWhitespacePreservation(block);
      if (source.trim().isNotEmpty ||
          (preserveWhitespace && source.isNotEmpty)) {
        chunks.add(preserveWhitespace ? source : source.trimRight());
      }
    }
    return _joinDocumentChunks(chunks);
  }

  String serializeBlock(BusyBlock block) {
    if ((block.isSourceProtected || !_hasDirtyContent(block)) &&
        block.rawSource != null) {
      return block.rawSource!;
    }
    if (block.attributes['busymark-property-edits'] != null &&
        block.rawSource != null &&
        !(block.attributes['busymark-list-form'] == 'markdown' &&
            block.children.any(_hasDirtyContent))) {
      final preserved = _propertyOnlySource(block);
      if (preserved != null) return preserved;
    }
    if (block.kind != BusyBlockKind.math &&
        {'p', 'code-block', 'img'}.contains(block.attributes['element']) &&
        block.rawSource?.trimLeft().startsWith('<') == true &&
        !busyMarkIsWritersideContainer(block)) {
      return const WritersideEditingAdapter().serializeMarkdownElement(
        block,
        serializeBlock,
      );
    }
    if (busyMarkIsWritersideContainer(block)) {
      if (block.attributes['busymark-list-form'] == 'markdown') {
        final attributes = WritersideEditingAdapter.sourceAttributes(block);
        final content = StringBuffer();
        for (final (i, child) in block.children.indexed) {
          content.write(serializeBlock(child));
          if (i + 1 < block.children.length) {
            final gap = child.attributes['busymark-native-trailing-gap'];
            content.write(gap?.contains('\n') == true ? gap : '\n');
          }
        }
        return attributes.isEmpty
            ? content.toString()
            : '$content\n\n{${attributes.entries.map((a) => '${a.key}="${_attribute(a.value)}"').join(' ')}}';
      }
      if (block.attributes['busymark-definition-form'] == 'markdown') {
        final attrs = WritersideEditingAdapter.sourceAttributes(block);
        final prefix = attrs.isEmpty
            ? ''
            : '{${attrs.entries.map((e) => '${e.key}="${WritersideEditingAdapter.escape(e.value)}"').join(' ')}}\n';
        return prefix +
            block.children
                .map(
                  (item) =>
                      '${item.plainText}\n: ${item.children.map(serializeBlock).join('\n\n').replaceAll('\n', '\n  ')}',
                )
                .join('\n\n');
      }
      return const WritersideEditingAdapter().serializeMarkdownElement(
        block,
        serializeBlock,
      );
    }
    if ({
      'include',
      'video',
      'show-structure',
    }.contains(block.attributes['element'])) {
      return const WritersideEditingAdapter().serializeMarkdownElement(
        block,
        serializeBlock,
      );
    }
    return switch (block.kind) {
      BusyBlockKind.heading => _heading(block),
      BusyBlockKind.paragraph => _withBlockAttributes(
        block,
        _inlineMarkdown(
          block.inlines,
          atBlockStart: true,
          readableHardBreakRuns: true,
        ),
      ),
      BusyBlockKind.math => _mathBlock(block),
      BusyBlockKind.codeBlock => _codeBlock(block),
      BusyBlockKind.unorderedListItem => _listItem(
        block,
        block.attributes['marker'] ?? '-',
      ),
      BusyBlockKind.orderedListItem => _listItem(
        block,
        block.attributes['marker'] ?? '1.',
      ),
      BusyBlockKind.taskListItem => _listItem(
        block,
        block.attributes['ordered'] == 'true'
            ? block.attributes['marker'] ?? '1.'
            : block.attributes['marker'] ?? '-',
        contentPrefix: '[${block.attributes['task'] == 'true' ? 'x' : ' '}]',
      ),
      BusyBlockKind.blockquote => _blockquote(block),
      BusyBlockKind.thematicBreak => '---',
      BusyBlockKind.image => _image(block),
      BusyBlockKind.video => block.rawSource ?? _inlineMarkdown(block.inlines),
      BusyBlockKind.audio => block.audio?.rawSource ?? block.rawSource ?? '',
      BusyBlockKind.table => _withBlockAttributes(block, _table(block)),
      BusyBlockKind.writersideAdmonition => _writersideAdmonition(block),
      BusyBlockKind.writersideTabs ||
      BusyBlockKind.writersideProcedure ||
      BusyBlockKind.writersideRawXml ||
      BusyBlockKind.htmlBlock ||
      BusyBlockKind.unknown ||
      BusyBlockKind.frontMatter =>
        block.rawSource ?? _inlineMarkdown(block.inlines),
    };
  }

  /// Publish native list attributes at their authored boundaries. Ancestor
  /// dirtiness alone must not serialize a loose list or its nested items.
  String? _nativeListPropertySource(BusyDocument document) {
    final source = document.source;
    if (source == null) return null;
    final roots = document.blocks.where(_isSourceBackedBlock).toList();
    if (roots.any((b) => b.sourceSpan == null) ||
        _sourceOutsideSpansHasContent(
          source,
          roots.map((b) => b.sourceSpan!).toList(),
        )) {
      return null;
    }
    final edits = <({int start, int end, String value, int depth})>[];
    var found = false;
    int? offset(BusyBlock block, int local) {
      final encoded = block.attributes['busymark-native-source-map'];
      if (encoded == null) return null;
      final lines = jsonDecode(encoded) as List<dynamic>;
      final segment = lines.where((p) => (p[0] as int) <= local).lastOrNull;
      return segment == null
          ? null
          : (segment[1] as int) + local - (segment[0] as int);
    }

    bool visit(BusyBlock block, int depth) {
      if (!_hasDirtyContent(block)) return true;
      final properties =
          block.attributes['busymark-list-form'] == 'markdown' &&
          block.attributes.containsKey('busymark-property-edits');
      if (block.dirty || properties) {
        final members = block.attributes['busymark-native-members'];
        if (members == null ||
            members != jsonEncode(block.children.map((b) => b.id).toList()) ||
            block.attributes['busymark-native-inline-state'] !=
                nativeMarkdownInlineState(block.inlines) ||
            !properties &&
                block.attributes['busymark-native-attribute-state'] !=
                    nativeMarkdownAttributeState(block.attributes)) {
          return false;
        }
      }
      if (properties) {
        found = true;
        final old = block.rawSource;
        final changed = old == null ? null : _propertyOnlySource(block);
        if (old == null || changed == null) return false;
        var start = 0;
        while (start < old.length &&
            start < changed.length &&
            old.codeUnitAt(start) == changed.codeUnitAt(start)) {
          start++;
        }
        var suffix = 0;
        while (suffix < old.length - start &&
            suffix < changed.length - start &&
            old.codeUnitAt(old.length - suffix - 1) ==
                changed.codeUnitAt(changed.length - suffix - 1)) {
          suffix++;
        }
        final first = offset(block, start);
        final last = offset(block, old.length - suffix);
        if (first == null ||
            last == null ||
            first > last ||
            last > source.length) {
          return false;
        }
        final base = block.sourceSpan?.startOffset;
        if (base == null) return false;
        final prefix = source.substring(
          source.lastIndexOf('\n', base == 0 ? 0 : base - 1) + 1,
          base,
        );
        var value = changed.substring(start, changed.length - suffix);
        if (RegExp(r'^[ \t>]*$').hasMatch(prefix) && prefix.isNotEmpty) {
          value = value.replaceAllMapped(
            prefix.contains('>') ? RegExp(r'\n') : RegExp(r'\n(?=[^\r\n])'),
            (_) => '\n$prefix',
          );
        }
        edits.add((start: first, end: last, value: value, depth: depth));
      }
      return block.children.every((b) => visit(b, depth + 1));
    }

    if (!document.blocks.every((b) => visit(b, 0)) || !found) return null;
    edits.sort((a, b) {
      final position = a.start.compareTo(b.start);
      return position != 0 ? position : b.depth.compareTo(a.depth);
    });
    final result = StringBuffer();
    var cursor = 0;
    for (final edit in edits) {
      if (edit.start < cursor) return null;
      result
        ..write(source.substring(cursor, edit.start))
        ..write(edit.value);
      cursor = edit.end;
    }
    return '$result${source.substring(cursor)}';
  }

  String? _serializeByPatchingSource(BusyDocument document) {
    final source = document.source;
    if (source == null) {
      return null;
    }
    final listProperties = _nativeListPropertySource(document);
    if (listProperties != null) return listProperties;
    final dirtyBlocks = [
      for (final block in document.blocks)
        if (_isSourceBackedBlock(block) &&
            !block.isSourceProtected &&
            _hasDirtyContent(block))
          block,
    ];
    if (dirtyBlocks.isEmpty) {
      return source;
    }
    if (dirtyBlocks.any((block) => _isListKind(block.kind))) {
      return null;
    }
    if (dirtyBlocks.any((block) => block.sourceSpan == null)) {
      return null;
    }
    if (dirtyBlocks.any(
      (block) =>
          _isPreservedEmptyParagraph(block) ||
          block.sourceSpan!.startOffset == block.sourceSpan!.endOffset,
    )) {
      return null;
    }
    final spannedBlocks = [
      for (final block in document.blocks)
        if (_isSourceBackedBlock(block) && block.sourceSpan != null) block,
    ];
    if (spannedBlocks.length !=
        document.blocks.where(_isSourceBackedBlock).length) {
      return null;
    }
    if (_sourceOutsideSpansHasContent(
      source,
      spannedBlocks.map((block) => block.sourceSpan!).toList(),
    )) {
      return null;
    }
    final sorted = [...dirtyBlocks]
      ..sort(
        (left, right) => left.sourceSpan!.startOffset.compareTo(
          right.sourceSpan!.startOffset,
        ),
      );
    for (var index = 1; index < sorted.length; index++) {
      if (sorted[index].sourceSpan!.startOffset <
          sorted[index - 1].sourceSpan!.endOffset) {
        return null;
      }
    }
    final buffer = StringBuffer();
    var offset = 0;
    for (final block in sorted) {
      final span = block.sourceSpan!;
      if (span.startOffset < offset ||
          span.endOffset > source.length ||
          span.startOffset > source.length) {
        return null;
      }
      buffer
        ..write(source.substring(offset, span.startOffset))
        ..write(
          _requiresTextWhitespacePreservation(block)
              ? serializeBlock(block)
              : serializeBlock(block).trimRight(),
        );
      offset = span.endOffset;
    }
    buffer.write(source.substring(offset));
    return buffer.toString();
  }

  bool _sourceOutsideSpansHasContent(String source, List<SourceSpan> spans) {
    final sorted = [...spans]
      ..sort((left, right) => left.startOffset.compareTo(right.startOffset));
    var offset = 0;
    for (final span in sorted) {
      if (span.startOffset < offset || span.endOffset > source.length) {
        return true;
      }
      if (source.substring(offset, span.startOffset).trim().isNotEmpty) {
        return true;
      }
      offset = span.endOffset;
    }
    return source.substring(offset).trim().isNotEmpty;
  }

  String _heading(BusyBlock block) {
    final level =
        int.tryParse(block.attributes['level'] ?? '')?.clamp(1, 6) ?? 1;
    final text = _inlineMarkdown(block.inlines);
    final id = block.attributes['id'];
    final generated = block.attributes['generatedId'] != 'false';
    final authored = WritersideEditingAdapter.sourceAttributes(block);
    final attributes = <String>[
      if (id != null && id.isNotEmpty && !generated) 'id="${_attribute(id)}"',
      if (block.attributes[busyMarkWritersideCollapsibleAttribute]
          case final value?)
        'collapsible="${_attribute(value)}"',
      if (block.attributes[busyMarkWritersideDefaultStateAttribute]
          case final state? when state.trim().isNotEmpty)
        'default-state="${_attribute(state)}"',
      for (final entry in authored.entries)
        if (!{
              'id',
              busyMarkWritersideCollapsibleAttribute,
              busyMarkWritersideDefaultStateAttribute,
              busyMarkPreserveTextWhitespaceAttribute,
            }.contains(entry.key) &&
            !entry.key.startsWith('busymark-'))
          '${entry.key}="${_attribute(entry.value)}"',
    ];
    final suffix = attributes.isEmpty ? '' : ' {${attributes.join(' ')}}';
    return '${'#' * level} $text$suffix';
  }

  String _codeBlock(BusyBlock block) {
    final language = block.attributes['language'] ?? '';
    final text = block.plainText;
    if (block.attributes[busyMarkWritersideCodeBlockSourceFormAttribute] ==
        busyMarkWritersideCodeBlockElementSourceForm) {
      final attributes = <String>[
        if (language.trim().isNotEmpty)
          'lang="${_xmlAttribute(language.trim())}"',
        for (final entry in block.attributes.entries)
          if (_writersideCodeBlockXmlAttribute(entry.key) &&
              entry.value.trim().isNotEmpty)
            '${entry.key}="${_xmlAttribute(entry.value)}"',
      ];
      final opening =
          '<code-block${attributes.isEmpty ? '' : ' ${attributes.join(' ')}'}';
      if (text.isEmpty && (block.attributes['src']?.isNotEmpty ?? false)) {
        return '$opening/>';
      }
      return '$opening>\n${busyMarkEncodeXmlMathText(text)}\n</code-block>';
    }
    final delimiter = language.contains('`') ? '~' : '`';
    final fence = delimiter * _delimiterLength(text, delimiter, minimum: 3);
    final infoSeparator = language.startsWith(delimiter) ? ' ' : '';
    final source = '$fence$infoSeparator$language\n$text\n$fence';
    return _withBlockAttributes(block, source);
  }

  String? _propertyOnlySource(BusyBlock block) {
    var source = block.rawSource!.trimRight();
    final edits =
        jsonDecode(block.attributes['busymark-property-edits']!)
            as Map<String, dynamic>;
    if (edits.isEmpty) return block.rawSource!;
    if (block.attributes.containsKey('element') &&
        source.trimLeft().startsWith('<')) {
      final authored = const WritersideDocumentParser().parseMarkdown(
        filePath: '',
        source: block.rawSource!,
        markdown: BusyDocument(
          filePath: '',
          mode: MarkdownMode.writersideMarkdown,
          blocks: [
            BusyBlock(
              id: 'property-source',
              kind: BusyBlockKind.writersideRawXml,
              rawSource: block.rawSource,
              sourceSpan: SourceSpan.entireFile('', block.rawSource!),
            ),
          ],
        ),
      );
      final original = authored.nodes
          .whereType<WritersideElementNode>()
          .firstOrNull;
      if (original == null) return null;
      final attributes = {...original.attributes};
      for (final edit in edits.entries) {
        final name = edit.key == 'language' ? 'lang' : edit.key;
        if (edit.value == null || edit.value == '') {
          attributes.remove(name);
        } else {
          attributes[name] = edit.value as String;
        }
      }
      return const WritersideDocumentSerializer().serialize(
        authored.copyWith(
          nodes: [
            for (final node in authored.nodes)
              identical(node, original)
                  ? original.copyWith(attributes: attributes)
                  : node,
          ],
        ),
      );
    }
    final authored = block.attributes['busymark-writerside-source-attributes'];
    final hasLanguageOverride =
        block.kind == BusyBlockKind.codeBlock &&
        authored != null &&
        (jsonDecode(authored) as Map<String, dynamic>).containsKey('lang');
    if (block.kind == BusyBlockKind.codeBlock &&
        edits.containsKey('language') &&
        !hasLanguageOverride) {
      final opening = RegExp(r'^(\s*)(`{3,}|~{3,})[^\r\n]*').firstMatch(source);
      final language = edits['language'] as String? ?? '';
      if (opening == null ||
          language.contains('`') ||
          language.contains('\n')) {
        return null;
      }
      source = source.replaceRange(
        0,
        opening.end,
        '${opening[1]}${opening[2]}$language',
      );
    }
    final suffix = authored == null
        ? null
        : RegExp(
            r'\{(?:\s*[\w:.-]+\s*=\s*"[^"]*"\s*)+\}\s*$',
          ).firstMatch(source);
    var attributes = suffix == null
        ? ''
        : source.substring(suffix.start + 1, source.lastIndexOf('}'));
    for (final edit in edits.entries) {
      if (edit.key == 'language' && !hasLanguageOverride) continue;
      final name = edit.key == 'language' ? 'lang' : edit.key;
      final pattern = RegExp(
        '(?:^|\\s+)${RegExp.escape(name)}\\s*=\\s*"[^"]*"',
      );
      final value = edit.value as String?;
      final replacement = value == null || value.isEmpty
          ? ''
          : '$name="${_attribute(value)}"';
      if (pattern.hasMatch(attributes)) {
        attributes = attributes.replaceFirstMapped(
          pattern,
          (m) =>
              '${m[0]!.startsWith(' ') && replacement.isNotEmpty ? ' ' : ''}$replacement',
        );
      } else if (replacement.isNotEmpty) {
        attributes = '${attributes.trimRight()} $replacement';
      }
    }
    final ending = attributes.trim().isEmpty ? '' : '{${attributes.trim()}}';
    if (suffix != null) {
      if (block.kind == BusyBlockKind.blockquote ||
          block.attributes['busymark-list-form'] == 'markdown') {
        final content = source.substring(0, suffix.start).trimRight();
        final newline =
            block.attributes['busymark-property-line-ending'] ?? '\n';
        return ending.isEmpty ? content : '$content$newline$newline$ending';
      }
      return source
          .replaceRange(suffix.start, source.length, ending)
          .trimRight();
    }
    if (ending.isEmpty) return source;
    return '$source${block.kind == BusyBlockKind.image
        ? ''
        : block.kind == BusyBlockKind.blockquote || block.attributes['busymark-list-form'] == 'markdown'
        ? '${block.attributes['busymark-property-line-ending'] ?? '\n'}${block.attributes['busymark-property-line-ending'] ?? '\n'}'
        : block.kind == BusyBlockKind.heading
        ? ' '
        : block.attributes['busymark-property-line-ending'] ?? '\n'}$ending';
  }

  String _withBlockAttributes(BusyBlock block, String source) {
    final authored = block.attributes['busymark-writerside-source-attributes'];
    final original = authored == null
        ? const <String, dynamic>{}
        : jsonDecode(authored) as Map<String, dynamic>;
    final tag = WritersideEditingAdapter.tagForBlock(block);
    final attributes = WritersideEditingAdapter.sourceAttributes(block)
      ..removeWhere(
        (k, v) =>
            !WritersideSchema.preservedAttributesFor(tag).contains(k) &&
            !original.containsKey(k),
      );
    if (attributes.isEmpty) return source;
    return '$source\n{${attributes.entries.map((e) => '${e.key}="${_attribute(e.value)}"').join(' ')}}';
  }

  bool _writersideCodeBlockXmlAttribute(String key) =>
      !{
        'element',
        'lang',
        'language',
        'editorBlockId',
        busyMarkWritersideCodeBlockSourceFormAttribute,
      }.contains(key) &&
      !key.startsWith('busymark-');

  String _xmlAttribute(String value) => busyMarkEncodeXmlMathText(
    value,
  ).replaceAll('"', '&quot;').replaceAll("'", '&apos;');

  String _attribute(String value) => value
      .replaceAll('&', '&amp;')
      .replaceAll('"', '&quot;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');

  String _mathBlock(BusyBlock block) {
    final expression =
        block.attributes[busyMarkMathExpressionAttribute] ?? block.plainText;
    final form = busyMathSourceFormFromName(
      block.attributes[busyMarkMathSourceFormAttribute],
    );
    return switch (form) {
      BusyMathSourceForm.mathFence => '```math\n$expression\n```',
      BusyMathSourceForm.writersideTexFence => '```tex\n$expression\n```',
      BusyMathSourceForm.writersideTexElement =>
        '<code-block lang="tex">\n${busyMarkEncodeXmlMathText(expression)}\n</code-block>',
      BusyMathSourceForm.writersideElement => '<math>$expression</math>',
      BusyMathSourceForm.doubleDollarDisplay ||
      BusyMathSourceForm.dollarInline ||
      BusyMathSourceForm.githubDollarBacktick => '\$\$\n$expression\n\$\$',
    };
  }

  String _listItem(BusyBlock block, String marker, {String? contentPrefix}) {
    final text = _inlineMarkdown(
      block.inlines,
      atBlockStart: true,
      readableHardBreakRuns: true,
    );
    final content = [
      if (contentPrefix != null) contentPrefix,
      if (text.isNotEmpty) text,
    ].join(' ');
    final indentation = marker.length + 1;
    final children = <({BusyBlock block, String source})>[
      for (final child in block.children)
        if (serializeBlock(child) case final source
            when source.trim().isNotEmpty ||
                (_requiresTextWhitespacePreservation(child) &&
                    source.isNotEmpty))
          (block: child, source: source),
    ];
    if (content.isEmpty && children.isNotEmpty) {
      final first = children.removeAt(0).source.split('\n');
      final source = StringBuffer('$marker ${first.first}');
      for (final line in first.skip(1)) {
        source
          ..write('\n')
          ..write(line.isEmpty ? '' : '${' ' * indentation}$line');
      }
      for (final child in children) {
        source.write(
          child.block.kind == BusyBlockKind.paragraph ? '\n\n' : '\n',
        );
        source.write(_indentBlock(child.source, indentation));
      }
      return source.toString();
    }
    // The pinned Markdown checkbox syntax requires whitespace after ']'.
    // Without it an empty editable task reparses as an ordinary list item.
    final line = contentPrefix != null && text.isEmpty
        ? '$marker $contentPrefix '
        : content.isEmpty
        ? marker
        : '$marker $content';
    if (children.isEmpty) return line;
    final source = StringBuffer(line);
    for (final child in children) {
      final nested = child.source;
      source.write(child.block.kind == BusyBlockKind.paragraph ? '\n\n' : '\n');
      source.write(_indentBlock(nested, indentation));
    }
    return source.toString();
  }

  String _indentBlock(String source, int width) {
    final indentation = ' ' * width;
    return source
        .split('\n')
        .map((line) => line.isEmpty ? line : '$indentation$line')
        .join('\n');
  }

  bool _isListKind(BusyBlockKind kind) {
    return kind == BusyBlockKind.unorderedListItem ||
        kind == BusyBlockKind.orderedListItem ||
        kind == BusyBlockKind.taskListItem;
  }

  bool _isSourceBackedBlock(BusyBlock block) {
    return block.kind != BusyBlockKind.frontMatter &&
        !block.isGenerated &&
        !_isTransientTrailingParagraph(block);
  }

  bool _isTransientTrailingParagraph(BusyBlock block) {
    return block.kind == BusyBlockKind.paragraph &&
        block.plainText.isEmpty &&
        block.attributes[busyMarkTransientTrailingParagraphAttribute] == 'true';
  }

  bool _isPreservedEmptyParagraph(BusyBlock block) {
    return block.kind == BusyBlockKind.paragraph &&
        block.plainText.isEmpty &&
        block.attributes[busyMarkPreserveEmptyParagraphAttribute] == 'true';
  }

  String _joinDocumentChunks(List<String> chunks) {
    if (chunks.isEmpty) {
      return '';
    }
    // Empty chunks are intentional WYSIWYG paragraphs. Each contributes one
    // source line in addition to normal Markdown block separation.
    final firstContentIndex = chunks.indexWhere((chunk) => chunk.isNotEmpty);
    if (firstContentIndex == -1) {
      return chunks.length <= 1 ? '' : '\n' * (chunks.length - 1);
    }
    final buffer = StringBuffer()
      ..write('\n' * firstContentIndex)
      ..write(chunks[firstContentIndex]);
    var emptyParagraphs = 0;
    for (final chunk in chunks.skip(firstContentIndex + 1)) {
      if (chunk.isEmpty) {
        emptyParagraphs += 1;
        continue;
      }
      buffer
        ..write('\n' * (2 + emptyParagraphs))
        ..write(chunk);
      emptyParagraphs = 0;
    }
    buffer.write('\n' * (1 + emptyParagraphs));
    return buffer.toString();
  }

  bool _hasDirtyContent(BusyBlock block) {
    return block.dirty || block.children.any(_hasDirtyContent);
  }

  bool _requiresTextWhitespacePreservation(BusyBlock block) {
    return block.attributes[busyMarkPreserveTextWhitespaceAttribute] ==
            'true' ||
        block.kind == BusyBlockKind.taskListItem &&
            block.inlines.every(
              (inline) =>
                  inline.kind == BusyInlineKind.text &&
                  inline.text.isEmpty &&
                  inline.children.isEmpty,
            ) ||
        block.children.any(_requiresTextWhitespacePreservation);
  }

  String _blockquote(BusyBlock block) {
    final text = block.children.isEmpty
        ? _inlineMarkdown(block.inlines, readableHardBreakRuns: true)
        : block.children.map(serializeBlock).join('\n\n');
    final quote = text
        .split('\n')
        .map((line) => line.isEmpty ? '>' : '> $line')
        .join('\n');
    if (block.attributes[busyMarkWritersideAdmonitionAttribute] != 'true') {
      return quote;
    }
    final style =
        busyAdmonitionStyleFromName(block.attributes['style']) ??
        BusyAdmonitionStyle.tip;
    final attributes = WritersideEditingAdapter.sourceAttributes(block);
    attributes.remove('style');
    if (style != BusyAdmonitionStyle.tip) attributes['style'] = style.name;
    if (attributes.isEmpty) return quote;
    final attribute =
        '{${attributes.entries.map((e) => '${e.key}="${_attribute(e.value)}"').join(' ')}}';
    final separator = attributes.keys.any((name) => name != 'style')
        ? '\n\n'
        : '\n';
    return quote.isEmpty ? attribute : '$quote$separator$attribute';
  }

  String _withInlineReferenceAttributes(BusyInline inline, String source) {
    if (inline.attributes['busymark-writerside-attributes'] != 'true') {
      return source;
    }
    final tag = inline.kind == BusyInlineKind.image
        ? 'img'
        : inline.kind == BusyInlineKind.link
        ? 'a'
        : null;
    if (tag == null) return source;
    final attrs = inline.attributes.entries.where(
      (entry) =>
          !{'src', 'href', 'alt', 'title'}.contains(entry.key) &&
          WritersideSchema.preservedAttributesFor(tag).contains(entry.key),
    );
    final attributes = [
      ...attrs,
      if (inline.attributes['busymark-ignored-href'] case final href?)
        MapEntry('href', href),
    ].map((e) => '${e.key}="${_attribute(e.value)}"').join(' ');
    return attributes.isEmpty ? source : '$source{$attributes}';
  }

  String _image(BusyBlock block) {
    final original = _inlineMarkdown(block.inlines);
    final attributes = WritersideEditingAdapter.sourceAttributes(block)
      ..removeWhere(
        (key, value) => {'src', 'alt', 'title', 'href'}.contains(key),
      );
    final inlineAttributes = <String, String>{};
    void collect(BusyInline inline) {
      if (inline.kind == BusyInlineKind.image &&
          (inline.attributes['busymark-writerside-attributes'] == 'true' ||
              semanticHtmlInlineElement(inline) != null)) {
        inlineAttributes.addAll(inline.attributes);
      }
      for (final child in inline.children) {
        collect(child);
      }
    }

    for (final inline in block.inlines) {
      collect(inline);
    }
    attributes.removeWhere((key, value) => inlineAttributes[key] == value);
    if (attributes.isEmpty) return original;
    return '$original{${attributes.entries.map((e) => '${e.key}="${_attribute(e.value)}"').join(' ')}}';
  }

  String _table(BusyBlock block) {
    if (block.children.isEmpty) {
      return block.rawSource ?? '';
    }
    final rows = block.children;
    final header = rows.first.children.map(_tableCellMarkdown).toList();
    final body = rows.skip(1);
    final buffer = StringBuffer()
      ..writeln('| ${header.join(' | ')} |')
      ..writeln(
        '| ${[for (var column = 0; column < header.length; column++) _tableColumnDelimiter(block, column)].join(' | ')} |',
      );
    for (final row in body) {
      buffer.writeln('| ${row.children.map(_tableCellMarkdown).join(' | ')} |');
    }
    return buffer.toString().trimRight();
  }

  String _tableColumnDelimiter(BusyBlock table, int column) {
    final alignment = table.children
        .where((row) => column < row.children.length)
        .map(
          (row) => busyTableAlignmentFromAttribute(
            row.children[column].attributes['align'],
          ),
        )
        .firstWhere(
          (value) => value != BusyTableAlignment.unspecified,
          orElse: () => BusyTableAlignment.unspecified,
        );
    return switch (alignment) {
      BusyTableAlignment.unspecified => '---',
      BusyTableAlignment.left => ':---',
      BusyTableAlignment.center => ':---:',
      BusyTableAlignment.right => '---:',
    };
  }

  String _tableCellMarkdown(BusyBlock cell) {
    return serializeInlineFragment(
      cell.inlines,
      tableCell: true,
      readableHardBreakRuns: false,
    );
  }

  String _writersideAdmonition(BusyBlock block) {
    if (!_hasDirtyContent(block) && block.rawSource != null) {
      return block.rawSource!;
    }
    final style =
        busyAdmonitionStyleFromName(
          block.attributes['style'] ?? block.attributes['element'],
        ) ??
        BusyAdmonitionStyle.note;
    final attributes = block.attributes.entries
        .where(
          (entry) =>
              entry.key != 'element' &&
              entry.key != 'style' &&
              entry.key != busyMarkWritersideAdmonitionAttribute &&
              entry.key != busyMarkWritersideAdmonitionSourceFormAttribute,
        )
        .map((entry) => '${entry.key}="${_escapeXmlAttribute(entry.value)}"')
        .join(' ');
    final opening = attributes.isEmpty
        ? '<${style.name}>'
        : '<${style.name} $attributes>';
    final content = block.children.isEmpty
        ? _inlineMarkdown(block.inlines)
        : block.children.map(serializeBlock).join('\n\n');
    return '$opening$content</${style.name}>';
  }

  String _escapeXmlAttribute(String value) {
    return value
        .replaceAll('&', '&amp;')
        .replaceAll('"', '&quot;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;');
  }

  String _semanticInlineOpening(BusyInline inline) {
    final attributes = inline.attributes.entries
        .where((e) => !e.key.startsWith('xml-'))
        .map((e) => ' ${e.key}="${_escapeXmlAttribute(e.value)}"')
        .join();
    return '<${busyMarkSemanticInlineTag(inline.kind)}$attributes>';
  }

  _InlineSerialization _inlineMarkdownAtTextOffsets(
    List<BusyInline> inlines, {
    required Set<int> textOffsets,
    required bool tableCell,
    required bool atBlockStart,
    required bool readableHardBreakRuns,
    required Map<BusyInlineKind, BusyMarkInlineDelimiter> delimiterOverrides,
    required _InlineTraversalMetrics metrics,
    List<int> pathPrefix = const [],
    int textBase = 0,
    bool bareUrlText = false,
    bool formattedUrlLabel = false,
    bool insideFormatting = false,
    bool insideLinkLabel = false,
    bool insideHtmlWrapper = false,
  }) {
    final totalTextLength = inlines.fold<int>(
      0,
      (length, inline) => length + inline.plainText.length,
    );
    final targets = {
      for (final offset in textOffsets)
        offset.clamp(0, totalTextLength).toInt(),
    };
    final buffer = StringBuffer();
    var consumedText = 0;
    final sourceOffsets = <int, int>{};
    final lineBreakSourceOffsets = <int, int>{};
    final textAtoms = <BusyMarkSerializedTextAtom>[];
    var nextAtBlockStart = atBlockStart;
    final sortedTargets = targets.toList()..sort();
    var targetCursor = 0;
    BusyInline? literalUrl;
    var literalSuffix = '';
    for (var index = 0; index < inlines.length; index++) {
      final inline = inlines[index];
      metrics.visitedNodes += 1;
      if (inline.kind == BusyInlineKind.hardBreak) {
        literalUrl = null;
        literalSuffix = '';
        var runEnd = index + 1;
        while (runEnd < inlines.length &&
            inlines[runEnd].kind == BusyInlineKind.hardBreak) {
          runEnd += 1;
        }
        final run = inlines.sublist(index, runEnd);
        metrics.visitedNodes += run.length - 1;
        final runTextLength = run.fold<int>(
          0,
          (length, item) => length + item.plainText.length,
        );
        final runSerialization = _serializeHardBreakRun(
          count: run.length,
          startsBlock: buffer.isEmpty,
          hasFollowingContent: runEnd < inlines.length,
          tableCell: tableCell,
          nextAtBlockStart: nextAtBlockStart,
          readableHardBreakRuns: readableHardBreakRuns,
        );
        var breakIndex = 0;
        var breakTextEnd = run.first.plainText.length;
        while (targetCursor < sortedTargets.length &&
            sortedTargets[targetCursor] <= consumedText + runTextLength) {
          final target = sortedTargets[targetCursor++];
          if (target == consumedText) {
            sourceOffsets[target] = buffer.length;
          } else if (target <= consumedText + runTextLength) {
            final localTarget = target - consumedText;
            while (breakIndex + 1 < run.length && localTarget > breakTextEnd) {
              breakIndex += 1;
              breakTextEnd += run[breakIndex].plainText.length;
            }
            sourceOffsets[target] =
                buffer.length +
                runSerialization.boundarySourceOffsets[breakIndex];
            final lineBreakSourceOffset =
                runSerialization.lineBreakSourceOffsets[breakIndex];
            if (localTarget == breakTextEnd && lineBreakSourceOffset != null) {
              lineBreakSourceOffsets[target] =
                  buffer.length + lineBreakSourceOffset;
            }
          }
        }
        buffer.write(runSerialization.source);
        var runTextStart = textBase + consumedText;
        var runSourceStart = buffer.length - runSerialization.source.length;
        for (var runIndex = 0; runIndex < run.length; runIndex++) {
          final runText = run[runIndex].plainText;
          final runSourceEnd =
              buffer.length -
              runSerialization.source.length +
              runSerialization.boundarySourceOffsets[runIndex];
          textAtoms.add(
            BusyMarkSerializedTextAtom(
              inlinePath: [...pathPrefix, index + runIndex],
              text: runText,
              textStart: runTextStart,
              textEnd: runTextStart + runText.length,
              sourceStart: runSourceStart,
              sourceEnd: runSourceEnd,
              escaped: true,
            ),
          );
          runTextStart += runText.length;
          runSourceStart = runSourceEnd;
        }
        consumedText += runTextLength;
        nextAtBlockStart = runSerialization.source.endsWith('\n');
        index = runEnd - 1;
        continue;
      }
      final length = inline.plainText.length;
      final localOffsets = <int>{};
      while (targetCursor < sortedTargets.length &&
          sortedTargets[targetCursor] <= consumedText + length) {
        localOffsets.add(sortedTargets[targetCursor++] - consumedText);
      }
      // Literal escapes may parse into several adjacent text nodes. Carry
      // the URL boundary across them so reopening does not change escaping.
      final suffix = inline.kind == BusyInlineKind.text
          ? '$literalSuffix${inline.text}'
          : '';
      final suffixPrefixLength =
          !insideFormatting &&
              inline.kind == BusyInlineKind.text &&
              literalUrl != null
          ? _bareUrlLiteralSuffixLength(literalUrl, suffix)
          : 0;
      final literalPrefixLength = (suffixPrefixLength - literalSuffix.length)
          .clamp(0, inline.text.length)
          .toInt();
      final angleEntityOffset =
          suffixPrefixLength > 0 && suffix[suffixPrefixLength - 1] == '<'
          ? suffixPrefixLength - literalSuffix.length
          : -1;
      final result = _inlineAtTextOffsets(
        inline,
        textOffsets: localOffsets,
        tableCell: tableCell,
        atBlockStart: nextAtBlockStart,
        readableHardBreakRuns: readableHardBreakRuns,
        followedByLink:
            index + 1 < inlines.length &&
            inlines[index + 1].kind == BusyInlineKind.link &&
            !_canEmitBareUrl(inlines[index + 1]),
        delimiterOverrides: delimiterOverrides,
        metrics: metrics,
        inlinePath: [...pathPrefix, index],
        textBase: textBase + consumedText,
        bareUrlText: bareUrlText,
        literalPrefixLength: literalPrefixLength,
        forceExplicitBareUrl: bareUrlNeedsExplicitSource(
          inline,
          index + 1 < inlines.length ? inlines[index + 1] : null,
          insideFormatting: insideFormatting,
        ),
        formattedUrlLabel: formattedUrlLabel,
        insideFormatting: insideFormatting,
        insideLinkLabel: insideLinkLabel,
        insideHtmlWrapper: insideHtmlWrapper,
        entityOffsets: {
          // Keep the boundary '<' literal without forming HTML or an angle
          // autolink. The following reference also keeps this literal slice
          // distinct from decoded raw HTML in the AST adapter.
          if (angleEntityOffset >= 0 && angleEntityOffset < inline.text.length)
            angleEntityOffset,
          // A plain URL has not acquired link semantics yet. Source history
          // reparses Markdown, so encode its initial character to prevent an
          // autolink from consuming literal escapes or recognizing it early.
          if (!bareUrlText &&
              !insideLinkLabel &&
              inline.kind == BusyInlineKind.text)
            for (final range in busyMarkBareUrlRanges(inline.text)) range.start,
          // A reference beside formatting makes it a punctuation boundary
          // while retaining the displayed URL character.
          if (formattedUrlLabel &&
              inline.kind == BusyInlineKind.text &&
              inline.text.isNotEmpty) ...{
            // A URL inside label formatting would start after its opening
            // delimiter. Encode its first character so the autolink grammar
            // cannot consume the label's closing delimiters and link target.
            if (insideFormatting)
              for (final range in busyMarkBareUrlRanges(inline.text))
                range.start,
            if (index > 0 && _urlFormattingKind(inlines[index - 1].kind)) 0,
            if (index + 1 < inlines.length &&
                _urlFormattingKind(inlines[index + 1].kind))
              inline.text.length - (inline.text.runes.last > 0xffff ? 2 : 1),
          },
        },
      );
      if (inline.kind == BusyInlineKind.text) {
        if (suffixPrefixLength > 0 && !suffix.contains(RegExp(r'\s'))) {
          literalSuffix = suffix;
        } else {
          literalUrl = null;
          literalSuffix = '';
        }
      } else {
        literalUrl = inline;
        literalSuffix = '';
      }
      for (final entry in result.sourceOffsets.entries) {
        sourceOffsets.putIfAbsent(
          consumedText + entry.key,
          () => buffer.length + entry.value,
        );
      }
      for (final entry in result.lineBreakSourceOffsets.entries) {
        lineBreakSourceOffsets[consumedText + entry.key] =
            buffer.length + entry.value;
      }
      for (final atom in result.textAtoms) {
        textAtoms.add(
          BusyMarkSerializedTextAtom(
            inlinePath: atom.inlinePath,
            text: atom.text,
            textStart: atom.textStart,
            textEnd: atom.textEnd,
            sourceStart: buffer.length + atom.sourceStart,
            sourceEnd: buffer.length + atom.sourceEnd,
            escaped: atom.escaped,
          ),
        );
      }
      buffer.write(result.source);
      consumedText += length;
      if (result.source.isNotEmpty) {
        nextAtBlockStart = result.source.endsWith('\n');
      }
    }
    return _InlineSerialization(
      source: buffer.toString(),
      sourceOffsets: {
        for (final target in targets)
          target: sourceOffsets[target] ?? buffer.length,
      },
      lineBreakSourceOffsets: lineBreakSourceOffsets,
      textAtoms: textAtoms,
    );
  }

  _InlineSerialization _semanticHtmlInline(
    BusyInline inline,
    dom.Element root,
    Set<int> offsets,
    List<int> path,
    int textBase, {
    required bool atBlockStart,
  }) {
    final output = StringBuffer();
    final sourceOffsets = <int, int>{};
    final breaks = <int, int>{};
    final atoms = <BusyMarkSerializedTextAtom>[];
    var consumed = 0;

    void emit(BusyInline value, List<int> inlinePath, [dom.Element? wrapper]) {
      if (value.audio case final audio?) {
        sourceOffsets[consumed] = output.length;
        output.write(audio.rawSource);
        sourceOffsets[++consumed] = output.length;
        return;
      }
      final tag = busyMarkInlineHtmlTag(value);
      final element = wrapper ?? (tag == null ? null : dom.Element.tag(tag));
      if (element != null && tag != null) {
        if (wrapper == null) {
          element.attributes.addAll(busyMarkInlineHtmlAttributes(value, tag));
        }
        final reference = switch (value.kind) {
          BusyInlineKind.link => 'href',
          BusyInlineKind.image => 'src',
          _ => null,
        };
        if (value.kind == BusyInlineKind.image) {
          element.attributes['alt'] = value.text;
        }
        final destination = value.destination;
        if (reference != null &&
            destination != null &&
            isSafeHtmlUrlAttribute(tag, reference, destination)) {
          element.attributes[reference] = destination;
        }
      }
      final closing =
          element == null || voidHtmlTags.contains(element.localName)
          ? ''
          : '</${element.localName}>';
      final start = output.length;
      if (element != null) {
        final shell = element.outerHtml;
        output.write(
          shell
              .substring(0, shell.length - closing.length)
              .replaceAllMapped(
                _htmlSourceAttributeSpecial,
                (match) => '&#${match[0]!.codeUnitAt(0)};',
              ),
        );
      }
      if (element != null && closing.isEmpty) {
        if (value.kind == BusyInlineKind.hardBreak) {
          breaks[consumed + value.plainText.length] = start;
        }
        consumed += value.plainText.length;
      } else if (value.children.isNotEmpty) {
        for (var i = 0; i < value.children.length; i++) {
          emit(value.children[i], [...inlinePath, i]);
        }
      } else {
        for (final rune in value.text.runes) {
          final char = String.fromCharCode(rune);
          final start = output.length;
          // Raw HTML spans are still scanned for Markdown inline delimiters.
          // Encode those delimiters (including table pipes) at the text leaf.
          final encoded = '&<>"*_~`[]!|\\\$\t\r\n'.contains(char)
              ? '&#$rune;'
              : char;
          output.write(encoded);
          if (offsets.contains(consumed)) sourceOffsets[consumed] = start;
          if (offsets.contains(consumed + char.length)) {
            sourceOffsets[consumed + char.length] = output.length;
          }
          atoms.add(
            BusyMarkSerializedTextAtom(
              inlinePath: inlinePath,
              text: char,
              textStart: textBase + consumed,
              textEnd: textBase + consumed + char.length,
              sourceStart: start,
              sourceEnd: output.length,
              escaped: char != encoded,
            ),
          );
          consumed += char.length;
        }
      }
      output.write(closing);
    }

    // A single void tag on its own line starts a CommonMark HTML block.
    // A transparent span keeps the same inline node in paragraph grammar.
    final guard = atBlockStart && voidHtmlTags.contains(root.localName);
    if (guard) output.write('<span>');
    emit(inline, path, root);
    if (guard) output.write('</span>');
    final length = inline.plainText.length;
    return _InlineSerialization(
      source: output.toString(),
      sourceOffsets: {
        for (final offset in offsets)
          offset: offset <= 0
              ? 0
              : offset >= length
              ? output.length
              : sourceOffsets[offset] ?? output.length,
      },
      textAtoms: atoms,
      lineBreakSourceOffsets: breaks,
    );
  }

  _InlineSerialization _inlineAtTextOffsets(
    BusyInline inline, {
    required Set<int> textOffsets,
    required bool tableCell,
    required bool atBlockStart,
    required bool readableHardBreakRuns,
    required bool followedByLink,
    required Map<BusyInlineKind, BusyMarkInlineDelimiter> delimiterOverrides,
    required _InlineTraversalMetrics metrics,
    required List<int> inlinePath,
    required int textBase,
    required bool bareUrlText,
    required int literalPrefixLength,
    required bool forceExplicitBareUrl,
    required bool formattedUrlLabel,
    required bool insideFormatting,
    required bool insideLinkLabel,
    required bool insideHtmlWrapper,
    required Set<int> entityOffsets,
  }) {
    if (inline.audio case final audio?) {
      final source = audio.rawSource;
      return _InlineSerialization(
        source: source,
        sourceOffsets: {
          for (final target in textOffsets)
            target: target <= 0 ? 0 : source.length,
        },
      );
    }
    final writersideReference =
        inline.attributes['busymark-writerside-attributes'] == 'true' ||
        {'a', 'img'}.contains(inline.attributes['xml-name']?.split(':').last);
    if ((writersideReference ? null : semanticHtmlInlineElement(inline))
        case final element?) {
      return _semanticHtmlInline(
        inline,
        element,
        textOffsets,
        inlinePath,
        textBase,
        atBlockStart: atBlockStart && !tableCell,
      );
    }
    final bareUrl = _canEmitBareUrl(inline) && !forceExplicitBareUrl;
    final formattedLinkLabel =
        inline.kind == BusyInlineKind.link &&
        !bareUrl &&
        !inline.children.every(_isPlainUrlText) &&
        (inline.attributes[busyMarkBareUrlAttribute] == 'true' ||
            busyMarkBareUrlRanges(
              inline.plainText,
            ).any((range) => range.start == 0));
    final rawText = bareUrlText || bareUrl;
    final linkOpeningLength = bareUrl ? 0 : 1;
    final length = inline.plainText.length;
    final targets = {
      for (final offset in textOffsets) offset.clamp(0, length).toInt(),
    };
    final childReadableHardBreakRuns = inline.kind == BusyInlineKind.underline
        ? false
        : readableHardBreakRuns;
    final childResult = inline.children.isEmpty
        ? null
        : _inlineMarkdownAtTextOffsets(
            inline.children,
            textOffsets: targets,
            tableCell: tableCell,
            atBlockStart: false,
            readableHardBreakRuns: childReadableHardBreakRuns,
            delimiterOverrides: delimiterOverrides,
            metrics: metrics,
            pathPrefix: inlinePath,
            textBase: textBase,
            bareUrlText: rawText,
            formattedUrlLabel: formattedUrlLabel || formattedLinkLabel,
            insideFormatting:
                insideFormatting || _urlFormattingKind(inline.kind),
            insideLinkLabel:
                insideLinkLabel || inline.kind == BusyInlineKind.link,
            insideHtmlWrapper:
                insideHtmlWrapper || inline.kind == BusyInlineKind.underline,
          );
    final children = inline.children.isEmpty
        ? rawText
              ? inline.text
              : _escapeInlineText(inline.text, atBlockStart: atBlockStart)
        : childResult!.source;
    final delimiter = delimiterOverrides[inline.kind];
    final nativeSource = switch (inline.kind) {
      BusyInlineKind.text =>
        rawText
            ? inline.text
            : _escapeInlineText(
                inline.text,
                atBlockStart: atBlockStart,
                escapeTrailingBang: followedByLink,
                literalPrefixLength: literalPrefixLength,
                entityOffsets: entityOffsets,
              ),
      BusyInlineKind.math => _mathInline(inline),
      BusyInlineKind.strong =>
        '${delimiter?.opening ?? '**'}$children${delimiter?.closing ?? '**'}',
      BusyInlineKind.emphasis =>
        '${delimiter?.opening ?? '*'}$children${delimiter?.closing ?? '*'}',
      BusyInlineKind.underline =>
        '${delimiter?.opening ?? '<u>'}$children${delimiter?.closing ?? '</u>'}',
      BusyInlineKind.strikethrough =>
        '${delimiter?.opening ?? '~~'}$children${delimiter?.closing ?? '~~'}',
      BusyInlineKind.code =>
        insideHtmlWrapper || (tableCell && _tableCodeNeedsHtml(inline.text))
            ? _htmlCodeSpan(inline.text)
            : _codeSpan(inline.text),
      BusyInlineKind.link =>
        bareUrl
            ? children
            : '[${children.isEmpty ? inline.text : children}](${_linkTarget(inline)})',
      BusyInlineKind.image =>
        '![${_escapeInlineText(inline.text)}](${_linkTarget(inline)})',
      BusyInlineKind.audio => inline.audio?.rawSource ?? '',
      BusyInlineKind.softBreak => ' ',
      BusyInlineKind.hardBreak => '  \n',
      BusyInlineKind.writersideVariable => '%${inline.text}%',
      BusyInlineKind.writersideControl ||
      BusyInlineKind.writersidePath ||
      BusyInlineKind.writersideUiPath ||
      BusyInlineKind.writersideShortcut =>
        tableCell
            ? WritersideEditingAdapter.serializeInlineElement(
                inline,
              ).replaceAll('|', '&#124;')
            : WritersideEditingAdapter.serializeInlineElement(inline),
      BusyInlineKind.html || BusyInlineKind.unknown => inline.text,
    };
    final source =
        {'a', 'img'}.contains(inline.attributes['xml-name']?.split(':').last)
        ? WritersideEditingAdapter.serializeInlineElement(inline)
        : _withInlineReferenceAttributes(inline, nativeSource);
    final escapedTextOffsets = rawText
        ? {for (final target in targets) target: target}
        : inline.kind == BusyInlineKind.text
        ? _escapedInlineTextOffsets(
            inline.text,
            targets,
            atBlockStart: atBlockStart,
            escapeTrailingBang: followedByLink,
            literalPrefixLength: literalPrefixLength,
            entityOffsets: entityOffsets,
          )
        : const <int, int>{};
    final openingLength =
        delimiter?.opening.length ??
        switch (inline.kind) {
          BusyInlineKind.strong || BusyInlineKind.strikethrough => 2,
          BusyInlineKind.underline => 3,
          BusyInlineKind.emphasis => 1,
          BusyInlineKind.writersideControl ||
          BusyInlineKind.writersidePath ||
          BusyInlineKind.writersideUiPath ||
          BusyInlineKind.writersideShortcut => _semanticInlineOpening(
            inline,
          ).length,
          _ => 0,
        };
    // Semantic children are serialized as XML, including their formatting.
    // Use the existing XML text/source mapping for offsets inside that markup.
    const semanticPrefix = '<topic id="offset" title="Offset"><p>';
    final semanticDocument =
        targets.any((t) => t > 0 && t < length) &&
            busyMarkIsSemanticInline(inline.kind) &&
            inline.children.any((child) => child.kind != BusyInlineKind.text)
        ? const WritersideEditingAdapter().parseXml(
            filePath: '',
            source: '$semanticPrefix$source</p></topic>',
          )
        : null;
    int semanticOffset(int target) => semanticDocument == null
        ? openingLength +
              WritersideEditingAdapter.escape(
                inline.plainText.substring(0, target),
              ).replaceAll('|', tableCell ? '&#124;' : '|').length
        : const WritersideEditingAdapter().xmlTextSourceOffset(
                semanticDocument,
                semanticDocument.blocks.first.children.single,
                target,
                endBoundary: false,
              )! -
              semanticPrefix.length;
    final sourceOffsets = <int, int>{};
    for (final target in targets) {
      sourceOffsets[target] = target == 0
          ? 0
          : target == length
          ? source.length
          : switch (inline.kind) {
              BusyInlineKind.text => escapedTextOffsets[target]!,
              BusyInlineKind.strong ||
              BusyInlineKind.emphasis ||
              BusyInlineKind.underline ||
              BusyInlineKind.strikethrough =>
                openingLength + (childResult?.sourceOffsets[target] ?? 0),
              BusyInlineKind.writersideControl ||
              BusyInlineKind.writersidePath ||
              BusyInlineKind.writersideUiPath ||
              BusyInlineKind.writersideShortcut => semanticOffset(target),
              BusyInlineKind.link =>
                linkOpeningLength +
                    (childResult?.sourceOffsets[target] ??
                        (bareUrl ? target : 0)),
              _ => source.length,
            };
    }
    final lineBreakSourceOffsets = <int, int>{};
    if (inline.kind == BusyInlineKind.text) {
      for (final target in targets) {
        if (target > 0 && inline.text.codeUnitAt(target - 1) == 0x0a) {
          lineBreakSourceOffsets[target] = sourceOffsets[target]! - 1;
        }
      }
    } else if (childResult != null) {
      final childOpeningLength = inline.kind == BusyInlineKind.link
          ? linkOpeningLength
          : openingLength;
      for (final entry in childResult.lineBreakSourceOffsets.entries) {
        lineBreakSourceOffsets[entry.key] = childOpeningLength + entry.value;
      }
    }
    final textAtoms = <BusyMarkSerializedTextAtom>[];
    if (inline.kind == BusyInlineKind.text ||
        (inline.kind == BusyInlineKind.link && inline.children.isEmpty) ||
        inline.kind == BusyInlineKind.image) {
      final value = inline.text;
      final prefix = switch (inline.kind) {
        BusyInlineKind.link => linkOpeningLength,
        BusyInlineKind.image => 2,
        _ => 0,
      };
      final escapedOffsets = rawText
          ? {for (var index = 0; index <= value.length; index++) index: index}
          : _escapedInlineTextOffsets(
              value,
              {for (var index = 0; index <= value.length; index++) index},
              atBlockStart: inline.kind == BusyInlineKind.text && atBlockStart,
              escapeTrailingBang:
                  inline.kind == BusyInlineKind.text && followedByLink,
              literalPrefixLength: inline.kind == BusyInlineKind.text
                  ? literalPrefixLength
                  : 0,
              entityOffsets: inline.kind == BusyInlineKind.text
                  ? entityOffsets
                  : const {},
            );
      var offset = 0;
      for (final rune in value.runes) {
        final width = rune > 0xffff ? 2 : 1;
        final sourceStart = prefix + escapedOffsets[offset]!;
        final sourceEnd = prefix + escapedOffsets[offset + width]!;
        textAtoms.add(
          BusyMarkSerializedTextAtom(
            inlinePath: inlinePath,
            text: value.substring(offset, offset + width),
            textStart: textBase + offset,
            textEnd: textBase + offset + width,
            sourceStart: sourceStart,
            sourceEnd: sourceEnd,
            escaped: sourceEnd - sourceStart != width,
          ),
        );
        offset += width;
      }
    } else if (childResult != null) {
      final prefix = inline.kind == BusyInlineKind.link
          ? linkOpeningLength
          : openingLength;
      for (final atom in childResult.textAtoms) {
        textAtoms.add(
          BusyMarkSerializedTextAtom(
            inlinePath: atom.inlinePath,
            text: atom.text,
            textStart: atom.textStart,
            textEnd: atom.textEnd,
            sourceStart: prefix + atom.sourceStart,
            sourceEnd: prefix + atom.sourceEnd,
            escaped: atom.escaped,
          ),
        );
      }
    } else if (inline.kind == BusyInlineKind.softBreak) {
      textAtoms.add(
        BusyMarkSerializedTextAtom(
          inlinePath: inlinePath,
          text: inline.text,
          textStart: textBase,
          textEnd: textBase + inline.text.length,
          sourceStart: 0,
          sourceEnd: source.length,
          escaped: inline.text != source,
        ),
      );
    }
    return _InlineSerialization(
      source: source,
      sourceOffsets: sourceOffsets,
      lineBreakSourceOffsets: lineBreakSourceOffsets,
      textAtoms: textAtoms,
    );
  }

  _HardBreakRunSerialization _serializeHardBreakRun({
    required int count,
    required bool startsBlock,
    required bool hasFollowingContent,
    required bool tableCell,
    required bool nextAtBlockStart,
    required bool readableHardBreakRuns,
  }) {
    if (count == 1 && readableHardBreakRuns && !tableCell) {
      return const _HardBreakRunSerialization(
        source: '  \n',
        boundarySourceOffsets: [3],
        lineBreakSourceOffsets: [2],
      );
    }
    if (!readableHardBreakRuns || tableCell) {
      return _HardBreakRunSerialization(
        source: List.filled(count, '<br>').join(),
        boundarySourceOffsets: [
          for (var index = 1; index <= count; index++) 4 * index,
        ],
        lineBreakSourceOffsets: List<int?>.filled(count, null),
      );
    }
    final buffer = StringBuffer();
    if (!startsBlock && !nextAtBlockStart) buffer.write('\n');
    final boundarySourceOffsets = <int>[];
    final lineBreakSourceOffsets = <int?>[];
    for (var index = 0; index < count; index++) {
      buffer.write('<br>');
      // The semantic boundary is after the tag. A following newline only
      // lays out the readable source and must not move the editing caret.
      boundarySourceOffsets.add(buffer.length);
      final hasNext = index + 1 < count;
      final emitsLayoutBreak = startsBlock
          ? index > 0 && (hasNext || hasFollowingContent)
          : hasNext || hasFollowingContent;
      if (emitsLayoutBreak) {
        lineBreakSourceOffsets.add(buffer.length);
        buffer.write('\n');
      } else {
        lineBreakSourceOffsets.add(null);
      }
    }
    return _HardBreakRunSerialization(
      source: buffer.toString(),
      boundarySourceOffsets: boundarySourceOffsets,
      lineBreakSourceOffsets: lineBreakSourceOffsets,
    );
  }

  Map<int, int> _escapedInlineTextOffsets(
    String value,
    Set<int> offsets, {
    required bool atBlockStart,
    required bool escapeTrailingBang,
    int literalPrefixLength = 0,
    Set<int> entityOffsets = const {},
  }) {
    final blockMarkerOffsets = _blockMarkerEscapeOffsets(
      value,
      atBlockStart: atBlockStart,
    );
    final targets = offsets.toList()..sort();
    final result = <int, int>{};
    var sourceOffset = 0;
    var targetIndex = 0;
    for (var index = 0; index <= value.length; index++) {
      while (targetIndex < targets.length && targets[targetIndex] == index) {
        result[targets[targetIndex]] = sourceOffset;
        targetIndex += 1;
      }
      if (index == value.length) break;
      if (entityOffsets.contains(index)) {
        final rune = value.substring(index).runes.first;
        sourceOffset += '&#$rune;'.length;
        if (rune > 0xffff) {
          index++;
          if (targetIndex < targets.length && targets[targetIndex] == index) {
            result[targets[targetIndex++]] = sourceOffset;
          }
        }
        continue;
      }
      final unit = value.codeUnitAt(index);
      if (index >= literalPrefixLength &&
          (_inlineSyntaxCharacters.contains(unit) ||
              (unit == 0x7b &&
                  RegExp(
                        r'''\{\s*[\w:.-]+\s*=\s*(?:"[^"\n]*"|'[^'\n]*')''',
                      ).matchAsPrefix(value, index) !=
                      null) ||
              (escapeTrailingBang &&
                  unit == 0x21 &&
                  index == value.length - 1) ||
              blockMarkerOffsets.contains(index))) {
        sourceOffset += 1;
      }
      sourceOffset += 1;
    }
    return result;
  }

  String _inlineMarkdown(
    List<BusyInline> inlines, {
    bool tableCell = false,
    bool atBlockStart = false,
    bool readableHardBreakRuns = false,
  }) {
    return _inlineMarkdownAtTextOffsets(
      inlines,
      textOffsets: const {},
      tableCell: tableCell,
      atBlockStart: atBlockStart,
      readableHardBreakRuns: readableHardBreakRuns,
      delimiterOverrides: const {},
      metrics: _InlineTraversalMetrics(),
    ).source;
  }

  String _linkTarget(BusyInline inline) {
    final destination = inline.destination ?? '';
    final title = inline.attributes['title'];
    final escapedDestination = _markdownLinkDestination(destination);
    if (title == null || title.isEmpty) return escapedDestination;
    final escapedTitle = title
        .replaceAll('&', '&amp;')
        .replaceAll('\\', '&#92;')
        .replaceAll('"', '\\"')
        .replaceAll('\r', '&#13;')
        .replaceAll('\n', '&#10;');
    final target = escapedDestination.isEmpty ? '<>' : escapedDestination;
    return '$target "$escapedTitle"';
  }

  String _markdownLinkDestination(String destination) {
    // Encode only characters that cannot be emitted literally. Encoding the
    // whole URI would also encode existing percent escapes.
    final escaped = destination
        .replaceAllMapped(
          RegExp(r'[\x00-\x20\x7f<>\\]'),
          (match) => Uri.encodeComponent(match[0]!),
        )
        .replaceAll(
          RegExp(r'&(?=(?:[a-zA-Z][a-zA-Z0-9]*|#[0-9]+|#[xX][0-9a-fA-F]+);)'),
          '&amp;',
        );
    var depth = 0;
    for (final unit in escaped.codeUnits) {
      if (unit == 0x28) depth++;
      if (unit == 0x29) {
        depth--;
        if (depth < 0) break;
      }
    }
    return depth == 0
        ? escaped
        : escaped.replaceAllMapped(RegExp(r'[()]'), (match) => '\\${match[0]}');
  }

  String _mathInline(BusyInline inline) {
    final form = busyMathSourceFormFromName(
      inline.attributes[busyMarkMathSourceFormAttribute],
    );
    return switch (form) {
      BusyMathSourceForm.githubDollarBacktick => '\$`${inline.text}`\$',
      BusyMathSourceForm.writersideElement =>
        '<math>${_writersideMathExpression(inline)}</math>',
      BusyMathSourceForm.dollarInline ||
      BusyMathSourceForm.doubleDollarDisplay ||
      BusyMathSourceForm.mathFence ||
      BusyMathSourceForm.writersideTexFence ||
      BusyMathSourceForm.writersideTexElement => '\$${inline.text}\$',
    };
  }

  String _writersideMathExpression(BusyInline inline) {
    final raw = inline.attributes[busyMarkMathRawExpressionAttribute];
    if (raw != null && busyMarkDecodeXmlMathText(raw) == inline.text) {
      return raw;
    }
    return busyMarkEncodeXmlMathText(inline.text);
  }

  String _codeSpan(String text) {
    final delimiter = '`' * _delimiterLength(text, '`');
    final touchesDelimiter = text.startsWith('`') || text.endsWith('`');
    final hasOuterSpaces =
        text.startsWith(' ') &&
        text.endsWith(' ') &&
        text.codeUnits.any((unit) => unit != 0x20);
    final content = touchesDelimiter || hasOuterSpaces ? ' $text ' : text;
    return '$delimiter$content$delimiter';
  }

  bool _tableCodeNeedsHtml(String text) {
    var backslashes = 0;
    for (final unit in text.codeUnits) {
      if (unit == 0x5c) {
        backslashes += 1;
        continue;
      }
      if (unit == 0x7c && backslashes.isOdd) {
        return true;
      }
      backslashes = 0;
    }
    return false;
  }

  String _htmlCodeSpan(String text) {
    final encoded = text.runes.map((rune) => '&#$rune;').join();
    return '<code>$encoded</code>';
  }

  int _delimiterLength(String text, String delimiter, {int minimum = 1}) {
    var longest = 0;
    var current = 0;
    for (final unit in text.codeUnits) {
      if (unit == delimiter.codeUnitAt(0)) {
        current += 1;
        if (current > longest) {
          longest = current;
        }
      } else {
        current = 0;
      }
    }
    final required = longest + 1;
    return required < minimum ? minimum : required;
  }

  String _escapeInlineText(
    String value, {
    bool atBlockStart = false,
    bool escapeTrailingBang = false,
    int literalPrefixLength = 0,
    Set<int> entityOffsets = const {},
  }) {
    final blockMarkerOffsets = _blockMarkerEscapeOffsets(
      value,
      atBlockStart: atBlockStart,
    );
    final buffer = StringBuffer();
    for (var index = 0; index < value.length; index++) {
      if (entityOffsets.contains(index)) {
        final rune = value.substring(index).runes.first;
        buffer.write('&#$rune;');
        if (rune > 0xffff) index++;
        continue;
      }
      final unit = value.codeUnitAt(index);
      if (index >= literalPrefixLength &&
          (_inlineSyntaxCharacters.contains(unit) ||
              (unit == 0x7b &&
                  RegExp(
                        r'''\{\s*[\w:.-]+\s*=\s*(?:"[^"\n]*"|'[^'\n]*')''',
                      ).matchAsPrefix(value, index) !=
                      null) ||
              (escapeTrailingBang &&
                  unit == 0x21 &&
                  index == value.length - 1) ||
              blockMarkerOffsets.contains(index))) {
        buffer.writeCharCode(0x5c);
      }
      buffer.writeCharCode(unit);
    }
    return buffer.toString();
  }

  bool _canEmitBareUrl(BusyInline inline) =>
      inline.kind == BusyInlineKind.link &&
      inline.attributes[busyMarkBareUrlAttribute] == 'true' &&
      inline.children.every(_isPlainUrlText);

  bool _urlFormattingKind(BusyInlineKind kind) => switch (kind) {
    BusyInlineKind.strong ||
    BusyInlineKind.emphasis ||
    BusyInlineKind.strikethrough ||
    BusyInlineKind.underline => true,
    _ => false,
  };

  bool _isPlainUrlText(BusyInline inline) =>
      inline.kind == BusyInlineKind.text &&
      inline.children.every(_isPlainUrlText);

  int _bareUrlLiteralSuffixLength(BusyInline previous, String text) {
    if (_urlFormattingKind(previous.kind) && previous.children.isNotEmpty) {
      return _bareUrlLiteralSuffixLength(previous.children.last, text);
    }
    if (!_canEmitBareUrl(previous)) return 0;
    final whitespace = text.indexOf(RegExp(r'\s'));
    final length = whitespace < 0 ? text.length : whitespace;
    if (length == 0) return 0;
    // Preserve a parser-excluded '<' boundary as well as delimiter
    // punctuation. Everything after '<' keeps normal literal escaping, with
    // its first character encoded to prevent this boundary from opening HTML.
    final lessThan = text.indexOf('<');
    final prefixLength = lessThan >= 0 && lessThan < length
        ? lessThan + 1
        : length;
    if (text
        .substring(0, prefixLength)
        .codeUnits
        .any(
          (unit) =>
              _inlineSyntaxCharacters.contains(unit) &&
              unit != 0x2a &&
              unit != 0x5f &&
              unit != 0x7e &&
              unit != 0x3c,
        )) {
      return 0;
    }
    // Escaping a parser-excluded suffix inserts a backslash which the URL
    // grammar can consume. Keep that suffix literal, using the same grammar
    // to establish the boundary instead of a separate punctuation rule.
    final ranges = busyMarkBareUrlRanges(
      '${previous.plainText}${text.substring(0, length)}',
    );
    return ranges.length == 1 &&
            ranges.single.start == 0 &&
            ranges.single.end == previous.plainText.length &&
            ranges.single.destination == previous.destination
        ? prefixLength
        : 0;
  }

  Set<int> _blockMarkerEscapeOffsets(
    String value, {
    required bool atBlockStart,
  }) {
    final offsets = <int>{};
    var lineStart = 0;
    var firstLine = true;
    while (lineStart <= value.length) {
      final newline = value.indexOf('\n', lineStart);
      final lineEnd = newline < 0 ? value.length : newline;
      if (!firstLine || atBlockStart) {
        final markerOffset = _blockMarkerEscapeOffset(
          value.substring(lineStart, lineEnd),
        );
        if (markerOffset != null) {
          offsets.add(lineStart + markerOffset);
        }
      }
      if (newline < 0) {
        break;
      }
      lineStart = newline + 1;
      firstLine = false;
    }
    return offsets;
  }

  int? _blockMarkerEscapeOffset(String line) {
    final indentation = RegExp(r'^[ \t]{0,3}').firstMatch(line)!.group(0)!;
    final content = line.substring(indentation.length);
    if (RegExp(r'^#{1,6}(?:[ \t]+|$)').hasMatch(content)) {
      return indentation.length;
    }
    if (content.startsWith('>')) {
      return indentation.length;
    }
    if (RegExp(r'^[-+](?:[ \t]+|$)').hasMatch(content)) {
      return indentation.length;
    }
    final ordered = RegExp(r'^(\d{1,9})([.)])(?:[ \t]+|$)').firstMatch(content);
    if (ordered != null) {
      return indentation.length + ordered.group(1)!.length;
    }
    if (RegExp(r'^=+[ \t]*$').hasMatch(content) ||
        RegExp(r'^-(?:[ \t]*-){2,}[ \t]*$').hasMatch(content)) {
      return indentation.length;
    }
    return null;
  }

  static const _inlineSyntaxCharacters = <int>{
    0x24, // $
    0x25, // %
    0x26, // &
    0x2a, // *
    0x3c, // <
    0x5b, // [
    0x5c, // backslash
    0x5d, // ]
    0x5f, // _
    0x60, // `
    0x7e, // ~
  };
}

class _InlineSerialization {
  const _InlineSerialization({
    required this.source,
    this.sourceOffsets = const {},
    this.lineBreakSourceOffsets = const {},
    this.textAtoms = const [],
  });

  final String source;
  final Map<int, int> sourceOffsets;
  final Map<int, int> lineBreakSourceOffsets;
  final List<BusyMarkSerializedTextAtom> textAtoms;
}

class _HardBreakRunSerialization {
  const _HardBreakRunSerialization({
    required this.source,
    required this.boundarySourceOffsets,
    required this.lineBreakSourceOffsets,
  });

  final String source;
  final List<int> boundarySourceOffsets;
  final List<int?> lineBreakSourceOffsets;
}

class _InlineTraversalMetrics {
  int visitedNodes = 0;
}
