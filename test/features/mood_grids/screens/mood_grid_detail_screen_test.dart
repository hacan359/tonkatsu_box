import 'package:core/models/mood_grid.dart';
import 'package:core/models/mood_grid_cell.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tonkatsu_box/core/database/database_service.dart';
import 'package:tonkatsu_box/features/mood_grids/screens/mood_grid_detail_screen.dart';

import '../../../helpers/test_helpers.dart';

void main() {
  setUpAll(registerAllFallbacks);

  const int gridId = 1;
  final DateTime testDate = DateTime(2026);

  late MockMoodGridDao mockDao;

  setUp(() {
    mockDao = MockMoodGridDao();
    when(() => mockDao.getCells(gridId)).thenAnswer(
      (_) async => const <MoodGridCell>[
        MoodGridCell(id: 10, gridId: gridId, position: 0),
      ],
    );
    when(() => mockDao.setCellWidth(gridId, any())).thenAnswer((_) async {});
  });

  Future<void> pump(WidgetTester tester, {required int cellWidth}) async {
    when(() => mockDao.getMoodGridById(gridId)).thenAnswer(
      (_) async => MoodGrid(
        id: gridId,
        name: 'G',
        rows: 1,
        cols: 1,
        cellWidth: cellWidth,
        createdAt: testDate,
        updatedAt: testDate,
      ),
    );
    await tester.pumpApp(
      const MoodGridDetailScreen(gridId: gridId),
      overrides: <Override>[
        moodGridDaoProvider.overrideWithValue(mockDao),
        databaseServiceProvider.overrideWithValue(MockDatabaseService()),
      ],
    );
  }

  // Steppers come in the order rows, columns, cell size.
  Finder sizeButton(IconData icon) =>
      find.widgetWithIcon(IconButton, icon).at(2);

  group('MoodGridDetailScreen cell size', () {
    testWidgets('should store the width one step up and one step down', (
      WidgetTester tester,
    ) async {
      await pump(tester, cellWidth: 140);
      expect(tester.takeException(), isNull);

      await tester.tap(sizeButton(Icons.add));
      await tester.pumpAndSettle();
      verify(() => mockDao.setCellWidth(gridId, 160)).called(1);

      await tester.tap(sizeButton(Icons.remove));
      await tester.pumpAndSettle();
      verify(() => mockDao.setCellWidth(gridId, 140)).called(1);
    });

    testWidgets('should not grow past the largest width', (
      WidgetTester tester,
    ) async {
      await pump(tester, cellWidth: 240);

      await tester.tap(sizeButton(Icons.add), warnIfMissed: false);
      await tester.pumpAndSettle();

      verifyNever(() => mockDao.setCellWidth(any(), any()));
    });

    testWidgets('should not shrink past the smallest width', (
      WidgetTester tester,
    ) async {
      await pump(tester, cellWidth: 80);

      await tester.tap(sizeButton(Icons.remove), warnIfMissed: false);
      await tester.pumpAndSettle();

      verifyNever(() => mockDao.setCellWidth(any(), any()));
    });

    testWidgets('should render a three-digit size on a phone', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pump(tester, cellWidth: 200);

      expect(tester.takeException(), isNull);
      expect(find.text('200'), findsOneWidget);
    });
  });
}
