import 'package:core/models/board_list_sort_mode.dart';
import 'package:core/models/mood_grid.dart';
import 'package:core/models/tier_list.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/constants/board_list_sort_mode_ui.dart';
import '../../../shared/constants/platform_features.dart';
import '../../../shared/keyboard/keyboard_shortcuts.dart';
import '../../../shared/navigation/frame_inset.dart';
import '../../../shared/navigation/search_providers.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/draggable_fab.dart';
import '../../../shared/widgets/list_sort_dialog.dart';
import '../../../shared/widgets/shimmer_loading.dart';
import '../../mood_grids/providers/mood_grids_provider.dart';
import '../../mood_grids/screens/mood_grid_detail_screen.dart';
import '../../mood_grids/widgets/create_mood_grid_dialog.dart';
import '../providers/board_list_sort_provider.dart';
import '../providers/tier_lists_provider.dart';
import '../widgets/create_tier_list_dialog.dart';
import 'tier_list_detail_screen.dart';
import '../../../shared/keyboard/shortcut_helper.dart';
import '../../../shared/widgets/glass_dialog.dart';
import '../../../shared/utils/menu_position.dart';

/// When [collectionId] is set, shows only that collection's tier lists;
/// when null, shows all tier lists (the global navigation tab).
class TierListsScreen extends ConsumerStatefulWidget {
  const TierListsScreen({this.collectionId, super.key});

  final int? collectionId;

  static ShortcutGroup shortcutGroup(S l) => ShortcutGroup(
    title: l.shortcutsGroupTierLists,
    entries: <ShortcutEntry>[
      ShortcutEntry(keys: 'Ctrl+N', description: l.shortcutCreateTierList),
      ShortcutEntry(keys: 'Enter', description: l.shortcutOpenTierList),
      ShortcutEntry(keys: 'Delete', description: l.shortcutDeleteTierList),
      ShortcutEntry(keys: 'F2', description: l.rename),
    ],
  );

  @override
  ConsumerState<TierListsScreen> createState() => _TierListsScreenState();
}

class _TierListsScreenState extends ConsumerState<TierListsScreen> {
  TierList? _focusedTierList;

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    final int? collectionId = widget.collectionId;
    final AsyncValue<List<TierList>> tierListsAsync = collectionId != null
        ? ref.watch(collectionTierListsProvider(collectionId))
        : ref.watch(tierListsProvider);

    // Mood grids are not tied to collections — only show in the global tab.
    final AsyncValue<List<MoodGrid>>? moodGridsAsync = collectionId == null
        ? ref.watch(moodGridsProvider)
        : null;

    final String searchQuery = ref.watch(tierListsSearchQueryProvider);
    final BoardListSort saved = ref.watch(boardListSortProvider);
    // A collection's own list holds tier lists only: nothing to tell apart.
    final BoardListSort sort =
        collectionId != null && saved.mode == BoardListSortMode.type
        ? kDefaultBoardListSort
        : saved;

