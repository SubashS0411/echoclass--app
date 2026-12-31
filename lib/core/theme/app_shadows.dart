import 'package:flutter/material.dart';

/// EchoClass elevation shadows matching Stitch Light Mode ambient violet glows
/// and Dark Mode dock shadows (dark cards use borders instead of shadows).
abstract final class AppShadows {
  static const List<BoxShadow> cardLight = [
    BoxShadow(
      color: Color(0x246C4CF1), // rgba(108, 76, 241, 0.14)
      blurRadius: 30,
      spreadRadius: -10,
      offset: Offset(0, 10),
    ),
  ];

  static const List<BoxShadow> chipDefaultLight = [
    BoxShadow(
      color: Color(0x1F6C4CF1), // rgba(108, 76, 241, 0.12)
      blurRadius: 14,
      spreadRadius: -4,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> searchLight = [
    BoxShadow(
      color: Color(0x1F6C4CF1), // rgba(108, 76, 241, 0.12)
      blurRadius: 24,
      spreadRadius: -8,
      offset: Offset(0, 8),
    ),
  ];

  static const List<BoxShadow> avatarLight = [
    BoxShadow(
      color: Color(0x336C4CF1), // rgba(108, 76, 241, 0.2)
      blurRadius: 18,
      spreadRadius: -4,
      offset: Offset(0, 6),
    ),
  ];

  static const List<BoxShadow> heroLight = [
    BoxShadow(
      color: Color(0x736C4CF1), // rgba(108, 76, 241, 0.45)
      blurRadius: 36,
      spreadRadius: -12,
      offset: Offset(0, 16),
    ),
  ];

  static const List<BoxShadow> dockLight = [
    BoxShadow(
      color: Color(0x6614163A), // rgba(20, 22, 58, 0.4)
      blurRadius: 36,
      spreadRadius: -10,
      offset: Offset(0, 16),
    ),
  ];

  static const List<BoxShadow> dockDark = [
    BoxShadow(
      color: Color(0xBF0B0D24), // rgba(11, 13, 36, 0.75)
      blurRadius: 36,
      spreadRadius: -10,
      offset: Offset(0, 16),
    ),
  ];

  static const List<BoxShadow> cameraFabLight = [
    BoxShadow(
      color: Color(0x8C6C4CF1), // rgba(108, 76, 241, 0.55)
      blurRadius: 24,
      spreadRadius: -4,
      offset: Offset(0, 10),
    ),
  ];

  static const List<BoxShadow> none = [];
}
