import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../ai/ai_models.dart';
import '../core/private_state_file.dart';
import '../resources/resource_descriptor.dart';
import '../resources/resource_storage.dart';
import '../resources/resource_transfer.dart';
import 'piper_runtime.dart';
import 'speech_http.dart' show objectMap;
import 'speech_provider.dart';

typedef _VoiceFile = ({String name, int bytes, String digest});

class PiperDownload {
  const PiperDownload(
    this.id,
    this.label,
    this.language,
    this.license,
    this.path,
    this._files,
  );

  final String id;
  final String label;
  final String language;
  final String license;
  final String path;
  final List<_VoiceFile> _files;

  ResourceDescriptor get descriptor => ResourceDescriptor(
    id: id,
    packId: id,
    name: label,
    locales: [language],
    sourceRevision: PiperVoiceStore.revision,
    version: PiperVoiceStore.revision,
    files: [
      for (final file in _files)
        ResourceFile(
          file.name,
          file.bytes,
          file.digest,
          source: Uri.https(
            'huggingface.co',
            '/rhasspy/piper-voices/resolve/${PiperVoiceStore.revision}/$path/${file.name}',
          ),
        ),
    ],
    provenance: Uri.https(
      'huggingface.co',
      '/rhasspy/piper-voices/tree/${PiperVoiceStore.revision}/$path',
    ),
    license: license,
    engine: 'Piper ONNX',
  );

  int get size => descriptor.downloadSize;
}

enum PiperVoiceState { installed, updateAvailable, incompatible }

final class PiperVoiceInstallation {
  const PiperVoiceInstallation(
    this.id,
    this.state,
    this.bytes,
    this.directory,
    this.identity,
    this.catalogDownload,
  );

  final String id;
  final PiperVoiceState state;
  final int bytes;
  final Directory directory;
  final String identity;
  final bool catalogDownload;

  PiperDownload? get download =>
      PiperVoiceStore.downloads.where((voice) => voice.id == id).firstOrNull;
  String get label => download?.label ?? id;
}

class PiperVoiceStore {
  PiperVoiceStore({
    Future<Directory> Function()? directory,
    Future<Directory> Function()? legacyDirectory,
    http.Client Function()? client,
    Future<void> Function(File, AiCancellationToken)? validateVoice,
  }) : _directory = directory ?? _defaultDirectory,
       _legacyDirectory =
           legacyDirectory ??
           (directory == null ? _legacyDefaultDirectory : null),
       _client =
           client ?? (() => IOClient(HttpClient()..autoUncompress = false)),
       _validateVoice = validateVoice ?? PiperRuntime.validateVoice;

  static const revision = 'cf910fb59f1d79ab3b625a63993a108751c6c25d';
  static const downloads = [
    PiperDownload(
      'en_US-joe-medium',
      'Joe',
      'en-US',
      'CC0 (Joe and rdh datasets)',
      'en/en_US/joe/medium',
      [
        (
          name: 'en_US-joe-medium.onnx',
          bytes: 63221984,
          digest:
              'abf4b998e34045cbd00eaf050de2de620f81ded6eb8b85a24b022a1c2b3f08d2',
        ),
        (
          name: 'en_US-joe-medium.onnx.json',
          bytes: 5465,
          digest:
              '7b5f0293c0bf5bda8e377be1696da84af798befeef31038e43beefc01fe858da',
        ),
        (
          name: 'MODEL_CARD',
          bytes: 423,
          digest:
              '4b319248135916e8f5433ce7a9fe5271026b05cb598bab05807b22cb17fd129b',
        ),
      ],
    ),
    PiperDownload(
      'fr_FR-siwis-medium',
      'Siwis',
      'fr-FR',
      'CC BY 4.0 (SIWIS and Hi-Fi TTS datasets)',
      'fr/fr_FR/siwis/medium',
      [
        (
          name: 'fr_FR-siwis-medium.onnx',
          bytes: 63221984,
          digest:
              'b1d946fd68d0347155fa59bce0a018924abbef3c1561181db45ca463d83963ef',
        ),
        (
          name: 'fr_FR-siwis-medium.onnx.json',
          bytes: 5458,
          digest:
              'df814aa3dfedd00510a07144442cc0a220ff21e43d03c3b078444fc0be68fc37',
        ),
        (
          name: 'MODEL_CARD',
          bytes: 502,
          digest:
              'f75d76ec577b5e7a49a7462883d31ef65383022387818a9a0b75bdaf90b9010c',
        ),
      ],
    ),
  ];

