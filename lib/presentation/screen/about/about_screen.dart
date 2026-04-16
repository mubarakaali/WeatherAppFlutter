import 'package:flutter/material.dart';

import 'about_view_model.dart';
import 'widgets/about_content.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const AboutViewModel viewModel = AboutViewModel();
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: const AboutContent(viewModel: viewModel),
    );
  }
}
