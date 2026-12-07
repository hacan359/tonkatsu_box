import 'package:core/models/calendar_recurrence.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/widgets/dual_date_picker_dialog.dart';
import '../../../shared/widgets/segmented_pill.dart';
import '../../../shared/constants/calendar_recurrence_ui.dart';
import '../../../shared/widgets/glass_dialog.dart';

/// Result of [showAddToCalendarDialog].
class AddToCalendarResult {
  const AddToCalendarResult(this.date, this.recurrence);

  final DateTime date;
  final CalendarRecurrence recurrence;
}

/// Google-Calendar-style add dialog: pick a date and a repeat option. Returns
/// null if cancelled. [initialDate] pre-selects the item's future release date.
Future<AddToCalendarResult?> showAddToCalendarDialog(
  BuildContext context, {
  required DateTime initialDate,
}) {
  return showGlassDialog<AddToCalendarResult>(
    context: context,
    builder: (BuildContext context) =>
        _AddToCalendarDialog(initialDate: initialDate),
  );
}

class _AddToCalendarDialog extends StatefulWidget {
  const _AddToCalendarDialog({required this.initialDate});

  final DateTime initialDate;

  @override
  State<_AddToCalendarDialog> createState() => _AddToCalendarDialogState();
}

class _AddToCalendarDialogState extends State<_AddToCalendarDialog> {
  late DateTime _date = widget.initialDate;
  CalendarRecurrence _recurrence = CalendarRecurrence.once;

  Future<void> _pickDate() async {
    final DateTime? picked = await showDualDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(_date.year + 10),
    );
    if (picked != null) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    return GlassAlertDialog(
      title: Text(l.calendarAdd),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: Text(l.date),
            subtitle: Text(
              MaterialLocalizations.of(context).formatMediumDate(_date),
            ),
            trailing: TextButton(
              onPressed: _pickDate,
              child: Text(MaterialLocalizations.of(context).dateInputLabel),
            ),
            onTap: _pickDate,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(l.calendarRepeat),
          const SizedBox(height: AppSpacing.xs),
          SegmentedPill<CalendarRecurrence>(
            options: <SegmentedPillOption<CalendarRecurrence>>[
              for (final CalendarRecurrence r in CalendarRecurrence.values)
                SegmentedPillOption<CalendarRecurrence>(
                  value: r,
                  label: r.localizedLabel(l),
                ),
            ],
            selected: _recurrence,
            onChanged: (CalendarRecurrence r) =>
                setState(() => _recurrence = r),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(
            context,
          ).pop(AddToCalendarResult(_date, _recurrence)),
          child: Text(l.add),
        ),
      ],
    );
  }
}
