import 'dart:math' as math;
import 'dart:convert';

import 'package:markdown/markdown.dart' as md;
import 'package:xml/xml.dart';

import '../core/path_utils.dart';
import '../core/source_span.dart';
import '../core/uri_utils.dart';
import 'audio_syntax.dart';
import 'busymark_document.dart';
import 'markdown_fence.dart';
import 'markdown_front_matter.dart';
import 'markdown_model.dart';
import 'markdown_list_source.dart';
import 'markdown_source_map.dart';
import 'math_syntax.dart';
import 'raw_html_adapter.dart';
import 'raw_html_policy.dart';
import 'writerside_variable_syntax.dart';
import 'writerside_authoring_syntax.dart';
import '../writerside/writerside_schema.dart';
import '../editor/wysiwyg/writerside_editing_adapter.dart';

const _rawHtmlAdapter = RawHtmlAdapter();

/// Reports source-boundary entries inspected while building the reusable
/// lookahead for a mapped Markdown sibling list. Tests use this to guard the
/// complete AST mapping path against per-node forward rescans.
void Function(int inspections)? debugBusyMarkSourceMappingBoundaryInspections;

/// Reports genuine source-text fallback searches after exact mapped ranges,
/// exact text, and cached sibling boundaries could not resolve a node.
void Function()? debugBusyMarkSourceMappingFallbackSearchCalls;

/// Reports the half-open source interval permitted for each fallback search.
void Function(int start, int end)?
debugBusyMarkSourceMappingFallbackSearchRanges;

String _decodeMarkdownAttribute(String value) => value
    .replaceAll('&#92;', '\\')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&amp;', '&');

class MarkdownAstAdapter {
  const MarkdownAstAdapter();

  /// Parses Markdown in an inline-only context, such as a table cell.
  ///
  /// Block markers at the beginning of [source] remain literal because the
  /// block grammar is deliberately never invoked.
  List<BusyInline> parseInlineFragment({
    required String source,
    required MarkdownMode mode,
  }) {
    if (source.isEmpty) {
      return const [];
    }
    final document = busyMarkMarkdownDocument(mode);
    return _inlinesFromNodes(document.parseInline(source));
  }

  BusyDocument parse({
    required String filePath,
    required String source,
    required MarkdownMode mode,
    String? title,
    bool preserveHtmlSemantics = false,
  }) {
    final frontMatter = _extractFrontMatter(
      source,
      writerside: mode == MarkdownMode.writersideMarkdown,
    );
    final markdownSource = frontMatter == null
        ? source
        : source.substring(frontMatter.endOffset).trimLeft();
    var blockIndex = 0;
    final blocks = <BusyBlock>[
      if (frontMatter != null)
        BusyBlock(
          id: 'front-matter',
          kind: BusyBlockKind.frontMatter,
          rawSource: frontMatter.raw,
          preserveRaw: true,
          attributes: frontMatter.values,
        ),
      ...(preserveHtmlSemantics ? _blocksForHtml : _blocksFromMarkdownSource)(
        markdownSource,
        nextId: () => 'b${blockIndex++}',
        mode: mode,
      ),
    ];
    return BusyDocument(
      filePath: filePath,
      mode: mode,
      title: title,
      blocks: blocks,
      frontMatter: frontMatter?.values ?? const {},
      rawFrontMatter: frontMatter?.raw,
      source: source,
    );
  }

  /// Binds rendered images to authored markup. The inline mapper provides
  /// exact Markdown ranges and the HTML parser provides tag ranges, including
  /// images inside HTML containers. If the two projections disagree about the
  /// images in a chunk, the chunk contributes no guessed identities.
  BusyDocument bindImageSpans(BusyDocument document) {
    final source = document.source;
    if (source == null) return document;
    BusyMarkInlineParserContext? context;

    Iterable<BusyInline> images(Iterable<BusyInline> inlines) sync* {
      for (final inline in inlines) {
        if (inline.kind == BusyInlineKind.image) yield inline;
        yield* images(inline.children);
      }
    }

    Iterable<BusyInline> blockImages(BusyBlock block) sync* {
      yield* images(block.inlines);
      for (final child in block.children) {
        yield* blockImages(child);
      }
    }

    Iterable<BusyBlock> posters(BusyBlock block) sync* {
      if (block.kind == BusyBlockKind.video &&
          isRemoteImageSource(block.attributes['preview-src'])) {
        yield block;
      }
      for (final child in block.children) {
        yield* posters(child);
      }
    }

    BusyBlock bind(BusyBlock block) {
      final rendered = blockImages(block).toList();
      final renderedPosters = posters(block).toList();
      if (rendered.isEmpty && renderedPosters.isEmpty) return block;
      final blockSpan = block.sourceSpan;
      final bindings = Map<BusyInline, SourceSpan>.identity();
      final posterBindings = Map<BusyBlock, SourceSpan>.identity();
      if (blockSpan != null &&
          blockSpan.filePath == document.filePath &&
          blockSpan.startOffset >= 0 &&
          blockSpan.endOffset <= source.length &&
          (renderedPosters.isNotEmpty ||
              rendered.any(
                (image) => isRemoteImageSource(image.destination),
              ))) {
        final start = blockSpan.startOffset;
        final raw = source.substring(start, blockSpan.endOffset);
        final candidates = <(BusyInline, int, int)>[];
        SourceSpan bindRange(int from, int to) => SourceSpan.fromOffsets(
          filePath: document.filePath,
          source: source,
          startOffset: start + from,
          endOffset: start + to,
        );

        var id = 0;
        String nextId() => 'media-${id++}';
        final semantic =
            document.mode == MarkdownMode.writersideMarkdown &&
                block.attributes.containsKey('element') &&
                raw.trimLeft().startsWith('<')
            ? const WritersideEditingAdapter().parseMarkdownElement(raw, nextId)
            : null;
        if (semantic != null ||
            (block.attributes['sourceFormat'] == 'html' &&
                raw.trimLeft().startsWith('<'))) {
          final children = semantic != null
              ? [semantic]
              : _rawHtmlAdapter
                        .parseRawHtmlBlock(raw, nextId, trackImageSpans: true)
                        ?.blocks ??
                    const <BusyBlock>[];
          for (final child in children) {
            for (final image in blockImages(child)) {
              if (image.imageSpan case final span?) {
                candidates.add((image, span.startOffset, span.endOffset));
              }
            }
          }
          if (semantic != null && renderedPosters.isNotEmpty) {
            final authored = posters(semantic).toList();
            if (authored.length == renderedPosters.length) {
              for (final (index, poster) in renderedPosters.indexed) {
                final candidate = authored[index];
                final span = candidate.posterSpan;
                if (span != null &&
                    candidate.attributes['preview-src'] ==
                        poster.attributes['preview-src']) {
                  posterBindings[poster] = bindRange(
                    span.startOffset,
                    span.endOffset,
                  );
                }
              }
            }
          }
        } else {
          context ??= const MarkdownSourceMapper().createInlineParserContext(
            documentSource: source,
            mode: document.mode,
          );
          final replacements = <(int, int)>[];
          final normalized = _protectImageDestinationsWithSpaces(
            raw,
            onReplacement: (end, shift) => replacements.add((end, shift)),
          );
          int authoredOffset(int offset) {
            for (final (end, shift) in replacements.reversed) {
              if (end <= offset) return offset - shift;
            }
            return offset;
          }

          for (final mapped in context!.parsePositionedBlocks(
            normalized,
            includeCodeBlocks: false,
            requireUnambiguousPositions: true,
          )) {
            for (final image in images(mapped.inlines)) {
              if (mapped.ranges[image] case final range?) {
                candidates.add((
                  image,
                  authoredOffset(range.start),
                  authoredOffset(range.end),
                ));
              }
            }
          }
        }

        if (candidates.length == rendered.length &&
            rendered.indexed.every(
              (entry) =>
                  entry.$2.destination == candidates[entry.$1].$1.destination,
            )) {
          for (final (index, image) in rendered.indexed) {
            final (_, from, to) = candidates[index];
            bindings[image] = bindRange(from, to);
          }
        }
      }

      BusyInline applyInline(BusyInline inline) => inline.copyWith(
        children: inline.children.map(applyInline).toList(),
        imageSpan: bindings[inline],
        clearImageSpan: !bindings.containsKey(inline),
      );
      BusyBlock applyBlock(BusyBlock current) => current.copyWith(
        posterSpan: posterBindings[current],
        clearPosterSpan: !posterBindings.containsKey(current),
        inlines: current.inlines.map(applyInline).toList(),
        children: current.children.map(applyBlock).toList(),
      );
      return applyBlock(block);
    }

    return document.copyWith(
      imageSource: source,
      blocks: document.blocks.map(bind).toList(),
    );
  }

