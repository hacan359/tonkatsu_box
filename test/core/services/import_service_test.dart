import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:core/database/dao/global_tag_dao.dart';
import 'package:core/models/canvas_connection.dart';
import 'package:core/models/canvas_item.dart';
import 'package:core/models/canvas_viewport.dart';
import 'package:core/models/collection.dart';
import 'package:core/models/collection_item.dart';
import 'package:core/models/custom_media.dart';
import 'package:core/models/data_source.dart';
import 'package:core/models/game.dart';
import 'package:core/models/item_mark.dart';
import 'package:core/models/media_type.dart';
import 'package:core/models/movie.dart';
import 'package:core/models/tag.dart';
import 'package:core/models/tier_list.dart';
import 'package:core/models/tv_show.dart';
import 'package:core/models/xcoll_file.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tonkatsu_box/core/api/igdb_api.dart';
import 'package:tonkatsu_box/core/api/tmdb_api.dart';
import 'package:tonkatsu_box/core/services/image_cache_service.dart';
import 'package:tonkatsu_box/core/services/import_service.dart';

import '../../helpers/test_helpers.dart';

void main() {
  setUpAll(() {
    registerAllFallbacks();
  });

  group('ImportResult', () {
    test('ImportResult.success should create успешный результат', () {
      final Collection collection = Collection(
        id: 1,
        name: 'Test',
        author: 'Author',
        type: CollectionType.imported,
        createdAt: testDate,
      );

      final ImportResult result = ImportResult.success(collection, 10);

      expect(result.success, isTrue);
      expect(result.collection, equals(collection));
      expect(result.itemsImported, equals(10));
      expect(result.itemsUpdated, equals(0));
      expect(result.error, isNull);
      expect(result.isCancelled, isFalse);
    });

    test('ImportResult.success should store updated count', () {
      final Collection collection = createTestCollection();

      final ImportResult result =
          ImportResult.success(collection, 5, updated: 3);

      expect(result.itemsImported, equals(5));
      expect(result.itemsUpdated, equals(3));
    });

    test('ImportResult.failure should create неуспешный результат', () {
      const ImportResult result = ImportResult.failure('Error occurred');

      expect(result.success, isFalse);
      expect(result.collection, isNull);
      expect(result.itemsImported, isNull);
      expect(result.error, equals('Error occurred'));
      expect(result.isCancelled, isFalse);
    });

    test('ImportResult.cancelled should create отменённый результат', () {
      const ImportResult result = ImportResult.cancelled();

      expect(result.success, isFalse);
      expect(result.collection, isNull);
      expect(result.itemsImported, isNull);
      expect(result.error, isNull);
      expect(result.isCancelled, isTrue);
    });
  });

  group('ImportProgress', () {
    test('progress должен вычисляться корректно', () {
      const ImportProgress progress = ImportProgress(
        stage: ImportStage.addingItems,
        current: 5,
        total: 10,
      );

      expect(progress.progress, equals(0.5));
    });

    test('progress должен быть 0 при total=0', () {
      const ImportProgress progress = ImportProgress(
        stage: ImportStage.reading,
        current: 0,
        total: 0,
      );

      expect(progress.progress, equals(0.0));
    });

    test('должен хранить message', () {
      const ImportProgress progress = ImportProgress(
        stage: ImportStage.fetchingGames,
        current: 2,
        total: 5,
        message: 'Fetching games...',
      );

      expect(progress.message, equals('Fetching games...'));
    });
  });

  group('ImportStage', () {
    test('должен иметь description для каждого этапа', () {
      for (final ImportStage stage in ImportStage.values) {
        expect(stage.description, isNotEmpty, reason: 'Stage $stage');
      }
    });

    test('должен иметь все новые v2 этапы', () {
      expect(ImportStage.values, contains(ImportStage.fetchingMovies));
      expect(ImportStage.values, contains(ImportStage.fetchingTvShows));
      expect(ImportStage.values, contains(ImportStage.cachingMedia));
      expect(ImportStage.values, contains(ImportStage.addingItems));
      expect(ImportStage.values, contains(ImportStage.importingCanvas));
      expect(ImportStage.values, contains(ImportStage.importingImages));
    });
  });

  group('ImportService', () {
    late ImportService sut;
    late MockCollectionRepository mockRepo;
    late MockIgdbApi mockApi;
    late MockTmdbApi mockTmdb;
    late MockDatabaseService mockDb;
    late MockGameDao mockGameDao;
    late MockMovieDao mockMovieDao;
    late MockTvShowDao mockTvShowDao;
    late MockCanvasRepository mockCanvas;

    setUp(() {
      mockRepo = MockCollectionRepository();
      mockApi = MockIgdbApi();
      mockTmdb = MockTmdbApi();
      mockDb = MockDatabaseService();
      mockGameDao = MockGameDao();
      when(() => mockDb.gameDao).thenReturn(mockGameDao);
      mockMovieDao = MockMovieDao();
      when(() => mockDb.movieDao).thenReturn(mockMovieDao);
      mockTvShowDao = MockTvShowDao();
      when(() => mockDb.tvShowDao).thenReturn(mockTvShowDao);
      mockCanvas = MockCanvasRepository();
      sut = ImportService(
        repository: mockRepo,
        igdbApi: mockApi,
        database: mockDb,
      );
    });

    group('parseFile', () {
      test('должен выбросить FormatException для v1 файла', () async {
        final Directory tempDir =
            Directory.systemTemp.createTempSync('xcoll_test');
        final File testFile = File('${tempDir.path}/test.xcoll');
        await testFile.writeAsString('''
{
  "version": 1,
  "name": "Test Collection",
  "author": "Author",
  "created": "2024-01-15T12:00:00.000Z",
  "games": [
    {"igdb_id": 100, "platform_id": 18}
  ]
}
''');

        try {
          await expectLater(
            () => sut.parseFile(testFile),
            throwsA(isA<FormatException>()),
          );
        } finally {
          await testFile.delete();
          await tempDir.delete();
        }
      });

      test('should parse валидный .xcoll файл (v2)', () async {
        final Directory tempDir =
            Directory.systemTemp.createTempSync('xcoll_test');
        final File testFile = File('${tempDir.path}/test.xcoll');
        await testFile.writeAsString('''
{
  "version": 2,
  "format": "light",
  "name": "V2 Collection",
  "author": "Author",
  "created": "2024-01-15T12:00:00.000Z",
  "items": [
    {"media_type": "game", "external_id": 100}
  ]
}
''');

        try {
          final XcollFile result = await sut.parseFile(testFile);

          expect(result.name, equals('V2 Collection'));
          expect(result.version, equals(2));
          expect(result.items.length, equals(1));
        } finally {
          await testFile.delete();
          await tempDir.delete();
        }
      });

      test('должен выбросить исключение если файл не существует', () async {
        final File nonExistentFile = File('/non/existent/file.xcoll');

        expect(
          () => sut.parseFile(nonExistentFile),
          throwsA(isA<FormatException>().having(
            (FormatException e) => e.message,
            'message',
            contains('does not exist'),
          )),
        );
      });

      test('должен выбросить исключение при невалидном JSON', () async {
        final Directory tempDir =
            Directory.systemTemp.createTempSync('xcoll_test');
        final File testFile = File('${tempDir.path}/invalid.xcoll');
        await testFile.writeAsString('not valid json');

        try {
          await expectLater(
            () => sut.parseFile(testFile),
            throwsA(isA<FormatException>()),
          );
        } finally {
          await testFile.delete();
          await tempDir.delete();
        }
      });
    });

    group('importFromXcoll (v2 light)', () {
      late ImportService sutV2;

      setUp(() {
        sutV2 = ImportService(
          repository: mockRepo,
          igdbApi: mockApi,
          tmdbApi: mockTmdb,
          database: mockDb,
          canvasRepository: mockCanvas,
        );
      });

      test('должен успешно импортировать v2 с играми', () async {
        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.light,
          name: 'V2 Games',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 100,
              'platform_id': 48,
              'comment': 'Great game',
            },
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 200,
            },
          ],
        );

        final Collection createdCollection = Collection(
          id: 10,
          name: 'V2 Games',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        const List<Game> fetchedGames = <Game>[
          Game(id: 100, name: 'Game 1'),
          Game(id: 200, name: 'Game 2'),
        ];

        when(() => mockApi.getGamesByIds(any()))
            .thenAnswer((_) async => fetchedGames);
        when(() => mockGameDao.upsertGame(any())).thenAnswer((_) async {});
        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 1);

        final ImportResult result = await sutV2.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        expect(result.itemsImported, equals(2));
        expect(result.collection?.name, equals('V2 Games'));

        verify(() => mockApi.getGamesByIds(<int>[100, 200])).called(1);
        verify(() => mockGameDao.upsertGame(any())).called(2);
        verify(() => mockRepo.addItem(
              collectionId: 10,
              mediaType: MediaType.game,
              externalId: 100,
              platformId: 48,
              authorComment: 'Great game',
              addedAt: any(named: 'addedAt'),
            )).called(1);
        verify(() => mockRepo.addItem(
              collectionId: 10,
              mediaType: MediaType.game,
              externalId: 200,
              platformId: null,
              authorComment: null,
              addedAt: any(named: 'addedAt'),
            )).called(1);
      });

      test('должен успешно импортировать v2 с фильмами', () async {
        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.light,
          name: 'V2 Movies',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'movie',
              'external_id': 550,
            },
          ],
        );

        final Collection createdCollection = Collection(
          id: 11,
          name: 'V2 Movies',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        const Movie fetchedMovie = Movie(tmdbId: 550, title: 'Fight Club');

        when(() => mockTmdb.getMovie(550))
            .thenAnswer((_) async => fetchedMovie);
        when(() => mockMovieDao.upsertMovies(any())).thenAnswer((_) async {});
        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 1);

        final ImportResult result = await sutV2.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        expect(result.itemsImported, equals(1));

        verify(() => mockTmdb.getMovie(550)).called(1);
        verify(() => mockMovieDao.upsertMovies(any())).called(1);
      });

      test('должен успешно импортировать v2 с сериалами', () async {
        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.light,
          name: 'V2 TV Shows',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'tv_show',
              'external_id': 1399,
              'current_season': 3,
              'current_episode': 5,
            },
          ],
        );

        final Collection createdCollection = Collection(
          id: 12,
          name: 'V2 TV Shows',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        const TvShow fetchedTvShow =
            TvShow(tmdbId: 1399, title: 'Breaking Bad');

        when(() => mockTmdb.getTvShow(1399))
            .thenAnswer((_) async => fetchedTvShow);
        when(() => mockTvShowDao.upsertTvShows(any())).thenAnswer((_) async {});
        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 1);

        final ImportResult result = await sutV2.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        expect(result.itemsImported, equals(1));

        verify(() => mockTmdb.getTvShow(1399)).called(1);
        verify(() => mockTvShowDao.upsertTvShows(any())).called(1);
      });

      test('должен импортировать смешанные типы медиа', () async {
        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.light,
          name: 'Mixed Collection',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 100,
            },
            <String, dynamic>{
              'media_type': 'movie',
              'external_id': 550,
            },
            <String, dynamic>{
              'media_type': 'tv_show',
              'external_id': 1399,
            },
          ],
        );

        final Collection createdCollection = Collection(
          id: 15,
          name: 'Mixed Collection',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        when(() => mockApi.getGamesByIds(any()))
            .thenAnswer((_) async => const <Game>[Game(id: 100, name: 'G1')]);
        when(() => mockTmdb.getMovie(550))
            .thenAnswer((_) async => const Movie(tmdbId: 550, title: 'M1'));
        when(() => mockTmdb.getTvShow(1399))
            .thenAnswer((_) async => const TvShow(tmdbId: 1399, title: 'T1'));
        when(() => mockGameDao.upsertGame(any())).thenAnswer((_) async {});
        when(() => mockMovieDao.upsertMovies(any())).thenAnswer((_) async {});
        when(() => mockTvShowDao.upsertTvShows(any())).thenAnswer((_) async {});
        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 1);

        final ImportResult result = await sutV2.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        expect(result.itemsImported, equals(3));

        verify(() => mockApi.getGamesByIds(<int>[100])).called(1);
        verify(() => mockTmdb.getMovie(550)).called(1);
        verify(() => mockTmdb.getTvShow(1399)).called(1);
      });

      test('should skip недоступные фильмы из TMDB', () async {
        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.light,
          name: 'TMDB Error',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'movie',
              'external_id': 550,
            },
            <String, dynamic>{
              'media_type': 'movie',
              'external_id': 999,
            },
          ],
        );

        final Collection createdCollection = Collection(
          id: 16,
          name: 'TMDB Error',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        when(() => mockTmdb.getMovie(550))
            .thenAnswer((_) async => const Movie(tmdbId: 550, title: 'M1'));
        when(() => mockTmdb.getMovie(999))
            .thenThrow(const TmdbApiException('Not found', statusCode: 404));
        when(() => mockMovieDao.upsertMovies(any())).thenAnswer((_) async {});
        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 1);

        final ImportResult result = await sutV2.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        expect(result.itemsImported, equals(2));
      });

      test('should skip недоступные сериалы из TMDB', () async {
        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.light,
          name: 'TV Error',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'tv_show',
              'external_id': 1399,
            },
          ],
        );

        final Collection createdCollection = Collection(
          id: 17,
          name: 'TV Error',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        when(() => mockTmdb.getTvShow(1399))
            .thenThrow(const TmdbApiException('Error'));
        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 1);

        final ImportResult result = await sutV2.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        expect(result.itemsImported, equals(1));
      });

      test('should return ошибку при сбое IGDB API в v2', () async {
        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.light,
          name: 'IGDB Error',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 100,
            },
          ],
        );

        when(() => mockApi.getGamesByIds(any()))
            .thenThrow(const IgdbApiException('API Error'));

        final ImportResult result = await sutV2.importFromXcoll(xcoll);

        expect(result.success, isFalse);
        expect(result.error, contains('Failed to fetch games from IGDB'));
      });

      test('должен импортировать v2 без TMDB API (tmdbApi = null)', () async {
        final ImportService sutNoTmdb = ImportService(
          repository: mockRepo,
          igdbApi: mockApi,
          database: mockDb,
        );

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.light,
          name: 'No TMDB',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'movie',
              'external_id': 550,
            },
          ],
        );

        final Collection createdCollection = Collection(
          id: 20,
          name: 'No TMDB',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 1);

        final ImportResult result = await sutNoTmdb.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        expect(result.itemsImported, equals(1));
        verifyNever(() => mockTmdb.getMovie(any()));
      });

      test('должен импортировать пустую v2 коллекцию', () async {
        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.light,
          name: 'Empty V2',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[],
        );

        final Collection createdCollection = Collection(
          id: 21,
          name: 'Empty V2',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);

        final ImportResult result = await sutV2.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        expect(result.itemsImported, equals(0));
      });

      test('должен отслеживать прогресс v2', () async {
        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.light,
          name: 'Progress V2',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 100,
            },
            <String, dynamic>{
              'media_type': 'movie',
              'external_id': 550,
            },
          ],
        );

        final Collection createdCollection = Collection(
          id: 22,
          name: 'Progress V2',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        when(() => mockApi.getGamesByIds(any()))
            .thenAnswer((_) async => const <Game>[Game(id: 100, name: 'G1')]);
        when(() => mockTmdb.getMovie(550))
            .thenAnswer((_) async => const Movie(tmdbId: 550, title: 'M1'));
        when(() => mockGameDao.upsertGame(any())).thenAnswer((_) async {});
        when(() => mockMovieDao.upsertMovies(any())).thenAnswer((_) async {});
        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 1);

        final List<ImportStage> stages = <ImportStage>[];
        await sutV2.importFromXcoll(
          xcoll,
          onProgress: (ImportProgress progress) {
            stages.add(progress.stage);
          },
        );

        expect(stages, contains(ImportStage.fetchingGames));
        expect(stages, contains(ImportStage.fetchingMovies));
        expect(stages, contains(ImportStage.cachingMedia));
        expect(stages, contains(ImportStage.creatingCollection));
        expect(stages, contains(ImportStage.addingItems));
        expect(stages, contains(ImportStage.completed));
      });

      test('должен корректно считать дубликаты в v2', () async {
        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.light,
          name: 'V2 Dup',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 100,
            },
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 200,
            },
          ],
        );

        final Collection createdCollection = Collection(
          id: 23,
          name: 'V2 Dup',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        when(() => mockApi.getGamesByIds(any()))
            .thenAnswer((_) async => const <Game>[]);
        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);

        int callCount = 0;
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async {
          callCount++;
          return callCount == 1 ? 1 : null;
        });

        final ImportResult result = await sutV2.importFromXcoll(xcoll);

        expect(result.itemsImported, equals(1));
      });
    });

    group('importFromXcoll (v2 full с canvas)', () {
      late ImportService sutFull;

      setUp(() {
        sutFull = ImportService(
          repository: mockRepo,
          igdbApi: mockApi,
          tmdbApi: mockTmdb,
          database: mockDb,
          canvasRepository: mockCanvas,
        );
      });

      test('должен импортировать canvas с viewport', () async {
        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'Canvas Test',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[],
          canvas: const ExportCanvas(
            viewport: <String, dynamic>{
              'scale': 0.8,
              'offsetX': -100.0,
              'offsetY': -50.0,
            },
            items: <Map<String, dynamic>>[],
            connections: <Map<String, dynamic>>[],
          ),
        );

        final Collection createdCollection = Collection(
          id: 30,
          name: 'Canvas Test',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);
        when(() => mockCanvas.saveViewport(any())).thenAnswer((_) async {});

        final ImportResult result = await sutFull.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verify(() => mockCanvas.saveViewport(any())).called(1);
      });

      test('должен импортировать canvas items с ID-ремаппингом', () async {
        // created_at is a Unix timestamp in seconds (int).
        final int canvasTs = DateTime(2024, 3, 1).millisecondsSinceEpoch ~/ 1000;

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'Canvas Items',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[],
          canvas: ExportCanvas(
            items: <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 10,
                'type': 'game',
                'x': 100.0,
                'y': 200.0,
                'created_at': canvasTs,
              },
              <String, dynamic>{
                'id': 20,
                'type': 'note',
                'x': 300.0,
                'y': 400.0,
                'created_at': canvasTs,
              },
            ],
            connections: const <Map<String, dynamic>>[],
          ),
        );

        final Collection createdCollection = Collection(
          id: 31,
          name: 'Canvas Items',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);

        int nextId = 100;
        when(() => mockCanvas.createItem(any())).thenAnswer((Invocation inv) async {
          final CanvasItem inputItem =
              inv.positionalArguments[0] as CanvasItem;
          nextId++;
          return inputItem.copyWith(id: nextId);
        });

        final ImportResult result = await sutFull.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verify(() => mockCanvas.createItem(any())).called(2);
      });

      test('должен импортировать connections с ID-ремаппингом', () async {
        final int canvasTs = DateTime(2024, 3, 1).millisecondsSinceEpoch ~/ 1000;

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'Canvas Connections',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[],
          canvas: ExportCanvas(
            items: <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 10,
                'type': 'game',
                'x': 100.0,
                'y': 200.0,
                'created_at': canvasTs,
              },
              <String, dynamic>{
                'id': 20,
                'type': 'note',
                'x': 300.0,
                'y': 400.0,
                'created_at': canvasTs,
              },
            ],
            connections: <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 1,
                'from_item_id': 10,
                'to_item_id': 20,
                'created_at': canvasTs,
              },
            ],
          ),
        );

        final Collection createdCollection = Collection(
          id: 32,
          name: 'Canvas Connections',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);

        final Map<int, int> exportToNewId = <int, int>{};
        int nextItemId = 100;
        when(() => mockCanvas.createItem(any())).thenAnswer((Invocation inv) async {
          final CanvasItem inputItem =
              inv.positionalArguments[0] as CanvasItem;
          nextItemId++;
          // Disambiguate export IDs by x coord (set up uniquely in items above).
          if (inputItem.x == 100.0) {
            exportToNewId[10] = nextItemId;
          } else {
            exportToNewId[20] = nextItemId;
          }
          return inputItem.copyWith(id: nextItemId);
        });

        when(() => mockCanvas.createConnection(any()))
            .thenAnswer((Invocation inv) async {
          final CanvasConnection inputConn =
              inv.positionalArguments[0] as CanvasConnection;
          return inputConn.copyWith(id: 1);
        });

        final ImportResult result = await sutFull.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verify(() => mockCanvas.createItem(any())).called(2);

        final CanvasConnection captured = verify(
          () => mockCanvas.createConnection(captureAny()),
        ).captured.first as CanvasConnection;

        expect(captured.fromItemId, equals(exportToNewId[10]));
        expect(captured.toItemId, equals(exportToNewId[20]));
        // Reset id so DB autoincrement assigns a fresh one.
        expect(captured.id, equals(0));
      });

      test('should skip connections с неремаппленными ID', () async {
        final int canvasTs = DateTime(2024, 3, 1).millisecondsSinceEpoch ~/ 1000;

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'Skip Connection',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[],
          canvas: ExportCanvas(
            items: <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 10,
                'type': 'game',
                'x': 100.0,
                'y': 200.0,
                'created_at': canvasTs,
              },
            ],
            connections: <Map<String, dynamic>>[
              // to_item_id 999 has no matching item; connection should be skipped.
              <String, dynamic>{
                'id': 1,
                'from_item_id': 10,
                'to_item_id': 999,
                'created_at': canvasTs,
              },
            ],
          ),
        );

        final Collection createdCollection = Collection(
          id: 33,
          name: 'Skip Connection',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);

        when(() => mockCanvas.createItem(any())).thenAnswer((Invocation inv) async {
          final CanvasItem inputItem =
              inv.positionalArguments[0] as CanvasItem;
          return inputItem.copyWith(id: 101);
        });

        final ImportResult result = await sutFull.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verifyNever(() => mockCanvas.createConnection(any()));
      });

      test('должен не импортировать canvas если canvas == null', () async {
        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'No Canvas',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[],
          canvas: null,
        );

        final Collection createdCollection = Collection(
          id: 34,
          name: 'No Canvas',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);

        final ImportResult result = await sutFull.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verifyNever(() => mockCanvas.saveViewport(any()));
        verifyNever(() => mockCanvas.createItem(any()));
        verifyNever(() => mockCanvas.createConnection(any()));
      });

      test('должен не импортировать canvas в light mode', () async {
        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.light,
          name: 'Light No Canvas',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[],
          canvas: const ExportCanvas(
            viewport: <String, dynamic>{
              'scale': 1.0,
              'offsetX': 0.0,
              'offsetY': 0.0,
            },
          ),
        );

        final Collection createdCollection = Collection(
          id: 35,
          name: 'Light No Canvas',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);

        final ImportResult result = await sutFull.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verifyNever(() => mockCanvas.saveViewport(any()));
        verifyNever(() => mockCanvas.createItem(any()));
      });

      test('должен отслеживать прогресс canvas импорта', () async {
        final int canvasTs = DateTime(2024, 3, 1).millisecondsSinceEpoch ~/ 1000;

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'Canvas Progress',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[],
          canvas: ExportCanvas(
            viewport: const <String, dynamic>{
              'scale': 1.0,
              'offsetX': 0.0,
              'offsetY': 0.0,
            },
            items: <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 1,
                'type': 'game',
                'x': 0.0,
                'y': 0.0,
                'created_at': canvasTs,
              },
            ],
            connections: const <Map<String, dynamic>>[],
          ),
        );

        final Collection createdCollection = Collection(
          id: 36,
          name: 'Canvas Progress',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);
        when(() => mockCanvas.saveViewport(any())).thenAnswer((_) async {});
        when(() => mockCanvas.createItem(any())).thenAnswer((Invocation inv) async {
          final CanvasItem inputItem =
              inv.positionalArguments[0] as CanvasItem;
          return inputItem.copyWith(id: 1);
        });

        final List<ImportStage> stages = <ImportStage>[];
        await sutFull.importFromXcoll(
          xcoll,
          onProgress: (ImportProgress progress) {
            stages.add(progress.stage);
          },
        );

        expect(stages, contains(ImportStage.importingCanvas));
        expect(stages, contains(ImportStage.completed));
      });

      test('должен импортировать per-item canvas viewport', () async {
        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'Per-Item Viewport',
          author: 'Author',
          created: testDate,
          items: <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 100,
              '_canvas': <String, dynamic>{
                'viewport': <String, dynamic>{
                  'scale': 0.5,
                  'offsetX': -200.0,
                  'offsetY': -100.0,
                },
                'items': <Map<String, dynamic>>[],
                'connections': <Map<String, dynamic>>[],
              },
            },
          ],
        );

        final Collection createdCollection = Collection(
          id: 40,
          name: 'Per-Item Viewport',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        const List<Game> fetchedGames = <Game>[
          Game(id: 100, name: 'Game 1'),
        ];

        when(() => mockApi.getGamesByIds(any()))
            .thenAnswer((_) async => fetchedGames);
        when(() => mockGameDao.upsertGame(any())).thenAnswer((_) async {});
        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 50);
        when(() => mockCanvas.saveGameCanvasViewport(any(), any()))
            .thenAnswer((_) async {});

        final ImportResult result = await sutFull.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        expect(result.itemsImported, equals(1));

        final List<dynamic> captured = verify(
          () => mockCanvas.saveGameCanvasViewport(captureAny(), captureAny()),
        ).captured;

        expect(captured[0], equals(50));
        final CanvasViewport savedViewport = captured[1] as CanvasViewport;
        expect(savedViewport.scale, equals(0.5));
        expect(savedViewport.offsetX, equals(-200.0));
        expect(savedViewport.offsetY, equals(-100.0));
      });

      test('должен импортировать per-item canvas items с ID-ремаппингом',
          () async {
        final int canvasTs = DateTime(2024, 3, 1).millisecondsSinceEpoch ~/ 1000;

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'Per-Item Canvas Items',
          author: 'Author',
          created: testDate,
          items: <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 100,
              '_canvas': <String, dynamic>{
                'items': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'id': 5,
                    'type': 'image',
                    'x': 100.0,
                    'y': 200.0,
                    'created_at': canvasTs,
                    'data': <String, dynamic>{
                      'base64': 'iVBORw0KGgo=',
                      'mimeType': 'image/png',
                    },
                  },
                  <String, dynamic>{
                    'id': 6,
                    'type': 'text',
                    'x': 300.0,
                    'y': 400.0,
                    'created_at': canvasTs,
                    'data': <String, dynamic>{'text': 'My note'},
                  },
                ],
                'connections': <Map<String, dynamic>>[],
              },
            },
          ],
        );

        final Collection createdCollection = Collection(
          id: 41,
          name: 'Per-Item Canvas Items',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        const List<Game> fetchedGames = <Game>[
          Game(id: 100, name: 'Game 1'),
        ];

        when(() => mockApi.getGamesByIds(any()))
            .thenAnswer((_) async => fetchedGames);
        when(() => mockGameDao.upsertGame(any())).thenAnswer((_) async {});
        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 51);

        int nextCanvasId = 200;
        when(() => mockCanvas.createItem(any())).thenAnswer((Invocation inv) async {
          final CanvasItem inputItem =
              inv.positionalArguments[0] as CanvasItem;
          nextCanvasId++;
          return inputItem.copyWith(id: nextCanvasId);
        });

        final ImportResult result = await sutFull.importFromXcoll(xcoll);

        expect(result.success, isTrue);

        final List<dynamic> captured = verify(
          () => mockCanvas.createItem(captureAny()),
        ).captured;

        expect(captured.length, equals(2));
        final CanvasItem first = captured[0] as CanvasItem;
        final CanvasItem second = captured[1] as CanvasItem;

        expect(first.collectionItemId, equals(51));
        expect(first.id, equals(0));
        expect(first.itemType, equals(CanvasItemType.image));
        expect(first.collectionId, equals(41));
        expect(first.data, isNotNull);
        expect(first.data!['base64'], equals('iVBORw0KGgo='));

        expect(second.collectionItemId, equals(51));
        expect(second.id, equals(0));
        expect(second.itemType, equals(CanvasItemType.text));
      });

      test('должен импортировать per-item canvas connections с ID-ремаппингом',
          () async {
        final int canvasTs = DateTime(2024, 3, 1).millisecondsSinceEpoch ~/ 1000;

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'Per-Item Connections',
          author: 'Author',
          created: testDate,
          items: <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 100,
              '_canvas': <String, dynamic>{
                'items': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'id': 10,
                    'type': 'text',
                    'x': 100.0,
                    'y': 200.0,
                    'created_at': canvasTs,
                  },
                  <String, dynamic>{
                    'id': 20,
                    'type': 'image',
                    'x': 300.0,
                    'y': 400.0,
                    'created_at': canvasTs,
                  },
                ],
                'connections': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'id': 1,
                    'from_item_id': 10,
                    'to_item_id': 20,
                    'created_at': canvasTs,
                  },
                ],
              },
            },
          ],
        );

        final Collection createdCollection = Collection(
          id: 42,
          name: 'Per-Item Connections',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        const List<Game> fetchedGames = <Game>[
          Game(id: 100, name: 'Game 1'),
        ];

        when(() => mockApi.getGamesByIds(any()))
            .thenAnswer((_) async => fetchedGames);
        when(() => mockGameDao.upsertGame(any())).thenAnswer((_) async {});
        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 52);

        int nextId = 300;
        when(() => mockCanvas.createItem(any())).thenAnswer((Invocation inv) async {
          final CanvasItem inputItem =
              inv.positionalArguments[0] as CanvasItem;
          nextId++;
          return inputItem.copyWith(id: nextId);
        });

        when(() => mockCanvas.createConnection(any()))
            .thenAnswer((Invocation inv) async {
          final CanvasConnection inputConn =
              inv.positionalArguments[0] as CanvasConnection;
          return inputConn.copyWith(id: 1);
        });

        final ImportResult result = await sutFull.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verify(() => mockCanvas.createItem(any())).called(2);

        final CanvasConnection captured = verify(
          () => mockCanvas.createConnection(captureAny()),
        ).captured.first as CanvasConnection;

        expect(captured.fromItemId, equals(301));
        expect(captured.toItemId, equals(302));
        expect(captured.collectionItemId, equals(52));
        expect(captured.collectionId, equals(42));
        expect(captured.id, equals(0));
      });

      test('should skip per-item canvas when null _canvasRepository',
          () async {
        final ImportService sutNoCanvas = ImportService(
          repository: mockRepo,
          igdbApi: mockApi,
          tmdbApi: mockTmdb,
          database: mockDb,
        );

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'No Canvas Repo',
          author: 'Author',
          created: testDate,
          items: <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 100,
              '_canvas': <String, dynamic>{
                'viewport': <String, dynamic>{
                  'scale': 0.5,
                  'offsetX': 0.0,
                  'offsetY': 0.0,
                },
                'items': <Map<String, dynamic>>[],
                'connections': <Map<String, dynamic>>[],
              },
            },
          ],
        );

        final Collection createdCollection = Collection(
          id: 43,
          name: 'No Canvas Repo',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        const List<Game> fetchedGames = <Game>[
          Game(id: 100, name: 'Game 1'),
        ];

        when(() => mockApi.getGamesByIds(any()))
            .thenAnswer((_) async => fetchedGames);
        when(() => mockGameDao.upsertGame(any())).thenAnswer((_) async {});
        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 1);

        final ImportResult result = await sutNoCanvas.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        expect(result.itemsImported, equals(1));
        verifyNever(() => mockCanvas.saveGameCanvasViewport(any(), any()));
        verifyNever(() => mockCanvas.createItem(any()));
        verifyNever(() => mockCanvas.createConnection(any()));
      });

      test('должен импортировать per-item canvas с изображениями (base64 data)',
          () async {
        final int canvasTs = DateTime(2024, 3, 1).millisecondsSinceEpoch ~/ 1000;

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'Per-Item Images',
          author: 'Author',
          created: testDate,
          items: <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 100,
              '_canvas': <String, dynamic>{
                'items': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'id': 1,
                    'type': 'image',
                    'x': 50.0,
                    'y': 75.0,
                    'width': 320.0,
                    'height': 240.0,
                    'created_at': canvasTs,
                    'data': <String, dynamic>{
                      'base64': 'R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAA',
                      'mimeType': 'image/gif',
                    },
                  },
                ],
                'connections': <Map<String, dynamic>>[],
              },
            },
          ],
        );

        final Collection createdCollection = Collection(
          id: 44,
          name: 'Per-Item Images',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        const List<Game> fetchedGames = <Game>[
          Game(id: 100, name: 'Game 1'),
        ];

        when(() => mockApi.getGamesByIds(any()))
            .thenAnswer((_) async => fetchedGames);
        when(() => mockGameDao.upsertGame(any())).thenAnswer((_) async {});
        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 53);

        when(() => mockCanvas.createItem(any())).thenAnswer((Invocation inv) async {
          final CanvasItem inputItem =
              inv.positionalArguments[0] as CanvasItem;
          return inputItem.copyWith(id: 501);
        });

        final ImportResult result = await sutFull.importFromXcoll(xcoll);

        expect(result.success, isTrue);

        final CanvasItem captured = verify(
          () => mockCanvas.createItem(captureAny()),
        ).captured.first as CanvasItem;

        expect(captured.itemType, equals(CanvasItemType.image));
        expect(captured.collectionItemId, equals(53));
        expect(captured.data, isNotNull);
        expect(captured.data!['base64'],
            equals('R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAA'));
        expect(captured.data!['mimeType'], equals('image/gif'));
        expect(captured.x, equals(50.0));
        expect(captured.y, equals(75.0));
        expect(captured.width, equals(320.0));
        expect(captured.height, equals(240.0));
      });
    });

    group('importFromXcoll (v2 full с images)', () {
      late MockImageCacheService mockImageCache;
      late ImportService sutImages;

      setUp(() {
        mockImageCache = MockImageCacheService();
        sutImages = ImportService(
          repository: mockRepo,
          igdbApi: mockApi,
          tmdbApi: mockTmdb,
          database: mockDb,
          canvasRepository: mockCanvas,
          imageCacheService: mockImageCache,
        );
      });

      XcollFile createFullXcollWithImages(Map<String, String> images) {
        return XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'Images Test',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 100,
              'platform_id': 18,
            },
          ],
          images: images,
        );
      }

      void setupDefaultMocks() {
        final Collection createdCollection = Collection(
          id: 50,
          name: 'Images Test',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );

        when(() => mockApi.getGamesByIds(any()))
            .thenAnswer((_) async => <Game>[
                  const Game(id: 100, name: 'Test Game'),
                ]);
        when(() => mockGameDao.upsertGame(any())).thenAnswer((_) async {});
        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 10);
        when(() => mockCanvas.getGameCanvasItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);
      }

      group('cover override', () {
        const String marker = 'local://cover/1700000000000';

        XcollFile xcollWithOverride(ExportFormat format) => XcollFile(
              version: 2,
              format: format,
              name: 'Images Test',
              author: 'Author',
              created: testDate,
              items: const <Map<String, dynamic>>[
                <String, dynamic>{
                  'media_type': 'game',
                  'external_id': 100,
                  'platform_id': 18,
                  'override_cover_url': marker,
                },
              ],
              images: const <String, String>{
                'cover_overrides/1700000000000': 'iVBORw0KGgo=',
              },
            );

        setUp(() {
          setupDefaultMocks();
          when(() => mockDb.setItemOverrideCoverUrl(any(), any()))
              .thenAnswer((_) async {});
          when(() => mockImageCache.saveImageBytes(any(), any(), any()))
              .thenAnswer((_) async => true);
        });

        test('should restore the override and its file from .xcollx',
            () async {
          final ImportResult result = await sutImages
              .importFromXcoll(xcollWithOverride(ExportFormat.full));

          expect(result.success, isTrue);
          verify(() => mockDb.setItemOverrideCoverUrl(10, marker)).called(1);
          verify(() => mockImageCache.saveImageBytes(
                ImageType.coverOverride,
                '1700000000000',
                any(),
              )).called(1);
        });

        test('should ignore an override carried by a light .xcoll', () async {
          await sutImages
              .importFromXcoll(xcollWithOverride(ExportFormat.light));

          verifyNever(() => mockDb.setItemOverrideCoverUrl(any(), any()));
        });
      });

      test('должен восстановить game_covers изображение в кэш', () async {
        setupDefaultMocks();
        final Uint8List testBytes =
            Uint8List.fromList(<int>[137, 80, 78, 71, 13, 10, 26, 10]);
        final String base64Data = base64Encode(testBytes);

        when(() => mockImageCache.saveImageBytes(any(), any(), any()))
            .thenAnswer((_) async => true);

        final XcollFile xcoll = createFullXcollWithImages(
          <String, String>{'game_covers/100': base64Data},
        );

        final ImportResult result = await sutImages.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        final VerificationResult captured = verify(
          () => mockImageCache.saveImageBytes(
            captureAny(),
            captureAny(),
            captureAny(),
          ),
        );
        expect(captured.callCount, equals(1));

        final List<dynamic> capturedArgs = captured.captured;
        expect(capturedArgs[0], equals(ImageType.gameCover));
        expect(capturedArgs[1], equals('100'));
        expect(capturedArgs[2], equals(testBytes));
      });

      test('должен восстановить movie_posters изображение', () async {
        setupDefaultMocks();
        final Uint8List testBytes =
            Uint8List.fromList(<int>[0xFF, 0xD8, 0xFF, 0xE0]);
        final String base64Data = base64Encode(testBytes);

        when(() => mockImageCache.saveImageBytes(any(), any(), any()))
            .thenAnswer((_) async => true);

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'Movie Images',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 100,
              'platform_id': 18,
            },
          ],
          images: <String, String>{'movie_posters/550': base64Data},
        );

        await sutImages.importFromXcoll(xcoll);

        final VerificationResult captured = verify(
          () => mockImageCache.saveImageBytes(
            captureAny(),
            captureAny(),
            captureAny(),
          ),
        );
        final List<dynamic> capturedArgs = captured.captured;
        expect(capturedArgs[0], equals(ImageType.moviePoster));
        expect(capturedArgs[1], equals('550'));
        expect(capturedArgs[2], equals(testBytes));
      });

      test('should skip невалидный ключ', () async {
        setupDefaultMocks();
        final String base64Data = base64Encode(<int>[1, 2, 3]);

        when(() => mockImageCache.saveImageBytes(any(), any(), any()))
            .thenAnswer((_) async => true);

        final XcollFile xcoll = createFullXcollWithImages(
          <String, String>{'invalid_key_no_slash': base64Data},
        );

        final ImportResult result = await sutImages.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verifyNever(
          () => mockImageCache.saveImageBytes(any(), any(), any()),
        );
      });

      test('should skip невалидный base64', () async {
        setupDefaultMocks();

        when(() => mockImageCache.saveImageBytes(any(), any(), any()))
            .thenAnswer((_) async => true);

        final XcollFile xcoll = createFullXcollWithImages(
          <String, String>{'game_covers/100': '!!!not-valid-base64!!!'},
        );

        final ImportResult result = await sutImages.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verifyNever(
          () => mockImageCache.saveImageBytes(any(), any(), any()),
        );
      });

      test('без imageCacheService не should call saveImageBytes',
          () async {
        setupDefaultMocks();
        final String base64Data = base64Encode(<int>[1, 2, 3]);

        final ImportService sutNoCache = ImportService(
          repository: mockRepo,
          igdbApi: mockApi,
          tmdbApi: mockTmdb,
          database: mockDb,
          canvasRepository: mockCanvas,
        );

        final XcollFile xcoll = createFullXcollWithImages(
          <String, String>{'game_covers/100': base64Data},
        );

        final ImportResult result = await sutNoCache.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verifyNever(
          () => mockImageCache.saveImageBytes(any(), any(), any()),
        );
      });

      test('should skip images при format light', () async {
        setupDefaultMocks();
        final String base64Data = base64Encode(<int>[1, 2, 3]);

        when(() => mockImageCache.saveImageBytes(any(), any(), any()))
            .thenAnswer((_) async => true);

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.light,
          name: 'Light',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 100,
              'platform_id': 18,
            },
          ],
          images: <String, String>{'game_covers/100': base64Data},
        );

        final ImportResult result = await sutImages.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verifyNever(
          () => mockImageCache.saveImageBytes(any(), any(), any()),
        );
      });

      test('должен отслеживать прогресс importingImages', () async {
        setupDefaultMocks();
        final String base64Data = base64Encode(<int>[1, 2, 3]);

        when(() => mockImageCache.saveImageBytes(any(), any(), any()))
            .thenAnswer((_) async => true);

        final XcollFile xcoll = createFullXcollWithImages(
          <String, String>{'game_covers/100': base64Data},
        );

        final List<ImportStage> stages = <ImportStage>[];
        await sutImages.importFromXcoll(
          xcoll,
          onProgress: (ImportProgress progress) {
            if (!stages.contains(progress.stage)) {
              stages.add(progress.stage);
            }
          },
        );

        expect(stages, contains(ImportStage.importingImages));
      });
    });

    group('importFromXcoll (v2 full с embedded media)', () {
      late ImportService sutMedia;
      late MockCanvasRepository mockCanvas;
      late MockImageCacheService mockImageCache;

      setUp(() {
        mockCanvas = MockCanvasRepository();
        mockImageCache = MockImageCacheService();
        sutMedia = ImportService(
          repository: mockRepo,
          igdbApi: mockApi,
          tmdbApi: mockTmdb,
          database: mockDb,
          canvasRepository: mockCanvas,
          imageCacheService: mockImageCache,
        );
      });

      void setupDefaultMocksForMedia() {
        final Collection createdCollection = Collection(
          id: 10,
          name: 'Test',
          author: 'Author',
          type: CollectionType.imported,
          createdAt: testDate,
        );
        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => createdCollection);
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 1);
        when(() => mockGameDao.upsertGames(any())).thenAnswer((_) async {});
        when(() => mockMovieDao.upsertMovies(any())).thenAnswer((_) async {});
        when(() => mockTvShowDao.upsertTvShows(any())).thenAnswer((_) async {});
        when(() => mockTvShowDao.upsertTvSeasons(any())).thenAnswer((_) async {});
        when(() => mockTvShowDao.upsertEpisodes(any())).thenAnswer((_) async {});
        when(() => mockGameDao.upsertPlatforms(any())).thenAnswer((_) async {});
        when(() => mockImageCache.saveImageBytes(any(), any(), any()))
            .thenAnswer((_) async => true);
      }

      test('должен восстановить games из embedded media', () async {
        setupDefaultMocksForMedia();

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'With Media',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 42,
            },
          ],
          media: const <String, dynamic>{
            'games': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 42,
                'name': 'Offline Game',
                'summary': 'Test',
                'genres': 'Action|RPG',
              },
            ],
          },
        );

        final ImportResult result = await sutMedia.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verify(() => mockGameDao.upsertGames(any())).called(1);
        verifyNever(() => mockApi.getGamesByIds(any()));
      });

      test('должен восстановить books из embedded media', () async {
        setupDefaultMocksForMedia();
        final MockBookDao mockBookDao = MockBookDao();
        when(() => mockDb.bookDao).thenReturn(mockBookDao);
        when(() => mockBookDao.upsertBooks(any())).thenAnswer((_) async {});
        // Book items carry `source`, which the default media stub omits.
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              source: any(named: 'source'),
              authorComment: any(named: 'authorComment'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 1);

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'With Books',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'book',
              'external_id': 3104,
              'source': 'fantlab',
            },
          ],
          media: const <String, dynamic>{
            'books': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': '3104',
                'source': 'fantlab',
                'native_id': '3104',
                'title': 'Solaris',
              },
            ],
          },
        );

        final ImportResult result = await sutMedia.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verify(() => mockBookDao.upsertBooks(any())).called(1);
      });

      test('должен восстановить movies из embedded media', () async {
        setupDefaultMocksForMedia();

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'With Movies',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'movie',
              'external_id': 550,
            },
          ],
          media: const <String, dynamic>{
            'movies': <Map<String, dynamic>>[
              <String, dynamic>{
                'tmdb_id': 550,
                'title': 'Fight Club',
              },
            ],
          },
        );

        final ImportResult result = await sutMedia.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verify(() => mockMovieDao.upsertMovies(any())).called(1);
        verifyNever(() => mockTmdb.getMovie(any()));
      });

      test('должен восстановить tv_shows из embedded media', () async {
        setupDefaultMocksForMedia();

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'With TV Shows',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'tv_show',
              'external_id': 1399,
            },
          ],
          media: const <String, dynamic>{
            'tv_shows': <Map<String, dynamic>>[
              <String, dynamic>{
                'tmdb_id': 1399,
                'title': 'Game of Thrones',
                'total_seasons': 8,
              },
            ],
          },
        );

        final ImportResult result = await sutMedia.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verify(() => mockTvShowDao.upsertTvShows(any())).called(1);
        verifyNever(() => mockTmdb.getTvShow(any()));
      });

      test('должен восстановить все типы медиа из embedded', () async {
        setupDefaultMocksForMedia();

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'All Types',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{'media_type': 'game', 'external_id': 1},
            <String, dynamic>{'media_type': 'movie', 'external_id': 2},
            <String, dynamic>{'media_type': 'tv_show', 'external_id': 3},
          ],
          media: const <String, dynamic>{
            'games': <Map<String, dynamic>>[
              <String, dynamic>{'id': 1, 'name': 'G'},
            ],
            'movies': <Map<String, dynamic>>[
              <String, dynamic>{'tmdb_id': 2, 'title': 'M'},
            ],
            'tv_shows': <Map<String, dynamic>>[
              <String, dynamic>{'tmdb_id': 3, 'title': 'T'},
            ],
          },
        );

        final ImportResult result = await sutMedia.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        expect(result.itemsImported, equals(3));
        verify(() => mockGameDao.upsertGames(any())).called(1);
        verify(() => mockMovieDao.upsertMovies(any())).called(1);
        verify(() => mockTvShowDao.upsertTvShows(any())).called(1);
        verifyNever(() => mockApi.getGamesByIds(any()));
        verifyNever(() => mockTmdb.getMovie(any()));
        verifyNever(() => mockTmdb.getTvShow(any()));
      });

      test('should use API when empty media', () async {
        setupDefaultMocksForMedia();
        when(() => mockApi.getGamesByIds(any()))
            .thenAnswer((_) async => const <Game>[Game(id: 42, name: 'G')]);
        when(() => mockGameDao.upsertGame(any())).thenAnswer((_) async {});

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.light,
          name: 'No Media',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{'media_type': 'game', 'external_id': 42},
          ],
        );

        final ImportResult result = await sutMedia.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verify(() => mockApi.getGamesByIds(<int>[42])).called(1);
        verifyNever(() => mockGameDao.upsertGames(any()));
      });

      test('должен отслеживать прогресс restoringMedia', () async {
        setupDefaultMocksForMedia();

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'Progress',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{'media_type': 'game', 'external_id': 1},
          ],
          media: const <String, dynamic>{
            'games': <Map<String, dynamic>>[
              <String, dynamic>{'id': 1, 'name': 'G'},
            ],
          },
        );

        final List<ImportStage> stages = <ImportStage>[];
        await sutMedia.importFromXcoll(
          xcoll,
          onProgress: (ImportProgress progress) {
            if (!stages.contains(progress.stage)) {
              stages.add(progress.stage);
            }
          },
        );

        expect(stages, contains(ImportStage.restoringMedia));
        expect(stages, isNot(contains(ImportStage.fetchingGames)));
        expect(stages, isNot(contains(ImportStage.fetchingMovies)));
        expect(stages, isNot(contains(ImportStage.fetchingTvShows)));
      });

      test('should skip пустые категории в embedded media', () async {
        setupDefaultMocksForMedia();

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'Only Games',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{'media_type': 'game', 'external_id': 1},
          ],
          media: const <String, dynamic>{
            'games': <Map<String, dynamic>>[
              <String, dynamic>{'id': 1, 'name': 'G'},
            ],
          },
        );

        final ImportResult result = await sutMedia.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verify(() => mockGameDao.upsertGames(any())).called(1);
        verifyNever(() => mockMovieDao.upsertMovies(any()));
        verifyNever(() => mockTvShowDao.upsertTvShows(any()));
      });

      test('должен восстановить tv_seasons из embedded media', () async {
        setupDefaultMocksForMedia();

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'With Seasons',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'tv_show',
              'external_id': 1399,
            },
          ],
          media: const <String, dynamic>{
            'tv_shows': <Map<String, dynamic>>[
              <String, dynamic>{
                'tmdb_id': 1399,
                'title': 'GoT',
                'total_seasons': 8,
              },
            ],
            'tv_seasons': <Map<String, dynamic>>[
              <String, dynamic>{
                'tmdb_show_id': 1399,
                'season_number': 1,
                'name': 'Season 1',
                'episode_count': 10,
                'air_date': '2011-04-17',
              },
              <String, dynamic>{
                'tmdb_show_id': 1399,
                'season_number': 2,
                'name': 'Season 2',
                'episode_count': 10,
              },
            ],
          },
        );

        final ImportResult result = await sutMedia.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verify(() => mockTvShowDao.upsertTvShows(any())).called(1);
        verify(() => mockTvShowDao.upsertTvSeasons(any())).called(1);
      });

      test('не должен падать когда tv_seasons отсутствует в media', () async {
        setupDefaultMocksForMedia();

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'No Seasons',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'tv_show',
              'external_id': 1399,
            },
          ],
          media: const <String, dynamic>{
            'tv_shows': <Map<String, dynamic>>[
              <String, dynamic>{
                'tmdb_id': 1399,
                'title': 'GoT',
              },
            ],
          },
        );

        final ImportResult result = await sutMedia.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verify(() => mockTvShowDao.upsertTvShows(any())).called(1);
        verifyNever(() => mockTvShowDao.upsertTvSeasons(any()));
      });

      test('должен восстановить tv_episodes из embedded media', () async {
        setupDefaultMocksForMedia();

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'With Episodes',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'tv_show',
              'external_id': 1399,
            },
          ],
          media: const <String, dynamic>{
            'tv_shows': <Map<String, dynamic>>[
              <String, dynamic>{
                'tmdb_id': 1399,
                'title': 'GoT',
              },
            ],
            'tv_episodes': <Map<String, dynamic>>[
              <String, dynamic>{
                'tmdb_show_id': 1399,
                'season_number': 1,
                'episode_number': 1,
                'name': 'Winter Is Coming',
                'overview': 'First episode',
                'air_date': '2011-04-17',
                'runtime': 62,
              },
              <String, dynamic>{
                'tmdb_show_id': 1399,
                'season_number': 1,
                'episode_number': 2,
                'name': 'The Kingsroad',
                'runtime': 56,
              },
            ],
          },
        );

        final ImportResult result = await sutMedia.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verify(() => mockTvShowDao.upsertTvShows(any())).called(1);
        verify(() => mockTvShowDao.upsertEpisodes(any())).called(1);
      });

      test('не должен падать когда tv_episodes отсутствует в media', () async {
        setupDefaultMocksForMedia();

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'No Episodes',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'tv_show',
              'external_id': 1399,
            },
          ],
          media: const <String, dynamic>{
            'tv_shows': <Map<String, dynamic>>[
              <String, dynamic>{
                'tmdb_id': 1399,
                'title': 'GoT',
              },
            ],
          },
        );

        final ImportResult result = await sutMedia.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verify(() => mockTvShowDao.upsertTvShows(any())).called(1);
        verifyNever(() => mockTvShowDao.upsertEpisodes(any()));
      });

      test('должен восстановить platforms из embedded media', () async {
        setupDefaultMocksForMedia();

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'With Platforms',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 42,
              'platform_id': 6,
            },
          ],
          media: const <String, dynamic>{
            'games': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 42,
                'name': 'Test Game',
              },
            ],
            'platforms': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 6,
                'name': 'PC (Microsoft Windows)',
                'abbreviation': 'PC',
              },
              <String, dynamic>{
                'id': 48,
                'name': 'PlayStation 4',
                'abbreviation': 'PS4',
              },
            ],
          },
        );

        final ImportResult result = await sutMedia.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verify(() => mockGameDao.upsertPlatforms(any())).called(1);
        verify(() => mockGameDao.upsertGames(any())).called(1);
      });

      test('should skip восстановление platforms без данных', () async {
        setupDefaultMocksForMedia();

        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'No Platforms',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 42,
            },
          ],
          media: const <String, dynamic>{
            'games': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 42,
                'name': 'Test Game',
              },
            ],
          },
        );

        final ImportResult result = await sutMedia.importFromXcoll(xcoll);

        expect(result.success, isTrue);
        verify(() => mockGameDao.upsertGames(any())).called(1);
        verifyNever(() => mockGameDao.upsertPlatforms(any()));
      });
    });

    group('import into existing collection', () {
      late ImportService sutV2;

      setUp(() {
        sutV2 = ImportService(
          repository: mockRepo,
          igdbApi: mockApi,
          tmdbApi: mockTmdb,
          database: mockDb,
          canvasRepository: mockCanvas,
        );
      });

      test('should use existing collection when collectionId provided',
          () async {
        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.light,
          name: 'Import',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 100,
            },
          ],
        );

        final Collection existing = createTestCollection(id: 5);

        when(() => mockApi.getGamesByIds(any()))
            .thenAnswer((_) async => const <Game>[Game(id: 100, name: 'G')]);
        when(() => mockGameDao.upsertGame(any())).thenAnswer((_) async {});
        when(() => mockRepo.getById(5))
            .thenAnswer((_) async => existing);
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 1);

        final ImportResult result = await sutV2.importFromXcoll(
          xcoll,
          collectionId: 5,
        );

        expect(result.success, isTrue);
        expect(result.collection?.id, equals(5));
        verifyNever(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            ));
      });

      test('should return failure when collection not found', () async {
        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.light,
          name: 'Import',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[],
        );

        when(() => mockRepo.getById(999))
            .thenAnswer((_) async => null);

        final ImportResult result = await sutV2.importFromXcoll(
          xcoll,
          collectionId: 999,
        );

        expect(result.success, isFalse);
        expect(result.error, contains('not found'));
      });

      test('should update existing items instead of skipping', () async {
        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.light,
          name: 'Import',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 100,
              'comment': 'New review',
              'user_rating': 9,
            },
          ],
        );

        final Collection existing = createTestCollection(id: 5);
        final CollectionItem existingItem = createTestCollectionItem(
          id: 42,
          externalId: 100,
        );

        when(() => mockApi.getGamesByIds(any()))
            .thenAnswer((_) async => const <Game>[Game(id: 100, name: 'G')]);
        when(() => mockGameDao.upsertGame(any())).thenAnswer((_) async {});
        when(() => mockRepo.getById(5))
            .thenAnswer((_) async => existing);
        // addItem returns null = duplicate
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => null);
        when(() => mockRepo.findItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
            )).thenAnswer((_) async => existingItem);
        when(() => mockDb.updateItemAuthorComment(any(), any()))
            .thenAnswer((_) async {});
        when(() => mockDb.updateItemUserRating(any(), any()))
            .thenAnswer((_) async {});

        final ImportResult result = await sutV2.importFromXcoll(
          xcoll,
          collectionId: 5,
        );

        expect(result.success, isTrue);
        expect(result.itemsImported, equals(0));
        expect(result.itemsUpdated, equals(1));
        verify(() => mockDb.updateItemAuthorComment(42, 'New review'))
            .called(1);
        verify(() => mockDb.updateItemUserRating(42, 9)).called(1);
      });

      test('should restore override_name when present in the export',
          () async {
        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.light,
          name: 'Import',
          author: 'Author',
          created: testDate,
          includesUserData: true,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 100,
              'override_name': 'FF7R',
            },
          ],
        );

        final Collection existing = createTestCollection(id: 5);

        when(() => mockApi.getGamesByIds(any()))
            .thenAnswer((_) async => const <Game>[Game(id: 100, name: 'G')]);
        when(() => mockGameDao.upsertGame(any())).thenAnswer((_) async {});
        when(() => mockRepo.getById(5))
            .thenAnswer((_) async => existing);
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              status: any(named: 'status'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 42);
        when(() => mockDb.setItemOverrideName(any(), any()))
            .thenAnswer((_) async {});

        final ImportResult result = await sutV2.importFromXcoll(
          xcoll,
          collectionId: 5,
        );

        expect(result.success, isTrue);
        verify(() => mockDb.setItemOverrideName(42, 'FF7R')).called(1);
      });

      group('time spent', () {
        XcollFile fileWith(int minutes) => XcollFile(
              version: 2,
              format: ExportFormat.light,
              name: 'Import',
              author: 'Author',
              created: testDate,
              includesUserData: true,
              items: <Map<String, dynamic>>[
                <String, dynamic>{
                  'media_type': 'game',
                  'external_id': 100,
                  'time_spent_minutes': minutes,
                },
              ],
            );

        void stubImport({required int? addedId}) {
          when(() => mockApi.getGamesByIds(any())).thenAnswer(
              (_) async => const <Game>[Game(id: 100, name: 'G')]);
          when(() => mockGameDao.upsertGame(any())).thenAnswer((_) async {});
          when(() => mockRepo.getById(5))
              .thenAnswer((_) async => createTestCollection(id: 5));
          when(() => mockRepo.addItem(
                collectionId: any(named: 'collectionId'),
                mediaType: any(named: 'mediaType'),
                externalId: any(named: 'externalId'),
                platformId: any(named: 'platformId'),
                authorComment: any(named: 'authorComment'),
                status: any(named: 'status'),
                addedAt: any(named: 'addedAt'),
              )).thenAnswer((_) async => addedId);
          when(() => mockDb.updateItemTimeSpent(any(), any()))
              .thenAnswer((_) async {});
        }

        test('an item whose only user data is hours gets them back',
            () async {
          stubImport(addedId: 42);

          final ImportResult result =
              await sutV2.importFromXcoll(fileWith(754), collectionId: 5);

          expect(result.success, isTrue);
          verify(() => mockDb.updateItemTimeSpent(42, 754)).called(1);
        });

        test('zero hours are not written', () async {
          stubImport(addedId: 42);

          await sutV2.importFromXcoll(fileWith(0), collectionId: 5);

          verifyNever(() => mockDb.updateItemTimeSpent(any(), any()));
        });

        test('the file value overwrites a different local one on merge',
            () async {
          stubImport(addedId: null);
          when(() => mockRepo.findItem(
                collectionId: any(named: 'collectionId'),
                mediaType: any(named: 'mediaType'),
                externalId: any(named: 'externalId'),
              )).thenAnswer((_) async => createTestCollectionItem(
                id: 7,
                externalId: 100,
                timeSpentMinutes: 30,
              ));

          final ImportResult result =
              await sutV2.importFromXcoll(fileWith(754), collectionId: 5);

          expect(result.itemsUpdated, 1);
          verify(() => mockDb.updateItemTimeSpent(7, 754)).called(1);
        });
      });

      test(
          'should clear the dates the status write stamped when the export '
          'has a completed item without them', () async {
        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.light,
          name: 'Import',
          author: 'Author',
          created: testDate,
          includesUserData: true,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 100,
              'status': 'completed',
            },
          ],
        );

        when(() => mockApi.getGamesByIds(any()))
            .thenAnswer((_) async => const <Game>[Game(id: 100, name: 'G')]);
        when(() => mockGameDao.upsertGame(any())).thenAnswer((_) async {});
        when(() => mockRepo.getById(5))
            .thenAnswer((_) async => createTestCollection(id: 5));
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              status: any(named: 'status'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 42);
        when(() => mockDb.updateItemStatus(any(), any(),
            mediaType: any(named: 'mediaType'))).thenAnswer((_) async {});
        when(() => mockDb.updateItemActivityDates(
              any(),
              startedAt: any(named: 'startedAt'),
              completedAt: any(named: 'completedAt'),
              lastActivityAt: any(named: 'lastActivityAt'),
              clearStartedAt: any(named: 'clearStartedAt'),
              clearCompletedAt: any(named: 'clearCompletedAt'),
            )).thenAnswer((_) async {});

        final ImportResult result = await sutV2.importFromXcoll(
          xcoll,
          collectionId: 5,
        );

        expect(result.success, isTrue);
        // The completed transition stamps "now" into both dates; the file's
        // explicit nulls must win back.
        verify(() => mockDb.updateItemActivityDates(
              42,
              startedAt: null,
              completedAt: null,
              lastActivityAt: null,
              clearStartedAt: true,
              clearCompletedAt: true,
            )).called(1);
      });

      test('should keep exported activity dates verbatim', () async {
        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.light,
          name: 'Import',
          author: 'Author',
          created: testDate,
          includesUserData: true,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 100,
              'status': 'completed',
              'started_at': 1700000000,
              'completed_at': 1710000000,
            },
          ],
        );

        when(() => mockApi.getGamesByIds(any()))
            .thenAnswer((_) async => const <Game>[Game(id: 100, name: 'G')]);
        when(() => mockGameDao.upsertGame(any())).thenAnswer((_) async {});
        when(() => mockRepo.getById(5))
            .thenAnswer((_) async => createTestCollection(id: 5));
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              status: any(named: 'status'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 42);
        when(() => mockDb.updateItemStatus(any(), any(),
            mediaType: any(named: 'mediaType'))).thenAnswer((_) async {});
        when(() => mockDb.updateItemActivityDates(
              any(),
              startedAt: any(named: 'startedAt'),
              completedAt: any(named: 'completedAt'),
              lastActivityAt: any(named: 'lastActivityAt'),
              clearStartedAt: any(named: 'clearStartedAt'),
              clearCompletedAt: any(named: 'clearCompletedAt'),
            )).thenAnswer((_) async {});

        final ImportResult result = await sutV2.importFromXcoll(
          xcoll,
          collectionId: 5,
        );

        expect(result.success, isTrue);
        verify(() => mockDb.updateItemActivityDates(
              42,
              startedAt: DateTime.fromMillisecondsSinceEpoch(1700000000 * 1000),
              completedAt:
                  DateTime.fromMillisecondsSinceEpoch(1710000000 * 1000),
              lastActivityAt: null,
              clearStartedAt: false,
              clearCompletedAt: false,
            )).called(1);
      });

      test('should skip override_name restore when absent', () async {
        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.light,
          name: 'Import',
          author: 'Author',
          created: testDate,
          includesUserData: true,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 100,
              'user_rating': 9,
            },
          ],
        );

        final Collection existing = createTestCollection(id: 5);

        when(() => mockApi.getGamesByIds(any()))
            .thenAnswer((_) async => const <Game>[Game(id: 100, name: 'G')]);
        when(() => mockGameDao.upsertGame(any())).thenAnswer((_) async {});
        when(() => mockRepo.getById(5))
            .thenAnswer((_) async => existing);
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              status: any(named: 'status'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 42);
        when(() => mockDb.updateItemUserRating(any(), any()))
            .thenAnswer((_) async {});

        final ImportResult result = await sutV2.importFromXcoll(
          xcoll,
          collectionId: 5,
        );

        expect(result.success, isTrue);
        verifyNever(() => mockDb.setItemOverrideName(any(), any()));
      });

      test('should skip canvas for existing collection', () async {
        final XcollFile xcoll = XcollFile(
          version: 2,
          format: ExportFormat.full,
          name: 'Full Import',
          author: 'Author',
          created: testDate,
          items: const <Map<String, dynamic>>[],
          canvas: const ExportCanvas(
            items: <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 1,
                'type': 'text',
                'x': 0.0,
                'y': 0.0,
                'width': 100.0,
                'height': 50.0,
                'content': 'test',
              },
            ],
          ),
        );

        final Collection existing = createTestCollection(id: 5);

        when(() => mockRepo.getById(5))
            .thenAnswer((_) async => existing);

        final ImportResult result = await sutV2.importFromXcoll(
          xcoll,
          collectionId: 5,
        );

        expect(result.success, isTrue);
        // Canvas should NOT be imported
        verifyNever(() => mockCanvas.createItem(any()));
        verifyNever(() => mockCanvas.createConnection(any()));
      });
    });

    group('import item marks (_marks)', () {
      late ImportService sutV2;
      late MockItemMarkDao mockItemMarkDao;

      const List<Map<String, dynamic>> itemsWithMarks =
          <Map<String, dynamic>>[
        <String, dynamic>{
          'media_type': 'game',
          'external_id': 100,
          '_marks': <Map<String, dynamic>>[
            <String, dynamic>{
              'unit_type': 'episode',
              'parent_number': 2,
              'unit_number': 5,
              'is_favorite': 1,
              'user_comment': 'loved it',
              'liked_at': 1700000000,
              'updated_at': 1700000005,
            },
            <String, dynamic>{
              'unit_type': 'chapter',
              'parent_number': 0,
              'unit_number': 45,
              'is_favorite': 0,
              'user_comment': 'cliffhanger',
              'updated_at': 1700000005,
            },
          ],
        },
      ];

      setUp(() {
        mockItemMarkDao = MockItemMarkDao();
        when(() => mockDb.itemMarkDao).thenReturn(mockItemMarkDao);
        when(() => mockItemMarkDao.insertMarks(any()))
            .thenAnswer((_) async {});

        when(() => mockApi.getGamesByIds(any()))
            .thenAnswer((_) async => const <Game>[Game(id: 100, name: 'G')]);
        when(() => mockGameDao.upsertGame(any())).thenAnswer((_) async {});
        when(() => mockRepo.getById(5))
            .thenAnswer((_) async => createTestCollection(id: 5));

        sutV2 = ImportService(
          repository: mockRepo,
          igdbApi: mockApi,
          tmdbApi: mockTmdb,
          database: mockDb,
          canvasRepository: mockCanvas,
        );
      });

      XcollFile xcollWith({required bool userData}) => XcollFile(
            version: 2,
            format: ExportFormat.light,
            name: 'Import',
            author: 'Author',
            created: testDate,
            includesUserData: userData,
            items: itemsWithMarks,
          );

      test('should re-anchor imported marks to the new item id', () async {
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              status: any(named: 'status'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 42);

        final ImportResult result = await sutV2.importFromXcoll(
          xcollWith(userData: true),
          collectionId: 5,
        );

        expect(result.success, isTrue);
        final List<ItemMark> inserted = verify(
          () => mockItemMarkDao.insertMarks(captureAny()),
        ).captured.single as List<ItemMark>;
        expect(inserted, hasLength(2));
        expect(inserted[0].itemId, 42);
        expect(inserted[0].unitType, 'episode');
        expect(inserted[0].parentNumber, 2);
        expect(inserted[0].unitNumber, 5);
        expect(inserted[0].isFavorite, isTrue);
        expect(inserted[0].userComment, 'loved it');
        expect(
          inserted[0].likedAt,
          DateTime.fromMillisecondsSinceEpoch(1700000000 * 1000),
        );
        expect(inserted[1].itemId, 42);
        expect(inserted[1].unitType, 'chapter');
        expect(inserted[1].isFavorite, isFalse);
      });

      test('should skip marks when the file has no user data', () async {
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 42);

        final ImportResult result = await sutV2.importFromXcoll(
          xcollWith(userData: false),
          collectionId: 5,
        );

        expect(result.success, isTrue);
        verifyNever(() => mockItemMarkDao.insertMarks(any()));
      });

      test('should merge marks onto an existing duplicate item', () async {
        // addItem returns null = duplicate; marks anchor to the existing id.
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              authorComment: any(named: 'authorComment'),
              status: any(named: 'status'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => null);
        when(() => mockRepo.findItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
            )).thenAnswer((_) async => createTestCollectionItem(
              id: 77,
              mediaType: MediaType.game,
              externalId: 100,
            ));

        final ImportResult result = await sutV2.importFromXcoll(
          xcollWith(userData: true),
          collectionId: 5,
        );

        expect(result.success, isTrue);
        final List<ItemMark> inserted = verify(
          () => mockItemMarkDao.insertMarks(captureAny()),
        ).captured.single as List<ItemMark>;
        expect(inserted, hasLength(2));
        expect(inserted.every((ItemMark m) => m.itemId == 77), isTrue);
      });
    });

    group('import watched episodes (_watched_episodes)', () {
      late ImportService sutV2;
      late MockTvShowDao mockTvShowDao;

      const List<Map<String, dynamic>> itemsWithWatched =
          <Map<String, dynamic>>[
        <String, dynamic>{
          'media_type': 'tv_show',
          'external_id': 1399,
          '_watched_episodes': <Map<String, dynamic>>[
            <String, dynamic>{
              'season': 1,
              'episode': 1,
              'watched_at': 1700000000,
            },
            <String, dynamic>{
              'season': 1,
              'episode': 2,
              'watched_at': null,
            },
          ],
        },
      ];

      setUp(() {
        mockTvShowDao = MockTvShowDao();
        when(() => mockDb.tvShowDao).thenReturn(mockTvShowDao);
        when(() => mockTvShowDao.upsertTvShows(any()))
            .thenAnswer((_) async {});
        when(() => mockTvShowDao.markEpisodeWatchedAt(
                any(), any(), any(), any(), any(), any()))
            .thenAnswer((_) async {});

        when(() => mockTmdb.getTvShow(1399)).thenAnswer(
            (_) async => const TvShow(tmdbId: 1399, title: 'GoT'));
        when(() => mockRepo.getById(5))
            .thenAnswer((_) async => createTestCollection(id: 5));

        sutV2 = ImportService(
          repository: mockRepo,
          igdbApi: mockApi,
          tmdbApi: mockTmdb,
          database: mockDb,
          canvasRepository: mockCanvas,
        );
      });

      XcollFile xcollWith({
        required bool userData,
        List<Map<String, dynamic>> items = itemsWithWatched,
      }) =>
          XcollFile(
            version: 2,
            format: ExportFormat.light,
            name: 'Import',
            author: 'Author',
            created: testDate,
            includesUserData: userData,
            items: items,
          );

      test('should restore marks re-scoped to the target collection',
          () async {
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              source: any(named: 'source'),
              authorComment: any(named: 'authorComment'),
              status: any(named: 'status'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 42);

        final ImportResult result = await sutV2.importFromXcoll(
          xcollWith(userData: true),
          collectionId: 5,
        );

        expect(result.success, isTrue);
        verify(() => mockTvShowDao.markEpisodeWatchedAt(
            5, DataSource.tmdb, 1399, 1, 1, 1700000000 * 1000)).called(1);
        verify(() => mockTvShowDao.markEpisodeWatchedAt(
            5, DataSource.tmdb, 1399, 1, 2, null)).called(1);
      });

      test('should skip watched marks when the file has no user data',
          () async {
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              source: any(named: 'source'),
              authorComment: any(named: 'authorComment'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 42);

        final ImportResult result = await sutV2.importFromXcoll(
          xcollWith(userData: false),
          collectionId: 5,
        );

        expect(result.success, isTrue);
        verifyNever(() => mockTvShowDao.markEpisodeWatchedAt(
            any(), any(), any(), any(), any(), any()));
      });

      test('should restore marks for kitsu anime', () async {
        final MockAnimeDao animeDao = MockAnimeDao();
        when(() => mockDb.animeDao).thenReturn(animeDao);
        when(() => animeDao.upsertAnime(any())).thenAnswer((_) async {});
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              source: any(named: 'source'),
              authorComment: any(named: 'authorComment'),
              status: any(named: 'status'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 42);

        final ImportResult result = await sutV2.importFromXcoll(
          xcollWith(userData: true, items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'anime',
              'external_id': 244,
              'source': 'kitsu',
              '_watched_episodes': <Map<String, dynamic>>[
                <String, dynamic>{
                  'season': 2,
                  'episode': 21,
                  'watched_at': 1700000000,
                },
              ],
            },
          ]),
          collectionId: 5,
        );

        expect(result.success, isTrue);
        verify(() => mockTvShowDao.markEpisodeWatchedAt(
            5, DataSource.kitsu, 244, 2, 21, 1700000000 * 1000)).called(1);
      });

      test('should ignore _watched_episodes on anilist anime', () async {
        final MockAnimeDao animeDao = MockAnimeDao();
        when(() => mockDb.animeDao).thenReturn(animeDao);
        when(() => animeDao.upsertAnime(any())).thenAnswer((_) async {});
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              source: any(named: 'source'),
              authorComment: any(named: 'authorComment'),
              status: any(named: 'status'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 42);

        await sutV2.importFromXcoll(
          xcollWith(userData: true, items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'anime',
              'external_id': 600,
              'source': 'anilist',
              '_watched_episodes': <Map<String, dynamic>>[
                <String, dynamic>{'season': 1, 'episode': 1},
              ],
            },
          ]),
          collectionId: 5,
        );

        verifyNever(() => mockTvShowDao.markEpisodeWatchedAt(
            any(), any(), any(), any(), any(), any()));
      });

      test('should ignore _watched_episodes on a non-tv item', () async {
        when(() => mockApi.getGamesByIds(any()))
            .thenAnswer((_) async => const <Game>[Game(id: 100, name: 'G')]);
        final MockGameDao gameDao = MockGameDao();
        when(() => mockDb.gameDao).thenReturn(gameDao);
        when(() => gameDao.upsertGame(any())).thenAnswer((_) async {});
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              source: any(named: 'source'),
              authorComment: any(named: 'authorComment'),
              status: any(named: 'status'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 42);

        final ImportResult result = await sutV2.importFromXcoll(
          xcollWith(userData: true, items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'game',
              'external_id': 100,
              '_watched_episodes': <Map<String, dynamic>>[
                <String, dynamic>{'season': 1, 'episode': 1},
              ],
            },
          ]),
          collectionId: 5,
        );

        expect(result.success, isTrue);
        verifyNever(() => mockTvShowDao.markEpisodeWatchedAt(
            any(), any(), any(), any(), any(), any()));
      });

      test('should tolerate files without the _watched_episodes key',
          () async {
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              source: any(named: 'source'),
              authorComment: any(named: 'authorComment'),
              status: any(named: 'status'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 42);

        final ImportResult result = await sutV2.importFromXcoll(
          xcollWith(userData: true, items: const <Map<String, dynamic>>[
            <String, dynamic>{'media_type': 'tv_show', 'external_id': 1399},
          ]),
          collectionId: 5,
        );

        expect(result.success, isTrue);
        verifyNever(() => mockTvShowDao.markEpisodeWatchedAt(
            any(), any(), any(), any(), any(), any()));
      });

      test('should restore marks onto an existing duplicate item', () async {
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              source: any(named: 'source'),
              authorComment: any(named: 'authorComment'),
              status: any(named: 'status'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => null);
        when(() => mockRepo.findItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
            )).thenAnswer((_) async => createTestCollectionItem(
              id: 77,
              mediaType: MediaType.tvShow,
              externalId: 1399,
            ));

        final ImportResult result = await sutV2.importFromXcoll(
          xcollWith(userData: true),
          collectionId: 5,
        );

        expect(result.success, isTrue);
        verify(() => mockTvShowDao.markEpisodeWatchedAt(
            5, DataSource.tmdb, 1399, 1, 1, 1700000000 * 1000)).called(1);
      });
    });

    group('multi-source item identity', () {
      late ImportService sutV2;
      late MockGlobalTagDao mockTagDao;

      setUp(() {
        mockTagDao = MockGlobalTagDao();
        when(() => mockDb.globalTagDao).thenReturn(mockTagDao);
        sutV2 = ImportService(
          repository: mockRepo,
          igdbApi: mockApi,
          tmdbApi: mockTmdb,
          database: mockDb,
        );
      });

      // A non-empty media map keeps the import off the network APIs.
      const Map<String, dynamic> noMedia = <String, dynamic>{
        'animes': <dynamic>[],
      };

      test('should resolve an existing item by its own source', () async {
        final XcollFile xcoll = XcollFile(
          version: 3,
          format: ExportFormat.full,
          name: 'Import',
          author: 'Author',
          created: testDate,
          media: noMedia,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'anime',
              'external_id': 123,
              'source': 'kitsu',
              'comment': 'Kitsu review',
            },
          ],
        );

        when(() => mockRepo.getById(5))
            .thenAnswer((_) async => createTestCollection(id: 5));
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              source: any(named: 'source'),
              authorComment: any(named: 'authorComment'),
              status: any(named: 'status'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => null);
        when(() => mockRepo.findItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              source: any(named: 'source'),
            )).thenAnswer((_) async => createTestCollectionItem(
              id: 42,
              mediaType: MediaType.anime,
              externalId: 123,
            ));
        when(() => mockDb.updateItemAuthorComment(any(), any()))
            .thenAnswer((_) async {});

        final ImportResult result =
            await sutV2.importFromXcoll(xcoll, collectionId: 5);

        expect(result.success, isTrue);
        final List<DataSource?> lookedUpSources = verify(() => mockRepo.findItem(
              collectionId: 5,
              mediaType: MediaType.anime,
              externalId: 123,
              platformId: null,
              source: captureAny(named: 'source'),
            )).captured.cast<DataSource?>();
        expect(lookedUpSources, isNotEmpty);
        expect(lookedUpSources, everyElement(DataSource.kitsu));
      });

      test('should tag each source separately when two share an id', () async {
        final XcollFile xcoll = XcollFile(
          version: 3,
          format: ExportFormat.full,
          name: 'Import',
          author: 'Author',
          created: testDate,
          media: noMedia,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'anime',
              'external_id': 555,
              'source': 'anilist',
              'tag_names': <String>['Fav'],
            },
            <String, dynamic>{
              'media_type': 'anime',
              'external_id': 555,
              'source': 'kitsu',
              'tag_names': <String>['Meh'],
            },
          ],
          tags: const <Map<String, dynamic>>[
            <String, dynamic>{
              'name': 'Fav',
              'sort_order': 0,
              'folder': 'Genres',
              'folder_color': 9,
            },
            <String, dynamic>{'name': 'Meh', 'sort_order': 1},
          ],
        );

        when(() => mockRepo.getById(5))
            .thenAnswer((_) async => createTestCollection(id: 5));
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              source: any(named: 'source'),
              authorComment: any(named: 'authorComment'),
              status: any(named: 'status'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((Invocation invocation) async =>
            invocation.namedArguments[const Symbol('source')] ==
                    DataSource.kitsu
                ? 22
                : 11);
        when(() => mockTagDao.resolveOrCreateAll(any()))
            .thenAnswer((_) async => <String, int>{
                  GlobalTagDao.nameKey('Fav'): 1,
                  GlobalTagDao.nameKey('Meh'): 2,
                });
        when(mockTagDao.getAll).thenAnswer((_) async => <Tag>[
              createTestTag(id: 1, name: 'Fav'),
              createTestTag(id: 2, name: 'Meh', sortOrder: 1),
            ]);
        when(() => mockTagDao.setItemTags(any(), any()))
            .thenAnswer((_) async {});
        when(() => mockTagDao.setItemTagPositions(any(), any()))
            .thenAnswer((_) async {});

        final ImportResult result =
            await sutV2.importFromXcoll(xcoll, collectionId: 5);

        expect(result.success, isTrue);
        verify(() => mockTagDao.setItemTags(11, <int>{1})).called(1);
        verify(() => mockTagDao.setItemTags(22, <int>{2})).called(1);
        final Iterable<TagSeed> seeds =
            verify(() => mockTagDao.resolveOrCreateAll(captureAny()))
                .captured
                .single as Iterable<TagSeed>;
        expect(seeds.first.folder, 'Genres');
        expect(seeds.first.folderColor, 9);
        expect(seeds.last.folder, isNull);
      });

      test('should place each source in its own tier when they share an id',
          () async {
        final XcollFile xcoll = XcollFile(
          version: 3,
          format: ExportFormat.full,
          name: 'Import',
          author: 'Author',
          created: testDate,
          media: noMedia,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'anime',
              'external_id': 555,
              'source': 'anilist',
            },
            <String, dynamic>{
              'media_type': 'anime',
              'external_id': 555,
              'source': 'kitsu',
            },
          ],
          tierLists: const <Map<String, dynamic>>[
            <String, dynamic>{
              'name': 'Ranked',
              'entries': <Map<String, dynamic>>[
                <String, dynamic>{
                  'media_type': 'anime',
                  'external_id': 555,
                  'source': 'kitsu',
                  'tier_key': 'S',
                  'sort_order': 0,
                },
              ],
            },
          ],
        );

        final MockTierListDao mockTierListDao = MockTierListDao();
        when(() => mockDb.tierListDao).thenReturn(mockTierListDao);
        when(() => mockTierListDao.createTierList(any(),
                collectionId: any(named: 'collectionId')))
            .thenAnswer((_) async => TierList(
                  id: 7,
                  name: 'Ranked',
                  createdAt: testDate,
                ));
        when(() => mockTierListDao.setItemTier(any(), any(), any(), any()))
            .thenAnswer((_) async {});
        when(() => mockRepo.getById(5))
            .thenAnswer((_) async => createTestCollection(id: 5));
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              source: any(named: 'source'),
              authorComment: any(named: 'authorComment'),
              status: any(named: 'status'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((Invocation invocation) async =>
            invocation.namedArguments[const Symbol('source')] ==
                    DataSource.kitsu
                ? 22
                : 11);

        final ImportResult result =
            await sutV2.importFromXcoll(xcoll, collectionId: 5);

        expect(result.success, isTrue);
        verify(() => mockTierListDao.setItemTier(7, 22, 'S', 0)).called(1);
        verifyNever(() => mockTierListDao.setItemTier(7, 11, any(), any()));
      });

      test('should fall back to the bare key for a legacy sourceless entry',
          () async {
        final XcollFile xcoll = XcollFile(
          version: 3,
          format: ExportFormat.full,
          name: 'Import',
          author: 'Author',
          created: testDate,
          media: noMedia,
          items: const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'anime',
              'external_id': 555,
              'tag_names': <String>['Fav'],
            },
          ],
          tags: const <Map<String, dynamic>>[
            <String, dynamic>{'name': 'Fav', 'sort_order': 0},
          ],
        );

        when(() => mockRepo.getById(5))
            .thenAnswer((_) async => createTestCollection(id: 5));
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              source: any(named: 'source'),
              authorComment: any(named: 'authorComment'),
              status: any(named: 'status'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 11);
        when(() => mockTagDao.resolveOrCreateAll(any())).thenAnswer(
            (_) async => <String, int>{GlobalTagDao.nameKey('Fav'): 1});
        when(mockTagDao.getAll)
            .thenAnswer((_) async => <Tag>[createTestTag(id: 1, name: 'Fav')]);
        when(() => mockTagDao.setItemTags(any(), any()))
            .thenAnswer((_) async {});

        final ImportResult result =
            await sutV2.importFromXcoll(xcoll, collectionId: 5);

        expect(result.success, isTrue);
        verify(() => mockTagDao.setItemTags(11, <int>{1})).called(1);
      });
    });

    group('light import hydration by source', () {
      late ImportService sutLight;
      late MockAniListApi mockAniList;
      late MockTvMazeApi mockTvMaze;
      late MockKitsuApi mockKitsu;
      late MockMangaDexApi mockMangaDex;
      late MockOpenLibraryApi mockOpenLibrary;
      late MockMangaDao mockMangaDao;
      late MockAnimeDao mockAnimeDao;
      late MockBookDao mockBookDao;

      setUp(() {
        mockAniList = MockAniListApi();
        mockTvMaze = MockTvMazeApi();
        mockKitsu = MockKitsuApi();
        mockMangaDex = MockMangaDexApi();
        mockOpenLibrary = MockOpenLibraryApi();

        mockMangaDao = MockMangaDao();
        mockAnimeDao = MockAnimeDao();
        mockBookDao = MockBookDao();
        when(() => mockDb.mangaDao).thenReturn(mockMangaDao);
        when(() => mockDb.animeDao).thenReturn(mockAnimeDao);
        when(() => mockDb.bookDao).thenReturn(mockBookDao);
        when(() => mockMangaDao.upsertMangas(any())).thenAnswer((_) async {});
        when(() => mockAnimeDao.upsertAnimes(any())).thenAnswer((_) async {});
        when(() => mockBookDao.upsertBooks(any())).thenAnswer((_) async {});
        when(() => mockTvShowDao.upsertTvShows(any())).thenAnswer((_) async {});

        when(() => mockRepo.getById(5))
            .thenAnswer((_) async => createTestCollection(id: 5));
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              source: any(named: 'source'),
              authorComment: any(named: 'authorComment'),
              status: any(named: 'status'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((_) async => 1);

        sutLight = ImportService(
          repository: mockRepo,
          igdbApi: mockApi,
          tmdbApi: mockTmdb,
          aniListApi: mockAniList,
          tvMazeApi: mockTvMaze,
          kitsuApi: mockKitsu,
          mangaDexApi: mockMangaDex,
          openLibraryApi: mockOpenLibrary,
          database: mockDb,
        );
      });

      XcollFile lightFile(List<Map<String, dynamic>> items) => XcollFile(
            version: 3,
            format: ExportFormat.light,
            name: 'Light',
            author: 'Author',
            created: testDate,
            items: items,
          );

      test('сериал TVmaze тянется из TVmaze, а не из TMDB', () async {
        when(() => mockTvMaze.getShow(42987))
            .thenAnswer((_) async => createTestTvShow(tmdbId: 42987));

        final ImportResult result = await sutLight.importFromXcoll(
          lightFile(const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'tv_show',
              'external_id': 42987,
              'source': 'tvmaze',
            },
          ]),
          collectionId: 5,
        );

        expect(result.success, isTrue);
        verify(() => mockTvMaze.getShow(42987)).called(1);
        verifyNever(() => mockTmdb.getTvShow(any()));
      });

      test('сериал без source остаётся на TMDB (старые файлы)', () async {
        when(() => mockTmdb.getTvShow(70523))
            .thenAnswer((_) async => createTestTvShow(tmdbId: 70523));

        await sutLight.importFromXcoll(
          lightFile(const <Map<String, dynamic>>[
            <String, dynamic>{'media_type': 'tv_show', 'external_id': 70523},
          ]),
          collectionId: 5,
        );

        verify(() => mockTmdb.getTvShow(70523)).called(1);
        verifyNever(() => mockTvMaze.getShow(any()));
      });

      test('аниме Kitsu тянется из Kitsu, а не из AniList', () async {
        when(() => mockKitsu.getAnimeById(8000)).thenAnswer(
            (_) async => createTestAnime(id: 8000, source: DataSource.kitsu));

        await sutLight.importFromXcoll(
          lightFile(const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'anime',
              'external_id': 8000,
              'source': 'kitsu',
            },
          ]),
          collectionId: 5,
        );

        verify(() => mockKitsu.getAnimeById(8000)).called(1);
        verifyNever(() => mockAniList.getAnimeByIds(any(),
            onRateLimit: any(named: 'onRateLimit')));
      });

      test('манга MangaDex резолвится по native_id', () async {
        when(() => mockMangaDex.getByUuid('uuid-1'))
            .thenAnswer((_) async => createTestManga(id: 777));

        await sutLight.importFromXcoll(
          lightFile(const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'manga',
              'external_id': 3151439834073630622,
              'source': 'mangadex',
              'native_id': 'uuid-1',
            },
          ]),
          collectionId: 5,
        );

        verify(() => mockMangaDex.getByUuid('uuid-1')).called(1);
        verifyNever(() => mockAniList.getMangaById(any()));
      });

      test('манга MangaDex без native_id пропускается, а не идёт в AniList',
          () async {
        await sutLight.importFromXcoll(
          lightFile(const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'manga',
              'external_id': 3151439834073630622,
              'source': 'mangadex',
            },
          ]),
          collectionId: 5,
        );

        verifyNever(() => mockMangaDex.getByUuid(any()));
        verifyNever(() => mockAniList.getMangaById(any()));
        verifyNever(() => mockMangaDao.upsertMangas(any()));
      });

      test('книга OpenLibrary резолвится по native_id', () async {
        when(() => mockOpenLibrary.getWork('OL8193465W')).thenAnswer(
            (_) async => createTestBook(id: '8193465', nativeId: 'OL8193465W'));

        await sutLight.importFromXcoll(
          lightFile(const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'book',
              'external_id': 8193465,
              'source': 'openLibrary',
              'native_id': 'OL8193465W',
            },
          ]),
          collectionId: 5,
        );

        verify(() => mockOpenLibrary.getWork('OL8193465W')).called(1);
        verify(() => mockBookDao.upsertBooks(any())).called(1);
      });

      test('книга без native_id ничего не запрашивает', () async {
        await sutLight.importFromXcoll(
          lightFile(const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'book',
              'external_id': 8193465,
              'source': 'openLibrary',
            },
          ]),
          collectionId: 5,
        );

        verifyNever(() => mockOpenLibrary.getWork(any()));
        verifyNever(() => mockBookDao.upsertBooks(any()));
      });

      test('сбой одного источника не роняет остальные', () async {
        when(() => mockTvMaze.getShow(1)).thenThrow(Exception('network down'));
        when(() => mockTmdb.getTvShow(2))
            .thenAnswer((_) async => createTestTvShow(tmdbId: 2));

        final ImportResult result = await sutLight.importFromXcoll(
          lightFile(const <Map<String, dynamic>>[
            <String, dynamic>{
              'media_type': 'tv_show',
              'external_id': 1,
              'source': 'tvmaze',
            },
            <String, dynamic>{
              'media_type': 'tv_show',
              'external_id': 2,
              'source': 'tmdb',
            },
          ]),
          collectionId: 5,
        );

        expect(result.success, isTrue);
        verify(() => mockTvShowDao.upsertTvShows(any())).called(1);
      });
    });

    group('custom card ids', () {
      late MockCustomMediaDao mockCustomDao;
      late MockImageCacheService mockImageCache;
      late ImportService sutCustom;
      final List<int> addedExternalIds = <int>[];

      setUpAll(() => registerFallbackValue(<CustomMedia>[]));

      setUp(() {
        mockCustomDao = MockCustomMediaDao();
        mockImageCache = MockImageCacheService();
        when(() => mockDb.customMediaDao).thenReturn(mockCustomDao);
        sutCustom = ImportService(
          repository: mockRepo,
          igdbApi: mockApi,
          database: mockDb,
          canvasRepository: mockCanvas,
          imageCacheService: mockImageCache,
        );
        addedExternalIds.clear();
        when(() => mockRepo.create(
              name: any(named: 'name'),
              author: any(named: 'author'),
              type: any(named: 'type'),
              createdAt: any(named: 'createdAt'),
            )).thenAnswer((_) async => Collection(
              id: 70,
              name: 'Custom',
              author: 'Author',
              type: CollectionType.own,
              createdAt: testDate,
            ));
        when(() => mockRepo.addItem(
              collectionId: any(named: 'collectionId'),
              mediaType: any(named: 'mediaType'),
              externalId: any(named: 'externalId'),
              platformId: any(named: 'platformId'),
              source: any(named: 'source'),
              authorComment: any(named: 'authorComment'),
              status: any(named: 'status'),
              addedAt: any(named: 'addedAt'),
            )).thenAnswer((Invocation inv) async {
          addedExternalIds.add(inv.namedArguments[#externalId] as int);
          return 500 + addedExternalIds.length;
        });
        when(() => mockImageCache.saveImageBytes(any(), any(), any()))
            .thenAnswer((_) async => true);
        when(() => mockCanvas.createItem(any())).thenAnswer(
          (Invocation inv) async =>
              (inv.positionalArguments[0] as CanvasItem).copyWith(id: 900),
        );
      });

      Map<String, dynamic> card(int id, String title) => <String, dynamic>{
            'id': id,
            'title': title,
          };

      Map<String, dynamic> customItem(int externalId) => <String, dynamic>{
            'media_type': 'custom',
            'external_id': externalId,
          };

      XcollFile xcoll({
        required List<Map<String, dynamic>> items,
        List<Map<String, dynamic>> cards = const <Map<String, dynamic>>[],
        Map<String, String> images = const <String, String>{},
        ExportCanvas? canvas,
      }) =>
          XcollFile(
            version: 2,
            format: ExportFormat.full,
            name: 'Custom',
            author: 'Author',
            created: testDate,
            items: items,
            media: cards.isEmpty
                ? const <String, dynamic>{}
                : <String, dynamic>{'custom_items': cards},
            images: images,
            canvas: canvas,
          );

      test('points items at the local id the card got', () async {
        when(() => mockCustomDao.importAll(any()))
            .thenAnswer((_) async => <int>[42]);

        final ImportResult result = await sutCustom.importFromXcoll(xcoll(
          items: <Map<String, dynamic>>[customItem(7)],
          cards: <Map<String, dynamic>>[card(7, 'Seven')],
        ));

        expect(result.success, isTrue);
        expect(addedExternalIds, <int>[42]);
      });

      test('skips a custom item whose card the file does not carry', () async {
        when(() => mockCustomDao.importAll(any()))
            .thenAnswer((_) async => <int>[42]);

        final ImportResult result = await sutCustom.importFromXcoll(xcoll(
          items: <Map<String, dynamic>>[customItem(7), customItem(8)],
          cards: <Map<String, dynamic>>[card(7, 'Seven')],
        ));

        expect(result.itemsImported, 1);
        expect(result.customSkipped, 1);
        expect(addedExternalIds, <int>[42]);
      });

      test('should report no skipped cards when every item has its card',
          () async {
        when(() => mockCustomDao.importAll(any()))
            .thenAnswer((_) async => <int>[42]);

        final ImportResult result = await sutCustom.importFromXcoll(xcoll(
          items: <Map<String, dynamic>>[customItem(7)],
          cards: <Map<String, dynamic>>[card(7, 'Seven')],
        ));

        expect(result.customSkipped, 0);
      });

      test('writes a card already imported in this session only once',
          () async {
        final Map<int, int> customIds = <int, int>{7: 42};
        when(() => mockCustomDao.importAll(any()))
            .thenAnswer((_) async => <int>[]);

        await sutCustom.importFromXcoll(
          xcoll(
            items: <Map<String, dynamic>>[customItem(7)],
            cards: <Map<String, dynamic>>[card(7, 'Seven')],
          ),
          customIds: customIds,
        );

        final List<CustomMedia> written = verify(
          () => mockCustomDao.importAll(captureAny()),
        ).captured.single as List<CustomMedia>;
        expect(written, isEmpty);
        expect(addedExternalIds, <int>[42]);
      });

      test('keeps each file card id apart when one repeats in the file',
          () async {
        when(() => mockCustomDao.importAll(any()))
            .thenAnswer((_) async => <int>[42]);

        await sutCustom.importFromXcoll(xcoll(
          items: <Map<String, dynamic>>[customItem(7)],
          cards: <Map<String, dynamic>>[card(7, 'Seven'), card(7, 'Seven')],
        ));

        final List<CustomMedia> written = verify(
          () => mockCustomDao.importAll(captureAny()),
        ).captured.single as List<CustomMedia>;
        expect(written, hasLength(1));
      });

      test('moves a cover to the local card id and drops foreign ones',
          () async {
        when(() => mockCustomDao.importAll(any()))
            .thenAnswer((_) async => <int>[42]);
        final String bytes = base64Encode(<int>[1, 2, 3]);

        await sutCustom.importFromXcoll(xcoll(
          items: <Map<String, dynamic>>[customItem(7)],
          cards: <Map<String, dynamic>>[card(7, 'Seven')],
          images: <String, String>{
            'custom_covers/7_1790000000000': bytes,
            'custom_covers/8': bytes,
          },
        ));

        final List<dynamic> saved = verify(
          () => mockImageCache.saveImageBytes(captureAny(), captureAny(), any()),
        ).captured;
        expect(saved, <Object>[ImageType.customCover, '42_1790000000000']);
      });

      test('points a board card at the local id, drops an unknown one',
          () async {
        when(() => mockCustomDao.importAll(any()))
            .thenAnswer((_) async => <int>[42]);
        final int ts = DateTime(2024).millisecondsSinceEpoch ~/ 1000;

        await sutCustom.importFromXcoll(xcoll(
          items: <Map<String, dynamic>>[customItem(7)],
          cards: <Map<String, dynamic>>[card(7, 'Seven')],
          canvas: ExportCanvas(
            items: <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 1,
                'type': 'custom',
                'refId': 7,
                'x': 0.0,
                'y': 0.0,
                'created_at': ts,
              },
              <String, dynamic>{
                'id': 2,
                'type': 'custom',
                'refId': 8,
                'x': 0.0,
                'y': 0.0,
                'created_at': ts,
              },
            ],
            connections: const <Map<String, dynamic>>[],
          ),
        ));

        final List<dynamic> created =
            verify(() => mockCanvas.createItem(captureAny())).captured;
        expect(
          created.map((dynamic c) => (c as CanvasItem).itemRefId),
          <int>[42],
        );
      });
    });
  });
}
