import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../app/app_settings.dart';
import '../../app/busymark_toast.dart';
import '../../app/command_registry.dart';
import '../../app/localization.dart';
import '../../clipboard/clipboard_history_controller.dart';
import '../../core/source_digest.dart';
import '../../local_history/local_history_controller.dart';
import '../../local_history/local_history_models.dart';
import '../../nextcloud_notes/application/nextcloud_connection.dart';
import '../../nextcloud_notes/application/notes_navigation.dart';
import '../../search/search_action_availability.dart';
import '../../search/search_session.dart';
import '../../workspace/outline_navigation.dart';
import '../../workspace/workspace_controller.dart';
import '../notes/notes_workspace_ui.dart';
import '../bookmark_actions.dart';
import '../recent_navigation.dart';
import '../workspace_tab_actions.dart';
import 'match_navigation.dart';

bool actionEnabled(WidgetRef ref, ActionSearchResult result) {
  final registry = BusyMarkCommandRegistryScope.read(ref.context);
  return registry != null &&
      searchActionEnabled(
        registry,
        result.command,
        ref.read(searchSessionProvider.notifier),
        ref.read(workspaceControllerProvider),
      );
}

Future<void> activateSelectedSearchResult(
  BuildContext context,
  WidgetRef ref,
) async {
  final controller = ref.read(searchSessionProvider.notifier);
  if (!await controller.submit() || !context.mounted) return;
  final state = ref.read(searchSessionProvider);
  if (state.results.isEmpty) return;
  await activateSearchResult(context, ref, state.results[state.selected]);
}

final _searchActivationProvider = Provider((ref) => _SearchActivation());

class _SearchActivation {
  bool busy = false;
}

