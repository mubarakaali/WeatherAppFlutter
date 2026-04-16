import '../repositories/settings_repository.dart';

class ToggleSavedCityUseCase {
  ToggleSavedCityUseCase(this._repository);

  final SettingsRepository _repository;

  Future<List<String>> call(String cityName) {
    return _repository.toggleSavedCity(cityName);
  }
}
