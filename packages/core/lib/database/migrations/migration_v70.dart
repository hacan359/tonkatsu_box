import 'package:sqflite_common/sqlite_api.dart';

import 'migration.dart';

// The cell width shapes the exported image as well as the screen, so it is a
// property of the grid like rows and cols, not a view preference.
class MigrationV70 extends Migration {
  @override
  int get version => 70;

  @override
  String get description => 'Add cell_width to mood_grids';

  @override
  Future<void> migrate(Database db) async {
    await Migration.addColumnIfAbsent(
      db,
      'mood_grids',
      'cell_width',
      'cell_width INTEGER NOT NULL DEFAULT 140',
    );
  }
}
