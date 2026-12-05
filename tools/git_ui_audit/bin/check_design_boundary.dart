import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';
import 'package:busymark_git_ui_audit/material_boundary.dart';

// Only real application mounting/lifetime sites may consume Git UI contracts.
// These are exact symbol identities, not a prefix/name exemption for wrappers.
const mounts = <String, Set<String>>{
  'src/workspace/workspace_tabs.dart': {'GitReviewTabs', 'GitReview'},
  'src/workspace/workspace_tab_actions.dart': {
    'GitReviewTabs',
    'GitDismissalRegistry',
  },
  'src/workspace/workspace_safety.dart': {'GitDismissalRegistry'},
  'src/workspace/presentation/workspace_screen.dart': {
    'GitSidebarView',
    'GitReviewTabs',
    'GitReview',
    // Files rows consume shared status classification, not Git workflow UI.
    'GitFileTreeDecorations',
    'GitTreeDecoration',
  },
  'src/app/busymark_design.dart': {
    'GitTreeDecoration',
    'gitTreeDecorationStyle',
  },
  'src/app/busymark_app.dart': {
    'gitMayDismissMessageDrafts',
    'GitDraftStore',
    'GitReviewTabs',
    'GitDismissalRegistry',
    'GitSession',
    'GitHost',
  },
  'src/app/git_dismissal.dart': {
    'GitDismissalRegistry',
    'GitSession',
    'GitFlushableDraftStore',
    'GitHost',
  },
};
const presentationMounts = <String, Set<String>>{
  'src/app/busymark_app.dart': {'sharedGitReviewProvider', 'SharedGitReviews'},
  'src/workspace/workspace_tab_actions.dart': {
    'sharedGitReviewProvider',
    'SharedGitReviews',
  },
  'src/workspace/presentation/workspace_screen.dart': {
    'busyMarkGitSidebarMinimumWidth',
    'sharedGitReviewProvider',
    'SharedGitReviews',
    'BusyMarkGitWorkspaceScope',
    'BusyMarkSharedGitReview',
    'BusyMarkSharedGitSidebar',
    'showBusyMarkSharedGitAction',
    'busyMarkPresentGitTabMenu',
    'stageBusyMarkFiles',
    // Document-versus-disk recovery and Files VCS decoration are host duties.
    'GitDiffViewer',
    'busyMarkVcsFileColorForGitStatus',
    'busyMarkVcsFileColorForChangeStatus',
    'busyMarkFileTreeDecorations',
  },
};

bool isGitPresentationLibrary(String relative) =>
    relative.startsWith('src/git/presentation/') ||
    relative.startsWith('src/git/application/shared_git_');

class Boundary extends RecursiveAstVisitor<void> {
  Boundary(this.path);
  final String path;
  final errors = <String>[];
  void check(AstNode node, Element? element) {
    if (element == null) return;
    final uri = element.library?.uri.toString() ?? '';
    final declaration = element is FormalParameterElement
        ? element.enclosingElement
        : element;
    final owner = declaration is ConstructorElement
        ? declaration.enclosingElement
        : declaration;
    final enclosing = owner?.enclosingElement;
    final symbol = enclosing is InterfaceElement ? enclosing.name : owner?.name;
    final shared = uri.startsWith('package:busystack_git_flutter/');
    final adapter =
        uri.startsWith('package:busymark/src/git/application/shared_git_') ||
        uri.startsWith('package:busymark/src/git/presentation/');
    if (shared && !(mounts[path]?.contains(symbol) ?? false) ||
        adapter && !(presentationMounts[path]?.contains(symbol) ?? false)) {
      errors.add(
        '$path:${node.offset}: general presentation depends on $uri ($symbol)',
      );
    }
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    check(node, node.element);
    super.visitSimpleIdentifier(node);
  }

  @override
  void visitConstructorName(ConstructorName node) {
    check(node, node.element);
    super.visitConstructorName(node);
  }

  @override
  void visitNamedType(NamedType node) {
    // Compare the actual class behind typedefs with the exact shared mount
    // contracts, including BusyMark's document-tab aliases.
    final type = node.type;
    check(node, type is InterfaceType ? type.element : node.element);
    super.visitNamedType(node);
  }
}

