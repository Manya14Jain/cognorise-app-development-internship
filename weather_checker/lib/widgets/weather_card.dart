import 'package:flutter/material.dart';

import '../weather_condition.dart';
import '../weather_report.dart';

const _conditionIconSize = 72.0;
const _cardCornerRadius = 28.0;
const _monthAbbreviations = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

// Sky colours per condition (top → bottom of the card). Each stop keeps white
// text at 4.5:1 contrast or better (WCAG AA), including the lighter bottom stop.
const _clearDaySky = [Color(0xFF1565C0), Color(0xFF1976D2)];
const _cloudySky = [Color(0xFF37474F), Color(0xFF546E7A)];
const _wetSky = [Color(0xFF263850), Color(0xFF3F5E80)];
const _snowSky = [Color(0xFF3B5F8A), Color(0xFF4A72A0)];
const _nightSky = [Color(0xFF0F1B33), Color(0xFF2C4A70)];

/// The icon-led summary of one [WeatherReport]: condition and temperature on
/// a sky-coloured gradient, with secondary stats underneath.
class WeatherCard extends StatelessWidget {
  const WeatherCard({super.key, required this.report});

  final WeatherReport report;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final sky = _skyColorsFor(report);
    final place = report.country.isEmpty
        ? report.cityName
        : '${report.cityName}, ${report.country}';
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_cardCornerRadius),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: sky,
        ),
        boxShadow: [
          BoxShadow(
            color: sky.first.withValues(alpha: 0.4),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      // White text and icons everywhere inside the card.
      child: IconTheme(
        data: const IconThemeData(color: Colors.white),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: Colors.white),
          textAlign: TextAlign.center,
          child: Column(
            children: [
              Text(
                place,
                style: textTheme.titleLarge?.copyWith(color: Colors.white),
              ),
              Text(
                'As of ${_formatLocalTime(report.observedAtLocalTime)} local time',
                style: textTheme.bodySmall?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 20),
              Icon(_iconFor(report), size: _conditionIconSize),
              Text(
                '${report.temperatureCelsius.round()}°C',
                style: textTheme.displayLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w300,
                ),
              ),
              Text(
                report.condition.label,
                style: textTheme.titleMedium?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 24),
              _StatsPanel(report: report),
            ],
          ),
        ),
      ),
    );
  }
}

List<Color> _skyColorsFor(WeatherReport report) {
  if (!report.isDaytime) return _nightSky;
  return switch (report.condition) {
    WeatherCondition.clear || WeatherCondition.partlyCloudy => _clearDaySky,
    WeatherCondition.overcast ||
    WeatherCondition.fog ||
    WeatherCondition.unknown => _cloudySky,
    WeatherCondition.drizzle ||
    WeatherCondition.rain ||
    WeatherCondition.thunderstorm => _wetSky,
    WeatherCondition.snow => _snowSky,
  };
}

IconData _iconFor(WeatherReport report) {
  final isClearNight =
      report.condition == WeatherCondition.clear && !report.isDaytime;
  return isClearNight ? Icons.nightlight_round : report.condition.icon;
}

String _formatLocalTime(DateTime time) {
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  final month = _monthAbbreviations[time.month - 1];
  return '${time.day} $month, ${twoDigits(time.hour)}:${twoDigits(time.minute)}';
}

class _StatsPanel extends StatelessWidget {
  const _StatsPanel({required this.report});

  final WeatherReport report;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        // Darken rather than lighten, so the stats keep their contrast.
        color: Colors.black.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _Stat(
            icon: Icons.water_drop_outlined,
            label: 'Humidity',
            value: '${report.humidityPercent}%',
          ),
          _Stat(
            icon: Icons.thermostat_outlined,
            label: 'Feels like',
            value: '${report.feelsLikeCelsius.round()}°C',
          ),
          _Stat(
            icon: Icons.air_rounded,
            label: 'Wind',
            value: '${report.windSpeedKmh.round()} km/h',
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        children: [
          Icon(icon),
          const SizedBox(height: 4),
          Text(
            value,
            style: textTheme.titleMedium?.copyWith(color: Colors.white),
          ),
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
