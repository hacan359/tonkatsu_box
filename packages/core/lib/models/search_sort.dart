import 'model_annotations.dart';

part 'search_sort.model.g.dart';

enum SearchSortField {
  /// Best match for the query.
  relevance,

  /// By release date.
  date,

  /// By rating.
  rating,
}

enum SearchSortOrder {
  ascending,
  descending,
}

/// Search result sort settings.
@generateCopyWith
class SearchSort with _$SearchSortCopyWith {
  const SearchSort({
    this.field = SearchSortField.relevance,
    this.order = SearchSortOrder.descending,
  });

  final SearchSortField field;

  final SearchSortOrder order;

  /// Default: relevance, descending.
  static const SearchSort defaultSort = SearchSort();

  bool get isDefault => field == SearchSortField.relevance;

  SearchSort toggleOrder() {
    return copyWith(
      order: order == SearchSortOrder.ascending
          ? SearchSortOrder.descending
          : SearchSortOrder.ascending,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchSort &&
        other.field == field &&
        other.order == order;
  }

  @override
  int get hashCode => Object.hash(field, order);

  @override
  String toString() => 'SearchSort($field, $order)';
}
