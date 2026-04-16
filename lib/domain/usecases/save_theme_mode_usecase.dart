import 'package:flutter/material.dart';

import '../repositories/settings_repository.dart';

class SaveThemeModeUseCase {
  SaveThemeModeUseCase(this._repository);

  final SettingsRepository _repository;

  Future<void> call(ThemeMode mode) {
    return _repository.saveThemeMode(mode);
  }
}
