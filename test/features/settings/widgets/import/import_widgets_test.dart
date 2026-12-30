import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tonkatsu_box/core/import/import_progress.dart';
import 'package:tonkatsu_box/core/import/sources/anilist/anilist_import_service.dart'
    show ImportMode;
import 'package:tonkatsu_box/features/settings/widgets/import/import_file_field.dart';
import 'package:tonkatsu_box/features/settings/widgets/import/import_mode_selector.dart';
import 'package:tonkatsu_box/features/settings/widgets/import/import_progress_group.dart';
import 'package:tonkatsu_box/features/settings/widgets/import/import_source_scaffold.dart';
import 'package:tonkatsu_box/features/settings/widgets/import/import_start_button.dart';
import 'package:tonkatsu_box/l10n/app_localizations.dart';

import '../../../../helpers/test_helpers.dart';

void main() {
  group('ImportFileField', () {
    testWidgets('should pick a file from the button when nothing is picked', (
      WidgetTester tester,
    ) async {
      int picks = 0;
      await tester.pumpApp(
        ImportFileField(
          fileName: null,
          pickLabel: 'Pick',
          onPick: () => picks++,
        ),
        wrapInScaffold: true,
      );

      await tester.tap(find.byType(OutlinedButton));

      expect(picks, 1);
    });

    testWidgets('should offer to change a picked file', (
      WidgetTester tester,
    ) async {
      int picks = 0;
      await tester.pumpApp(
        ImportFileField(
          fileName: 'export.csv',
          pickLabel: 'Pick',
          onPick: () => picks++,
        ),
        wrapInScaffold: true,
      );

      expect(find.text('export.csv'), findsOneWidget);
      expect(find.byType(OutlinedButton), findsNothing);
      await tester.tap(find.byType(TextButton));

      expect(picks, 1);
    });

    testWidgets('should show the validation error under the button', (
      WidgetTester tester,
    ) async {
      await tester.pumpApp(
        ImportFileField(
          fileName: null,
          pickLabel: 'Pick',
          onPick: () {},
          error: 'Not a Trakt export',
        ),
        wrapInScaffold: true,
      );

      expect(find.text('Not a Trakt export'), findsOneWidget);
    });
  });

  group('ImportModeSelector', () {
    Future<List<ImportMode>> pump(
      WidgetTester tester, {
      bool enabled = true,
    }) async {
      final List<ImportMode> changes = <ImportMode>[];
      await tester.pumpApp(
        ImportModeSelector(
          mode: ImportMode.newOnly,
          enabled: enabled,
          overwriteSubtitle: 'Replaces progress',
          onChanged: changes.add,
        ),
        wrapInScaffold: true,
      );
      return changes;
    }

    testWidgets('should report the tapped mode', (WidgetTester tester) async {
      final List<ImportMode> changes = await pump(tester);
      final S l = S.of(tester.element(find.byType(ImportModeSelector)));

      await tester.tap(find.text(l.importModeOverwrite));

      expect(changes, <ImportMode>[ImportMode.overwrite]);
    });

    testWidgets('should ignore taps while disabled', (
      WidgetTester tester,
    ) async {
      final List<ImportMode> changes = await pump(tester, enabled: false);
      final S l = S.of(tester.element(find.byType(ImportModeSelector)));

      await tester.tap(find.text(l.importModeOverwrite));

      expect(changes, isEmpty);
    });
  });

  group('ImportProgressGroup', () {
    Future<void> pump(WidgetTester tester, ImportProgress progress) {
      return tester.pumpApp(
        ImportProgressGroup(
          title: 'Working',
          progress: progress,
          currentItemText: progress.currentItem,
          stats: <Widget>[ImportStatRow.imported('3 imported')],
        ),
        wrapInScaffold: true,
        settle: false,
      );
    }

    double? barValue(WidgetTester tester) => tester
        .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
        .value;

    testWidgets('should show a fraction once the total is known', (
      WidgetTester tester,
    ) async {
      await pump(
        tester,
        const ImportProgress(
          stage: ImportStage.addingItems,
          current: 1,
          total: 4,
          currentItem: 'Akira',
        ),
      );

      expect(barValue(tester), 0.25);
      expect(find.text('1 / 4'), findsOneWidget);
      expect(find.text('Akira'), findsOneWidget);
      expect(find.text('3 imported'), findsOneWidget);
    });

    testWidgets('should spin while the total is unknown', (
      WidgetTester tester,
    ) async {
      await pump(
        tester,
        const ImportProgress(stage: ImportStage.reading, current: 0, total: 0),
      );

      expect(barValue(tester), isNull);
      expect(find.text('0 / 0'), findsNothing);
    });

    testWidgets('should spin during a rate-limit wait', (
      WidgetTester tester,
    ) async {
      await pump(
        tester,
        const ImportProgress(
          stage: ImportStage.addingItems,
          current: 2,
          total: 4,
          retryWaitSeconds: 30,
        ),
      );

      expect(barValue(tester), isNull);
    });
  });

  group('ImportSourceScaffold', () {
    Future<void> pump(
      WidgetTester tester, {
      VoidCallback? onStart,
      Widget? notice,
      Widget? progress,
    }) {
      return tester.pumpApp(
        SingleChildScrollView(
          child: ImportSourceScaffold(
            title: 'Source',
            startLabel: 'Go',
            onStart: onStart,
            notice: notice,
            progress: progress,
            fields: const <Widget>[Text('field')],
          ),
        ),
        wrapInScaffold: true,
      );
    }

    testWidgets('should start the import from the button', (
      WidgetTester tester,
    ) async {
      int starts = 0;
      await pump(tester, onStart: () => starts++);

      await tester.tap(find.byType(FilledButton));

      expect(starts, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('should disable the button without a start callback', (
      WidgetTester tester,
    ) async {
      await pump(tester);

      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
    });

    testWidgets('should lay out notice and progress around the form', (
      WidgetTester tester,
    ) async {
      await pump(
        tester,
        notice: const Text('notice'),
        progress: const Text('progress'),
      );

      final double notice = tester.getTopLeft(find.text('notice')).dy;
      final double field = tester.getTopLeft(find.text('field')).dy;
      final double progress = tester.getTopLeft(find.text('progress')).dy;
      expect(notice < field, isTrue);
      expect(field < progress, isTrue);
    });

    testWidgets('should fit a phone-sized screen', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pump(tester, onStart: () {}, notice: const Text('notice'));

      expect(find.byType(ImportStartButton), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
