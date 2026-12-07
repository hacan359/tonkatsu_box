import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'glass_panel.dart';

@immutable
class GlassTabOption<T> {
  const GlassTabOption({
    required this.value,
    required this.label,
    required this.icon,
    IconData? selectedIcon,
  }) : selectedIcon = selectedIcon ?? icon;

  final T value;
  final String label;
  final IconData icon;

  /// Filled variant shown while active; defaults to [icon].
  final IconData selectedIcon;
}

/// Glass capsule of equal-width tabs. The active one is marked by a brand
/// pill that slides over, squashing along the way like the sidebar's blob.
class GlassTabBar<T> extends StatefulWidget {
  const GlassTabBar({
    required this.options,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<GlassTabOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  State<GlassTabBar<T>> createState() => _GlassTabBarState<T>();
}

class _GlassTabBarState<T> extends State<GlassTabBar<T>>
    with SingleTickerProviderStateMixin {
  static const double _kHeight = 44;
  static const double _kInset = 4;
  static const double _kBorder = 1;
  static const double _kIconSize = 16;
  static const double _kIconGap = 6;

  late final AnimationController _controller;
  late int _from;
  late int _to;

  @override
  void initState() {
    super.initState();
    // Created eagerly: a lazy controller first touched in dispose() looks up
    // TickerMode on a deactivated element.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
      value: 1,
    );
    _from = _indexOf(widget.selected);
    _to = _from;
  }

  int _indexOf(T value) =>
      widget.options.indexWhere((GlassTabOption<T> o) => o.value == value);

  @override
  void didUpdateWidget(covariant GlassTabBar<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected != oldWidget.selected) {
      _from = _indexOf(oldWidget.selected);
      _to = _indexOf(widget.selected);
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _kHeight,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final List<double> widths = _cellWidths(
            context,
            constraints.maxWidth - (_kInset + _kBorder) * 2,
          );
          final List<double> lefts = <double>[];
          double offset = 0;
          for (final double w in widths) {
            lefts.add(offset);
            offset += w;
          }
          return Container(
            padding: const EdgeInsets.all(_kInset),
            decoration: BoxDecoration(
              color: glassChipColor(),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(
                color: AppColors.surfaceBorder,
                width: _kBorder,
              ),
            ),
            // Expand + stretch: a loose Row would take the text's height and
            // sit at the top, leaving the labels off the pill's centre.
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                if (_to >= 0)
                  _SlidingPill(
                    animation: _controller,
                    from: _from < 0 ? _to : _from,
                    to: _to,
                    lefts: lefts,
                    widths: widths,
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (int i = 0; i < widget.options.length; i++)
                      SizedBox(
                        width: widths[i],
                        child: _TabCell<T>(
                          option: widget.options[i],
                          active: widget.options[i].value == widget.selected,
                          onTap: () =>
                              widget.onChanged(widget.options[i].value),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Equal cells clip a long label (Russian "About") while short ones have
  // room to spare, so each cell gets its label's width plus an equal share.
  List<double> _cellWidths(BuildContext context, double available) {
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final TextDirection direction = Directionality.of(context);
    final TextStyle style = DefaultTextStyle.of(context).style
        .merge(_labelStyle);
    final List<double> natural = <double>[
      for (final GlassTabOption<T> option in widget.options)
        _labelWidth(option.label, style, scaler, direction) +
            _kIconSize +
            _kIconGap +
            AppSpacing.sm * 2,
    ];
    final double total = natural.fold(0, (double a, double b) => a + b);
    if (total <= 0) return natural;
    if (total > available) {
      return <double>[for (final double w in natural) w * available / total];
    }
    final double extra = (available - total) / natural.length;
    return <double>[for (final double w in natural) w + extra];
  }

  static double _labelWidth(
    String label,
    TextStyle style,
    TextScaler scaler,
    TextDirection direction,
  ) {
    final TextPainter painter = TextPainter(
      text: TextSpan(text: label, style: style),
      maxLines: 1,
      textScaler: scaler,
      textDirection: direction,
    )..layout();
    final double width = painter.width.ceilToDouble();
    painter.dispose();
    return width;
  }
}

TextStyle get _labelStyle =>
    AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600);

class _SlidingPill extends StatelessWidget {
  const _SlidingPill({
    required this.animation,
    required this.from,
    required this.to,
    required this.lefts,
    required this.widths,
  });

  final Animation<double> animation;
  final int from;
  final int to;
  final List<double> lefts;
  final List<double> widths;

  @override
  Widget build(BuildContext context) {
    // Hoisted: the getter allocates and the builder runs every frame.
    final BoxDecoration pill = _pillDecoration;
    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, Widget? child) {
        final double t = animation.value;
        final double posT = Curves.easeInOutCubic.transform(t);
        final double left = lefts[from] + (lefts[to] - lefts[from]) * posT;
        final double width = widths[from] + (widths[to] - widths[from]) * posT;

        // Stretches along the travel and relaxes back with a slight
        // overshoot, so it reads as liquid rather than a sliding box.
        final double squashT = t < 0.6 ? t / 0.6 : 1 - (t - 0.6) / 0.4;
        final double relaxed = Curves.easeOutBack.transform(
          1 - squashT.clamp(0.0, 1.0),
        );
        final double amplitude = (to - from).abs().clamp(0, 3) * 0.14;
        final double stretch = amplitude * (1 - relaxed);

        return Positioned(
          left: left,
          top: 0,
          bottom: 0,
          width: width,
          child: Transform.scale(
            scaleX: 1 + stretch,
            scaleY: 1 - stretch * 0.5,
            child: child,
          ),
        );
      },
      child: DecoratedBox(decoration: pill),
    );
  }
}

/// Getter, not `final`: must re-read the palette after a theme switch.
BoxDecoration get _pillDecoration => BoxDecoration(
  color: AppColors.brand.withAlpha(56),
  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
  border: Border.all(color: AppColors.brand.withAlpha(90)),
  boxShadow: <BoxShadow>[
    BoxShadow(color: AppColors.brand.withAlpha(50), blurRadius: 12),
  ],
);

class _TabCell<T> extends StatelessWidget {
  const _TabCell({
    required this.option,
    required this.active,
    required this.onTap,
  });

  final GlassTabOption<T> option;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color fg = active ? AppColors.textPrimary : AppColors.textTertiary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              active ? option.selectedIcon : option.icon,
              size: _GlassTabBarState._kIconSize,
              color: fg,
            ),
            const SizedBox(width: _GlassTabBarState._kIconGap),
            Flexible(
              child: Text(
                option.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _labelStyle.copyWith(color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
