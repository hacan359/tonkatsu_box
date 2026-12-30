import 'dart:ui' show ImageFilter;

import 'package:core/models/data_source.dart';
import 'package:core/models/item_status.dart';
import 'package:core/models/media_type.dart';
import 'package:core/models/tag.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/image_cache_service.dart';
import '../../l10n/app_localizations.dart';
import '../constants/media_type_theme.dart';
import '../constants/platform_features.dart';
import '../utils/item_card_progress.dart';
import '../utils/readable_color.dart';
import '../theme/app_colors.dart';
import '../theme/app_durations.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'in_collection_badge.dart';
import 'cached_image.dart';
import 'dual_rating_badge.dart';
import 'source_logo.dart';
import '../constants/item_status_ui.dart';
import '../constants/media_type_ui.dart';
import 'image_placeholder.dart';
import 'poster_look.dart';

enum CardVariant {
  /// Full-size grid (collection + search).
  grid,

  /// Compact grid (Android landscape).
  compact,

  /// Board card (typed colored border, no hover).
  canvas,
}

/// [variant] drives it: grid animates on hover, compact is the landscape grid,
/// canvas is a bordered card with no animation.
class MediaPosterCard extends StatefulWidget {
  const MediaPosterCard({
    required this.variant,
    required this.title,
    required this.imageUrl,
    required this.cacheImageType,
    required this.cacheImageId,
    this.userRating,
    this.apiRating,
    this.splitRatings = false,
    this.isInCollection = false,
    this.status,
    this.year,
    this.subtitle,
    this.mediaType,
    this.typeLabelOverride,
    this.placeholderIcon,
    this.platformLabel,
    this.platformColor,
    this.platformOverlayAsset,
    this.timeToBeatHours,
    this.progress,
    this.isFavorite = false,
    this.showFavorite = false,
    this.onToggleFavorite,
    this.enableHoverScale = true,
    this.onTap,
    this.onLongPress,
    this.onSecondaryTap,
    this.onOpenInCollection,
    this.onFocusChanged,
    this.tags = const <Tag>[],
    this.showAllTags = false,
    this.tagGlow = false,
    this.onTagTap,
    this.source,
    this.onSourceTap,
    super.key,
  });

  final CardVariant variant;
  final String title;
  final String imageUrl;
  final ImageType cacheImageType;
  final String cacheImageId;

  /// Personal rating (1.0–10.0). Grid/compact only.
  final double? userRating;

  /// API rating (0.0–10.0). Grid/compact only.
  final double? apiRating;

  /// Collection mode keeps the personal rating in the badge and only the API
  /// one in the subtitle; search mode puts both in the subtitle.
  final bool splitRatings;

  /// Grid/compact only.
  final bool isInCollection;

  /// Grid/compact only.
  final ItemStatus? status;

  /// Grid/compact only.
  final int? year;

  /// Genre / platform. Grid/compact only.
  final String? subtitle;

  /// Short platform name (SNES, GBA). Grid/compact only.
  final String? platformLabel;

  /// Platform family color (Sony=blue, Nintendo=red, ...).
  final Color? platformColor;

  /// Platform overlay asset (PNG 600×900); when set, drawn over the poster
  /// instead of a text badge.
  final String? platformOverlayAsset;

  /// Average time-to-beat in whole hours (IGDB). When set, a small clock
  /// badge is drawn over the poster. Grid/compact only; used on search cards.
  final int? timeToBeatHours;

  /// Progress pill next to the status dot (`12/24`) plus the bottom-edge
  /// bar when the fraction is known. Grid/compact only.
  final ItemCardProgress? progress;

  /// Whether this item is marked favorite. Grid/compact only; drives the
  /// heart toggle's filled/broken state.
  final bool isFavorite;

  /// Keeps the heart visible as a static indicator when [onToggleFavorite] is
  /// null — e.g. during multi-select, where a tap selects the card.
  final bool showFavorite;

  /// Fired when the favorite heart is tapped. When null the heart isn't
  /// tappable (and is hidden unless [showFavorite] is set). Grid/compact only.
  final VoidCallback? onToggleFavorite;

  /// When false the hover zoom is suppressed — used for selected cards, whose
  /// fixed-size selection scrim would otherwise not track the scaled card.
  final bool enableHoverScale;

  /// Drives the border color and placeholder icon (canvas).
  final MediaType? mediaType;

  /// Replaces the [mediaType] caption (e.g. "Manhwa", "OVA"); the accent color
  /// stays either way.
  final String? typeLabelOverride;

  /// Fallback: [Icons.image_outlined].
  final IconData? placeholderIcon;

  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Right-click; carries the global position for showMenu.
  final void Function(Offset globalPosition)? onSecondaryTap;

  /// Only meaningful when isInCollection.
  final VoidCallback? onOpenInCollection;

  final ValueChanged<bool>? onFocusChanged;

  /// The item's tags in display order; the first one is primary. Grid/compact.
  final List<Tag> tags;

  /// Show every tag as a wrapped chip row instead of the primary one + "+N".
  final bool showAllTags;

  /// Glow the poster with the tag color.
  final bool tagGlow;

  /// Fired on tag-badge tap (to pick/change the tag).
  final void Function(Offset globalPosition)? onTagTap;

  /// Data source whose logo opens the subtitle line. Grid/compact only.
  final DataSource? source;

  /// Fired on source-logo tap (open the item's page on that source). Null
  /// leaves the logo as a plain marker.
  final VoidCallback? onSourceTap;

  @override
  State<MediaPosterCard> createState() => _MediaPosterCardState();
}

