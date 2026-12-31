import 'package:busymark/src/git/application/shared_git_presentation.dart';
import '../../platform/native_menu_service.dart';
export 'shared_git_tabs.dart';
import 'shared_git_tabs.dart';
import 'shared_git_localizations.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:busystack_git_flutter/busystack_git_flutter.dart' as shared;
import 'package:file_selector/file_selector.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../assistance/ai_edit_ui.dart';
import '../../ai/ai_models.dart';
import '../../app/app_settings.dart';
import '../../app/window_routes.dart';
import '../../app/git_dismissal.dart';
import '../../app/busymark_design.dart';
import '../../app/busymark_dialogs.dart';
import '../../app/localization.dart';
import '../../workspace/workspace_controller.dart';
import '../../document/workspace_model.dart';
import '../../workspace/workspace_safety.dart';
import 'git_workspace_status.dart';
import 'git_workspace_eligibility.dart';
import '../../workspace/workspace_file_monitor.dart';

// Git feedback has one shared renderer. This bridge owns only host lifetime.
const busyMarkGitNotify = shared.showGitNotification;

typedef BusyMarkGitClientFactory =
    shared.GitClient Function({
      required bool Function(shared.RepositoryId) authorize,
      shared.GitPromptHandler? prompts,
    });
final sharedGitClientFactoryProvider = Provider<BusyMarkGitClientFactory>(
  (_) =>
      ({required authorize, prompts}) => shared.BackgroundGitClient(
        authorize: authorize,
        prompts: prompts,
        executable:
            Platform.environment['BUSYSTACK_GIT_EXECUTABLE'] ??
            p.join(
              Platform.environment['SNAP'] ??
                  p.dirname(Platform.resolvedExecutable),
              'libexec/git-runtime/bin/git',
            ),
      ),
);
final sharedGitDraftStoreProvider = Provider<shared.GitDraftStore>(
  (_) => _drafts,
);

/// Owns repository attachments for one authoring workspace. Commit, review,
/// and commands share their status, drafts and operation lifecycle. The host
/// callbacks belong to this scope, so closing a sidebar cannot invalidate a
/// review or retarget an outstanding operation.
class BusyMarkGitWorkspaceScope extends ConsumerStatefulWidget {
  const BusyMarkGitWorkspaceScope({
    super.key,
    required this.workspace,
    required this.child,
  });
  final Workspace workspace;
  final Widget child;

  static _BusyMarkGitWorkspaceScopeState _of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_BusyMarkGitAttachmentScope>()!
      .owner;

  @override
  ConsumerState<BusyMarkGitWorkspaceScope> createState() =>
      _BusyMarkGitWorkspaceScopeState();
}

