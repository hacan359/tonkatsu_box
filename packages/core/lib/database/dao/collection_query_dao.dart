import 'package:sqflite_common/sqlite_api.dart';

import '../../models/audio_item.dart';
import '../../models/anime.dart';
import '../../models/book.dart';
import '../../models/collected_item_info.dart';
import '../../models/collection_item.dart';
import '../../models/custom_media.dart';
import '../../models/data_source.dart';
import '../../models/game.dart';
import '../../models/manga.dart';
import '../../models/media_type.dart';
import '../../models/movie.dart';
import '../../models/platform.dart';
import '../../models/tv_show.dart';
import '../../models/visual_novel.dart';
import '../query_chunk.dart';
import 'audio_dao.dart';
import 'anime_dao.dart';
import 'book_dao.dart';
import 'custom_media_dao.dart';
import 'game_dao.dart';
import 'manga_dao.dart';
import 'movie_dao.dart';
import 'tv_show_dao.dart';
import 'visual_novel_dao.dart';

class CollectionQueryDao {
  const CollectionQueryDao(
    this._getDatabase, {
    required this._gameDao,
    required this._movieDao,
    required this._tvShowDao,
    required this._visualNovelDao,
    required this._animeDao,
    required this._mangaDao,
    required this._bookDao,
    required this._audioDao,
    required this._customMediaDao,
  });

  /// The media DAOs are always the same nine over the same connection, so
  /// every host (app, server, tests) would otherwise repeat the wiring.
  factory CollectionQueryDao.withMediaDaos(
    Future<Database> Function() getDatabase,
  ) {
    return CollectionQueryDao(
      getDatabase,
      gameDao: GameDao(getDatabase),
      movieDao: MovieDao(getDatabase),
      tvShowDao: TvShowDao(getDatabase),
      visualNovelDao: VisualNovelDao(getDatabase),
      animeDao: AnimeDao(getDatabase),
      mangaDao: MangaDao(getDatabase),
      bookDao: BookDao(getDatabase),
      audioDao: AudioDao(getDatabase),
      customMediaDao: CustomMediaDao(getDatabase),
    );
  }

  final Future<Database> Function() _getDatabase;
  final GameDao _gameDao;
  final MovieDao _movieDao;
  final TvShowDao _tvShowDao;
  final VisualNovelDao _visualNovelDao;
  final AnimeDao _animeDao;
  final MangaDao _mangaDao;
  final BookDao _bookDao;
  final AudioDao _audioDao;
  final CustomMediaDao _customMediaDao;
  /// [collectionId] == null targets uncategorized items.
  Future<List<CollectionItem>> getCollectionItems(
    int? collectionId, {
    MediaType? mediaType,
  }) async {
    final Database db = await _getDatabase();
    String where;
    final List<Object?> whereArgs = <Object?>[];
    if (collectionId != null) {
      where = 'collection_id = ?';
      whereArgs.add(collectionId);
    } else {
      where = 'collection_id IS NULL';
    }
    if (mediaType != null) {
      where += ' AND media_type = ?';
      whereArgs.add(mediaType.value);
    }
    final List<Map<String, dynamic>> rows = await db.query(
      'collection_items',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'sort_order ASC',
    );
    return rows.map(CollectionItem.fromDb).toList();
  }

  Future<List<CollectionItem>> getCollectionItemsWithData(
    int? collectionId, {
    MediaType? mediaType,
  }) async {
    final List<CollectionItem> items = await getCollectionItems(
      collectionId,
      mediaType: mediaType,
    );
    if (items.isEmpty) return items;
    return _loadJoinedData(items);
  }

  Future<List<CollectionItem>> getAllCollectionItems({
    MediaType? mediaType,
  }) async {
    final Database db = await _getDatabase();
    String? where;
    List<Object?>? whereArgs;
    if (mediaType != null) {
      where = 'media_type = ?';
      whereArgs = <Object?>[mediaType.value];
    }
    final List<Map<String, dynamic>> rows = await db.query(
      'collection_items',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'added_at DESC',
    );
    return rows.map(CollectionItem.fromDb).toList();
  }

  Future<List<CollectionItem>> getAllCollectionItemsWithData({
    MediaType? mediaType,
  }) async {
    final List<CollectionItem> items = await getAllCollectionItems(
      mediaType: mediaType,
    );
    if (items.isEmpty) return items;
    return _loadJoinedData(items);
  }

