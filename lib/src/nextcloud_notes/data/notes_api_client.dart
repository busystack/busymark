import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../assets/asset_limits.dart';
import '../domain/notes_models.dart';
import '../domain/notes_retrieval.dart';
import 'notes_attachment_references.dart';
import 'server_uri.dart';

class NotesDownloadCancellation {
  final _cancelled = Completer<void>();
  Future<void> get whenCancelled => _cancelled.future;
  bool get isCancelled => _cancelled.isCompleted;
  void cancel() {
    if (!isCancelled) _cancelled.complete();
  }

  void check() {
    if (isCancelled) {
      throw const NotesException(
        NotesFailureCode.network,
        'Attachment download was cancelled.',
      );
    }
  }
}

class NotesListResult {
  const NotesListResult({
    required this.notes,
    required this.ids,
    this.etag,
    this.lastModified,
    this.notModified = false,
  });

  final List<NoteState> notes;
  final Set<int> ids;
  final String? etag;
  final String? lastModified;
  final bool notModified;
}

/// The authenticated official Notes API. Redirects are never followed.
class NotesApiClient {
  NotesApiClient({
    required http.Client client,
    required this.account,
    required String appPassword,
    this.timeout = const Duration(seconds: 30),
    this.onApiVersions,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now,
       _client = client,
       _authorization =
           'Basic ${base64Encode(utf8.encode('${account.loginName}:$appPassword'))}';

  final http.Client _client;
  final NextcloudAccount account;
  final String _authorization;
  final Duration timeout;
  final DateTime Function() clock;
  final Future<void> Function(String)? onApiVersions;

  /// Web navigation configuration, observed without sending any credential.
  /// This is not a Notes synchronization or collection retrieval request.
  Future<bool> noteWebPrettyUrls() async {
    try {
      final request = http.Request(
        'GET',
        nextcloudEndpoint(account.server, 'index.php/login'),
      )..followRedirects = false;
      final response = await _client.send(request).timeout(timeout);
      if (response.statusCode != 200) {
        throw const FormatException('Web route unavailable.');
      }
      final bytes = <int>[];
      final input = StreamIterator(response.stream);
      final bodyDeadline = Stopwatch()..start();
      try {
        while (await input.moveNext().timeout(timeout - bodyDeadline.elapsed)) {
          bytes.addAll(input.current);
          if (bytes.length > 2 * 1024 * 1024) {
            throw const FormatException('Web configuration too large.');
          }
        }
      } finally {
        await input.cancel();
      }
      final source = utf8.decode(bytes);
      final config = RegExp(
        r'var\s+_oc_config\s*=\s*(\{[^\n]*\})\s*;',
      ).firstMatch(source);
      final value = config == null
          ? null
          : jsonDecode(config[1]!)['modRewriteWorking'];
      if (value is! bool) throw const FormatException('Web route unconfirmed.');
      return value;
    } on Object {
      throw const NotesException(
        NotesFailureCode.network,
        'The installation’s note web route could not be verified. Manual URLs remain available.',
        scope: NotesRequestScope.account,
      );
    }
  }

  NotesRequestScope _scope(http.BaseRequest request) =>
      request.url.path.contains('/attachment/')
      ? NotesRequestScope.attachment
      : request.url.path.endsWith('/settings')
      ? NotesRequestScope.settings
      : request.url.path.endsWith('/notes')
      ? NotesRequestScope.collection
      : NotesRequestScope.note;
  Future<void> _observe(Map<String, String> headers) async {
    final value = headers.entries
        .where((e) => e.key.toLowerCase() == 'x-notes-api-versions')
        .firstOrNull
        ?.value;
    if (value != null) await onApiVersions?.call(value);
  }

  Uri _endpoint(String path, [Map<String, String>? query]) => nextcloudEndpoint(
    account.server,
    'index.php/apps/notes/api/$path',
    queryParameters: query,
  );

  Future<http.Response> _send(http.BaseRequest request) async {
    request.followRedirects = false;
    request.headers['Authorization'] = _authorization;
    request.headers['Accept'] = 'application/json';
    try {
      final response = await http.Response.fromStream(
        await _client.send(request).timeout(timeout),
      ).timeout(timeout);
      await _observe(response.headers);
      if (response.statusCode >= 300 &&
          response.statusCode < 400 &&
          response.statusCode != 304) {
        throw const NotesException(
          NotesFailureCode.authentication,
          'The server redirected an authenticated request. Reconnect using its canonical URL.',
        );
      }
      return response;
    } on NotesException catch (error) {
      throw error.inScope(_scope(request));
    } on TimeoutException {
      throw NotesException(
        NotesFailureCode.network,
        'The Nextcloud request timed out. Local changes are preserved.',
        scope: _scope(request),
      );
    } on http.ClientException {
      throw NotesException(
        NotesFailureCode.network,
        'Nextcloud is unreachable. Local changes are preserved.',
        scope: _scope(request),
      );
    } on IOException {
      throw NotesException(
        NotesFailureCode.network,
        'Nextcloud is unreachable. Local changes are preserved.',
        scope: _scope(request),
      );
    }
  }

  static String? header(http.Response response, String name) {
    final lower = name.toLowerCase();
    for (final entry in response.headers.entries) {
      if (entry.key.toLowerCase() == lower) return entry.value;
    }
    return null;
  }

  static dynamic _json(
    http.Response response, {
    NotesRequestScope scope = NotesRequestScope.note,
  }) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw NotesException(
        NotesFailureCode.invalidResponse,
        'Nextcloud returned invalid JSON.',
        scope: scope,
      );
    }
  }

