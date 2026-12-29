import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../app/app_settings.dart';
import '../app/busymark_design.dart';
import '../app/busymark_dialogs.dart';
import '../app/busymark_glyphs.dart';
import '../app/busymark_toast.dart';
import '../app/localization.dart';
import '../assets/asset_ingestion_service.dart';
import '../assets/provider_asset_ingestion_service.dart';
import '../editor/clipboard_document_content.dart';
import '../clipboard/clipboard_history_controller.dart';
import '../clipboard/clipboard_history_panel.dart';
import '../clipboard/clipboard_models.dart';
import '../document/workspace_model.dart';
import '../editor/clipboard_media_actions.dart';
import '../local_history/local_history_controller.dart';
import '../markup/markdown_mode.dart';
import '../nextcloud_notes/application/nextcloud_connection.dart';
import '../nextcloud_notes/application/notes_media.dart';
import '../workspace/workspace_controller.dart';
import '../workspace/workspace_safety.dart';
import '../writerside/writerside_model.dart';
import '../writerside/writerside_topic_creator.dart';
import 'search/welcome_notes_action.dart';
import 'workspace/create_writerside_topic_dialog.dart';
import 'workspace/writerside_toc_dialogs.dart';
import 'workspace_navigation.dart';
import 'workspace_resource_actions.dart';

Future<void> performHomeClipboardAction(
  WidgetRef ref,
  ClipboardDocumentAction action,
  List<BusyMarkClipboardPayload> items,
) async {
  final navigation = ref.read(workspaceNavigationProvider);
  final container = navigation.container;
  final context = navigation.dialogContext;
  if (context == null) return;
  final label = context.l10n.image;
  final history = container.read(clipboardHistoryControllerProvider.notifier);
  bool valid() =>
      context.mounted &&
      container
          .read(clipboardHistoryControllerProvider)
          .containsSelection(items);
  void accepted() {
    for (final item in items) {
      if (identical(
        container.read(clipboardHistoryControllerProvider).currentClipboard,
        item,
      )) {
        history.retainCurrentAfterPaste(item);
      }
    }
  }

  if (!valid()) return;
  try {
    if (action == ClipboardDocumentAction.newMarkdown) {
      final text = await ClipboardDocumentContent(
        request: const AssetIngestionRequest(documentFilePath: ''),
        isCurrent: valid,
        imageLabel: label,
      ).prepare(items);
      if (!ref.context.mounted || !valid()) return;
      await performWorkspaceResourceAction(
        ref,
        WorkspaceResourceAction.newMarkdown,
        initialText: text,
        valid: valid,
        onCreated: accepted,
      );
      return;
    }
    if (action == ClipboardDocumentAction.newProject) {
      await performWorkspaceResourceAction(
        ref,
        WorkspaceResourceAction.newWriterside,
        valid: valid,
        onCreated: accepted,
        starterBody: (root, topic) async {
          // The creator owns this private tree until the project is accepted.
          final draft = ClipboardDocumentContent(
            request: AssetIngestionRequest(
              documentFilePath: topic,
              writersideRoot: root,
            ),
            isCurrent: valid,
            imageLabel: label,
            mode: MarkdownMode.writersideMarkdown,
          );
          final text = await draft.prepare(items);
          await draft.service.commitAll(draft.assets);
          return text;
        },
      );
      return;
    }
    await navigation.run(action, (origin, live) async {
      bool current() => live() && valid() && ref.context.mounted;
      if (!current() || origin.path != '/') return;
      final operation = _ClipboardDestination(
        navigation,
        items,
        label,
        accepted,
      );
      if (action == ClipboardDocumentAction.newNote ||
          action == ClipboardDocumentAction.addNote) {
        final create = action == ClipboardDocumentAction.newNote;
        await performWelcomeNotesAction(
          navigation,
          origin,
          current,
          create ? WelcomeNotesAction.create : WelcomeNotesAction.browse,
          clipboardIds: items.map((item) => item.id).toList(),
          onConnected: (account, connected) =>
              operation.note(account, create, connected),
        );
      } else {
        await operation.local(ref, action, current);
      }
    });
  } on FileSystemException {
    if (context.mounted) navigation.showUnavailable();
  } on Object {
    if (context.mounted) {
      BusyMarkToastOverlay.show(
        context,
        message: context.l10n.clipboardUnavailable,
        priority: BusyMarkToastPriority.high,
      );
    }
  }
}

