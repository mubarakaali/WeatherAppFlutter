import 'package:flutter/material.dart';



class AppSettings {
  AppSettings({
    required this.useCelsius,
    required this.themeMode,
    required this.savedCities,
  });

  final bool useCelsius;
  final ThemeMode themeMode;
  final List<String> savedCities;

  AppSettings copyWith({
    bool? useCelsius,
    ThemeMode? themeMode,
    List<String>? savedCities,
  }) {
    return AppSettings(
      useCelsius: useCelsius ?? this.useCelsius,
      themeMode: themeMode ?? this.themeMode,
      savedCities: savedCities ?? this.savedCities,
    );
  }
}
