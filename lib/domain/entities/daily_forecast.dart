class DailyForecast {
  DailyForecast({
    required this.label,
    required this.minTempC,
    required this.maxTempC,
    required this.iconCode,
  });

  final String label;
  final double minTempC;
  final double maxTempC;
  final String iconCode;

  String get iconUrl => 'https://openweathermap.org/img/wn/$iconCode@2x.png';
}
