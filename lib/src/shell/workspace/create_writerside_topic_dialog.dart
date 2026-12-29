import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import '../../app/busymark_design.dart';
import '../../app/localization.dart';
import '../../core/path_utils.dart';
import '../../document/workspace_model.dart';
import '../../document/workspace_message.dart';
import '../../workspace/workspace_controller.dart';
import '../../writerside/writerside_model.dart';
import '../../writerside/writerside_topic_creator.dart';
import '../../writerside/writerside_topic_file_name.dart';
import 'writerside_toc_dialogs.dart';

class CreateWritersideTopicDialog extends ConsumerStatefulWidget {
  const CreateWritersideTopicDialog({
    super.key,
    this.chooseOnly = false,
    required this.workspace,
    required this.instanceTreePath,
    required this.placement,
    required this.referencePath,
    required this.referenceTopic,
    required this.referenceIdentity,
    required this.referenceLabel,
    this.initialFormat = WritersideTopicFormat.markdown,
  });

  final bool chooseOnly;
  final Workspace workspace;
  final String instanceTreePath;
  final WritersideTopicCreatePlacement placement;
  final List<int>? referencePath;
  final String? referenceTopic;
  final WritersideTocNodeIdentity? referenceIdentity;
  final String? referenceLabel;
  final WritersideTopicFormat initialFormat;

  @override
  ConsumerState<CreateWritersideTopicDialog> createState() =>
      CreateWritersideTopicDialogState();
}

