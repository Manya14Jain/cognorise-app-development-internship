import 'package:flutter_test/flutter_test.dart';
import 'package:weather_checker/weather_condition.dart';

void main() {
  final expectedGroups = {
    0: WeatherCondition.clear,
    2: WeatherCondition.partlyCloudy,
    3: WeatherCondition.overcast,
    48: WeatherCondition.fog,
    55: WeatherCondition.drizzle,
    63: WeatherCondition.rain,
    81: WeatherCondition.rain,
    75: WeatherCondition.snow,
    86: WeatherCondition.snow,
    95: WeatherCondition.thunderstorm,
  };

  for (final MapEntry(key: code, value: condition) in expectedGroups.entries) {
    test('maps WMO code $code to ${condition.name}', () {
      expect(WeatherCondition.fromWmoCode(code), condition);
    });
  }

  test('maps a code outside the WMO table to unknown', () {
    expect(WeatherCondition.fromWmoCode(42), WeatherCondition.unknown);
  });
}
