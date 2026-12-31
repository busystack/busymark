import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';

const busyMarkAppVersion = 'v0.9.0';

/// Credits the shared BusyStack packages in the lockfile bundled by Flutter.
Future<Map<String, String>> loadBusyStackDependencyVersions(
  AssetBundle bundle,
) async {
  final lockfile = loadYaml(await bundle.loadString('pubspec.lock')) as YamlMap;
  final packages = lockfile['packages'] as YamlMap;
  return {
    for (final entry in packages.entries)
      if ((entry.key as String).startsWith('busystack_'))
        entry.key as String: 'v${(entry.value as YamlMap)['version']}',
  };
}
