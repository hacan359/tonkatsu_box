import 'dart:math' as math;

import 'package:core/models/data_source.dart';
import 'package:core/models/item_mark.dart';
import 'package:core/models/tv_episode.dart';
import 'package:core/models/tv_season.dart';
import 'package:core/models/tv_show.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/episode_source/tv_episode_source.dart';
import '../../../core/database/database_service.dart';
import '../../../core/services/image_cache_service.dart';
import '../../../shared/constants/platform_features.dart';
import '../../../features/settings/providers/settings_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/utils/date_format_preset.dart';
import '../../../shared/widgets/cached_image.dart';
import '../../../shared/widgets/rating_badge.dart';
import '../../../shared/widgets/rating_popup.dart';
import '../providers/episode_tracker_provider.dart';
import '../providers/item_marks_provider.dart';
import 'item_mark_controls.dart';
import '../../../shared/widgets/dual_date_picker_dialog.dart';
import '../helpers/episode_undo.dart';
import '../../../shared/widgets/image_placeholder.dart';

enum _EpisodeMarkFilter { all, liked, commented }

/// How many season posters fit side by side in [maxWidth]; never below one.
int seasonPostersPerRow(double maxWidth) {
  const double step = _SeasonPosterTile._width + AppSpacing.sm;
  if (!maxWidth.isFinite) return 1;
  return math.max(1, ((maxWidth + AppSpacing.sm) / step).floor());
}

class EpisodeTrackerSection extends ConsumerWidget {
  const EpisodeTrackerSection({
    required this.collectionId,
    required this.itemId,
    required this.externalId,
    required this.source,
    required this.tvShow,
    required this.accentColor,
    this.fallbackCover,
    super.key,
  });

  /// Collection id (null for uncategorized).
  final int? collectionId;

  /// Owning `collection_items.id` — anchor for per-episode marks.
  final int itemId;

  /// Show id in the [source] provider's namespace.
  final int externalId;

  final DataSource source;

  final TvShow? tvShow;

  /// The item's own cover, standing in for seasons the source has no
  /// poster for.
  final Widget? fallbackCover;

  /// Accent color (AppColors.brand for tvShow, AppColors.animationAccent
  /// for animation).
  final Color accentColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final EpisodeTrackerArg trackerArg = (
      collectionId: collectionId,
      showId: externalId,
      source: source,
    );

    final EpisodeTrackerState trackerState = ref.watch(
      episodeTrackerNotifierProvider(trackerArg),
    );

    // Sparse cached rows have no totals — fall back to the count the
    // tracker resolved from the seasons cache.
    final int totalEpisodes =
        tvShow?.totalEpisodes ?? trackerState.totalEpisodes ?? 0;
    final int watchedCount = trackerState.totalWatchedCount;

    final S l = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(Icons.playlist_add_check, size: 20, color: accentColor),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                l.episodeProgress,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.h3.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              totalEpisodes > 0
                  ? l.episodesWatchedOf(watchedCount, totalEpisodes)
                  : l.episodesWatched(watchedCount),
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        if (totalEpisodes > 0) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
            child: LinearProgressIndicator(
              value: watchedCount / totalEpisodes,
              minHeight: 6,
              backgroundColor: AppColors.surfaceLight,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.ms),
        SeasonsListWidget(
          showId: externalId,
          source: source,
          collectionId: collectionId,
          itemId: itemId,
          accentColor: accentColor,
          fallbackCover: fallbackCover,
        ),
      ],
    );
  }
}

class SeasonsListWidget extends ConsumerStatefulWidget {
  const SeasonsListWidget({
    required this.showId,
    required this.source,
    required this.collectionId,
    required this.itemId,
    required this.accentColor,
    this.fallbackCover,
    super.key,
  });

  /// Show id in the [source] provider's namespace.
  final int showId;

  final DataSource source;

  /// Collection id (null for uncategorized).
  final int? collectionId;

  /// Owning `collection_items.id` — anchor for per-episode marks.
  final int itemId;

  /// Accent color for the "all watched" indicator.
  final Color accentColor;

  final Widget? fallbackCover;

  @override
  ConsumerState<SeasonsListWidget> createState() => _SeasonsListWidgetState();
}

class _SeasonsListWidgetState extends ConsumerState<SeasonsListWidget> {
  List<TvSeason> _seasons = <TvSeason>[];
  bool _loading = true;
  bool _refreshing = false;
  _EpisodeMarkFilter _filter = _EpisodeMarkFilter.all;

  /// Nothing opens on its own: the panel shows only the season the user
  /// tapped, and tapping it again collapses it.
  int? _pickedSeason;

  final Map<int, GlobalKey> _tileKeys = <int, GlobalKey>{};

  @override
  void initState() {
    super.initState();
    // Episode metadata is skipped on grid-card builds; the detail list is
    // the consumer that needs it (marks titles, expanded seasons).
    Future<void>.microtask(
      () => ref
          .read(episodeTrackerNotifierProvider(_trackerArg).notifier)
          .ensureCachedEpisodesLoaded(),
    );
    _loadSeasons();
  }