  /// Use the existing grammar in two phases so definitions on either side of
  /// a raw HTML block share one reference context. No source text is changed.
  List<BusyBlock> _blocksForHtml(
    String source, {
    required String Function() nextId,
    required MarkdownMode mode,
  }) {
    final document = busyMarkMarkdownDocument(mode);
    final nodes = <md.Node>[];
    for (final segment in _rawHtmlAwareSegments(source, mode)) {
      if (segment.rawHtml) {
        nodes.add(
          md.Element.empty('busymark-export-raw')
            ..attributes['source'] = segment.text,
        );
      } else {
        final text = _protectProseHyphenLines(
          _protectImageDestinationsWithSpaces(segment.text),
        );
        nodes.addAll(
          md.BlockParser(
            text.split('\n').map(md.Line.new).toList(),
            document,
          ).parseLines(),
        );
      }
    }
    void parseInlines(List<md.Node> children) {
      for (var i = 0; i < children.length; i++) {
        final node = children[i];
        if (node is md.UnparsedContent) {
          final parsed = document.parseInline(node.textContent);
          children.replaceRange(i, i + 1, parsed);
          i += parsed.length - 1;
        } else if (node is md.Element && node.children != null) {
          parseInlines(node.children!);
        }
      }
    }

    parseInlines(nodes);
    final footnotes = <md.Element>[];
    final body = <md.Node>[];
    for (final node in nodes) {
      if (node is md.Element && node.footnoteLabel != null) {
        final label = node.footnoteLabel!;
        final count = document.footnoteReferences[label] ?? 0;
        if (count == 0) continue;
        final returns = md.Element('p', [
          for (var i = 0; i < count; i++)
            md.Element.text('a', i == 0 ? '↩' : '↩${i + 1}')
              ..attributes['href'] =
                  '#fnref-${Uri.encodeComponent(label)}${i == 0 ? '' : '-${i + 1}'}',
        ]);
        node.children?.add(returns);
        footnotes.add(node);
      } else {
        body.add(node);
      }
    }
    footnotes.sort(
      (a, b) => document.footnoteLabels
          .indexOf(a.footnoteLabel!.toLowerCase())
          .compareTo(
            document.footnoteLabels.indexOf(b.footnoteLabel!.toLowerCase()),
          ),
    );
    if (footnotes.isNotEmpty) {
      body.add(
        md.Element('section', [md.Element('ol', footnotes)])
          ..attributes['class'] = 'footnotes',
      );
    }
    final blocks = [
      for (final node in body)
        if (node is md.Element && node.tag == 'busymark-export-raw')
          BusyBlock(
            id: nextId(),
            kind: BusyBlockKind.htmlBlock,
            rawSource: node.attributes['source'],
            preserveRaw: true,
            attributes: const {'sourceFormat': 'html'},
          )
        else
          ..._blocksFromNode(node, nextId: nextId, mode: mode),
    ];
    return mode == MarkdownMode.writersideMarkdown
        ? _attachWritersideCodeAttributes(blocks)
        : blocks;
  }

  List<BusyBlock> _blocksFromMarkdownSource(
    String source, {
    required String Function() nextId,
    required MarkdownMode mode,
  }) {
    final blocks = <BusyBlock>[];
    for (final segment in _rawHtmlAwareSegments(source, mode)) {
      if (segment.rawHtml) {
        if (mode == MarkdownMode.writersideMarkdown) {
          final writerside = _writersideBlockFromText(
            segment.text,
            nextId: nextId,
            allowVideo: true,
          );
          if (writerside != null) {
            blocks.add(writerside);
            continue;
          }
        }
        final customTag = RegExp(
          r'^\s*<([A-Za-z][A-Za-z0-9_-]*)\b',
        ).firstMatch(segment.text)?.group(1)?.toLowerCase();
        if (customTag != null && _writersideBlockTag(customTag)) {
          blocks.add(
            BusyBlock(
              id: nextId(),
              kind: BusyBlockKind.htmlBlock,
              rawSource: segment.text.trimRight(),
              preserveRaw: true,
              attributes: const {'sourceFormat': 'html'},
            ),
          );
          continue;
        }
        final html = _rawHtmlAdapter.parseRawHtmlBlock(segment.text, nextId);
        if (html != null) {
          final audio = html.safe ? html.blocks.singleOrNull : null;
          if (audio?.kind == BusyBlockKind.audio &&
              authoredAudioOpening.matchAsPrefix(segment.text.trimLeft()) !=
                  null) {
            blocks.add(
              audio!.copyWith(
                rawSource: segment.text.trimRight(),
                preserveRaw: true,
              ),
            );
            continue;
          }
          blocks.add(
            BusyBlock(
              id: nextId(),
              kind: BusyBlockKind.htmlBlock,
              children: html.safe ? html.blocks : const [],
              rawSource: segment.text.trimRight(),
              preserveRaw: true,
              attributes: const {'sourceFormat': 'html'},
            ),
          );
          continue;
        }
      }
      blocks.addAll(_blocksFromMarkdownSegment(segment.text, nextId, mode));
    }
    return blocks;
  }

  List<BusyBlock> _blocksFromMarkdownSegment(
    String source,
    String Function() nextId,
    MarkdownMode mode,
  ) {
    if (source.trim().isEmpty) {
      return const [];
    }
    final packageSource = _protectProseHyphenLines(
      _protectImageDestinationsWithSpaces(source),
    );
    final document = busyMarkMarkdownDocument(mode);
    final nodes = document.parse(packageSource);
    final blocks = [
      for (final node in nodes)
        ..._blocksFromNode(node, nextId: nextId, mode: mode),
    ];
    return mode == MarkdownMode.writersideMarkdown
        ? _attachWritersideCodeAttributes(blocks)
        : busyMarkDistinguishAdjacentOrderedLists(blocks, markDirty: false);
  }

