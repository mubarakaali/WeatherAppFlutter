import '../../domain/entities/daily_forecast.dart';
import '../../domain/entities/weather_data.dart';

class WeatherResponseMapper {
  const WeatherResponseMapper();

  WeatherData mapCurrentWeather(
    Map<String, dynamic> json, {
    required String fallbackCityName,
  }) {
    final List<dynamic> weatherList = json['weather'] as List<dynamic>;
    final Map<String, dynamic> weather =
        weatherList.first as Map<String, dynamic>;
    final Map<String, dynamic> main = json['main'] as Map<String, dynamic>;

    final String? description = weather['description'] as String?;
    final String? mainCode = weather['main'] as String?;
    final String conditionLabel =
        (description != null && description.isNotEmpty)
        ? _capitalizeWords(description)
        : (mainCode ?? 'Unknown');

    final Map<String, dynamic>? windMap = json['wind'] as Map<String, dynamic>?;
    final double windSpeed = (windMap?['speed'] as num?)?.toDouble() ?? 0.0;

    return WeatherData(
      cityName: (json['name'] as String?) ?? fallbackCityName,
      temperatureC: (main['temp'] as num).toDouble(),
      condition: conditionLabel,
      iconCode: (weather['icon'] as String?) ?? '01d',
      humidity: (main['humidity'] as num).toInt(),
      windSpeedMs: windSpeed,
    );
  }

  List<DailyForecast> mapForecast5Day(Map<String, dynamic> json) {
    final List<dynamic> list = json['list'] as List<dynamic>? ?? <dynamic>[];
    final Map<String, dynamic>? city = json['city'] as Map<String, dynamic>?;
    final int timezoneOffsetSeconds = (city?['timezone'] as num?)?.toInt() ?? 0;

    final Map<String, List<Map<String, dynamic>>> byDate =
        <String, List<Map<String, dynamic>>>{};

    for (final dynamic item in list) {
      final Map<String, dynamic> map = item as Map<String, dynamic>;
      final int dt = (map['dt'] as num).toInt();
      final DateTime utc = DateTime.fromMillisecondsSinceEpoch(
        dt * 1000,
        isUtc: true,
      );
      final DateTime local = utc.add(Duration(seconds: timezoneOffsetSeconds));
      final String key =
          '${local.year.toString().padLeft(4, '0')}-'
          '${local.month.toString().padLeft(2, '0')}-'
          '${local.day.toString().padLeft(2, '0')}';
      byDate.putIfAbsent(key, () => <Map<String, dynamic>>[]).add(map);
    }

    final List<String> sortedKeys = byDate.keys.toList()..sort();
    return sortedKeys.take(5).map((String dateKey) {
      final List<Map<String, dynamic>> entries = byDate[dateKey]!;
      double minTemp = double.infinity;
      double maxTemp = -double.infinity;
      String iconCode = '01d';
      Map<String, dynamic>? closestToNoon;
      int bestNoonDistance = 24;

      for (final Map<String, dynamic> entry in entries) {
        final Map<String, dynamic> main = entry['main'] as Map<String, dynamic>;
        final double tempMin = (main['temp_min'] as num).toDouble();
        final double tempMax = (main['temp_max'] as num).toDouble();
        if (tempMin < minTemp) {
          minTemp = tempMin;
        }
        if (tempMax > maxTemp) {
          maxTemp = tempMax;
        }

        final int dt = (entry['dt'] as num).toInt();
        final DateTime utc = DateTime.fromMillisecondsSinceEpoch(
          dt * 1000,
          isUtc: true,
        );
        final DateTime local = utc.add(
          Duration(seconds: timezoneOffsetSeconds),
        );
        final int distance = (local.hour - 12).abs();
        if (distance < bestNoonDistance) {
          bestNoonDistance = distance;
          closestToNoon = entry;
        }
      }

      final Map<String, dynamic> iconSource = closestToNoon ?? entries.first;
      final List<dynamic> weatherList =
          iconSource['weather'] as List<dynamic>? ?? <dynamic>[];
      if (weatherList.isNotEmpty) {
        final Map<String, dynamic> firstWeather =
            weatherList.first as Map<String, dynamic>;
        iconCode = firstWeather['icon'] as String? ?? iconCode;
      }

      final List<String> parts = dateKey.split('-');
      final DateTime localDate = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );

      return DailyForecast(
        label: _weekdayShort(localDate.weekday),
        minTempC: minTemp,
        maxTempC: maxTemp,
        iconCode: iconCode,
      );
    }).toList();
  }

  String _capitalizeWords(String input) {
    return input
        .split(' ')
        .map(
          (String w) =>
              w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}',
        )
        .join(' ');
  }

  String _weekdayShort(int weekday) {
    const List<String> labels = <String>[
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ];
    return labels[(weekday - 1).clamp(0, 6)];
  }
}
