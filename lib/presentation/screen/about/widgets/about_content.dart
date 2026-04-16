import 'package:flutter/material.dart';

import '../about_view_model.dart';

class AboutContent extends StatelessWidget {
  const AboutContent({super.key, required this.viewModel});

  final AboutViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(viewModel.appName, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 8),
          Text('Version ${viewModel.version}'),
          const SizedBox(height: 16),
          Text(viewModel.description),
        ],
      ),
    );
  }
}