  List<BusyBlock> _blocksFromNode(
    md.Node node, {
    required String Function() nextId,
    required MarkdownMode mode,
  }) {
    if (node is md.Text) {
      final rawText = node.text;
      final text = rawText.trim();
      if (text.isEmpty) {
        return const [];
      }
      if (RegExp(r'^(?:<!--[^]*?-->\s*)+$').hasMatch(text)) {
        // Block comments are authored markup, not an editable prose field.
        // Preserve them verbatim, including when another block is serialized.
        return [
          BusyBlock(
            id: nextId(),
            kind: BusyBlockKind.htmlBlock,
            rawSource: rawText,
            preserveRaw: true,
            attributes: const {'sourceFormat': 'html'},
          ),
        ];
      }
      if (mode == MarkdownMode.writersideMarkdown) {
        final writerside = _writersideBlockFromText(
          rawText,
          nextId: nextId,
          allowVideo: true,
        );
        if (writerside != null) {
          return [writerside];
        }
      }
      final html = _rawHtmlAdapter.parseRawHtmlBlock(rawText, nextId);
      if (html != null) {
        final audio = html.safe ? html.blocks.singleOrNull : null;
        if (audio?.kind == BusyBlockKind.audio &&
            authoredAudioOpening.matchAsPrefix(rawText.trimLeft()) != null) {
          return [audio!.copyWith(rawSource: rawText, preserveRaw: true)];
        }
        return [
          BusyBlock(
            id: nextId(),
            kind: BusyBlockKind.htmlBlock,
            children: html.safe ? html.blocks : const [],
            rawSource: rawText,
            preserveRaw: true,
            attributes: const {'sourceFormat': 'html'},
          ),
        ];
      }
      return [
        BusyBlock(
          id: nextId(),
          kind: BusyBlockKind.paragraph,
          inlines: [BusyInline(kind: BusyInlineKind.text, text: text)],
        ),
      ];
    }
    if (node is! md.Element) {
      return [
        BusyBlock(
          id: nextId(),
          kind: BusyBlockKind.unknown,
          rawSource: node.textContent,
          preserveRaw: true,
        ),
      ];
    }

    final tag = node.tag.toLowerCase();
    final children = node.children ?? const <md.Node>[];
    if (tag == busyMarkMathBlockTag) {
      return [
        BusyBlock(
          id: nextId(),
          kind: BusyBlockKind.math,
          inlines: [
            BusyInline(
              kind: BusyInlineKind.math,
              text:
                  node.attributes[busyMarkMathExpressionAttribute] ??
                  node.textContent,
              attributes: node.attributes,
            ),
          ],
          attributes: node.attributes,
        ),
      ];
    }
    if (_headingLevel(tag) case final level?) {
      final rawText = node.textContent.trim();
      final attrId = _attributeValue(rawText, 'id');
      final trailingAttributes = mode == MarkdownMode.writersideMarkdown
          ? _trailingAttributeBlock(rawText)
          : const <String, String>{};
      final hasSupportedAttributeBlock =
          attrId != null || trailingAttributes.isNotEmpty;
      final text = hasSupportedAttributeBlock
          ? _stripTrailingAttributeBlock(rawText)
          : rawText;
      final anchorId = attrId ?? slugForHeading(text);
      final parsedInlines = _inlinesFromNodes(children);
      return [
        BusyBlock(
          id: nextId(),
          kind: BusyBlockKind.heading,
          inlines: hasSupportedAttributeBlock
              ? _stripTrailingAttributeInline(parsedInlines)
              : parsedInlines,
          attributes: {
            'level': '$level',
            'id': anchorId,
            'generatedId': '${attrId == null}',
            for (final entry in trailingAttributes.entries)
              if (!WritersideEditingAdapter.isProjectionAttribute(
                entry.key,
                BusyBlockKind.heading,
              ))
                entry.key: entry.value,
            if (trailingAttributes.isNotEmpty)
              'busymark-writerside-source-attributes': jsonEncode(
                trailingAttributes,
              ),
          },
        ),
      ];
    }

    if (tag == 'p') {
      final writerside = mode == MarkdownMode.writersideMarkdown
          ? _writersideBlockFromText(
              node.textContent,
              nextId: nextId,
              allowVideo: true,
            )
          : null;
      if (writerside != null) {
        return [writerside];
      }
      final parsedInlines = _inlinesFromNodes(children);
      final inlines = mode == MarkdownMode.writersideMarkdown
          ? _attachReferenceAttributes(parsedInlines)
          : parsedInlines;
      final imageBlock = _imageBlockFromParagraph(node, inlines, nextId);
      if (imageBlock != null) {
        return [imageBlock];
      }
      final paragraphProperties = mode == MarkdownMode.writersideMarkdown
          ? _paragraphAttributeInline(inlines)
          : (attributes: const <String, String>{}, inlines: inlines);
      return [
        BusyBlock(
          id: nextId(),
          kind: BusyBlockKind.paragraph,
          inlines: _normalizeSoftBreaks(paragraphProperties.inlines),
          attributes: paragraphProperties.attributes.isNotEmpty
              ? {
                  for (final entry in paragraphProperties.attributes.entries)
                    if (!WritersideEditingAdapter.isProjectionAttribute(
                      entry.key,
                      BusyBlockKind.paragraph,
                    ))
                      entry.key: entry.value,
                  'busymark-writerside-source-attributes': jsonEncode(
                    paragraphProperties.attributes,
                  ),
                }
              : const {},
        ),
      ];
    }

    if (tag == 'pre') {
      final code = children.whereType<md.Element>().firstWhere(
        (element) => element.tag == 'code',
        orElse: () => md.Element.text('code', node.textContent),
      );
      final className = code.attributes['class'] ?? '';
      final language = className.startsWith('language-')
          ? className.substring('language-'.length)
          : '';
      final normalizedLanguage = language.trim().toLowerCase();
      final mathSourceForm = switch (normalizedLanguage) {
        'math' => BusyMathSourceForm.mathFence,
        'tex' when mode == MarkdownMode.writersideMarkdown =>
          BusyMathSourceForm.writersideTexFence,
        _ => null,
      };
      if (mathSourceForm != null) {
        final expression = _codeBlockText(code.textContent);
        return [
          BusyBlock(
            id: nextId(),
            kind: BusyBlockKind.math,
            inlines: [
              BusyInline(
                kind: BusyInlineKind.math,
                text: expression,
                attributes: {
                  busyMarkMathExpressionAttribute: expression,
                  busyMarkMathDisplayAttribute: 'true',
                  busyMarkMathSourceFormAttribute: mathSourceForm.name,
                },
              ),
            ],
            attributes: {
              busyMarkMathExpressionAttribute: expression,
              busyMarkMathDisplayAttribute: 'true',
              busyMarkMathSourceFormAttribute: mathSourceForm.name,
              'language': normalizedLanguage,
            },
          ),
        ];
      }
      return [
        BusyBlock(
          id: nextId(),
          kind: BusyBlockKind.codeBlock,
          inlines: [
            BusyInline(
              kind: BusyInlineKind.text,
              text: _codeBlockText(code.textContent),
            ),
          ],
          attributes: {
            if (language.isNotEmpty) 'language': language,
            if (node.attributes['data-metadata'] case final metadata?)
              'metadata': metadata,
          },
        ),
      ];
    }

    if (tag == 'ul' || tag == 'ol') {
      return _listBlocksFromNode(
        node,
        ordered: tag == 'ol',
        nextId: nextId,
        mode: mode,
      );
    }

    if (tag == 'blockquote') {
      var blocks = [
        for (final child in children)
          ..._blocksFromNode(child, nextId: nextId, mode: mode),
      ];
      final attributes = <String, String>{};
      if (mode == MarkdownMode.writersideMarkdown) {
        blocks = _attachWritersideCodeAttributes(blocks);
        final admonition = _writersideBlockquoteAdmonition(blocks);
        blocks = admonition.blocks;
        attributes.addAll({
          busyMarkWritersideAdmonitionAttribute: 'true',
          busyMarkWritersideAdmonitionSourceFormAttribute: 'blockquote',
          ...admonition.attributes,
          if (admonition.attributes.isNotEmpty)
            'busymark-writerside-source-attributes': jsonEncode(
              admonition.attributes,
            ),
          'style': admonition.style.name,
        });
      }
      return [
        BusyBlock(
          id: nextId(),
          kind: BusyBlockKind.blockquote,
          inlines: mode == MarkdownMode.writersideMarkdown
              ? const <BusyInline>[]
              : blocks.isEmpty
              ? _inlinesFromNodes(children)
              : const <BusyInline>[],
          children: blocks,
          attributes: attributes,
        ),
      ];
    }

    if (tag == 'hr') {
      return [BusyBlock(id: nextId(), kind: BusyBlockKind.thematicBreak)];
    }

    if (tag == 'table') {
      final tableRows = _tableRows(node, nextId, mode);
      return [
        if (_tableCaption(node, nextId) case final caption?) caption,
        BusyBlock(id: nextId(), kind: BusyBlockKind.table, children: tableRows),
      ];
    }

    if (tag == 'section' && node.attributes['class'] == 'footnotes') {
      return [
        BusyBlock(
          id: nextId(),
          kind: BusyBlockKind.unknown,
          inlines: _inlinesFromNodes(children),
          rawSource: node.textContent,
          // Retain the parser-generated structure for semantic HTML export.
          // Source serialization and preview continue to use the existing fields.
          attributes: {
            'html-footnotes': md.renderToHtml([node]),
          },
          preserveRaw: true,
          isGenerated: true,
        ),
      ];
    }

    if (mode == MarkdownMode.writersideMarkdown &&
        (_writersideBlockTag(tag) ||
            WritersideEditingAdapter.containers.contains(tag))) {
      if (WritersideEditingAdapter.containers.contains(tag) &&
          !_writersideAdmonitionTag(tag)) {
        final titled = WritersideEditingAdapter.titleElements.contains(tag);
        return [
          BusyBlock(
            id: nextId(),
            kind: _writersideKind(tag),
            inlines: titled
                ? [
                    BusyInline(
                      kind: BusyInlineKind.text,
                      text: node.attributes['title'] ?? '',
                    ),
                  ]
                : const [],
            children: [
              for (final child in children)
                ..._blocksFromNode(child, nextId: nextId, mode: mode),
            ],
            attributes: {
              ...node.attributes,
              'element': tag,
              busyMarkWritersideContainerAttribute: 'true',
            },
          ),
        ];
      }
      if (tag == 'code-block') {
        return [
          _writersideCodeBlock(
            text: node.textContent,
            attributes: node.attributes,
            rawSource: node.textContent,
            nextId: nextId,
          ),
        ];
      }
      return [
        BusyBlock(
          id: nextId(),
          kind: _writersideKind(tag),
          inlines: _inlinesFromNodes(children),
          attributes: {
            ...node.attributes,
            'element': tag,
            if (_writersideAdmonitionTag(tag)) ...{
              busyMarkWritersideAdmonitionAttribute: 'true',
              busyMarkWritersideAdmonitionSourceFormAttribute: 'element',
              'style': tag,
            },
          },
          rawSource: node.textContent,
          preserveRaw: !_editableWritersideTag(tag),
        ),
      ];
    }

    // These names remain protected custom HTML outside Writerside mode. They
    // deliberately receive neither Writerside kinds nor Writerside attributes.
    if (_writersideBlockTag(tag)) {
      return [
        BusyBlock(
          id: nextId(),
          kind: BusyBlockKind.htmlBlock,
          rawSource: node.textContent,
          preserveRaw: true,
          attributes: const {'sourceFormat': 'html'},
        ),
      ];
    }

    if (isUnsafeHtmlTag(tag)) {
      return [
        BusyBlock(
          id: nextId(),
          kind: BusyBlockKind.htmlBlock,
          rawSource: node.textContent,
          preserveRaw: true,
        ),
      ];
    }

    return [
      BusyBlock(
        id: nextId(),
        kind: BusyBlockKind.unknown,
        inlines: _inlinesFromNodes(children),
        rawSource: node.textContent,
        preserveRaw: true,
      ),
    ];
  }

  List<BusyInline> _attachReferenceAttributes(List<BusyInline> inlines) {
    final values = [
      for (final inline in inlines)
        inline.children.isEmpty
            ? inline
            : inline.copyWith(
                children: _attachReferenceAttributes(inline.children),
              ),
    ];
    final result = <BusyInline>[];
    for (var index = 0; index < values.length; index++) {
      var inline = values[index];
      if ({BusyInlineKind.image, BusyInlineKind.link}.contains(inline.kind) &&
          index + 1 < values.length) {
        final next = values[index + 1];
        final attributes = _attributeTokenAttributes(next);
        final tag = inline.kind == BusyInlineKind.image ? 'img' : 'a';
        if (attributes.isNotEmpty &&
            attributes.keys.every(
              WritersideSchema.preservedAttributesFor(tag).contains,
            )) {
          inline = inline.copyWith(
            destination: inline.kind == BusyInlineKind.image
                ? attributes['src'] ?? inline.destination
                : inline.destination,
            text: inline.kind == BusyInlineKind.image
                ? attributes['alt'] ?? inline.text
                : inline.text,
            attributes: {
              ...inline.attributes,
              ...attributes,
              if (inline.kind == BusyInlineKind.link) ...{
                if (attributes['href'] != null)
                  'busymark-ignored-href': attributes['href']!,
                if (inline.destination != null) 'href': inline.destination!,
              },
              'busymark-writerside-attributes': 'true',
            },
          );
          // Ownership consumes the whole lexical token. Reference metadata
          // cannot subsequently make the reference itself a paragraph token.
          index++;
        }
      }
      if (inline.kind != BusyInlineKind.text || inline.text.isNotEmpty) {
        result.add(inline);
      }
    }
    return result;
  }

