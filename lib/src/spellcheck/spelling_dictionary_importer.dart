import 'dart:io';

import 'package:path/path.dart' as p;

import '../resources/resource_transfer.dart';
import 'spelling_catalog.dart';
import 'spelling_dictionary_installer.dart';
import '../preferences/spelling_language.dart';

final class SpellingDictionaryImporter {
  const SpellingDictionaryImporter({
    this.installer = const SpellingDictionaryPairInstaller(),
  });

  final SpellingDictionaryPairInstaller installer;

  Future<SpellingDictionaryInstallation> import({
    required String affPath,
    required String dicPath,
    required String languageId,
    required String displayLabel,
    required String importedRoot,
    required Future<String> Function(
      String affPath,
      String dicPath,
      String? knownValidProbe,
    )
    validateNativePair,
  }) async {
    final language = normalizeSpellingLanguageId(languageId);
    if (language == null || !_languageTag.hasMatch(language)) {
      throw const FormatException('Choose an explicit valid language tag.');
    }
    final aff = File(p.normalize(p.absolute(affPath)));
    final dic = File(p.normalize(p.absolute(dicPath)));
    if (p.basenameWithoutExtension(aff.path) !=
        p.basenameWithoutExtension(dic.path)) {
      throw const FormatException(
        'The .aff and .dic files must have the same base name.',
      );
    }
    final affStat = await aff.stat();
    final dicStat = await dic.stat();
    if (await FileSystemEntity.type(aff.path, followLinks: false) !=
            FileSystemEntityType.file ||
        await FileSystemEntity.type(dic.path, followLinks: false) !=
            FileSystemEntityType.file ||
        affStat.size <= 0 ||
        affStat.size > maximumSpellingAffixBytes ||
        dicStat.size <= 0 ||
        dicStat.size > maximumSpellingDictionaryBytes) {
      throw const FormatException(
        'Dictionary import files are missing or exceed their size limits.',
      );
    }
    final affChecksum = await resourceFileDigest(aff);
    final dicChecksum = await resourceFileDigest(dic);
    final spec = SpellingDictionaryInstallSpec(
      resourceId: language,
      id: language,
      locales: [language],
      label: displayLabel.trim().isEmpty ? language : displayLabel.trim(),
      sourceRevision: 'local-import',
      affSha256: affChecksum,
      dicSha256: dicChecksum,
      affSize: affStat.size,
      dicSize: dicStat.size,
      kind: SpellingDictionaryInstallationKind.imported,
    );
    return installer.install(
      affSource: aff,
      dicSource: dic,
      spec: spec,
      destinationRoot: importedRoot,
      validateNativePair: validateNativePair,
    );
  }
}

final RegExp _languageTag = RegExp(r'^[A-Za-z]{2,8}(?:-[A-Za-z0-9]{1,8})*$');
