import 'package:get_it/get_it.dart';

import '../../data/datasources/settings_local_data_source.dart';
import '../../data/datasources/weather_remote_data_source.dart';
import '../../data/mappers/weather_response_mapper.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../data/repositories/weather_repository_impl.dart';
import '../../domain/usecases/fetch_weather_by_city_usecase.dart';
import '../../domain/usecases/load_settings_usecase.dart';
import '../../domain/usecases/save_theme_mode_usecase.dart';
import '../../domain/usecases/save_use_celsius_usecase.dart';
import '../../domain/usecases/toggle_saved_city_usecase.dart';
import '../../presentation/screen/app/app_view_model.dart';
import '../../presentation/screen/home/home_view_model.dart';

final GetIt sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  if (sl.isRegistered<AppViewModel>()) {
    return;
  }

  sl.registerLazySingleton<WeatherRemoteDataSource>(
    () => WeatherRemoteDataSource(),
  );
  sl.registerLazySingleton<WeatherResponseMapper>(
    () => const WeatherResponseMapper(),
  );
  sl.registerLazySingleton<SettingsLocalDataSource>(
    () => SettingsLocalDataSource(),
  );

  sl.registerLazySingleton<WeatherRepositoryImpl>(
    () => WeatherRepositoryImpl(
      remoteDataSource: sl<WeatherRemoteDataSource>(),
      mapper: sl<WeatherResponseMapper>(),
    ),
  );
  sl.registerLazySingleton<SettingsRepositoryImpl>(
    () => SettingsRepositoryImpl(sl<SettingsLocalDataSource>()),
  );

  sl.registerLazySingleton<FetchWeatherByCityUseCase>(
    () => FetchWeatherByCityUseCase(sl<WeatherRepositoryImpl>()),
  );
  sl.registerLazySingleton<LoadSettingsUseCase>(
    () => LoadSettingsUseCase(sl<SettingsRepositoryImpl>()),
  );
  sl.registerLazySingleton<SaveUseCelsiusUseCase>(
    () => SaveUseCelsiusUseCase(sl<SettingsRepositoryImpl>()),
  );
  sl.registerLazySingleton<SaveThemeModeUseCase>(
    () => SaveThemeModeUseCase(sl<SettingsRepositoryImpl>()),
  );
  sl.registerLazySingleton<ToggleSavedCityUseCase>(
    () => ToggleSavedCityUseCase(sl<SettingsRepositoryImpl>()),
  );

  sl.registerLazySingleton<AppViewModel>(
    () => AppViewModel(
      loadSettings: sl<LoadSettingsUseCase>(),
      saveUseCelsius: sl<SaveUseCelsiusUseCase>(),
      saveThemeMode: sl<SaveThemeModeUseCase>(),
      toggleSavedCity: sl<ToggleSavedCityUseCase>(),
    ),
  );
  sl.registerFactory<HomeViewModel>(
    () => HomeViewModel(sl<FetchWeatherByCityUseCase>()),
  );
}