  static NoteState _note(http.Response response, {int? expectedId}) {
    final json = _json(response);
    if (json is! Map<String, dynamic>) {
      throw const NotesException(
        NotesFailureCode.invalidResponse,
        'Nextcloud returned an invalid note.',
      );
    }
    final note = NoteState.fromJson(json);
    if (expectedId != null && note.id != expectedId) {
      throw const NotesException(
        NotesFailureCode.invalidResponse,
        'Nextcloud returned a different note.',
      );
    }
    return note;
  }

  void _check(
    http.Response response, {
    int? expectedId,
    NotesRequestScope scope = NotesRequestScope.note,
  }) {
    final status = response.statusCode;
    if (status >= 200 && status < 300) return;
    final (code, message) = switch (status) {
      401 => (
        NotesFailureCode.authentication,
        'Reconnect to Nextcloud to resume synchronization.',
      ),
      403 => (
        NotesFailureCode.forbidden,
        'Nextcloud does not permit this change. The note may be read-only.',
      ),
      404 => (
        NotesFailureCode.missing,
        'The note or attachment no longer exists on Nextcloud.',
      ),
      429 => (
        NotesFailureCode.throttled,
        'Nextcloud requested a pause before retrying. Local changes are preserved.',
      ),
      412 => (
        NotesFailureCode.conflict,
        'This note changed on Nextcloud. Resolve the conflict before synchronizing.',
      ),
      423 => (
        NotesFailureCode.locked,
        'Nextcloud has locked this note. Local changes are preserved; retry after the lock is released.',
      ),
      507 => (
        NotesFailureCode.storageFull,
        'Nextcloud has insufficient storage. Local changes are preserved.',
      ),
      >= 500 => (
        NotesFailureCode.server,
        'Nextcloud returned server error $status. Local changes are preserved.',
      ),
      _ => (
        NotesFailureCode.rejected,
        'Nextcloud rejected this request (HTTP $status). Local changes are preserved.',
      ),
    };
    NoteState? remote;
    if (status == 412) {
      try {
        remote = _note(response, expectedId: expectedId);
      } on NotesException {
        /* Fetch fresh state separately. */
      }
    }
    throw NotesException(
      code,
      message,
      statusCode: status,
      remote: remote,
      scope: scope,
      retryNotBefore: retryAfter(header(response, 'Retry-After'), clock()),
    );
  }

