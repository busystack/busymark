import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart' show MissingPluginException;
import 'package:html/dom.dart' as dom;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:html/parser.dart' as html;
import '../assets/audio_asset_format.dart';
import '../core/atomic_file_writer.dart';
import '../core/linux_file_identity.dart';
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
  if (!p.isWithin(root, candidate)) {
    return await access?._permits(documentPath, candidate) == true
        ? candidate
        : null;
  }
  final path = await File(candidate).resolveSymbolicLinks();
  return p.isWithin(root, path) && _regularFileIdentity(path) != null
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

/// A grant belongs to one canonical document path and one exact recording.
/// Only a picker/save result can create a grant that survives reopening.
class AudioFileAccess {
  AudioFileAccess({Directory? permissionsDirectory})
    : _permissionsDirectory = permissionsDirectory;

  final Directory? _permissionsDirectory;
  final _files = <(String, String), String>{};

  Future<bool> _permits(String documentPath, String candidate) async {
    try {
      final document = await _canonicalDocument(documentPath);
      if (document == null) return false;
      var granted = _files[(document, candidate)];
      if (granted == null) {
        final grant = await _grant(document, candidate);
        if (await _readGrant(grant) case (
          final path,
          final identity,
        ) when p.equals(path, candidate)) {
          granted = identity;
        }
      }
      if (granted == null ||
          !p.equals(candidate, await File(candidate).resolveSymbolicLinks())) {
        return false;
      }
      return _regularFileIdentity(candidate) == granted;
    } on IOException {
      return false;
    } on MissingPlatformDirectoryException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<Set<String>> selectedFilesFor(String documentPath) async {
    final document = await _canonicalDocument(documentPath);
    if (document == null) return const {};
    final candidates = {
      for (final (owner, path) in _files.keys)
        if (owner == document) path,
    };
    try {
      final folder = await _documentGrants(document);
      if (await folder.exists()) {
        await for (final entity in folder.list(followLinks: false)) {
          if (entity is File) {
            if (await _readGrant(entity) case (final path, _)) {
              candidates.add(path);
            }
          }
        }
      }
    } on IOException {
      // An unavailable private store does not grant additional file access.
    } on MissingPlatformDirectoryException {
      // Keep the grants for this opening.
    } on MissingPluginException {
      // Keep the grants for this opening.
    }
    return {
      for (final path in candidates)
        if (await _permits(documentPath, path)) path,
    };
  }

  Future<String?> referenceForFile({
    required String selectedPath,
    required String documentPath,
    String? expectedPath,
    String? rootPath,
    bool remember = false,
    bool Function()? isCurrent,
  }) async {
    if (!p.isAbsolute(documentPath) || !p.isAbsolute(selectedPath)) return null;
    final canonical = await File(selectedPath).resolveSymbolicLinks();
    if (expectedPath != null && !p.equals(expectedPath, canonical)) return null;
    if (await AudioAssetFormat.inspectReference(File(canonical)) == null) {
      return null;
    }
    final directory = await Directory(
      p.dirname(documentPath),
    ).resolveSymbolicLinks();
    final document = await _canonicalDocument(documentPath);
    final identity = _regularFileIdentity(canonical);
    final root = rootPath == null
        ? directory
        : await Directory(rootPath).resolveSymbolicLinks();
    if (document == null || identity == null || isCurrent?.call() == false) {
      return null;
    }
    _files[(document, canonical)] = identity;
    if (remember && !p.isWithin(root, canonical)) {
      try {
        final grant = await _grant(document, canonical);
        await grant.parent.create(recursive: true);
        await const AtomicFileWriter().writeBytes(
          grant.path,
          utf8.encode(jsonEncode([canonical, identity])),
          overwrite: true,
          beforePublish: () {
            if (isCurrent?.call() == false) {
              throw const FileSystemException(
                'Audio selection target changed.',
              );
            }
          },
        );
      } on IOException {
        // If the private store is unavailable, this opening still has access.
      } on MissingPlatformDirectoryException {
        // If the private store is unavailable, this opening still has access.
      } on MissingPluginException {
        // If the private store is unavailable, this opening still has access.
      }
    }
    return p.relative(canonical, from: directory);
  }

  Future<Directory> _documentGrants(String document) async {
    final permissions =
        _permissionsDirectory ??
        Directory(
          p.join(
            (await getApplicationSupportDirectory()).path,
            'recording-permissions',
          ),
        );
    return Directory(p.join(permissions.path, _pathKey(document)));
  }

  Future<File> _grant(String document, String recording) async =>
      File(p.join((await _documentGrants(document)).path, _pathKey(recording)));

  static String _pathKey(String path) =>
      sha256.convert(utf8.encode(path)).toString();

  static Future<(String, String)?> _readGrant(File grant) async {
    if (await FileSystemEntity.type(grant.path, followLinks: false) !=
        FileSystemEntityType.file) {
      return null;
    }
    try {
      if (await grant.length() > 8192) return null;
      return switch (jsonDecode(await grant.readAsString())) {
        [final String path, final String identity] when p.isAbsolute(path) => (
          path,
          identity,
        ),
        _ => null,
      };
    } on FormatException {
      return null;
    }
  }
}

Future<String?> _canonicalDocument(String path) async {
  if (!p.isAbsolute(path)) return null;
  try {
    final canonical = await File(path).resolveSymbolicLinks();
    return _regularFileIdentity(canonical) == null ? null : canonical;
  } on IOException {
    return null;
  }
}

String? _regularFileIdentity(String path) {
  final version = LinuxFileIdentity.version(path);
  if (version == null || version.mode & 0xf000 != 0x8000) return null;
  // Filesystems without birth time can recycle inode numbers. Require the
  // same modification and change stamps there, so reuse needs a new grant.
  return version.identity == version.inodeIdentity
      ? '${version.identity}/${version.modified}/${version.changed}'
      : version.identity;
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
