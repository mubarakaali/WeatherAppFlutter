import 'dart:convert';
import 'dart:io';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const SmartWeatherApp());
}

class SmartWeatherApp extends StatefulWidget {
  const SmartWeatherApp({super.key});

  @override
  State<SmartWeatherApp> createState() => _SmartWeatherAppState();
}

class _SmartWeatherAppState extends State<SmartWeatherApp> {
  bool _useCelsius = true;
  ThemeMode _themeMode = ThemeMode.system;
  List<String> _savedCities = <String>[];
  final WeatherService _weatherService = WeatherService();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _useCelsius = prefs.getBool('useCelsius') ?? true;
      final String theme = prefs.getString('themeMode') ?? 'system';
      _themeMode = _themeFromString(theme);
      _savedCities = prefs.getStringList('savedCities') ?? <String>[];
    });
  }

  Future<void> _updateUnit(bool useCelsius) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('useCelsius', useCelsius);
    setState(() => _useCelsius = useCelsius);
  }

  Future<void> _updateTheme(ThemeMode mode) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('themeMode', _themeToString(mode));
    setState(() => _themeMode = mode);
  }

  Future<void> _toggleSavedCity(String cityName) async {
    final String normalized = cityName.trim();
    if (normalized.isEmpty) {
      return;
    }

    final bool exists = _savedCities.any(
      (String city) => city.toLowerCase() == normalized.toLowerCase(),
    );

    final List<String> updated = List<String>.from(_savedCities);
    if (exists) {
      updated.removeWhere(
        (String city) => city.toLowerCase() == normalized.toLowerCase(),
      );
    } else {
      updated.add(normalized);
    }

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('savedCities', updated);
    setState(() => _savedCities = updated);
  }

  bool _isCitySaved(String cityName) {
    return _savedCities.any(
      (String saved) => saved.toLowerCase() == cityName.toLowerCase(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Weather',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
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
      home: HomeScreen(
        weatherService: _weatherService,
        useCelsius: _useCelsius,
        savedCities: _savedCities,
        isCitySaved: _isCitySaved,
        onToggleSavedCity: _toggleSavedCity,
        onNavigateToSavedCities: () async {
          final String? selectedCity = await Navigator.of(context).push<String>(
            MaterialPageRoute<String>(
              builder: (_) => SavedCitiesScreen(
                savedCities: _savedCities,
                onToggleSavedCity: _toggleSavedCity,
              ),
            ),
          );

          return selectedCity;
        },
        onNavigateToSettings: () {
          Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => SettingsScreen(
                useCelsius: _useCelsius,
                themeMode: _themeMode,
                onUnitChanged: _updateUnit,
                onThemeChanged: _updateTheme,
              ),
            ),
          );
        },
        onNavigateToAbout: () {
          Navigator.of(context).push<void>(
            MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
          );
        },
      ),
    );
  }

  ThemeMode _themeFromString(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  String _themeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.weatherService,
    required this.useCelsius,
    required this.savedCities,
    required this.isCitySaved,
    required this.onToggleSavedCity,
    required this.onNavigateToSavedCities,
    required this.onNavigateToSettings,
    required this.onNavigateToAbout,
  });

  final WeatherService weatherService;
  final bool useCelsius;
  final List<String> savedCities;
  final bool Function(String cityName) isCitySaved;
  final Future<void> Function(String cityName) onToggleSavedCity;
  final Future<String?> Function() onNavigateToSavedCities;
  final VoidCallback onNavigateToSettings;
  final VoidCallback onNavigateToAbout;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _cityController = TextEditingController();
  WeatherBundle? _bundle;
  String? _errorMessage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Start with a default city so users immediately see how the app works.
    _fetchWeatherForCity('London');
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _fetchWeatherForCity(String cityName) async {
    final String query = cityName.trim();
    if (query.isEmpty) {
      setState(() => _errorMessage = 'Please enter a city name.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final WeatherBundle bundle = await widget.weatherService.fetchWeather(
        cityName: query,
      );
      setState(() {
        _bundle = bundle;
        _errorMessage = null;
      });
    } on CityNotFoundException {
      setState(() {
        _bundle = null;
        _errorMessage = 'City not found. Please check the spelling and try again.';
      });
    } on NoInternetException {
      setState(() {
        _bundle = null;
        _errorMessage =
            'No internet connection. Please connect and try again.';
      });
    } catch (_) {
      setState(() {
        _bundle = null;
        _errorMessage =
            'Something went wrong while loading weather. Please try again.';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final WeatherData? current = _bundle?.current;
    final List<DailyForecast> forecast = _bundle?.forecast ?? <DailyForecast>[];
    final bool canSave = current != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Smart Weather')),
      drawer: AppDrawer(
        onHomeTap: () => Navigator.of(context).pop(),
        onSavedCitiesTap: () async {
          Navigator.of(context).pop();
          final String? selectedCity = await widget.onNavigateToSavedCities();
          if (!mounted || selectedCity == null) {
            return;
          }
          _cityController.text = selectedCity;
          await _fetchWeatherForCity(selectedCity);
        },
        onSettingsTap: () {
          Navigator.of(context).pop();
          widget.onNavigateToSettings();
        },
        onAboutTap: () {
          Navigator.of(context).pop();
          widget.onNavigateToAbout();
        },
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: <Widget>[
              SearchBar(
                controller: _cityController,
                hintText: 'Enter city name (e.g. Cairo)',
                trailing: <Widget>[
                  IconButton(
                    onPressed: () => _fetchWeatherForCity(_cityController.text),
                    icon: const Icon(Icons.search),
                  ),
                ],
                onSubmitted: (String value) => _fetchWeatherForCity(value),
              ),
              const SizedBox(height: 12),
              if (canSave)
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.tonalIcon(
                    onPressed: () => widget.onToggleSavedCity(current.cityName),
                    icon: Icon(
                      widget.isCitySaved(current.cityName)
                          ? Icons.bookmark
                          : Icons.bookmark_border,
                    ),
                    label: Text(
                      widget.isCitySaved(current.cityName)
                          ? 'Saved'
                          : 'Save city',
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Expanded(
                child: Builder(
                  builder: (_) {
                    if (_isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (_errorMessage != null) {
                      return Center(
                        child: Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      );
                    }

                    if (current == null) {
                      return const Center(
                        child: Text('Search for a city to see weather details.'),
                      );
                    }

                    return ListView(
                      children: <Widget>[
                        CurrentWeatherCard(
                          weather: current,
                          useCelsius: widget.useCelsius,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '7-Day Forecast',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 140,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: forecast.length,
                            separatorBuilder: (BuildContext context, int index) =>
                                const SizedBox(width: 12),
                            itemBuilder: (_, int index) {
                              return ForecastCard(
                                day: forecast[index],
                                useCelsius: widget.useCelsius,
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Weekly Temperature Trend',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        TemperatureChart(
                          forecast: forecast,
                          useCelsius: widget.useCelsius,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.onHomeTap,
    required this.onSavedCitiesTap,
    required this.onSettingsTap,
    required this.onAboutTap,
  });

  final VoidCallback onHomeTap;
  final VoidCallback onSavedCitiesTap;
  final VoidCallback onSettingsTap;
  final VoidCallback onAboutTap;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
            ),
            child: const Text(
              'Smart Weather Menu',
              style: TextStyle(fontSize: 20),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Home'),
            onTap: onHomeTap,
          ),
          ListTile(
            leading: const Icon(Icons.bookmarks_outlined),
            title: const Text('Saved Cities'),
            onTap: onSavedCitiesTap,
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Settings'),
            onTap: onSettingsTap,
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: onAboutTap,
          ),
        ],
      ),
    );
  }
}

class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({
    super.key,
    required this.weather,
    required this.useCelsius,
  });

  final WeatherData weather;
  final bool useCelsius;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(weather.cityName, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Image.network(
                  weather.iconUrl,
                  width: 72,
                  height: 72,
                  errorBuilder:
                      (BuildContext context, Object error, StackTrace? stackTrace) =>
                          const Icon(Icons.cloud, size: 64),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      formatTemperature(weather.temperatureC, useCelsius),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    Text(weather.condition),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 20,
              runSpacing: 8,
              children: <Widget>[
                Text('Humidity: ${weather.humidity}%'),
                Text('Wind: ${weather.windSpeedMs.toStringAsFixed(1)} m/s'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ForecastCard extends StatelessWidget {
  const ForecastCard({
    super.key,
    required this.day,
    required this.useCelsius,
  });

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
                width: 38,
                height: 38,
                errorBuilder:
                    (BuildContext context, Object error, StackTrace? stackTrace) =>
                        const Icon(Icons.cloud),
              ),
              const SizedBox(height: 6),
              Text(
                '${formatTemperature(day.minTempC, useCelsius)} / ${formatTemperature(day.maxTempC, useCelsius)}',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
        child: Center(child: Text('No chart data available.')),
      );
    }

    final List<double> values = forecast
        .map((DailyForecast day) => useCelsius ? day.maxTempC : cToF(day.maxTempC))
        .toList();
    final double minY = values.reduce((double a, double b) => a < b ? a : b) - 2;
    final double maxY = values.reduce((double a, double b) => a > b ? a : b) + 2;

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          minY: minY,
          maxY: maxY,
          gridData: const FlGridData(show: true),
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
                      forecast[index].label.substring(0, 3),
                      style: const TextStyle(fontSize: 11),
                    ),
                  );
                },
              ),
            ),
          ),
          lineBarsData: <LineChartBarData>[
            LineChartBarData(
              spots: values.asMap().entries.map((MapEntry<int, double> entry) {
                return FlSpot(entry.key.toDouble(), entry.value);
              }).toList(),
              isCurved: true,
              barWidth: 3,
              dotData: const FlDotData(show: true),
            ),
          ],
        ),
      ),
    );
  }
}

class SavedCitiesScreen extends StatelessWidget {
  const SavedCitiesScreen({
    super.key,
    required this.savedCities,
    required this.onToggleSavedCity,
  });

  final List<String> savedCities;
  final Future<void> Function(String cityName) onToggleSavedCity;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Cities')),
      body: savedCities.isEmpty
          ? const Center(
              child: Text('No saved cities yet. Save one from Home screen.'),
            )
          : ListView.separated(
              itemCount: savedCities.length,
              separatorBuilder:
                  (BuildContext context, int index) => const Divider(height: 1),
              itemBuilder: (_, int index) {
                final String city = savedCities[index];
                return ListTile(
                  leading: const Icon(Icons.location_city_outlined),
                  title: Text(city),
                  onTap: () => Navigator.of(context).pop(city),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      await onToggleSavedCity(city);
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                );
              },
            ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.useCelsius,
    required this.themeMode,
    required this.onUnitChanged,
    required this.onThemeChanged,
  });

  final bool useCelsius;
  final ThemeMode themeMode;
  final Future<void> Function(bool value) onUnitChanged;
  final Future<void> Function(ThemeMode mode) onThemeChanged;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: <Widget>[
          SwitchListTile(
            title: const Text('Use Celsius (off = Fahrenheit)'),
            value: useCelsius,
            onChanged: onUnitChanged,
          ),
          const Divider(height: 1),
          ListTile(
            title: const Text('Theme'),
            subtitle: Text(_themeLabel(themeMode)),
            trailing: DropdownButton<ThemeMode>(
              value: themeMode,
              items: const <DropdownMenuItem<ThemeMode>>[
                DropdownMenuItem<ThemeMode>(
                  value: ThemeMode.system,
                  child: Text('System'),
                ),
                DropdownMenuItem<ThemeMode>(
                  value: ThemeMode.light,
                  child: Text('Light'),
                ),
                DropdownMenuItem<ThemeMode>(
                  value: ThemeMode.dark,
                  child: Text('Dark'),
                ),
              ],
              onChanged: (ThemeMode? mode) {
                if (mode != null) {
                  onThemeChanged(mode);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'Follow device';
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
    }
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Smart Weather', style: TextStyle(fontSize: 24)),
            SizedBox(height: 8),
            Text('Version: 1.0.0'),
            SizedBox(height: 8),
            Text(
              'Smart Weather is a beginner-friendly Flutter app that shows '
              'current weather, a weekly forecast, and temperature trends '
              'using OpenWeatherMap data.',
            ),
          ],
        ),
      ),
    );
  }
}