  List<BusyBlock> _listBlocksFromNode(
    md.Element node, {
    required bool ordered,
    required String Function() nextId,
    required MarkdownMode mode,
  }) {
    final result = <BusyBlock>[];
    final items =
        node.children?.whereType<md.Element>().where(
          (child) => child.tag == 'li',
        ) ??
        const Iterable<md.Element>.empty();
    var number = int.tryParse(node.attributes['start'] ?? '') ?? 1;
    String? listId;
    for (final item in items) {
      final itemChildren = item.children ?? const <md.Node>[];
      final checked = _taskChecked(itemChildren);
      final contentChildren = _withoutTaskCheckbox(itemChildren);
      final nestedBlocks = <BusyBlock>[];
      final inlineNodes = <md.Node>[];
      var hasPrimaryContent = false;
      for (final child in contentChildren) {
        if (mode == MarkdownMode.writersideMarkdown && child is md.Text) {
          final semantic = _writersideBlockFromText(
            child.text,
            nextId: nextId,
            allowVideo: true,
          );
          if (semantic != null) {
            nestedBlocks.add(semantic);
            continue;
          }
        }
        final blockChild =
            child is md.Element &&
            (child.tag == 'ul' ||
                child.tag == 'ol' ||
                child.tag == 'blockquote' ||
                child.tag == 'pre' ||
                child.tag == 'table' ||
                child.tag == 'hr' ||
                RegExp(r'^h[1-6]$').hasMatch(child.tag) ||
                (child.tag == 'p' &&
                    (hasPrimaryContent || nestedBlocks.isNotEmpty)));
        if (blockChild) {
          nestedBlocks.addAll(
            _blocksFromNode(child, nextId: nextId, mode: mode),
          );
        } else {
          inlineNodes.add(child);
          hasPrimaryContent = true;
        }
      }
      final id = nextId();
      if (ordered && mode != MarkdownMode.writersideMarkdown) {
        listId ??= 'list-$id';
      }
      final attributes = {
        'ordered': '$ordered',
        'marker': ordered ? '$number.' : '-',
        if (listId != null) 'listId': listId,
        if (checked != null) 'task': '$checked',
      };
      result.add(
        BusyBlock(
          id: id,
          kind: checked == null
              ? ordered
                    ? BusyBlockKind.orderedListItem
                    : BusyBlockKind.unorderedListItem
              : BusyBlockKind.taskListItem,
          inlines: _normalizeSoftBreaks(
            mode == MarkdownMode.writersideMarkdown
                ? _attachReferenceAttributes(_inlinesFromNodes(inlineNodes))
                : _inlinesFromNodes(inlineNodes),
          ),
          children: mode == MarkdownMode.writersideMarkdown
              ? _attachWritersideCodeAttributes(nestedBlocks)
              : nestedBlocks,
          attributes: attributes,
        ),
      );
      number++;
    }
    return mode == MarkdownMode.writersideMarkdown && result.isNotEmpty
        ? [
            BusyBlock(
              id: 'list-${result.first.id}',
              kind: BusyBlockKind.writersideRawXml,
              children: result,
              attributes: {
                'element': 'list',
                busyMarkWritersideContainerAttribute: 'true',
                'busymark-list-form': 'markdown',
                'busymark-native-list-type': ordered ? 'decimal' : 'bullet',
                'busymark-native-list-start': node.attributes['start'] ?? '1',
              },
            ),
          ]
        : result;
  }

  /// Runs the ordinary semantic converter with optional source annotations.
  /// Mapping owns the parser policy; this method owns the single set of
  /// Markdown-node-to-BusyMark semantic switches.
  List<BusyInline> convertInlineNodes(
    Iterable<md.Node> nodes, {
    Map<BusyInline, BusyMarkMappedInlineRange>? sourceMappings,
    String? mappingSource,
    int mappingStart = 0,
    int? mappingEnd,
    Iterable<String> ignoredPositionMarkers = const [],
  }) => _inlinesFromNodes(
    nodes,
    sourceMappings: sourceMappings,
    mappingSource: mappingSource,
    mappingStart: mappingStart,
    mappingEnd: mappingEnd,
    ignoredPositionMarkers: ignoredPositionMarkers,
  );

  List<BusyInline> _inlinesFromNodes(
    Iterable<md.Node> nodes, {
    Map<BusyInline, BusyMarkMappedInlineRange>? sourceMappings,
    String? mappingSource,
    int mappingStart = 0,
    int? mappingEnd,
    Iterable<String> ignoredPositionMarkers = const [],
  }) {
    final values = nodes.toList(growable: false);
    if (sourceMappings == null || mappingSource == null) {
      return [for (final node in values) ..._inlineFromNode(node)];
    }
    final end = (mappingEnd ?? mappingSource.length)
        .clamp(mappingStart, mappingSource.length)
        .toInt();
    final ranges = [for (final node in values) _sourceMappingOffsets(node)];
    final nextMappedStarts = List<int?>.filled(values.length, null);
    final nextTextIndices = List<int?>.filled(values.length, null);
    int? nextMappedStart;
    int? nextTextIndex;
    for (var index = values.length - 1; index >= 0; index--) {
      nextMappedStarts[index] = nextMappedStart;
      nextTextIndices[index] = nextTextIndex;
      final range = ranges[index];
      if (range != null) nextMappedStart = range.start;
      final node = values[index];
      if (node is md.Text && node.text.isNotEmpty) nextTextIndex = index;
    }
    debugBusyMarkSourceMappingBoundaryInspections?.call(values.length);
    final result = <BusyInline>[];
    final fallbackTextStarts = List<int?>.filled(values.length, null);
    var cursor = mappingStart.clamp(0, end).toInt();
    for (var index = 0; index < values.length; index++) {
      final node = values[index];
      final range = ranges[index];
      final exactRange =
          range != null &&
              range.start >= mappingStart &&
              range.start >= cursor &&
              range.end >= range.start &&
              range.end <= end
          ? range
          : null;
      final cachedFallbackStart = fallbackTextStarts[index];
      final nodeStart =
          (exactRange?.start ??
                  (cachedFallbackStart != null &&
                          cachedFallbackStart >= cursor &&
                          cachedFallbackStart <= end
                      ? cachedFallbackStart
                      : cursor))
              .clamp(mappingStart, end)
              .toInt();
      final exactTextEnd =
          node is md.Text &&
              nodeStart + node.text.length <= end &&
              mappingSource.startsWith(node.text, nodeStart)
          ? nodeStart + node.text.length
          : null;
      final nextMappedBoundary = nextMappedStarts[index];
      final cachedMappedEnd =
          nextMappedBoundary != null &&
              nextMappedBoundary >= nodeStart &&
              nextMappedBoundary <= end
          ? nextMappedBoundary
          : null;
      int? fallbackTextEnd;
      final candidateIndex = nextTextIndices[index];
      if (exactRange == null &&
          exactTextEnd == null &&
          cachedMappedEnd == null &&
          candidateIndex != null) {
        final reused = fallbackTextStarts[candidateIndex];
        if (reused != null && reused >= nodeStart && reused <= end) {
          fallbackTextEnd = reused;
        } else {
          final candidate = values[candidateIndex] as md.Text;
          debugBusyMarkSourceMappingFallbackSearchCalls?.call();
          debugBusyMarkSourceMappingFallbackSearchRanges?.call(nodeStart, end);
          final relative = mappingSource
              .substring(nodeStart, end)
              .indexOf(candidate.text);
          if (relative >= 0) {
            fallbackTextEnd = nodeStart + relative;
            fallbackTextStarts[candidateIndex] = fallbackTextEnd;
          }
        }
      }
      final nodeEnd =
          (exactRange?.end ??
                  exactTextEnd ??
                  cachedMappedEnd ??
                  fallbackTextEnd ??
                  end)
              .clamp(nodeStart, end);
      result.addAll(
        _inlineFromNode(
          node,
          sourceMappings: sourceMappings,
          mappingSource: mappingSource,
          mappingStart: nodeStart,
          mappingEnd: nodeEnd,
          ignoredPositionMarkers: ignoredPositionMarkers,
        ),
      );
      cursor = math.max(cursor, nodeEnd);
    }
    return result;
  }

