import 'package:core/models/board_list_sort_mode.dart';
import 'package:test/test.dart';

void main() {
  group('BoardListSortMode', () {
    group('fromString', () {
      test('should round-trip every stored value', () {
        for (final BoardListSortMode mode in BoardListSortMode.values) {
          expect(BoardListSortMode.fromString(mode.value), mode);
        }
      });

      test('should fall back to the creation date for an unknown value', () {
        expect(
          BoardListSortMode.fromString('nope'),
          BoardListSortMode.createdDate,
        );
      });
    });
  });
}
