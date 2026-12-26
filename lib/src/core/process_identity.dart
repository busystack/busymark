import 'dart:io';

/// Linux stat starts with a PID and a parenthesized command, which can itself
/// contain spaces and parentheses. Field 22 counts ticks since this boot.
int readLinuxProcessStart(int processId) {
  final stat = File('/proc/$processId/stat').readAsStringSync();
  final end = stat.lastIndexOf(') ');
  if (end < 0) throw const FormatException('Missing Linux process name');
  final fields = stat.substring(end + 2).trim().split(' ');
  if (fields.length <= 19) {
    throw const FormatException('Truncated Linux process state');
  }
  return int.parse(fields[19]);
}

int? tryReadLinuxProcessStart(int processId) {
  if (!Platform.isLinux) return null;
  try {
    return readLinuxProcessStart(processId);
  } on FileSystemException {
    return null;
  } on FormatException {
    return null;
  }
}

bool processIsLive(int processId) {
  if (Platform.isLinux) return Directory('/proc/$processId').existsSync();
  if (Platform.isMacOS) {
    return Process.runSync('kill', ['-0', '$processId']).exitCode == 0;
  }
  if (Platform.isWindows) {
    final result = Process.runSync('tasklist', [
      '/FI',
      'PID eq $processId',
      '/NH',
    ]);
    return result.exitCode == 0 &&
        result.stdout.toString().contains('$processId');
  }
  return false;
}
