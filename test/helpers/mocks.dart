import 'dart:async';

import 'package:core/database/dao/audio_dao.dart';
import 'package:core/database/dao/anilist_tag_dao.dart';
import 'package:core/database/dao/anime_dao.dart';
import 'package:core/database/dao/book_dao.dart';
import 'package:core/database/dao/calendar_entry_dao.dart';
import 'package:core/database/dao/canvas_dao.dart';
import 'package:core/database/dao/collection_batch_dao.dart';
import 'package:core/database/dao/collection_dao.dart';
import 'package:core/database/dao/collection_items_dao.dart';
import 'package:core/database/dao/collection_query_dao.dart';
import 'package:core/database/dao/collection_import_dao.dart';
import 'package:core/database/dao/custom_media_dao.dart';
import 'package:core/database/dao/game_dao.dart';
import 'package:core/database/dao/global_tag_dao.dart';
import 'package:core/database/dao/item_mark_dao.dart';
import 'package:core/database/dao/manga_dao.dart';
import 'package:core/database/dao/mangadex_tag_dao.dart';
import 'package:core/database/dao/mood_grid_dao.dart';
import 'package:core/database/dao/movie_dao.dart';
import 'package:core/database/dao/stats_dao.dart';
import 'package:core/database/dao/tier_list_dao.dart';
import 'package:core/database/dao/tracked_release_dao.dart';
import 'package:core/database/dao/tracker_dao.dart';
import 'package:core/database/dao/tv_show_dao.dart';
import 'package:core/database/dao/visual_novel_dao.dart';
import 'package:core/database/dao/wishlist_dao.dart';
import 'package:core/models/canvas_connection.dart';
import 'package:core/models/canvas_item.dart';
import 'package:core/models/canvas_viewport.dart';
import 'package:core/models/collection_item.dart';
import 'package:core/models/game.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gamepads/gamepads.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tonkatsu_box/core/api/anilist/anilist_graphql_client.dart';
import 'package:tonkatsu_box/core/api/anilist_api.dart';
import 'package:tonkatsu_box/core/api/fantlab_api.dart';
import 'package:tonkatsu_box/core/api/google_books_api.dart';
import 'package:tonkatsu_box/core/api/hardcover_api.dart';
import 'package:tonkatsu_box/core/api/igdb_api.dart';
import 'package:tonkatsu_box/core/api/kitsu_api.dart';
import 'package:tonkatsu_box/core/api/kodi_api.dart';
import 'package:tonkatsu_box/core/api/mangabaka_api.dart';
import 'package:tonkatsu_box/core/api/mangadex_api.dart';
import 'package:tonkatsu_box/core/api/openlibrary_api.dart';
import 'package:tonkatsu_box/core/api/ra_api.dart';
import 'package:tonkatsu_box/core/api/simkl_api.dart';
import 'package:tonkatsu_box/core/api/steam_api.dart';
import 'package:tonkatsu_box/core/api/steamgriddb_api.dart';
import 'package:tonkatsu_box/core/api/tmdb_api.dart';
import 'package:tonkatsu_box/core/api/tvdb_api.dart';
import 'package:tonkatsu_box/core/api/tvmaze_api.dart';
import 'package:tonkatsu_box/core/api/vndb_api.dart';
import 'package:tonkatsu_box/core/database/database_service.dart';
import 'package:tonkatsu_box/core/import/import_writer.dart';
import 'package:tonkatsu_box/core/import/media_cache_writer.dart';
import 'package:tonkatsu_box/core/import/sources/custom_file/custom_cards_import_service.dart';
import 'package:tonkatsu_box/core/import/sources/kinorium/kinorium_import_service.dart';
import 'package:tonkatsu_box/core/import/sources/steam/steam_import_service.dart';
import 'package:tonkatsu_box/core/import/sources/trakt/trakt_import_service.dart';
import 'package:tonkatsu_box/core/import/title_lookup/title_resolver.dart';
import 'package:tonkatsu_box/core/services/config_service.dart';
import 'package:tonkatsu_box/core/services/discord_rpc_service.dart';
import 'package:tonkatsu_box/core/services/export_service.dart';
import 'package:tonkatsu_box/core/services/gamepad_service.dart';
import 'package:tonkatsu_box/core/services/image_cache_service.dart';
import 'package:tonkatsu_box/core/services/import_service.dart';
import 'package:tonkatsu_box/core/services/kodi_sync_service.dart';
import 'package:tonkatsu_box/core/services/profile_service.dart';
import 'package:tonkatsu_box/core/services/ra_to_igdb_mapper.dart';
import 'package:tonkatsu_box/core/services/wallpaper_service.dart';
import 'package:tonkatsu_box/data/repositories/canvas_repository.dart';
import 'package:tonkatsu_box/data/repositories/collection_repository.dart';
import 'package:tonkatsu_box/data/repositories/game_repository.dart';
import 'package:tonkatsu_box/data/repositories/wishlist_repository.dart';
import 'package:tonkatsu_box/features/collections/providers/collections_provider.dart';
import 'package:tonkatsu_box/l10n/app_localizations.dart';

class MockDio extends Mock implements Dio {}

class MockDatabase extends Mock implements Database {}

/// mocktail cannot stub generic `Database.transaction<T>()` via `when(...)`;
/// override the method directly instead.
class TransactionMockDatabase extends MockDatabase {
  Transaction? _stubTxn;

  // ignore: use_setters_to_change_properties
  void stubTransaction(Transaction txn) => _stubTxn = txn;

  @override
  Future<T> transaction<T>(
    Future<T> Function(Transaction txn) action, {
    bool? exclusive,
  }) async {
    if (_stubTxn == null) {
      throw StateError('transaction() called but not stubbed');
    }
    return action(_stubTxn!);
  }
}

