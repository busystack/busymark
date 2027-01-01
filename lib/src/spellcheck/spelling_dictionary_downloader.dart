import 'dart:convert';
import 'dart:io';

import 'package:http/io_client.dart';
import 'package:path/path.dart' as p;

import '../resources/resource_descriptor.dart';
import '../resources/resource_transfer.dart';
import '../resources/resource_storage.dart';

import 'spelling_catalog.dart';
import 'spelling_dictionary_installer.dart';
import 'spelling_publication.dart';

typedef SpellingDictionaryDownloadCancelled = ResourceCancelled;
typedef SpellingDictionaryDownloadCancellation = ResourceCancellation;

typedef SpellingDictionaryDownloadProgress =
    void Function(int receivedBytes, int totalBytes);

typedef SpellingDictionaryFileDownload =
    Future<void> Function({
      required Uri source,
      required File destination,
      required int expectedBytes,
      required SpellingDictionaryDownloadCancellation cancellation,
      required void Function(int receivedBytes) onProgress,
    });

/// Downloads exactly one catalog pair and publishes it through the shared pair
/// installer used by local imports.
final class SpellingDictionaryDownloader {
  const SpellingDictionaryDownloader({
    this.installer = const SpellingDictionaryPairInstaller(),
    this.downloadFile = _downloadFile,
  });

  final SpellingDictionaryPairInstaller installer;
  final SpellingDictionaryFileDownload downloadFile;

  Future<SpellingDictionaryInstallation> install({
    required SpellingDictionaryResource resource,
    required String downloadedRoot,
    required Future<String> Function(
      String affPath,
      String dicPath,
      String? knownValidProbe,
    )
    validateNativePair,
    required SpellingDictionaryDownloadCancellation cancellation,
    required SpellingDictionaryDownloadProgress onProgress,
    bool replaceExisting = false,
    Future<bool> Function(Directory)? mayReplace,
  }) async {
    cancellation.throwIfCancelled();
    final root = Directory(p.normalize(p.absolute(downloadedRoot)));
    const storage = ResourceStorage();
    final target = storage.destination(
      root,
      safeSpellingResourceName(resource.resourceId),
    );
    return storage.transfer(target, () async {
      cancellation.throwIfCancelled();
      final current = await storage.inspect(
        target,
        () => _current(target, resource),
        cancellation: cancellation,
      );
      cancellation.throwIfCancelled();
      if (current != null) return current;
      return installer.installStaged(
        spec: SpellingDictionaryInstallSpec.downloaded(resource),
        destinationRoot: root.path,
        validateNativePair: validateNativePair,
        cancellation: cancellation,
        replaceExisting: replaceExisting,
        mayReplace: mayReplace,
        populate: (stage) async {
          var received = 0;
          for (final file in resource.descriptor.files) {
            cancellation.throwIfCancelled();
            final destination = File(p.join(stage.path, file.name));
            await downloadFile(
              source: file.source!,
              destination: destination,
              expectedBytes: file.bytes,
              cancellation: cancellation,
              onProgress: (bytes) =>
                  onProgress(received + bytes, resource.downloadSize),
            );
            received += file.bytes;
          }
        },
      );
    }, cancellation: cancellation);
  }

  Future<SpellingDictionaryInstallation?> _current(
    Directory target,
    SpellingDictionaryResource resource,
  ) async {
    final manifest = File(p.join(target.path, 'manifest.json'));
    if (await FileSystemEntity.type(manifest.path, followLinks: false) !=
        FileSystemEntityType.file) {
      return null;
    }
    try {
      final installed = SpellingDictionaryInstallation.fromJson(
        (jsonDecode(await manifest.readAsString()) as Map)
            .cast<String, Object?>(),
        rootPath: target.path,
        installedBytes: await const ResourceStorage().installedBytes(target),
      );
      if (installed.imported ||
          installed.resourceId != resource.resourceId ||
          installed.sourceRevision != resource.sourceRevision ||
          installed.fingerprint != resource.fingerprint) {
        return null;
      }
      await verifyResourceFile(
        File(installed.affPath),
        resource.descriptor.files.first,
      );
      await verifyResourceFile(
        File(installed.dicPath),
        resource.descriptor.files.last,
      );
      return installed;
    } on Object {
      return null;
    }
  }
}

Future<void> _downloadFile({
  required Uri source,
  required File destination,
  required int expectedBytes,
  required SpellingDictionaryDownloadCancellation cancellation,
  required void Function(int receivedBytes) onProgress,
}) async {
  final client = IOClient(HttpClient()..autoUncompress = false);
  try {
    await downloadResourceFile(
      client: client,
      file: ResourceFile(
        p.basename(destination.path),
        expectedBytes,
        '',
        source: source,
      ),
      destination: destination,
      allowsSource: (uri) => uri.host == source.host,
      cancellation: cancellation,
      onProgress: onProgress,
    );
  } finally {
    client.close();
  }
}

Future<void> receiveSpellingDictionaryBody({
  required Stream<List<int>> bytes,
  required File destination,
  required int expectedBytes,
  required SpellingDictionaryDownloadCancellation cancellation,
  required void Function(int receivedBytes) onProgress,
  Duration inactivityTimeout = const Duration(seconds: 15),
}) => receiveResourceFile(
  bytes: bytes,
  destination: destination,
  maximumBytes: expectedBytes,
  expectedBytes: expectedBytes,
  cancellation: cancellation,
  onProgress: onProgress,
  inactivityTimeout: inactivityTimeout,
);
