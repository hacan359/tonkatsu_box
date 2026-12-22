import 'package:core/models/wishlist_item.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/constants/media_type_theme.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/widgets/mini_markdown_text.dart';
import '../../../shared/constants/media_type_ui.dart';
import '../../../shared/constants/platform_features.dart';
import '../../../shared/utils/menu_position.dart';
import '../../../shared/widgets/context_menu_item.dart';

enum _TileAction { search, edit, resolve, delete }

/// Single wishlist item row with a right-click / long-press context menu.
class WishlistTile extends StatelessWidget {
  const WishlistTile({
    required this.item,
    required this.onTap,
    required this.onResolve,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final WishlistItem item;
  final VoidCallback onTap;
  final VoidCallback onResolve;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: item.isResolved ? 0.5 : 1.0,
      child: GestureDetector(
        onSecondaryTapUp: (TapUpDetails details) =>
            _showContextMenu(context, details.globalPosition),
        child: ListTile(
          leading: _buildLeadingIcon(),
          title: Text(
            item.text,
            style: item.isResolved
                ? const TextStyle(decoration: TextDecoration.lineThrough)
                : null,
          ),
          subtitle: _buildSubtitle(context),
          trailing: _buildActions(context),
          onLongPress: () => _showContextMenu(
            context,
            centerOf(context),
          ),
          onTap: onTap,
        ),
      ),
    );
  }

  Future<void> _showContextMenu(
    BuildContext context,
    Offset position,
  ) async {
    final S l = S.of(context);
    final _TileAction? picked = await showMenu<_TileAction>(
      context: context,
      position: menuRectAt(context, position),
      items: <PopupMenuEntry<_TileAction>>[
        contextMenuItem<_TileAction>(
          value: _TileAction.search,
          icon: Icons.search,
          label: l.search,
        ),
        contextMenuItem<_TileAction>(
          value: _TileAction.edit,
          icon: Icons.edit,
          label: l.edit,
        ),
        contextMenuItem<_TileAction>(
          value: _TileAction.resolve,
          icon: item.isResolved ? Icons.undo : Icons.check_circle_outline,
          label: item.isResolved ? l.wishlistUnresolve : l.wishlistMarkResolved,
        ),
        const PopupMenuDivider(),
        contextMenuItem<_TileAction>(
          value: _TileAction.delete,
          icon: Icons.delete,
          label: l.delete,
          color: AppColors.error,
        ),
      ],
    );

    if (picked == null) return;
    switch (picked) {
      case _TileAction.search:
        onTap();
      case _TileAction.edit:
        onEdit();
      case _TileAction.resolve:
        onResolve();
      case _TileAction.delete:
        onDelete();
    }
  }

  /// Mirrors the context menu so the item is manageable without it; the row
  /// tap already runs the search, so that is not repeated here.
  Widget _buildActions(BuildContext context) {
    final S l = S.of(context);
    // Three buttons leave a phone's title a word per line; the menu holds
    // the same actions.
    if (isCompactScreen(context)) {
      return Builder(
        builder: (BuildContext buttonContext) => IconButton(
          icon: const Icon(Icons.more_vert),
          tooltip: l.showMore,
          iconSize: 20,
          onPressed: () => _showContextMenu(
            buttonContext,
            centerOf(buttonContext),
          ),
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        IconButton(
          icon: Icon(item.isResolved ? Icons.undo : Icons.check_circle_outline),
          tooltip:
              item.isResolved ? l.wishlistUnresolve : l.wishlistMarkResolved,
          iconSize: 20,
          onPressed: onResolve,
        ),
        IconButton(
          icon: const Icon(Icons.edit),
          tooltip: l.edit,
          iconSize: 20,
          onPressed: onEdit,
        ),
        IconButton(
          icon: Icon(Icons.delete, color: AppColors.error),
          tooltip: l.delete,
          iconSize: 20,
          onPressed: onDelete,
        ),
      ],
    );
  }

  Widget _buildLeadingIcon() {
    if (item.mediaTypeHint != null) {
      return Icon(
        MediaTypeTheme.iconFor(item.mediaTypeHint!),
        color: MediaTypeTheme.colorFor(item.mediaTypeHint!),
      );
    }
    return Icon(Icons.bookmark_border, color: AppColors.textTertiary);
  }

  Widget? _buildSubtitle(BuildContext context) {
    final List<String> parts = <String>[];
    if (item.hasNote) {
      parts.add(item.note!);
    }
    if (item.mediaTypeHint != null && !item.hasNote) {
      parts.add(item.mediaTypeHint!.localizedLabel(S.of(context)));
    }

    if (parts.isEmpty) return null;

    final String subtitle = parts.join(' · ');

    if (item.hasNote) {
      return MiniMarkdownText(
        text: subtitle,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
      );
    }

    return Text(
      subtitle,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
