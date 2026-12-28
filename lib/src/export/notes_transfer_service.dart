import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../assets/asset_limits.dart';
import '../assets/document_media_resolver.dart';
import '../workspace/markdown_copy_export_service.dart';
import '../nextcloud_notes/data/notes_attachment_references.dart';
import '../nextcloud_notes/domain/notes_models.dart';
import '../nextcloud_notes/domain/notes_search.dart' show normalizeNotesSearch;
import '../nextcloud_notes/application/notes_repository.dart';

class NotesTransferCancelled extends FileSystemException {
  const NotesTransferCancelled() : super('Transfer cancelled.');
}

enum NotesTransferFailureReason {
  sourceChanged,
  sourceUnreadable,
  invalidSnapshot,
  mediaTooLarge,
  unsafeSource,
  destinationUnavailable,
  exportChanged,
  operation,
}

class NotesTransferException extends FileSystemException {
  const NotesTransferException(this.reason, String message, [String path = ''])
    : super(message, path);
  final NotesTransferFailureReason reason;
}

NotesTransferFailureReason notesTransferFailureReason(Object? error) =>
    switch (error) {
      NotesTransferException(:final reason) => reason,
      FormatException() ||
      TypeError() => NotesTransferFailureReason.invalidSnapshot,
      FileSystemException() => NotesTransferFailureReason.sourceUnreadable,
      _ => NotesTransferFailureReason.operation,
    };

class NotesTransferCancellation {
  bool cancelled = false;
  void cancel() => cancelled = true;
  void check() {
    if (cancelled) throw const NotesTransferCancelled();
  }
}

class NotesExportResult {
  const NotesExportResult(this.path, this.count, this.omissions);
  final String path;
  final int count;
  final List<String> omissions;
  bool get complete => omissions.isEmpty;
}

class NotesImportItem {
  NotesImportItem({
    required this.key,
    required this.path,
    required this.title,
    required this.category,
    required this.content,
    this.favorite = false,
    this.activityMicros,
    this.serverModified,
    this.collision = false,
    this.media = const {},
    this.issues = const [],
  });
  final String key, path, title, content;
  String category;
  final bool favorite, collision;
  final int? activityMicros, serverModified;
  final Map<String, ({String path, String filename, String digest})> media;
  final List<String> issues;
  bool selected = true;
  String? importedNoteId;
  bool get alreadyImported => importedNoteId != null;
}

class NotesImportReview {
  NotesImportReview(this.root, this.items, this.issues, {String? operationId})
    : operationId = operationId ?? const Uuid().v4();
  final String root, operationId;
  final List<NotesImportItem> items;
  final List<String> issues;
}

class NotesImportOutcome {
  const NotesImportOutcome(
    this.item, {
    this.noteId,
    this.error,
    this.alreadyImported = false,
    this.reason,
    this.cause,
  });
  final String item;
  final String? noteId, error;
  final bool alreadyImported;
  final NotesTransferFailureReason? reason;
  final Object? cause;
}

/// Portable snapshots contain document metadata only. Every note is an
/// ordinary Markdown document; local identities, credentials and outbox are
/// deliberately absent from the versioned interchange manifest.
class NotesTransferService {
  const NotesTransferService(this.repository);
  final NotesRepository repository;
  static const manifestName = 'busymark-notes.json';
  static const format = 'busymark-notes';
  static const version = 1;
  static const maximumDocumentBytes = 4 * 1024 * 1024;

