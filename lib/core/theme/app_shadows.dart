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

  static const List<BoxShadow> buttonPrimaryLight = [
    BoxShadow(
      color: Color(0x666C4CF1), // rgba(108, 76, 241, 0.4)
      blurRadius: 24,
      spreadRadius: -8,
      offset: Offset(0, 10),
    ),
  ];

  static const List<BoxShadow> buttonSecondaryLight = [
    BoxShadow(
      color: Color(0x5214163A), // rgba(20, 22, 58, 0.32)
      blurRadius: 24,
      spreadRadius: -8,
      offset: Offset(0, 10),
    ),
  ];

  static const List<BoxShadow> glassButtonLight = [
    BoxShadow(
      color: Color(0x4014163A), // rgba(20, 22, 58, 0.25)
      blurRadius: 20,
      spreadRadius: -6,
      offset: Offset(0, 8),
    ),
  ];

  static const List<BoxShadow> bottomSheetLight = [
    BoxShadow(
      color: Color(0x3314163A), // rgba(20, 22, 58, 0.2)
      blurRadius: 36,
      spreadRadius: -10,
      offset: Offset(0, -12),
    ),
  ];

  static const List<BoxShadow> scanLineGlow = [
    BoxShadow(
      color: Color(0xA622D3EE), // rgba(34, 211, 238, 0.65)
      blurRadius: 16,
      spreadRadius: 4,
    ),
  ];

  static const List<BoxShadow> shutterLight = [
    BoxShadow(
      color: Color(0x736C4CF1), // rgba(108, 76, 241, 0.45)
      blurRadius: 32,
      spreadRadius: -6,
      offset: Offset(0, 12),
    ),
  ];

  static const List<BoxShadow> analyzingImageLight = [
    BoxShadow(
      color: Color(0x476C4CF1), // rgba(108, 76, 241, 0.28)
      blurRadius: 40,
      spreadRadius: -12,
      offset: Offset(0, 18),
    ),
  ];

  static const List<BoxShadow> none = [];
}
