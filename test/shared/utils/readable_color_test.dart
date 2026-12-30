import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tonkatsu_box/shared/utils/readable_color.dart';

double _contrast(Color a, Color b) {
  final double la = a.computeLuminance();
  final double lb = b.computeLuminance();
  final double lighter = la > lb ? la : lb;
  final double darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('readableOn', () {
    const Color paleGround = Color(0xFFEAF2FF);
    const Color darkGround = Color(0xFF141414);

    test('returns a colour that already reads untouched', () {
      const Color ink = Color(0xFF102693);

      expect(readableOn(ink, paleGround), ink);
    });

    test('darkens a pale label on a pale ground until it reads', () {
      const Color paleCyan = Color(0xFFE0FFFF);

      final Color result = readableOn(paleCyan, paleGround);

      expect(
        _contrast(result, paleGround),
        greaterThanOrEqualTo(kMinLabelContrast),
      );
      expect(result.computeLuminance(), lessThan(paleCyan.computeLuminance()));
    });

    test('lightens a dark label on a dark ground until it reads', () {
      const Color darkGrey = Color(0xFF333333);

      final Color result = readableOn(darkGrey, darkGround);

      expect(
        _contrast(result, darkGround),
        greaterThanOrEqualTo(kMinLabelContrast),
      );
      expect(
        result.computeLuminance(),
        greaterThan(darkGrey.computeLuminance()),
      );
    });

    test('keeps the hue of the label it moves', () {
      const Color orange = Color(0xFFFFA726);

      final Color result = readableOn(orange, paleGround);

      expect(
        HSLColor.fromColor(result).hue,
        closeTo(HSLColor.fromColor(orange).hue, 2),
      );
    });

    test('stops at the first lightness that clears the bar', () {
      const Color orange = Color(0xFFFFA726);

      final Color result = readableOn(orange, paleGround);

      // Overshooting to black would also pass, and lose the tag's colour.
      expect(_contrast(result, paleGround), lessThan(kMinLabelContrast + 0.5));
    });

    test('moves a grey label, which has no hue to keep', () {
      const Color white = Color(0xFFFFFFFF);

      final Color result = readableOn(white, paleGround);

      expect(
        _contrast(result, paleGround),
        greaterThanOrEqualTo(kMinLabelContrast),
      );
    });

    test('honours a lower bar by leaving a passable label alone', () {
      const Color white = Color(0xFFFFFFFF);
      const Color orange = Color(0xFFEF7B44);

      expect(readableOn(white, orange, minContrast: 2), white);
      expect(readableOn(white, orange), isNot(white));
    });

    test('reads a translucent ground by its colour', () {
      const Color paleCyan = Color(0xFFE0FFFF);

      expect(
        readableOn(paleCyan, paleGround.withAlpha(200)),
        readableOn(paleCyan, paleGround),
      );
    });
  });
}
