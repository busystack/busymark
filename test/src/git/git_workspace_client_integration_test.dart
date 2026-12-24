import 'dart:convert';
import 'dart:io';

import 'package:busystack_git/busystack_git.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../.dart_tool/resolved_git/busystack_git/test/support/repository_fixture.dart';

void main() {
  late RepositoryFixture fixture;
  late BackgroundGitClient client;

  setUp(() async {
    fixture = await RepositoryFixture.create();
    addTearDown(fixture.close);
    client = BackgroundGitClient(authorize: (_) => false);
    addTearDown(client.close);
  });

  test('restricted status lists non-ignored hidden untracked files', () async {
    final root = fixture.root.path;
    await fixture.commit('README.md', utf8.encode('# Docs\n'), 'Initial docs');
    await Directory('$root/.idea').create();
    await File('$root/.idea/.gitignore').writeAsString('/workspace.xml\n');
    await File('$root/.idea/workspace.xml').writeAsString('<workspace/>\n');
    await File('$root/.idea/misc.xml').writeAsString('<project/>\n');
    await File('$root/writerside.cfg').writeAsString('<ihp/>\n');
    final repository = (await client.discover(root))!;

    final status = await client.status(repository);
    final paths = status.changes
        .where((change) => change.untracked)
        .map((change) => change.path.utf8Path);

    expect(
      paths,
      unorderedEquals(['.idea/.gitignore', '.idea/misc.xml', 'writerside.cfg']),
    );
  });

  test('restricted status retains conflict stages', () async {
    await fixture.commit('README.md', utf8.encode('base\n'), 'Initial');
    await fixture.git(['switch', '-c', 'side']);
    await fixture.commit('README.md', utf8.encode('side\n'), 'Side');
    await fixture.git(['switch', 'main']);
    await fixture.commit('README.md', utf8.encode('main\n'), 'Main');
    expect((await fixture.run(['merge', 'side'])).exitCode, isNot(0));

    final status = await client.status(fixture.repository);

    expect(status.operation.unmerged, isTrue);
    final conflict = status.changes.singleWhere((change) => change.conflicted);
    expect(conflict.path.utf8Path, 'README.md');
    expect(conflict.conflictStages.keys, unorderedEquals([1, 2, 3]));
  });

  test(
    'restricted status bypasses the repository-configured filesystem monitor',
    () async {
      await fixture.commit(
        'README.md',
        utf8.encode('# Docs\n'),
        'Initial docs',
      );
      final probe = File('${fixture.root.path}/fsmonitor-probe.sh');
      await probe.writeAsString(
        '#!/bin/sh\n: > "\$0.ran"\nprintf "busymark-test-token\\n"\n',
      );
      expect((await Process.run('chmod', ['700', probe.path])).exitCode, 0);
      final sentinel = File('${probe.path}.ran');
      await fixture.git(['config', 'core.fsmonitor', probe.path]);

      await fixture.git(['status', '--porcelain']);
      expect(await sentinel.exists(), isTrue);
      await sentinel.delete();

      await client.status(fixture.repository);

      expect(await sentinel.exists(), isFalse);
    },
    skip: Platform.isWindows,
  );
}
