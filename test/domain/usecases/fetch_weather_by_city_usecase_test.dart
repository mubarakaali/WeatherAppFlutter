import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weatherapp/domain/entities/daily_forecast.dart';
import 'package:weatherapp/domain/entities/weather_bundle.dart';
import 'package:weatherapp/domain/entities/weather_data.dart';
import 'package:weatherapp/domain/repositories/weather_repository.dart';
import 'package:weatherapp/domain/usecases/fetch_weather_by_city_usecase.dart';

class _MockWeatherRepository extends Mock implements WeatherRepository {}

void main() {
  late _MockWeatherRepository repository;
  late FetchWeatherByCityUseCase useCase;

  setUp(() {
    repository = _MockWeatherRepository();
    useCase = FetchWeatherByCityUseCase(repository);
  });

  test('delegates city fetch to repository', () async {
    final WeatherBundle expected = WeatherBundle(
      current: WeatherData(
        cityName: 'London',
        temperatureC: 10,
        condition: 'Cloudy',
        iconCode: '04d',
        humidity: 77,
        windSpeedMs: 3.1,
      ),
      forecast: <DailyForecast>[],
    );
    when(
      () => repository.fetchWeatherByCity('London'),
    ).thenAnswer((_) async => expected);

    final WeatherBundle result = await useCase('London');

    expect(result.current.cityName, 'London');
    verify(() => repository.fetchWeatherByCity('London')).called(1);
  });
}
