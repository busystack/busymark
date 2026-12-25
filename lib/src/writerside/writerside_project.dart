import 'writerside_execution.dart';
import 'writerside_input_snapshot.dart';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../core/diagnostic.dart';
import '../core/local_image_resolver.dart';
import '../core/path_utils.dart';
import '../core/source_span.dart';
import 'writerside_document.dart';
import 'writerside_document_resolver.dart';
import 'writerside_model.dart';
import 'writerside_module_service.dart';
import 'writerside_schema.dart';
import 'writerside_source_loader.dart';
import 'writerside_web_file_name.dart';

enum WritersideSymbolKind {
  module,
  topic,
  element,
  snippet,
  variable,
  image,
  resource,
  instance,
  instanceGroup,
  category,
  seealso,
  redirect,
  apiSpecification,
  apiReference,
}

class WritersideSymbol {
  const WritersideSymbol({
    required this.name,
    required this.qualifiedName,
    required this.kind,
    required this.moduleId,
    required this.filePath,
    this.span,
    this.instanceCondition,
    this.scopeSpan,
  });

  final String name;
  final String qualifiedName;
  final WritersideSymbolKind kind;
  final String moduleId;
  final String filePath;
  final SourceSpan? span;
  final String? instanceCondition;
  final SourceSpan? scopeSpan;
}

class WritersideReference {
  const WritersideReference({
    required this.value,
    required this.kind,
    required this.moduleId,
    required this.filePath,
    required this.span,
    this.origin,
    this.sourceValue,
    this.scopeReference,
    this.nullable = false,
  });

  final String value;
  final WritersideSymbolKind kind;
  final String moduleId;
  final String filePath;
  final SourceSpan span;
  final String? origin;
  final String? sourceValue;
  final String? scopeReference;
  final bool nullable;
}

class WritersideRenameEdit {
  const WritersideRenameEdit({
    required this.filePath,
    required this.span,
    required this.replacement,
    this.expectedText,
  });

  final String filePath;
  final SourceSpan span;
  final String replacement;
  final String? expectedText;
}

class WritersideProjectIndex {
  const WritersideProjectIndex({
    required this.symbols,
    required this.references,
    required this.diagnostics,
    this.modulesById = const {},
  });

  final List<WritersideSymbol> symbols;
  final List<WritersideReference> references;
  final List<Diagnostic> diagnostics;
  final Map<String, WritersideModule> modulesById;

