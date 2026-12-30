import 'package:core/models/collection.dart';
import 'package:core/models/media_type.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repositories/collection_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/utils/menu_position.dart';
import '../providers/collections_provider.dart';
import '../providers/rich_collections_provider.dart';
import 'media_type_dots.dart';
import '../../../shared/theme/app_spacing.dart';

class CollectionListTile extends ConsumerWidget {
  const CollectionListTile({
    required this.collection,
    this.onTap,
    this.onLongPress,
    this.onSecondaryTap,
    super.key,
  });

  final Collection collection;

  final VoidCallback? onTap;

  final void Function(Offset globalPosition)? onLongPress;

  /// Called with the tap position in global coordinates (for showMenu).
  final void Function(Offset globalPosition)? onSecondaryTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final void Function(Offset globalPosition)? onLongPress =
        this.onLongPress;
    final AsyncValue<CollectionStats> statsAsync = ref.watch(
      collectionStatsProvider(collection.id),
    );
    final bool richEnabled = ref.watch(richCollectionsEnabledProvider);
    final bool showDescription =
        richEnabled &&
        collection.description != null &&
        collection.description!.isNotEmpty;
    final List<MediaType> mediaTypes =
        statsAsync.valueOrNull?.presentMediaTypes ?? const <MediaType>[];

    final Widget subtitle = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        statsAsync.when(
          data: (CollectionStats s) => Text(
            S
                .of(context)
                .collectionTileStats(s.total, s.completionPercentFormatted),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          // An empty line of the stats style: the tile keeps its height.
          loading: () => Text('', style: AppTypography.bodySmall),
          error: (Object error, StackTrace stack) => Text(
            S.of(context).collectionTileError,
            style: AppTypography.caption.copyWith(color: AppColors.error),
          ),
        ),
        if (showDescription)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xxs),
            child: Text(
              collection.description!,
              style: AppTypography.caption.copyWith(
                color: AppColors.textTertiary,
                fontStyle: FontStyle.italic,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );

    return GestureDetector(
      onSecondaryTapUp: onSecondaryTap != null
          ? (TapUpDetails details) => onSecondaryTap!(details.globalPosition)
          : null,
      child: ListTile(
        leading: Icon(
          collection.isHidden
              ? Icons.visibility_off_outlined
              : Icons.folder_rounded,
          color: AppColors.textSecondary,
        ),
        title: Text(
          collection.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.h3,
        ),
        subtitle: subtitle,
        trailing: mediaTypes.isEmpty
            ? null
            : MediaTypeDots(types: mediaTypes, dotSize: 22),
        onTap: onTap,
        onLongPress: onLongPress != null
            ? () => onLongPress(centerOf(context))
            : null,
      ),
    );
  }
}

class UncategorizedListTile extends StatelessWidget {
  const UncategorizedListTile({required this.count, this.onTap, super.key});

  final int count;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);

    return ListTile(
      isThreeLine: true,
      leading: Icon(Icons.inbox_rounded, color: AppColors.brand),
      title: Text(
        l.collectionsUncategorized,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.h3,
      ),
      subtitle: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l.collectionsUncategorizedItems(count),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xxs),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.error,
                  size: 16,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    l.uncategorizedDeprecationBadge,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}
