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
