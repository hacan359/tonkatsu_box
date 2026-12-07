import 'package:core/models/collection_item.dart';
import 'package:core/models/game.dart';
import 'package:core/models/item_mark.dart';
import 'package:core/models/item_status.dart';
import 'package:core/models/media_type.dart';
import 'package:core/models/movie.dart';
import 'package:core/models/platform.dart';
import 'package:core/models/tv_episode.dart';
import 'package:core/models/tv_season.dart';
import 'package:core/models/tv_show.dart';
import 'package:core/models/visual_novel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tonkatsu_box/core/api/tmdb_api.dart';
import 'package:tonkatsu_box/core/database/database_service.dart';
import 'package:tonkatsu_box/data/repositories/collection_repository.dart';
import 'package:tonkatsu_box/features/collections/screens/item_detail_screen.dart';
import 'package:tonkatsu_box/features/collections/widgets/item_detail/item_detail_app_bar.dart';
import 'package:tonkatsu_box/features/collections/widgets/status_list.dart';
import 'package:tonkatsu_box/features/settings/providers/settings_provider.dart';
import 'package:tonkatsu_box/l10n/app_localizations.dart';
import 'package:tonkatsu_box/shared/constants/localization_delegates.dart';
import 'package:tonkatsu_box/shared/navigation/frame_metrics.dart';
import 'package:tonkatsu_box/shared/widgets/glass_popup_menu.dart';
import 'package:tonkatsu_box/shared/widgets/media_detail/identity_header.dart';
import 'package:tonkatsu_box/shared/widgets/media_detail_view.dart';
import 'package:tonkatsu_box/shared/widgets/source_badge.dart';

import '../../../helpers/test_helpers.dart';

