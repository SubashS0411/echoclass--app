import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

enum EchoStepStatus { completed, active, pending }

/// Step progress row matching Stitch `5. Analyzing` checklist items.
class EchoAnalysisStepRow extends StatelessWidget {
  const EchoAnalysisStepRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.status,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final EchoStepStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;

    final (Color circleBg, Color circleFg, Color titleFg, Color subFg, IconData shownIcon) =
        switch (status) {
      EchoStepStatus.completed => (
          colors.success.withValues(alpha: 0.15),
          colors.success,
          colors.onSurface,
          colors.outline,
          Symbols.check,
        ),
      EchoStepStatus.active => (
          colors.accent,
          colors.onAccent,
          colors.onSurface,
          colors.primary,
          icon,
        ),
      EchoStepStatus.pending => (
          colors.surfaceContainer,
          colors.outline,
          colors.outline,
          colors.outline,
          icon,
        ),
    };

    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: circleBg,
            shape: BoxShape.circle,
          ),
          child: Icon(shownIcon, size: 18, color: circleFg),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.titleMd(color: titleFg),
              ),
              Text(
                subtitle,
                style: AppTypography.bodySm(color: subFg),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
