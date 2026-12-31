import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';

/// 80×80 camera shutter button matching Stitch `4. Camera` (Light & Dark).
class EchoShutterButton extends StatelessWidget {
  const EchoShutterButton({
    super.key,
    required this.onPressed,
    this.isBusy = false,
    this.semanticLabel = 'Scan object',
  });

  final VoidCallback? onPressed;
  final bool isBusy;
  final String semanticLabel;

  static const double diameter = 80;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;
    final enabled = onPressed != null && !isBusy;

    return Semantics(
      button: true,
      enabled: enabled,
      label: isBusy ? 'Scanning photo' : semanticLabel,
      excludeSemantics: true,
      child: AnimatedOpacity(
        opacity: enabled || isBusy ? 1.0 : 0.45,
        duration: AppMotion.stateChange,
        curve: AppMotion.stateChangeCurve,
        child: Container(
          width: diameter,
          height: diameter,
          padding: const EdgeInsets.all(AppSpacing.xs),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.surface,
            border: colors.isDark
                ? Border.all(color: colors.outlineVariant, width: 2)
                : null,
            boxShadow:
                colors.isDark ? AppShadows.none : AppShadows.shutterLight,
          ),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: enabled ? onPressed : null,
              customBorder: const CircleBorder(),
              child: Ink(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.isDark ? colors.primary : null,
                  gradient: colors.isDark
                      ? null
                      : LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [colors.gradientStart, colors.gradientEnd],
                        ),
                ),
                child: Center(
                  child: isBusy
                      ? SizedBox(
                          width: 26,
                          height: 26,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              colors.onPrimary,
                            ),
                          ),
                        )
                      : Icon(
                          Symbols.photo_camera,
                          size: 30,
                          color: colors.onPrimary,
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
