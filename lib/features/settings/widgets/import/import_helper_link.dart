import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/theme/app_typography.dart';

const double _verticalPadding = 2;

class ImportHelperLink extends StatelessWidget {
  const ImportHelperLink({required this.text, required this.url, super.key});

  final String text;
  final String url;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () =>
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: _verticalPadding),
        child: Text(
          text,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.brand,
            decoration: TextDecoration.underline,
            decorationColor: AppColors.brand,
          ),
        ),
      ),
    );
  }
}
