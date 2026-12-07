import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tonkatsu_box/features/personalization/widgets/hub_stats_preview.dart';
import 'package:tonkatsu_box/features/statistics/models/library_stats.dart';
import 'package:tonkatsu_box/features/statistics/providers/statistics_provider.dart';
import 'package:tonkatsu_box/features/statistics/widgets/stats_hero_common.dart';

import '../../../helpers/test_helpers.dart';

void main() {
  group('HubStatsPreview', () {
    Future<void> pumpAt(WidgetTester tester, double width) async {
      await tester.pumpApp(
        Center(
          child: SizedBox(width: width, child: const HubStatsPreview()),
        ),
        overrides: <Override>[
          libraryStatsProvider.overrideWith(
            (Ref ref) async => createEmptyLibraryStats(
              totals: const LibraryTotals(
                items: 120,
                completed: 40,
                replays: 3,
                likedUnits: 7,
                averageRating: 5.4,
              ),
            ),
          ),
        ],
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should show every metric when the card is wide', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1600, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpAt(tester, 1500);

      expect(find.byType(StatsHeroMetricTile), findsNWidgets(4));
      expect(tester.takeException(), isNull);
    });

    testWidgets('should drop metrics that do not fit instead of cutting one', (
      WidgetTester tester,
    ) async {
      await pumpAt(tester, 300);

      final Finder tiles = find.byType(StatsHeroMetricTile);
      expect(tiles, findsWidgets);
      expect(tiles.evaluate().length, lessThan(4));
      final double right = tester.getTopRight(find.byType(HubStatsPreview)).dx;
      for (final Element tile in tiles.evaluate()) {
        expect(
          tester.getTopRight(find.byWidget(tile.widget)).dx,
          lessThanOrEqualTo(right),
        );
      }
      expect(tester.takeException(), isNull);
    });
  });
}
