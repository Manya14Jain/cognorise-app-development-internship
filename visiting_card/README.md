# Visiting Card (Project 1 · Beginner)

A multi-screen digital visiting card: **Home → About / Skills / Contact**.

- Navigation stack with named routes (`lib/app.dart`); back button pops to Home.
- One theme (seed colour, light + dark) and the bundled **Poppins** font (`lib/theme.dart`).
- Responsive: content is width-capped and centred; Home tiles go side by side
  and the Skills grid grows from 1 to 3 columns as the screen widens.
- Contact rows open the mail app, dialler or browser via `url_launcher`.
- **To personalise:** edit `cardOwner` in `lib/profile.dart`. No screen hard-codes personal details.

```sh
flutter pub get
flutter run            # emulator / device
flutter run -d chrome  # browser
flutter test
```
