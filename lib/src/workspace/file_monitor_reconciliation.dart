import 'package:path/path.dart' as p;

import '../document/document_buffer.dart';
import '../document/workspace_file_snapshot.dart';
import 'workspace_file_monitor.dart';

/// Match both endpoints. An existing destination tab also needs a disk refresh,
/// but only the source owns the history reconciliation.
extension MonitoredPathChange on WorkspaceFileMonitorEvent {
  bool get reconcilesHistory =>
      kind == WorkspaceFileEventKind.moved ||
      kind == WorkspaceFileEventKind.deleted;

  bool touchesWorkspace(String? root) {
    if (root == null) return false;
    bool inside(String path) => p.equals(root, path) || p.isWithin(root, path);
    return inside(path) || destinationPath != null && inside(destinationPath!);
  }

  List<DocumentBuffer> matchingBuffers(List<DocumentBuffer> buffers) {
    bool matches(String root, String candidate) =>
        p.equals(root, candidate) || isDirectory && p.isWithin(root, candidate);
    return [
      for (final buffer in buffers)
        if (buffer.filePath case final file?
            when matches(path, file) ||
                destinationPath != null && matches(destinationPath!, file))
          buffer,
    ];
  }

  /// Notifications may be stale by the time the history queue admits them.
  /// Verify from inside the staged operation and recheck after every await.
  Future<bool> verifyPathChange({
    required Future<bool> Function(String) exists,
    required bool Function() isCurrent,
  }) async {
    if (!reconcilesHistory || !isCurrent()) return false;
    final sourceExists = await exists(path);
    if (!isCurrent() || sourceExists) return false;
    if (kind == WorkspaceFileEventKind.deleted) return true;
    final destination = destinationPath;
    if (destination == null) return false;
    final found = await exists(destination);
    return isCurrent() && found;
  }
}

/// A buffer ID and a disk snapshot can both recur after a close and reopen.
/// Keep edits from the same opening, but never retarget an in-flight event.
DocumentBuffer? currentMonitoredBuffer(
  Iterable<DocumentBuffer> buffers,
  DocumentBuffer original,
) {
  final current = buffers
      .where((buffer) => identical(buffer.opening, original.opening))
      .firstOrNull;
  return current != null &&
          current.id == original.id &&
          current.filePath == original.filePath &&
          sameFileSnapshot(current.diskSnapshot, original.diskSnapshot)
      ? current
      : null;
}

/// After a directory move, history can already own the destination even if
/// decoding it fails. Preserve the editor contents and require a later reload.
DocumentBuffer movedBuffer(
  DocumentBuffer live,
  String destination,
  WorkspaceFileLoad? disk,
) {
  if (disk == null) {
    return live.copyWith(
      filePath: destination,
      diskSnapshot: null,
      diskState: DocumentDiskState.changed,
      diskVersionText: null,
      diskVersionSnapshot: null,
    );
  }
  final changed = !sameFileSnapshot(live.diskSnapshot, disk.snapshot);
  final reload = changed && !live.isDirty;
  final conflict = changed && live.isDirty;
  return live.copyWith(
    filePath: destination,
    text: reload ? disk.text : live.text,
    lastSavedText: reload ? disk.text : live.lastSavedText,
    dirty: live.isDirty,
    diskSnapshot: reload ? disk.snapshot : live.diskSnapshot,
    format: reload ? disk.format : live.format,
    revision: reload ? live.revision + 1 : live.revision,
    diskState: conflict
        ? DocumentDiskState.conflict
        : DocumentDiskState.present,
    diskVersionText: conflict ? disk.text : null,
    diskVersionSnapshot: conflict ? disk.snapshot : null,
  );
}
