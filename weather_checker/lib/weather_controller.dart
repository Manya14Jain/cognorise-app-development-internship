import 'package:flutter/foundation.dart';

import 'last_weather_cache.dart';
import 'open_meteo_client.dart';
import 'weather_report.dart';

/// Everything the screen can be showing. Sealed so the UI's `switch` must
/// handle every case; the compiler flags a forgotten state.
sealed class WeatherState {
  const WeatherState();
}

class WeatherIdle extends WeatherState {
  const WeatherIdle();
}

class WeatherLoading extends WeatherState {
  const WeatherLoading(this.cityName);

  final String cityName;
}

class WeatherLoaded extends WeatherState {
  const WeatherLoaded(this.report, {required this.isFromCache});

  final WeatherReport report;

  /// True when restored from the offline cache at startup, not freshly fetched.
  final bool isFromCache;
}

class WeatherFailed extends WeatherState {
  const WeatherFailed({
    required this.cityName,
    required this.message,
    required this.lastSavedReport,
  });

  final String cityName;
  final String message;

  /// The cached report, offered so a failed search still shows something.
  final WeatherReport? lastSavedReport;
}

/// Runs searches and owns the current [WeatherState]. Every successful
/// result is written to the cache; every failure falls back to it.
class WeatherController extends ChangeNotifier {
  /// Starts on the cached report if one exists, so the app opens offline
  /// with the last result instead of an empty screen.
  WeatherController({required this._client, required this._cache}) {
    final cached = _cache.read();
    if (cached != null) _state = WeatherLoaded(cached, isFromCache: true);
  }

  final OpenMeteoClient _client;
  final LastWeatherCache _cache;
  WeatherState _state = const WeatherIdle();

  WeatherState get state => _state;

  bool get isLoading => _state is WeatherLoading;

  /// Expects a non-blank city name; the search field validates before calling.
  Future<void> search(String cityName) async {
    final query = cityName.trim();
    _setState(WeatherLoading(query));
    try {
      final report = await _client.fetchCurrentWeather(query);
      await _cache.save(report);
      _setState(WeatherLoaded(report, isFromCache: false));
    } on WeatherLookupException catch (error) {
      _setState(
        WeatherFailed(
          cityName: query,
          message: error.userMessage,
          lastSavedReport: _cache.read(),
        ),
      );
    }
  }

  void _setState(WeatherState next) {
    _state = next;
    notifyListeners();
  }
}