  Future<void> _loadSeasons() async {
    final DatabaseService db = ref.read(databaseServiceProvider);
    List<TvSeason> seasons = await db.tvShowDao.getTvSeasonsByShowId(
      widget.source,
      widget.showId,
    );

    if (seasons.isEmpty) {
      try {
        final TvEpisodeSource episodeSource = ref.read(
          tvEpisodeSourceResolverProvider,
        )(widget.source);
        seasons = await episodeSource.getSeasons(widget.showId);
        if (seasons.isNotEmpty) {
          await db.tvShowDao.upsertTvSeasons(seasons);
        }
      } on Exception catch (_) {
        // Source API unavailable — show empty season list, not critical.
        // User can retry via pull-to-refresh.
      }
    }

    if (mounted) {
      setState(() {
        _seasons = seasons;
        _loading = false;
      });
    }
  }

  /// Adds new seasons/episodes and refreshes metadata from the API,
  /// but leaves watched statuses untouched.
  Future<void> _refreshSeasons() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);

    try {
      final DatabaseService db = ref.read(databaseServiceProvider);
      final TvEpisodeSource episodeSource = ref.read(
        tvEpisodeSourceResolverProvider,
      )(widget.source);

      final List<TvSeason> seasons = await episodeSource.getSeasons(
        widget.showId,
      );
      if (seasons.isNotEmpty) {
        await db.tvShowDao.upsertTvSeasons(seasons);
      }

      // Refresh episodes only for seasons that are already expanded
      final EpisodeTrackerNotifier tracker = ref.read(
        episodeTrackerNotifierProvider(_trackerArg).notifier,
      );
      final EpisodeTrackerState trackerState = ref.read(
        episodeTrackerNotifierProvider(_trackerArg),
      );
      for (final int seasonNum in trackerState.episodesBySeason.keys) {
        await tracker.refreshSeason(seasonNum);
      }

      if (mounted) {
        setState(() {
          _seasons = seasons;
          _refreshing = false;
        });
      }
    } on Exception catch (_) {
      // Season refresh failed (network/API error) — stop spinner, keep existing data.
      if (mounted) {
        setState(() => _refreshing = false);
      }
    }
  }

  EpisodeTrackerArg get _trackerArg => (
    collectionId: widget.collectionId,
    showId: widget.showId,
    source: widget.source,
  );

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    if (_seasons.isEmpty) {
      return Row(
        children: <Widget>[
          Expanded(
            child: Text(
              S.of(context).noSeasonData,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, size: 18),
            tooltip: S.of(context).refreshFromTmdb,
            onPressed: _refreshing ? null : _refreshSeasons,
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.all(AppSpacing.xs),
          ),
        ],
      );
    }

    final EpisodeTrackerState trackerState = ref.watch(
      episodeTrackerNotifierProvider(_trackerArg),
    );
    final ItemMarksState marks = ref.watch(itemMarksProvider(widget.itemId));

    // Specials (season 0) go last; they are excluded from overall progress.
    final List<TvSeason> orderedSeasons = <TvSeason>[
      for (final TvSeason s in _seasons)
        if (s.seasonNumber > 0) s,
      for (final TvSeason s in _seasons)
        if (s.seasonNumber == 0) s,
    ];

    final TvSeason? selected = _selectedSeason(orderedSeasons);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _buildMarksBar(marks),
        if (_filter != _EpisodeMarkFilter.all)
          _buildFilteredList(marks, trackerState)
        else
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) =>
                _buildSeasonGrid(
                  orderedSeasons,
                  selected,
                  trackerState,
                  marks,
                  seasonPostersPerRow(constraints.maxWidth),
                  constraints.maxWidth,
                ),
          ),
      ],
    );
  }

  /// Rows are laid out by hand rather than a `Wrap` so the episode panel can
  /// open right under the tapped poster's row instead of after every season.
  Widget _buildSeasonGrid(
    List<TvSeason> ordered,
    TvSeason? selected,
    EpisodeTrackerState trackerState,
    ItemMarksState marks,
    int perRow,
    double maxWidth,
  ) {
    // The grid is centred as one block, so a short last row still starts
    // under the first column instead of drifting to the middle.
    final int columns = math.min(perRow, ordered.length);
    final double blockWidth =
        columns * _SeasonPosterTile._width + (columns - 1) * AppSpacing.sm;
    final double inset = maxWidth.isFinite
        ? math.max(0, (maxWidth - blockWidth) / 2)
        : 0;
    final List<Widget> children = <Widget>[];
    bool panelAbove = false;
    for (int start = 0; start < ordered.length; start += perRow) {
      final List<TvSeason> row = ordered.sublist(
        start,
        math.min(start + perRow, ordered.length),
      );
      if (start > 0) {
        children.add(
          SizedBox(height: panelAbove ? AppSpacing.md : AppSpacing.sm),
        );
      }
      panelAbove = false;
      children.add(
        Padding(
          // Keyed so a panel moving between rows does not remount the posters.
          key: ValueKey<String>('season-row-${row.first.seasonNumber}'),
          padding: EdgeInsets.only(left: inset),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int i = 0; i < row.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: AppSpacing.sm),
                _SeasonPosterTile(
                  key: ValueKey<int>(row[i].seasonNumber),
                  anchorKey: _tileKeys.putIfAbsent(
                    row[i].seasonNumber,
                    GlobalKey.new,
                  ),
                  season: row[i],
                  source: widget.source,
                  watchedCount: trackerState.watchedCountForSeason(
                    row[i].seasonNumber,
                  ),
                  rating: marks.ratingFor(kUnitSeason, row[i].seasonNumber, 0),
                  selected: row[i].seasonNumber == selected?.seasonNumber,
                  accentColor: widget.accentColor,
                  fallbackCover: widget.fallbackCover,
                  onTap: () => _pick(row[i].seasonNumber, selected),
                ),
              ],
            ],
          ),
        ),
      );
      if (selected != null &&
          row.any((TvSeason s) => s.seasonNumber == selected.seasonNumber)) {
        panelAbove = true;
        children
          ..add(const SizedBox(height: AppSpacing.md))
          ..add(
            SeasonPanel(
              key: ValueKey<String>('season-panel-${selected.seasonNumber}'),
              season: selected,
              trackerState: trackerState,
              trackerArg: _trackerArg,
              itemId: widget.itemId,
              accentColor: widget.accentColor,
            ),
          );
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  TvSeason? _selectedSeason(List<TvSeason> ordered) {
    for (final TvSeason s in ordered) {
      if (s.seasonNumber == _pickedSeason) return s;
    }
    return null;
  }

  void _pick(int seasonNumber, TvSeason? current) {
    final double? before = _tileTop(seasonNumber);
    setState(() {
      _pickedSeason = current?.seasonNumber == seasonNumber
          ? null
          : seasonNumber;
    });
    if (before == null) return;
    // A panel closing above the tapped poster pulls the page up under the
    // finger; scroll by the same amount so the poster stays where it was.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? tile = _tileKeys[seasonNumber]?.currentContext;
      final double? after = _tileTop(seasonNumber);
      if (tile == null || after == null || after == before) return;
      final ScrollPosition? position = Scrollable.maybeOf(tile)?.position;
      if (position == null) return;
      position.jumpTo(
        (position.pixels + after - before).clamp(
          position.minScrollExtent,
          position.maxScrollExtent,
        ),
      );
    });
  }

  double? _tileTop(int seasonNumber) {
    final RenderObject? box = _tileKeys[seasonNumber]?.currentContext
        ?.findRenderObject();
    if (box is! RenderBox || !box.attached) return null;
    return box.localToGlobal(Offset.zero).dy;
  }

  /// Summary (`❤ N · 💬 M`, episode marks only) plus filter chips.
  Widget _buildMarksBar(ItemMarksState marks) {
    final int liked = marks.likedCountOfType(kUnitEpisode);
    final int commented = marks.commentedCountOfType(kUnitEpisode);
    final S l = S.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: <Widget>[
          Icon(Icons.favorite, size: 13, color: AppColors.favorite),
          const SizedBox(width: AppSpacing.xxs),
          Text(
            '$liked',
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Icon(Icons.sticky_note_2, size: 13, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.xxs),
          Text(
            '$commented',
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const Spacer(),
          _filterChip(Icons.list, l.all, _EpisodeMarkFilter.all),
          const SizedBox(width: AppSpacing.xs),
          _filterChip(
            Icons.favorite,
            l.itemMarkFilterLiked,
            _EpisodeMarkFilter.liked,
            color: AppColors.favorite,
          ),
          const SizedBox(width: AppSpacing.xs),
          _filterChip(
            Icons.sticky_note_2,
            l.itemMarkFilterCommented,
            _EpisodeMarkFilter.commented,
          ),
          const SizedBox(width: AppSpacing.sm),
          if (_refreshing)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.xs),
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.refresh, size: 18),
              tooltip: l.refreshFromTmdb,
              onPressed: _refreshSeasons,
              constraints: const BoxConstraints(),
              padding: const EdgeInsets.all(AppSpacing.xs),
            ),
        ],
      ),
    );
  }

  Widget _filterChip(
    IconData icon,
    String tooltip,
    _EpisodeMarkFilter filter, {
    Color? color,
  }) {
    final bool selected = _filter == filter;
    final Color chipColor = color ?? AppColors.textTertiary;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: () => setState(() => _filter = filter),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: selected ? chipColor.withAlpha(25) : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            border: Border.all(
              color: selected
                  ? chipColor.withAlpha(80)
                  : AppColors.surfaceBorder,
            ),
          ),
          child: Icon(
            icon,
            size: 14,
            color: selected ? chipColor : AppColors.textTertiary,
          ),
        ),
      ),
    );
  }

  /// Draws from the marks provider directly, so it works even when a
  /// season's episode metadata isn't loaded (falls back to `S1·E3`).
  Widget _buildFilteredList(
    ItemMarksState marks,
    EpisodeTrackerState trackerState,
  ) {
    final S l = S.of(context);
    final List<ItemMark> episodeMarks =
        marks.all
            .where(
              (ItemMark m) => m.unitType == kUnitEpisode && _matchesFilter(m),
            )
            .toList()
          ..sort((ItemMark a, ItemMark b) {
            final int byParent = a.parentNumber.compareTo(b.parentNumber);
            if (byParent != 0) return byParent;
            return a.unitNumber.compareTo(b.unitNumber);
          });

    if (episodeMarks.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Text(
          l.itemMarkEmpty,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    return Column(
      children: <Widget>[
        for (final ItemMark m in episodeMarks)
          _FilteredEpisodeRow(
            key: ValueKey<String>('${m.parentNumber}:${m.unitNumber}'),
            mark: m,
            title: _episodeTitle(m, trackerState, l),
            itemId: widget.itemId,
            accentColor: widget.accentColor,
          ),
      ],
    );
  }

  bool _matchesFilter(ItemMark m) =>
      _filter == _EpisodeMarkFilter.liked ? m.isFavorite : m.note != null;

  String _episodeTitle(ItemMark m, EpisodeTrackerState trackerState, S l) {
    final List<TvEpisode>? episodes =
        trackerState.episodesBySeason[m.parentNumber];
    if (episodes != null) {
      for (final TvEpisode ep in episodes) {
        if (ep.episodeNumber == m.unitNumber && ep.name.isNotEmpty) {
          return ep.name;
        }
      }
    }
    return l.itemMarkEpisodeShort(m.parentNumber, m.unitNumber);
  }
}

/// One row in the flattened liked/commented episode list.
class _FilteredEpisodeRow extends StatefulWidget {
  const _FilteredEpisodeRow({
    required this.mark,
    required this.title,
    required this.itemId,
    required this.accentColor,
    super.key,
  });

  final ItemMark mark;
  final String title;
  final int itemId;
  final Color accentColor;

  @override
  State<_FilteredEpisodeRow> createState() => _FilteredEpisodeRowState();
}

class _FilteredEpisodeRowState extends State<_FilteredEpisodeRow> {
  bool _editingNote = false;

  @override
  Widget build(BuildContext context) {
    final ItemMark mark = widget.mark;
    final String title = widget.title;
    final int itemId = widget.itemId;
    final S l = S.of(context);
    final String? note = mark.note;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: <InlineSpan>[
                      TextSpan(
                        text: l.itemMarkEpisodeShort(
                          mark.parentNumber,
                          mark.unitNumber,
                        ),
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                      const TextSpan(text: '  '),
                      TextSpan(text: title, style: AppTypography.bodySmall),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ItemMarkControls(
                itemId: itemId,
                unitType: kUnitEpisode,
                parentNumber: mark.parentNumber,
                unitNumber: mark.unitNumber,
                onNotePressed: () =>
                    setState(() => _editingNote = !_editingNote),
              ),
            ],
          ),
          if (_editingNote)
            ItemMarkNoteEditor(
              itemId: itemId,
              unitType: kUnitEpisode,
              parentNumber: mark.parentNumber,
              unitNumber: mark.unitNumber,
              accentColor: widget.accentColor,
              onDone: () => setState(() => _editingNote = false),
            )
          else if (note != null)
            MarkNoteText(note: note, accentColor: widget.accentColor),
        ],
      ),
    );
  }
}

