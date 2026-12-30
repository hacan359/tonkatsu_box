import 'dart:async';

import 'package:core/models/collection.dart';
import 'package:core/models/collection_list_sort_mode.dart';
import 'package:core/models/cover_info.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tonkatsu_box/core/database/database_service.dart';
import 'package:tonkatsu_box/data/repositories/collection_repository.dart';
import 'package:tonkatsu_box/features/collections/providers/collections_provider.dart';
import 'package:tonkatsu_box/features/collections/screens/home_screen.dart';
import 'package:tonkatsu_box/features/collections/widgets/collection_card.dart';
import 'package:tonkatsu_box/features/collections/widgets/collection_list_tile.dart';
import 'package:tonkatsu_box/features/settings/providers/settings_provider.dart';
import 'package:tonkatsu_box/l10n/app_localizations.dart';
import 'package:tonkatsu_box/shared/constants/localization_delegates.dart';
import 'package:tonkatsu_box/shared/widgets/shimmer_loading.dart';

import '../../../helpers/test_helpers.dart';

class TestCollectionListViewModeNotifier
    extends CollectionListViewModeNotifier {
  TestCollectionListViewModeNotifier(this._initial);
  final bool _initial;

  @override
  bool build() => _initial;

  @override
  Future<void> toggle() async {
    state = !state;
  }
}

class TestCollectionListSortNotifier extends CollectionListSortNotifier {
  TestCollectionListSortNotifier(this._mode);
  final CollectionListSortMode _mode;

  @override
  CollectionListSortMode build() => _mode;

  @override
  Future<void> setSortMode(CollectionListSortMode mode) async {
    state = mode;
  }
}

class TestCollectionListSortDescNotifier extends CollectionListSortDescNotifier {
  TestCollectionListSortDescNotifier(this._desc);
  final bool _desc;

  @override
  bool build() => _desc;

  @override
  Future<void> toggle() async {
    state = !state;
  }
}

