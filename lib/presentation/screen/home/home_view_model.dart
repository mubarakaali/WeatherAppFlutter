import 'package:flutter/material.dart';

import '../../../domain/entities/weather_bundle.dart';
import '../../../domain/exceptions/app_exceptions.dart';
import '../../../domain/usecases/fetch_weather_by_city_usecase.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._fetchWeatherByCity);

  final FetchWeatherByCityUseCase _fetchWeatherByCity;

  WeatherBundle? _bundle;
  String? _errorMessage;
  bool _isLoading = false;

  WeatherBundle? get bundle => _bundle;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;

  Future<void> loadDefault() async {
    await fetchByCity('London');
  }

  Future<void> fetchByCity(String cityName) async {
    final String query = cityName.trim();
    if (query.isEmpty) {
      _errorMessage = 'Please enter a city name.';
      notifyListeners();
      return;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _bundle = await _fetchWeatherByCity(query);
      _errorMessage = null;
    } on CityNotFoundException {
      _bundle = null;
      _errorMessage =
          'We could not find that city. Check spelling and try again.';
    } on NoInternetException {
      _bundle = null;
      _errorMessage =
          'No internet connection. Connect to Wi-Fi or mobile data and try again.';
    } catch (error) {
      _bundle = null;
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
