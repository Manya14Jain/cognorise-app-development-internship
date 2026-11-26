import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_checker/last_weather_cache.dart';
import 'package:weather_checker/open_meteo_client.dart';
import 'package:weather_checker/weather_controller.dart';
import 'package:weather_checker/weather_screen.dart';

import 'fixtures.dart';

Future<void> pumpScreen(WidgetTester tester, MockClient network) async {
  SharedPreferences.setMockInitialValues({});
  final cache = LastWeatherCache(await SharedPreferences.getInstance());
  final controller = WeatherController(
    client: OpenMeteoClient(network),
    cache: cache,
  );
  await tester.pumpWidget(
    MaterialApp(home: WeatherScreen(controller: controller)),
  );
}

void main() {
  testWidgets('searching with an empty field shows a validation message', (
    tester,
  ) async {
    await pumpScreen(tester, offlineOpenMeteo());

    await tester.tap(find.text('Search'));
    await tester.pump();

    expect(find.text('Enter a city name.'), findsOneWidget);
  });

  testWidgets('a found city shows its temperature and humidity', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      fakeOpenMeteo(
        geocodingBody: puneGeocodingJson,
        forecastBody: puneForecastJson,
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'Pune');
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(find.text('Pune, India'), findsOneWidget);
    expect(find.text('32°C'), findsOneWidget);
    expect(find.text('33%'), findsOneWidget);
  });

  testWidgets('an unknown city shows the not-found message and a retry', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      fakeOpenMeteo(geocodingBody: noMatchGeocodingJson),
    );

    await tester.enterText(find.byType(TextFormField), 'Atlantis');
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(
      find.text(const CityNotFoundException('Atlantis').userMessage),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsOneWidget);
  });
}
