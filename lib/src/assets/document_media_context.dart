import 'dart:async';

import 'package:flutter/widgets.dart';

import '../core/local_image_resolver.dart';
import 'document_media_resolver.dart';
export 'document_media_resolver.dart';

class DocumentReadOnlyScope extends InheritedWidget {
  const DocumentReadOnlyScope({
    super.key,
    required this.readOnly,
    required super.child,
  });
  final bool readOnly;
  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<DocumentReadOnlyScope>()
          ?.readOnly ??
      false;
  @override
  bool updateShouldNotify(DocumentReadOnlyScope oldWidget) =>
      oldWidget.readOnly != readOnly;
}

class DocumentMediaScope extends InheritedWidget {
  const DocumentMediaScope({
    super.key,
    required this.media,
    this.localIndex,
    required super.child,
  });

  final DocumentMediaContext? media;
  final LocalMediaIndex? localIndex;

  static DocumentMediaContext? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DocumentMediaScope>()?.media;

  @override
  bool updateShouldNotify(DocumentMediaScope oldWidget) =>
      media != oldWidget.media || localIndex != oldWidget.localIndex;
}

/// Keep asynchronous discovery stable across rebuilds. A different document,
/// destination or inventory must never paint the previous result.
class LocalMediaBuilder extends StatefulWidget {
  const LocalMediaBuilder({
    super.key,
    required this.activeFilePath,
    required this.destination,
    required this.workspaceRoot,
    required this.writersideRoot,
    required this.imagesDir,
    required this.builder,
  });

  final String activeFilePath;
  final String destination;
  final String? workspaceRoot;
  final String? writersideRoot;
  final String imagesDir;
  final Widget Function(String? path) builder;

  @override
  State<LocalMediaBuilder> createState() => _LocalMediaBuilderState();
}

class _LocalMediaBuilderState extends State<LocalMediaBuilder> {
  LocalMediaIndex? _index;
  FutureOr<String?> _path;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _index = context
        .dependOnInheritedWidgetOfExactType<DocumentMediaScope>()
        ?.localIndex;
    _resolve();
  }

  @override
  void didUpdateWidget(LocalMediaBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeFilePath != widget.activeFilePath ||
        oldWidget.destination != widget.destination ||
        oldWidget.workspaceRoot != widget.workspaceRoot ||
        oldWidget.writersideRoot != widget.writersideRoot ||
        oldWidget.imagesDir != widget.imagesDir) {
      _resolve();
    }
  }

  void _resolve() {
    _path = (_index ?? LocalMediaIndex()).resolve(
      activeFilePath: widget.activeFilePath,
      destination: widget.destination,
      workspaceRoot: widget.workspaceRoot,
      writersideRoot: widget.writersideRoot,
      imagesDir: widget.imagesDir,
    );
  }

  @override
  Widget build(BuildContext context) {
    final path = _path;
    if (path is Future<String?>) {
      return FutureBuilder<String?>(
        key: ObjectKey(path),
        future: path,
        builder: (context, snapshot) => widget.builder(snapshot.data),
      );
    }
    return widget.builder(path);
  }
}
