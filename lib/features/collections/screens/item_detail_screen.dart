import 'dart:async';

import 'package:core/database/dao/calendar_entry_dao.dart';
import 'package:core/database/dao/tracked_release_dao.dart';
import 'package:core/models/book.dart';
import 'package:core/models/calendar_entry.dart';
import 'package:core/models/card_link.dart';
import 'package:core/models/collected_item_info.dart';
import 'package:core/models/collection.dart';
import 'package:core/models/collection_item.dart';
import 'package:core/models/custom_media.dart';
import 'package:core/models/anime.dart';
import 'package:core/models/audio_item.dart';
import 'package:core/models/data_source.dart';
import 'package:core/models/tag.dart';
import 'package:core/models/item_status.dart';
import 'package:core/models/manga.dart';
import 'package:core/models/media_type.dart';
import 'package:core/models/movie.dart';
import 'package:core/models/tracker_game_data.dart';
import 'package:core/models/tv_show.dart';
import 'package:core/utils/cover_image_id.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../core/services/discord_rpc_service.dart';
import '../../../core/services/image_cache_service.dart';
import '../../../core/services/tv_show_cache_warmer.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/frame_page.dart';
import '../../../shared/utils/stopped_at_progress.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/collection_picker_dialog.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/extensions/snackbar_extension.dart';
import '../../../core/database/database_service.dart';
import '../../releases/providers/releases_provider.dart';
import '../../releases/widgets/add_to_calendar_dialog.dart';
import '../../../shared/widgets/media_detail_view.dart';
import '../../../shared/widgets/media_detail/media_cover_image.dart';
import '../../../shared/navigation/search_providers.dart';
import '../../../shared/constants/platform_features.dart';
import '../helpers/collection_actions.dart';
import '../helpers/status_episodes_prompt.dart';
import '../helpers/custom_duplicate.dart';
import '../widgets/create_custom_item_dialog.dart';
import '../widgets/cover_override/igdb_cover_picker.dart';
import '../widgets/cover_override/steamgriddb_cover_picker.dart';
import '../widgets/custom_item/cover_image_picker.dart';
import '../providers/collections_provider.dart';
import '../providers/global_tags_provider.dart';
import '../providers/item_tags_provider.dart';
import '../../home/providers/all_items_provider.dart';
import '../extensions/item_display_name.dart';
import '../providers/steamgriddb_panel_provider.dart';
import '../providers/vgmaps_panel_provider.dart';
import '../widgets/episode_tracker_section.dart';
import '../widgets/item_tags_section.dart';
import '../widgets/anime_progress_section.dart';
import '../widgets/book_progress_section.dart';
import '../widgets/audio_tracker_section.dart';
import '../widgets/anime_similars_section.dart';
import '../widgets/book_similars_section.dart';
import '../widgets/manga_similars_section.dart';
import '../widgets/custom_progress_section.dart';
import '../widgets/google_books_similars_section.dart';
import '../widgets/manga_progress_section.dart';
import '../widgets/dialogs/add_time_dialog.dart';
import '../widgets/dialogs/rewatch_count_dialog.dart';
import '../providers/episode_tracker_provider.dart';
import '../providers/listened_tracks_provider.dart';
import '../providers/tracker_provider.dart';
import '../widgets/ra_achievements_section.dart';
import '../widgets/item_detail/item_detail_app_bar.dart';
import '../widgets/item_detail/item_detail_canvas_view.dart';
import '../widgets/item_detail/item_detail_media_config.dart';
import '../widgets/item_detail/item_detail_ra_badge.dart';
import '../widgets/item_detail/seasons_info.dart';
import '../widgets/item_detail/uncategorized_banner.dart';
import '../widgets/ra_link_dialog.dart';
import '../widgets/recommendations_section.dart';
import '../widgets/rename_item_dialog.dart';
import '../widgets/screenscraper_gallery_section.dart';
import '../widgets/reviews_section.dart';
import '../widgets/status_chip_row.dart';
import '../widgets/status_list.dart';
import '../../settings/providers/settings_provider.dart';
import '../../../shared/keyboard/keyboard_shortcuts.dart';
import '../../../shared/constants/collection_item_ui.dart';
import '../helpers/episode_undo.dart';
import '../../../shared/keyboard/shortcut_helper.dart';
import '../../../shared/widgets/glass_dialog.dart';

/// Unified detail screen for any collection item, dispatched off
/// [CollectionItem.mediaType].
class ItemDetailScreen extends ConsumerStatefulWidget {
  const ItemDetailScreen({
    required this.collectionId,
    required this.itemId,
    required this.isEditable,
    super.key,
  });

  /// Null for uncategorized items.
  final int? collectionId;
  final int itemId;
  final bool isEditable;

  static ShortcutGroup shortcutGroup(S l) => ShortcutGroup(
    title: l.shortcutsGroupItemDetail,
    entries: <ShortcutEntry>[
      ShortcutEntry(keys: 'Ctrl+B', description: l.shortcutToggleBoard),
      ShortcutEntry(keys: 'Ctrl+L', description: l.shortcutLockCanvas),
      ShortcutEntry(keys: 'Ctrl+M', description: l.shortcutMoveToCollection),
      ShortcutEntry(keys: 'Alt+1..5', description: l.shortcutSetRating),
      ShortcutEntry(keys: 'Alt+0', description: l.shortcutResetRating),
    ],
  );

  @override
  ConsumerState<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends ConsumerState<ItemDetailScreen> {
  static final Logger _log = Logger('ItemDetailScreen');

  bool _showCanvas = false;
  bool _isViewModeLocked = false;
  DiscordRpcService? _discordRpc;
  String? _currentItemName;

  // Comment autosave fires from MediaDetailView.dispose() when ref.read's
  // ancestor lookup is unsafe, so the container is resolved once upfront.
  late final ProviderContainer _container;

  bool get _hasCanvas => kCanvasEnabled && widget.collectionId != null;

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
  }

  void _updateDiscordPresence(CollectionItem item) {
    if (!kDiscordRpcAvailable) return;
    final SettingsState settings = ref.read(settingsNotifierProvider);
    if (!settings.discordRpcEnabled) return;
    _discordRpc ??= ref.read(discordRpcServiceProvider);
    final TrackerGameData? raData = item.mediaType == MediaType.game
        ? ref
              .read(
                trackerDetailProvider((
                  gameId: item.externalId,
                  platformId: item.platformId,
                )),
              )
              .valueOrNull
              ?.gameData
        : null;
    _discordRpc!.updatePresence(
      item,
      raData: raData,
      animeMangaTitleLanguage: settings.animeMangaTitleLanguage,
    );
  }