/// The picked season's header — progress, note, bulk marks — over its
/// episodes. Loads the episodes when it appears.
class SeasonPanel extends ConsumerStatefulWidget {
  const SeasonPanel({
    required this.season,
    required this.trackerState,
    required this.trackerArg,
    required this.itemId,
    required this.accentColor,
    super.key,
  });

  final TvSeason season;

  final EpisodeTrackerState trackerState;

  final EpisodeTrackerArg trackerArg;

  /// Owning `collection_items.id` — anchor for per-episode/season marks.
  final int itemId;

  /// Accent color for the "all watched" indicator.
  final Color accentColor;

  @override
  ConsumerState<SeasonPanel> createState() => _SeasonPanelState();
}

class _SeasonPanelState extends ConsumerState<SeasonPanel> {
  bool _editingNote = false;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(
      () => ref
          .read(episodeTrackerNotifierProvider(widget.trackerArg).notifier)
          .loadSeason(widget.season.seasonNumber),
    );
  }

  /// Marks the season's first not-yet-watched episode, loading the season
  /// from the source first if its episodes aren't in memory.
  Future<void> _markNextWatched() async {
    final int seasonNum = widget.season.seasonNumber;
    final EpisodeTrackerNotifier notifier = ref.read(
      episodeTrackerNotifierProvider(widget.trackerArg).notifier,
    );

    EpisodeTrackerState state = ref.read(
      episodeTrackerNotifierProvider(widget.trackerArg),
    );
    if (state.episodesBySeason[seasonNum]?.isEmpty ?? true) {
      await notifier.loadSeason(seasonNum);
      if (!mounted) return;
      state = ref.read(episodeTrackerNotifierProvider(widget.trackerArg));
    }

    final List<TvEpisode> episodes =
        state.episodesBySeason[seasonNum] ?? const <TvEpisode>[];
    if (episodes.isEmpty) return;

    final List<TvEpisode> ordered = <TvEpisode>[...episodes]
      ..sort(
        (TvEpisode a, TvEpisode b) =>
            a.episodeNumber.compareTo(b.episodeNumber),
      );
    for (final TvEpisode ep in ordered) {
      if (!state.isEpisodeWatched(seasonNum, ep.episodeNumber)) {
        await notifier.toggleEpisode(seasonNum, ep.episodeNumber);
        return;
      }
    }
  }

  Future<void> _toggleSeason(List<TvEpisode>? episodes) async {
    final int seasonNum = widget.season.seasonNumber;
    final EpisodeTrackerNotifier tracker = ref.read(
      episodeTrackerNotifierProvider(widget.trackerArg).notifier,
    );
    final String message = S.of(context).seasonUnmarkedSnack;
    if (episodes == null || episodes.isEmpty) {
      await tracker.loadSeason(seasonNum);
      if (!mounted) return;
    }
    final WatchedMarks removed = await tracker.toggleSeason(seasonNum);
    if (!mounted) return;
    offerWatchedUndo(context, tracker, removed, message);
  }

  @override
  Widget build(BuildContext context) {
    final TvSeason season = widget.season;
    final EpisodeTrackerState trackerState = widget.trackerState;
    final EpisodeTrackerArg trackerArg = widget.trackerArg;
    final int itemId = widget.itemId;
    final Color accentColor = widget.accentColor;
    final S l = S.of(context);
    final int seasonNum = season.seasonNumber;
    final int episodeCount = season.episodeCount ?? 0;
    final int watchedCount = trackerState.watchedCountForSeason(seasonNum);
    final bool allWatched = episodeCount > 0 && watchedCount >= episodeCount;
    final bool isLoading = trackerState.loadingSeasons[seasonNum] == true;
    final List<TvEpisode>? episodes = trackerState.episodesBySeason[seasonNum];

    final String seasonTitle = season.name ?? l.seasonName(seasonNum);
    final String? airDate = season.airDate;
    final int? airYear = airDate != null && airDate.length >= 4
        ? int.tryParse(airDate.substring(0, 4))
        : null;
    final String subtitle = <String>[
      episodeCount > 0
          ? l.seasonEpisodesProgress(watchedCount, episodeCount)
          : l.episodesWatched(watchedCount),
      if (airYear != null) '$airYear',
    ].join(' • ');
    final String? note = ref.watch(
      itemMarksProvider(itemId)
          .select((ItemMarksState s) => s.noteFor(kUnitSeason, seasonNum, 0)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                seasonTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            _SeasonRatingButton(itemId: itemId, seasonNumber: seasonNum),
            ItemMarkControls(
              itemId: itemId,
              unitType: kUnitSeason,
              parentNumber: seasonNum,
              unitNumber: 0,
              showLike: false,
              onNotePressed: () => setState(() => _editingNote = !_editingNote),
            ),
            if (!allWatched && episodeCount > 0)
              IconButton(
                icon: const Icon(Icons.playlist_add_check, size: 20),
                tooltip: l.markNextWatched,
                onPressed: _markNextWatched,
              ),
            IconButton(
              icon: Icon(
                allWatched ? Icons.remove_done : Icons.done_all,
                size: 20,
              ),
              tooltip: allWatched ? l.unmarkAll : l.markAllWatched,
              onPressed: () => _toggleSeason(episodes),
            ),
          ],
        ),
        Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        if (episodeCount > 0) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: (watchedCount / episodeCount).clamp(0.0, 1.0),
              minHeight: 4,
              backgroundColor: AppColors.surfaceLight,
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
            ),
          ),
        ],
        if (_editingNote)
          ItemMarkNoteEditor(
            itemId: itemId,
            unitType: kUnitSeason,
            parentNumber: seasonNum,
            unitNumber: 0,
            accentColor: accentColor,
            onDone: () => setState(() => _editingNote = false),
          )
        else if (note != null)
          MarkNoteText(note: note, accentColor: accentColor),
        const SizedBox(height: AppSpacing.sm),
        if (isLoading)
          const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          )
        else if (episodes != null && episodes.isNotEmpty)
          ...episodes.map(
            (TvEpisode episode) => EpisodeTile(
              episode: episode,
              isWatched: trackerState.isEpisodeWatched(
                seasonNum,
                episode.episodeNumber,
              ),
              watchedAt: trackerState.getWatchedAt(
                seasonNum,
                episode.episodeNumber,
              ),
              trackerArg: trackerArg,
              itemId: itemId,
              accentColor: accentColor,
              seasonPosterUrl: season.posterUrl,
            ),
          )
        else if (episodes != null && episodes.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              l.noEpisodesFound,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}

