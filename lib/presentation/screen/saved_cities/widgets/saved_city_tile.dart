import 'package:flutter/material.dart';

class SavedCityTile extends StatelessWidget {
  const SavedCityTile({
    super.key,
    required this.cityName,
    required this.onTap,
    required this.onDelete,
  });

  final String cityName;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.location_city_outlined),
      title: Text(cityName),
      onTap: onTap,
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline),
        onPressed: onDelete,
      ),
    );
  }
}
