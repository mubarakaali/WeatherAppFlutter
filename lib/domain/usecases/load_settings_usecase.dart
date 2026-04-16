import '../entities/app_settings.dart';
import '../repositories/settings_repository.dart';

class LoadSettingsUseCase {
  LoadSettingsUseCase(this._repository);

  final SettingsRepository _repository;

  Future<AppSettings> call() {
    return _repository.loadSettings();
  }
}
