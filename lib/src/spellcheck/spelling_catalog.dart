import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../resources/resource_descriptor.dart';
import '../resources/resource_storage.dart';
import '../resources/resource_transfer.dart';
import 'spelling_publication.dart';

enum SpellingDictionaryInstallationKind { downloaded, imported }

final class SpellingInvalidDictionaryInstallation {
  const SpellingInvalidDictionaryInstallation({
    required this.directoryPath,
    required this.kind,
    required this.error,
    this.resourceId,
    this.id,
    this.sourceIdentity,
  });

  final String directoryPath;
  final SpellingDictionaryInstallationKind kind;
  final String error;
  final String? resourceId;
  final String? id;

  /// Snapshot of the invalid directory when this record was discovered.
  final String? sourceIdentity;

  bool matches(String value) =>
      resourceId == value || id == value || p.basename(directoryPath) == value;
}

/// Metadata for an immutable dictionary resource BusyMark can acquire.
///
/// Availability never implies that the pair is installed locally.
final class SpellingDictionaryResource {
  const SpellingDictionaryResource({
    required this.resourceId,
    required this.id,
    required this.locales,
    required this.label,
    required this.affSourcePath,
    required this.dicSourcePath,
    required this.affDownloadUrl,
    required this.dicDownloadUrl,
    required this.affSize,
    required this.dicSize,
    required this.affSha256,
    required this.dicSha256,
    required this.sourceRevision,
    required this.knownValidProbe,
    this.licenseDirectory,
  });

  factory SpellingDictionaryResource.fromJson(Map<String, Object?> json) {
    String requiredString(String key) {
      final value = json[key]?.toString().trim();
      if (value == null || value.isEmpty) {
        throw FormatException('Dictionary resource is missing $key.');
      }
      return value;
    }

    int requiredSize(String key) {
      final value = json[key];
      final size = value is int ? value : int.tryParse(value?.toString() ?? '');
      if (size == null || size <= 0) {
        throw FormatException('Dictionary resource has an invalid $key.');
      }
      return size;
    }

    final affUrl = Uri.parse(requiredString('affDownloadUrl'));
    final dicUrl = Uri.parse(requiredString('dicDownloadUrl'));
    if (affUrl.scheme != 'https' || dicUrl.scheme != 'https') {
      throw const FormatException('Dictionary downloads must use HTTPS.');
    }
    return SpellingDictionaryResource(
      resourceId: requiredString('resourceId'),
      id: requiredString('id'),
      locales: _requiredLocales(json),
      label: requiredString('label'),
      affSourcePath: _safeRelative(requiredString('affSourcePath')),
      dicSourcePath: _safeRelative(requiredString('dicSourcePath')),
      affDownloadUrl: affUrl,
      dicDownloadUrl: dicUrl,
      affSize: requiredSize('affSize'),
      dicSize: requiredSize('dicSize'),
      affSha256: requiredString('affSha256'),
      dicSha256: requiredString('dicSha256'),
      sourceRevision: requiredString('sourceRevision'),
      knownValidProbe: requiredString('knownValidProbe'),
      licenseDirectory: json['licenseDirectory']?.toString(),
    );
  }

  final String resourceId;
  final String id;
  final List<String> locales;
  final String label;
  final String affSourcePath;
  final String dicSourcePath;
  final Uri affDownloadUrl;
  final Uri dicDownloadUrl;
  final int affSize;
  final int dicSize;
  final String affSha256;
  final String dicSha256;
  final String sourceRevision;

  /// A catalog-owned word that must be accepted by this exact resource.
  final String knownValidProbe;
  final String? licenseDirectory;

  ResourceDescriptor get descriptor => ResourceDescriptor(
    id: id,
    packId: resourceId,
    name: label,
    locales: locales,
    sourceRevision: sourceRevision,
    version: sourceRevision,
    files: [
      ResourceFile(
        'dictionary.aff',
        affSize,
        affSha256,
        source: affDownloadUrl,
      ),
      ResourceFile(
        'dictionary.dic',
        dicSize,
        dicSha256,
        source: dicDownloadUrl,
      ),
    ],
    provenance: affDownloadUrl,
    license: licenseDirectory,
    engine: 'Hunspell',
  );

