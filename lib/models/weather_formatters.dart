double celsiusToFahrenheit(double c) => (c * 9 / 5) + 32;

String formatTemperature(double celsius, bool useCelsius) {
  final double value = useCelsius ? celsius : celsiusToFahrenheit(celsius);
  final String unit = useCelsius ? 'C' : 'F';
  return '${value.toStringAsFixed(1)}°$unit';
}