  factory WritersideProjectIndex.build(
    List<WritersideModule> modules, {
    Iterable<WritersideSymbol> fileSymbols = const [],
  }) {
    final symbols = <WritersideSymbol>[];
    final references = <WritersideReference>[];
    final diagnostics = <Diagnostic>[];
    final moduleIds = <WritersideModule, String>{
      for (final module in modules) module: _moduleId(module),
    };

    for (final module in modules) {
      final moduleId = moduleIds[module]!;
      symbols.add(
        WritersideSymbol(
          name: moduleId,
          qualifiedName: moduleId,
          kind: WritersideSymbolKind.module,
          moduleId: moduleId,
          filePath: module.config.filePath,
        ),
      );
      for (final topic in module.topics) {
        symbols.add(
          WritersideSymbol(
            name: topic.id,
            qualifiedName: '$moduleId:${topic.id}',
            kind: WritersideSymbolKind.topic,
            moduleId: moduleId,
            filePath: topic.filePath,
            span:
                topic.document.rootElement?.attributeSpans['id'] ??
                topic.document.rootElement?.span,
          ),
        );
        if (topic.fileName != topic.id) {
          symbols.add(
            WritersideSymbol(
              name: topic.fileName,
              qualifiedName: '$moduleId:${topic.fileName}',
              kind: WritersideSymbolKind.topic,
              moduleId: moduleId,
              filePath: topic.filePath,
              span: topic.document.rootElement?.span,
            ),
          );
        }
        final indexedElementIds = <String>{};
        final parents = <WritersideElementNode, WritersideElementNode>{};
        for (final parent in topic.document.elements) {
          for (final child
              in parent.children.whereType<WritersideElementNode>()) {
            parents[child] = parent;
          }
        }
        for (final element in topic.document.elements) {
          if (element.semanticKind == WritersideSemanticKind.variable) {
            final name = element.attributes['name'];
            final parent = parents[element];
            if (name != null &&
                parent?.semanticKind == WritersideSemanticKind.include) {
              references.add(
                WritersideReference(
                  value: name,
                  kind: WritersideSymbolKind.variable,
                  moduleId: moduleId,
                  filePath: topic.filePath,
                  span: element.attributeSpans['name'] ?? element.span,
                  sourceValue: name,
                  origin: parent!.attributes['origin'],
                  scopeReference:
                      "${parent.attributes['from'] ?? ''}#${parent.attributes['element-id'] ?? ''}",
                ),
              );
            } else if (name != null) {
              symbols.add(
                WritersideSymbol(
                  name: name,
                  qualifiedName: '$moduleId:${topic.id}:%$name%',
                  kind: WritersideSymbolKind.variable,
                  moduleId: moduleId,
                  filePath: topic.filePath,
                  span: element.attributeSpans['name'],
                  scopeSpan: parent?.span ?? element.span,
                  instanceCondition: element.attributes['instance'],
                ),
              );
            }
          }
          final id = element.attributes['id']?.trim();
          if (id != null && id.isNotEmpty) {
            indexedElementIds.add(id);
            symbols.add(
              WritersideSymbol(
                name: id,
                qualifiedName: '$moduleId:${topic.id}#$id',
                kind: element.semanticKind == WritersideSemanticKind.snippet
                    ? WritersideSymbolKind.snippet
                    : element.name == 'seealso'
                    ? WritersideSymbolKind.seealso
                    : WritersideSymbolKind.element,
                moduleId: moduleId,
                filePath: topic.filePath,
                span: element.attributeSpans['id'] ?? element.span,
              ),
            );
          }
          _collectElementReferences(
            references,
            element,
            moduleId: moduleId,
            filePath: topic.filePath,
          );
          final parent = parents[element];
          void schemaDiagnostic(
            String code, {
            String? attribute,
            String? reason,
          }) {
            diagnostics.add(
              Diagnostic(
                code: 'writerside.schema.$code',
                severity: DiagnosticSeverity.warning,
                filePath: topic.filePath,
                sourceSpan: element.attributeSpans[attribute] ?? element.span,
                args: {
                  'element': element.name,
                  if (attribute != null) 'attribute': attribute,
                  if (reason != null) 'reason': reason,
                },
              ),
            );
          }

          if (parent != null &&
              WritersideSchema.isKnownElement(parent.name) &&
              !WritersideSchema.childElementNames(
                parent.name,
              ).contains(element.name)) {
            schemaDiagnostic('invalid-parent', reason: parent.name);
          }
          for (final attribute in element.attributes.entries) {
            if (attribute.key.startsWith('xmlns') ||
                element.qualifiedAttributes.any(
                  (qualified) =>
                      qualified.name == attribute.key &&
                      qualified.qualifiedName.contains(':'),
                )) {
              continue;
            }
            if (!WritersideSchema.attributesFor(
                  element.name,
                ).contains(attribute.key) &&
                !attribute.key.startsWith('data-')) {
              schemaDiagnostic('unknown-attribute', attribute: attribute.key);
            }
            final invalid = WritersideSchema.invalidAttributeValue(
              element.name,
              attribute.key,
              attribute.value,
            );
            if (invalid != null) {
              schemaDiagnostic(
                'invalid-attribute-value',
                attribute: attribute.key,
                reason: invalid,
              );
            }
          }
          for (final requiredAttribute
              in WritersideSchema.requiredAttributesFor(element.name)) {
            if (element.semanticKind == WritersideSemanticKind.include &&
                requiredAttribute == 'from') {
              // An omitted source includes an element from the current topic.
              continue;
            }
            if (requiredAttribute == 'href' &&
                element.attributes.containsKey('anchor')) {
              continue;
            }
            if (requiredAttribute == 'openapi-path' &&
                parent?.name == 'api-doc') {
              continue;
            }
            if (requiredAttribute == 'title' &&
                element.children.whereType<WritersideElementNode>().any(
                  (child) => child.name == 'title',
                )) {
              continue;
            }
            if ((element.attributes[requiredAttribute] ?? '').trim().isEmpty) {
              diagnostics.add(
                Diagnostic(
                  code: 'writerside.schema.missing-required-attribute',
                  severity: DiagnosticSeverity.warning,
                  filePath: topic.filePath,
                  args: {
                    'element': element.name,
                    'attribute': requiredAttribute,
                    'builderVersion': WritersideSchema.builderVersion,
                  },
                  sourceSpan: element.span,
                ),
              );
            }
          }
          if (element.name == 'table' &&
              element.attributes['sortable'] == 'true' &&
              !{'header-row', null}.contains(element.attributes['style'])) {
            schemaDiagnostic('invalid-sortable-style', attribute: 'style');
          }
        }
        for (final elementId in topic.elementIds.where(
          (candidate) => !indexedElementIds.contains(candidate.id),
        )) {
          symbols.add(
            WritersideSymbol(
              name: elementId.id,
              qualifiedName: '$moduleId:${topic.id}#${elementId.id}',
              kind: WritersideSymbolKind.element,
              moduleId: moduleId,
              filePath: topic.filePath,
              span: _markdownIdSpan(
                topic.document,
                elementId.id,
                elementId.span,
              ),
            ),
          );
        }
        for (final link in topic.links.where(
          (link) => !references.any(
            (reference) =>
                reference.filePath == topic.filePath &&
                reference.span.startOffset >= link.span.startOffset &&
                reference.span.endOffset <= link.span.endOffset &&
                (reference.kind == WritersideSymbolKind.topic ||
                    reference.kind == WritersideSymbolKind.element),
          ),
        )) {
          references.add(
            WritersideReference(
              value: link.destination,
              kind: WritersideSymbolKind.topic,
              moduleId: moduleId,
              filePath: topic.filePath,
              span: _referenceValueSpan(
                topic.document,
                link.span,
                link.destination,
              ),
              sourceValue: link.destination,
            ),
          );
        }
        for (final image in topic.images) {
          references.add(
            WritersideReference(
              value: image.destination,
              kind: WritersideSymbolKind.image,
              moduleId: moduleId,
              filePath: topic.filePath,
              span: image.span,
              sourceValue: image.destination,
            ),
          );
        }
        for (final variable in topic.variables.where(
          (candidate) => !candidate.escaped,
        )) {
          references.add(
            WritersideReference(
              value: variable.name,
              kind: WritersideSymbolKind.variable,
              moduleId: moduleId,
              filePath: topic.filePath,
              span: variable.span,
              sourceValue: '%${variable.name}%',
            ),
          );
        }
      }
      for (final variable in module.variables) {
        symbols.add(
          WritersideSymbol(
            name: variable.name,
            qualifiedName: '$moduleId:%${variable.name}%',
            kind: WritersideSymbolKind.variable,
            moduleId: moduleId,
            filePath: variable.span.filePath,
            span: variable.span,
            instanceCondition: variable.instanceCondition,
          ),
        );
      }
      for (final instance in module.instances) {
        symbols.add(
          WritersideSymbol(
            name: instance.id,
            qualifiedName: '$moduleId:${instance.id}',
            kind: WritersideSymbolKind.instance,
            moduleId: moduleId,
            filePath: instance.sourceTreePath,
          ),
        );
        for (final node in instance.navigationTocRoots.expand(
          (root) => root.flatten(),
        )) {
          final topicReference = node.topicReference;
          if (topicReference != null) {
            references.add(
              WritersideReference(
                value: topicReference,
                kind: WritersideSymbolKind.topic,
                moduleId: moduleId,
                filePath: node.span.filePath,
                span: node.span,
                origin: node.origin,
                sourceValue: topicReference,
              ),
            );
          }
          final redirectTarget = node.targetForAcceptWebFileNames;
          if (redirectTarget != null) {
            final redirectName =
                node.acceptsWebFileNames ??
                node.acceptsWebFileNamesRef ??
                redirectTarget;
            symbols.add(
              WritersideSymbol(
                name: redirectName,
                qualifiedName: '$moduleId:redirect:$redirectName',
                kind: WritersideSymbolKind.redirect,
                moduleId: moduleId,
                filePath: node.span.filePath,
                span: node.span,
              ),
            );
            references.add(
              WritersideReference(
                value: redirectTarget,
                kind: WritersideSymbolKind.topic,
                moduleId: moduleId,
                filePath: node.span.filePath,
                span: node.span,
                origin: node.origin,
                sourceValue: redirectTarget,
              ),
            );
          }
        }
      }
      for (final group
          in module.instanceGroups?.groups.values ??
              const <WritersideInstanceGroup>[]) {
        symbols.add(
          WritersideSymbol(
            name: group.id,
            qualifiedName: '$moduleId:@${group.id}',
            kind: WritersideSymbolKind.instanceGroup,
            moduleId: moduleId,
            filePath: group.span.filePath,
            span: group.span,
          ),
        );
      }
      for (final category in module.categories) {
        symbols.add(
          WritersideSymbol(
            name: category.id,
            qualifiedName: '$moduleId:${category.id}',
            kind: WritersideSymbolKind.category,
            moduleId: moduleId,
            filePath: category.span.filePath,
            span: category.span,
          ),
        );
      }
    }
    symbols.addAll(fileSymbols);

    final groupedDefinitions = <String, List<WritersideSymbol>>{};
    for (final symbol in symbols.where(
      (symbol) =>
          symbol.kind == WritersideSymbolKind.topic ||
          symbol.kind == WritersideSymbolKind.element ||
          symbol.kind == WritersideSymbolKind.snippet ||
          symbol.kind == WritersideSymbolKind.variable,
    )) {
      // Global variables share a module namespace; lexical scopes also belong
      // to a specific source file, even when their offsets happen to match.
      final scopedFile =
          symbol.kind == WritersideSymbolKind.element ||
              symbol.kind == WritersideSymbolKind.snippet ||
              symbol.scopeSpan != null
          ? symbol.filePath
          : '';
      groupedDefinitions
          .putIfAbsent(
            '${symbol.moduleId}:${symbol.kind.name}:'
            '$scopedFile:'
            '${symbol.name}:${symbol.instanceCondition ?? ''}:${symbol.scopeSpan?.startOffset ?? ''}',
            () => [],
          )
          .add(symbol);
    }
    for (final duplicates in groupedDefinitions.values.where(
      (items) => items.length > 1,
    )) {
      for (final duplicate in duplicates.skip(1)) {
        diagnostics.add(
          Diagnostic(
            code: 'writerside.index.duplicate-symbol',
            severity: DiagnosticSeverity.error,
            filePath: duplicate.filePath,
            args: {
              'name': duplicate.name,
              'kind': duplicate.kind.name,
              'module': duplicate.moduleId,
            },
            sourceSpan: duplicate.span,
            relatedSpans: [if (duplicates.first.span case final first?) first],
          ),
        );
      }
    }

    final modulesById = {
      for (final module in modules) moduleIds[module]!: module,
    };
    // References retain authored values for navigation and source edits. Include
    // diagnostics belong to the document resolver, which has the lexical
    // variables, instance conditions, origins and optional-reference context.

    return WritersideProjectIndex(
      symbols: List.unmodifiable(symbols),
      references: List.unmodifiable(references),
      diagnostics: sortDiagnostics(diagnostics),
      modulesById: modulesById,
    );
  }