List<String> auditUnit(String relative, CompilationUnit unit) {
  final visitor = Boundary(relative);
  unit.accept(visitor);
  final errors = [...visitor.errors, ...auditMaterialControls(relative, unit)];
  // Imports and re-exports with no use must also fail. Exact mount permission
  // still checks every resolved symbol; it never permits generic primitives.
  for (final directive in unit.directives.whereType<UriBasedDirective>()) {
    final target = switch (directive) {
      ImportDirective() =>
        directive.libraryImport?.importedLibrary?.uri.toString(),
      ExportDirective() =>
        directive.libraryExport?.exportedLibrary?.uri.toString(),
      _ => null,
    };
    if (target?.startsWith('package:busystack_git_flutter/') == true &&
            (directive is ExportDirective || !mounts.containsKey(relative)) ||
        target ==
                'package:busymark/src/git/application/shared_git_presentation.dart' &&
            (directive is ExportDirective ||
                !presentationMounts.containsKey(relative))) {
      errors.add(
        '$relative:${directive.offset}: unauthorized Git UI import/export',
      );
    }
  }
  return errors;
}

Future<List<String>> audit(Directory root, {List<File>? only}) async {
  // Scan every ordinary library. A wrapper/re-export cannot hide its import
  // in a helper file, and resolved identities survive prefixes and typedefs.
  final files =
      only ??
      Directory('${root.path}/lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where(
            (f) =>
                f.path.endsWith('.dart') &&
                !isGitPresentationLibrary(
                  f.path.substring('${root.path}/lib/'.length),
                ) &&
                !f.path.contains('/l10n/generated/'),
          )
          .toList();
  final collection = AnalysisContextCollection(
    includedPaths: files.map((f) => f.absolute.path).toList(),
  );
  final errors = <String>[];
  try {
    for (final file in files) {
      final path = file.absolute.path;
      final result = await collection
          .contextFor(path)
          .currentSession
          .getResolvedUnit(path);
      if (result is! ResolvedUnitResult ||
          result.diagnostics.any(
            (d) => d.diagnosticCode.severity == DiagnosticSeverity.ERROR,
          )) {
        errors.add('Cannot resolve architecture input: $path');
        continue;
      }
      final libPrefix = '${root.path}/lib/';
      final relative = path.startsWith(libPrefix)
          ? path.substring(libPrefix.length)
          : path.substring(root.path.length + 1);
      errors.addAll(auditUnit(relative, result.unit));
    }
  } finally {
    await collection.dispose();
  }
  return errors;
}

