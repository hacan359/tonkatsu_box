import 'package:sqflite_common/sqlite_api.dart';

import '../../models/collection_item.dart';
import '../../models/data_source.dart';
import '../../models/item_status.dart';
import '../../models/item_status_logic.dart';
import '../../models/media_type.dart';
import 'collection_item_helpers.dart';

class CollectionItemsDao {
  const CollectionItemsDao(this._getDatabase);

  final Future<Database> Function() _getDatabase;

  /// [collectionId] null adds as uncategorized; returns null on UNIQUE
  /// conflict. [addedAt] overrides the added date (backup restore keeps it).
  Future<int?> addItemToCollection({
    required int? collectionId,
    required MediaType mediaType,
    required int externalId,
    int? platformId,
    DataSource? source,
    String? authorComment,
    ItemStatus status = ItemStatus.notStarted,
    DateTime? addedAt,
  }) async {
    final Database db = await _getDatabase();
    final int timestamp =
        (addedAt ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;

    try {
      final int sortOrder = await nextSortOrder(db, collectionId);
      final int id = await db.insert(
        'collection_items',
        <String, dynamic>{
          'collection_id': collectionId,
          'media_type': mediaType.value,
          'external_id': externalId,
          'platform_id': platformId,
          'source': source?.name,
          'status': status.value,
          'author_comment': authorComment,
          'added_at': timestamp,
          'sort_order': sortOrder,
        },
      );
      return id;
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        return null;
      }
      rethrow;
    }
  }

  Future<int> getNextSortOrder(int? collectionId) async =>
      nextSortOrder(await _getDatabase(), collectionId);

