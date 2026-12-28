import '../markup/busymark_document.dart';

const busyMarkSourceMappingStartAttribute = 'data-busymark-source-start';
const busyMarkSourceMappingEndAttribute = 'data-busymark-source-end';
const busyMarkSourceMappingOpeningAttribute = 'data-busymark-source-opening';
const busyMarkSourceMappingClosingAttribute = 'data-busymark-source-closing';
const busyMarkSourceMappingLabelStartAttribute =
    'data-busymark-source-label-start';
const busyMarkSourceMappingLabelEndAttribute = 'data-busymark-source-label-end';
const busyMarkSourceMappingTitleStartAttribute =
    'data-busymark-source-title-start';
const busyMarkSourceMappingTitleEndAttribute = 'data-busymark-source-title-end';
const busyMarkSourceMappingTitleDelimiterAttribute =
    'data-busymark-source-title-delimiter';
const busyMarkSourceMappingAutolinkAttribute = 'data-busymark-source-autolink';
const busyMarkSourceMappingReferenceAttribute =
    'data-busymark-source-reference';
const busyMarkSourceMappingLineBreakAttribute =
    'data-busymark-source-line-break';
const busyMarkSourceMappingLineBreakOffsetAttribute =
    'data-busymark-source-line-break-offset';

class BusyMarkMappedInlineRange {
  const BusyMarkMappedInlineRange({
    required this.start,
    required this.end,
    this.opening,
    this.closing,
    this.labelStart,
    this.labelEnd,
    this.titleStart,
    this.titleEnd,
    this.titleDelimiter,
    this.lineBreaks = const [],
    this.originalInline,
    this.isAutolink = false,
    this.isReference = false,
    this.isSourceLineBreak = false,
    this.isRawHtmlText = false,
    this.rawHtmlFragment,
    this.sourceLineBreakOffset,
  });

  final int start;
  final int end;
  final String? opening;
  final String? closing;
  final int? labelStart;
  final int? labelEnd;
  final int? titleStart;
  final int? titleEnd;
  final String? titleDelimiter;
  final List<BusyMarkMappedSourceLineBreak> lineBreaks;
  final BusyInline? originalInline;
  final bool isAutolink;
  final bool isReference;
  final bool isSourceLineBreak;

  /// This inline came from Markdown's literal raw-HTML text node.
  final bool isRawHtmlText;

  /// The complete inline HTML fragment whose outer whitespace is trimmed by
  /// the HTML adapter. Distinct Markdown siblings are outside this interval.
  final ({int start, int end})? rawHtmlFragment;
  final int? sourceLineBreakOffset;
}

class BusyMarkMappedSourceLineBreak {
  const BusyMarkMappedSourceLineBreak({
    required this.textOffset,
    required this.lineEnding,
    required this.continuationPrefix,
    this.sourceOffset,
  });

  final int textOffset;
  final String lineEnding;
  final String continuationPrefix;
  final int? sourceOffset;
}

class BusyMarkMappedInlineParse {
  BusyMarkMappedInlineParse({
    required this.inlines,
    required Map<BusyInline, BusyMarkMappedInlineRange> ranges,
    this.positionedLineBreaks = const [],
    this.positionRecordsComplete = true,
    this.imageDescriptionText,
    this.sourceStart,
    this.sourceEnd,
  }) : ranges = Map.unmodifiable(ranges);

  final List<BusyInline> inlines;
  final Map<BusyInline, BusyMarkMappedInlineRange> ranges;

  /// Raw line boundaries and container continuations of a positioned block.
  /// [BusyMarkMappedInlineRange.lineBreaks] remains relative to inline text.
  final List<BusyMarkMappedSourceLineBreak> positionedLineBreaks;
  final bool positionRecordsComplete;

  /// Text the Markdown image syntax would assign to an alt attribute when
  /// these parsed nodes are used as an image description.
  final String? imageDescriptionText;
  final int? sourceStart;
  final int? sourceEnd;
}
