# Cognorise Infotech: App Development Internship

Three Flutter apps plus the bonus AI chatbot, built for the one-month App Development internship.

| # | Project | Level | Folder | Highlights |
|---|---------|-------|--------|-----------|
| 1 | Digital Visiting Card | Beginner | [`visiting_card/`](visiting_card) | 4 screens, navigation stack, custom font and theme, responsive grid |
| 5 | Weather Checker | Intermediate | [`weather_checker/`](weather_checker) | REST + JSON (Open-Meteo), loading/error states, offline cache |
| 6 | Notes with Cloud Sync | Advanced | [`cloud_notes/`](cloud_notes) | Firebase Auth, real-time Firestore sync, image attachments, Provider |
| ★ | AI Chatbot (bonus) | Bonus | inside [`cloud_notes/`](cloud_notes) | Gemini via Firebase AI Logic, multi-turn chat, error handling |

Everything runs on free tiers: Open-Meteo needs no key, and Firebase uses the free Spark plan.
No API keys or secrets are stored in this repo.

## Run any app

Requires the [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.44+).

```sh
cd visiting_card        # or weather_checker / cloud_notes
flutter pub get
flutter run             # pick an emulator, a phone, or Chrome
flutter test            # unit + widget tests
flutter analyze         # lints (clean)
```

Build an installable Android app with `flutter build apk --release`.
The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

## Project notes

- **Visiting card:** personal details are placeholders; edit `visiting_card/lib/profile.dart`.
- **Weather:** uses [Open-Meteo](https://open-meteo.com) instead of OpenWeatherMap, so it works
  without signing up for a key. The last result is cached for offline viewing.
- **Cloud Notes + chatbot:** see [`cloud_notes/README.md`](cloud_notes/README.md) for Firebase setup.
  Images are stored inside Firestore, not Firebase Storage, because Storage needs a paid plan.

Why each technical choice was made (and what was rejected) is in [`docs/DECISIONS.md`](docs/DECISIONS.md).

## Tests

| App | Tests | What they cover |
|-----|------:|-----------------|
| visiting_card | 11 | navigation between all screens, responsive columns, initials |
| weather_checker | 23 | JSON parsing, WMO code mapping, API errors/offline, cache, screen states |
| cloud_notes | 22 | Firestore CRUD + per-user isolation, auth errors, sign-in form, editor, chat |