  /// Watch marks are keyed by (collection, source, show), not item id — they
  /// survive removal so re-adding the show restores its progress.
  Future<void> removeItemFromCollection(int id) async {
    final Database db = await _getDatabase();
    await db.transaction((Transaction txn) async {
      final List<int> cards = await customCardIds(
        txn,
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
      await txn.delete(
        'collection_items',
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
      await pruneCustomCards(txn, cards);
    });
  }

  /// The columns the watched-episodes helpers need, or null when the item
  /// row is gone.
  Future<Map<String, dynamic>?> _loadItemMeta(
    DatabaseExecutor db,
    int id,
  ) async {
    final List<Map<String, dynamic>> rows = await db.query(
      'collection_items',
      columns: <String>[
        'collection_id',
        'media_type',
        'external_id',
        'source',
        // Tells an animated series from an animated movie; only the former
        // carries watch marks.
        'platform_id',
      ],
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  /// Whether another tracker-backed item for the same show remains — shared
  /// watch marks must then stay put. Kitsu anime included.
  Future<bool> _hasTvSibling(
    DatabaseExecutor db,
    int collectionId,
    int externalId,
    String source,
  ) async {
    // Mirrors CollectionItem.usesEpisodeTrackerFor: only rows that can carry
    // watch marks count (not animated movies, not non-Kitsu anime).
    final List<Map<String, dynamic>> siblings = await db.query(
      'collection_items',
      columns: <String>['id'],
      where: 'collection_id = ? AND external_id = ? '
          "AND COALESCE(source, 'tmdb') = ? "
          "AND (media_type = 'tv_show' "
          "OR (media_type = 'animation' AND platform_id = ?) "
          "OR (media_type = 'anime' AND source = 'kitsu'))",
      whereArgs: <Object?>[
        collectionId,
        externalId,
        source,
        AnimationSource.tvShow,
      ],
      limit: 1,
    );
    return siblings.isNotEmpty;
  }

  Future<void> _deleteWatchedEpisodesUnlessShared(
    DatabaseExecutor db,
    int collectionId,
    int externalId,
    String source,
  ) async {
    if (await _hasTvSibling(db, collectionId, externalId, source)) return;
    await db.delete(
      'watched_episodes',
      where: 'collection_id = ? AND source = ? AND show_id = ?',
      whereArgs: <Object?>[
        collectionId,
        source,
        externalId,
      ],
    );
  }

  /// Sibling items keep the source rows (copy instead of move); moves
  /// to/from uncategorized leave the marks behind, like removal does.
  Future<void> _transferWatchedEpisodes(
    DatabaseExecutor db,
    Map<String, dynamic> movedItem,
    int? targetCollectionId,
  ) async {
    if (!CollectionItem.usesEpisodeTrackerFor(
      mediaType: MediaType.fromString(movedItem['media_type'] as String),
      source: DataSource.fromNameOr(
        movedItem['source'] as String?,
        DataSource.tmdb,
      ),
      platformId: movedItem['platform_id'] as int?,
    )) {
      return;
    }
    final int? oldCollectionId = movedItem['collection_id'] as int?;
    if (oldCollectionId == targetCollectionId) return;
    if (oldCollectionId == null || targetCollectionId == null) return;
    final int externalId = movedItem['external_id'] as int;
    final String source = (movedItem['source'] as String?) ?? 'tmdb';

    await db.rawInsert(
      'INSERT OR REPLACE INTO watched_episodes '
      '(collection_id, source, show_id, season_number, episode_number, '
      'watched_at) '
      'SELECT ?, source, show_id, season_number, episode_number, watched_at '
      'FROM watched_episodes '
      'WHERE collection_id = ? AND source = ? AND show_id = ?',
      <Object?>[
        targetCollectionId,
        oldCollectionId,
        source,
        externalId,
      ],
    );

    await _deleteWatchedEpisodesUnlessShared(
      db,
      oldCollectionId,
      externalId,
      source,
    );
  }

  /// Music has no sibling item kinds (the unique index bars duplicates), so
  /// a move simply moves the marks; to/from uncategorized leaves them behind.
  Future<void> _transferListenedTracks(
    DatabaseExecutor db,
    Map<String, dynamic> movedItem,
    int? targetCollectionId,
  ) async {
    if (movedItem['media_type'] != MediaType.audio.value) return;
    final int? oldCollectionId = movedItem['collection_id'] as int?;
    if (oldCollectionId == targetCollectionId) return;
    if (oldCollectionId == null || targetCollectionId == null) return;
    final int externalId = movedItem['external_id'] as int;
    final String source =
        (movedItem['source'] as String?) ?? DataSource.musicBrainz.name;

    await db.rawInsert(
      'INSERT OR REPLACE INTO listened_tracks '
      '(collection_id, source, audio_id, disc_number, track_number, '
      'listened_at) '
      'SELECT ?, source, audio_id, disc_number, track_number, listened_at '
      'FROM listened_tracks '
      'WHERE collection_id = ? AND source = ? AND audio_id = ?',
      <Object?>[
        targetCollectionId,
        oldCollectionId,
        source,
        externalId,
      ],
    );
    await db.delete(
      'listened_tracks',
      where: 'collection_id = ? AND source = ? AND audio_id = ?',
      whereArgs: <Object?>[oldCollectionId, source, externalId],
    );
  }

  /// Bumps last_activity_at; sets started_at/completed_at on their first
  /// transitions; recomputes rewatch_count on transitions into completed.
  Future<void> updateItemStatus(
    int id,
    ItemStatus status, {
    required MediaType mediaType,
  }) async {
    final Database db = await _getDatabase();
    final int now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    final Map<String, dynamic> updateData = <String, dynamic>{
      'status': status.value,
      'last_activity_at': now,
    };

    final List<Map<String, dynamic>> rows = await db.query(
      'collection_items',
      columns: <String>['started_at', 'status', 'rewatch_count'],
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );

    final bool hasStartedAt =
        rows.isNotEmpty && rows.first['started_at'] != null;
    final String? currentStatus =
        rows.isNotEmpty ? rows.first['status'] as String? : null;

    if (status == ItemStatus.notStarted) {
      updateData['started_at'] = null;
      updateData['completed_at'] = null;
    } else if (status == ItemStatus.inProgress) {
      updateData['completed_at'] = null;
      if (!hasStartedAt) {
        updateData['started_at'] = now;
      }
    } else if (status == ItemStatus.completed) {
      updateData['completed_at'] = now;
      if (!hasStartedAt) {
        updateData['started_at'] = now;
      }
      final int? currentCount =
          rows.isNotEmpty ? rows.first['rewatch_count'] as int? : null;
      final int? newCount = computeRewatchCountForStatus(
        oldStatus: ItemStatus.fromString(currentStatus ?? ''),
        newStatus: status,
        currentCount: currentCount,
      );
      if (newCount != currentCount) {
        updateData['rewatch_count'] = newCount;
      }
    }

    await db.update(
      'collection_items',
      updateData,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  /// Sets `rewatch_count` verbatim (manual edit / import). `null` clears the
  /// value back to "not tracked".
  Future<void> updateItemRewatchCount(int id, int? count) async {
    final Database db = await _getDatabase();
    await db.update(
      'collection_items',
      <String, dynamic>{'rewatch_count': count},
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  /// The `clear*` flags erase a date: a plain `null` means "leave unchanged",
  /// mirroring [CollectionItem.copyWith]. Status is deliberately not touched.
  Future<void> updateItemActivityDates(
    int id, {
    DateTime? startedAt,
    DateTime? completedAt,
    DateTime? lastActivityAt,
    bool clearStartedAt = false,
    bool clearCompletedAt = false,
  }) async {
    final Database db = await _getDatabase();
    final Map<String, dynamic> data = <String, dynamic>{};
    if (clearStartedAt) {
      data['started_at'] = null;
    } else if (startedAt != null) {
      data['started_at'] = startedAt.millisecondsSinceEpoch ~/ 1000;
    }
    if (clearCompletedAt) {
      data['completed_at'] = null;
    } else if (completedAt != null) {
      data['completed_at'] = completedAt.millisecondsSinceEpoch ~/ 1000;
    }
    if (lastActivityAt != null) {
      data['last_activity_at'] =
          lastActivityAt.millisecondsSinceEpoch ~/ 1000;
    }
    if (data.isEmpty) return;
    await db.update(
      'collection_items',
      data,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<void> updateItemProgress(
    int id, {
    int? currentSeason,
    int? currentEpisode,
  }) async {
    final Database db = await _getDatabase();
    final Map<String, dynamic> data = <String, dynamic>{};
    if (currentSeason != null) {
      data['current_season'] = currentSeason;
    }
    if (currentEpisode != null) {
      data['current_episode'] = currentEpisode;
    }
    if (data.isEmpty) return;
    await db.update(
      'collection_items',
      data,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<void> updateItemAuthorComment(int id, String? comment) async {
    final Database db = await _getDatabase();
    await db.update(
      'collection_items',
      <String, dynamic>{'author_comment': comment},
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<void> updateItemUserComment(int id, String? comment) async {
    final Database db = await _getDatabase();
    await db.update(
      'collection_items',
      <String, dynamic>{'user_comment': comment},
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<void> updateItemTimeSpent(int id, int totalMinutes) async {
    final Database db = await _getDatabase();
    await db.update(
      'collection_items',
      <String, dynamic>{'time_spent_minutes': totalMinutes},
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<void> updateItemUserRating(int id, double? rating) async {
    final Database db = await _getDatabase();
    await db.update(
      'collection_items',
      <String, dynamic>{'user_rating': rating},
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  /// Sets a user display name; empty/whitespace input clears the override so
  /// the UI falls back to the cached API title.
  Future<void> setItemOverrideName(int id, String? name) async {
    final Database db = await _getDatabase();
    final String? normalized =
        (name == null || name.trim().isEmpty) ? null : name.trim();
    await db.update(
      'collection_items',
      <String, dynamic>{'override_name': normalized},
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  /// `null` drops the override, so the item shows its API cover again.
  Future<void> setItemOverrideCoverUrl(int id, String? url) async {
    final Database db = await _getDatabase();
    await db.update(
      'collection_items',
      <String, dynamic>{'override_cover_url': url},
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  /// One override file can back several items (an import into two
  /// collections), so it is deleted only once no row points at it.
  Future<int> countItemsWithOverrideCover(String url) async {
    final Database db = await _getDatabase();
    final List<Map<String, dynamic>> rows = await db.rawQuery(
      'SELECT COUNT(*) AS c FROM collection_items WHERE override_cover_url = ?',
      <Object?>[url],
    );
    return (rows.first['c'] as int?) ?? 0;
  }

  Future<void> setItemFavorite(int id, {required bool isFavorite}) async {
    final Database db = await _getDatabase();
    await db.update(
      'collection_items',
      <String, dynamic>{'is_favorite': isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  /// Moves item to another collection (null = uncategorized), appending to its
  /// sort order; tv watch progress moves along. False on UNIQUE conflict.
  Future<bool> updateItemCollectionId(int id, int? collectionId) async {
    final Database db = await _getDatabase();
    final int newSortOrder = await nextSortOrder(db, collectionId);
    return db.transaction((Transaction txn) async {
      final Map<String, dynamic>? item = await _loadItemMeta(txn, id);
      try {
        await txn.update(
          'collection_items',
          <String, dynamic>{
            'collection_id': collectionId,
            'sort_order': newSortOrder,
          },
          where: 'id = ?',
          whereArgs: <Object?>[id],
        );
      } on DatabaseException catch (e) {
        if (e.isUniqueConstraintError()) {
          return false;
        }
        rethrow;
      }
      if (item != null) {
        await _transferWatchedEpisodes(txn, item, collectionId);
        await _transferListenedTracks(txn, item, collectionId);
      }
      return true;
    });
  }

  /// Full-row copy overriding only id/collection_id/added_at/sort_order;
  /// tag_id cleared (tags are per collection). Null on UNIQUE conflict.
  Future<int?> cloneItemToCollection(
    int itemId,
    int targetCollectionId,
  ) async {
    final Database db = await _getDatabase();

    final List<Map<String, dynamic>> rows = await db.query(
      'collection_items',
      where: 'id = ?',
      whereArgs: <Object?>[itemId],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final int now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final int sortOrder = await nextSortOrder(db, targetCollectionId);

    final Map<String, dynamic> clone = Map<String, dynamic>.of(rows.first)
      ..remove('id')
      ..['collection_id'] = targetCollectionId
      ..['added_at'] = now
      ..['sort_order'] = sortOrder
      ..['tag_id'] = null;

    try {
      final int newId = await db.insert('collection_items', clone);
      return newId;
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        return null;
      }
      rethrow;
    }
  }
}
