import 'dart:math';

import 'package:core/models/collection_item.dart';
import 'package:core/models/media_type.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tonkatsu_box/data/repositories/collection_repository.dart';
import 'package:tonkatsu_box/features/collections/widgets/collection_table/cells/thumbnail_cell.dart';
import 'package:tonkatsu_box/features/new_year/new_year_fireworks.dart';
import 'package:tonkatsu_box/features/new_year/new_year_greeting.dart';

import '../../helpers/test_helpers.dart';

// The fireworks never settle: bursts keep launching until the route closes.
const Duration _midBurst = Duration(milliseconds: 1200);
const Duration _routeTransition = Duration(milliseconds: 400);

CollectionItem _withCover(int id) => createTestCollectionItem(
  id: id,
  mediaType: MediaType.game,
  game: createTestGame(id: 100 + id, name: 'Game $id', coverUrl: 'c$id.jpg'),
);

CollectionItem _coverless(int id) =>
    createTestCollectionItem(id: id, mediaType: MediaType.custom);

class _Launcher extends ConsumerWidget {
  const _Launcher();

  @override
  Widget build(BuildContext context, WidgetRef ref) => TextButton(
    onPressed: () => maybeShowNewYearGreeting(context, ref),
    child: const Text('launch'),
  );
}

void main() {
  setUpAll(registerAllFallbacks);

  group('isNewYearGreetingDue', () {
    Future<SharedPreferences> prefsWith(Map<String, Object> values) {
      SharedPreferences.setMockInitialValues(values);
      return SharedPreferences.getInstance();
    }

    test('should wait for the first day of 2027', () async {
      final SharedPreferences prefs = await prefsWith(<String, Object>{});
      expect(
        isNewYearGreetingDue(prefs, DateTime(2026, 12, 31, 23, 59)),
        isFalse,
      );
      expect(isNewYearGreetingDue(prefs, DateTime(2027)), isTrue);
      expect(isNewYearGreetingDue(prefs, DateTime(2027, 7, 15)), isTrue);
    });

    test('should treat a false flag like a missing one', () async {
      final SharedPreferences prefs = await prefsWith(<String, Object>{
        'new_year_2027_greeted': false,
      });
      expect(isNewYearGreetingDue(prefs, DateTime(2027, 1, 2)), isTrue);
    });

    test('should stay quiet once greeted', () async {
      final SharedPreferences prefs = await prefsWith(<String, Object>{
        'new_year_2027_greeted': true,
      });
      expect(isNewYearGreetingDue(prefs, DateTime(2027, 1, 2)), isFalse);
    });
  });

  group('newYearCovers', () {
    test('should keep every item with a cover and drop the rest', () {
      final List<CollectionItem> covers = newYearCovers(<CollectionItem>[
        for (int i = 1; i <= 30; i++) _withCover(i),
        for (int i = 100; i < 110; i++) _coverless(i),
      ], random: Random(1));
      expect(covers.map((CollectionItem i) => i.id).toSet(), <int>{
        for (int i = 1; i <= 30; i++) i,
      });
      expect(covers, hasLength(30));
    });

    test('should return nothing for a library without covers', () {
      expect(newYearCovers(const <CollectionItem>[]), isEmpty);
      expect(newYearCovers(<CollectionItem>[_coverless(1)]), isEmpty);
    });
  });

  group('NewYearFireworks', () {
    Future<void> pumpFireworks(
      WidgetTester tester,
      List<CollectionItem> covers,
    ) async {
      await tester.pumpApp(
        NewYearFireworks(covers: covers, random: Random(1)),
        settle: false,
      );
      await tester.pump(_midBurst);
    }

    Future<void> unmount(WidgetTester tester) =>
        tester.pumpWidget(const SizedBox.shrink());

    testWidgets('should throw covers from the library', (
      WidgetTester tester,
    ) async {
      await pumpFireworks(tester, <CollectionItem>[
        for (int i = 1; i <= 40; i++) _withCover(i),
      ]);
      expect(find.byType(ThumbnailCell), findsWidgets);
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });

    testWidgets('should reuse a short library across a burst', (
      WidgetTester tester,
    ) async {
      await pumpFireworks(tester, <CollectionItem>[_withCover(1)]);
      expect(
        find.byType(ThumbnailCell),
        findsAtLeastNWidgets(kNewYearCoversPerBurst),
      );
      await unmount(tester);
    });

    testWidgets('should still burst for a library without covers', (
      WidgetTester tester,
    ) async {
      await pumpFireworks(tester, const <CollectionItem>[]);
      expect(find.byType(ThumbnailCell), findsNothing);
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });

    testWidgets('should fit a phone screen', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await pumpFireworks(tester, <CollectionItem>[
        for (int i = 1; i <= 40; i++) _withCover(i),
      ]);
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  });

  group('maybeShowNewYearGreeting', () {
    late MockCollectionRepository repo;

    setUp(() {
      repo = MockCollectionRepository();
      when(() => repo.getAllItemsWithData(mediaType: any(named: 'mediaType')))
          .thenAnswer((_) async => <CollectionItem>[_withCover(1)]);
    });

    Future<void> pumpLauncher(WidgetTester tester, DateTime now) =>
        tester.pumpApp(
          const _Launcher(),
          wrapInScaffold: true,
          overrides: <Override>[
            collectionRepositoryProvider.overrideWithValue(repo),
            newYearClockProvider.overrideWithValue(() => now),
          ],
        );

    Future<void> launch(WidgetTester tester) async {
      await tester.tap(find.text('launch'));
      await tester.pump();
      await tester.pump(_routeTransition);
    }

    testWidgets('should greet once and close on tap', (
      WidgetTester tester,
    ) async {
      await pumpLauncher(tester, DateTime(2027, 1, 3));

      await launch(tester);
      expect(find.byType(NewYearFireworks), findsOneWidget);

      await tester.tapAt(const Offset(5, 5));
      await tester.pump();
      await tester.pump(_routeTransition);
      expect(find.byType(NewYearFireworks), findsNothing);

      await launch(tester);
      expect(find.byType(NewYearFireworks), findsNothing);
    });

    testWidgets('should stay quiet before 2027', (WidgetTester tester) async {
      await pumpLauncher(tester, DateTime(2026, 12, 31));

      await launch(tester);

      expect(find.byType(NewYearFireworks), findsNothing);
      verifyNever(
        () => repo.getAllItemsWithData(mediaType: any(named: 'mediaType')),
      );
    });

    testWidgets('should still greet when covers fail to load', (
      WidgetTester tester,
    ) async {
      when(() => repo.getAllItemsWithData(mediaType: any(named: 'mediaType')))
          .thenThrow(StateError('db'));
      await pumpLauncher(tester, DateTime(2027, 1, 3));

      await launch(tester);

      expect(find.byType(NewYearFireworks), findsOneWidget);
      expect(find.byType(ThumbnailCell), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}