  @override
  void dispose() {
    _discordRpc?.clearPresence();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<CollectionItem>> itemsAsync = ref.watch(
      collectionItemsNotifierProvider(widget.collectionId),
    );

    return itemsAsync.when(
      data: (List<CollectionItem> items) {
        final CollectionItem? item = _findItem(items);
        if (item == null) {
          return FramePage(
            onBack: () => Navigator.of(context).pop(),
            child: Center(child: Text(_notFoundMessage(context, null))),
          );
        }
        return _buildContent(item);
      },
      loading: () => FramePage(
        onBack: () => Navigator.of(context).pop(),
        child: const Center(child: CircularProgressIndicator()),
      ),
      error: (Object error, StackTrace stack) => FramePage(
        onBack: () => Navigator.of(context).pop(),
        child: Center(child: Text(S.of(context).errorPrefix(error.toString()))),
      ),
    );
  }

  void _toggleLock() {
    setState(() => _isViewModeLocked = !_isViewModeLocked);
    if (_isViewModeLocked) {
      ref
          .read(steamGridDbPanelProvider(widget.collectionId).notifier)
          .closePanel();
      ref.read(vgMapsPanelProvider(widget.collectionId).notifier).closePanel();
    }
  }

  void _handleMenuAction(ItemDetailMenuAction action, CollectionItem item) {
    switch (action) {
      case ItemDetailMenuAction.toggleCanvas:
        setState(() => _showCanvas = !_showCanvas);
      case ItemDetailMenuAction.refresh:
        _refreshFromApi(item);
      case ItemDetailMenuAction.rename:
        _renameItem(item);
      case ItemDetailMenuAction.changeCover:
        _changeCover(item);
      case ItemDetailMenuAction.resetCover:
        _setCoverOverride(item);
      case ItemDetailMenuAction.move:
        _moveToCollection(item);
      case ItemDetailMenuAction.clone:
        _cloneToCollection(item);
      case ItemDetailMenuAction.duplicateAsCustom:
        _duplicateAsCustom(item);
      case ItemDetailMenuAction.copyLink:
        CollectionActions.copyItemLink(context, item);
      case ItemDetailMenuAction.remove:
        _removeFromCollection(item);
    }
  }

  /// TV shows and anime track episodes (TMDB); everything else uses a manual
  /// calendar entry.
  bool _isEpisodeType(CollectionItem item) =>
      item.mediaType == MediaType.tvShow ||
      item.mediaType == MediaType.animation;

  Future<void> _toggleTracked(CollectionItem item) async {
    final TrackedReleaseDao dao = ref.read(trackedReleaseDaoProvider);
    final DataSource source = item.dataSource;
    final bool tracked = await dao.isTracked(
      item.externalId,
      source,
      item.mediaType,
    );
    if (tracked) {
      await dao.unsubscribe(item.externalId, source, item.mediaType);
    } else {
      await dao.subscribe(item.externalId, source, item.mediaType);
    }
    ref.invalidate(
      isReleaseTrackedProvider((
        externalId: item.externalId,
        source: source,
        mediaType: item.mediaType,
      )),
    );
    ref.invalidate(releasesProvider);
  }

  Future<void> _toggleCalendarEntry(CollectionItem item) async {
    final CalendarEntryDao dao = ref.read(calendarEntryDaoProvider);
    final DataSource source = item.dataSource;
    final bool added = await dao.isAdded(
      item.externalId,
      source,
      item.mediaType,
    );
    if (added) {
      await dao.remove(item.externalId, source, item.mediaType);
    } else {
      if (!mounted) return;
      final AddToCalendarResult? result = await showAddToCalendarDialog(
        context,
        initialDate: _initialCalendarDate(item),
      );
      if (result == null || !mounted) return;
      await dao.upsert(
        CalendarEntry(
          externalId: item.externalId,
          source: source,
          mediaType: item.mediaType,
          startDate: result.date,
          recurrence: result.recurrence,
          createdAt: DateTime.now(),
        ),
      );
    }
    ref.invalidate(
      isCalendarEntryProvider((
        externalId: item.externalId,
        source: source,
        mediaType: item.mediaType,
      )),
    );
    ref.invalidate(releasesProvider);
  }