  final Future<Directory> Function() _directory;
  final Future<Directory> Function()? _legacyDirectory;
  final http.Client Function() _client;
  final Future<void> Function(File, AiCancellationToken) _validateVoice;
  static final _idPattern = RegExp(r'^[A-Za-z0-9_-]{1,100}$');
  static const _storage = ResourceStorage();
  static const _location = ['speech', 'piper-voices'];
  static const _limits = [250 * 1024 * 1024, 1024 * 1024, 1024 * 1024];

  static Future<Directory> _defaultDirectory() async => managedResourceRoot(
    applicationSupportRoot: (await getApplicationSupportDirectory()).path,
    path: _location,
    environment: Platform.environment,
  );

  static Future<Directory> _legacyDefaultDirectory() async => Directory(
    p.joinAll([(await getApplicationSupportDirectory()).path, ..._location]),
  );

  static Future<T> _withCancellation<T>(
    AiCancellationToken? token,
    Future<T> Function(ResourceCancellation) action,
  ) async {
    token?.throwIfCancelled();
    final cancellation = ResourceCancellation();
    final subscription = token?.onCancel.listen((_) => cancellation.cancel());
    try {
      return await action(cancellation);
    } on ResourceCancelled {
      token?.throwIfCancelled();
      rethrow;
    } finally {
      await subscription?.cancel();
    }
  }

  Future<List<PiperVoiceInstallation>> inventory({
    AiCancellationToken? cancellationToken,
  }) => _withCancellation(cancellationToken, (cancellation) async {
    final root = await _directory();
    final legacy = await _legacyDirectory?.call();
    final ids = <String>{
      ...(await _storage.installedPaths(root)).map(p.basename),
      if (legacy != null && !p.equals(root.absolute.path, legacy.absolute.path))
        ...(await _storage.installedPaths(legacy)).map(p.basename),
    };
    final entries = <PiperVoiceInstallation>[];
    for (final id in ids.where(_idPattern.hasMatch)) {
      final location = await _locationFor(
        root,
        id,
        legacy,
        cancellation: cancellation,
        cancellationToken: cancellationToken,
      );
      if (!await location.parent.exists()) continue;
      final entry = await _storage.inspect(
        location,
        () => _inspect(
          location,
          id,
          recordLegacy: _inManagedRoot(location, root),
          cancellationToken: cancellationToken,
        ),
        cancellation: cancellation,
      );
      if (entry != null) entries.add(entry);
    }
    return entries..sort((a, b) => a.label.compareTo(b.label));
  });

  Future<List<SpeechChoice>> list({
    AiCancellationToken? cancellationToken,
  }) async => [
    for (final voice in await inventory(cancellationToken: cancellationToken))
      if (voice.state != PiperVoiceState.incompatible)
        SpeechChoice(
          voice.id,
          voice.label,
          language: voice.download?.language,
          locality: SpeechLocality.offline,
        ),
  ];

  Future<File> resolve(String id) => withVoice(id, (model) async => model);

  /// Keep the pack stable until the worker has loaded its model and config.
  Future<T> withVoice<T>(
    String id,
    Future<T> Function(File) use, {
    AiCancellationToken? cancellationToken,
  }) => _withCancellation(cancellationToken, (cancellation) async {
    if (_idPattern.hasMatch(id)) {
      final root = await _directory();
      final location = await _locationFor(
        root,
        id,
        await _legacyDirectory?.call(),
        cancellation: cancellation,
        cancellationToken: cancellationToken,
      );
      if (await location.parent.exists()) {
        return _storage.inspect(location, () async {
          final entry = await _inspect(
            location,
            id,
            recordLegacy: _inManagedRoot(location, root),
            cancellationToken: cancellationToken,
          );
          if (entry == null || entry.state == PiperVoiceState.incompatible) {
            throw _unavailable;
          }
          return use(File(p.join(location.path, '$id.onnx')));
        }, cancellation: cancellation);
      }
    }
    throw _unavailable;
  });

