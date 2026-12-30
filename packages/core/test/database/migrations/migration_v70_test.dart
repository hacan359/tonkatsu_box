import 'package:core/database/migrations/migration.dart';
import 'package:core/database/migrations/migration_registry.dart';
import 'package:core/database/migrations/migration_v70.dart';
import 'package:test/test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  final DatabaseFactory factory = databaseFactoryFfi;

  group('MigrationV70', () {
    late Database db;

    setUp(() async {
      db = await factory.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: 69,
          onCreate: (Database d, int _) async {
            for (final Migration m in MigrationRegistry.all) {
              if (m.version < 70) await m.migrate(d);
            }
          },
        ),
      );
    });

    tearDown(() async {
      await db.close();
    });

    Future<List<String>> columns() async {
      final List<Map<String, Object?>> rows = await db.rawQuery(
        'PRAGMA table_info(mood_grids)',
      );
      return rows.map((Map<String, Object?> r) => r['name'] as String).toList();
    }

    test('should add mood_grids.cell_width', () async {
      expect(await columns(), isNot(contains('cell_width')));

      await MigrationV70().migrate(db);

      expect(await columns(), contains('cell_width'));
    });

    test('should be a no-op when run twice', () async {
      await MigrationV70().migrate(db);
      await MigrationV70().migrate(db);

      expect(
        (await columns()).where((String c) => c == 'cell_width'),
        hasLength(1),
      );
    });

    test('should give existing grids the default width', () async {
      await db.insert('mood_grids', <String, Object?>{
        'name': 'Old',
        'rows': 2,
        'cols': 3,
      });

      await MigrationV70().migrate(db);

      final List<Map<String, Object?>> rows = await db.query('mood_grids');
      expect(rows.single['cell_width'], 140);
    });
  });
}
