import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weatherapp/data/datasources/weather_remote_data_source.dart';
import 'package:weatherapp/data/mappers/weather_response_mapper.dart';
import 'package:weatherapp/data/repositories/weather_repository_impl.dart';
import 'package:weatherapp/domain/entities/daily_forecast.dart';
import 'package:weatherapp/domain/entities/weather_data.dart';

class _MockWeatherRemoteDataSource extends Mock
    implements WeatherRemoteDataSource {}

class _MockWeatherResponseMapper extends Mock
    implements WeatherResponseMapper {}

void main() {
  late _MockWeatherRemoteDataSource remote;
  late _MockWeatherResponseMapper mapper;
  late WeatherRepositoryImpl repository;

  setUp(() {
    remote = _MockWeatherRemoteDataSource();
    mapper = _MockWeatherResponseMapper();
    repository = WeatherRepositoryImpl(
      remoteDataSource: remote,
      mapper: mapper,
    );
  });

  test(
    'fetchWeatherByCity calls remote and mapper then returns bundle',
    () async {
      final Map<String, dynamic> location = <String, dynamic>{
        'lat': 51.5073,
        'lon': -0.1276,
        'name': 'London',
      };
      final Map<String, dynamic> currentJson = <String, dynamic>{
        'name': 'London',
      };
      final Map<String, dynamic> forecastJson = <String, dynamic>{
        'list': <dynamic>[],
      };
      final WeatherData mappedCurrent = WeatherData(
        cityName: 'London',
        temperatureC: 12,
        condition: 'Cloudy',
        iconCode: '04d',
        humidity: 80,
        windSpeedMs: 3.0,
      );
      final List<DailyForecast> mappedForecast = <DailyForecast>[
        DailyForecast(
          label: 'Mon',
          minTempC: 10,
          maxTempC: 15,
          iconCode: '04d',
        ),
      ];

      when(
        () => remote.getLocationByCity('London'),
      ).thenAnswer((_) async => location);
      when(
        () => remote.getCurrentWeather(51.5073, -0.1276),
      ).thenAnswer((_) async => currentJson);
      when(
        () => remote.getForecast5(51.5073, -0.1276),
      ).thenAnswer((_) async => forecastJson);
      when(
        () => mapper.mapCurrentWeather(currentJson, fallbackCityName: 'London'),
      ).thenReturn(mappedCurrent);
      when(
        () => mapper.mapForecast5Day(forecastJson),
      ).thenReturn(mappedForecast);

      final result = await repository.fetchWeatherByCity(' London ');

      expect(result.current.cityName, 'London');
      expect(result.forecast.length, 1);
      verify(() => remote.getLocationByCity('London')).called(1);
      verify(() => remote.getCurrentWeather(51.5073, -0.1276)).called(1);
      verify(() => remote.getForecast5(51.5073, -0.1276)).called(1);
      verify(
        () => mapper.mapCurrentWeather(currentJson, fallbackCityName: 'London'),
      ).called(1);
      verify(() => mapper.mapForecast5Day(forecastJson)).called(1);
    },
  );
}