  static const _unavailable = AiException(
    AiFailureCode.invalidConfiguration,
    'Select an installed Piper voice with its matching configuration.',
  );

  static List<String> _names(String id) => [
    '$id.onnx',
    '$id.onnx.json',
    'MODEL_CARD',
  ];

  static bool _inManagedRoot(Directory location, Directory root) =>
      p.equals(location.parent.absolute.path, root.absolute.path);

  static File _manifest(Directory location) =>
      File(p.join(location.path, 'PROVENANCE.json'));

  Future<PiperVoiceInstallation?> _inspect(
    Directory location,
    String id, {
    bool recordLegacy = false,
    AiCancellationToken? cancellationToken,
  }) async {
    if (!await location.exists()) return null;
    final manifest = _manifest(location);
    var state = PiperVoiceState.installed;
    var catalogDownload = false;
    try {
      await _validateFiles(location, id);
      final manifestType = await FileSystemEntity.type(
        manifest.path,
        followLinks: false,
      );
      if (manifestType == FileSystemEntityType.notFound) {
        await _validateLegacy(
          location,
          id,
          recordLegacy: recordLegacy,
          cancellationToken: cancellationToken,
        );
      } else if (manifestType == FileSystemEntityType.file &&
          await manifest.length() <= _limits.last) {
        final data = objectMap(jsonDecode(await manifest.readAsString()));
        final digests = objectMap(data['sha256']);
        final sizes = objectMap(data['sizes']);
        final voice = downloads.where((voice) => voice.id == id).firstOrNull;
        final catalog = voice?.descriptor;
        catalogDownload = data['kind'] != 'imported';
        for (final name in _names(id)) {
          final file = File(p.join(location.path, name));
          final matching = catalog?.files
              .where((file) => file.name == name)
              .firstOrNull;
          final size =
              sizes[name] as int? ??
              (matching?.sha256 == digests[name] ? matching?.bytes : null) ??
              await file.length();
          await verifyResourceFile(
            file,
            ResourceFile(name, size, digests[name] as String),
          );
        }
        if (catalogDownload &&
            catalog != null &&
            catalog.files.any((file) => digests[file.name] != file.sha256)) {
          state = PiperVoiceState.updateAvailable;
        }
      } else {
        state = PiperVoiceState.incompatible;
      }
    } on Object {
      cancellationToken?.throwIfCancelled();
      state = PiperVoiceState.incompatible;
    }
    return PiperVoiceInstallation(
      id,
      state,
      await _storage.installedBytes(location),
      location,
      await _storage.identity(location),
      catalogDownload,
    );
  }

  Future<void> _validateLegacy(
    Directory location,
    String id, {
    required bool recordLegacy,
    AiCancellationToken? cancellationToken,
  }) async {
    final token = cancellationToken ?? AiCancellationToken();
    try {
      token.throwIfCancelled();
      final original = await _storage.identity(location);
      await _validateVoice(File(p.join(location.path, '$id.onnx')), token);
      final files = <ResourceFile>[];
      if (recordLegacy) {
        for (final name in _names(id)) {
          token.throwIfCancelled();
          files.add(await _describeFile(File(p.join(location.path, name))));
        }
      }
      if (await _storage.identity(location) != original) throw _unavailable;
      token.throwIfCancelled();
      if (recordLegacy) {
        await writeAtomicJson(_manifest(location), _manifestData(files));
      }
    } finally {
      if (cancellationToken == null) await token.dispose();
    }
  }

