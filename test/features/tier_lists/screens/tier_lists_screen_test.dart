import 'package:core/models/mood_grid.dart';
import 'package:core/models/tier_list.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tonkatsu_box/core/database/database_service.dart';
import 'package:tonkatsu_box/features/tier_lists/screens/tier_lists_screen.dart';

import '../../../helpers/test_helpers.dart';

MoodGrid _grid(int id, String name, int day) => MoodGrid(
  id: id,
  name: name,
  rows: 3,
  cols: 3,
  createdAt: DateTime(2026, 1, day),
  updatedAt: DateTime(2026, 1, day),
);

Future<void> _pump(
  WidgetTester tester, {
  Map<String, Object> prefs = const <String, Object>{},
  List<TierList> tierLists = const <TierList>[],
}) async {
  final MockTierListDao tierListDao = MockTierListDao();
  final MockMoodGridDao moodGridDao = MockMoodGridDao();
  when(tierListDao.getAllTierLists).thenAnswer((_) async => tierLists);
  when(moodGridDao.getAllMoodGrids).thenAnswer(
    (_) async => <MoodGrid>[
      _grid(1, 'Naruto', 1),
      _grid(2, 'batman', 2),
      _grid(3, 'Forza', 3),
    ],
  );
  SharedPreferences.setMockInitialValues(prefs);
  await tester.pumpApp(
    const TierListsScreen(),
    wrapInScaffold: true,
    prefs: await SharedPreferences.getInstance(),
    overrides: <Override>[
      tierListDaoProvider.overrideWithValue(tierListDao),
      moodGridDaoProvider.overrideWithValue(moodGridDao),
    ],
  );
}

List<String> _namesTopDown(
  WidgetTester tester, {
  List<String> extra = const <String>[],
}) {
  final List<String> names = <String>['Naruto', 'batman', 'Forza', ...extra];
  names.sort(
    (String a, String b) => tester
        .getTopLeft(find.text(a))
        .dy
        .compareTo(tester.getTopLeft(find.text(b)).dy),
  );
  return names;
}

void main() {
  group('TierListsScreen', () {
    group('sorting', () {
      testWidgets('lists newest first by default', (WidgetTester tester) async {
        await _pump(tester);

        expect(_namesTopDown(tester), <String>['Forza', 'batman', 'Naruto']);
      });

      testWidgets('orders by name, ignoring case, when alphabetical is saved', (
        WidgetTester tester,
      ) async {
        await _pump(
          tester,
          prefs: <String, Object>{
            'board_list_sort_mode_default': 'alphabetical',
          },
        );

        expect(_namesTopDown(tester), <String>['batman', 'Forza', 'Naruto']);
      });

      testWidgets('reverses the order when descending is saved', (
        WidgetTester tester,
      ) async {
        await _pump(
          tester,
          prefs: <String, Object>{
            'board_list_sort_mode_default': 'alphabetical',
            'board_list_sort_desc_default': true,
          },
        );

        expect(_namesTopDown(tester), <String>['Naruto', 'Forza', 'batman']);
      });

      group('by type', () {
        // Older than every grid, so only the type can put it first.
        final List<TierList> tiers = <TierList>[
          createTestTierList(name: 'Tiers', createdAt: DateTime(2025)),
        ];

        testWidgets('puts tier lists first, newest first inside a type', (
          WidgetTester tester,
        ) async {
          await _pump(
            tester,
            tierLists: tiers,
            prefs: <String, Object>{'board_list_sort_mode_default': 'type'},
          );

          expect(_namesTopDown(tester, extra: <String>['Tiers']), <String>[
            'Tiers',
            'Forza',
            'batman',
            'Naruto',
          ]);
        });

        testWidgets('puts mood grids first when descending', (
          WidgetTester tester,
        ) async {
          await _pump(
            tester,
            tierLists: tiers,
            prefs: <String, Object>{
              'board_list_sort_mode_default': 'type',
              'board_list_sort_desc_default': true,
            },
          );

          expect(_namesTopDown(tester, extra: <String>['Tiers']), <String>[
            'Forza',
            'batman',
            'Naruto',
            'Tiers',
          ]);
        });
      });

      testWidgets('picking a mode in the dialog reorders and persists it', (
        WidgetTester tester,
      ) async {
        await _pump(tester);

        await tester.tap(find.byIcon(Icons.more_vert));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Sort'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Name'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Apply'));
        await tester.pumpAndSettle();

        expect(_namesTopDown(tester), <String>['batman', 'Forza', 'Naruto']);
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('board_list_sort_mode_default'), 'alphabetical');
      });
    });

    group('long press', () {
      testWidgets('opens the action menu for a mood grid', (
        WidgetTester tester,
      ) async {
        await _pump(tester);

        await tester.longPress(find.text('Naruto'));
        await tester.pumpAndSettle();

        expect(find.byType(PopupMenuItem<String>), findsWidgets);
      });

      testWidgets('opens the action menu for a tier list', (
        WidgetTester tester,
      ) async {
        await _pump(
          tester,
          tierLists: <TierList>[createTestTierList(name: 'Tiers')],
        );

        await tester.longPress(find.text('Tiers'));
        await tester.pumpAndSettle();

        expect(find.byType(PopupMenuItem<String>), findsWidgets);
      });
    });
  });
}
