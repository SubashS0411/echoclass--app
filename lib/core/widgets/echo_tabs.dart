import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_radii.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Horizontal scrollable pill tabs matching Stitch `tabs-horizontal` (Result).
class EchoTabs extends StatelessWidget {
  const EchoTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    if (tabs.isEmpty) return const SizedBox.shrink();
    final colors = context.echoColors;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.xs),
            _EchoTabPill(
              label: tabs[i],
              selected: i == selectedIndex,
              colors: colors,
              onTap: () => onSelected(i),
            ),
          ],
        ],
      ),
    );
  }
}

class _EchoTabPill extends StatelessWidget {
  const _EchoTabPill({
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
    final bgColor = selected ? colors.surfaceContainer : Colors.transparent;
    final fgColor = selected ? colors.onSurfaceContainer : colors.outline;

    return Semantics(
      button: true,
      selected: selected,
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
                minWidth: AppSpacing.minTouchTarget,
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
