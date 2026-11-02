import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class PreferencesService {
  bool get onboardingSeen;
  Future<void> setOnboardingSeen(bool value);

  ThemeMode get themeMode;
  Future<void> setThemeMode(ThemeMode mode);

  bool get firstRunDone;
  Future<void> setFirstRunDone();
}

abstract final class PreferenceKeys {
  static const onboardingSeen = 'onboarding_seen';
  static const themeMode = 'theme_mode';
  static const firstRunDone = 'first_run_done';
}

final class SharedPreferencesService implements PreferencesService {
  const SharedPreferencesService(this._prefs);

  final SharedPreferences _prefs;

  @override
  bool get onboardingSeen =>
      _prefs.getBool(PreferenceKeys.onboardingSeen) ?? false;

  @override
  // OnboardingCubit continues even if this write fails. That is safe only
  // because legacy SharedPreferences updates its in-memory cache before the
  // platform write, so the onboarding guard still reads true. Revisit if this
  // moves to SharedPreferencesAsync (no cache).
  Future<void> setOnboardingSeen(bool value) =>
      _prefs.setBool(PreferenceKeys.onboardingSeen, value);

  @override
  ThemeMode get themeMode {
    final raw = _prefs.getString(PreferenceKeys.themeMode);
    return ThemeMode.values.asNameMap()[raw] ?? ThemeMode.system;
  }

  @override
  Future<void> setThemeMode(ThemeMode mode) =>
      _prefs.setString(PreferenceKeys.themeMode, mode.name);

  @override
  bool get firstRunDone => _prefs.getBool(PreferenceKeys.firstRunDone) ?? false;

  @override
  Future<void> setFirstRunDone() =>
      _prefs.setBool(PreferenceKeys.firstRunDone, true);
}
