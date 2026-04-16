import 'package:flutter/material.dart';

class WeatherSearchBar extends StatelessWidget {
  const WeatherSearchBar({
    super.key,
    required this.controller,
    required this.onSearch,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    return SearchBar(
      controller: controller,
      hintText: 'Search city (e.g. Tokyo)',
      trailing: <Widget>[
        IconButton(
          onPressed: () => onSearch(controller.text),
          icon: const Icon(Icons.search),
        ),
      ],
      onSubmitted: onSearch,
    );
  }
}
