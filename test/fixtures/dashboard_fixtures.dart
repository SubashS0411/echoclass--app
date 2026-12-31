import 'dart:io';

import 'package:echoclass/core/constants/app_categories.dart';
import 'package:echoclass/features/home/domain/dashboard_models.dart';
import 'package:flutter/material.dart';

/// Test-only Stitch fixture data. Never import this from `lib/`.
abstract final class DashboardFixtures {
  static MemoryImage _img(String filename) =>
      MemoryImage(File('test/fixtures/images/$filename').readAsBytesSync());

  static DashboardUser stitchUser() => DashboardUser(
        displayName: 'Aarav Sharma',
        avatarProvider: _img('student_avatar.jpg'),
      );

  static ContinueLearningItem stitchContinueLearning() =>
      const ContinueLearningItem(
        scanId: 'scan-motor',
        title: '3-Phase Induction Motor',
        subtitle: 'Rotor slip & torque curve',
        progress: 0.72,
      );

  static List<DashboardScanItem> stitchScans() => [
        DashboardScanItem(
          id: 'scan-motor',
          title: 'Induction Motor',
          category: ScanCategory.machines,
          relativeTimeLabel: '2h ago',
          imageProvider: _img('motor_lab_photo.jpg'),
        ),
        DashboardScanItem(
          id: 'scan-arduino',
          title: 'Arduino Uno R3',
          category: ScanCategory.electronics,
          relativeTimeLabel: '1d ago',
          imageProvider: _img('arduino_photo.jpg'),
        ),
        DashboardScanItem(
          id: 'scan-pump',
          title: 'Centrifugal Pump',
          category: ScanCategory.machines,
          relativeTimeLabel: '3d ago',
          imageProvider: _img('centrifugal_pump_photo.jpg'),
        ),
        DashboardScanItem(
          id: 'scan-scope',
          title: 'DSO Oscilloscope',
          category: ScanCategory.electronics,
          relativeTimeLabel: '5d ago',
          imageProvider: _img('oscilloscope_photo.jpg'),
        ),
      ];
}
