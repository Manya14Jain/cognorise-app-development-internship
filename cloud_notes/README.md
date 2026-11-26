# Cloud Notes (Project 6 · Advanced) + AI Chatbot (Bonus)

Notes that sync in real time across every device you sign in on, with an optional photo
per note and a built-in Gemini writing assistant.

## Features

- **Accounts:** email/password sign-up and login with Firebase Authentication. Errors are shown
  in plain language (`lib/auth/auth_error_messages.dart`). The session persists, so you stay
  signed in after restarting.
- **Real-time notes:** create, edit and delete notes in Cloud Firestore under `users/{uid}/notes`.
  The list is a live `snapshots()` stream, so an edit on one device appears on the others within a second.
- **Offline-friendly:** writes go to Firestore's local cache first and sync later; the editor never
  waits for the network.
- **Image attachments:** pick a photo; it is downscaled and stored with the note. It uses Firestore
  bytes, not Firebase Storage, so the project stays on the free plan (see `docs/DECISIONS.md`).
- **State:** Provider supplies FirebaseAuth, Firestore and the signed-in user. `AuthGate` swaps between
  sign-in and notes when the auth state changes.
- **Security:** `firestore.rules` allows each user to read and write only their own notes.
- **AI assistant (bonus):** tap ✨ in the app bar. It is a multi-turn Gemini chat (`firebase_ai`) with
  user/bot bubbles, a typing indicator, and errors shown inline (no network, quota, empty reply).

## Firebase setup

The app is already connected to a Firebase project (`lib/firebase_options.dart`). To use your own:

1. Create a project at <https://console.firebase.google.com> (Spark, the free plan, is enough).
2. **Authentication** → Get started → enable **Email/Password**.
3. **Firestore Database** → Create database.
4. **AI Logic** → Get started → choose **Gemini Developer API** (free tier). This enables the chatbot.
5. Connect the app and deploy the security rules:
   ```sh
   dart pub global activate flutterfire_cli
   flutterfire configure            # rewrites lib/firebase_options.dart
   firebase deploy --only firestore:rules
   ```

## Run and test

```sh
flutter pub get
flutter run              # Android, iOS or Chrome
flutter test             # Firestore/Auth are replaced by in-memory fakes; Gemini by a stub
```

**Testing sync by hand:** run the app on a phone and in Chrome (`flutter run -d chrome`), and log in
with the same account on both. Add or edit a note on one, and it appears on the other. Log in with
a second account to confirm it can't see the first account's notes.