  /// Uses the complete project index, including topics outside the active TOC.
  List<WritersideSymbol> symbolsAt(String filePath, int offset) {
    bool contains(SourceSpan span) =>
        span.filePath == filePath &&
        span.startOffset <= offset &&
        offset <= span.endOffset;
    final declarations =
        symbols
            .where((symbol) => symbol.span != null && contains(symbol.span!))
            .toList()
          ..sort(
            (a, b) => (a.span!.endOffset - a.span!.startOffset).compareTo(
              b.span!.endOffset - b.span!.startOffset,
            ),
          );
    final matches =
        references.where((reference) => contains(reference.span)).toList()
          ..sort(
            (a, b) => (a.span.endOffset - a.span.startOffset).compareTo(
              b.span.endOffset - b.span.startOffset,
            ),
          );
    if (matches.isNotEmpty) {
      final reference = matches.first;
      return definitions(
        reference.value,
        moduleId: reference.moduleId,
        origin: reference.origin,
        filePath: reference.filePath,
        referenceOffset: reference.span.startOffset,
        scopeReference: reference.scopeReference,
        kind: reference.kind == WritersideSymbolKind.apiReference
            ? WritersideSymbolKind.apiSpecification
            : reference.kind,
      ).toList();
    }
    return declarations.isEmpty ? const [] : [declarations.first];
  }

  Iterable<WritersideSymbol> definitions(
    String reference, {
    String? moduleId,
    String? origin,
    WritersideSymbolKind? kind,
    String? filePath,
    int? referenceOffset,
    String? scopeReference,
  }) {
    final targetModule = origin ?? moduleId;
    final value = reference.trim();
    if (kind == WritersideSymbolKind.variable) {
      var scopedPath = filePath;
      var scopedOffset = referenceOffset;
      if (scopeReference != null) {
        final target = definitions(
          scopeReference,
          moduleId: targetModule,
          kind: WritersideSymbolKind.snippet,
          filePath: filePath,
        ).firstOrNull;
        scopedPath = target?.filePath;
        final module = modulesById[targetModule];
        final topic = module?.topics
            .where((topic) => topic.filePath == scopedPath)
            .firstOrNull;
        final node = topic?.document
            .contentById(scopeReference.split('#').last)
            ?.firstOrNull;
        scopedOffset = node?.span.startOffset;
      }
      final candidates = symbols
          .where(
            (symbol) =>
                symbol.kind == kind &&
                symbol.name == value &&
                (targetModule == null || symbol.moduleId == targetModule),
          )
          .toList();
      final local =
          candidates
              .where(
                (symbol) =>
                    symbol.scopeSpan != null &&
                    symbol.filePath == scopedPath &&
                    scopedOffset != null &&
                    symbol.scopeSpan!.startOffset <= scopedOffset &&
                    symbol.scopeSpan!.endOffset >= scopedOffset,
              )
              .toList()
            ..sort(
              (a, b) => (a.scopeSpan!.endOffset - a.scopeSpan!.startOffset)
                  .compareTo(b.scopeSpan!.endOffset - b.scopeSpan!.startOffset),
            );
      return local.isEmpty
          ? candidates.where((symbol) => symbol.scopeSpan == null)
          : local.where(
              (symbol) =>
                  symbol.scopeSpan!.startOffset ==
                  local.first.scopeSpan!.startOffset,
            );
    }
    final hash = value.indexOf('#');
    var normalized = hash < 0 ? value : value.substring(hash + 1);
    if (hash >= 0) {
      normalized = decodeWritersideReferenceComponent(normalized);
    }
    final module = modulesById[targetModule];
    final fromTopic = module?.topics
        .where((topic) => topic.filePath == filePath)
        .firstOrNull;
    final targetPath = hash < 0 ? value : value.substring(0, hash);
    final topic =
        targetPath.isEmpty ||
            (hash < 0 &&
                {
                  WritersideSymbolKind.element,
                  WritersideSymbolKind.snippet,
                  WritersideSymbolKind.seealso,
                }.contains(kind))
        ? fromTopic
        : module?.topicByReference(targetPath, fromTopic: fromTopic) ??
              module?.topicsById[targetPath];
    final matchingTopics =
        targetPath.isEmpty ||
            (hash < 0 &&
                {
                  WritersideSymbolKind.element,
                  WritersideSymbolKind.snippet,
                  WritersideSymbolKind.seealso,
                }.contains(kind))
        ? [if (fromTopic != null) fromTopic]
        : module?.topicsMatchingReference(targetPath, fromTopic: fromTopic) ??
              const <WritersideTopic>[];
    final targetPaths = {
      for (final candidate in matchingTopics) candidate.filePath,
      if (topic != null) topic.filePath,
    };
    if (hash >= 0 &&
        targetPath.isNotEmpty &&
        module != null &&
        targetPaths.isEmpty) {
      return const [];
    }
    final wantsElement =
        hash >= 0 ||
        {
          WritersideSymbolKind.element,
          WritersideSymbolKind.snippet,
          WritersideSymbolKind.seealso,
        }.contains(kind);
    if ({
      WritersideSymbolKind.resource,
      WritersideSymbolKind.image,
      WritersideSymbolKind.apiSpecification,
    }.contains(kind)) {
      final candidates = symbols.where(
        (symbol) =>
            symbol.kind == kind &&
            (targetModule == null || symbol.moduleId == targetModule),
      );
      final exact = candidates
          .where(
            (symbol) => symbol.name == value || symbol.qualifiedName == value,
          )
          .toList();
      if (exact.isNotEmpty) return exact;
      final loadedPath = kind == WritersideSymbolKind.resource
          ? module?.referenceData.resources[value]?.path
          : module
                ?.sourceFiles[WritersideSourceLoader.key(filePath ?? '', value)]
                ?.path;
      if (loadedPath != null) {
        return candidates.where((symbol) => symbol.filePath == loadedPath);
      }
      return candidates.where((symbol) => p.basename(symbol.name) == value);
    }
    return symbols.where((symbol) {
      final resourceMatch =
          symbol.kind == WritersideSymbolKind.image ||
          symbol.kind == WritersideSymbolKind.resource ||
          symbol.kind == WritersideSymbolKind.apiSpecification;
      return (targetModule == null || symbol.moduleId == targetModule) &&
          (wantsElement
              ? {
                  WritersideSymbolKind.element,
                  WritersideSymbolKind.snippet,
                  WritersideSymbolKind.seealso,
                }.contains(symbol.kind)
              : kind == null || symbol.kind == kind) &&
          (!wantsElement ||
              (targetPaths.isEmpty
                  ? filePath == null || symbol.filePath == filePath
                  : targetPaths.contains(symbol.filePath))) &&
          (symbol.name == normalized ||
              symbol.qualifiedName == reference ||
              (!wantsElement &&
                  symbol.kind == WritersideSymbolKind.topic &&
                  targetPaths.contains(symbol.filePath)) ||
              (resourceMatch &&
                  p.basename(symbol.name) == p.basename(normalized)));
    });
  }

