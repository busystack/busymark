import 'dart:convert';
import 'dart:io';

import 'package:busymark/src/git/application/git_workspace_eligibility.dart';
import 'package:busystack_git/busystack_git.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../.dart_tool/resolved_git/busystack_git/test/support/repository_fixture.dart';

void main() {
  late RepositoryFixture fixture;
  setUp(() async => fixture = await RepositoryFixture.create());
  tearDown(() async => fixture.close());

  Future<RepositoryId?> attach(String path) async {
    final repository = await fixture.engine.discover(path);
    if (repository != null) {
      await requireGitWorkspaceRoot(
        path,
        repository.root,
        bare: repository.bare,
      );
    }
    return repository;
  }

  test(
    'root and equivalent spellings accepted; independently opened descendant rejected',
    () async {
      await fixture.commit('docs/a.md', utf8.encode('one\n'), 'initial');
      final root = fixture.repository.root;
      expect((await attach(root))!.key, fixture.repository.key);
      expect((await attach('$root/docs/..'))!.root, root);
      final alias = Link('${fixture.directory.path}/alias');
      await alias.create(root);
      expect((await attach(alias.path))!.root, root);
      await expectLater(
        attach('$root/docs'),
        throwsA(
          isA<GitWorkspaceRootRequired>().having(
            (e) => e.repositoryRoot,
            'root',
            root,
          ),
        ),
      );
      // Discovery remains unchanged for other hosts, including BusyFiles.
      expect(
        (await fixture.engine.discover('$root/docs'))!.key,
        fixture.repository.key,
      );
      expect(await File('$root/docs/.git').exists(), isFalse);
      expect(await File('$root/docs/a.md').readAsString(), 'one\n');
    },
  );

  test(
    'gitfile worktree and submodule roots use their own identities',
    () async {
      await fixture.commit('a.md', utf8.encode('one\n'), 'initial');
      final worktree = '${fixture.directory.path}/linked';
      await fixture.git(['worktree', 'add', '-b', 'linked', worktree]);
      final linked = (await attach(worktree))!;
      expect(await File('$worktree/.git').exists(), isTrue);
      expect(linked.root, worktree);
      expect(linked.key, isNot(fixture.repository.key));
      await fixture.git([
        '-c',
        'protocol.file.allow=always',
        'submodule',
        'add',
        fixture.root.path,
        'module',
      ]);
      final module = (await attach('${fixture.root.path}/module'))!;
      expect(await File('${module.root}/.git').exists(), isTrue);
      expect(module.root, '${fixture.root.path}/module');
      expect(module.key, isNot(fixture.repository.key));
      expect(module.key, isNot(linked.key));
    },
  );

  test('bare metadata directory has no eligible working-tree root', () async {
    final path = '${fixture.directory.path}/bare.git';
    await fixture.git(['init', '--bare', path]);
    final discovered = (await fixture.engine.discover(path))!;
    expect(discovered.bare, isTrue);
    await expectLater(attach(path), throwsA(isA<GitWorkspaceRootRequired>()));
  });
  test('unborn root accepted; ordinary folder remains uninitialized', () async {
    expect((await attach(fixture.root.path))!.root, fixture.root.path);
    final empty = await Directory(
      '${fixture.directory.path}/ordinary',
    ).create();
    expect(await attach(empty.path), isNull);
    expect(await Directory('${empty.path}/.git').exists(), isFalse);
  });
}
