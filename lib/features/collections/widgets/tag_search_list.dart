import 'package:core/models/tag.dart';
import 'package:core/models/tag_folder.dart';
import 'package:core/models/tag_sort_mode.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/constants/platform_features.dart';
import '../../../shared/constants/tag_sort_mode_ui.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_typography.dart';
import '../helpers/tag_folder_layout.dart';
import '../providers/global_tags_provider.dart';
import '../providers/tag_folders_provider.dart';
import '../providers/tag_sort_provider.dart';
import '../../../shared/widgets/glass_popup_menu.dart';
import 'tag_folder_row.dart';

/// The shared body of both tag dialogs: one field driving search and
/// quick-create, the persisted sort mode, and the filtered tag list.
class TagSearchList extends ConsumerStatefulWidget {
  const TagSearchList({
    required this.rowBuilder,
    this.onCreate,
    this.onSubmitExisting,
    this.onReorder,
    this.leading,
    this.manageFolders = false,
    super.key,
  });

  /// [reorderable] rows must mount their own drag listener: unfiltered manual
  /// view with [onReorder] set. [folderHint] is set while a query is typed.
  final Widget Function(
    Tag tag,
    int index,
    bool reorderable,
    String? folderHint,
  ) rowBuilder;

  /// Called with the trimmed query; the field clears afterwards. Absent,
  /// the create row never appears and Enter cannot create.
  final Future<void> Function(String name)? onCreate;

  /// Enter on a query matching an existing tag; the field clears afterwards.
  /// Absent, such an Enter leaves the query in place as a filter.
  final void Function(Tag tag)? onSubmitExisting;

  /// Receives the full id list in its new order after a drag.
  final void Function(List<int> orderedIds)? onReorder;

  /// Rendered before the search field (the manage dialog's color dot).
  final Widget? leading;

  /// Folders are always shown; this adds creating, editing and dragging them.
  final bool manageFolders;

  @override
  ConsumerState<TagSearchList> createState() => _TagSearchListState();
}