  Iterable<WritersideReference> findUsages(WritersideSymbol symbol) {
    return references.where((reference) {
      final compatibleKind = switch (symbol.kind) {
        WritersideSymbolKind.element ||
        WritersideSymbolKind.snippet ||
        WritersideSymbolKind.seealso =>
          reference.kind == WritersideSymbolKind.snippet ||
              reference.kind == WritersideSymbolKind.topic ||
              reference.kind == WritersideSymbolKind.element,
        WritersideSymbolKind.apiSpecification =>
          reference.kind == WritersideSymbolKind.apiReference,
        _ => reference.kind == symbol.kind,
      };
      if (!compatibleKind) return false;
      final value = symbol.kind == WritersideSymbolKind.topic
          ? reference.value.split('#').first
          : reference.value;
      return definitions(
        value,
        moduleId: reference.moduleId,
        origin: reference.origin,
        kind: symbol.kind,
        filePath: reference.filePath,
        referenceOffset: reference.span.startOffset,
        scopeReference: reference.scopeReference,
      ).any(
        (target) =>
            target.moduleId == symbol.moduleId &&
            target.filePath == symbol.filePath &&
            target.name == symbol.name &&
            target.scopeSpan?.startOffset == symbol.scopeSpan?.startOffset,
      );
    });
  }

  List<WritersideRenameEdit> safeRenameEdits(
    WritersideSymbol symbol,
    String newName,
  ) {
    // A topic declaration is the filename-derived identity. It must only be
    // changed by the atomic topic-file refactoring, which also renames the
    // file and every semantic reference.
    if (symbol.kind == WritersideSymbolKind.topic) {
      return const [];
    }
    final normalized = newName.trim();
    if (normalized.isEmpty ||
        !RegExp(r'^[A-Za-z_][A-Za-z0-9_.-]*$').hasMatch(normalized) ||
        symbol.span == null ||
        symbol.span!.endOffset - symbol.span!.startOffset !=
            symbol.name.length) {
      return const [];
    }
    if (symbols.any(
      (candidate) =>
          (candidate.kind == symbol.kind ||
              ({
                    WritersideSymbolKind.element,
                    WritersideSymbolKind.snippet,
                    WritersideSymbolKind.seealso,
                  }.contains(candidate.kind) &&
                  {
                    WritersideSymbolKind.element,
                    WritersideSymbolKind.snippet,
                    WritersideSymbolKind.seealso,
                  }.contains(symbol.kind))) &&
          candidate.moduleId == symbol.moduleId &&
          candidate.name == normalized &&
          candidate.filePath == symbol.filePath &&
          candidate.name != symbol.name &&
          candidate.scopeSpan?.startOffset == symbol.scopeSpan?.startOffset,
    )) {
      return const [];
    }
    final usages = findUsages(symbol).where((reference) {
      return reference.value == symbol.name ||
          reference.value.endsWith('#${symbol.name}');
    });
    final seen = <String>{};
    return [
      for (final declaration in symbols.where(
        (candidate) =>
            candidate.kind == symbol.kind &&
            candidate.moduleId == symbol.moduleId &&
            candidate.filePath == symbol.filePath &&
            candidate.name == symbol.name &&
            candidate.scopeSpan?.startOffset == symbol.scopeSpan?.startOffset &&
            candidate.span != null,
      ))
        if (seen.add(
          '${declaration.filePath}:${declaration.span!.startOffset}:${declaration.span!.endOffset}',
        ))
          WritersideRenameEdit(
            filePath: declaration.filePath,
            span: declaration.span!,
            replacement: normalized,
            expectedText: declaration.name,
          ),
      for (final usage in usages)
        if (seen.add(
          '${usage.filePath}:${usage.span.startOffset}:${usage.span.endOffset}',
        ))
          WritersideRenameEdit(
            filePath: usage.filePath,
            span: usage.span,
            expectedText: usage.sourceValue ?? usage.value,
            replacement: _renamedReferenceValue(
              usage.sourceValue ?? usage.value,
              symbol.name,
              normalized,
            ),
          ),
    ];
  }

  Iterable<String> names(WritersideSymbolKind kind, {String? moduleId}) =>
      symbols
          .where(
            (symbol) =>
                symbol.kind == kind &&
                (moduleId == null || symbol.moduleId == moduleId),
          )
          .map((symbol) => symbol.name)
          .toSet();
}

class WritersideProject {
  const WritersideProject({
    required this.rootPath,
    required this.modules,
    required this.activeModuleId,
    required this.activeInstanceId,
    required this.index,
    required this.diagnostics,
    this.moduleDiscoveryComplete = true,
    this.moduleDiscoveryDiagnostics = const [],
    this.inputSnapshot,
  });

  final String rootPath;
  final List<WritersideModule> modules;
  final String? activeModuleId;
  final String? activeInstanceId;
  final WritersideProjectIndex index;
  final List<Diagnostic> diagnostics;
  final bool moduleDiscoveryComplete;
  final List<Diagnostic> moduleDiscoveryDiagnostics;
  final WritersideInputSnapshot? inputSnapshot;

