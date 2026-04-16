import '../repositories/settings_repository.dart';

class SaveUseCelsiusUseCase {
  SaveUseCelsiusUseCase(this._repository);

  final SettingsRepository _repository;

  Future<void> call(bool value) {
    return _repository.saveUseCelsius(value);
  }
}
