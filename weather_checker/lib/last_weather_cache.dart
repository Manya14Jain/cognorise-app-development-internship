import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'weather_report.dart';

const _cacheKey = 'last_weather_report';

/// Persists the most recent successful report so it can be shown offline.
/// Only one report is kept: the brief asks for the last search, not history.
class LastWeatherCache {
  LastWeatherCache(this._preferences);

  final SharedPreferences _preferences;

  WeatherReport? read() {
    final stored = _preferences.getString(_cacheKey);
    if (stored == null) return null;
    return WeatherReport.fromCacheJson(
      jsonDecode(stored) as Map<String, dynamic>,
    );
  }

  Future<void> save(WeatherReport report) =>
      _preferences.setString(_cacheKey, jsonEncode(report.toCacheJson()));
}