class CreateWritersideTopicDialogState
    extends ConsumerState<CreateWritersideTopicDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _fileNameController;
  final _fileNameFocusNode = FocusNode();
  late WritersideTopicCreatePlacement _placement;
  TocNode? _target;
  Iterable<MapEntry<TocNode, String>> _targets(
    List<TocNode> nodes, {
    String parent = '',
  }) sync* {
    for (final node in nodes) {
      if (!node.canEditStructure ||
          node.sourceTreePath != widget.instanceTreePath) {
        continue;
      }
      final label = writersideTocNodeDisplayLabel(context, node);
      final path = parent.isEmpty ? label : '$parent / $label';
      yield MapEntry(node, path);
      yield* _targets(node.children, parent: path);
    }
  }

  var _format = WritersideTopicFormat.markdown;
  var _fileNameEdited = false;
  var _syncingFileName = false;
  var _creating = false;
  String? _creationError;
  var _localizedDefaultsApplied = false;

  @override
  void initState() {
    super.initState();
    _placement = widget.placement;
    _format = widget.initialFormat;
    _titleController = TextEditingController()
      ..addListener(_handleTitleChanged);
    _fileNameController = TextEditingController(
      text: 'new-topic${_extensionFor(_format)}',
    )..addListener(_handleFileNameChanged);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _fileNameController.dispose();
    _fileNameFocusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_localizedDefaultsApplied) {
      return;
    }
    _localizedDefaultsApplied = true;
    _titleController.text = context.l10n.defaultNewTopicTitle;
  }

  @override
  Widget build(BuildContext context) {
    final titleError = _titleError(context);
    final fileNameError = _fileNameError(context);
    final targets = widget.chooseOnly
        ? Map.fromEntries(
            _targets(
              widget.workspace.writersideModule!.instances
                  .firstWhere(
                    (i) => i.sourceTreePath == widget.instanceTreePath,
                  )
                  .tocRoots,
            ),
          )
        : const <TocNode, String>{};
    final canCreate = !_creating && titleError == null && fileNameError == null;
    return PopScope(
      canPop: !_creating,
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): _cancel},
        child: Focus(
          autofocus: true,
          child: BusyMarkModalEditorScaffold(
            title: context.l10n.newTopic,
            cancelLabel: context.l10n.cancel,
            saveLabel: context.l10n.tocOk,
            onCancel: _cancel,
            cancelEnabled: !_creating,
            onSave: canCreate ? _submit : null,
            saving: _creating,
            children: [
              BusyMarkGroupedList(
                filled: true,
                children: [
                  if (widget.chooseOnly) ...[
                    BusyMarkComboRow<WritersideTopicFormat>(
                      title: context.l10n.tocTemplateFormat,
                      values: WritersideTopicFormat.values,
                      selected: _format,
                      labelFor: (format) => format == WritersideTopicFormat.xml
                          ? context.l10n.xml
                          : context.l10n.markdown,
                      onSelected: (format) {
                        final name = p.basenameWithoutExtension(
                          _fileNameController.text,
                        );
                        _format = format;
                        _syncingFileName = true;
                        _fileNameController.text =
                            '$name${_extensionFor(format)}';
                        _syncingFileName = false;
                        setState(() {});
                      },
                    ),
                    BusyMarkComboRow<WritersideTopicCreatePlacement>(
                      title: context.l10n.topicPlacement,
                      values: targets.isEmpty
                          ? const [WritersideTopicCreatePlacement.root]
                          : WritersideTopicCreatePlacement.values,
                      selected: _placement,
                      labelFor: (value) => switch (value) {
                        WritersideTopicCreatePlacement.root =>
                          context.l10n.tocRoot,
                        WritersideTopicCreatePlacement.child =>
                          context.l10n.insideSelectedTopic,
                        WritersideTopicCreatePlacement.sibling =>
                          context.l10n.afterSelectedTopic,
                      },
                      onSelected: (value) => setState(() {
                        _placement = value;
                        _target ??= targets.keys.firstOrNull;
                      }),
                    ),
                    if (_placement != WritersideTopicCreatePlacement.root)
                      BusyMarkComboRow<TocNode>(
                        title: context.l10n.clipboardTopic,
                        values: targets.keys.toList(),
                        selected: _target!,
                        labelFor: (node) => targets[node]!,
                        onSelected: (node) => setState(() => _target = node),
                      ),
                  ],
                  BusyMarkGroupedTextEntry(
                    controller: _titleController,
                    autofocus: true,
                    textInputAction: TextInputAction.next,
                    label: context.l10n.tocTopicTitleField,
                    errorText: titleError,
                    enabled: !_creating,
                    onSubmitted: (_) {
                      if (!_creating) _fileNameFocusNode.requestFocus();
                    },
                  ),
                  BusyMarkGroupedTextEntry(
                    controller: _fileNameController,
                    focusNode: _fileNameFocusNode,
                    textDirection: TextDirection.ltr,
                    textInputAction: TextInputAction.done,
                    label: context.l10n.tocDuplicateFilename,
                    errorText: fileNameError,
                    enabled: !_creating,
                    onSubmitted: (_) {
                      if (canCreate) _submit();
                    },
                  ),
                ],
              ),
              if (_creationError != null) ...[
                const SizedBox(height: BusyMarkSpacing.md),
                BusyMarkStatusBox(
                  message: _creationError!,
                  kind: BusyMarkStatusKind.error,
                ),
              ],
              const SizedBox(height: BusyMarkSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }

  void _cancel() {
    if (!_creating) Navigator.pop(context);
  }

  String? _titleError(BuildContext context) {
    if (_titleController.text.trim().isEmpty) {
      return context.l10n.topicTitleRequired;
    }
    return null;
  }

  String? _fileNameError(BuildContext context) {
    final value = _fileNameController.text.trim();
    if (value.isEmpty) {
      return context.l10n.fileNameRequired;
    }
    final expectedExtension = _extensionFor(_format);
    final extension = p.extension(value).toLowerCase();
    if (extension.isNotEmpty && extension != expectedExtension) {
      return context.l10n.useExpectedExtension(expectedExtension);
    }
    final effective = extension.isEmpty ? '$value$expectedExtension' : value;
    try {
      validateWritersideTopicFileName(
        effective,
        requiredExtension: expectedExtension,
      );
    } on Object {
      if (value == '.' ||
          value == '..' ||
          p.isAbsolute(value) ||
          value.contains('/') ||
          value.contains(r'\') ||
          value.contains('\u0000')) {
        return context.l10n.useSingleSafeFileName;
      }
      return context.l10n.useIdentifierCharacters;
    }
    final id = p.basenameWithoutExtension(effective);
    final existingIds = widget.workspace.writersideModule?.reservedTopicIds;
    if (existingIds?.contains(id) ?? false) {
      return context.l10n.topicIdAlreadyExists;
    }
    return null;
  }

  String get _effectiveFileName {
    final value = _fileNameController.text.trim();
    if (p.extension(value).isEmpty) {
      return '$value${_extensionFor(_format)}';
    }
    return value;
  }

  void _handleTitleChanged() {
    _creationError = null;
    if (!_fileNameEdited) {
      _syncingFileName = true;
      _fileNameController.text =
          '${_slugTopicName(_titleController.text)}${_extensionFor(_format)}';
      _syncingFileName = false;
    }
    setState(() {});
  }

  void _handleFileNameChanged() {
    _creationError = null;
    if (!_syncingFileName) {
      _fileNameEdited = true;
    }
    setState(() {});
  }

  Future<void> _submit() async {
    if (_creating ||
        _titleError(context) != null ||
        _fileNameError(context) != null) {
      return;
    }
    setState(() {
      _creating = true;
      _creationError = null;
    });
    final root = _placement == WritersideTopicCreatePlacement.root;
    final request = WritersideTopicCreateRequest(
      title: _titleController.text.trim(),
      fileName: _effectiveFileName,
      format: _format,
      placement: _placement,
      referenceTocPath: root
          ? null
          : _target?.sourceTocPath ?? widget.referencePath,
      referenceTopic: root
          ? null
          : _target?.topicFileName ?? widget.referenceTopic,
      referenceTocIdentity: root
          ? null
          : _target == null
          ? widget.referenceIdentity
          : WritersideTocNodeIdentity.fromNode(_target!),
    );
    if (widget.chooseOnly) {
      Navigator.pop(context, request);
      return;
    }
    final created = await ref
        .read(workspaceControllerProvider.notifier)
        .createWritersideTopic(
          request,
          instanceTreePath: widget.instanceTreePath,
        );
    if (!mounted) {
      return;
    }
    if (created) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _creating = false;
      final message = ref.read(workspaceControllerProvider).message;
      _creationError = message == null
          ? context.l10n.createWritersideTopicFailed
          : localizeWorkspaceMessage(context, message);
    });
  }

  String _slugTopicName(String value) {
    final slug = slugForHeading(value);
    return slug.isEmpty ? 'new-topic' : slug;
  }

  String _extensionFor(WritersideTopicFormat format) {
    return switch (format) {
      WritersideTopicFormat.markdown => '.md',
      WritersideTopicFormat.xml => '.topic',
    };
  }
}
