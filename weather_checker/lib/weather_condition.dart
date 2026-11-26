import 'package:flutter/material.dart';

/// Human-readable sky condition, grouped from WMO weather codes.
/// Code table: https://open-meteo.com/en/docs (section "WMO Weather interpretation codes").
enum WeatherCondition {
  clear('Clear sky', Icons.wb_sunny_rounded),
  partlyCloudy('Partly cloudy', Icons.wb_cloudy_outlined),
  overcast('Overcast', Icons.cloud_rounded),
  fog('Fog', Icons.foggy),
  drizzle('Drizzle', Icons.grain_rounded),
  rain('Rain', Icons.umbrella_rounded),
  snow('Snow', Icons.ac_unit_rounded),
  thunderstorm('Thunderstorm', Icons.thunderstorm_rounded),
  unknown('Unknown conditions', Icons.help_outline_rounded);

  const WeatherCondition(this.label, this.icon);

  final String label;
  final IconData icon;

  /// Maps a WMO code to its group; codes outside the published table map to
  /// [unknown] so a new code from the API never breaks the screen.
  factory WeatherCondition.fromWmoCode(int code) => switch (code) {
    0 => clear,
    1 || 2 => partlyCloudy,
    3 => overcast,
    45 || 48 => fog,
    >= 51 && <= 57 => drizzle,
    (>= 61 && <= 67) || (>= 80 && <= 82) => rain,
    (>= 71 && <= 77) || 85 || 86 => snow,
    >= 95 && <= 99 => thunderstorm,
    _ => unknown,
  };
}
