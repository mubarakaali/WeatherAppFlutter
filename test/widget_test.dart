// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:weatherapp/models/weather_models.dart';

void main() {
  test('Temperature conversion utility works', () {
    expect(celsiusToFahrenheit(0), 32);
    expect(formatTemperature(10, true), '10.0°C');
    expect(formatTemperature(10, false), '50.0°F');
  });
}
