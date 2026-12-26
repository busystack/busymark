import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/busymark_design.dart';
import '../../app/busymark_dialogs.dart';
import '../../app/busymark_toast.dart';
import '../../app/localization.dart';
import '../../core/atomic_file_writer.dart';
import '../../spellcheck/spelling_catalog.dart';

String formatDictionarySize(int bytes) {
  final mebibytes = bytes / (1024 * 1024);
  return mebibytes >= 10
      ? '${mebibytes.toStringAsFixed(0)} MiB'
      : '${mebibytes.toStringAsFixed(1)} MiB';
}

Future<bool> confirmSpellingDictionaryInstall(
  BuildContext context,
  SpellingDictionaryResource resource,
) async {
  final accepted = await showBusyMarkModalDialog<bool>(
    context,
    builder: (dialogContext) => BusyMarkDialogShell(
      title: dialogContext.l10n.spellingDictionaryNotInstalled,
      actions: [
        BusyMarkDialogButton(
          label: dialogContext.l10n.cancel,
          onPressed: () => Navigator.pop(dialogContext, false),
        ),
        BusyMarkDialogButton(
          label: dialogContext.l10n.installSpellingDictionary,
          suggested: true,
          onPressed: () => Navigator.pop(dialogContext, true),
        ),
      ],
      children: [
        Text(
          dialogContext.l10n.spellingDictionaryInstallPrompt(
            resource.label,
            formatDictionarySize(resource.downloadSize),
          ),
        ),
      ],
    ),
  );
  return accepted == true;
}

void showSpellingPersistenceFailure(BuildContext context, [Object? error]) {
  if (error is AtomicFileChangedException && error.recoveryPath != null) {
    final recoveryPath = error.recoveryPath!;
    BusyMarkToastOverlay.show(
      context,
      message: context.l10n.spellingDictionaryRecoveryConflict,
      actionLabel: context.l10n.copyPath,
      onAction: () =>
          unawaited(Clipboard.setData(ClipboardData(text: recoveryPath))),
      duration: Duration.zero,
      priority: BusyMarkToastPriority.high,
    );
    return;
  }
  BusyMarkToastOverlay.show(
    context,
    message: context.l10n.commandUnavailableInContext,
    priority: BusyMarkToastPriority.high,
  );
}