void main() {
  late MockCollectionRepository mockRepo;
  late MockDatabaseService mockDb;
  late MockTmdbApi mockTmdbApi;
  late SharedPreferences prefs;

  setUpAll(() {
    registerAllFallbacks();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    prefs = await SharedPreferences.getInstance();
    mockRepo = MockCollectionRepository();
    mockDb = MockDatabaseService();
    mockTmdbApi = MockTmdbApi();

    final MockTvShowDao mockTvShowDao = MockTvShowDao();
    when(() => mockDb.tvShowDao).thenReturn(mockTvShowDao);
    when(() => mockTvShowDao.getTvSeasonsByShowId(any(), any()))
        .thenAnswer((_) async => <TvSeason>[]);
    when(() => mockTvShowDao.getWatchedEpisodes(any(), any(), any()))
        .thenAnswer((_) async => <(int, int), DateTime?>{});
    when(() => mockTvShowDao.getEpisodesByShowId(any(), any()))
        .thenAnswer((_) async => <TvEpisode>[]);
    when(() => mockTvShowDao.getTvShowByTmdbId(any(),
        source: any(named: 'source'))).thenAnswer((_) async => null);
    final MockItemMarkDao mockItemMarkDao = MockItemMarkDao();
    when(() => mockDb.itemMarkDao).thenReturn(mockItemMarkDao);
    when(() => mockItemMarkDao.getMarksForItem(any()))
        .thenAnswer((_) async => <ItemMark>[]);
    final MockGameDao mockGameDao = MockGameDao();
    when(() => mockDb.gameDao).thenReturn(mockGameDao);
    when(() => mockGameDao.getPlatformCount())
        .thenAnswer((_) async => 0);
    final MockTrackerDao mockTrackerDao = MockTrackerDao();
    when(() => mockDb.trackerDao).thenReturn(mockTrackerDao);
    when(() => mockTrackerDao.getGameData(any(), any()))
        .thenAnswer((_) async => null);
    when(() => mockTmdbApi.getTvSeasons(any()))
        .thenAnswer((_) async => <TvSeason>[]);
  });

  Widget createTestWidget({
    required int? collectionId,
    required int itemId,
    required bool isEditable,
    required List<CollectionItem> items,
  }) {
    when(() => mockRepo.getItemsWithData(
          collectionId,
          mediaType: any(named: 'mediaType'),
        )).thenAnswer((_) async => items);

    return ProviderScope(
      overrides: <Override>[
        collectionRepositoryProvider.overrideWithValue(mockRepo),
        databaseServiceProvider.overrideWithValue(mockDb),
        tmdbApiProvider.overrideWithValue(mockTmdbApi),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: MaterialApp(
        localizationsDelegates: kAppLocalizationsDelegates,
        supportedLocales: S.supportedLocales,
        home: ItemDetailScreen(
          collectionId: collectionId,
          itemId: itemId,
          isEditable: isEditable,
        ),
      ),
    );
  }

  Future<void> openMenuAndTap(WidgetTester tester, String label) async {
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
  }

  group('ItemDetailScreen — Game', () {
    CollectionItem createGameItem({
      int id = 1,
      int? collectionId = 1,
      int externalId = 100,
      int? platformId = 18,
      ItemStatus status = ItemStatus.notStarted,
      String? authorComment,
      String? userComment,
      Game? game,
      Platform? platform,
    }) {
      return CollectionItem(
        id: id,
        collectionId: collectionId,
        mediaType: MediaType.game,
        externalId: externalId,
        platformId: platformId,
        status: status,
        addedAt: testDate,
        authorComment: authorComment,
        userComment: userComment,
        game: game,
        platform: platform,
      );
    }

    testWidgets('должен отображать платформу', (WidgetTester tester) async {
      const Game game = Game(id: 100, name: 'Test Game');
      const Platform platform = Platform(
        id: 18,
        name: 'Super Nintendo',
        abbreviation: 'SNES',
      );
      final CollectionItem item = createGameItem(
        game: game,
        platform: platform,
      );

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.text('SNES'), findsOneWidget);
    });

    testWidgets('должен отображать StatusChipRow с иконками статусов',
        (WidgetTester tester) async {
      const Game game = Game(id: 100, name: 'Test Game');
      const Platform platform = Platform(id: 18, name: 'SNES');
      final CollectionItem item = createGameItem(
        game: game,
        platform: platform,
        status: ItemStatus.inProgress,
      );

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    });

    testWidgets('должен отображать описание игры',
        (WidgetTester tester) async {
      const Game game = Game(
        id: 100,
        name: 'Test',
        summary: 'A group of adventurers travel through time.',
      );
      const Platform platform = Platform(id: 18, name: 'SNES');
      final CollectionItem item = createGameItem(
        game: game,
        platform: platform,
      );

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(
        find.text('A group of adventurers travel through time.'),
        findsOneWidget,
      );
    });

    testWidgets('должен отображать жанры', (WidgetTester tester) async {
      const Game game = Game(
        id: 100,
        name: 'Test',
        genres: <String>['RPG', 'Adventure'],
      );
      const Platform platform = Platform(id: 18, name: 'SNES');
      final CollectionItem item = createGameItem(
        game: game,
        platform: platform,
      );

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.text('RPG'), findsOneWidget);
      expect(find.text('Adventure'), findsOneWidget);
    });

    testWidgets('должен отображать год релиза', (WidgetTester tester) async {
      final Game game = Game(
        id: 100,
        name: 'Test',
        releaseDate: DateTime(1995),
      );
      const Platform platform = Platform(id: 18, name: 'SNES');
      final CollectionItem item = createGameItem(
        game: game,
        platform: platform,
      );

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.text('1995'), findsOneWidget);
    });

    testWidgets('должен отображать рейтинг', (WidgetTester tester) async {
      const Game game = Game(id: 100, name: 'Test', rating: 85.0);
      const Platform platform = Platform(id: 18, name: 'SNES');
      final CollectionItem item = createGameItem(
        game: game,
        platform: platform,
      );

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.text('8.5/10'), findsOneWidget);
    });

    testWidgets('should show Game not found для несуществующей игры',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 999,
        isEditable: true,
        items: <CollectionItem>[],
      ));
      await tester.pumpAndSettle();

      expect(find.text('Game not found'), findsOneWidget);
    });

    testWidgets('должен отображать SourceBadge IGDB',
        (WidgetTester tester) async {
      const Game game = Game(id: 100, name: 'Test Game');
      const Platform platform = Platform(id: 18, name: 'SNES');
      final CollectionItem item = createGameItem(
        game: game,
        platform: platform,
      );

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.byType(SourceBadge), findsOneWidget);
      expect(find.text('IGDB'), findsOneWidget);
    });

    group('Board toggle', () {
      testWidgets('should show Board toggle кнопку если collectionId != null',
          (WidgetTester tester) async {
        const Game game = Game(id: 100, name: 'Test Game');
        const Platform platform = Platform(id: 18, name: 'SNES');
        final CollectionItem item = createGameItem(
          game: game,
          platform: platform,
        );

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        // The toggle lives in the menu, not in the bar.
        expect(find.byIcon(Icons.dashboard_outlined), findsNothing);
        await tester.tap(find.byIcon(Icons.more_vert));
        await tester.pumpAndSettle();
        expect(find.text('Board (Ctrl+B)'), findsOneWidget);
        expect(find.byIcon(Icons.dashboard_outlined), findsOneWidget);
      });

      testWidgets('не should show Board toggle для uncategorized',
          (WidgetTester tester) async {
        const Game game = Game(id: 100, name: 'Test Game');
        const Platform platform = Platform(id: 18, name: 'SNES');
        final CollectionItem item = createGameItem(
          collectionId: null,
          game: game,
          platform: platform,
        );

        await tester.pumpWidget(createTestWidget(
          collectionId: null,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.more_vert));
        await tester.pumpAndSettle();
        expect(find.text('Board (Ctrl+B)'), findsNothing);
        expect(find.byIcon(Icons.dashboard_outlined), findsNothing);
      });

      testWidgets('read-only card keeps the board entry and nothing else',
          (WidgetTester tester) async {
        const Game game = Game(id: 100, name: 'Test Game');
        const Platform platform = Platform(id: 18, name: 'SNES');
        final CollectionItem item = createGameItem(
          game: game,
          platform: platform,
        );

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: false,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.more_vert));
        await tester.pumpAndSettle();
        expect(find.text('Board (Ctrl+B)'), findsOneWidget);
        expect(
          find.byType(GlassMenuRow<ItemDetailMenuAction>),
          findsOneWidget,
        );
      });

      testWidgets('должен начинать с detail view (не canvas)',
          (WidgetTester tester) async {
        const Game game = Game(id: 100, name: 'Test Game');
        const Platform platform = Platform(id: 18, name: 'SNES');
        final CollectionItem item = createGameItem(
          game: game,
          platform: platform,
          authorComment: 'Test author comment',
        );

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        expect(find.byType(StatusList), findsOneWidget);
      });
    });

    group('замок канваса', () {
      Future<void> pumpFrames(WidgetTester tester) async {
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump();
      }

      testWidgets('не should show замок на detail view',
          (WidgetTester tester) async {
        const Game game = Game(id: 100, name: 'Test Game');
        const Platform platform = Platform(id: 18, name: 'SNES');
        final CollectionItem item = createGameItem(
          game: game,
          platform: platform,
        );

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        expect(find.byTooltip('Lock board (Ctrl+L)'), findsNothing);
        expect(find.byTooltip('Unlock board (Ctrl+L)'), findsNothing);
      });

      testWidgets('should show замок на canvas view (editable)',
          (WidgetTester tester) async {
        const Game game = Game(id: 100, name: 'Test Game');
        const Platform platform = Platform(id: 18, name: 'SNES');
        final CollectionItem item = createGameItem(
          game: game,
          platform: platform,
        );

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        await openMenuAndTap(tester, 'Board (Ctrl+B)');
        await pumpFrames(tester);

        expect(find.byTooltip('Lock board (Ctrl+L)'), findsOneWidget);
        expect(find.byIcon(Icons.lock_open), findsOneWidget);
      });

      testWidgets('не should show замок когда isEditable = false',
          (WidgetTester tester) async {
        const Game game = Game(id: 100, name: 'Test Game');
        const Platform platform = Platform(id: 18, name: 'SNES');
        final CollectionItem item = createGameItem(
          game: game,
          platform: platform,
        );

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: false,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        await openMenuAndTap(tester, 'Board (Ctrl+B)');
        await pumpFrames(tester);

        expect(find.byTooltip('Lock board (Ctrl+L)'), findsNothing);
        expect(find.byTooltip('Unlock board (Ctrl+L)'), findsNothing);
      });

      testWidgets('должен переключать состояние замка',
          (WidgetTester tester) async {
        const Game game = Game(id: 100, name: 'Test Game');
        const Platform platform = Platform(id: 18, name: 'SNES');
        final CollectionItem item = createGameItem(
          game: game,
          platform: platform,
        );

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        await openMenuAndTap(tester, 'Board (Ctrl+B)');
        await pumpFrames(tester);

        await tester.tap(find.byTooltip('Lock board (Ctrl+L)'));
        await pumpFrames(tester);

        expect(find.byIcon(Icons.lock), findsOneWidget);
        expect(find.byTooltip('Unlock board (Ctrl+L)'), findsOneWidget);

        await tester.tap(find.byTooltip('Unlock board (Ctrl+L)'));
        await pumpFrames(tester);

        expect(find.byIcon(Icons.lock_open), findsOneWidget);
        expect(find.byTooltip('Lock board (Ctrl+L)'), findsOneWidget);
      });

      testWidgets('не should show замок для uncategorized',
          (WidgetTester tester) async {
        const Game game = Game(id: 100, name: 'Test Game');
        const Platform platform = Platform(id: 18, name: 'SNES');
        final CollectionItem item = createGameItem(
          collectionId: null,
          game: game,
          platform: platform,
        );

        await tester.pumpWidget(createTestWidget(
          collectionId: null,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        expect(find.byTooltip('Lock board (Ctrl+L)'), findsNothing);
        expect(find.byTooltip('Unlock board (Ctrl+L)'), findsNothing);
      });
    });
  });

  group('ItemDetailScreen — Movie', () {
    CollectionItem createMovieItem({
      int id = 1,
      int? collectionId = 1,
      int externalId = 550,
      ItemStatus status = ItemStatus.notStarted,
      String? authorComment,
      String? userComment,
      Movie? movie,
    }) {
      return CollectionItem(
        id: id,
        collectionId: collectionId,
        mediaType: MediaType.movie,
        externalId: externalId,
        status: status,
        addedAt: testDate,
        authorComment: authorComment,
        userComment: userComment,
        movie: movie,
      );
    }

    Movie createTestMovie({
      int tmdbId = 550,
      String title = 'Test Movie',
      String? overview,
      String? posterUrl,
      List<String>? genres,
      int? releaseYear,
      double? rating,
      int? runtime,
    }) {
      return Movie(
        tmdbId: tmdbId,
        title: title,
        overview: overview,
        posterUrl: posterUrl,
        genres: genres,
        releaseYear: releaseYear,
        rating: rating,
        runtime: runtime,
      );
    }

    testWidgets('should show Movie not found для несуществующего ID',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 999,
        isEditable: true,
        items: <CollectionItem>[],
      ));
      await tester.pumpAndSettle();

      expect(find.textContaining('not found'), findsOneWidget);
    });

    testWidgets('должен отображать "Movie" как тип медиа',
        (WidgetTester tester) async {
      final Movie movie = createTestMovie();
      final CollectionItem item = createMovieItem(movie: movie);

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.text('Movie'), findsOneWidget);
    });

    testWidgets('должен отображать SourceBadge TMDB',
        (WidgetTester tester) async {
      final Movie movie = createTestMovie();
      final CollectionItem item = createMovieItem(movie: movie);

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.byType(SourceBadge), findsOneWidget);
      expect(find.text('TMDB'), findsOneWidget);
    });

    group('Info chips', () {
      testWidgets('должен отображать год выпуска',
          (WidgetTester tester) async {
        final Movie movie = createTestMovie(releaseYear: 2010);
        final CollectionItem item = createMovieItem(movie: movie);

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        expect(find.text('2010'), findsOneWidget);
      });

      testWidgets('должен отображать runtime',
          (WidgetTester tester) async {
        final Movie movie = createTestMovie(runtime: 148);
        final CollectionItem item = createMovieItem(movie: movie);

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        expect(find.text('2h 28m'), findsOneWidget);
      });

      testWidgets('должен отображать runtime в формате Xh когда 0 минут',
          (WidgetTester tester) async {
        final Movie movie = createTestMovie(runtime: 120);
        final CollectionItem item = createMovieItem(movie: movie);

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        expect(find.text('2h'), findsOneWidget);
      });

      testWidgets('должен отображать runtime в формате Ym менее часа',
          (WidgetTester tester) async {
        final Movie movie = createTestMovie(runtime: 45);
        final CollectionItem item = createMovieItem(movie: movie);

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        expect(find.text('45m'), findsOneWidget);
      });

      testWidgets('должен отображать жанры',
          (WidgetTester tester) async {
        final Movie movie = createTestMovie(
          genres: <String>['Action', 'Sci-Fi', 'Thriller'],
        );
        final CollectionItem item = createMovieItem(movie: movie);

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        for (final String genre in <String>['Action', 'Sci-Fi', 'Thriller']) {
          expect(find.text(genre), findsOneWidget);
        }
      });

      testWidgets('должен отображать рейтинг',
          (WidgetTester tester) async {
        final Movie movie = createTestMovie(rating: 8.4);
        final CollectionItem item = createMovieItem(movie: movie);

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        expect(find.text('8.4/10'), findsOneWidget);
      });
    });

    group('Статус', () {
      testWidgets('StatusList использует MediaType.movie',
          (WidgetTester tester) async {
        final Movie movie = createTestMovie();
        final CollectionItem item = createMovieItem(movie: movie);

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        final StatusList list = tester.widget<StatusList>(
          find.byType(StatusList),
        );
        expect(list.mediaType, MediaType.movie);
      });

      testWidgets('should show иконку play для inProgress',
          (WidgetTester tester) async {
        final Movie movie = createTestMovie();
        final CollectionItem item = createMovieItem(
          movie: movie,
          status: ItemStatus.inProgress,
        );

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
      });
    });

    testWidgets('должен отображать описание фильма',
        (WidgetTester tester) async {
      final Movie movie = createTestMovie(
        overview: 'A thief who steals corporate secrets through dreams.',
      );
      final CollectionItem item = createMovieItem(movie: movie);

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(
        find.text('A thief who steals corporate secrets through dreams.'),
        findsOneWidget,
      );
    });

    testWidgets('не should show Board toggle для uncategorized',
        (WidgetTester tester) async {
      final Movie movie = createTestMovie();
      final CollectionItem item = createMovieItem(
        collectionId: null,
        movie: movie,
      );

      await tester.pumpWidget(createTestWidget(
        collectionId: null,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.dashboard_outlined), findsNothing);
    });
  });

  group('ItemDetailScreen — TvShow', () {
    CollectionItem createTvShowItem({
      int id = 1,
      int? collectionId = 1,
      int externalId = 200,
      ItemStatus status = ItemStatus.notStarted,
      String? authorComment,
      String? userComment,
      TvShow? tvShow,
    }) {
      return CollectionItem(
        id: id,
        collectionId: collectionId,
        mediaType: MediaType.tvShow,
        externalId: externalId,
        status: status,
        addedAt: testDate,
        authorComment: authorComment,
        userComment: userComment,
        tvShow: tvShow,
      );
    }

    TvShow createTestTvShow({
      int tmdbId = 200,
      String title = 'Test Show',
      String? posterUrl,
      String? overview,
      List<String>? genres,
      int? firstAirYear,
      int? totalSeasons,
      int? totalEpisodes,
      double? rating,
      String? status,
    }) {
      return TvShow(
        tmdbId: tmdbId,
        title: title,
        posterUrl: posterUrl,
        overview: overview,
        genres: genres,
        firstAirYear: firstAirYear,
        totalSeasons: totalSeasons,
        totalEpisodes: totalEpisodes,
        rating: rating,
        status: status,
      );
    }

    testWidgets('должен отображать тип медиа TV Show',
        (WidgetTester tester) async {
      final TvShow tvShow = createTestTvShow();
      final CollectionItem item = createTvShowItem(tvShow: tvShow);

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.text('TV Show'), findsOneWidget);
    });

    testWidgets('lends the title and year to the top bar on a wide screen',
        (WidgetTester tester) async {
      final TvShow tvShow = createTestTvShow(
        title: 'Wide Bar Show',
        firstAirYear: 2020,
      );
      final CollectionItem item = createTvShowItem(tvShow: tvShow);

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      final Finder barTitle = find.text('Wide Bar Show (2020)');
      expect(barTitle, findsOneWidget);
      expect(
        tester.getTopLeft(barTitle).dy,
        lessThan(kFrameTitleRowHeight),
      );
      expect(find.text('Wide Bar Show'), findsOneWidget);
    });

    testWidgets('lends the bare title when the year is unknown',
        (WidgetTester tester) async {
      final TvShow tvShow = createTestTvShow(title: 'Yearless Show');
      final CollectionItem item = createTvShowItem(tvShow: tvShow);

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.text('Yearless Show'), findsNWidgets(2));
    });

    testWidgets('shows the title above the cover at phone width',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final TvShow tvShow = createTestTvShow(title: 'Narrow Show');
      final CollectionItem item = createTvShowItem(tvShow: tvShow);

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      final Finder title = find.text('Narrow Show');
      expect(title, findsOneWidget);
      expect(
        tester.getTopLeft(title).dy,
        greaterThanOrEqualTo(kFrameTitleRowHeight),
      );
      // On the backing with the rest of the card, not floating above it.
      expect(
        find.ancestor(of: title, matching: find.byType(Material)).first,
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(title).dy,
        lessThan(tester.getTopLeft(find.byType(IdentityHeader)).dy),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('должен отображать SourceBadge TMDB',
        (WidgetTester tester) async {
      final TvShow tvShow = createTestTvShow();
      final CollectionItem item = createTvShowItem(tvShow: tvShow);

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.byType(SourceBadge), findsOneWidget);
      expect(find.text('TMDB'), findsOneWidget);
    });

    testWidgets('should show TV Show not found',
        (WidgetTester tester) async {
      final CollectionItem item = createTvShowItem(id: 2);

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 999,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.textContaining('not found'), findsOneWidget);
    });

    group('Info chips', () {
      testWidgets('должен отображать год', (WidgetTester tester) async {
        final TvShow tvShow = createTestTvShow(firstAirYear: 2008);
        final CollectionItem item = createTvShowItem(tvShow: tvShow);

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        expect(find.text('2008'), findsOneWidget);
      });

      testWidgets('должен отображать количество сезонов',
          (WidgetTester tester) async {
        final TvShow tvShow = createTestTvShow(totalSeasons: 5);
        final CollectionItem item = createTvShowItem(tvShow: tvShow);

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        expect(find.text('5 seasons'), findsOneWidget);
      });

      testWidgets('должен отображать количество эпизодов',
          (WidgetTester tester) async {
        final TvShow tvShow = createTestTvShow(totalEpisodes: 62);
        final CollectionItem item = createTvShowItem(tvShow: tvShow);

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        expect(find.text('62 ep'), findsOneWidget);
      });

      testWidgets('должен отображать жанры', (WidgetTester tester) async {
        final TvShow tvShow = createTestTvShow(
          genres: <String>['Drama', 'Crime', 'Thriller'],
        );
        final CollectionItem item = createTvShowItem(tvShow: tvShow);

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        for (final String genre in <String>['Drama', 'Crime', 'Thriller']) {
          expect(find.text(genre), findsOneWidget);
        }
      });

      testWidgets('должен отображать рейтинг',
          (WidgetTester tester) async {
        final TvShow tvShow = createTestTvShow(rating: 8.9);
        final CollectionItem item = createTvShowItem(tvShow: tvShow);

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        expect(find.text('8.9/10'), findsOneWidget);
      });
    });

    testWidgets('должен отображать placeholder когда tvShow null',
        (WidgetTester tester) async {
      final CollectionItem item = createTvShowItem(tvShow: null);

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.tv_outlined), findsWidgets);
    });

    testWidgets('should show MediaDetailView',
        (WidgetTester tester) async {
      final TvShow tvShow = createTestTvShow();
      final CollectionItem item = createTvShowItem(tvShow: tvShow);

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.byType(MediaDetailView), findsOneWidget);
    });
  });

  group('ItemDetailScreen — Animation', () {
    CollectionItem createAnimeItem({
      int id = 1,
      int? collectionId = 1,
      int externalId = 550,
      int? platformId = AnimationSource.movie,
      ItemStatus status = ItemStatus.notStarted,
      String? authorComment,
      String? userComment,
      Movie? movie,
      TvShow? tvShow,
    }) {
      return CollectionItem(
        id: id,
        collectionId: collectionId,
        mediaType: MediaType.animation,
        externalId: externalId,
        platformId: platformId,
        status: status,
        addedAt: testDate,
        authorComment: authorComment,
        userComment: userComment,
        movie: movie,
        tvShow: tvShow,
      );
    }

    Movie createTestMovie({
      int tmdbId = 550,
      String title = 'Test Anime Movie',
      String? overview,
      String? posterUrl,
      List<String>? genres,
      int? releaseYear,
      double? rating,
      int? runtime,
    }) {
      return Movie(
        tmdbId: tmdbId,
        title: title,
        overview: overview,
        posterUrl: posterUrl,
        genres: genres,
        releaseYear: releaseYear,
        rating: rating,
        runtime: runtime,
      );
    }

    TvShow createTestTvShow({
      int tmdbId = 200,
      String title = 'Test Anime Series',
      String? overview,
      String? posterUrl,
      List<String>? genres,
      int? firstAirYear,
      int? totalSeasons,
      int? totalEpisodes,
      double? rating,
      String? status,
    }) {
      return TvShow(
        tmdbId: tmdbId,
        title: title,
        overview: overview,
        posterUrl: posterUrl,
        genres: genres,
        firstAirYear: firstAirYear,
        totalSeasons: totalSeasons,
        totalEpisodes: totalEpisodes,
        rating: rating,
        status: status,
      );
    }

    group('заголовок', () {
      testWidgets('should show Animation not found',
          (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 999,
          isEditable: true,
          items: <CollectionItem>[],
        ));
        await tester.pumpAndSettle();

        expect(find.textContaining('not found'), findsOneWidget);
      });
    });

    group('тип медиа', () {
      testWidgets('должен отображать Animated Movie для movie source',
          (WidgetTester tester) async {
        final Movie movie = createTestMovie();
        final CollectionItem item = createAnimeItem(
          movie: movie,
          platformId: AnimationSource.movie,
        );

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        expect(find.text('Animated Movie'), findsOneWidget);
      });

      testWidgets('должен отображать Animated Series для tvShow source',
          (WidgetTester tester) async {
        final TvShow tvShow = createTestTvShow();
        final CollectionItem item = createAnimeItem(
          tvShow: tvShow,
          platformId: AnimationSource.tvShow,
        );

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        expect(find.text('Animated Series'), findsOneWidget);
      });
    });

    group('info chips (movie source)', () {
      testWidgets('должен отображать год выпуска',
          (WidgetTester tester) async {
        final Movie movie = createTestMovie(releaseYear: 2001);
        final CollectionItem item = createAnimeItem(
          movie: movie,
          platformId: AnimationSource.movie,
        );

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        expect(find.text('2001'), findsOneWidget);
      });

      testWidgets('должен отображать runtime',
          (WidgetTester tester) async {
        final Movie movie = createTestMovie(runtime: 125);
        final CollectionItem item = createAnimeItem(
          movie: movie,
          platformId: AnimationSource.movie,
        );

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        expect(find.text('2h 5m'), findsOneWidget);
      });

      testWidgets('должен отображать рейтинг',
          (WidgetTester tester) async {
        final Movie movie = createTestMovie(rating: 8.6);
        final CollectionItem item = createAnimeItem(
          movie: movie,
          platformId: AnimationSource.movie,
        );

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        expect(find.text('8.6/10'), findsOneWidget);
      });
    });

    group('info chips (tvShow source)', () {
      testWidgets('должен отображать год',
          (WidgetTester tester) async {
        final TvShow tvShow = createTestTvShow(firstAirYear: 2013);
        final CollectionItem item = createAnimeItem(
          tvShow: tvShow,
          platformId: AnimationSource.tvShow,
        );

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        expect(find.text('2013'), findsOneWidget);
      });

      testWidgets('должен отображать количество сезонов',
          (WidgetTester tester) async {
        final TvShow tvShow = createTestTvShow(totalSeasons: 4);
        final CollectionItem item = createAnimeItem(
          tvShow: tvShow,
          platformId: AnimationSource.tvShow,
        );

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        expect(find.text('4 seasons'), findsOneWidget);
      });
    });

    testWidgets('должен отображать SourceBadge TMDB',
        (WidgetTester tester) async {
      final Movie movie = createTestMovie();
      final CollectionItem item = createAnimeItem(
        movie: movie,
        platformId: AnimationSource.movie,
      );

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.byType(SourceBadge), findsOneWidget);
      expect(find.text('TMDB'), findsOneWidget);
    });

    testWidgets('должен отображать StatusList',
        (WidgetTester tester) async {
      final Movie movie = createTestMovie();
      final CollectionItem item = createAnimeItem(
        movie: movie,
        platformId: AnimationSource.movie,
        status: ItemStatus.inProgress,
      );

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.byType(StatusList), findsOneWidget);
    });

    testWidgets('не should show Board toggle для uncategorized',
        (WidgetTester tester) async {
      final Movie movie = createTestMovie();
      final CollectionItem item = createAnimeItem(
        collectionId: null,
        movie: movie,
        platformId: AnimationSource.movie,
      );

      await tester.pumpWidget(createTestWidget(
        collectionId: null,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.dashboard_outlined), findsNothing);
    });
  });

  group('ItemDetailScreen — Visual Novel', () {
    CollectionItem createVnItem({
      int id = 1,
      int? collectionId = 1,
      int externalId = 500,
      ItemStatus status = ItemStatus.notStarted,
      String? authorComment,
      String? userComment,
      VisualNovel? visualNovel,
    }) {
      return CollectionItem(
        id: id,
        collectionId: collectionId,
        mediaType: MediaType.visualNovel,
        externalId: externalId,
        status: status,
        addedAt: testDate,
        authorComment: authorComment,
        userComment: userComment,
        visualNovel: visualNovel,
      );
    }

    VisualNovel createTestVn({
      String id = 'v500',
      String title = 'Steins;Gate',
      String? altTitle,
      String? description,
      String? imageUrl,
      double? rating,
      int? voteCount,
      String? released,
      int? lengthMinutes,
      List<String>? tags,
      List<String>? developers,
    }) {
      return VisualNovel(
        id: id,
        title: title,
        altTitle: altTitle,
        description: description,
        imageUrl: imageUrl,
        rating: rating,
        voteCount: voteCount,
        released: released,
        lengthMinutes: lengthMinutes,
        tags: tags,
        developers: developers,
        externalUrl: 'https://vndb.org/$id',
      );
    }

    testWidgets('должен отображать тип Visual Novel',
        (WidgetTester tester) async {
      final VisualNovel vn = createTestVn();
      final CollectionItem item = createVnItem(visualNovel: vn);

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.text('Visual Novel'), findsOneWidget);
    });

    testWidgets('должен отображать SourceBadge VNDB',
        (WidgetTester tester) async {
      final VisualNovel vn = createTestVn();
      final CollectionItem item = createVnItem(visualNovel: vn);

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.byType(SourceBadge), findsOneWidget);
      expect(find.text('VNDB'), findsOneWidget);
    });

    testWidgets('should show Visual Novel not found',
        (WidgetTester tester) async {
      final CollectionItem item = createVnItem(id: 2);

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 999,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.textContaining('not found'), findsOneWidget);
    });

    testWidgets('не should show Recommendations для VN',
        (WidgetTester tester) async {
      final VisualNovel vn = createTestVn();
      final CollectionItem item = createVnItem(visualNovel: vn);

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.text('Recommendations'), findsNothing);
      expect(find.text('Reviews'), findsNothing);
    });

    testWidgets('должен отображать StatusList',
        (WidgetTester tester) async {
      final VisualNovel vn = createTestVn();
      final CollectionItem item = createVnItem(
        visualNovel: vn,
        status: ItemStatus.inProgress,
      );

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.byType(StatusList), findsOneWidget);
    });

    testWidgets('should show MediaDetailView',
        (WidgetTester tester) async {
      final VisualNovel vn = createTestVn();
      final CollectionItem item = createVnItem(visualNovel: vn);

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.byType(MediaDetailView), findsOneWidget);
    });

    testWidgets('должен отображать placeholder когда visualNovel null',
        (WidgetTester tester) async {
      final CollectionItem item = createVnItem(visualNovel: null);

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.menu_book), findsWidgets);
    });

    group('Info chips', () {
      testWidgets('должен отображать год выпуска',
          (WidgetTester tester) async {
        final VisualNovel vn = createTestVn(released: '2009-10-15');
        final CollectionItem item = createVnItem(visualNovel: vn);

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        expect(find.text('2009'), findsOneWidget);
      });

      testWidgets('должен отображать жанры (tags)',
          (WidgetTester tester) async {
        final VisualNovel vn = createTestVn(
          tags: <String>['Sci-fi', 'Romance', 'Drama'],
        );
        final CollectionItem item = createVnItem(visualNovel: vn);

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        for (final String tag in <String>['Sci-fi', 'Romance', 'Drama']) {
          expect(find.text(tag), findsOneWidget);
        }
      });

      testWidgets('должен отображать рейтинг',
          (WidgetTester tester) async {
        final VisualNovel vn = createTestVn(rating: 91.0);
        final CollectionItem item = createVnItem(visualNovel: vn);

        await tester.pumpWidget(createTestWidget(
          collectionId: 1,
          itemId: 1,
          isEditable: true,
          items: <CollectionItem>[item],
        ));
        await tester.pumpAndSettle();

        expect(find.text('9.1/10'), findsOneWidget);
      });
    });
  });

  group('ItemDetailScreen — Uncategorized Banner', () {
    CollectionItem createGameItem({
      int id = 1,
      int? collectionId,
      int externalId = 100,
      int? platformId = 18,
      ItemStatus status = ItemStatus.notStarted,
      Game? game,
      Platform? platform,
    }) {
      return CollectionItem(
        id: id,
        collectionId: collectionId,
        mediaType: MediaType.game,
        externalId: externalId,
        platformId: platformId,
        status: status,
        addedAt: DateTime(2024),
        game: game,
        platform: platform,
      );
    }

    CollectionItem createTvShowItem({
      int id = 1,
      int? collectionId,
      int externalId = 200,
      ItemStatus status = ItemStatus.notStarted,
      TvShow? tvShow,
    }) {
      return CollectionItem(
        id: id,
        collectionId: collectionId,
        mediaType: MediaType.tvShow,
        externalId: externalId,
        status: status,
        addedAt: DateTime(2024),
        tvShow: tvShow,
      );
    }

    Future<void> expandExtraSections(WidgetTester tester) async {
      await tester.pumpAndSettle();
    }

    testWidgets('should show баннер для uncategorized игры',
        (WidgetTester tester) async {
      const Game game = Game(id: 100, name: 'Test Game');
      const Platform platform = Platform(id: 18, name: 'SNES');
      final CollectionItem item = createGameItem(
        collectionId: null,
        game: game,
        platform: platform,
      );

      await tester.pumpWidget(createTestWidget(
        collectionId: null,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      await expandExtraSections(tester);

      expect(
        find.text(
          'Add to a collection to unlock Board and episode tracking',
        ),
        findsOneWidget,
      );
      expect(find.text('Add to Collection'), findsOneWidget);
    });

    testWidgets('не should show баннер для элемента в коллекции',
        (WidgetTester tester) async {
      const Game game = Game(id: 100, name: 'Test Game');
      const Platform platform = Platform(id: 18, name: 'SNES');
      final CollectionItem item = CollectionItem(
        id: 1,
        collectionId: 1,
        mediaType: MediaType.game,
        externalId: 100,
        platformId: 18,
        status: ItemStatus.notStarted,
        addedAt: DateTime(2024),
        game: game,
        platform: platform,
      );

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Add to a collection to unlock Board and episode tracking',
        ),
        findsNothing,
      );
    });

    testWidgets('should show текст сезонов для uncategorized сериала',
        (WidgetTester tester) async {
      const TvShow tvShow = TvShow(
        tmdbId: 200,
        title: 'Breaking Bad',
        totalSeasons: 5,
        totalEpisodes: 62,
      );
      final CollectionItem item = createTvShowItem(
        collectionId: null,
        tvShow: tvShow,
      );

      await tester.pumpWidget(createTestWidget(
        collectionId: null,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      await expandExtraSections(tester);

      expect(find.text('5 seasons \u2022 62 ep'), findsOneWidget);
    });

    testWidgets('не should show текст сезонов для uncategorized игры',
        (WidgetTester tester) async {
      const Game game = Game(id: 100, name: 'Test Game');
      const Platform platform = Platform(id: 18, name: 'SNES');
      final CollectionItem item = createGameItem(
        collectionId: null,
        game: game,
        platform: platform,
      );

      await tester.pumpWidget(createTestWidget(
        collectionId: null,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.text('5 seasons \u2022 62 ep'), findsNothing);
    });

    testWidgets(
        'should show только сезоны если эпизодов нет',
        (WidgetTester tester) async {
      const TvShow tvShow = TvShow(
        tmdbId: 200,
        title: 'Test Show',
        totalSeasons: 3,
      );
      final CollectionItem item = createTvShowItem(
        collectionId: null,
        tvShow: tvShow,
      );

      await tester.pumpWidget(createTestWidget(
        collectionId: null,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      await expandExtraSections(tester);

      expect(find.text('3 seasons'), findsWidgets);
    });

    testWidgets(
        'should show только эпизоды если сезонов нет',
        (WidgetTester tester) async {
      const TvShow tvShow = TvShow(
        tmdbId: 200,
        title: 'Test Show',
        totalEpisodes: 24,
      );
      final CollectionItem item = createTvShowItem(
        collectionId: null,
        tvShow: tvShow,
      );

      await tester.pumpWidget(createTestWidget(
        collectionId: null,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      await expandExtraSections(tester);

      expect(find.text('24 ep'), findsWidgets);
    });

    testWidgets(
        'не should show текст сезонов если seasons и episodes оба null',
        (WidgetTester tester) async {
      const TvShow tvShow = TvShow(
        tmdbId: 200,
        title: 'Test Show',
      );
      final CollectionItem item = createTvShowItem(
        collectionId: null,
        tvShow: tvShow,
      );

      await tester.pumpWidget(createTestWidget(
        collectionId: null,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      await expandExtraSections(tester);

      expect(find.text('0 seasons'), findsNothing);
      expect(find.text('0 ep'), findsNothing);
    });

    testWidgets(
        'should show баннер и текст сезонов для uncategorized анимации (tvShow source)',
        (WidgetTester tester) async {
      const TvShow tvShow = TvShow(
        tmdbId: 300,
        title: 'Attack on Titan',
        totalSeasons: 4,
        totalEpisodes: 87,
      );
      final CollectionItem item = CollectionItem(
        id: 1,
        collectionId: null,
        mediaType: MediaType.animation,
        externalId: 300,
        platformId: AnimationSource.tvShow,
        status: ItemStatus.notStarted,
        addedAt: DateTime(2024),
        tvShow: tvShow,
      );

      await tester.pumpWidget(createTestWidget(
        collectionId: null,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      await expandExtraSections(tester);

      expect(
        find.text(
          'Add to a collection to unlock Board and episode tracking',
        ),
        findsOneWidget,
      );
      expect(find.text('4 seasons \u2022 87 ep'), findsOneWidget);
    });

    testWidgets(
        'не should show текст сезонов для uncategorized анимации (movie source)',
        (WidgetTester tester) async {
      final CollectionItem item = CollectionItem(
        id: 1,
        collectionId: null,
        mediaType: MediaType.animation,
        externalId: 400,
        platformId: AnimationSource.movie,
        status: ItemStatus.notStarted,
        addedAt: DateTime(2024),
        movie: const Movie(tmdbId: 400, title: 'Spirited Away'),
      );

      await tester.pumpWidget(createTestWidget(
        collectionId: null,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      await expandExtraSections(tester);
      expect(
        find.text(
          'Add to a collection to unlock Board and episode tracking',
        ),
        findsOneWidget,
      );
      expect(find.text('4 seasons \u2022 87 ep'), findsNothing);
    });

    testWidgets(
        'не should show текст сезонов для сериала в коллекции',
        (WidgetTester tester) async {
      const TvShow tvShow = TvShow(
        tmdbId: 200,
        title: 'Breaking Bad',
        totalSeasons: 5,
        totalEpisodes: 62,
      );
      final CollectionItem item = CollectionItem(
        id: 1,
        collectionId: 1,
        mediaType: MediaType.tvShow,
        externalId: 200,
        status: ItemStatus.notStarted,
        addedAt: DateTime(2024),
        tvShow: tvShow,
      );

      await tester.pumpWidget(createTestWidget(
        collectionId: 1,
        itemId: 1,
        isEditable: true,
        items: <CollectionItem>[item],
      ));
      await tester.pumpAndSettle();

      expect(find.text('5 seasons \u2022 62 ep'), findsNothing);
    });
  });

  group('Autosave on back', () {
    testWidgets(
        'should save unsaved notes without exception when route is popped '
        'while editing', (WidgetTester tester) async {
      const Game game = Game(id: 100, name: 'Test Game');
      final CollectionItem item = CollectionItem(
        id: 1,
        collectionId: 1,
        mediaType: MediaType.game,
        externalId: 100,
        platformId: 18,
        status: ItemStatus.notStarted,
        addedAt: testDate,
        game: game,
        platform: const Platform(id: 18, name: 'SNES'),
      );
      when(() => mockRepo.getItemsWithData(
            1,
            mediaType: any(named: 'mediaType'),
          )).thenAnswer((_) async => <CollectionItem>[item]);
      when(() => mockRepo.updateItemUserComment(any(), any()))
          .thenAnswer((_) async {});
      // Comment edits now stamp last_activity_at via this method.
      when(() => mockRepo.updateItemActivityDates(
            any(),
            startedAt: any(named: 'startedAt'),
            completedAt: any(named: 'completedAt'),
            lastActivityAt: any(named: 'lastActivityAt'),
          )).thenAnswer((_) async {});

      await tester.pumpWidget(ProviderScope(
        overrides: <Override>[
          collectionRepositoryProvider.overrideWithValue(mockRepo),
          databaseServiceProvider.overrideWithValue(mockDb),
          tmdbApiProvider.overrideWithValue(mockTmdbApi),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          localizationsDelegates: kAppLocalizationsDelegates,
          supportedLocales: S.supportedLocales,
          home: Builder(
            builder: (BuildContext context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext _) => const ItemDetailScreen(
                        collectionId: 1,
                        itemId: 1,
                        isEditable: true,
                      ),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      // My Notes is the first edit icon (author's review is the last one).
      await tester.scrollUntilVisible(
        find.byIcon(Icons.edit).first,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      // "Visible" can mean the top edge, which sits under the floating bar.
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 80));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.edit).first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'unsaved note');
      await tester.pump();

      // Back without pressing the check mark.
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      verify(() => mockRepo.updateItemUserComment(1, 'unsaved note'))
          .called(1);
    });
  });
}
