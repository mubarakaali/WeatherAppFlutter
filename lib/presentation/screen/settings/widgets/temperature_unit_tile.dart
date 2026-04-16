import 'package:flutter/material.dart';

class TemperatureUnitTile extends StatelessWidget {
  const TemperatureUnitTile({
    super.key,
    required this.useCelsius,
    required this.onChanged,
  });

  final bool useCelsius;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: const Text('Use Celsius'),
      subtitle: const Text('Turn off to show Fahrenheit'),
      value: useCelsius,
      onChanged: onChanged,
    );
  }
}