  Future<NotesExportResult> exportSnapshot({
    required List<NextcloudNote> notes,
    required String destination,
    required NotesTransferCancellation cancellation,
    void Function(int completed, int total)? onProgress,
  }) async {
    onProgress?.call(0, notes.length);
    final snapshot = notes is NotesLocalSnapshot
        ? notes
        : NotesLocalSnapshot(
            List<NextcloudNote>.unmodifiable(notes),
            mediaVersions: {
              for (final note in notes)
                note.localId: repository.mediaVersion(note.localId),
            },
            accountGenerations: {
              for (final note in notes)
                note.accountId: repository.accountGeneration(note.accountId),
            },
          );
    void checkSnapshot() {
      cancellation.check();
      if (snapshot.mediaVersions.entries.any(
            (e) => repository.mediaVersion(e.key) != e.value,
          ) ||
          snapshot.accountGenerations.entries.any(
            (e) => repository.accountGeneration(e.key) != e.value,
          )) {
        throw const NotesTransferException(
          NotesTransferFailureReason.exportChanged,
          'Export media changed; capture the snapshot again.',
        );
      }
    }

    checkSnapshot();
    final parent = Directory(destination);
    await _safeAbsolute(parent.path);
    final staging = await parent.createTemp('.busymark-export-');
    final published = p.join(
      parent.path,
      'BusyMark-notes-${const Uuid().v4()}',
    );
    final documents = <Map<String, Object?>>[];
    final omissions = <String>[];
    final directories = <String, String>{'': ''};
    final used = <String>{};
    var didPublish = false;
    try {
      for (final note in snapshot) {
        checkSnapshot();
        var directory = '';
        var original = '';
        for (final component
            in note.category.split('/').where((s) => s.isNotEmpty)) {
          original = original.isEmpty ? component : '$original/$component';
          directory = directories.putIfAbsent(
            original,
            () => p.join(
              directory,
              _uniqueName(component, used, 'entry:$directory'),
            ),
          );
        }
        final name = _uniqueName(
          note.title,
          used,
          'entry:$directory',
          extension: '.md',
        );
        final relative = p.join(directory, name);
        final file = File(p.join(staging.path, relative));
        await file.parent.create(recursive: true);
        final missing = <String>[];
        await const MarkdownCopyExportService().export(
          source: note.content,
          destinationPath: file.path,
          media: DocumentMediaContext(
            identity: note.localId,
            resolve: (r) =>
                repository.resolveCachedMedia(note.accountId, note.localId, r),
            resolveCached: (_) => null,
          ),
          onMissing: missing.add,
          isCancelled: () => cancellation.cancelled,
        );
        final availability = await repository.attachmentAvailability(
          note.localId,
          source: note.content,
        );
        missing.addAll(availability.external);
        for (final reference in missing) {
          omissions.add('${note.title}: $reference');
        }
        documents.add({
          'file': p.split(relative).join('/'),
          'title': note.title,
          'category': note.category,
          'favorite': note.favorite,
          'activityMicros': note.activityMicros,
          'serverModified': note.modified,
          'workingVersion': true,
          'unresolvedConflict':
              note.metadataConflict != null ||
              note.syncState == NoteSyncState.conflict ||
              note.syncState == NoteSyncState.deletedRemotely &&
                  note.hasPendingChanges,
          'omissions': missing,
        });
        checkSnapshot();
        onProgress?.call(documents.length, snapshot.length);
      }
      checkSnapshot();
      await File(p.join(staging.path, manifestName)).writeAsString(
        const JsonEncoder.withIndent('  ').convert({
          'format': format,
          'version': version,
          'capturedAt': DateTime.now().toUtc().toIso8601String(),
          'documents': documents,
          'complete': omissions.isEmpty,
        }),
        flush: true,
      );
      checkSnapshot();
      if (await FileSystemEntity.type(published, followLinks: false) !=
          FileSystemEntityType.notFound) {
        throw const FileSystemException('Export destination already exists.');
      }
      await staging.rename(published);
      didPublish = true;
      return NotesExportResult(
        published,
        documents.length,
        List.unmodifiable(omissions),
      );
    } finally {
      if (!didPublish && await staging.exists()) {
        await staging.delete(recursive: true);
      }
    }
  }

