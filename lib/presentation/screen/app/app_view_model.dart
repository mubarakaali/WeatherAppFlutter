import 'package:flutter/material.dart';

import '../../../domain/entities/app_settings.dart';
import '../../../domain/usecases/load_settings_usecase.dart';
import '../../../domain/usecases/save_theme_mode_usecase.dart';
import '../../../domain/usecases/save_use_celsius_usecase.dart';
import '../../../domain/usecases/toggle_saved_city_usecase.dart';

class AppViewModel extends ChangeNotifier {
  AppViewModel({
    required LoadSettingsUseCase loadSettings,
    required SaveUseCelsiusUseCase saveUseCelsius,
    required SaveThemeModeUseCase saveThemeMode,
    required ToggleSavedCityUseCase toggleSavedCity,
  }) : _loadSettings = loadSettings,
       _saveUseCelsius = saveUseCelsius,
       _saveThemeMode = saveThemeMode,
       _toggleSavedCity = toggleSavedCity;

  final LoadSettingsUseCase _loadSettings;
  final SaveUseCelsiusUseCase _saveUseCelsius;
  final SaveThemeModeUseCase _saveThemeMode;
  final ToggleSavedCityUseCase _toggleSavedCity;

  AppSettings _settings = AppSettings(
    useCelsius: true,
    themeMode: ThemeMode.system,
    savedCities: <String>[],
  );
  bool _isReady = false;

  AppSettings get settings => _settings;
  bool get isReady => _isReady;

  Future<void> init() async {
    _settings = await _loadSettings();
    _isReady = true;
    notifyListeners();
  }

  Future<void> setUseCelsius(bool value) async {
    await _saveUseCelsius(value);
    _settings = _settings.copyWith(useCelsius: value);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _saveThemeMode(mode);
    _settings = _settings.copyWith(themeMode: mode);
    notifyListeners();
  }

  bool isCitySaved(String cityName) {
    return _settings.savedCities.any(
      (String city) => city.toLowerCase() == cityName.toLowerCase(),
    );
  }

  Future<void> toggleSavedCity(String cityName) async {
    final List<String> updated = await _toggleSavedCity(cityName);
    _settings = _settings.copyWith(savedCities: updated);
    notifyListeners();
  }
}
