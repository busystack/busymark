import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_settings.dart';
import '../../app/busymark_design.dart';
import '../../app/keymap_controller.dart';
import '../../app/localization.dart';

class SettingsWriteWarning extends ConsumerWidget {
  const SettingsWriteWarning({super.key, this.shortcutPage = false});

  final bool shortcutPage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(settingsPersistenceOutcomeProvider);
    if (result == SettingsSaveResult.shortcutsChanged) {
      return BusyMarkBanner(
        title: context.l10n.shortcutChanged,
        actionLabel: context.l10n.close,
        onAction: ref
            .read(settingsPersistenceOutcomeProvider.notifier)
            .dismissShortcutChange,
      );
    }
    if (result != SettingsSaveResult.failed) return const SizedBox.shrink();
    final shortcut =
        shortcutPage &&
        ref.watch(keymapControllerProvider) == KeymapUpdateStatus.failed;
    return BusyMarkBanner(
      title: shortcut
          ? context.l10n.shortcutSaveFailed
          : context.l10n.settingsSaveFailed,
      actionLabel: context.l10n.shortcutRetry,
      onAction: () => unawaited(
        ref.read(appSettingsControllerProvider.notifier).retryPersistence(),
      ),
    );
  }
}
