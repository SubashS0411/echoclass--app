import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Circular SVG-matched mastery/progress ring (`56×56`, `r=22`, stroke `5`).
class EchoProgressRing extends StatelessWidget {
  const EchoProgressRing({
    super.key,
    required this.progress,
    this.size = 56,
    this.label,
  });

  /// Normalized progress in `0.0..1.0`.
  final double progress;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;
    final clamped = progress.clamp(0.0, 1.0);
    final percentText = label ?? '${(clamped * 100).round()}%';

    return Semantics(
      label: 'Progress $percentText',
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size.square(size),
              painter: _RingPainter(
                progress: clamped,
                trackColor: colors.surfaceContainer,
                indicatorColor: colors.primary,
              ),
            ),
            Text(
              percentText,
              style: AppTypography.labelSm(
                color: colors.onSurface,
                tabular: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.indicatorColor,
  });

  final double progress;
  final Color trackColor;
  final Color indicatorColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = size.width / 56;
    final radius = 22 * scale;
    final strokeWidth = 5 * scale;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final arcPaint = Paint()
      ..color = indicatorColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.indicatorColor != indicatorColor;
  }
}