  /// Collects every chunk before returning; interrupted lists never imply deletion.
  Future<NotesListResult> list({
    int chunkSize = 100,
    bool forceFull = false,
  }) async {
    final notes = <int, NoteState>{};
    final cursors = <String>{};
    String? cursor;
    String? modified;
    String? etag;
    for (var chunk = 0; chunk < 10000; chunk++) {
      final query = <String, String>{'chunkSize': '$chunkSize'};
      if (!forceFull && account.lastModified != null) {
        try {
          query['pruneBefore'] =
              '${HttpDate.parse(account.lastModified!).millisecondsSinceEpoch ~/ 1000}';
        } on HttpException {
          // Invalid persisted checkpoint safely triggers an unpruned list.
        }
      }
      if (cursor != null) query['chunkCursor'] = cursor;
      final request = http.Request('GET', _endpoint('v1/notes', query));
      if (!forceFull && cursor == null && account.listEtag != null) {
        request.headers['If-None-Match'] = account.listEtag!;
      }
      final response = await _send(request);
      if (response.statusCode == 304 && cursor == null) {
        return const NotesListResult(notes: [], ids: {}, notModified: true);
      }
      _check(response, scope: NotesRequestScope.collection);
      final json = _json(response, scope: NotesRequestScope.collection);
      if (json is! List) {
        throw const NotesException(
          NotesFailureCode.invalidResponse,
          'Nextcloud returned an invalid notes list.',
          scope: NotesRequestScope.collection,
        );
      }
      final ids = <int>{};
      for (final item in json) {
        if (item is! Map<String, dynamic> ||
            item['id'] is! int ||
            (item['id'] as int) <= 0) {
          throw const NotesException(
            NotesFailureCode.invalidResponse,
            'Nextcloud returned an invalid note identifier.',
            scope: NotesRequestScope.collection,
          );
        }
        ids.add(item['id'] as int);
        if (item.containsKey('etag') || item.containsKey('content')) {
          final NoteState note;
          try {
            note = NoteState.fromJson(item);
          } on NotesException catch (error) {
            throw error.inScope(NotesRequestScope.collection);
          }
          notes[note.id] = note;
        }
      }
      modified ??= header(response, 'Last-Modified');
      etag = header(response, 'ETag');
      cursor = header(response, 'X-Notes-Chunk-Cursor');
      if (cursor == null || cursor.isEmpty) {
        // The final response enumerates the current collection, including
        // pruned and already delivered notes. Earlier pages can contain notes
        // that no longer exist when this inventory is sampled.
        return NotesListResult(
          notes: notes.values.where((note) => ids.contains(note.id)).toList(),
          ids: ids,
          etag: etag,
          lastModified: modified,
        );
      }
      if (!cursors.add(cursor)) {
        throw const NotesException(
          NotesFailureCode.invalidResponse,
          'Nextcloud repeated a notes chunk cursor.',
          scope: NotesRequestScope.collection,
        );
      }
    }
    throw const NotesException(
      NotesFailureCode.invalidResponse,
      'Nextcloud returned too many notes chunks.',
      scope: NotesRequestScope.collection,
    );
  }

  Future<NoteState> get(int id) async {
    final result = await retrieve(id);
    return (result as NotesReturned).note;
  }

  Future<NotesGetResult> retrieve(int id, {NoteState? cached}) async {
    if (id <= 0 || (cached != null && cached.id != id)) {
      throw ArgumentError(
        'The cached representation must belong to this note.',
      );
    }
    final request = http.Request('GET', _endpoint('v1/notes/$id'));
    if (cached != null && !cached.error) {
      request.headers['If-None-Match'] = '"${cached.etag}"';
    }
    final response = await _send(request);
    if (response.statusCode == 304) {
      if (cached == null || cached.error) {
        throw const NotesException(
          NotesFailureCode.invalidResponse,
          'Nextcloud returned 304 without a cached server representation.',
        );
      }
      return NotesNotModified(cached);
    }
    _check(response, expectedId: id);
    return NotesReturned(_note(response, expectedId: id));
  }

  Future<NotesProjection> getProjection(
    int id,
    NotesRetrievalScope scope,
  ) async {
    if (id <= 0 || scope.category != null) {
      throw ArgumentError('Invalid note query.');
    }
    final response = await _send(
      http.Request('GET', _endpoint('v1/notes/$id', scope.query)),
    );
    _check(response, expectedId: id);
    final value = _json(response);
    if (value is! Map<String, dynamic>) {
      throw const NotesException(
        NotesFailureCode.invalidResponse,
        'Invalid projected note.',
      );
    }
    final note = NotesProjection.fromJson(value);
    if (note.id != null && note.id != id ||
        note.id == null && !scope.exclude.contains('id')) {
      throw const NotesException(
        NotesFailureCode.invalidResponse,
        'Nextcloud returned a different note.',
      );
    }
    return note;
  }

