import 'dart:async';

import 'package:core/database/dao/collection_dao.dart';
import 'package:core/database/dao/global_tag_dao.dart';
import 'package:core/database/dao/tier_list_dao.dart';
import 'package:core/models/collected_item_info.dart';
import 'package:core/models/collection.dart';
import 'package:core/models/collection_item.dart';
import 'package:core/models/collection_list_sort_mode.dart';
import 'package:core/models/collection_sort_mode.dart';
import 'package:core/models/custom_media.dart';
import 'package:core/models/data_source.dart';
import 'package:core/models/game.dart';
import 'package:core/models/item_status.dart';
import 'package:core/models/item_status_logic.dart';
import 'package:core/models/media_type.dart';
import 'package:core/utils/cover_image_id.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/database/database_service.dart';
import '../../../data/repositories/collection_repository.dart';
import '../../../core/services/image_cache_service.dart';
import '../../../data/repositories/game_repository.dart';
import '../../home/providers/all_items_provider.dart';
import '../../releases/providers/releases_provider.dart';
import '../../tier_lists/providers/tier_list_detail_provider.dart';
import '../../settings/providers/profile_provider.dart';
import '../../settings/providers/settings_provider.dart';
import 'collection_covers_provider.dart';
import 'episode_tracker_provider.dart';
import 'global_tags_provider.dart';
import 'item_tags_provider.dart';
import 'sort_utils.dart';

final AsyncNotifierProvider<CollectionsNotifier, List<Collection>>
    collectionsProvider =
    AsyncNotifierProvider<CollectionsNotifier, List<Collection>>(
  CollectionsNotifier.new,
);

/// Runs after item / collection deletion: calendar entries and release
/// subscriptions are keyed by identity, not linked by FK, so prune manually.
Future<void> _pruneCalendarOrphans(Ref ref) async {
  await ref.read(calendarEntryDaoProvider).deleteOrphaned();
  await ref.read(trackedReleaseDaoProvider).deleteOrphaned();
  ref.invalidate(releasesProvider);
}

class CollectionsNotifier extends AsyncNotifier<List<Collection>> {
  late CollectionRepository _repository;

  @override
  Future<List<Collection>> build() async {
    _repository = ref.watch(collectionRepositoryProvider);
    return _repository.getAll();
  }

  Future<void> refresh() async {
    state = const AsyncLoading<List<Collection>>();
    state = await AsyncValue.guard(() => _repository.getAll());
  }

  Future<Collection> create({
    required String name,
    required String author,
    bool isHidden = false,
  }) async {
    final Collection collection = await _repository.create(
      name: name,
      author: author,
      isHidden: isHidden,
    );

    final List<Collection> current = state.valueOrNull ?? <Collection>[];
    state = AsyncData<List<Collection>>(<Collection>[collection, ...current]);

    return collection;
  }

  Future<void> rename(int id, String newName) async {
    await _repository.updateName(id, newName);

    final List<Collection> current = state.valueOrNull ?? <Collection>[];
    state = AsyncData<List<Collection>>(
      current.map((Collection c) {
        if (c.id == id) {
          return c.copyWith(name: newName);
        }
        return c;
      }).toList(),
    );
  }

  Future<void> setHidden(int id, {required bool isHidden}) async {
    await _repository.setHidden(id, isHidden: isHidden);

    final List<Collection> current = state.valueOrNull ?? <Collection>[];
    state = AsyncData<List<Collection>>(
      current
          .map((Collection c) => c.id == id ? c.copyWith(isHidden: isHidden) : c)
          .toList(),
    );
  }

  Future<void> updatePersonalization(
    int id, {
    String? name,
    String? heroImagePath,
    String? description,
    bool? isHidden,
    bool clearHeroImage = false,
    bool clearDescription = false,
  }) async {
    await _repository.updatePersonalization(
      id,
      name: name,
      heroImagePath: heroImagePath,
      description: description,
      isHidden: isHidden,
      clearHeroImage: clearHeroImage,
      clearDescription: clearDescription,
    );

    final List<Collection> current = state.valueOrNull ?? <Collection>[];
    state = AsyncData<List<Collection>>(
      current.map((Collection c) {
        if (c.id != id) return c;
        return c.copyWith(
          name: name,
          heroImagePath: heroImagePath,
          description: description,
          isHidden: isHidden,
          clearHeroImage: clearHeroImage,
          clearDescription: clearDescription,
        );
      }).toList(),
    );
  }

  Future<void> delete(int id) async {
    await _repository.delete(id);

    final List<Collection> current = state.valueOrNull ?? <Collection>[];
    state = AsyncData<List<Collection>>(
      current.where((Collection c) => c.id != id).toList(),
    );

    ref.invalidate(collectionStatsProvider(id));
    ref.invalidate(collectionCoversProvider(id));
    ref.invalidate(allItemsNotifierProvider);
    await _pruneCalendarOrphans(ref);
  }

}

/// `collectionId == null` selects uncategorized items.
final FutureProviderFamily<CollectionStats, int?> collectionStatsProvider =
    FutureProvider.family<CollectionStats, int?>(
  (Ref ref, int? collectionId) async {
    final CollectionRepository repository =
        ref.watch(collectionRepositoryProvider);
    return repository.getStats(collectionId);
  },
);

String _sortModeKey(int? collectionId) =>
    'collection_sort_mode_${collectionId ?? "uncategorized"}';

String _sortDescKey(int? collectionId) =>
    'collection_sort_desc_${collectionId ?? "uncategorized"}';

/// `collectionId == null` selects uncategorized items.
final NotifierProviderFamily<CollectionSortNotifier, CollectionSortMode, int?>
    collectionSortProvider =
    NotifierProvider.family<CollectionSortNotifier, CollectionSortMode, int?>(
  CollectionSortNotifier.new,
);

class CollectionSortNotifier extends FamilyNotifier<CollectionSortMode, int?> {
  @override
  CollectionSortMode build(int? arg) {
    _loadFromPrefs(arg);
    return CollectionSortMode.lastActivity;
  }

  Future<void> _loadFromPrefs(int? collectionId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? value = prefs.getString(_sortModeKey(collectionId));
    if (value != null) {
      state = CollectionSortMode.fromString(value);
    }
  }

  // Re-sort happens automatically: CollectionItemsNotifier watches this provider.
  Future<void> setSortMode(CollectionSortMode mode) async {
    state = mode;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sortModeKey(arg), mode.value);
  }
}

/// `collectionId == null` selects uncategorized items.
final NotifierProviderFamily<CollectionSortDescNotifier, bool, int?>
    collectionSortDescProvider =
    NotifierProvider.family<CollectionSortDescNotifier, bool, int?>(
  CollectionSortDescNotifier.new,
);

