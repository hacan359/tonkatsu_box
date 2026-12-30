import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'keyboard_shortcuts.dart';
import '../widgets/glass_dialog.dart';
import '../widgets/glass_panel.dart';

/// The F1 legend: global navigation shortcuts plus the current screen's own.
class KeyboardShortcutsDialog extends StatelessWidget {
  const KeyboardShortcutsDialog({required this.screenGroups, super.key});

  /// Screen-specific groups; the global ones are prepended here.
  final List<ShortcutGroup> screenGroups;

  static void show(
    BuildContext context, {
    List<ShortcutGroup> screenGroups = const <ShortcutGroup>[],
  }) {
    showGlassDialog<void>(
      context: context,
      builder: (BuildContext context) =>
          KeyboardShortcutsDialog(screenGroups: screenGroups),
    );
  }

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    return GlassAlertDialog(
      title: Row(
        children: <Widget>[
          Icon(Icons.keyboard, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.sm),
          Text(l.shortcutsDialogTitle, style: AppTypography.h2),
        ],
      ),
      content: SizedBox(
        width: AppSpacing.dialogNarrowWidth,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildGroup(globalShortcutGroup(l)),
              for (final ShortcutGroup group in screenGroups) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                _buildGroup(group),
              ],
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.close),
        ),
      ],
    );
  }

  Widget _buildGroup(ShortcutGroup group) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          group.title,
          style: AppTypography.h3.copyWith(color: AppColors.brand),
        ),
        const SizedBox(height: AppSpacing.xs),
        for (final ShortcutEntry entry in group.entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
            child: Row(
              children: <Widget>[
                SizedBox(width: 180, child: _KeyBadge(keys: entry.keys)),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    entry.description,
                    style: AppTypography.bodySmall,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _KeyBadge extends StatelessWidget {
  const _KeyBadge({required this.keys});

  final String keys;

  @override
  Widget build(BuildContext context) {
    final List<String> parts = keys.split('+');
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        for (int i = 0; i < parts.length; i++) ...<Widget>[
          if (i > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
              child: Text(
                '+',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xxs,
            ),
            decoration: BoxDecoration(
              color: glassTileColor(),
              borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
              border: Border.all(color: AppColors.surfaceBorder),
            ),
            child: Text(
              parts[i],
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
