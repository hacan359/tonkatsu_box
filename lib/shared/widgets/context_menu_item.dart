import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

const double _itemHeight = 40;
const double _iconSize = 20;

/// The one row every action menu is built from, so a long press and a right
/// click look the same on every screen; [color] marks a destructive action.
PopupMenuItem<T> contextMenuItem<T>({
  required T value,
  required IconData icon,
  required String label,
  Color? color,
}) {
  return PopupMenuItem<T>(
    value: value,
    height: _itemHeight,
    child: Row(
      children: <Widget>[
        Icon(icon, size: _iconSize, color: color ?? AppColors.textSecondary),
        const SizedBox(width: AppSpacing.ms),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppTypography.h3Size,
              color: color ?? AppColors.textPrimary,
            ),
          ),
        ),
      ],
    ),
  );
}
