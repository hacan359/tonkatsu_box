import 'package:core/models/tag.dart';
import 'package:core/models/tag_folder.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/glass_dialog.dart';
import '../../../shared/widgets/glass_popup_menu.dart';
import '../providers/global_tags_provider.dart';
import '../providers/tag_folders_provider.dart';
import 'tag_row.dart';

/// A folder header in the grouped tag list: a tap folds or unfolds it.
/// [editable] adds color, rename and delete; [dragIndex] adds the drag handle.
class TagFolderRow extends ConsumerWidget {
  const TagFolderRow({
    required this.folder,
    required this.tagCount,
    required this.editable,
    this.dragIndex,
    super.key,
  });

  final TagFolder folder;
  final int tagCount;
  final bool editable;
  final int? dragIndex;

  static const double _iconSize = 18;
  static const double _colorBoxSize = 24;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final S l = S.of(context);
    final int? index = dragIndex;
    final int? color = folder.color;
    final Icon folderIcon = Icon(
      color == null ? Icons.folder_outlined : Icons.folder,
      size: _iconSize,
      color: color == null ? AppColors.textSecondary : Color(color),
    );
    return ListTile(
      dense: true,
      minVerticalPadding: 0,
      contentPadding: EdgeInsets.zero,
      onTap: () => ref
          .read(tagFoldersProvider.notifier)
          .setCollapsed(folder.id, !folder.collapsed),
      leading: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (index != null) ...<Widget>[
            ReorderableDragStartListener(
              index: index,
              child: Icon(
                Icons.drag_indicator,
                size: _iconSize,
                color: AppColors.textTertiary,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
          Icon(
            folder.collapsed ? Icons.chevron_right : Icons.expand_more,
            size: _iconSize,
            color: AppColors.textTertiary,
          ),
          const SizedBox(width: AppSpacing.xs),
          if (editable)
            SizedBox.square(
              dimension: _colorBoxSize,
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: folderIcon,
                onPressed: () =>
                    TagFolderActions.changeColor(context, ref, folder),
              ),
            )
          else
            folderIcon,
        ],
      ),
      title: Row(
        children: <Widget>[
          Flexible(
            child: Text(
              folder.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            '· $tagCount',
            style: AppTypography.caption.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
      trailing: editable
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: _iconSize),
                  onPressed: () =>
                      TagFolderActions.rename(context, ref, folder),
                  tooltip: l.tagFolderRename,
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: _iconSize),
                  onPressed: () =>
                      TagFolderActions.delete(context, ref, folder),
                  tooltip: l.tagFolderDelete,
                ),
              ],
            )
          : null,
    );
  }
}

/// Folder edit flows; all persist immediately through [tagFoldersProvider].
abstract final class TagFolderActions {
  /// Returns the new folder, or the existing one when the name is taken.
  static Future<TagFolder?> create(BuildContext context, WidgetRef ref) async {
    final String? name = await showGlassDialog<String>(
      context: context,
      builder: (BuildContext ctx) =>
          TagNameDialog(title: S.of(ctx).tagFolderNew),
    );
    if (name == null || name.isEmpty) return null;
    return ref.read(tagFoldersProvider.notifier).create(name);
  }

  static Future<void> rename(
    BuildContext context,
    WidgetRef ref,
    TagFolder folder,
  ) async {
    final String? name = await showGlassDialog<String>(
      context: context,
      builder: (BuildContext ctx) => TagNameDialog(
        title: S.of(ctx).tagFolderRename,
        initialName: folder.name,
      ),
    );
    if (name == null || name.isEmpty || name == folder.name) return;
    await ref.read(tagFoldersProvider.notifier).rename(folder.id, name);
  }

  static Future<void> changeColor(
    BuildContext context,
    WidgetRef ref,
    TagFolder folder,
  ) {
    return TagEditActions.applyPickedColor(
      context,
      current: folder.color,
      apply: (int? value) =>
          ref.read(tagFoldersProvider.notifier).updateColor(folder.id, value),
    );
  }

  static Future<void> delete(
    BuildContext context,
    WidgetRef ref,
    TagFolder folder,
  ) async {
    final S l = S.of(context);
    final bool confirmed = await ConfirmDialog.show(
      context,
      title: l.tagFolderDelete,
      message: l.tagFolderDeleteConfirm(folder.name),
      confirmLabel: l.delete,
    );
    if (!confirmed) return;
    await ref.read(tagFoldersProvider.notifier).delete(folder.id);
  }
}

/// The "move to folder" menu of one tag row.
class TagFolderMenuButton extends ConsumerWidget {
  const TagFolderMenuButton({required this.tag, super.key});

  final Tag tag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final S l = S.of(context);
    final List<TagFolder> folders =
        ref.watch(tagFoldersProvider).valueOrNull ?? const <TagFolder>[];
    final bool filed = folders.any((TagFolder f) => f.id == tag.folderId);

    void moveTo(int? folderId) =>
        ref.read(globalTagsProvider.notifier).setFolder(tag.id, folderId);

    return GlassPopupMenuButton<void>(
      tooltip: l.tagFolderMove,
      icon: const Icon(Icons.drive_file_move_outline, size: 18),
      rows: (BuildContext _) => <Widget>[
        GlassMenuRow<void>(
          label: l.tagFolderNone,
          checked: !filed,
          onTap: () => moveTo(null),
        ),
        for (final TagFolder folder in folders)
          GlassMenuRow<void>(
            label: folder.name,
            icon: Icons.folder_outlined,
            checked: tag.folderId == folder.id,
            onTap: () => moveTo(folder.id),
          ),
        GlassMenuRow<void>(
          label: l.tagFolderNew,
          icon: Icons.create_new_folder_outlined,
          onTap: () async {
            final TagFolder? created = await TagFolderActions.create(
              context,
              ref,
            );
            if (created != null) moveTo(created.id);
          },
        ),
      ],
    );
  }
}
