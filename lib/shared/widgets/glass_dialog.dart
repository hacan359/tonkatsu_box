import 'package:liquid_glass_widgets/liquid_glass_widgets.dart'
    show GlassDefaults, GlassMaterializeTransition;
import 'package:material_ui/material_ui.dart';

import '../constants/platform_features.dart';
import '../theme/app_spacing.dart';
import '../theme/app_surface.dart';
import 'glass_panel.dart';

/// [showDialog] for a dialog on a [GlassPanel]. Liquid glass cannot sit under
/// the stock route's fade: its backdrop pass flashes a dark block while fading.
Future<T?> showGlassDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
}) {
  if (!AppSurface.liquidGlass) {
    return showDialog<T>(
      context: context,
      builder: builder,
      barrierDismissible: barrierDismissible,
      useRootNavigator: useRootNavigator,
      routeSettings: routeSettings,
    );
  }
  final CapturedThemes themes = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context, rootNavigator: useRootNavigator).context,
  );
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: AppSurface.barrier(),
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    transitionDuration: GlassDefaults.materializeDuration,
    pageBuilder: (BuildContext context, _, _) =>
        SafeArea(child: themes.wrap(Builder(builder: builder))),
    transitionBuilder: (
      BuildContext context,
      Animation<double> animation,
      _,
      Widget child,
    ) => GlassMaterializeTransition(animation: animation, child: child),
  );
}

/// Gap between a dialog and the screen edge, and inside it between the edge
/// and its content: a phone cannot spare 24px on each side.
double dialogEdge(BuildContext context) =>
    isCompactScreen(context) ? AppSpacing.md : AppSpacing.lg;

/// A dialog body on a [GlassPanel]: the route's own Material stays clear
/// and the panel blurs the page under the barrier.
class GlassDialog extends StatelessWidget {
  const GlassDialog({
    required this.children,
    this.title,
    this.maxWidth = AppSpacing.dialogNarrowWidth,
    super.key,
  });

  final String? title;
  final List<Widget> children;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final TextStyle? titleStyle = Theme.of(context).dialogTheme.titleTextStyle;
    final String? title = this.title;
    final double edge = dialogEdge(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.all(edge),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: GlassPanel(
          radius: AppSpacing.radiusLg,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (title != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(edge, 0, edge, AppSpacing.sm),
                  child: Text(title, style: titleStyle),
                ),
              // A long option list (languages) must scroll, not overflow.
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One tappable row of a [GlassDialog], sized like [SimpleDialogOption].
class GlassDialogOption extends StatelessWidget {
  const GlassDialogOption({
    required this.child,
    required this.onPressed,
    super.key,
  });

  final Widget child;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: dialogEdge(context),
          vertical: AppSpacing.sm,
        ),
        child: child,
      ),
    );
  }
}

/// Drop-in for [AlertDialog] on a [GlassPanel]: same title / content /
/// actions slots and paddings, so a call site changes only the class name.
class GlassAlertDialog extends StatelessWidget {
  const GlassAlertDialog({
    this.title,
    this.content,
    this.actions,
    this.titlePadding,
    this.contentPadding,
    this.actionsPadding,
    this.actionsAlignment = MainAxisAlignment.end,
    this.scrollable = false,
    this.insetPadding,
    this.maxWidth = AppSpacing.dialogMaxWidth,
    super.key,
  });

  final Widget? title;
  final Widget? content;
  final List<Widget>? actions;
  final EdgeInsetsGeometry? titlePadding;
  final EdgeInsetsGeometry? contentPadding;
  final EdgeInsetsGeometry? actionsPadding;
  final MainAxisAlignment actionsAlignment;

  /// Scrolls the content when it is taller than the dialog may be.
  final bool scrollable;
  /// Null keeps [dialogEdge] around the dialog.
  final EdgeInsets? insetPadding;
  final double maxWidth;