class CollectionSortDescNotifier extends FamilyNotifier<bool, int?> {
  @override
  bool build(int? arg) {
    _loadFromPrefs(arg);
    return false;
  }

  Future<void> _loadFromPrefs(int? collectionId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool? value = prefs.getBool(_sortDescKey(collectionId));
    if (value != null) {
      state = value;
    }
  }

  Future<void> toggle() async {
    state = !state;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_sortDescKey(arg), state);
  }

  Future<void> setDescending({required bool descending}) async {
    state = descending;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_sortDescKey(arg), descending);
  }
}

const String _collectionListSortModeKey = 'collection_list_sort_mode';
const String _collectionListSortDescKey = 'collection_list_sort_desc';
const String _collectionListGridViewKey = 'collection_list_grid_view';

final NotifierProvider<CollectionListSortNotifier, CollectionListSortMode>
    collectionListSortProvider =
    NotifierProvider<CollectionListSortNotifier, CollectionListSortMode>(
  CollectionListSortNotifier.new,
);

class CollectionListSortNotifier extends Notifier<CollectionListSortMode> {
  @override
  CollectionListSortMode build() {
    _loadFromPrefs();
    return CollectionListSortMode.createdDate;
  }

  Future<void> _loadFromPrefs() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? value = prefs.getString(_collectionListSortModeKey);
    if (value != null) {
      state = CollectionListSortMode.fromString(value);
    }
  }

  Future<void> setSortMode(CollectionListSortMode mode) async {
    state = mode;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_collectionListSortModeKey, mode.value);
  }
}

final NotifierProvider<CollectionListSortDescNotifier, bool>
    collectionListSortDescProvider =
    NotifierProvider<CollectionListSortDescNotifier, bool>(
  CollectionListSortDescNotifier.new,
);

class CollectionListSortDescNotifier extends Notifier<bool> {
  @override
  bool build() {
    _loadFromPrefs();
    return false;
  }

  Future<void> _loadFromPrefs() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool? value = prefs.getBool(_collectionListSortDescKey);
    if (value != null) {
      state = value;
    }
  }

  Future<void> toggle() async {
    state = !state;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_collectionListSortDescKey, state);
  }

  Future<void> setDescending({required bool descending}) async {
    state = descending;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_collectionListSortDescKey, descending);
  }
}

/// true = grid, false = list.
final NotifierProvider<CollectionListViewModeNotifier, bool>
    collectionListViewModeProvider =
    NotifierProvider<CollectionListViewModeNotifier, bool>(
  CollectionListViewModeNotifier.new,
);

class CollectionListViewModeNotifier extends Notifier<bool> {
  @override
  bool build() {
    _loadFromPrefs();
    return true;
  }

  Future<void> _loadFromPrefs() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool? value = prefs.getBool(_collectionListGridViewKey);
    if (value != null) {
      state = value;
    }
  }

  Future<void> toggle() async {
    state = !state;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_collectionListGridViewKey, state);
  }
}

const String _homeStatusFilterKey = 'home_status_filter';
const String _homeStatusFiltersKey = 'home_status_filters';

/// An empty set means "All" (no filter); default empty.
final NotifierProvider<HomeStatusFilterNotifier, Set<ItemStatus>>
    homeStatusFilterProvider =
    NotifierProvider<HomeStatusFilterNotifier, Set<ItemStatus>>(
  HomeStatusFilterNotifier.new,
);

/// Per-profile persistence: key `home_status_filters_{profileId}`.
class HomeStatusFilterNotifier extends Notifier<Set<ItemStatus>> {
  String get _prefsKey {
    final String profileId = ref.read(currentProfileProvider).id;
    return '${_homeStatusFiltersKey}_$profileId';
  }

  /// Single-status key written before the filter became multi-select.
  String get _legacyPrefsKey {
    final String profileId = ref.read(currentProfileProvider).id;
    return '${_homeStatusFilterKey}_$profileId';
  }

  @override
  Set<ItemStatus> build() {
    final SharedPreferences prefs = ref.watch(sharedPreferencesProvider);
    final List<String>? values = prefs.getStringList(_prefsKey);
    if (values != null) {
      return values
          .map(ItemStatus.tryFromString)
          .whereType<ItemStatus>()
          .toSet();
    }
    final String? legacy = prefs.getString(_legacyPrefsKey);
    if (legacy == null || legacy == 'all') return <ItemStatus>{};
    final ItemStatus? status = ItemStatus.tryFromString(legacy);
    return status == null ? <ItemStatus>{} : <ItemStatus>{status};
  }

  void setFilter(Set<ItemStatus> statuses) {
    state = statuses;
    ref.read(sharedPreferencesProvider).setStringList(
      _prefsKey,
      statuses.map((ItemStatus s) => s.value).toList(),
    );
  }
}

const String _homeFavoriteFilterKey = 'home_favorite_filter';

/// `true` shows only favorited items on the home (All Items) screen.
final NotifierProvider<HomeFavoriteFilterNotifier, bool>
    homeFavoriteFilterProvider =
    NotifierProvider<HomeFavoriteFilterNotifier, bool>(
  HomeFavoriteFilterNotifier.new,
);

/// Per-profile persistence: key `home_favorite_filter_{profileId}`.
class HomeFavoriteFilterNotifier extends Notifier<bool> {
  String get _prefsKey {
    final String profileId = ref.read(currentProfileProvider).id;
    return '${_homeFavoriteFilterKey}_$profileId';
  }

  @override
  bool build() {
    final SharedPreferences prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getBool(_prefsKey) ?? false;
  }

  void toggle() {
    state = !state;
    ref.read(sharedPreferencesProvider).setBool(_prefsKey, state);
  }
}

/// Collection IDs containing items with any of the selected statuses.
final FutureProvider<Set<int?>> filteredCollectionIdsProvider =
    FutureProvider<Set<int?>>((Ref ref) async {
  final Set<ItemStatus> statuses = ref.watch(homeStatusFilterProvider);
  if (statuses.isEmpty) return const <int?>{};

  // Watch collectionsProvider to recompute when underlying data changes.
  ref.watch(collectionsProvider);

  final CollectionDao dao = ref.read(collectionDaoProvider);
  return dao.getCollectionIdsWithStatuses(statuses);
});

/// `collectionId == null` manages uncategorized items.
final NotifierProviderFamily<CollectionItemsNotifier,
        AsyncValue<List<CollectionItem>>, int?>
    collectionItemsNotifierProvider = NotifierProvider.family<
        CollectionItemsNotifier, AsyncValue<List<CollectionItem>>, int?>(
  CollectionItemsNotifier.new,
);

