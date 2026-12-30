import 'package:core/models/tag.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/theme/app_colors.dart';
import '../../../../../shared/theme/app_spacing.dart';
import '../../../../../shared/theme/app_typography.dart';
import '../../../../../shared/utils/readable_color.dart';
import '../../../../../shared/widgets/glass_panel.dart';

/// Chips of the item's tags; tapping the cell opens the multi-select picker.
class TagCell extends StatelessWidget {
  const TagCell({this.tags = const <Tag>[], this.onEditTags, super.key});

  /// The item's tags in display order.
  final List<Tag> tags;

  /// Opens the tag picker for this item.
  final VoidCallback? onEditTags;

  /// How many chips fit before collapsing into "+N".
  static const int _maxChips = 2;

  @override
  Widget build(BuildContext context) {
    final List<Widget> chips = <Widget>[
      for (final Tag tag in tags.take(_maxChips)) _buildTagChip(tag),
      if (tags.length > _maxChips) _buildMoreChip(tags.length - _maxChips),
    ];
    final Widget content = chips.isEmpty
        ? const SizedBox.shrink()
        : Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs / 2,
              children: chips,
            ),
          );

    if (onEditTags == null) return content;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onEditTags,
      child: MouseRegion(cursor: SystemMouseCursors.click, child: content),
    );
  }

  Widget _buildTagChip(Tag t) {
    final Color chipColor = t.color != null
        ? Color(t.color!)
        : AppColors.textSecondary;
    final Color fill = glassChipColor(tint: chipColor, tintAlpha: 80);
    final Color labelColor = readableOn(
      t.textColor != null ? Color(t.textColor!) : chipColor,
      fill,
    );
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: chipColor.withAlpha(110)),
      ),
      child: Text(
        t.name,
        style: AppTypography.caption.copyWith(
          color: labelColor,
          fontSize: AppTypography.microSize,
          fontWeight: FontWeight.w600,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildMoreChip(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: glassChipColor(),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.textTertiary.withAlpha(110)),
      ),
      child: Text(
        '+$count',
        style: AppTypography.caption.copyWith(
          color: AppColors.textSecondary,
          fontSize: AppTypography.microSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
