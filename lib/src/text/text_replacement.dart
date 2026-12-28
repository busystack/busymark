import '../core/cancellable_map_worker.dart';
import 'source_document.dart';
import 'source_search.dart';

class TextReplacementMatch {
  const TextReplacementMatch({
    required this.id,
    required this.start,
    required this.end,
    required this.original,
    required this.replacement,
  });

  final String id;
  final int start;
  final int end;
  final String original;
  final String replacement;
}

class TextReplacementPreview {
  const TextReplacementPreview({
    required this.source,
    required this.options,
    required this.replacement,
    required this.matches,
    this.truncated = false,
  });

  final String source;
  final SourceSearchOptions options;
  final String replacement;
  final List<TextReplacementMatch> matches;
  final bool truncated;

  String apply({Set<String>? selectedMatchIds}) {
    if (matches.isEmpty) {
      return source;
    }
    final output = StringBuffer();
    var sourceOffset = 0;
    for (final match in matches) {
      if (selectedMatchIds != null && !selectedMatchIds.contains(match.id)) {
        continue;
      }
      if (match.start < sourceOffset ||
          !sourceSearchRangeHasSafeBoundaries(source, match.start, match.end) ||
          source.substring(match.start, match.end) != match.original) {
        throw StateError('Replacement range no longer matches the source.');
      }
      output
        ..write(source.substring(sourceOffset, match.start))
        ..write(match.replacement);
      sourceOffset = match.end;
    }
    if (sourceOffset == 0) {
      return source;
    }
    output.write(source.substring(sourceOffset));
    return output.toString();
  }
}

class TextReplacementService {
  const TextReplacementService({this.maximumMatches = 5000});

  final int maximumMatches;

  TextReplacementPreview previewText({
    required String source,
    required SourceSearchOptions options,
    required String replacement,
    String idPrefix = 'match',
  }) {
    final matchLimit = maximumMatches.clamp(0, 0x7ffffffe).toInt();
    final search = searchSourceDocument(
      SourceDocument(fullText: source),
      options,
      maximumMatches: matchLimit + 1,
      stopAfterMaximumMatches: true,
    );
    final matches = <TextReplacementMatch>[];
    for (final (index, match) in search.matches.take(matchLimit).indexed) {
      final original = source.substring(match.fullStart, match.fullEnd);
      matches.add(
        TextReplacementMatch(
          id: '$idPrefix:$index:${match.fullStart}:${match.fullEnd}',
          start: match.fullStart,
          end: match.fullEnd,
          original: original,
          replacement: replacement,
        ),
      );
    }
    return TextReplacementPreview(
      source: source,
      options: options,
      replacement: replacement,
      matches: List.unmodifiable(matches),
      truncated: search.totalMatchCount > matchLimit,
    );
  }

  TextReplacementPreview previewMatch({
    required String source,
    required SourceSearchOptions options,
    required String replacement,
    required int start,
    required int end,
  }) {
    if (end <= start ||
        !sourceSearchRangeHasSafeBoundaries(source, start, end) ||
        options.query.isEmpty) {
      return TextReplacementPreview(
        source: source,
        options: options,
        replacement: replacement,
        matches: const [],
      );
    }
    final match = RegExp(
      RegExp.escape(options.query),
      caseSensitive: false,
      unicode: true,
    ).matchAsPrefix(source, start);
    if (match == null || match.end != end) {
      return TextReplacementPreview(
        source: source,
        options: options,
        replacement: replacement,
        matches: const [],
      );
    }
    return TextReplacementPreview(
      source: source,
      options: options,
      replacement: replacement,
      matches: [
        TextReplacementMatch(
          id: 'match:0:$start:$end',
          start: start,
          end: end,
          original: source.substring(start, end),
          replacement: replacement,
        ),
      ],
    );
  }
}

/// Plans Source-view replacements away from Flutter's UI isolate.
///
/// A newer request immediately invalidates and terminates the preceding one,
/// matching the cancellation contract used by interactive Source search.
class SearchReplacementWorker {
  final _worker = CancellableMapWorker(
    _previewReplacement,
    debugName: 'BusyMark source replacement',
  );

  Future<TextReplacementPreview?> previewText({
    required String source,
    required SourceSearchOptions options,
    required String replacement,
    int maximumMatches = 5000,
    int? targetStart,
    int? targetEnd,
    bool reuseWorker = false,
  }) async {
    final request = <String, Object?>{
      'source': source,
      'query': options.query,
      'replacement': replacement,
      'maximumMatches': maximumMatches,
      'targetStart': targetStart,
      'targetEnd': targetEnd,
    };
    final message = await _worker.run(request, reuse: reuseWorker);
    if (message == null) return null;
    return _decodeReplacementPreview(
      message,
      source: source,
      options: options,
      replacement: replacement,
    );
  }

  void cancel() => _worker.cancel();

  void dispose() => cancel();
}

WorkerMessage _previewReplacement(WorkerMessage request) {
  final options = SourceSearchOptions(query: request['query']! as String);
  final service = TextReplacementService(
    maximumMatches: request['maximumMatches']! as int,
  );
  final source = request['source']! as String;
  final replacement = request['replacement']! as String;
  final targetStart = request['targetStart'] as int?;
  final targetEnd = request['targetEnd'] as int?;
  final preview = targetStart != null && targetEnd != null
      ? service.previewMatch(
          source: source,
          options: options,
          replacement: replacement,
          start: targetStart,
          end: targetEnd,
        )
      : service.previewText(
          source: source,
          options: options,
          replacement: replacement,
        );
  return <Object?, Object?>{
    'truncated': preview.truncated,
    'matches': [
      for (final match in preview.matches)
        <Object?>[
          match.id,
          match.start,
          match.end,
          match.original,
          match.replacement,
        ],
    ],
  };
}

TextReplacementPreview _decodeReplacementPreview(
  Map<Object?, Object?> payload, {
  required String source,
  required SourceSearchOptions options,
  required String replacement,
}) {
  final encodedMatches = payload['matches']! as List<Object?>;
  return TextReplacementPreview(
    source: source,
    options: options,
    replacement: replacement,
    matches: List.unmodifiable([
      for (final item in encodedMatches.cast<List<Object?>>())
        TextReplacementMatch(
          id: item[0]! as String,
          start: item[1]! as int,
          end: item[2]! as int,
          original: item[3]! as String,
          replacement: item[4]! as String,
        ),
    ]),
    truncated: payload['truncated']! as bool,
  );
}
