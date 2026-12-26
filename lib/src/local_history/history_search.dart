import 'local_history_models.dart';
import 'local_history_store.dart';

/// Searches one snapshot, checking its lifetime between store reads and
/// progress updates. Loading is bounded by both revision count and byte size.
Future<LocalHistorySearchPage?> searchRetainedHistory({
  required LocalHistoryStore store,
  required LocalHistorySnapshot snapshot,
  required bool Function() current,
  required String query,
  String? documentId,
  required int maximumResults,
  void Function(LocalHistorySearchPage page)? onProgress,
}) async {
  final documents = {
    for (final document in snapshot.documents)
      if (documentId == null || document.id == documentId)
        document.id: document,
  };
  final matches = <LocalHistorySearchMatch>[];
  final needle = query.toLowerCase();
  LocalHistorySearchPage page({bool truncated = false}) =>
      LocalHistorySearchPage(
        List.unmodifiable(matches.take(maximumResults)),
        truncated: truncated,
      );
  final orderedDocuments = documents.values.toList()
    ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  if (documentId == null) {
    for (final document in orderedDocuments) {
      if (!current()) return null;
      if (document.displayName.toLowerCase().contains(needle) ||
          (document.currentPath?.toLowerCase().contains(needle) ?? false) ||
          document.historicalPaths.any(
            (path) => path.toLowerCase().contains(needle),
          )) {
        matches.add(LocalHistoryDocumentMatch(document));
        if (matches.length > maximumResults) return page(truncated: true);
      }
    }
    if (matches.isNotEmpty) onProgress?.call(page());
    if (needle.isEmpty) return current() ? page() : null;
  }
  final summaries =
      snapshot.revisions
          .where((r) => documents.containsKey(r.documentId))
          .toList()
        ..sort((a, b) => b.capturedAt.compareTo(a.capturedAt));
  const batchSize = 32;
  const maximumBatchBytes = 8 * 1024 * 1024;
  for (var offset = 0; offset < summaries.length;) {
    if (!current()) return null;
    var end = offset + 1;
    var bytes = summaries[offset].storageBytes;
    while (end < summaries.length && end - offset < batchSize) {
      final nextBytes = summaries[end].storageBytes;
      if (bytes + nextBytes > maximumBatchBytes) break;
      bytes += nextBytes;
      end++;
    }
    final batch = summaries.sublist(offset, end);
    offset = end;
    final batchReader = store is LocalHistoryBatchReader
        ? store as LocalHistoryBatchReader
        : null;
    final revisions = needle.isEmpty || batchReader == null
        ? <String, LocalHistoryRevision>{}
        : {
            for (final revision in await batchReader.readRevisions(
              batch.map((r) => r.id),
            ))
              revision.summary.id: revision,
          };
    if (!current()) return null;
    for (final summary in batch) {
      // Empty scoped queries can use summaries without reading any bodies.
      final revision = needle.isEmpty
          ? null
          : batchReader != null
          ? revisions[summary.id]
          : await store.readRevision(summary.id);
      if (!current()) return null;
      if (needle.isEmpty ||
          revision?.source.toLowerCase().contains(needle) == true) {
        matches.add(
          LocalHistoryRevisionMatch(documents[summary.documentId]!, summary),
        );
        if (matches.length > maximumResults) return page(truncated: true);
        onProgress?.call(page());
      }
    }
  }
  return current() ? page() : null;
}
