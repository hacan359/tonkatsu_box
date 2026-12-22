import 'package:material_ui/material_ui.dart';

/// `showMenu` lays its menu out in the tab navigator's overlay, which starts
/// past the frame's bars; a screen point has to be brought into that space.
Offset toMenuSpace(BuildContext context, Offset global) {
  final RenderObject? overlay = Overlay.maybeOf(context)?.context
      .findRenderObject();
  return overlay is RenderBox ? overlay.globalToLocal(global) : global;
}

/// A menu that opens at the screen point [global].
RelativeRect menuRectAt(BuildContext context, Offset global) {
  final Offset at = toMenuSpace(context, global);
  return RelativeRect.fromLTRB(at.dx, at.dy, at.dx, at.dy);
}

/// Anchor for a long-press menu: [InkWell.onLongPress] carries no position,
/// so the menu opens from the middle of the pressed widget.
Offset centerOf(BuildContext context) {
  final RenderObject? box = context.findRenderObject();
  if (box is! RenderBox || !box.hasSize) return Offset.zero;
  return box.localToGlobal(box.size.center(Offset.zero));
}