  Future<NotesQueryResult> query(
    NotesRetrievalScope scope, {
    int chunkSize = 100,
  }) async {
    if (chunkSize <= 0) throw ArgumentError.value(chunkSize);
    final notes = <int, NotesProjection>{};
    final unidentified = <NotesProjection>[];
    final cursors = <String>{};
    String? cursor;
    for (var chunk = 0; chunk < 10000; chunk++) {
      final response = await _send(
        http.Request(
          'GET',
          _endpoint('v1/notes', {
            ...scope.query,
            'chunkSize': '$chunkSize',
            if (cursor != null) 'chunkCursor': cursor,
          }),
        ),
      );
      _check(response, scope: NotesRequestScope.collection);
      final value = _json(response, scope: NotesRequestScope.collection);
      if (value is! List) {
        throw const NotesException(
          NotesFailureCode.invalidResponse,
          'Invalid projected notes list.',
          scope: NotesRequestScope.collection,
        );
      }
      for (final item in value) {
        if (item is! Map<String, dynamic>) {
          throw const NotesException(
            NotesFailureCode.invalidResponse,
            'Invalid projected note.',
            scope: NotesRequestScope.collection,
          );
        }
        final NotesProjection note;
        try {
          note = NotesProjection.fromJson(item);
        } on NotesException catch (error) {
          throw error.inScope(NotesRequestScope.collection);
        }
        if (note.id == null) {
          if (!scope.exclude.contains('id')) {
            throw const NotesException(
              NotesFailureCode.invalidResponse,
              'Missing projected note identifier.',
              scope: NotesRequestScope.collection,
            );
          }
          unidentified.add(note);
          continue;
        }
        if (scope.exclude.contains('id') && note.values.length == 1) continue;
        // The final chunk repeats earlier IDs without their fields.
        if (!notes.containsKey(note.id) || note.values.length > 1) {
          notes[note.id!] = note;
        }
      }
      cursor = header(response, 'X-Notes-Chunk-Cursor');
      if (cursor == null || cursor.isEmpty) {
        return NotesQueryResult(
          scope: scope,
          notes: [...notes.values, ...unidentified],
        );
      }
      if (!cursors.add(cursor)) break;
    }
    throw const NotesException(
      NotesFailureCode.invalidResponse,
      'Invalid projected notes continuation.',
      scope: NotesRequestScope.collection,
    );
  }

  static Map<String, Object> writable(NextcloudNote note) => {
    'content': note.content,
    'title': note.title,
    'category': note.category,
    'favorite': note.favorite,
    if (note.localActivityMicros != null || note.modified > 0)
      'modified': note.localActivityMicros == null
          ? note.modified
          : note.localActivityMicros! ~/ 1000000,
  };

  static Future<Map<String, Object>> creationAttributes(
    NextcloudNote note,
  ) async {
    final attributes = writable(note);
    // A new note needs its server ID before its attachments can be uploaded.
    // Private staging references must never be stored on Nextcloud.
    final references = await scanNotesAttachmentReferences(note.content);
    attributes['content'] =
        replaceNotesAttachmentReferences(note.content, references, {
          for (final reference in references)
            if (reference.reference.startsWith('busymark-attachment:'))
              reference.reference: '',
        });
    return attributes;
  }

  Future<NoteState> create(NextcloudNote note) async {
    final request = http.Request('POST', _endpoint('v1/notes'))
      ..headers['Content-Type'] = 'application/json'
      ..body =
          note.creationAttempt?.wireBody ??
          jsonEncode(await creationAttributes(note));
    final response = await _send(request);
    _check(response, scope: NotesRequestScope.collection);
    return _note(response);
  }

  Future<NoteState> update(NextcloudNote note) async {
    if (!note.readonly &&
        note.content.contains('busymark-attachment:') &&
        (await scanNotesAttachmentReferences(
          note.content,
        )).any((r) => r.reference.startsWith('busymark-attachment:'))) {
      throw const NotesException(
        NotesFailureCode.conflict,
        'A staged attachment must finish publication or its reference must be removed before this note can be updated.',
      );
    }
    if (note.serverId == null || note.etag == null) {
      throw const NotesException(
        NotesFailureCode.conflict,
        'A server reference state is required before updating a note.',
      );
    }
    // Stable Helper.php compares against quoted JSON etags. HTTP ETags are quoted.
    final request = http.Request('PUT', _endpoint('v1/notes/${note.serverId}'))
      ..headers['If-Match'] = '"${note.etag}"'
      ..headers['Content-Type'] = 'application/json'
      ..body = jsonEncode(
        note.readonly ? {'favorite': note.favorite} : writable(note),
      );
    final response = await _send(request);
    _check(response, expectedId: note.serverId);
    return _note(response, expectedId: note.serverId);
  }

