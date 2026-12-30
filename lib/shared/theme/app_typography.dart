import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../constants/platform_features.dart';
import 'app_colors.dart';

/// Text styles for every level of the hierarchy.
///
/// Every style uses the Inter font and [AppColors.textPrimary] by default.
abstract final class AppTypography {
  /// Default font family.
  static const String fontFamily = 'Inter';

  /// The base scale is dense, tuned for desktop; on phones it reads too small,
  /// so every style gets +1px.
  static final double _bump = kIsMobile ? 1 : 0;

  /// Sizes of the scale on their own, for Material's text roles and for a
  /// style that differs from the named ones in more than the size.
  static double get h2Size => 18 + _bump;
  static double get h3Size => 14 + _bump;
  static double get bodySize => 13 + _bump;
  static double get bodySmallSize => 12 + _bump;
  static double get captionSize => 11 + _bump;

  /// Badges, counters and other text that sits on a poster or a chip.
  static double get microSize => 10 + _bump;

  /// Large heading (app name, screen title).
  static TextStyle get h1 => TextStyle(
    fontFamily: fontFamily,
    fontSize: 26 + _bump,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    height: 1.2,
    letterSpacing: -0.5,
  );

  /// Section heading.
  static TextStyle get h2 => TextStyle(
    fontFamily: fontFamily,
    fontSize: h2Size,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.3,
    letterSpacing: -0.2,
  );

  /// Subheading (card title, list item).
  static TextStyle get h3 => TextStyle(
    fontFamily: fontFamily,
    fontSize: h3Size,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  /// Body text.
  static TextStyle get body => TextStyle(
    fontFamily: fontFamily,
    fontSize: bodySize,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  /// Small text (dates, meta information).
  static TextStyle get bodySmall => TextStyle(
    fontFamily: fontFamily,
    fontSize: bodySmallSize,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  /// Caption (badge, chip, label).
  static TextStyle get caption => TextStyle(
    fontFamily: fontFamily,
    fontSize: captionSize,
    fontWeight: FontWeight.w500,
    color: AppColors.textTertiary,
    height: 1.2,
  );

  /// Title on a poster card.
  static TextStyle get posterTitle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 13 + _bump,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  /// Subtitle on a poster card (year, genre).
  static TextStyle get posterSubtitle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 11 + _bump,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.3,
  );

  /// [posterTitle] for a compact (landscape-phone) card.
  static TextStyle posterTitleFor({required bool compact}) =>
      compact ? posterTitle.copyWith(fontSize: 9) : posterTitle;

  /// [posterSubtitle] for a compact (landscape-phone) card.
  static TextStyle posterSubtitleFor({required bool compact}) =>
      compact ? posterSubtitle.copyWith(fontSize: 7) : posterSubtitle;

  static double _lineHeight(TextStyle style, TextScaler textScaler) =>
      textScaler.scale(style.fontSize ?? 14) * (style.height ?? 1.0);

  /// Lives here because it sets the subtitle row's height, which
  /// [posterTextBlockHeight] must budget for.
  static const double posterSourceLogoScale = 1.1;

  /// The subtitle row is as tall as the taller of its text and the source logo,
  /// so budgeting the line height alone overflows a card that carries a logo.
  static double posterTextBlockHeight({
    required bool compact,
    required TextScaler textScaler,
  }) {
    final TextStyle subtitle = posterSubtitleFor(compact: compact);
    final double subtitleRow = math.max(
      _lineHeight(subtitle, textScaler),
      textScaler.scale(subtitle.fontSize ?? 11) * posterSourceLogoScale,
    );
    return (2 * _lineHeight(posterTitleFor(compact: compact), textScaler) +
            subtitleRow)
        .ceilToDouble();
  }

  /// Title on a grid card.
  static TextStyle get cardTitle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 13 + _bump,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  /// Subtitle on a grid card.
  static TextStyle get cardSubtitle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 11 + _bump,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.3,
  );
}
