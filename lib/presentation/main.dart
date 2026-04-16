import 'package:flutter/material.dart';
import '../data/datasources/settings_local_data_source.dart';
import '../data/datasources/weather_remote_data_source.dart';
import '../data/mappers/weather_response_mapper.dart';
import '../data/repositories/settings_repository_impl.dart';
import '../data/repositories/weather_repository_impl.dart';
import '../domain/usecases/fetch_weather_by_city_usecase.dart';
import '../domain/usecases/load_settings_usecase.dart';
import '../domain/usecases/save_theme_mode_usecase.dart';
import '../domain/usecases/save_use_celsius_usecase.dart';
import '../domain/usecases/toggle_saved_city_usecase.dart';
import 'screen/app/app_view_model.dart';
import 'screen/home/home_screen.dart';
import 'screen/home/home_view_model.dart';

void main() {
  runApp(const SmartWeatherApp());
}

class SmartWeatherApp extends StatefulWidget {
  const SmartWeatherApp({super.key});

  @override
  State<SmartWeatherApp> createState() => _SmartWeatherAppState();
}

class _SmartWeatherAppState extends State<SmartWeatherApp> {
  late final AppViewModel _appViewModel;
  late final HomeViewModel _homeViewModel;

  @override
  void initState() {
    super.initState();
    final WeatherRemoteDataSource weatherRemoteDataSource =
        WeatherRemoteDataSource();
    final WeatherResponseMapper weatherMapper = const WeatherResponseMapper();
    final WeatherRepositoryImpl weatherRepository = WeatherRepositoryImpl(
      remoteDataSource: weatherRemoteDataSource,
      mapper: weatherMapper,
    );
    final SettingsRepositoryImpl settingsRepository = SettingsRepositoryImpl(
      SettingsLocalDataSource(),
    );

    _appViewModel = AppViewModel(
      loadSettings: LoadSettingsUseCase(settingsRepository),
      saveUseCelsius: SaveUseCelsiusUseCase(settingsRepository),
      saveThemeMode: SaveThemeModeUseCase(settingsRepository),
      toggleSavedCity: ToggleSavedCityUseCase(settingsRepository),
    );
    _homeViewModel = HomeViewModel(
      FetchWeatherByCityUseCase(weatherRepository),
    );
    _appViewModel.init();
    _appViewModel.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _appViewModel.removeListener(_onStateChanged);
    _appViewModel.dispose();
    _homeViewModel.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeMode themeMode = _appViewModel.settings.themeMode;
    return MaterialApp(
      title: 'Smart Weather',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
      ),
      home: _appViewModel.isReady
          ? HomeScreen(appViewModel: _appViewModel, homeViewModel: _homeViewModel)
          : const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
    );
  }
}