  /// Pre-selected date for the add dialog: the item's release date if it is in
  /// the future, otherwise today.
  DateTime _initialCalendarDate(CollectionItem item) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime? release = _releaseDateOf(item);
    return (release != null && release.isAfter(today)) ? release : today;
  }

  DateTime? _releaseDateOf(CollectionItem item) {
    switch (item.mediaType) {
      case MediaType.game:
        return item.game?.releaseDate;
      case MediaType.visualNovel:
        return DateTime.tryParse(item.visualNovel?.released ?? '');
      case MediaType.manga:
        final int? y = item.manga?.startYear;
        return y != null
            ? DateTime(
                y,
                item.manga?.startMonth ?? 1,
                item.manga?.startDay ?? 1,
              )
            : null;
      case MediaType.anime:
        final int? y = item.anime?.startYear;
        return y != null
            ? DateTime(
                y,
                item.anime?.startMonth ?? 1,
                item.anime?.startDay ?? 1,
              )
            : null;
      case MediaType.movie:
      case MediaType.tvShow:
      case MediaType.animation:
      case MediaType.book:
      case MediaType.audio:
      case MediaType.custom:
        return item.releaseYear != null ? DateTime(item.releaseYear!) : null;
    }
  }

  Future<void> _refreshFromApi(CollectionItem item) async {
    // Success invalidates every item list, this screen's included.
    await CollectionActions.refreshItemFromApi(
      context: context,
      ref: ref,
      item: item,
    );
  }

  void _addAnimeMangaSuggestions(
    List<RenameSuggestion> out,
    S l, {
    required String romaji,
    required String? english,
    required String? native,
  }) {
    out.add(
      RenameSuggestion(
        label: l.settingsAnimeMangaTitleLanguageRomaji,
        value: romaji,
      ),
    );
    if (english != null && english.isNotEmpty) {
      out.add(
        RenameSuggestion(
          label: l.settingsAnimeMangaTitleLanguageEnglish,
          value: english,
        ),
      );
    }
    if (native != null && native.isNotEmpty) {
      out.add(
        RenameSuggestion(
          label: l.settingsAnimeMangaTitleLanguageNative,
          value: native,
        ),
      );
    }
  }

  Future<void> _renameItem(CollectionItem item) async {
    final String original = item.cachedName ?? item.itemName;
    final S l = S.of(context);
    final List<RenameSuggestion> suggestions = <RenameSuggestion>[];
    if (item.mediaType == MediaType.anime && item.anime != null) {
      _addAnimeMangaSuggestions(
        suggestions,
        l,
        romaji: item.anime!.title,
        english: item.anime!.titleEnglish,
        native: item.anime!.titleNative,
      );
    } else if (item.mediaType == MediaType.manga && item.manga != null) {
      _addAnimeMangaSuggestions(
        suggestions,
        l,
        romaji: item.manga!.title,
        english: item.manga!.titleEnglish,
        native: item.manga!.titleNative,
      );
    }
    final String? result = await RenameItemDialog.show(
      context,
      currentOverride: item.overrideName,
      originalName: original,
      suggestions: suggestions,
    );
    if (result == null || !mounted) return;
    // Empty string from the dialog = "reset to original".
    final String? newName = result.isEmpty ? null : result;
    if (newName == item.overrideName) return;

    await ref
        .read(collectionItemsNotifierProvider(widget.collectionId).notifier)
        .setOverrideName(item.id, newName);
  }

  Future<void> _changeCover(CollectionItem item) async {
    final S l = S.of(context);
    final String? current = item.overrideCoverUrl;
    final bool isGame = item.mediaType == MediaType.game;
    final bool offerSteamGridDb =
        isGame && ref.read(settingsNotifierProvider).hasSteamGridDbKey;
    final CoverPickResult? picked = await pickCustomCoverImage(
      context,
      currentUrl: current == null || CustomMedia.isLocalCover(current)
          ? ''
          : current,
      extraSources: <CoverPickSource>[
        if (isGame)
          CoverPickSource(
            icon: Icons.sports_esports_outlined,
            label: l.coverSourceIgdb,
            pick: (BuildContext ctx) async {
              final String? url = await pickIgdbCover(
                ctx,
                igdbGameId: item.externalId,
              );
              return url == null ? null : CoverPickResult.url(url);
            },
          ),
        if (offerSteamGridDb)
          CoverPickSource(
            icon: Icons.grid_view,
            label: l.steamGridDbPanelTitle,
            pick: (BuildContext ctx) async {
              final String? url = await pickSteamGridDbCover(
                ctx,
                gameName: item.cachedName ?? item.itemName,
              );
              return url == null ? null : CoverPickResult.url(url);
            },
          ),
      ],
    );
    if (picked == null || !mounted) return;
    await _setCoverOverride(item, bytes: picked.bytes, url: picked.url);
  }

  /// ScreenScraper media URLs carry the account's credentials, so the picture
  /// is stored as an uploaded file rather than by its link.
  Future<void> _setCoverFromGallery(CollectionItem item, String url) async {
    final Uint8List? bytes = await ref
        .read(imageCacheServiceProvider)
        .fetchImageBytes(url);
    if (!mounted) return;
    if (bytes == null) {
      context.showSnack(
        S.of(context).coverOverrideSaveFailed,
        type: SnackType.error,
      );
      return;
    }
    await _setCoverOverride(item, bytes: bytes);
  }

  /// Neither [bytes] nor [url] resets the card to its API cover.
  Future<void> _setCoverOverride(
    CollectionItem item, {
    Uint8List? bytes,
    String? url,
  }) async {
    final bool ok = await ref
        .read(collectionItemsNotifierProvider(widget.collectionId).notifier)
        .setCoverOverride(item.id, bytes: bytes, url: url);
    if (!ok && mounted) {
      context.showSnack(
        S.of(context).coverOverrideSaveFailed,
        type: SnackType.error,
      );
    }
  }

  Future<void> _moveToCollection(CollectionItem item) async {
    final S l = S.of(context);
    final NavigatorState navigator = Navigator.of(context);

    final CollectionChoice? choice = await showCollectionPickerDialog(
      context: context,
      ref: ref,
      excludeCollectionId: widget.collectionId,
      showUncategorized: false,
      title: l.collectionMoveToCollection,
    );
    if (choice == null || !mounted) return;

    final int? targetCollectionId;
    final String targetName;
    switch (choice) {
      case ChosenCollection(:final Collection collection):
        targetCollectionId = collection.id;
        targetName = collection.name;
      case WithoutCollection():
        targetCollectionId = null;
        targetName = l.collectionsUncategorized;
    }

    final ({bool success, bool sourceEmpty}) result = await ref
        .read(collectionItemsNotifierProvider(widget.collectionId).notifier)
        .moveItem(
          item.id,
          targetCollectionId: targetCollectionId,
          mediaType: item.mediaType,
        );

    if (!mounted) return;

    if (result.success) {
      final String displayName = ref.currentDisplayNameOf(item);
      context.showSnack(
        S.of(context).collectionItemMovedTo(displayName, targetName),
        type: SnackType.success,
      );
      if (result.sourceEmpty && widget.collectionId != null) {
        final S l = S.of(context);
        final bool confirmed = await ConfirmDialog.show(
          context,
          title: l.collectionEmpty,
          message: l.collectionDeleteEmptyPrompt,
          confirmLabel: l.delete,
          cancelLabel: l.keep,
        );
        if (confirmed && mounted) {
          await ref
              .read(collectionsProvider.notifier)
              .delete(widget.collectionId!);
        }
      }
      if (mounted) navigator.pop();
    } else {
      final String displayName = ref.currentDisplayNameOf(item);
      context.showSnack(
        S.of(context).collectionItemAlreadyExists(displayName, targetName),
      );
    }
  }

  Future<void> _cloneToCollection(CollectionItem item) async {
    await CollectionActions.cloneItem(
      context: context,
      ref: ref,
      collectionId: widget.collectionId,
      item: item,
    );
  }

  Future<void> _duplicateAsCustom(CollectionItem item) async {
    final (
      Uint8List? coverBytes,
      List<Tag> allTags,
      Map<int, List<int>> itemTags,
    ) = await (
      _cachedCoverOf(item),
      ref.read(globalTagsProvider.future),
      ref.read(itemTagsProvider.future),
    ).wait;
    if (!mounted) return;

    final CustomItemData? data = await CreateCustomItemDialog.duplicate(
      context,
      customDraftFromItem(item, title: ref.currentDisplayNameOf(item)),
      coverBytes: coverBytes,
      tags: <String>[
        for (final Tag tag in allTags.orderedFor(itemTags[item.id])) tag.name,
      ],
    );
    if (data == null || !mounted) return;

    final bool success = await ref
        .read(collectionItemsNotifierProvider(widget.collectionId).notifier)
        .addCustomItem(
          data.toNewCustomMedia(),
          coverBytes: data.coverBytes,
          userComment: data.comment,
          tags: data.tags,
        );
    if (!mounted || !success) return;
    context.showSnack(
      '${S.of(context).customItemCreated}: ${data.title}',
      type: SnackType.success,
    );
  }

  /// The cached file is what the card shows now; without it (cache off, not
  /// downloaded, web) addCustomItem fetches the draft's coverUrl itself.
  Future<Uint8List?> _cachedCoverOf(CollectionItem item) async {
    try {
      return await ref
          .read(imageCacheServiceProvider)
          .readImageBytes(item.imageType, item.coverImageId);
    } on Exception catch (e) {
      _log.warning('Duplicate: cached cover unreadable, using its URL', e);
      return null;
    }
  }

  Future<void> _removeFromCollection(CollectionItem item) async {
    final String displayName = ref.currentDisplayNameOf(item);
    final S l = S.of(context);
    final bool confirmed = await ConfirmDialog.show(
      context,
      title: l.collectionRemoveItemTitle,
      message: l.collectionRemoveItemMessage(displayName),
      confirmLabel: l.remove,
    );

    if (!confirmed || !mounted) return;

    await ref
        .read(collectionItemsNotifierProvider(widget.collectionId).notifier)
        .removeItem(item.id, mediaType: item.mediaType);

    if (mounted) {
      context.showSnack(
        S.of(context).collectionItemRemoved(displayName),
        type: SnackType.success,
      );
      Navigator.of(context).pop();
    }
  }

  Future<void> _editCustomItem(CollectionItem item) async {
    if (item.customMedia == null) return;

    final CustomItemData? data = await CreateCustomItemDialog.edit(
      context,
      item.customMedia!,
    );
    if (data == null || !mounted) return;

    // Cache picked bytes and mark coverUrl so the renderer reads the cache.
    final ImageCacheService cache = ref.read(imageCacheServiceProvider);
    final String previousCoverId = item.coverImageId;
    String? newCoverUrl = data.coverUrl;
    if (data.coverBytes != null) {
      final String marker = CustomMedia.localCoverMarkerFor(
        DateTime.now().millisecondsSinceEpoch,
      );
      final String coverId = customCoverImageId(
        id: item.externalId,
        coverUrl: marker,
      );
      final bool saved = await cache.saveImageBytes(
        ImageType.customCover,
        coverId,
        data.coverBytes!,
      );
      if (saved) {
        newCoverUrl = marker;
        if (coverId != previousCoverId) {
          await cache.deleteImage(ImageType.customCover, previousCoverId);
        }
      }
    } else if (newCoverUrl != item.customMedia!.coverUrl) {
      // A cached file outranks the URL, so a new address only takes effect
      // once the picture cached under the old one is gone.
      await cache.deleteImage(ImageType.customCover, previousCoverId);
      if (newCoverUrl != null && !CustomMedia.isLocalCover(newCoverUrl)) {
        await cache.downloadImage(
          type: ImageType.customCover,
          imageId: customCoverImageId(
            id: item.externalId,
            coverUrl: newCoverUrl,
          ),
          remoteUrl: newCoverUrl,
        );
      }
      // A URL cover keeps its file name, so the picture decoded from the old
      // file would outlive it — Flutter keys decoded images by path.
      await cache.evictDecodedImage(ImageType.customCover, previousCoverId);
    }

    final CustomMedia updated = data.applyTo(
      item.customMedia!,
      coverUrl: newCoverUrl,
    );

    final DatabaseService db = ref.read(databaseServiceProvider);
    await db.customMediaDao.update(updated);

    unawaited(
      ref
          .read(collectionItemsNotifierProvider(widget.collectionId).notifier)
          .refresh(),
    );
    // The edit can change display type / platform / format, which drive the
    // All Items filters — reload so it re-buckets instead of staying stale.
    ref.invalidate(allItemsNotifierProvider);

    if (mounted) {
      context.showSnack(
        S.of(context).customItemUpdated,
        type: SnackType.success,
      );
    }
  }

  CollectionItem? _findItem(List<CollectionItem> items) {
    for (final CollectionItem item in items) {
      if (item.id == widget.itemId) {
        return item;
      }
    }
    return null;
  }

  Map<ShortcutActivator, VoidCallback> _buildScreenShortcuts(
    CollectionItem item,
  ) {
    if (kIsMobile) return <ShortcutActivator, VoidCallback>{};

    return <ShortcutActivator, VoidCallback>{
      if (_hasCanvas)
        const SingleActivator(LogicalKeyboardKey.keyB, control: true): () =>
            setState(() => _showCanvas = !_showCanvas),
      if (widget.isEditable && _hasCanvas && _showCanvas)
        const SingleActivator(LogicalKeyboardKey.keyL, control: true):
            _toggleLock,
      if (widget.isEditable)
        const SingleActivator(LogicalKeyboardKey.keyM, control: true): () =>
            _moveToCollection(item),
      const SingleActivator(LogicalKeyboardKey.digit1, alt: true): () =>
          _updateUserRating(item.id, 1),
      const SingleActivator(LogicalKeyboardKey.digit2, alt: true): () =>
          _updateUserRating(item.id, 2),
      const SingleActivator(LogicalKeyboardKey.digit3, alt: true): () =>
          _updateUserRating(item.id, 3),
      const SingleActivator(LogicalKeyboardKey.digit4, alt: true): () =>
          _updateUserRating(item.id, 4),
      const SingleActivator(LogicalKeyboardKey.digit5, alt: true): () =>
          _updateUserRating(item.id, 5),
      const SingleActivator(LogicalKeyboardKey.digit0, alt: true): () =>
          _updateUserRating(item.id, null),
    };
  }

  static String _barTitle(String name, int? year) =>
      year == null ? name : '$name ($year)';

  Widget _buildContent(CollectionItem item) {
    final String displayName = ref.displayNameOf(item);
    _currentItemName = displayName;
    _updateDiscordPresence(item);
    final ItemDetailMediaConfig config = ItemDetailMediaConfig.from(
      item,
      context,
    );

    final List<Widget> actions = buildItemDetailActions(
      context: context,
      item: item,
      isEditable: widget.isEditable,
      hasCanvas: _hasCanvas,
      showCanvas: _showCanvas,
      isViewModeLocked: _isViewModeLocked,
      onToggleLock: _toggleLock,
      onEditCustom: () => _editCustomItem(item),
      onMenuSelected: (ItemDetailMenuAction action) =>
          _handleMenuAction(action, item),
      onToggleFavorite: () => ref
          .read(collectionItemsNotifierProvider(widget.collectionId).notifier)
          .toggleFavorite(item.id),
      canTrackReleases: true,
      isTracked: _isEpisodeType(item)
          ? ref
                    .watch(
                      isReleaseTrackedProvider((
                        externalId: item.externalId,
                        source: item.dataSource,
                        mediaType: item.mediaType,
                      )),
                    )
                    .valueOrNull ??
                false
          : ref
                    .watch(
                      isCalendarEntryProvider((
                        externalId: item.externalId,
                        source: item.dataSource,
                        mediaType: item.mediaType,
                      )),
                    )
                    .valueOrNull ??
                false,
      onToggleTracked: () => _isEpisodeType(item)
          ? _toggleTracked(item)
          : _toggleCalendarEntry(item),
      trackTooltip: _isEpisodeType(item) ? null : S.of(context).calendarAdd,
      untrackTooltip: _isEpisodeType(item)
          ? null
          : S.of(context).calendarRemove,
    );
    final Widget screen = Scaffold(
      body: _showCanvas && _hasCanvas
          ? ItemDetailCanvasView(
              collectionId: widget.collectionId,
              itemId: widget.itemId,
              isEditable: widget.isEditable && !_isViewModeLocked,
              currentItemName: _currentItemName ?? '',
            )
          : _buildDetailView(item, config, displayName),
    );
    return wrapWithScreenShortcuts(
      bindings: _buildScreenShortcuts(item),
      child: FramePage(
        // A wide top bar is otherwise empty past the back button; a phone
        // has no room there and shows the title in the card itself.
        title: isCompactScreen(context)
            ? null
            : _barTitle(displayName, item.releaseYear),
        onBack: () => Navigator.of(context).pop(),
        actions: actions,
        showSearch: false,
        child: screen,
      ),
    );
  }

  Widget _buildDetailView(
    CollectionItem item,
    ItemDetailMediaConfig config,
    String displayName,
  ) {
    final SettingsState settings = ref.watch(settingsNotifierProvider);
    // Recommendations / reviews are TMDB-only.
    final bool showRecs =
        settings.showRecommendations &&
        item.dataSource == DataSource.tmdb &&
        (item.mediaType == MediaType.movie ||
            item.mediaType == MediaType.tvShow ||
            item.mediaType == MediaType.animation);

    return MediaDetailView(
      title: displayName,
      coverUrl: config.coverUrl,
      externalUrl: config.externalUrl,
      backdropUrl: config.backdropUrl,
      placeholderIcon: config.placeholderIcon,
      source: config.source,
      typeIcon: config.typeIcon,
      typeLabel: config.typeLabel,
      infoChips: config.infoChips,
      description: config.description,
      cacheImageType: config.cacheImageType,
      cacheImageId: config.cacheImageId,
      statusWidget: StatusChipRow(
        status: item.status,
        mediaType: item.displayMediaType,
        onChanged: (ItemStatus status) =>
            _updateStatus(item.id, status, item.mediaType),
      ),
      statusListWidget: StatusList(
        status: item.status,
        mediaType: item.displayMediaType,
        onChanged: (ItemStatus status) =>
            _updateStatus(item.id, status, item.mediaType),
      ),
      addedAt: item.addedAt,
      startedAt: item.startedAt,
      completedAt: item.completedAt,
      lastActivityAt: item.lastActivityAt,
      completionTime: item.completionTime,
      onActivityDateChanged: widget.isEditable
          ? (ActivityDateField field, DateTime? date) =>
                _updateActivityDate(item.id, field, date)
          : null,
      tagWidget: widget.collectionId != null
          ? ItemTagsSection(itemId: item.id, isEditable: widget.isEditable)
          : null,
      raBadge: item.mediaType == MediaType.game
          ? ItemDetailRaBadge(item: item, onLink: () => _linkRa(item))
          : null,
      trackerSection: _buildTrackerSection(item),
      stoppedAt: widget.collectionId != null ? _stoppedAt(item) : null,
      timeSpentMinutes: item.timeSpentMinutes,
      onTimeSpentTap: widget.collectionId != null && widget.isEditable
          ? () => _showTimeSpentDialog(item)
          : null,
      rewatchCount: item.rewatchCount,
      onRewatchCountTap: widget.collectionId != null && widget.isEditable
          ? () => _showRewatchCountDialog(item)
          : null,
      mediaGallery: ScreenScraperGallerySection(
        gameName: item.itemName,
        igdbPlatformId: item.platformId,
        onSetAsCover: widget.isEditable && item.mediaType == MediaType.game
            ? (String url) => _setCoverFromGallery(item, url)
            : null,
      ),
      extraSections: <Widget>[
        if (widget.collectionId == null)
          UncategorizedBanner(onMove: () => _moveToCollection(item)),
        if (config.hasEpisodeTracker && widget.collectionId != null)
          EpisodeTrackerSection(
            collectionId: widget.collectionId,
            itemId: item.id,
            externalId: item.externalId,
            source: item.dataSource,
            tvShow: config.tvShow,
            accentColor: config.accentColor,
            fallbackCover: MediaCoverImage(
              coverUrl: config.coverUrl,
              placeholderIcon: config.placeholderIcon,
              cacheImageType: config.cacheImageType,
              cacheImageId: config.cacheImageId,
            ),
          ),
        if (config.hasEpisodeTracker && widget.collectionId == null)
          SeasonsInfo(
            totalSeasons: item.totalSeasons,
            totalEpisodes: item.totalEpisodes,
            accentColor: config.accentColor,
          ),
        if (config.hasMangaProgress && widget.collectionId != null)
          MangaProgressSection(
            itemId: item.id,
            collectionId: widget.collectionId,
            manga: config.manga,
            currentChapter: item.currentEpisode,
            currentVolume: item.currentSeason,
            accentColor: config.accentColor,
          ),
        if (config.hasAnimeProgress && widget.collectionId != null)
          AnimeProgressSection(
            itemId: item.id,
            collectionId: widget.collectionId,
            anime: config.anime,
            currentEpisode: item.currentEpisode,
            accentColor: config.accentColor,
          ),
        if (config.hasBookProgress && widget.collectionId != null)
          BookProgressSection(
            itemId: item.id,
            collectionId: widget.collectionId,
            book: config.book,
            currentPage: item.currentEpisode,
            accentColor: config.accentColor,
          ),
        if (config.hasAudioTracker && widget.collectionId != null)
          AudioTrackerSection(
            itemId: item.id,
            collectionId: widget.collectionId,
            audioItem: config.audioItem,
            accentColor: config.accentColor,
          ),
        if (config.hasCustomProgress && widget.collectionId != null)
          CustomProgressSection(
            itemId: item.id,
            collectionId: widget.collectionId,
            displayType: item.displayMediaType,
            unitTotal: item.customUnitTotal,
            unitGroupTotal: item.customUnitGroupTotal,
            currentUnit: item.currentEpisode,
            currentGroup: item.currentSeason,
            accentColor: config.accentColor,
          ),
      ],
      recommendationSections: <Widget>[
        if (showRecs)
          RecommendationsSection(
            tmdbId: item.externalId,
            mediaType: item.mediaType,
            onAddMovie: _addMovieFromRecommendations,
            onAddTvShow: _addTvShowFromRecommendations,
          ),
        if (showRecs)
          ReviewsSection(tmdbId: item.externalId, mediaType: item.mediaType),
        // Similar books — Fantlab has a native similars endpoint; Google Books
        // approximates it by category search.
        if (settings.showRecommendations &&
            item.mediaType == MediaType.book &&
            item.book?.source == DataSource.fantlab &&
            item.book?.nativeId != null)
          BookSimilarsSection(
            workId: item.book!.nativeId,
            onAddBook: _addBookFromSimilars,
          ),
        if (settings.showRecommendations &&
            item.mediaType == MediaType.book &&
            item.book?.source == DataSource.googleBooks &&
            (item.book?.subjects.isNotEmpty ?? false))
          GoogleBooksSimilarsSection(
            book: item.book!,
            onAddBook: _addBookFromSimilars,
          ),
        // Similar manga — MangaBaka and MangaDex have native recommendation
        // endpoints; AniList / Kitsu seeds go through AniList's.
        if (settings.showRecommendations &&
            item.mediaType == MediaType.manga &&
            mangaSimilarsSources.contains(item.manga?.source))
          MangaSimilarsSection(
            seed: item.manga!,
            onAddManga: _addMangaFromSimilars,
          ),
        // Similar anime — AniList recommendations shown as Kitsu titles;
        // a Kitsu seed is bridged to its AniList id first.
        if (settings.showRecommendations &&
            item.mediaType == MediaType.anime &&
            item.anime != null)
          AnimeSimilarsSection(
            seed: item.anime!,
            onAddAnime: _addAnimeFromSimilars,
          ),
      ],
      authorComment: item.authorComment,
      userComment: item.userComment,
      hasAuthorComment: item.hasAuthorComment,
      hasUserComment: item.hasUserComment,
      isEditable: widget.isEditable,
      onAuthorCommentSave: (String? text) => _saveAuthorComment(item.id, text),
      onUserCommentSave: (String? text) => _saveUserComment(item.id, text),
      userRating: item.userRating,
      onUserRatingChanged: (double? rating) =>
          _updateUserRating(item.id, rating),
      accentColor: config.accentColor,
      platformOverlayAsset: ref
          .watch(settingsNotifierProvider)
          .resolveOverlay(
            platformOverlay: item.platform?.overlayAsset,
            mediaTypeOverlay: item.mediaType.overlayAsset,
          ),
      onCardLinkTap: _openCardLink,
      embedded: true,
    );
  }

  /// Resolves a cross-link and opens the target; picker on multiple matches.
  Future<void> _openCardLink(CardLinkRef ref) async {
    final DatabaseService db = this.ref.read(databaseServiceProvider);
    final List<CollectionItem> matches = await db.resolveCardLink(
      mediaType: ref.mediaType,
      externalId: ref.externalId,
      source: ref.source,
      platformId: ref.platformId,
      collectionId: ref.collectionId,
    );
    if (!mounted) return;

    if (matches.isEmpty) {
      context.showSnack(S.of(context).cardLinkNotFound, type: SnackType.error);
      return;
    }

    final CollectionItem target = matches.length == 1
        ? matches.first
        : await _pickCardLinkTarget(matches) ?? matches.first;
    if (!mounted) return;

    final MetaSearchRequest? request = await Navigator.of(context)
        .push<MetaSearchRequest?>(
          MaterialPageRoute<MetaSearchRequest?>(
            builder: (BuildContext context) => ItemDetailScreen(
              collectionId: target.collectionId,
              itemId: target.id,
              isEditable: widget.isEditable,
            ),
          ),
        );
    // A chip tapped in the linked card closes both cards: the screen that
    // opened the first one is the only place the query can be applied.
    if (request != null && mounted) Navigator.of(context).pop(request);
  }

  Future<CollectionItem?> _pickCardLinkTarget(List<CollectionItem> matches) {
    return showGlassSheet<CollectionItem>(
      context: context,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                S.of(context).openInCollection,
                style: AppTypography.h3,
              ),
            ),
            for (final CollectionItem match in matches)
              ListTile(
                leading: Icon(match.placeholderIcon),
                title: Text(match.itemName),
                subtitle: FutureBuilder<Collection?>(
                  future: match.collectionId == null
                      ? Future<Collection?>.value(null)
                      : ref
                            .read(databaseServiceProvider)
                            .getCollectionById(match.collectionId!),
                  builder:
                      (
                        BuildContext context,
                        AsyncSnapshot<Collection?> snapshot,
                      ) {
                        return Text(
                          snapshot.data?.name ??
                              S.of(context).collectionsUncategorized,
                        );
                      },
                ),
                onTap: () => Navigator.of(context).pop(match),
              ),
          ],
        ),
      ),
    );
  }

  String _notFoundMessage(BuildContext context, MediaType? mediaType) {
    final S l = S.of(context);
    return switch (mediaType) {
      MediaType.game => l.gameNotFound,
      MediaType.movie => l.movieNotFound,
      MediaType.tvShow => l.tvShowNotFound,
      MediaType.animation => l.animationNotFound,
      MediaType.visualNovel => l.visualNovelNotFound,
      MediaType.manga => l.mangaNotFound,
      MediaType.anime => l.mediaTypeAnime,
      MediaType.book => l.mediaTypeBook,
      MediaType.audio => l.mediaTypeAudio,
      MediaType.custom => l.unknownCustom,
      null => l.gameNotFound,
    };
  }

  Future<void> _showTimeSpentDialog(CollectionItem item) async {
    final int? collId = widget.collectionId;
    if (collId == null) return;
    final int? minutes = await AddTimeDialog.show(
      context,
      initialMinutes: item.timeSpentMinutes,
      isEdit: item.timeSpentMinutes > 0,
    );
    if (minutes == null || !mounted) return;
    await ref
        .read(collectionItemsNotifierProvider(collId).notifier)
        .setTimeSpent(item.id, minutes);
  }

  Future<void> _showRewatchCountDialog(CollectionItem item) async {
    final int? collId = widget.collectionId;
    if (collId == null) return;
    final ({int? count})? result = await RewatchCountDialog.show(
      context,
      initialCount: item.rewatchCount,
    );
    if (result == null || !mounted) return;
    await ref
        .read(collectionItemsNotifierProvider(collId).notifier)
        .setRewatchCount(item.id, result.count);
  }

  /// Uncategorized items have no tracker rows, so the caller skips them.
  StoppedAtProgress? _stoppedAt(CollectionItem item) {
    final int? collectionId = widget.collectionId;
    final (int, int)? lastWatched = item.usesEpisodeTracker
        ? ref.watch(
            episodeTrackerNotifierProvider((
              collectionId: collectionId,
              showId: item.externalId,
              source: item.dataSource,
            )).select((EpisodeTrackerState s) => s.lastWatchedEpisode),
          )
        : null;
    final AudioItem? album = item.audioItem;
    final (int, int)? lastListened =
        album != null && !album.isPodcast && collectionId != null
        ? ref
              .watch(
                lastListenedTrackProvider((
                  collectionId: collectionId,
                  source: album.source,
                  audioId: album.id,
                )),
              )
              .valueOrNull
        : null;
    return StoppedAtProgress.forItem(
      item,
      S.of(context),
      lastWatchedEpisode: lastWatched,
      lastListenedTrack: lastListened,
    );
  }

  Widget? _buildTrackerSection(CollectionItem item) {
    if (item.mediaType != MediaType.game) return null;
    final bool hasData = ref.watch(
      trackerDetailProvider((
        gameId: item.externalId,
        platformId: item.platformId,
      )).select(
        (AsyncValue<TrackerDetailState> v) => v.valueOrNull?.hasRaData ?? false,
      ),
    );
    if (hasData) {
      return RaAchievementsSection(
        gameId: item.externalId,
        platformId: item.platformId,
      );
    }
    return null;
  }

  Future<void> _addMovieFromRecommendations(Movie movie) => _addRecommendation(
    tmdbId: movie.tmdbId,
    title: movie.title,
    mediaType: MediaType.movie,
    ownMapProvider: collectedMovieIdsProvider,
    upsert: (DatabaseService db) => db.movieDao.upsertMovie(movie),
  );

  Future<void> _addTvShowFromRecommendations(TvShow tvShow) =>
      _addRecommendation(
        tmdbId: tvShow.tmdbId,
        title: tvShow.title,
        mediaType: MediaType.tvShow,
        ownMapProvider: collectedTvShowIdsProvider,
        upsert: (DatabaseService db) => db.tvShowDao.upsertTvShow(tvShow),
        // Recommendation rows carry no season/episode totals — warm the
        // cache with full details like the search add flow does.
        afterAdd: () => ref
            .read(tvShowCacheWarmerProvider)
            .warm(tvShow.tmdbId, tvShow.source),
      );

  Future<void> _addRecommendation({
    required int tmdbId,
    required String title,
    required MediaType mediaType,
    required FutureProvider<Map<int, List<CollectedItemInfo>>> ownMapProvider,
    required Future<void> Function(DatabaseService db) upsert,
    Future<void> Function()? afterAdd,
  }) async {
    final Map<int, List<CollectedItemInfo>> ownMap = await ref.read(
      ownMapProvider.future,
    );
    final Map<int, List<CollectedItemInfo>> collectedAnimations = await ref
        .read(collectedAnimationIdsProvider.future);
    // TMDB-only rows, so placements from another provider sharing the numeric
    // id must not grey out a collection in the picker.
    final Set<int?> alreadyIn = <CollectedItemInfo>[
      ...?ownMap[tmdbId]?.forSource(mediaType, DataSource.tmdb),
      ...collectedAnimations[tmdbId] ?? <CollectedItemInfo>[],
    ].map((CollectedItemInfo i) => i.collectionId).toSet();

    if (!mounted) return;
    final S l = S.of(context);
    final CollectionChoice? choice = await showCollectionPickerDialog(
      context: context,
      ref: ref,
      title: l.searchAddToCollection,
      alreadyInCollectionIds: alreadyIn,
      showUncategorized: false,
    );
    if (choice == null || !mounted) return;

    final int? collectionId;
    final String collectionName;
    switch (choice) {
      case ChosenCollection(:final Collection collection):
        collectionId = collection.id;
        collectionName = collection.name;
      case WithoutCollection():
        collectionId = null;
        collectionName = l.collectionsUncategorized;
    }

    await upsert(ref.read(databaseServiceProvider));

    final bool success = await ref
        .read(collectionItemsNotifierProvider(collectionId).notifier)
        .addItem(
          mediaType: mediaType,
          externalId: tmdbId,
          source: DataSource.tmdb,
        );

    if (success && afterAdd != null) {
      unawaited(afterAdd());
    }

    if (!mounted) return;

    context.showSnack(
      success
          ? l.searchAddedToNamed(title, collectionName)
          : l.searchAlreadyInNamed(title, collectionName),
      type: success ? SnackType.success : SnackType.info,
    );
  }

  /// Caches the full record first and carries `book.source` so the Fantlab
  /// origin survives.
  Future<void> _addBookFromSimilars(Book book) async {
    final Map<int, List<CollectedItemInfo>> ownMap = await ref.read(
      collectedBookIdsProvider.future,
    );
    final Set<int?> alreadyIn = <CollectedItemInfo>[
      ...?ownMap[book.externalIdInt],
    ].map((CollectedItemInfo i) => i.collectionId).toSet();

    if (!mounted) return;
    final S l = S.of(context);
    final CollectionChoice? choice = await showCollectionPickerDialog(
      context: context,
      ref: ref,
      title: l.searchAddToCollection,
      alreadyInCollectionIds: alreadyIn,
      showUncategorized: false,
    );
    if (choice == null || !mounted) return;

    final int? collectionId;
    final String collectionName;
    switch (choice) {
      case ChosenCollection(:final Collection collection):
        collectionId = collection.id;
        collectionName = collection.name;
      case WithoutCollection():
        collectionId = null;
        collectionName = l.collectionsUncategorized;
    }

    await ref.read(databaseServiceProvider).bookDao.upsertBook(book);

    final bool success = await ref
        .read(collectionItemsNotifierProvider(collectionId).notifier)
        .addItem(
          mediaType: MediaType.book,
          externalId: book.externalIdInt,
          source: book.source,
        );

    if (!mounted) return;

    context.showSnack(
      success
          ? l.searchAddedToNamed(book.title, collectionName)
          : l.searchAlreadyInNamed(book.title, collectionName),
      type: success ? SnackType.success : SnackType.info,
    );
  }

  /// Caches the full record first and carries `manga.source` so the provider
  /// origin (MangaBaka / MangaDex) survives.
  Future<void> _addMangaFromSimilars(Manga manga) async {
    final Map<int, List<CollectedItemInfo>> ownMap = await ref.read(
      collectedMangaIdsProvider.future,
    );
    final Set<int?> alreadyIn = <CollectedItemInfo>[...?ownMap[manga.id]]
        .where((CollectedItemInfo i) => i.source == manga.source)
        .map((CollectedItemInfo i) => i.collectionId)
        .toSet();

    if (!mounted) return;
    final S l = S.of(context);
    final String title = manga.titleByLanguage(
      ref.read(settingsNotifierProvider).animeMangaTitleLanguage,
    );
    final CollectionChoice? choice = await showCollectionPickerDialog(
      context: context,
      ref: ref,
      title: l.searchAddToCollection,
      alreadyInCollectionIds: alreadyIn,
      showUncategorized: false,
    );
    if (choice == null || !mounted) return;

    final int? collectionId;
    final String collectionName;
    switch (choice) {
      case ChosenCollection(:final Collection collection):
        collectionId = collection.id;
        collectionName = collection.name;
      case WithoutCollection():
        collectionId = null;
        collectionName = l.collectionsUncategorized;
    }

    await ref.read(databaseServiceProvider).mangaDao.upsertManga(manga);

    final bool success = await ref
        .read(collectionItemsNotifierProvider(collectionId).notifier)
        .addItem(
          mediaType: MediaType.manga,
          externalId: manga.id,
          source: manga.source,
        );

    if (!mounted) return;

    context.showSnack(
      success
          ? l.searchAddedToNamed(title, collectionName)
          : l.searchAlreadyInNamed(title, collectionName),
      type: success ? SnackType.success : SnackType.info,
    );
  }

  /// Adds an anime tapped in the "Similar" row to a chosen collection,
  /// caching the full record first. Similars are always Kitsu entities.
  Future<void> _addAnimeFromSimilars(Anime anime) async {
    final Map<int, List<CollectedItemInfo>> ownMap = await ref.read(
      collectedAnimeIdsProvider.future,
    );
    final Set<int?> alreadyIn = <CollectedItemInfo>[...?ownMap[anime.id]]
        .where((CollectedItemInfo i) => i.source == anime.source)
        .map((CollectedItemInfo i) => i.collectionId)
        .toSet();

    if (!mounted) return;
    final S l = S.of(context);
    final String title = anime.titleByLanguage(
      ref.read(settingsNotifierProvider).animeMangaTitleLanguage,
    );
    final CollectionChoice? choice = await showCollectionPickerDialog(
      context: context,
      ref: ref,
      title: l.searchAddToCollection,
      alreadyInCollectionIds: alreadyIn,
      showUncategorized: false,
    );
    if (choice == null || !mounted) return;

    final int? collectionId;
    final String collectionName;
    switch (choice) {
      case ChosenCollection(:final Collection collection):
        collectionId = collection.id;
        collectionName = collection.name;
      case WithoutCollection():
        collectionId = null;
        collectionName = l.collectionsUncategorized;
    }

    await ref.read(databaseServiceProvider).animeDao.upsertAnime(anime);

    final bool success = await ref
        .read(collectionItemsNotifierProvider(collectionId).notifier)
        .addItem(
          mediaType: MediaType.anime,
          externalId: anime.id,
          source: anime.source,
        );

    if (!mounted) return;

    context.showSnack(
      success
          ? l.searchAddedToNamed(title, collectionName)
          : l.searchAlreadyInNamed(title, collectionName),
      type: success ? SnackType.success : SnackType.info,
    );
  }

  Future<void> _updateStatus(
    int id,
    ItemStatus status,
    MediaType mediaType,
  ) async {
    final CollectionItemsNotifier notifier = ref.read(
      collectionItemsNotifierProvider(widget.collectionId).notifier,
    );
    final bool? syncEpisodes = await askEpisodeSync(
      context,
      ref.read,
      <CollectionItem?>[notifier.loadedItem(id)],
      status,
    );
    if (syncEpisodes == null) return;
    final ClearedEpisodeMarks? cleared = await notifier.updateStatus(
      id,
      status,
      mediaType,
      syncEpisodes: syncEpisodes,
    );
    if (!mounted) return;
    offerStatusEpisodesUndo(context, notifier, cleared);
  }

  /// A null [date] clears the field ("unknown date"); the status is left
  /// untouched on purpose — only setting a date drives the status sync.
  Future<void> _updateActivityDate(
    int id,
    ActivityDateField field,
    DateTime? date,
  ) async {
    final (bool touchesStart, bool touchesCompletion) = switch (field) {
      ActivityDateField.started => (true, false),
      ActivityDateField.completed => (false, true),
      ActivityDateField.both => (true, true),
    };
    final CollectionItemsNotifier notifier = ref.read(
      collectionItemsNotifierProvider(widget.collectionId).notifier,
    );
    // A completion date completes the title, the same as picking the status.
    final bool? syncEpisodes = touchesCompletion && date != null
        ? await askEpisodeSync(context, ref.read, <CollectionItem?>[
            notifier.loadedItem(id),
          ], ItemStatus.completed)
        : true;
    if (syncEpisodes == null) return;
    await notifier.updateActivityDates(
      id,
      syncEpisodes: syncEpisodes,
      startedAt: touchesStart ? date : null,
      completedAt: touchesCompletion ? date : null,
      clearStartedAt: touchesStart && date == null,
      clearCompletedAt: touchesCompletion && date == null,
      lastActivityAt: DateTime.now(),
    );
  }

  Future<void> _saveAuthorComment(int id, String? text) async {
    await _container
        .read(collectionItemsNotifierProvider(widget.collectionId).notifier)
        .updateAuthorComment(id, text);
  }

  Future<void> _saveUserComment(int id, String? text) async {
    await _container
        .read(collectionItemsNotifierProvider(widget.collectionId).notifier)
        .updateUserComment(id, text);
  }

  Future<void> _updateUserRating(int id, double? rating) async {
    await ref
        .read(collectionItemsNotifierProvider(widget.collectionId).notifier)
        .updateUserRating(id, rating);
  }

  Future<void> _linkRa(CollectionItem item) async {
    final RaLinkResult? result = await showRaLinkDialog(
      context,
      gameName: item.itemName,
      platformId: item.platformId,
    );
    if (result == null || !mounted) return;

    await ref
        .read(
          trackerDetailProvider((
            gameId: item.externalId,
            platformId: item.platformId,
          )).notifier,
        )
        .linkRaGame(
          raGameId: result.raGameId,
          raTitle: result.title,
          achievementsTotal: result.numAchievements,
        );

    if (mounted) {
      context.showSnack(S.of(context).raLinkSuccess);
    }
  }
}
