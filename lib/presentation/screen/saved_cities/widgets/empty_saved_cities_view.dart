import 'package:flutter/material.dart';

class EmptySavedCitiesView extends StatelessWidget {
  const EmptySavedCitiesView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'No saved cities yet. Search on Home and tap "Save city".',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