  static Future<void> _validateFiles(Directory location, String id) async {
    final names = _names(id);
    for (var index = 0; index < names.length; index++) {
      final file = File(p.join(location.path, names[index]));
      if (await FileSystemEntity.type(file.path, followLinks: false) !=
          FileSystemEntityType.file) {
        throw const FormatException('A required Piper voice file is missing.');
      }
      final length = await file.length();
      if (length <= 0 || length > _limits[index]) {
        throw const FormatException('A Piper voice file has an invalid size.');
      }
    }
    final config = File(p.join(location.path, '$id.onnx.json'));
    final data = objectMap(jsonDecode(await config.readAsString()));
    final sampleRate = objectMap(data['audio'])['sample_rate'];
    if (sampleRate is! int || sampleRate < 8000 || sampleRate > 96000) {
      throw const FormatException('The Piper voice configuration is invalid.');
    }
  }

  Future<Directory> _locationFor(
    Directory root,
    String id,
    Directory? legacy, {
    required ResourceCancellation cancellation,
    AiCancellationToken? cancellationToken,
  }) async {
    final target = _storage.destination(root, id);
    if (legacy == null) return target;
    return _storage.migrate(
      _storage.destination(legacy, id),
      target,
      cancellation: cancellation,
      prepare: (source, stage) async {
        try {
          final names = _names(id);
          for (var index = 0; index < names.length; index++) {
            final name = names[index];
            await _copyVoiceFile(
              File(p.join(source.path, name)),
              File(p.join(stage.path, name)),
              _limits[index],
              cancellation,
            );
          }
          final manifest = _manifest(source);
          if (await FileSystemEntity.type(manifest.path, followLinks: false) !=
              FileSystemEntityType.notFound) {
            await _copyVoiceFile(
              manifest,
              _manifest(stage),
              _limits.last,
              cancellation,
            );
          }
          final entry = await _inspect(
            stage,
            id,
            recordLegacy: true,
            cancellationToken: cancellationToken,
          );
          return entry != null && entry.state != PiperVoiceState.incompatible;
        } on FormatException {
          return false;
        } on AiException {
          cancellationToken?.throwIfCancelled();
          return false;
        }
      },
    );
  }

  Future<void> remove(
    PiperVoiceInstallation installation, {
    AiCancellationToken? cancellationToken,
  }) => _withCancellation(cancellationToken, (cancellation) async {
    final root = await _directory();
    final target = await _locationFor(
      root,
      installation.id,
      await _legacyDirectory?.call(),
      cancellation: cancellation,
      cancellationToken: cancellationToken,
    );
    if (!p.equals(installation.directory.path, target.path)) throw _unavailable;
    await _storage.remove(
      target,
      cancellation: cancellation,
      verifyIdentity: () async {
        if (await _storage.identity(target) != installation.identity) {
          throw _unavailable;
        }
      },
    );
  });

  Future<void> install(
    PiperDownload voice, {
    required AiCancellationToken cancellationToken,
    void Function(int received, int total)? onProgress,
    PiperVoiceInstallation? replacing,
  }) => _withCancellation(cancellationToken, (cancellation) async {
    if (!downloads.contains(voice)) {
      throw ArgumentError('Unrecognized Piper voice.');
    }
    final catalog = voice.descriptor;
    final client = _client();
    try {
      await _publish(
        voice.id,
        cancellationToken,
        cancellation,
        replacing: replacing,
        reuseCurrentDownload: true,
        (stage) async {
          var received = 0;
          for (final file in catalog.files) {
            final target = File(p.join(stage.path, file.name));
            await downloadResourceFile(
              client: client,
              file: file,
              destination: target,
              allowsSource: (uri) =>
                  uri.host == 'huggingface.co' ||
                  uri.host.endsWith('.huggingface.co') ||
                  uri.host.endsWith('.hf.co'),
              cancellation: cancellation,
              onProgress: (bytes) =>
                  onProgress?.call(received + bytes, catalog.downloadSize),
            );
            await verifyResourceFile(target, file);
            received += file.bytes;
          }
          await _writeManifest(stage, catalog.files, catalog: catalog);
        },
      );
    } on TimeoutException {
      throw const AiException(
        AiFailureCode.timeout,
        'The Piper voice download timed out.',
        retryable: true,
      );
    } finally {
      client.close();
    }
  });

