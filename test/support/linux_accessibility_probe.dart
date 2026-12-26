import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// Keeps one AT-SPI client alive between short-lived GTK input commands.
/// The helper watches this harness's PID and exits when the harness exits.
final class LinuxAccessibilityProbe {
  int? _accessibilitySessionExit;

  Future<void> start(List<String> checks) async {
    if (Platform.environment['BUSYMARK_NATIVE_PROBE'] != '1') return;
    final process = await Process.start('/usr/bin/python3', [
      p.absolute('tools/linux_native_menu_probe.py'),
      '$pid',
      'hold',
    ]);
    process.stderr.transform(utf8.decoder).listen(stderr.write);
    unawaited(
      process.exitCode.then((code) {
        _accessibilitySessionExit = code;
      }),
    );
    final ready = await process.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .first
        .timeout(const Duration(seconds: 30));
    if (ready != 'ready') throw StateError('Native probe failed to start');
    checks.add('Native accessibility session connects');
  }

  Future<String> call(
    String command, [
    String? argument,
    String? secondArgument,
  ]) async {
    if (_accessibilitySessionExit != null) {
      throw StateError(
        'Native accessibility session exited: $_accessibilitySessionExit',
      );
    }
    final result = await Process.run('/usr/bin/python3', [
      p.absolute('tools/linux_native_menu_probe.py'),
      '$pid',
      command,
      ?argument,
      ?secondArgument,
    ]);
    if (result.exitCode != 0) {
      throw StateError('Native $command failed: ${result.stderr}');
    }
    return result.stdout.toString().trim();
  }

  Future<void> captureFailure(Future<void> Function(String) capture) async {
    // A broken display or AT-SPI connection can also prevent screenshots.
    // Always report the original failure and return a nonzero exit code.
    try {
      await capture('failure').timeout(const Duration(seconds: 15));
    } on Object catch (error) {
      stderr.writeln('Failure screenshot unavailable ($error)');
    }
  }

  Future<void> finish({
    required Directory root,
    required Directory output,
    required List<String> checks,
    required Object? failure,
  }) async {
    if (Platform.environment['BUSYMARK_NATIVE_PROBE'] == '1') {
      if (_accessibilitySessionExit != null) {
        failure ??= StateError('Native accessibility session exited early');
      } else if (failure == null) {
        checks.add(
          'Native accessibility session remains connected through all input',
        );
      }
    }
    await File(p.join(output.path, 'result.json')).writeAsString(
      const JsonEncoder.withIndent('  ').convert({
        'fixture': root.path,
        'checks': checks,
        'failure': failure?.toString(),
      }),
    );
    exit(failure == null ? 0 : 1);
  }
}
