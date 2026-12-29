import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/busymark_design.dart';
import '../../app/busymark_search_field.dart';
import '../../app/busymark_glyphs.dart';
import '../../app/localization.dart';
import '../../writerside/writerside_model.dart';
import '../../writerside/writerside_topic_file_name.dart';
import '../../writerside/writerside_title_editor.dart';
import '../../workspace/workspace_service.dart';
import 'workspace_sidebar.dart';

String writersideTocNodeLabel(BuildContext context, TocNode node) {
  if (node.includeFrom != null || node.includeElementId != null) {
    final source = node.includeFrom ?? '?';
    final element = node.includeElementId ?? '?';
    return '$source#$element';
  }
  return node.tocTitle ??
      node.topicFileName ??
      node.referenceTopicFileName ??
      node.href ??
      context.l10n.tocSection;
}

String writersideTocNodeDisplayLabel(BuildContext context, TocNode node) {
  final label = writersideTocNodeLabel(context, node);
  return node.tocTitle == null &&
          (node.topicFileName != null ||
              node.referenceTopicFileName != null ||
              node.href != null ||
              node.includeFrom != null)
      ? busyMarkLtrIsolateFor(context, label)
      : label;
}

enum WritersideTopicRenameDialogAction { preview, refactor }

class WritersideTopicRenameDialogResult {
  const WritersideTopicRenameDialogResult({
    required this.fileName,
    required this.action,
  });

  final String fileName;
  final WritersideTopicRenameDialogAction action;
}

class WritersideTopicRenameDialog extends StatefulWidget {
  const WritersideTopicRenameDialog({super.key, required this.currentFileName});

  final String currentFileName;

  @override
  State<WritersideTopicRenameDialog> createState() =>
      _WritersideTopicRenameDialogState();
}

