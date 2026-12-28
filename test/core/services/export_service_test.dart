import 'dart:convert';
import 'dart:typed_data';

import 'package:core/models/canvas_connection.dart';
import 'package:core/models/canvas_item.dart';
import 'package:core/models/canvas_viewport.dart';
import 'package:core/models/collection.dart';
import 'package:core/models/collection_item.dart';
import 'package:core/models/custom_media.dart';
import 'package:core/models/data_source.dart';
import 'package:core/models/game.dart';
import 'package:core/models/item_mark.dart';
import 'package:core/models/item_status.dart';
import 'package:core/models/media_type.dart';
import 'package:core/models/movie.dart';
import 'package:core/models/platform.dart';
import 'package:core/models/tag.dart';
import 'package:core/models/tag_folder.dart';
import 'package:core/models/tier_list.dart';
import 'package:core/models/tv_episode.dart';
import 'package:core/models/tv_season.dart';
import 'package:core/models/tv_show.dart';
import 'package:core/models/xcoll_file.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tonkatsu_box/core/services/export_service.dart';
import 'package:tonkatsu_box/core/services/image_cache_service.dart';

import '../../helpers/test_helpers.dart';

void main() {
  setUpAll(() {
    registerAllFallbacks();
  });

  group('ExportResult', () {
    test('ExportResult.success should create успешный результат', () {
      const ExportResult result = ExportResult.success('/path/to/file.xcoll');

      expect(result.success, isTrue);
      expect(result.filePath, equals('/path/to/file.xcoll'));
      expect(result.error, isNull);
      expect(result.isCancelled, isFalse);
    });

    test('ExportResult.failure should create неуспешный результат', () {
      const ExportResult result = ExportResult.failure('Error message');

      expect(result.success, isFalse);
      expect(result.filePath, isNull);
      expect(result.error, equals('Error message'));
      expect(result.isCancelled, isFalse);
    });

    test('ExportResult.cancelled should create отменённый результат', () {
      const ExportResult result = ExportResult.cancelled();

      expect(result.success, isFalse);
      expect(result.filePath, isNull);
      expect(result.error, isNull);
      expect(result.isCancelled, isTrue);
    });

    test('isCancelled должен быть false on error', () {
      const ExportResult result = ExportResult(
        success: false,
        error: 'Some error',
      );

      expect(result.isCancelled, isFalse);
    });
  });

  group('ExportService', () {
    late ExportService sut;

    setUp(() {
      sut = ExportService();
    });

    group('createLightExport (v2 light)', () {
      test('should create XcollFile v2 из пустой коллекции', () {
        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[];

        final XcollFile xcoll = sut.createLightExport(collection, items);

        expect(xcoll.version, equals(xcollFormatVersion));
        expect(xcoll.format, equals(ExportFormat.light));
        expect(xcoll.name, equals('Test Collection'));
        expect(xcoll.author, equals('Test Author'));
        expect(xcoll.created, equals(testDate));
        expect(xcoll.items, isEmpty);
        expect(xcoll.canvas, isNull);
        expect(xcoll.images, isEmpty);
      });

      test('должен экспортировать все типы медиа', () {
        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            mediaType: MediaType.game,
            externalId: 100,
            platformId: 18,
            status: ItemStatus.completed,
            authorComment: 'Great game',
          ),
          createTestCollectionItem(
            id: 2,
            mediaType: MediaType.movie,
            externalId: 550,
            platformId: null,
            status: ItemStatus.notStarted,
          ),
          createTestCollectionItem(
            id: 3,
            mediaType: MediaType.tvShow,
            externalId: 1399,
            platformId: null,
            status: ItemStatus.inProgress,
            currentSeason: 3,
            currentEpisode: 5,
          ),
        ];

        final XcollFile xcoll = sut.createLightExport(collection, items);

        expect(xcoll.items.length, equals(3));

        expect(xcoll.items[0]['media_type'], equals('game'));
        expect(xcoll.items[0]['external_id'], equals(100));
        expect(xcoll.items[0]['platform_id'], equals(18));
        expect(xcoll.items[0]['comment'], equals('Great game'));

        expect(xcoll.items[1]['media_type'], equals('movie'));
        expect(xcoll.items[1]['external_id'], equals(550));

        expect(xcoll.items[2]['media_type'], equals('tv_show'));
        expect(xcoll.items[2]['external_id'], equals(1399));
      });

      test('should use toExport() для каждого элемента', () {
        final Collection collection = createTestCollection();
        final CollectionItem item = createTestCollectionItem(
          mediaType: MediaType.game,
          externalId: 42,
          platformId: 6,
          status: ItemStatus.completed,
          authorComment: 'Classic',
        );

        final XcollFile xcoll =
            sut.createLightExport(collection, <CollectionItem>[item]);

        // toExport() renames author_comment to comment and drops internal fields.
        expect(xcoll.items[0]['comment'], equals('Classic'));
        expect(xcoll.items[0].containsKey('id'), isFalse);
        expect(xcoll.items[0].containsKey('collection_id'), isFalse);
        expect(xcoll.items[0].containsKey('user_comment'), isFalse);
        expect(xcoll.items[0].containsKey('added_at'), isFalse);
      });

      test('должен включать user data при includeUserData = true', () {
        final Collection collection = createTestCollection();
        final CollectionItem item = createTestCollectionItem(
          mediaType: MediaType.game,
          externalId: 42,
          status: ItemStatus.completed,
          authorComment: 'Great',
        );

        final XcollFile xcoll = sut.createLightExport(
          collection,
          <CollectionItem>[item],
          includeUserData: true,
        );

        expect(xcoll.includesUserData, isTrue);
        expect(xcoll.items[0].containsKey('status'), isTrue);
        expect(xcoll.items[0]['status'], 'completed');
        expect(xcoll.items[0].containsKey('added_at'), isTrue);
        expect(xcoll.items[0].containsKey('sort_order'), isTrue);
      });

      test('user_data should serializeся в JSON', () {
        final Collection collection = createTestCollection();
        final XcollFile xcoll = sut.createLightExport(
          collection,
          <CollectionItem>[],
          includeUserData: true,
        );

        final Map<String, dynamic> json = xcoll.toJson();
        expect(json['user_data'], isTrue);

        final String jsonStr = xcoll.toJsonString();
        final Map<String, dynamic> parsed =
            jsonDecode(jsonStr) as Map<String, dynamic>;
        expect(parsed['user_data'], isTrue);
      });

      test('includesUserData по умолчанию false', () {
        final Collection collection = createTestCollection();
        final XcollFile xcoll =
            sut.createLightExport(collection, <CollectionItem>[]);

        expect(xcoll.includesUserData, isFalse);
        expect(xcoll.toJson().containsKey('user_data'), isFalse);
      });
    });

    group('createFullExport (v2 full)', () {
      late MockCanvasRepository mockCanvasRepo;
      late ExportService sutFull;

      setUp(() {
        mockCanvasRepo = MockCanvasRepository();
        sutFull = ExportService(canvasRepository: mockCanvasRepo);
      });

      test('should create full export без canvas данных', () async {
        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[];

        when(() => mockCanvasRepo.getViewport(any()))
            .thenAnswer((_) async => null);
        when(() => mockCanvasRepo.getItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);
        when(() => mockCanvasRepo.getConnections(any()))
            .thenAnswer((_) async => <CanvasConnection>[]);

        final XcollFile xcoll =
            await sutFull.createFullExport(collection, items, 1);

        expect(xcoll.version, equals(xcollFormatVersion));
        expect(xcoll.format, equals(ExportFormat.full));
        expect(xcoll.isFull, isTrue);
        expect(xcoll.canvas, isNull);
      });

      test('should carry a cover override that .xcoll leaves out', () async {
        when(() => mockCanvasRepo.getViewport(any()))
            .thenAnswer((_) async => null);
        when(() => mockCanvasRepo.getItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);
        when(() => mockCanvasRepo.getConnections(any()))
            .thenAnswer((_) async => <CanvasConnection>[]);
        when(() => mockCanvasRepo.getGameCanvasItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);
        when(() => mockCanvasRepo.getGameCanvasViewport(any()))
            .thenAnswer((_) async => null);
        when(() => mockCanvasRepo.getGameCanvasConnections(any()))
            .thenAnswer((_) async => <CanvasConnection>[]);
        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 10,
            externalId: 100,
            overrideCoverUrl: 'https://example.com/mine.png',
          ),
        ];

        final XcollFile full =
            await sutFull.createFullExport(collection, items, 1);
        final XcollFile light = sutFull.createLightExport(collection, items);

        expect(
          full.items.single['override_cover_url'],
          'https://example.com/mine.png',
        );
        expect(light.items.single.containsKey('override_cover_url'), isFalse);
      });

      test('должен включить collection canvas', () async {
        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[];

        const CanvasViewport viewport = CanvasViewport(
          collectionId: 1,
          scale: 0.8,
          offsetX: -100.0,
          offsetY: -50.0,
        );

        final CanvasItem canvasItem = CanvasItem(
          id: 1,
          collectionId: 1,
          itemType: CanvasItemType.game,
          itemRefId: 100,
          x: 100.0,
          y: 200.0,
          width: 160.0,
          height: 220.0,
          zIndex: 0,
          createdAt: testDate,
        );

        final CanvasConnection connection = CanvasConnection(
          id: 1,
          collectionId: 1,
          fromItemId: 1,
          toItemId: 2,
          style: ConnectionStyle.arrow,
          createdAt: testDate,
        );

        when(() => mockCanvasRepo.getViewport(1))
            .thenAnswer((_) async => viewport);
        when(() => mockCanvasRepo.getItems(1))
            .thenAnswer((_) async => <CanvasItem>[canvasItem]);
        when(() => mockCanvasRepo.getConnections(1))
            .thenAnswer((_) async => <CanvasConnection>[connection]);

        final XcollFile xcoll =
            await sutFull.createFullExport(collection, items, 1);

        expect(xcoll.canvas, isNotNull);
        expect(xcoll.canvas!.viewport, isNotNull);
        expect(xcoll.canvas!.viewport!['scale'], equals(0.8));
        expect(xcoll.canvas!.viewport!['offsetX'], equals(-100.0));
        expect(xcoll.canvas!.items.length, equals(1));
        expect(xcoll.canvas!.items[0]['type'], equals('game'));
        expect(xcoll.canvas!.connections.length, equals(1));
        expect(xcoll.canvas!.connections[0]['style'], equals('arrow'));
      });

      test('должен включить per-item canvas', () async {
        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(id: 10, externalId: 100),
        ];

        when(() => mockCanvasRepo.getViewport(any()))
            .thenAnswer((_) async => null);
        when(() => mockCanvasRepo.getItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);
        when(() => mockCanvasRepo.getConnections(any()))
            .thenAnswer((_) async => <CanvasConnection>[]);

        final CanvasItem perItemCanvasItem = CanvasItem(
          id: 50,
          collectionId: 1,
          collectionItemId: 10,
          itemType: CanvasItemType.text,
          x: 50.0,
          y: 75.0,
          zIndex: 0,
          data: const <String, dynamic>{'text': 'Notes'},
          createdAt: testDate,
        );

        when(() => mockCanvasRepo.getGameCanvasItems(10))
            .thenAnswer((_) async => <CanvasItem>[perItemCanvasItem]);
        when(() => mockCanvasRepo.getGameCanvasConnections(10))
            .thenAnswer((_) async => <CanvasConnection>[]);
        when(() => mockCanvasRepo.getGameCanvasViewport(10))
            .thenAnswer((_) async => null);

        final XcollFile xcoll =
            await sutFull.createFullExport(collection, items, 1);

        expect(xcoll.items[0].containsKey('_canvas'), isTrue);
        final Map<String, dynamic> perItemCanvas =
            xcoll.items[0]['_canvas'] as Map<String, dynamic>;
        final List<dynamic> canvasItems =
            perItemCanvas['items'] as List<dynamic>;
        expect(canvasItems, isNotEmpty);
        final Map<String, dynamic> firstCanvasItem =
            canvasItems[0] as Map<String, dynamic>;
        expect(firstCanvasItem['type'], equals('text'));
      });

      test('не должен включать _canvas если per-item canvas пуст', () async {
        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(id: 10, externalId: 100),
        ];

        when(() => mockCanvasRepo.getViewport(any()))
            .thenAnswer((_) async => null);
        when(() => mockCanvasRepo.getItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);
        when(() => mockCanvasRepo.getConnections(any()))
            .thenAnswer((_) async => <CanvasConnection>[]);
        when(() => mockCanvasRepo.getGameCanvasItems(10))
            .thenAnswer((_) async => <CanvasItem>[]);

        final XcollFile xcoll =
            await sutFull.createFullExport(collection, items, 1);

        expect(xcoll.items[0].containsKey('_canvas'), isFalse);
      });

      test('без canvasRepository should skip canvas', () async {
        final ExportService sutNoCanvas = ExportService();
        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[];

        final XcollFile xcoll =
            await sutNoCanvas.createFullExport(collection, items, 1);

        expect(xcoll.canvas, isNull);
        expect(xcoll.format, equals(ExportFormat.full));
      });
    });

    group('exportToJson', () {
      test('should return валидный v2 JSON', () {
        final Collection collection =
            createTestCollection(name: 'JSON Export');
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(externalId: 500, platformId: 20),
        ];

        final String json = sut.exportToJson(collection, items);

        final Map<String, dynamic> parsed =
            jsonDecode(json) as Map<String, dynamic>;

        expect(parsed['name'], equals('JSON Export'));
        expect(parsed['version'], equals(xcollFormatVersion));
        expect(parsed['format'], equals('light'));
        expect((parsed['items'] as List<dynamic>).length, equals(1));
      });

      test('should create форматированный JSON с отступами', () {
        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[];

        final String json = sut.exportToJson(collection, items);

        expect(json, contains('\n'));
        expect(json, contains('  '));
      });

      test('должен корректно экспортировать пустую коллекцию', () {
        final Collection collection = createTestCollection(name: 'Empty');
        final List<CollectionItem> items = <CollectionItem>[];

        final String json = sut.exportToJson(collection, items);
        final XcollFile restored = XcollFile.fromJsonString(json);

        expect(restored.name, equals('Empty'));
        expect(restored.version, equals(xcollFormatVersion));
        expect(restored.items, isEmpty);
      });

      test('should preserve все данные при round-trip', () {
        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            externalId: 111,
            platformId: 22,
            authorComment: 'Fantastic game',
            status: ItemStatus.completed,
          ),
        ];

        final String json = sut.exportToJson(collection, items);
        final XcollFile restored = XcollFile.fromJsonString(json);

        expect(restored.items[0]['external_id'], equals(111));
        expect(restored.items[0]['platform_id'], equals(22));
        expect(restored.items[0]['comment'], equals('Fantastic game'));
      });
    });

    group('exportToJsonFull', () {
      late MockCanvasRepository mockCanvasRepo;
      late ExportService sutFull;

      setUp(() {
        mockCanvasRepo = MockCanvasRepository();
        sutFull = ExportService(canvasRepository: mockCanvasRepo);
      });

      test('should return v2 full JSON', () async {
        final Collection collection = createTestCollection(name: 'Full');
        final List<CollectionItem> items = <CollectionItem>[];

        when(() => mockCanvasRepo.getViewport(any()))
            .thenAnswer((_) async => null);
        when(() => mockCanvasRepo.getItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);
        when(() => mockCanvasRepo.getConnections(any()))
            .thenAnswer((_) async => <CanvasConnection>[]);

        final String json =
            await sutFull.exportToJsonFull(collection, items, 1);

        final Map<String, dynamic> parsed =
            jsonDecode(json) as Map<String, dynamic>;

        expect(parsed['version'], equals(xcollFormatVersion));
        expect(parsed['format'], equals('full'));
        expect(parsed['name'], equals('Full'));
      });
    });

    group('images в full export', () {
      late MockCanvasRepository mockCanvasRepo;
      late MockImageCacheService mockImageCache;

      setUp(() {
        mockCanvasRepo = MockCanvasRepository();
        mockImageCache = MockImageCacheService();

        when(() => mockCanvasRepo.getViewport(any()))
            .thenAnswer((_) async => null);
        when(() => mockCanvasRepo.getItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);
        when(() => mockCanvasRepo.getConnections(any()))
            .thenAnswer((_) async => <CanvasConnection>[]);
      });

      test('должен собрать кэшированные обложки в images', () async {
        final Uint8List testBytes =
            Uint8List.fromList(<int>[137, 80, 78, 71, 13, 10, 26, 10]);
        when(() => mockImageCache.readImageBytes(
              ImageType.gameCover,
              '100',
            )).thenAnswer((_) async => testBytes);

        when(() => mockCanvasRepo.getGameCanvasItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);

        final ExportService sutImages = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(externalId: 100),
        ];

        final XcollFile xcoll =
            await sutImages.createFullExport(collection, items, 1);

        expect(xcoll.images.containsKey('game_covers/100'), isTrue);
        expect(xcoll.images['game_covers/100'], equals(base64Encode(testBytes)));
      });

      test('should skip элементы без кэшированных изображений',
          () async {
        when(() => mockImageCache.readImageBytes(any(), any()))
            .thenAnswer((_) async => null);

        when(() => mockCanvasRepo.getGameCanvasItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);

        final ExportService sutImages = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(externalId: 100),
        ];

        final XcollFile xcoll =
            await sutImages.createFullExport(collection, items, 1);

        expect(xcoll.images, isEmpty);
      });

      test('should skip дубли externalId', () async {
        final Uint8List testBytes = Uint8List.fromList(<int>[1, 2, 3]);
        when(() => mockImageCache.readImageBytes(
              ImageType.gameCover,
              '100',
            )).thenAnswer((_) async => testBytes);

        final ExportService sutImages = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(id: 1, externalId: 100),
          createTestCollectionItem(id: 2, externalId: 100),
        ];

        when(() => mockCanvasRepo.getGameCanvasItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);

        final XcollFile xcoll =
            await sutImages.createFullExport(collection, items, 1);

        expect(xcoll.images.length, equals(1));
        verify(() => mockImageCache.readImageBytes(
              ImageType.gameCover,
              '100',
            )).called(1);
      });

      test('должен включить все типы медиа', () async {
        final Uint8List gameBytes = Uint8List.fromList(<int>[1, 2, 3]);
        final Uint8List movieBytes = Uint8List.fromList(<int>[4, 5, 6]);
        final Uint8List tvShowBytes = Uint8List.fromList(<int>[7, 8, 9]);

        when(() => mockImageCache.readImageBytes(
              ImageType.gameCover,
              '100',
            )).thenAnswer((_) async => gameBytes);
        when(() => mockImageCache.readImageBytes(
              ImageType.moviePoster,
              'tmdb_200',
            )).thenAnswer((_) async => movieBytes);
        when(() => mockImageCache.readImageBytes(
              ImageType.tvShowPoster,
              'tmdb_300',
            )).thenAnswer((_) async => tvShowBytes);

        when(() => mockCanvasRepo.getGameCanvasItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);

        final ExportService sutImages = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.game,
            externalId: 100,
          ),
          createTestCollectionItem(
            id: 2,
            mediaType: MediaType.movie,
            externalId: 200,
            platformId: null,
          ),
          createTestCollectionItem(
            id: 3,
            mediaType: MediaType.tvShow,
            externalId: 300,
            platformId: null,
          ),
        ];

        final XcollFile xcoll =
            await sutImages.createFullExport(collection, items, 1);

        expect(xcoll.images.length, equals(3));
        expect(xcoll.images.containsKey('game_covers/100'), isTrue);
        expect(xcoll.images.containsKey('movie_posters/tmdb_200'), isTrue);
        expect(xcoll.images.containsKey('tv_show_posters/tmdb_300'), isTrue);
      });

      test('без imageCacheService should return пустой images', () async {
        when(() => mockCanvasRepo.getGameCanvasItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);

        final ExportService sutNoCache = ExportService(
          canvasRepository: mockCanvasRepo,
        );

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(externalId: 100),
        ];

        final XcollFile xcoll =
            await sutNoCache.createFullExport(collection, items, 1);

        expect(xcoll.images, isEmpty);
      });

      test('should use tvShowPoster для animation с tvShow platformId',
          () async {
        final Uint8List tvBytes = Uint8List.fromList(<int>[7, 8, 9]);
        when(() => mockImageCache.readImageBytes(
              ImageType.tvShowPoster,
              '500',
            )).thenAnswer((_) async => tvBytes);

        when(() => mockCanvasRepo.getGameCanvasItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);

        final ExportService sutImages = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.animation,
            externalId: 500,
            platformId: 1,
          ),
        ];

        final XcollFile xcoll =
            await sutImages.createFullExport(collection, items, 1);

        expect(xcoll.images.containsKey('tv_show_posters/500'), isTrue);
        expect(
          xcoll.images['tv_show_posters/500'],
          equals(base64Encode(tvBytes)),
        );
      });

      test('should use moviePoster для animation с movie platformId',
          () async {
        final Uint8List movieBytes = Uint8List.fromList(<int>[1, 2, 3]);
        when(() => mockImageCache.readImageBytes(
              ImageType.moviePoster,
              '600',
            )).thenAnswer((_) async => movieBytes);

        when(() => mockCanvasRepo.getGameCanvasItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);

        final ExportService sutImages = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.animation,
            externalId: 600,
            platformId: 0,
          ),
        ];

        final XcollFile xcoll =
            await sutImages.createFullExport(collection, items, 1);

        expect(xcoll.images.containsKey('movie_posters/600'), isTrue);
      });
    });

    group('canvas images в full export', () {
      late MockCanvasRepository mockCanvasRepo;
      late MockImageCacheService mockImageCache;

      setUp(() {
        mockCanvasRepo = MockCanvasRepository();
        mockImageCache = MockImageCacheService();

        when(() => mockCanvasRepo.getViewport(any()))
            .thenAnswer((_) async => null);
        when(() => mockCanvasRepo.getConnections(any()))
            .thenAnswer((_) async => <CanvasConnection>[]);
        when(() => mockCanvasRepo.getGameCanvasItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);
      });

      test('должен собрать canvas images из collection canvas', () async {
        final Uint8List canvasBytes = Uint8List.fromList(<int>[10, 20, 30]);
        const String testUrl = 'https://example.com/image.png';

        // Reproduce ExportService's FNV-1a 32-bit hash of testUrl.
        int hash = 0x811c9dc5;
        for (int i = 0; i < testUrl.length; i++) {
          hash ^= testUrl.codeUnitAt(i);
          hash = (hash * 0x01000193) & 0xFFFFFFFF;
        }
        final String expectedImageId =
            hash.toRadixString(16).padLeft(8, '0');

        final CanvasItem imageCanvasItem = CanvasItem(
          id: 1,
          collectionId: 1,
          itemType: CanvasItemType.image,
          x: 100.0,
          y: 200.0,
          data: const <String, dynamic>{'url': testUrl},
          createdAt: testDate,
        );

        when(() => mockCanvasRepo.getItems(1))
            .thenAnswer((_) async => <CanvasItem>[imageCanvasItem]);
        when(() => mockImageCache.readImageBytes(
              ImageType.canvasImage,
              expectedImageId,
            )).thenAnswer((_) async => canvasBytes);
        when(() => mockImageCache.readImageBytes(
              ImageType.gameCover,
              any(),
            )).thenAnswer((_) async => null);

        final ExportService sutImages = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        final Collection collection = createTestCollection();

        final XcollFile xcoll = await sutImages.createFullExport(
          collection,
          <CollectionItem>[],
          1,
        );

        final String expectedKey = 'canvas_images/$expectedImageId';
        expect(xcoll.images.containsKey(expectedKey), isTrue);
        expect(
          xcoll.images[expectedKey],
          equals(base64Encode(canvasBytes)),
        );
      });

      test('должен собрать canvas images из per-item canvas', () async {
        final Uint8List canvasBytes = Uint8List.fromList(<int>[40, 50, 60]);
        const String testUrl = 'https://example.com/per-item.png';

        int hash = 0x811c9dc5;
        for (int i = 0; i < testUrl.length; i++) {
          hash ^= testUrl.codeUnitAt(i);
          hash = (hash * 0x01000193) & 0xFFFFFFFF;
        }
        final String expectedImageId =
            hash.toRadixString(16).padLeft(8, '0');

        final CanvasItem perItemImageCanvasItem = CanvasItem(
          id: 2,
          collectionId: 1,
          collectionItemId: 10,
          itemType: CanvasItemType.image,
          x: 50.0,
          y: 75.0,
          data: const <String, dynamic>{'url': testUrl},
          createdAt: testDate,
        );

        when(() => mockCanvasRepo.getItems(1))
            .thenAnswer((_) async => <CanvasItem>[]);

        when(() => mockCanvasRepo.getGameCanvasItems(10))
            .thenAnswer((_) async => <CanvasItem>[perItemImageCanvasItem]);
        when(() => mockCanvasRepo.getGameCanvasConnections(10))
            .thenAnswer((_) async => <CanvasConnection>[]);
        when(() => mockCanvasRepo.getGameCanvasViewport(10))
            .thenAnswer((_) async => null);

        when(() => mockImageCache.readImageBytes(
              ImageType.canvasImage,
              expectedImageId,
            )).thenAnswer((_) async => canvasBytes);
        when(() => mockImageCache.readImageBytes(
              ImageType.gameCover,
              '100',
            )).thenAnswer((_) async => null);

        final ExportService sutImages = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(id: 10, externalId: 100),
        ];

        final XcollFile xcoll =
            await sutImages.createFullExport(collection, items, 1);

        final String expectedKey = 'canvas_images/$expectedImageId';
        expect(xcoll.images.containsKey(expectedKey), isTrue);
      });

      test('should skip не-image canvas items', () async {
        final CanvasItem textCanvasItem = CanvasItem(
          id: 1,
          collectionId: 1,
          itemType: CanvasItemType.text,
          x: 100.0,
          y: 200.0,
          data: const <String, dynamic>{'text': 'Hello'},
          createdAt: testDate,
        );

        when(() => mockCanvasRepo.getItems(1))
            .thenAnswer((_) async => <CanvasItem>[textCanvasItem]);

        final ExportService sutImages = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        final Collection collection = createTestCollection();

        final XcollFile xcoll = await sutImages.createFullExport(
          collection,
          <CollectionItem>[],
          1,
        );

        final bool hasCanvasImages = xcoll.images.keys
            .any((String k) => k.startsWith('canvas_images/'));
        expect(hasCanvasImages, isFalse);
      });

      test('should skip image canvas item без URL', () async {
        final CanvasItem imageNoUrl = CanvasItem(
          id: 1,
          collectionId: 1,
          itemType: CanvasItemType.image,
          x: 100.0,
          y: 200.0,
          data: const <String, dynamic>{'base64': 'abc123'},
          createdAt: testDate,
        );

        when(() => mockCanvasRepo.getItems(1))
            .thenAnswer((_) async => <CanvasItem>[imageNoUrl]);

        final ExportService sutImages = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        final Collection collection = createTestCollection();

        final XcollFile xcoll = await sutImages.createFullExport(
          collection,
          <CollectionItem>[],
          1,
        );

        final bool hasCanvasImages = xcoll.images.keys
            .any((String k) => k.startsWith('canvas_images/'));
        expect(hasCanvasImages, isFalse);
      });

      test('должен дедуплицировать одинаковые URL', () async {
        final Uint8List bytes = Uint8List.fromList(<int>[1, 2, 3]);
        const String url = 'https://example.com/same.png';

        int hash = 0x811c9dc5;
        for (int i = 0; i < url.length; i++) {
          hash ^= url.codeUnitAt(i);
          hash = (hash * 0x01000193) & 0xFFFFFFFF;
        }
        final String imageId = hash.toRadixString(16).padLeft(8, '0');

        final CanvasItem img1 = CanvasItem(
          id: 1,
          collectionId: 1,
          itemType: CanvasItemType.image,
          x: 0,
          y: 0,
          data: const <String, dynamic>{'url': url},
          createdAt: testDate,
        );
        final CanvasItem img2 = CanvasItem(
          id: 2,
          collectionId: 1,
          itemType: CanvasItemType.image,
          x: 100,
          y: 0,
          data: const <String, dynamic>{'url': url},
          createdAt: testDate,
        );

        when(() => mockCanvasRepo.getItems(1))
            .thenAnswer((_) async => <CanvasItem>[img1, img2]);
        when(() => mockImageCache.readImageBytes(
              ImageType.canvasImage,
              imageId,
            )).thenAnswer((_) async => bytes);

        final ExportService sutImages = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        final Collection collection = createTestCollection();

        final XcollFile xcoll = await sutImages.createFullExport(
          collection,
          <CollectionItem>[],
          1,
        );

        final int canvasImageCount = xcoll.images.keys
            .where((String k) => k.startsWith('canvas_images/'))
            .length;
        expect(canvasImageCount, equals(1));

        verify(() => mockImageCache.readImageBytes(
              ImageType.canvasImage,
              imageId,
            )).called(1);
      });

      test('should join cover images и canvas images', () async {
        final Uint8List coverBytes = Uint8List.fromList(<int>[1, 2, 3]);
        final Uint8List canvasBytes = Uint8List.fromList(<int>[4, 5, 6]);
        const String canvasUrl = 'https://example.com/canvas.png';

        int hash = 0x811c9dc5;
        for (int i = 0; i < canvasUrl.length; i++) {
          hash ^= canvasUrl.codeUnitAt(i);
          hash = (hash * 0x01000193) & 0xFFFFFFFF;
        }
        final String canvasImageId =
            hash.toRadixString(16).padLeft(8, '0');

        final CanvasItem imageCanvasItem = CanvasItem(
          id: 1,
          collectionId: 1,
          itemType: CanvasItemType.image,
          x: 0,
          y: 0,
          data: const <String, dynamic>{'url': canvasUrl},
          createdAt: testDate,
        );

        when(() => mockCanvasRepo.getItems(1))
            .thenAnswer((_) async => <CanvasItem>[imageCanvasItem]);
        when(() => mockCanvasRepo.getGameCanvasItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);

        when(() => mockImageCache.readImageBytes(
              ImageType.gameCover,
              '100',
            )).thenAnswer((_) async => coverBytes);
        when(() => mockImageCache.readImageBytes(
              ImageType.canvasImage,
              canvasImageId,
            )).thenAnswer((_) async => canvasBytes);

        final ExportService sutImages = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(id: 10, externalId: 100),
        ];

        final XcollFile xcoll =
            await sutImages.createFullExport(collection, items, 1);

        expect(xcoll.images.containsKey('game_covers/100'), isTrue);
        expect(
          xcoll.images.containsKey('canvas_images/$canvasImageId'),
          isTrue,
        );
        expect(xcoll.images.length, equals(2));
      });
    });

    group('v2 → XcollFile round-trip', () {
      test('light export → fromJsonString → поля сохранены', () {
        final Collection collection =
            createTestCollection(name: 'Round Trip');
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            mediaType: MediaType.game,
            externalId: 42,
            platformId: 6,
            status: ItemStatus.completed,
            authorComment: 'Best game',
          ),
          createTestCollectionItem(
            id: 2,
            mediaType: MediaType.tvShow,
            externalId: 1399,
            platformId: null,
            status: ItemStatus.inProgress,
            currentSeason: 2,
            currentEpisode: 8,
          ),
        ];

        final String json = sut.exportToJson(collection, items);
        final XcollFile restored = XcollFile.fromJsonString(json);

        expect(restored.version, equals(xcollFormatVersion));
        expect(restored.format, equals(ExportFormat.light));
        expect(restored.name, equals('Round Trip'));
        expect(restored.items.length, equals(2));

        final CollectionItem restoredGame =
            CollectionItem.fromExport(restored.items[0]);
        expect(restoredGame.mediaType, equals(MediaType.game));
        expect(restoredGame.externalId, equals(42));
        expect(restoredGame.platformId, equals(6));
        expect(restoredGame.status, equals(ItemStatus.notStarted));
        expect(restoredGame.authorComment, equals('Best game'));

        final CollectionItem restoredTvShow =
            CollectionItem.fromExport(restored.items[1]);
        expect(restoredTvShow.mediaType, equals(MediaType.tvShow));
        expect(restoredTvShow.currentSeason, equals(0));
        expect(restoredTvShow.currentEpisode, equals(0));
      });
    });

    group('media в full export', () {
      late MockCanvasRepository mockCanvasRepo;
      late MockImageCacheService mockImageCache;

      setUp(() {
        mockCanvasRepo = MockCanvasRepository();
        mockImageCache = MockImageCacheService();

        when(() => mockCanvasRepo.getViewport(any()))
            .thenAnswer((_) async => null);
        when(() => mockCanvasRepo.getItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);
        when(() => mockCanvasRepo.getConnections(any()))
            .thenAnswer((_) async => <CanvasConnection>[]);
        when(() => mockCanvasRepo.getGameCanvasItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);

        when(() => mockImageCache.readImageBytes(any(), any()))
            .thenAnswer((_) async => null);
      });

      test('должен включить game данные через toDb()', () async {
        final ExportService sutMedia = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        const Game testGame = Game(
          id: 42,
          name: 'Test Game',
          summary: 'A test game',
          genres: <String>['Action', 'RPG'],
          rating: 85.5,
        );

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.game,
            externalId: 42,
            game: testGame,
          ),
        ];

        final XcollFile xcoll =
            await sutMedia.createFullExport(collection, items, 1);

        expect(xcoll.media, isNotEmpty);
        final List<dynamic> games =
            xcoll.media['games'] as List<dynamic>;
        expect(games.length, equals(1));
        final Map<String, dynamic> gameData =
            games[0] as Map<String, dynamic>;
        expect(gameData['id'], equals(42));
        expect(gameData['name'], equals('Test Game'));
        expect(gameData['genres'], equals('Action|RPG'));
        expect(gameData.containsKey('cached_at'), isFalse);
      });

      test('keeps the cards of a collection holding only custom items',
          () async {
        final ExportService sutMedia = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );
        final List<CollectionItem> items = <CollectionItem>[
          for (final int id in <int>[55, 56])
            createTestCollectionItem(
              id: id,
              mediaType: MediaType.custom,
              externalId: id,
              customMedia: CustomMedia(id: id, title: 'Card $id'),
            ),
        ];

        final XcollFile xcoll = await sutMedia.createFullExport(
          createTestCollection(),
          items,
          1,
        );

        final List<dynamic> cards =
            xcoll.media['custom_items'] as List<dynamic>;
        expect(
          cards.map((dynamic c) => (c as Map<String, dynamic>)['id']),
          <int>[55, 56],
        );
      });

      test('должен включить movie данные через toDb()', () async {
        final ExportService sutMedia = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        const Movie testMovie = Movie(
          tmdbId: 550,
          title: 'Fight Club',
          overview: 'An insomniac office worker...',
          rating: 8.4,
        );

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.movie,
            externalId: 550,
            platformId: null,
            movie: testMovie,
          ),
        ];

        final XcollFile xcoll =
            await sutMedia.createFullExport(collection, items, 1);

        expect(xcoll.media, isNotEmpty);
        final List<dynamic> movies =
            xcoll.media['movies'] as List<dynamic>;
        expect(movies.length, equals(1));
        final Map<String, dynamic> movieData =
            movies[0] as Map<String, dynamic>;
        expect(movieData['tmdb_id'], equals(550));
        expect(movieData['title'], equals('Fight Club'));
        expect(movieData.containsKey('cached_at'), isFalse);
      });

      test('exports both providers of a shared movie id', () async {
        final ExportService sutMedia = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        const Movie tmdbMovie = Movie(tmdbId: 113, title: 'TMDB film');
        const Movie tvdbMovie = Movie(
          tmdbId: 113,
          title: 'TheTVDB film',
          source: DataSource.tvdb,
        );

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.movie,
            externalId: 113,
            platformId: null,
            source: DataSource.tmdb,
            movie: tmdbMovie,
          ),
          createTestCollectionItem(
            id: 2,
            mediaType: MediaType.movie,
            externalId: 113,
            platformId: null,
            source: DataSource.tvdb,
            movie: tvdbMovie,
          ),
        ];

        final XcollFile xcoll =
            await sutMedia.createFullExport(collection, items, 1);

        final List<dynamic> movies = xcoll.media['movies'] as List<dynamic>;
        expect(movies.length, equals(2));
        expect(
          movies
              .map((dynamic m) => (m as Map<String, dynamic>)['source'])
              .toSet(),
          equals(<String>{'tmdb', 'tvdb'}),
        );
      });

      test('должен включить tv_show данные через toDb()', () async {
        final ExportService sutMedia = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        const TvShow testTvShow = TvShow(
          tmdbId: 1399,
          title: 'Game of Thrones',
          totalSeasons: 8,
          totalEpisodes: 73,
        );

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.tvShow,
            externalId: 1399,
            platformId: null,
            tvShow: testTvShow,
          ),
        ];

        final XcollFile xcoll =
            await sutMedia.createFullExport(collection, items, 1);

        expect(xcoll.media, isNotEmpty);
        final List<dynamic> tvShows =
            xcoll.media['tv_shows'] as List<dynamic>;
        expect(tvShows.length, equals(1));
        final Map<String, dynamic> tvData =
            tvShows[0] as Map<String, dynamic>;
        expect(tvData['tmdb_id'], equals(1399));
        expect(tvData['title'], equals('Game of Thrones'));
        expect(tvData.containsKey('cached_at'), isFalse);
      });

      test('должен дедуплицировать по externalId', () async {
        final ExportService sutMedia = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        const Game testGame = Game(id: 42, name: 'Same Game');

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.game,
            externalId: 42,
            game: testGame,
          ),
          createTestCollectionItem(
            id: 2,
            mediaType: MediaType.game,
            externalId: 42,
            game: testGame,
          ),
        ];

        final XcollFile xcoll =
            await sutMedia.createFullExport(collection, items, 1);

        final List<dynamic> games =
            xcoll.media['games'] as List<dynamic>;
        expect(games.length, equals(1));
      });

      test('должен поместить animation tvShow в tv_shows', () async {
        final ExportService sutMedia = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        const TvShow animTvShow = TvShow(
          tmdbId: 999,
          title: 'Animated Series',
        );

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.animation,
            externalId: 999,
            platformId: AnimationSource.tvShow,
            tvShow: animTvShow,
          ),
        ];

        final XcollFile xcoll =
            await sutMedia.createFullExport(collection, items, 1);

        expect(xcoll.media.containsKey('games'), isFalse);
        expect(xcoll.media.containsKey('movies'), isFalse);
        final List<dynamic> tvShows =
            xcoll.media['tv_shows'] as List<dynamic>;
        expect(tvShows.length, equals(1));
        final Map<String, dynamic> data =
            tvShows[0] as Map<String, dynamic>;
        expect(data['tmdb_id'], equals(999));
      });

      test('должен поместить animation movie в movies', () async {
        final ExportService sutMedia = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        const Movie animMovie = Movie(
          tmdbId: 888,
          title: 'Animated Movie',
        );

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.animation,
            externalId: 888,
            platformId: AnimationSource.movie,
            movie: animMovie,
          ),
        ];

        final XcollFile xcoll =
            await sutMedia.createFullExport(collection, items, 1);

        expect(xcoll.media.containsKey('games'), isFalse);
        expect(xcoll.media.containsKey('tv_shows'), isFalse);
        final List<dynamic> movies =
            xcoll.media['movies'] as List<dynamic>;
        expect(movies.length, equals(1));
        final Map<String, dynamic> data =
            movies[0] as Map<String, dynamic>;
        expect(data['tmdb_id'], equals(888));
      });

      test('should skip элементы без joined данных', () async {
        final ExportService sutMedia = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.game,
            externalId: 42,
            // Omit `game` to simulate missing joined data.
          ),
        ];

        final XcollFile xcoll =
            await sutMedia.createFullExport(collection, items, 1);

        expect(xcoll.media, isEmpty);
      });

      test('should return пустой media when empty items', () async {
        final ExportService sutMedia = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[];

        final XcollFile xcoll =
            await sutMedia.createFullExport(collection, items, 1);

        expect(xcoll.media, isEmpty);
      });

      test('должен собрать смешанные типы медиа', () async {
        final ExportService sutMedia = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        const Game testGame = Game(id: 42, name: 'Game');
        const Movie testMovie = Movie(tmdbId: 550, title: 'Movie');
        const TvShow testTvShow = TvShow(tmdbId: 1399, title: 'TV');

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.game,
            externalId: 42,
            game: testGame,
          ),
          createTestCollectionItem(
            id: 2,
            mediaType: MediaType.movie,
            externalId: 550,
            platformId: null,
            movie: testMovie,
          ),
          createTestCollectionItem(
            id: 3,
            mediaType: MediaType.tvShow,
            externalId: 1399,
            platformId: null,
            tvShow: testTvShow,
          ),
        ];

        final XcollFile xcoll =
            await sutMedia.createFullExport(collection, items, 1);

        expect(xcoll.media, isNotEmpty);
        expect((xcoll.media['games'] as List<dynamic>).length, equals(1));
        expect((xcoll.media['movies'] as List<dynamic>).length, equals(1));
        expect(
            (xcoll.media['tv_shows'] as List<dynamic>).length, equals(1));
      });
    });

    group('tv_seasons в full export', () {
      late MockCanvasRepository mockCanvasRepo;
      late MockImageCacheService mockImageCache;
      late MockDatabaseService mockDatabase;
      late MockTvShowDao mockTvShowDao;
      late MockTierListDao mockTierListDao;
      late MockGlobalTagDao mockTagDao;

      setUp(() {
        mockCanvasRepo = MockCanvasRepository();
        mockImageCache = MockImageCacheService();
        mockDatabase = MockDatabaseService();
        mockTvShowDao = MockTvShowDao();
        when(() => mockDatabase.tvShowDao).thenReturn(mockTvShowDao);
        mockTierListDao = MockTierListDao();
        mockTagDao = MockGlobalTagDao();

        when(() => mockCanvasRepo.getViewport(any()))
            .thenAnswer((_) async => null);
        when(() => mockCanvasRepo.getItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);
        when(() => mockCanvasRepo.getConnections(any()))
            .thenAnswer((_) async => <CanvasConnection>[]);
        when(() => mockCanvasRepo.getGameCanvasItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);
        when(() => mockImageCache.readImageBytes(any(), any()))
            .thenAnswer((_) async => null);
        when(() => mockTvShowDao.getEpisodesByShowId(any(), any()))
            .thenAnswer((_) async => <TvEpisode>[]);
        when(() => mockDatabase.tierListDao).thenReturn(mockTierListDao);
        when(() => mockTierListDao.getTierListsByCollection(any()))
            .thenAnswer((_) async => <TierList>[]);
        when(() => mockDatabase.globalTagDao).thenReturn(mockTagDao);
        when(() => mockTagDao.getAll()).thenAnswer((_) async => <Tag>[]);
        when(() => mockTagDao.getTagIdsForItems(any<List<int>>()))
            .thenAnswer((_) async => <int, List<int>>{});
      });

      test('должен включить tv_seasons для tvShow элементов', () async {
        const List<TvSeason> testSeasons = <TvSeason>[
          TvSeason(
            tmdbShowId: 1399,
            seasonNumber: 1,
            name: 'Season 1',
            episodeCount: 10,
            airDate: '2011-04-17',
          ),
          TvSeason(
            tmdbShowId: 1399,
            seasonNumber: 2,
            name: 'Season 2',
            episodeCount: 10,
          ),
        ];

        when(() => mockTvShowDao.getTvSeasonsByShowId(DataSource.tmdb, 1399))
            .thenAnswer((_) async => testSeasons);

        final ExportService sutMedia = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
          database: mockDatabase,
        );

        const TvShow testTvShow = TvShow(tmdbId: 1399, title: 'GoT');

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.tvShow,
            externalId: 1399,
            platformId: null,
            tvShow: testTvShow,
          ),
        ];

        final XcollFile xcoll =
            await sutMedia.createFullExport(collection, items, 1);

        expect(xcoll.media.containsKey('tv_seasons'), isTrue);
        final List<dynamic> seasons =
            xcoll.media['tv_seasons'] as List<dynamic>;
        expect(seasons.length, equals(2));
        final Map<String, dynamic> s1 =
            seasons[0] as Map<String, dynamic>;
        expect(s1['tmdb_show_id'], equals(1399));
        expect(s1['season_number'], equals(1));
        expect(s1['name'], equals('Season 1'));
        expect(s1['episode_count'], equals(10));
      });

      test('should export the folder of a filed tag', () async {
        when(() => mockTvShowDao.getTvSeasonsByShowId(any(), any()))
            .thenAnswer((_) async => <TvSeason>[]);
        when(() => mockTagDao.getAll()).thenAnswer((_) async => <Tag>[
              createTestTag(id: 4, name: 'RPG', folderId: 7),
              createTestTag(id: 5, name: 'Loose', sortOrder: 1),
            ]);
        when(() => mockTagDao.getTagIdsForItems(any<List<int>>()))
            .thenAnswer((_) async => <int, List<int>>{
                  1: <int>[4, 5],
                });
        when(() => mockTagDao.getFolders()).thenAnswer((_) async =>
            <TagFolder>[createTestTagFolder(id: 7, name: 'Genres', color: 9)]);

        final ExportService sutMedia = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
          database: mockDatabase,
        );
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.tvShow,
            externalId: 1399,
            platformId: null,
            tvShow: const TvShow(tmdbId: 1399, title: 'GoT'),
          ),
        ];

        final XcollFile xcoll =
            await sutMedia.createFullExport(createTestCollection(), items, 1);

        final List<Map<String, dynamic>> tags = xcoll.tags!;
        expect(tags.first['folder'], 'Genres');
        expect(tags.first['folder_color'], 9);
        expect(tags.last.containsKey('folder'), isFalse);
      });

      test('не должен включить tv_seasons когда сезонов нет', () async {
        when(() => mockTvShowDao.getTvSeasonsByShowId(any(), any()))
            .thenAnswer((_) async => <TvSeason>[]);

        final ExportService sutMedia = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
          database: mockDatabase,
        );

        const TvShow testTvShow = TvShow(tmdbId: 1399, title: 'GoT');

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.tvShow,
            externalId: 1399,
            platformId: null,
            tvShow: testTvShow,
          ),
        ];

        final XcollFile xcoll =
            await sutMedia.createFullExport(collection, items, 1);

        expect(xcoll.media.containsKey('tv_seasons'), isFalse);
      });

      test('должен включить tv_seasons для animation tvShow', () async {
        const List<TvSeason> testSeasons = <TvSeason>[
          TvSeason(
            tmdbShowId: 999,
            seasonNumber: 1,
            name: 'Season 1',
            episodeCount: 26,
          ),
        ];

        when(() => mockTvShowDao.getTvSeasonsByShowId(DataSource.tmdb, 999))
            .thenAnswer((_) async => testSeasons);

        final ExportService sutMedia = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
          database: mockDatabase,
        );

        const TvShow animTvShow = TvShow(tmdbId: 999, title: 'Anime');

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.animation,
            externalId: 999,
            platformId: AnimationSource.tvShow,
            tvShow: animTvShow,
          ),
        ];

        final XcollFile xcoll =
            await sutMedia.createFullExport(collection, items, 1);

        expect(xcoll.media.containsKey('tv_seasons'), isTrue);
        final List<dynamic> seasons =
            xcoll.media['tv_seasons'] as List<dynamic>;
        expect(seasons.length, equals(1));
        final Map<String, dynamic> s1 =
            seasons[0] as Map<String, dynamic>;
        expect(s1['tmdb_show_id'], equals(999));
      });

      test('не должен запрашивать сезоны для animation movie', () async {
        final ExportService sutMedia = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
          database: mockDatabase,
        );

        const Movie animMovie = Movie(tmdbId: 888, title: 'Animated Film');

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.animation,
            externalId: 888,
            platformId: AnimationSource.movie,
            movie: animMovie,
          ),
        ];

        final XcollFile xcoll =
            await sutMedia.createFullExport(collection, items, 1);

        expect(xcoll.media.containsKey('tv_seasons'), isFalse);
        verifyNever(() => mockTvShowDao.getTvSeasonsByShowId(any(), any()));
      });

      test('без database should skip tv_seasons', () async {
        final ExportService sutMedia = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        const TvShow testTvShow = TvShow(tmdbId: 1399, title: 'GoT');

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.tvShow,
            externalId: 1399,
            platformId: null,
            tvShow: testTvShow,
          ),
        ];

        final XcollFile xcoll =
            await sutMedia.createFullExport(collection, items, 1);

        expect(xcoll.media.containsKey('tv_seasons'), isFalse);
      });

      test('должен дедуплицировать tvShow ID при сборе сезонов', () async {
        const List<TvSeason> testSeasons = <TvSeason>[
          TvSeason(tmdbShowId: 1399, seasonNumber: 1, name: 'S1'),
        ];

        when(() => mockTvShowDao.getTvSeasonsByShowId(DataSource.tmdb, 1399))
            .thenAnswer((_) async => testSeasons);

        final ExportService sutMedia = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
          database: mockDatabase,
        );

        const TvShow testTvShow = TvShow(tmdbId: 1399, title: 'GoT');

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.tvShow,
            externalId: 1399,
            platformId: null,
            tvShow: testTvShow,
          ),
          createTestCollectionItem(
            id: 2,
            mediaType: MediaType.animation,
            externalId: 1399,
            platformId: AnimationSource.tvShow,
            tvShow: testTvShow,
          ),
        ];

        final XcollFile xcoll =
            await sutMedia.createFullExport(collection, items, 1);

        verify(() => mockTvShowDao.getTvSeasonsByShowId(DataSource.tmdb, 1399)).called(1);
        final List<dynamic> seasons =
            xcoll.media['tv_seasons'] as List<dynamic>;
        expect(seasons.length, equals(1));
      });
    });

    group('tv_episodes в full export', () {
      late MockCanvasRepository mockCanvasRepo;
      late MockImageCacheService mockImageCache;
      late MockDatabaseService mockDatabase;
      late MockTvShowDao mockTvShowDao;
      late MockTierListDao mockTierListDao;
      late MockGlobalTagDao mockTagDao;

      setUp(() {
        mockCanvasRepo = MockCanvasRepository();
        mockImageCache = MockImageCacheService();
        mockDatabase = MockDatabaseService();
        mockTvShowDao = MockTvShowDao();
        when(() => mockDatabase.tvShowDao).thenReturn(mockTvShowDao);
        mockTierListDao = MockTierListDao();
        mockTagDao = MockGlobalTagDao();

        when(() => mockCanvasRepo.getViewport(any()))
            .thenAnswer((_) async => null);
        when(() => mockCanvasRepo.getItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);
        when(() => mockCanvasRepo.getConnections(any()))
            .thenAnswer((_) async => <CanvasConnection>[]);
        when(() => mockCanvasRepo.getGameCanvasItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);
        when(() => mockImageCache.readImageBytes(any(), any()))
            .thenAnswer((_) async => null);
        when(() => mockTvShowDao.getTvSeasonsByShowId(any(), any()))
            .thenAnswer((_) async => <TvSeason>[]);
        when(() => mockTvShowDao.getEpisodesByShowId(any(), any()))
            .thenAnswer((_) async => <TvEpisode>[]);
        when(() => mockDatabase.tierListDao).thenReturn(mockTierListDao);
        when(() => mockTierListDao.getTierListsByCollection(any()))
            .thenAnswer((_) async => <TierList>[]);
        when(() => mockDatabase.globalTagDao).thenReturn(mockTagDao);
        when(() => mockTagDao.getAll()).thenAnswer((_) async => <Tag>[]);
        when(() => mockTagDao.getTagIdsForItems(any<List<int>>()))
            .thenAnswer((_) async => <int, List<int>>{});
      });

      test('должен включить tv_episodes для tvShow элементов', () async {
        const List<TvEpisode> testEpisodes = <TvEpisode>[
          TvEpisode(
            tmdbShowId: 1399,
            seasonNumber: 1,
            episodeNumber: 1,
            name: 'Winter Is Coming',
            overview: 'First episode',
            airDate: '2011-04-17',
            runtime: 62,
          ),
          TvEpisode(
            tmdbShowId: 1399,
            seasonNumber: 1,
            episodeNumber: 2,
            name: 'The Kingsroad',
            runtime: 56,
          ),
        ];

        when(() => mockTvShowDao.getEpisodesByShowId(DataSource.tmdb, 1399))
            .thenAnswer((_) async => testEpisodes);

        final ExportService sut = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
          database: mockDatabase,
        );

        const TvShow testTvShow = TvShow(tmdbId: 1399, title: 'GoT');

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.tvShow,
            externalId: 1399,
            platformId: null,
            tvShow: testTvShow,
          ),
        ];

        final XcollFile xcoll =
            await sut.createFullExport(collection, items, 1);

        expect(xcoll.media.containsKey('tv_episodes'), isTrue);
        final List<dynamic> episodes =
            xcoll.media['tv_episodes'] as List<dynamic>;
        expect(episodes.length, equals(2));
        final Map<String, dynamic> ep1 =
            episodes[0] as Map<String, dynamic>;
        expect(ep1['tmdb_show_id'], equals(1399));
        expect(ep1['episode_number'], equals(1));
        expect(ep1['name'], equals('Winter Is Coming'));
        expect(ep1.containsKey('cached_at'), isFalse);
      });

      test('не должен включить tv_episodes когда эпизодов нет', () async {
        final ExportService sut = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
          database: mockDatabase,
        );

        const TvShow testTvShow = TvShow(tmdbId: 1399, title: 'GoT');

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.tvShow,
            externalId: 1399,
            platformId: null,
            tvShow: testTvShow,
          ),
        ];

        final XcollFile xcoll =
            await sut.createFullExport(collection, items, 1);

        expect(xcoll.media.containsKey('tv_episodes'), isFalse);
      });

      test('должен дедуплицировать запрос эпизодов по tvShow ID', () async {
        const List<TvEpisode> testEpisodes = <TvEpisode>[
          TvEpisode(
            tmdbShowId: 1399,
            seasonNumber: 1,
            episodeNumber: 1,
            name: 'Ep1',
          ),
        ];

        when(() => mockTvShowDao.getEpisodesByShowId(DataSource.tmdb, 1399))
            .thenAnswer((_) async => testEpisodes);

        final ExportService sut = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
          database: mockDatabase,
        );

        const TvShow testTvShow = TvShow(tmdbId: 1399, title: 'GoT');

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.tvShow,
            externalId: 1399,
            platformId: null,
            tvShow: testTvShow,
          ),
          createTestCollectionItem(
            id: 2,
            mediaType: MediaType.animation,
            externalId: 1399,
            platformId: AnimationSource.tvShow,
            tvShow: testTvShow,
          ),
        ];

        final XcollFile xcoll =
            await sut.createFullExport(collection, items, 1);

        verify(() => mockTvShowDao.getEpisodesByShowId(DataSource.tmdb, 1399)).called(1);
        expect(xcoll.media.containsKey('tv_episodes'), isTrue);
      });

      test('should include seasons and episodes for kitsu anime', () async {
        when(() => mockTvShowDao.getTvSeasonsByShowId(DataSource.kitsu, 244))
            .thenAnswer(
          (_) async => const <TvSeason>[
            TvSeason(
              tmdbShowId: 244,
              seasonNumber: 1,
              source: DataSource.kitsu,
            ),
          ],
        );
        when(() => mockTvShowDao.getEpisodesByShowId(DataSource.kitsu, 244))
            .thenAnswer(
          (_) async => const <TvEpisode>[
            TvEpisode(
              tmdbShowId: 244,
              seasonNumber: 1,
              episodeNumber: 1,
              name: 'Pilot',
              runtime: 24,
              source: DataSource.kitsu,
            ),
          ],
        );
        final ExportService sut = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
          database: mockDatabase,
        );

        final XcollFile xcoll = await sut.createFullExport(
          createTestCollection(),
          <CollectionItem>[
            createTestCollectionItem(
              id: 1,
              mediaType: MediaType.anime,
              externalId: 244,
              source: DataSource.kitsu,
              anime: createTestAnime(id: 244, source: DataSource.kitsu),
            ),
          ],
          1,
        );

        final List<dynamic> episodes =
            xcoll.media['tv_episodes'] as List<dynamic>;
        final Map<String, dynamic> episode =
            episodes.single as Map<String, dynamic>;
        expect(episode['source'], DataSource.kitsu.name);
        expect(episode['runtime'], 24);
        final List<dynamic> seasons = xcoll.media['tv_seasons'] as List<dynamic>;
        expect(seasons, hasLength(1));
      });

      test('should not query the episode cache for anilist anime', () async {
        final ExportService sut = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
          database: mockDatabase,
        );

        await sut.createFullExport(
          createTestCollection(),
          <CollectionItem>[
            createTestCollectionItem(
              id: 1,
              mediaType: MediaType.anime,
              externalId: 21,
              source: DataSource.anilist,
              anime: createTestAnime(id: 21),
            ),
          ],
          1,
        );

        verifyNever(() => mockTvShowDao.getEpisodesByShowId(any(), any()));
      });
    });

    group('platforms в full export', () {
      late MockCanvasRepository mockCanvasRepo;
      late MockImageCacheService mockImageCache;
      late MockDatabaseService mockDatabase;
      late MockGameDao mockGameDao;
      late MockTierListDao mockTierListDao;
      late MockGlobalTagDao mockTagDao;

      setUp(() {
        mockCanvasRepo = MockCanvasRepository();
        mockImageCache = MockImageCacheService();
        mockDatabase = MockDatabaseService();
        mockGameDao = MockGameDao();
        when(() => mockDatabase.gameDao).thenReturn(mockGameDao);
        mockTierListDao = MockTierListDao();
        mockTagDao = MockGlobalTagDao();

        when(() => mockCanvasRepo.getViewport(any()))
            .thenAnswer((_) async => null);
        when(() => mockCanvasRepo.getItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);
        when(() => mockCanvasRepo.getConnections(any()))
            .thenAnswer((_) async => <CanvasConnection>[]);
        when(() => mockCanvasRepo.getGameCanvasItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);
        when(() => mockImageCache.readImageBytes(any(), any()))
            .thenAnswer((_) async => null);
        when(() => mockDatabase.tierListDao).thenReturn(mockTierListDao);
        when(() => mockTierListDao.getTierListsByCollection(any()))
            .thenAnswer((_) async => <TierList>[]);
        when(() => mockDatabase.globalTagDao).thenReturn(mockTagDao);
        when(() => mockTagDao.getAll()).thenAnswer((_) async => <Tag>[]);
        when(() => mockTagDao.getTagIdsForItems(any<List<int>>()))
            .thenAnswer((_) async => <int, List<int>>{});
      });

      test('должен включить platforms для game элементов', () async {
        const List<Platform> testPlatforms = <Platform>[
          Platform(id: 6, name: 'PC (Microsoft Windows)', abbreviation: 'PC'),
          Platform(id: 48, name: 'PlayStation 4', abbreviation: 'PS4'),
        ];

        when(() => mockGameDao.getPlatformsByIds(any()))
            .thenAnswer((_) async => testPlatforms);

        final ExportService sutMedia = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
          database: mockDatabase,
        );

        const Game testGame = Game(
          id: 42,
          name: 'Test Game',
          platformIds: <int>[6, 48],
        );

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.game,
            externalId: 42,
            game: testGame,
          ),
        ];

        final XcollFile xcoll =
            await sutMedia.createFullExport(collection, items, 1);

        expect(xcoll.media.containsKey('platforms'), isTrue);
        final List<dynamic> platforms =
            xcoll.media['platforms'] as List<dynamic>;
        expect(platforms.length, equals(2));
        final Map<String, dynamic> p1 =
            platforms[0] as Map<String, dynamic>;
        expect(p1['id'], equals(6));
        expect(p1['name'], equals('PC (Microsoft Windows)'));
        expect(p1['abbreviation'], equals('PC'));
      });

      test('не должен включить platforms для игр без platformIds', () async {
        final ExportService sutMedia = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
          database: mockDatabase,
        );

        const Game testGame = Game(id: 42, name: 'Test Game');

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.game,
            externalId: 42,
            game: testGame,
          ),
        ];

        final XcollFile xcoll =
            await sutMedia.createFullExport(collection, items, 1);

        expect(xcoll.media.containsKey('platforms'), isFalse);
        verifyNever(() => mockGameDao.getPlatformsByIds(any()));
      });

      test('не должен включить platforms без database', () async {
        final ExportService sutMedia = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
        );

        const Game testGame = Game(
          id: 42,
          name: 'Test Game',
          platformIds: <int>[6],
        );

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.game,
            externalId: 42,
            game: testGame,
          ),
        ];

        final XcollFile xcoll =
            await sutMedia.createFullExport(collection, items, 1);

        expect(xcoll.media.containsKey('platforms'), isFalse);
      });

      test('должен дедуплицировать platformIds из разных игр', () async {
        const List<Platform> testPlatforms = <Platform>[
          Platform(id: 6, name: 'PC', abbreviation: 'PC'),
          Platform(id: 48, name: 'PS4', abbreviation: 'PS4'),
        ];

        when(() => mockGameDao.getPlatformsByIds(any()))
            .thenAnswer((_) async => testPlatforms);

        final ExportService sutMedia = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
          database: mockDatabase,
        );

        const Game game1 = Game(
          id: 42,
          name: 'Game 1',
          platformIds: <int>[6, 48],
        );
        const Game game2 = Game(
          id: 43,
          name: 'Game 2',
          // platformId 48 overlaps with game1 to exercise dedup.
          platformIds: <int>[48],
        );

        final Collection collection = createTestCollection();
        final List<CollectionItem> items = <CollectionItem>[
          createTestCollectionItem(
            id: 1,
            mediaType: MediaType.game,
            externalId: 42,
            game: game1,
          ),
          createTestCollectionItem(
            id: 2,
            mediaType: MediaType.game,
            externalId: 43,
            game: game2,
          ),
        ];

        final XcollFile xcoll =
            await sutMedia.createFullExport(collection, items, 1);

        expect(xcoll.media.containsKey('platforms'), isTrue);
        verify(() => mockGameDao.getPlatformsByIds(any())).called(1);
      });
    });

    group('item marks in full export', () {
      late MockCanvasRepository mockCanvasRepo;
      late MockImageCacheService mockImageCache;
      late MockDatabaseService mockDatabase;
      late MockTvShowDao mockTvShowDao;
      late MockItemMarkDao mockItemMarkDao;
      late MockTierListDao mockTierListDao;
      late MockGlobalTagDao mockTagDao;
      late ExportService sutMarks;

      setUp(() {
        mockCanvasRepo = MockCanvasRepository();
        mockImageCache = MockImageCacheService();
        mockDatabase = MockDatabaseService();
        mockTvShowDao = MockTvShowDao();
        mockItemMarkDao = MockItemMarkDao();
        mockTierListDao = MockTierListDao();
        mockTagDao = MockGlobalTagDao();

        when(() => mockDatabase.tvShowDao).thenReturn(mockTvShowDao);
        when(() => mockDatabase.itemMarkDao).thenReturn(mockItemMarkDao);
        when(() => mockDatabase.tierListDao).thenReturn(mockTierListDao);
        when(() => mockDatabase.globalTagDao).thenReturn(mockTagDao);

        when(() => mockCanvasRepo.getViewport(any()))
            .thenAnswer((_) async => null);
        when(() => mockCanvasRepo.getItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);
        when(() => mockCanvasRepo.getConnections(any()))
            .thenAnswer((_) async => <CanvasConnection>[]);
        when(() => mockCanvasRepo.getGameCanvasItems(any()))
            .thenAnswer((_) async => <CanvasItem>[]);
        when(() => mockImageCache.readImageBytes(any(), any()))
            .thenAnswer((_) async => null);
        when(() => mockTvShowDao.getTvSeasonsByShowId(any(), any()))
            .thenAnswer((_) async => <TvSeason>[]);
        when(() => mockTvShowDao.getEpisodesByShowId(any(), any()))
            .thenAnswer((_) async => <TvEpisode>[]);
        when(() => mockTvShowDao.getWatchedEpisodes(any(), any(), any()))
            .thenAnswer((_) async => <(int, int), DateTime?>{});
        when(() => mockTierListDao.getTierListsByCollection(any()))
            .thenAnswer((_) async => <TierList>[]);
        when(() => mockTagDao.getAll()).thenAnswer((_) async => <Tag>[]);
        when(() => mockTagDao.getTagIdsForItems(any<List<int>>()))
            .thenAnswer((_) async => <int, List<int>>{});

        sutMarks = ExportService(
          canvasRepository: mockCanvasRepo,
          imageCacheService: mockImageCache,
          database: mockDatabase,
        );
      });

      List<CollectionItem> twoTvItems() => <CollectionItem>[
            createTestCollectionItem(
              id: 1,
              mediaType: MediaType.tvShow,
              externalId: 1399,
              platformId: null,
              tvShow: const TvShow(tmdbId: 1399, title: 'GoT'),
            ),
            createTestCollectionItem(
              id: 2,
              mediaType: MediaType.tvShow,
              externalId: 1400,
              platformId: null,
              tvShow: const TvShow(tmdbId: 1400, title: 'Other'),
            ),
          ];

      test('should attach _marks only to items that have marks', () async {
        when(() => mockItemMarkDao.getMarksForItems(any())).thenAnswer(
          (_) async => <ItemMark>[
            ItemMark(
              id: 1,
              itemId: 1,
              unitType: kUnitEpisode,
              parentNumber: 2,
              unitNumber: 5,
              isFavorite: true,
              userComment: 'loved it',
              likedAt: DateTime.fromMillisecondsSinceEpoch(1700000000000),
              updatedAt: DateTime.fromMillisecondsSinceEpoch(1700000005000),
            ),
          ],
        );

        final XcollFile xcoll = await sutMarks.createFullExport(
          createTestCollection(),
          twoTvItems(),
          1,
          includeUserData: true,
        );

        // The DAO must be asked only for the exported items' ids.
        verify(() => mockItemMarkDao.getMarksForItems(<int>[1, 2])).called(1);

        final List<dynamic> marks =
            xcoll.items[0]['_marks'] as List<dynamic>;
        expect(marks, hasLength(1));
        final Map<String, dynamic> mark = marks[0] as Map<String, dynamic>;
        expect(mark['unit_type'], kUnitEpisode);
        expect(mark['parent_number'], 2);
        expect(mark['unit_number'], 5);
        expect(mark['is_favorite'], 1);
        expect(mark['user_comment'], 'loved it');
        expect(mark['liked_at'], 1700000000);
        expect(mark['updated_at'], 1700000005);
        expect(xcoll.items[1].containsKey('_marks'), isFalse);
      });

      test('should skip marks when includeUserData is false', () async {
        final XcollFile xcoll = await sutMarks.createFullExport(
          createTestCollection(),
          twoTvItems(),
          1,
        );

        expect(xcoll.items[0].containsKey('_marks'), isFalse);
        verifyNever(() => mockItemMarkDao.getMarksForItems(any()));
      });

      test('should attach _watched_episodes scoped to the export collection',
          () async {
        when(() => mockItemMarkDao.getMarksForItems(any()))
            .thenAnswer((_) async => <ItemMark>[]);
        when(() => mockTvShowDao.getWatchedEpisodes(1, DataSource.tmdb, 1399))
            .thenAnswer(
          (_) async => <(int, int), DateTime?>{
            (1, 1): DateTime.fromMillisecondsSinceEpoch(1700000000000),
            (1, 2): null,
          },
        );

        final XcollFile xcoll = await sutMarks.createFullExport(
          createTestCollection(),
          twoTvItems(),
          1,
          includeUserData: true,
        );

        verify(() => mockTvShowDao.getWatchedEpisodes(1, DataSource.tmdb, 1399))
            .called(1);
        verify(() => mockTvShowDao.getWatchedEpisodes(1, DataSource.tmdb, 1400))
            .called(1);

        final List<dynamic> watched =
            xcoll.items[0]['_watched_episodes'] as List<dynamic>;
        expect(watched, hasLength(2));
        final Map<String, dynamic> first = watched[0] as Map<String, dynamic>;
        expect(first['season'], 1);
        expect(first['episode'], 1);
        expect(first['watched_at'], 1700000000);
        final Map<String, dynamic> second = watched[1] as Map<String, dynamic>;
        expect(second['episode'], 2);
        expect(second['watched_at'], isNull);
        // The show with no marks must not carry the key at all.
        expect(xcoll.items[1].containsKey('_watched_episodes'), isFalse);
      });

      test('should attach _watched_episodes for kitsu anime', () async {
        when(() => mockItemMarkDao.getMarksForItems(any()))
            .thenAnswer((_) async => <ItemMark>[]);
        when(() => mockTvShowDao.getWatchedEpisodes(1, DataSource.kitsu, 244))
            .thenAnswer(
          (_) async => <(int, int), DateTime?>{
            (2, 21): DateTime.fromMillisecondsSinceEpoch(1700000000000),
          },
        );

        final XcollFile xcoll = await sutMarks.createFullExport(
          createTestCollection(),
          <CollectionItem>[
            createTestCollectionItem(
              id: 1,
              mediaType: MediaType.anime,
              externalId: 244,
              source: DataSource.kitsu,
              anime: createTestAnime(id: 244, source: DataSource.kitsu),
            ),
          ],
          1,
          includeUserData: true,
        );

        final List<dynamic> watched =
            xcoll.items[0]['_watched_episodes'] as List<dynamic>;
        expect(watched, hasLength(1));
        expect((watched[0] as Map<String, dynamic>)['season'], 2);
        expect((watched[0] as Map<String, dynamic>)['episode'], 21);
      });

      test('should not query watched episodes for anilist anime', () async {
        when(() => mockItemMarkDao.getMarksForItems(any()))
            .thenAnswer((_) async => <ItemMark>[]);

        await sutMarks.createFullExport(
          createTestCollection(),
          <CollectionItem>[
            createTestCollectionItem(
              id: 1,
              mediaType: MediaType.anime,
              externalId: 600,
              source: DataSource.anilist,
              anime: createTestAnime(source: DataSource.anilist),
            ),
          ],
          1,
          includeUserData: true,
        );

        verifyNever(
            () => mockTvShowDao.getWatchedEpisodes(any(), any(), any()));
      });

      test('should not query watched episodes for non-tv items', () async {
        when(() => mockItemMarkDao.getMarksForItems(any()))
            .thenAnswer((_) async => <ItemMark>[]);

        await sutMarks.createFullExport(
          createTestCollection(),
          <CollectionItem>[
            createTestCollectionItem(id: 1, mediaType: MediaType.game),
          ],
          1,
          includeUserData: true,
        );

        verifyNever(
            () => mockTvShowDao.getWatchedEpisodes(any(), any(), any()));
      });

      test('should skip watched episodes when includeUserData is false',
          () async {
        await sutMarks.createFullExport(
          createTestCollection(),
          twoTvItems(),
          1,
        );

        verifyNever(
            () => mockTvShowDao.getWatchedEpisodes(any(), any(), any()));
      });
    });
  });
}
