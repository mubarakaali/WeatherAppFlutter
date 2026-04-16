import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../domain/entities/daily_forecast.dart';
import '../../../../models/weather_formatters.dart';

class TemperatureChart extends StatelessWidget {
  const TemperatureChart({
    super.key,
    required this.forecast,
    required this.useCelsius,
  });

  final List<DailyForecast> forecast;
  final bool useCelsius;

  @override
  Widget build(BuildContext context) {
    if (forecast.isEmpty) {
      return const SizedBox(
        height: 220,
        child: Center(child: Text('No chart data yet.')),
      );
    }
    final List<double> values = forecast
        .map(
          (DailyForecast day) =>
              useCelsius ? day.maxTempC : celsiusToFahrenheit(day.maxTempC),
        )
        .toList();
    final double minY =
        values.reduce((double a, double b) => a < b ? a : b) - 2;
    final double maxY =
        values.reduce((double a, double b) => a > b ? a : b) + 2;
    return SizedBox(
      height: 240,
      child: LineChart(
        LineChartData(
          minY: minY,
          maxY: maxY,
          gridData: FlGridData(show: true, drawVerticalLine: false),
          borderData: FlBorderData(
            show: true,
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          titlesData: FlTitlesData(
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (double value, TitleMeta meta) {
                  final int index = value.toInt();
                  if (index < 0 || index >= forecast.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      forecast[index].label,
                      style: const TextStyle(fontSize: 11),
                    ),
                  );
                },
              ),
            ),
          ),
          lineBarsData: <LineChartBarData>[
            LineChartBarData(
              spots: values.asMap().entries.map((MapEntry<int, double> e) {
                return FlSpot(e.key.toDouble(), e.value);
              }).toList(),
              isCurved: true,
              barWidth: 3,
              dotData: const FlDotData(show: true),
              color: Theme.of(context).colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }
}