  /// Hydrated items for the given row ids (order not preserved, missing ids
  /// skipped) — aggregate screens load only the covers they actually show.
  Future<List<CollectionItem>> getItemsWithDataByRowIds(List<int> ids) async {
    if (ids.isEmpty) return const <CollectionItem>[];
    final Database db = await _getDatabase();
    final List<CollectionItem> items =
        await queryByIdsInChunks(ids, (List<int> chunk) async {
      final String placeholders =
          List<String>.filled(chunk.length, '?').join(',');
      final List<Map<String, dynamic>> rows = await db.query(
        'collection_items',
        where: 'id IN ($placeholders)',
        whereArgs: chunk.cast<Object?>(),
      );
      return rows.map(CollectionItem.fromDb).toList();
    });
    if (items.isEmpty) return items;
    return _loadJoinedData(items);
  }

  Future<CollectionItem?> getCollectionItemById(int id) async {
    final Database db = await _getDatabase();
    final List<Map<String, dynamic>> rows = await db.query(
      'collection_items',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return CollectionItem.fromDb(rows.first);
  }

  Future<CollectionItem?> findCollectionItem({
    required int? collectionId,
    required MediaType mediaType,
    required int externalId,
    int? platformId,
    DataSource? source,
  }) async {
    final Database db = await _getDatabase();
    final StringBuffer where = StringBuffer();
    final List<Object?> whereArgs = <Object?>[];

    if (collectionId != null) {
      where.write('collection_id = ? AND media_type = ? AND external_id = ?');
      whereArgs.addAll(
        <Object?>[collectionId, mediaType.value, externalId],
      );
    } else {
      // Search across all collections (no collection_id filter).
      where.write('media_type = ? AND external_id = ?');
      whereArgs.addAll(<Object?>[mediaType.value, externalId]);
    }

    // For games, disambiguate by platform — unique index includes platform_id.
    if (platformId != null) {
      where.write(' AND platform_id = ?');
      whereArgs.add(platformId);
    }

    if (source != null) {
      where.write(' AND COALESCE(source, ?) = ?');
      whereArgs
        ..add(mediaType.defaultSource.name)
        ..add(source.name);
    }

    final List<Map<String, dynamic>> rows = await db.query(
      'collection_items',
      where: where.toString(),
      whereArgs: whereArgs,
      limit: 1,
    );

    if (rows.isEmpty) return null;
    return CollectionItem.fromDb(rows.first);
  }

  /// Like [findCollectionItem] but with the joined media model hydrated, so
  /// callers get a resolved title / poster instead of an "Unknown" fallback.
  Future<CollectionItem?> findCollectionItemWithData({
    required int? collectionId,
    required MediaType mediaType,
    required int externalId,
    int? platformId,
    DataSource? source,
  }) async {
    final CollectionItem? item = await findCollectionItem(
      collectionId: collectionId,
      mediaType: mediaType,
      externalId: externalId,
      platformId: platformId,
      source: source,
    );
    if (item == null) return null;
    return (await _loadJoinedData(<CollectionItem>[item])).first;
  }

  Future<List<CollectionItem>> findAllCollectionItems({
    required MediaType mediaType,
    required int externalId,
    DataSource? source,
  }) async {
    final Database db = await _getDatabase();
    final StringBuffer where =
        StringBuffer('media_type = ? AND external_id = ?');
    final List<Object?> whereArgs = <Object?>[mediaType.value, externalId];
    if (source != null) {
      where.write(' AND COALESCE(source, ?) = ?');
      whereArgs
        ..add(mediaType.defaultSource.name)
        ..add(source.name);
    }
    final List<Map<String, dynamic>> rows = await db.query(
      'collection_items',
      where: where.toString(),
      whereArgs: whereArgs,
    );
    return rows.map(CollectionItem.fromDb).toList();
  }

  /// Resolves a content-based card link to hydrated items. Prefers the hinted
  /// [collectionId] when it matches, else returns hits across all collections.
  Future<List<CollectionItem>> resolveCardLink({
    required MediaType mediaType,
    required int externalId,
    DataSource? source,
    int? platformId,
    int? collectionId,
  }) async {
    final Database db = await _getDatabase();
    final StringBuffer where =
        StringBuffer('media_type = ? AND external_id = ?');
    final List<Object?> whereArgs = <Object?>[mediaType.value, externalId];

    if (mediaType.isMultiSource && source != null) {
      where.write(' AND COALESCE(source, ?) = ?');
      whereArgs.add(mediaType.defaultSource.name);
      whereArgs.add(source.name);
    }
    if (platformId != null) {
      where.write(' AND platform_id = ?');
      whereArgs.add(platformId);
    }

    final List<Map<String, dynamic>> rows = await db.query(
      'collection_items',
      where: where.toString(),
      whereArgs: whereArgs,
    );
    if (rows.isEmpty) return <CollectionItem>[];

    List<CollectionItem> items = rows.map(CollectionItem.fromDb).toList();
    if (collectionId != null) {
      final List<CollectionItem> inHinted = items
          .where((CollectionItem i) => i.collectionId == collectionId)
          .toList();
      if (inHinted.isNotEmpty) items = inHinted;
    }
    return _loadJoinedData(items);
  }

  /// Maps external_id -> list of collection placements (uncategorized included).
  Future<Map<int, List<CollectedItemInfo>>> getCollectedItemInfos(
    MediaType mediaType,
  ) async {
    final Database db = await _getDatabase();
    final List<Map<String, dynamic>> rows = await db.rawQuery('''
      SELECT ci.id, ci.external_id, ci.source, ci.collection_id,
             ci.platform_id, c.name
      FROM collection_items ci
      LEFT JOIN collections c ON c.id = ci.collection_id
      WHERE ci.media_type = ?
      ORDER BY ci.added_at ASC
    ''', <Object?>[mediaType.value]);

    final Map<int, List<CollectedItemInfo>> result =
        <int, List<CollectedItemInfo>>{};
    for (final Map<String, dynamic> row in rows) {
      final int externalId = row['external_id'] as int;
      final CollectedItemInfo info = CollectedItemInfo(
        recordId: row['id'] as int,
        collectionId: row['collection_id'] as int?,
        collectionName: row['name'] as String?,
        platformId: row['platform_id'] as int?,
        source: DataSource.fromNameOr(
            row['source'] as String?, mediaType.defaultSource),
      );
      result.putIfAbsent(externalId, () => <CollectedItemInfo>[]).add(info);
    }
    return result;
  }

  /// Finds items matching (external_id, media_type) across all collections;
  /// with [filterByPlatform], a null [platformId] matches only NULL rows.
  Future<List<({int id, int? collectionId, int? platformId})>>
      getItemIdsByExternalId(
    int externalId,
    String mediaType, {
    int? platformId,
    bool filterByPlatform = false,
  }) async {
    final Database db = await _getDatabase();
    final List<String> conditions = <String>[
      'external_id = ?',
      'media_type = ?',
    ];
    final List<Object?> args = <Object?>[externalId, mediaType];
    if (filterByPlatform) {
      if (platformId == null) {
        conditions.add('platform_id IS NULL');
      } else {
        conditions.add('platform_id = ?');
        args.add(platformId);
      }
    }
    final List<Map<String, dynamic>> rows = await db.query(
      'collection_items',
      columns: <String>['id', 'collection_id', 'platform_id'],
      where: conditions.join(' AND '),
      whereArgs: args,
    );
    return rows
        .map((Map<String, dynamic> r) => (
              id: r['id'] as int,
              collectionId: r['collection_id'] as int?,
              platformId: r['platform_id'] as int?,
            ))
        .toList();
  }

  Future<List<CollectionItem>> _loadJoinedData(
    List<CollectionItem> items,
  ) async {
    final List<int> gameIds = <int>[];
    final List<int> movieIds = <int>[];
    final List<int> tvShowIds = <int>[];
    final List<int> vnIds = <int>[];
    final List<int> animeIds = <int>[];
    final List<int> mangaIds = <int>[];
    final List<int> bookIds = <int>[];
    final List<int> audioIds = <int>[];
    final List<int> customIds = <int>[];
    final Set<int> platformIds = <int>{};

    for (final CollectionItem item in items) {
      switch (item.mediaType) {
        case MediaType.game:
          gameIds.add(item.externalId);
          if (item.platformId != null) {
            platformIds.add(item.platformId!);
          }
        case MediaType.movie:
          movieIds.add(item.externalId);
        case MediaType.tvShow:
          tvShowIds.add(item.externalId);
        case MediaType.animation:
          if (item.platformId == AnimationSource.tvShow) {
            tvShowIds.add(item.externalId);
          } else {
            movieIds.add(item.externalId);
          }
        case MediaType.visualNovel:
          vnIds.add(item.externalId);
        case MediaType.anime:
          animeIds.add(item.externalId);
        case MediaType.manga:
          mangaIds.add(item.externalId);
        case MediaType.book:
          bookIds.add(item.externalId);
        case MediaType.audio:
          audioIds.add(item.externalId);
        case MediaType.custom:
          customIds.add(item.externalId);
      }
    }

    // Parallel — all queries are independent.
    final List<Object> results = await Future.wait(<Future<Object>>[
      gameIds.isNotEmpty
          ? _gameDao.getGamesByIds(gameIds)
          : Future<List<Game>>.value(<Game>[]),
      movieIds.isNotEmpty
          ? _movieDao.getMoviesByTmdbIds(movieIds)
          : Future<List<Movie>>.value(<Movie>[]),
      tvShowIds.isNotEmpty
          ? _tvShowDao.getTvShowsByTmdbIds(tvShowIds)
          : Future<List<TvShow>>.value(<TvShow>[]),
      vnIds.isNotEmpty
          ? _visualNovelDao.getVisualNovelsByNumericIds(vnIds)
          : Future<List<VisualNovel>>.value(<VisualNovel>[]),
      mangaIds.isNotEmpty
          ? _mangaDao.getMangaByIds(mangaIds)
          : Future<List<Manga>>.value(<Manga>[]),
      animeIds.isNotEmpty
          ? _animeDao.getAnimeByIds(animeIds)
          : Future<List<Anime>>.value(<Anime>[]),
      customIds.isNotEmpty
          ? _customMediaDao.getByIds(customIds)
          : Future<List<CustomMedia>>.value(<CustomMedia>[]),
      platformIds.isNotEmpty
          ? _gameDao.getPlatformsByIds(platformIds.toList())
          : Future<List<Platform>>.value(<Platform>[]),
      bookIds.isNotEmpty
          ? _bookDao.getBooksByIds(bookIds)
          : Future<List<Book>>.value(<Book>[]),
      audioIds.isNotEmpty
          ? _audioDao.getAudioItemsByIds(audioIds)
          : Future<List<AudioItem>>.value(<AudioItem>[]),
    ]);

    final List<Game> games = results[0] as List<Game>;
    final List<Movie> movies = results[1] as List<Movie>;
    final List<TvShow> tvShows = results[2] as List<TvShow>;
    final List<VisualNovel> visualNovels = results[3] as List<VisualNovel>;
    final List<Manga> mangas = results[4] as List<Manga>;
    final List<Anime> animes = results[5] as List<Anime>;
    final List<CustomMedia> customMediaList = results[6] as List<CustomMedia>;
    final List<Platform> platforms = results[7] as List<Platform>;
    final List<Book> books = results[8] as List<Book>;
    final List<AudioItem> audioItems = results[9] as List<AudioItem>;

    final Map<int, Platform> platformsMap = <int, Platform>{
      for (final Platform p in platforms) p.id: p,
    };

    // Custom games keep their platform FK on `custom_items`, so fetch the
    // platform ids the games pass above did not already cover.
    final List<int> customPlatformIds = <int>[
      for (final CustomMedia c in customMediaList)
        if (c.platformId != null && !platformsMap.containsKey(c.platformId))
          c.platformId!,
    ];
    if (customPlatformIds.isNotEmpty) {
      final List<Platform> extra =
          await _gameDao.getPlatformsByIds(customPlatformIds);
      for (final Platform p in extra) {
        platformsMap[p.id] = p;
      }
    }

    // Resolve numeric genre IDs to names where unresolved.
    final List<Movie> resolvedMovies = await _resolveGenresIfNeeded(
      movies,
      'movie',
      (Movie m) => m.genres,
      (Movie m, List<String> g) => m.copyWith(genres: g),
    );
    final List<TvShow> resolvedTvShows = await _resolveGenresIfNeeded(
      tvShows,
      'tv',
      (TvShow t) => t.genres,
      (TvShow t, List<String> g) => t.copyWith(genres: g),
    );

    final Map<int, Game> gamesMap = <int, Game>{
      for (final Game g in games) g.id: g,
    };
    // Movies are keyed by `(source, id)` — TMDB and TheTVDB can share a
    // numeric id, so a plain id-keyed map would collapse them.
    final Map<String, Movie> moviesMap = <String, Movie>{
      for (final Movie m in resolvedMovies) '${m.source.name}:${m.tmdbId}': m,
    };
    // TV shows are keyed by `(source, id)` — ids from different providers
    // can collide numerically.
    final Map<String, TvShow> tvShowsMap = <String, TvShow>{
      for (final TvShow t in resolvedTvShows) '${t.source.name}:${t.tmdbId}': t,
    };
    final Map<int, VisualNovel> vnMap = <int, VisualNovel>{
      for (final VisualNovel vn in visualNovels) vn.numericId: vn,
    };
    // Manga is keyed by `(source, id)` — AniList and MangaBaka can share a
    // numeric id, so a plain id-keyed map would collapse them.
    final Map<String, Manga> mangaMap = <String, Manga>{
      for (final Manga m in mangas) '${m.source.name}:${m.id}': m,
    };
    // Books are keyed by `(source, id)` — OpenLibrary and Fantlab can share
    // a numeric id; `book.id` is that id as a string.
    final Map<String, Book> bookMap = <String, Book>{
      for (final Book b in books) '${b.source.name}:${b.id}': b,
    };
    final Map<String, AudioItem> audioMap = <String, AudioItem>{
      for (final AudioItem a in audioItems) '${a.source.name}:${a.id}': a,
    };
    // Keyed by `(source, id)` — ids from different providers can collide.
    final Map<String, Anime> animeMap = <String, Anime>{
      for (final Anime a in animes) '${a.source.name}:${a.id}': a,
    };
    final Map<int, CustomMedia> customMap = <int, CustomMedia>{
      for (final CustomMedia c in customMediaList) c.id: c,
    };

    return items.map((CollectionItem item) {
      switch (item.mediaType) {
        case MediaType.game:
          return item.copyWith(
            game: gamesMap[item.externalId],
            platform: item.platformId != null
                ? platformsMap[item.platformId]
                : null,
          );
        case MediaType.movie:
          return item.copyWith(
            movie: moviesMap[
                '${(item.source ?? DataSource.tmdb).name}:${item.externalId}'],
          );
        case MediaType.tvShow:
          return item.copyWith(
            tvShow: tvShowsMap[
                '${(item.source ?? DataSource.tmdb).name}:${item.externalId}'],
          );
        case MediaType.animation:
          if (item.platformId == AnimationSource.tvShow) {
            return item.copyWith(
              tvShow: tvShowsMap[
                  '${(item.source ?? DataSource.tmdb).name}:${item.externalId}'],
            );
          }
          return item.copyWith(
            movie: moviesMap[
                '${(item.source ?? DataSource.tmdb).name}:${item.externalId}'],
          );
        case MediaType.visualNovel:
          return item.copyWith(visualNovel: vnMap[item.externalId]);
        case MediaType.anime:
          return item.copyWith(
            anime: animeMap[
                '${(item.source ?? DataSource.anilist).name}:${item.externalId}'],
          );
        case MediaType.manga:
          return item.copyWith(
            manga: mangaMap[
                '${(item.source ?? DataSource.anilist).name}:${item.externalId}'],
          );
        case MediaType.book:
          return item.copyWith(
            book: bookMap[
                '${(item.source ?? DataSource.openLibrary).name}:${item.externalId}'],
          );
        case MediaType.audio:
          return item.copyWith(
            audioItem: audioMap[
                '${(item.source ?? DataSource.musicBrainz).name}:${item.externalId}'],
          );
        case MediaType.custom:
          final CustomMedia? cm = customMap[item.externalId];
          return item.copyWith(
            customMedia: cm,
            platform: cm?.platformId != null
                ? platformsMap[cm!.platformId]
                : null,
          );
      }
    }).toList();
  }

  static bool _isNumericGenre(String genre) {
    return int.tryParse(genre) != null;
  }

  /// Replaces numeric genre IDs with names via `tmdb_genres` cache.
  /// Skips work if no item has numeric IDs or the cache is empty.
  Future<List<T>> _resolveGenresIfNeeded<T>(
    List<T> items,
    String genreType,
    List<String>? Function(T item) getGenres,
    T Function(T item, List<String> genres) withGenres,
  ) async {
    if (items.isEmpty) return items;

    final bool hasUnresolved = items.any((T item) {
      final List<String>? genres = getGenres(item);
      return genres != null && genres.any(_isNumericGenre);
    });
    if (!hasUnresolved) return items;

    final Map<String, String> genreMap =
        await _movieDao.getTmdbGenreMap(genreType);
    if (genreMap.isEmpty) return items;

    return items.map((T item) {
      final List<String>? genres = getGenres(item);
      if (genres == null || genres.isEmpty) return item;
      if (!genres.any(_isNumericGenre)) return item;

      final List<String> resolved =
          genres.map((String g) => genreMap[g] ?? g).toList();
      return withGenres(item, resolved);
    }).toList();
  }
}