  Future<bool> inputsMatchDisk({
    bool requireDiskSources = false,
    Set<String> ignoredPaths = const {},
  }) => const WritersideExecution().run(
    _checkProjectInputs,
    _ProjectInputs(
      inputSnapshot,
      [for (final m in modules) m.inputSnapshot],
      requireDiskSources,
      ignoredPaths,
    ),
  );

  /// Consumed-input checks for presenting a limited, diagnostic model. Full
  /// freshness and mutation checks continue to use inputsMatchDisk.
  Future<bool> observedInputsMatchDisk() => const WritersideExecution().run(
    _checkProjectInputs,
    _ProjectInputs(
      inputSnapshot,
      [for (final m in modules) m.inputSnapshot],
      false,
      const {},
      allowIncompleteDiscovery: true,
    ),
  );

  WritersideModule? get activeModule {
    for (final module in modules) {
      if (_moduleId(module) == activeModuleId) {
        return module;
      }
    }
    return modules.firstOrNull;
  }

  WritersideInstance? get activeInstance {
    final module = activeModule;
    if (module == null) {
      return null;
    }
    for (final instance in module.instances) {
      if (instance.id == activeInstanceId) {
        return instance;
      }
    }
    return module.instances
        .where((instance) => !instance.isLibrary)
        .firstOrNull;
  }

  Map<String, WritersideModule> get modulesByOrigin => {
    for (final module in modules) _moduleId(module): module,
  };

  /// Returns the module that semantically owns a Writerside topic source.
  ///
  /// Parsed topic identity wins. Discovered-but-unparsed topic candidates are
  /// recognized by their extension and configured topic root. Nested modules
  /// are resolved to the most-specific containing module root.
  WritersideModule? topicOwnerForPath(String filePath) {
    final path = normalizePath(filePath);
    final exact = modules
        .where(
          (module) => module.topics.any(
            (topic) => p.equals(normalizePath(topic.filePath), path),
          ),
        )
        .toList();
    if (exact.isNotEmpty) {
      exact.sort((a, b) => b.rootPath.length.compareTo(a.rootPath.length));
      return exact.first;
    }
    if (!isWritersideTopicSourcePath(path)) return null;
    final candidates = modules.where((module) {
      return module.config.topicRoots.any((configured) {
        final root = normalizePath(p.join(module.rootPath, configured.dir));
        return p.isWithin(root, path);
      });
    }).toList();
    candidates.sort((a, b) => b.rootPath.length.compareTo(a.rootPath.length));
    return candidates.firstOrNull;
  }

  bool isTopicPath(String filePath) => topicOwnerForPath(filePath) != null;

  /// Whether deleting [path] would directly or recursively remove a topic
  /// source or a configured topic root anywhere in the project.
  bool deletionTouchesTopics(String path, {required bool isDirectory}) {
    final candidate = normalizePath(path);
    if (!isDirectory) return isTopicPath(candidate);
    for (final module in modules) {
      for (final configured in module.config.topicRoots) {
        final root = normalizePath(p.join(module.rootPath, configured.dir));
        if (p.equals(candidate, root) ||
            p.isWithin(candidate, root) ||
            p.isWithin(root, candidate)) {
          return true;
        }
      }
      if (module.topics.any(
        (topic) => p.isWithin(candidate, normalizePath(topic.filePath)),
      )) {
        return true;
      }
    }
    return false;
  }

  WritersideProject withSelection({
    required String moduleId,
    String? instanceId,
  }) {
    return WritersideProject(
      rootPath: rootPath,
      modules: modules,
      activeModuleId: moduleId,
      activeInstanceId: instanceId,
      index: index,
      diagnostics: diagnostics,
      moduleDiscoveryComplete: moduleDiscoveryComplete,
      moduleDiscoveryDiagnostics: moduleDiscoveryDiagnostics,
      inputSnapshot: inputSnapshot,
    );
  }

  /// Replaces an in-memory module and rebuilds every topic-derived symbol and
  /// reference while retaining discovered file/resource symbols.
  WritersideProject withModule(WritersideModule module) {
    final previousActiveModule = activeModule;
    final replaced = modules.any(
      (candidate) => p.equals(candidate.rootPath, module.rootPath),
    );
    if (!replaced) {
      return this;
    }
    final nextModules = _resolveProjectModules([
      for (final candidate in modules)
        if (p.equals(candidate.rootPath, module.rootPath))
          module
        else
          candidate,
    ]);
    final nextIndex = WritersideProjectIndex.build(
      nextModules,
      fileSymbols: index.symbols.where(
        (symbol) =>
            symbol.kind == WritersideSymbolKind.image ||
            symbol.kind == WritersideSymbolKind.resource ||
            symbol.kind == WritersideSymbolKind.apiSpecification,
      ),
    );
    final replacedActiveModule =
        previousActiveModule != null &&
        p.equals(previousActiveModule.rootPath, module.rootPath);
    final nextActiveModuleId = replacedActiveModule
        ? _moduleId(module)
        : activeModuleId;
    var nextActiveInstanceId = activeInstanceId;
    if (replacedActiveModule &&
        !module.instances.any(
          (instance) => instance.id == nextActiveInstanceId,
        )) {
      nextActiveInstanceId =
          module.instances
              .where((instance) => !instance.isLibrary)
              .firstOrNull
              ?.id ??
          module.instances.firstOrNull?.id;
    }
    return WritersideProject(
      rootPath: rootPath,
      modules: List.unmodifiable(nextModules),
      activeModuleId: nextActiveModuleId,
      activeInstanceId: nextActiveInstanceId,
      index: nextIndex,
      diagnostics: sortDiagnostics([
        for (final candidate in nextModules) ...candidate.diagnostics,
        ...nextIndex.diagnostics,
        ...writersideWebFileNameDiagnostics(nextModules),
        ...moduleDiscoveryDiagnostics,
      ]),
      moduleDiscoveryComplete: moduleDiscoveryComplete,
      moduleDiscoveryDiagnostics: moduleDiscoveryDiagnostics,
      inputSnapshot: inputSnapshot,
    );
  }
}

bool isWritersideTopicSourcePath(String path) {
  final extension = p.extension(path).toLowerCase();
  return extension == '.md' ||
      extension == '.markdown' ||
      extension == '.topic';
}

class WritersideModuleDiscoveryResult {
  WritersideModuleDiscoveryResult({
    required Iterable<String> roots,
    required Iterable<Diagnostic> diagnostics,
    required this.complete,
  }) : roots = List.unmodifiable(
         roots.map(normalizePath).toSet().toList()..sort(),
       ),
       diagnostics = List.unmodifiable(sortDiagnostics(diagnostics));

  final List<String> roots;
  final List<Diagnostic> diagnostics;
  final bool complete;
}

