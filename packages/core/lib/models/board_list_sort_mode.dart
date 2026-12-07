/// Sort mode for the tier list / mood grid list.
enum BoardListSortMode {
  createdDate('created_date'),
  alphabetical('alphabetical'),
  type('type');

  const BoardListSortMode(this.value);

  /// Stored value for SharedPreferences.
  final String value;

  /// Returns [createdDate] for unknown stored values.
  static BoardListSortMode fromString(String value) {
    for (final BoardListSortMode mode in BoardListSortMode.values) {
      if (mode.value == value) return mode;
    }
    return BoardListSortMode.createdDate;
  }
}
