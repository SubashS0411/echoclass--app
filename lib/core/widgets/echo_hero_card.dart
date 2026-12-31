import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Large violet hero action card matching Stitch Home "Scan an object".
class EchoHeroCard extends StatelessWidget {
  const EchoHeroCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.badgeLabel = 'AI Lens Ready',
    this.icon = Symbols.center_focus_strong,
    this.gradientEnd,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String badgeLabel;
  final IconData icon;

  /// Defaults to Stitch Home HTML (`gradient-start` -> `light-primary`).
  /// Pass [AppColors.gradientEnd] if the blue-end gradient is preferred.
  final Color? gradientEnd;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;
    final endColor = gradientEnd ?? AppColors.lightPrimary;

    final badgeContent = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: colors.accent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              badgeLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelSm(
                color: colors.isDark
                    ? AppColors.darkOnBackground
                    : AppColors.lightOnSurface,
              ),
            ),
          ),
        ],
      ),
    );

    final badge = colors.isDark
        ? ClipRRect(
            borderRadius: AppRadii.radiusFull,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: ColoredBox(
                color: AppColors.darkBackground.withValues(alpha: 0.6),
                child: badgeContent,
              ),
            ),
          )
        : DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.lightSurface,
              borderRadius: AppRadii.radiusFull,
            ),
            child: badgeContent,
          );

    return Semantics(
      button: true,
      label: '$title. $subtitle',
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadii.radiusLg,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colors.gradientStart, endColor],
          ),
          boxShadow: colors.isDark ? AppShadows.none : AppShadows.heroLight,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: AppRadii.radiusLg,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadii.radiusLg,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        badge,
                        const SizedBox(height: AppSpacing.xs + 2),
                        Text(
                          title,
                          style: AppTypography.headlineMd(
                            color: AppColors.lightOnPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          subtitle,
                          style: AppTypography.bodySm(
                            color: AppColors.lightOnPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  ClipOval(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: colors.isDark
                              ? AppColors.darkBackground.withValues(alpha: 0.25)
                              : AppColors.lightSurface.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          icon,
                          size: 28,
                          color: AppColors.lightOnPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
