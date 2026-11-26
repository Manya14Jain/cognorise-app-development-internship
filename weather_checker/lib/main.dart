import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'last_weather_cache.dart';
import 'open_meteo_client.dart';
import 'weather_controller.dart';
import 'weather_screen.dart';

const _brandSeedColor = Color(0xFF0277BD);

/// Wires the real HTTP client and on-device storage into the controller;
/// this is the only place the app's side effects are created.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final controller = WeatherController(
    client: OpenMeteoClient(http.Client()),
    cache: LastWeatherCache(preferences),
  );
  runApp(WeatherApp(controller: controller));
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key, required this.controller});

  final WeatherController controller;

  @override
  Widget build(BuildContext context) {
    ThemeData themeFor(Brightness brightness) => ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: _brandSeedColor,
        brightness: brightness,
      ),
    );
    return MaterialApp(
      title: 'Weather Checker',
      debugShowCheckedModeBanner: false,
      theme: themeFor(Brightness.light),
      darkTheme: themeFor(Brightness.dark),
      home: WeatherScreen(controller: controller),
    );
  }
}