Future<void> activateSearchResult(
  BuildContext context,
  WidgetRef ref,
  SidebarSearchResult result, {
  bool source = false,
}) async {
  final guard = ref.read(_searchActivationProvider);
  if (guard.busy) return;
  guard.busy = true;
  final session = ref.read(searchSessionProvider.notifier);
  final snapshot = ref.read(searchSessionProvider);
  final workspace = ref.read(workspaceControllerProvider).workspace;
  final controller = ref.read(workspaceControllerProvider.notifier);
  void unavailable() {
    if (context.mounted) {
      BusyMarkToastOverlay.show(
        context,
        message: context.l10n.commandUnavailableInContext,
      );
    }
  }

  try {
    if (!snapshot.active ||
        !snapshot.results.any((r) => identical(r, result))) {
      unavailable();
      return;
    }
    session.select(snapshot.results.indexWhere((r) => identical(r, result)));
    bool currentRequest() =>
        ref.context.mounted &&
        session.workspaceVisible &&
        ref.read(workspaceControllerProvider).workspace?.id == workspace?.id &&
        ref.read(searchSessionProvider).active &&
        ref.read(searchSessionProvider).requestRevision ==
            snapshot.requestRevision &&
        ref.read(searchSessionProvider).focusRequest == snapshot.focusRequest &&
        ref.read(searchSessionProvider).query == snapshot.query &&
        ref.read(searchSessionProvider).category == snapshot.category &&
        ref.read(searchSessionProvider).recovery == snapshot.recovery &&
        ref.read(searchSessionProvider).historyDocumentId ==
            snapshot.historyDocumentId;
    switch (result) {
      case OutlineSearchResult():
        final live = ref.read(workspaceControllerProvider);
        final buffer = live.activeBuffer;
        if (!currentRequest() ||
            buffer?.id != result.bufferId ||
            buffer?.revision != result.revision ||
            sourceDigest(buffer!.text) != result.digest ||
            !navigateOutlineHeading(
              ref,
              workspaceId: result.workspaceId,
              bufferId: result.bufferId,
              source: buffer.text,
              heading: result.heading,
            )) {
          unavailable();
        }

      case ActionSearchResult(:final command):
        if (!actionEnabled(ref, result)) {
          unavailable();
          return;
        }
        final registry = BusyMarkCommandRegistryScope.read(context)!;
        final success = await registry.executeInContext(
          command.id,
          session.commandTarget?.context,
        );
        if (success &&
            ref.context.mounted &&
            ref.read(searchSessionProvider).focusRequest ==
                snapshot.focusRequest &&
            ref.read(searchSessionProvider).category == snapshot.category) {
          session.close();
        }
      case ClipboardSearchResult(:final id):
        if (!ref
            .read(clipboardHistoryControllerProvider)
            .visible
            .any((item) => item.id == id)) {
          unavailable();
          return;
        }
        session.close(restoreFocus: false);
        ref
            .read(clipboardHistoryOpenRequestProvider.notifier)
            .request(revealId: id);
      case BookmarkSearchResult(:final item):
        await openBookmark(ref, item);
      case RecentSearchResult(:final resource):
        await openRecentResource(ref, resource);
      case DocumentSearchResult(
        :final workspaceId,
        :final accountId,
        :final document,
      ):
        if (!session.workspaceVisible || workspace?.id != workspaceId) {
          unavailable();
          return;
        }
        if (accountId != null) {
          final repo = await ref.read(nextcloudNotesRepositoryProvider.future);
          final note = repo.noteById(document.localId!);
          if (!context.mounted ||
              !currentRequest() ||
              ref.read(workspaceControllerProvider).workspace?.id !=
                  workspaceId ||
              note?.accountId != accountId ||
              isNotesRecovery(note!) ||
              repo.isCreationCandidateBinding(note.localId)) {
            unavailable();
            return;
          }
          if (await controller.openNextcloudNote(
            document.localId!,
            acceptNavigation: currentRequest,
          )) {
            if (!currentRequest()) return;
            ref.read(revealOpenedDocumentProvider)();
            session.close(restoreFocus: false);
          }
        } else {
          final path = document.filePath;
          if (path == null ||
              workspace!.fileByPath(path)?.absolutePath != path) {
            unavailable();
            return;
          }
          if (await controller.openActiveFile(
            path,
            acceptNavigation: currentRequest,
          )) {
            if (!currentRequest()) return;
            ref.read(revealOpenedDocumentProvider)();
            session.close(restoreFocus: false);
          }
        }
      case TopicSearchResult(:final workspaceId, :final path):
        if (!session.workspaceVisible ||
            workspace?.id != workspaceId ||
            ![
              for (final module
                  in workspace!.writersideProject?.modules ??
                      [
                        if (workspace.writersideModule != null)
                          workspace.writersideModule!,
                      ])
                ...module.topics,
            ].any((t) => p.equals(t.filePath, path))) {
          unavailable();
          return;
        }
        if (await controller.openActiveFile(
          path,
          acceptNavigation: currentRequest,
        )) {
          if (!currentRequest()) return;
          ref.read(revealOpenedDocumentProvider)();
          session.close(restoreFocus: false);
        }
      case HistorySearchResult(:final match):
        if (!currentRequest()) return;
        final history = ref.read(localHistoryControllerProvider.notifier);
        final retained = ref.read(localHistoryControllerProvider).snapshot;
        final document = retained.documents
            .where((d) => d.id == match.document.id)
            .firstOrNull;
        if (document == null) {
          unavailable();
          return;
        }
        if (match is LocalHistoryRevisionMatch &&
            !retained.revisions.any(
              (r) =>
                  r.id == match.revision.id &&
                  r.documentId == document.id &&
                  r.checksum == match.revision.checksum,
            )) {
          unavailable();
          return;
        }
        history.inspectRetainedDocument(document.id);
        if (match is LocalHistoryRevisionMatch) {
          await history.selectRevision(
            match.revision.id,
            acceptSelection: currentRequest,
          );
        } else {
          // Metadata matches show the unfiltered retained timeline. They never
          // open a live path, bind a buffer or create a replacement document.
          session.close(restoreFocus: false);
          ref
              .read(localHistoryOpenRequestProvider.notifier)
              .request(temporary: true);
        }
      case TextSearchResult(:final workspaceId, :final match):
        if (!session.workspaceVisible || workspace?.id != workspaceId) {
          unavailable();
          return;
        }
        // An open-buffer ID is only a hint: clean tabs may close without
        // invalidating a workspace result. Resolve its durable file identity
        // again, including a tab reopened since this result was produced.
        final live = ref.read(workspaceControllerProvider);
        final destination = match.filePath != null
            ? live.bufferForPath(match.filePath!)
            : live.documentBuffers
                  .where((buffer) => buffer.id == match.bufferId)
                  .firstOrNull;
        bool validSource(String text) =>
            match.startOffset >= 0 &&
            match.endOffset > match.startOffset &&
            match.endOffset <= text.length &&
            sourceDigest(text) == match.digest;
        if (destination != null) {
          if (!validSource(destination.text)) {
            unavailable();
            return;
          }
          if (live.activeBufferId != destination.id &&
              !await controller.activateDocumentBuffer(
                destination.id,
                acceptNavigation: currentRequest,
              )) {
            return;
          }
        } else if (match.filePath != null) {
          if (!await controller.openActiveFile(
            match.filePath!,
            acceptNavigation: currentRequest,
          )) {
            if (currentRequest()) unavailable();
            return;
          }
        } else {
          unavailable();
          return;
        }
        if (!context.mounted ||
            !currentRequest() ||
            ref.read(workspaceControllerProvider).workspace?.id !=
                workspaceId) {
          return;
        }
        final buffer = ref.read(workspaceControllerProvider).activeBuffer;
        if (buffer == null ||
            (match.filePath != null && buffer.filePath != match.filePath) ||
            !validSource(buffer.text)) {
          unavailable();
          return;
        }
        ref.read(revealOpenedDocumentProvider)();
        ref
            .read(documentMatchProvider.notifier)
            .navigate(buffer, match.startOffset, match.endOffset, match.digest);
      case NoteSearchResult(:final accountId, :final hit, :final recovery):
        final repo = await ref.read(nextcloudNotesRepositoryProvider.future);
        final note = repo.noteById(hit.localId);
        if (!context.mounted ||
            !currentRequest() ||
            ref
                    .read(workspaceControllerProvider)
                    .workspace
                    ?.nextcloudAccountId !=
                accountId ||
            note?.accountId != accountId ||
            isNotesRecovery(note!) != recovery) {
          unavailable();
          return;
        }
        if (recovery) {
          session.close(restoreFocus: false);
          await showNotesRecovery(context, ref, note);
          return;
        }
        if (!await controller.openNextcloudNote(
              hit.localId,
              acceptNavigation: currentRequest,
            ) ||
            !context.mounted ||
            !currentRequest()) {
          return;
        }
        final buffer = ref.read(workspaceControllerProvider).activeBuffer;
        if (buffer?.remoteNote?.accountId != accountId ||
            buffer?.remoteNote?.localId != hit.localId ||
            sourceDigest(buffer!.text) != hit.digest) {
          unavailable();
          return;
        }
        if (source &&
            !controller.updateActiveEditorMode(
              DocumentViewModePreference.source,
            )) {
          return;
        }
        ref.read(revealOpenedDocumentProvider)();
        if (hit.start != null && hit.end != null) {
          ref
              .read(documentMatchProvider.notifier)
              .navigate(buffer, hit.start!, hit.end!, hit.digest);
        }
    }
  } finally {
    guard.busy = false;
  }
}
