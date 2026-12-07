import 'dart:math';

import 'package:core/models/collection_item.dart';
import 'package:core/models/item_status.dart';
import 'package:core/models/media_type.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tonkatsu_box/shared/utils/random_item_pick.dart';

import '../../helpers/test_helpers.dart';

CollectionItem _item(int id, ItemStatus status) =>
    createTestCollectionItem(id: id, mediaType: MediaType.game, status: status);

void main() {
  group('pickRandomItem', () {
    final List<CollectionItem> mixed = <CollectionItem>[
      _item(1, ItemStatus.completed),
      _item(2, ItemStatus.notStarted),
      _item(3, ItemStatus.inProgress),
      _item(4, ItemStatus.planned),
      _item(5, ItemStatus.dropped),
      _item(6, ItemStatus.replaying),
      _item(7, ItemStatus.ignored),
    ];

    test('should only pick untouched items without a status filter', () {
      final Random random = Random(7);
      final Set<int> picked = <int>{
        for (int i = 0; i < 200; i++)
          pickRandomItem(mixed, statusFiltered: false, random: random)!.id,
      };
      expect(picked, <int>{2, 4});
    });

    test('should pick from everything visible under a status filter', () {
      final Random random = Random(7);
      final Set<int> picked = <int>{
        for (int i = 0; i < 400; i++)
          pickRandomItem(mixed, statusFiltered: true, random: random)!.id,
      };
      expect(picked, <int>{1, 2, 3, 4, 5, 6, 7});
    });

    test('should return null when nothing untouched is visible', () {
      final List<CollectionItem> started = <CollectionItem>[
        _item(1, ItemStatus.completed),
        _item(2, ItemStatus.inProgress),
      ];
      expect(pickRandomItem(started, statusFiltered: false), isNull);
    });

    test('should return null for an empty list', () {
      const List<CollectionItem> none = <CollectionItem>[];
      expect(pickRandomItem(none, statusFiltered: false), isNull);
      expect(pickRandomItem(none, statusFiltered: true), isNull);
    });

    test('should return the only candidate', () {
      final CollectionItem? picked = pickRandomItem(<CollectionItem>[
        _item(1, ItemStatus.completed),
        _item(2, ItemStatus.planned),
      ], statusFiltered: false);
      expect(picked?.id, 2);
    });
  });
}