/// What leaving `completed` erased: the item as it was and its marks.
typedef ClearedEpisodeMarks = ({CollectionItem before, WatchedMarks marks});

/// Reverse of the tracker's auto-status. Only `notStarted` erases marks: any
/// other status still means "watched", and the dates feed the statistics.
Future<WatchedMarks> syncEpisodesToStatus(
  T Function<T>(ProviderListenable<T> provider) read,
  CollectionItem before,
  ItemStatus newStatus, {
  DateTime? completedAt,
}) async {
  const WatchedMarks none = <(int, int), DateTime?>{};
  final bool entering = newStatus == ItemStatus.completed;
  final bool resetting = before.status == ItemStatus.completed &&
      newStatus == ItemStatus.notStarted;
  // Building a tracker costs DB reads; only these two edges need one.
  if (before.status == newStatus ||
      !before.usesEpisodeTracker ||
      (!entering && !resetting)) {
    return none;
  }
  final EpisodeTrackerNotifier tracker = read(
    episodeTrackerNotifierProvider((
      collectionId: before.collectionId,
      showId: before.externalId,
      source: before.dataSource,
    )).notifier,
  );
  if (entering) {
    unawaited(tracker.markAllWatched(at: completedAt));
    return none;
  }
  return tracker.unmarkAllWatched();
}

CollectionItem? _findLoaded(AsyncValue<List<CollectionItem>> items, int id) =>
    items.valueOrNull?.where((CollectionItem i) => i.id == id).firstOrNull;

