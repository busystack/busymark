import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/busymark_design.dart';
import '../../app/busymark_dialogs.dart';
import '../../app/localization.dart';
import '../../workspace/workspace_controller.dart';
import '../../nextcloud_notes/application/notes_settings_controller.dart';

/// Every settings departure uses the same decision, including native Back and
/// programmatic route exits. Keep the provider alive until the decision settles.
Future<bool> confirmNotesSettingsDeparture(
  BuildContext context, {
  ValueChanged<Future<void>>? captureDismissal,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  if (!container.exists(notesSettingsProvider)) return true;
  final settings = container.read(notesSettingsProvider);
  if (settings.phase == NotesSettingsPhase.saving) return false;
  if (!settings.dirty) return true;
  final decision = await showBusyMarkModalDialog<String>(
    context,
    captureDismissal: captureDismissal,
    builder: (context) => BusyMarkDialogShell(
      title: context.l10n.notesSettingsLeave,
      actions: [
        BusyMarkDialogButton(
          label: context.l10n.cancel,
          onPressed: () => Navigator.pop(context),
        ),
        BusyMarkDialogButton(
          label: context.l10n.discard,
          destructive: true,
          onPressed: () => Navigator.pop(context, 'discard'),
        ),
        BusyMarkDialogButton(
          label: context.l10n.save,
          onPressed: () => Navigator.pop(context, 'save'),
        ),
      ],
      children: [Text(context.l10n.notesSettingsLeaveHelp)],
    ),
  );
  if (!context.mounted) return false;
  final controller = container.read(notesSettingsProvider.notifier);
  if (decision == 'discard') {
    controller.cancel();
    return true;
  }
  if (decision != 'save') return false;
  final saved = await controller.save(
    preserveBuffers: () async =>
        (await container.read(workspaceControllerProvider.notifier).saveAll())
            .succeeded,
  );
  return saved &&
      context.mounted &&
      !container.read(notesSettingsProvider).dirty &&
      !container.read(notesSettingsProvider).busy;
}
