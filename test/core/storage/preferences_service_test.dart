import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/storage/preferences_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<SharedPreferencesService> create([
    Map<String, Object> values = const {},
  ]) async {
    SharedPreferences.setMockInitialValues(values);
    return SharedPreferencesService(await SharedPreferences.getInstance());
  }

  test('has sensible defaults', () async {
    final prefs = await create();

    expect(prefs.onboardingSeen, isFalse);
    expect(prefs.themeMode, ThemeMode.system);
    expect(prefs.firstRunDone, isFalse);
  });

  test('round-trips values', () async {
    final prefs = await create();

    await prefs.setOnboardingSeen(true);
    await prefs.setThemeMode(ThemeMode.dark);
    await prefs.setFirstRunDone();

    expect(prefs.onboardingSeen, isTrue);
    expect(prefs.themeMode, ThemeMode.dark);
    expect(prefs.firstRunDone, isTrue);
  });

  test('invalid theme string falls back to system', () async {
    final prefs = await create({PreferenceKeys.themeMode: 'neon'});

    expect(prefs.themeMode, ThemeMode.system);
  });
}
