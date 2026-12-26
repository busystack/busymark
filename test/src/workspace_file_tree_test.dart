import 'package:busymark/src/workspace/workspace_file_tree.dart';
import 'package:busymark/src/workspace/workspace_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DocumentFile file(String name) => DocumentFile(
    absolutePath: '/root/$name',
    relativePath: name,
    kind: DocumentKind.markdown,
    size: 12,
    lastModified: DateTime(2026),
  );
  final workspace = Workspace(
    id: 'one',
    rootPath: '/root',
    kind: WorkspaceKind.markdownFolder,
    openedAt: DateTime(2026),
    diagnostics: const [],
    files: [
      file('top.md'),
      file('docs/x.md'),
      file('docs/b/y.md'),
      file('docs/a.md'),
    ],
    directories: const [
      WorkspaceDirectory(absolutePath: '/root/empty', relativePath: 'empty'),
    ],
  );

  test('typing does not rebuild rows or the sorted inventory', () {
    final tree = WorkspaceFileTree()..update(workspace);
    final first = tree.visibleEntries;
    expect(first.map((e) => e.node.name), [
      'docs',
      'b',
      'a.md',
      'x.md',
      'empty',
      'top.md',
    ]);
    for (var i = 0; i < 100; i++) {
      tree.update(
        workspace.copyWith(
          sourceOverrides: {'/root/top.md': 'edit $i'},
          runtimeDiagnostics: [],
        ),
      );
      expect(tree.visibleEntries, same(first));
      expect(
        tree.visibleEntryForPath('/root/docs/./x.md')?.node,
        same(first[3].node),
      );
    }
    tree.toggle('docs');
    expect(tree.visibleEntryForPath('/root/docs/x.md'), isNull);
    expect(tree.visibleEntries.first.node, same(first.first.node));
    tree.update(workspace.copyWith(activeFilePath: '/root/docs/b/y.md'));
    expect(tree.visibleEntryForPath('/root/docs/b/y.md')?.depth, 2);
    tree.toggle('docs/b');
    tree.update(workspace.copyWith(activeFilePath: '/root/docs/b/y.md'));
    expect(tree.visibleEntryForPath('/root/docs/b/y.md'), isNull);
    tree.revealDirectory('/root/docs/b');
    expect(tree.visibleEntryForPath('/root/docs/b/y.md')?.depth, 2);
  });

  test('only current files and directories participate in lookup', () {
    final tree = WorkspaceFileTree()..update(workspace);
    final next = workspace.copyWith(files: [file('new.md')]);
    tree.update(next);
    expect(tree.visibleEntryForPath('/root/docs'), isNull);
    expect(
      tree.visibleEntryForPath('/root/new.md')?.node.file,
      same(next.files.single),
    );
    expect(tree.visibleEntryForPath('/root/empty'), isNotNull);
    tree.update(next.copyWith(directories: const []));
    expect(tree.visibleEntryForPath('/root/empty'), isNull);
    expect(tree.visibleEntries, hasLength(1));
  });
}
