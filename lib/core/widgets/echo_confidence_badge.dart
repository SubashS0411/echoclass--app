import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Qualitative match confidence required by AI rules (never a percentage).
enum ConfidenceLevel {
  high('High'),
  medium('Medium'),
  low('Low');

  const ConfidenceLevel(this.label);
  final String label;
}

/// Pill badge displaying `High`, `Medium`, or `Low` match confidence.
///
/// Strictly pairs `accent` cyan (`#22D3EE`) with `onAccent` (`#14163A`),
/// never white text.
class EchoConfidenceBadge extends StatelessWidget {
  const EchoConfidenceBadge({
    super.key,
    required this.level,
  });

  final ConfidenceLevel level;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;

    final (Color bg, Color fg) = switch (level) {
      ConfidenceLevel.high => (colors.accent, colors.onAccent),
      ConfidenceLevel.medium => (
          colors.surfaceContainer,
          colors.onSurfaceContainer,
        ),
      ConfidenceLevel.low => (
          colors.warning.withValues(alpha: 0.15),
          colors.onSurface,
        ),
    };

    return Semantics(
      label: '${level.label} confidence',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: AppRadii.radiusFull,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Text(
            level.label,
            maxLines: 1,
            softWrap: false,
            style: AppTypography.labelSm(color: fg),
          ),
        ),
      ),
    );
  }
}
