import 'package:html/dom.dart' as dom;

import '../markup/busymark_document.dart';
import '../markup/raw_html_policy.dart';

/// These elements have inline semantics that Markdown cannot express.
const semanticHtmlInlineTags = {
  'small',
  'mark',
  'sub',
  'sup',
  'kbd',
  'samp',
  'var',
  'abbr',
  'cite',
  'q',
  'dfn',
  'time',
  'data',
  'bdi',
  'bdo',
  'wbr',
  'ins',
  'ruby',
  'rt',
  'rp',
};

/// HTML counterparts for inline kinds that also have a native source form.
String? busyMarkInlineHtmlTag(BusyInline inline) => switch (inline.kind) {
  BusyInlineKind.html => semanticHtmlInlineTag(inline.attributes),
  BusyInlineKind.strong || BusyInlineKind.writersideControl => 'strong',
  BusyInlineKind.emphasis => 'em',
  BusyInlineKind.underline => 'u',
  BusyInlineKind.strikethrough => 'del',
  BusyInlineKind.code => 'code',
  BusyInlineKind.image => 'img',
  BusyInlineKind.link => 'a',
  BusyInlineKind.hardBreak => 'br',
  _ => null,
};

/// Link and image destinations live on [BusyInline.destination]. Each writer
/// resolves those fields using its own reference policy.
Map<String, String> busyMarkInlineHtmlAttributes(
  BusyInline inline,
  String tag,
) {
  return sanitizeHtmlAttributes(
        tag,
        {...inline.attributes}
          ..remove('href')
          ..remove('src'),
      ) ??
      {};
}

bool busyMarkHasModeledInlineHtml(BusyInline inline) {
  final tag = busyMarkInlineHtmlTag(inline);
  return tag != null &&
      _needsInlineHtml(inline.kind, busyMarkInlineHtmlAttributes(inline, tag));
}

bool _needsInlineHtml(BusyInlineKind kind, Map<String, String> attributes) =>
    kind == BusyInlineKind.html ||
    attributes.keys.any(
      (key) => switch (kind) {
        BusyInlineKind.link => key != 'title',
        BusyInlineKind.image => key != 'alt' && key != 'title',
        _ => true,
      },
    );

/// Creates a local HTML element when native Markdown would lose semantics.
dom.Element? semanticHtmlInlineElement(BusyInline inline) {
  final tag = busyMarkInlineHtmlTag(inline);
  if (tag == null) return null;
  final attributes = busyMarkInlineHtmlAttributes(inline, tag);
  if (!_needsInlineHtml(inline.kind, attributes)) return null;
  return dom.Element.tag(tag)..attributes.addAll(attributes);
}

String? semanticHtmlInlineTag(Map<String, String> attributes) {
  final tag = attributes['htmlTag'];
  return tag == 'span' || tag == 'a' || semanticHtmlInlineTags.contains(tag)
      ? tag
      : null;
}
