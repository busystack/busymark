import 'package:busymark/src/app/localization.dart';
import 'package:busymark/src/shell/history/external_document_comparison.dart';
import 'package:busymark/src/shell/history/local_history_comparison_view.dart';
import 'package:busymark/src/document/document_buffer.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('external comparison uses the disk and editor versions', (
    tester,
  ) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('yaru_window'),
      (call) async => call.method == 'state'
          ? <String, Object>{'active': true, 'closable': true}
          : null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('yaru_window/events'),
      (_) async => null,
    );
    final buffer = DocumentBuffer(
      id: 'document',
      filePath: '/tmp/outside-repo.md',
      text: '# Heading\nEditor line\nEnd\n',
      diskVersionText: '# Heading\nDisk line\nEnd\n',
      lastSavedText: '# Heading\nLast saved line\nEnd\n',
      dirty: true,
    );
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: busyMarkLocalizationsDelegates,
        home: Builder(
          builder: (innerContext) {
            context = innerContext;
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.runAsync(() async {
      showExternalDocumentComparison(context, buffer);
      final deadline = DateTime.now().add(const Duration(seconds: 5));
      while (find.byType(SourceComparisonView).evaluate().isEmpty &&
          DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        await tester.pump(const Duration(milliseconds: 25));
      }
    });
    await tester.pumpAndSettle();
    final view = tester.widget<SourceComparisonView>(
      find.byType(SourceComparisonView),
    );
    final change = view.comparison.changes.single;
    expect(change.oldText, 'Disk line\n');
    expect(change.currentText, 'Editor line\n');
    expect(find.textContaining('outside-repo.md'), findsOneWidget);
    await tester.tap(find.text(context.l10n.close));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