class _BusyMarkGitWorkspaceScopeState
    extends ConsumerState<BusyMarkGitWorkspaceScope> {
  var _cancellation = shared.GitCancellation();
  Future<shared.GitSession?>? _opening;
  shared.GitSession? _session;
  shared.GitClient? _client;
  StreamSubscription<WorkspaceFileMonitorEvent>? _workspaceEvents;
  late final GitWorkspaceStatus _status;
  late VoidCallback _unregisterDraftFlush;

  bool get _current => _isCurrent(_cancellation);

  bool _isCurrent(shared.GitCancellation lifetime) =>
      mounted &&
      !lifetime.isCancelled &&
      gitWorkspaceIdentity(ref.read(workspaceControllerProvider).workspace) ==
          gitWorkspaceIdentity(widget.workspace);

  @override
  void initState() {
    super.initState();
    _status = ref.read(gitWorkspaceStatusProvider.notifier);
    _startWorkspace();
  }

  @override
  void didUpdateWidget(covariant BusyMarkGitWorkspaceScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (gitWorkspaceIdentity(oldWidget.workspace) !=
        gitWorkspaceIdentity(widget.workspace)) {
      _retireWorkspace(oldWidget.workspace);
      _cancellation = shared.GitCancellation();
      _startWorkspace();
    }
  }

  void _startWorkspace() {
    final lifetime = _cancellation;
    _unregisterDraftFlush = ref
        .read(busyMarkGitDraftFlushProvider)
        .register(_flushDrafts, sessions: () => [?_session]);
    if (!canAttachGitWorkspace(widget.workspace)) return;
    _workspaceEvents = ref.read(workspaceFileMonitorProvider).events.listen((
      event,
    ) {
      if (_isCurrent(lifetime) &&
          _session == null &&
          (p.equals(event.path, widget.workspace.rootPath) ||
              p.isWithin(widget.workspace.rootPath, event.path))) {
        unawaited(_discoverInBackground());
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isCurrent(lifetime)) unawaited(_discoverInBackground());
    });
  }

  Future<void> _discoverInBackground() async {
    try {
      await open();
    } on GitWorkspaceRootRequired {
      // The active Git sidebar presents the root requirement.
    } on shared.GitException {
      // The active Git sidebar presents discovery errors and retry.
    }
  }

  Future<void> _flushDrafts() async {
    final store = ref.read(sharedGitDraftStoreProvider);
    await _session?.flushMessageDrafts();
    if (store is shared.GitFlushableDraftStore) {
      await (store as shared.GitFlushableDraftStore).flush();
    }
  }

  shared.GitHost get _host {
    final lifetime = _cancellation;
    return busyMarkGitHost(
      context,
      ref,
      widget.workspace,
      isMounted: () => _isCurrent(lifetime),
      gitSession: () => _isCurrent(lifetime) ? _session : null,
    );
  }

  shared.GitClient get client => _client ??= _createClient();

  shared.GitClient _createClient() {
    final lifetime = _cancellation;
    final host = _host;
    return ref.read(sharedGitClientFactoryProvider)(
      authorize: (repository) =>
          _isCurrent(lifetime) &&
          _session?.repository == repository &&
          _trusted(repository),
      prompts: (prompt, cancellation) => !_isCurrent(lifetime)
          ? Future.value(null)
          : shared.presentGitPrompt(
              context,
              host.present,
              prompt,
              cancellation,
            ),
    );
  }

  bool _trusted(shared.RepositoryId repository) => ref
      .read(appSettingsControllerProvider)
      .trustsGitWorkspace(repository.root);

  Future<shared.GitSession?> open({shared.RepositoryId? repository}) async {
    if (!_current || !canAttachGitWorkspace(widget.workspace)) return null;
    final lifetime = _cancellation;
    shared.GitSession? session;
    try {
      session = await (_opening ??= _attach(lifetime).whenComplete(() {
        if (!lifetime.isCancelled) _opening = null;
      }));
    } on Object {
      if (!_isCurrent(lifetime)) return null;
      rethrow;
    }
    if (!_isCurrent(lifetime)) return null;
    if (repository != null && repository != session?.repository) {
      throw const shared.GitException(shared.GitErrorCode.staleReview);
    }
    return session;
  }

  Future<shared.GitSession?> _attach(shared.GitCancellation lifetime) async {
    if (_session case final session?) return session;
    final workspace = widget.workspace;
    final repository = await client.discover(
      workspace.rootPath,
      cancellation: lifetime,
    );
    if (!_isCurrent(lifetime) || repository == null) return null;
    await requireGitWorkspaceRoot(
      workspace.rootPath,
      repository.root,
      bare: repository.bare,
    );
    if (!_isCurrent(lifetime)) return null;
    final session = _session = shared.GitSession(
      client: client,
      repository: repository,
      host: _host,
    );
    session.feature.synchronizeHostTabs(
      ref.read(sharedGitReviewProvider)[workspace.id] ??
          const shared.GitReviewTabs(),
    );
    session.addListener(_publishStatus);
    await session.start();
    return _isCurrent(lifetime) ? session : null;
  }

  void _publishStatus() {
    if (!_current) return;
    final session = _session!;
    final snapshot = session.snapshot;
    _status.publish(
      _cancellation,
      widget.workspace,
      snapshot?.repository == session.repository &&
              session.failure?.code != shared.GitErrorCode.staleReview
          ? snapshot
          : null,
    );
  }

  Future<void> _restrictInspection(shared.GitSession session) async {
    session.restrictInspection();
    // A read already in flight may have captured authorized inspection.
    if (session.refreshing) await session.refresh();
    if (_current && identical(session, _session)) await session.refresh();
  }

  void _retireWorkspace(Workspace workspace) {
    _unregisterDraftFlush();
    final lifetime = _cancellation;
    lifetime.cancel();
    unawaited(_workspaceEvents?.cancel());
    _workspaceEvents = null;
    scheduleMicrotask(() => _status.publish(lifetime, workspace, null));
    _session?.removeListener(_publishStatus);
    _session?.dispose();
    _session = null;
    _opening = null;
    final retired = _client;
    _client = null;
    if (retired is shared.BackgroundGitClient) unawaited(retired.close());
  }

  @override
  void dispose() {
    _retireWorkspace(widget.workspace);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(sharedGitReviewProvider, (_, tabs) {
      _session?.feature.synchronizeHostTabs(
        tabs[widget.workspace.id] ?? const shared.GitReviewTabs(),
      );
    });
    ref.listen(appSettingsControllerProvider, (previous, next) {
      final session = _session;
      if (session != null &&
          previous?.trustsGitWorkspace(session.repository.root) == true &&
          !next.trustsGitWorkspace(session.repository.root)) {
        unawaited(_restrictInspection(session));
      }
    });
    return shared.GitHostScope(
      host: _host,
      child: _BusyMarkGitAttachmentScope(owner: this, child: widget.child),
    );
  }
}

