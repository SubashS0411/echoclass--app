import 'package:flutter/material.dart';

/// EchoClass border radius tokens matching Stitch tailwind.config overrides.
///
/// Note: Unlike stock Tailwind, `lg` is 24px, `md` is 16px, and `xl` is 28px.
abstract final class AppRadii {
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 28;
  static const double full = 9999;

  static const BorderRadius radiusSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius radiusMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius radiusLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius radiusXl = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius radiusFull =
      BorderRadius.all(Radius.circular(full));
}
