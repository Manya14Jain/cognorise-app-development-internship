import 'package:flutter/material.dart';

import '../weather_condition.dart';
import '../weather_report.dart';

const _conditionIconSize = 72.0;
const _monthAbbreviations = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// The icon-led summary of one [WeatherReport]: condition, temperature and
/// a row of secondary stats.
class WeatherCard extends StatelessWidget {
  const WeatherCard({super.key, required this.report});

  final WeatherReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final place = report.country.isEmpty
        ? report.cityName
        : '${report.cityName}, ${report.country}';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              place,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            Text(
              'As of ${_formatLocalTime(report.observedAtLocalTime)} local time',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _iconFor(report),
                  size: _conditionIconSize,
                  color: colors.primary,
                ),
                const SizedBox(width: 16),
                Text(
                  '${report.temperatureCelsius.round()}°C',
                  style: theme.textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(report.condition.label, style: theme.textTheme.titleMedium),
            const Divider(height: 40),
            Row(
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
          ],
        ),
      ),
    );
  }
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

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: theme.colorScheme.secondary),
          const SizedBox(height: 4),
          Text(value, style: theme.textTheme.titleMedium),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