  List<BusyInline> _inlineFromNode(
    md.Node node, {
    Map<BusyInline, BusyMarkMappedInlineRange>? sourceMappings,
    String? mappingSource,
    int? mappingStart,
    int? mappingEnd,
    Iterable<String> ignoredPositionMarkers = const [],
  }) {
    if (node is md.Element && node.tag == writersideAttributeTokenTag) {
      return [
        BusyInline(
          kind: BusyInlineKind.text,
          text: node.textContent,
          attributes: {
            writersideAttributeTokenTag:
                '${node.attributes[busyMarkSourceMappingStartAttribute]}:${node.attributes[busyMarkSourceMappingEndAttribute]}',
          },
        ),
      ];
    }
    if (node is md.Element && node.tag == busyMarkLiteralLessThanTag) {
      return [BusyInline(kind: BusyInlineKind.text, text: node.textContent)];
    }
    if (node is md.Element &&
        node.attributes[writersideLiteralPercentAttribute] == 'true') {
      return const [
        BusyInline(
          kind: BusyInlineKind.text,
          text: '%',
          attributes: {'ignore-vars': 'true'},
        ),
      ];
    }
    if (node is md.Text) {
      if (node.text.isEmpty) {
        return const [];
      }
      final htmlInlines = _rawHtmlAdapter.parseRawHtmlInlineFragment(node.text);
      if (htmlInlines != null) {
        if (sourceMappings != null &&
            mappingSource != null &&
            mappingStart != null &&
            mappingEnd != null) {
          final rawSource = mappingSource.substring(mappingStart, mappingEnd);
          final mappedHtml = _rawHtmlAdapter
              .parseRawHtmlInlineFragmentWithMetadata(
                node.text,
                sourceText: rawSource,
                ignoredPositionMarkers: ignoredPositionMarkers,
              );
          if (mappedHtml != null) {
            for (final entry in mappedHtml.ranges.entries) {
              final range = entry.value;
              sourceMappings[entry.key] = BusyMarkMappedInlineRange(
                start: mappingStart + range.start,
                end: mappingStart + range.end,
                opening: range.opening,
                closing: range.closing,
                isSourceLineBreak: entry.key.kind == BusyInlineKind.hardBreak,
                isRawHtmlText: true,
                rawHtmlFragment: (start: mappingStart, end: mappingEnd),
                sourceLineBreakOffset: range.sourceLineBreakOffset == null
                    ? null
                    : mappingStart + range.sourceLineBreakOffset!,
              );
            }
            return mappedHtml.inlines;
          }
        }
        return htmlInlines;
      }
      if (sourceMappings != null &&
          mappingSource != null &&
          mappingStart != null &&
          mappingEnd != null &&
          node.text.contains('\n')) {
        return _mappedTextWithLineBreaks(
          node.text,
          mappingSource.substring(mappingStart, mappingEnd),
          mappingStart,
          sourceMappings,
        );
      }
      return [BusyInline(kind: BusyInlineKind.text, text: node.text)];
    }
    if (node is! md.Element) {
      return [BusyInline(kind: BusyInlineKind.unknown, text: node.textContent)];
    }
    final tag = node.tag.toLowerCase();
    final mappedStart = int.tryParse(
      node.attributes[busyMarkSourceMappingStartAttribute] ?? '',
    );
    final mappedEnd = int.tryParse(
      node.attributes[busyMarkSourceMappingEndAttribute] ?? '',
    );
    final labelStart = int.tryParse(
      node.attributes[busyMarkSourceMappingLabelStartAttribute] ?? '',
    );
    final labelEnd = int.tryParse(
      node.attributes[busyMarkSourceMappingLabelEndAttribute] ?? '',
    );
    final titleStart = int.tryParse(
      node.attributes[busyMarkSourceMappingTitleStartAttribute] ?? '',
    );
    final titleEnd = int.tryParse(
      node.attributes[busyMarkSourceMappingTitleEndAttribute] ?? '',
    );
    final opening = node.attributes[busyMarkSourceMappingOpeningAttribute];
    final closing = node.attributes[busyMarkSourceMappingClosingAttribute];
    final childStart =
        labelStart ??
        (mappedStart == null
            ? mappingStart
            : mappedStart + (opening?.length ?? 0));
    final childEnd =
        labelEnd ??
        (mappedEnd == null ? mappingEnd : mappedEnd - (closing?.length ?? 0));
    final children = _inlinesFromNodes(
      node.children ?? const <md.Node>[],
      sourceMappings: sourceMappings,
      mappingSource: mappingSource,
      mappingStart: childStart ?? 0,
      mappingEnd: childEnd,
      ignoredPositionMarkers: ignoredPositionMarkers,
    );
    final text = node.textContent;
    final inlines = switch (tag) {
      busyMarkAudioInlineTag =>
        _rawHtmlAdapter.parseRawHtmlInlineFragment(text) ??
            [BusyInline(kind: BusyInlineKind.html, text: text)],
      'control' || 'path' || 'ui-path' || 'shortcut' => [
        BusyInline(
          kind: switch (tag) {
            'control' => BusyInlineKind.writersideControl,
            'path' => BusyInlineKind.writersidePath,
            'ui-path' => BusyInlineKind.writersideUiPath,
            _ => BusyInlineKind.writersideShortcut,
          },
          text: text,
          children: children,
          attributes: node.attributes,
        ),
      ],
      busyMarkMathInlineTag => [
        BusyInline(
          kind: BusyInlineKind.math,
          text:
              node.attributes[busyMarkMathExpressionAttribute] ??
              node.textContent,
          attributes: node.attributes,
        ),
      ],
      'strong' || 'b' => [
        BusyInline(kind: BusyInlineKind.strong, text: text, children: children),
      ],
      'em' || 'i' => [
        BusyInline(
          kind: BusyInlineKind.emphasis,
          text: text,
          children: children,
        ),
      ],
      'u' => [
        BusyInline(
          kind: BusyInlineKind.underline,
          text: text,
          children: children,
        ),
      ],
      'del' || 's' => [
        BusyInline(
          kind: BusyInlineKind.strikethrough,
          text: text,
          children: children,
        ),
      ],
      'code' => [BusyInline(kind: BusyInlineKind.code, text: text)],
      'a' => [
        BusyInline(
          kind: BusyInlineKind.link,
          text: text,
          destination: node.attributes['href'],
          children: children,
          attributes: {
            for (final entry in node.attributes.entries)
              if (!entry.key.startsWith('data-busymark-source-'))
                entry.key: entry.value,
            if (node.attributes['title'] case final title?)
              'title': _decodeMarkdownAttribute(title),
          },
        ),
      ],
      'img' => [
        BusyInline(
          kind: BusyInlineKind.image,
          text: node.attributes['alt'] ?? '',
          destination: node.attributes['src'],
          attributes: {
            for (final entry in node.attributes.entries)
              if (!entry.key.startsWith('data-busymark-source-'))
                entry.key: entry.value,
            if (node.attributes['title'] case final title?)
              'title': _decodeMarkdownAttribute(title),
          },
        ),
      ],
      // Source mappings are keyed by inline identity. Each parser occurrence
      // therefore needs its own object even though every hard break has the
      // same semantic value.
      'br' => [BusyInline(kind: BusyInlineKind.hardBreak, text: '\n')],
      'var' => [
        BusyInline(
          kind: BusyInlineKind.writersideVariable,
          text: text,
          attributes: node.attributes,
        ),
      ],
      _ when isUnsafeHtmlTag(tag) => [
        BusyInline(kind: BusyInlineKind.html, text: text),
      ],
      _ => [
        if (children.isEmpty)
          BusyInline(kind: BusyInlineKind.text, text: text)
        else
          ...children,
      ],
    };
    if (sourceMappings != null && inlines.length == 1) {
      if (mappedStart != null && mappedEnd != null) {
        sourceMappings[inlines.single] = BusyMarkMappedInlineRange(
          start: mappedStart,
          end: mappedEnd,
          opening: node.attributes[busyMarkSourceMappingOpeningAttribute],
          closing: node.attributes[busyMarkSourceMappingClosingAttribute],
          labelStart: labelStart,
          labelEnd: labelEnd,
          titleStart: titleStart,
          titleEnd: titleEnd,
          titleDelimiter:
              node.attributes[busyMarkSourceMappingTitleDelimiterAttribute],
          isAutolink:
              node.attributes[busyMarkSourceMappingAutolinkAttribute] == 'true',
          isReference:
              node.attributes[busyMarkSourceMappingReferenceAttribute] ==
              'true',
          isSourceLineBreak:
              node.attributes[busyMarkSourceMappingLineBreakAttribute] ==
              'true',
          sourceLineBreakOffset: int.tryParse(
            node.attributes[busyMarkSourceMappingLineBreakOffsetAttribute] ??
                '',
          ),
        );
      }
    }
    return inlines;
  }

  ({int start, int end})? _sourceMappingOffsets(md.Node node) {
    if (node is! md.Element) return null;
    final start = int.tryParse(
      node.attributes[busyMarkSourceMappingStartAttribute] ?? '',
    );
    final end = int.tryParse(
      node.attributes[busyMarkSourceMappingEndAttribute] ?? '',
    );
    return start == null || end == null ? null : (start: start, end: end);
  }

  List<BusyInline> _mappedTextWithLineBreaks(
    String semanticText,
    String rawSource,
    int sourceBase,
    Map<BusyInline, BusyMarkMappedInlineRange> sourceMappings,
  ) {
    final result = <BusyInline>[];
    var semanticStart = 0;
    var rawStart = 0;
    for (final match in RegExp('\n').allMatches(semanticText)) {
      if (match.start > semanticStart) {
        result.add(
          BusyInline(
            kind: BusyInlineKind.text,
            text: semanticText.substring(semanticStart, match.start),
          ),
        );
      }
      final rawLineFeed = rawSource.indexOf('\n', rawStart);
      final lineBreak = BusyInline(kind: BusyInlineKind.text, text: '\n');
      result.add(lineBreak);
      if (rawLineFeed >= 0) {
        sourceMappings[lineBreak] = BusyMarkMappedInlineRange(
          start: sourceBase + rawLineFeed,
          end: sourceBase + rawLineFeed + 1,
          isSourceLineBreak: true,
        );
        rawStart = rawLineFeed + 1;
      }
      semanticStart = match.end;
    }
    if (semanticStart < semanticText.length) {
      result.add(
        BusyInline(
          kind: BusyInlineKind.text,
          text: semanticText.substring(semanticStart),
        ),
      );
    }
    return result;
  }

  BusyBlock? _imageBlockFromParagraph(
    md.Element paragraph,
    List<BusyInline> inlines,
    String Function() nextId,
  ) {
    final images = _imageInlines(inlines).toList(growable: false);
    if (images.length != 1) {
      return null;
    }
    final imageInline = images.single;
    // Inline attribute overrides can change the authored image's alt text.
    // Use the adapted inlines, rather than the pre-override Markdown AST label.
    final plain = inlines.map((inline) => inline.plainText).join().trim();
    final attributeText = plain.replaceFirst(imageInline.text, '').trim();
    if (inlines.length > 2 ||
        (attributeText.isNotEmpty && !attributeText.startsWith('{'))) {
      return null;
    }
    return BusyBlock(
      id: nextId(),
      kind: BusyBlockKind.image,
      inlines: [_imageBlockInline(inlines, imageInline)],
      attributes: {
        ...imageInline.attributes,
        if (imageInline.destination case final destination?) 'src': destination,
        ..._parseAttributeBlock(attributeText),
      },
    );
  }

  BusyInline _imageBlockInline(
    List<BusyInline> inlines,
    BusyInline imageInline,
  ) {
    final firstInline = inlines.firstOrNull;
    if (firstInline != null &&
        firstInline.plainText == imageInline.plainText &&
        _imageInlines([firstInline]).length == 1) {
      return firstInline;
    }
    return imageInline;
  }

  Iterable<BusyInline> _imageInlines(Iterable<BusyInline> inlines) sync* {
    for (final inline in inlines) {
      if (inline.kind == BusyInlineKind.image) {
        yield inline;
      }
      yield* _imageInlines(inline.children);
    }
  }

  List<BusyBlock> _tableRows(
    md.Element table,
    String Function() nextId,
    MarkdownMode mode,
  ) {
    final rows = <BusyBlock>[];

    void addRow(md.Element row, {required bool sectionHeader}) {
      final cells =
          row.children
              ?.whereType<md.Element>()
              .where((cell) => cell.tag == 'th' || cell.tag == 'td')
              .toList() ??
          const <md.Element>[];
      if (cells.isEmpty) {
        return;
      }
      final allHeaderCells = cells.every((cell) => cell.tag == 'th');
      rows.add(
        BusyBlock(
          id: nextId(),
          kind: BusyBlockKind.table,
          attributes: {'header': '${sectionHeader || allHeaderCells}'},
          children: [
            for (final cell in cells)
              BusyBlock(
                id: nextId(),
                kind: BusyBlockKind.paragraph,
                inlines: mode == MarkdownMode.writersideMarkdown
                    ? _attachReferenceAttributes(
                        _inlinesFromNodes(cell.children ?? const []),
                      )
                    : _inlinesFromNodes(cell.children ?? const []),
                attributes: _tableCellAttributes(cell),
              ),
          ],
        ),
      );
    }

    for (final child
        in table.children?.whereType<md.Element>() ?? const <md.Element>[]) {
      final tag = child.tag.toLowerCase();
      if (tag == 'tr') {
        addRow(child, sectionHeader: false);
      } else if (tag == 'thead' || tag == 'tbody' || tag == 'tfoot') {
        for (final row
            in child.children?.whereType<md.Element>() ??
                const <md.Element>[]) {
          if (row.tag == 'tr') {
            addRow(row, sectionHeader: tag == 'thead');
          }
        }
      }
    }
    return rows;
  }

