import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsLocalDataSource {
  static const String _useCelsiusKey = 'useCelsius';
  static const String _themeKey = 'themeMode';
  static const String _savedCitiesKey = 'savedCities';

  Future<bool> getUseCelsius() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_useCelsiusKey) ?? true;
  }

  Future<void> setUseCelsius(bool value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_useCelsiusKey, value);
  }

  Future<ThemeMode> getThemeMode() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String value = prefs.getString(_themeKey) ?? 'system';
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(_themeKey, value);
  }

  Future<List<String>> getSavedCities() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_savedCitiesKey) ?? <String>[];
  }

  Future<List<String>> toggleSavedCity(String cityName) async {
    final String normalized = cityName.trim();
    final List<String> current = await getSavedCities();
    final List<String> updated = List<String>.from(current);
    final bool exists = updated.any(
      (String city) => city.toLowerCase() == normalized.toLowerCase(),
    );
    if (exists) {
      updated.removeWhere(
        (String city) => city.toLowerCase() == normalized.toLowerCase(),
      );
    } else {
      updated.add(normalized);
    }
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_savedCitiesKey, updated);
    return updated;
  }
}
