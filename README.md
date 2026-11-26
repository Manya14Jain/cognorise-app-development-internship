# Cognorise Infotech: App Development Internship

Three Flutter apps plus the bonus AI chatbot, built for the one-month App Development internship
by **Manya Jain**.

| # | Project | Level | Folder | Highlights |
|---|---------|-------|--------|-----------|
| 1 | Digital Visiting Card | Beginner | [`visiting_card/`](visiting_card) | 4 screens, navigation stack, custom font and theme, responsive layout |
| 5 | Weather Checker | Intermediate | [`weather_checker/`](weather_checker) | REST + JSON (Open-Meteo), loading/error states, offline cache |
| 6 | Notes with Cloud Sync | Advanced | [`cloud_notes/`](cloud_notes) | Firebase Auth, real-time Firestore sync, image attachments, Provider |
| ★ | AI Chatbot (bonus) | Bonus | inside [`cloud_notes/`](cloud_notes) | Gemini via Firebase AI Logic, multi-turn chat, error handling |

Everything runs on free tiers: Open-Meteo needs no key, and Firebase uses the free Spark plan.
No paid services and no secrets are involved.

**Try it without building:** download the APKs from the
[Releases page](https://github.com/Manya14Jain/cognorise-app-development-internship/releases)
and install them on any Android phone.

---

## 1 · Digital Visiting Card

A personal card with **Home → About / Skills / Contact** screens on a navigation stack. It uses the
bundled Poppins font and a single seed-colour theme (light and dark). The layout adapts from phone to desktop.

<p>
  <img src="docs/screenshots/card_home.png" width="200" alt="Home screen with gradient card">
  <img src="docs/screenshots/card_about.png" width="200" alt="About screen">
  <img src="docs/screenshots/card_skills.png" width="200" alt="Skills screen">
  <img src="docs/screenshots/card_contact.png" width="200" alt="Contact screen">
</p>
<img src="docs/screenshots/card_home_wide.png" width="820" alt="Home screen on a wide display: tiles sit side by side">

## 5 · Weather Checker

Search any city to see its temperature, humidity, wind and conditions. The card's sky gradient follows
the weather and the time of day. The last result is cached, so the app still shows it offline.

<p>
  <img src="docs/screenshots/weather_result.png" width="200" alt="Weather result for Mumbai">
  <img src="docs/screenshots/weather_not_found.png" width="200" alt="Unknown city error with retry">
  <img src="docs/screenshots/weather_offline.png" width="200" alt="Offline: last saved result shown under the error">
</p>

## 6 · Cloud Notes + ★ AI Chatbot

Sign up, write notes with an optional photo, and watch them sync live to every device signed in to the
same account. Tap ✨ to chat with a Gemini writing assistant that remembers the conversation.

<p>
  <img src="docs/screenshots/notes_sign_in.png" width="200" alt="Sign-in screen">
  <img src="docs/screenshots/notes_list.png" width="200" alt="Live notes list">
  <img src="docs/screenshots/notes_editor.png" width="200" alt="Note editor with an attached image">
  <img src="docs/screenshots/notes_chat.png" width="200" alt="Gemini assistant answering in the chat">
</p>

---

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

## How it's built

```
visiting_card/lib/     profile.dart (all personal data) → app.dart (routes, theme) → screens/
weather_checker/lib/   open_meteo_client.dart → weather_controller.dart (sealed states) → weather_screen.dart
cloud_notes/lib/       main.dart (Provider) → auth/ (AuthGate, sign-in) → notes/ (repository, screens)
                       assistant/ (Gemini chat: controller, screen, firebase_ai session)
```

- **Visiting card:** personal details are placeholders; edit `visiting_card/lib/profile.dart`.
- **Weather:** uses [Open-Meteo](https://open-meteo.com) instead of OpenWeatherMap, so it works
  without signing up for a key.
- **Cloud Notes:** Firestore security rules (`cloud_notes/firestore.rules`) allow each user to read
  and write only their own notes. Images are stored in Firestore, not Firebase Storage, because
  Storage needs a paid plan. Firebase setup is in [`cloud_notes/README.md`](cloud_notes/README.md).

Every non-obvious choice is recorded with the alternatives that were rejected in
[`docs/DECISIONS.md`](docs/DECISIONS.md).

## Tests

| App | Tests | What they cover |
|-----|------:|-----------------|
| visiting_card | 11 | navigation between all screens, responsive columns, initials |
| weather_checker | 23 | JSON parsing, WMO code mapping, API errors/offline, cache, screen states |
| cloud_notes | 22 | Firestore CRUD + per-user isolation, auth errors, sign-in form, editor, chat |

Network, Firebase and Gemini are replaced with fakes in tests, so `flutter test` runs offline in seconds.