class WeatherService {
  // Add your real API key here.
  static const String apiKey = 'YOUR_OPENWEATHERMAP_API_KEY';
  static const String _geoBaseUrl = 'https://api.openweathermap.org/geo/1.0/direct';
  static const String _currentBaseUrl =
      'https://api.openweathermap.org/data/2.5/weather';
  static const String _oneCallBaseUrl =
      'https://api.openweathermap.org/data/2.5/onecall';

  Future<WeatherBundle> fetchWeather({required String cityName}) async {
    try {
      final Uri geoUri = Uri.parse(
        '$_geoBaseUrl?q=$cityName&limit=1&appid=$apiKey',
      );
      final http.Response geoResponse = await http.get(geoUri);
      if (geoResponse.statusCode != 200) {
        throw Exception('Failed to geocode city.');
      }

      final List<dynamic> geoData = jsonDecode(geoResponse.body) as List<dynamic>;
      if (geoData.isEmpty) {
        throw CityNotFoundException();
      }

      final Map<String, dynamic> firstResult =
          geoData.first as Map<String, dynamic>;
      final double lat = (firstResult['lat'] as num).toDouble();
      final double lon = (firstResult['lon'] as num).toDouble();
      final String resolvedCityName = (firstResult['name'] as String?) ?? cityName;

      final Uri currentUri = Uri.parse(
        '$_currentBaseUrl?lat=$lat&lon=$lon&units=metric&appid=$apiKey',
      );
      final Uri oneCallUri = Uri.parse(
        '$_oneCallBaseUrl?lat=$lat&lon=$lon&exclude=minutely,hourly,alerts&units=metric&appid=$apiKey',
      );

      final List<http.Response> responses = await Future.wait(
        <Future<http.Response>>[http.get(currentUri), http.get(oneCallUri)],
      );

      if (responses[0].statusCode != 200 || responses[1].statusCode != 200) {
        throw Exception('Failed to load weather data.');
      }

      final Map<String, dynamic> currentMap =
          jsonDecode(responses[0].body) as Map<String, dynamic>;
      final Map<String, dynamic> oneCallMap =
          jsonDecode(responses[1].body) as Map<String, dynamic>;

      final WeatherData current = WeatherData.fromCurrentApi(
        currentMap,
        fallbackCityName: resolvedCityName,
      );
      final List<DailyForecast> forecast = DailyForecast.fromOneCall(oneCallMap);

      return WeatherBundle(current: current, forecast: forecast);
    } on SocketException {
      throw NoInternetException();
    }
  }
}

