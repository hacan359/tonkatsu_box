import 'package:sqflite_common/sqlite_api.dart';

import '../query_chunk.dart';

/// Custom cards the matching `collection_items` rows point at, read before
/// the rows go so only those cards are re-checked afterwards.
Future<List<int>> customCardIds(
  DatabaseExecutor db, {
  required String where,
  List<Object?> whereArgs = const <Object?>[],
}) async {
  final List<Map<String, Object?>> rows = await db.query(
    'collection_items',
    distinct: true,
    columns: <String>['external_id'],
    where: "($where) AND media_type = 'custom'",
    whereArgs: whereArgs,
  );
  return <int>[
    for (final Map<String, Object?> r in rows) r['external_id']! as int,
  ];
}

/// A custom card belongs to nothing but what points at it; left behind, a
/// later import reusing its id would adopt it silently.
Future<void> pruneCustomCards(
  DatabaseExecutor db,
  List<int> cardIds,
) async {
  for (int i = 0; i < cardIds.length; i += kInClauseChunkSize) {
    final List<int> chunk = cardIds.sublist(
      i,
      i + kInClauseChunkSize < cardIds.length
          ? i + kInClauseChunkSize
          : cardIds.length,
    );
    final String marks = List<String>.filled(chunk.length, '?').join(',');
    await db.rawDelete('''
      DELETE FROM custom_items
      WHERE id IN ($marks)
      AND NOT EXISTS (
        SELECT 1 FROM collection_items ci
        WHERE ci.media_type = 'custom' AND ci.external_id = custom_items.id
      )
      AND NOT EXISTS (
        SELECT 1 FROM canvas_items cv
        WHERE cv.item_type = 'custom' AND cv.item_ref_id = custom_items.id
      )
      AND NOT EXISTS (
        SELECT 1 FROM mood_grid_cells mg
        WHERE mg.media_type = 'custom' AND mg.external_id = custom_items.id
      )
    ''', chunk);
  }
}

Future<int> nextSortOrder(DatabaseExecutor db, int? collectionId) async {
  final String where = collectionId != null
      ? 'WHERE collection_id = ?'
      : 'WHERE collection_id IS NULL';
  final List<Object?> args =
      collectionId != null ? <Object?>[collectionId] : <Object?>[];
  final List<Map<String, dynamic>> result = await db.rawQuery(
    'SELECT MAX(sort_order) AS max_sort FROM collection_items $where',
    args,
  );
  final int maxSort = (result.first['max_sort'] as int?) ?? -1;
  return maxSort + 1;
}
