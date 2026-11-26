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
