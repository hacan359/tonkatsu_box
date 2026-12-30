import 'package:material_ui/material_ui.dart';

import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_typography.dart';

class StepIndicator extends StatelessWidget {
  const StepIndicator({
    required this.number,
    required this.label,
    required this.isActive,
    required this.isDone,
    this.onTap,
    this.showLabel = true,
    super.key,
  });

  /// 1-based position in the wizard.
  final int number;

  final String label;

  final bool isActive;

  final bool isDone;

  final VoidCallback? onTap;

  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final Color circleColor = isDone
        ? AppColors.success
        : isActive
            ? AppColors.brand
            : AppColors.surfaceBorder;

    final Color textColor = isDone
        ? AppColors.success
        : isActive
            ? AppColors.brand
            : AppColors.textTertiary;

    final Color bgColor = isActive
        ? AppColors.brand.withAlpha(25)
        : isDone
            ? AppColors.success.withAlpha(15)
            : Colors.transparent;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _buildCircle(circleColor),
            if (showLabel) ...<Widget>[
              const SizedBox(width: AppSpacing.xs),
              Text(
                label,
                style: TextStyle(
                  fontSize: AppTypography.captionSize,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCircle(Color color) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: isDone
          ? Icon(Icons.check, size: 13, color: AppColors.onBrand)
          : Text(
              '$number',
              style: TextStyle(
                fontSize: AppTypography.captionSize,
                fontWeight: FontWeight.w700,
                color: AppColors.onBrand,
              ),
            ),
    );
  }
}
