import '../../domain/entities/weather_bundle.dart';
import '../../domain/repositories/weather_repository.dart';
import '../datasources/weather_remote_data_source.dart';
import '../mappers/weather_response_mapper.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  WeatherRepositoryImpl({
    required WeatherRemoteDataSource remoteDataSource,
    required WeatherResponseMapper mapper,
  }) : _remoteDataSource = remoteDataSource,
       _mapper = mapper;

  final WeatherRemoteDataSource _remoteDataSource;
  final WeatherResponseMapper _mapper;

  @override
  Future<WeatherBundle> fetchWeatherByCity(String cityName) async {
    final Map<String, dynamic> location = await _remoteDataSource
        .getLocationByCity(cityName.trim());
    final double lat = (location['lat'] as num).toDouble();
    final double lon = (location['lon'] as num).toDouble();
    final String resolvedCityName =
        (location['name'] as String?) ?? cityName.trim();

    final List<Map<String, dynamic>> responses =
        await Future.wait(<Future<Map<String, dynamic>>>[
          _remoteDataSource.getCurrentWeather(lat, lon),
          _remoteDataSource.getForecast5(lat, lon),
        ]);

    final current = _mapper.mapCurrentWeather(
      responses[0],
      fallbackCityName: resolvedCityName,
    );
    final forecast = _mapper.mapForecast5Day(responses[1]);
    return WeatherBundle(current: current, forecast: forecast);
  }
}
