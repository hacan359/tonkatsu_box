import 'package:material_ui/material_ui.dart';

import '../../../shared/constants/platform_features.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/glass_panel.dart';

class SettingsGroup extends StatelessWidget {
  const SettingsGroup({
    required this.children,
    this.title,
    this.subtitle,
    this.titleIcon,
    this.titleIconColor,
    super.key,
  });

  final String? title;

  final String? subtitle;

  final IconData? titleIcon;

  final Color? titleIconColor;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final bool compact = isCompactScreen(context);
    final double headerSize = compact ? 10.5 : 12;
    final double subtitleSize = compact ? 10.5 : 12;
    final double iconSize = compact ? 12 : 14;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.md,
              bottom: AppSpacing.xs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    if (titleIcon != null) ...<Widget>[
                      Icon(
                        titleIcon,
                        size: iconSize,
                        color: titleIconColor ?? AppColors.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                    Flexible(
                      child: Text(
                        title!.toUpperCase(),
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: headerSize,
                          color: titleIconColor ?? AppColors.textSecondary,
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    subtitle!,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: subtitleSize,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ],
            ),
          ),
        Container(
          decoration: glassTileDecoration(radius: AppSpacing.radiusSm),
          clipBehavior: Clip.antiAlias,
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int i = 0; i < children.length; i++) ...<Widget>[
                  if (i > 0)
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.surfaceBorder,
                      indent: AppSpacing.md,
                    ),
                  children[i],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