class WritersideProjectService {
  const WritersideProjectService({
    this.moduleService = const WritersideModuleService(),
    this.scanOptions = const WorkspaceScanOptions(),
    this.moduleDirectoryLister,
  });

  final WritersideModuleService moduleService;
  final WorkspaceScanOptions scanOptions;
  final WorkspaceDirectoryLister? moduleDirectoryLister;

  Future<WritersideModuleDiscoveryResult> discoverModuleRoots(
    String projectRoot,
  ) async {
    final root = normalizePath(projectRoot);
    return _discovery(root, await _scan(root));
  }

  Future<WorkspaceScanResult> _scan(String root) => scanWorkspaceEntities(
    root,
    // Directory names ignored by generic workspace browsing remain
    // semantically valid as Writerside module containers. Explicit VCS
    // metadata remains excluded by the scanner itself.
    options: WorkspaceScanOptions(
      maxParsedFileBytes: scanOptions.maxParsedFileBytes,
      maxParsedDocuments: scanOptions.maxParsedDocuments,
      maxTreeEntries: scanOptions.maxTreeEntries,
      followLinks: false,
      includeUnsupportedFiles: true,
      includeDirectories: true,
      includeHiddenDirectories: true,
      includeExcludedDirectories: true,
    ),
    directoryLister: moduleDirectoryLister,
  );

  WritersideModuleDiscoveryResult _discovery(
    String root,
    WorkspaceScanResult scan,
  ) {
    final direct = [
      p.join(root, 'writerside.cfg'),
      p.join(root, 'project.ihp'),
    ].map(File.new).where((file) => file.existsSync());
    final roots = <String>{for (final file in direct) p.dirname(file.path)};
    for (final file in scan.entities.whereType<File>()) {
      if ({'writerside.cfg', 'project.ihp'}.contains(p.basename(file.path))) {
        roots.add(p.dirname(file.path));
      }
    }
    return WritersideModuleDiscoveryResult(
      roots: roots,
      diagnostics: scan.diagnostics,
      complete: scan.traversalComplete,
    );
  }

  Future<WritersideProject> load(
    String projectRoot, {
    String? preferredModuleRoot,
  }) async => (await openDirectory(
    projectRoot,
    preferredModuleRoot: preferredModuleRoot,
    allowMarkdownFolder: false,
  )).project!;

  /// The Files view and module discovery use the same non-following scan.
  /// Record the original listing for Writerside freshness checks even when
  /// the workspace initially looks like an ordinary Markdown folder.
  Future<
    ({
      WorkspaceScanResult scan,
      LocalMediaIndex media,
      WritersideProject? project,
    })
  >
  openDirectory(
    String projectRoot, {
    String? preferredModuleRoot,
    bool allowMarkdownFolder = true,
  }) async {
    final root = normalizePath(projectRoot);
    final recorder = WritersideInputRecorder(
      root,
      treeEntryLimit: scanOptions.maxTreeEntries,
    );
    final scan = await recorder.observe(() => _scan(root));
    final discovery = _discovery(root, scan);
    final media = await LocalMediaIndex.fromScan(scan);
    if (allowMarkdownFolder && discovery.roots.isEmpty) {
      return (scan: scan, media: media, project: null);
    }
    final project = await recorder.observe(
      () => _loadHere(
        root,
        discovery,
        media,
        scan,
        preferredModuleRoot: preferredModuleRoot,
      ),
    );
    final observed = _projectWithInputs(project, recorder.snapshot);
    if (observed.moduleDiscoveryComplete &&
        observed.modules.every(
          (m) =>
              m.topicDiscoveryComplete &&
              m.unparsedTopicReferences.isEmpty &&
              m.variablesAvailable &&
              m.topics.every((t) => t.document.isWellFormed),
        ) &&
        !await observed.inputsMatchDisk()) {
      throw WritersideInputsChanged(project.rootPath);
    }
    return (scan: scan, media: media, project: observed);
  }

  Future<WritersideProject> _loadHere(
    String projectRoot,
    WritersideModuleDiscoveryResult discovery,
    LocalMediaIndex media,
    WorkspaceScanResult scan, {
    String? preferredModuleRoot,
  }) async {
    var modules = <WritersideModule>[];
    for (final root in discovery.roots) {
      modules.add(
        await moduleService.load(root, options: scanOptions, mediaIndex: media),
      );
    }
    return moduleService.execution.run(
      _buildProjectOnWorker,
      _ProjectBuildInput(
        normalizePath(projectRoot),
        modules,
        await _discoverFileSymbols(modules, inventory: scan),
        discovery,
        preferredModuleRoot,
      ),
    );
  }

  /// Replaces one already-discovered module. Configuration reparses can ask
  /// for file symbols to be rediscovered because image/resource/specification
  /// roots may have changed in the unsaved configuration.
  Future<WritersideProject> replaceModule(
    WritersideProject project,
    WritersideModule module, {
    bool rediscoverFileSymbols = false,
  }) async {
    final replaced = await moduleService.execution.run(_replaceModuleOnWorker, (
      project: project,
      module: module,
    ));
    if (!rediscoverFileSymbols || identical(replaced, project)) {
      return replaced;
    }
    final recorder = WritersideInputRecorder(project.rootPath);
    final symbols = await recorder.observe(
      () => _discoverFileSymbols(replaced.modules),
    );
    final index = await moduleService.execution.run(_indexProjectOnWorker, (
      modules: replaced.modules,
      symbols: symbols,
    ));
    return WritersideProject(
      rootPath: replaced.rootPath,
      modules: replaced.modules,
      activeModuleId: replaced.activeModuleId,
      activeInstanceId: replaced.activeInstanceId,
      index: index,
      diagnostics: sortDiagnostics([
        for (final candidate in replaced.modules) ...candidate.diagnostics,
        ...index.diagnostics,
        ...writersideWebFileNameDiagnostics(replaced.modules),
        ...replaced.moduleDiscoveryDiagnostics,
      ]),
      moduleDiscoveryComplete: replaced.moduleDiscoveryComplete,
      moduleDiscoveryDiagnostics: replaced.moduleDiscoveryDiagnostics,
      inputSnapshot: replaced.inputSnapshot?.withDiscovery(recorder.snapshot),
    );
  }

