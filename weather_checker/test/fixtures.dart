import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weather_checker/weather_report.dart';

/// Trimmed copies of real Open-Meteo responses (captured Nov 2026).
final puneGeocodingJson = jsonEncode({
  'results': [
    {'name': 'Pune', 'latitude': 18.52, 'longitude': 73.86, 'country': 'India'},
  ],
});

final puneForecastJson = jsonEncode({
  'current': {
    'time': '2026-11-26T13:15',
    'temperature_2m': 31.5,
    'relative_humidity_2m': 33,
    'apparent_temperature': 33.2,
    'weather_code': 0,
    'wind_speed_10m': 3.6,
    'is_day': 1,
  },
});

final noMatchGeocodingJson = jsonEncode({'generationtime_ms': 0.1});

/// Fake Open-Meteo that answers geocoding and forecast calls with the given
/// bodies; the network is the one thing these tests replace.
MockClient fakeOpenMeteo({
  required String geocodingBody,
  String? forecastBody,
  int statusCode = 200,
}) {
  return MockClient((request) async {
    final isGeocoding = request.url.host.startsWith('geocoding');
    final body = isGeocoding ? geocodingBody : forecastBody!;
    return http.Response(body, statusCode);
  });
}

MockClient offlineOpenMeteo() =>
    MockClient((_) async => throw http.ClientException('Failed host lookup'));

final cachedMumbaiReport = WeatherReport(
  cityName: 'Mumbai',
  country: 'India',
  temperatureCelsius: 29,
  feelsLikeCelsius: 32,
  humidityPercent: 70,
  windSpeedKmh: 12,
  weatherCode: 3,
  isDaytime: true,
  observedAtLocalTime: DateTime(2026, 11, 25, 18, 0),
);
