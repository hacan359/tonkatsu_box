import 'package:core/models/mood_grid.dart';
import 'package:test/test.dart';

void main() {
  group('MoodGrid', () {
    final DateTime createdAt = DateTime.fromMillisecondsSinceEpoch(
      1_700_000_000 * 1000,
    );
    final DateTime updatedAt = DateTime.fromMillisecondsSinceEpoch(
      1_700_000_500 * 1000,
    );

    test('should round-trip through toDb / fromDb', () {
      final MoodGrid grid = MoodGrid(
        id: 7,
        name: 'My Grid',
        rows: 3,
        cols: 4,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      final MoodGrid restored = MoodGrid.fromDb(grid.toDb());
      expect(restored.id, 7);
      expect(restored.name, 'My Grid');
      expect(restored.rows, 3);
      expect(restored.cols, 4);
      expect(restored.createdAt, createdAt);
      expect(restored.updatedAt, updatedAt);
    });

    test('should round-trip through toExport / fromExport', () {
      final MoodGrid grid = MoodGrid(
        id: 7,
        name: 'My Grid',
        rows: 2,
        cols: 2,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      final MoodGrid restored = MoodGrid.fromExport(grid.toExport());
      expect(restored.name, grid.name);
      expect(restored.rows, grid.rows);
      expect(restored.cols, grid.cols);
      expect(restored.createdAt, grid.createdAt);
      expect(restored.updatedAt, grid.updatedAt);
    });

    test('cellCount returns rows * cols', () {
      final MoodGrid grid = MoodGrid(
        id: 1,
        name: '',
        rows: 4,
        cols: 5,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
      expect(grid.cellCount, 20);
    });

    test('copyWith replaces only listed fields', () {
      final MoodGrid grid = MoodGrid(
        id: 1,
        name: 'a',
        rows: 1,
        cols: 1,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
      final MoodGrid copy = grid.copyWith(name: 'b', cols: 5);
      expect(copy.id, 1);
      expect(copy.name, 'b');
      expect(copy.cols, 5);
      expect(copy.rows, 1);
    });

    test('round-trips captionTemplate through toDb / fromDb', () {
      final MoodGrid grid = MoodGrid(
        id: 1,
        name: 'Captioned',
        rows: 1,
        cols: 1,
        captionTemplate: '{{name}} ({{year}})',
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
      final MoodGrid restored = MoodGrid.fromDb(grid.toDb());
      expect(restored.captionTemplate, '{{name}} ({{year}})');
    });

    test('round-trips captionTemplate through toExport / fromExport', () {
      final MoodGrid grid = MoodGrid(
        id: 1,
        name: 'Captioned',
        rows: 1,
        cols: 1,
        captionTemplate: '{{name}}',
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
      final MoodGrid restored = MoodGrid.fromExport(grid.toExport());
      expect(restored.captionTemplate, '{{name}}');
    });

    test('copyWith updates captionTemplate', () {
      final MoodGrid grid = MoodGrid(
        id: 1,
        name: 'a',
        rows: 1,
        cols: 1,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
      final MoodGrid withTemplate =
          grid.copyWith(captionTemplate: '{{name}}');
      expect(withTemplate.captionTemplate, '{{name}}');
    });

    test('copyWith clearCaptionTemplate resets to null', () {
      final MoodGrid grid = MoodGrid(
        id: 1,
        name: 'a',
        rows: 1,
        cols: 1,
        captionTemplate: '{{name}}',
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
      final MoodGrid cleared = grid.copyWith(clearCaptionTemplate: true);
      expect(cleared.captionTemplate, isNull);
    });

    test('round-trips cellLabelTemplate through toDb / fromDb', () {
      final MoodGrid grid = MoodGrid(
        id: 1,
        name: 'Labelled',
        rows: 1,
        cols: 1,
        cellLabelTemplate: '{{name}} — {{rating}}',
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
      final MoodGrid restored = MoodGrid.fromDb(grid.toDb());
      expect(restored.cellLabelTemplate, '{{name}} — {{rating}}');
    });

    test('round-trips cellLabelTemplate through toExport / fromExport', () {
      final MoodGrid grid = MoodGrid(
        id: 1,
        name: 'Labelled',
        rows: 1,
        cols: 1,
        cellLabelTemplate: '{{name}}',
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
      final MoodGrid restored = MoodGrid.fromExport(grid.toExport());
      expect(restored.cellLabelTemplate, '{{name}}');
    });

    test('copyWith updates and clears cellLabelTemplate independently', () {
      final MoodGrid grid = MoodGrid(
        id: 1,
        name: 'a',
        rows: 1,
        cols: 1,
        captionTemplate: '{{year}}',
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
      final MoodGrid withTemplate =
          grid.copyWith(cellLabelTemplate: '{{name}}');
      expect(withTemplate.cellLabelTemplate, '{{name}}');
      expect(withTemplate.captionTemplate, '{{year}}');

      final MoodGrid cleared =
          withTemplate.copyWith(clearCellLabelTemplate: true);
      expect(cleared.cellLabelTemplate, isNull);
      expect(cleared.captionTemplate, '{{year}}');
    });

    test('round-trips cellWidth through toDb / fromDb', () {
      final MoodGrid grid = MoodGrid(
        id: 1,
        name: 'Wide',
        rows: 1,
        cols: 1,
        cellWidth: 200,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
      expect(MoodGrid.fromDb(grid.toDb()).cellWidth, 200);
    });

    test('round-trips cellWidth through toExport / fromExport', () {
      final MoodGrid grid = MoodGrid(
        id: 1,
        name: 'Wide',
        rows: 1,
        cols: 1,
        cellWidth: 200,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
      expect(MoodGrid.fromExport(grid.toExport()).cellWidth, 200);
    });

    test('fromExport falls back to the default width', () {
      final MoodGrid restored = MoodGrid.fromExport(<String, dynamic>{
        'name': 'Old backup',
        'rows': 1,
        'cols': 1,
      });
      expect(restored.cellWidth, kDefaultMoodGridCellWidth);
    });

    test('copyWith updates cellWidth and keeps it otherwise', () {
      final MoodGrid grid = MoodGrid(
        id: 1,
        name: 'a',
        rows: 1,
        cols: 1,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
      final MoodGrid wide = grid.copyWith(cellWidth: 200);
      expect(wide.cellWidth, 200);
      expect(wide.copyWith(name: 'b').cellWidth, 200);
    });

    test('equality is based on id', () {
      final MoodGrid a = MoodGrid(
        id: 1,
        name: 'a',
        rows: 1,
        cols: 1,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
      final MoodGrid b = MoodGrid(
        id: 1,
        name: 'different name',
        rows: 9,
        cols: 9,
        createdAt: updatedAt,
        updatedAt: updatedAt,
      );
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });
  });
}
