import 'package:core/models/board_list_sort_mode.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../settings/providers/profile_provider.dart';
import '../../settings/providers/settings_provider.dart';

const String _modeKey = 'board_list_sort_mode';
const String _descKey = 'board_list_sort_desc';

typedef BoardListSort = ({BoardListSortMode mode, bool descending});

/// Newest first — the order the list had before sorting was configurable.
const BoardListSort kDefaultBoardListSort = (
  mode: BoardListSortMode.createdDate,
  descending: false,
);

/// Persisted order of the tier list / mood grid list, per profile.
final NotifierProvider<BoardListSortNotifier, BoardListSort>
boardListSortProvider = NotifierProvider<BoardListSortNotifier, BoardListSort>(
  BoardListSortNotifier.new,
);

class BoardListSortNotifier extends Notifier<BoardListSort> {
  String _key(String base) => '${base}_${ref.read(currentProfileProvider).id}';

  @override
  BoardListSort build() {
    final SharedPreferences prefs = ref.watch(sharedPreferencesProvider);
    final String? mode = prefs.getString(_key(_modeKey));
    return (
      mode: mode == null
          ? kDefaultBoardListSort.mode
          : BoardListSortMode.fromString(mode),
      descending:
          prefs.getBool(_key(_descKey)) ?? kDefaultBoardListSort.descending,
    );
  }

  void setSort(BoardListSort sort) {
    state = sort;
    final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
    prefs.setString(_key(_modeKey), sort.mode.value);
    prefs.setBool(_key(_descKey), sort.descending);
  }
}