class EpisodeTile extends ConsumerStatefulWidget {
  const EpisodeTile({
    required this.episode,
    required this.isWatched,
    required this.trackerArg,
    required this.itemId,
    required this.accentColor,
    this.watchedAt,
    this.seasonPosterUrl,
    super.key,
  });

  final TvEpisode episode;

  /// Stands in when the episode has no still of its own.
  final String? seasonPosterUrl;

  final bool isWatched;

  final DateTime? watchedAt;

  final EpisodeTrackerArg trackerArg;

  /// Owning `collection_items.id` — anchor for per-episode marks.
  final int itemId;

  /// Accent color of the section, tints the note block.
  final Color accentColor;

  @override
  ConsumerState<EpisodeTile> createState() => _EpisodeTileState();
}

class _EpisodeTileState extends ConsumerState<EpisodeTile> {
  bool _editingNote = false;

  @override
  Widget build(BuildContext context) {
    final TvEpisode episode = widget.episode;
    final bool isWatched = widget.isWatched;
    final DateTime? watchedAt = widget.watchedAt;
    final DateFormatPreset preset = DateFormatPreset.fromId(
      ref.watch(
        settingsNotifierProvider.select((SettingsState s) => s.dateFormat),
      ),
    );
    final String localeName = Localizations.localeOf(context).toLanguageTag();
    final String title = 'E${episode.episodeNumber}: ${episode.name}';
    final List<String> subtitleParts = <String>[];
    if (episode.airDate != null) {
      subtitleParts.add(episode.airDate!);
    }
    if (episode.runtime != null) {
      subtitleParts.add(S.of(context).runtimeMinutes(episode.runtime!));
    }
    if (isWatched && watchedAt != null) {
      subtitleParts.add(
        S
            .of(context)
            .episodeWatchedDate(preset.format(watchedAt, locale: localeName)),
      );
    }
    final String? note = ref.watch(
      itemMarksProvider(widget.itemId).select(
        (ItemMarksState s) => s.noteFor(
          kUnitEpisode,
          episode.seasonNumber,
          episode.episodeNumber,
        ),
      ),
    );

    final String? overview = episode.overview;

    // Kitsu ships stills for some episodes only; the season poster keeps the
    // rows aligned instead of leaving a ragged gap where a still is missing.
    final bool hasOwnStill = episode.stillUrl != null;
    final String? stillUrl = episode.stillUrl ?? widget.seasonPosterUrl;

    // A 96px still eats a third of a phone row and long titles/synopses then
    // wrap into tall uneven blocks — give the text the width back on mobile.
    final double stillWidth = kIsMobile ? 72 : 96;
    final double stillHeight = kIsMobile ? 40 : 54;

    Future<void> toggle() async {
      final EpisodeTrackerNotifier tracker = ref.read(
        episodeTrackerNotifierProvider(widget.trackerArg).notifier,
      );
      final String message = S.of(context).episodeUnmarkedSnack;
      final WatchedMarks removed = await tracker.toggleEpisode(
        episode.seasonNumber,
        episode.episodeNumber,
      );
      if (!context.mounted) return;
      offerWatchedUndo(context, tracker, removed, message);
    }

    final Widget tile = InkWell(
      onTap: toggle,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (stillUrl != null) ...<Widget>[
              // Watched episodes get a dimmed still with a check badge,
              // matching the struck-through title; the row tap toggles.
              Stack(
                children: <Widget>[
                  Opacity(
                    opacity: isWatched ? 0.55 : 1,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
                      child: CachedImage(
                        imageType: ImageType.tvEpisodeStill,
                        // Key by what is shown: a stand-in season poster must
                        // not cache under the episode id, or it would stick.
                        imageId: hasOwnStill
                            ? '${widget.trackerArg.source.name}_'
                                  '${episode.tmdbShowId}_'
                                  's${episode.seasonNumber}'
                                  'e${episode.episodeNumber}'
                            : '${widget.trackerArg.source.name}_'
                                  '${episode.tmdbShowId}_'
                                  's${episode.seasonNumber}_poster',
                        remoteUrl: stillUrl,
                        width: stillWidth,
                        height: stillHeight,
                        fit: BoxFit.cover,
                        memCacheWidth: 192,
                        placeholder: const ImagePlaceholder(showIcon: false),
                        errorWidget: const ImagePlaceholder(showIcon: false),
                      ),
                    ),
                  ),
                  if (isWatched)
                    Positioned(
                      right: 3,
                      bottom: 3,
                      child: _WatchedBadge(accentColor: widget.accentColor),
                    ),
                ],
              ),
            ],
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xs),
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodySmall.copyWith(
                              decoration: isWatched
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: isWatched
                                  ? AppColors.textSecondary
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      if (isWatched)
                        _WatchedDateButton(
                          trackerArg: widget.trackerArg,
                          episode: episode,
                          watchedAt: watchedAt,
                        ),
                      ItemMarkControls(
                        itemId: widget.itemId,
                        unitType: kUnitEpisode,
                        parentNumber: episode.seasonNumber,
                        unitNumber: episode.episodeNumber,
                        onNotePressed: () =>
                            setState(() => _editingNote = !_editingNote),
                      ),
                    ],
                  ),
                  if (subtitleParts.isNotEmpty)
                    Text(
                      subtitleParts.join(' \u2022 '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  if (overview != null && overview.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AppSpacing.xxs),
                    _ExpandableOverview(text: overview),
                  ],
                  if (note != null && !_editingNote)
                    MarkNoteText(note: note, accentColor: widget.accentColor),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (!_editingNote) return tile;

    return Column(
      children: <Widget>[
        tile,
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.xl + AppSpacing.sm,
            right: AppSpacing.sm,
            bottom: AppSpacing.xs,
          ),
          child: ItemMarkNoteEditor(
            itemId: widget.itemId,
            unitType: kUnitEpisode,
            parentNumber: episode.seasonNumber,
            unitNumber: episode.episodeNumber,
            accentColor: widget.accentColor,
            onDone: () => setState(() => _editingNote = false),
          ),
        ),
      ],
    );
  }
}

