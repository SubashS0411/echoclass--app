import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_radii.dart';

/// Rounded gradient linear progress bar matching Stitch `5. Analyzing`.
class EchoProgressBar extends StatelessWidget {
  const EchoProgressBar({
    super.key,
    required this.progress,
    this.height = 6,
  });

  /// Fraction from `0.0` to `1.0`.
  final double progress;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;
    final clamped = progress.clamp(0.0, 1.0);

    return Semantics(
      label: 'Analysis progress',
      value: '${(clamped * 100).round()}%',
      child: ClipRRect(
        borderRadius: AppRadii.radiusFull,
        child: Container(
          width: double.infinity,
          height: height,
          color: colors.surfaceContainer,
          alignment: Alignment.centerLeft,
          child: AnimatedFractionallySizedBox(
            duration: AppMotion.surfaceEnter,
            curve: AppMotion.surfaceEnterCurve,
            widthFactor: clamped,
            heightFactor: 1.0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: AppRadii.radiusFull,
                gradient: LinearGradient(
                  colors: [colors.gradientStart, colors.gradientEnd],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