  Future<void> delete(int id) async {
    final response = await _send(
      http.Request('DELETE', _endpoint('v1/notes/$id')),
    );
    _check(response, expectedId: id);
  }

  Future<String> uploadAttachment(
    int id,
    String filename,
    Uint8List bytes,
  ) async {
    final request =
        http.MultipartRequest('POST', _endpoint('v1.4/attachment/$id'))
          ..files.add(
            http.MultipartFile.fromBytes('file', bytes, filename: filename),
          );
    final response = await _send(request);
    _check(response, scope: NotesRequestScope.attachment);
    final json = _json(response, scope: NotesRequestScope.attachment);
    if (json is! Map ||
        json['filename'] is! String ||
        !isSafeAttachmentPath(json['filename'] as String) ||
        !isNoteAttachmentPath(id, json['filename'] as String)) {
      throw const NotesException(
        NotesFailureCode.invalidResponse,
        'Nextcloud returned an unsafe attachment filename.',
        scope: NotesRequestScope.attachment,
      );
    }
    return json['filename'] as String;
  }

  /// Streams into a private sibling and publishes only a complete bounded file.
  Future<File> fetchAttachment(
    int id,
    String path, {
    required File destination,
    String category = '',
    NotesDownloadCancellation? cancellation,
  }) async {
    final normalizedPath = _normalizedAttachmentReadPath(path, category);
    if (normalizedPath == null) {
      throw const NotesException(
        NotesFailureCode.unsafeReference,
        'This attachment reference is unsafe.',
      );
    }
    final cancel = cancellation ?? NotesDownloadCancellation();
    final abort = Completer<void>();
    final request =
        http.AbortableRequest(
            'GET',
            _endpoint('v1.4/attachment/$id', {'path': normalizedPath}),
            abortTrigger: Future.any([cancel.whenCancelled, abort.future]),
          )
          ..headers['Authorization'] = _authorization
          ..followRedirects = false;
    Directory? partialDirectory;
    RandomAccessFile? output;
    StreamIterator<List<int>>? input;
    try {
      cancel.check();
      final response = await _client.send(request).timeout(timeout);
      // Register the stream before checking status/headers so every exit cancels it.
      input = StreamIterator(response.stream.timeout(timeout));
      cancel.check();
      await _observe(response.headers);
      if (response.statusCode >= 300 && response.statusCode < 400) {
        throw const NotesException(
          NotesFailureCode.authentication,
          'Nextcloud redirected an authenticated attachment request. Reconnect using its canonical HTTPS URL.',
        );
      }
      _check(
        http.Response('', response.statusCode, headers: response.headers),
        scope: NotesRequestScope.attachment,
      );
      if (response.statusCode != 200) {
        throw const NotesException(
          NotesFailureCode.invalidResponse,
          'Nextcloud returned an incomplete attachment.',
        );
      }
      final lengthHeader = response.headers.entries
          .where((entry) => entry.key.toLowerCase() == 'content-length')
          .firstOrNull
          ?.value;
      final declaredLength = lengthHeader == null
          ? response.contentLength
          : int.tryParse(lengthHeader);
      if (lengthHeader != null &&
          (declaredLength == null || declaredLength < 0)) {
        throw const NotesException(
          NotesFailureCode.invalidResponse,
          'Nextcloud returned an invalid attachment length.',
        );
      }
      if (declaredLength != null && declaredLength > maximumManagedAssetBytes) {
        throw const NotesException(
          NotesFailureCode.unsupported,
          'The attachment exceeds BusyMark’s 100 MiB asset limit.',
        );
      }
      if (await FileSystemEntity.isLink(destination.path) ||
          await FileSystemEntity.isLink(destination.parent.path)) {
        throw const NotesException(
          NotesFailureCode.unsafeReference,
          'The attachment cache destination is unsafe.',
        );
      }
      partialDirectory = await destination.parent.createTemp('.download-');
      if (Platform.isLinux) {
        final permission = await Process.run('chmod', [
          '700',
          partialDirectory.path,
        ]);
        if (permission.exitCode != 0) {
          throw const FileSystemException('Cannot protect download.');
        }
      }
      final partial = File('${partialDirectory.path}/attachment.part');
      output = await partial.open(mode: FileMode.write);
      var received = 0;
      while (await Future.any([
        input.moveNext(),
        cancel.whenCancelled.then<bool>((_) {
          cancel.check();
          return false;
        }),
      ])) {
        cancel.check();
        final chunk = input.current;
        received += chunk.length;
        if (received > maximumManagedAssetBytes) {
          throw const NotesException(
            NotesFailureCode.unsupported,
            'The attachment exceeds BusyMark’s 100 MiB asset limit.',
          );
        }
        await output.writeFrom(chunk);
      }
      cancel.check();
      if (declaredLength != null && received != declaredLength) {
        throw const NotesException(
          NotesFailureCode.invalidResponse,
          'The attachment download was incomplete.',
        );
      }
      await output.flush();
      await output.close();
      output = null;
      if (Platform.isLinux) {
        final permission = await Process.run('chmod', ['600', partial.path]);
        if (permission.exitCode != 0) {
          throw const FileSystemException('Cannot protect download.');
        }
      }
      cancel.check();
      return await partial.rename(destination.path);
    } on NotesException catch (error) {
      throw error.inScope(NotesRequestScope.attachment);
    } on TimeoutException {
      throw const NotesException(
        NotesFailureCode.network,
        'The attachment download timed out.',
        scope: NotesRequestScope.attachment,
      );
    } on http.ClientException {
      cancel.check();
      throw const NotesException(
        NotesFailureCode.network,
        'The attachment download was interrupted.',
        scope: NotesRequestScope.attachment,
      );
    } on IOException {
      throw const NotesException(
        NotesFailureCode.network,
        'The attachment could not be downloaded safely.',
        scope: NotesRequestScope.attachment,
      );
    } finally {
      if (!abort.isCompleted) abort.complete();
      await input?.cancel();
      await output?.close();
      if (partialDirectory != null) {
        await partialDirectory.delete(recursive: true);
      }
    }
  }

