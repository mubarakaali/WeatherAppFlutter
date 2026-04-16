class WeatherData {
  WeatherData({
    required this.cityName,
    required this.temperatureC,
    required this.condition,
    required this.iconCode,
    required this.humidity,
    required this.windSpeedMs,
  });

  final String cityName;
  final double temperatureC;
  final String condition;
  final String iconCode;
  final int humidity;
  final double windSpeedMs;

  String get iconUrl => 'https://openweathermap.org/img/wn/$iconCode@2x.png';
}