class _ClipboardDestination {
  _ClipboardDestination(
    this.navigation,
    this.items,
    this.imageLabel,
    this.accepted,
  );
  final WorkspaceNavigation navigation;
  final List<BusyMarkClipboardPayload> items;
  final String imageLabel;
  final VoidCallback accepted;
  ProviderContainer get container => navigation.container;
  BuildContext get context => navigation.dialogContext!;
  WorkspaceController get controller =>
      container.read(workspaceControllerProvider.notifier);
  WorkspaceState get state => container.read(workspaceControllerProvider);

  Future<T?> _choose<T>(
    String title,
    List<T> choices,
    String Function(T) name, {
    required IconData icon,
    String? Function(T)? detail,
    bool pathDetail = false,
    T? browseValue,
  }) {
    if (choices.isEmpty && browseValue == null) {
      navigation.showUnavailable();
      return Future.value();
    }
    final count = choices.length + (browseValue == null ? 0 : 1);
    Widget row(BuildContext context, int index) {
      if (index == 0 && browseValue != null) {
        return BusyMarkSidebarRecordRow<T>(
          autofocus: true,
          icon: BusyMarkGlyphs.folderOpen,
          density: BusyMarkRecordDensity.comfortable,
          title: context.l10n.clipboardBrowse,
          onTap: () => Navigator.pop(context, browseValue),
        );
      }
      final value = choices[index - (browseValue == null ? 0 : 1)];
      final subtitle = detail?.call(value);
      return BusyMarkSidebarRecordRow<T>(
        autofocus: index == 0,
        icon: icon,
        density: BusyMarkRecordDensity.comfortable,
        title: name(value),
        subtitle: subtitle,
        pathSubtitle: pathDetail,
        tooltip: pathDetail ? subtitle : null,
        onTap: () => Navigator.pop(context, value),
      );
    }

    final scroll = count > 12;
    return showBusyMarkModalDialog<T>(
      context,
      builder: (context) => BusyMarkDialogShell(
        title: title,
        maxWidth: BusyMarkSizes.dialogWide,
        expanded: scroll,
        body: !scroll
            ? null
            : ListView.builder(
                padding: const EdgeInsets.all(BusyMarkSpacing.lg),
                itemCount: count,
                itemBuilder: row,
              ),
        children: [
          if (!scroll)
            for (var index = 0; index < count; index++) row(context, index),
        ],
      ),
    );
  }

  Future<String?> _path(bool project) async {
    final settings = container.read(appSettingsControllerProvider);
    final paths = <String>{};
    for (final entry in settings.recentWorkspaces) {
      if (entry.accountId != null) continue;
      if (project) {
        if (entry.ownerRoot != null) {
          paths.add(entry.ownerRoot!);
        } else if (entry.kind == WorkspaceKind.writersideModule.name &&
            !entry.isDocument) {
          paths.add(entry.path);
        }
      } else if (entry.isDocument && _markdown(entry.path)) {
        paths.add(entry.path);
      }
    }
    final l = context.l10n;
    final choice = paths.isEmpty
        ? ''
        : await _choose<String>(
            project ? l.clipboardProject : l.clipboardMarkdownFile,
            paths.toList(),
            p.basename,
            icon: project
                ? BusyMarkGlyphs.writersideProject
                : BusyMarkGlyphs.markdownFile,
            detail: p.dirname,
            pathDetail: true,
            browseValue: '',
          );
    if (choice != '') return choice;
    final last = settings.lastOpenedPath;
    final directory = last == null || last.isEmpty
        ? null
        : p.extension(last).isEmpty
        ? last
        : p.dirname(last);
    if (project) {
      return getDirectoryPath(
        initialDirectory: directory,
        confirmButtonText: l.open,
        canCreateDirectories: false,
      );
    }
    return (await openFile(
      initialDirectory: directory,
      confirmButtonText: l.open,
      acceptedTypeGroups: [
        XTypeGroup(
          label: l.fileTypeMarkdown,
          extensions: const ['md', 'markdown'],
          mimeTypes: const ['text/markdown', 'text/x-markdown'],
        ),
      ],
    ))?.path;
  }