Future<void> refreshBusyMarkGitWorkspace(BuildContext context) async {
  try {
    final session = await BusyMarkGitWorkspaceScope._of(context).open();
    if (context.mounted && session != null && !session.isDisposed) {
      await session.refresh();
    }
  } on GitWorkspaceRootRequired {
    // Workspace refresh does not require Git attachment.
  } on shared.GitException {
    // Discovery errors are presented in the Git sidebar.
  }
}

class _BusyMarkGitAttachmentScope extends InheritedWidget {
  const _BusyMarkGitAttachmentScope({
    required this.owner,
    required super.child,
  });
  final _BusyMarkGitWorkspaceScopeState owner;
  @override
  bool updateShouldNotify(_BusyMarkGitAttachmentScope oldWidget) =>
      owner != oldWidget.owner;
}

/// Files is an entry point into the same worktree session, including before
/// Commit has ever been visited. It never creates another operation owner.
Future<void> stageBusyMarkFiles(
  BuildContext context,
  shared.RepositoryId repository,
  List<shared.RepoPath> paths,
) async {
  if (!context.mounted) return;
  final scope = BusyMarkGitWorkspaceScope._of(context);
  final lifetime = scope._cancellation;
  try {
    final session = await scope.open(repository: repository);
    final reviewed = session?.snapshot;
    if (!context.mounted ||
        session == null ||
        reviewed == null ||
        session.isDisposed ||
        reviewed.repository != repository) {
      return;
    }
    if (!scope._trusted(repository)) {
      busyMarkGitNotify(context, message: context.l10n.gitTrustRequiredTitle);
      return;
    }
    final result = await session.stagePaths(paths, reviewed: reviewed);
    if (result?.error case final error?) throw error;
  } on GitWorkspaceRootRequired {
    if (context.mounted) {
      busyMarkGitNotify(
        context,
        message: context.l10n.gitWorkspaceRootRequired,
      );
    }
  } on shared.GitException catch (error) {
    if (context.mounted && scope._isCurrent(lifetime)) {
      busyMarkGitNotify(
        context,
        message: error.code == shared.GitErrorCode.staleReview
            ? context
                  .l10n
                  .gitUiTheReviewedIndexOrWorkingContentChangedRefreshThisComparison
            : context.l10n.gitErrorCommandFailed,
      );
    }
  }
}

shared.RepoPath? busyMarkRepoPath(
  shared.RepositoryId repository,
  String absolutePath,
) {
  if (!p.isWithin(repository.root, absolutePath)) return null;
  try {
    return shared.RepoPath.text(
      p.split(p.relative(absolutePath, from: repository.root)).join('/'),
    );
  } on ArgumentError {
    return null;
  }
}

Future<void> showBusyMarkFileHistory(
  BuildContext context,
  String absolutePath,
) async {
  if (!context.mounted) return;
  try {
    final session = await BusyMarkGitWorkspaceScope._of(context).open();
    final repository = session?.repository;
    if (!context.mounted ||
        session == null ||
        repository == null ||
        session.snapshot?.repository != repository) {
      return;
    }
    final path = busyMarkRepoPath(repository, absolutePath);
    if (path == null) return;
    await session.host.present<void>(
      context,
      context.l10n.gitHostGitLog,
      shared.GitFileHistoryView(session: session, path: path),
      expanded: true,
      reviewSelection: true,
    );
  } on GitWorkspaceRootRequired {
    if (context.mounted) {
      busyMarkGitNotify(
        context,
        message: context.l10n.gitWorkspaceRootRequired,
      );
    }
  }
}

