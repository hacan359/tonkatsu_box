import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'glass_dialog.dart';

/// One sort mode in [ListSortDialog], with the label of each direction.
class ListSortOption<T> {
  const ListSortOption({
    required this.value,
    required this.label,
    required this.ascending,
    required this.descending,
  });

  final T value;
  final String label;
  final String ascending;
  final String descending;
}

/// Sort mode and direction picked in [ListSortDialog].
class ListSortChoice<T> {
  const ListSortChoice(this.mode, this.descending);

  final T mode;
  final bool descending;
}

/// Picks a list's sort mode and direction in one dialog, applied only when
/// the user confirms.
class ListSortDialog<T> extends StatefulWidget {
  const ListSortDialog({
    required this.options,
    required this.initialMode,
    required this.initialDescending,
    super.key,
  });

  final List<ListSortOption<T>> options;
  final T initialMode;
  final bool initialDescending;

  static Future<ListSortChoice<T>?> show<T>(
    BuildContext context, {
    required List<ListSortOption<T>> options,
    required T initialMode,
    required bool initialDescending,
  }) {
    return showGlassDialog<ListSortChoice<T>>(
      context: context,
      builder: (BuildContext context) => ListSortDialog<T>(
        options: options,
        initialMode: initialMode,
        initialDescending: initialDescending,
      ),
    );
  }

  @override
  State<ListSortDialog<T>> createState() => _ListSortDialogState<T>();
}

class _ListSortDialogState<T> extends State<ListSortDialog<T>> {
  late T _mode = widget.initialMode;
  late bool _descending = widget.initialDescending;

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    final ListSortOption<T> current = widget.options.firstWhere(
      (ListSortOption<T> o) => o.value == _mode,
      orElse: () => widget.options.first,
    );
    return GlassAlertDialog(
      title: Text(l.sort),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          RadioGroup<T>(
            groupValue: _mode,
            onChanged: (T? value) {
              if (value != null) setState(() => _mode = value);
            },
            child: Column(
              children: <Widget>[
                for (final ListSortOption<T> option in widget.options)
                  RadioListTile<T>(
                    title: Text(option.label),
                    value: option.value,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
              ],
            ),
          ),
          const Divider(),
          RadioGroup<bool>(
            groupValue: _descending,
            onChanged: (bool? value) {
              if (value != null) setState(() => _descending = value);
            },
            child: Column(
              children: <Widget>[
                RadioListTile<bool>(
                  title: Text(current.ascending),
                  value: false,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                ),
                RadioListTile<bool>(
                  title: Text(current.descending),
                  value: true,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(context).pop(ListSortChoice<T>(_mode, _descending)),
          child: Text(l.apply),
        ),
      ],
    );
  }
}