class _MediaPosterCardState extends State<MediaPosterCard>
    with SingleTickerProviderStateMixin {
  AnimationController? _hoverController;
  Animation<double>? _scaleAnimation;
  FocusNode? _focusNode;

  static const double _hoverScale = 1.02;

  /// Source logo size as a share of the meta font size. Stays under the line
  /// height (font × 1.3) so the logo never raises the meta line.
  bool get _isGridVariant =>
      widget.variant == CardVariant.grid ||
      widget.variant == CardVariant.compact;

  bool get _isCompact => widget.variant == CardVariant.compact;

  @override
  void initState() {
    super.initState();
    if (_isGridVariant) {
      _focusNode = FocusNode();
      _hoverController = AnimationController(
        vsync: this,
        duration: AppDurations.fast,
      );
      _scaleAnimation = Tween<double>(begin: 1.0, end: _hoverScale).animate(
        CurvedAnimation(parent: _hoverController!, curve: Curves.easeOut),
      );
    }
  }

  @override
  void dispose() {
    _focusNode?.dispose();
    _hoverController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return switch (widget.variant) {
      CardVariant.grid || CardVariant.compact => _buildGridVariant(),
      CardVariant.canvas => _buildCanvasVariant(context),
    };
  }

  // Grid / Compact variant

  Widget _buildGridVariant() {
    return Actions(
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (ActivateIntent intent) {
            widget.onTap?.call();
            return null;
          },
        ),
      },
      child: Focus(
        focusNode: _focusNode,
        onFocusChange: (bool hasFocus) {
          if (hasFocus) {
            _hoverController?.forward();
          } else {
            _hoverController?.reverse();
          }
          widget.onFocusChanged?.call(hasFocus);
        },
        child: MouseRegion(
          onEnter: (_) => _hoverController?.forward(),
          onExit: (_) => _hoverController?.reverse(),
          cursor: widget.onTap != null
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          child: AnimatedBuilder(
            animation: _hoverController!,
            builder: (BuildContext context, Widget? child) {
              return Transform.scale(
                scale: widget.enableHoverScale ? _scaleAnimation!.value : 1.0,
                child: child,
              );
            },
            child: GestureDetector(
              onTap: widget.onTap,
              onLongPress: widget.onLongPress,
              onSecondaryTapUp: widget.onSecondaryTap != null
                  ? (TapUpDetails details) =>
                        widget.onSecondaryTap!(details.globalPosition)
                  : null,
              child: _buildLook(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPosterFor({
    double? radius,
    _Stats stats = _Stats.strip,
    double topLeftShift = 0,
  }) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) => _buildGridPoster(
        _metrics(c.maxWidth),
        radiusOverride: radius,
        stats: stats,
        topLeftShift: topLeftShift,
      ),
    );
  }

  _BadgeMetrics _metrics(double width) => _BadgeMetrics(
    compact: _isCompact,
    scale: AppSpacing.badgeScale(cardWidth: width, compact: _isCompact),
  );

  Widget _buildLook(BuildContext context) {
    final PosterLook look = PosterLookScope.of(context);
    final Animation<double> hover = _hoverController!;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final _BadgeMetrics m = _metrics(c.maxWidth);
        switch (look) {
          case PosterLook.classic:
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(child: _buildPosterFor()),
                _buildTitleBlock(context),
              ],
            );
          case PosterLook.curved:
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: PosterTilt(
                    radius: AppSpacing.radiusLg,
                    child: PosterObject(
                      hover: hover,
                      radius: AppSpacing.radiusLg,
                      child: PosterCurvedGlass(
                        child: _buildPosterFor(radius: AppSpacing.radiusLg),
                      ),
                    ),
                  ),
                ),
                _buildTitleBlock(context),
              ],
            );
          case PosterLook.slab:
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: PosterSlab(
                    hover: hover,
                    sideColor:
                        Color.lerp(_progressColor, AppColors.scrim, 0.35) ??
                        _progressColor,
                    child: _buildPosterFor(),
                  ),
                ),
                _buildTitleBlock(context),
              ],
            );
          case PosterLook.jewel:
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: PosterObject(
                    hover: hover,
                    child: PosterJewel(hover: hover, child: _buildPosterFor()),
                  ),
                ),
                _buildTitleBlock(context),
              ],
            );
          case PosterLook.cinema:
            return PosterObject(
              hover: hover,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    _buildPosterFor(stats: _Stats.none),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: _buildCinemaInfo(context, m),
                    ),
                  ],
                ),
              ),
            );
          case PosterLook.shelf:
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: PosterObject(
                    hover: hover,
                    radius: _shelfRadius,
                    child: _buildShelfCover(m),
                  ),
                ),
                _buildShelfCaption(context, m),
              ],
            );
          case PosterLook.tilt:
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: PosterTilt(
                    child: PosterObject(hover: hover, child: _buildPosterFor()),
                  ),
                ),
                _buildTitleBlock(context),
              ],
            );
          case PosterLook.kino:
            return PosterObject(
              hover: hover,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    _buildPosterFor(stats: _Stats.none),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: _buildKinoSheet(context, m, hover),
                    ),
                  ],
                ),
              ),
            );
          case PosterLook.minimal:
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: PosterObject(
                    hover: hover,
                    child: _buildPosterFor(stats: _Stats.edgeBar),
                  ),
                ),
                _buildTitleBlock(context, inlineMarks: m),
              ],
            );
          case PosterLook.ribbon:
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: PosterObject(
                    hover: hover,
                    child: _buildPosterFor(stats: _Stats.ribbon),
                  ),
                ),
                _buildTitleBlock(context),
              ],
            );
        }
      },
    );
  }

  static const double _shelfRadius = 5;

  /// Fades and unrolls [child] from its bottom edge on hover or focus.
  Widget _revealOnHover(Widget child) {
    return AnimatedBuilder(
      animation: _hoverController!,
      builder: (BuildContext context, Widget? child) {
        final double t = Curves.easeOut.transform(_hoverController!.value);
        if (t == 0) return const SizedBox.shrink();
        return ClipRect(
          child: Align(
            alignment: Alignment.bottomLeft,
            heightFactor: t,
            child: Opacity(opacity: t, child: child),
          ),
        );
      },
      child: child,
    );
  }

  /// Nothing under the picture. Title, meta and status sit on a gradient
  /// at the poster's foot at all times; the tags unroll above them on hover.
  Widget _buildCinemaInfo(BuildContext context, _BadgeMetrics m) {
    final double pad = m.of(5, 8);
    final TextStyle titleStyle =
        AppTypography.posterTitleFor(compact: _isCompact).copyWith(
          color: AppColors.onOverlay,
          shadows: <Shadow>[
            Shadow(blurRadius: 4, color: AppColors.scrim.withAlpha(138)),
          ],
        );
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            AppColors.scrim.withAlpha(0),
            AppColors.scrim.withAlpha(150),
            AppColors.scrim.withAlpha(225),
          ],
          stops: const <double>[0, 0.45, 1],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.fromLTRB(pad, m.of(18, 30), pad, pad),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (_hasTags)
                  _revealOnHover(
                    Padding(
                      padding: EdgeInsets.only(bottom: m.of(3, 5)),
                      child: _TagTapTarget(
                        onTap: widget.onTagTap,
                        child: _buildTagWrap(m),
                      ),
                    ),
                  ),
                Text(
                  widget.title,
                  style: titleStyle,
                  strutStyle: StrutStyle.fromTextStyle(
                    titleStyle,
                    forceStrutHeight: true,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                _buildSubtitleRow(
                  context,
                  color: AppColors.onOverlay.withAlpha(190),
                ),
                if (_showStatusDot || widget.progress != null) ...<Widget>[
                  SizedBox(height: m.of(2, 4)),
                  _buildProgressRow(
                    m,
                    labelColor: AppColors.onOverlay,
                    bar: false,
                  ),
                ],
              ],
            ),
          ),
          if (widget.progress?.fraction != null) _buildProgressBar(m),
        ],
      ),
    );
  }

  /// The cover as a physical object: a lit spine, a status bookmark
  /// hanging from the top edge, the tags unrolling from the foot on hover.
  Widget _buildShelfCover(_BadgeMetrics m) {
    final double bookmarkLeft = m.of(4, 8);
    final double bookmarkWidth = m.of(14, 20);
    return ClipRRect(
      borderRadius: BorderRadius.circular(_shelfRadius),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          _buildPosterFor(
            radius: _shelfRadius,
            stats: _Stats.none,
            topLeftShift: _showStatusDot ? bookmarkLeft + bookmarkWidth : 0,
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[
                      AppColors.scrim.withAlpha(70),
                      AppColors.onOverlay.withAlpha(60),
                      AppColors.scrim.withAlpha(30),
                      AppColors.scrim.withAlpha(0),
                    ],
                    stops: const <double>[0, 0.02, 0.045, 0.08],
                  ),
                ),
              ),
            ),
          ),
          if (_showStatusDot)
            Positioned(
              top: 0,
              left: bookmarkLeft,
              child: IgnorePointer(
                child: ClipPath(
                  clipper: const _BookmarkClipper(),
                  child: Container(
                    width: bookmarkWidth,
                    height: m.of(22, 30),
                    color: widget.status!.color,
                    alignment: Alignment.topCenter,
                    padding: EdgeInsets.only(top: m.of(3, 5)),
                    child: Icon(
                      widget.status!.materialIcon,
                      size: m.of(9, 12),
                      color: AppColors.onOverlay,
                    ),
                  ),
                ),
              ),
            ),
          if (_hasTags)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _revealOnHover(
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(
                    m.of(4, 6),
                    m.of(10, 16),
                    m.of(4, 6),
                    m.of(4, 6),
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        AppColors.scrim.withAlpha(0),
                        AppColors.scrim.withAlpha(190),
                      ],
                    ),
                  ),
                  child: _TagTapTarget(
                    onTap: widget.onTagTap,
                    child: _buildTagWrap(m),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// A progress underline in the status colour, a one-line title, then
  /// the meta line with the progress label at its end.
  Widget _buildShelfCaption(BuildContext context, _BadgeMetrics m) {
    final TextStyle titleStyle = AppTypography.posterTitleFor(
      compact: _isCompact,
    );
    final ItemCardProgress? progress = widget.progress;
    const double bar = 3;
    return Tooltip(
      message: widget.title,
      waitDuration: AppDurations.tooltipDelay,
      triggerMode: TooltipTriggerMode.manual,
      child: SizedBox(
        height: AppSpacing.cardTitleBlockHeight(
          compact: _isCompact,
          textScaler: MediaQuery.textScalerOf(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(height: AppSpacing.cardTitleBlockGap(compact: _isCompact)),
            if (progress?.fraction != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(bar),
                child: SizedBox(
                  height: bar,
                  child: ColoredBox(
                    color: AppColors.textSecondary.withAlpha(50),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: progress!.fraction,
                      child: ColoredBox(
                        color: _showStatusDot
                            ? widget.status!.color
                            : _progressColor,
                      ),
                    ),
                  ),
                ),
              )
            else
              const SizedBox(height: bar),
            const SizedBox(height: bar),
            Text(
              widget.title,
              style: titleStyle,
              strutStyle: StrutStyle.fromTextStyle(
                titleStyle,
                forceStrutHeight: true,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (progress != null)
              Row(
                children: <Widget>[
                  Flexible(child: _buildSubtitleRow(context)),
                  SizedBox(width: m.of(3, 5)),
                  Text(
                    progress.label,
                    style: AppTypography.posterSubtitleFor(compact: _isCompact)
                        .copyWith(fontWeight: FontWeight.w700),
                    maxLines: 1,
                  ),
                ],
              )
            else
              _buildSubtitleRow(context),
          ],
        ),
      ),
    );
  }

  bool get _showStatusDot =>
      widget.status != null && widget.status != ItemStatus.notStarted;

  bool get _hasTags => widget.onTagTap != null || widget.tags.isNotEmpty;

  double _progressRowHeight(_BadgeMetrics m) => m.compact ? 12 : 16;

  double _tagsRowHeight(_BadgeMetrics m) => m.compact ? 16 : 20;

  double _barHeight(_BadgeMetrics m) => m.of(3, 4);

  /// Everything but the picture lives on a frosted sheet that rises on
  /// hover or focus: title, meta, progress and every tag, wrapped.
  Widget _buildKinoSheet(
    BuildContext context,
    _BadgeMetrics m,
    Animation<double> hover,
  ) {
    final double pad = m.of(5, 8);
    final Widget sheet = ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: EdgeInsets.all(pad),
          decoration: BoxDecoration(
            color: posterFrost(150, 175),
            border: Border(top: BorderSide(color: posterRim(60))),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                widget.title,
                style: AppTypography.posterTitleFor(compact: _isCompact),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              _buildSubtitleRow(context),
              if (_showStatusDot || widget.progress != null) ...<Widget>[
                SizedBox(height: m.of(2, 4)),
                _buildProgressRow(m, labelColor: AppColors.textSecondary),
              ],
              if (widget.tags.isNotEmpty) ...<Widget>[
                SizedBox(height: m.of(2, 4)),
                _TagTapTarget(onTap: widget.onTagTap, child: _buildTagWrap(m)),
              ],
            ],
          ),
        ),
      ),
    );
    return AnimatedBuilder(
      animation: hover,
      builder: (BuildContext context, Widget? child) {
        final double t = Curves.easeOut.transform(hover.value);
        if (t == 0) return const SizedBox.shrink();
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 16),
            child: child,
          ),
        );
      },
      child: sheet,
    );
  }

  Widget _buildTagWrap(_BadgeMetrics m) {
    if (widget.tags.isEmpty) return _EmptyTagBadge(metrics: m);
    return Wrap(
      spacing: m.of(2, 3),
      runSpacing: m.of(2, 3),
      children: <Widget>[
        for (final Tag tag in widget.tags)
          _TagChip(key: ValueKey<int>(tag.id), tag: tag, metrics: m),
      ],
    );
  }

  /// Status dot, the bar taking the free width, the label at the right.
  Widget _buildProgressRow(
    _BadgeMetrics m, {
    required Color labelColor,
    bool bar = true,
  }) {
    final ItemCardProgress? progress = widget.progress;
    return SizedBox(
      height: _progressRowHeight(m),
      child: Row(
        children: <Widget>[
          if (_showStatusDot) ...<Widget>[
            _buildStatusDot(m),
            SizedBox(width: m.of(3, 5)),
          ],
          if (bar && progress?.fraction != null)
            Expanded(child: _buildProgressBar(m, rounded: true))
          else
            const Spacer(),
          if (progress != null) ...<Widget>[
            SizedBox(width: m.of(3, 5)),
            Text(
              progress.label,
              style: TextStyle(
                color: labelColor,
                fontSize: m.of(7, 9),
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTagsRow(_BadgeMetrics m) {
    return SizedBox(
      height: _tagsRowHeight(m),
      child: _TagTapTarget(
        onTap: widget.onTagTap,
        child: _TagMarquee(tags: widget.tags, metrics: m),
      ),
    );
  }

  Widget _buildStatusDot(_BadgeMetrics m) {
    return Container(
      padding: EdgeInsets.all(m.of(2, 3)),
      decoration: BoxDecoration(
        color: widget.status!.color,
        shape: BoxShape.circle,
      ),
      child: Icon(
        widget.status!.materialIcon,
        size: m.of(7, 10),
        color: AppColors.onOverlay,
      ),
    );
  }

  Color get _progressColor => widget.mediaType != null
      ? MediaTypeTheme.colorFor(widget.mediaType!)
      : AppColors.brand;

  Widget _buildProgressBar(_BadgeMetrics m, {bool rounded = false}) {
    final double h = _barHeight(m);
    final Widget bar = SizedBox(
      height: h,
      child: ColoredBox(
        color: AppColors.scrim.withAlpha(110),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: widget.progress!.fraction,
          child: ColoredBox(color: _progressColor),
        ),
      ),
    );
    if (!rounded) return bar;
    return ClipRRect(borderRadius: BorderRadius.circular(h), child: bar);
  }

  /// A frosted ribbon over the picture's bottom, only as tall as what it
  /// carries: a progress row, a tag line, both, or nothing at all.
  Widget _buildRibbon(_BadgeMetrics m) {
    final bool showProgress = _showStatusDot || widget.progress != null;
    if (!showProgress && !_hasTags) return const SizedBox.shrink();
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: m.of(4, 6),
            vertical: m.of(2, 3),
          ),
          decoration: BoxDecoration(
            color: posterFrost(110, 140),
            border: Border(top: BorderSide(color: posterRim(50))),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (showProgress)
                _buildProgressRow(m, labelColor: AppColors.textPrimary),
              if (_hasTags) _buildTagsRow(m),
            ],
          ),
        ),
      ),
    );
  }

  /// The picture keeps only a hairline progress bar on its bottom edge.
  Widget _buildEdgeBar(_BadgeMetrics m) {
    if (widget.progress?.fraction == null) return const SizedBox.shrink();
    return _buildProgressBar(m);
  }

  /// The status as a dot before the title, the tags as colour dots after
  /// it, the progress label at the end of the meta line.
  Widget _buildInlineTitle(_BadgeMetrics m) {
    final TextStyle style = AppTypography.posterTitleFor(compact: _isCompact);
    final double dot = m.of(6, 8);
    Widget circle(Color color) => Container(
      width: dot,
      height: dot,
      margin: EdgeInsets.only(right: m.of(2, 4)),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
    return Text.rich(
      TextSpan(
        children: <InlineSpan>[
          if (_showStatusDot)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: circle(widget.status!.color),
            ),
          TextSpan(text: widget.title),
          if (widget.tags.isNotEmpty) const TextSpan(text: '  '),
          for (final Tag tag in widget.tags)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: _TagTapTarget(
                onTap: widget.onTagTap,
                child: Tooltip(
                  message: tag.name,
                  child: circle(
                    tag.color != null
                        ? Color(tag.color!)
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
      style: style,
      strutStyle: StrutStyle.fromTextStyle(style, forceStrutHeight: true),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  /// Title + subtitle under the poster. The height is fixed so grid rows stay
  /// aligned, and the text hugs its top so a one-line title leaves no gap.
  Widget _buildTitleBlock(BuildContext context, {_BadgeMetrics? inlineMarks}) {
    return Tooltip(
      message: widget.title,
      waitDuration: AppDurations.tooltipDelay,
      // Hover-only: the default long-press trigger would win the gesture arena
      // over the card's own long-press context menu on Android.
      triggerMode: TooltipTriggerMode.manual,
      child: SizedBox(
        height: AppSpacing.cardTitleBlockHeight(
          compact: _isCompact,
          textScaler: MediaQuery.textScalerOf(context),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            top: AppSpacing.cardTitleBlockGap(compact: _isCompact),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (inlineMarks != null)
                _buildInlineTitle(inlineMarks)
              else
                Text(
                  widget.title,
                  style: AppTypography.posterTitleFor(compact: _isCompact),
                  // Fallback glyphs (CJK titles) raise the line past
                  // fontSize×height and burst the block budgeted from it.
                  strutStyle: StrutStyle.fromTextStyle(
                    AppTypography.posterTitleFor(compact: _isCompact),
                    forceStrutHeight: true,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              if (inlineMarks != null && widget.progress != null)
                Row(
                  children: <Widget>[
                    Flexible(child: _buildSubtitleRow(context)),
                    SizedBox(width: inlineMarks.of(3, 5)),
                    Text(
                      widget.progress!.label,
                      style: AppTypography.posterSubtitleFor(
                        compact: _isCompact,
                      ).copyWith(fontWeight: FontWeight.w700),
                      maxLines: 1,
                    ),
                  ],
                )
              else
                _buildSubtitleRow(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGridPoster(
    _BadgeMetrics m, {
    double? radiusOverride,
    _Stats stats = _Stats.strip,
    double topLeftShift = 0,
  }) {
    final bool hasOverlay =
        widget.platformOverlayAsset != null && !widget.isInCollection;
    final double borderRadius = hasOverlay
        ? 0
        : radiusOverride ??
              (_isCompact ? AppSpacing.radiusSm : AppSpacing.radiusMd);

    final bool showFavoriteBadge =
        widget.onToggleFavorite != null || widget.showFavorite;
    final bool showStatusDot = _showStatusDot;
    final bool showPlatformBadge =
        widget.platformOverlayAsset == null &&
        widget.platformLabel != null &&
        widget.platformColor != null;

    final int? primaryTagColor = widget.tags.isEmpty
        ? null
        : widget.tags.first.color;
    final Color? glowColor = widget.tagGlow && primaryTagColor != null
        ? Color(primaryTagColor)
        : null;

    return _TagGlowWrapper(
      color: glowColor,
      borderRadius: borderRadius,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            _buildCachedImage(placeholder: _buildGridPlaceholder()),

            // Platform overlay sits above the poster, below the badges.
            if (widget.platformOverlayAsset != null && !widget.isInCollection)
              Positioned.fill(
                child: Image.asset(
                  widget.platformOverlayAsset!,
                  fit: BoxFit.fill,
                ),
              ),

            // The personal badge is split-mode only — otherwise both ratings
            // render in the subtitle line under the poster.
            if ((widget.splitRatings && widget.userRating != null) ||
                widget.timeToBeatHours != null)
              Positioned(
                top: m.of(2, AppSpacing.xs),
                left: m.of(2, AppSpacing.xs) + topLeftShift,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (widget.splitRatings && widget.userRating != null)
                      DualRatingBadge(
                        userRating: widget.userRating,
                        compact: _isCompact,
                        scale: m.scale,
                      ),
                    // Average time-to-beat — search game cards only.
                    if (widget.timeToBeatHours != null && !showStatusDot)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: m.of(3, 5),
                          vertical: m.of(1, 2),
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.scrim.withAlpha(170),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusXs,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.schedule,
                              size: m.of(8, 11),
                              color: AppColors.onOverlay,
                            ),
                            SizedBox(width: m.of(1, 2)),
                            Text(
                              S
                                  .of(context)
                                  .runtimeHours(widget.timeToBeatHours!),
                              style: TextStyle(
                                color: AppColors.onOverlay,
                                fontSize: m.of(7, 9),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

            // The in-collection button (search) and the platform badge (games)
            // are mutually exclusive; the heart sits before either.
            Positioned(
              top: m.of(2, AppSpacing.xs),
              right: m.of(2, AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (showFavoriteBadge)
                    _FavoriteButton(
                      isFavorite: widget.isFavorite,
                      metrics: m,
                      onTap: widget.onToggleFavorite,
                    ),
                  if (showFavoriteBadge &&
                      (widget.isInCollection || showPlatformBadge))
                    SizedBox(width: m.of(2, 4)),
                  if (widget.isInCollection)
                    widget.onOpenInCollection != null
                        ? _InCollectionButton(
                            metrics: m,
                            onTap: widget.onOpenInCollection!,
                          )
                        : InCollectionBadge(compact: _isCompact, scale: m.scale)
                  // Platform text badge — fallback when there's no overlay.
                  else if (showPlatformBadge)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: m.of(3, 5),
                        vertical: m.of(1, 2),
                      ),
                      decoration: BoxDecoration(
                        color: widget.platformColor!.withAlpha(210),
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusXs,
                        ),
                      ),
                      child: Text(
                        widget.platformLabel!,
                        style: TextStyle(
                          color: AppColors.onOverlay,
                          fontSize: m.of(7, 9),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Bottom strip: status, progress and tag only — the title and its
            // meta line live under the poster.
            switch (stats) {
              _Stats.strip => Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _buildStatsStrip(m),
              ),
              _Stats.edgeBar => Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _buildEdgeBar(m),
              ),
              _Stats.ribbon => Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _buildRibbon(m),
              ),
              _Stats.none => const SizedBox.shrink(),
            },
          ],
        ),
      ),
    );
  }

  /// Collapses to nothing when the item has no status, progress or tag,
  /// leaving the poster bare.
  Widget _buildStatsStrip(_BadgeMetrics m) {
    final double hPad = m.of(4, 6);
    final double vPad = m.of(2, 4);
    final bool showStatusDot = _showStatusDot;
    final bool tagWrap = widget.showAllTags && widget.tags.isNotEmpty;
    // The inline slot also hosts the empty "add a tag" badge.
    final bool inlineTag =
        !tagWrap && (widget.onTagTap != null || widget.tags.isNotEmpty);
    final bool showRow = showStatusDot || widget.progress != null || inlineTag;
    if (!showRow && !tagWrap) {
      return const SizedBox.shrink();
    }

    return AnimatedBuilder(
      animation: _hoverController!,
      builder: (BuildContext context, Widget? child) {
        return ColoredBox(
          color: AppColors.scrim.withValues(
            alpha: 0.55 + 0.25 * _hoverController!.value,
          ),
          child: child,
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (tagWrap)
            Padding(
              padding: EdgeInsets.fromLTRB(
                hPad,
                vPad,
                hPad,
                showRow ? 0 : vPad,
              ),
              child: _TagTapTarget(
                onTap: widget.onTagTap,
                child: _buildTagWrap(m),
              ),
            ),
          if (showRow)
            Padding(
              padding: EdgeInsets.fromLTRB(hPad, vPad, hPad, vPad),
              child: Row(
                children: <Widget>[
                  if (showStatusDot) ...<Widget>[
                    _buildStatusDot(m),
                    SizedBox(width: m.of(2, 4)),
                  ],
                  // The tag takes the free space so the label lands on the
                  // right edge; a Spacer would split that flex with the tag.
                  if (inlineTag)
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: _TagTapTarget(
                          onTap: widget.onTagTap,
                          child: _InlineTags(tags: widget.tags, metrics: m),
                        ),
                      ),
                    )
                  else if (widget.progress == null)
                    const Spacer(),
                  if (widget.progress != null) ...<Widget>[
                    SizedBox(width: m.of(2, 4)),
                    if (inlineTag)
                      _ProgressLabel(label: widget.progress!.label, metrics: m)
                    else
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: _ProgressLabel(
                            label: widget.progress!.label,
                            metrics: m,
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          if (widget.progress?.fraction != null)
            SizedBox(
              height: m.of(2, 3),
              child: ColoredBox(
                color: AppColors.scrim.withAlpha(120),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: widget.progress!.fraction,
                  child: ColoredBox(
                    color: widget.mediaType != null
                        ? MediaTypeTheme.colorFor(widget.mediaType!)
                        : AppColors.brand,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGridPlaceholder() {
    return ImagePlaceholder(
      icon: widget.placeholderIcon ?? Icons.image_outlined,
      iconSize: _isCompact ? 16 : 32,
    );
  }

  /// The source logo sits in a [Row], not a [WidgetSpan] — a span grows the
  /// text line past the height the title block budgeted.
  Widget _buildSubtitleRow(BuildContext context, {Color? color}) {
    final TextStyle baseStyle = AppTypography.posterSubtitleFor(
      compact: _isCompact,
    ).copyWith(color: color);
    final Widget metaText = _buildMetaText(context, baseStyle);

    if (widget.source case final DataSource source) {
      final double fontSize = MediaQuery.textScalerOf(context)
          .scale(baseStyle.fontSize ?? 11);
      return Row(
        children: <Widget>[
          _SourceLogoLink(
            source: source,
            size: fontSize * AppTypography.posterSourceLogoScale,
            onTap: widget.onSourceTap,
          ),
          Expanded(child: metaText),
        ],
      );
    }
    return metaText;
  }

  /// [rating ·] platform · year · MediaType (colored) · genre.
  Widget _buildMetaText(BuildContext context, TextStyle baseStyle) {
    // The rating star is not in Inter; its fallback font would raise the line
    // past fontSize×height and burst the block budgeted from it.
    final StrutStyle strut = StrutStyle.fromTextStyle(
      baseStyle,
      forceStrutHeight: true,
    );

    // Parts before the type: rating, platform, year.
    final List<String> before = <String>[];
    final bool hasApi = widget.apiRating != null && widget.apiRating! > 0;
    String? leadingRating;
    if (widget.splitRatings) {
      // Only the API rating goes here; the personal one stays in the badge.
      if (hasApi) {
        leadingRating = '★${widget.apiRating!.toStringAsFixed(1)}';
      }
    } else if (_hasAnyRating) {
      final bool hasUser = widget.userRating != null;
      if (hasUser && hasApi) {
        leadingRating =
            '★${widget.userRating!.toStringAsFixed(1)} / ${widget.apiRating!.toStringAsFixed(1)}';
      } else if (hasUser) {
        leadingRating = '★${widget.userRating!.toStringAsFixed(1)}';
      } else if (hasApi) {
        leadingRating = '★${widget.apiRating!.toStringAsFixed(1)}';
      }
    }
    if (widget.platformLabel != null && widget.platformColor == null) {
      before.add(widget.platformLabel!);
    }
    if (widget.year != null) before.add(widget.year.toString());
    final String beforeText = before.join(' \u00b7 ');

    // Part after the type: genre/subtitle.
    final String? afterText = widget.subtitle;

    if (widget.mediaType == null) {
      final List<String> all = <String>[...before];
      if (afterText != null) all.add(afterText);
      if (leadingRating == null) {
        return Text(
          all.join(' \u00b7 '),
          style: baseStyle,
          strutStyle: strut,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
      }
      return Text.rich(
        TextSpan(
          children: <InlineSpan>[
            TextSpan(
              text: leadingRating,
              style: baseStyle.copyWith(color: AppColors.ratingGold),
            ),
            if (all.isNotEmpty)
              TextSpan(
                text: ' \u00b7 ${all.join(' \u00b7 ')}',
                style: baseStyle,
              ),
          ],
        ),
        strutStyle: strut,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    final String typeLabel =
        widget.typeLabelOverride ??
        widget.mediaType!.localizedLabel(S.of(context));
    final Color typeColor = MediaTypeTheme.colorFor(widget.mediaType!);

    return Text.rich(
      TextSpan(
        children: <InlineSpan>[
          if (leadingRating != null)
            TextSpan(
              text: '$leadingRating \u00b7 ',
              style: baseStyle.copyWith(color: AppColors.ratingGold),
            ),
          if (beforeText.isNotEmpty)
            TextSpan(text: '$beforeText \u00b7 ', style: baseStyle),
          TextSpan(
            text: typeLabel,
            style: baseStyle.copyWith(color: typeColor),
          ),
          if (afterText != null)
            TextSpan(text: ' \u00b7 $afterText', style: baseStyle),
        ],
      ),
      strutStyle: strut,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  bool get _hasAnyRating =>
      widget.userRating != null ||
      (widget.apiRating != null && widget.apiRating! > 0);

  // Canvas variant

  Widget _buildCanvasVariant(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final Color borderColor = widget.mediaType != null
        ? MediaTypeTheme.colorFor(widget.mediaType!)
        : AppColors.surfaceBorder;

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        side: BorderSide(color: borderColor, width: 2),
      ),
      child: GestureDetector(
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: _buildCachedImage(
                placeholder: _buildCanvasPlaceholder(colorScheme),
              ),
            ),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.xs,
              ),
              color: colorScheme.surfaceContainerLow,
              child: Text(
                widget.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCanvasPlaceholder(ColorScheme colorScheme) {
    return ImagePlaceholder(
      icon: widget.placeholderIcon ?? Icons.image_outlined,
    );
  }

  Widget _buildCachedImage({required Widget placeholder}) {
    if (widget.imageUrl.isEmpty) return placeholder;

    return CachedImage(
      imageType: widget.cacheImageType,
      imageId: widget.cacheImageId,
      remoteUrl: widget.imageUrl,
      fit: BoxFit.cover,
      memCacheWidth: kPosterDecodeWidth,
      placeholder: placeholder,
      errorWidget: placeholder,
    );
  }
}

/// Wraps the poster with a colored border and a highlight running its edge.
class _TagGlowWrapper extends StatefulWidget {
  const _TagGlowWrapper({
    required this.borderRadius,
    required this.child,
    this.color,
  });

  final Color? color;
  final double borderRadius;
  final Widget child;

  @override
  State<_TagGlowWrapper> createState() => _TagGlowWrapperState();
}

class _TagGlowWrapperState extends State<_TagGlowWrapper>
    with TickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    _syncController();
  }

  @override
  void didUpdateWidget(_TagGlowWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.color != null) != (oldWidget.color != null)) {
      _syncController();
    }
  }

  void _syncController() {
    // Mobile draws the border statically: a grid of tagged cards would
    // otherwise run one endless ticker per card, a real battery cost.
    if (kIsMobile) return;
    if (widget.color != null && _controller == null) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 3),
      )..repeat();
    } else if (widget.color == null && _controller != null) {
      _controller!.dispose();
      _controller = null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.color == null) return widget.child;

    final AnimationController? controller = _controller;
    if (controller == null) {
      return CustomPaint(
        foregroundPainter: _GlowBorderPainter(
          color: widget.color!,
          borderRadius: widget.borderRadius,
          progress: null,
        ),
        child: widget.child,
      );
    }

    return AnimatedBuilder(
      animation: controller,
      builder: (BuildContext context, Widget? child) {
        return CustomPaint(
          foregroundPainter: _GlowBorderPainter(
            color: widget.color!,
            borderRadius: widget.borderRadius,
            progress: controller.value,
          ),
          child: child,
        );
      },
      // The border repaints every frame; the boundary keeps that repaint from
      // re-rasterizing the whole card (poster image, badges) each tick.
      child: RepaintBoundary(child: widget.child),
    );
  }
}

/// Paints a colored border; a non-null [progress] adds the running highlight.
class _GlowBorderPainter extends CustomPainter {
  _GlowBorderPainter({
    required this.color,
    required this.borderRadius,
    required this.progress,
  });

  final Color color;
  final double borderRadius;
  final double? progress;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(borderRadius),
    );

    // Slightly brighter when static — there is no highlight to carry the tag.
    final Paint borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = color.withAlpha(progress == null ? 160 : 100);
    canvas.drawRRect(rrect, borderPaint);

    final double? p = progress;
    if (p == null) return;

    // Running highlight: a SweepGradient rotated by progress.
    final double angle = p * 2 * 3.14159265;
    final Paint highlightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..shader = SweepGradient(
        startAngle: angle,
        endAngle: angle + 1.0,
        colors: <Color>[
          color.withAlpha(0),
          color.withAlpha(220),
          color.withAlpha(0),
        ],
        stops: const <double>[0.0, 0.5, 1.0],
        tileMode: TileMode.decal,
      ).createShader(Offset.zero & size);
    canvas.drawRRect(rrect, highlightPaint);
  }

  @override
  bool shouldRepaint(_GlowBorderPainter oldDelegate) =>
      progress != oldDelegate.progress || color != oldDelegate.color;
}

/// What the poster carries along its bottom edge.
enum _Stats { strip, none, edgeBar, ribbon }

// A ribbon with a V notch cut into its foot.
class _BookmarkClipper extends CustomClipper<Path> {
  const _BookmarkClipper();

  @override
  Path getClip(Size size) => Path()
    ..lineTo(size.width, 0)
    ..lineTo(size.width, size.height)
    ..lineTo(size.width / 2, size.height - size.width * 0.4)
    ..lineTo(0, size.height)
    ..close();

  @override
  bool shouldReclip(_BookmarkClipper oldClipper) => false;
}

/// Badge sizes over the poster: the compact or full base times the factor
/// the poster's real width gives ([AppSpacing.badgeScale]).
class _BadgeMetrics {
  const _BadgeMetrics({required this.compact, required this.scale});

  final bool compact;
  final double scale;

  double of(double compactSize, double fullSize) =>
      (compact ? compactSize : fullSize) * scale;
}

class _ProgressLabel extends StatelessWidget {
  const _ProgressLabel({required this.label, required this.metrics});

  final String label;
  final _BadgeMetrics metrics;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        color: AppColors.onOverlay,
        fontSize: metrics.of(7, 9),
        fontWeight: FontWeight.w700,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// Fires [onTap] with the global position, so the picker can anchor to it.
class _TagTapTarget extends StatelessWidget {
  const _TagTapTarget({required this.onTap, required this.child});

  final void Function(Offset globalPosition)? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final void Function(Offset globalPosition)? tap = onTap;
    if (tap == null) return child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (TapDownDetails details) => tap(details.globalPosition),
      child: child,
    );
  }
}

/// The primary tag plus a separate "+N" badge: only the name ellipsizes, so
/// the count of hidden tags stays visible on any card width.
class _InlineTags extends StatelessWidget {
  const _InlineTags({required this.tags, required this.metrics});

  final List<Tag> tags;
  final _BadgeMetrics metrics;

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) return _EmptyTagBadge(metrics: metrics);
    final Widget chip = _TagChip(tag: tags.first, metrics: metrics);
    if (tags.length == 1) return chip;

    final int count = tags.length - 1;
    final double gap = metrics.of(2, 3);
    final Widget row = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Flexible(child: chip),
        SizedBox(width: gap),
        _MoreTagsBadge(count: count, metrics: metrics),
      ],
    );
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double minWidth =
            gap + _MoreTagsBadge.widthOf(context, count, metrics: metrics);
        if (constraints.maxWidth >= minWidth) return row;
        // No room for both: the count alone says more than a clipped name.
        return _MoreTagsBadge(count: count, metrics: metrics);
      },
    );
  }
}

// Every tag on one line; when they overflow the line drifts to the
// end, waits and drifts back, so nothing is ever clipped for good.
class _TagMarquee extends StatefulWidget {
  const _TagMarquee({required this.tags, required this.metrics});

  final List<Tag> tags;
  final _BadgeMetrics metrics;

  @override
  State<_TagMarquee> createState() => _TagMarqueeState();
}

class _TagMarqueeState extends State<_TagMarquee> {
  final ScrollController _controller = ScrollController();
  bool _running = false;

  static const double _pxPerSecond = 18;
  static const Duration _pause = Duration(milliseconds: 1400);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeStart());
  }

  @override
  void didUpdateWidget(_TagMarquee oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeStart());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _maybeStart() async {
    // An endless drift per card would run a grid of tickers on battery.
    if (kIsMobile || _running || !mounted || !_controller.hasClients) return;
    if (_controller.position.maxScrollExtent <= 0) return;
    _running = true;
    while (mounted && _controller.hasClients) {
      final double max = _controller.position.maxScrollExtent;
      if (max <= 0) break;
      await Future<void>.delayed(_pause);
      if (!mounted || !_controller.hasClients) break;
      await _controller.animateTo(
        max,
        duration: Duration(milliseconds: (max / _pxPerSecond * 1000).round()),
        curve: Curves.linear,
      );
      if (!mounted || !_controller.hasClients) break;
      await Future<void>.delayed(_pause);
      if (!mounted || !_controller.hasClients) break;
      await _controller.animateTo(
        0,
        duration: Duration(milliseconds: (max / _pxPerSecond * 1000).round()),
        curve: Curves.linear,
      );
    }
    _running = false;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.tags.isEmpty) {
      return Align(
        alignment: Alignment.centerLeft,
        child: _EmptyTagBadge(metrics: widget.metrics),
      );
    }
    final double gap = widget.metrics.of(2, 3);
    return SingleChildScrollView(
      controller: _controller,
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < widget.tags.length; i++) ...<Widget>[
            if (i > 0) SizedBox(width: gap),
            _TagChip(
              key: ValueKey<int>(widget.tags[i].id),
              tag: widget.tags[i],
              metrics: widget.metrics,
            ),
          ],
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.tag, required this.metrics, super.key});

  final Tag tag;
  final _BadgeMetrics metrics;

  // Low on purpose: white on a saturated badge stays white, and only a label
  // that vanishes into a pale badge gets moved.
  static const double _minContrast = 2;

  @override
  Widget build(BuildContext context) {
    final int? color = tag.color;
    final int? textColor = tag.textColor;
    final Color pill = color != null ? Color(color) : AppColors.textSecondary;
    return _TagPill(
      color: pill.withAlpha(200),
      metrics: metrics,
      child: Text(
        tag.name,
        style: _tagLabelStyle(
          metrics: metrics,
          color: readableOn(
            textColor != null ? Color(textColor) : AppColors.onOverlay,
            pill,
            minContrast: _minContrast,
          ),
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _MoreTagsBadge extends StatelessWidget {
  const _MoreTagsBadge({required this.count, required this.metrics});

  final int count;
  final _BadgeMetrics metrics;

  static double widthOf(
    BuildContext context,
    int count, {
    required _BadgeMetrics metrics,
  }) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: '+$count',
        style: _tagLabelStyle(metrics: metrics, color: AppColors.onOverlay),
      ),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final double width = painter.width;
    painter.dispose();
    return width + 2 * _TagPill.horizontalPadding(metrics);
  }

  @override
  Widget build(BuildContext context) {
    return _TagPill(
      color: AppColors.scrim.withAlpha(170),
      metrics: metrics,
      child: Text(
        '+$count',
        style: _tagLabelStyle(metrics: metrics, color: AppColors.onOverlay),
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.clip,
      ),
    );
  }
}

class _EmptyTagBadge extends StatelessWidget {
  const _EmptyTagBadge({required this.metrics});

  final _BadgeMetrics metrics;

  @override
  Widget build(BuildContext context) {
    return _TagPill(
      color: AppColors.surface.withAlpha(180),
      metrics: metrics,
      child: Icon(
        Icons.label_outline,
        size: metrics.of(10, 14),
        color: AppColors.textTertiary,
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill({
    required this.color,
    required this.metrics,
    required this.child,
  });

  final Color color;
  final _BadgeMetrics metrics;
  final Widget child;

  static double horizontalPadding(_BadgeMetrics metrics) => metrics.of(3, 5);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding(metrics),
        vertical: metrics.of(1, 2),
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
      ),
      child: child,
    );
  }
}

TextStyle _tagLabelStyle({
  required _BadgeMetrics metrics,
  required Color color,
}) {
  return TextStyle(
    color: color,
    fontSize: metrics.of(7, 9),
    fontWeight: FontWeight.w600,
  );
}

/// Source brand logo opening the meta line, optionally a link to the item's
/// page on that source.
class _SourceLogoLink extends StatelessWidget {
  const _SourceLogoLink({required this.source, required this.size, this.onTap});

  final DataSource source;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget logo = Padding(
      padding: EdgeInsets.only(right: size * 0.3),
      child: SourceLogo(source: source, size: size),
    );

    if (onTap == null) return logo;

    return Tooltip(
      message: source.label,
      waitDuration: AppDurations.tooltipDelay,
      // Hover-only, like the title tooltip: the long-press trigger would take
      // the card's context menu on Android.
      triggerMode: TooltipTriggerMode.manual,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          // One focus stop per card: a focusable logo would trap D-pad
          // navigation between cards.
          canRequestFocus: false,
          child: logo,
        ),
      ),
    );
  }
}

/// Favorite heart over the poster: white icon on a solid fill (a red heart on
/// a translucent scrim blended into warm-toned covers).
class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({
    required this.isFavorite,
    required this.metrics,
    this.onTap,
  });

  final bool isFavorite;
  final _BadgeMetrics metrics;

  /// When null the heart is a static indicator: taps fall through to the card
  /// (e.g. select it) instead of toggling the flag.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget badge = Material(
      color: isFavorite ? AppColors.favorite : AppColors.scrim.withAlpha(160),
      shape: const CircleBorder(),
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(metrics.of(2, 4)),
        child: Icon(
          isFavorite ? Icons.favorite : Icons.heart_broken,
          color: AppColors.onOverlay,
          size: metrics.of(10, 13),
        ),
      ),
    );

    if (onTap == null) return badge;

    // The bare icon is far under the ~40px touch guideline; the padded box
    // also lets the heart's recognizer win over the card's open-tap.
    final double target = _tapTarget(metrics);
    return SizedBox(
      width: target,
      height: target,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Align(alignment: Alignment.topRight, child: badge),
        ),
      ),
    );
  }
}

/// Side of the transparent box around a tappable badge; the visible circle
/// stays its own size inside it.
double _tapTarget(_BadgeMetrics metrics) => metrics.of(28, 32);

class _InCollectionButton extends StatelessWidget {
  const _InCollectionButton({required this.metrics, required this.onTap});

  final _BadgeMetrics metrics;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double target = _tapTarget(metrics);
    return SizedBox(
      width: target,
      height: target,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Align(
            alignment: Alignment.topRight,
            child: InCollectionBadge(
              compact: metrics.compact,
              scale: metrics.scale,
              icon: Icons.open_in_new,
            ),
          ),
        ),
      ),
    );
  }
}