  static const EdgeInsets _actionsDefault = EdgeInsets.fromLTRB(
    AppSpacing.md,
    0,
    AppSpacing.md,
    AppSpacing.md,
  );

  // The app theme gives buttons an infinite minimum width, which never fits
  // an OverflowBar row and stacks every action vertically.
  static ThemeData _rowButtonTheme(ThemeData theme) => theme.copyWith(
    filledButtonTheme: FilledButtonThemeData(
      style: _rowSized(theme.filledButtonTheme.style),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: _rowSized(theme.outlinedButtonTheme.style),
    ),
  );

  static ButtonStyle _rowSized(ButtonStyle? style) =>
      (style ?? const ButtonStyle()).copyWith(
        minimumSize: const WidgetStatePropertyAll<Size>(
          Size(0, AppSpacing.buttonHeight),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final DialogThemeData dialogTheme = Theme.of(context).dialogTheme;
    final double edge = dialogEdge(context);
    final Widget? title = this.title;
    final Widget? content = this.content;
    final List<Widget>? actions = this.actions;
    final Widget? titleBlock = title == null
        ? null
        : Padding(
            padding: titlePadding ?? EdgeInsets.fromLTRB(edge, edge, edge, 0),
            child: DefaultTextStyle.merge(
              style: dialogTheme.titleTextStyle,
              child: title,
            ),
          );
    final Widget? contentBlock = content == null
        ? null
        : Padding(
            padding:
                contentPadding ??
                EdgeInsets.fromLTRB(edge, AppSpacing.md, edge, edge),
            child: DefaultTextStyle.merge(
              style: dialogTheme.contentTextStyle,
              child: content,
            ),
          );
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      insetPadding: insetPadding ?? EdgeInsets.all(edge),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: GlassPanel(
          radius: AppSpacing.radiusLg,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Like AlertDialog, the title scrolls with the content: pinned,
              // it would leave a keyboard-squeezed dialog no room for a field.
              if (scrollable && (titleBlock != null || contentBlock != null))
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[?titleBlock, ?contentBlock],
                    ),
                  ),
                )
              else ...<Widget>[
                ?titleBlock,
                if (contentBlock != null) Flexible(child: contentBlock),
              ],
              if (actions != null && actions.isNotEmpty)
                Padding(
                  padding: actionsPadding ?? _actionsDefault,
                  child: Theme(
                    data: _rowButtonTheme(Theme.of(context)),
                    child: OverflowBar(
                      alignment: actionsAlignment,
                      spacing: AppSpacing.sm,
                      children: actions,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A bottom sheet body on a [GlassPanel], rounded on top; the route's own
/// Material stays clear.
class GlassSheet extends StatelessWidget {
  const GlassSheet({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppSpacing.radiusLg),
      ),
      child: child,
    );
  }
}

/// Wraps the builder in a [GlassSheet]; a self-sized sheet (draggable) draws
/// its own [GlassPanel] and sets [selfBacked].
Future<T?> showGlassSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  bool useSafeArea = false,
  bool useRootNavigator = false,
  bool selfBacked = false,
  BoxConstraints? constraints,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: useSafeArea,
    useRootNavigator: useRootNavigator,
    constraints: constraints,
    backgroundColor: Colors.transparent,
    elevation: 0,
    builder: (BuildContext ctx) =>
        selfBacked ? builder(ctx) : GlassSheet(child: builder(ctx)),
  );
}

/// Drop-in for a bare [Dialog] with a custom body: the route's Material
/// stays clear and the child lands on a [GlassPanel].
class GlassDialogFrame extends StatelessWidget {
  const GlassDialogFrame({
    required this.child,
    this.insetPadding,
    super.key,
  });

  final Widget child;

  /// Null keeps [dialogEdge] around the dialog.
  final EdgeInsets? insetPadding;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      insetPadding: insetPadding ?? EdgeInsets.all(dialogEdge(context)),
      child: GlassPanel(radius: AppSpacing.radiusLg, child: child),
    );
  }
}