  bool _markdown(String path) =>
      const {'.md', '.markdown'}.contains(p.extension(path).toLowerCase());

  Future<bool> _open(
    String root,
    bool Function() current, {
    String? document,
  }) async {
    final existing = state.workspace;
    if (existing != null && !existing.isRemote) {
      final path = document ?? root;
      if (existing.fileByPath(path) != null ||
          state.documentBuffers.any((b) => b.filePath == path)) {
        return controller.openActiveFile(path, acceptNavigation: current);
      }
      if (document == null &&
          existing.kind == WorkspaceKind.writersideModule &&
          p.equals(root, existing.rootPath)) {
        return true;
      }
    }
    if (!await navigation.confirmDeparture(canContinue: current) ||
        !current()) {
      return false;
    }
    var opened = false;
    await controller.openPath(
      root,
      documentPath: document,
      acceptNavigation: current,
      onOpened: () => opened = true,
    );
    return opened && current();
  }

  Future<void> local(
    WidgetRef ref,
    ClipboardDocumentAction action,
    bool Function() current,
  ) async {
    final context = this.context;
    final project = action != ClipboardDocumentAction.addMarkdown;
    final selected = await _path(project);
    if (selected == null || !current()) return;
    if (!project) {
      if (!_markdown(selected) || !await File(selected).exists()) {
        navigation.showUnavailable();
        return;
      }
      final path = await File(selected).resolveSymbolicLinks();
      if (!current() || !_markdown(path)) return;
      final recent = container
          .read(appSettingsControllerProvider)
          .recentWorkspaces
          .where((entry) => entry.path == path && entry.accountId == null)
          .firstOrNull;
      final owner = recent?.ownerRoot;
      if (await _open(
            owner ?? path,
            current,
            document: owner == null ? null : path,
          ) &&
          current() &&
          state.activeBuffer?.filePath == path) {
        await _insert(current);
      }
      return;
    }
    final root = await Directory(selected).resolveSymbolicLinks();
    if (!current()) return;
    final loaded = await container
        .read(workspaceServiceProvider)
        .openPath(root);
    if (!current()) return;
    if (!context.mounted) return;
    final modules = loaded.writersideProject?.modulesByOrigin;
    if (loaded.kind != WorkspaceKind.writersideModule ||
        modules == null ||
        modules.isEmpty) {
      navigation.showUnavailable();
      return;
    }
    final moduleId = modules.length == 1
        ? modules.keys.single
        : await _choose(
            context.l10n.clipboardProject,
            modules.keys.toList(),
            (id) => id,
            icon: BusyMarkGlyphs.writersideProject,
          );
    if (moduleId == null || !current()) return;
    if (!context.mounted) return;
    final module = modules[moduleId]!;
    if (action == ClipboardDocumentAction.addTopic) {
      if (module.topics.isEmpty) {
        navigation.showUnavailable();
        return;
      }
      final topic = await showBusyMarkModalDialog<WritersideTopic>(
        context,
        builder: (context) => WritersideExistingTopicPicker(
          title: context.l10n.clipboardTopic,
          topics: module.topics,
        ),
      );
      if (topic == null || !current()) return;
      if (await _open(root, current, document: topic.filePath) &&
          current() &&
          state.activeBuffer?.filePath == topic.filePath) {
        await _insert(current);
      }
      return;
    }
    final instances = module.instances;
    final instance = instances.length == 1
        ? instances.single
        : await _choose(
            context.l10n.htmlInstance,
            instances,
            (i) => i.name,
            icon: BusyMarkGlyphs.writersideProject,
            detail: (i) => i.id,
          );
    if (instance == null || !current()) return;
    if (!context.mounted) return;
    final request =
        await showBusyMarkModalEditorDialog<WritersideTopicCreateRequest>(
          context,
          maxWidth: 680,
          builder: (context) => CreateWritersideTopicDialog(
            workspace: loaded.copyWith(writersideModule: module),
            instanceTreePath: instance.sourceTreePath,
            placement: WritersideTopicCreatePlacement.root,
            referencePath: null,
            referenceTopic: null,
            referenceIdentity: null,
            referenceLabel: null,
            chooseOnly: true,
          ),
        );
    if (request == null ||
        !current() ||
        !await _open(root, current) ||
        !current()) {
      return;
    }
    if (!await controller.selectWritersideContext(
          moduleId: moduleId,
          instanceId: instance.id,
        ) ||
        !current()) {
      return;
    }
    final liveModule = state.workspace?.writersideModule;
    if (liveModule == null ||
        liveModule.rootPath != module.rootPath ||
        !liveModule.instances.any(
          (i) =>
              i.sourceTreePath == instance.sourceTreePath &&
              i.id == instance.id,
        )) {
      navigation.showUnavailable();
      return;
    }
    if (!context.mounted) return;
    if (!await confirmSafeToChangeWorkspaceFiles(context, ref, [
          instance.sourceTreePath,
        ]) ||
        !current()) {
      return;
    }
    final reference = request.referenceTopic;
    final topics =
        (reference == null
            ? null
            : liveModule.topicByReference(reference)?.topicRoot) ??
        p.join(liveModule.rootPath, liveModule.config.topicsDir);
    final draft = ClipboardDocumentContent(
      request: AssetIngestionRequest(
        documentFilePath: p.join(topics, request.fileName),
        writersideRoot: liveModule.rootPath,
        imagesDir: liveModule.effectiveImagesDir,
      ),
      isCurrent: current,
      imageLabel: imageLabel,
      mode: MarkdownMode.writersideMarkdown,
      xml: request.format == WritersideTopicFormat.xml,
    );
    var published = false;
    try {
      final body = await draft.prepare(items);
      if (!current()) return;
      final created = await controller.createWritersideTopic(
        WritersideTopicCreateRequest(
          title: request.title,
          fileName: request.fileName,
          format: request.format,
          referenceTocIdentity: request.referenceTocIdentity,
          referenceTocPath: request.referenceTocPath,
          referenceTopic: request.referenceTopic,
          placement: request.placement,
          initialBody: body,
        ),
        instanceTreePath: instance.sourceTreePath,
        canPublish: current,
        onPublished: () => published = true,
      );
      if (published) {
        await finalizeClipboardAssets(
          navigation.dialogContext,
          draft.service,
          draft.assets,
        );
      }
      if (!created || !current()) return;
      _finish();
    } finally {
      if (!published) await draft.rollback();
    }
  }