  Uri? get licenseSource {
    final segments = affDownloadUrl.pathSegments;
    if (licenseDirectory == null ||
        affDownloadUrl.host != 'raw.githubusercontent.com' ||
        segments.length < 5) {
      return null;
    }
    return Uri.https(
      'github.com',
      '/${segments[0]}/${segments[1]}/tree/${segments[2]}/${segments[3]}',
    );
  }

  int get downloadSize => descriptor.downloadSize;
  bool updateAvailableFor(SpellingDictionaryInstallation installed) =>
      installed.sourceRevision != sourceRevision &&
      installed.fingerprint != fingerprint;
  String get fingerprint => '$affSha256:$dicSha256';
  bool supports(String languageId) =>
      id == languageId || locales.contains(languageId);
}

/// A validated pair published in application-managed persistent storage.
final class SpellingDictionaryInstallation {
  const SpellingDictionaryInstallation({
    required this.resourceId,
    required this.id,
    required this.locales,
    required this.label,
    required this.affPath,
    required this.dicPath,
    required this.affSha256,
    required this.dicSha256,
    required this.kind,
    required this.directoryPath,
    required this.sourceRevision,
    this.installedBytes = 0,
  });

  factory SpellingDictionaryInstallation.fromJson(
    Map<String, Object?> json, {
    required String rootPath,
    int installedBytes = 0,
  }) {
    String requiredString(String key) {
      final value = json[key]?.toString().trim();
      if (value == null || value.isEmpty) {
        throw FormatException('Dictionary installation is missing $key.');
      }
      return value;
    }

    String installedPath(String key) {
      final name = _safeRelative(requiredString(key));
      if (p.basename(name) != name) {
        throw const FormatException(
          'Dictionary files must be in the pack directory.',
        );
      }
      return p.join(rootPath, name);
    }

    return SpellingDictionaryInstallation(
      resourceId: requiredString('resourceId'),
      id: requiredString('id'),
      locales: _requiredLocales(json),
      label: requiredString('label'),
      affPath: installedPath('affPath'),
      dicPath: installedPath('dicPath'),
      affSha256: requiredString('affSha256'),
      dicSha256: requiredString('dicSha256'),
      kind: SpellingDictionaryInstallationKind.values.byName(
        requiredString('kind'),
      ),
      directoryPath: p.normalize(p.absolute(rootPath)),
      sourceRevision: requiredString('sourceRevision'),
      installedBytes: installedBytes,
    );
  }

  final String resourceId;
  final String id;
  final List<String> locales;
  final String label;
  final String affPath;
  final String dicPath;
  final String affSha256;
  final String dicSha256;
  final SpellingDictionaryInstallationKind kind;
  final String directoryPath;
  final String sourceRevision;
  final int installedBytes;

  /// Keep both files on the captured revision while the native worker opens
  /// them. A separately running BusyMark can replace a pack after discovery.
  Future<T> withFiles<T>(Future<T> Function() read) =>
      const ResourceStorage().inspect(Directory(directoryPath), () async {
        final manifest = File(p.join(directoryPath, 'manifest.json'));
        if (await FileSystemEntity.type(manifest.path, followLinks: false) !=
            FileSystemEntityType.file) {
          throw FileSystemException(
            'Dictionary installation changed',
            directoryPath,
          );
        }
        final SpellingDictionaryInstallation current;
        try {
          current = SpellingDictionaryInstallation.fromJson(
            (jsonDecode(await manifest.readAsString()) as Map)
                .cast<String, Object?>(),
            rootPath: directoryPath,
          );
        } on FormatException {
          throw FileSystemException(
            'Dictionary installation changed',
            directoryPath,
          );
        } on ArgumentError {
          throw FileSystemException(
            'Dictionary installation changed',
            directoryPath,
          );
        } on TypeError {
          throw FileSystemException(
            'Dictionary installation changed',
            directoryPath,
          );
        }
        if (current.resourceId != resourceId ||
            current.id != id ||
            current.kind != kind ||
            current.sourceRevision != sourceRevision ||
            current.fingerprint != fingerprint ||
            current.affPath != affPath ||
            current.dicPath != dicPath) {
          throw FileSystemException(
            'Dictionary installation changed',
            directoryPath,
          );
        }
        await _validateInstallationFiles(current, verifyChecksums: false);
        return read();
      });

