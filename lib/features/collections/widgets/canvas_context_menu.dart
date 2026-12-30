import 'dart:async';

import 'package:core/models/canvas_item.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/utils/menu_position.dart';
import '../../../shared/widgets/context_menu_item.dart';

class CanvasContextMenu {
  CanvasContextMenu._();

  /// [position] is the screen coordinates of the right-click.
  static Future<void> showCanvasMenu(
    BuildContext context, {
    required Offset position,
    required VoidCallback onAddText,
    required VoidCallback onAddImage,
    required VoidCallback onAddLink,
    VoidCallback? onFindImages,
    VoidCallback? onBrowseMaps,
  }) async {
    final S l = S.of(context);
    final String? value = await showMenu<String>(
      context: context,
      position: menuRectAt(context, position),
      items: <PopupMenuEntry<String>>[
        contextMenuItem<String>(
          value: 'add_text',
          icon: Icons.text_fields,
          label: l.canvasAddText,
        ),
        contextMenuItem<String>(
          value: 'add_image',
          icon: Icons.image_outlined,
          label: l.canvasAddImage,
        ),
        contextMenuItem<String>(
          value: 'add_link',
          icon: Icons.link,
          label: l.canvasAddLink,
        ),
        if (onFindImages != null ||
            onBrowseMaps != null) ...<PopupMenuEntry<String>>[
          const PopupMenuDivider(),
          if (onFindImages != null)
            contextMenuItem<String>(
              value: 'find_images',
              icon: Icons.image_search,
              label: l.canvasFindImages,
            ),
          if (onBrowseMaps != null)
            contextMenuItem<String>(
              value: 'browse_maps',
              icon: Icons.map,
              label: l.canvasBrowseMaps,
            ),
        ],
      ],
    );

    if (value == null) return;
    switch (value) {
      case 'add_text':
        onAddText();
      case 'add_image':
        onAddImage();
      case 'add_link':
        onAddLink();
      case 'find_images':
        onFindImages?.call();
      case 'browse_maps':
        onBrowseMaps?.call();
    }
  }

  /// Edit is shown only for text, image and link items, not for game items.
  static Future<void> showItemMenu(
    BuildContext context, {
    required Offset position,
    required CanvasItemType itemType,
    VoidCallback? onEdit,
    required VoidCallback onDelete,
    required VoidCallback onBringToFront,
    required VoidCallback onSendToBack,
    VoidCallback? onConnect,
  }) async {
    final bool showEdit = !itemType.isMediaItem;
    final S l = S.of(context);

    final String? value = await showMenu<String>(
      context: context,
      position: menuRectAt(context, position),
      items: <PopupMenuEntry<String>>[
        if (showEdit)
          contextMenuItem<String>(
            value: 'edit',
            icon: Icons.edit_outlined,
            label: l.edit,
          ),
        contextMenuItem<String>(
          value: 'delete',
          icon: Icons.delete_outlined,
          label: l.delete,
        ),
        const PopupMenuDivider(),
        contextMenuItem<String>(
          value: 'connect',
          icon: Icons.timeline,
          label: l.canvasConnect,
        ),
        const PopupMenuDivider(),
        contextMenuItem<String>(
          value: 'bring_to_front',
          icon: Icons.flip_to_front,
          label: l.canvasBringToFront,
        ),
        contextMenuItem<String>(
          value: 'send_to_back',
          icon: Icons.flip_to_back,
          label: l.canvasSendToBack,
        ),
      ],
    );

    if (value == null) return;
    switch (value) {
      case 'edit':
        onEdit?.call();
      case 'delete':
        if (!context.mounted) return;
        unawaited(_showDeleteConfirmation(context, onDelete));
      case 'connect':
        onConnect?.call();
      case 'bring_to_front':
        onBringToFront();
      case 'send_to_back':
        onSendToBack();
    }
  }

  static Future<void> showConnectionMenu(
    BuildContext context, {
    required Offset position,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) async {
    final S l = S.of(context);
    final String? value = await showMenu<String>(
      context: context,
      position: menuRectAt(context, position),
      items: <PopupMenuEntry<String>>[
        contextMenuItem<String>(
          value: 'edit',
          icon: Icons.edit_outlined,
          label: l.canvasEditConnection,
        ),
        contextMenuItem<String>(
          value: 'delete',
          icon: Icons.delete_outlined,
          label: l.canvasDeleteConnection,
        ),
      ],
    );

    if (value == null) return;
    switch (value) {
      case 'edit':
        onEdit();
      case 'delete':
        if (!context.mounted) return;
        unawaited(_showDeleteConfirmation(context, onDelete));
    }
  }

  static Future<void> _showDeleteConfirmation(
    BuildContext context,
    VoidCallback onConfirm,
  ) async {
    final S dl = S.of(context);
    final bool confirmed = await ConfirmDialog.show(
      context,
      title: dl.canvasDeleteElement,
      message: dl.canvasDeleteElementMessage,
      confirmLabel: dl.delete,
    );

    if (confirmed) {
      onConfirm();
    }
  }
}