class CollectionItemsNotifier
    extends FamilyNotifier<AsyncValue<List<CollectionItem>>, int?> {
  late CollectionRepository _repository;
  late int? _collectionId;
  late CollectionSortMode _sortMode;
  late bool _isDescending;
  late DatabaseService _db;
  late GameRepository _gameRepository;

  @override
  AsyncValue<List<CollectionItem>> build(int? arg) {
    _collectionId = arg;
    _repository = ref.watch(collectionRepositoryProvider);
    _db = ref.watch(databaseServiceProvider);
    _gameRepository = ref.watch(gameRepositoryProvider);

    _sortMode = ref.watch(collectionSortProvider(_collectionId));
    _isDescending = ref.watch(collectionSortDescProvider(_collectionId));

    _loadItems(_sortMode, isDescending: _isDescending);

    return const AsyncLoading<List<CollectionItem>>();
  }

  Future<void> _loadItems(
    CollectionSortMode sortMode, {
    bool isDescending = false,
  }) async {
    state = const AsyncLoading<List<CollectionItem>>();
    state = await AsyncValue.guard(() async {
      List<CollectionItem> items =
          await _repository.getItemsWithData(_collectionId);

      // Lazy-load platforms for game items that have platformId but no platform object.
      final bool hasMissingPlatforms = items.any(
        (CollectionItem item) =>
            item.mediaType == MediaType.game &&
            item.platformId != null &&
            item.platform == null,
      );
      if (hasMissingPlatforms) {
        final List<Game> gamesWithPlatforms = items
            .where(
              (CollectionItem item) =>
                  item.mediaType == MediaType.game && item.game != null,
            )
            .map((CollectionItem item) => item.game!)
            .toList();
        if (gamesWithPlatforms.isNotEmpty) {
          await _gameRepository
              .ensurePlatformsCached(gamesWithPlatforms);
          items = await _repository.getItemsWithData(_collectionId);
        }
      }

      return _applySortMode(items, sortMode, isDescending: isDescending);
    });
  }

  List<CollectionItem> _applySortMode(
    List<CollectionItem> items,
    CollectionSortMode sortMode, {
    bool isDescending = false,
  }) {
    final String lang = ref.read(sharedPreferencesProvider).animeMangaTitleLanguage;
    return applySortMode(
      items,
      sortMode,
      isDescending: isDescending,
      animeMangaTitleLanguage: lang,
    );
  }

  /// Re-sorts only when a changed field feeds the active sort ([affects]);
  /// manual order never re-sorts. Local only — no DB reload, so no flash.
  void _patchItem(
    int id,
    CollectionItem Function(CollectionItem) update, {
    Set<CollectionSortMode> affects = const <CollectionSortMode>{},
  }) {
    final List<CollectionItem>? items = state.valueOrNull;
    if (items == null) return;
    final List<CollectionItem> next = items
        .map((CollectionItem i) => i.id == id ? update(i) : i)
        .toList();
    final bool resort = _sortMode != CollectionSortMode.manual &&
        affects.contains(_sortMode);
    state = AsyncData<List<CollectionItem>>(
      resort
          ? _applySortMode(next, _sortMode, isDescending: _isDescending)
          : next,
    );
  }

  /// Stamps last_activity_at so activity sorting reflects a card edit. Status
  /// and explicit date edits stamp it through their own writes.
  Future<void> _stampActivity(int id, DateTime now) =>
      _repository.updateItemActivityDates(id, lastActivityAt: now);

  /// Optimistic in-state update; avoids full reload.
  void updateItemDates(
    int itemId, {
    DateTime? startedAt,
    DateTime? lastActivityAt,
    DateTime? completedAt,
    ItemStatus? status,
  }) {
    final List<CollectionItem>? items = state.valueOrNull;
    if (items == null) return;

    state = AsyncData<List<CollectionItem>>(
      items.map((CollectionItem item) {
        if (item.id == itemId) {
          return item.copyWith(
            startedAt: startedAt,
            lastActivityAt: lastActivityAt,
            completedAt: completedAt,
            status: status ?? item.status,
          );
        }
        return item;
      }).toList(),
    );
  }

  Future<void> refresh() async {
    await _loadItems(_sortMode, isDescending: _isDescending);
    ref.invalidate(collectionStatsProvider(_collectionId));
    ref.invalidate(collectionCoversProvider(_collectionId));
  }

  /// Optimistic UI update + batch sort_order persistence.
  Future<void> reorderItem(int oldIndex, int newIndex) async {
    final List<CollectionItem>? items = state.valueOrNull;
    if (items == null) return;

    final List<CollectionItem> reordered = List<CollectionItem>.of(items);
    final CollectionItem moved = reordered.removeAt(oldIndex);
    reordered.insert(newIndex, moved);

    final List<CollectionItem> updated = <CollectionItem>[];
    for (int i = 0; i < reordered.length; i++) {
      updated.add(reordered[i].copyWith(sortOrder: i));
    }
    state = AsyncData<List<CollectionItem>>(updated);

    final List<int> orderedIds =
        updated.map((CollectionItem item) => item.id).toList();
    await _db.reorderItems(_collectionId, orderedIds);
  }

  /// Only meaningful with manual sort; other modes will re-sort anyway.
  Future<void> moveItemToTop(int itemId) async {
    final List<CollectionItem>? items = state.valueOrNull;
    if (items == null) return;
    final int idx =
        items.indexWhere((CollectionItem i) => i.id == itemId);
    if (idx <= 0) return;
    await reorderItem(idx, 0);
  }

  Future<void> moveItemToBottom(int itemId) async {
    final List<CollectionItem>? items = state.valueOrNull;
    if (items == null) return;
    final int idx =
        items.indexWhere((CollectionItem i) => i.id == itemId);
    if (idx < 0 || idx == items.length - 1) return;
    await reorderItem(idx, items.length - 1);
  }

  /// Returns false if the item is already in the collection.
  Future<bool> addItem({
    required MediaType mediaType,
    required int externalId,
    int? platformId,
    DataSource? source,
    String? authorComment,
  }) async {
    final int? id = await _repository.addItem(
      collectionId: _collectionId,
      mediaType: mediaType,
      externalId: externalId,
      platformId: platformId,
      source: source,
      authorComment: authorComment,
    );

    if (id == null) return false;

    await refresh();
    _invalidateCollectedIds(mediaType);
    ref.invalidate(uncategorizedItemCountProvider);
    ref.invalidate(allItemsNotifierProvider);
    // The new item must show up in the unranked pool of this collection's
    // (and global) tier lists; their detail providers cache collection items.
    ref.invalidate(tierListDetailProvider);
    return true;
  }

  /// [coverBytes] go to the cover cache (local on desktop, the server's on
  /// web); missing [tags] are created automatically.
  Future<bool> addCustomItem(
    CustomMedia customMedia, {
    Uint8List? coverBytes,
    String? userComment,
    List<String> tags = const <String>[],
  }) async {
    try {
      final int customId = await _db.customMediaDao.create(customMedia);
      final ImageCacheService cache = ref.read(imageCacheServiceProvider);

      if (coverBytes != null) {
        final String marker = CustomMedia.localCoverMarkerFor(
          DateTime.now().millisecondsSinceEpoch,
        );
        final bool saved = await cache.saveImageBytes(
          ImageType.customCover,
          customCoverImageId(id: customId, coverUrl: marker),
          coverBytes,
        );
        // Marker in cover_url: CachedImage sees non-empty imageUrl and
        // resolves from cache without hitting the network.
        if (saved) {
          await _db.customMediaDao.update(
            customMedia.copyWith(id: customId, coverUrl: marker),
          );
        }
      } else if (customMedia.coverUrl != null &&
          customMedia.coverUrl!.isNotEmpty) {
        await cache.downloadImage(
          type: ImageType.customCover,
          imageId: customCoverImageId(
            id: customId,
            coverUrl: customMedia.coverUrl,
          ),
          remoteUrl: customMedia.coverUrl!,
        );
      }

      final int? itemId = await _repository.addItem(
        collectionId: _collectionId,
        mediaType: MediaType.custom,
        externalId: customId,
      );

      if (itemId == null) return false;

      if (userComment != null) {
        await _db.collectionItemsDao.updateItemUserComment(itemId, userComment);
      }
      if (tags.isNotEmpty) {
        await _applyItemTags(itemId, tags);
      }

      await refresh();
      ref.invalidate(uncategorizedItemCountProvider);
      ref.invalidate(allItemsNotifierProvider);
      ref.invalidate(tierListDetailProvider);
      return true;
    } catch (e, stack) {
      debugPrint('addCustomItem error: $e\n$stack');
      return false;
    }
  }

  /// Assigns global tags to [itemId], creating tags that don't exist yet
  /// (matched by name, case-insensitively) — same rule as the bulk importer.
  Future<void> _applyItemTags(int itemId, List<String> tags) async {
    final GlobalTagDao tagDao = ref.read(globalTagDaoProvider);
    final Map<String, int> tagIdByName =
        await tagDao.resolveOrCreateAll(<TagSeed>[
      for (final String name in tags)
        (
          name: name,
          color: null,
          textColor: null,
          folder: null,
          folderColor: null,
        ),
    ]);
    await tagDao.setItemTags(itemId, <int>{
      for (final String name in tags)
        tagIdByName[GlobalTagDao.nameKey(name)]!,
    });
    ref.invalidate(globalTagsProvider);
    ref.invalidate(itemTagsProvider);
  }

  /// Returns false if the item is already in the target collection.
  Future<bool> cloneItem(
    int itemId, {
    required int targetCollectionId,
    required MediaType mediaType,
  }) async {
    final int? newId = await _repository.cloneItemToCollection(
      itemId,
      targetCollectionId,
    );
    if (newId == null) return false;

    // Tags are global — the copy carries the links with their manual order.
    final GlobalTagDao tagDao = ref.read(globalTagDaoProvider);
    final int copiedTags = await tagDao.copyItemTags(itemId, newId);
    if (copiedTags > 0) {
      ref.invalidate(itemTagsProvider);
    }

    ref.invalidate(collectionItemsNotifierProvider(targetCollectionId));
    ref.invalidate(collectionStatsProvider(targetCollectionId));
    ref.invalidate(collectionCoversProvider(targetCollectionId));
    _invalidateCollectedIds(mediaType);
    ref.invalidate(uncategorizedItemCountProvider);
    ref.invalidate(allItemsNotifierProvider);
    ref.invalidate(tierListDetailProvider);
    return true;
  }

  /// Returns `(success: false, sourceEmpty: false)` if target already has the item.
  Future<({bool success, bool sourceEmpty})> moveItem(
    int itemId, {
    required int? targetCollectionId,
    required MediaType mediaType,
  }) async {
    // Remove from tier-lists of source collection before the move.
    final TierListDao tierDao = ref.read(tierListDaoProvider);
    if (_collectionId != null) {
      await tierDao.removeItemFromCollectionTierLists(
        itemId,
        _collectionId!,
      );
    }

    final bool success = await _repository.moveItemToCollection(
      itemId,
      targetCollectionId,
    );
    if (!success) return (success: false, sourceEmpty: false);

    // Tags are global — they stay with the item across collections.
    await refresh();

    final bool sourceEmpty = _collectionId != null &&
        (state.valueOrNull?.isEmpty ?? false);

    ref.invalidate(collectionItemsNotifierProvider(targetCollectionId));
    ref.invalidate(collectionStatsProvider(targetCollectionId));
    ref.invalidate(collectionCoversProvider(targetCollectionId));
    ref.invalidate(collectionStatsProvider(_collectionId));
    ref.invalidate(collectionCoversProvider(_collectionId));
    ref.invalidate(uncategorizedItemCountProvider);
    _invalidateCollectedIds(mediaType);
    _invalidateEpisodeTrackers(mediaType);
    ref.invalidate(allItemsNotifierProvider);

    // Family-wide: covers the target collection's tier lists (unranked pool)
    // and global ones, not just lists the item was placed in.
    ref.invalidate(tierListDetailProvider);

    return (success: true, sourceEmpty: sourceEmpty);
  }

  Future<void> removeItem(int id, {MediaType? mediaType}) async {
    await _repository.removeItem(id);
    await refresh();
    if (mediaType != null) {
      _invalidateCollectedIds(mediaType);
    }
    ref.invalidate(uncategorizedItemCountProvider);
    ref.invalidate(allItemsNotifierProvider);
    await _pruneCalendarOrphans(ref);

    // Family-wide: the item may sit unranked in tier lists (no entry rows),
    // so per-entry lookups can't find every affected list.
    ref.invalidate(tierListDetailProvider);
  }

  /// In-memory tracker state survives the DAO-side mark transfer on move;
  /// without invalidation the target collection shows zero progress.
  void _invalidateEpisodeTrackers(MediaType mediaType) {
    if (mediaType.mayUseEpisodeTracker) {
      ref.invalidate(episodeTrackerNotifierProvider);
    }
  }

  void _invalidateCollectedIds(MediaType mediaType) {
    switch (mediaType) {
      case MediaType.game:
        ref.invalidate(collectedGameIdsProvider);
      case MediaType.movie:
        ref.invalidate(collectedMovieIdsProvider);
      case MediaType.tvShow:
        ref.invalidate(collectedTvShowIdsProvider);
      case MediaType.animation:
        ref.invalidate(collectedAnimationIdsProvider);
      case MediaType.visualNovel:
        ref.invalidate(collectedVisualNovelIdsProvider);
      case MediaType.manga:
        ref.invalidate(collectedMangaIdsProvider);
      case MediaType.anime:
        ref.invalidate(collectedAnimeIdsProvider);
      case MediaType.book:
        ref.invalidate(collectedBookIdsProvider);
      case MediaType.audio:
        ref.invalidate(collectedAudioIdsProvider);
      case MediaType.custom:
        break; // Custom items have no collected-IDs provider.
    }
  }

  /// The item as loaded here or on All Items; null before either has it.
  CollectionItem? loadedItem(int id) =>
      _findLoaded(state, id) ??
      _findLoaded(ref.read(allItemsNotifierProvider), id);

  /// Non-null when `completed` to `notStarted` erased episode marks, for an
  /// undo. [syncEpisodes] off changes the status and leaves the marks alone.
  Future<ClearedEpisodeMarks?> updateStatus(
    int id,
    ItemStatus status,
    MediaType mediaType, {
    bool syncEpisodes = true,
  }) async {
    // All Items calls in before this collection has loaded; its own list
    // still knows the old status.
    final CollectionItem? before = loadedItem(id);
    await _repository.updateItemStatus(id, status, mediaType: mediaType);

    final DateTime now = DateTime.now();
    _patchItem(
      id,
      (CollectionItem i) => i.withStatus(status, now: now),
      affects: const <CollectionSortMode>{
        CollectionSortMode.status,
        CollectionSortMode.lastActivity,
      },
    );

    ref.invalidate(collectionStatsProvider(_collectionId));
    ref
        .read(allItemsNotifierProvider.notifier)
        .updateStatusLocally(id, status);

    if (!syncEpisodes || before == null) return null;
    final WatchedMarks cleared =
        await syncEpisodesToStatus(ref.read, before, status, completedAt: now);
    return cleared.isEmpty ? null : (before: before, marks: cleared);
  }

  /// Undo for [updateStatus] leaving `completed`: status, dates, replay count
  /// and every mark come back as they were, with no auto-status in between.
  Future<void> restoreCompleted(ClearedEpisodeMarks cleared) async {
    final CollectionItem before = cleared.before;
    await updateStatus(
      before.id,
      before.status,
      before.mediaType,
      syncEpisodes: false,
    );
    // The completed transition just stamped "now" and may have bumped the
    // replay counter; the snapshot wins.
    await _repository.updateItemActivityDates(
      before.id,
      startedAt: before.startedAt,
      completedAt: before.completedAt,
      lastActivityAt: before.lastActivityAt,
      clearStartedAt: before.startedAt == null,
      clearCompletedAt: before.completedAt == null,
    );
    await _repository.updateItemRewatchCount(before.id, before.rewatchCount);
    _patchItem(
      before.id,
      (CollectionItem i) => i.copyWith(
        startedAt: before.startedAt,
        completedAt: before.completedAt,
        lastActivityAt: before.lastActivityAt,
        clearStartedAt: before.startedAt == null,
        clearCompletedAt: before.completedAt == null,
        rewatchCount: before.rewatchCount,
      ),
      affects: const <CollectionSortMode>{
        CollectionSortMode.startDate,
        CollectionSortMode.completionDate,
        CollectionSortMode.lastActivity,
      },
    );
    await ref
        .read(episodeTrackerNotifierProvider((
          collectionId: before.collectionId,
          showId: before.externalId,
          source: before.dataSource,
        )).notifier)
        .restoreWatched(cleared.marks, syncStatus: false);
  }

  /// Flips the favorite flag based on the current (loaded) state.
  Future<void> toggleFavorite(int id) async {
    final CollectionItem? target =
        state.valueOrNull?.where((CollectionItem i) => i.id == id).firstOrNull;
    await setFavorite(id, isFavorite: !(target?.isFavorite ?? false));
  }

  /// Patches local state without a reload and syncs the All Items view so
  /// both stay consistent regardless of which screen triggered the change.
  Future<void> setFavorite(int id, {required bool isFavorite}) async {
    final DateTime now = DateTime.now();
    await _repository.setItemFavorite(id, isFavorite: isFavorite);
    await _stampActivity(id, now);

    _patchItem(
      id,
      (CollectionItem i) =>
          i.copyWith(isFavorite: isFavorite, lastActivityAt: now),
      affects: const <CollectionSortMode>{
        CollectionSortMode.favorite,
        CollectionSortMode.lastActivity,
      },
    );

    ref
        .read(allItemsNotifierProvider.notifier)
        .updateFavoriteLocally(id, isFavorite: isFavorite);
  }

  // Bulk ops needing single-collection context (sort_order); collection-
  // agnostic ones (remove/move/clone/status) live in `BulkOperations`.

  /// Preserves relative order. Only meaningful with `sortMode == manual`.
  Future<void> moveItemsToTop(Iterable<int> ids) async {
    await _moveItemsToEdge(ids, toTop: true);
  }

  Future<void> moveItemsToBottom(Iterable<int> ids) async {
    await _moveItemsToEdge(ids, toTop: false);
  }

  Future<void> _moveItemsToEdge(
    Iterable<int> ids, {
    required bool toTop,
  }) async {
    final Set<int> idSet = ids.toSet();
    if (idSet.isEmpty) return;
    final List<CollectionItem>? items = state.valueOrNull;
    if (items == null || items.isEmpty) return;

    final List<CollectionItem> selected = <CollectionItem>[];
    final List<CollectionItem> rest = <CollectionItem>[];
    for (final CollectionItem i in items) {
      if (idSet.contains(i.id)) {
        selected.add(i);
      } else {
        rest.add(i);
      }
    }
    if (selected.isEmpty) return;

    final List<CollectionItem> reordered = toTop
        ? <CollectionItem>[...selected, ...rest]
        : <CollectionItem>[...rest, ...selected];

    bool changed = false;
    for (int i = 0; i < items.length; i++) {
      if (items[i].id != reordered[i].id) {
        changed = true;
        break;
      }
    }
    if (!changed) return;

    final List<CollectionItem> withSortOrder = <CollectionItem>[
      for (int i = 0; i < reordered.length; i++)
        reordered[i].copyWith(sortOrder: i),
    ];
    state = AsyncData<List<CollectionItem>>(withSortOrder);

    final List<int> orderedIds =
        withSortOrder.map((CollectionItem i) => i.id).toList();
    await _db.reorderItems(_collectionId, orderedIds);
  }

  /// Setting a date auto-syncs status (completedAt forces `completed`,
  /// startedAt promotes to `inProgress`); the `clear*` flags bypass that sync.
  Future<void> updateActivityDates(
    int id, {
    DateTime? startedAt,
    DateTime? completedAt,
    DateTime? lastActivityAt,
    bool clearStartedAt = false,
    bool clearCompletedAt = false,
    bool syncEpisodes = true,
  }) async {
    final List<CollectionItem>? items = state.valueOrNull;
    ItemStatus? newStatus;
    MediaType? mediaType;

    if (items != null && (completedAt != null || startedAt != null)) {
      final CollectionItem? target =
          items.where((CollectionItem i) => i.id == id).firstOrNull;
      if (target != null) {
        mediaType = target.mediaType;
        newStatus = computeStatusForDates(
          currentStatus: target.status,
          newCompletedAt: completedAt,
          newStartedAt: startedAt,
        );
      }
    }

    if (newStatus != null && mediaType != null) {
      await _repository.updateItemStatus(id, newStatus, mediaType: mediaType);
      final CollectionItem? before =
          items?.where((CollectionItem i) => i.id == id).firstOrNull;
      if (before != null && syncEpisodes) {
        unawaited(syncEpisodesToStatus(ref.read, before, newStatus,
            completedAt: completedAt));
      }
    }

    // Strictly after the status write: the completed transition stamps
    // completed_at = now, which must not clobber an explicit user date.
    await _repository.updateItemActivityDates(
      id,
      startedAt: startedAt,
      completedAt: completedAt,
      lastActivityAt: lastActivityAt,
      clearStartedAt: clearStartedAt,
      clearCompletedAt: clearCompletedAt,
    );

    if (items != null) {
      _patchItem(
        id,
        (CollectionItem i) => i.copyWith(
          startedAt: startedAt ?? i.startedAt,
          completedAt: completedAt ?? i.completedAt,
          clearStartedAt: clearStartedAt,
          clearCompletedAt: clearCompletedAt,
          lastActivityAt: lastActivityAt ?? i.lastActivityAt,
          status: newStatus ?? i.status,
          rewatchCount: computeRewatchCountForStatus(
            oldStatus: i.status,
            newStatus: newStatus ?? i.status,
            currentCount: i.rewatchCount,
          ),
        ),
        affects: const <CollectionSortMode>{
          CollectionSortMode.status,
          CollectionSortMode.lastActivity,
        },
      );

      if (newStatus != null) {
        ref.invalidate(collectionStatsProvider(_collectionId));
        ref.invalidate(collectionCoversProvider(_collectionId));
        ref.invalidate(allItemsNotifierProvider);
      }
    }
  }

  /// For manga, auto-syncs status with chapter progress (in/completed/reset);
  /// `dropped` is never overwritten.
  Future<void> updateProgress(
    int id, {
    int? currentSeason,
    int? currentEpisode,
  }) async {
    final DateTime now = DateTime.now();
    await _repository.updateItemProgress(
      id,
      currentSeason: currentSeason,
      currentEpisode: currentEpisode,
    );
    await _stampActivity(id, now);

    final List<CollectionItem>? items = state.valueOrNull;
    if (items != null) {
      _patchItem(
        id,
        (CollectionItem i) => i.copyWith(
          currentSeason: currentSeason ?? i.currentSeason,
          currentEpisode: currentEpisode ?? i.currentEpisode,
          lastActivityAt: now,
        ),
        affects: const <CollectionSortMode>{CollectionSortMode.lastActivity},
      );
      // The all-items screen renders progress on cards from its own copy;
      // patch it in place — invalidating would reload every item per tick.
      ref.read(allItemsNotifierProvider.notifier).updateProgressLocally(
            id,
            currentSeason: currentSeason,
            currentEpisode: currentEpisode,
            lastActivityAt: now,
          );

      await _autoUpdateMangaStatus(id, currentEpisode, currentSeason);
      await _autoUpdateAnimeStatus(id, currentEpisode);
      await _autoUpdateBookStatus(id, currentEpisode);
      await _autoUpdateCustomStatus(id, currentEpisode, currentSeason);
    }
  }

  /// Mirrors the manga path for custom items: status follows the fine-axis
  /// progress (stored in `currentEpisode`) against the item's `unitTotal`.
  Future<void> _autoUpdateCustomStatus(
    int id,
    int? newUnitValue,
    int? newGroupValue,
  ) async {
    final CollectionItem? item =
        state.valueOrNull?.where((CollectionItem i) => i.id == id).firstOrNull;
    if (item == null || item.mediaType != MediaType.custom) return;

    final int newUnit = newUnitValue ?? item.currentEpisode;
    final int newGroup = newGroupValue ?? item.currentSeason;
    final int? totalUnits = item.customUnitTotal;

    final ItemStatus? targetStatus = computeStatusFromProgress(
      currentStatus: item.status,
      hasAnyProgress: newUnit > 0 || newGroup > 0,
      isFullyCompleted: totalUnits != null && newUnit >= totalUnits,
    );

    if (targetStatus != null) {
      await updateStatus(id, targetStatus, MediaType.custom);
    }
  }

  Future<void> _autoUpdateMangaStatus(
    int id,
    int? newChapterValue,
    int? newVolumeValue,
  ) async {
    final CollectionItem? item =
        state.valueOrNull?.where((CollectionItem i) => i.id == id).firstOrNull;
    if (item == null || item.mediaType != MediaType.manga) return;

    final int newChapter = newChapterValue ?? item.currentEpisode;
    final int newVolume = newVolumeValue ?? item.currentSeason;
    final int? totalChapters = item.manga?.chapters;

    final ItemStatus? targetStatus = computeStatusFromProgress(
      currentStatus: item.status,
      hasAnyProgress: newChapter > 0 || newVolume > 0,
      isFullyCompleted:
          totalChapters != null && newChapter >= totalChapters,
    );

    if (targetStatus != null) {
      await updateStatus(id, targetStatus, MediaType.manga);
    }
  }

  Future<void> _autoUpdateAnimeStatus(
    int id,
    int? newEpisodeValue,
  ) async {
    final CollectionItem? item =
        state.valueOrNull?.where((CollectionItem i) => i.id == id).firstOrNull;
    if (item == null || item.mediaType != MediaType.anime) return;

    final int newEpisode = newEpisodeValue ?? item.currentEpisode;
    final int? totalEpisodes = item.anime?.episodes;

    final ItemStatus? targetStatus = computeStatusFromProgress(
      currentStatus: item.status,
      hasAnyProgress: newEpisode > 0,
      isFullyCompleted:
          totalEpisodes != null && newEpisode >= totalEpisodes,
    );

    if (targetStatus != null) {
      await updateStatus(id, targetStatus, MediaType.anime);
    }
  }

  /// For books, auto-syncs status from the page read (stored in
  /// `currentEpisode`); `dropped` is never overwritten.
  Future<void> _autoUpdateBookStatus(int id, int? newPageValue) async {
    final CollectionItem? item =
        state.valueOrNull?.where((CollectionItem i) => i.id == id).firstOrNull;
    if (item == null || item.mediaType != MediaType.book) return;

    final int newPage = newPageValue ?? item.currentEpisode;
    final int? totalPages = item.book?.pageCount;

    final ItemStatus? targetStatus = computeStatusFromProgress(
      currentStatus: item.status,
      hasAnyProgress: newPage > 0,
      isFullyCompleted: totalPages != null && newPage >= totalPages,
    );

    if (targetStatus != null) {
      await updateStatus(id, targetStatus, MediaType.book);
    }
  }

  Future<void> updateAuthorComment(int id, String? comment) async {
    final DateTime now = DateTime.now();
    await _repository.updateItemAuthorComment(id, comment);
    await _stampActivity(id, now);

    _patchItem(
      id,
      (CollectionItem i) => comment == null
          ? i.copyWith(clearAuthorComment: true, lastActivityAt: now)
          : i.copyWith(authorComment: comment, lastActivityAt: now),
      affects: const <CollectionSortMode>{CollectionSortMode.lastActivity},
    );
  }

  Future<void> updateUserComment(int id, String? comment) async {
    final DateTime now = DateTime.now();
    await _repository.updateItemUserComment(id, comment);
    await _stampActivity(id, now);

    _patchItem(
      id,
      (CollectionItem i) => comment == null
          ? i.copyWith(clearUserComment: true, lastActivityAt: now)
          : i.copyWith(userComment: comment, lastActivityAt: now),
      affects: const <CollectionSortMode>{CollectionSortMode.lastActivity},
    );
  }

  /// Empty / whitespace-only `name` clears the override.
  Future<void> setOverrideName(int id, String? name) async {
    final String? normalized =
        (name == null || name.trim().isEmpty) ? null : name.trim();
    final DateTime now = DateTime.now();
    await _repository.setItemOverrideName(id, normalized);
    await _stampActivity(id, now);

    _patchItem(
      id,
      (CollectionItem i) => normalized == null
          ? i.copyWith(clearOverrideName: true, lastActivityAt: now)
          : i.copyWith(overrideName: normalized, lastActivityAt: now),
      // Renaming changes displayName (name sort) and counts as activity.
      affects: const <CollectionSortMode>{
        CollectionSortMode.name,
        CollectionSortMode.lastActivity,
      },
    );
    ref.invalidate(allItemsNotifierProvider);
  }

  /// Uploaded [bytes] or a [url] become the item's cover; neither restores the
  /// API one. False when the uploaded file could not be stored.
  Future<bool> setCoverOverride(
    int id, {
    Uint8List? bytes,
    String? url,
  }) async {
    final CollectionItem? item =
        state.valueOrNull?.where((CollectionItem i) => i.id == id).firstOrNull;
    final String? previous = item?.overrideCoverUrl;
    final ImageCacheService cache = ref.read(imageCacheServiceProvider);

    String? next;
    if (bytes != null) {
      final String marker = CustomMedia.localCoverMarkerFor(
        DateTime.now().millisecondsSinceEpoch,
      );
      final bool saved = await cache.saveImageBytes(
        ImageType.coverOverride,
        overrideCoverImageId(marker),
        bytes,
      );
      if (!saved) return false;
      next = marker;
    } else if (url != null && url.trim().isNotEmpty) {
      next = url.trim();
    }
    if (next == previous) return true;

    if (next != null && !CustomMedia.isLocalCover(next)) {
      // Best effort: a miss here is downloaded later by CachedImage itself.
      await cache.downloadImage(
        type: ImageType.coverOverride,
        imageId: overrideCoverImageId(next),
        remoteUrl: next,
      );
    }

    final DateTime now = DateTime.now();
    await _repository.setItemOverrideCoverUrl(id, next);
    await _stampActivity(id, now);
    if (previous != null) await _releaseOverrideCover(cache, previous);

    _patchItem(
      id,
      (CollectionItem i) => next == null
          ? i.copyWith(clearOverrideCoverUrl: true, lastActivityAt: now)
          : i.copyWith(overrideCoverUrl: next, lastActivityAt: now),
      affects: const <CollectionSortMode>{CollectionSortMode.lastActivity},
    );
    ref.invalidate(collectionCoversProvider(_collectionId));
    ref.invalidate(allItemsNotifierProvider);
    return true;
  }

  /// Dropped right away rather than left to the orphan sweep, but only once no
  /// other item still shows the file.
  Future<void> _releaseOverrideCover(
    ImageCacheService cache,
    String overrideCoverUrl,
  ) async {
    if (await _repository.countItemsWithOverrideCover(overrideCoverUrl) > 0) {
      return;
    }
    final String imageId = overrideCoverImageId(overrideCoverUrl);
    await cache.deleteImage(ImageType.coverOverride, imageId);
    await cache.evictDecodedImage(ImageType.coverOverride, imageId);
  }

  /// [rating] is 1.0-10.0 (step 0.1), or null to clear.
  Future<void> updateUserRating(int id, double? rating) async {
    assert(
      rating == null || (rating >= 1.0 && rating <= 10.0),
      'Rating must be 1.0-10.0 or null, got $rating',
    );
    final DateTime now = DateTime.now();
    await _repository.updateItemUserRating(id, rating);
    await _stampActivity(id, now);

    _patchItem(
      id,
      (CollectionItem i) => rating == null
          ? i.copyWith(clearUserRating: true, lastActivityAt: now)
          : i.copyWith(userRating: rating, lastActivityAt: now),
      affects: const <CollectionSortMode>{
        CollectionSortMode.rating,
        CollectionSortMode.lastActivity,
      },
    );
    ref.invalidate(allItemsNotifierProvider);
  }

  Future<void> addTimeSpent(int id, int minutesToAdd) async {
    final List<CollectionItem>? items = state.valueOrNull;
    final CollectionItem? item =
        items?.cast<CollectionItem?>().firstWhere(
              (CollectionItem? i) => i?.id == id,
              orElse: () => null,
            );
    final int current = item?.timeSpentMinutes ?? 0;
    final int total = current + minutesToAdd;
    final DateTime now = DateTime.now();
    await _repository.updateItemTimeSpent(id, total);
    await _stampActivity(id, now);

    _patchItem(
      id,
      (CollectionItem i) =>
          i.copyWith(timeSpentMinutes: total, lastActivityAt: now),
      affects: const <CollectionSortMode>{CollectionSortMode.lastActivity},
    );
    ref.invalidate(allItemsNotifierProvider);
  }

  Future<void> setTimeSpent(int id, int totalMinutes) async {
    final DateTime now = DateTime.now();
    await _repository.updateItemTimeSpent(id, totalMinutes);
    await _stampActivity(id, now);

    _patchItem(
      id,
      (CollectionItem i) =>
          i.copyWith(timeSpentMinutes: totalMinutes, lastActivityAt: now),
      affects: const <CollectionSortMode>{CollectionSortMode.lastActivity},
    );
    ref.invalidate(allItemsNotifierProvider);
  }

  /// Manual override; null clears back to "not tracked". Transitions into
  /// `completed` bump the count automatically (see [updateStatus]).
  Future<void> setRewatchCount(int id, int? count) async {
    assert(count == null || count >= 0, 'Count must be >= 0 or null');
    await _repository.updateItemRewatchCount(id, count);

    _patchItem(
      id,
      (CollectionItem i) => count == null
          ? i.copyWith(clearRewatchCount: true)
          : i.copyWith(rewatchCount: count),
      affects: const <CollectionSortMode>{},
    );
    ref.invalidate(allItemsNotifierProvider);
  }
}

