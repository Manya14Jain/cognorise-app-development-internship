import 'weather_condition.dart';

/// Current conditions for one city, as shown on screen and stored in the
/// offline cache. Immutable; built from the API or from cached JSON.
class WeatherReport {
  const WeatherReport({
    required this.cityName,
    required this.country,
    required this.temperatureCelsius,
    required this.feelsLikeCelsius,
    required this.humidityPercent,
    required this.windSpeedKmh,
    required this.weatherCode,
    required this.isDaytime,
    required this.observedAtLocalTime,
  });

  /// Combines a geocoding result (`place`) with the forecast API's `current`
  /// block. Field names follow the Open-Meteo responses exactly.
  factory WeatherReport.fromOpenMeteo({
    required Map<String, dynamic> place,
    required Map<String, dynamic> current,
  }) {
    return WeatherReport(
      cityName: place['name'] as String,
      country: (place['country'] as String?) ?? '',
      temperatureCelsius: (current['temperature_2m'] as num).toDouble(),
      feelsLikeCelsius: (current['apparent_temperature'] as num).toDouble(),
      humidityPercent: (current['relative_humidity_2m'] as num).round(),
      windSpeedKmh: (current['wind_speed_10m'] as num).toDouble(),
      weatherCode: current['weather_code'] as int,
      isDaytime: current['is_day'] == 1,
      // The API returns local time at the city without a zone offset, which is
      // exactly what we display, so it is kept as a naive DateTime.
      observedAtLocalTime: DateTime.parse(current['time'] as String),
    );
  }

  factory WeatherReport.fromCacheJson(Map<String, dynamic> json) {
    return WeatherReport(
      cityName: json['cityName'] as String,
      country: json['country'] as String,
      temperatureCelsius: (json['temperatureCelsius'] as num).toDouble(),
      feelsLikeCelsius: (json['feelsLikeCelsius'] as num).toDouble(),
      humidityPercent: json['humidityPercent'] as int,
      windSpeedKmh: (json['windSpeedKmh'] as num).toDouble(),
      weatherCode: json['weatherCode'] as int,
      isDaytime: json['isDaytime'] as bool,
      observedAtLocalTime: DateTime.parse(
        json['observedAtLocalTime'] as String,
      ),
    );
  }

  final String cityName;
  final String country;
  final double temperatureCelsius;
  final double feelsLikeCelsius;
  final int humidityPercent;
  final double windSpeedKmh;
  final int weatherCode;
  final bool isDaytime;
  final DateTime observedAtLocalTime;

  WeatherCondition get condition => WeatherCondition.fromWmoCode(weatherCode);

  Map<String, dynamic> toCacheJson() => {
    'cityName': cityName,
    'country': country,
    'temperatureCelsius': temperatureCelsius,
    'feelsLikeCelsius': feelsLikeCelsius,
    'humidityPercent': humidityPercent,
    'windSpeedKmh': windSpeedKmh,
    'weatherCode': weatherCode,
    'isDaytime': isDaytime,
    'observedAtLocalTime': observedAtLocalTime.toIso8601String(),
  };
}
