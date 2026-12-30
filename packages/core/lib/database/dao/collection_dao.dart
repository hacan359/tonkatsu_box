import 'package:sqflite_common/sqlite_api.dart';

import '../../models/collection.dart';
import '../../models/cover_info.dart';
import '../../models/item_status.dart';
import '../../models/media_type.dart';
import 'collection_item_helpers.dart';

class CollectionDao {
  const CollectionDao(this._getDatabase);

  final Future<Database> Function() _getDatabase;

  Future<List<Collection>> getAllCollections() async {
    final Database db = await _getDatabase();
    final List<Map<String, dynamic>> rows = await db.query(
      'collections',
      orderBy: 'created_at DESC',
    );
    return rows.map(Collection.fromDb).toList();
  }

  Future<List<Collection>> getCollectionsByType(CollectionType type) async {
    final Database db = await _getDatabase();
    final List<Map<String, dynamic>> rows = await db.query(
      'collections',
      where: 'type = ?',
      whereArgs: <Object?>[type.value],
      orderBy: 'created_at DESC',
    );
    return rows.map(Collection.fromDb).toList();
  }

  Future<Collection?> getCollectionById(int id) async {
    final Database db = await _getDatabase();
    final List<Map<String, dynamic>> rows = await db.query(
      'collections',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Collection.fromDb(rows.first);
  }

  Future<Collection?> findCollectionByName(String name) async {
    final Database db = await _getDatabase();
    final List<Map<String, dynamic>> rows = await db.query(
      'collections',
      where: 'name = ?',
      whereArgs: <Object?>[name],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Collection.fromDb(rows.first);
  }

  /// [createdAt] overrides the creation date — backup restore passes the
  /// original one so the collection keeps its history; defaults to now.
  Future<Collection> createCollection({
    required String name,
    required String author,
    CollectionType type = CollectionType.own,
    String? originalSnapshot,
    String? forkedFromAuthor,
    String? forkedFromName,
    DateTime? createdAt,
    bool isHidden = false,
  }) async {
    final Database db = await _getDatabase();
    final int timestamp =
        (createdAt ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;

    final int id = await db.insert(
      'collections',
      <String, dynamic>{
        'name': name,
        'author': author,
        'type': type.value,
        'created_at': timestamp,
        'original_snapshot': originalSnapshot,
        'forked_from_author': forkedFromAuthor,
        'forked_from_name': forkedFromName,
        'is_hidden': isHidden ? 1 : 0,
      },
    );

    return Collection(
      id: id,
      name: name,
      author: author,
      type: type,
      createdAt: DateTime.fromMillisecondsSinceEpoch(timestamp * 1000),
      originalSnapshot: originalSnapshot,
      forkedFromAuthor: forkedFromAuthor,
      forkedFromName: forkedFromName,
      isHidden: isHidden,
    );
  }

  /// Pass `clearHeroImage: true` / `clearDescription: true` to persist NULL —
  /// a plain `null` means "leave untouched".
  Future<void> updateCollection(
    int id, {
    String? name,
    String? heroImagePath,
    String? description,
    bool? isHidden,
    bool clearHeroImage = false,
    bool clearDescription = false,
  }) async {
    final Map<String, Object?> values = <String, Object?>{};
    if (name != null) values['name'] = name;
    if (heroImagePath != null) values['hero_image_path'] = heroImagePath;
    if (clearHeroImage) values['hero_image_path'] = null;
    if (description != null) values['description'] = description;
    if (clearDescription) values['description'] = null;
    if (isHidden != null) values['is_hidden'] = isHidden ? 1 : 0;
    if (values.isEmpty) return;

    final Database db = await _getDatabase();
    await db.update(
      'collections',
      values,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  /// Cascades to collection_items via FK.
  Future<void> deleteCollection(int id) async {
    final Database db = await _getDatabase();
    await db.transaction((Transaction txn) async {
      final List<int> cards = await customCardIds(
        txn,
        where: 'collection_id = ?',
        whereArgs: <Object?>[id],
      );
      await txn.delete(
        'collections',
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
      await pruneCustomCards(txn, cards);
    });
  }

  Future<int> getCollectionCount() async {
    final Database db = await _getDatabase();
    final List<Map<String, dynamic>> result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM collections',
    );
    return result.first['count'] as int;
  }

  /// Excludes NULL and the sentinel -1 (unknown platform).
  Future<List<int>> getUniquePlatformIds({int? collectionId}) async {
    final Database db = await _getDatabase();
    final StringBuffer sql = StringBuffer('''
      SELECT DISTINCT platform_id FROM collection_items
      WHERE media_type = 'game'
        AND platform_id IS NOT NULL
        AND platform_id != -1
    ''');
    final List<Object?> args = <Object?>[];
    if (collectionId != null) {
      sql.write(' AND collection_id = ?');
      args.add(collectionId);
    }
    sql.write(' ORDER BY platform_id');
    final List<Map<String, dynamic>> rows =
        await db.rawQuery(sql.toString(), args);
    return rows
        .map((Map<String, dynamic> row) => row['platform_id'] as int)
        .toList();
  }

  Future<int> getTotalItemCount() async {
    final Database db = await _getDatabase();
    final List<Map<String, dynamic>> result =
        await db.rawQuery('SELECT COUNT(*) as count FROM collection_items');
    return result.first['count'] as int;
  }

  Future<int> getCollectionItemCount(
    int? collectionId, {
    MediaType? mediaType,
  }) async {
    final Database db = await _getDatabase();
    String sql;
    final List<Object?> args = <Object?>[];
    if (collectionId != null) {
      sql =
          'SELECT COUNT(*) as count FROM collection_items '
          'WHERE collection_id = ?';
      args.add(collectionId);
    } else {
      sql =
          'SELECT COUNT(*) as count FROM collection_items '
          'WHERE collection_id IS NULL';
    }
    if (mediaType != null) {
      sql += ' AND media_type = ?';
      args.add(mediaType.value);
    }
    final List<Map<String, dynamic>> result = await db.rawQuery(sql, args);
    return result.first['count'] as int;
  }

  Future<Map<String, int>> getCollectionItemStats(int? collectionId) async {
    final Database db = await _getDatabase();
    final String where = collectionId != null
        ? 'WHERE collection_id = ?'
        : 'WHERE collection_id IS NULL';
    final List<Object?> args =
        collectionId != null ? <Object?>[collectionId] : <Object?>[];
    final List<Map<String, dynamic>> result = await db.rawQuery(
      'SELECT media_type, status, COUNT(*) as count FROM collection_items '
      '$where GROUP BY media_type, status',
      args,
    );

    final Map<String, int> stats = <String, int>{
      'total': 0,
      'completed': 0,
      'inProgress': 0,
      'notStarted': 0,
      'dropped': 0,
      'planned': 0,
      'replaying': 0,
      'gameCount': 0,
      'movieCount': 0,
      'tvShowCount': 0,
      'animationCount': 0,
      'visualNovelCount': 0,
      'mangaCount': 0,
      'animeCount': 0,
      'bookCount': 0,
      'audioCount': 0,
      'customCount': 0,
    };

    for (final Map<String, dynamic> row in result) {
      final int count = row['count'] as int;
      stats['total'] = (stats['total'] ?? 0) + count;

      final String? typeKey = switch (
          MediaType.tryFromString(row['media_type'] as String)) {
        MediaType.game => 'gameCount',
        MediaType.movie => 'movieCount',
        MediaType.tvShow => 'tvShowCount',
        MediaType.animation => 'animationCount',
        MediaType.visualNovel => 'visualNovelCount',
        MediaType.manga => 'mangaCount',
        MediaType.anime => 'animeCount',
        MediaType.book => 'bookCount',
        MediaType.audio => 'audioCount',
        MediaType.custom => 'customCount',
        null => null,
      };
      if (typeKey != null) stats[typeKey] = (stats[typeKey] ?? 0) + count;

      final String? statusKey =
          switch (ItemStatus.tryFromString(row['status'] as String)) {
        ItemStatus.completed => 'completed',
        ItemStatus.inProgress => 'inProgress',
        ItemStatus.notStarted => 'notStarted',
        ItemStatus.dropped => 'dropped',
        ItemStatus.planned => 'planned',
        ItemStatus.replaying => 'replaying',
        ItemStatus.ignored => 'ignored',
        null => null,
      };
      if (statusKey != null) {
        stats[statusKey] = (stats[statusKey] ?? 0) + count;
      }
    }

    return stats;
  }

  Future<void> clearCollectionItems(int? collectionId) async {
    final Database db = await _getDatabase();
    final String where =
        collectionId != null ? 'collection_id = ?' : 'collection_id IS NULL';
    final List<Object?> whereArgs =
        collectionId != null ? <Object?>[collectionId] : const <Object?>[];
    await db.transaction((Transaction txn) async {
      final List<int> cards =
          await customCardIds(txn, where: where, whereArgs: whereArgs);
      await txn.delete(
        'collection_items',
        where: where,
        whereArgs: whereArgs.isEmpty ? null : whereArgs,
      );
      await pruneCustomCards(txn, cards);
    });
  }

  Future<int> getUncategorizedItemCount() async {
    final Database db = await _getDatabase();
    final List<Map<String, dynamic>> result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM collection_items '
      'WHERE collection_id IS NULL',
    );
    return result.first['count'] as int;
  }

  /// Lightweight cover fetch — only URLs from cache tables, no full models.
  /// Ordering: completed > in_progress > others, then sort_order.
  Future<List<CoverInfo>> getCollectionCovers(
    int? collectionId, {
    int limit = 4,
  }) async {
    final Database db = await _getDatabase();

    final String whereClause = collectionId != null
        ? 'ci.collection_id = ?'
        : 'ci.collection_id IS NULL';
    final List<Object> args = <Object>[
      if (collectionId case final int id) id,
      limit,
    ];

    final List<Map<String, Object?>> rows = await db.rawQuery('''
      SELECT external_id, media_type, platform_id, source, thumbnail_url,
        override_cover_url
      FROM (
        SELECT ci.external_id, ci.media_type, ci.platform_id, ci.source,
          ci.status, ci.sort_order, ci.override_cover_url,
          CASE ci.media_type
            WHEN 'game' THEN g.cover_url
            WHEN 'movie' THEN m.poster_url
            WHEN 'tv_show' THEN t.poster_url
            WHEN 'animation' THEN
              CASE WHEN ci.platform_id = 1 THEN t2.poster_url
                   ELSE m2.poster_url END
            WHEN 'visual_novel' THEN vn.image_url
            WHEN 'manga' THEN mc.cover_url
            WHEN 'anime' THEN ac.cover_url
            WHEN 'book' THEN bc.cover_url
            WHEN 'audio' THEN aud.cover_url
            WHEN 'custom' THEN cm.cover_url
          END AS thumbnail_url
        FROM collection_items ci
        LEFT JOIN games g
          ON ci.media_type = 'game' AND ci.external_id = g.id
        LEFT JOIN movies_cache m
          ON ci.media_type = 'movie' AND ci.external_id = m.tmdb_id
          AND m.source = COALESCE(ci.source, 'tmdb')
        LEFT JOIN tv_shows_cache t
          ON ci.media_type = 'tv_show' AND ci.external_id = t.tmdb_id
          AND t.source = COALESCE(ci.source, 'tmdb')
        LEFT JOIN tv_shows_cache t2
          ON ci.media_type = 'animation' AND ci.platform_id = 1
          AND ci.external_id = t2.tmdb_id
          AND t2.source = COALESCE(ci.source, 'tmdb')
        LEFT JOIN movies_cache m2
          ON ci.media_type = 'animation' AND ci.platform_id != 1
          AND ci.external_id = m2.tmdb_id
          AND m2.source = COALESCE(ci.source, 'tmdb')
        LEFT JOIN visual_novels_cache vn
          ON ci.media_type = 'visual_novel' AND ci.external_id = vn.numeric_id
        LEFT JOIN manga_cache mc
          ON ci.media_type = 'manga' AND ci.external_id = mc.id
          AND mc.source = COALESCE(ci.source, 'anilist')
        LEFT JOIN anime_cache ac
          ON ci.media_type = 'anime' AND ci.external_id = ac.id
          AND ac.source = COALESCE(ci.source, 'anilist')
        LEFT JOIN books_cache bc
          ON ci.media_type = 'book'
          AND ci.external_id = CAST(bc.id AS INTEGER)
          AND bc.source = ci.source
        LEFT JOIN audio_cache aud
          ON ci.media_type = 'audio' AND ci.external_id = aud.id
          AND aud.source = COALESCE(ci.source, 'musicBrainz')
        LEFT JOIN custom_items cm
          ON ci.media_type = 'custom' AND ci.external_id = cm.id
        WHERE $whereClause
      )
      WHERE COALESCE(override_cover_url, thumbnail_url) IS NOT NULL
      ORDER BY
        CASE status
          WHEN 'completed' THEN 0
          WHEN 'in_progress' THEN 1
          ELSE 2
        END,
        sort_order
      LIMIT ?
    ''', args);

    return rows.map(CoverInfo.fromDb).toList();
  }

  /// Result includes `null` if uncategorized items match any status.
  Future<Set<int?>> getCollectionIdsWithStatuses(
    Set<ItemStatus> statuses,
  ) async {
    if (statuses.isEmpty) return <int?>{};
    final Database db = await _getDatabase();
    final String placeholders =
        List<String>.filled(statuses.length, '?').join(', ');
    final List<Map<String, dynamic>> rows = await db.rawQuery(
      'SELECT DISTINCT collection_id FROM collection_items '
      'WHERE status IN ($placeholders)',
      statuses.map((ItemStatus s) => s.value).toList(),
    );
    return rows
        .map((Map<String, dynamic> row) => row['collection_id'] as int?)
        .toSet();
  }

  /// Truncates every user table in one transaction (children before parents);
  /// static reference tables seeded by MigrationV24 are preserved.
  Future<void> clearAllData() async {
    final Database db = await _getDatabase();
    await db.transaction((Transaction txn) async {
      await txn.delete('mood_grid_cells');
      await txn.delete('mood_grids');
      await txn.delete('tier_list_entries');
      await txn.delete('tier_definitions');
      await txn.delete('tier_lists');
      await txn.delete('collection_tags');
      await txn.delete('item_tags');
      await txn.delete('tags');
      await txn.delete('tracker_achievements');
      await txn.delete('tracker_game_data');
      await txn.delete('tracker_profiles');
      await txn.delete('watched_episodes');
      await txn.delete('listened_tracks');
      await txn.delete('canvas_connections');
      await txn.delete('canvas_items');
      await txn.delete('canvas_viewport');
      await txn.delete('game_canvas_viewport');
      await txn.delete('custom_items');
      await txn.delete('collection_items');
      await txn.delete('collections');
      await txn.delete('tv_episodes_cache');
      await txn.delete('tv_seasons_cache');
      await txn.delete('tv_shows_cache');
      await txn.delete('movies_cache');
      await txn.delete('games');
      await txn.delete('visual_novels_cache');
      await txn.delete('manga_cache');
      await txn.delete('anime_cache');
      await txn.delete('books_cache');
      await txn.delete('audio_tracks_cache');
      await txn.delete('audio_cache');
      await txn.delete('wishlist');
    });
  }
}