final class BusyMarkGitDraftStore
    implements shared.GitVersionedDraftStore, shared.GitFlushableDraftStore {
  BusyMarkGitDraftStore({Future<Directory> Function()? directory})
    : _directory = directory;
  final Future<Directory> Function()? _directory;
  late final _store = shared.FileGitDraftStore(file: _file);

  Future<Map<String, Object>?> readViewState(String key) async {
    final value = await _store.read('$key-view');
    final targets = await _store.recoverAmendTargets(key);
    if (value == null && targets.isEmpty) return null;
    return {
      if (value != null) ...Map<String, Object>.from(jsonDecode(value) as Map),
      // Preferences may be overwritten by another window. A retained amend
      // belongs to its actual nonempty message slot and original reviewed HEAD.
      'commitAmendDraftTargets': targets,
    };
  }

  Future<void> writeViewState(String key, Map<String, Object> value) =>
      _store.writeUnconditionally('$key-view', jsonEncode(value));

  Future<File> _file(String key) async {
    final directory = _directory == null
        ? Directory(
            p.join((await getApplicationSupportDirectory()).path, 'git-drafts'),
          )
        : await _directory();
    await directory.create(recursive: true);
    // Logical amend slots include ':'; keep existing Linux filenames while
    // encoding characters forbidden in Windows filenames with a reversible codec.
    final name = Platform.isWindows
        ? Uri.encodeComponent(key).replaceAll('*', '%2A')
        : key;
    return File(p.join(directory.path, '$name.txt'));
  }

  @override
  Future<String?> read(String key) => _store.read(key);

  @override
  Future<void> write(String key, String message) => _store.write(key, message);

  @override
  Future<shared.GitStoredDraft> readVersioned(String key) =>
      _store.readVersioned(key);

  @override
  Future<shared.GitDraftWriteResult> compareAndWrite(
    String key, {
    required String expectedVersion,
    required String? text,
  }) =>
      _store.compareAndWrite(key, expectedVersion: expectedVersion, text: text);

  @override
  Future<void> flush() => _store.flush();
}

final _drafts = BusyMarkGitDraftStore();

Future<bool> _ensureGitTrust(
  BuildContext context,
  WidgetRef ref,
  Workspace workspace,
  shared.RepositoryId repository,
) async {
  bool current() {
    final active = ref.read(workspaceControllerProvider).workspace;
    return context.mounted &&
        active?.id == workspace.id &&
        active?.rootPath == workspace.rootPath &&
        active?.openedAt == workspace.openedAt &&
        active?.isRemote == false;
  }

  if (!current()) return false;
  await requireGitWorkspaceRoot(
    workspace.rootPath,
    repository.root,
    bare: repository.bare,
  );
  if (!current()) return false;
  if (ref
      .read(appSettingsControllerProvider)
      .trustsGitWorkspace(repository.root)) {
    return true;
  }
  if (!context.mounted) return false;
  final labels = context.l10n;
  var decisionSubmitted = false;
  final approved = await showBusyMarkModalDialog<bool>(
    context,
    builder: (dialogContext) {
      final route = ModalRoute.of(dialogContext);
      void decide(bool value) {
        // A native activation can still be queued while this route exits.
        // It must never dismiss the review underneath the trust dialog.
        if (decisionSubmitted ||
            !dialogContext.mounted ||
            route?.isCurrent != true) {
          return;
        }
        decisionSubmitted = true;
        Navigator.of(dialogContext).pop(value);
      }

      return BusyMarkGitDialogShell(
        title: labels.gitTrustRequiredTitle,
        actions: [
          BusyMarkGitActionButton(
            role: BusyMarkGitActionRole.standard,
            onPressed: () => decide(false),
            child: Text(labels.cancel),
          ),
          BusyMarkGitActionButton(
            key: const ValueKey('busy-mark-git-trust-confirm'),
            role: BusyMarkGitActionRole.suggested,
            onPressed: () => decide(true),
            child: Text(labels.gitTrustWorkspace),
          ),
        ],
        children: [
          Text('${repository.root}\n\n${labels.gitTrustRequiredMessage}'),
        ],
      );
    },
  );
  decisionSubmitted = true;
  if (approved != true || !context.mounted || !current()) {
    return false;
  }
  await requireGitWorkspaceRoot(
    workspace.rootPath,
    repository.root,
    bare: repository.bare,
  );
  if (!current()) return false;
  await ref
      .read(appSettingsControllerProvider.notifier)
      .trustGitWorkspace(repository.root);
  return current();
}

const busyMarkGitIcons = shared.gitLinuxIcons;

