import 'package:core/models/tag.dart';
import 'package:core/models/tag_folder.dart';
import 'package:test/test.dart';

void main() {
  group('TagFolder', () {
    const TagFolder folder = TagFolder(
      id: 3,
      name: 'Genres',
      color: 0xFF112233,
      sortOrder: 2,
      collapsed: true,
      createdAt: 1700000000,
    );

    test('should round-trip through toDb / fromDb', () {
      final TagFolder restored = TagFolder.fromDb(folder.toDb());

      expect(restored.id, 3);
      expect(restored.name, 'Genres');
      expect(restored.color, 0xFF112233);
      expect(restored.sortOrder, 2);
      expect(restored.collapsed, isTrue);
      expect(restored.createdAt, 1700000000);
    });

    test('toExport carries the name and color only', () {
      expect(folder.toExport(), <String, dynamic>{
        'name': 'Genres',
        'color': 0xFF112233,
      });
    });

    test('copyWith clears the color', () {
      expect(folder.copyWith(clearColor: true).color, isNull);
      expect(folder.copyWith(collapsed: false).collapsed, isFalse);
    });

    group('findByNameCaseInsensitive', () {
      test('should match regardless of case and outer spaces', () {
        const TagFolder cyrillic = TagFolder(
          id: 4,
          name: 'Жанры',
          createdAt: 0,
        );

        expect(
          TagFolder.findByNameCaseInsensitive(<TagFolder>[
            folder,
            cyrillic,
          ], ' жанры '),
          same(cyrillic),
        );
      });

      test('should return null when nothing matches', () {
        expect(
          TagFolder.findByNameCaseInsensitive(<TagFolder>[folder], 'Mood'),
          isNull,
        );
      });
    });
  });

  group('exportTagsWithFolders', () {
    const TagFolder folder = TagFolder(
      id: 3,
      name: 'Genres',
      color: 7,
      createdAt: 0,
    );

    test('should add the folder name and color to a filed tag', () {
      final List<Map<String, dynamic>> exported = exportTagsWithFolders(
        const <Tag>[Tag(id: 1, name: 'RPG', createdAt: 0, folderId: 3)],
        const <TagFolder>[folder],
      );

      expect(exported.single['name'], 'RPG');
      expect(exported.single['folder'], 'Genres');
      expect(exported.single['folder_color'], 7);
    });

    test('should leave an unfiled tag without folder keys', () {
      final List<Map<String, dynamic>> exported = exportTagsWithFolders(
        const <Tag>[
          Tag(id: 1, name: 'RPG', createdAt: 0),
          Tag(id: 2, name: 'Lost', createdAt: 0, folderId: 99),
        ],
        const <TagFolder>[folder],
      );

      expect(exported[0].containsKey('folder'), isFalse);
      expect(exported[1].containsKey('folder'), isFalse);
    });
  });
}
