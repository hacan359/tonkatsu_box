import 'package:material_ui/material_ui.dart';

import '../../../../shared/theme/app_spacing.dart';
import '../settings_group.dart';
import 'import_start_button.dart';

/// The frame every inline-progress import screen shares: an optional notice,
/// the form group ending in the start button, then the progress card.
class ImportSourceScaffold extends StatelessWidget {
  const ImportSourceScaffold({
    required this.title,
    required this.fields,
    required this.startLabel,
    required this.onStart,
    this.subtitle,
    this.notice,
    this.progress,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? notice;
  final List<Widget> fields;
  final String startLabel;

  /// Null disables the start button.
  final VoidCallback? onStart;

  /// Null until the run reports its first progress.
  final Widget? progress;

  @override
  Widget build(BuildContext context) {
    final Widget? noticeWidget = notice;
    final Widget? progressWidget = progress;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (noticeWidget != null) ...<Widget>[
          noticeWidget,
          const SizedBox(height: AppSpacing.md),
        ],
        SettingsGroup(
          title: title,
          subtitle: subtitle,
          children: <Widget>[
            ...fields,
            ImportStartButton(label: startLabel, onPressed: onStart),
          ],
        ),
        if (progressWidget != null) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          progressWidget,
        ],
      ],
    );
  }
}