class _TagSearchListState extends ConsumerState<TagSearchList> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  String get _query => _searchController.text.trim();

  void _clearSearch() {
    setState(_searchController.clear);
    // Mobile: refocusing would pop the keyboard back after every create.
    if (!kIsMobile) _searchFocus.requestFocus();
  }

  Future<void> _create() async {
    final Future<void> Function(String name)? onCreate = widget.onCreate;
    final String name = _query;
    if (onCreate == null || name.isEmpty) return;
    await onCreate(name);
    if (!mounted) return;
    _clearSearch();
  }

  void _submit(List<Tag> tags) {
    final String query = _query;
    if (query.isEmpty) return;
    final Tag? exact = Tag.findByNameCaseInsensitive(tags, query);
    if (exact != null) {
      final void Function(Tag tag)? onExisting = widget.onSubmitExisting;
      if (onExisting == null) return;
      onExisting(exact);
      _clearSearch();
      return;
    }
    _create();
  }

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    final AsyncValue<List<Tag>> tagsAsync = ref.watch(globalTagsProvider);
    final TagSortMode sortMode = ref.watch(tagSortModeProvider);
    final List<Tag> allTags = tagsAsync.valueOrNull ?? <Tag>[];
    final List<TagFolder> folders =
        ref.watch(tagFoldersProvider).valueOrNull ?? const <TagFolder>[];
    final String query = _query;
    final bool offerCreate = widget.onCreate != null &&
        query.isNotEmpty &&
        Tag.findByNameCaseInsensitive(allTags, query) == null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            if (widget.leading != null) ...<Widget>[
              widget.leading!,
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocus,
                // Mobile: no autofocus so the keyboard waits for a tap.
                autofocus: !kIsMobile,
                // Touch keeps focus on an outside tap, so a closing sub-dialog
                // would hand it back and reopen the keyboard.
                onTapOutside:
                    kIsMobile ? (_) => _searchFocus.unfocus() : null,
                decoration: InputDecoration(
                  hintText: l.tagPickerSearchHint,
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: _clearSearch,
                        ),
                  isDense: true,
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _submit(allTags),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            if (widget.manageFolders)
              IconButton(
                tooltip: l.tagFolderNew,
                icon: const Icon(Icons.create_new_folder_outlined, size: 20),
                onPressed: () => TagFolderActions.create(context, ref),
              ),
            GlassPopupMenuButton<TagSortMode>(
              tooltip: l.tagSortTooltip,
              icon: const Icon(Icons.sort_by_alpha, size: 20),
              onSelected: (TagSortMode mode) =>
                  ref.read(tagSortModeProvider.notifier).setMode(mode),
              rows: (BuildContext _) => <Widget>[
                for (final TagSortMode mode in TagSortMode.values)
                  GlassMenuRow<TagSortMode>(
                    value: mode,
                    label: mode.localizedLabel(l),
                    checked: sortMode == mode,
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (offerCreate) _buildCreateTile(l, query),
        Flexible(
          child: tagsAsync.when(
            data: (List<Tag> tags) => _buildList(l, tags, folders, sortMode),
            loading: () => const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: CircularProgressIndicator(),
            ),
            error: (Object e, StackTrace? stack) => SelectableText(
              'Error: $e\n\n$stack',
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildList(
    S l,
    List<Tag> tags,
    List<TagFolder> folders,
    TagSortMode sortMode,
  ) {
    final String query = _query;
    // A query searches across folders, so its result is one flat list.
    if (query.isEmpty && folders.isNotEmpty) {
      return _buildGroupedList(tags, folders, sortMode);
    }
    final Map<int, String> folderNames = <int, String>{
      for (final TagFolder folder in folders) folder.id: folder.name,
    };
    final String lowerQuery = query.toLowerCase();
    final List<Tag> filtered = query.isEmpty
        ? tags
        : tags
            .where((Tag t) => t.name.toLowerCase().contains(lowerQuery))
            .toList();
    final List<Tag> visible = sortMode.apply(filtered);

    if (visible.isEmpty) {
      // The create tile above already covers the "no match" case.
      if (query.isNotEmpty && widget.onCreate != null) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Text(
          l.tagNone,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textTertiary,
          ),
        ),
      );
    }

    // Drag indexes only map back to sort_order in the unfiltered manual view.
    final void Function(List<int> orderedIds)? onReorder = widget.onReorder;
    final bool canReorder = onReorder != null &&
        sortMode == TagSortMode.manual &&
        query.isEmpty;
    if (!canReorder) {
      return ListView.builder(
        shrinkWrap: true,
        itemCount: visible.length,
        itemBuilder: (BuildContext context, int index) => widget.rowBuilder(
          visible[index],
          index,
          false,
          folderNames[visible[index].folderId],
        ),
      );
    }
    return ReorderableListView.builder(
      shrinkWrap: true,
      buildDefaultDragHandles: false,
      itemCount: visible.length,
      onReorderItem: (int oldIndex, int newIndex) {
        final List<int> ids = visible.map((Tag t) => t.id).toList();
        final int moved = ids.removeAt(oldIndex);
        ids.insert(newIndex, moved);
        onReorder(ids);
      },
      itemBuilder: (BuildContext context, int index) =>
          widget.rowBuilder(visible[index], index, true, null),
    );
  }

  Widget _buildGroupedList(
    List<Tag> tags,
    List<TagFolder> folders,
    TagSortMode sortMode,
  ) {
    final List<TagListEntry> entries = buildTagListEntries(
      tags: tags,
      folders: folders,
      sortMode: sortMode,
    );
    final bool canReorder =
        widget.onReorder != null && sortMode == TagSortMode.manual;

    Widget buildEntry(int index) {
      switch (entries[index]) {
        case TagFolderEntry(:final TagFolder folder, :final int tagCount):
          return TagFolderRow(
            key: ValueKey<String>('folder-${folder.id}'),
            folder: folder,
            tagCount: tagCount,
            editable: widget.manageFolders,
            dragIndex: canReorder && widget.manageFolders ? index : null,
          );
        case TagEntry(:final Tag tag, :final bool inFolder):
          return Padding(
            key: ValueKey<String>('tag-${tag.id}'),
            padding: EdgeInsets.only(left: inFolder ? AppSpacing.md : 0),
            child: widget.rowBuilder(tag, index, canReorder, null),
          );
      }
    }

    if (!canReorder) {
      return ListView.builder(
        shrinkWrap: true,
        itemCount: entries.length,
        itemBuilder: (BuildContext context, int index) => buildEntry(index),
      );
    }
    return ReorderableListView.builder(
      shrinkWrap: true,
      buildDefaultDragHandles: false,
      itemCount: entries.length,
      onReorderItem: (int oldIndex, int newIndex) => _applyMove(
        moveTagListEntry(
          entries: entries,
          tags: tags,
          oldIndex: oldIndex,
          newIndex: newIndex,
        ),
      ),
      itemBuilder: (BuildContext context, int index) => buildEntry(index),
    );
  }

  Future<void> _applyMove(TagListMove move) async {
    // Read before the await: the dialog can close while the write is pending.
    final void Function(List<int> orderedIds)? onReorder = widget.onReorder;
    switch (move) {
      case FolderMove(:final List<int> folderOrder):
        await ref.read(tagFoldersProvider.notifier).reorder(folderOrder);
      case TagMove():
        if (move.folderChanged) {
          await ref
              .read(globalTagsProvider.notifier)
              .setFolder(move.tagId, move.folderId);
        }
        onReorder?.call(move.tagOrder);
    }
  }

  Widget _buildCreateTile(S l, String query) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      onTap: _create,
      leading: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: AppColors.brand.withAlpha(30),
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.brand.withAlpha(120)),
        ),
        child: Icon(Icons.add, size: 16, color: AppColors.brand),
      ),
      title: Text(
        l.tagCreateNamed(query),
        style: AppTypography.bodySmall.copyWith(
          color: AppColors.brand,
          fontWeight: FontWeight.w500,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
