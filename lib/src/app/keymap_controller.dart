import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_settings.dart';
import 'command_registry.dart';
import 'shortcut_binding.dart';

enum KeymapUpdateStatus { saved, failed, changed, conflict, invalid }

class KeymapUpdate {
  const KeymapUpdate(this.status, [this.conflicts = const []]);
  final KeymapUpdateStatus status;
  final List<BusyMarkCommand> conflicts;
}

/// The same assignment and conflict checks guard the optimistic edit and
/// the locked, potentially newer settings snapshot.
class KeymapController extends Notifier<KeymapUpdateStatus> {
  @override
  KeymapUpdateStatus build() {
    ref.listen(settingsPersistenceOutcomeProvider, (_, result) {
      if (state == KeymapUpdateStatus.failed && result != null) {
        state = _status(result);
      }
    });
    return KeymapUpdateStatus.saved;
  }

  int _generation = 0;

  Future<KeymapUpdate> update(
    String commandId,
    BusyMarkKeyBinding? binding, {
    required Map<String, BusyMarkKeyBinding?> expected,
    bool reset = false,
    Set<String> reassign = const {},
  }) async {
    final settings = ref.read(appSettingsControllerProvider.notifier);
    await settings.waitUntilLoaded();
    if (!ref.mounted) return const KeymapUpdate(KeymapUpdateStatus.changed);
    final current = ref.read(appSettingsControllerProvider).shortcutOverrides;
    if (!mapEquals(current, expected)) {
      return const KeymapUpdate(KeymapUpdateStatus.changed);
    }
    final defaults = BusyMarkCommandCatalog.metadata;
    final command = defaults[commandId];
    if (command == null || !shortcutConfigurable(command)) {
      return const KeymapUpdate(KeymapUpdateStatus.invalid);
    }
    final candidate = reset ? defaultBinding(command) : binding;
    if (!reset &&
        candidate != null &&
        !shortcutAssignmentAllowed(command, candidate)) {
      return const KeymapUpdate(KeymapUpdateStatus.invalid);
    }
    final candidates = reset
        ? defaults
              .activators(commandId)
              .whereType<SingleActivator>()
              .map(BusyMarkKeyBinding.fromActivator)
        : [if (candidate != null) candidate];
    Map<String, BusyMarkCommand> conflictsFor(ShortcutOverrides overrides) {
      final effective = effectiveCommandRegistry(defaults, overrides);
      return {
        for (final value in candidates)
          for (final other in effective.conflicts(commandId, value))
            other.id: other,
      };
    }

    final conflicts = conflictsFor(current);
    final confirmed = conflicts.keys.toSet();
    if (!setEquals(confirmed, reassign)) {
      return conflicts.isEmpty
          ? const KeymapUpdate(KeymapUpdateStatus.changed)
          : KeymapUpdate(
              KeymapUpdateStatus.conflict,
              conflicts.values.toList(),
            );
    }
    final generation = ++_generation;
    final result = await settings.editShortcutOverrides((latest) {
      // Missing means default, while an explicit null disables a binding.
      for (final id in [commandId, ...confirmed]) {
        if (latest.containsKey(id) != current.containsKey(id) ||
            latest[id] != current[id]) {
          return null;
        }
      }
      if (!identical(latest, current) &&
          !setEquals(conflictsFor(latest).keys.toSet(), confirmed)) {
        return null;
      }
      final next = validatedShortcutOverrides(defaults, latest);
      for (final id in confirmed) {
        next[id] = null;
      }
      if (reset) {
        next.remove(commandId);
      } else {
        next[commandId] = binding;
      }
      return next;
    });
    return KeymapUpdate(_complete(generation, result));
  }

  Future<bool> resetAll() async {
    final settings = ref.read(appSettingsControllerProvider.notifier);
    await settings.waitUntilLoaded();
    if (!ref.mounted) return false;
    final expected = ref.read(appSettingsControllerProvider).shortcutOverrides;
    final generation = ++_generation;
    final result = await settings.editShortcutOverrides(
      (latest) => mapEquals(latest, expected) ? const {} : null,
    );
    return _complete(generation, result) == KeymapUpdateStatus.saved;
  }

  Future<void> retry() async {
    final generation = ++_generation;
    final result = await ref
        .read(appSettingsControllerProvider.notifier)
        .retryPersistence();
    _complete(generation, result);
  }

  KeymapUpdateStatus _complete(int generation, SettingsSaveResult result) {
    final status = _status(result);
    if (ref.mounted && generation == _generation) state = status;
    return status;
  }

  KeymapUpdateStatus _status(SettingsSaveResult result) => switch (result) {
    SettingsSaveResult.saved => KeymapUpdateStatus.saved,
    SettingsSaveResult.failed => KeymapUpdateStatus.failed,
    SettingsSaveResult.shortcutsChanged => KeymapUpdateStatus.changed,
  };
}

final keymapControllerProvider =
    NotifierProvider<KeymapController, KeymapUpdateStatus>(
      KeymapController.new,
    );

BusyMarkKeyBinding? defaultBinding(BusyMarkCommand command) =>
    switch (command.shortcut?.activator) {
      final SingleActivator a => BusyMarkKeyBinding.fromActivator(a),
      _ => null,
    };