class WeatherBundle {
  WeatherBundle({required this.current, required this.forecast});

  final WeatherData current;
  final List<DailyForecast> forecast;
}

class WeatherData {
  WeatherData({
    required this.cityName,
    required this.temperatureC,
    required this.condition,
    required this.iconCode,
    required this.humidity,
    required this.windSpeedMs,
  });

  final String cityName;
  final double temperatureC;
  final String condition;
  final String iconCode;
  final int humidity;
  final double windSpeedMs;

  String get iconUrl => 'https://openweathermap.org/img/wn/$iconCode@2x.png';

  factory WeatherData.fromCurrentApi(
    Map<String, dynamic> json, {
    required String fallbackCityName,
  }) {
    final List<dynamic> weatherList = json['weather'] as List<dynamic>;
    final Map<String, dynamic> weather =
        weatherList.first as Map<String, dynamic>;
    final Map<String, dynamic> main = json['main'] as Map<String, dynamic>;
    return WeatherData(
      cityName: (json['name'] as String?) ?? fallbackCityName,
      temperatureC: (main['temp'] as num).toDouble(),
      condition: (weather['main'] as String?) ?? 'Unknown',
      iconCode: (weather['icon'] as String?) ?? '01d',
      humidity: (main['humidity'] as num).toInt(),
      windSpeedMs: ((json['wind'] as Map<String, dynamic>)['speed'] as num)
          .toDouble(),
    );
  }
}

