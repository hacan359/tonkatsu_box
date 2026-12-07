import 'package:core/models/collection_item.dart';
import 'package:core/models/media_type.dart';
import 'package:core/models/tag.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tonkatsu_box/features/collections/widgets/collection_table/table_columns.dart';
import 'package:tonkatsu_box/features/collections/widgets/collection_table/table_fields.dart';
import 'package:tonkatsu_box/features/collections/widgets/collection_table/table_layout_store.dart';
import 'package:tonkatsu_box/features/collections/widgets/collection_table/table_rows.dart';
import 'package:tonkatsu_box/l10n/app_localizations_en.dart';
import 'package:trina_grid/trina_grid.dart';

import '../../../../helpers/test_helpers.dart';

void main() {
  group('isTableColumnHidden', () {
    test('hides opt-in columns and shows the rest without a layout', () {
      expect(isTableColumnHidden(null, TableFields.started), isTrue);
      expect(isTableColumnHidden(null, TableFields.finished), isTrue);
      expect(isTableColumnHidden(null, TableFields.timeSpent), isTrue);
      expect(isTableColumnHidden(null, TableFields.replays), isTrue);
      expect(isTableColumnHidden(null, TableFields.name), isFalse);
    });

    test('keeps opt-in columns hidden for a layout saved before them', () {
      const TableColumnLayout legacy = TableColumnLayout(
        order: <String>[TableFields.name, TableFields.year],
        widths: <String, double>{},
        hidden: <String>{TableFields.year},
      );
      expect(isTableColumnHidden(legacy, TableFields.started), isTrue);
      expect(isTableColumnHidden(legacy, TableFields.year), isTrue);
      expect(isTableColumnHidden(legacy, TableFields.name), isFalse);
    });

    test('follows the saved choice once the layout knows the column', () {
      const TableColumnLayout shown = TableColumnLayout(
        order: <String>[TableFields.name, TableFields.started],
        widths: <String, double>{},
      );
      const TableColumnLayout hidden = TableColumnLayout(
        order: <String>[TableFields.name, TableFields.started],
        widths: <String, double>{},
        hidden: <String>{TableFields.started},
      );
      expect(isTableColumnHidden(shown, TableFields.started), isFalse);
      expect(isTableColumnHidden(hidden, TableFields.started), isTrue);
    });
  });

  group('buildCollectionTableRows', () {
    Map<String, TrinaCell> cellsFor(CollectionItem item) =>
        buildCollectionTableRows(
          items: <CollectionItem>[item],
          selectedIds: const <int>{},
          anilistTitleLanguage: 'romaji',
          l: SEn(),
          tags: const <Tag>[],
          itemTags: const <int, List<int>>{},
        ).single.cells;

    test('exposes activity fields as sortable values', () {
      final Map<String, TrinaCell> cells = cellsFor(
        createTestCollectionItem(
          id: 1,
          mediaType: MediaType.game,
          game: createTestGame(id: 101, name: 'Alpha'),
          startedAt: DateTime(2024, 3, 5, 18, 30),
          completedAt: DateTime(2024, 11, 20),
          timeSpentMinutes: 88,
          rewatchCount: 2,
        ),
      );
      expect(cells[TableFields.started]?.value, '2024-03-05');
      expect(cells[TableFields.finished]?.value, '2024-11-20');
      expect(cells[TableFields.timeSpent]?.value, 88);
      expect(cells[TableFields.replays]?.value, 2);
    });

    test('falls back to empty values when nothing is tracked', () {
      final Map<String, TrinaCell> cells = cellsFor(
        createTestCollectionItem(
          id: 1,
          mediaType: MediaType.game,
          game: createTestGame(id: 101, name: 'Alpha'),
        ),
      );
      expect(cells[TableFields.started]?.value, '');
      expect(cells[TableFields.finished]?.value, '');
      expect(cells[TableFields.timeSpent]?.value, 0);
      expect(cells[TableFields.replays]?.value, 0);
    });
  });
}
