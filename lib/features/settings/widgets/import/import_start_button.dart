import 'package:material_ui/material_ui.dart';

import '../../../../shared/theme/app_spacing.dart';

class ImportStartButton extends StatelessWidget {
  const ImportStartButton({
    required this.label,
    required this.onPressed,
    this.icon = Icons.download,
    super.key,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
      ),
    );
  }
}