  Future<NotesImportReview> review(
    String source,
    String accountId, {
    String category = '',
    NotesTransferCancellation? cancellation,
  }) async {
    cancellation?.check();
    await _safeAbsolute(source);
    final type = await FileSystemEntity.type(source, followLinks: false);
    final root = type == FileSystemEntityType.directory
        ? p.normalize(p.absolute(source))
        : p.dirname(p.absolute(source));
    final manifest = File(p.join(root, manifestName));
    final issues = <String>[];
    final entries = <Map<String, dynamic>>[];
    if (type == FileSystemEntityType.directory && await manifest.exists()) {
      await _within(root, manifest.path);
      if (await manifest.length() > maximumDocumentBytes) {
        throw const FormatException('Manifest is too large.');
      }
      final data =
          jsonDecode(await manifest.readAsString()) as Map<String, dynamic>;
      if (data['format'] != format ||
          data['version'] != version ||
          data['documents'] is! List) {
        throw const FormatException('Unsupported Notes snapshot manifest.');
      }
      for (final item in data['documents'] as List) {
        final entry = Map<String, dynamic>.from(item as Map);
        if (entry['file'] is! String ||
            entry['title'] is! String ||
            entry['category'] is! String ||
            entry['favorite'] is! bool) {
          throw const FormatException('Invalid Notes snapshot entry.');
        }
        entries.add(entry);
      }
    } else if (type == FileSystemEntityType.file) {
      if (!_markdown(source)) {
        throw const FormatException('Choose Markdown files.');
      }
      entries.add({
        'file': p.basename(source),
        'title': p.basenameWithoutExtension(source),
        'category': category,
      });
    } else if (type == FileSystemEntityType.directory) {
      await for (final entity in Directory(
        root,
      ).list(recursive: true, followLinks: false)) {
        cancellation?.check();
        if (entity is Link) {
          issues.add(
            'Symbolic link skipped: ${p.relative(entity.path, from: root)}',
          );
          continue;
        }
        if (entity is File && _markdown(entity.path)) {
          final relative = p.relative(entity.path, from: root);
          final parent = p.dirname(relative);
          entries.add({
            'file': p.split(relative).join('/'),
            'title': p.basenameWithoutExtension(relative),
            'category': [
              category,
              if (parent != '.') p.split(parent).join('/'),
            ].where((s) => s.isNotEmpty).join('/'),
          });
        }
      }
    } else {
      throw const FileSystemException('Import source is unavailable.');
    }
    entries.sort(
      (a, b) => (a['file'] as String).compareTo(b['file'] as String),
    );
    final items = <NotesImportItem>[];
    final paths = <String>{};
    for (final entry in entries) {
      cancellation?.check();
      if (!_markdown(entry['file'] as String)) {
        throw const FormatException(
          'Snapshot entries must be Markdown documents.',
        );
      }
      final path = _relative(root, entry['file'] as String);
      if (!paths.add(path)) {
        throw const FormatException('Duplicate manifest file mapping.');
      }
      await _within(root, path);
      final file = File(path);
      if (await file.length() > maximumDocumentBytes) {
        issues.add('Document too large: ${entry['file']}');
        continue;
      }
      final content = await file.readAsString();
      final media = <String, ({String path, String filename, String digest})>{};
      final itemIssues = <String>[];
      for (final occurrence in await scanNotesAttachmentReferences(content)) {
        final reference = occurrence.reference;
        final uri = Uri.tryParse(reference);
        if (reference.startsWith('#') ||
            uri?.scheme == 'https' ||
            uri?.scheme == 'http') {
          if (occurrence.image) itemIssues.add('External image: $reference');
          continue;
        }
        if (uri?.hasScheme == true ||
            reference.startsWith('//') ||
            reference.contains('\\')) {
          itemIssues.add('Unsupported reference: $reference');
          continue;
        }
        // Preserve unrelated document links. Import only recognized image and
        // snapshot companion-media destinations, through the shared scanner.
        final decoded = _localMediaDestination(reference);
        if (decoded == null) {
          if (occurrence.image) itemIssues.add('Unsafe reference: $reference');
          continue;
        }
        if (!occurrence.image && !decoded.contains('.attachments-')) continue;
        try {
          final asset = p.normalize(
            p.join(file.parent.path, p.joinAll(decoded.split('/'))),
          );
          await _within(root, asset);
          final assetFile = File(asset);
          if (await assetFile.length() > maximumManagedAssetBytes) {
            throw const FileSystemException('Media exceeds size limit.');
          }
          final digest = await sha256.bind(assetFile.openRead()).first;
          media[reference] = (
            path: asset,
            filename: p.basename(asset),
            digest: digest.toString(),
          );
        } on Object {
          itemIssues.add('Missing or unsafe media: $reference');
        }
      }
      final targetCategory = entry['category'] as String;
      final title = entry['title'] as String;
      final collision = repository.notes.any(
        (n) =>
            n.accountId == accountId &&
            n.title == title &&
            n.category == targetCategory &&
            n.syncState != NoteSyncState.deletedRemotely,
      );
      final digest = sha256.convert(utf8.encode(content)).toString();
      // This is an item fingerprint, not an account-wide import identity. The
      // durable reviewed operation namespaces it when an import is applied.
      final key = sha256
          .convert(utf8.encode('$root\u0000${entry['file']}\u0000$digest'))
          .toString();
      items.add(
        NotesImportItem(
          key: key,
          path: path,
          title: title,
          category: targetCategory,
          content: content,
          favorite: entry['favorite'] as bool? ?? false,
          activityMicros: entry['activityMicros'] as int?,
          serverModified: entry['serverModified'] as int?,
          collision: collision,
          media: media,
          issues: itemIssues,
        ),
      );
    }
    cancellation?.check();
    return NotesImportReview(root, items, issues);
  }

