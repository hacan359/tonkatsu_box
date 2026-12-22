import 'package:core/models/canvas_item.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/utils/url_launch.dart';
import '../../../shared/theme/app_spacing.dart';

/// Data lives in CanvasItem.data: {url: String, label: String}.
class CanvasLinkItem extends StatelessWidget {
  const CanvasLinkItem({required this.item, super.key});

  final CanvasItem item;

  Future<void> _openUrl() async {
    final String? url = item.data?['url'] as String?;
    if (url == null || url.isEmpty) return;
    await launchExternalUrl(url);
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic>? data = item.data;
    final String label = data?['label'] as String? ??
        data?['url'] as String? ??
        'Link';
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return GestureDetector(
      onDoubleTap: _openUrl,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.ms),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.link,
                size: 20,
                color: colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.primary,
                    decoration: TextDecoration.underline,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