class _WritersideTopicRenameDialogState
    extends State<WritersideTopicRenameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.currentFileName,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? get _error {
    try {
      validateWritersideTopicFileName(
        _controller.text,
        requiredExtension: p.extension(widget.currentFileName).toLowerCase(),
      );
      return null;
    } on Object {
      return context.l10n.errorTopicFileNameInvalid;
    }
  }

  void _submit(WritersideTopicRenameDialogAction action) {
    if (_error != null) return;
    Navigator.pop(
      context,
      WritersideTopicRenameDialogResult(
        fileName: _controller.text.trim(),
        action: action,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BusyMarkDialogShell(
    title: context.l10n.rename,
    maxWidth: BusyMarkSizes.dialog,
    actions: [
      BusyMarkDialogButton(
        label: context.l10n.cancel,
        onPressed: () => Navigator.pop(context),
      ),
      BusyMarkDialogButton(
        label: context.l10n.preview,
        onPressed: _error == null
            ? () => _submit(WritersideTopicRenameDialogAction.preview)
            : null,
      ),
      BusyMarkDialogButton(
        label: context.l10n.tocRefactorMenu,
        suggested: true,
        onPressed: _error == null
            ? () => _submit(WritersideTopicRenameDialogAction.refactor)
            : null,
      ),
    ],
    children: [
      Text(widget.currentFileName),
      const SizedBox(height: BusyMarkSpacing.sm),
      BusyMarkGroupedList(
        filled: true,
        children: [
          BusyMarkGroupedTextEntry(
            controller: _controller,
            autofocus: true,
            label: context.l10n.fileName,
            errorText: _error,
            textDirection: TextDirection.ltr,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) =>
                _submit(WritersideTopicRenameDialogAction.refactor),
          ),
        ],
      ),
    ],
  );
}

class WritersideTitleDialog extends StatefulWidget {
  const WritersideTitleDialog({super.key, required this.session});
  final WritersideTitleEditSession session;
  @override
  State<WritersideTitleDialog> createState() => _WritersideTitleDialogState();
}

class _WritersideTitleDialogState extends State<WritersideTitleDialog> {
  late final _title = TextEditingController(
    text: widget.session.topic.title ?? '',
  );
  late final _instance = TextEditingController(
    text:
        widget.session.topic.titleOverrides
            .where((override) => override.instance == widget.session.instanceId)
            .firstOrNull
            ?.title ??
        '',
  );
  late final _toc = TextEditingController(
    text: widget.session.identity.tocTitle ?? '',
  );
  late final _original = (_title.text, _instance.text, _toc.text);
  bool _advanced = false;
  bool get _instanceEditable =>
      widget.session.topic.format == WritersideTopicFormat.xml;
  @override
  void initState() {
    super.initState();
    // Evaluate all originals before the first user edit, including fields in
    // the initially collapsed advanced area.
    _original;
    for (final controller in [_title, _instance, _toc]) {
      controller.addListener(_changed);
    }
  }

  void _changed() => setState(() {});
  @override
  void dispose() {
    _title.dispose();
    _instance.dispose();
    _toc.dispose();
    super.dispose();
  }

  void _submit() {
    if (_title.text.trim().isEmpty) return;
    Navigator.pop(
      context,
      WritersideTitleEdit(
        title: _title.text == _original.$1 ? null : _title.text,
        instanceTitle: !_instanceEditable || _instance.text == _original.$2
            ? null
            : _instance.text,
        tocTitle: _toc.text == _original.$3 ? null : _toc.text,
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    String? hint,
    Widget? explanation,
    bool autofocus = false,
    bool readOnly = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: BusyMarkSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          autofocus: autofocus,
          readOnly: readOnly,
          decoration: InputDecoration(labelText: label, hintText: hint),
          onSubmitted: (_) => _submit(),
        ),
        if (explanation != null) ...[
          const SizedBox(height: BusyMarkSpacing.xs),
          DefaultTextStyle.merge(
            style: TextStyle(
              color: BusyMarkSurfaceColors.of(context).mutedForeground,
            ),
            child: explanation,
          ),
        ],
      ],
    ),
  );
  @override
  Widget build(BuildContext context) => BusyMarkDialogShell(
    title: context.l10n.tocEditTitleDialog,
    maxWidth: BusyMarkSizes.dialog,
    actions: [
      BusyMarkDialogButton(
        label: context.l10n.cancel,
        onPressed: () => Navigator.pop(context),
      ),
      BusyMarkDialogButton(
        label: context.l10n.tocOk,
        suggested: true,
        onPressed: _title.text.trim().isEmpty ? null : _submit,
      ),
    ],
    children: [
      _field(context.l10n.tocTopicTitleField, _title, autofocus: true),
      TextButton(
        onPressed: () => setState(() => _advanced = !_advanced),
        child: Row(
          children: [
            Icon(_advanced ? BusyMarkGlyphs.upArrow : BusyMarkGlyphs.downArrow),
            Text(context.l10n.tocAdvancedSettings),
          ],
        ),
      ),
      if (_advanced) ...[
        if (_instanceEditable || _instance.text.isNotEmpty)
          _field(
            context.l10n.tocInstanceTitleField(widget.session.instanceId),
            _instance,
            readOnly: !_instanceEditable,
            explanation: Text(
              _instanceEditable
                  ? context.l10n.tocInstanceTitleExplanation
                  : context.l10n.wsMarkdownInstanceTitleLimitation,
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.only(bottom: BusyMarkSpacing.md),
            child: Text(context.l10n.wsMarkdownInstanceTitleLimitation),
          ),
        _field(
          context.l10n.tocOnlyTitleField,
          _toc,
          hint: !_instanceEditable || _instance.text.isEmpty
              ? _title.text
              : _instance.text,
          explanation: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${context.l10n.tocOnlyTitleExplanation} '),
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () => launchUrl(
                      Uri.parse(
                        'https://www.jetbrains.com/help/writerside/topics.html',
                      ),
                      mode: LaunchMode.externalApplication,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(context.l10n.tocTitleDocumentationLink),
                        const SizedBox(width: BusyMarkSpacing.xs),
                        const Icon(BusyMarkGlyphs.externalLink, size: 14),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ],
  );
}

class WritersideTocTextDialog extends StatefulWidget {
  const WritersideTocTextDialog({
    super.key,
    required this.title,
    required this.label,
    this.initialValue = '',
    this.enterOnly = false,
    this.validate,
  });
  final String title;
  final String label;
  final String initialValue;
  final bool enterOnly;
  final String? Function(String)? validate;
  @override
  State<WritersideTocTextDialog> createState() =>
      _WritersideTocTextDialogState();
}

class _WritersideTocTextDialogState extends State<WritersideTocTextDialog> {
  late final _controller = TextEditingController(text: widget.initialValue);
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? get _error => widget.validate?.call(_controller.text);
  void _submit() {
    if (_controller.text.trim().isNotEmpty && _error == null) {
      Navigator.pop(context, _controller.text);
    }
  }

  @override
  Widget build(BuildContext context) => BusyMarkDialogShell(
    title: widget.title,
    maxWidth: BusyMarkSizes.dialog,
    actions: widget.enterOnly
        ? const []
        : [
            BusyMarkDialogButton(
              label: context.l10n.cancel,
              onPressed: () => Navigator.pop(context),
            ),
            BusyMarkDialogButton(
              label: context.l10n.tocOk,
              suggested: true,
              onPressed: _controller.text.trim().isEmpty || _error != null
                  ? null
                  : _submit,
            ),
          ],
    children: [
      BusyMarkGroupedList(
        filled: true,
        children: [
          BusyMarkGroupedTextEntry(
            controller: _controller,
            autofocus: true,
            label: widget.label,
            errorText: _error,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
    ],
  );
}

class WritersideExistingTopicPicker extends StatefulWidget {
  const WritersideExistingTopicPicker({
    super.key,
    this.title,
    required this.topics,
  });
  final String? title;
  final List<WritersideTopic> topics;
  @override
  State<WritersideExistingTopicPicker> createState() =>
      _WritersideExistingTopicPickerState();
}

class _WritersideExistingTopicPickerState
    extends State<WritersideExistingTopicPicker> {
  String _query = '';
  int _selected = 0;
  final _scroll = ItemScrollController();
  final _positions = ItemPositionsListener.create();

  void _moveSelection(int delta, int count) {
    if (count == 0) return;
    final next = (_selected + delta).clamp(0, count - 1);
    if (_selected == next) return;
    setState(() => _selected = next);
    final visible = _positions.itemPositions.value.any(
      (row) =>
          row.index == next &&
          row.itemLeadingEdge >= 0 &&
          row.itemTrailingEdge <= 1,
    );
    if (!visible && _scroll.isAttached) {
      _scroll.jumpTo(index: next, alignment: delta > 0 ? 0.5 : 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final topics = [
      for (final topic in widget.topics)
        if (topic.fileName.toLowerCase().contains(query) ||
            topic.title?.toLowerCase().contains(query) == true ||
            topic.filePath.toLowerCase().contains(query))
          topic,
    ];
    return BusyMarkDialogShell(
      title: widget.title ?? context.l10n.tocSelectExistingTopic,
      maxWidth: BusyMarkSizes.dialog,
      expanded: true,
      body: Padding(
        padding: const EdgeInsets.all(BusyMarkSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BusyMarkSearchField(
              autofocus: true,
              hintText: context.l10n.search,
              onMoveSelection: (delta) => _moveSelection(delta, topics.length),
              onEscape: () => Navigator.pop(context),
              onChanged: (value) => setState(() {
                _query = value;
                _selected = 0;
              }),
              onSubmitted: (_) {
                if (topics.isNotEmpty) {
                  Navigator.pop(context, topics[_selected]);
                }
              },
            ),
            const SizedBox(height: BusyMarkSpacing.sm),
            Expanded(
              child: topics.isEmpty
                  ? WorkspaceSidebarEmptyState(
                      icon: BusyMarkGlyphs.search,
                      title: context.l10n.noResults,
                    )
                  : ScrollablePositionedList.builder(
                      key: ValueKey(_query),
                      itemScrollController: _scroll,
                      itemPositionsListener: _positions,
                      itemCount: topics.length,
                      itemBuilder: (context, index) {
                        final topic = topics[index];
                        final title = topic.title?.trim();
                        return BusyMarkSidebarRecordRow<WritersideTopic>(
                          key: ValueKey(topic.filePath),
                          density: BusyMarkRecordDensity.compact,
                          icon: BusyMarkGlyphs.document,
                          title: title == null || title.isEmpty
                              ? topic.fileName
                              : title,
                          subtitle: topic.filePath,
                          pathSubtitle: true,
                          tooltip: topic.filePath,
                          selected: index == _selected,
                          onTap: () => Navigator.pop(context, topic),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
