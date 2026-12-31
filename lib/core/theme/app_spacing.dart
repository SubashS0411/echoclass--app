import 'package:flutter/material.dart';

/// EchoClass spacing tokens (8pt rhythm with 4px micro-step).
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double x2l = 48;

  static const double minTouchTarget = 48;
  static const double maxPhoneWidth = 390;
  static const double maxDockWidth = 358;
  static const EdgeInsets pageHorizontal = EdgeInsets.symmetric(horizontal: md);
}
