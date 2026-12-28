import 'package:characters/characters.dart';
import 'package:unorm_dart/unorm_dart.dart' as unorm;

import '../../core/source_digest.dart';

String normalizeNotesSearch(String value) => unorm.nfc(value).toLowerCase();

class NotesSearchTerm {
  const NotesSearchTerm(this.text, this.field);
  final String text;
  final String? field;
  String get literal => normalizeNotesSearch(text);
}

/// Only these two field prefixes and quotes are grammar. Everything else,
/// including SQL/FTS operators, punctuation and wildcards, is literal text.
class NotesSearchQuery {
  NotesSearchQuery(this.text) {
    if (text.length > 512) throw const FormatException('Search is too long.');
    if ('"'.allMatches(text).length.isOdd) {
      throw const FormatException('Close the quoted phrase.');
    }
    final tokens = RegExp(r'(title:|category:)?("[^"]*"|[^\s]+)');
    terms = [
      for (final token in tokens.allMatches(text))
        if (token.group(2)!.replaceAll('"', '').isNotEmpty)
          NotesSearchTerm(
            token.group(2)!.startsWith('"')
                ? token.group(2)!.substring(1, token.group(2)!.length - 1)
                : token.group(2)!,
            token.group(1)?.replaceAll(':', ''),
          ),
    ];
    if (terms.length > 32) {
      throw const FormatException('Too many search terms.');
    }
  }
  final String text;
  late final List<NotesSearchTerm> terms;
  String? get ftsCandidates {
    final indexable = terms.where((t) => t.literal.runes.length >= 3);
    if (indexable.isEmpty) return null;
    return indexable
        .map((t) {
          final quoted = '"${t.literal.replaceAll('"', '""')}"';
          return t.field == null ? quoted : '${t.field}:$quoted';
        })
        .join(' AND ');
  }
}

class NotesSearchHit {
  const NotesSearchHit({
    required this.localId,
    required this.revision,
    required this.digest,
    required this.title,
    required this.category,
    required this.snippet,
    required this.snippetStart,
    this.start,
    this.end,
    this.snippetMatchStart,
    this.snippetMatchEnd,
  });
  final String localId;
  final int revision;
  final String digest;
  final String title;
  final String category;
  final String snippet;
  final int snippetStart;
  final int? start;
  final int? end;
  final int? snippetMatchStart, snippetMatchEnd;
  Map<String, Object?> toJson() => {
    'id': localId,
    'revision': revision,
    'digest': digest,
    'title': title,
    'category': category,
    'snippet': snippet,
    'snippetStart': snippetStart,
    'start': start,
    'end': end,
    'snippetMatchStart': snippetMatchStart,
    'snippetMatchEnd': snippetMatchEnd,
  };
  factory NotesSearchHit.fromJson(Map<String, dynamic> json) => NotesSearchHit(
    localId: json['id'] as String,
    revision: json['revision'] as int,
    digest: json['digest'] as String,
    title: json['title'] as String,
    category: json['category'] as String,
    snippet: json['snippet'] as String,
    snippetStart: json['snippetStart'] as int,
    start: json['start'] as int?,
    end: json['end'] as int?,
    snippetMatchStart: json['snippetMatchStart'] as int?,
    snippetMatchEnd: json['snippetMatchEnd'] as int?,
  );
}

typedef _Range = ({int start, int end});

Iterable<_Range> _ranges(String normalized, String term) sync* {
  var position = 0;
  while (position <= normalized.length) {
    final start = normalized.indexOf(term, position);
    if (start < 0) break;
    final end = start + term.length;
    yield (start: start, end: end);
    position = end;
  }
}

