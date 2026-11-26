# Weather Checker (Project 5 · Intermediate)

Search any city and see its current temperature, humidity, wind and conditions.

- **API:** [Open-Meteo](https://open-meteo.com): free, no API key, so there is no secret to leak.
  Geocoding turns the city name into coordinates, then the forecast API returns current conditions.
- **States:** idle / loading / loaded / failed, modelled as a sealed class (`lib/weather_controller.dart`),
  so the screen's `switch` is checked by the compiler.
- **Offline:** the last successful result is cached with `shared_preferences`. The app opens on it,
  and a failed search shows it under the error.
- **Errors:** no network, timeout, unknown city and server errors each get a clear message and a *Try again* button.

```sh
flutter pub get
flutter run            # emulator / device
flutter run -d chrome  # browser
flutter test           # network is faked with package:http's MockClient
```
