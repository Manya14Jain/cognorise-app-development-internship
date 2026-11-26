import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_checker/last_weather_cache.dart';
import 'package:weather_checker/open_meteo_client.dart';
import 'package:weather_checker/weather_controller.dart';

import 'fixtures.dart';

Future<LastWeatherCache> emptyCache() async {
  SharedPreferences.setMockInitialValues({});
  return LastWeatherCache(await SharedPreferences.getInstance());
}

void main() {
  test('starts idle when nothing has been cached', () async {
    final controller = WeatherController(
      client: OpenMeteoClient(offlineOpenMeteo()),
      cache: await emptyCache(),
    );

    expect(controller.state, isA<WeatherIdle>());
  });

  test('starts on the cached report after an app restart', () async {
    final cache = await emptyCache();
    await cache.save(cachedMumbaiReport);

    final controller = WeatherController(
      client: OpenMeteoClient(offlineOpenMeteo()),
      cache: cache,
    );

    final state = controller.state as WeatherLoaded;
    expect(state.report.cityName, 'Mumbai');
    expect(state.isFromCache, isTrue);
  });

  test('a successful search becomes the cached report', () async {
    final cache = await emptyCache();
    final controller = WeatherController(
      client: OpenMeteoClient(
        fakeOpenMeteo(
          geocodingBody: puneGeocodingJson,
          forecastBody: puneForecastJson,
        ),
      ),
      cache: cache,
    );

    await controller.search('  Pune ');

    expect(controller.state, isA<WeatherLoaded>());
    expect(cache.read()?.cityName, 'Pune');
  });

  test('an offline search fails with the last saved report attached', () async {
    final cache = await emptyCache();
    await cache.save(cachedMumbaiReport);
    final controller = WeatherController(
      client: OpenMeteoClient(offlineOpenMeteo()),
      cache: cache,
    );

    await controller.search('Pune');

    final state = controller.state as WeatherFailed;
    expect(state.message, const ServiceUnreachableException().userMessage);
    expect(state.lastSavedReport?.cityName, 'Mumbai');
  });

  test('reports loading while a search is in flight', () async {
    final neverResponds = MockClient((_) => Completer<http.Response>().future);
    final controller = WeatherController(
      client: OpenMeteoClient(neverResponds),
      cache: await emptyCache(),
    );

    controller.search('Pune').ignore();

    expect(controller.isLoading, isTrue);
  });
}