class DailyForecast {
  DailyForecast({
    required this.label,
    required this.minTempC,
    required this.maxTempC,
    required this.iconCode,
  });

  final String label;
  final double minTempC;
  final double maxTempC;
  final String iconCode;

  String get iconUrl => 'https://openweathermap.org/img/wn/$iconCode@2x.png';

  static List<DailyForecast> fromOneCall(Map<String, dynamic> json) {
    final List<dynamic> daily = json['daily'] as List<dynamic>? ?? <dynamic>[];
    return daily.take(7).map((dynamic item) {
      final Map<String, dynamic> map = item as Map<String, dynamic>;
      final DateTime date = DateTime.fromMillisecondsSinceEpoch(
        (map['dt'] as int) * 1000,
      );
      final Map<String, dynamic> temp = map['temp'] as Map<String, dynamic>;
      final List<dynamic> weatherList = map['weather'] as List<dynamic>;
      final String icon =
          (weatherList.first as Map<String, dynamic>)['icon'] as String? ?? '01d';
      return DailyForecast(
        label: weekdayLabel(date.weekday),
        minTempC: (temp['min'] as num).toDouble(),
        maxTempC: (temp['max'] as num).toDouble(),
        iconCode: icon,
      );
    }).toList();
  }
}

class CityNotFoundException implements Exception {}

class NoInternetException implements Exception {}

double cToF(double c) => (c * 9 / 5) + 32;

String formatTemperature(double celsius, bool useCelsius) {
  final double value = useCelsius ? celsius : cToF(celsius);
  final String unit = useCelsius ? 'C' : 'F';
  return '${value.toStringAsFixed(1)}°$unit';
}

String weekdayLabel(int weekday) {
  const List<String> labels = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  return labels[(weekday - 1).clamp(0, 6)];
}
