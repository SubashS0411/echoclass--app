import 'package:flutter/material.dart';

/// EchoClass color tokens and semantic [ThemeExtension] matching Stitch DESIGN.md.
abstract final class AppColors {
  // Brand & Accent (shared across themes)
  static const Color accent = Color(0xFF22D3EE);
  static const Color onAccent = Color(0xFF14163A);
  static const Color gradientStart = Color(0xFF6C4CF1);
  static const Color gradientEnd = Color(0xFF2F6BFF);

  // Semantic status
  static const Color success = Color(0xFF16A34A);
  static const Color onSuccess = Color(0xFF272727);
  static const Color warning = Color(0xFFF59E0B);
  static const Color onWarning = Color(0xFF14163A);
  static const Color error = Color(0xFFDC2626);
  static const Color onError = Color(0xFFFFFFFF);

  // Light palette
  static const Color lightBackground = Color(0xFFF5F3FF);
  static const Color lightOnBackground = Color(0xFF14163A);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightOnSurface = Color(0xFF14163A);
  static const Color lightSurfaceContainer = Color(0xFFE7E0FF);
  static const Color lightOnSurfaceContainer = Color(0xFF14163A);
  static const Color lightSurfaceContainerLow = Color(0xFFFAF8FF);
  static const Color lightPrimary = Color(0xFF6C4CF1);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightSecondary = Color(0xFF14163A);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightOutline = Color(0xFF5E6282);
  static const Color lightOutlineVariant = Color(0xFFDDD6FE);

  // Dark palette (no pure #000000)
  static const Color darkBackground = Color(0xFF0B0D24);
  static const Color darkOnBackground = Color(0xFFEEF0FF);
  static const Color darkSurface = Color(0xFF161A3A);
  static const Color darkOnSurface = Color(0xFFEEF0FF);
  static const Color darkSurfaceContainer = Color(0xFF1F244D);
  static const Color darkOnSurfaceContainer = Color(0xFFEEF0FF);
  static const Color darkSurfaceContainerLow = Color(0xFF111430);
  static const Color darkPrimary = Color(0xFF9B85FF);
  static const Color darkOnPrimary = Color(0xFF0B0D24);
  static const Color darkSecondary = Color(0xFF23295C);
  static const Color darkOnSecondary = Color(0xFFEEF0FF);
  static const Color darkOutline = Color(0xFF9BA1C4);
  static const Color darkOutlineVariant = Color(0xFF2C3366);
}

/// Custom theme extension carrying EchoClass tokens beyond Material [ColorScheme].
@immutable
class EchoColors extends ThemeExtension<EchoColors> {
  const EchoColors({
    required this.accent,
    required this.onAccent,
    required this.gradientStart,
    required this.gradientEnd,
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
    required this.error,
    required this.onError,
    required this.background,
    required this.onBackground,
    required this.surface,
    required this.onSurface,
    required this.surfaceContainer,
    required this.onSurfaceContainer,
    required this.surfaceContainerLow,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.outline,
    required this.outlineVariant,
    required this.isDark,
  });

  final Color accent;
  final Color onAccent;
  final Color gradientStart;
  final Color gradientEnd;
  final Color success;
  final Color onSuccess;
  final Color warning;
  final Color onWarning;
  final Color error;
  final Color onError;
  final Color background;
  final Color onBackground;
  final Color surface;
  final Color onSurface;
  final Color surfaceContainer;
  final Color onSurfaceContainer;
  final Color surfaceContainerLow;
  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color onSecondary;
  final Color outline;
  final Color outlineVariant;
  final bool isDark;

