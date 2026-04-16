import 'package:flutter/material.dart';

import '../entities/app_settings.dart';



abstract class SettingsRepository {
  Future<AppSettings> loadSettings();
  Future<void> saveUseCelsius(bool value);
  Future<void> saveThemeMode(ThemeMode mode);
  Future<List<String>> toggleSavedCity(String cityName);
}
