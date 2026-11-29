import 'package:core/models/board_list_sort_mode.dart';

import '../../l10n/app_localizations.dart';

/// Presentation extras for [BoardListSortMode].
extension BoardListSortModeUi on BoardListSortMode {
  String localizedDisplayLabel(S l) => switch (this) {
    BoardListSortMode.createdDate => l.collectionListSortCreatedDate,
    BoardListSortMode.alphabetical => l.name,
    BoardListSortMode.type => l.boardListSortType,
  };

  String localizedDescription(S l, {required bool descending}) =>
      switch (this) {
        BoardListSortMode.createdDate =>
          descending ? l.sortDateOldest : l.sortDateDesc,
        BoardListSortMode.alphabetical =>
          descending
              ? l.collectionListSortAlphabeticalZA
              : l.collectionListSortAlphabeticalAZ,
        BoardListSortMode.type =>
          descending
              ? l.boardListSortMoodGridsFirst
              : l.boardListSortTierListsFirst,
      };
}
