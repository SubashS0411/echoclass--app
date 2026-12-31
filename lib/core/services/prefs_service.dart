import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Wrapper around [SharedPreferences] for local app preferences.
class PrefsService {
  const PrefsService(this._prefs);

  final SharedPreferences _prefs;

  static const String hasCompletedOnboardingKey = 'has_completed_onboarding';
  static const String themeModeKey = 'theme_mode';
  static const String hasAcceptedAiPhotoConsentKey =
      'has_accepted_ai_photo_consent';

  bool get hasCompletedOnboarding =>
      _prefs.getBool(hasCompletedOnboardingKey) ?? false;

  Future<bool> setHasCompletedOnboarding(bool value) =>
      _prefs.setBool(hasCompletedOnboardingKey, value);

  bool get hasAcceptedAiPhotoConsent =>
      _prefs.getBool(hasAcceptedAiPhotoConsentKey) ?? false;

  Future<bool> setHasAcceptedAiPhotoConsent(bool value) =>
      _prefs.setBool(hasAcceptedAiPhotoConsentKey, value);

  ThemeMode get themeMode {
    final stored = _prefs.getString(themeModeKey);
    return switch (stored) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.light,
    };
  }

  Future<bool> setThemeMode(ThemeMode mode) {
    final serialized = mode == ThemeMode.dark ? 'dark' : 'light';
    return _prefs.setString(themeModeKey, serialized);
  }
}
