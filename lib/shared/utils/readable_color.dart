import 'package:material_ui/material_ui.dart';

/// WCAG AA for body text; chip labels are smaller than that.
const double kMinLabelContrast = 4.5;

// Below this luminance white outcontrasts black, above it black wins.
const double _flipLuminance = 0.179;

const int _searchSteps = 8;

/// [foreground] moved along its own lightness, hue kept, just far enough to
/// clear [minContrast] on [background]; returned as is when it already does.
Color readableOn(
  Color foreground,
  Color background, {
  double minContrast = kMinLabelContrast,
}) {
  final double ground = background.computeLuminance();
  if (_contrast(foreground.computeLuminance(), ground) >= minContrast) {
    return foreground;
  }
  final HSLColor hsl = HSLColor.fromColor(foreground);
  double failing = hsl.lightness;
  double passing = ground > _flipLuminance ? 0 : 1;
  for (int i = 0; i < _searchSteps; i++) {
    final double mid = (failing + passing) / 2;
    final double luminance = hsl
        .withLightness(mid)
        .toColor()
        .computeLuminance();
    if (_contrast(luminance, ground) >= minContrast) {
      passing = mid;
    } else {
      failing = mid;
    }
  }
  return hsl.withLightness(passing).toColor();
}

double _contrast(double a, double b) {
  final double lighter = a > b ? a : b;
  final double darker = a > b ? b : a;
  return (lighter + 0.05) / (darker + 0.05);
}