/// A separate control, not a long press: long press on Android and right
/// click on Windows differ, while a button works the same from a gamepad.
class _WatchedDateButton extends ConsumerWidget {
  const _WatchedDateButton({
    required this.trackerArg,
    required this.episode,
    required this.watchedAt,
  });

  final EpisodeTrackerArg trackerArg;
  final TvEpisode episode;
  final DateTime? watchedAt;

  static final DateTime _firstDate = DateTime(1950);

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final EpisodeTrackerNotifier tracker = ref.read(
      episodeTrackerNotifierProvider(trackerArg).notifier,
    );
    final DateTime now = DateTime.now();
    final DateTime? current = watchedAt;
    // The picker asserts initialDate <= lastDate; a skewed clock breaks that.
    final DateTime initial = current == null || current.isAfter(now)
        ? now
        : current;
    final DualDateResult? picked = await showDualDatePickerResult(
      context: context,
      initialDate: initial,
      firstDate: _firstDate,
      lastDate: now,
      helpText: S.of(context).episodeWatchedDateSelect,
      allowClear: watchedAt != null,
    );
    if (picked == null) return;
    await tracker.setEpisodeWatchedDate(
      episode.seasonNumber,
      episode.episodeNumber,
      picked.date,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      icon: const Icon(Icons.edit_calendar_outlined, size: 16),
      tooltip: S.of(context).episodeWatchedDateEdit,
      constraints: const BoxConstraints(),
      padding: const EdgeInsets.all(AppSpacing.xs),
      onPressed: () => _pick(context, ref),
    );
  }
}

