import 'package:busystack_git/busystack_git.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../workspace/workspace_controller.dart';
import '../../workspace/workspace_model.dart';

Object? gitWorkspaceIdentity(Workspace? workspace) => workspace == null
    ? null
    : (
        workspace.id,
        workspace.filesystemRootPath,
        workspace.kind,
        workspace.openedAt,
      );

/// Exposes the workspace scope's shared snapshot to Files and native commands.
final gitWorkspaceSnapshotProvider = Provider<GitSnapshot?>((ref) {
  final attachment = ref.watch(gitWorkspaceStatusProvider);
  final identity = ref.watch(
    workspaceControllerProvider.select(
      (state) => gitWorkspaceIdentity(state.workspace),
    ),
  );
  return identity == attachment?.workspace ? attachment?.snapshot : null;
});

final gitWorkspaceStatusProvider =
    NotifierProvider<
      GitWorkspaceStatus,
      ({Object owner, Object? workspace, GitSnapshot snapshot})?
    >(GitWorkspaceStatus.new);

class GitWorkspaceStatus
    extends
        Notifier<({Object owner, Object? workspace, GitSnapshot snapshot})?> {
  @override
  Null build() => null;

  void publish(Object owner, Workspace workspace, GitSnapshot? snapshot) {
    if (!ref.mounted) return;
    if (snapshot == null) {
      if (identical(state?.owner, owner)) state = null;
    } else if (!identical(state?.owner, owner) ||
        !identical(state?.snapshot, snapshot)) {
      state = (
        owner: owner,
        workspace: gitWorkspaceIdentity(workspace),
        snapshot: snapshot,
      );
    }
  }
}
