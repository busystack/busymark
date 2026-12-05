import 'dart:io';

import 'package:busymark/src/spellcheck/spelling_release_smoke.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('spelling release smoke requires an explicit guarded report path', () {
    expect(
      spellingReleaseSmokeReportPath(const [
        '--spelling-release-smoke=/tmp/report.json',
      ]),
      isNull,
    );
    expect(
      spellingReleaseSmokeReportPath(
        const ['--spelling-release-smoke='],
        environment: const {'BUSYMARK_RELEASE_SMOKE': '1'},
      ),
      isNull,
    );
    expect(
      spellingReleaseSmokeReportPath(
        const [
          '/workspace/document.md',
          '--spelling-release-smoke=/tmp/report.json',
        ],
        environment: const {'BUSYMARK_RELEASE_SMOKE': '1'},
      ),
      '/tmp/report.json',
    );
  });

  test(
    'spelling release smoke verifies the mounted Source underline painter',
    () {
      final smoke = File(
        'lib/src/spellcheck/spelling_release_smoke.dart',
      ).readAsStringSync();
      final sourceEditor = File(
        'lib/src/editor/source/source_editor.dart',
      ).readAsStringSync();

      expect(sourceEditor, contains('class _SourceTextPainter'));
      expect(
        smoke,
        contains("_hasMountedSpellingPainter('_SourceTextPainter')"),
      );
      expect(smoke, isNot(contains('_SourceSpellingPainter')));
    },
  );
}
