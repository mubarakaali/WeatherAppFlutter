import 'package:flutter/material.dart';

import '../app/app_view_model.dart';
import 'saved_cities_view_model.dart';
import 'widgets/empty_saved_cities_view.dart';
import 'widgets/saved_city_tile.dart';

class SavedCitiesScreen extends StatefulWidget {
  const SavedCitiesScreen({super.key, required this.appViewModel});

  final AppViewModel appViewModel;

  @override
  State<SavedCitiesScreen> createState() => _SavedCitiesScreenState();
}

class _SavedCitiesScreenState extends State<SavedCitiesScreen> {
  late final SavedCitiesViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = SavedCitiesViewModel(widget.appViewModel)
      ..addListener(_onChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onChanged);
    _viewModel.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> cities = _viewModel.cities;
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Cities')),
      body: cities.isEmpty
          ? const EmptySavedCitiesView()
          : ListView.separated(
              itemCount: cities.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const Divider(height: 1),
              itemBuilder: (_, int index) {
                final String city = cities[index];
                return SavedCityTile(
                  cityName: city,
                  onTap: () => Navigator.of(context).pop(city),
                  onDelete: () => _viewModel.removeCity(city),
                );
              },
            ),
    );
  }
}