  BusyBlock? _tableCaption(md.Element table, String Function() nextId) {
    final caption = table.children
        ?.whereType<md.Element>()
        .where((child) => child.tag == 'caption')
        .firstOrNull;
    if (caption == null) {
      return null;
    }
    return BusyBlock(
      id: nextId(),
      kind: BusyBlockKind.paragraph,
      inlines: _inlinesFromNodes(caption.children ?? const []),
      attributes: const {'htmlTag': 'caption'},
    );
  }

  Map<String, String> _tableCellAttributes(md.Element cell) {
    return {
      'cell': cell.tag,
      for (final name in ['align', 'colspan', 'rowspan', 'scope'])
        if (cell.attributes[name] case final value?) name: value,
    };
  }

  BusyBlock? _writersideBlockFromText(
    String value, {
    required String Function() nextId,
    required bool allowVideo,
  }) {
    final semantic = const WritersideEditingAdapter().parseMarkdownElement(
      value,
      nextId,
    );
    if (semantic != null &&
        !{
          'tip',
          'note',
          'warning',
          'quote',
        }.contains(semantic.attributes['element'])) {
      return semantic;
    }
    try {
      final fragment = XmlDocumentFragment.parse(value.trim());
      final elements = fragment.children.whereType<XmlElement>().toList();
      if (elements.length == 1 &&
          !fragment.children.whereType<XmlText>().any(
            (node) => node.value.trim().isNotEmpty,
          )) {
        final element = elements.single;
        final tag = element.name.local.toLowerCase();
        if (_writersideBlockTag(tag) && (tag != 'video' || allowVideo)) {
          final text = tag == 'code-block'
              ? element.innerText
                    .replaceFirst(RegExp(r'^\n'), '')
                    .replaceFirst(RegExp(r'\n\s*$'), '')
              : element.innerText.trim();
          final attributes = <String, String>{
            'element': tag,
            for (final attribute in element.attributes)
              attribute.name.local: attribute.value,
            if (tag == 'code-block' && element.getAttribute('lang') != null)
              'language': element.getAttribute('lang')!,
          };
          if (tag == 'code-block') {
            return _writersideCodeBlock(
              text: text,
              attributes: attributes,
              rawSource: value,
              nextId: nextId,
            );
          }
          return BusyBlock(
            id: nextId(),
            kind: _writersideKind(tag),
            inlines: text.isEmpty
                ? const []
                : [BusyInline(kind: BusyInlineKind.text, text: text)],
            attributes: {
              ...attributes,
              if (_writersideAdmonitionTag(tag)) ...{
                busyMarkWritersideAdmonitionAttribute: 'true',
                busyMarkWritersideAdmonitionSourceFormAttribute: 'element',
                'style': tag,
              },
            },
            rawSource: value,
            preserveRaw: !_editableWritersideTag(tag),
          );
        }
      }
    } on Object {
      // The established paired-tag fallback below remains tolerant while the
      // Markdown topic is being edited.
    }
    final match = RegExp(
      r'^\s*<([A-Za-z][A-Za-z0-9_-]*)\b([^>]*)>(.*?)</\1>\s*$',
      dotAll: true,
    ).firstMatch(value);
    if (match == null) {
      return null;
    }
    final tag = match.group(1)!.toLowerCase();
    if (!_writersideBlockTag(tag)) {
      return null;
    }
    final rawText = match.group(3)!.trim();
    final attributes = <String, String>{
      'element': tag,
      ..._parseAttributePairs(match.group(2)!),
    };
    if (tag == 'code-block') {
      final language = attributes['lang'];
      return _writersideCodeBlock(
        text: busyMarkDecodeXmlMathText(rawText),
        attributes: {...attributes, if (language != null) 'language': language},
        rawSource: value,
        nextId: nextId,
      );
    }
    return BusyBlock(
      id: nextId(),
      kind: _writersideKind(tag),
      inlines: [BusyInline(kind: BusyInlineKind.text, text: rawText)],
      attributes: {
        ...attributes,
        if (_writersideAdmonitionTag(tag)) ...{
          busyMarkWritersideAdmonitionAttribute: 'true',
          busyMarkWritersideAdmonitionSourceFormAttribute: 'element',
          'style': tag,
        },
      },
      rawSource: value,
      preserveRaw: !_editableWritersideTag(tag),
    );
  }

  BusyBlock _writersideCodeBlock({
    required String text,
    required Map<String, String> attributes,
    required String rawSource,
    required String Function() nextId,
  }) {
    final language = (attributes['language'] ?? attributes['lang'] ?? '')
        .trim();
    final normalizedLanguage = language.toLowerCase();
    final commonAttributes = <String, String>{
      ...attributes,
      'element': 'code-block',
      if (language.isNotEmpty) ...{'lang': language, 'language': language},
      busyMarkWritersideCodeBlockSourceFormAttribute:
          busyMarkWritersideCodeBlockElementSourceForm,
    };
    if (normalizedLanguage == 'tex') {
      return BusyBlock(
        id: nextId(),
        kind: BusyBlockKind.math,
        inlines: [
          BusyInline(
            kind: BusyInlineKind.math,
            text: text,
            attributes: {
              busyMarkMathExpressionAttribute: text,
              busyMarkMathDisplayAttribute: 'true',
              busyMarkMathSourceFormAttribute:
                  BusyMathSourceForm.writersideTexElement.name,
            },
          ),
        ],
        attributes: {
          ...commonAttributes,
          busyMarkMathExpressionAttribute: text,
          busyMarkMathDisplayAttribute: 'true',
          busyMarkMathSourceFormAttribute:
              BusyMathSourceForm.writersideTexElement.name,
        },
        rawSource: rawSource,
        preserveRaw: false,
      );
    }
    return BusyBlock(
      id: nextId(),
      kind: BusyBlockKind.codeBlock,
      inlines: text.isEmpty
          ? const []
          : [BusyInline(kind: BusyInlineKind.text, text: text)],
      attributes: commonAttributes,
      rawSource: rawSource,
      preserveRaw: false,
    );
  }

  int? _headingLevel(String tag) {
    if (!RegExp(r'^h[1-6]$').hasMatch(tag)) {
      return null;
    }
    return int.parse(tag.substring(1));
  }

  List<BusyInline> _normalizeSoftBreaks(List<BusyInline> inlines) {
    final result = <BusyInline>[];
    for (final inline in inlines) {
      if (inline.kind == BusyInlineKind.text && inline.text.contains('\n')) {
        final parts = inline.text.split('\n');
        for (var i = 0; i < parts.length; i++) {
          if (parts[i].isNotEmpty) {
            result.add(BusyInline(kind: BusyInlineKind.text, text: parts[i]));
          }
          if (i < parts.length - 1) {
            result.add(
              const BusyInline(kind: BusyInlineKind.softBreak, text: ' '),
            );
          }
        }
      } else {
        result.add(inline);
      }
    }
    return result;
  }

  List<BusyInline> _stripTrailingAttributeInline(List<BusyInline> inlines) {
    if (inlines.isEmpty) {
      return inlines;
    }
    final text = inlines.map((inline) => inline.plainText).join();
    final stripped = _stripTrailingAttributeBlock(text);
    if (stripped == text) {
      return inlines;
    }
    return _takeInlinePrefix(inlines, stripped.length);
  }

  ({Map<String, String> attributes, List<BusyInline> inlines})
  _paragraphAttributeInline(List<BusyInline> inlines) {
    var index = inlines.length - 1;
    while (index >= 0 &&
        inlines[index].kind == BusyInlineKind.text &&
        inlines[index].text.trim().isEmpty) {
      index--;
    }
    if (index < 1) {
      return (attributes: const {}, inlines: inlines);
    }
    final attributes = _attributeTokenAttributes(inlines[index]);
    if (attributes.isEmpty) return (attributes: const {}, inlines: inlines);
    final content = inlines.take(index).toList();
    if (content.last.kind == BusyInlineKind.text) {
      final last = content.removeLast();
      if (last.text.trimRight().isNotEmpty) {
        content.add(last.copyWith(text: last.text.trimRight()));
      }
    }
    return (attributes: attributes, inlines: content);
  }

  Map<String, String> _attributeTokenAttributes(BusyInline inline) {
    if (inline.kind != BusyInlineKind.text || inline.children.isNotEmpty) {
      return const {};
    }
    final range = inline.attributes[writersideAttributeTokenTag]?.split(':');
    if (range == null || range.length != 2) return const {};
    final start = int.tryParse(range.first), end = int.tryParse(range.last);
    // Only the inline grammar emits this range. Reject consumed/changed tokens
    // and metadata without a complete, matching lexical source range.
    if (start == null ||
        end == null ||
        start < 0 ||
        end - start != inline.text.length ||
        end <= start) {
      return const {};
    }
    return _standaloneAttributeBlock(inline.text);
  }

  Map<String, String> _standaloneAttributeInline(List<BusyInline> inlines) {
    final content = inlines
        .where((i) => i.kind != BusyInlineKind.text || i.text.trim().isNotEmpty)
        .toList();
    return content.length == 1
        ? _attributeTokenAttributes(content.single)
        : const {};
  }

  bool? _taskChecked(List<md.Node> children) {
    for (final child in children) {
      if (child is md.Element && child.tag == 'input') {
        return child.attributes['checked'] == 'true';
      }
      // markdown's task marker belongs directly to this li or its caption p.
      // Descendant lists/containers own their own checkboxes.
      if (child is md.Element && child.tag == 'p' && child.children != null) {
        final nested = _taskChecked(child.children!);
        if (nested != null) {
          return nested;
        }
      }
    }
    return null;
  }

