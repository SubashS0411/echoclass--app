import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/echo_progress_ring.dart';
import '../../domain/dashboard_models.dart';

/// "Continue learning" card with 56px SVG-matched progress ring from Stitch Home.
class ContinueLearningCard extends StatelessWidget {
  const ContinueLearningCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  final ContinueLearningItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;

    return Semantics(
      button: true,
      label: 'Continue learning ${item.title}, ${item.subtitle}',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadii.radiusLg,
          border: colors.isDark
              ? Border.all(color: colors.outlineVariant, width: 1)
              : null,
          boxShadow: colors.isDark ? AppShadows.none : AppShadows.cardLight,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: AppRadii.radiusLg,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadii.radiusLg,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  EchoProgressRing(progress: item.progress),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Continue learning',
                          style: AppTypography.labelSm(color: colors.primary),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleMd(color: colors.onSurface),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          item.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySm(color: colors.outline),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Icon(
                    Symbols.chevron_right,
                    size: 22,
                    color: colors.outline,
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
