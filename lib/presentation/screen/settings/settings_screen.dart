import 'package:flutter/material.dart';

import '../app/app_view_model.dart';
import 'settings_view_model.dart';
import 'widgets/temperature_unit_tile.dart';
import 'widgets/theme_selector_tile.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.appViewModel});

  final AppViewModel appViewModel;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final SettingsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = SettingsViewModel(widget.appViewModel)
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
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: <Widget>[
          TemperatureUnitTile(
            useCelsius: _viewModel.useCelsius,
            onChanged: _viewModel.setUseCelsius,
          ),
          const Divider(height: 1),
          ThemeSelectorTile(
            themeMode: _viewModel.themeMode,
            onChanged: _viewModel.setThemeMode,
          ),
        ],
      ),
    );
  }
}
