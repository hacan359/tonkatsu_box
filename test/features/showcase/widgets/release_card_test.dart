import 'package:core/models/data_source.dart';
import 'package:core/models/media_type.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tonkatsu_box/features/showcase/models/showcase_item.dart';
import 'package:tonkatsu_box/features/showcase/providers/showcase_clock_provider.dart';
import 'package:tonkatsu_box/features/showcase/widgets/release_card.dart';
import 'package:tonkatsu_box/shared/widgets/genre_chip.dart';

import '../../../helpers/test_helpers.dart';

final DateTime _now = DateTime(2026, 9, 11, 12);

ShowcaseItem _fullItem({String? description}) => ShowcaseItem(
  media: Object(),
  mediaType: MediaType.anime,
  source: DataSource.anilist,
  externalId: 1,
  title: 'A title long enough to wrap onto a second line of the card',
  rating: 8.4,
  nextDate: _now.add(const Duration(days: 2, hours: 4)),
  nextEpisode: 5,
  hasTimeOfDay: true,
  formatLabel: 'TV',
  episodes: 12,
  durationMinutes: 24,
  creator: 'Studio',
  genres: const <String>['Action', 'Drama', 'Fantasy'],
  description: description,
);

Future<void> _pumpCard(
  WidgetTester tester, {
  required double height,
  String? description,
}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpApp(
    Center(
      child: SizedBox(
        width: 328,
        height: height,
        child: ReleaseCard(
          item: _fullItem(description: description),
          onTap: () {},
        ),
      ),
    ),
    overrides: <Override>[showcaseClockProvider.overrideWithValue(() => _now)],
  );
}

void main() {
  group('ReleaseCard', () {
    testWidgets('fits every line on a phone at its own height', (
      WidgetTester tester,
    ) async {
      await _pumpCard(
        tester,
        height: ReleaseCard.height(
          compact: true,
          textScaler: TextScaler.noScaling,
        ),
        description: 'Some description text that goes on for a while.',
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('drops the genres rather than overflow a card too short', (
      WidgetTester tester,
    ) async {
      // Mixed-script titles run taller than the arithmetic says they should.
      await _pumpCard(tester, height: 112);

      expect(tester.takeException(), isNull);
      expect(find.byType(GenreChip), findsNothing);
    });

    testWidgets('keeps the genres when the card has the room', (
      WidgetTester tester,
    ) async {
      await _pumpCard(tester, height: 160);

      expect(find.byType(GenreChip), findsWidgets);
    });
  });
}
