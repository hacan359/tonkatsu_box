import 'package:material_ui/material_ui.dart';

import '../../../../core/import/import_progress.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/theme/app_typography.dart';
import '../settings_group.dart';

const double _statIconSize = 16;
const double _statVerticalPadding = 2;

class ImportStatRow extends StatelessWidget {
  const ImportStatRow({
    required this.icon,
    required this.color,
    required this.text,
    super.key,
  });

  factory ImportStatRow.imported(String text) => ImportStatRow(
    icon: Icons.check_circle,
    color: AppColors.statusCompleted,
    text: text,
  );

  factory ImportStatRow.updated(String text) => ImportStatRow(
    icon: Icons.sync,
    color: AppColors.statusInProgress,
    text: text,
  );

  factory ImportStatRow.wishlisted(String text) => ImportStatRow(
    icon: Icons.bookmark_add,
    color: AppColors.brand,
    text: text,
  );

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: _statVerticalPadding),
      child: Row(
        children: <Widget>[
          Icon(icon, size: _statIconSize, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: AppTypography.body)),
        ],
      ),
    );
  }
}

/// The live progress card under an import form.
class ImportProgressGroup extends StatelessWidget {
  const ImportProgressGroup({
    required this.title,
    required this.progress,
    required this.stats,
    this.currentItemText,
    super.key,
  });

  final String title;
  final ImportProgress progress;
  final List<Widget> stats;

  /// The line naming the item in flight; null hides it.
  final String? currentItemText;

  @override
  Widget build(BuildContext context) {
    final String? itemText = currentItemText;
    // A rate-limit pause has a total but is not moving, so it spins instead.
    final bool determinate =
        progress.total > 0 && progress.retryWaitSeconds == null;

    return SettingsGroup(
      title: title,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LinearProgressIndicator(
                value: determinate ? progress.progress : null,
              ),
              if (progress.total > 0) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${progress.current} / ${progress.total}',
                  style: AppTypography.bodySmall,
                ),
              ],
              if (itemText != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  itemText,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              ...stats,
            ],
          ),
        ),
      ],
    );
  }
}