  Future<void> deleteAttachment(int id, String path) async {
    if (!account.supportsAttachmentDeletion) {
      throw const NotesException(
        NotesFailureCode.unsupported,
        'Remote attachment cleanup is unavailable: it requires a verified Notes version of 6.1.0 or newer. Notes and attachment upload/download remain available.',
      );
    }
    if (!isManagedNoteAttachmentPath(id, path)) {
      throw const NotesException(
        NotesFailureCode.unsafeReference,
        'Only this note’s managed attachments can be deleted.',
      );
    }
    final request = http.Request('DELETE', _endpoint('v1.4/attachment/$id'))
      ..headers['Content-Type'] = 'application/json'
      ..body = jsonEncode({'path': path});
    final response = await _send(request);
    _check(response, scope: NotesRequestScope.attachment);
  }

  Future<NotesSettings> getSettings() async {
    final response = await _send(http.Request('GET', _endpoint('v1/settings')));
    _check(response, scope: NotesRequestScope.settings);
    return NotesSettings.fromJson(
      _json(response, scope: NotesRequestScope.settings),
    );
  }

  Future<NotesSettings> updateSettings(Map<String, String> patch) async {
    if (patch.keys.any((key) => key != 'notesPath' && key != 'fileSuffix')) {
      throw ArgumentError('Unknown Notes setting.');
    }
    final request = http.Request('PUT', _endpoint('v1/settings'))
      ..headers['Content-Type'] = 'application/json'
      ..body = jsonEncode(patch);
    final response = await _send(request);
    _check(response, scope: NotesRequestScope.settings);
    return NotesSettings.fromJson(
      _json(response, scope: NotesRequestScope.settings),
    );
  }
}

/// Decode Markdown destinations once; API paths always remain raw.
bool isSafeAttachmentReference(String reference) =>
    canonicalAttachmentReference(reference) != null;

