import 'package:flutter/material.dart';

/// EchoClass motion timings and curves from Stitch DESIGN.md.
abstract final class AppMotion {
  static const Duration stateChange = Duration(milliseconds: 120);
  static const Duration surfaceEnter = Duration(milliseconds: 280);
  static const Duration surfaceExit = Duration(milliseconds: 180);

  static const Curve stateChangeCurve = Cubic(0.2, 0, 0, 1);
  static const Curve surfaceEnterCurve = Cubic(0.2, 0, 0, 1);
  static const Curve surfaceExitCurve = Cubic(0.3, 0, 1, 1);
}
