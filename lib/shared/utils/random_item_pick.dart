import 'dart:math';

import 'package:core/models/collection_item.dart';
import 'package:core/models/item_status.dart';

const Set<ItemStatus> kRandomPickStatuses = <ItemStatus>{
  ItemStatus.notStarted,
  ItemStatus.planned,
};

/// A random item out of [visible]. An explicit status filter is the user's
/// own choice of pool; without one only untouched items qualify.
CollectionItem? pickRandomItem(
  List<CollectionItem> visible, {
  required bool statusFiltered,
  Random? random,
}) {
  final List<CollectionItem> pool = statusFiltered
      ? visible
      : visible
            .where((CollectionItem i) => kRandomPickStatuses.contains(i.status))
            .toList();
  if (pool.isEmpty) return null;
  return pool[(random ?? Random()).nextInt(pool.length)];
}
