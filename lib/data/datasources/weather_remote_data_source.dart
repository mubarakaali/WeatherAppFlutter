import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/constants/api_constants.dart';
import '../../domain/exceptions/app_exceptions.dart';

class WeatherRemoteDataSource {
  WeatherRemoteDataSource({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  Future<Map<String, dynamic>> getLocationByCity(String cityName) async {
    final Uri uri = Uri.parse(
      '${ApiConstants.host}${ApiConstants.geocodePath}'
      '?q=${Uri.encodeQueryComponent(cityName)}'
      '&limit=1'
      '&appid=${ApiConstants.apiKey}',
    );
    _log('GET geocode: $uri');
    final http.Response res = await _safeGet(uri);
    _log('geocode status=${res.statusCode}');
    _logJson('geocode body', res.body);
    if (res.statusCode == 401 || res.statusCode == 403) {
      throw Exception('Invalid API key.');
    }
    if (res.statusCode != 200) {
      throw Exception('Geocode request failed (${res.statusCode}).');
    }
    final List<dynamic> data = jsonDecode(res.body) as List<dynamic>;
    if (data.isEmpty) {
      throw CityNotFoundException();
    }
    return data.first as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getCurrentWeather(double lat, double lon) async {
    final Uri uri = Uri.parse(
      '${ApiConstants.host}${ApiConstants.currentWeatherPath}'
      '?lat=$lat&lon=$lon&units=metric&appid=${ApiConstants.apiKey}',
    );
    _log('GET current: $uri');
    final http.Response res = await _safeGet(uri);
    _log('current status=${res.statusCode}');
    _logJson('current body', res.body);
    if (res.statusCode != 200) {
      throw Exception('Current weather request failed (${res.statusCode}).');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getForecast5(double lat, double lon) async {
    final Uri uri = Uri.parse(
      '${ApiConstants.host}${ApiConstants.forecast5Path}'
      '?lat=$lat&lon=$lon&units=metric&appid=${ApiConstants.apiKey}',
    );
    _log('GET forecast5: $uri');
    final http.Response res = await _safeGet(uri);
    _log('forecast5 status=${res.statusCode}');
    _logJson('forecast5 body', res.body);
    if (res.statusCode != 200) {
      throw Exception('Forecast request failed (${res.statusCode}).');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<http.Response> _safeGet(Uri uri) async {
    try {
      return await _client.get(uri);
    } on SocketException {
      throw NoInternetException();
    }
  }

  void _log(String message) {
    developer.log('[${ApiConstants.logTag}] $message', name: 'WeatherRemoteDS');
  }

  void _logJson(String label, String body) {
    final String pretty = _prettyJsonOrRaw(body);
    if (pretty.isEmpty) {
      _log('$label=<empty>');
      return;
    }
    const int chunkSize = 900;
    _log('$label start');
    int part = 1;
    for (int i = 0; i < pretty.length; i += chunkSize) {
      final int end = (i + chunkSize < pretty.length)
          ? i + chunkSize
          : pretty.length;
      _log('$label part=$part: ${pretty.substring(i, end)}');
      part++;
    }
    _log('$label end');
  }

  String _prettyJsonOrRaw(String body) {
    final String trimmed = body.trim();
    if (trimmed.isEmpty) {
      return '';
    }
    try {
      final dynamic decoded = jsonDecode(trimmed);
      return const JsonEncoder.withIndent('  ').convert(decoded);
    } catch (_) {
      return trimmed;
    }
  }
}
