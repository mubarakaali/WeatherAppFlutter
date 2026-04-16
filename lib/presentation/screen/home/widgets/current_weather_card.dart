import 'package:flutter/material.dart';

import '../../../../domain/entities/weather_data.dart';
import '../../../../models/weather_formatters.dart';

class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({
    super.key,
    required this.weather,
    required this.useCelsius,
  });

  final WeatherData weather;
  final bool useCelsius;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              weather.cityName,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Image.network(
                  weather.iconUrl,
                  width: 72,
                  height: 72,
                  errorBuilder:
                      (
                        BuildContext context,
                        Object error,
                        StackTrace? stackTrace,
                      ) => const Icon(Icons.wb_cloudy_outlined, size: 64),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      formatTemperature(weather.temperatureC, useCelsius),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    Text(weather.condition),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 20,
              runSpacing: 8,
              children: <Widget>[
                Text('Humidity: ${weather.humidity}%'),
                Text('Wind: ${weather.windSpeedMs.toStringAsFixed(1)} m/s'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