/// igdb_id -> collection entries.
final FutureProvider<Map<int, List<CollectedItemInfo>>>
    collectedGameIdsProvider =
    FutureProvider<Map<int, List<CollectedItemInfo>>>((Ref ref) async {
  final DatabaseService db = ref.watch(databaseServiceProvider);
  return db.getCollectedItemInfos(MediaType.game);
});

/// tmdb_id -> collection entries.
final FutureProvider<Map<int, List<CollectedItemInfo>>>
    collectedMovieIdsProvider =
    FutureProvider<Map<int, List<CollectedItemInfo>>>((Ref ref) async {
  final DatabaseService db = ref.watch(databaseServiceProvider);
  return db.getCollectedItemInfos(MediaType.movie);
});

/// tmdb_id -> collection entries.
final FutureProvider<Map<int, List<CollectedItemInfo>>>
    collectedTvShowIdsProvider =
    FutureProvider<Map<int, List<CollectedItemInfo>>>((Ref ref) async {
  final DatabaseService db = ref.watch(databaseServiceProvider);
  return db.getCollectedItemInfos(MediaType.tvShow);
});

/// tmdb_id -> collection entries.
final FutureProvider<Map<int, List<CollectedItemInfo>>>
    collectedAnimationIdsProvider =
    FutureProvider<Map<int, List<CollectedItemInfo>>>((Ref ref) async {
  final DatabaseService db = ref.watch(databaseServiceProvider);
  return db.getCollectedItemInfos(MediaType.animation);
});