  Future<void> importVoice(
    File model,
    File config,
    File modelCard, {
    required AiCancellationToken cancellationToken,
  }) => _withCancellation(cancellationToken, (cancellation) async {
    final id = p.basenameWithoutExtension(model.path);
    if (p.extension(model.path) != '.onnx' ||
        !_idPattern.hasMatch(id) ||
        p.basename(config.path) != '$id.onnx.json') {
      throw _unavailable;
    }
    await _publish(id, cancellationToken, cancellation, (stage) async {
      final files = <ResourceFile>[];
      final names = _names(id);
      final sources = [model, config, modelCard];
      for (var index = 0; index < sources.length; index++) {
        final target = File(p.join(stage.path, names[index]));
        await _copyVoiceFile(
          sources[index],
          target,
          _limits[index],
          cancellation,
        );
        files.add(await _describeFile(target));
      }
      await _writeManifest(stage, files);
    });
  });

  static Future<void> _copyVoiceFile(
    File source,
    File target,
    int maximumBytes,
    ResourceCancellation cancellation,
  ) async {
    if (await FileSystemEntity.type(source.path, followLinks: false) !=
        FileSystemEntityType.file) {
      throw _unavailable;
    }
    await receiveResourceFile(
      bytes: source.openRead(),
      destination: target,
      cancellation: cancellation,
      maximumBytes: maximumBytes,
    );
  }

  static Future<ResourceFile> _describeFile(File file) async => ResourceFile(
    p.basename(file.path),
    await file.length(),
    await resourceFileDigest(file),
  );

  Future<void> _writeManifest(
    Directory stage,
    List<ResourceFile> files, {
    ResourceDescriptor? catalog,
  }) => _manifest(stage).writeAsString(
    jsonEncode(_manifestData(files, catalog: catalog)),
    flush: true,
  );

  static Map<String, Object?> _manifestData(
    List<ResourceFile> files, {
    ResourceDescriptor? catalog,
  }) => {
    'kind': catalog == null ? 'imported' : 'downloaded',
    if (catalog != null) 'source': catalog.provenance.toString(),
    if (catalog != null) 'license': catalog.license,
    if (catalog != null) 'version': catalog.version,
    'sha256': {for (final file in files) file.name: file.sha256},
    'sizes': {for (final file in files) file.name: file.bytes},
  };

  Future<void> _publish(
    String id,
    AiCancellationToken token,
    ResourceCancellation cancellation,
    Future<void> Function(Directory) populate, {
    PiperVoiceInstallation? replacing,
    bool reuseCurrentDownload = false,
  }) async {
    token.throwIfCancelled();
    final root = await _directory();
    await _locationFor(
      root,
      id,
      await _legacyDirectory?.call(),
      cancellation: cancellation,
      cancellationToken: token,
    );
    final target = _storage.destination(root, id);
    await root.create(recursive: true);
    await _storage.transfer(target, () async {
      token.throwIfCancelled();
      final previous = await _storage.inspect(
        target,
        () =>
            _inspect(target, id, recordLegacy: true, cancellationToken: token),
        cancellation: cancellation,
      );
      token.throwIfCancelled();
      if (replacing != null && previous?.identity != replacing.identity) {
        throw _unavailable;
      }
      if (previous != null && replacing == null) {
        if (reuseCurrentDownload &&
            previous.state == PiperVoiceState.installed &&
            previous.catalogDownload) {
          return;
        }
        throw _unavailable;
      }
      try {
        await _storage.stage(target.parent, (stage) async {
          await populate(stage);
          await _validateFiles(stage, id);
          await _validateVoice(File(p.join(stage.path, '$id.onnx')), token);
          await _storage.publish(
            stage,
            target,
            guard: token.throwIfCancelled,
            cancellation: cancellation,
            requireExisting: replacing != null,
            mayReplace: replacing == null
                ? null
                : (current) async {
                    if (await _storage.identity(current) !=
                        replacing.identity) {
                      throw _unavailable;
                    }
                    return true;
                  },
          );
        }, cancellation: cancellation);
      } on FormatException catch (error) {
        throw AiException(AiFailureCode.validation, error.message);
      }
    }, cancellation: cancellation);
  }
}