  Future<void> note(
    String account,
    bool create,
    bool Function() current,
  ) async {
    final context = this.context;
    final repository = await container.read(
      nextcloudNotesRepositoryProvider.future,
    );
    bool available() =>
        current() &&
        repository.accountById(account)?.disconnectPending == false;
    if (!available()) return;
    Future<bool> openAccount(bool Function() live) async {
      if (!live()) return false;
      if (state.workspace?.nextcloudAccountId == account) return true;
      return await navigation.confirmDeparture(canContinue: live) &&
          live() &&
          await controller.openNextcloudWorkspace(
            account,
            acceptNavigation: live,
          ) &&
          live();
    }

    if (!create) {
      if (!repository.notes.any((n) => n.accountId == account)) {
        if (state.workspace?.nextcloudAccountId == account) {
          await controller.refreshNextcloudNotes();
        } else {
          await repository.synchronize(account, allowWrites: false);
        }
      }
      if (!available()) return;
      if (!context.mounted) return;
      final choices = repository.notes
          .where(
            (n) =>
                !n.readonly &&
                repository.availableRecentNote(account, n.localId) != null,
          )
          .toList();
      final note = await _choose(
        context.l10n.clipboardNote,
        choices,
        (n) => n.title,
        icon: BusyMarkGlyphs.document,
        detail: (n) => n.category.isEmpty ? null : n.category,
      );
      if (note == null || !available()) return;
      bool writable() =>
          available() &&
          repository.availableRecentNote(account, note.localId)?.readonly ==
              false;
      if (!await openAccount(writable)) return;
      if (!writable() ||
          !await controller.openNextcloudNote(
            note.localId,
            acceptNavigation: writable,
          ) ||
          state.activeBuffer?.remoteNote?.localId != note.localId) {
        navigation.showUnavailable();
        return;
      }
      await _insert(writable);
      return;
    }
    // Resolve references in memory first. The existing Notes transaction
    // creates the note, attachments and outbox together.
    final media = <String, ({String filename, Uint8List bytes})>{};
    final ingestion = ProviderAssetIngestionService(
      publish: (bytes, filename) async {
        final id = const Uuid().v4();
        final reference = 'clipboard-$id';
        media[reference] = (filename: filename, bytes: bytes);
        return ManagedAssetPublication(
          id: id,
          reference: reference,
          cachedPath: '',
        );
      },
      cancelPublication: (key) async => media.remove(key),
    );
    final draft = ClipboardDocumentContent(
      request: const AssetIngestionRequest(documentFilePath: ''),
      service: ingestion,
      imageLabel: imageLabel,
      isCurrent: available,
    );
    final content = await draft.prepare(items);
    if (!await openAccount(available)) return;
    if (await controller.createNextcloudNote(
          content: content,
          media: media,
          acceptNavigation: available,
          focusEditor: true,
        ) &&
        available()) {
      _finish();
    } else if (available()) {
      navigation.showUnavailable();
    }
  }

