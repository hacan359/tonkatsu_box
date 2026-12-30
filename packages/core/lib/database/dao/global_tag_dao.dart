import '../query_chunk.dart';
import '../../models/tag.dart';
import '../../models/tag_folder.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Name + colors for a tag to resolve or create in
/// [GlobalTagDao.resolveOrCreateAll]. [folder] applies to a created tag only.
typedef TagSeed = ({
  String name,
  int? color,
  int? textColor,
  String? folder,
  int? folderColor,
});

typedef TagFolderSeed = ({String name, int? color});

/// Reads one tag entry written by `exportTagsWithFolders` under [name].
TagSeed tagSeedFromExport(Map<String, dynamic> data, String name) {
  return (
    name: name,
    color: data['color'] as int?,
    textColor: data['text_color'] as int?,
    folder: data['folder'] as String?,
    folderColor: data['folder_color'] as int?,
  );
}

/// Deletions clean `item_tags` explicitly rather than leaning on
/// `ON DELETE CASCADE`, so they behave alike without `PRAGMA foreign_keys`.
class GlobalTagDao {
  const GlobalTagDao(this._getDatabase);

  final Future<Database> Function() _getDatabase;

  /// Sorted by manual order, then by name.
  Future<List<Tag>> getAll() async {
    final Database db = await _getDatabase();
    final List<Map<String, dynamic>> rows = await db.query(
      'tags',
      orderBy: 'sort_order ASC, name ASC',
    );
    return rows.map(Tag.fromDb).toList();
  }