  Future<List<WritersideSymbol>> _discoverFileSymbols(
    List<WritersideModule> modules, {
    WorkspaceScanResult? inventory,
  }) async {
    final result = <WritersideSymbol>[];
    for (final module in modules) {
      final moduleId = _moduleId(module);
      for (final imageRoot in module.validatedImageDirs) {
        await _addConfiguredDirectorySymbols(
          result,
          inventory: inventory,
          module: module,
          moduleId: moduleId,
          configuredPath: imageRoot,
          kind: WritersideSymbolKind.image,
        );
      }
      await _addConfiguredDirectorySymbols(
        result,
        inventory: inventory,
        module: module,
        moduleId: moduleId,
        configuredPath: module.config.resourcesDir,
        kind: WritersideSymbolKind.resource,
      );
      await _addConfiguredDirectorySymbols(
        result,
        inventory: inventory,
        module: module,
        moduleId: moduleId,
        configuredPath: module.config.apiSpecificationsDir,
        kind: WritersideSymbolKind.apiSpecification,
      );
      final resourcesFile = module.config.resourcesFile;
      if (resourcesFile != null) {
        final absolute = normalizePath(p.join(module.rootPath, resourcesFile));
        if (_insideModule(module, absolute) && File(absolute).existsSync()) {
          result.add(
            WritersideSymbol(
              name: p.normalize(resourcesFile),
              qualifiedName: '$moduleId:${p.normalize(resourcesFile)}',
              kind: WritersideSymbolKind.resource,
              moduleId: moduleId,
              filePath: absolute,
            ),
          );
        }
      }
    }
    return result;
  }

  Future<void> _addConfiguredDirectorySymbols(
    List<WritersideSymbol> result, {
    required WorkspaceScanResult? inventory,
    required WritersideModule module,
    required String moduleId,
    required String? configuredPath,
    required WritersideSymbolKind kind,
  }) async {
    if (configuredPath == null || configuredPath.trim().isEmpty) {
      return;
    }
    final directory = normalizePath(p.join(module.rootPath, configuredPath));
    if (!_insideModule(module, directory) ||
        !Directory(directory).existsSync()) {
      return;
    }
    final Iterable<File> files;
    if (inventory != null && inventory.traversalComplete) {
      files = _symbolFiles(inventory, directory);
    } else {
      // A partial project scan or an edited configuration needs a fresh
      // listing of the configured directory.
      final scan = await scanWorkspaceEntities(
        directory,
        options: WorkspaceScanOptions(
          maxTreeEntries: scanOptions.maxTreeEntries,
          includeUnsupportedFiles: true,
        ),
      );
      files = scan.entities.whereType<File>();
    }
    for (final file in files) {
      final relative = p.normalize(p.relative(file.path, from: directory));
      result.add(
        WritersideSymbol(
          name: relative,
          qualifiedName: '$moduleId:$relative',
          kind: kind,
          moduleId: moduleId,
          filePath: normalizePath(file.path),
        ),
      );
    }
  }

  /// Workspace scans are sorted by path. Seek to this directory's range
  /// instead of walking the entire project for every configured symbol root.
  Iterable<File> _symbolFiles(
    WorkspaceScanResult scan,
    String directory,
  ) sync* {
    final entries = scan.entities;
    final prefix = directory.endsWith(p.separator)
        ? directory
        : '$directory${p.separator}';
    var start = 0;
    var end = entries.length;
    while (start < end) {
      final middle = (start + end) ~/ 2;
      if (entries[middle].path.compareTo(prefix) < 0) {
        start = middle + 1;
      } else {
        end = middle;
      }
    }
    for (var i = start; i < entries.length; i++) {
      final entry = entries[i];
      if (!entry.path.startsWith(prefix)) break;
      if (entry is! File) continue;
      final parts = p.split(entry.path.substring(prefix.length));
      if (parts
          .take(parts.length - 1)
          .any(
            (part) =>
                part.startsWith('.') || ignoredDirectoryNames.contains(part),
          )) {
        continue;
      }
      yield entry;
    }
  }
}

void _collectElementReferences(
  List<WritersideReference> references,
  WritersideElementNode element, {
  required String moduleId,
  required String filePath,
}) {
  for (final attribute in ['instance', 'in']) {
    final value = element.attributes[attribute];
    final span = element.attributeSpans[attribute];
    if (value == null || span == null) continue;
    for (final match in RegExp(r'[A-Za-z_][A-Za-z0-9_.-]*').allMatches(value)) {
      references.add(
        WritersideReference(
          value: match[0]!,
          kind: WritersideSymbolKind.instance,
          moduleId: moduleId,
          filePath: filePath,
          sourceValue: match[0],
          span: SourceSpan(
            filePath: filePath,
            startOffset: span.startOffset + match.start,
            endOffset: span.startOffset + match.end,
            startLine: span.startLine,
            startColumn: span.startColumn + match.start,
            endLine: span.startLine,
            endColumn: span.startColumn + match.end,
          ),
        ),
      );
    }
  }
  final kind = element.semanticKind;
  if (kind == WritersideSemanticKind.include) {
    final from = element.attributes['from'];
    final id = element.attributes['element-id'];
    if (from != null) {
      references.add(
        WritersideReference(
          value: from,
          kind: WritersideSymbolKind.topic,
          moduleId: moduleId,
          filePath: filePath,
          span: element.attributeSpans['from'] ?? element.span,
          origin: element.attributes['origin'],
          sourceValue: from,
        ),
      );
    }
    if (from != null || id != null) {
      references.add(
        WritersideReference(
          value: id == null ? from ?? '' : '${from ?? ''}#$id',
          kind: WritersideSymbolKind.snippet,
          nullable: element.attributes['nullable'] == 'true',
          moduleId: moduleId,
          filePath: filePath,
          span:
              element.attributeSpans[id == null ? 'from' : 'element-id'] ??
              element.span,
          origin: element.attributes['origin'],
          sourceValue: id ?? from,
        ),
      );
    }
  } else if (kind == WritersideSemanticKind.link ||
      kind == WritersideSemanticKind.card) {
    final href = element.attributes['href'];
    if (href != null) {
      references.add(
        WritersideReference(
          value: href,
          kind: WritersideSymbolKind.topic,
          moduleId: moduleId,
          filePath: filePath,
          span: element.attributeSpans['href'] ?? element.span,
          origin: element.attributes['origin'],
          sourceValue: href,
        ),
      );
    }
    final anchor = element.attributes['anchor'];
    if (anchor != null) {
      references.add(
        WritersideReference(
          value: '${href?.split('#').first ?? ''}#$anchor',
          kind: WritersideSymbolKind.element,
          moduleId: moduleId,
          filePath: filePath,
          span: element.attributeSpans['anchor'] ?? element.span,
          origin: element.attributes['origin'],
          sourceValue: anchor,
        ),
      );
    }
  } else if (kind == WritersideSemanticKind.image) {
    final src = element.attributes['src'];
    if (src != null) {
      references.add(
        WritersideReference(
          value: src,
          kind: WritersideSymbolKind.image,
          moduleId: moduleId,
          filePath: filePath,
          span: element.attributeSpans['src'] ?? element.span,
          origin: element.attributes['origin'],
          sourceValue: src,
        ),
      );
    }
  } else if (kind == WritersideSemanticKind.resource) {
    final src = element.attributes['src'];
    if (src != null) {
      references.add(
        WritersideReference(
          value: src,
          kind: WritersideSymbolKind.resource,
          moduleId: moduleId,
          filePath: filePath,
          span: element.attributeSpans['src'] ?? element.span,
          origin: element.attributes['origin'],
          sourceValue: src,
        ),
      );
    }
  } else if (element.name == 'category') {
    final ref = element.attributes['ref'];
    if (ref != null) {
      references.add(
        WritersideReference(
          value: ref,
          kind: WritersideSymbolKind.category,
          moduleId: moduleId,
          filePath: filePath,
          span: element.attributeSpans['ref'] ?? element.span,
          sourceValue: ref,
        ),
      );
    }
  } else if ({
    'api-doc',
    'api-endpoint',
    'api-schema',
    'api-webhook',
  }.contains(element.name)) {
    final attribute = [
      'openapi-path',
      'src',
      'spec',
    ].where(element.attributes.containsKey).firstOrNull;
    final value = attribute == null ? null : element.attributes[attribute];
    if (attribute != null && value != null) {
      references.add(
        WritersideReference(
          value: value,
          kind: WritersideSymbolKind.apiReference,
          moduleId: moduleId,
          filePath: filePath,
          span: element.attributeSpans[attribute] ?? element.span,
          origin: element.attributes['origin'],
          sourceValue: value,
        ),
      );
    }
  }
}

