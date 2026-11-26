import 'package:flutter_test/flutter_test.dart';
import 'package:weather_checker/open_meteo_client.dart';
import 'package:weather_checker/weather_condition.dart';

import 'fixtures.dart';

void main() {
  test('parses temperature, humidity and condition for a found city', () async {
    final client = OpenMeteoClient(
      fakeOpenMeteo(
        geocodingBody: puneGeocodingJson,
        forecastBody: puneForecastJson,
      ),
    );

    final report = await client.fetchCurrentWeather('Pune');

    expect(report.cityName, 'Pune');
    expect(report.temperatureCelsius, 31.5);
    expect(report.humidityPercent, 33);
    expect(report.condition, WeatherCondition.clear);
  });

  test('throws CityNotFoundException when geocoding has no results', () {
    final client = OpenMeteoClient(
      fakeOpenMeteo(geocodingBody: noMatchGeocodingJson),
    );

    expect(
      client.fetchCurrentWeather('Atlantis'),
      throwsA(isA<CityNotFoundException>()),
    );
  });

  test('throws WeatherServiceException on a non-200 response', () {
    final client = OpenMeteoClient(
      fakeOpenMeteo(geocodingBody: 'Bad gateway', statusCode: 502),
    );

    expect(
      client.fetchCurrentWeather('Pune'),
      throwsA(isA<WeatherServiceException>()),
    );
  });

  test('throws ServiceUnreachableException when there is no network', () {
    final client = OpenMeteoClient(offlineOpenMeteo());

    expect(
      client.fetchCurrentWeather('Pune'),
      throwsA(isA<ServiceUnreachableException>()),
    );
  });
}
