import '../entities/weather_bundle.dart';

abstract class WeatherRepository {
  Future<WeatherBundle> fetchWeatherByCity(String cityName);
}
