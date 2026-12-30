import 'package:core/database/migrations/migration.dart';
import 'package:core/database/migrations/migration_registry.dart';
import 'package:core/database/migrations/migration_v71.dart';
import 'package:test/test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  final DatabaseFactory factory = databaseFactoryFfi;

  group('MigrationV71', () {
    late Database db;

    setUp(() async {
      db = await factory.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: 70,
          onCreate: (Database d, int _) async {
            for (final Migration m in MigrationRegistry.all) {
              if (m.version < 71) await m.migrate(d);
            }
          },
        ),
      );
    });

    tearDown(() async {
      await db.close();
    });

    Future<List<String>> columns(String table) async {
      final List<Map<String, Object?>> rows = await db.rawQuery(
        'PRAGMA table_info($table)',
      );
      return rows.map((Map<String, Object?> r) => r['name'] as String).toList();
    }

    test('should create tag_folders and add tags.folder_id', () async {
      expect(await columns('tag_folders'), isEmpty);
      expect(await columns('tags'), isNot(contains('folder_id')));

      await MigrationV71().migrate(db);

      expect(
        await columns('tag_folders'),
        containsAll(<String>['id', 'name', 'color', 'sort_order', 'collapsed']),
      );
      expect(await columns('tags'), contains('folder_id'));
    });

    test('should be a no-op when run twice', () async {
      await MigrationV71().migrate(db);
      await MigrationV71().migrate(db);

      expect(
        (await columns('tags')).where((String c) => c == 'folder_id'),
        hasLength(1),
      );
    });

    test('should leave existing tags outside any folder', () async {
      await db.insert('tags', <String, Object?>{
        'name': 'RPG',
        'created_at': 0,
      });

      await MigrationV71().migrate(db);

      final List<Map<String, Object?>> rows = await db.query('tags');
      expect(rows.single['folder_id'], isNull);
    });

    test('should reject two folders with one name', () async {
      await MigrationV71().migrate(db);
      await db.insert('tag_folders', <String, Object?>{
        'name': 'Genres',
        'created_at': 0,
      });

      expect(
        () => db.insert('tag_folders', <String, Object?>{
          'name': 'Genres',
          'created_at': 0,
        }),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('should be the last migration in the registry', () {
      expect(MigrationRegistry.all.last, isA<MigrationV71>());
      expect(MigrationRegistry.latestVersion, 71);
    });
  });
}
