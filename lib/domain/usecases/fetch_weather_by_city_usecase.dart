import '../entities/weather_bundle.dart';
import '../repositories/weather_repository.dart';

class FetchWeatherByCityUseCase {
  FetchWeatherByCityUseCase(this._repository);

  final WeatherRepository _repository;

  Future<WeatherBundle> call(String cityName) {
    return _repository.fetchWeatherByCity(cityName);
  }
}
