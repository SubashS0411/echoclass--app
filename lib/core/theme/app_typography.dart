import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// EchoClass Plus Jakarta Sans typography scale matching all 13 Stitch tokens.
abstract final class AppTypography {
  static const List<FontFeature> tabularFeatures = [
    FontFeature.tabularFigures(),
  ];

  static TextStyle _jakarta({
    required double fontSize,
    required double lineHeight,
    required FontWeight fontWeight,
    required double letterSpacing,
    Color? color,
    bool tabular = false,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      height: lineHeight / fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      color: color,
      fontFeatures: tabular ? tabularFeatures : null,
    );
  }

  static TextStyle displayLg({Color? color}) => _jakarta(
        fontSize: 36,
        lineHeight: 44,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: color,
      );

  static TextStyle displayLgMobile({Color? color}) => _jakarta(
        fontSize: 28,
        lineHeight: 36,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: color,
      );

  static TextStyle headlineLg({Color? color}) => _jakarta(
        fontSize: 24,
        lineHeight: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: color,
      );

  static TextStyle headlineMd({Color? color}) => _jakarta(
        fontSize: 20,
        lineHeight: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: color,
      );

  static TextStyle headlineSm({Color? color}) => _jakarta(
        fontSize: 18,
        lineHeight: 26,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        color: color,
      );

  static TextStyle titleLg({Color? color}) => _jakarta(
        fontSize: 16,
        lineHeight: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle titleMd({Color? color}) => _jakarta(
        fontSize: 14,
        lineHeight: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle bodyLg({Color? color}) => _jakarta(
        fontSize: 16,
        lineHeight: 24,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle bodyMd({Color? color}) => _jakarta(
        fontSize: 14,
        lineHeight: 20,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle bodySm({Color? color}) => _jakarta(
        fontSize: 12,
        lineHeight: 18,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.1,
        color: color,
      );

  static TextStyle labelLg({Color? color, bool tabular = false}) => _jakarta(
        fontSize: 14,
        lineHeight: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: color,
        tabular: tabular,
      );

  static TextStyle labelMd({Color? color, bool tabular = false}) => _jakarta(
        fontSize: 12,
        lineHeight: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: color,
        tabular: tabular,
      );

  static TextStyle labelSm({Color? color, bool tabular = false}) => _jakarta(
        fontSize: 12,
        lineHeight: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        color: color,
        tabular: tabular,
      );

  static TextTheme buildTextTheme(Color primaryInk, Color mutedInk) {
    return TextTheme(
      displayLarge: displayLg(color: primaryInk),
      displayMedium: displayLgMobile(color: primaryInk),
      headlineLarge: headlineLg(color: primaryInk),
      headlineMedium: headlineMd(color: primaryInk),
      headlineSmall: headlineSm(color: primaryInk),
      titleLarge: titleLg(color: primaryInk),
      titleMedium: titleMd(color: primaryInk),
      bodyLarge: bodyLg(color: primaryInk),
      bodyMedium: bodyMd(color: primaryInk),
      bodySmall: bodySm(color: mutedInk),
      labelLarge: labelLg(color: primaryInk),
      labelMedium: labelMd(color: primaryInk),
      labelSmall: labelSm(color: primaryInk),
    );
  }
}