  String _itemKey(NotesImportReview review, NotesImportItem item) =>
      '${review.operationId}:${item.key}';

  /// Restart resumes a specific reviewed operation, with the original paths,
  /// fingerprints, selection and categories. A new review always gets a new ID.
  Future<NotesImportReview> resumeImport(
    String operationId,
    String accountId,
  ) async {
    final operation = await repository.store.importOperation(
      accountId,
      operationId,
    );
    if (operation == null) throw StateError('Import operation is unavailable.');
    final data =
        jsonDecode(operation['review'] as String) as Map<String, dynamic>;
    final review = NotesImportReview(
      operation['root'] as String,
      [
        for (final row in data['items'] as List)
          NotesImportItem(
            key: row['key'] as String,
            path: row['path'] as String,
            title: row['title'] as String,
            category: row['category'] as String,
            content: row['content'] as String,
            favorite: row['favorite'] as bool,
            activityMicros: row['activityMicros'] as int?,
            serverModified: row['serverModified'] as int?,
            collision: row['collision'] as bool,
            media: {
              for (final entry in (row['media'] as Map).entries)
                entry.key as String: (
                  path: entry.value['path'] as String,
                  filename: entry.value['filename'] as String,
                  digest: entry.value['digest'] as String,
                ),
            },
            issues: (row['issues'] as List).cast<String>(),
          )..selected = row['selected'] as bool,
      ],
      (data['issues'] as List).cast<String>(),
      operationId: operationId,
    );
    for (final item in review.items) {
      item.importedNoteId = await repository.store.importedNote(
        accountId,
        _itemKey(review, item),
      );
    }
    return review;
  }

  String _reviewJson(NotesImportReview review) => jsonEncode({
    'issues': review.issues,
    'items': [
      for (final item in review.items)
        {
          'key': item.key,
          'path': item.path,
          'title': item.title,
          'category': item.category,
          'content': item.content,
          'favorite': item.favorite,
          'activityMicros': item.activityMicros,
          'serverModified': item.serverModified,
          'collision': item.collision,
          'selected': item.selected,
          'issues': item.issues,
          'media': {
            for (final entry in item.media.entries)
              entry.key: {
                'path': entry.value.path,
                'filename': entry.value.filename,
                'digest': entry.value.digest,
              },
          },
        },
    ],
  });

  Future<List<NotesImportOutcome>> importReviewed(
    NotesImportReview review,
    String accountId, {
    required NotesTransferCancellation cancellation,
    void Function(int completed, int total)? onProgress,
  }) async {
    if (cancellation.cancelled) return [];
    await repository.store.beginImportOperation(
      accountId,
      review.operationId,
      review.root,
      _reviewJson(review),
    );
    final outcomes = <NotesImportOutcome>[];
    final selected = review.items.where((i) => i.selected).toList();
    onProgress?.call(0, selected.length);
    for (final item in selected) {
      if (cancellation.cancelled) break;
      try {
        final existing = await repository.store.importedNote(
          accountId,
          _itemKey(review, item),
        );
        if (existing != null) {
          outcomes.add(
            NotesImportOutcome(
              item.title,
              noteId: existing,
              alreadyImported: true,
            ),
          );
          onProgress?.call(outcomes.length, selected.length);
          continue;
        }
        await _within(review.root, item.path);
        final file = File(item.path);
        if (await file.length() > maximumDocumentBytes ||
            await file.readAsString() != item.content) {
          throw NotesTransferException(
            NotesTransferFailureReason.sourceChanged,
            'Document changed after review.',
            item.path,
          );
        }
        final media = <String, ({String filename, Uint8List bytes})>{};
        var total = 0;
        for (final entry in item.media.entries) {
          cancellation.check();
          await _within(review.root, entry.value.path);
          final asset = File(entry.value.path);
          final length = await asset.length();
          total += length;
          if (length > maximumManagedAssetBytes || total > 256 * 1024 * 1024) {
            throw NotesTransferException(
              NotesTransferFailureReason.mediaTooLarge,
              'Media exceeds import size limit.',
              entry.value.path,
            );
          }
          final bytes = await asset.readAsBytes();
          if (sha256.convert(bytes).toString() != entry.value.digest) {
            throw NotesTransferException(
              NotesTransferFailureReason.sourceChanged,
              'Media changed after review.',
              entry.value.path,
            );
          }
          media[entry.key] = (filename: entry.value.filename, bytes: bytes);
        }
        cancellation.check();
        final note = await repository.importLocal(
          accountId: accountId,
          sourceKey: _itemKey(review, item),
          title: item.title,
          category: item.category,
          content: item.content,
          favorite: item.favorite,
          activityMicros: item.activityMicros,
          modified: item.serverModified,
          media: media,
        );
        item.importedNoteId = note.localId;
        outcomes.add(NotesImportOutcome(item.title, noteId: note.localId));
      } on NotesTransferCancelled {
        break;
      } on Object catch (error) {
        outcomes.add(
          NotesImportOutcome(
            item.title,
            error: error.toString(),
            reason: notesTransferFailureReason(error),
            cause: error,
          ),
        );
      }
      onProgress?.call(outcomes.length, selected.length);
    }
    if (outcomes.length == selected.length &&
        outcomes.every((o) => o.error == null)) {
      await repository.store.completeImportOperation(
        accountId,
        review.operationId,
        [for (final item in selected) _itemKey(review, item)],
      );
    }
    return outcomes;
  }

