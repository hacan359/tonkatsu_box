import 'package:core/models/canvas_connection.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/widgets/color_picker_dialog.dart';
import '../../../../shared/widgets/segmented_pill.dart';
import '../../../../shared/utils/color_hex.dart';
import '../../../../shared/widgets/glass_dialog.dart';

/// Pops a map with keys `label`, `color`, `style`; `null` on cancel.
class EditConnectionDialog extends StatefulWidget {
  const EditConnectionDialog({
    this.initialLabel,
    this.initialColor,
    this.initialStyle,
    super.key,
  });

  final String? initialLabel;

  /// Initial color (hex).
  final String? initialColor;

  final ConnectionStyle? initialStyle;

  static Future<Map<String, dynamic>?> show(
    BuildContext context, {
    String? initialLabel,
    String? initialColor,
    ConnectionStyle? initialStyle,
  }) {
    return showGlassDialog<Map<String, dynamic>>(
      context: context,
      builder: (BuildContext context) {
        return EditConnectionDialog(
          initialLabel: initialLabel,
          initialColor: initialColor,
          initialStyle: initialStyle,
        );
      },
    );
  }

  @override
  State<EditConnectionDialog> createState() => _EditConnectionDialogState();
}

class _EditConnectionDialogState extends State<EditConnectionDialog> {
  late final TextEditingController _labelController;
  late String _selectedColor;
  late ConnectionStyle _selectedStyle;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController(text: widget.initialLabel ?? '');
    _selectedColor = widget.initialColor ?? '#666666';
    _selectedStyle = widget.initialStyle ?? ConnectionStyle.solid;
  }

  Color get _selectedColorValue => ColorHex.fromHex(_selectedColor);

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  void _submit() {
    final String label = _labelController.text.trim();

    Navigator.of(context).pop(<String, dynamic>{
      'label': label.isEmpty ? null : label,
      'color': _selectedColor,
      'style': _selectedStyle.value,
    });
  }

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    return GlassAlertDialog(
      scrollable: true,
      title: Text(l.canvasEditConnection),
      content: SizedBox(
        width: AppSpacing.dialogNarrowWidth,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TextField(
                controller: _labelController,
                decoration: InputDecoration(
                  labelText: l.linkLabelOptional,
                  border: const OutlineInputBorder(),
                  hintText: l.connectionLabelHint,
                ),
                autofocus: true,
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l.colorPickerTitle,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              InkWell(
                onTap: () async {
                  final Color? picked = await ColorPickerDialog.show(
                    context: context,
                    currentColor: _selectedColorValue,
                  );
                  if (picked == null) return;
                  setState(() => _selectedColor = ColorHex.toHex(picked));
                },
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: _selectedColorValue,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.textPrimary.withAlpha(40),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.ms),
                    Text(
                      _selectedColor,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(fontFamily: 'monospace'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l.connectionStyleLabel,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              SegmentedPill<ConnectionStyle>(
                options: <SegmentedPillOption<ConnectionStyle>>[
                  SegmentedPillOption<ConnectionStyle>(
                    value: ConnectionStyle.solid,
                    label: l.connectionStyleSolid,
                    icon: Icons.horizontal_rule,
                  ),
                  SegmentedPillOption<ConnectionStyle>(
                    value: ConnectionStyle.dashed,
                    label: l.connectionStyleDashed,
                    icon: Icons.more_horiz,
                  ),
                  SegmentedPillOption<ConnectionStyle>(
                    value: ConnectionStyle.arrow,
                    label: l.connectionStyleArrow,
                    icon: Icons.arrow_forward,
                  ),
                ],
                selected: _selectedStyle,
                onChanged: (ConnectionStyle s) =>
                    setState(() => _selectedStyle = s),
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l.save)),
      ],
    );
  }
}
