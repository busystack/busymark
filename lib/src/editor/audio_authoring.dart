import 'dart:convert';
import 'dart:io';

import 'package:html/dom.dart' as dom;
import 'package:path/path.dart' as p;
import 'package:html/parser.dart' as html;
import '../assets/audio_asset_format.dart';
import '../markdown/audio_media.dart';
import '../markdown/audio_syntax.dart';
import '../markdown/raw_html_adapter.dart';
import '../markdown/raw_html_policy.dart';
import '../writerside/writerside_html_reference_scanner.dart';

String audioReferenceMarkup(
  String reference, {
  bool localPath = false,
  String? accessibleName,
}) {
  const escape = HtmlEscape(HtmlEscapeMode.attribute);
  final destination = localPath
      ? encodeAudioReferencePath(reference)
      : reference;
  final label = accessibleName == null
      ? ''
      : ' aria-label="${escape.convert(accessibleName)}"';
  return '<audio controls preload="none" src="${escape.convert(destination)}"$label></audio>';
}

String encodeAudioReferencePath(String path) =>
    p.split(path).map(Uri.encodeComponent).join('/');

bool hasClipboardAudioFileHint(String? text) =>
    text?.split('\n').any((line) {
      final value = line.trim();
      final uri = Uri.tryParse(value);
      if (!p.isAbsolute(value) && uri?.scheme != 'file') return false;
      final name = uri?.scheme == 'file'
          ? (uri?.pathSegments.lastOrNull ?? '')
          : value;
      final extension = p.extension(name).toLowerCase();
      return AudioAssetFormat.extensions.any((type) => extension == '.$type');
    }) ??
    false;

Future<String?> resolveDocumentAudioPath(
  String reference, {
  required String documentPath,
  required String rootPath,
  AudioFileAccess? access,
}) async {
  final candidate = await documentAudioCandidate(reference, documentPath);
  if (candidate == null || rootPath.isEmpty) return null;
  final root = await Directory(rootPath).resolveSymbolicLinks();
  final explicitlySelected = access?._files.contains(candidate) ?? false;
  if (!p.isWithin(root, candidate) && !explicitlySelected) return null;
  final path = await File(candidate).resolveSymbolicLinks();
  if (await FileSystemEntity.type(path, followLinks: false) !=
      FileSystemEntityType.file) {
    return null;
  }
  return p.isWithin(root, path) ||
          (explicitlySelected && p.equals(candidate, path))
      ? path
      : null;
}

Future<String?> documentAudioCandidate(
  String reference,
  String documentPath,
) async {
  if (!p.isAbsolute(documentPath)) return null;
  final uri = Uri.tryParse(reference);
  if (uri == null ||
      uri.hasScheme ||
      uri.hasAuthority ||
      uri.path.isEmpty ||
      uri.path.startsWith('/')) {
    return null;
  }
  final relative = Uri.decodeComponent(uri.path);
  if (p.isAbsolute(relative) || relative.contains('\u0000')) return null;
  final directory = await Directory(
    p.dirname(documentPath),
  ).resolveSymbolicLinks();
  return p.normalize(p.join(directory, relative));
}

/// The grant belongs to an open document and an exact canonical recording.
/// Relative Markdown by itself never grants access outside the workspace.
class AudioFileAccess {
  final _files = <String>{};

  Set<String> get selectedFiles => Set.unmodifiable(_files);

  Future<String?> referenceForFile({
    required String selectedPath,
    required String documentPath,
    String? expectedPath,
  }) async {
    if (!p.isAbsolute(documentPath) || !p.isAbsolute(selectedPath)) return null;
    final canonical = await File(selectedPath).resolveSymbolicLinks();
    if (expectedPath != null && !p.equals(expectedPath, canonical)) return null;
    if (await AudioAssetFormat.inspect(File(canonical)) == null) return null;
    final directory = await Directory(
      p.dirname(documentPath),
    ).resolveSymbolicLinks();
    _files.add(canonical);
    return p.relative(canonical, from: directory);
  }
}

final _audioFileAccess = Expando<AudioFileAccess>();

AudioFileAccess audioFileAccessFor(Object opening) =>
    _audioFileAccess[opening] ??= AudioFileAccess();

dom.Element? _parseAuthoredAudioElement(String? source) {
  if (source == null ||
      authoredAudioOpening.matchAsPrefix(source) == null ||
      authoredAudioEnd(source, 0) != source.length) {
    return null;
  }
  if (const RawHtmlAdapter().parseSafeRawHtml(source) == null) return null;
  final element = html
      .parseFragment(source, generateSpans: true)
      .children
      .singleOrNull;
  return element?.localName == 'audio' ? element : null;
}

BusyAudio? parseAuthoredAudio(String? source) {
  final element = _parseAuthoredAudioElement(source);
  return element == null ? null : BusyAudio.fromHtml(element);
}

Iterable<String> authoredAudioClipboardReferences(BusyAudio audio) sync* {
  final sources = audio.authoredSources.map((source) => source.destination);
  yield* sources;
  final element = _parseAuthoredAudioElement(audio.rawSource);
  if (element == null) return;
  for (final link in element.querySelectorAll('a[href]')) {
    final href = sanitizeHtmlAttributes('a', link.attributes)?['href'];
    if (href != null && audio.ownsFallbackReference(href)) yield href;
  }
}

BusyAudio rebaseAuthoredAudio(
  BusyAudio audio,
  String Function(String reference, {required bool media}) rebase,
) {
  final element = _parseAuthoredAudioElement(audio.rawSource);
  if (element == null) return audio;
  final positioned = BusyAudio.fromHtml(element);
  final edits = <({String destination, bool media, int start, int end})>[
    for (final source in positioned.authoredSources)
      if (source.sourceSpan case final span?)
        (
          destination: source.destination,
          media: true,
          start: span.startOffset,
          end: span.endOffset,
        ),
    for (final link in element.querySelectorAll('a[href]'))
      if (sanitizeHtmlAttributes('a', link.attributes)?['href']
          case final href?)
        if (link.attributeValueSpans?['href'] case final span?)
          (
            destination: href,
            media: positioned.ownsFallbackReference(href),
            start: span.start.offset,
            end: span.end.offset,
          ),
  ]..sort((a, b) => b.start.compareTo(a.start));
  var rewritten = audio.rawSource;
  for (final source in edits) {
    final changed = rebase(source.destination, media: source.media);
    if (changed == source.destination) continue;
    final offset = source.start;
    final quote = offset > 0 ? rewritten[offset - 1] : '';
    final encoded = escapeAuthoredHtmlAttribute(changed, switch (quote) {
      '"' => WritersideHtmlAttributeQuote.doubleQuoted,
      "'" => WritersideHtmlAttributeQuote.singleQuoted,
      _ => WritersideHtmlAttributeQuote.unquoted,
    }, preserveUnquoted: true);
    rewritten = rewritten.replaceRange(offset, source.end, encoded);
  }
  return parseAuthoredAudio(rewritten) ?? audio;
}