  // Local document destinations may contain dot segments. Decode once before
  // resolving relative to the document, then enforce the selected-root/symlink
  // boundary in _within. Remote attachment validation remains deliberately strict.
  static String? _localMediaDestination(String reference) {
    final uri = Uri.tryParse(reference);
    if (uri == null ||
        uri.hasScheme ||
        uri.hasAuthority ||
        uri.hasQuery ||
        uri.hasFragment ||
        reference.contains('\\') ||
        RegExp(r'%(?![0-9a-fA-F]{2})').hasMatch(reference)) {
      return null;
    }
    try {
      final encoded = reference.replaceAllMapped(
        RegExp(r'[^\x00-\x7f]+'),
        (match) => Uri.encodeComponent(match[0]!),
      );
      final decoded = Uri.decodeComponent(encoded);
      if (decoded.isEmpty ||
          decoded.startsWith('/') ||
          decoded.contains('\\') ||
          RegExp(r'[\x00-\x1f\x7f]').hasMatch(decoded) ||
          decoded.split('/').first.contains(':')) {
        return null;
      }
      return decoded;
    } on FormatException {
      return null;
    }
  }

  static bool _markdown(String path) =>
      {'.md', '.markdown'}.contains(p.extension(path).toLowerCase());
  static String _relative(String root, String relative) {
    if (p.isAbsolute(relative) ||
        relative.contains('\\') ||
        relative.contains('\u0000') ||
        relative.split('/').any((s) => s == '..' || s.isEmpty)) {
      throw const FormatException('Unsafe import path.');
    }
    final path = p.normalize(p.join(root, relative));
    if (!p.isWithin(root, path)) {
      throw const FormatException('Import path escapes source.');
    }
    return path;
  }

  static Future<void> _within(String root, String path) async {
    if (!p.isWithin(root, path)) {
      throw const NotesTransferException(
        NotesTransferFailureReason.unsafeSource,
        'Import path escapes source.',
      );
    }
    await _safeAbsolute(path);
    final resolved = await File(path).resolveSymbolicLinks();
    if (!p.isWithin(root, resolved)) {
      throw const NotesTransferException(
        NotesTransferFailureReason.unsafeSource,
        'Import path escapes source.',
      );
    }
  }

  static Future<void> _safeAbsolute(String path) async {
    var current = p.normalize(p.absolute(path));
    while (true) {
      if (await FileSystemEntity.isLink(current)) {
        throw const NotesTransferException(
          NotesTransferFailureReason.unsafeSource,
          'Symbolic links are not allowed in transfers.',
        );
      }
      final parent = p.dirname(current);
      if (parent == current) break;
      current = parent;
    }
  }

  static String _uniqueName(
    String input,
    Set<String> used,
    String scope, {
    String extension = '',
  }) {
    var stem = input
        .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1f\x7f]'), '_')
        .trim()
        .replaceAll(RegExp(r'[. ]+$'), '');
    if (stem.isEmpty ||
        RegExp(
          r'^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\..*)?$',
          caseSensitive: false,
        ).hasMatch(stem)) {
      stem = 'note';
    }
    // Bound UTF-8 component bytes, leaving room for collision suffixes.
    while (utf8.encode(stem).length > 120) {
      stem = String.fromCharCodes(stem.runes.take(stem.runes.length - 1));
    }
    var name = '$stem$extension';
    var suffix = 1;
    while (!used.add('$scope:${normalizeNotesSearch(name)}')) {
      name = '$stem-${++suffix}$extension';
    }
    return name;
  }
}
