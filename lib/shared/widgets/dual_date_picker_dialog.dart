import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_spacing.dart';
import 'glass_dialog.dart';

const String _isoPattern = 'yyyy-MM-dd';

/// Distinguishes "clear the date" from a picked date; a dismissed dialog
/// yields no result at all (null from the show function).
class DualDateResult {
  const DualDateResult.picked(DateTime this.date)
      : cleared = false,
        appliesToBoth = false;

  /// The same day is both the start and the completion date.
  const DualDateResult.pickedBoth(DateTime this.date)
      : cleared = false,
        appliesToBoth = true;

  const DualDateResult.cleared()
      : date = null,
        cleared = true,
        appliesToBoth = false;

  final DateTime? date;
  final bool cleared;
  final bool appliesToBoth;
}

Future<DateTime?> showDualDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  String? helpText,
}) async {
  final DualDateResult? result = await showDualDatePickerResult(
    context: context,
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
    helpText: helpText,
  );
  return result?.date;
}

/// [allowClear] adds a "No date" action so an already-set date can be erased;
/// [allowBoth] adds a "start and finish" action for a single-day activity.
Future<DualDateResult?> showDualDatePickerResult({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  String? helpText,
  bool allowClear = false,
  bool allowBoth = false,
}) {
  return showGlassDialog<DualDateResult>(
    context: context,
    builder: (BuildContext ctx) => DualDatePickerDialog(
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: helpText,
      allowClear: allowClear,
      allowBoth: allowBoth,
    ),
  );
}

class DualDatePickerDialog extends StatefulWidget {
  const DualDatePickerDialog({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    this.helpText,
    this.allowClear = false,
    this.allowBoth = false,
    super.key,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final String? helpText;
  final bool allowClear;
  final bool allowBoth;

  @override
  State<DualDatePickerDialog> createState() => _DualDatePickerDialogState();
}

class _DualDatePickerDialogState extends State<DualDatePickerDialog> {
  static const double _calendarWidth = 320;
  static const double _calendarHeight = 340;
  static const double _inputWidth = 220;
  // Exactly the side-by-side row plus the widest edge on both sides.
  static const double _maxWidth =
      _calendarWidth + AppSpacing.md + _inputWidth + 2 * AppSpacing.lg;

  late DateTime _selected;
  late final TextEditingController _controller;
  final DateFormat _isoFormat = DateFormat(_isoPattern);
  String? _errorKey;

  @override
  void initState() {
    super.initState();
    _selected = _clamp(widget.initialDate);
    _controller = TextEditingController(text: _isoFormat.format(_selected));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  DateTime _clamp(DateTime d) {
    if (d.isBefore(widget.firstDate)) return widget.firstDate;
    if (d.isAfter(widget.lastDate)) return widget.lastDate;
    return DateTime(d.year, d.month, d.day);
  }

  bool _inRange(DateTime d) =>
      !d.isBefore(widget.firstDate) && !d.isAfter(widget.lastDate);

  void _onCalendarChanged(DateTime date) {
    setState(() {
      _selected = date;
      _controller.text = _isoFormat.format(date);
      _errorKey = null;
    });
  }

  void _onTextChanged(String value) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() => _errorKey = 'empty');
      return;
    }
    try {
      final DateTime parsed = _isoFormat.parseStrict(trimmed);
      if (!_inRange(parsed)) {
        setState(() => _errorKey = 'range');
        return;
      }
      setState(() {
        _selected = parsed;
        _errorKey = null;
      });
    } on FormatException {
      setState(() => _errorKey = 'format');
    }
  }

  String? _resolveError(S l) {
    switch (_errorKey) {
      case 'empty':
        return l.dualDatePickerErrorEmpty;
      case 'format':
        return l.dualDatePickerErrorFormat;
      case 'range':
        return l.dualDatePickerErrorRange;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    final ThemeData theme = Theme.of(context);
    final String? errorText = _resolveError(l);

    final Widget calendar = SizedBox(
      width: _calendarWidth,
      height: _calendarHeight,
      child: CalendarDatePicker(
        initialDate: _selected,
        firstDate: widget.firstDate,
        lastDate: widget.lastDate,
        onDateChanged: _onCalendarChanged,
      ),
    );

    final Widget textInput = TextField(
      controller: _controller,
      keyboardType: TextInputType.datetime,
      decoration: InputDecoration(
        labelText: l.date,
        hintText: _isoPattern,
        errorText: errorText,
      ),
      onChanged: _onTextChanged,
    );

    // Side by side only when the calendar and the input column both fit; a
    // phone or a narrow window stacks them.
    const double sideBySideMinWidth =
        _calendarWidth + AppSpacing.md + _inputWidth;
    final Widget body = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth < sideBySideMinWidth) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              textInput,
              const SizedBox(height: AppSpacing.sm),
              calendar,
            ],
          );
        }
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            calendar,
            const SizedBox(width: AppSpacing.md),
            SizedBox(width: _inputWidth, child: textInput),
          ],
        );
      },
    );

    // Sized by its content, not a fixed box: a fixed height left the
    // calendar three weeks of room once the actions wrapped on a phone.
    return GlassDialogFrame(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(dialogEdge(context)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (widget.helpText != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Text(
                    widget.helpText!,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              body,
              const SizedBox(height: AppSpacing.sm),
              // Wrap, not Row: three left actions plus two right ones do not
              // fit a phone-width dialog on one line.
              Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.sm,
                children: <Widget>[
                  if (widget.allowClear)
                    TextButton(
                      onPressed: () => Navigator.of(context)
                          .pop(const DualDateResult.cleared()),
                      child: Text(l.dualDatePickerNoDate),
                    ),
                  if (widget.allowBoth)
                    TextButton(
                      onPressed: _errorKey == null
                          ? () => Navigator.of(context)
                              .pop(DualDateResult.pickedBoth(_selected))
                          : null,
                      child: Text(l.dualDatePickerBothDates),
                    ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l.cancel),
                  ),
                  TextButton(
                    onPressed: _errorKey == null
                        ? () => Navigator.of(context)
                            .pop(DualDateResult.picked(_selected))
                        : null,
                    child: Text(l.confirm),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