/// These are local input/traversal operations, not global assignments. Their
/// existing context-specific behavior remains local to each editor/widget.
bool shortcutConfigurable(BusyMarkCommand command) => !const {
  BusyMarkCommandIds.textInsertIndentation,
  BusyMarkCommandIds.textOutdentSource,
  BusyMarkCommandIds.textEscape,
}.contains(command.id);

/// Invalid, unknown or conflicting persisted records are ignored individually.
/// Defaults are never mutated. No unvalidated entry becomes executable.
BusyMarkCommandRegistry effectiveCommandRegistry(
  BusyMarkCommandRegistry defaults,
  Map<String, BusyMarkKeyBinding?> overrides,
) {
  final valid = validatedShortcutOverrides(defaults, overrides);
  final deferred = deferredDefaultConflicts(defaults, valid);
  return valid.isEmpty && deferred.isEmpty
      ? defaults
      : defaults.withOverrides({
          ...valid,
          for (final id in deferred.keys) id: null,
        });
}

/// Newly supplied defaults must not take a previously saved user binding.
/// This is derived runtime state, never an extra persisted override. Settings
/// exposes these conflicts and resolves them through the usual transaction.
Map<String, List<BusyMarkCommand>> deferredDefaultConflicts(
  BusyMarkCommandRegistry defaults,
  Map<String, BusyMarkKeyBinding?> overrides,
) {
  final result = <String, List<BusyMarkCommand>>{};
  for (final command in defaults.commands) {
    final binding = defaultBinding(command);
    if (!command.defaultYieldsToOverrides ||
        overrides.containsKey(command.id) ||
        binding == null) {
      continue;
    }
    final conflicts = <BusyMarkCommand>[];
    for (final entry in overrides.entries) {
      final other = defaults[entry.key];
      if (other != null &&
          entry.value == binding &&
          shortcutAssignmentAllowed(other, binding) &&
          BusyMarkCommandRegistry.contextsOverlap(command, other)) {
        conflicts.add(other);
      }
    }
    if (conflicts.isNotEmpty) result[command.id] = conflicts;
  }
  return result;
}

/// Resolve all assignments together: a later override may free an earlier
/// command's default. Conflicting loaded custom records are rejected together,
/// then checked again against any defaults restored by that rejection.
Map<String, BusyMarkKeyBinding?> validatedShortcutOverrides(
  BusyMarkCommandRegistry defaults,
  Map<String, BusyMarkKeyBinding?> overrides,
) {
  final valid = <String, BusyMarkKeyBinding?>{};
  for (final e in overrides.entries) {
    final command = defaults[e.key];
    if (command != null &&
        shortcutConfigurable(command) &&
        (e.value == null || shortcutAssignmentAllowed(command, e.value!))) {
      valid[e.key] = e.value;
    }
  }
  while (true) {
    final deferred = deferredDefaultConflicts(defaults, valid);
    final bindings = <BusyMarkKeyBinding, List<BusyMarkCommand>>{};
    for (final command in defaults.commands) {
      final effective = valid.containsKey(command.id)
          ? [if (valid[command.id] case final value?) value]
          : [
              if (!deferred.containsKey(command.id))
                for (final a
                    in defaults
                        .activators(command.id)
                        .whereType<SingleActivator>())
                  BusyMarkKeyBinding.fromActivator(a),
            ];
      for (final binding in effective) {
        (bindings[binding] ??= []).add(command);
      }
    }
    final rejected = <String>{};
    for (final commands in bindings.values) {
      for (var i = 0; i < commands.length; i++) {
        for (var j = i + 1; j < commands.length; j++) {
          final a = commands[i], b = commands[j];
          if (a.id == b.id || !BusyMarkCommandRegistry.contextsOverlap(a, b)) {
            continue;
          }
          if (valid[a.id] != null) rejected.add(a.id);
          if (valid[b.id] != null) rejected.add(b.id);
        }
      }
    }
    if (rejected.isEmpty) return valid;
    for (final id in rejected) {
      valid.remove(id);
    }
  }
}

bool shortcutAssignmentAllowed(
  BusyMarkCommand command,
  BusyMarkKeyBinding binding,
) {
  if (BusyMarkKeyBinding.fromJson(binding.toJson()) != binding) return false;
  if (BusyMarkKeyBinding.modifierKeys.contains(binding.key)) return false;
  if (binding == defaultBinding(command)) return true;
  final key = binding.key;
  if (key == LogicalKeyboardKey.escape ||
      key == LogicalKeyboardKey.contextMenu ||
      key == LogicalKeyboardKey.f10 &&
          binding.shift &&
          !binding.control &&
          !binding.alt &&
          !binding.meta ||
      binding.control &&
          !binding.alt &&
          !binding.meta &&
          {
            LogicalKeyboardKey.space,
            LogicalKeyboardKey.enter,
            LogicalKeyboardKey.arrowLeft,
            LogicalKeyboardKey.arrowRight,
            LogicalKeyboardKey.arrowUp,
            LogicalKeyboardKey.arrowDown,
          }.contains(key)) {
    return false;
  }
  if (binding.control || binding.alt || binding.meta) return true;
  // Preserve local tree deletion; ordinary typing, traversal and dismissal
  // cannot become application-wide assignments.
  return (command.scope == BusyMarkCommandScope.tree &&
          binding.key == LogicalKeyboardKey.delete) ||
      binding.key.keyId >= LogicalKeyboardKey.f1.keyId &&
          binding.key.keyId <= LogicalKeyboardKey.f24.keyId;
}