  String get fingerprint => '$affSha256:$dicSha256';
  bool get imported => kind == SpellingDictionaryInstallationKind.imported;
  bool supports(String languageId) =>
      id == languageId || locales.contains(languageId);
}

/// One language-selector row combining available metadata with local state.
final class SpellingDictionaryEntry {
  const SpellingDictionaryEntry({
    required this.id,
    required this.locales,
    required this.label,
    required this.resource,
    required this.installation,
  });

  final String id;
  final List<String> locales;
  final String label;
  final SpellingDictionaryResource? resource;
  final SpellingDictionaryInstallation? installation;

  bool get installed => installation != null;
  bool get imported => installation?.imported ?? false;
}

final class SpellingDictionaryCatalog {
  const SpellingDictionaryCatalog({
    required this.availableEntries,
    required this.installations,
    required this.unavailableEntries,
    this.invalidInstallations = const [],
  });

  final List<SpellingDictionaryResource> availableEntries;
  final List<SpellingDictionaryInstallation> installations;
  final Map<String, String> unavailableEntries;
  final List<SpellingInvalidDictionaryInstallation> invalidInstallations;

  List<SpellingDictionaryEntry> get entries {
    final result = <SpellingDictionaryEntry>[
      for (final resource in availableEntries)
        SpellingDictionaryEntry(
          id: resource.id,
          locales: resource.locales,
          label: resource.label,
          resource: resource,
          installation: installationForResource(resource.resourceId),
        ),
      for (final installation in installations)
        if (installation.imported)
          SpellingDictionaryEntry(
            id: installation.id,
            locales: installation.locales,
            label: installation.label,
            resource: null,
            installation: installation,
          ),
    ]..sort((left, right) => left.label.compareTo(right.label));
    return List.unmodifiable(result);
  }

  SpellingDictionaryResource? availableById(String id) {
    for (final entry in availableEntries) {
      if (entry.supports(id)) return entry;
    }
    return null;
  }

  SpellingDictionaryInstallation? installedById(String id) {
    for (final installation in installations) {
      if (installation.id == id) return installation;
    }
    for (final installation in installations) {
      if (installation.locales.contains(id)) return installation;
    }
    final available = availableById(id);
    if (available != null) {
      return installationForResource(available.resourceId);
    }
    return null;
  }

  SpellingInvalidDictionaryInstallation? invalidById(String id) {
    for (final installation in invalidInstallations) {
      if (installation.matches(id)) return installation;
    }
    final resource = availableById(id);
    if (resource != null) {
      for (final installation in invalidInstallations) {
        if (installation.resourceId == resource.resourceId ||
            p.basename(installation.directoryPath) ==
                safeSpellingResourceName(resource.resourceId)) {
          return installation;
        }
      }
    }
    return null;
  }

  SpellingDictionaryInstallation? installationForResource(
    String resourceId, {
    SpellingDictionaryInstallationKind? kind,
  }) {
    for (final installation in installations) {
      if (installation.resourceId == resourceId &&
          (kind == null || installation.kind == kind)) {
        return installation;
      }
    }
    return null;
  }

  SpellingDictionaryEntry? byId(String id) {
    for (final entry in entries) {
      if (entry.id == id) return entry;
    }
    for (final entry in entries) {
      if (entry.locales.contains(id)) return entry;
    }
    return null;
  }