  Future<void> _insert(bool Function() valid) async {
    final buffer = state.activeBuffer;
    final workspace = state.workspace;
    if (buffer == null || workspace == null || buffer.readonly || !valid()) {
      navigation.showUnavailable();
      return;
    }
    final target = resolveWorkspaceDocumentContext(workspace, buffer);
    if (!target.kind.supportsVisualEditing) {
      navigation.showUnavailable();
      return;
    }
    final position = container
        .read(appSettingsControllerProvider)
        .clipboardInsertionPosition;
    final remote = buffer.remoteNote;
    final service = remote == null
        ? const AssetIngestionService()
        : NextcloudDocumentMedia(
            await container.read(nextcloudNotesRepositoryProvider.future),
            remote.accountId,
            remote.localId,
          ).ingestion;
    bool current() =>
        valid() &&
        state.workspace?.id == workspace.id &&
        identical(state.activeBuffer?.opening, buffer.opening) &&
        state.activeBuffer?.revision == buffer.revision &&
        state.activeBuffer?.readonly == false &&
        state.activeBuffer?.text == buffer.text;
    final module = target.writersideModule;
    final xml = target.kind == DocumentKind.writersideXmlTopic;
    final draft = ClipboardDocumentContent(
      request: AssetIngestionRequest(
        documentFilePath: buffer.filePath ?? '',
        workspaceRoot: workspace.kind == WorkspaceKind.markdownFolder
            ? workspace.rootPath
            : null,
        writersideRoot: module?.rootPath,
        imagesDir: module?.effectiveImagesDir ?? 'images',
      ),
      service: service,
      imageLabel: imageLabel,
      mode: target.markdownMode,
      xml: xml,
      isCurrent: current,
    );
    var inserted = false;
    try {
      final content = await draft.prepare(items);
      if (!current()) return;
      final edit = insertClipboardContent(
        buffer.text,
        content,
        position,
        xml: xml,
        writerside: target.kind == DocumentKind.writersideMarkdownTopic,
      );
      controller.updateActiveSourceText(
        edit.text,
        sourceBufferId: buffer.id,
        expectedSource: buffer.text,
        expectedRevision: buffer.revision,
        previousSelection: buffer.editorState.selection,
        selection: TextSelection.collapsed(offset: edit.caret),
      );
      inserted =
          identical(state.activeBuffer?.opening, buffer.opening) &&
          state.activeBuffer?.text == edit.text;
      if (!inserted) {
        navigation.showUnavailable();
        return;
      }
      await finalizeClipboardAssets(
        navigation.dialogContext,
        service,
        draft.assets,
      );
      if (valid() && identical(state.activeBuffer?.opening, buffer.opening)) {
        _finish();
      }
    } finally {
      if (!inserted) await draft.rollback();
    }
  }

  void _finish() {
    accepted();
    container.read(localHistoryControllerProvider.notifier).clearComparison();
    navigation.reveal();
  }
}
