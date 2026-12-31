import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_radii.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

enum ExplanationLevel { beginner, advanced }

/// 2-option segmented toggle matching Stitch `Beginner | Advanced` control.
class EchoLevelToggle extends StatelessWidget {
  const EchoLevelToggle({
    super.key,
    required this.value,
    required this.onChanged,
    this.beginnerLabel = 'Beginner',
    this.advancedLabel = 'Advanced',
  });

  final ExplanationLevel value;
  final ValueChanged<ExplanationLevel> onChanged;
  final String beginnerLabel;
  final String advancedLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppRadii.radiusFull,
        border: Border.all(color: colors.outlineVariant, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Row(
          children: [
            Expanded(
              child: _SegmentButton(
                label: beginnerLabel,
                selected: value == ExplanationLevel.beginner,
                colors: colors,
                onTap: () => onChanged(ExplanationLevel.beginner),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: _SegmentButton(
                label: advancedLabel,
                selected: value == ExplanationLevel.advanced,
                colors: colors,
                onTap: () => onChanged(ExplanationLevel.advanced),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final EchoColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = selected ? colors.primary : Colors.transparent;
    final fgColor = selected ? colors.onPrimary : colors.outline;

    return Semantics(
      button: true,
      toggled: selected,
      label: label,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: AppMotion.stateChange,
        curve: AppMotion.stateChangeCurve,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: AppRadii.radiusFull,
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
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Center(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