shared.GitHost busyMarkGitHost(
  BuildContext context,
  WidgetRef ref,
  Workspace workspace, {
  required bool Function() isMounted,
  shared.GitSession? Function()? gitSession,
}) {
  final drafts = ref.read(sharedGitDraftStoreProvider);
  var reconcileWorkingFiles = true;
  final fallbackLocalizations = context.l10n;
  return shared.GitHost(
    actionShortcutsEnabled: false,
    mountReview: (review) {
      if (!isMounted() || !context.mounted) return;
      final current = ref.read(workspaceControllerProvider).workspace;
      if (current?.id != workspace.id ||
          current?.rootPath != workspace.rootPath) {
        return;
      }
      ref.read(sharedGitReviewProvider.notifier).open(workspace.id, review);
    },
    presentation: const BusyMarkGitPresentation(),
    registerDismissalGuard: ref.read(busyMarkGitDismissalProvider).register,
    spacing: shared.GitSpacing.sm,
    minimumRowHeight: shared.GitSizes.iconButton,
    icons: busyMarkGitIcons,
    presentMenu: busyMarkPresentGitMenu,
    localize: (message, values) {
      final current = rootNavigatorKey.currentContext;
      final localizations = current != null && current.mounted
          ? current.l10n
          : fallbackLocalizations;
      return localizations.translateSharedGitMessage(message, values);
    },
    present: <T>(dialogContext, title, child, {bool expanded = false}) =>
        showBusyMarkModalDialog<T>(
          dialogContext,
          builder: (context) => shared.GitNativeDialog(
            title: title,
            expanded: expanded,
            child: child,
          ),
        ),
    openDocument: (repository, path, {snapshot}) async {
      if (!isMounted()) return;
      if (snapshot != null) {
        await showBusyMarkModalDialog<void>(
          context,
          builder: (context) => BusyMarkGitDialogShell(
            title: context.l10n.gitHostGit,
            expanded: true,
            body: shared.GitHostScope(
              host: busyMarkGitHost(
                context,
                ref,
                workspace,
                isMounted: isMounted,
              ),
              child: shared.GitTextPane(
                label: context.l10n.gitSnapshotLabel(
                  shared.gitVersionLabel(context, snapshot.version),
                  path.display,
                ),
                text: snapshot.text ?? context.l10n.gitHostContentUnavailable,
              ),
            ),
          ),
        );
        return;
      }
      final relative = path.utf8Path;
      if (relative == null) {
        busyMarkGitNotify(
          context,
          message: context.l10n.gitNonUtf8FilenameMessage,
        );
        return;
      }
      final filePath = p.join(repository.root, relative);
      if (await saveOrConfirmSafeToChangeActiveFile(context, ref) &&
          isMounted()) {
        final current = ref.read(workspaceControllerProvider).workspace;
        final file = current?.files
            .where((file) => p.equals(file.absolutePath, filePath))
            .firstOrNull;
        if (file != null) {
          await ref
              .read(workspaceControllerProvider.notifier)
              .openActiveFile(file.absolutePath);
        }
      }
    },
    prepareMutation: (repository, request) async {
      if (!isMounted() ||
          ref.read(workspaceControllerProvider).workspace?.id != workspace.id) {
        return false;
      }
      // Authorization is explicit in the trust screen. A queued mutation may
      // never resume merely because another action grants trust.
      await requireGitWorkspaceRoot(
        workspace.rootPath,
        repository.root,
        bare: repository.bare,
      );
      if (!isMounted() ||
          !context.mounted ||
          !ref
              .read(appSettingsControllerProvider)
              .trustsGitWorkspace(repository.root)) {
        return false;
      }
      var mayReplaceFiles = request.replacesWorkingFiles;
      if (request is shared.CommitIndex) {
        final session = gitSession?.call();
        final client = session?.client;
        if (session?.repository != repository ||
            client is! shared.GitWorkflowClient) {
          return false;
        }
        final options = await (client as shared.GitWorkflowClient).inspect(
          repository,
          const shared.GitInspection(shared.GitInspectionKind.commitOptions),
        );
        mayReplaceFiles = options['hasConfiguredHooks'] == true;
      }
      reconcileWorkingFiles = mayReplaceFiles;
      if (!context.mounted || !isMounted()) return false;
      if (mayReplaceFiles) {
        final paths = ref
            .read(workspaceControllerProvider)
            .documentBuffers
            .where(
              (buffer) =>
                  buffer.filePath != null &&
                  (p.equals(repository.root, buffer.filePath!) ||
                      p.isWithin(repository.root, buffer.filePath!)),
            )
            .map((buffer) => buffer.filePath!)
            .toList();
        if (!await confirmSafeToChangeWorkspaceFiles(context, ref, paths)) {
          return false;
        }
      }
      return isMounted() &&
          ref.read(workspaceControllerProvider).workspace?.id == workspace.id;
    },
    afterMutation: (repository, result) async {
      if (isMounted() &&
          ref.read(workspaceControllerProvider).workspace?.id == workspace.id) {
        // Fetch, staging and other metadata-only operations do not change
        // authoring buffers. A full folder rescan here keeps cancellation
        // pending and needlessly cancels the editor's derived work/autosaves.
        // Reconcile file-changing operations even after a nonzero Git result.
        if (reconcileWorkingFiles) {
          await ref
              .read(workspaceControllerProvider.notifier)
              .refreshWorkspaceFromDiskPreservingOpenTabs();
        }
      }
    },
    chooseDirectory: (_) => getDirectoryPath(),
    revokeRepositoryTrust: (repository) async {
      await ref
          .read(appSettingsControllerProvider.notifier)
          .revokeGitWorkspaceTrust(repository.root);
    },
    openFolder: (path) async {
      if (isMounted() && await confirmSafeToContinue(context, ref)) {
        await ref.read(workspaceControllerProvider.notifier).openFolder(path);
      }
    },
    prepareInspection: (repository, request) async {
      if (!isMounted()) return false;
      if ({
            shared.GitInspectionKind.pushReview,
            shared.GitInspectionKind.rebasePlan,
            shared.GitInspectionKind.workingStatus,
          }.contains(request.kind) &&
          !await _ensureGitTrust(context, ref, workspace, repository)) {
        return false;
      }
      if (!context.mounted || !isMounted()) return false;
      if ({
        shared.GitInspectionKind.rebasePlan,
        shared.GitInspectionKind.workingStatus,
      }.contains(request.kind)) {
        final paths = ref
            .read(workspaceControllerProvider)
            .documentBuffers
            .where(
              (buffer) =>
                  buffer.filePath != null &&
                  p.isWithin(repository.root, buffer.filePath!),
            )
            .map((buffer) => buffer.filePath!)
            .toList();
        return confirmSafeToChangeWorkspaceFiles(context, ref, paths);
      }
      return true;
    },
    notify: (message) {
      if (isMounted()) {
        busyMarkGitNotify(context, message: message);
      }
    },
    drafts: drafts,
    readViewState: drafts is BusyMarkGitDraftStore
        ? drafts.readViewState
        : null,
    writeViewState: drafts is BusyMarkGitDraftStore
        ? drafts.writeViewState
        : null,
    draftMessage: (repository) async {
      if (!isMounted()) return null;
      final session = gitSession?.call();
      final reviewed = session?.snapshot;
      final client = session?.client;
      if (session == null ||
          reviewed?.repository != repository ||
          !reviewed!.changes.any((change) => change.staged) ||
          client is! shared.GitPatchClient) {
        return null;
      }
      final patches = client as shared.GitPatchClient;
      bool current() =>
          isMounted() &&
          !session.isDisposed &&
          identical(gitSession?.call(), session) &&
          context.mounted &&
          ref
              .read(appSettingsControllerProvider)
              .trustsGitWorkspace(repository.root);
      Future<shared.GitPatch?> readPatch() async {
        if (!current()) return null;
        try {
          // Cached diff resolves live HEAD and index, including unborn HEAD.
          final patch = await patches.patch(
            repository,
            const shared.GitDiffSpec(
              shared.ContentVersion.absent(),
              shared.ContentVersion.index(),
            ),
          );
          return current() ? patch : null;
        } on shared.GitException catch (error) {
          if (current()) session.reportFailure(error);
          return null;
        }
      }

      final patch = await readPatch();
      if (patch == null || !context.mounted || !current()) return null;
      final input = utf8.decode(patch.bytes, allowMalformed: true);
      if (input.trim().isEmpty) return null;
      final fingerprint = shared.fingerprint(patch.bytes);
      final provider = await chooseBusyMarkAiProvider(context, ref);
      if (provider == null || !context.mounted || !current()) return null;
      return showBusyMarkAiProposal(
        context,
        ref,
        AiEditInvocation(
          feature: AiFeature.draftCommitMessage,
          scope: AiScope.gitDiff,
          input: input,
          replacementOriginal: '',
          sourceRevision: 0,
          targetId: 'git-commit:${repository.key}',
          documentPath: null,
          contentFormat: AiContentFormat.plainText,
          enforceDocumentRevision: false,
        ),
        providerKind: provider,
        validateBeforeApply: () async {
          final latest = await readPatch();
          return latest != null &&
              current() &&
              shared.fingerprint(latest.bytes) == fingerprint;
        },
        staleMessage: context.l10n.gitAiStagedChangesChanged,
      );
    },
  );
}