class MockTransaction extends Mock implements Transaction {}

class MockBatch extends Mock implements Batch {}

class MockDatabaseService extends Mock implements DatabaseService {}

class MockConfigService extends Mock implements ConfigService {}

class MockExportService extends Mock implements ExportService {}

class MockImportService extends Mock implements ImportService {}

class MockGameDao extends Mock implements GameDao {}

class MockMovieDao extends Mock implements MovieDao {}

class MockTvShowDao extends Mock implements TvShowDao {}

class MockItemMarkDao extends Mock implements ItemMarkDao {}

class MockTrackedReleaseDao extends Mock implements TrackedReleaseDao {}

class MockCalendarEntryDao extends Mock implements CalendarEntryDao {}

class MockVisualNovelDao extends Mock implements VisualNovelDao {}

class MockMangaDao extends Mock implements MangaDao {}

class MockBookDao extends Mock implements BookDao {}

class MockAudioDao extends Mock implements AudioDao {}

class MockAnimeDao extends Mock implements AnimeDao {}

class MockDiscordRpcService extends Mock implements DiscordRpcService {}

class MockCustomMediaDao extends Mock implements CustomMediaDao {}

class MockCollectionBatchDao extends Mock implements CollectionBatchDao {}

class MockCollectionDao extends Mock implements CollectionDao {}

class MockCollectionItemsDao extends Mock implements CollectionItemsDao {}

class MockCollectionQueryDao extends Mock implements CollectionQueryDao {}

class MockCollectionImportDao extends Mock implements CollectionImportDao {}

class MockStatsDao extends Mock implements StatsDao {}

class MockCanvasDao extends Mock implements CanvasDao {}

class MockTierListDao extends Mock implements TierListDao {}

class MockMoodGridDao extends Mock implements MoodGridDao {}

class MockWishlistDao extends Mock implements WishlistDao {}

class MockTrackerDao extends Mock implements TrackerDao {}

class MockGlobalTagDao extends Mock implements GlobalTagDao {}

class MockIgdbApi extends Mock implements IgdbApi {}

class MockTmdbApi extends Mock implements TmdbApi {}

class MockTvdbApi extends Mock implements TvdbApi {}

class MockTvMazeApi extends Mock implements TvMazeApi {}

class MockSteamGridDbApi extends Mock implements SteamGridDbApi {}

class MockVndbApi extends Mock implements VndbApi {}

class MockAniListApi extends Mock implements AniListApi {}

class MockAniListGraphQLClient extends Mock implements AniListGraphQLClient {}

class MockAniListTagDao extends Mock implements AniListTagDao {}

class MockSteamApi extends Mock implements SteamApi {}

class MockRaApi extends Mock implements RaApi {}

class MockFantlabApi extends Mock implements FantlabApi {}

class MockMangaBakaApi extends Mock implements MangaBakaApi {}

class MockGoogleBooksApi extends Mock implements GoogleBooksApi {}

class MockHardcoverApi extends Mock implements HardcoverApi {}

class MockMangaDexApi extends Mock implements MangaDexApi {}

class MockOpenLibraryApi extends Mock implements OpenLibraryApi {}

class MockMangaDexTagDao extends Mock implements MangaDexTagDao {}

class MockKitsuApi extends Mock implements KitsuApi {}

class MockSimklApi extends Mock implements SimklApi {}

class MockKodiApi extends Mock implements KodiApi {}

class MockKodiSyncService extends Mock implements KodiSyncService {}

class MockSteamImportService extends Mock implements SteamImportService {}

class MockImageCacheService extends Mock implements ImageCacheService {}

class MockTraktImportService extends Mock implements TraktImportService {}

class MockKinoriumImportService extends Mock implements KinoriumImportService {}

class MockRaToIgdbMapper extends Mock implements RaToIgdbMapper {}

class MockProfileService extends Mock implements ProfileService {}

class MockCollectionRepository extends Mock implements CollectionRepository {}

class MockCanvasRepository extends Mock implements CanvasRepository {}

class MockGameRepository extends Mock implements GameRepository {}

class MockWishlistRepository extends Mock implements WishlistRepository {}

class MockImportWriter extends Mock implements ImportWriter {}

class MockCustomCardsImportService extends Mock
    implements CustomCardsImportService {}

class MockMediaCacheWriter extends Mock implements MediaCacheWriter {}

class MockTitleResolver extends Mock implements TitleResolver {}

class MockCollectionItemsNotifier extends CollectionItemsNotifier {
  MockCollectionItemsNotifier([this._initialState]);

  final AsyncValue<List<CollectionItem>>? _initialState;

  @override
  AsyncValue<List<CollectionItem>> build(int? arg) {
    return _initialState ??
        const AsyncValue<List<CollectionItem>>.data(<CollectionItem>[]);
  }

  void emitState(AsyncValue<List<CollectionItem>> newState) {
    state = newState;
  }
}

class MockWidgetRef extends Mock implements WidgetRef {}

class MockWallpaperService extends Mock implements WallpaperService {}

class MockS extends Mock implements S {}

class MockGamepadEventSource implements GamepadEventSource {
  final StreamController<GamepadEvent> controller =
      StreamController<GamepadEvent>.broadcast();

  @override
  Stream<GamepadEvent> get events => controller.stream;

  void emit(GamepadEvent event) => controller.add(event);

  void dispose() => controller.close();
}

class FakeDatabaseException extends Fake implements DatabaseException {
  @override
  bool isUniqueConstraintError([String? field]) => true;
}

class FakeCanvasItem extends Fake implements CanvasItem {}

class FakeCanvasConnection extends Fake implements CanvasConnection {}

class FakeCanvasViewport extends Fake implements CanvasViewport {}

class FakeGame extends Fake implements Game {}