bool isSafeAttachmentPath(String path) {
  if (path.isEmpty ||
      path.startsWith('/') ||
      path.contains('\\') ||
      RegExp(r'[\x00-\x1f\x7f]').hasMatch(path)) {
    return false;
  }
  // A colon in the first segment could be a URI scheme. Percent characters are opaque.
  if (path.split('/').first.contains(':')) return false;
  return path
      .split('/')
      .every((part) => part.isNotEmpty && part != '.' && part != '..');
}

String? canonicalAttachmentReference(String reference) {
  final raw = _decodeAttachmentReference(reference);
  return raw != null && isSafeAttachmentPath(raw) ? raw : null;
}

/// Resolves the traversal budget against the server category, leaving the raw
/// path relative to that category for the Notes endpoint.
String? canonicalAttachmentReadReference(String reference, String category) {
  if (RegExp(r'%2f', caseSensitive: false).hasMatch(reference)) return null;
  final raw = _decodeAttachmentReference(reference);
  return raw == null ? null : _normalizedAttachmentReadPath(raw, category);
}

String? _normalizedAttachmentReadPath(String path, String category) {
  final rawParts = path.split('/');
  if (rawParts.any((part) => part.isEmpty) ||
      path.contains('\\') ||
      RegExp(r'[\x00-\x1f\x7f]').hasMatch(path) ||
      rawParts.last == '.' ||
      rawParts.last == '..') {
    return null;
  }
  // Drop single-dot components before evaluating parent components. The
  // server processes parent segments before the filesystem resolves dots.
  final parts = rawParts.where((part) => part != '.').toList();
  if (parts.first.contains(':')) return null;
  final folders = category.isEmpty ? <String>[] : category.split('/');
  if (folders.any((part) => part.isEmpty || part == '.' || part == '..') ||
      category.contains('\\') ||
      RegExp(r'[\x00-\x1f\x7f]').hasMatch(category)) {
    return null;
  }
  var depth = folders.length;
  for (final part in parts) {
    if (part == '..') {
      if (depth == 0) return null;
      depth--;
    } else {
      depth++;
    }
  }
  return parts.join('/');
}

String? _decodeAttachmentReference(String reference) {
  final uri = Uri.tryParse(reference);
  if (uri == null ||
      uri.hasScheme ||
      uri.hasAuthority ||
      uri.hasQuery ||
      uri.hasFragment ||
      reference.contains('\\')) {
    return null;
  }
  // Uri.parse tolerates stray percent signs; a destination must be valid encoding.
  if (RegExp(r'%(?![0-9a-fA-F]{2})').hasMatch(reference)) return null;
  try {
    // Escape literal Unicode before decoding exactly once. Do not use uri.path:
    // Uri.parse normalizes dot segments before traversal can be validated.
    final encoded = reference.replaceAllMapped(
      RegExp(r'[^\x00-\x7f]+'),
      (match) => Uri.encodeComponent(match[0]!),
    );
    return Uri.decodeComponent(encoded);
  } on FormatException {
    return null;
  }
}

String attachmentMarkdownReference(String path) => path
    .split('/')
    .map(
      (part) => Uri.encodeComponent(
        part,
      ).replaceAll('(', '%28').replaceAll(')', '%29'),
    )
    .join('/');

bool isNoteAttachmentPath(int id, String path) =>
    !path.contains('/') && isSafeAttachmentPath(path) ||
    isManagedNoteAttachmentPath(id, path);

bool isManagedNoteAttachmentPath(int id, String path) =>
    path.startsWith('.attachments.$id/') &&
    path.split('/').length == 2 &&
    isSafeAttachmentPath(path);

/// RFC 9110: retain a server deadline, including long delays; never clamp earlier.
DateTime? retryAfter(String? value, DateTime now) {
  if (value == null) return null;
  final text = value.trim();
  if (RegExp(r'^\d+$').hasMatch(text)) {
    final seconds = int.tryParse(text);
    if (seconds == null || seconds > 8640000000000) {
      return DateTime.utc(275760, 1, 1);
    }
    final maximum = DateTime.utc(275760, 1, 1);
    if (seconds > maximum.difference(now.toUtc()).inSeconds) return maximum;
    return now.add(Duration(seconds: seconds));
  }
  try {
    final deadline = HttpDate.parse(text);
    return deadline.isAfter(now) ? deadline : now;
  } on HttpException {
    return null;
  }
}
