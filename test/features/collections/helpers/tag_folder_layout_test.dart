import 'package:core/models/tag.dart';
import 'package:core/models/tag_folder.dart';
import 'package:core/models/tag_sort_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tonkatsu_box/features/collections/helpers/tag_folder_layout.dart';

import '../../../helpers/test_helpers.dart';

void main() {
  final TagFolder genres = createTestTagFolder(id: 1, name: 'Genres');
  final TagFolder mood = createTestTagFolder(id: 2, name: 'mood', sortOrder: 1);

  // Manual order: free, rpg (Genres), cozy (mood), indie (Genres), loose.
  final List<Tag> tags = <Tag>[
    createTestTag(id: 10, name: 'free'),
    createTestTag(id: 11, name: 'rpg', sortOrder: 1, folderId: 1),
    createTestTag(id: 12, name: 'cozy', sortOrder: 2, folderId: 2),
    createTestTag(id: 13, name: 'indie', sortOrder: 3, folderId: 1),
    createTestTag(id: 14, name: 'loose', sortOrder: 4),
  ];

  String describe(TagListEntry entry) => switch (entry) {
    TagFolderEntry(:final TagFolder folder, :final int tagCount) =>
      '[${folder.name} $tagCount]',
    TagEntry(:final Tag tag, :final bool inFolder) =>
      inFolder ? '  ${tag.name}' : tag.name,
  };

  List<TagListEntry> build({
    List<TagFolder>? folders,
    TagSortMode sortMode = TagSortMode.manual,
  }) {
    return buildTagListEntries(
      tags: tags,
      folders: folders ?? <TagFolder>[genres, mood],
      sortMode: sortMode,
    );
  }

  group('buildTagListEntries', () {
    test('should list unfiled tags first, then each folder with its tags', () {
      expect(build().map(describe), <String>[
        'free',
        'loose',
        '[Genres 2]',
        '  rpg',
        '  indie',
        '[mood 1]',
        '  cozy',
      ]);
    });

    test('should keep only the header of a collapsed folder', () {
      final List<TagListEntry> entries = build(
        folders: <TagFolder>[genres.copyWith(collapsed: true), mood],
      );

      expect(entries.map(describe), <String>[
        'free',
        'loose',
        '[Genres 2]',
        '[mood 1]',
        '  cozy',
      ]);
    });

    test('should show a folder that holds no tags', () {
      final List<TagListEntry> entries = build(
        folders: <TagFolder>[createTestTagFolder(id: 9, name: 'Empty')],
      );

      expect(entries.map(describe).last, '[Empty 0]');
    });

    test('should treat a tag of a missing folder as unfiled', () {
      final List<TagListEntry> entries = build(folders: <TagFolder>[mood]);

      expect(entries.map(describe), <String>[
        'free',
        'rpg',
        'indie',
        'loose',
        '[mood 1]',
        '  cozy',
      ]);
    });

    test('should sort folders and tags by name in an alphabetical mode', () {
      expect(build(sortMode: TagSortMode.alphaDesc).map(describe), <String>[
        'loose',
        'free',
        '[mood 1]',
        '  cozy',
        '[Genres 2]',
        '  rpg',
        '  indie',
      ]);
    });
  });

  group('moveTagListEntry', () {
    TagListMove move(List<TagListEntry> entries, int oldIndex, int newIndex) {
      return moveTagListEntry(
        entries: entries,
        tags: tags,
        oldIndex: oldIndex,
        newIndex: newIndex,
      );
    }

    test('should reorder a tag inside its folder', () {
      // free, loose, [Genres], rpg, indie, [mood], cozy -> indie above rpg.
      final TagListMove result = move(build(), 4, 3);

      expect(result, isA<TagMove>());
      final TagMove tagMove = result as TagMove;
      expect(tagMove.tagOrder, <int>[10, 14, 13, 11, 12]);
      expect(tagMove.folderChanged, isFalse);
      expect(tagMove.folderId, 1);
    });

    test('should file a tag dropped under another folder header', () {
      // rpg (index 3) to the end, below cozy.
      final TagMove tagMove = move(build(), 3, 6) as TagMove;

      expect(tagMove.tagId, 11);
      expect(tagMove.folderId, 2);
      expect(tagMove.folderChanged, isTrue);
      expect(tagMove.tagOrder, <int>[10, 14, 13, 12, 11]);
    });

    test('should unfile a tag dropped above the first header', () {
      final TagMove tagMove = move(build(), 6, 0) as TagMove;

      expect(tagMove.tagId, 12);
      expect(tagMove.folderId, isNull);
      expect(tagMove.folderChanged, isTrue);
      expect(tagMove.tagOrder, <int>[12, 10, 14, 11, 13]);
    });

    test('should file a tag dropped right under a collapsed header', () {
      // free, loose, [Genres collapsed], [mood], cozy -> free under Genres.
      final List<TagListEntry> entries = build(
        folders: <TagFolder>[genres.copyWith(collapsed: true), mood],
      );

      final TagMove tagMove = move(entries, 0, 2) as TagMove;

      expect(tagMove.folderId, 1);
      expect(tagMove.folderChanged, isTrue);
      // The hidden rpg and indie keep their place ahead of the newcomer.
      expect(tagMove.tagOrder, <int>[14, 11, 13, 10, 12]);
    });

    test('should keep every tag when a folder is collapsed', () {
      final List<TagListEntry> entries = build(
        folders: <TagFolder>[genres.copyWith(collapsed: true), mood],
      );

      final TagMove tagMove = move(entries, 1, 0) as TagMove;

      expect(tagMove.tagOrder, unorderedEquals(<int>[10, 11, 12, 13, 14]));
      expect(tagMove.folderChanged, isFalse);
    });

    test('should reorder folders when a header is dragged', () {
      // [mood] (index 5) above [Genres] (index 2).
      final TagListMove result = move(build(), 5, 2);

      expect(result, isA<FolderMove>());
      expect((result as FolderMove).folderOrder, <int>[2, 1]);
    });

    test('should order folders by header even when dropped among tags', () {
      // [Genres] (index 2) down between cozy's header and cozy.
      final FolderMove folderMove = move(build(), 2, 5) as FolderMove;

      expect(folderMove.folderOrder, <int>[2, 1]);
    });
  });
}
