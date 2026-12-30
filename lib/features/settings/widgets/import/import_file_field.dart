import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/theme/app_typography.dart';

const double _pickedIconSize = 20;

/// The picked file with a "change" action, or the button that picks one.
class ImportFileField extends StatelessWidget {
  const ImportFileField({
    required this.fileName,
    required this.pickLabel,
    required this.onPick,
    this.error,
    super.key,
  });

  /// Null while nothing is picked.
  final String? fileName;
  final String pickLabel;
  final VoidCallback onPick;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final String? name = fileName;
    final String? errorText = error;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: name != null
          ? Row(
              children: <Widget>[
                Icon(
                  Icons.check_circle,
                  color: AppColors.statusCompleted,
                  size: _pickedIconSize,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    name,
                    style: AppTypography.body,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton(
                  onPressed: onPick,
                  child: Text(S.of(context).change),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OutlinedButton.icon(
                  onPressed: onPick,
                  icon: const Icon(Icons.folder_open),
                  label: Text(pickLabel),
                ),
                if (errorText != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    errorText,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.statusDropped,
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
