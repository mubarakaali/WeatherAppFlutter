import 'daily_forecast.dart';
import 'weather_data.dart';

class WeatherBundle {
  WeatherBundle({required this.current, required this.forecast});

  final WeatherData current;
  final List<DailyForecast> forecast;
}