/// Season poster thumbnail with an "all watched" badge; falls back to the
/// plain check indicator when the source has no poster for the season.
/// Season as a poster chip: full colour once started, greyscale before the
/// first episode, a progress strip while in between.
class _SeasonPosterTile extends StatelessWidget {
  const _SeasonPosterTile({
    required this.season,
    required this.source,
    required this.watchedCount,
    required this.selected,
    required this.accentColor,
    required this.onTap,
    this.anchorKey,
    this.rating,
    this.fallbackCover,
    super.key,
  });

  /// Lets the list read where the poster sits on screen.
  final GlobalKey? anchorKey;

  final TvSeason season;
  final DataSource source;
  final int watchedCount;

  /// The user's season rating, shown over the poster when set.
  final double? rating;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;
  final Widget? fallbackCover;

  static const double _width = 92;
  static const double _frame = 2;
  static const double _progressHeight = 4;

  // Rec. 709 luma weights.
  static const ColorFilter _greyscale = ColorFilter.matrix(<double>[
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0,
  ]);

  static const ColorFilter _identity = ColorFilter.matrix(<double>[
    1, 0, 0, 0, 0, //
    0, 1, 0, 0, 0, //
    0, 0, 1, 0, 0, //
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    final int episodeCount = season.episodeCount ?? 0;
    final bool allWatched = episodeCount > 0 && watchedCount >= episodeCount;
    final bool inProgress = watchedCount > 0 && !allWatched;
    final String title = season.name ?? l.seasonName(season.seasonNumber);
    final double? rating = this.rating;

    // The filter always wraps the image, so the first mark swaps the matrix
    // instead of remounting the poster and re-fetching it.
    final Widget poster = ColorFiltered(
      colorFilter: watchedCount == 0 ? _greyscale : _identity,
      child: _buildPoster(),
    );

    return SizedBox(
      key: anchorKey,
      width: _width,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(_frame),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  border: Border.all(
                    color: selected ? accentColor : Colors.transparent,
                    width: _frame,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
                  child: AspectRatio(
                    aspectRatio: AppSpacing.posterAspectRatio,
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        poster,
                        if (rating != null)
                          Positioned(
                            left: 4,
                            top: 4,
                            child: RatingBadge(rating: rating, compact: true),
                          ),
                        if (allWatched)
                          Positioned(
                            right: 4,
                            top: 4,
                            child: _WatchedBadge(
                              accentColor: accentColor,
                              size: 18,
                            ),
                          ),
                        if (inProgress)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: LinearProgressIndicator(
                              value: watchedCount / episodeCount,
                              minHeight: _progressHeight,
                              backgroundColor: AppColors.background.withAlpha(
                                160,
                              ),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                accentColor,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xs,
                  AppSpacing.xs,
                  AppSpacing.xs,
                  AppSpacing.xxs,
                ),
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Text(
                  episodeCount > 0
                      ? '$watchedCount/$episodeCount'
                      : '$watchedCount',
                  style: AppTypography.caption.copyWith(
                    color: allWatched ? accentColor : AppColors.textTertiary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPoster() {
    final String? posterUrl = season.posterUrl;
    if (posterUrl == null) return _buildFallback();
    return CachedImage(
      imageType: ImageType.tvSeasonPoster,
      imageId: '${source.name}_${season.tmdbShowId}_s${season.seasonNumber}',
      remoteUrl: posterUrl,
      fit: BoxFit.cover,
      memCacheWidth: kPosterDecodeWidth,
      placeholder: const ImagePlaceholder(showIcon: false),
      errorWidget: _buildFallback(),
    );
  }

  /// The item's cover with the season number on top, so seasons sharing
  /// it still tell apart.
  Widget _buildFallback() {
    final Widget? cover = fallbackCover;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        cover ?? const ImagePlaceholder(showIcon: false),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                Colors.transparent,
                AppColors.background.withAlpha(200),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomLeft,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xs,
              0,
              AppSpacing.xs,
              AppSpacing.sm,
            ),
            child: Text(
              '${season.seasonNumber}',
              style: AppTypography.h1.copyWith(
                fontWeight: FontWeight.w800,
                height: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Star button in the season header: the picker opens under it, the value
/// lands on the season's mark next to its note.
class _SeasonRatingButton extends ConsumerWidget {
  const _SeasonRatingButton({required this.itemId, required this.seasonNumber});

  final int itemId;
  final int seasonNumber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Select only this season's rating so a mark elsewhere on the item does
    // not rebuild the header.
    final double? rating = ref.watch(
      itemMarksProvider(
        itemId,
      ).select((ItemMarksState s) => s.ratingFor(kUnitSeason, seasonNumber, 0)),
    );
    final S l = S.of(context);
    final Color color = rating == null
        ? AppColors.textTertiary
        : AppColors.ratingStar;
    return Semantics(
      label: l.seasonRatingLabel,
      value: rating?.toStringAsFixed(1),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        onTap: () => showRatingPopup(
          context,
          initial: rating,
          onCommit: (double? value) => ref
              .read(itemMarksProvider(itemId).notifier)
              .setRating(kUnitSeason, seasonNumber, 0, value),
        ),
        child: Tooltip(
          message: l.seasonRate,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  rating == null ? Icons.star_outline : Icons.star,
                  size: 18,
                  color: color,
                ),
                if (rating != null) ...<Widget>[
                  const SizedBox(width: AppSpacing.xxs),
                  Text(
                    rating.toStringAsFixed(1),
                    style: AppTypography.bodySmall.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Check-circle badge shown over a poster/still corner for watched items.
class _WatchedBadge extends StatelessWidget {
  const _WatchedBadge({required this.accentColor, this.size = 15});

  final Color accentColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.background.withAlpha(200),
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.check_circle, color: accentColor, size: size),
    );
  }
}

/// `canRequestFocus: false` keeps it out of D-pad traversal — the row's
/// own InkWell stays the single gamepad stop per episode.
class _ExpandableOverview extends StatefulWidget {
  const _ExpandableOverview({required this.text});

  final String text;

  @override
  State<_ExpandableOverview> createState() => _ExpandableOverviewState();
}

class _ExpandableOverviewState extends State<_ExpandableOverview> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => setState(() => _expanded = !_expanded),
      canRequestFocus: false,
      child: Text(
        widget.text,
        maxLines: _expanded ? null : 2,
        overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
        style: AppTypography.caption.copyWith(
          color: AppColors.textTertiary,
          height: 1.35,
        ),
      ),
    );
  }
}
