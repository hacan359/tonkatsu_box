import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_typography.dart';
import '../../statistics/models/library_stats.dart';
import '../../statistics/providers/statistics_provider.dart';
import '../../statistics/widgets/stats_cards.dart';
import '../../statistics/widgets/stats_hero_common.dart';
import 'hub_poster_strip.dart';

/// The headline numbers of the statistics hero, compressed into one strip.
class HubStatsPreview extends ConsumerWidget {
  const HubStatsPreview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final S l = S.of(context);
    final AsyncValue<LibraryStats> statsAsync =
        ref.watch(libraryStatsProvider);
    return statsAsync.when(
      loading: () => const SizedBox(height: kHubPreviewPlaceholderHeight),
      error: (Object error, StackTrace _) => Text(
        '${l.settingsError}: $error',
        style: AppTypography.caption.copyWith(color: AppColors.textTertiary),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      data: (LibraryStats stats) => stats.isEmpty
          ? HubPreviewNote(l.statsEmptyTitle)
          : _Metrics(stats: stats),
    );
  }
}

class _Metrics extends StatelessWidget {
  const _Metrics({required this.stats});

  final LibraryStats stats;

  @override
  Widget build(BuildContext context) {
    final List<StatsHeroMetric> metrics = statsHeroMetrics(context, stats);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Text(
          statsNumberFormat(context).format(stats.totals.items),
          style: AppTypography.h1.copyWith(
            fontSize: 40,
            height: 1,
            letterSpacing: -1.5,
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          // One line of whole metrics: the card is a glance, the screen
          // behind it has the full grid, so the ones that don't fit drop.
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final List<StatsHeroMetric> shown = _fitting(
                context,
                metrics,
                constraints.maxWidth,
              );
              return Row(
                children: <Widget>[
                  for (int i = 0; i < shown.length; i++) ...<Widget>[
                    if (i > 0) const SizedBox(width: AppSpacing.lg),
                    Flexible(child: StatsHeroMetricTile(metric: shown[i])),
                  ],
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  static List<StatsHeroMetric> _fitting(
    BuildContext context,
    List<StatsHeroMetric> metrics,
    double available,
  ) {
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final TextDirection direction = Directionality.of(context);
    final TextStyle base = DefaultTextStyle.of(context).style;
    final List<StatsHeroMetric> shown = <StatsHeroMetric>[];
    double used = 0;
    for (final StatsHeroMetric metric in metrics) {
      final double width = _metricWidth(metric, base, scaler, direction);
      final double next = used + (shown.isEmpty ? 0 : AppSpacing.lg) + width;
      // The first one always shows; ellipsis covers a very narrow card.
      if (shown.isNotEmpty && next > available) break;
      shown.add(metric);
      used = next;
    }
    return shown;
  }

  static double _metricWidth(
    StatsHeroMetric metric,
    TextStyle base,
    TextScaler scaler,
    TextDirection direction,
  ) {
    double measure(String text, TextStyle style) {
      final TextPainter painter = TextPainter(
        text: TextSpan(text: text, style: base.merge(style)),
        maxLines: 1,
        textScaler: scaler,
        textDirection: direction,
      )..layout();
      final double width = painter.width.ceilToDouble();
      painter.dispose();
      return width;
    }

    final double value = measure(metric.value, StatsHeroMetricTile.valueStyle);
    final double label = measure(metric.label, StatsHeroMetricTile.labelStyle);
    return value > label ? value : label;
  }
}