    return wrapWithScreenShortcuts(
      bindings: kIsMobile
          ? const <ShortcutActivator, VoidCallback>{}
          : <ShortcutActivator, VoidCallback>{
              const SingleActivator(
                LogicalKeyboardKey.keyN,
                control: true,
              ): () =>
                  _showCreateDialog(context),
              const SingleActivator(LogicalKeyboardKey.delete): () {
                final TierList? focused = _focusedTierList;
                if (focused != null) _handleDelete(context, focused);
              },
              const SingleActivator(LogicalKeyboardKey.f2): () {
                final TierList? focused = _focusedTierList;
                if (focused != null) _handleRename(context, focused);
              },
            },
      child: Stack(
        children: <Widget>[
          FrameBleed(
            builder: (BuildContext context, EdgeInsets bars) =>
                tierListsAsync.when(
                  loading: () => ListView(
                    padding: const EdgeInsets.all(AppSpacing.md) + bars,
                    children: const <Widget>[
                      ShimmerTierListCard(),
                      SizedBox(height: AppSpacing.sm),
                      ShimmerTierListCard(),
                      SizedBox(height: AppSpacing.sm),
                      ShimmerTierListCard(),
                    ],
                  ),
                  error: (Object error, StackTrace stack) =>
                      Center(child: Text(l.errorPrefix(error.toString()))),
                  data: (List<TierList> tierLists) {
                    final List<MoodGrid> grids =
                        moodGridsAsync?.valueOrNull ?? <MoodGrid>[];
                    final List<_BoardEntry> merged = _mergeAndSort(
                      tierLists,
                      grids,
                      searchQuery,
                      sort,
                    );
                    if (merged.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Icon(
                              Icons.leaderboard_outlined,
                              size: 64,
                              color: AppColors.textTertiary.withAlpha(120),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              (tierLists.isEmpty && grids.isEmpty)
                                  ? l.tierListEmpty
                                  : l.allItemsNoMatch,
                              style: AppTypography.h2.copyWith(
                                color: AppColors.textTertiary,
                              ),
                            ),
                            if (tierLists.isEmpty && grids.isEmpty) ...<Widget>[
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                l.tierListEmptyHint,
                                textAlign: TextAlign.center,
                                style: AppTypography.body.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.md) + bars,
                      itemCount: merged.length + 1,
                      separatorBuilder: (BuildContext context, int index) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (BuildContext context, int index) {
                        if (index == 0) {
                          return _SortBar(
                            sort: sort,
                            onTap: () => _showSortDialog(context, sort),
                          );
                        }
                        final _BoardEntry entry = merged[index - 1];
                        final TierList? tl = entry.tierList;
                        if (tl != null) {
                          return _TierListCard(
                            tierList: tl,
                            collectionId: collectionId,
                            onFocusChanged: (bool focused) {
                              setState(() {
                                _focusedTierList = focused ? tl : null;
                              });
                            },
                          );
                        }
                        return _MoodGridCard(grid: entry.moodGrid!);
                      },
                    );
                  },
                ),
          ),
          DraggableFab(
            mainAction: DraggableFabItem(
              icon: Icons.add,
              label: l.tierListCreate,
              onTap: () => _showCreateDialog(context),
            ),
            items: <DraggableFabItem>[
              if (collectionId == null)
                DraggableFabItem(
                  icon: Icons.grid_view,
                  label: l.moodGridCreate,
                  onTap: () => _showCreateMoodGridDialog(context),
                ),
              DraggableFabItem(
                icon: Icons.sort,
                label: l.sort,
                onTap: () => _showSortDialog(context, sort),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showSortDialog(BuildContext context, BoardListSort sort) async {
    final S l = S.of(context);
    final ListSortChoice<BoardListSortMode>? choice =
        await ListSortDialog.show<BoardListSortMode>(
          context,
          options: <ListSortOption<BoardListSortMode>>[
            for (final BoardListSortMode mode in BoardListSortMode.values)
              if (mode != BoardListSortMode.type || widget.collectionId == null)
                ListSortOption<BoardListSortMode>(
                  value: mode,
                  label: mode.localizedDisplayLabel(l),
                  ascending: mode.localizedDescription(l, descending: false),
                  descending: mode.localizedDescription(l, descending: true),
                ),
          ],
          initialMode: sort.mode,
          initialDescending: sort.descending,
        );
    if (choice == null) return;
    ref.read(boardListSortProvider.notifier).setSort((
      mode: choice.mode,
      descending: choice.descending,
    ));
  }

  Future<void> _showCreateDialog(BuildContext context) async {
    final TierList? result = await showGlassDialog<TierList>(
      context: context,
      builder: (BuildContext context) =>
          CreateTierListDialog(preselectedCollectionId: widget.collectionId),
    );
    if (result != null && context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) =>
              TierListDetailScreen(tierListId: result.id),
        ),
      );
    }
  }

  Future<void> _showCreateMoodGridDialog(BuildContext context) async {
    final MoodGrid? grid = await showGlassDialog<MoodGrid>(
      context: context,
      builder: (BuildContext context) => const CreateMoodGridDialog(),
    );
    if (grid != null && context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) =>
              MoodGridDetailScreen(gridId: grid.id),
        ),
      );
    }
  }

  Future<void> _handleRename(BuildContext context, TierList tierList) async {
    final S l = S.of(context);
    final TextEditingController controller = TextEditingController(
      text: tierList.name,
    );
    final String? newName = await showGlassDialog<String>(
      context: context,
      builder: (BuildContext ctx) => GlassAlertDialog(
        title: Text(l.rename),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: l.tierListNameHint),
          onSubmitted: (String value) => Navigator.of(ctx).pop(value.trim()),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: Text(l.save),
          ),
        ],
      ),
    );
    if (newName != null && newName.isNotEmpty) {
      if (widget.collectionId != null) {
        await ref
            .read(collectionTierListsProvider(widget.collectionId!).notifier)
            .rename(tierList.id, newName);
      } else {
        await ref.read(tierListsProvider.notifier).rename(tierList.id, newName);
      }
    }
  }

  Future<void> _handleDelete(BuildContext context, TierList tierList) async {
    final S l = S.of(context);
    final bool confirmed = await ConfirmDialog.show(
      context,
      title: l.delete,
      message: l.tierListDeleteConfirm,
      confirmLabel: l.delete,
    );
    if (confirmed) {
      if (widget.collectionId != null) {
        await ref
            .read(collectionTierListsProvider(widget.collectionId!).notifier)
            .delete(tierList.id);
      } else {
        await ref.read(tierListsProvider.notifier).delete(tierList.id);
      }
    }
  }
}

