import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;

import '../../app/busymark_design.dart';
import '../../app/busymark_dialogs.dart';
import '../../app/localization.dart';
import 'local_history_comparison_view.dart';
import '../../document/document_buffer.dart';
import '../../comparison/source_comparison.dart';

Future<void> showExternalDocumentComparison(
  BuildContext context,
  DocumentBuffer buffer,
) async {
  final diskText = buffer.diskVersionText;
  if (diskText == null) return;
  final disk = SourceComparisonInput(
    id: '${buffer.id}:disk',
    version: buffer.revision,
    label: context.l10n.localHistoryCurrentDisk,
    source: diskText,
  );
  final editor = SourceComparisonInput(
    id: buffer.id,
    version: buffer.revision,
    label: context.l10n.localHistoryCurrentEditor,
    source: buffer.text,
  );
  final comparison = await compute((_) => compareSource(disk, editor), null);
  if (!context.mounted) return;
  await showBusyMarkModalDialog<void>(
    context,
    builder: (context) => BusyMarkDialogShell(
      title: context.l10n.externalChangesTitle(
        p.basename(buffer.filePath ?? buffer.displayName),
      ),
      maxWidth: BusyMarkSizes.dialogWide,
      actions: [
        BusyMarkDialogButton(
          label: context.l10n.close,
          onPressed: () => Navigator.pop(context),
        ),
      ],
      children: [
        if (comparison.simplified)
          Text(context.l10n.localHistoryComparisonSimplified),
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.65,
          child: SourceComparisonView(comparison: comparison),
        ),
      ],
    ),
  );
}
