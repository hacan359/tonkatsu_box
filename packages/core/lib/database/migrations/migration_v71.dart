import 'package:sqflite_common/sqlite_api.dart';

import 'migration.dart';

// One nullable column on the tag keeps "at most one folder" structural. Folder
// names are matched in Dart: SQLite `LOWER()` is ASCII-only.
class MigrationV71 extends Migration {
  @override
  int get version => 71;

  @override
  String get description => 'Tag folders: tag_folders + tags.folder_id';

  @override
  Future<void> migrate(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS tag_folders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        color INTEGER,
        sort_order INTEGER NOT NULL DEFAULT 0,
        collapsed INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_tag_folders_name '
      'ON tag_folders(name)',
    );
    await Migration.addColumnIfAbsent(
      db,
      'tags',
      'folder_id',
      'folder_id INTEGER',
    );
  }
}
