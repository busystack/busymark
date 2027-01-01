import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import 'resource_descriptor.dart';

final class ResourceCancelled implements Exception {
  const ResourceCancelled();
}

final class ResourceCancellation {
  bool _cancelled = false;
  final _callbacks = <void Function()>{};

  bool get isCancelled => _cancelled;

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    final callbacks = _callbacks.toList();
    _callbacks.clear();
    for (final callback in callbacks) {
      callback();
    }
  }

  void throwIfCancelled() {
    if (_cancelled) throw const ResourceCancelled();
  }

  void register(void Function() callback) {
    if (_cancelled) {
      callback();
    } else {
      _callbacks.add(callback);
    }
  }

  void unregister(void Function() callback) => _callbacks.remove(callback);

  Future<T> wait<T>(Future<T> operation, [Duration? timeout]) async {
    final cancelled = Completer<T>();
    void abort() => cancelled.completeError(const ResourceCancelled());
    register(abort);
    try {
      final pending = Future.any([cancelled.future, operation]);
      final result = await (timeout == null
          ? pending
          : pending.timeout(timeout));
      throwIfCancelled();
      return result;
    } finally {
      unregister(abort);
    }
  }
}

bool isResourceHttpsSource(Uri uri) =>
    uri.scheme == 'https' && uri.userInfo.isEmpty && uri.port == 443;

/// Applies backpressure to the response stream and waits for each disk write.
Future<void> receiveResourceFile({
  required Stream<List<int>> bytes,
  required File destination,
  required int maximumBytes,
  required ResourceCancellation cancellation,
  int? expectedBytes,
  void Function(int receivedBytes)? onProgress,
  Duration inactivityTimeout = const Duration(seconds: 15),
  Duration maximumDuration = const Duration(minutes: 4),
}) async {
  final iterator = StreamIterator(bytes);
  final elapsed = Stopwatch()..start();
  RandomAccessFile? output;
  var received = 0;
  try {
    cancellation.throwIfCancelled();
    output = await destination.open(mode: FileMode.write);
    while (true) {
      final remaining = maximumDuration - elapsed.elapsed;
      if (remaining <= Duration.zero) {
        throw TimeoutException('Resource transfer timed out.');
      }
      if (!await cancellation.wait(
        iterator.moveNext(),
        remaining < inactivityTimeout ? remaining : inactivityTimeout,
      )) {
        break;
      }
      final chunk = iterator.current;
      received += chunk.length;
      if (received > maximumBytes) {
        throw const FormatException('Resource exceeded its size limit.');
      }
      await output.writeFrom(chunk);
      onProgress?.call(received);
      cancellation.throwIfCancelled();
    }
    if (received == 0 || (expectedBytes != null && received != expectedBytes)) {
      throw const FormatException('Resource transfer was incomplete.');
    }
    await output.flush();
    cancellation.throwIfCancelled();
  } finally {
    try {
      await iterator.cancel();
    } finally {
      await output?.close();
    }
  }
}

Future<String> resourceFileDigest(File file) async =>
    (await sha256.bind(file.openRead()).first).toString();

Future<void> verifyResourceFile(
  File file,
  ResourceFile expected, {
  int? maximumBytes,
}) async {
  if (await FileSystemEntity.type(file.path, followLinks: false) !=
      FileSystemEntityType.file) {
    throw FileSystemException('Resource file is missing or unsafe', file.path);
  }
  final bytes = await file.length();
  if (bytes <= 0 ||
      bytes != expected.bytes ||
      (maximumBytes != null && bytes > maximumBytes)) {
    throw FileSystemException('Resource file has an invalid size', file.path);
  }
  if (await resourceFileDigest(file) != expected.sha256) {
    throw const FormatException('Resource file checksum mismatch.');
  }
}

/// Follows redirects only within the adapter's approved HTTPS sources.
Future<void> downloadResourceFile({
  required http.Client client,
  required ResourceFile file,
  required File destination,
  required bool Function(Uri) allowsSource,
  required ResourceCancellation cancellation,
  void Function(int)? onProgress,
}) async {
  const timeout = Duration(seconds: 30);
  var uri = file.source!;
  final abort = Completer<void>();
  void abortRequest() => abort.complete();
  cancellation.register(abortRequest);
  try {
    for (var redirects = 0; redirects <= 5; redirects++) {
      if (!isResourceHttpsSource(uri) || !allowsSource(uri)) {
        throw FormatException('Resource download source is not allowed.', uri);
      }
      cancellation.throwIfCancelled();
      final request =
          http.AbortableRequest('GET', uri, abortTrigger: abort.future)
            ..followRedirects = false
            ..headers[HttpHeaders.acceptEncodingHeader] = 'identity';
      final response = await cancellation.wait(client.send(request), timeout);
      final status = response.statusCode;
      if (status == HttpStatus.ok) {
        if (response.contentLength case final length?
            when length != file.bytes) {
          unawaited(response.stream.listen(null).cancel());
          throw const FormatException(
            'Resource download size does not match its catalog.',
          );
        }
        await receiveResourceFile(
          bytes: response.stream,
          destination: destination,
          maximumBytes: file.bytes,
          expectedBytes: file.bytes,
          cancellation: cancellation,
          onProgress: onProgress,
        );
        return;
      }
      unawaited(response.stream.listen(null).cancel());
      final location = response.headers['location'];
      if (status < 300 || status >= 400 || location == null) {
        throw HttpException(
          'Resource download returned HTTP $status.',
          uri: uri,
        );
      }
      uri = uri.resolve(location);
    }
    throw HttpException('Too many resource download redirects.', uri: uri);
  } on http.ClientException catch (error) {
    cancellation.throwIfCancelled();
    throw HttpException(error.message, uri: uri);
  } finally {
    cancellation.unregister(abortRequest);
    if (!abort.isCompleted) abortRequest();
  }
}
