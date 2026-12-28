import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

Iterable<String> _directives(String source) sync* {
  final unit = parseString(content: source).unit;
  for (final directive in unit.directives.whereType<UriBasedDirective>()) {
    yield directive.uri.stringValue!;
    if (directive is NamespaceDirective) {
      for (final configuration in directive.configurations) {
        yield configuration.uri.stringValue!;
      }
    }
  }
}

void main() {
  test(
    'BusyMark libraries respect dependency direction and have no cycles',
    () async {
      final dependencies = <String, Set<String>>{};
      await for (final file in Directory(
        'lib',
      ).list(recursive: true, followLinks: false)) {
        if (file is! File || !file.path.endsWith('.dart')) continue;
        final path = p.relative(file.path, from: 'lib');
        // Flutter generates mutually importing locale classes and their base.
        if (p.isWithin('l10n/generated', path)) continue;
        final imports = dependencies[path] = {};
        const notesDomain = 'src/nextcloud_notes/domain';
        final domain = p.isWithin(notesDomain, path);
        final historyLogic =
            p.isWithin('src/local_history', path) &&
            p.basename(path) != 'local_history_controller.dart';
        final workspaceLogic =
            p.isWithin('src/workspace', path) &&
            !const {
              'workspace_controller.dart',
              'workspace_safety.dart',
              'settings_navigation.dart',
              'outline_navigation.dart',
            }.contains(p.basename(path));
        for (final uri in _directives(await file.readAsString())) {
          if ((historyLogic || workspaceLogic) &&
              (uri.startsWith('package:flutter_riverpod/') ||
                  uri.startsWith('package:riverpod/'))) {
            fail(
              'State management belongs at the controller boundary: $path -> $uri',
            );
          }
          if (domain &&
              (uri.startsWith('package:flutter/') ||
                  uri.startsWith('package:flutter_riverpod/') ||
                  uri.startsWith('package:material_ui/') ||
                  uri == 'dart:ui' ||
                  uri == 'dart:io')) {
            fail('$path depends on $uri outside the Notes domain');
          }
          const package = 'package:busymark/';
          if (uri.startsWith(package)) {
            imports.add(p.normalize(uri.substring(package.length)));
          } else if (!Uri.parse(uri).hasScheme) {
            imports.add(p.normalize(p.join(p.dirname(path), uri)));
          }
        }
        for (final target in imports) {
          // Startup replay coordinates history commands. Checkpoint creation
          // and the other policies can work from values alone.
          if ((historyLogic || workspaceLogic) &&
              (target == 'src/workspace/workspace_controller.dart' ||
                  target == 'src/local_history/local_history_controller.dart' &&
                      path != 'src/workspace/session_reconciler.dart')) {
            fail('Policy depends on a controller: $path -> $target');
          }
          if (p.isWithin('src', path) &&
              (p.isWithin('src/acceptance', target) &&
                      !p.isWithin('src/acceptance', path) ||
                  p.isWithin('src/bootstrap', target) &&
                      !p.isWithin('src/bootstrap', path))) {
            fail(
              'Only an entry point can compose this module: $path -> $target',
            );
          }
          if (p.isWithin('src/core', path) && !p.isWithin('src/core', target)) {
            fail('Core depends on a feature or UI adapter: $path -> $target');
          }
          if (domain &&
              !p.isWithin(notesDomain, target) &&
              !p.isWithin('src/core', target)) {
            fail('Notes domain depends on a higher layer: $path -> $target');
          }
        }
      }

      expect(dependencies, contains('src/markdown/markdown_parser.dart'));
      _expectAcyclic(dependencies);

      // A library DAG can still tie two whole features together through
      // distinct files. Check all multi-feature paths, including longer cycles.
      final features = <String, Set<String>>{};
      for (final entry in dependencies.entries) {
        if (!p.isWithin('src', entry.key)) continue;
        final from = p.split(entry.key)[1];
        final edges = features.putIfAbsent(from, () => {});
        for (final target in entry.value) {
          if (!p.isWithin('src', target)) continue;
          final to = p.split(target)[1];
          if (from != to) edges.add(to);
        }
      }
      _expectAcyclic(features);
    },
  );
}

void _expectAcyclic(Map<String, Set<String>> dependencies) {
  final visited = <String>{};
  final stack = <String>[];
  void visit(String path) {
    if (!dependencies.containsKey(path)) return;
    final start = stack.indexOf(path);
    if (start >= 0) {
      fail('Circular dependency\n${[...stack.skip(start), path].join(' -> ')}');
    }
    if (!visited.add(path)) return;
    stack.add(path);
    for (final target in dependencies[path]!) {
      visit(target);
    }
    stack.removeLast();
  }

  for (final path in dependencies.keys) {
    visit(path);
  }
}
