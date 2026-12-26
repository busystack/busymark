// Run the Linux profile target only with a fresh disposable XDG profile.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:busymark/main.dart' as application;
import 'package:busymark/src/app/app_settings.dart';
import 'package:busymark/src/bootstrap/busymark_app.dart';
import 'package:busymark/src/workspace/workspace_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

Future<void> main() async {
  if (!kProfileMode || Platform.environment['BUSYMARK_EDIT_PROFILE'] != '1') {
    throw StateError('Use a disposable profile and a Linux profile build');
  }
  try {
    await _measure().timeout(const Duration(minutes: 2));
    exit(0);
  } on Object catch (error, stack) {
    stderr.writeln(error);
    stderr.writeln(stack);
    exit(1);
  }
}

Element? _first(bool Function(Widget) matches) {
  Element? match;
  void visit(Element element) {
    if (match != null) return;
    if (matches(element.widget)) {
      match = element;
      return;
    }
    element.visitChildren(visit);
  }

  visit(WidgetsBinding.instance.rootElement!);
  return match;
}

Future<Element> _waitFor(bool Function(Widget) matches) async {
  while (true) {
    await WidgetsBinding.instance.endOfFrame;
    final match = _first(matches);
    if (match != null) return match;
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}

Future<void> _measure() async {
  final root = await Directory.systemTemp.createTemp('busymark-edit-');
  final document = File(p.join(root.path, 'start.md'));
  const initial = '# Profile document\\n\\nInput';
  await document.writeAsString(initial);
  for (var folder = 0; folder < 100; folder++) {
    final directory = await Directory(
      p.join(root.path, 'section-$folder'),
    ).create();
    for (var index = 0; index < 10; index++) {
      await File(
        p.join(directory.path, 'page-$index.md'),
      ).writeAsString('# Page $folder.$index\\n');
    }
  }

  await application.main([root.path]);
  final app = await _waitFor((w) => w is BusyMarkApp);
  final container = ProviderScope.containerOf(app, listen: false);
  final settings = container.read(appSettingsControllerProvider.notifier);
  final workspace = container.read(workspaceControllerProvider.notifier);
  while (container.read(workspaceControllerProvider).workspace?.rootPath !=
          root.path ||
      container.read(workspaceControllerProvider).isLoading) {
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
  await settings.setAutoSave(false);
  await settings.setAutomaticSpelling(false);
  await settings.setSidebarVisible(true, animate: false);
  await settings.setDocumentViewMode(DocumentViewModePreference.source);
  await workspace.openActiveFile(document.path);
  workspace.updateActiveEditorMode(DocumentViewModePreference.source);
  final element = await _waitFor(
    (w) => w is EditableText && w.controller.text == initial,
  );
  final editor = (element as StatefulElement).state as EditableTextState;
  final files = container
      .read(workspaceControllerProvider)
      .workspace!
      .files
      .length;
  if (files < 1001) throw StateError('Incomplete workspace inventory ($files)');
  editor.widget.focusNode.requestFocus();
  await Future<void>.delayed(const Duration(milliseconds: 500));

  // This includes scheduling and framework work up to the end of the frame.
  // Input hardware, the compositor and raster completion are outside the sample.
  final samples = <int>[];
  for (var index = 0; index < 50; index++) {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    final text = '${editor.widget.controller.text}x';
    final value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    final watch = Stopwatch()..start();
    editor.userUpdateTextEditingValue(value, SelectionChangedCause.keyboard);
    await WidgetsBinding.instance.endOfFrame;
    watch.stop();
    if (container.read(workspaceControllerProvider).activeText != text) {
      throw StateError('Edit $index did not reach the live document');
    }
    if (index >= 10) samples.add(watch.elapsedMicroseconds);
  }
  samples.sort();
  double percentile(double fraction) =>
      samples[(samples.length * fraction).ceil() - 1] / 1000;
  stdout.writeln(
    jsonEncode({
      'files': files,
      'samples': samples.length,
      'editToFrameMs': {
        'median': percentile(.5),
        'p95': percentile(.95),
        'max': percentile(1),
      },
    }),
  );
}
