import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_radii.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Filter pill chip matching Stitch `chip-filter-selected` / `chip-filter-default`.
class EchoChip extends StatelessWidget {
  const EchoChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;
    final bgColor = selected ? colors.primary : colors.surface;
    final fgColor = selected ? colors.onPrimary : colors.onSurface;
    final borderColor = selected
        ? Colors.transparent
        : (colors.isDark ? colors.outlineVariant : Colors.transparent);
    final shadows = (!selected && !colors.isDark)
        ? AppShadows.chipDefaultLight
        : AppShadows.none;

    return Semantics(
      button: true,
      toggled: selected,
      label: label,
      child: AnimatedContainer(
        duration: AppMotion.stateChange,
        curve: AppMotion.stateChangeCurve,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: AppRadii.radiusFull,
          border: Border.all(color: borderColor, width: 1),
          boxShadow: shadows,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: AppRadii.radiusFull,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadii.radiusFull,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.minTouchTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Center(
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    style: AppTypography.labelMd(color: fgColor),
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