void main() {
  group('HomeScreen', () {
    late SharedPreferences prefs;
    late MockCollectionRepository mockRepo;
    late MockDatabaseService mockDb;
    late MockGameDao mockGameDao;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      prefs = await SharedPreferences.getInstance();
      mockRepo = MockCollectionRepository();
      mockDb = MockDatabaseService();
      mockGameDao = MockGameDao();
      when(() => mockDb.gameDao).thenReturn(mockGameDao);
      when(() => mockGameDao.getPlatformCount()).thenAnswer((_) async => 0);
    });

    Widget createWidget({
      List<Collection> collections = const <Collection>[],
      bool isGridView = true,
      CollectionListSortMode sortMode = CollectionListSortMode.createdDate,
      bool sortDesc = false,
    }) {
      when(() => mockRepo.getAll()).thenAnswer((_) async => collections);
      when(() => mockRepo.getStats(any())).thenAnswer(
        (_) async => const CollectionStats(
          total: 5,
          completed: 2,
          inProgress: 1,
          notStarted: 1,
          dropped: 0,
          planned: 1,
        ),
      );
      when(() => mockRepo.getUncategorizedCount())
          .thenAnswer((_) async => 0);

      when(() => mockDb.getCollectionCovers(any(), limit: any(named: 'limit')))
          .thenAnswer((_) async => <CoverInfo>[]);

      return ProviderScope(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
          collectionRepositoryProvider.overrideWithValue(mockRepo),
          databaseServiceProvider.overrideWithValue(mockDb),
          collectionListViewModeProvider
              .overrideWith(() => TestCollectionListViewModeNotifier(isGridView)),
          collectionListSortProvider
              .overrideWith(() => TestCollectionListSortNotifier(sortMode)),
          collectionListSortDescProvider
              .overrideWith(() => TestCollectionListSortDescNotifier(sortDesc)),
        ],
        child: const MaterialApp(
          localizationsDelegates: kAppLocalizationsDelegates,
          supportedLocales: S.supportedLocales,
          home: Scaffold(body: HomeScreen()),
        ),
      );
    }

    testWidgets('should show shimmer while loading',
        (WidgetTester tester) async {
      // Completer never completes: simulate indefinite loading.
      final Completer<List<Collection>> completer =
          Completer<List<Collection>>();
      when(() => mockRepo.getAll())
          .thenAnswer((_) => completer.future);

      await tester.pumpWidget(ProviderScope(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
          collectionRepositoryProvider.overrideWithValue(mockRepo),
          databaseServiceProvider.overrideWithValue(mockDb),
          collectionListViewModeProvider
              .overrideWith(() => TestCollectionListViewModeNotifier(true)),
          collectionListSortProvider
              .overrideWith(() => TestCollectionListSortNotifier(
                    CollectionListSortMode.createdDate,
                  )),
          collectionListSortDescProvider
              .overrideWith(() => TestCollectionListSortDescNotifier(false)),
        ],
        child: const MaterialApp(
          localizationsDelegates: kAppLocalizationsDelegates,
          supportedLocales: S.supportedLocales,
          home: Scaffold(body: HomeScreen()),
        ),
      ));
      await tester.pump();

      expect(find.byType(ShimmerListTile), findsWidgets);
    });

    testWidgets('should show пустое состояние когда нет коллекций',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidget());
      await tester.pump();
      await tester.pump();

      expect(find.text('No Collections Yet'), findsOneWidget);
    });

    testWidgets('should show коллекцию как CollectionCard',
        (WidgetTester tester) async {
      final List<Collection> collections = <Collection>[
        Collection(
          id: 1,
          name: 'Test Collection',
          author: 'User',
          type: CollectionType.own,
          createdAt: DateTime.now(),
        ),
      ];

      await tester.pumpWidget(createWidget(collections: collections));
      await tester.pump();
      await tester.pump();
      await tester.pump();

      expect(find.text('Test Collection'), findsOneWidget);
      expect(find.byType(CollectionCard), findsOneWidget);
    });

    testWidgets('should show все коллекции в едином гриде',
        (WidgetTester tester) async {
      final List<Collection> collections = <Collection>[
        Collection(
          id: 1,
          name: 'Own Collection',
          author: 'User',
          type: CollectionType.own,
          createdAt: DateTime.now(),
        ),
        Collection(
          id: 2,
          name: 'Imported Collection',
          author: 'Other',
          type: CollectionType.imported,
          createdAt: DateTime.now(),
        ),
      ];

      await tester.pumpWidget(createWidget(collections: collections));
      await tester.pump();
      await tester.pump();

      expect(find.byType(CollectionCard), findsNWidgets(2));
      expect(find.text('Imported Collection'), findsOneWidget);
    });

    testWidgets('should show все 5 коллекций как CollectionCard',
        (WidgetTester tester) async {
      final List<Collection> collections = List<Collection>.generate(
        5,
        (int i) => Collection(
          id: i + 1,
          name: 'Collection ${i + 1}',
          author: 'User',
          type: CollectionType.own,
          createdAt: DateTime.now(),
        ),
      );

      await tester.pumpWidget(createWidget(collections: collections));
      await tester.pump();
      await tester.pump();

      expect(find.byType(CollectionCard), findsNWidgets(5));
    });

    testWidgets('should show GridView по умолчанию',
        (WidgetTester tester) async {
      final List<Collection> collections = <Collection>[
        Collection(
          id: 1,
          name: 'Collection 1',
          author: 'User',
          type: CollectionType.own,
          createdAt: DateTime.now(),
        ),
      ];

      await tester.pumpWidget(createWidget(collections: collections));
      await tester.pump();
      await tester.pump();

      expect(find.byType(GridView), findsOneWidget);
    });

    group('режим отображения grid/list', () {
      testWidgets('should show GridView в grid режиме',
          (WidgetTester tester) async {
        final List<Collection> collections = <Collection>[
          Collection(
            id: 1,
            name: 'Test Collection',
            author: 'User',
            type: CollectionType.own,
            createdAt: DateTime.now(),
          ),
        ];

        await tester.pumpWidget(
          createWidget(collections: collections, isGridView: true),
        );
        await tester.pump();
        await tester.pump();

        expect(find.byType(GridView), findsOneWidget);
        expect(find.byType(CollectionCard), findsOneWidget);
      });

      testWidgets('should show ListView в list режиме',
          (WidgetTester tester) async {
        final List<Collection> collections = <Collection>[
          Collection(
            id: 1,
            name: 'Test Collection',
            author: 'User',
            type: CollectionType.own,
            createdAt: DateTime.now(),
          ),
        ];

        await tester.pumpWidget(
          createWidget(collections: collections, isGridView: false),
        );
        await tester.pump();
        await tester.pump();

        expect(find.byType(ListView), findsOneWidget);
        expect(find.byType(CollectionListTile), findsOneWidget);
      });
    });

    group('сортировка', () {
      testWidgets('должен сортировать по алфавиту',
          (WidgetTester tester) async {
        final List<Collection> collections = <Collection>[
          Collection(
            id: 1,
            name: 'Zebra',
            author: 'User',
            type: CollectionType.own,
            createdAt: DateTime(2024),
          ),
          Collection(
            id: 2,
            name: 'Alpha',
            author: 'User',
            type: CollectionType.own,
            createdAt: DateTime(2025),
          ),
        ];

        await tester.pumpWidget(
          createWidget(
            collections: collections,
            sortMode: CollectionListSortMode.alphabetical,
            sortDesc: false,
          ),
        );
        await tester.pump();
        await tester.pump();

        final List<CollectionCard> cards = tester
            .widgetList<CollectionCard>(find.byType(CollectionCard))
            .toList();
        expect(cards[0].collection.name, 'Alpha');
        expect(cards[1].collection.name, 'Zebra');
      });

      testWidgets('sortDesc=false → новые первыми (New, Old)',
          (WidgetTester tester) async {
        final List<Collection> collections = <Collection>[
          Collection(
            id: 1,
            name: 'Old',
            author: 'User',
            type: CollectionType.own,
            createdAt: DateTime(2020),
          ),
          Collection(
            id: 2,
            name: 'New',
            author: 'User',
            type: CollectionType.own,
            createdAt: DateTime(2025),
          ),
        ];

        await tester.pumpWidget(
          createWidget(
            collections: collections,
            sortMode: CollectionListSortMode.createdDate,
            sortDesc: false,
          ),
        );
        await tester.pump();
        await tester.pump();

        final List<CollectionCard> cards = tester
            .widgetList<CollectionCard>(find.byType(CollectionCard))
            .toList();
        expect(cards[0].collection.name, 'New');
        expect(cards[1].collection.name, 'Old');
      });

      testWidgets('sortDesc=true → старые первыми (Old, New)',
          (WidgetTester tester) async {
        final List<Collection> collections = <Collection>[
          Collection(
            id: 1,
            name: 'Old',
            author: 'User',
            type: CollectionType.own,
            createdAt: DateTime(2020),
          ),
          Collection(
            id: 2,
            name: 'New',
            author: 'User',
            type: CollectionType.own,
            createdAt: DateTime(2025),
          ),
        ];

        await tester.pumpWidget(
          createWidget(
            collections: collections,
            sortMode: CollectionListSortMode.createdDate,
            sortDesc: true,
          ),
        );
        await tester.pump();
        await tester.pump();
        await tester.pump();
        await tester.pump();

        final List<CollectionCard> cards = tester
            .widgetList<CollectionCard>(find.byType(CollectionCard))
            .toList();
        expect(cards[0].collection.name, 'Old');
        expect(cards[1].collection.name, 'New');
      });
    });

    group('диалог сортировки', () {
      // createdDate desc=false → newest first, so the initial order is
      // Zebra(2025), Alpha(2024); alphabetical asc flips it to Alpha, Zebra.
      final List<Collection> collections = <Collection>[
        Collection(
          id: 1,
          name: 'Zebra',
          author: 'User',
          type: CollectionType.own,
          createdAt: DateTime(2025),
        ),
        Collection(
          id: 2,
          name: 'Alpha',
          author: 'User',
          type: CollectionType.own,
          createdAt: DateTime(2024),
        ),
      ];

      Future<void> openSortDialog(WidgetTester tester) async {
        await tester.tap(find.byIcon(Icons.more_vert));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.text('Sort'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      }

      testWidgets('should show both sort modes when sort item tapped',
          (WidgetTester tester) async {
        await tester.pumpWidget(createWidget(collections: collections));
        await tester.pump();
        await tester.pump();
        await tester.pump();

        await openSortDialog(tester);

        expect(find.text('Date Created'), findsOneWidget);
        expect(find.text('Name'), findsOneWidget);
        expect(find.text('Apply'), findsOneWidget);
      });

      testWidgets('should re-sort by name when picked and applied',
          (WidgetTester tester) async {
        await tester.pumpWidget(createWidget(collections: collections));
        await tester.pump();
        await tester.pump();
        await tester.pump();

        await openSortDialog(tester);
        await tester.tap(find.text('Name'));
        await tester.pump();
        await tester.tap(find.text('Apply'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump();

        final List<CollectionCard> cards = tester
            .widgetList<CollectionCard>(find.byType(CollectionCard))
            .toList();
        expect(cards[0].collection.name, 'Alpha');
        expect(cards[1].collection.name, 'Zebra');
      });

      testWidgets('should keep current sort when dialog cancelled',
          (WidgetTester tester) async {
        await tester.pumpWidget(createWidget(collections: collections));
        await tester.pump();
        await tester.pump();
        await tester.pump();

        await openSortDialog(tester);
        await tester.tap(find.text('Name'));
        await tester.pump();
        await tester.tap(find.text('Cancel'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        final List<CollectionCard> cards = tester
            .widgetList<CollectionCard>(find.byType(CollectionCard))
            .toList();
        expect(cards[0].collection.name, 'Zebra');
        expect(cards[1].collection.name, 'Alpha');
      });
    });

    testWidgets('should open the collection menu on a long press',
        (WidgetTester tester) async {
      final List<Collection> collections = <Collection>[
        Collection(
          id: 1,
          name: 'Test Collection',
          author: 'User',
          type: CollectionType.own,
          createdAt: DateTime.now(),
        ),
      ];
      await tester.pumpWidget(createWidget(collections: collections));
      await tester.pump();
      await tester.pump();
      await tester.pump();

      await tester.longPress(find.byType(CollectionCard));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(PopupMenuItem<String>), findsWidgets);
    });
  });
}
