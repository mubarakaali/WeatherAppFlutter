import 'package:flutter/material.dart';

import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_data_source.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._localDataSource);

  final SettingsLocalDataSource _localDataSource;

  @override
  Future<AppSettings> loadSettings() async {
    final bool useCelsius = await _localDataSource.getUseCelsius();
    final ThemeMode themeMode = await _localDataSource.getThemeMode();
    final List<String> savedCities = await _localDataSource.getSavedCities();
    return AppSettings(
      useCelsius: useCelsius,
      themeMode: themeMode,
      savedCities: savedCities,
    );
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) {
    return _localDataSource.setThemeMode(mode);
  }

  @override
  Future<void> saveUseCelsius(bool value) {
    return _localDataSource.setUseCelsius(value);
  }

  @override
  Future<List<String>> toggleSavedCity(String cityName) {
    return _localDataSource.toggleSavedCity(cityName);
  }
}
