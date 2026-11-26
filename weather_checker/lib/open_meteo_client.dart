import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'weather_report.dart';

const _requestTimeout = Duration(seconds: 10);
const _httpOk = 200;

/// Why a lookup failed, phrased for the user. Sealed so the UI can rely on
/// these being the only failure cases the client produces.
sealed class WeatherLookupException implements Exception {
  const WeatherLookupException();

  String get userMessage;

  @override
  String toString() => '$runtimeType: $userMessage';
}

class CityNotFoundException extends WeatherLookupException {
  const CityNotFoundException(this.query);

  final String query;

  @override
  String get userMessage =>
      'No city called "$query" was found. Check the spelling and try again.';
}

class ServiceUnreachableException extends WeatherLookupException {
  const ServiceUnreachableException();

  @override
  String get userMessage =>
      "Couldn't reach the weather service. "
      'Check your internet connection and try again.';
}

class WeatherServiceException extends WeatherLookupException {
  const WeatherServiceException(this.detail);

  final String detail;

  @override
  String get userMessage =>
      'The weather service had a problem ($detail). Please try again later.';
}

/// Looks up current weather by city name using Open-Meteo's free, key-less
/// APIs: geocoding turns the name into coordinates, then the forecast API
/// returns current conditions there. Throws only [WeatherLookupException]s.
class OpenMeteoClient {
  OpenMeteoClient(this._httpClient);

  final http.Client _httpClient;

  Future<WeatherReport> fetchCurrentWeather(String cityName) async {
    final place = await _findPlace(cityName);
    final forecast = await _getJson(
      Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': '${place['latitude']}',
        'longitude': '${place['longitude']}',
        'current':
            'temperature_2m,relative_humidity_2m,apparent_temperature,'
            'weather_code,wind_speed_10m,is_day',
        'timezone': 'auto',
      }),
    );
    return WeatherReport.fromOpenMeteo(
      place: place,
      current: forecast['current'] as Map<String, dynamic>,
    );
  }

  Future<Map<String, dynamic>> _findPlace(String cityName) async {
    final response = await _getJson(
      Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
        'name': cityName,
        'count': '1',
        'language': 'en',
      }),
    );
    // Open-Meteo omits "results" entirely (rather than sending []) when
    // nothing matches.
    final results = response['results'] as List<dynamic>?;
    if (results == null || results.isEmpty) {
      throw CityNotFoundException(cityName);
    }
    return results.first as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> _getJson(Uri url) async {
    final http.Response response;
    try {
      response = await _httpClient.get(url).timeout(_requestTimeout);
    } on http.ClientException {
      // package:http wraps no-network / DNS / socket failures in
      // ClientException on every platform, including web.
      throw const ServiceUnreachableException();
    } on TimeoutException {
      throw const ServiceUnreachableException();
    }
    if (response.statusCode != _httpOk) {
      throw WeatherServiceException('HTTP ${response.statusCode}');
    }
    try {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException {
      throw const WeatherServiceException('unreadable response');
    }
  }
}