class BusyMarkSharedGitSidebar extends ConsumerStatefulWidget {
  const BusyMarkSharedGitSidebar({
    super.key,
    required this.workspace,
    required this.onSelectView,
    this.log = false,
    this.active = true,
  });
  final bool log, active;
  final ValueChanged<shared.GitSidebarView> onSelectView;
  final Workspace workspace;
  @override
  ConsumerState<BusyMarkSharedGitSidebar> createState() =>
      _BusyMarkSharedGitSidebarState();
}

class _BusyMarkSharedGitSidebarState
    extends ConsumerState<BusyMarkSharedGitSidebar> {
  shared.GitSession? _session;
  shared.GitException? _failure;
  bool _loading = false, _noRepository = false, _rootRequired = false;
  int _generation = 0;
  @override
  void dispose() {
    _generation++;
    super.dispose();
  }

  Future<void> _attach() async {
    if (_loading || _session != null) return;
    setState(() {
      _loading = true;
      _failure = null;
    });
    final generation = ++_generation;
    try {
      final session = await BusyMarkGitWorkspaceScope._of(context).open();
      if (!mounted || generation != _generation) return;
      if (session == null) {
        setState(() {
          _loading = false;
          _noRepository = true;
        });
        return;
      }
      setState(() {
        _session = session;
        _noRepository = false;
        _loading = false;
      });
    } on GitWorkspaceRootRequired {
      if (mounted && generation == _generation) {
        setState(() {
          _rootRequired = true;
          _loading = false;
        });
      }
    } on shared.GitException catch (error) {
      if (mounted && generation == _generation) {
        setState(() {
          _failure = error;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final trusted =
        _session != null &&
        ref
            .watch(appSettingsControllerProvider)
            .trustsGitWorkspace(_session!.repository.root);
    final selection = ref
        .watch(sharedGitReviewProvider)[widget.workspace.id]
        ?.active
        ?.comparison;
    if (_rootRequired) {
      return Padding(
        padding: const EdgeInsets.all(BusyMarkSpacing.lg),
        child: Text(context.l10n.gitWorkspaceRootRequired),
      );
    }
    if (_failure != null) {
      return shared.GitFailurePanel(
        error: _failure!,
        onRefresh: () => unawaited(_attach()),
      );
    }
    if (_noRepository && ref.watch(gitWorkspaceSnapshotProvider) != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_attach());
      });
    }
    if (_noRepository) {
      return SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.gitNotRepositoryMessage),
            for (final initialize in [false, true])
              BusyMarkGitActionButton(
                role: BusyMarkGitActionRole.standard,
                onPressed: () async {
                  final scope = BusyMarkGitWorkspaceScope._of(context);
                  final host = scope._host;
                  final engine = scope.client;
                  final created = await host.present<shared.RepositoryId>(
                    context,
                    initialize
                        ? context.l10n.gitHostInitializeRepository
                        : context.l10n.gitHostCloneRepository,
                    shared.GitCreationView(
                      client: engine as shared.GitWorkflowClient,
                      chooseDirectory: host.chooseDirectory,
                      initialize: initialize,
                      initialDestination: initialize
                          ? widget.workspace.rootPath
                          : '',
                    ),
                    expanded: false,
                  );
                  if (created != null) {
                    await host.openFolder?.call(created.root);
                    if (mounted) setState(() => _noRepository = false);
                  }
                },
                child: Text(
                  initialize
                      ? context.l10n.gitHostInitializeHere
                      : context.l10n.gitHostCloneRepository2,
                ),
              ),
          ],
        ),
      );
    }
    if (_session == null) {
      if (!widget.active) return const SizedBox.shrink();
      if (!_loading) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) unawaited(_attach());
        });
      }
      return const Center(child: shared.GitLoading.spinner());
    }
    final session = _session!;
    return shared.GitFeatureSidebar(
      controller: session.feature,
      view: widget.log
          ? shared.GitSidebarView.log
          : shared.GitSidebarView.commit,
      onSelectView: widget.onSelectView,
      active: widget.active,
      trusted: trusted,
      onTrust: () async {
        if (await _ensureGitTrust(
              context,
              ref,
              widget.workspace,
              session.repository,
            ) &&
            mounted &&
            identical(session, _session)) {
          await session.refresh();
        }
      },
      selectedComparison: selection,
      reviewContext: () => (
        ref.read(sharedGitReviewProvider)[widget.workspace.id]?.activeId,
        ref.read(workspaceControllerProvider).activeBufferId,
      ),
      onReview: session.feature.open,
    );
  }
}

