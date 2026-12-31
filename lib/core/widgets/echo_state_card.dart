import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'echo_button.dart';

enum EchoStateTone { error, warning, primary, success }

/// Centered error / recovery / empty state card matching Stitch `12. States`.
class EchoStateCard extends StatelessWidget {
  const EchoStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onRetry,
    this.tone = EchoStateTone.error,
    this.badge,
    this.secondaryLabel,
    this.onSecondaryPressed,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback? onRetry;
  final EchoStateTone tone;
  final Widget? badge;
  final String? secondaryLabel;
  final VoidCallback? onSecondaryPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;

    final (Color iconBg, Color iconFg) = switch (tone) {
      EchoStateTone.error => (
          colors.error.withValues(alpha: 0.1),
          colors.error,
        ),
      EchoStateTone.warning => (
          colors.warning.withValues(alpha: 0.15),
          colors.warning,
        ),
      EchoStateTone.primary => (colors.surfaceContainer, colors.primary),
      EchoStateTone.success => (
          colors.success.withValues(alpha: 0.15),
          colors.success,
        ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadii.radiusLg,
        border: colors.isDark
            ? Border.all(color: colors.outlineVariant, width: 1)
            : null,
        boxShadow: colors.isDark ? AppShadows.none : AppShadows.cardLight,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 32,
                color: iconFg,
              ),
            ),
            if (badge != null) ...[
              const SizedBox(height: AppSpacing.md),
              badge!,
            ],
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.headlineMd(color: colors.onSurface),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd(color: colors.outline),
            ),
            const SizedBox(height: AppSpacing.md),
            EchoButton(
              label: actionLabel,
              onPressed: onRetry,
            ),
            if (secondaryLabel != null && onSecondaryPressed != null) ...[
              const SizedBox(height: AppSpacing.xs),
              TextButton(
                onPressed: onSecondaryPressed,
                style: TextButton.styleFrom(
                  foregroundColor: colors.primary,
                  minimumSize: const Size(
                    AppSpacing.minTouchTarget,
                    AppSpacing.minTouchTarget,
                  ),
                ),
                child: Text(
                  secondaryLabel!,
                  textAlign: TextAlign.center,
                  style: AppTypography.labelMd(color: colors.primary),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
