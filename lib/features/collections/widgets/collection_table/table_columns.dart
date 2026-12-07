import 'package:core/models/collection_item.dart';
import 'package:core/models/item_status.dart';
import 'package:core/models/tag.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trina_grid/trina_grid.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/constants/media_type_theme.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/theme/app_typography.dart';
import '../../../../shared/utils/duration_formatter.dart';
import 'cells/favorite_cell.dart';
import 'cells/name_cell.dart';
import 'cells/rating_cell.dart';
import 'cells/status_cell.dart';
import 'cells/tag_cell.dart';
import 'cells/thumbnail_cell.dart';
import 'collection_table_view.dart';
import 'row_drag_handle.dart';
import 'table_fields.dart';
import 'table_layout_store.dart';

/// Builds trina_grid columns for [CollectionTableView] and applies [layout];
/// renderers call [view] at render time so callbacks and tag data stay fresh.
List<TrinaColumn> buildCollectionTableColumns({
  required S l,
  required bool isReorderable,
  required bool selectable,
  required TableColumnLayout? layout,
  required CollectionTableView Function() view,
  required String Function(DateTime date) formatDate,
}) {
  final bool sortable = !isReorderable;
  final List<TrinaColumn> columns = <TrinaColumn>[
    // enableRowDrag is off: trina's built-in handle can't start a drag on
    // touch (loses to grid scroll), so [RowDragHandle] replaces it.
    if (isReorderable)
      TrinaColumn(
        title: '',
        field: TableFields.drag,
        type: TrinaColumnType.text(),
        width: 48,
        minWidth: 48,
        frozen: TrinaColumnFrozen.start,
        readOnly: true,
        enableEditingMode: false,
        enableSorting: false,
        enableColumnDrag: false,
        enableContextMenu: false,
        enableDropToResize: false,
        renderer: (TrinaColumnRendererContext ctx) => RowDragHandle(
          row: ctx.row,
          stateManager: ctx.stateManager,
        ),
      ),
    TrinaColumn(
      title: '',
      field: TableFields.thumb,
      type: TrinaColumnType.text(),
      width: selectable ? 108 : 76,
      minWidth: 60,
      readOnly: true,
      enableEditingMode: false,
      enableSorting: false,
      enableColumnDrag: false,
      enableContextMenu: false,
      enableDropToResize: false,
      enableRowChecked: selectable,
      renderer: (TrinaColumnRendererContext ctx) => Align(
        alignment: Alignment.centerLeft,
        child: ThumbnailCell(
          item: ctx.row.data as CollectionItem,
          width: 48,
          height: 64,
          radius: 6,
        ),
      ),
    ),
    TrinaColumn(
      title: l.name.toUpperCase(),
      field: TableFields.name,
      type: TrinaColumnType.text(),
      width: 280,
      minWidth: 140,
      readOnly: true,
      enableEditingMode: false,
      enableContextMenu: false,
      enableSorting: sortable,
      renderer: (TrinaColumnRendererContext ctx) {
        final CollectionItem item = ctx.row.data as CollectionItem;
        return NameCell(
          name: ctx.cell.value as String,
          genres: item.genresString,
          onTap: () => view().onItemTap(item),
        );
      },
    ),
    TrinaColumn(
      title: l.platform.toUpperCase(),
      field: TableFields.platform,
      type: TrinaColumnType.text(),
      width: 120,
      minWidth: 70,
      readOnly: true,
      enableEditingMode: false,
      enableContextMenu: false,
      enableSorting: sortable,
      textAlign: TrinaColumnTextAlign.center,
      titleTextAlign: TrinaColumnTextAlign.center,
      renderer: (TrinaColumnRendererContext ctx) => Center(
        child: Text(
          ctx.cell.value as String,
          style: AppTypography.caption.copyWith(
            color: AppColors.textSecondary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ),
    TrinaColumn(
      title: l.type.toUpperCase(),
      field: TableFields.type,
      type: TrinaColumnType.text(),
      width: 76,
      minWidth: 56,
      readOnly: true,
      enableEditingMode: false,
      enableContextMenu: false,
      enableSorting: sortable,
      titleTextAlign: TrinaColumnTextAlign.center,
      renderer: (TrinaColumnRendererContext ctx) {
        final CollectionItem item = ctx.row.data as CollectionItem;
        final Color accent = MediaTypeTheme.colorFor(item.mediaType);
        return Center(
          child: Tooltip(
            message: ctx.cell.value as String,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: accent.withAlpha(40),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Icon(
                MediaTypeTheme.iconFor(item.mediaType),
                size: 14,
                color: accent,
              ),
            ),
          ),
        );
      },
    ),
    TrinaColumn(
      title: l.status.toUpperCase(),
      field: TableFields.status,
      type: TrinaColumnType.text(),
      width: 150,
      minWidth: 110,
      readOnly: true,
      enableEditingMode: false,
      enableContextMenu: false,
      enableSorting: sortable,
      titleTextAlign: TrinaColumnTextAlign.center,
      renderer: (TrinaColumnRendererContext ctx) {
        final CollectionItem item = ctx.row.data as CollectionItem;
        return Center(
          child: StatusCell(
            status: item.status,
            mediaType: item.displayMediaType,
            onStatusChanged: view().onStatusChanged != null
                ? (ItemStatus s) =>
                      view().onStatusChanged!(item.id, s, item.mediaType)
                : null,
          ),
        );
      },
    ),
    TrinaColumn(
      title: l.progress.toUpperCase(),
      field: TableFields.progress,
      type: TrinaColumnType.text(),
      width: 96,
      minWidth: 64,
      readOnly: true,
      enableEditingMode: false,
      enableContextMenu: false,
      enableSorting: sortable,
      titleTextAlign: TrinaColumnTextAlign.center,
      renderer: (TrinaColumnRendererContext ctx) => Center(
        child: Text(
          ctx.cell.value as String,
          style: AppTypography.caption.copyWith(
            color: AppColors.textSecondary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ),
    TrinaColumn(
      title: l.favorite.toUpperCase(),
      field: TableFields.favorite,
      type: TrinaColumnType.number(),
      width: 64,
      minWidth: 48,
      readOnly: true,
      enableEditingMode: false,
      enableContextMenu: false,
      enableSorting: sortable,
      titleTextAlign: TrinaColumnTextAlign.center,
      renderer: (TrinaColumnRendererContext ctx) {
        final CollectionItem item = ctx.row.data as CollectionItem;
        return Center(
          child: FavoriteCell(
            isFavorite: item.isFavorite,
            onToggle: view().onFavoriteToggled != null
                ? () => view().onFavoriteToggled!(item.id)
                : null,
          ),
        );
      },
    ),
    TrinaColumn(
      title: l.rating.toUpperCase(),
      field: TableFields.rating,
      type: TrinaColumnType.number(),
      width: 84,
      minWidth: 60,
      readOnly: true,
      enableEditingMode: false,
      enableContextMenu: false,
      enableSorting: sortable,
      titleTextAlign: TrinaColumnTextAlign.center,
      renderer: (TrinaColumnRendererContext ctx) {
        final CollectionItem item = ctx.row.data as CollectionItem;
        return Center(
          child: RatingCell(
            rating: item.userRating,
            onRatingChanged: view().onRatingChanged != null
                ? (double? r) => view().onRatingChanged!(item.id, r)
                : null,
          ),
        );
      },
    ),
    TrinaColumn(
      title: l.collectionTableExternalRating.toUpperCase(),
      field: TableFields.externalRating,
      type: TrinaColumnType.number(),
      width: 84,
      minWidth: 60,
      readOnly: true,
      enableEditingMode: false,
      enableContextMenu: false,
      enableSorting: sortable,
      titleTextAlign: TrinaColumnTextAlign.center,
      renderer: (TrinaColumnRendererContext ctx) => Center(
        child: RatingCell(rating: (ctx.row.data as CollectionItem).apiRating),
      ),
    ),
    TrinaColumn(
      title: l.year.toUpperCase(),
      field: TableFields.year,
      type: TrinaColumnType.number(),
      width: 72,
      minWidth: 56,
      readOnly: true,
      enableEditingMode: false,
      enableContextMenu: false,
      enableSorting: sortable,
      titleTextAlign: TrinaColumnTextAlign.center,
      renderer: (TrinaColumnRendererContext ctx) {
        final int? year = (ctx.row.data as CollectionItem).releaseYear;
        return Center(
          child: Text(
            year?.toString() ?? '',
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        );
      },
    ),
    TrinaColumn(
      title: l.tagLabel.toUpperCase(),
      field: TableFields.tags,
      type: TrinaColumnType.text(),
      width: 200,
      minWidth: 100,
      readOnly: true,
      enableEditingMode: false,
      enableContextMenu: false,
      enableSorting: sortable,
      renderer: (TrinaColumnRendererContext ctx) {
        final CollectionItem item = ctx.row.data as CollectionItem;
        final CollectionTableView w = view();
        return TagCell(
          tags: w.tags.orderedFor(w.itemTags[item.id]),
          onEditTags: w.onTagsEdit != null
              ? () => w.onTagsEdit!(item.id)
              : null,
        );
      },
    ),
    _captionColumn(
      title: l.activityDatesStarted,
      field: TableFields.started,
      type: TrinaColumnType.text(),
      width: 120,
      sortable: sortable,
      text: (CollectionItem item) {
        final DateTime? started = item.startedAt;
        return started == null ? '' : formatDate(started);
      },
    ),
    _captionColumn(
      title: l.activityDatesCompleted,
      field: TableFields.finished,
      type: TrinaColumnType.text(),
      width: 120,
      sortable: sortable,
      text: (CollectionItem item) {
        final DateTime? finished = item.completedAt;
        return finished == null ? '' : formatDate(finished);
      },
    ),
    _captionColumn(
      title: l.timeSpentTitle,
      field: TableFields.timeSpent,
      type: TrinaColumnType.number(),
      width: 110,
      sortable: sortable,
      text: (CollectionItem item) => item.timeSpentMinutes > 0
          ? formatMinutes(item.timeSpentMinutes, l)
          : '',
    ),
    _captionColumn(
      title: l.likesSectionRewatch,
      field: TableFields.replays,
      type: TrinaColumnType.number(),
      width: 96,
      sortable: sortable,
      text: (CollectionItem item) {
        final int count = item.rewatchCount ?? 0;
        return count > 0 ? count.toString() : '';
      },
    ),
  ];
  _applyLayout(columns, layout);
  return columns;
}

/// Read-only centered text column: the display string comes from the row
/// item, the cell value stays the raw sort/filter key.
TrinaColumn _captionColumn({
  required String title,
  required String field,
  required TrinaColumnType type,
  required double width,
  required bool sortable,
  required String Function(CollectionItem item) text,
}) {
  return TrinaColumn(
    title: title.toUpperCase(),
    field: field,
    type: type,
    width: width,
    minWidth: 64,
    readOnly: true,
    enableEditingMode: false,
    enableContextMenu: false,
    enableSorting: sortable,
    titleTextAlign: TrinaColumnTextAlign.center,
    renderer: (TrinaColumnRendererContext ctx) => Center(
      child: Text(
        text(ctx.row.data as CollectionItem),
        style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    ),
  );
}

/// A layout saved before a column existed has no opinion on it, so the
/// column's own default decides.
bool isTableColumnHidden(TableColumnLayout? layout, String field) {
  if (layout == null || !layout.order.contains(field)) {
    return TableFields.hiddenByDefault.contains(field);
  }
  return layout.hidden.contains(field);
}

/// Applies the persisted per-collection order, widths and hidden columns.
void _applyLayout(List<TrinaColumn> columns, TableColumnLayout? layout) {
  for (final TrinaColumn column in columns) {
    final double? width = layout?.widths[column.field];
    if (width != null && width >= column.minWidth) {
      column.width = width;
    }
    // Never restore the thumbnail column as hidden — it's not toggleable.
    if (column.field != TableFields.thumb) {
      column.hide = isTableColumnHidden(layout, column.field);
    }
  }
  if (layout == null || layout.order.isEmpty) return;
  // Fields missing from the saved order keep their relative position at the
  // end (List.sort is not stable, so encode the fallback explicitly).
  final Map<String, int> savedIndex = <String, int>{
    for (int i = 0; i < layout.order.length; i++) layout.order[i]: i,
  };
  final Map<String, int> sortKey = <String, int>{
    for (int i = 0; i < columns.length; i++)
      columns[i].field: savedIndex[columns[i].field] ?? layout.order.length + i,
  };
  columns.sort(
    (TrinaColumn a, TrinaColumn b) =>
        sortKey[a.field]!.compareTo(sortKey[b.field]!),
  );
}