Future<void> main(List<String> args) async {
  final root = Directory(
    Directory.fromUri(Platform.script.resolve('../../../'))
        .resolveSymbolicLinksSync(),
  );
  if (args.contains('--self-test')) {
    // An engine/service helper cannot hide general UI simply by living under
    // src/git. Only the actual presentation boundary has that ownership.
    if (isGitPresentationLibrary('src/git/application/engine_helper.dart') ||
        isGitPresentationLibrary('src/git/renamed_wrapper.dart') ||
        !isGitPresentationLibrary(
          'src/git/application/shared_git_presentation.dart',
        ) ||
        !isGitPresentationLibrary(
          'src/git/presentation/git_diff_viewer.dart',
        )) {
      throw StateError('Git presentation boundary changed');
    }
    final cache = Directory('${root.path}/.dart_tool');
    final folder = cache.createTempSync('design_boundary_fixture-');
    try {
      final fixtures = <String, String>{
        'direct': "import 'package:busystack_git_flutter/busystack_git_flutter.dart' as g; final bad = g.NativeFocusStyle.color;",
        'alias': "import 'package:busystack_git_flutter/busystack_git_flutter.dart' as g; typedef Renamed = g.NativeSidebarHeader;",
        'export': "export 'package:busystack_git_flutter/busystack_git_flutter.dart' show NativeFocusIndicator;",
        'export_all': "export 'package:busystack_git_flutter/busystack_git_flutter.dart';",
        'helper': "import 'package:busystack_git_flutter/busystack_git_flutter.dart' as g; Object wrapper() => g.GitContextMenuKeys();",
        'indirect': "import 'helper.dart'; final hidden = wrapper;",
        'adapter': "import 'package:busymark/src/git/application/shared_git_presentation.dart' as g; const hidden = g.BusyMarkGitPresentation();",
        'good': "import 'package:busymark/src/app/busymark_design.dart'; const good = BusyMarkSidebarHeader(title: 'Files');",
        'decoration_style': "import 'package:busystack_git_flutter/busystack_git_flutter.dart' as g; final style = g.gitTreeDecorationStyle;",
        'decoration_data': "import 'package:busystack_git_flutter/busystack_git_flutter.dart' as g; import 'package:busymark/src/git/application/shared_git_decorations.dart'; g.GitTreeDecoration? decoration; g.GitFileTreeDecorations? decorations; final adapt = busyMarkFileTreeDecorations;",
        'material_direct': "import 'package:material_ui/material_ui.dart' as m; Object play() => m.Slider(value: 0.5, onChanged: (_) {});",
        'material_alias': "import 'package:material_ui/material_ui.dart' as m; typedef Renamed = m.TextButton; const bad = Renamed.new;",
        'material_route': "import 'package:material_ui/material_ui.dart' as m; final bad = m.showDialog<void>;",
        'material_wrapper': "import 'package:material_ui/material_ui.dart' as m; Object disguised() => m.AlertDialog();",
        'material_subclass': "import 'package:material_ui/material_ui.dart' as m; class Disguised extends m.TextButton { const Disguised({super.key}) : super(onPressed: null, child: const m.Text('Bad')); }",
        'material_surface': "import 'package:flutter/material.dart' as ui; final nested = ui.Material(child: const ui.Text('Feature'));",
        'material_list_tile': "import 'package:material_ui/material_ui.dart' as m; const rawRow = m.ListTile(title: m.Text('Feature'));",
        'material_ink_well_wrapper': "import 'package:flutter/material.dart' as ui; ui.Widget card() => ui.InkWell(onTap: () {}, child: const ui.Text('Feature'));",
        'material_ink_response_alias': "import 'package:material_ui/material_ui.dart' as m; typedef TouchTarget = m.InkResponse; const rawFactory = TouchTarget.new;",
        'material_ink_well_subclass_alias': "import 'package:flutter/material.dart' as ui; typedef RawTap = ui.InkWell; final class FeatureTap extends RawTap { const FeatureTap({super.key}); }",
        'material_good': "import 'package:busymark/src/app/busymark_design.dart'; const good = BusyMarkRangeSlider(label: 'Volume', value: .5, onChanged: null);",
        'material_shadowed': 'class TextButton { const TextButton(); } const local = TextButton();',
        'legacy_material_one': "import 'package:material_ui/material_ui.dart' as m; class SearchSidebar { Object build() => m.TextButton(onPressed: null, child: const m.Text('Existing')); }",
        'legacy_material_two': "import 'package:material_ui/material_ui.dart' as m; class SearchSidebar { Object build() => [m.TextButton(onPressed: null, child: const m.Text('Existing')), m.TextButton(onPressed: null, child: const m.Text('Extra'))]; }",
        'legacy_surface_one': "import 'package:flutter/material.dart' as ui; class _FullScreenDiagramState { Object build() => ui.Material(); }",
        'legacy_surface_two': "import 'package:flutter/material.dart' as ui; class _FullScreenDiagramState { Object build() => [ui.Material(), ui.Material()]; }",
        'legacy_surface_other': "import 'package:flutter/material.dart' as ui; class _FullScreenDiagramState { Object build() => [ui.Material(), ui.InkResponse()]; }",
      };
      final files = <String, File>{};
      for (final entry in fixtures.entries) {
        files[entry.key] = File('${folder.path}/${entry.key}.dart')
          ..writeAsStringSync(entry.value);
      }
      final errors = await audit(root, only: files.values.toList());
      for (final key in [
        'direct',
        'alias',
        'export',
        'export_all',
        'helper',
        'adapter',
        'material_direct',
        'material_alias',
        'material_route',
        'material_wrapper',
        'material_subclass',
      ]) {
        if (!errors.any((e) => e.contains('/$key.dart:'))) {
          throw StateError('Violation escaped: $key');
        }
      }
      if (errors.any((e) => e.contains('/good.dart:'))) {
        throw StateError('BusyMark design rejected');
      }
      for (final key in ['material_good', 'material_shadowed']) {
        if (errors.any((e) => e.contains('/$key.dart:'))) {
          throw StateError('Non-Material usage rejected: $key');
        }
      }
      if (errors.any((e) => e.startsWith('Cannot resolve'))) {
        throw StateError('Adversarial fixture failed to resolve: $errors');
      }
      const lowLevelUses = {
        'material_surface': 'Material',
        'material_list_tile': 'ListTile',
        'material_ink_well_wrapper': 'InkWell',
        'material_ink_response_alias': 'InkResponse',
        'material_ink_well_subclass_alias': 'InkWell',
      };
      for (final MapEntry(:key, :value) in lowLevelUses.entries) {
        if (!errors.any(
          (error) => error.contains('/$key.dart:') && error.endsWith(' $value'),
        )) {
          throw StateError(
            'Unauthorized $value escaped the design audit: $key',
          );
        }
      }
      final collection = AnalysisContextCollection(
        includedPaths: [folder.absolute.path],
      );
      try {
        Future<List<String>> checkFixture(String relative, String key) async {
          final path = files[key]!.absolute.path;
          final result = await collection
              .contextFor(path)
              .currentSession
              .getResolvedUnit(path);
          if (result is! ResolvedUnitResult ||
              result.diagnostics.any(
                (d) => d.diagnosticCode.severity == DiagnosticSeverity.ERROR,
              )) {
            throw StateError('Cannot resolve mount fixture: $key');
          }
          return auditUnit(relative, result.unit);
        }

        const design = 'src/app/busymark_design.dart';
        const similar = 'src/editor/renamed/busymark_design.dart';
        for (final key in ['material_direct', ...lowLevelUses.keys]) {
          if ((await checkFixture(design, key)).isNotEmpty ||
              (await checkFixture(similar, key)).isEmpty) {
            throw StateError('Material ownership escaped its exact file: $key');
          }
        }
        const legacy = 'src/search/search_sidebar.dart';
        if ((await checkFixture(legacy, 'legacy_material_one')).isNotEmpty ||
            (await checkFixture(legacy, 'legacy_material_two')).length != 1) {
          throw StateError('Legacy raw control allowance is not bounded');
        }
        const legacySurface = 'src/visualization/visualization_card.dart';
        if ((await checkFixture(
              legacySurface,
              'legacy_surface_one',
            )).isNotEmpty ||
            (await checkFixture(legacySurface, 'legacy_surface_two')).length !=
                1 ||
            (await checkFixture(
                  legacySurface,
                  'legacy_surface_other',
                )).length !=
                1) {
          throw StateError(
            'Legacy surface allowance is not limited to its use',
          );
        }
        for (final entry in {
          'src/app/busymark_design.dart': 'decoration_style',
          'src/workspace/presentation/workspace_screen.dart': 'decoration_data',
        }.entries) {
          if ((await checkFixture(entry.key, entry.value)).isNotEmpty) {
            throw StateError('Files VCS decoration rejected at ${entry.key}');
          }
          for (final key in [
            'direct',
            'alias',
            'export',
            'export_all',
            'helper',
          ]) {
            if ((await checkFixture(entry.key, key)).isEmpty) {
              throw StateError('Git primitive escaped at ${entry.key}: $key');
            }
          }
          if ((await checkFixture(
            entry.key,
            entry.value == 'decoration_style'
                ? 'decoration_data'
                : 'decoration_style',
          )).isEmpty) {
            throw StateError('Files decoration escaped its exact mount');
          }
        }
      } finally {
        await collection.dispose();
      }
      stdout.writeln('Design dependency adversarial fixtures passed.');
    } finally {
      folder.deleteSync(recursive: true);
    }
    return;
  }
  final errors = await audit(root);
  for (final error in errors) {
    stderr.writeln(error);
  }
  if (errors.isNotEmpty) {
    exitCode = 1;
  } else {
    stdout.writeln('BusyMark general design dependency boundary passed.');
  }
}
