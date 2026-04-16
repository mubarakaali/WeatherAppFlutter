import 'package:flutter/material.dart';
import '../core/di/service_locator.dart';
import 'screen/app/app_view_model.dart';
import 'screen/home/home_screen.dart';
import 'screen/home/home_view_model.dart';

Future<void> main() async {
  await bootstrapApp();
}

Future<void> bootstrapApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupServiceLocator();
  runApp(const SmartWeatherApp());
}

class SmartWeatherApp extends StatefulWidget {
  const SmartWeatherApp({super.key});

  @override
  State<SmartWeatherApp> createState() => _SmartWeatherAppState();
}

class _SmartWeatherAppState extends State<SmartWeatherApp> {
  late final AppViewModel _appViewModel = sl<AppViewModel>();
  late final HomeViewModel _homeViewModel = sl<HomeViewModel>();

  @override
  void initState() {
    super.initState();
    _appViewModel.init();
    _appViewModel.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _appViewModel.removeListener(_onStateChanged);
    _appViewModel.dispose();
    _homeViewModel.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeMode themeMode = _appViewModel.settings.themeMode;
    return MaterialApp(
      title: 'Smart Weather',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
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
      home: _appViewModel.isReady
          ? HomeScreen(
              appViewModel: _appViewModel,
              homeViewModel: _homeViewModel,
            )
          : const Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }
}