  List<md.Node> _withoutTaskCheckbox(List<md.Node> children) {
    return [
      for (final child in children)
        if (child is md.Element && child.tag == 'input')
          ...const <md.Node>[]
        else if (child is md.Element &&
            child.tag == 'p' &&
            child.children != null)
          md.Element(child.tag, _withoutTaskCheckbox(child.children!))
            ..attributes.addAll(child.attributes)
        else
          child,
    ];
  }

  String _stripTrailingAttributeBlock(String value) {
    return value.replaceFirst(RegExp(r'\s*\{[^}]+\}\s*$'), '').trim();
  }

  Map<String, String> _trailingAttributeBlock(String value) {
    final match = RegExp(r'(\{[^{}]+\})\s*$').firstMatch(value);
    return match == null ? const {} : _parseAttributeBlock(match.group(1)!);
  }

  List<BusyBlock> _attachWritersideCodeAttributes(List<BusyBlock> blocks) {
    final result = <BusyBlock>[];
    var index = 0;
    while (index < blocks.length) {
      final block = blocks[index];
      if (block.attributes['busymark-list-form'] == 'markdown' &&
          index + 1 < blocks.length) {
        final attributeBlock = blocks[index + 1];
        final attributes = attributeBlock.kind == BusyBlockKind.paragraph
            ? _standaloneAttributeInline(attributeBlock.inlines)
            : const <String, String>{};
        if (attributes.isNotEmpty) {
          result.add(
            block.copyWith(
              attributes: {
                ...block.attributes,
                for (final a in attributes.entries)
                  if (!WritersideEditingAdapter.isProjectionAttribute(
                    a.key,
                    block.kind,
                  ))
                    a.key: a.value,
                'busymark-writerside-source-attributes': jsonEncode(attributes),
              },
            ),
          );
          index += 2;
          continue;
        }
      }
      if ({
            BusyBlockKind.codeBlock,
            BusyBlockKind.table,
            BusyBlockKind.blockquote,
          }.contains(block.kind) &&
          index + 1 < blocks.length) {
        final attributeBlock = blocks[index + 1];
        final attributes = attributeBlock.kind == BusyBlockKind.paragraph
            ? _standaloneAttributeInline(attributeBlock.inlines)
            : const <String, String>{};
        if (attributes.isNotEmpty) {
          result.add(
            block.copyWith(
              attributes: {
                ...block.attributes,
                for (final entry in attributes.entries)
                  if (!WritersideEditingAdapter.isProjectionAttribute(
                    entry.key,
                    block.kind,
                  ))
                    entry.key: entry.value,
                if (block.kind == BusyBlockKind.codeBlock &&
                    attributes['lang'] != null)
                  'language': attributes['lang']!,
                'busymark-writerside-source-attributes': jsonEncode(attributes),
                if (block.kind == BusyBlockKind.blockquote)
                  'style':
                      attributes['style'] ?? block.attributes['style'] ?? 'tip',
              },
            ),
          );
          index += 2;
          continue;
        }
      }
      result.add(block);
      index += 1;
    }
    return result;
  }

  Map<String, String> _standaloneAttributeBlock(String value) {
    final trimmed = value.trim();
    if (!RegExp(r'^\{[^{}]+\}$').hasMatch(trimmed)) {
      return const {};
    }
    return _parseAttributeBlock(trimmed);
  }

  String? _attributeValue(String raw, String key) {
    return RegExp('$key\\s*=\\s*"([^"]+)"').firstMatch(raw)?.group(1);
  }

  Map<String, String> _parseAttributeBlock(String raw) {
    final trimmed = raw.trim();
    if (!trimmed.startsWith('{') || !trimmed.endsWith('}')) {
      return const {};
    }
    return _parseAttributePairs(trimmed.substring(1, trimmed.length - 1));
  }

  Map<String, String> _parseAttributePairs(String raw) {
    final attributes = <String, String>{};
    for (final match in RegExp(
      r'([A-Za-z_:][-A-Za-z0-9_:.]*)\s*=\s*"([^"]*)"',
    ).allMatches(raw)) {
      final encoded = match.group(2)!;
      try {
        attributes[match.group(1)!] = XmlDocumentFragment.parse(
          encoded,
        ).innerText;
      } on XmlParserException {
        attributes[match.group(1)!] = encoded;
      }
    }
    return attributes;
  }

  String _protectImageDestinationsWithSpaces(
    String source, {
    void Function(int end, int shift)? onReplacement,
  }) {
    final buffer = StringBuffer();
    var index = 0;
    while (index < source.length) {
      final imageStart = source.indexOf('![', index);
      if (imageStart == -1) {
        buffer.write(source.substring(index));
        break;
      }
      buffer.write(source.substring(index, imageStart));
      final labelEnd = _findClosingDelimiter(
        source,
        imageStart + 2,
        open: '[',
        close: ']',
      );
      if (labelEnd == -1 ||
          labelEnd + 1 >= source.length ||
          source.codeUnitAt(labelEnd + 1) != 0x28) {
        buffer.write(source.substring(imageStart, imageStart + 2));
        index = imageStart + 2;
        continue;
      }
      final destinationStart = labelEnd + 2;
      int? titleStart;
      final destinationEnd = _findClosingDelimiter(
        source,
        destinationStart,
        open: '(',
        close: ')',
        onTitle: (offset) => titleStart = offset - destinationStart,
      );
      if (destinationEnd == -1) {
        buffer.write(source.substring(imageStart));
        break;
      }
      final rawDestination = source.substring(destinationStart, destinationEnd);
      buffer
        ..write(source.substring(imageStart, destinationStart))
        ..write(
          _protectImageDestination(rawDestination, titleStart: titleStart),
        )
        ..write(')');
      index = destinationEnd + 1;
      if (onReplacement != null) {
        onReplacement(buffer.length, buffer.length - index);
      }
    }
    return buffer.toString();
  }

  int _findClosingDelimiter(
    String source,
    int start, {
    required String open,
    required String close,
    void Function(int offset)? onTitle,
  }) {
    var depth = 0;
    var escaped = false;
    for (var index = start; index < source.length; index += 1) {
      final char = source[index];
      if (escaped) {
        escaped = false;
        continue;
      }
      if (char == '\\') {
        escaped = true;
        continue;
      }
      // An unescaped parenthesis inside a quoted Markdown title does not
      // close the image. Leave the title outside the path-whitespace rewrite.
      if (onTitle != null &&
          depth == 0 &&
          index > start &&
          (char == '"' || char == "'" || char == '(') &&
          _imageTitleSeparator.hasMatch(source[index - 1])) {
        final title = _imageTitleEnding.matchAsPrefix(source, index);
        if (title != null) {
          onTitle(index);
          return title.end;
        }
      }
      if (char == open) {
        depth += 1;
        continue;
      }
      if (char != close) {
        continue;
      }
      if (depth == 0) {
        return index;
      }
      depth -= 1;
    }
    return -1;
  }

  static final _imageTitleSeparator = RegExp(r'\s');
  static final _imageTitleEnding = RegExp(
    r'''(?:"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|\((?:\\.|[^)\\])*\))\s*(?=\))''',
  );

