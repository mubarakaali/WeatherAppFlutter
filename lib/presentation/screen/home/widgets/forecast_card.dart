import 'package:flutter/material.dart';

import '../../../../domain/entities/daily_forecast.dart';
import '../../../../models/weather_formatters.dart';

class ForecastCard extends StatelessWidget {
  const ForecastCard({super.key, required this.day, required this.useCelsius});

  final DailyForecast day;
  final bool useCelsius;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SizedBox(
        width: 120,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(day.label),
              const SizedBox(height: 6),
              Image.network(
                day.iconUrl,
                width: 40,
                height: 40,
                errorBuilder:
                    (
                      BuildContext context,
                      Object error,
                      StackTrace? stackTrace,
                    ) => const Icon(Icons.cloud_outlined),
              ),
              const SizedBox(height: 6),
              Text(
                '${formatTemperature(day.minTempC, useCelsius)} / '
                '${formatTemperature(day.maxTempC, useCelsius)}',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