/// Per-term matches are in normalized coordinates. Several different matches
/// can start or end inside the same grapheme. Merge at authored boundaries
/// before counting hits or comparing the continuation cursor.
Iterable<_Range> _authoredRanges(
  String source,
  List<Iterator<_Range>> streams,
) sync* {
  int compareStarts(Iterator<_Range> a, Iterator<_Range> b) =>
      a.current.start.compareTo(b.current.start);
  streams.sort(compareStarts);
  final clusters = source.characters.iterator;
  var normalizedEnd = 0;
  while (streams.isNotEmpty && clusters.moveNext()) {
    normalizedEnd += normalizeNotesSearch(clusters.current).length;
    if (streams.first.current.start >= normalizedEnd) continue;

    final ends = <int>{};
    streams.removeWhere((stream) {
      while (stream.current.start < normalizedEnd) {
        ends.add(stream.current.end);
        if (!stream.moveNext()) return true;
      }
      return false;
    });
    streams.sort(compareStarts);

    // Only scan ahead as far as the longest term starting in this cluster.
    final start = clusters.stringBeforeLength;
    final tail = clusters.copy();
    var tailOffset = normalizedEnd;
    var previousEnd = -1;
    for (final boundary in ends.toList()..sort()) {
      while (tailOffset < boundary && tail.moveNext()) {
        tailOffset += normalizeNotesSearch(tail.current).length;
      }
      if (tailOffset < boundary) break;
      final end = tail.stringBeforeLength + tail.current.length;
      if (end == previousEnd) continue;
      previousEnd = end;
      yield (start: start, end: end);
    }
  }
}

/// Shared verifier for indexed durable documents, dirty overlays and stale
/// navigation. Offsets map back through grapheme clusters to authored UTF-16.
List<NotesSearchHit> matchNotesDocument({
  required NotesSearchQuery query,
  required String localId,
  required int revision,
  required String title,
  required String category,
  required String source,
  int limit = 80,
  int afterStart = -1,
  int afterEnd = -1,
}) {
  if (query.terms.isEmpty || limit <= 0) return [];
  late final body = normalizeNotesSearch(source);
  final normalizedTitle = normalizeNotesSearch(title);
  final normalizedCategory = normalizeNotesSearch(category);
  final iterators = <Iterator<_Range>>[];
  ({String text, Iterator<_Range> ranges})? metadataMatch;
  for (final term in query.terms) {
    final literal = term.literal;
    final contentMatches =
        (term.field == null ? _ranges(body, literal) : const <_Range>[])
            .iterator;
    final hasContent = contentMatches.moveNext();
    if (metadataMatch == null || !hasContent) {
      final titleMatches = _ranges(normalizedTitle, literal).iterator;
      final categoryMatches = _ranges(normalizedCategory, literal).iterator;
      if (term.field != 'category' && titleMatches.moveNext()) {
        metadataMatch ??= (text: title, ranges: titleMatches);
      } else if (term.field != 'title' && categoryMatches.moveNext()) {
        metadataMatch ??= (text: category, ranges: categoryMatches);
      } else if (!hasContent) {
        return [];
      }
    }
    if (hasContent) iterators.add(contentMatches);
  }
  final digest = sourceDigest(source);
  if (iterators.isEmpty) {
    if (afterStart >= 0) return [];
    final match = metadataMatch!;
    final original = _authoredRanges(match.text, [match.ranges]).first;
    return [
      NotesSearchHit(
        localId: localId,
        revision: revision,
        digest: digest,
        title: title,
        category: category,
        snippet: match.text,
        snippetStart: 0,
        snippetMatchStart: original.start,
        snippetMatchEnd: original.end,
      ),
    ];
  }
  final hits = <NotesSearchHit>[];
  for (final range in _authoredRanges(source, iterators)) {
    if (range.start < afterStart ||
        range.start == afterStart && range.end <= afterEnd) {
      continue;
    }
    hits.add(
      _hit(
        localId,
        revision,
        digest,
        title,
        category,
        source,
        range.start,
        range.end,
      ),
    );
    if (hits.length == limit) break;
  }
  return hits;
}

NotesSearchHit _hit(
  String id,
  int revision,
  String digest,
  String title,
  String category,
  String source,
  int start,
  int end,
) {
  var snippetStart = (start - 45).clamp(0, source.length);
  var snippetEnd = (end + 100).clamp(0, source.length);
  // Snippets must not split surrogate pairs.
  if (snippetStart > 0 &&
      source.codeUnitAt(snippetStart) >= 0xdc00 &&
      source.codeUnitAt(snippetStart) <= 0xdfff) {
    snippetStart--;
  }
  if (snippetEnd < source.length &&
      source.codeUnitAt(snippetEnd) >= 0xdc00 &&
      source.codeUnitAt(snippetEnd) <= 0xdfff) {
    snippetEnd++;
  }
  return NotesSearchHit(
    localId: id,
    revision: revision,
    digest: digest,
    title: title,
    category: category,
    snippet: source.substring(snippetStart, snippetEnd),
    snippetStart: snippetStart,
    start: start,
    end: end,
  );
}
