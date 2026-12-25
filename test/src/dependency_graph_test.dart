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
  test('BusyMark libraries have no dependency cycles', () async {
    final dependencies = <String, Set<String>>{};
    await for (final file in Directory(
      'lib',
    ).list(recursive: true, followLinks: false)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final path = p.relative(file.path, from: 'lib');
      // Flutter generates mutually importing locale classes and their base.
      if (p.isWithin('l10n/generated', path)) continue;
      final imports = dependencies[path] = {};
      for (final uri in _directives(await file.readAsString())) {
        const package = 'package:busymark/';
        if (uri.startsWith(package)) {
          imports.add(p.normalize(uri.substring(package.length)));
        } else if (!Uri.parse(uri).hasScheme) {
          imports.add(p.normalize(p.join(p.dirname(path), uri)));
        }
      }
    }

    final visited = <String>{};
    final stack = <String>[];
    void visit(String path) {
      if (!dependencies.containsKey(path)) return;
      final start = stack.indexOf(path);
      if (start >= 0) {
        fail(
          'Circular dependency\n${[...stack.skip(start), path].join(' -> ')}',
        );
      }
      if (!visited.add(path)) return;
      stack.add(path);
      for (final target in dependencies[path]!) {
        visit(target);
      }
      stack.removeLast();
    }

    expect(dependencies, contains('src/markdown/markdown_parser.dart'));
    for (final path in dependencies.keys) {
      visit(path);
    }
  });
}
