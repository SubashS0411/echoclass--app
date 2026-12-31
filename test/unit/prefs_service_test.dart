import 'package:echoclass/core/services/prefs_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('PrefsService', () {
    test('returns defaults when keys are unset', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = PrefsService(prefs);

      expect(service.hasCompletedOnboarding, isFalse);
      expect(service.themeMode, ThemeMode.light);
    });

    test('persists onboarding completion and theme mode', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = PrefsService(prefs);

      await service.setHasCompletedOnboarding(true);
      await service.setThemeMode(ThemeMode.dark);

      expect(service.hasCompletedOnboarding, isTrue);
      expect(service.themeMode, ThemeMode.dark);

      await service.setThemeMode(ThemeMode.light);
      expect(service.themeMode, ThemeMode.light);
    });

    test('falls back to light theme for unexpected stored values', () async {
      SharedPreferences.setMockInitialValues({
        PrefsService.themeModeKey: 'invalid-value',
      });
      final prefs = await SharedPreferences.getInstance();
      final service = PrefsService(prefs);

      expect(service.themeMode, ThemeMode.light);
    });
  });
}
