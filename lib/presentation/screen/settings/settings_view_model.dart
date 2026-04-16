import 'package:flutter/material.dart';

import '../app/app_view_model.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel(this._appViewModel) {
    _appViewModel.addListener(_relayUpdate);
  }

  final AppViewModel _appViewModel;

  bool get useCelsius => _appViewModel.settings.useCelsius;
  ThemeMode get themeMode => _appViewModel.settings.themeMode;

  Future<void> setUseCelsius(bool value) {
    return _appViewModel.setUseCelsius(value);
  }

  Future<void> setThemeMode(ThemeMode mode) {
    return _appViewModel.setThemeMode(mode);
  }

  void _relayUpdate() {
    notifyListeners();
  }

  @override
  void dispose() {
    _appViewModel.removeListener(_relayUpdate);
    super.dispose();
  }
}
