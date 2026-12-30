import 'package:sqflite_common/sqlite_api.dart';

import 'collection_item_helpers.dart';

class CollectionBatchDao {
  const CollectionBatchDao(this._getDatabase);

  final Future<Database> Function() _getDatabase;

  /// Bulk insert in one transaction: fills collection_id/sort_order, defaults
  /// added_at when the row has none, skips UNIQUE conflicts; returns count.
  Future<int> addItemsBatch(
    int? collectionId,
    List<Map<String, dynamic>> rows,
  ) async {
    final List<int?> ids = await addItemsBatchReturningIds(collectionId, rows);
    return ids.whereType<int>().length;
  }

  /// Same bulk insert as [addItemsBatch], but returns new row ids aligned
  /// with [rows]; `null` marks rows skipped by the unique constraint.
  Future<List<int?>> addItemsBatchReturningIds(
    int? collectionId,
    List<Map<String, dynamic>> rows,
  ) async {
    if (rows.isEmpty) return const <int?>[];
    final Database db = await _getDatabase();
    final int now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    int sortOrder = await nextSortOrder(db, collectionId);

    final List<Object?> results =
        await db.transaction((Transaction txn) async {
      final Batch batch = txn.batch();
      for (final Map<String, dynamic> row in rows) {
        batch.insert(
          'collection_items',
          <String, dynamic>{
            ...row,
            'collection_id': collectionId,
            'added_at': (row['added_at'] as int?) ?? now,
            'sort_order': sortOrder++,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      return batch.commit();
    });

    return <int?>[
      for (final Object? r in results) r is int && r > 0 ? r : null,
    ];
  }

  /// Batch-updates only the given columns per `(id, columns)` entry in one
  /// transaction; empty column maps are skipped.
  Future<void> updateItemFieldsBatch(
    List<(int id, Map<String, dynamic> fields)> updates,
  ) async {
    if (updates.isEmpty) return;
    final Database db = await _getDatabase();
    await db.transaction((Transaction txn) async {
      final Batch batch = txn.batch();
      for (final (int id, Map<String, dynamic> fields) in updates) {
        if (fields.isEmpty) continue;
        batch.update(
          'collection_items',
          fields,
          where: 'id = ?',
          whereArgs: <Object?>[id],
        );
      }
      await batch.commit(noResult: true);
    });
  }

  /// Rewrites sort_order for the given ids in a single transaction.
  Future<void> reorderItems(
    int? collectionId,
    List<int> orderedItemIds,
  ) async {
    if (orderedItemIds.isEmpty) return;

    final Database db = await _getDatabase();
    await db.transaction((Transaction txn) async {
      final Batch batch = txn.batch();
      for (int i = 0; i < orderedItemIds.length; i++) {
        batch.update(
          'collection_items',
          <String, dynamic>{'sort_order': i},
          where: 'id = ?',
          whereArgs: <Object?>[orderedItemIds[i]],
        );
      }
      await batch.commit(noResult: true);
    });
  }
}