  static Future<SpellingDictionaryCatalog> load({
    required String bundledRoot,
    String? downloadedRoot,
    String? importedRoot,
    bool verifyChecksums = true,
    void Function(String rootPath, List<String> entries)? onInstallationListed,
  }) async {
    final available = <SpellingDictionaryResource>[];
    final installations = <SpellingDictionaryInstallation>[];
    final invalidInstallations = <SpellingInvalidDictionaryInstallation>[];
    final unavailable = <String, String>{};
    await _loadAvailableManifest(
      File(p.join(bundledRoot, 'dictionaries.json')),
      entries: available,
      unavailable: unavailable,
    );
    await _loadInstallations(
      downloadedRoot,
      expectedKind: SpellingDictionaryInstallationKind.downloaded,
      available: available,
      verifyChecksums: verifyChecksums,
      entries: installations,
      unavailable: unavailable,
      invalidEntries: invalidInstallations,
      onInstallationListed: onInstallationListed,
    );
    await _loadInstallations(
      importedRoot,
      expectedKind: SpellingDictionaryInstallationKind.imported,
      available: available,
      verifyChecksums: verifyChecksums,
      entries: installations,
      unavailable: unavailable,
      invalidEntries: invalidInstallations,
      onInstallationListed: onInstallationListed,
    );
    available.sort((left, right) => left.label.compareTo(right.label));
    installations.sort((left, right) => left.label.compareTo(right.label));
    return SpellingDictionaryCatalog(
      availableEntries: List.unmodifiable(available),
      installations: List.unmodifiable(installations),
      unavailableEntries: Map.unmodifiable(unavailable),
      invalidInstallations: List.unmodifiable(invalidInstallations),
    );
  }

  static Future<void> _loadAvailableManifest(
    File manifest, {
    required List<SpellingDictionaryResource> entries,
    required Map<String, String> unavailable,
  }) async {
    if (await FileSystemEntity.type(manifest.path, followLinks: false) !=
        FileSystemEntityType.file) {
      unavailable[manifest.path] = 'Dictionary catalog is unavailable.';
      return;
    }
    try {
      final decoded = jsonDecode(await manifest.readAsString());
      if (decoded is! Map || decoded['schemaVersion'] != 2) {
        throw const FormatException('Unsupported dictionary catalog.');
      }
      final dictionaries = decoded['dictionaries'];
      if (dictionaries is! List) {
        throw const FormatException('Dictionary catalog has no entries.');
      }
      final resourceIds = <String>{};
      final dictionaryIds = <String>{};
      for (final value in dictionaries.whereType<Map>()) {
        final json = value.cast<String, Object?>();
        final id = json['id']?.toString() ?? manifest.path;
        try {
          final entry = SpellingDictionaryResource.fromJson(json);
          if (!resourceIds.add(entry.resourceId)) {
            throw FormatException(
              'Duplicate dictionary resource ${entry.resourceId}.',
            );
          }
          if (!dictionaryIds.add(entry.id)) {
            throw FormatException('Duplicate dictionary ID ${entry.id}.');
          }
          entries.add(entry);
        } on Object catch (error) {
          unavailable[id] = error.toString();
        }
      }
    } on Object catch (error) {
      unavailable[manifest.path] = error.toString();
    }
  }

  static Future<void> _loadInstallations(
    String? rootPath, {
    required SpellingDictionaryInstallationKind expectedKind,
    required List<SpellingDictionaryResource> available,
    required bool verifyChecksums,
    required List<SpellingDictionaryInstallation> entries,
    required Map<String, String> unavailable,
    required List<SpellingInvalidDictionaryInstallation> invalidEntries,
    void Function(String rootPath, List<String> entries)? onInstallationListed,
  }) async {
    if (rootPath == null) return;
    final root = Directory(rootPath);
    if (!await root.exists()) return;
    const storage = ResourceStorage();
    final paths = await storage.installedPaths(
      root,
      onListed: (names) => onInstallationListed?.call(root.path, names),
    );
    for (final path in paths) {
      final entity = Directory(path);
      await storage.inspect(entity, () async {
        if (!await entity.exists()) return;
        final manifest = File(p.join(entity.path, 'manifest.json'));
        String? resourceId;
        String? id;
        try {
          if (await FileSystemEntity.type(manifest.path, followLinks: false) !=
              FileSystemEntityType.file) {
            throw const FormatException('Installation manifest is missing.');
          }
          final decoded = jsonDecode(await manifest.readAsString());
          if (decoded is! Map || decoded['schemaVersion'] != 1) {
            throw const FormatException('Unsupported installation manifest.');
          }
          resourceId = decoded['resourceId']?.toString();
          id = decoded['id']?.toString();
          final installation = SpellingDictionaryInstallation.fromJson(
            decoded.cast<String, Object?>(),
            rootPath: entity.path,
            installedBytes: await storage.installedBytes(entity),
          );
          resourceId = installation.resourceId;
          id = installation.id;
          if (installation.kind != expectedKind) {
            throw const FormatException(
              'Dictionary installation kind mismatch.',
            );
          }
          if (expectedKind == SpellingDictionaryInstallationKind.downloaded) {
            final resource = available
                .where(
                  (candidate) =>
                      candidate.resourceId == installation.resourceId,
                )
                .firstOrNull;
            if (resource == null ||
                installation.id != resource.id ||
                (resource.sourceRevision == installation.sourceRevision &&
                    resource.fingerprint != installation.fingerprint)) {
              throw const FormatException(
                'Downloaded dictionary does not match the shipped catalog.',
              );
            }
          }
          if (entries.any(
            (candidate) => candidate.resourceId == installation.resourceId,
          )) {
            throw FormatException(
              'Duplicate installed resource ${installation.resourceId}.',
            );
          }
          await _validateInstallationFiles(
            installation,
            verifyChecksums:
                verifyChecksums ||
                expectedKind == SpellingDictionaryInstallationKind.downloaded,
          );
          entries.add(installation);
        } on Object catch (error) {
          unavailable[entity.path] = error.toString();
          invalidEntries.add(
            SpellingInvalidDictionaryInstallation(
              directoryPath: p.normalize(p.absolute(entity.path)),
              kind: expectedKind,
              error: error.toString(),
              resourceId: resourceId,
              id: id,
              sourceIdentity: await spellingInstallationDirectoryIdentity(
                entity,
              ),
            ),
          );
        }
      });
    }
  }
}