String _moduleId(WritersideModule module) =>
    module.config.moduleName?.trim().isNotEmpty == true
    ? module.config.moduleName!.trim()
    : p.basename(module.rootPath);

SourceSpan _referenceValueSpan(
  WritersideDocument document,
  SourceSpan fallback,
  String value,
) {
  final start = document.source.indexOf(value, fallback.startOffset);
  if (start < 0 || start + value.length > fallback.endOffset) return fallback;
  return SourceSpan.fromOffsets(
    filePath: document.filePath,
    source: document.source,
    startOffset: start,
    endOffset: start + value.length,
  );
}

SourceSpan _markdownIdSpan(
  WritersideDocument document,
  String id,
  SourceSpan fallback,
) {
  final raw = document.source.substring(
    fallback.startOffset,
    fallback.endOffset,
  );
  final match = RegExp(
    r'''\bid\s*=\s*(["'])(.*?)\1''',
  ).allMatches(raw).where((match) => match[2] == id).firstOrNull;
  if (match == null) return fallback;
  final start = fallback.startOffset + match.end - 1 - id.length;
  return SourceSpan.fromOffsets(
    filePath: document.filePath,
    source: document.source,
    startOffset: start,
    endOffset: start + id.length,
  );
}

bool _insideModule(WritersideModule module, String candidate) {
  final root = normalizePath(module.rootPath);
  final normalized = normalizePath(candidate);
  return p.equals(root, normalized) || p.isWithin(root, normalized);
}

String _renamedReferenceValue(
  String sourceValue,
  String oldName,
  String newName,
) {
  if (sourceValue == oldName) {
    return newName;
  }
  if (sourceValue == '%$oldName%') {
    return '%$newName%';
  }
  if (sourceValue.endsWith('#$oldName')) {
    return '${sourceValue.substring(0, sourceValue.length - oldName.length)}'
        '$newName';
  }
  return newName;
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

/// Every dependency replacement gets a fresh semantic pass for every topic,
/// including references from modules other than the one that changed.
List<WritersideModule> _resolveProjectModules(List<WritersideModule> modules) {
  final origins = {for (final module in modules) _moduleId(module): module};
  return [
    for (final module in modules)
      module.copyWith(
        semanticDiagnostics: resolveWritersideModuleDiagnostics(
          module,
          modulesByOrigin: origins,
        ),
      ),
  ];
}

class _ProjectBuildInput {
  const _ProjectBuildInput(
    this.rootPath,
    this.modules,
    this.fileSymbols,
    this.discovery,
    this.preferredModuleRoot,
  );
  final String rootPath;
  final List<WritersideModule> modules;
  final List<WritersideSymbol> fileSymbols;
  final WritersideModuleDiscoveryResult discovery;
  final String? preferredModuleRoot;
}

WritersideProject _buildProjectOnWorker(_ProjectBuildInput input) {
  final modules = _resolveProjectModules(input.modules);
  final index = WritersideProjectIndex.build(
    modules,
    fileSymbols: input.fileSymbols,
  );
  WritersideModule? active;
  if (input.preferredModuleRoot != null) {
    active = modules
        .where(
          (module) => p.equals(module.rootPath, input.preferredModuleRoot!),
        )
        .firstOrNull;
  }
  active ??= modules.firstOrNull;
  final instance = active?.instances
      .where((candidate) => !candidate.isLibrary)
      .firstOrNull;
  return WritersideProject(
    rootPath: input.rootPath,
    modules: List.unmodifiable(modules),
    activeModuleId: active == null ? null : _moduleId(active),
    activeInstanceId: instance?.id,
    index: index,
    diagnostics: sortDiagnostics([
      for (final module in modules) ...module.diagnostics,
      ...index.diagnostics,
      ...writersideWebFileNameDiagnostics(modules),
      ...input.discovery.diagnostics,
    ]),
    moduleDiscoveryComplete: input.discovery.complete,
    moduleDiscoveryDiagnostics: input.discovery.diagnostics,
  );
}

WritersideProject _replaceModuleOnWorker(
  ({WritersideProject project, WritersideModule module}) input,
) => input.project.withModule(input.module);

WritersideProjectIndex _indexProjectOnWorker(
  ({List<WritersideModule> modules, List<WritersideSymbol> symbols}) input,
) => WritersideProjectIndex.build(input.modules, fileSymbols: input.symbols);

WritersideProject _projectWithInputs(
  WritersideProject project,
  WritersideInputSnapshot snapshot,
) => WritersideProject(
  rootPath: project.rootPath,
  modules: project.modules,
  activeModuleId: project.activeModuleId,
  activeInstanceId: project.activeInstanceId,
  index: project.index,
  diagnostics: project.diagnostics,
  moduleDiscoveryComplete: project.moduleDiscoveryComplete,
  moduleDiscoveryDiagnostics: project.moduleDiscoveryDiagnostics,
  inputSnapshot: snapshot,
);

class _ProjectInputs {
  const _ProjectInputs(
    this.project,
    this.modules,
    this.requireDiskSources,
    this.ignoredPaths, {
    this.allowIncompleteDiscovery = false,
  });
  final bool allowIncompleteDiscovery;
  final WritersideInputSnapshot? project;
  final List<WritersideInputSnapshot?> modules;
  final bool requireDiskSources;
  final Set<String> ignoredPaths;
}

Future<bool> _checkProjectInputs(_ProjectInputs input) async {
  for (final snapshot in [input.project, ...input.modules]) {
    if (snapshot == null) return false;
    final matches = input.allowIncompleteDiscovery
        ? await snapshot.matchesObservedInputs()
        : await snapshot.matchesDisk(
            requireDiskSources: input.requireDiskSources,
            ignoredPaths: input.ignoredPaths,
          );
    if (!matches) return false;
  }
  return true;
}
