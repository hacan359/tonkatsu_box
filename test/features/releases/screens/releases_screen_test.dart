import 'package:core/models/media_type.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tonkatsu_box/features/releases/models/release_event.dart';
import 'package:tonkatsu_box/features/releases/providers/releases_provider.dart';
import 'package:tonkatsu_box/features/releases/screens/releases_screen.dart';
import 'package:tonkatsu_box/features/releases/widgets/releases_empty_state.dart';

import 'package:tonkatsu_box/shared/navigation/search_providers.dart';

import '../../../helpers/test_helpers.dart';

class _FakeReleasesNotifier extends ReleasesNotifier {
  _FakeReleasesNotifier(this._data);

  final ReleasesCalendarData _data;

  @override
  Future<ReleasesCalendarData> build() async => _data;
}

Override _override(ReleasesCalendarData data) =>
    releasesProvider.overrideWith(() => _FakeReleasesNotifier(data));

ReleaseEvent _event(DateTime date, {String title = 'Show'}) => ReleaseEvent(
      externalId: 1,
      mediaType: MediaType.tvShow,
      showTitle: title,
      season: 1,
      episode: 1,
      airDate: date,
      watched: false,
      isUpcoming: false,
      itemId: 10,
      collectionId: 2,
    );

void main() {
  group('ReleasesScreen', () {
    testWidgets('should show the empty state when nothing is tracked',
        (WidgetTester tester) async {
      await tester.pumpApp(
        const ReleasesScreen(),
        overrides: <Override>[
          _override(const ReleasesCalendarData(
            trackedCount: 0,
            events: <ReleaseEvent>[],
          )),
        ],
      );

      expect(find.byType(ReleasesEmptyState), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('should list tracked releases by day on the default tab',
        (WidgetTester tester) async {
      await tester.pumpApp(
        const ReleasesScreen(),
        overrides: <Override>[
          _override(ReleasesCalendarData(
            trackedCount: 1,
            events: <ReleaseEvent>[_event(DateTime(2026, 6, 2))],
          )),
        ],
      );

      expect(find.byType(ReleasesEmptyState), findsNothing);
      expect(find.text('Show'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('should keep only titles matching the search, ignoring case',
        (WidgetTester tester) async {
      await tester.pumpApp(
        const ReleasesScreen(),
        overrides: <Override>[
          _override(ReleasesCalendarData(
            trackedCount: 2,
            events: <ReleaseEvent>[
              _event(DateTime(2026, 6, 2), title: 'Silo'),
              _event(DateTime(2026, 6, 3), title: 'Dexter'),
            ],
          )),
          releasesSearchQueryProvider.overrideWith((Ref ref) => ' dex '),
        ],
      );

      expect(find.text('Dexter'), findsWidgets);
      expect(find.text('Silo'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('should not fall back to the empty state when nothing matches',
        (WidgetTester tester) async {
      await tester.pumpApp(
        const ReleasesScreen(),
        overrides: <Override>[
          _override(ReleasesCalendarData(
            trackedCount: 1,
            events: <ReleaseEvent>[_event(DateTime(2026, 6, 2))],
          )),
          releasesSearchQueryProvider.overrideWith((Ref ref) => 'zzz'),
        ],
      );

      expect(find.byType(ReleasesEmptyState), findsNothing);
      expect(find.text('Show'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('should switch to the calendar tab and between month, week, day',
        (WidgetTester tester) async {
      await tester.pumpApp(
        const ReleasesScreen(),
        overrides: <Override>[
          _override(ReleasesCalendarData(
            trackedCount: 1,
            events: <ReleaseEvent>[_event(DateTime(2026, 6, 2))],
          )),
        ],
      );

      await tester.tap(find.text('Calendar'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Day'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
