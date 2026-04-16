import 'package:flutter/material.dart';

import '../../../domain/entities/daily_forecast.dart';
import '../../../domain/entities/weather_data.dart';
import '../about/about_screen.dart';
import '../app/app_view_model.dart';
import '../saved_cities/saved_cities_screen.dart';
import '../settings/settings_screen.dart';
import 'home_view_model.dart';
import 'widgets/app_drawer.dart';
import 'widgets/current_weather_card.dart';
import 'widgets/forecast_card.dart';
import 'widgets/save_city_button.dart';
import 'widgets/temperature_chart.dart';
import 'widgets/weather_search_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.appViewModel,
    required this.homeViewModel,
  });

  final AppViewModel appViewModel;
  final HomeViewModel homeViewModel;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.homeViewModel.addListener(_onStateChanged);
    widget.homeViewModel.loadDefault();
  }

  @override
  void dispose() {
    widget.homeViewModel.removeListener(_onStateChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final HomeViewModel vm = widget.homeViewModel;
    final settings = widget.appViewModel.settings;
    final WeatherData? current = vm.bundle?.current;
    final List<DailyForecast> forecast = vm.bundle?.forecast ?? <DailyForecast>[];

    return Scaffold(
      appBar: AppBar(title: const Text('Smart Weather')),
      drawer: AppDrawer(
        onSavedCities: () async {
          Navigator.of(context).pop();
          final String? selected = await Navigator.of(context).push<String>(
            MaterialPageRoute<String>(
              builder: (_) => SavedCitiesScreen(appViewModel: widget.appViewModel),
            ),
          );
          if (selected != null) {
            _controller.text = selected;
            await vm.fetchByCity(selected);
          }
        },
        onSettings: () {
          Navigator.of(context).pop();
          Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => SettingsScreen(appViewModel: widget.appViewModel),
            ),
          );
        },
        onAbout: () {
          Navigator.of(context).pop();
          Navigator.of(context).push<void>(
            MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
          );
        },
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: <Widget>[
            WeatherSearchBar(
              controller: _controller,
              onSearch: vm.fetchByCity,
            ),
            const SizedBox(height: 12),
            if (current != null)
              SaveCityButton(
                isSaved: widget.appViewModel.isCitySaved(current.cityName),
                onPressed: () => widget.appViewModel.toggleSavedCity(current.cityName),
              ),
            const SizedBox(height: 8),
            Expanded(
              child: _buildBody(
                context: context,
                vm: vm,
                current: current,
                forecast: forecast,
                useCelsius: settings.useCelsius,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required HomeViewModel vm,
    required WeatherData? current,
    required List<DailyForecast> forecast,
    required bool useCelsius,
  }) {
    if (vm.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (vm.errorMessage != null) {
      return Center(
        child: Text(
          vm.errorMessage!,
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
          useCelsius: useCelsius,
        ),
        const SizedBox(height: 16),
        Text(
          '5-Day Forecast',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 150,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: forecast.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(width: 12),
            itemBuilder: (_, int index) => ForecastCard(
              day: forecast[index],
              useCelsius: useCelsius,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Weekly temperature trend',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        TemperatureChart(
          forecast: forecast,
          useCelsius: useCelsius,
        ),
      ],
    );
  }
}