  static const EchoColors light = EchoColors(
    accent: AppColors.accent,
    onAccent: AppColors.onAccent,
    gradientStart: AppColors.gradientStart,
    gradientEnd: AppColors.gradientEnd,
    success: AppColors.success,
    onSuccess: AppColors.onSuccess,
    warning: AppColors.warning,
    onWarning: AppColors.onWarning,
    error: AppColors.error,
    onError: AppColors.onError,
    background: AppColors.lightBackground,
    onBackground: AppColors.lightOnBackground,
    surface: AppColors.lightSurface,
    onSurface: AppColors.lightOnSurface,
    surfaceContainer: AppColors.lightSurfaceContainer,
    onSurfaceContainer: AppColors.lightOnSurfaceContainer,
    surfaceContainerLow: AppColors.lightSurfaceContainerLow,
    primary: AppColors.lightPrimary,
    onPrimary: AppColors.lightOnPrimary,
    secondary: AppColors.lightSecondary,
    onSecondary: AppColors.lightOnSecondary,
    outline: AppColors.lightOutline,
    outlineVariant: AppColors.lightOutlineVariant,
    isDark: false,
  );

  static const EchoColors dark = EchoColors(
    accent: AppColors.accent,
    onAccent: AppColors.onAccent,
    gradientStart: AppColors.gradientStart,
    gradientEnd: AppColors.gradientEnd,
    success: AppColors.success,
    onSuccess: AppColors.onSuccess,
    warning: AppColors.warning,
    onWarning: AppColors.onWarning,
    error: AppColors.error,
    onError: AppColors.onError,
    background: AppColors.darkBackground,
    onBackground: AppColors.darkOnBackground,
    surface: AppColors.darkSurface,
    onSurface: AppColors.darkOnSurface,
    surfaceContainer: AppColors.darkSurfaceContainer,
    onSurfaceContainer: AppColors.darkOnSurfaceContainer,
    surfaceContainerLow: AppColors.darkSurfaceContainerLow,
    primary: AppColors.darkPrimary,
    onPrimary: AppColors.darkOnPrimary,
    secondary: AppColors.darkSecondary,
    onSecondary: AppColors.darkOnSecondary,
    outline: AppColors.darkOutline,
    outlineVariant: AppColors.darkOutlineVariant,
    isDark: true,
  );

  @override
  EchoColors copyWith({
    Color? accent,
    Color? onAccent,
    Color? gradientStart,
    Color? gradientEnd,
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
    Color? error,
    Color? onError,
    Color? background,
    Color? onBackground,
    Color? surface,
    Color? onSurface,
    Color? surfaceContainer,
    Color? onSurfaceContainer,
    Color? surfaceContainerLow,
    Color? primary,
    Color? onPrimary,
    Color? secondary,
    Color? onSecondary,
    Color? outline,
    Color? outlineVariant,
    bool? isDark,
  }) {
    return EchoColors(
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      gradientStart: gradientStart ?? this.gradientStart,
      gradientEnd: gradientEnd ?? this.gradientEnd,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      background: background ?? this.background,
      onBackground: onBackground ?? this.onBackground,
      surface: surface ?? this.surface,
      onSurface: onSurface ?? this.onSurface,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      onSurfaceContainer: onSurfaceContainer ?? this.onSurfaceContainer,
      surfaceContainerLow: surfaceContainerLow ?? this.surfaceContainerLow,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      outline: outline ?? this.outline,
      outlineVariant: outlineVariant ?? this.outlineVariant,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  EchoColors lerp(covariant ThemeExtension<EchoColors>? other, double t) {
    if (other is! EchoColors) return this;
    return EchoColors(
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      gradientStart: Color.lerp(gradientStart, other.gradientStart, t)!,
      gradientEnd: Color.lerp(gradientEnd, other.gradientEnd, t)!,
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      background: Color.lerp(background, other.background, t)!,
      onBackground: Color.lerp(onBackground, other.onBackground, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      surfaceContainer: Color.lerp(surfaceContainer, other.surfaceContainer, t)!,
      onSurfaceContainer:
          Color.lerp(onSurfaceContainer, other.onSurfaceContainer, t)!,
      surfaceContainerLow:
          Color.lerp(surfaceContainerLow, other.surfaceContainerLow, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      onSecondary: Color.lerp(onSecondary, other.onSecondary, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      outlineVariant: Color.lerp(outlineVariant, other.outlineVariant, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension EchoColorsContext on BuildContext {
  EchoColors get echoColors =>
      Theme.of(this).extension<EchoColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? EchoColors.dark
          : EchoColors.light);
}