  String _protectImageDestination(String raw, {required int? titleStart}) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty ||
        trimmed.startsWith('<') ||
        !_imageTitleSeparator.hasMatch(trimmed)) {
      return raw;
    }
    final path = titleStart == null
        ? trimmed
        : raw.substring(0, titleStart).trim();
    if (!_looksLikeImageDestination(path)) return raw;
    final pathStart = raw.indexOf(path);
    return raw.replaceRange(
      pathStart,
      pathStart + path.length,
      _encodeImageDestinationWhitespace(path),
    );
  }

  bool _looksLikeImageDestination(String value) {
    var path = value.split('#').first.split('?').first;
    try {
      path = Uri.decodeComponent(path);
    } on FormatException {
      // Keep the original path for the extension check.
    }
    return RegExp(
      r'\.(?:avif|bmp|gif|ico|jpe?g|png|svg|tiff?|webp)$',
      caseSensitive: false,
    ).hasMatch(path);
  }

  String _encodeImageDestinationWhitespace(String value) {
    return value.replaceAllMapped(RegExp(r'[ \t]'), (match) {
      return match.group(0) == '\t' ? '%09' : '%20';
    });
  }

  bool _writersideBlockTag(String tag) {
    return !{'control', 'path', 'ui-path', 'shortcut'}.contains(tag) &&
        WritersideSchema.isMarkdownSemanticBlock(tag);
  }

  bool _editableWritersideTag(String tag) {
    return _writersideAdmonitionTag(tag);
  }

  bool _writersideAdmonitionTag(String tag) {
    return busyAdmonitionStyleFromName(tag) != null;
  }

  BusyBlockKind _writersideKind(String tag) {
    return switch (tag) {
      'note' ||
      'tip' ||
      'warning' ||
      'quote' => BusyBlockKind.writersideAdmonition,
      'tabs' || 'tab' => BusyBlockKind.writersideTabs,
      'procedure' => BusyBlockKind.writersideProcedure,
      'video' => BusyBlockKind.video,
      _ => BusyBlockKind.writersideRawXml,
    };
  }

  ({
    BusyAdmonitionStyle style,
    List<BusyBlock> blocks,
    Map<String, String> attributes,
  })
  _writersideBlockquoteAdmonition(List<BusyBlock> blocks) {
    if (blocks.isNotEmpty && blocks.last.kind == BusyBlockKind.paragraph) {
      final last = blocks.last;
      final recorded = last.attributes['busymark-writerside-source-attributes'];
      final tokenAttributes = _standaloneAttributeInline(last.inlines);
      final token = tokenAttributes.isNotEmpty;
      final attributes = recorded != null
          ? Map<String, String>.from(jsonDecode(recorded) as Map)
          : token
          ? tokenAttributes
          : <String, String>{};
      if (attributes.isNotEmpty) {
        final content = [...blocks.take(blocks.length - 1)];
        if (!token) content.add(last.copyWith(attributes: const {}));
        return (
          style:
              busyAdmonitionStyleFromName(attributes['style']) ??
              BusyAdmonitionStyle.tip,
          blocks: content,
          attributes: attributes,
        );
      }
    }
    return (
      style: BusyAdmonitionStyle.tip,
      blocks: blocks,
      attributes: const {},
    );
  }

  List<BusyInline> _takeInlinePrefix(List<BusyInline> inlines, int length) {
    if (length <= 0) {
      return const [];
    }
    final result = <BusyInline>[];
    var remaining = length;
    for (final inline in inlines) {
      final inlineLength = inline.plainText.length;
      if (inlineLength == 0) {
        result.add(inline);
        continue;
      }
      if (remaining >= inlineLength) {
        result.add(inline);
        remaining -= inlineLength;
        continue;
      }
      if (remaining > 0) {
        if (inline.children.isEmpty) {
          result.add(
            inline.copyWith(text: inline.text.substring(0, remaining)),
          );
        } else {
          result.add(
            inline.copyWith(
              children: _takeInlinePrefix(inline.children, remaining),
            ),
          );
        }
      }
      break;
    }
    while (result.isNotEmpty &&
        (result.last.kind == BusyInlineKind.softBreak ||
            result.last.kind == BusyInlineKind.hardBreak)) {
      result.removeLast();
    }
    final last = result.lastOrNull;
    if (last != null &&
        last.children.isEmpty &&
        last.kind == BusyInlineKind.text &&
        last.text.trimRight() != last.text) {
      final trimmed = last.text.trimRight();
      if (trimmed.isEmpty) {
        result.removeLast();
      } else {
        result[result.length - 1] = last.copyWith(text: trimmed);
      }
    }
    return result;
  }

  _FrontMatter? _extractFrontMatter(String source, {required bool writerside}) {
    final closing = frontMatterClosing(source);
    if (closing == null) {
      return null;
    }
    final end = frontMatterEndOffset(source);
    final raw = source.substring(0, end);
    final body = source.substring(4, closing.start);
    final values = <String, String>{};
    for (final line in body.split('\n')) {
      final match = RegExp(
        r'^\s*([A-Za-z0-9_-]+)\s*:\s*(.+?)\s*$',
      ).firstMatch(line);
      if (match != null) {
        final key = match.group(1)!;
        final scalar = match.group(2)!;
        values[key] = writerside && key == 'switcher-label'
            ? decodeWritersideSwitcherLabel(scalar)
            : scalar.replaceAll(RegExp(r'''^["']|["']$'''), '');
      }
    }
    return _FrontMatter(raw: raw, endOffset: end, values: values);
  }

  String _protectProseHyphenLines(String source) {
    final lines = source.split('\n');
    for (var i = 1; i < lines.length; i++) {
      if (lines[i].trim() != '---') {
        continue;
      }
      final previous = lines[i - 1].trim();
      if (previous.contains(':')) {
        lines[i] = '\n${r'\---'}\n';
      }
    }
    return lines.join('\n');
  }

  List<_MarkdownSourceSegment> _rawHtmlAwareSegments(
    String source,
    MarkdownMode mode,
  ) {
    final lines = _markdownSourceLines(source);
    final segments = <_MarkdownSourceSegment>[];
    var segmentStart = 0;
    var index = 0;
    MarkdownFence? fence;

    while (index < lines.length) {
      final line = lines[index].line;
      if (fence != null) {
        if (fence.closes(line)) {
          fence = null;
        }
        index += 1;
        continue;
      }

      fence = MarkdownFence.parse(line);
      if (fence != null) {
        index += 1;
        continue;
      }

      if (RegExp(r'^ {0,3}<!--').hasMatch(line)) {
        index += 1;
        if (!line.contains('-->')) {
          while (index < lines.length &&
              !lines[index++].line.contains('-->')) {}
        }
        continue;
      }

      if (mode == MarkdownMode.writersideMarkdown &&
          RegExp(
            r'^ {0,3}(?:[-+*](?:\s|$)|\d+[.)](?:\s|$)|>)',
          ).hasMatch(line)) {
        // Keep parser-owned list/quote fragments together. Extracting an XML
        // island here would promote its children out of the containing item
        // and discard the de-indentation mapping before semantic adaptation.
        final remaining = [
          for (final line in lines.skip(index)) md.Line(line.line),
        ];
        final parser = md.BlockParser(
          remaining,
          busyMarkMarkdownDocument(mode),
        );
        final syntax = parser.blockSyntaxes
            .where(
              (syntax) =>
                  (syntax is md.ListSyntax || syntax is md.BlockquoteSyntax) &&
                  syntax.canParse(parser),
            )
            .firstOrNull;
        if (syntax != null) {
          syntax.parse(parser);
          final consumed = parser.isDone
              ? remaining.length
              : remaining.indexWhere((line) => identical(line, parser.current));
          if (consumed > 0) {
            index += consumed;
            continue;
          }
        }
      }

      if (mode == MarkdownMode.writersideMarkdown &&
          RegExp(
            r'^\s{0,3}<math(?:\s|/?>)',
            caseSensitive: false,
          ).hasMatch(line)) {
        index += 1;
        continue;
      }

      final writersideEndIndex = _writersideContainerEndIndex(lines, index);
      if (writersideEndIndex != null) {
        final startOffset = lines[index].offset;
        final endOffset = lines[writersideEndIndex - 1].endOffset;
        if (segmentStart < startOffset) {
          segments.add(
            _MarkdownSourceSegment(
              text: source.substring(segmentStart, startOffset),
              rawHtml: false,
            ),
          );
        }
        segments.add(
          _MarkdownSourceSegment(
            text: source.substring(startOffset, endOffset),
            rawHtml: true,
          ),
        );
        segmentStart = endOffset;
        index = writersideEndIndex;
        continue;
      }

      final htmlEndIndex = _rawHtmlContainerEndIndex(source, lines, index);
      if (htmlEndIndex == null) {
        index += 1;
        continue;
      }

      final startOffset = lines[index].offset;
      final endOffset = lines[htmlEndIndex - 1].endOffset;
      if (segmentStart < startOffset) {
        segments.add(
          _MarkdownSourceSegment(
            text: source.substring(segmentStart, startOffset),
            rawHtml: false,
          ),
        );
      }
      segments.add(
        _MarkdownSourceSegment(
          text: source.substring(startOffset, endOffset),
          rawHtml: true,
        ),
      );
      segmentStart = endOffset;
      index = htmlEndIndex;
    }

    if (segmentStart < source.length) {
      segments.add(
        _MarkdownSourceSegment(
          text: source.substring(segmentStart),
          rawHtml: false,
        ),
      );
    }
    return segments;
  }

  List<_MarkdownSourceLine> _markdownSourceLines(String source) {
    final lines = <_MarkdownSourceLine>[];
    var offset = 0;
    for (final rawLine in source.split(RegExp('(?<=\n)'))) {
      lines.add(_MarkdownSourceLine(rawLine: rawLine, offset: offset));
      offset += rawLine.length;
    }
    return lines;
  }

  int? _rawHtmlContainerEndIndex(
    String source,
    List<_MarkdownSourceLine> lines,
    int startIndex,
  ) {
    final start = lines[startIndex];
    final end = _rawHtmlAdapter.rawHtmlContainerEnd(
      source,
      start.offset,
      start.endOffset,
    );
    if (end == null) return null;
    var index = startIndex;
    while (lines[index].endOffset < end) {
      index++;
    }
    return index + 1;
  }

  int? _writersideContainerEndIndex(
    List<_MarkdownSourceLine> lines,
    int startIndex,
  ) {
    final match = RegExp(
      r'^\s{0,3}<([A-Za-z][A-Za-z0-9_-]*)\b',
    ).firstMatch(lines[startIndex].line);
    final tag = match?.group(1)?.toLowerCase();
    if (tag == null || !_writersideBlockTag(tag)) {
      return null;
    }
    var balance = 0;
    for (var index = startIndex; index < lines.length; index += 1) {
      balance += _rawHtmlTagBalance(lines[index].line, tag);
      if (balance <= 0) {
        return index + 1;
      }
    }
    return null;
  }

  int _rawHtmlTagBalance(String line, String tag) {
    final pattern = RegExp(
      '</?\\s*${RegExp.escape(tag)}(?=\\s|>|/)',
      caseSensitive: false,
    );
    var balance = 0;
    for (final match in pattern.allMatches(line)) {
      final closing = line.startsWith('</', match.start);
      if (closing) {
        balance -= 1;
        continue;
      }
      if (_rawHtmlTagLooksSelfClosing(line, match.start)) {
        continue;
      }
      balance += 1;
    }
    return balance;
  }

  bool _rawHtmlTagLooksSelfClosing(String line, int start) {
    final end = line.indexOf('>', start);
    if (end == -1) {
      return false;
    }
    return line.substring(start, end + 1).trimRight().endsWith('/>');
  }

  String _codeBlockText(String text) {
    // package:markdown appends one structural LF to non-empty code blocks.
    return text.endsWith('\n') ? text.substring(0, text.length - 1) : text;
  }
}

class _MarkdownSourceSegment {
  const _MarkdownSourceSegment({required this.text, required this.rawHtml});

  final String text;
  final bool rawHtml;
}

class _MarkdownSourceLine {
  const _MarkdownSourceLine({required this.rawLine, required this.offset});

  final String rawLine;
  final int offset;

  int get endOffset => offset + rawLine.length;

  String get line => rawLine.endsWith('\n')
      ? rawLine.substring(0, rawLine.length - 1)
      : rawLine;
}

class _FrontMatter {
  const _FrontMatter({
    required this.raw,
    required this.endOffset,
    required this.values,
  });

  final String raw;
  final int endOffset;
  final Map<String, String> values;
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
