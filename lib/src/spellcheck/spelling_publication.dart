import '../resources/resource_storage.dart';

String safeSpellingResourceName(String value) =>
    value.replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '_');

Future<T> withSpellingPublicationLock<T>(
  String destinationPath,
  Future<T> Function() publish, {
  bool createParent = false,
}) => withResourceLock(destinationPath, publish, createParent: createParent);
