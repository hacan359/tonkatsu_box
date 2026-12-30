import 'package:core/models/profile.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/color_picker_dialog.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/utils/color_hex.dart';
import '../../../shared/widgets/glass_dialog.dart';

sealed class EditProfileResult {
  const EditProfileResult();
}

class ProfileUpdated extends EditProfileResult {
  const ProfileUpdated({required this.name, required this.color});

  final String name;

  final String color;
}

class ProfileDeleteRequested extends EditProfileResult {
  const ProfileDeleteRequested();
}

class EditProfileDialog extends StatefulWidget {
  const EditProfileDialog({
    required this.profile,
    required this.canDelete,
    super.key,
  });

  final Profile profile;

  // false for the last remaining profile.
  final bool canDelete;

  static Future<EditProfileResult?> show(
    BuildContext context, {
    required Profile profile,
    required bool canDelete,
  }) {
    return showGlassDialog<EditProfileResult>(
      context: context,
      builder: (BuildContext context) =>
          EditProfileDialog(profile: profile, canDelete: canDelete),
    );
  }

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  late final TextEditingController _nameController;
  late String _selectedColor;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _selectedColor = widget.profile.color;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool get _isValid => _nameController.text.trim().isNotEmpty;

  Future<void> _confirmDelete() async {
    final S l = S.of(context);
    final bool confirmed = await ConfirmDialog.show(
      context,
      title: l.deleteProfile,
      message: l.deleteProfileConfirm(widget.profile.name),
      confirmLabel: l.delete,
    );

    if (confirmed && mounted) {
      Navigator.of(context).pop(const ProfileDeleteRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);

    return GlassAlertDialog(
      scrollable: true,
      title: Text(l.editProfile),
      content: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppSpacing.dialogNarrowWidth,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(l.profileName, style: AppTypography.body),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _nameController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l.profileName,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            Text(l.colorPickerTitle, style: AppTypography.body),
            const SizedBox(height: AppSpacing.sm),
            InkWell(
              onTap: () async {
                final Color? picked = await ColorPickerDialog.show(
                  context: context,
                  currentColor: ColorHex.fromHex(_selectedColor),
                );
                if (picked == null) return;
                setState(() => _selectedColor = ColorHex.toHex(picked));
              },
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: ColorHex.fromHex(_selectedColor),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.textPrimary.withAlpha(40),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      l.colorPickerTitle,
                      style: AppTypography.body.copyWith(
                        color: AppColors.brand,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (widget.canDelete) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _confirmDelete,
                  icon: Icon(Icons.delete_outline, color: AppColors.error),
                  label: Text(
                    l.deleteProfile,
                    style: TextStyle(color: AppColors.error),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.error),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: _isValid
              ? () => Navigator.of(context).pop(
                  ProfileUpdated(
                    name: _nameController.text.trim(),
                    color: _selectedColor,
                  ),
                )
              : null,
          child: Text(l.save),
        ),
      ],
    );
  }
}