  Future<Tag?> getById(int id) async {
    final Database db = await _getDatabase();
    final List<Map<String, dynamic>> rows = await db.query(
      'tags',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Tag.fromDb(rows.first);
  }

  /// Appends the new tag to the end of the manual order. If the name already
  /// exists (a caller raced another writer), adopts the existing row instead.
  Future<Tag> create(
    String name, {
    int? color,
    int? textColor,
    int? folderId,
  }) async {
    final Database db = await _getDatabase();
    final int now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final List<Map<String, Object?>> maxRow =
        await db.rawQuery('SELECT MAX(sort_order) AS m FROM tags');
    final int sortOrder = (maxRow.first['m'] as int? ?? -1) + 1;
    try {
      final int id = await db.insert('tags', <String, dynamic>{
        'name': name,
        'color': color,
        'text_color': textColor,
        'sort_order': sortOrder,
        'folder_id': folderId,
        'created_at': now,
      });
      return Tag(
        id: id,
        name: name,
        color: color,
        textColor: textColor,
        sortOrder: sortOrder,
        folderId: folderId,
        createdAt: now,
      );
    } on DatabaseException catch (e) {
      if (!e.isUniqueConstraintError()) rethrow;
      final List<Map<String, dynamic>> rows = await db.query(
        'tags',
        where: 'name = ?',
        whereArgs: <Object?>[name],
        limit: 1,
      );
      if (rows.isEmpty) rethrow;
      return Tag.fromDb(rows.first);
    }
  }

  Future<void> rename(int id, String name) async {
    final Database db = await _getDatabase();
    await db.update(
      'tags',
      <String, dynamic>{'name': name},
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<void> updateColor(int id, int? color) async {
    final Database db = await _getDatabase();
    await db.update(
      'tags',
      <String, dynamic>{'color': color},
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<void> updateTextColor(int id, int? textColor) async {
    final Database db = await _getDatabase();
    await db.update(
      'tags',
      <String, dynamic>{'text_color': textColor},
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  /// Deletes the tag together with its item links.
  Future<void> delete(int id) async {
    final Database db = await _getDatabase();
    await db.transaction((Transaction txn) async {
      await txn.delete(
        'item_tags',
        where: 'tag_id = ?',
        whereArgs: <Object?>[id],
      );
      await txn.delete('tags', where: 'id = ?', whereArgs: <Object?>[id]);
    });
  }

  /// Canonical case-insensitive key for matching tag names.
  static String nameKey(String name) => name.trim().toLowerCase();

  /// Finds a tag by name (case-insensitive) and returns its id,
  /// creating a new tag with the given colors when none exists.
  Future<int> resolveOrCreate(String name, {int? color, int? textColor}) async {
    final Map<String, int> ids = await resolveOrCreateAll(
      <TagSeed>[
        (
          name: name,
          color: color,
          textColor: textColor,
          folder: null,
          folderColor: null,
        ),
      ],
    );
    return ids[nameKey(name)]!;
  }

  /// One snapshot of the table: existing names keep their local settings,
  /// missing seeds are created. Returns a [nameKey] → id map for every seed.
  Future<Map<String, int>> resolveOrCreateAll(Iterable<TagSeed> seeds) async {
    final Map<String, int> byKey = <String, int>{
      for (final Tag tag in await getAll()) nameKey(tag.name): tag.id,
    };
    // An existing tag keeps the folder it has here, so only the folders of
    // tags about to be created are resolved.
    final Map<String, int> folderIds =
        await resolveOrCreateFolders(<TagFolderSeed>[
      for (final TagSeed seed in seeds)
        if (seed.folder case final String folder
            when !byKey.containsKey(nameKey(seed.name)))
          (name: folder, color: seed.folderColor),
    ]);
    for (final TagSeed seed in seeds) {
      final String key = nameKey(seed.name);
      if (byKey.containsKey(key)) continue;
      final String? folder = seed.folder;
      final Tag created = await create(
        seed.name,
        color: seed.color,
        textColor: seed.textColor,
        folderId: folder == null ? null : folderIds[nameKey(folder)],
      );
      byKey[key] = created.id;
    }
    return byKey;
  }

  /// Sorted by manual order, then by name.
  Future<List<TagFolder>> getFolders() async {
    final Database db = await _getDatabase();
    final List<Map<String, dynamic>> rows = await db.query(
      'tag_folders',
      orderBy: 'sort_order ASC, name ASC',
    );
    return rows.map(TagFolder.fromDb).toList();
  }

  /// Appends the folder to the end of the manual order; an already taken name
  /// adopts the existing row instead.
  Future<TagFolder> createFolder(String name, {int? color}) async {
    final Database db = await _getDatabase();
    final int now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final List<Map<String, Object?>> maxRow =
        await db.rawQuery('SELECT MAX(sort_order) AS m FROM tag_folders');
    final int sortOrder = (maxRow.first['m'] as int? ?? -1) + 1;
    try {
      final int id = await db.insert('tag_folders', <String, dynamic>{
        'name': name,
        'color': color,
        'sort_order': sortOrder,
        'created_at': now,
      });
      return TagFolder(
        id: id,
        name: name,
        color: color,
        sortOrder: sortOrder,
        createdAt: now,
      );
    } on DatabaseException catch (e) {
      if (!e.isUniqueConstraintError()) rethrow;
      final List<Map<String, dynamic>> rows = await db.query(
        'tag_folders',
        where: 'name = ?',
        whereArgs: <Object?>[name],
        limit: 1,
      );
      if (rows.isEmpty) rethrow;
      return TagFolder.fromDb(rows.first);
    }
  }

  Future<void> renameFolder(int id, String name) {
    return _updateFolder(id, <String, dynamic>{'name': name});
  }

  Future<void> updateFolderColor(int id, int? color) {
    return _updateFolder(id, <String, dynamic>{'color': color});
  }

  Future<void> setFolderCollapsed(int id, bool collapsed) {
    return _updateFolder(id, <String, dynamic>{'collapsed': collapsed ? 1 : 0});
  }

  Future<void> _updateFolder(int id, Map<String, dynamic> values) async {
    final Database db = await _getDatabase();
    await db.update(
      'tag_folders',
      values,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  /// Deletes the folder only; its tags stay and fall out of any folder.
  Future<void> deleteFolder(int id) async {
    final Database db = await _getDatabase();
    await db.transaction((Transaction txn) async {
      await txn.update(
        'tags',
        <String, dynamic>{'folder_id': null},
        where: 'folder_id = ?',
        whereArgs: <Object?>[id],
      );
      await txn.delete('tag_folders', where: 'id = ?', whereArgs: <Object?>[id]);
    });
  }

  Future<void> setFolderSortOrders(List<int> orderedIds) {
    return _writeSortOrders('tag_folders', orderedIds);
  }

  /// Pass `null` to take the tag out of its folder.
  Future<void> setTagFolder(int tagId, int? folderId) async {
    final Database db = await _getDatabase();
    await db.update(
      'tags',
      <String, dynamic>{'folder_id': folderId},
      where: 'id = ?',
      whereArgs: <Object?>[tagId],
    );
  }

  /// Existing names keep their local settings, missing folders are created in
  /// seed order. Returns a [nameKey] → id map for every named seed.
  Future<Map<String, int>> resolveOrCreateFolders(
    Iterable<TagFolderSeed> seeds,
  ) async {
    final List<TagFolderSeed> named = <TagFolderSeed>[
      for (final TagFolderSeed seed in seeds)
        if (seed.name.trim().isNotEmpty) seed,
    ];
    if (named.isEmpty) return <String, int>{};
    final Map<String, int> byKey = <String, int>{
      for (final TagFolder folder in await getFolders())
        nameKey(folder.name): folder.id,
    };
    for (final TagFolderSeed seed in named) {
      final String key = nameKey(seed.name);
      if (byKey.containsKey(key)) continue;
      final TagFolder created =
          await createFolder(seed.name.trim(), color: seed.color);
      byKey[key] = created.id;
    }
    return byKey;
  }

  /// Per-item display order: manual positions first (`NULL` = no manual
  /// order → after the positioned ones, in global tag order).
  static const String _linkOrderBy =
      'it.position IS NULL, it.position, t.sort_order, t.name';

  Future<List<int>> getTagIdsByItem(int itemId) async {
    final Database db = await _getDatabase();
    final List<Map<String, Object?>> rows = await db.rawQuery(
      'SELECT it.tag_id FROM item_tags it '
      'JOIN tags t ON t.id = it.tag_id '
      'WHERE it.item_id = ? '
      'ORDER BY $_linkOrderBy',
      <Object?>[itemId],
    );
    return rows
        .map((Map<String, Object?> r) => r['tag_id']! as int)
        .toList();
  }

  /// Tag ids for many items at once (list rendering / filtering), each list
  /// in the item's display order. Items without tags are absent from the map.
  Future<Map<int, List<int>>> getTagIdsForItems(List<int> itemIds) async {
    final Database db = await _getDatabase();
    final List<Map<String, Object?>> rows = await queryByIdsInChunks(
      itemIds,
      (List<int> chunk) => db.rawQuery(
        'SELECT it.item_id, it.tag_id FROM item_tags it '
        'JOIN tags t ON t.id = it.tag_id '
        'WHERE it.item_id IN '
        '(${List<String>.filled(chunk.length, '?').join(', ')}) '
        'ORDER BY it.item_id, $_linkOrderBy',
        chunk,
      ),
    );
    return _groupByItem(rows);
  }

  /// The whole junction as a map — items without tags are absent; each list
  /// is in the item's display order.
  Future<Map<int, List<int>>> getAllItemTags() async {
    final Database db = await _getDatabase();
    final List<Map<String, Object?>> rows = await db.rawQuery(
      'SELECT it.item_id, it.tag_id FROM item_tags it '
      'JOIN tags t ON t.id = it.tag_id '
      'ORDER BY it.item_id, $_linkOrderBy',
    );
    return _groupByItem(rows);
  }

  static Map<int, List<int>> _groupByItem(List<Map<String, Object?>> rows) {
    final Map<int, List<int>> result = <int, List<int>>{};
    for (final Map<String, Object?> row in rows) {
      result
          .putIfAbsent(row['item_id']! as int, () => <int>[])
          .add(row['tag_id']! as int);
    }
    return result;
  }

  /// Surviving links keep their manual position; new ones get `NULL` and fall
  /// back to global order, displayed after the positioned ones.
  Future<void> setItemTags(int itemId, Set<int> tagIds) async {
    final Database db = await _getDatabase();
    await db.transaction((Transaction txn) async {
      if (tagIds.isEmpty) {
        await txn.delete(
          'item_tags',
          where: 'item_id = ?',
          whereArgs: <Object?>[itemId],
        );
        return;
      }
      await txn.delete(
        'item_tags',
        where: 'item_id = ? AND tag_id NOT IN '
            '(${List<String>.filled(tagIds.length, '?').join(', ')})',
        whereArgs: <Object?>[itemId, ...tagIds],
      );
      for (final int tagId in tagIds) {
        await txn.rawInsert(
          'INSERT OR IGNORE INTO item_tags (item_id, tag_id) VALUES (?, ?)',
          <Object?>[itemId, tagId],
        );
      }
    });
  }

  /// Persists a manual per-item reorder: [orderedTagIds] in their new
  /// display order. Only existing links are touched.
  Future<void> setItemTagPositions(int itemId, List<int> orderedTagIds) async {
    if (orderedTagIds.isEmpty) return;
    final Database db = await _getDatabase();
    final Batch batch = db.batch();
    for (int i = 0; i < orderedTagIds.length; i++) {
      batch.update(
        'item_tags',
        <String, Object?>{'position': i},
        where: 'item_id = ? AND tag_id = ?',
        whereArgs: <Object?>[itemId, orderedTagIds[i]],
      );
    }
    await batch.commit(noResult: true);
  }

  /// Copies every tag link (with its manual position) from one item to
  /// another. Returns the number of links on the copy.
  Future<int> copyItemTags(int fromItemId, int toItemId) async {
    final Database db = await _getDatabase();
    await db.rawInsert(
      'INSERT OR IGNORE INTO item_tags (item_id, tag_id, position) '
      'SELECT ?, tag_id, position FROM item_tags WHERE item_id = ?',
      <Object?>[toItemId, fromItemId],
    );
    final List<Map<String, Object?>> count = await db.rawQuery(
      'SELECT COUNT(*) AS c FROM item_tags WHERE item_id = ?',
      <Object?>[toItemId],
    );
    return count.first['c'] as int? ?? 0;
  }

  /// Links [tagId] to every item in [itemIds] in one batch. Additive —
  /// existing links stay, unlike the replace-set [setItemTags].
  Future<void> addTagToItems(List<int> itemIds, int tagId) async {
    if (itemIds.isEmpty) return;
    final Database db = await _getDatabase();
    final Batch batch = db.batch();
    for (final int itemId in itemIds) {
      batch.rawInsert(
        'INSERT OR IGNORE INTO item_tags (item_id, tag_id) VALUES (?, ?)',
        <Object?>[itemId, tagId],
      );
    }
    await batch.commit(noResult: true);
  }

  /// Additive like [addTagToItems]: surviving links keep their manual position,
  /// new ones get `NULL` and land after the positioned tags.
  Future<void> addTagsToItems(List<int> itemIds, Set<int> tagIds) async {
    if (itemIds.isEmpty || tagIds.isEmpty) return;
    final Database db = await _getDatabase();
    final Batch batch = db.batch();
    for (final int itemId in itemIds) {
      for (final int tagId in tagIds) {
        batch.rawInsert(
          'INSERT OR IGNORE INTO item_tags (item_id, tag_id) VALUES (?, ?)',
          <Object?>[itemId, tagId],
        );
      }
    }
    await batch.commit(noResult: true);
  }

  /// Unlinks every tag in [tagIds] from every item in [itemIds]. The tags
  /// themselves survive even when no item is left carrying them.
  Future<void> removeTagsFromItems(
    List<int> itemIds,
    Set<int> tagIds,
  ) async {
    if (itemIds.isEmpty || tagIds.isEmpty) return;
    final Database db = await _getDatabase();
    final String tagPlaceholders =
        List<String>.filled(tagIds.length, '?').join(', ');
    // Both id lists bind into the same statement, so the item chunk has to
    // leave room for the tag ids under the variable limit.
    final int room = kInClauseChunkSize - tagIds.length;
    await queryByIdsInChunks<void>(
      itemIds,
      (List<int> chunk) async {
        await db.rawDelete(
          'DELETE FROM item_tags WHERE item_id IN '
          '(${List<String>.filled(chunk.length, '?').join(', ')}) '
          'AND tag_id IN ($tagPlaceholders)',
          <Object?>[...chunk, ...tagIds],
        );
        return const <void>[];
      },
      chunkSize: room < 1 ? 1 : room,
    );
  }

  /// Persists a manual reorder: [orderedIds] in their new display order.
  Future<void> setSortOrders(List<int> orderedIds) {
    return _writeSortOrders('tags', orderedIds);
  }

  Future<void> _writeSortOrders(String table, List<int> orderedIds) async {
    if (orderedIds.isEmpty) return;
    final Database db = await _getDatabase();
    final Batch batch = db.batch();
    for (int i = 0; i < orderedIds.length; i++) {
      batch.update(
        table,
        <String, dynamic>{'sort_order': i},
        where: 'id = ?',
        whereArgs: <Object?>[orderedIds[i]],
      );
    }
    await batch.commit(noResult: true);
  }

  /// Upsert keeping the original IDs — used by import.
  Future<void> upsertAll(List<Tag> tags) async {
    if (tags.isEmpty) return;
    final Database db = await _getDatabase();
    final Batch batch = db.batch();
    for (final Tag tag in tags) {
      batch.insert(
        'tags',
        tag.toDb(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }
}
