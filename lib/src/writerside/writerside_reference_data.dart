import '../core/diagnostic.dart';
import '../visualization/visualization_models.dart';

class WritersideSourceFile {
  const WritersideSourceFile({this.path, this.text, this.failure, this.api});
  final String? path;
  final String? text;
  final String? failure;
  final OpenApiReferenceModel? api;
}

class WritersideReferenceData {
  const WritersideReferenceData({
    this.glossary = const {},
    this.shortcuts = const {},
    this.layouts = const {},
    this.resources = const {},
    this.sources = const {},
    this.diagnostics = const [],
  });
  final Map<String, String> glossary;

  /// Profile -> action -> layout -> combinations. Empty profile is global.
  final Map<String, Map<String, Map<String, String>>> shortcuts;
  final Map<String, Map<String, String>> layouts;
  final Map<String, WritersideSourceFile> resources;
  final Map<String, WritersideSourceFile> sources;
  final List<Diagnostic> diagnostics;
}
