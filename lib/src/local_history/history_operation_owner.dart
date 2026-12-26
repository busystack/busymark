import 'dart:io';

import '../core/process_identity.dart';

/// Allocates journal IDs and distinguishes active sessions sharing a process.
/// The serialized token also identifies the process start to guard PID reuse.
final class HistoryOperationOwner {
  HistoryOperationOwner() {
    final processStartIdentity =
        tryReadLinuxProcessStart(pid) ??
        DateTime.now().toUtc().microsecondsSinceEpoch;
    _operationOwnerToken =
        'lh${pid}_${processStartIdentity}_${++_operationOwnerSerial}';
    _liveOperationOwners.add(_operationOwnerToken);
  }

  static var _operationOwnerSerial = 0;
  static final _liveOperationOwners = <String>{};

  late final String _operationOwnerToken;
  var _pathOperationSerial = 0;
  var _detachedCaptureOwner = 0;

  void dispose() => _liveOperationOwners.remove(_operationOwnerToken);

  String nextOperationId() => '$_operationOwnerToken-${++_pathOperationSerial}';

  String nextDetachedId(String prefix) =>
      '$prefix:$_operationOwnerToken:${++_detachedCaptureOwner}';

  bool isDefinitelyDead(String operationId) {
    final token = _operationToken(operationId);
    if (token != null && _liveOperationOwners.contains(token)) return false;
    final ownerPid = _operationPid(operationId);
    if (ownerPid == null) return false;
    if (ownerPid == pid) return token != null;
    if (!processIsLive(ownerPid)) return true;
    if (!Platform.isLinux) return false;
    final expectedStart = _operationProcessStartIdentity(operationId);
    if (expectedStart == null || expectedStart == 0) return true;
    return tryReadLinuxProcessStart(ownerPid) != expectedStart;
  }

  bool isLiveOtherProcess(String operationId) {
    final token = _operationToken(operationId);
    if (token == _operationOwnerToken) return false;
    if (token != null && _liveOperationOwners.contains(token)) return true;
    final ownerPid = _operationPid(operationId);
    if (ownerPid == null || ownerPid == pid || !processIsLive(ownerPid)) {
      return false;
    }
    if (!Platform.isLinux) return true;
    final expectedStart = _operationProcessStartIdentity(operationId);
    return expectedStart != null &&
        expectedStart != 0 &&
        tryReadLinuxProcessStart(ownerPid) == expectedStart;
  }

  String? _operationToken(String operationId) => RegExp(
    r'(?:^|:)(lh[0-9]+_[0-9]+_[0-9]+)(?=[:-])',
  ).firstMatch(operationId)?.group(1);

  int? _operationPid(String operationId) {
    final modern = RegExp(
      r'(?:^|:)(?:lh)([0-9]+)_[0-9]+_[0-9]+(?:-|:)',
    ).firstMatch(operationId);
    if (modern != null) return int.tryParse(modern.group(1)!);
    final colonParts = operationId.split(':');
    if (colonParts.length >= 3) {
      return int.tryParse(colonParts[colonParts.length - 3]);
    }
    return int.tryParse(operationId.split('-').first);
  }

  int? _operationProcessStartIdentity(String operationId) {
    final token = _operationToken(operationId);
    if (token == null) return null;
    return int.tryParse(token.split('_')[1]);
  }
}

String? detachedClosedSourceId(String owner) {
  final prefix = [
    'history-capture:closed:',
    'history-capture:traversal:',
    'history-capture:replacement:',
  ].where(owner.startsWith).firstOrNull;
  if (prefix == null) return null;
  var sourceAndSuffix = owner.substring(prefix.length);
  // HistoryOperationOwner.nextDetachedId appends one process token and one sequence field.
  // Strip exactly those fields so buffer IDs containing ':' remain intact.
  for (var field = 0; field < 2; field++) {
    final separator = sourceAndSuffix.lastIndexOf(':');
    if (separator <= 0) return null;
    sourceAndSuffix = sourceAndSuffix.substring(0, separator);
  }
  return sourceAndSuffix;
}
