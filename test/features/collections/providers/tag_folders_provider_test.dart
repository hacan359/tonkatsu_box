import 'package:core/models/tag.dart';
import 'package:core/models/tag_folder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tonkatsu_box/core/database/database_service.dart';
import 'package:tonkatsu_box/features/collections/providers/global_tags_provider.dart';
import 'package:tonkatsu_box/features/collections/providers/tag_folders_provider.dart';

import '../../../helpers/test_helpers.dart';

void main() {
  setUpAll(registerAllFallbacks);

  late MockGlobalTagDao mockDao;
  late ProviderContainer container;

  setUp(() {
    mockDao = MockGlobalTagDao();
    when(() => mockDao.getFolders()).thenAnswer(
      (_) async => <TagFolder>[
        createTestTagFolder(id: 1, name: 'Genres'),
        createTestTagFolder(id: 2, name: 'Mood', sortOrder: 1),
      ],
    );
    when(() => mockDao.getAll()).thenAnswer(
      (_) async => <Tag>[
        createTestTag(id: 10, name: 'rpg', folderId: 1),
        createTestTag(id: 11, name: 'cozy', sortOrder: 1, folderId: 2),
      ],
    );
    container = ProviderContainer(
      overrides: <Override>[globalTagDaoProvider.overrideWithValue(mockDao)],
    );
    addTearDown(container.dispose);
  });

  TagFoldersNotifier notifier() => container.read(tagFoldersProvider.notifier);

  Future<List<TagFolder>> folders() =>
      container.read(tagFoldersProvider.future);

  group('TagFoldersNotifier', () {
    group('create', () {
      test('should append the new folder', () async {
        when(() => mockDao.createFolder('Platforms', color: null)).thenAnswer(
          (_) async => createTestTagFolder(id: 3, name: 'Platforms'),
        );
        await folders();

        final TagFolder created = await notifier().create('Platforms');

        expect(created.id, 3);
        expect((await folders()).map((TagFolder f) => f.id), <int>[1, 2, 3]);
      });

      test('should hand back the folder of a taken name', () async {
        await folders();

        final TagFolder existing = await notifier().create('genres');

        expect(existing.id, 1);
        verifyNever(
          () => mockDao.createFolder(any(), color: any(named: 'color')),
        );
      });
    });

    group('rename', () {
      test('should persist and update state', () async {
        when(() => mockDao.renameFolder(1, 'Жанры')).thenAnswer((_) async {});
        await folders();

        await notifier().rename(1, 'Жанры');

        verify(() => mockDao.renameFolder(1, 'Жанры')).called(1);
        expect((await folders()).first.name, 'Жанры');
      });

      test('should do nothing when another folder has the name', () async {
        await folders();

        await notifier().rename(1, 'mood');

        verifyNever(() => mockDao.renameFolder(any(), any()));
        expect((await folders()).first.name, 'Genres');
      });

      test('should allow changing the case of its own name', () async {
        when(() => mockDao.renameFolder(1, 'GENRES')).thenAnswer((_) async {});
        await folders();

        await notifier().rename(1, 'GENRES');

        expect((await folders()).first.name, 'GENRES');
      });
    });

    test('updateColor should set and clear the color', () async {
      when(() => mockDao.updateFolderColor(1, any())).thenAnswer((_) async {});
      await folders();

      await notifier().updateColor(1, 7);
      expect((await folders()).first.color, 7);

      await notifier().updateColor(1, null);
      expect((await folders()).first.color, isNull);
    });

    test('setCollapsed should persist the fold state', () async {
      when(() => mockDao.setFolderCollapsed(1, true)).thenAnswer((_) async {});
      await folders();

      await notifier().setCollapsed(1, true);

      verify(() => mockDao.setFolderCollapsed(1, true)).called(1);
      expect((await folders()).first.collapsed, isTrue);
    });

    test('delete should drop the folder and unfile its tags', () async {
      when(() => mockDao.deleteFolder(1)).thenAnswer((_) async {});
      await folders();
      await container.read(globalTagsProvider.future);

      await notifier().delete(1);

      expect((await folders()).map((TagFolder f) => f.id), <int>[2]);
      final List<Tag> tags = await container.read(globalTagsProvider.future);
      expect(tags.map((Tag t) => t.folderId), <int?>[null, 2]);
    });

    test('reorder should persist the new order', () async {
      when(() => mockDao.setFolderSortOrders(any())).thenAnswer((_) async {});
      await folders();

      await notifier().reorder(<int>[2, 1]);

      verify(() => mockDao.setFolderSortOrders(<int>[2, 1])).called(1);
      expect((await folders()).map((TagFolder f) => f.id), <int>[2, 1]);
    });
  });

  group('GlobalTagsNotifier.setFolder', () {
    test('should file and unfile a tag', () async {
      when(() => mockDao.setTagFolder(10, any())).thenAnswer((_) async {});
      await container.read(globalTagsProvider.future);
      final GlobalTagsNotifier tags = container.read(
        globalTagsProvider.notifier,
      );

      await tags.setFolder(10, 2);
      expect(
        (await container.read(globalTagsProvider.future)).first.folderId,
        2,
      );

      await tags.setFolder(10, null);
      verify(() => mockDao.setTagFolder(10, null)).called(1);
      expect(
        (await container.read(globalTagsProvider.future)).first.folderId,
        isNull,
      );
    });
  });
}
