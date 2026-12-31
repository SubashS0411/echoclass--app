import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_shadows.dart';

enum EchoScanBracketSize {
  compact(cornerLength: 16, strokeWidth: 2, cornerRadius: AppRadii.sm),
  medium(cornerLength: 20, strokeWidth: 3, cornerRadius: AppRadii.md),
  large(cornerLength: 40, strokeWidth: 4, cornerRadius: AppRadii.lg);

  const EchoScanBracketSize({
    required this.cornerLength,
    required this.strokeWidth,
    required this.cornerRadius,
  });

  final double cornerLength;
  final double strokeWidth;
  final double cornerRadius;
}

/// Cyan corner brackets matching Stitch Camera (`large`) and Analyzing (`medium`).
///
/// Honors `MediaQuery.disableAnimations` when [showScanLine] is enabled.
class EchoScanBrackets extends StatefulWidget {
  const EchoScanBrackets({
    super.key,
    this.bracketSize = EchoScanBracketSize.large,
    this.showScanLine = false,
    this.width,
    this.height,
    this.child,
  });

  final EchoScanBracketSize bracketSize;
  final bool showScanLine;
  final double? width;
  final double? height;
  final Widget? child;

  @override
  State<EchoScanBrackets> createState() => _EchoScanBracketsState();
}

class _EchoScanBracketsState extends State<EchoScanBrackets>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    _syncController();
  }

  @override
  void didUpdateWidget(covariant EchoScanBrackets oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showScanLine != widget.showScanLine) {
      _syncController();
      _syncAnimationPlayback();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimationPlayback();
  }

  void _syncController() {
    if (widget.showScanLine && _controller == null) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2600),
      );
    } else if (!widget.showScanLine && _controller != null) {
      _controller!.dispose();
      _controller = null;
    }
  }

  void _syncAnimationPlayback() {
    final controller = _controller;
    if (controller == null) return;
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations) {
      controller.stop();
      controller.value = 0.5;
    } else if (!controller.isAnimating) {
      controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;
    final controller = _controller;

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Stack(
        fit: widget.width != null && widget.height != null
            ? StackFit.expand
            : StackFit.loose,
        children: [
          if (widget.child != null) widget.child!,
          if (widget.showScanLine && controller != null)
            Positioned.fill(
              child: IgnorePointer(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final maxTravel = (constraints.maxHeight - 16)
                        .clamp(0.0, 128.0);
                    return AnimatedBuilder(
                      animation: controller,
                      builder: (context, child) {
                        final t = Curves.easeInOut.transform(controller.value);
                        final dy = (t - 0.5) * maxTravel;
                        return Center(
                          child: Transform.translate(
                            offset: Offset(0, dy),
                            child: child,
                          ),
                        );
                      },
                      child: Container(
                        height: 4,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: colors.accent,
                          boxShadow: AppShadows.scanLineGlow,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _ScanBracketsPainter(
                  color: colors.accent,
                  cornerLength: widget.bracketSize.cornerLength,
                  strokeWidth: widget.bracketSize.strokeWidth,
                  cornerRadius: widget.bracketSize.cornerRadius,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanBracketsPainter extends CustomPainter {
  const _ScanBracketsPainter({
    required this.color,
    required this.cornerLength,
    required this.strokeWidth,
    required this.cornerRadius,
  });

  final Color color;
  final double cornerLength;
  final double strokeWidth;
  final double cornerRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final half = strokeWidth / 2;
    final len = cornerLength.clamp(4.0, size.shortestSide / 2);
    final r = cornerRadius.clamp(0.0, len - half);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    final path = Path()
      // Top-left
      ..moveTo(half, len)
      ..lineTo(half, r + half)
      ..arcToPoint(
        Offset(r + half, half),
        radius: Radius.circular(r),
      )
      ..lineTo(len, half)
      // Top-right
      ..moveTo(w - len, half)
      ..lineTo(w - r - half, half)
      ..arcToPoint(
        Offset(w - half, r + half),
        radius: Radius.circular(r),
      )
      ..lineTo(w - half, len)
      // Bottom-right
      ..moveTo(w - half, h - len)
      ..lineTo(w - half, h - r - half)
      ..arcToPoint(
        Offset(w - r - half, h - half),
        radius: Radius.circular(r),
      )
      ..lineTo(w - len, h - half)
      // Bottom-left
      ..moveTo(len, h - half)
      ..lineTo(r + half, h - half)
      ..arcToPoint(
        Offset(half, h - r - half),
        radius: Radius.circular(r),
      )
      ..lineTo(half, h - len);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ScanBracketsPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.cornerLength != cornerLength ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.cornerRadius != cornerRadius;
  }
}
