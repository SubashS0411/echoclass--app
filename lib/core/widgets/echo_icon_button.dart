import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';

enum EchoIconButtonVariant { surface, container, glass }

/// Circular `48×48` icon button matching Stitch Camera, Result, and Header controls.
class EchoIconButton extends StatelessWidget {
  const EchoIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.variant = EchoIconButtonVariant.surface,
    this.selected = false,
    this.iconSize = 22,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final EchoIconButtonVariant variant;
  final bool selected;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;
    final enabled = onPressed != null;

    final Color bgColor;
    final Color fgColor;
    Border? border;
    List<BoxShadow> shadows = AppShadows.none;

    if (selected) {
      bgColor = colors.primary;
      fgColor = colors.onPrimary;
    } else {
      switch (variant) {
        case EchoIconButtonVariant.surface:
          bgColor = colors.surface;
          fgColor = colors.onSurface;
          border = colors.isDark
              ? Border.all(color: colors.outlineVariant, width: 1)
              : null;
          shadows = colors.isDark ? AppShadows.none : AppShadows.chipDefaultLight;
        case EchoIconButtonVariant.container:
          bgColor = colors.surfaceContainer;
          fgColor = colors.onSurfaceContainer;
        case EchoIconButtonVariant.glass:
          bgColor = colors.surface.withValues(alpha: colors.isDark ? 0.75 : 0.8);
          fgColor = colors.onSurface;
          border = colors.isDark
              ? Border.all(color: colors.outlineVariant, width: 1)
              : null;
          shadows =
              colors.isDark ? AppShadows.none : AppShadows.glassButtonLight;
      }
    }

    Widget buttonBody = AnimatedContainer(
      duration: AppMotion.stateChange,
      curve: AppMotion.stateChangeCurve,
      width: AppSpacing.minTouchTarget,
      height: AppSpacing.minTouchTarget,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        border: border,
        boxShadow: variant == EchoIconButtonVariant.glass
            ? AppShadows.none
            : shadows,
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          customBorder: const CircleBorder(),
          child: Center(
            child: Icon(
              icon,
              size: iconSize,
              color: fgColor,
            ),
          ),
        ),
      ),
    );

    if (variant == EchoIconButtonVariant.glass) {
      buttonBody = DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: shadows,
        ),
        child: ClipOval(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: buttonBody,
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      enabled: enabled,
      toggled: selected,
      label: semanticLabel,
      child: Tooltip(
        message: semanticLabel,
        child: Opacity(
          opacity: enabled ? 1.0 : 0.4,
          child: buttonBody,
        ),
      ),
    );
  }
}
