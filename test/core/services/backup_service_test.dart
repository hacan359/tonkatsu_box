import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:core/database/dao/global_tag_dao.dart';
import 'package:core/models/calendar_entry.dart';
import 'package:core/models/calendar_recurrence.dart';
import 'package:core/models/collection_item.dart';
import 'package:core/models/data_source.dart';
import 'package:core/models/media_type.dart';
import 'package:core/models/mood_grid.dart';
import 'package:core/models/mood_grid_cell.dart';
import 'package:core/models/xcoll_file.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tonkatsu_box/core/services/backup_service.dart';
import 'package:tonkatsu_box/core/services/import_service.dart';

import 'package:core/models/collection_import.dart';
import 'package:core/models/import_source_kind.dart';

import '../../helpers/test_helpers.dart';

void main() {
  group('BackupManifest.fromJson', () {
    test('parses a full manifest', () {
      final BackupManifest m = BackupManifest.fromJson(<String, dynamic>{
        'version': 2,
        'created': '2025-02-02T12:00:00Z',
        'collections_count': 3,
        'items_count': 42,
        'wishlist_count': 5,
        'includes_config': true,
        'profile_name': 'Main',
        'app_version': '1.2.3',
        'hidden_collections': <String>['collections/0002_secret.xcollx'],
      });

      expect(m.version, 2);
      expect(m.collectionsCount, 3);
      expect(m.itemsCount, 42);
      expect(m.wishlistCount, 5);
      expect(m.includesConfig, isTrue);
      expect(m.profileName, 'Main');
      expect(m.appVersion, '1.2.3');
      expect(m.hiddenCollections, <String>['collections/0002_secret.xcollx']);
    });

    test('applies defaults for missing fields', () {
      final BackupManifest m = BackupManifest.fromJson(<String, dynamic>{
        'created': '2025-02-02T12:00:00Z',
      });

      expect(m.version, 1);
      expect(m.collectionsCount, 0);
      expect(m.itemsCount, 0);
      expect(m.wishlistCount, 0);
      expect(m.includesConfig, isFalse);
      expect(m.profileName, isNull);
      expect(m.hiddenCollections, isEmpty);
    });
  });

  group('BackupService restore', () {
    late MockDatabaseService database;
    late MockDatabase rawDb;
    late MockExportService exportService;
    late MockImportService importService;
    late MockConfigService configService;
    late MockCollectionRepository collectionRepo;
    late MockWishlistRepository wishlistRepo;
    late Directory tmp;

    setUpAll(() {
      registerAllFallbacks();
      registerFallbackValue(
        XcollFile(version: 3, name: 'x', author: 'x', created: DateTime(2025)),
      );
      registerFallbackValue(DataSource.tmdb);
      registerFallbackValue(<(int, int, int?)>[]);
      registerFallbackValue(<int, int>{});
      registerFallbackValue(CollectionImport(
        collectionId: 0,
        source: ImportSourceKind.steam,
        lastRunAt: DateTime(2025),
      ));
      registerFallbackValue(CalendarEntry(
        externalId: 0,
        source: DataSource.tmdb,
        mediaType: MediaType.movie,
        startDate: DateTime(2025),
        recurrence: CalendarRecurrence.once,
        createdAt: DateTime(2025),
      ));
    });

    setUp(() {
      database = MockDatabaseService();
      rawDb = MockDatabase();
      exportService = MockExportService();
      importService = MockImportService();
      configService = MockConfigService();
      collectionRepo = MockCollectionRepository();
      wishlistRepo = MockWishlistRepository();
      tmp = Directory.systemTemp.createTempSync('backup_test');

      // WAL checkpoint at the end of restore.
      when(() => database.database).thenAnswer((_) async => rawDb);
      when(() => rawDb.execute(any())).thenAnswer((_) async {});
    });

    tearDown(() {
      if (tmp.existsSync()) tmp.deleteSync(recursive: true);
    });

    BackupService makeService() => BackupService(
          database: database,
          exportService: exportService,
          importService: importService,
          configService: configService,
          collectionRepo: collectionRepo,
          wishlistRepo: wishlistRepo,
        );

    Uint8List writeZip(Map<String, String> files) {
      final Archive archive = Archive();
      files.forEach((String name, String content) {
        final List<int> b = utf8.encode(content);
        archive.addFile(ArchiveFile(name, b.length, b));
      });
      return Uint8List.fromList(ZipEncoder().encode(archive));
    }

    const String collectionXcoll =
        '{"version":3,"format":"full","name":"My Coll","author":"me",'
        '"created":"2025-01-01T00:00:00Z","items":[]}';

    const String manifestJson = '{"version":3,"created":"2025-02-02T12:00:00Z",'
        '"collections_count":1,"items_count":3,"wishlist_count":2,'
        '"includes_config":true}';

    const String wishlistJson = '['
        '{"text":"Dup Game","created_at":1700000000},'
        '{"text":"New Game","media_type_hint":"game","note":"n",'
        '"created_at":1700000000,"tag":"t"}'
        ']';

    void stubImportOk() {
      when(() => importService.importFromXcoll(
            any(),
            customIds: any(named: 'customIds'),
          )).thenAnswer(
        (_) async => ImportResult.success(createTestCollection(), 3),
      );
    }

    void stubWishlist() {
      when(() => wishlistRepo.findUnresolved('Dup Game'))
          .thenAnswer((_) async => createTestWishlistItem(text: 'Dup Game'));
      when(() => wishlistRepo.findUnresolved('New Game'))
          .thenAnswer((_) async => null);
      when(() => wishlistRepo.add(
            text: any(named: 'text'),
            mediaTypeHint: any(named: 'mediaTypeHint'),
            note: any(named: 'note'),
            tag: any(named: 'tag'),
          )).thenAnswer((_) async => createTestWishlistItem(text: 'New Game'));
    }

    test('readManifest returns the parsed manifest from a ZIP', () async {
      final Uint8List path = writeZip(<String, String>{'manifest.json': manifestJson});

      final BackupManifest? m = makeService().readManifest(path);

      expect(m, isNotNull);
      expect(m!.collectionsCount, 1);
      expect(m.itemsCount, 3);
      expect(m.includesConfig, isTrue);
    });

    test('readManifest returns null when manifest is absent', () async {
      final Uint8List path =
          writeZip(<String, String>{'collections/001_a.xcollx': collectionXcoll});

      expect(makeService().readManifest(path), isNull);
    });

    test('readManifest returns null for bytes that are not a ZIP', () async {
      expect(
        makeService().readManifest(Uint8List.fromList(<int>[1, 2, 3, 4, 5])),
        isNull,
      );
    });

    test('restores collections and dedups wishlist, skips settings by default',
        () async {
      stubImportOk();
      stubWishlist();
      final Uint8List path = writeZip(<String, String>{
        'manifest.json': manifestJson,
        'collections/001_my-coll.xcollx': collectionXcoll,
        'wishlist.json': wishlistJson,
        'config.json': '{"theme":"dark"}',
      });

      final RestoreResult r = await makeService().restoreFromBackup(zipBytes: path);

      expect(r.success, isTrue);
      expect(r.collectionsRestored, 1);
      expect(r.itemsRestored, 3);
      expect(r.wishlistRestored, 1); // "Dup Game" skipped, "New Game" added
      expect(r.settingsRestored, isFalse);

      verify(() => importService.importFromXcoll(
            any(),
            customIds: any(named: 'customIds'),
          )).called(1);
      verify(() => wishlistRepo.add(
            text: 'New Game',
            mediaTypeHint: any(named: 'mediaTypeHint'),
            note: any(named: 'note'),
            tag: any(named: 'tag'),
          )).called(1);
      verifyNever(() => configService.applySettings(any()));
    });

    test('re-hides collections listed in the manifest', () async {
      stubImportOk();
      when(() =>
              collectionRepo.setHidden(any(), isHidden: any(named: 'isHidden')))
          .thenAnswer((_) async {});
      final Uint8List path = writeZip(<String, String>{
        'manifest.json': '{"version":3,"created":"2025-02-02T12:00:00Z",'
            '"hidden_collections":["collections/000_secret.xcollx"]}',
        'collections/000_secret.xcollx': collectionXcoll,
        'collections/001_visible.xcollx': collectionXcoll,
      });

      final RestoreResult r =
          await makeService().restoreFromBackup(zipBytes: path);

      expect(r.success, isTrue);
      verify(() => collectionRepo.setHidden(any(), isHidden: true)).called(1);
    });

    test('re-attaches import sources to the restored collection', () async {
      stubImportOk();
      final MockCollectionImportDao importDao = MockCollectionImportDao();
      when(() => database.collectionImportDao).thenReturn(importDao);
      when(() => importDao.upsert(any())).thenAnswer((_) async {});
      final Uint8List path = writeZip(<String, String>{
        'collections/000_my-coll.xcollx': collectionXcoll,
        'collections/001_other.xcollx': collectionXcoll,
        'collection_imports.json': '{"collections/000_my-coll.xcollx":['
            '{"source":"steam","options":{"wishlist":true,"name":"x"},'
            '"last_run_at":1700000000},'
            '{"source":"from_the_future","options":{},"last_run_at":1}'
            ']}',
      });

      final RestoreResult r =
          await makeService().restoreFromBackup(zipBytes: path);

      expect(r.success, isTrue);
      final CollectionImport saved =
          verify(() => importDao.upsert(captureAny())).captured.single
              as CollectionImport;
      expect(saved.collectionId, createTestCollection().id);
      expect(saved.source, ImportSourceKind.steam);
      expect(saved.options, <String, Object?>{'wishlist': true, 'name': 'x'});
      expect(saved.lastRunAt.millisecondsSinceEpoch ~/ 1000, 1700000000);
    });

    test('skips import sources of a collection that failed to restore',
        () async {
      when(() => importService.importFromXcoll(
            any(),
            customIds: any(named: 'customIds'),
          )).thenAnswer((_) async => const ImportResult.failure('boom'));
      final MockCollectionImportDao importDao = MockCollectionImportDao();
      when(() => database.collectionImportDao).thenReturn(importDao);
      final Uint8List path = writeZip(<String, String>{
        'collections/000_my-coll.xcollx': collectionXcoll,
        'collection_imports.json': '{"collections/000_my-coll.xcollx":['
            '{"source":"steam","options":{},"last_run_at":1700000000}]}',
      });

      await makeService().restoreFromBackup(zipBytes: path);

      verifyNever(() => importDao.upsert(any()));
    });

    test('applies settings only when restoreSettings is true', () async {
      stubImportOk();
      stubWishlist();
      when(() => configService.applySettings(any())).thenAnswer((_) async => 2);
      final Uint8List path = writeZip(<String, String>{
        'manifest.json': manifestJson,
        'collections/001_my-coll.xcollx': collectionXcoll,
        'config.json': '{"theme":"dark"}',
      });

      final RestoreResult r = await makeService()
          .restoreFromBackup(zipBytes: path, restoreSettings: true);

      expect(r.settingsRestored, isTrue);
      verify(() => configService.applySettings(any())).called(1);
    });

    test('does not touch wishlist when restoreWishlist is false', () async {
      stubImportOk();
      final Uint8List path = writeZip(<String, String>{
        'manifest.json': manifestJson,
        'wishlist.json': wishlistJson,
      });

      final RestoreResult r = await makeService()
          .restoreFromBackup(zipBytes: path, restoreWishlist: false);

      expect(r.wishlistRestored, 0);
      verifyNever(() => wishlistRepo.findUnresolved(any()));
      verifyNever(() => wishlistRepo.add(
            text: any(named: 'text'),
            mediaTypeHint: any(named: 'mediaTypeHint'),
            note: any(named: 'note'),
            tag: any(named: 'tag'),
          ));
    });

    test('returns failure when the backup file cannot be read', () async {
      final RestoreResult r = await makeService()
          .restoreFromBackup(zipBytes: Uint8List.fromList(<int>[0, 1]));

      expect(r.success, isFalse);
    });

    test('a failed collection import does not abort the whole restore',
        () async {
      when(() => importService.importFromXcoll(
                any(),
                customIds: any(named: 'customIds'),
              ))
          .thenAnswer((_) async => const ImportResult.failure('boom'));
      final Uint8List path = writeZip(<String, String>{
        'manifest.json': manifestJson,
        'collections/001_my-coll.xcollx': collectionXcoll,
      });

      final RestoreResult r = await makeService().restoreFromBackup(zipBytes: path);

      expect(r.success, isTrue);
      expect(r.collectionsRestored, 0); // import failed → not counted
      expect(r.itemsRestored, 0);
    });

    test('restores tracked releases and calendar entries from calendar.json',
        () async {
      final MockTrackedReleaseDao trackedDao = MockTrackedReleaseDao();
      final MockCalendarEntryDao calendarDao = MockCalendarEntryDao();
      when(() => database.trackedReleaseDao).thenReturn(trackedDao);
      when(() => database.calendarEntryDao).thenReturn(calendarDao);
      when(() => trackedDao.subscribe(any(), any(), any()))
          .thenAnswer((_) async {});
      when(() => calendarDao.upsert(any())).thenAnswer((_) async {});

      const String calendarJson =
          '{"tracked_releases":[{"external_id":1,"source":"tmdb",'
          '"media_type":"tv_show","created_at":1}],'
          '"calendar_entries":[{"external_id":2,"source":"igdb",'
          '"media_type":"game","start_date":"2026-07-01",'
          '"recurrence":"weekly","created_at":1}]}';
      final Uint8List path =
          writeZip(<String, String>{'calendar.json': calendarJson});

      await makeService().restoreFromBackup(zipBytes: path);

      verify(() => trackedDao.subscribe(1, DataSource.tmdb, MediaType.tvShow))
          .called(1);
      verify(() => calendarDao.upsert(any())).called(1);
    });

    test('restores watch progress onto matching collection items', () async {
      final MockTvShowDao tvDao = MockTvShowDao();
      final MockCollectionQueryDao collQueryDao = MockCollectionQueryDao();
      when(() => database.tvShowDao).thenReturn(tvDao);
      when(() => database.collectionQueryDao).thenReturn(collQueryDao);
      when(() => collQueryDao.findAllCollectionItems(
            mediaType: MediaType.tvShow,
            externalId: 200,
            source: DataSource.tmdb,
          )).thenAnswer((_) async => <CollectionItem>[
            createTestCollectionItem(
              id: 1,
              collectionId: 7,
              mediaType: MediaType.tvShow,
              externalId: 200,
            ),
          ]);
      when(() => collQueryDao.findAllCollectionItems(
            mediaType: MediaType.animation,
            externalId: 200,
            source: DataSource.tmdb,
          )).thenAnswer((_) async => <CollectionItem>[]);
      when(() => tvDao.markEpisodeWatchedAt(
            any(),
            any(),
            any(),
            any(),
            any(),
            any(),
          )).thenAnswer((_) async {});

      const String watchedJson =
          '[{"show_id":200,"season_number":1,"episode_number":4,'
          '"watched_at":1705320000000}]';
      final Uint8List path = writeZip(
        <String, String>{'watched_episodes.json': watchedJson},
      );

      await makeService().restoreFromBackup(zipBytes: path);

      verify(() => tvDao.markEpisodeWatchedAt(
              7, DataSource.tmdb, 200, 1, 4, 1705320000000))
          .called(1);
    });

    test('looks up a show once when restoring several of its episodes',
        () async {
      final MockTvShowDao tvDao = MockTvShowDao();
      final MockCollectionQueryDao collQueryDao = MockCollectionQueryDao();
      when(() => database.tvShowDao).thenReturn(tvDao);
      when(() => database.collectionQueryDao).thenReturn(collQueryDao);
      when(() => collQueryDao.findAllCollectionItems(
            mediaType: MediaType.tvShow,
            externalId: 200,
            source: DataSource.tmdb,
          )).thenAnswer((_) async => <CollectionItem>[
            createTestCollectionItem(
              id: 1,
              collectionId: 7,
              mediaType: MediaType.tvShow,
              externalId: 200,
            ),
          ]);
      when(() => collQueryDao.findAllCollectionItems(
            mediaType: MediaType.animation,
            externalId: 200,
            source: DataSource.tmdb,
          )).thenAnswer((_) async => <CollectionItem>[]);
      when(() => tvDao.markEpisodeWatchedAt(
            any(),
            any(),
            any(),
            any(),
            any(),
            any(),
          )).thenAnswer((_) async {});

      const String watchedJson =
          '[{"show_id":200,"season_number":1,"episode_number":1,'
          '"watched_at":1},'
          '{"show_id":200,"season_number":1,"episode_number":2,'
          '"watched_at":2}]';
      final Uint8List path = writeZip(
        <String, String>{'watched_episodes.json': watchedJson},
      );

      await makeService().restoreFromBackup(zipBytes: path);

      verify(() => collQueryDao.findAllCollectionItems(
            mediaType: MediaType.tvShow,
            externalId: 200,
            source: DataSource.tmdb,
          )).called(1);
      verify(() => tvDao.markEpisodeWatchedAt(
              any(), any(), any(), any(), any(), any()))
          .called(2);
    });

    test('restores listened tracks as one batch per collection and album',
        () async {
      final MockAudioDao audioDao = MockAudioDao();
      final MockCollectionQueryDao collQueryDao = MockCollectionQueryDao();
      when(() => database.audioDao).thenReturn(audioDao);
      when(() => database.collectionQueryDao).thenReturn(collQueryDao);
      when(() => collQueryDao.findAllCollectionItems(
            mediaType: MediaType.audio,
            externalId: 1,
            source: DataSource.musicBrainz,
          )).thenAnswer((_) async => <CollectionItem>[
            createTestCollectionItem(
              id: 1,
              collectionId: 7,
              mediaType: MediaType.audio,
              externalId: 1,
            ),
          ]);
      when(() => audioDao.markTracksListenedAt(any(), any(), any(), any()))
          .thenAnswer((_) async {});

      const String listenedJson =
          '[{"audio_id":1,"source":"musicBrainz","disc_number":1,'
          '"track_number":1,"listened_at":1000},'
          '{"audio_id":1,"source":"musicBrainz","disc_number":1,'
          '"track_number":2}]';
      final Uint8List path = writeZip(
        <String, String>{'listened_tracks.json': listenedJson},
      );

      await makeService().restoreFromBackup(zipBytes: path);

      verify(() => audioDao.markTracksListenedAt(
            7,
            DataSource.musicBrainz,
            1,
            <(int, int, int?)>[(1, 1, 1000), (1, 2, null)],
          )).called(1);
      verify(() => collQueryDao.findAllCollectionItems(
            mediaType: MediaType.audio,
            externalId: 1,
            source: DataSource.musicBrainz,
          )).called(1);
    });

    test('restores tag folders ahead of the tags that sit in them', () async {
      final MockGlobalTagDao tagDao = MockGlobalTagDao();
      final List<String> calls = <String>[];
      when(() => database.globalTagDao).thenReturn(tagDao);
      when(() => tagDao.resolveOrCreateFolders(any())).thenAnswer((_) async {
        calls.add('folders');
        return <String, int>{};
      });
      when(() => tagDao.resolveOrCreateAll(any())).thenAnswer((_) async {
        calls.add('tags');
        return <String, int>{};
      });

      final Uint8List zip = writeZip(<String, String>{
        // Archive order must not decide the restore order.
        'tags.json': '[{"name":"RPG","color":1,"folder":"Genres",'
            '"folder_color":7},{"name":"Loose"}]',
        'tag_folders.json': '[{"name":"Genres","color":7},'
            '{"name":"Empty","color":null},{"color":3}]',
      });
      await makeService().restoreFromBackup(zipBytes: zip);

      expect(calls, <String>['folders', 'tags']);
      final Iterable<TagFolderSeed> folders =
          verify(() => tagDao.resolveOrCreateFolders(captureAny()))
              .captured
              .single as Iterable<TagFolderSeed>;
      expect(folders, <TagFolderSeed>[
        (name: 'Genres', color: 7),
        (name: 'Empty', color: null),
      ]);
      final Iterable<TagSeed> seeds =
          verify(() => tagDao.resolveOrCreateAll(captureAny())).captured.single
              as Iterable<TagSeed>;
      expect(seeds.map((TagSeed s) => s.folder), <String?>['Genres', null]);
      expect(seeds.first.folderColor, 7);
    });

    test('restores mood grids with cell width, both templates and cell data', () async {
      final MockMoodGridDao moodDao = MockMoodGridDao();
      final MoodGrid created = MoodGrid(
        id: 5,
        name: 'Mood',
        rows: 1,
        cols: 2,
        createdAt: DateTime(2025),
        updatedAt: DateTime(2025),
      );
      when(() => moodDao.createMoodGrid(
            name: any(named: 'name'),
            rows: any(named: 'rows'),
            cols: any(named: 'cols'),
          )).thenAnswer((_) async => created);
      when(() => moodDao.getCells(5)).thenAnswer(
        (_) async => const <MoodGridCell>[
          MoodGridCell(id: 100, gridId: 5, position: 0),
          MoodGridCell(id: 101, gridId: 5, position: 1),
        ],
      );
      when(() => moodDao.setCellWidth(any(), any())).thenAnswer((_) async {});
      when(() => moodDao.setCaptionTemplate(any(), any()))
          .thenAnswer((_) async {});
      when(() => moodDao.setCellLabelTemplate(any(), any()))
          .thenAnswer((_) async {});
      when(() => moodDao.setCellLabel(any(), any())).thenAnswer((_) async {});
      when(() => moodDao.setCellItem(
            cellId: any(named: 'cellId'),
            mediaType: any(named: 'mediaType'),
            externalId: any(named: 'externalId'),
            platformId: any(named: 'platformId'),
            source: any(named: 'source'),
          )).thenAnswer((_) async {});

      const String moodGridsJson = '[{"name":"Mood","rows":1,"cols":2,'
          '"cell_width":200,'
          '"caption_template":"{{name}}",'
          '"cell_label_template":"{{name}} {{year}}",'
          '"created_at":1700000000,"updated_at":1700000000,'
          '"cells":['
          '{"position":0,"label":"Fav","media_type":"game","external_id":7},'
          '{"position":1}'
          ']}]';
      final Uint8List path =
          writeZip(<String, String>{'mood_grids.json': moodGridsJson});

      final BackupService service = BackupService(
        database: database,
        exportService: exportService,
        importService: importService,
        configService: configService,
        collectionRepo: collectionRepo,
        wishlistRepo: wishlistRepo,
        moodGridDao: moodDao,
      );
      await service.restoreFromBackup(zipBytes: path);

      verify(() => moodDao.setCellWidth(5, 200)).called(1);
      verify(() => moodDao.setCaptionTemplate(5, '{{name}}')).called(1);
      verify(() => moodDao.setCellLabelTemplate(5, '{{name}} {{year}}'))
          .called(1);
      verify(() => moodDao.setCellLabel(100, 'Fav')).called(1);
      verify(() => moodDao.setCellItem(
            cellId: 100,
            mediaType: MediaType.game,
            externalId: 7,
            platformId: null,
            source: null,
          )).called(1);
    });

    test('should point a custom cell at the card id the restore assigned',
        () async {
      final MockMoodGridDao moodDao = MockMoodGridDao();
      when(() => moodDao.createMoodGrid(
            name: any(named: 'name'),
            rows: any(named: 'rows'),
            cols: any(named: 'cols'),
          )).thenAnswer((_) async => MoodGrid(
            id: 5,
            name: 'Mood',
            rows: 1,
            cols: 2,
            createdAt: DateTime(2025),
            updatedAt: DateTime(2025),
          ));
      when(() => moodDao.getCells(5)).thenAnswer(
        (_) async => const <MoodGridCell>[
          MoodGridCell(id: 100, gridId: 5, position: 0),
          MoodGridCell(id: 101, gridId: 5, position: 1),
        ],
      );
      when(() => moodDao.setCellItem(
            cellId: any(named: 'cellId'),
            mediaType: any(named: 'mediaType'),
            externalId: any(named: 'externalId'),
            platformId: any(named: 'platformId'),
            source: any(named: 'source'),
          )).thenAnswer((_) async {});
      // The collection import is what fills the shared map.
      when(() => importService.importFromXcoll(
            any(),
            customIds: any(named: 'customIds'),
          )).thenAnswer((Invocation inv) async {
        (inv.namedArguments[#customIds] as Map<int, int>)[7] = 42;
        return ImportResult.success(createTestCollection(), 1);
      });

      const String moodGridsJson = '[{"name":"Mood","rows":1,"cols":2,'
          '"created_at":1700000000,"updated_at":1700000000,'
          '"cells":['
          '{"position":0,"media_type":"custom","external_id":7},'
          '{"position":1,"media_type":"custom","external_id":8}'
          ']}]';
      final Uint8List zip = writeZip(<String, String>{
        'collections/001_a.xcollx': collectionXcoll,
        'mood_grids.json': moodGridsJson,
      });

      final BackupService service = BackupService(
        database: database,
        exportService: exportService,
        importService: importService,
        configService: configService,
        collectionRepo: collectionRepo,
        wishlistRepo: wishlistRepo,
        moodGridDao: moodDao,
      );
      await service.restoreFromBackup(zipBytes: zip);

      verify(() => moodDao.setCellItem(
            cellId: 100,
            mediaType: MediaType.custom,
            externalId: 42,
            platformId: null,
            source: null,
          )).called(1);
      // Card 8 never came back, so its cell stays empty.
      verifyNever(() => moodDao.setCellItem(
            cellId: 101,
            mediaType: any(named: 'mediaType'),
            externalId: any(named: 'externalId'),
            platformId: any(named: 'platformId'),
            source: any(named: 'source'),
          ));
    });
  });

  group('BackupService import source serialisation', () {
    test('should round-trip a record onto a new collection id', () {
      final CollectionImport record = CollectionImport(
        collectionId: 7,
        source: ImportSourceKind.kinorium,
        options: <String, Object?>{'includeWatched': false, 'limit': 50},
        lastRunAt: DateTime.fromMillisecondsSinceEpoch(1700000000 * 1000),
      );

      final CollectionImport? back = BackupService.importFromExport(
        BackupService.importToExport(record),
        collectionId: 42,
      );

      expect(back, isNotNull);
      expect(back!.collectionId, 42);
      expect(back.source, ImportSourceKind.kinorium);
      expect(back.options, record.options);
      expect(back.lastRunAt, record.lastRunAt);
    });

    test('should return null for an unknown source or a missing timestamp', () {
      expect(
        BackupService.importFromExport(
          <String, dynamic>{'source': 'nope', 'last_run_at': 1},
          collectionId: 1,
        ),
        isNull,
      );
      expect(
        BackupService.importFromExport(
          <String, dynamic>{'source': 'steam'},
          collectionId: 1,
        ),
        isNull,
      );
    });
  });
}