class _TierListCard extends ConsumerWidget {
  const _TierListCard({
    required this.tierList,
    this.collectionId,
    this.onFocusChanged,
  });

  final TierList tierList;
  final int? collectionId;
  final ValueChanged<bool>? onFocusChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Focus(
        onFocusChange: onFocusChanged,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) =>
                    TierListDetailScreen(tierListId: tierList.id),
              ),
            );
          },
          onLongPress: () => _showContextMenu(context, ref),
          onSecondaryTapUp: kIsMobile
              ? null
              : (TapUpDetails details) =>
                    _showPopupMenu(context, ref, details.globalPosition),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: <Widget>[
                Icon(Icons.leaderboard, color: AppColors.brand, size: 32),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        tierList.name,
                        style: AppTypography.h3,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tierList.isGlobal
                            ? S.of(context).tierListScopeAll
                            : S.of(context).tierListScopeCollection,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.textTertiary),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showPopupMenu(
    BuildContext context,
    WidgetRef ref,
    Offset globalPosition,
  ) {
    final S l = S.of(context);
    final RelativeRect position = menuRectAt(context, globalPosition);
    showMenu<String>(
      context: context,
      position: position,
      items: <PopupMenuEntry<String>>[
        PopupMenuItem<String>(
          value: 'rename',
          child: ListTile(
            leading: const Icon(Icons.edit),
            title: Text(l.rename),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem<String>(
          value: 'delete',
          child: ListTile(
            leading: Icon(Icons.delete, color: AppColors.error),
            title: Text(l.delete, style: TextStyle(color: AppColors.error)),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    ).then((String? action) {
      if (!context.mounted || action == null) return;
      if (action == 'rename') {
        _handleRename(context, ref);
      } else if (action == 'delete') {
        _handleDelete(context, ref);
      }
    });
  }

  void _showContextMenu(BuildContext context, WidgetRef ref) {
    final S l = S.of(context);
    showGlassSheet<void>(
      context: context,
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.edit),
                title: Text(l.rename),
                onTap: () {
                  Navigator.pop(ctx);
                  _handleRename(context, ref);
                },
              ),
              ListTile(
                leading: Icon(Icons.delete, color: AppColors.error),
                title: Text(l.delete, style: TextStyle(color: AppColors.error)),
                onTap: () {
                  Navigator.pop(ctx);
                  _handleDelete(context, ref);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleRename(BuildContext context, WidgetRef ref) async {
    final S l = S.of(context);
    final TextEditingController controller = TextEditingController(
      text: tierList.name,
    );
    final String? newName = await showGlassDialog<String>(
      context: context,
      builder: (BuildContext ctx) => GlassAlertDialog(
        title: Text(l.rename),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: l.tierListNameHint),
          onSubmitted: (String value) => Navigator.of(ctx).pop(value.trim()),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: Text(l.save),
          ),
        ],
      ),
    );
    if (newName != null && newName.isNotEmpty) {
      if (collectionId != null) {
        await ref
            .read(collectionTierListsProvider(collectionId!).notifier)
            .rename(tierList.id, newName);
      } else {
        await ref.read(tierListsProvider.notifier).rename(tierList.id, newName);
      }
    }
  }

  Future<void> _handleDelete(BuildContext context, WidgetRef ref) async {
    final S l = S.of(context);
    final bool confirmed = await ConfirmDialog.show(
      context,
      title: l.delete,
      message: l.tierListDeleteConfirm,
      confirmLabel: l.delete,
    );
    if (confirmed) {
      if (collectionId != null) {
        await ref
            .read(collectionTierListsProvider(collectionId!).notifier)
            .delete(tierList.id);
      } else {
        await ref.read(tierListsProvider.notifier).delete(tierList.id);
      }
    }
  }
}

/// Wraps either a [TierList] or [MoodGrid] for unified rendering.
class _BoardEntry {
  const _BoardEntry.tier(TierList this.tierList) : moodGrid = null;
  const _BoardEntry.grid(MoodGrid this.moodGrid) : tierList = null;

  final TierList? tierList;
  final MoodGrid? moodGrid;

  DateTime get createdAt => tierList?.createdAt ?? moodGrid!.createdAt;

  String get name => tierList?.name ?? moodGrid!.name;

  int get typeRank => tierList != null ? 0 : 1;
}

List<_BoardEntry> _mergeAndSort(
  List<TierList> tierLists,
  List<MoodGrid> grids,
  String searchQuery,
  BoardListSort sort,
) {
  final List<_BoardEntry> entries = <_BoardEntry>[
    ...tierLists.map(_BoardEntry.tier),
    ...grids.map(_BoardEntry.grid),
  ];
  entries.sort((_BoardEntry a, _BoardEntry b) {
    final int newestFirst = b.createdAt.compareTo(a.createdAt);
    final int order = switch (sort.mode) {
      // Not descending means newest first, as the collections list persists it.
      BoardListSortMode.createdDate => newestFirst,
      BoardListSortMode.alphabetical => a.name.toLowerCase().compareTo(
        b.name.toLowerCase(),
      ),
      BoardListSortMode.type => a.typeRank.compareTo(b.typeRank),
    };
    if (order != 0) return sort.descending ? -order : order;
    // Ties keep newest first whatever the direction, so a flip of "type"
    // reorders the groups and not the lists inside them.
    return newestFirst;
  });

  if (searchQuery.isEmpty) return entries;
  final String query = searchQuery.toLowerCase();
  return entries
      .where((_BoardEntry e) => e.name.toLowerCase().contains(query))
      .toList();
}

class _SortBar extends StatelessWidget {
  const _SortBar({required this.sort, required this.onTap});

  final BoardListSort sort;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    final String label =
        '${sort.mode.localizedDisplayLabel(l)}, '
        '${sort.mode.localizedDescription(l, descending: sort.descending)}';
    final BorderRadius radius = BorderRadius.circular(AppSpacing.radiusMd);
    return Material(
      color: AppColors.brand.withAlpha(_sortBarFillAlpha),
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: AppColors.brand),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: <Widget>[
              Icon(Icons.sort, color: AppColors.brand, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l.boardListSortedBy(label),
                  style: AppTypography.body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const int _sortBarFillAlpha = 24;

class _MoodGridCard extends ConsumerWidget {
  const _MoodGridCard({required this.grid});

  final MoodGrid grid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final S l = S.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext context) =>
                MoodGridDetailScreen(gridId: grid.id),
          ),
        ),
        onLongPress: () => _showMoodGridSheet(context, ref),
        onSecondaryTapUp: kIsMobile
            ? null
            : (TapUpDetails d) =>
                  _showMoodGridPopupMenu(context, ref, d.globalPosition),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: <Widget>[
              Icon(Icons.grid_view, color: AppColors.brand, size: 32),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      grid.name,
                      style: AppTypography.h3,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${grid.rows} × ${grid.cols} · ${l.moodGridBadge}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: AppColors.textTertiary),
            ],
          ),
        ),
      ),
    );
  }

  void _showMoodGridSheet(BuildContext context, WidgetRef ref) {
    final S l = S.of(context);
    showGlassSheet<void>(
      context: context,
      builder: (BuildContext ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.edit),
              title: Text(l.rename),
              onTap: () {
                Navigator.pop(ctx);
                _renameGrid(context, ref);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete, color: AppColors.error),
              title: Text(l.delete, style: TextStyle(color: AppColors.error)),
              onTap: () {
                Navigator.pop(ctx);
                _deleteGrid(context, ref);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showMoodGridPopupMenu(BuildContext context, WidgetRef ref, Offset pos) {
    final S l = S.of(context);
    showMenu<String>(
      context: context,
      position: menuRectAt(context, pos),
      items: <PopupMenuEntry<String>>[
        PopupMenuItem<String>(
          value: 'rename',
          child: ListTile(
            leading: const Icon(Icons.edit),
            title: Text(l.rename),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem<String>(
          value: 'delete',
          child: ListTile(
            leading: Icon(Icons.delete, color: AppColors.error),
            title: Text(l.delete, style: TextStyle(color: AppColors.error)),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    ).then((String? action) {
      if (!context.mounted || action == null) return;
      if (action == 'rename') {
        _renameGrid(context, ref);
      } else if (action == 'delete') {
        _deleteGrid(context, ref);
      }
    });
  }

  Future<void> _renameGrid(BuildContext context, WidgetRef ref) async {
    final S l = S.of(context);
    final TextEditingController controller = TextEditingController(
      text: grid.name,
    );
    final String? newName = await showGlassDialog<String>(
      context: context,
      builder: (BuildContext ctx) => GlassAlertDialog(
        title: Text(l.rename),
        content: TextField(
          controller: controller,
          autofocus: true,
          onSubmitted: (String v) => Navigator.of(ctx).pop(v.trim()),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: Text(l.save),
          ),
        ],
      ),
    );
    if (newName != null && newName.isNotEmpty) {
      await ref.read(moodGridsProvider.notifier).rename(grid.id, newName);
    }
  }

  Future<void> _deleteGrid(BuildContext context, WidgetRef ref) async {
    final S l = S.of(context);
    final bool ok = await ConfirmDialog.show(
      context,
      title: l.delete,
      message: l.moodGridDeleteMessage,
      confirmLabel: l.delete,
    );
    if (ok) {
      await ref.read(moodGridsProvider.notifier).delete(grid.id);
    }
  }
}
