import 'dart:io';
import 'dart:typed_data';
import 'package:busymark/src/git/application/shared_git_integration.dart';
import 'dart:convert';
import 'package:busystack_git/busystack_git.dart' as shared;
import 'package:flutter_test/flutter_test.dart';
// The source-complete sibling layout supplies the same isolated Git fixture
// used by the engine; application tests never inherit the user's Git config.
import '../../../.dart_tool/resolved_git/busystack_git/test/support/repository_fixture.dart';
import '../../../.dart_tool/resolved_git/busystack_git/test/support/isolated_runner.dart';

void main() {
  late RepositoryFixture f;
  setUp(() async => f = await RepositoryFixture.create());
  tearDown(() async => f.close());
  test(
    'AI requests only the staged patch without viewer content or remotes',
    () async {
      await f.commit('a.md', utf8.encode('original\n'), 'initial');
      final file = File('${f.root.path}/a.md');
      await file.writeAsString('staged\n');
      await f.git(['add', '--', 'a.md']);
      await file.writeAsString('unstaged\n');
      final commands = <List<String>>[];
      final client = shared.GitEngine(
        authorize: (_) => true,
        runner: IsolatedGitRunner(
          f.home,
          beforeRun: (args, _) async {
            commands.add(List.of(args));
          },
        ),
      );
      final repository = (await client.discover(f.root.path))!;
      expect(
        commands.any((args) => args.contains('status')),
        isFalse,
        reason: 'Discovery needs repository identity, not another status scan.',
      );
      commands.clear();
      const comparison = shared.GitDiffSpec(
        shared.ContentVersion.absent(),
        shared.ContentVersion.index(),
      );
      final input = await client.patch(repository, comparison);
      final patch = utf8.decode(input.bytes);
      expect(patch, contains('-original\n+staged\n'));
      expect(patch, isNot(contains('+unstaged')));
      expect(commands.any((args) => args.contains('diff')), isTrue);
      for (final command in ['ls-tree', 'show', 'cat-file', 'remote']) {
        expect(
          commands.any((args) => args.contains(command)),
          isFalse,
          reason: 'AI patch access does not need $command.',
        );
      }
      await f.git(['add', '--', 'a.md']);
      final latest = await client.patch(repository, comparison);
      expect(
        shared.fingerprint(latest.bytes),
        isNot(shared.fingerprint(input.bytes)),
      );
    },
  );
  test(
    'authoring status never turns an escaped byte filename into a mutation path',
    () async {
      final path = shared.RepoPath([255]);
      final raw = File.fromRawPath(
        Uint8List.fromList([...utf8.encode('${f.root.path}/'), ...path.bytes]),
      );
      await raw.writeAsBytes([1, 2, 3]);
      final literal = File('${f.root.path}/${path.display}');
      await literal.writeAsString('literal filename');
      final status = await f.engine.status(f.repository);
      expect(status.changes.map((change) => change.path), contains(path));
      final literalPath = busyMarkRepoPath(f.repository, literal.path)!;
      expect(literalPath.utf8Path, path.display);
      expect(literalPath, isNot(path));
      expect(busyMarkRepoPath(f.repository, f.directory.path), isNull);
      expect(
        busyMarkRepoPath(f.repository, '${f.root.path}/.git/config'),
        isNull,
      );
      await f.git(['add', '--', literalPath.utf8Path!]);
      expect(await f.git(['ls-files', '-z']), '${path.display}\u0000');
      expect(await raw.readAsBytes(), [1, 2, 3]);
      await literal.delete();
      await f.git(['rm', '--cached', '--', path.display]);
      final onlyRaw = await f.engine.status(f.repository);
      expect(onlyRaw.changes.single.path, path);
    },
  );
  test(
    'a replacement Git directory cannot reuse an authoring repository handle',
    () async {
      await f.commit('a.md', utf8.encode('retained bytes'), 'original');
      final reviewed = (await f.engine.discover(f.root.path))!;
      expect(reviewed.key, f.repository.key);
      final saved = await Directory(
        f.repository.gitDir,
      ).rename('${f.directory.path}/saved-git');
      await f.git(['init', '-b', 'replacement']);
      await expectLater(
        f.engine.patch(
          reviewed,
          const shared.GitDiffSpec(
            shared.ContentVersion.absent(),
            shared.ContentVersion.index(),
          ),
        ),
        throwsA(
          isA<shared.GitException>().having(
            (error) => error.code,
            'code',
            shared.GitErrorCode.staleReview,
          ),
        ),
      );
      expect(await f.git(['ls-files']), isEmpty);
      expect(
        await File('${f.root.path}/a.md').readAsString(),
        'retained bytes',
      );
      expect(await saved.exists(), isTrue);
    },
  );
}