class BusyMarkSharedGitReview extends ConsumerStatefulWidget {
  const BusyMarkSharedGitReview({
    super.key,
    required this.workspace,
    required this.review,
  });
  final Workspace workspace;
  final SharedGitReview review;
  @override
  ConsumerState<BusyMarkSharedGitReview> createState() =>
      _BusyMarkSharedGitReviewState();
}

class _BusyMarkSharedGitReviewState
    extends ConsumerState<BusyMarkSharedGitReview> {
  shared.GitSession? _session;
  shared.GitException? _failure;
  bool _attaching = false, _rootRequired = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_session != null || _attaching || _rootRequired) return;
    unawaited(_attach());
  }

  Future<void> _attach() async {
    _attaching = true;
    try {
      final session = await BusyMarkGitWorkspaceScope._of(
        context,
      ).open(repository: widget.review.repository);
      if (!mounted) return;
      setState(() {
        _session = session;
        _failure = null;
      });
      session?.addListener(_changed);
    } on GitWorkspaceRootRequired {
      if (mounted) setState(() => _rootRequired = true);
    } on shared.GitException catch (error) {
      if (mounted) setState(() => _failure = error);
    } finally {
      _attaching = false;
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _session?.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _rootRequired
      ? Padding(
          padding: const EdgeInsets.all(BusyMarkSpacing.lg),
          child: Text(context.l10n.gitWorkspaceRootRequired),
        )
      : _failure != null
      ? shared.GitFailurePanel(
          error: _failure!,
          onRefresh: () => unawaited(_attach()),
        )
      : _session == null
      ? const Center(child: shared.GitLoading.spinner())
      : shared.GitReviewSurface(
          session: _session!,
          review: widget.review,
          isActive: () =>
              mounted &&
              ref
                      .read(sharedGitReviewProvider)[widget.workspace.id]
                      ?.activeId ==
                  widget.review.id &&
              identical(
                ref
                    .read(sharedGitReviewProvider)[widget.workspace.id]
                    ?.entries
                    .where((entry) => entry.id == widget.review.id)
                    .firstOrNull,
                widget.review,
              ),
          onOpen: _session!.feature.open,
        );
}

/// Native service failure is an operational error; Git never invokes the
/// generic application's fallback menu path.
Future<String?> busyMarkPresentGitTabMenu(
  BuildContext context, {
  required Offset position,
  required bool hasOtherTabs,
}) async {
  try {
    return await busyMarkPresentGitMenu(context, [
      shared.GitMenuEntry('close', context.l10n.close),
      shared.GitMenuEntry(
        'closeOthers',
        context.l10n.closeOtherTabs,
        enabled: hasOtherTabs,
      ),
      shared.GitMenuEntry('closeAll', context.l10n.shortcutCloseAllTabs),
    ], position: position);
  } on shared.GitException {
    if (context.mounted) {
      busyMarkGitNotify(
        context,
        message: context.l10n.gitUiNativeMenuUnavailable,
      );
    }
    return null;
  }
}

Future<String?> busyMarkPresentGitMenu(
  BuildContext context,
  List<shared.GitMenuEntry> entries, {
  Offset? position,
}) async {
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.hasSize) return null;
  final result = await const NativeMenuService().show(
    session: NativeMenuSession(),
    anchor: position == null
        ? box.localToGlobal(Offset.zero) & box.size
        : position & const Size(1, 1),
    textDirection: Directionality.of(context),
    focusFirst: true,
    entries: [
      for (final entry in entries) ...[
        if (entry.sectionStart) const NativeMenuEntry.separator(),
        NativeMenuEntry.command(
          label: entry.label,
          enabled: entry.enabled,
          checkable: entry.checked != null,
          selected: entry.checked ?? false,
          mutuallyExclusive: entry.radio,
        ),
      ],
    ],
  );
  if (!result.available) {
    throw const shared.GitException(shared.GitErrorCode.unavailable);
  }
  final index = result.selectedIndex;
  // Native separators occupy entries too.
  final indexed = <shared.GitMenuEntry?>[
    for (final entry in entries) ...[if (entry.sectionStart) null, entry],
  ];
  return context.mounted &&
          index != null &&
          index >= 0 &&
          index < indexed.length &&
          indexed[index]?.enabled == true
      ? indexed[index]!.id
      : null;
}
