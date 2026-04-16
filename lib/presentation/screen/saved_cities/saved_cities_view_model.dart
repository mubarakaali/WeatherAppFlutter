import 'package:flutter/foundation.dart';

import '../app/app_view_model.dart';

class SavedCitiesViewModel extends ChangeNotifier {
  SavedCitiesViewModel(this._appViewModel) {
    _appViewModel.addListener(_relayUpdate);
  }

  final AppViewModel _appViewModel;

  List<String> get cities => _appViewModel.settings.savedCities;

  Future<void> removeCity(String cityName) async {
    await _appViewModel.toggleSavedCity(cityName);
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
