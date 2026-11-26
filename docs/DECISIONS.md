# Decisions

## 2026-11-26 — One repo, one Flutter app per project
Context: The brief asks for a single public repo containing three projects.
Decision: Three independent Flutter apps side by side, each with its own pubspec and tests.
Alternatives: One app with all projects as tabs — rejected: couples unrelated dependencies
(Firebase would load for the visiting card) and makes each project harder to review alone.
Consequences: Some repeated setup (theme, analysis options) across apps; each app stays small.

## 2026-11-26 — Visiting card: profile data in one file
Context: The card shows placeholder details that the owner must replace before sharing.
Decision: All personal data lives in a single `Profile` value (`cardOwner`); screens only render it.
Alternatives: Hard-coding text in each screen — rejected: editing means hunting through four files.
Consequences: Screens take `Profile` in their constructor, which also makes them easy to test.

## 2026-11-26 — Visiting card: bundle the font instead of google_fonts
Context: The brief asks for a custom font.
Decision: Ship Poppins TTFs as assets (OFL licence included).
Alternatives: `google_fonts` package — rejected: downloads at runtime, so the first launch
offline falls back to the system font, and it adds a dependency.
Consequences: ~600 KB of font assets in the bundle.

## 2026-11-26 — Weather: Open-Meteo instead of OpenWeatherMap
Context: The brief suggests OpenWeatherMap, which needs an API key; the repo will be public.
Decision: Use Open-Meteo (free, key-less, CORS-enabled so it also works on web).
Alternatives: OpenWeatherMap with key via `--dart-define` — rejected: a key compiled into an
app (especially a web build) is readable by anyone, and reviewers couldn't run it without one.
Consequences: Two requests per search (geocode, then forecast) instead of one.

## 2026-11-26 — Weather: sealed state class + ChangeNotifier, no state library
Context: Screen must show loading, success, error and cached-offline states cleanly.
Decision: `sealed class WeatherState` with four cases; `WeatherController extends ChangeNotifier`
rendered by `ListenableBuilder`.
Alternatives: Provider/Riverpod — rejected for one screen with one controller: passing it in
the constructor is simpler. Booleans like `isLoading`/`error` — rejected: allow impossible combos.
Consequences: The `switch` in `WeatherScreen` fails to compile if a state is forgotten.

## 2026-11-26 — Weather: cache only the last successful report
Context: Brief asks to cache the last searched result for offline viewing.
Decision: One JSON string in `shared_preferences`, overwritten on each success, never on failure.
Alternatives: sqflite/hive history — rejected: no requirement for history; extra dependency.
Consequences: A failed search never erases the last good result.

## 2026-11-26 — Notes: images stored inline in Firestore, not Firebase Storage
Context: The brief suggests Firebase Storage, but new projects need the paid Blaze plan for it;
the submission must stay entirely free (Spark plan).
Decision: Downscale on pick (max 1280 px wide, JPEG quality 70), reject anything over 700 KB, and
store the bytes in the note document as a Firestore `Blob`.
Alternatives: Firebase Storage — rejected: requires billing. Base64 string — rejected: ~33% bigger
than raw bytes for the same image, and Firestore has a native bytes type.
Consequences: One image per note, capped by Firestore's 1 MiB document limit. Every note fetch
downloads its image, which is fine at this scale. Moving to Storage later only changes the repository.

## 2026-11-26 — Notes: Provider for dependency injection, auth stream as the source of truth
Context: Screens need FirebaseAuth, Firestore and the current user; tests need fakes instead.
Decision: `main.dart` provides FirebaseAuth, FirebaseFirestore and `StreamProvider<User?>`. `AuthGate`
watches the user and creates a `NotesRepository` scoped (and keyed) to that uid.
Alternatives: Riverpod — rejected: more concepts for the same result in a small app. Calling
`FirebaseAuth.instance` inside widgets — rejected: untestable without a real Firebase project.
Consequences: Tests use `MockFirebaseAuth`/`FakeFirebaseFirestore` with the real screens.
Routes pushed above the scoped provider get the repository through their constructor.

## 2026-11-26 — Notes: don't await Firestore writes in the UI
Context: A write's Future completes only on server acknowledgement, so offline it can stay pending a long time.
Decision: The editor closes as soon as the write is issued. Firestore applies it to the local cache,
and the live list shows it at once. A rejected write is reported later through a snackbar.
Alternatives: Awaiting with a spinner — rejected: the editor would freeze whenever the device is offline.
Consequences: Offline edits feel instant and sync when the network returns.

## 2026-11-26 — Notes: client timestamps for ordering
Context: Notes are ordered by `updatedAt`.
Decision: The repository writes `Timestamp.fromDate(clock())`; the clock is injected for tests.
Alternatives: `FieldValue.serverTimestamp()` — rejected: it reads back as null until the server
acknowledges the write, which breaks ordering for notes written offline.
Consequences: Ordering trusts device clocks; a badly skewed clock can misorder that device's notes.

## 2026-11-26 — Chatbot: firebase_ai (Firebase AI Logic) instead of google_generative_ai + API key
Context: The bonus asks for Gemini inside one of the apps. `google_generative_ai` is deprecated,
and it needs an API key that would ship inside the app.
Decision: `firebase_ai` with the Gemini Developer API backend (free tier), added to Cloud Notes,
which already uses Firebase. Multi-turn context comes from the SDK's `ChatSession`, which resends history.
Alternatives: AI Studio key in `--dart-define` — rejected: anyone can extract it from an APK or web build.
Consequences: Gemini must be enabled once in the Firebase console (AI Logic → Get started).
`ChatController` depends only on a `PromptSender` function, so it is tested without the network.

## 2026-11-26 — Notes: commit the Firebase client config
Context: `firebase_options.dart`, `google-services.json` and `GoogleService-Info.plist` contain an API key.
Decision: Commit them, so a fresh clone runs against the live project with no setup.
Alternatives: Gitignore them and make reviewers run `flutterfire configure` — rejected: it needs
access to the Firebase project. These keys only identify the project; Firebase's docs state they are not secrets.
Consequences: Access control lives in `firestore.rules` (owner-only, field allow-list), not in hiding the key.
GitHub may still raise a secret-scanning alert for the key; it can be dismissed as "used in tests"/public.

## 2026-11-26 — Chatbot: App Check not enforced for AI Logic
Context: Firebase began rejecting Gemini requests ("App Check token is invalid") once enforcement was on,
and the app ships as a sideloaded APK and a web build.
Decision: Leave App Check unenforced for Firebase AI Logic.
Alternatives: Enforce with Play Integrity — rejected: it only attests apps installed from the Play Store, so
every shared APK would fail. reCAPTCHA for web only — rejected: Android would still need a provider.
Consequences: Someone could spend the project's free Gemini quota. On the Spark plan that can't create a bill.
Revisit when the app is published to the Play Store.
