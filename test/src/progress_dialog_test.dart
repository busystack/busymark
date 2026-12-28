import 'dart:async';

import 'package:busymark/src/app/app_theme.dart';
import 'package:busymark/src/app/busymark_dialogs.dart';
import 'package:busymark/src/app/localization.dart';
import 'package:busymark/src/export/markdown_pdf_models.dart';
import 'package:busymark/src/export/pdf_export_ui.dart';
import 'package:busymark/src/export/writerside_pdf_models.dart';
import 'package:busymark/src/search/search_replace_service.dart';
import 'package:busymark/src/shell/search/replacement_dialogs.dart';
import 'package:busymark/src/text/source_search.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<BuildContext> _home(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: busyMarkLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildBusyMarkTheme(
        brightness: Brightness.light,
        accentColor: Colors.blue,
      ),
      home: const Scaffold(body: Text('Workspace')),
    ),
  );
  return tester.element(find.text('Workspace'));
}

void main() {
  for (final covered in [false, true]) {
    testWidgets(
      'late replacement preview closes only its own route, covered=$covered',
      (tester) async {
        final home = await _home(tester);
        final cancellation = WorkspaceReplacementCancellation();
        final work = Completer<AsyncValue<WorkspaceReplacementPreview>>();
        final progress =
            showBusyMarkModalEditorDialog<
              AsyncValue<WorkspaceReplacementPreview>
            >(
              home,
              builder: (_) => WorkspaceReplacementProgress(
                future: work.future,
                cancellation: cancellation,
              ),
            );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        if (!covered) {
          await tester.tap(find.text('Cancel'));
          expect(cancellation.isCancelled, isTrue);
        }
        // Dismissal keeps the old State mounted through its reverse transition.
        final next = showBusyMarkModalDialog<String>(
          home,
          builder: (context) => Center(
            child: TextButton(
              onPressed: () => Navigator.pop(context, 'kept'),
              child: const Text('Next dialog'),
            ),
          ),
        );
        await tester.pump();
        work.complete(
          const AsyncData(
            WorkspaceReplacementPreview(
              workspace: null,
              options: SourceSearchOptions(query: 'x'),
              replacement: '',
              files: [],
              issues: [],
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Next dialog'), findsOneWidget);
        expect(await progress, covered ? isNotNull : isNull);
        await tester.tap(find.text('Next dialog'));
        await tester.pumpAndSettle();
        expect(await next, 'kept');
        expect(find.text('Workspace'), findsOneWidget);
      },
    );
  }

  for (final writerside in [false, true]) {
    PdfCancellationToken createToken() => writerside
        ? WritersidePdfCancellationToken()
        : MarkdownPdfCancellationToken();

    test(
      'PDF cancellation only reaches the active stage, Writerside=$writerside',
      () {
        final token = createToken();
        var calls = 0;
        token.attach(() => calls++);
        token.detach();
        token.cancel();
        token.attach(() => calls++);
        token.cancel();
        expect(calls, 1);
        expect(
          token.throwIfCancelled,
          throwsA(
            writerside
                ? isA<WritersidePdfExportException>().having(
                    (e) => e.code,
                    'code',
                    WritersidePdfFailureCode.cancelled,
                  )
                : isA<MarkdownPdfExportException>().having(
                    (e) => e.code,
                    'code',
                    MarkdownPdfFailureCode.cancelled,
                  ),
          ),
        );
      },
    );

    testWidgets('PDF progress awaits cancellation, Writerside=$writerside', (
      tester,
    ) async {
      final home = await _home(tester);
      final token = createToken();
      final work = Completer<PdfExportResult>();
      Object? failure;
      var cancels = 0;
      final progress = runPdfExport(
        home,
        title: 'Working',
        maxWidth: 420,
        token: token,
        operation: () {
          token.attach(() => cancels++);
          return work.future;
        },
        onFailure: (error) async {
          failure = error;
        },
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      expect(cancels, 1);
      expect(find.text('Working'), findsOneWidget);
      work.completeError(token.cancellationError);
      await tester.pumpAndSettle();
      await progress;
      expect(failure, same(token.cancellationError));
      expect(find.text('Working'), findsNothing);
      expect(find.text('Workspace'), findsOneWidget);
    });
  }
}