/// numeric_id -> collection entries.
final FutureProvider<Map<int, List<CollectedItemInfo>>>
    collectedVisualNovelIdsProvider =
    FutureProvider<Map<int, List<CollectedItemInfo>>>((Ref ref) async {
  final DatabaseService db = ref.watch(databaseServiceProvider);
  return db.getCollectedItemInfos(MediaType.visualNovel);
});

/// numeric_id -> collection entries.
final FutureProvider<Map<int, List<CollectedItemInfo>>>
    collectedMangaIdsProvider =
    FutureProvider<Map<int, List<CollectedItemInfo>>>((Ref ref) async {
  final DatabaseService db = ref.watch(databaseServiceProvider);
  return db.getCollectedItemInfos(MediaType.manga);
});

/// numeric_id -> collection entries.
final FutureProvider<Map<int, List<CollectedItemInfo>>>
    collectedBookIdsProvider =
    FutureProvider<Map<int, List<CollectedItemInfo>>>((Ref ref) async {
  final DatabaseService db = ref.watch(databaseServiceProvider);
  return db.getCollectedItemInfos(MediaType.book);
});

/// fnv1a53(mbid) -> collection entries.
final FutureProvider<Map<int, List<CollectedItemInfo>>>
    collectedAudioIdsProvider =
    FutureProvider<Map<int, List<CollectedItemInfo>>>((Ref ref) async {
  final DatabaseService db = ref.watch(databaseServiceProvider);
  return db.getCollectedItemInfos(MediaType.audio);
});

/// anilist_id -> collection entries.
final FutureProvider<Map<int, List<CollectedItemInfo>>>
    collectedAnimeIdsProvider =
    FutureProvider<Map<int, List<CollectedItemInfo>>>((Ref ref) async {
  final DatabaseService db = ref.watch(databaseServiceProvider);
  return db.getCollectedItemInfos(MediaType.anime);
});

final FutureProvider<int> uncategorizedItemCountProvider =
    FutureProvider<int>((Ref ref) async {
  final CollectionRepository repository =
      ref.watch(collectionRepositoryProvider);
  return repository.getUncategorizedCount();
});

final Provider<List<Collection>> ownCollectionsProvider =
    Provider<List<Collection>>((Ref ref) {
  final AsyncValue<List<Collection>> allCollections =
      ref.watch(collectionsProvider);
  return allCollections.valueOrNull
          ?.where((Collection c) => c.type == CollectionType.own)
          .toList() ??
      <Collection>[];
});