/// A directory signature for rejecting a stale invalid-installation record.
/// It is observed again while holding that destination's publication lock.
Future<String> spellingInstallationDirectoryIdentity(Directory directory) =>
    const ResourceStorage().identity(directory);

final class SpellingResourceLocator {
  const SpellingResourceLocator({this.environment, this.resolvedExecutable});

  final Map<String, String>? environment;
  final String? resolvedExecutable;

  String? locate() {
    final processEnvironment = environment ?? Platform.environment;
    final executableDirectory = p.dirname(
      resolvedExecutable ?? Platform.resolvedExecutable,
    );
    final candidates = <String>[
      if (processEnvironment['BUSYMARK_SPELLING_PATH'] case final override?)
        override,
      if (processEnvironment['SNAP'] case final snapRoot?)
        p.join(snapRoot, 'share', 'busymark', 'spelling'),
      p.join(executableDirectory, 'share', 'busymark', 'spelling'),
      p.normalize(
        p.join(executableDirectory, '..', 'share', 'busymark', 'spelling'),
      ),
      p.join(executableDirectory, 'data', 'flutter_assets', 'spelling'),
    ];
    for (final candidate in candidates) {
      try {
        final manifest = File(p.join(candidate, 'dictionaries.json'));
        if (manifest.statSync().type == FileSystemEntityType.file) {
          return p.normalize(p.absolute(candidate));
        }
      } on FileSystemException {
        // Continue through deterministic application-bundle locations.
      }
    }
    return null;
  }
}

List<String> _requiredLocales(Map<String, Object?> json) {
  final locales =
      (json['locales'] as List?)
          ?.map((value) => value.toString().trim())
          .where((value) => value.isNotEmpty)
          .toList(growable: false) ??
      const <String>[];
  if (locales.isEmpty) {
    throw const FormatException('Dictionary entry has no locale tags.');
  }
  return List.unmodifiable(locales);
}

String _safeRelative(String value) {
  if (p.isAbsolute(value) || p.split(value).contains('..')) {
    throw const FormatException('Dictionary path must remain relative.');
  }
  return p.posix.joinAll(p.posix.split(value));
}

Future<void> _validateInstallationFiles(
  SpellingDictionaryInstallation installation, {
  required bool verifyChecksums,
}) async {
  for (final path in [installation.affPath, installation.dicPath]) {
    if (await FileSystemEntity.type(path, followLinks: false) !=
        FileSystemEntityType.file) {
      throw FileSystemException('Dictionary resource is missing', path);
    }
  }
  if (!verifyChecksums) return;
  final aff = await resourceFileDigest(File(installation.affPath));
  final dic = await resourceFileDigest(File(installation.dicPath));
  if (aff != installation.affSha256 || dic != installation.dicSha256) {
    throw const FormatException('Dictionary resource checksum mismatch.');
  }
}
