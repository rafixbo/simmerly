# Changelog

All notable changes to Simmerly are documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/);
versions follow [Semantic Versioning](https://semver.org/).

## [1.0.0] - 2026-12-17

### Added
- Recipe vault: unlimited recipes with tags, collections, favorites,
  ratings, notes, difficulty, prep/cook time and cover emoji.
- Serving scaler with kitchen-fraction formatting and one-tap
  metric/imperial unit conversion with friendly-unit promotion.
- Cooking mode: step-by-step view with progress and timers detected
  from step text.
- 7-day meal planner (breakfast/lunch/dinner/snack) with per-meal
  servings and daily nutrition estimate.
- Smart shopping list generated from the meal plan: ingredients merged
  across recipes and units, grouped by aisle, pantry staples excluded,
  manual items preserved, copy-as-text.
- Natural ingredient-line parser for fast recipe entry
  (`2 cups rice`, `500g chicken`, `1/2 tsp salt`, `salt to taste`).
- Search, filters (favorites/time/collection/tag), five sort orders and
  a "surprise me" picker that avoids recently cooked recipes.
- Cook log, library statistics, collections overview and pantry manager.
- Versioned JSON backup export/import with malformed-entry skipping.
- Dark mode, 12-recipe starter library, seeded demo meal plan.
- Android APK + installable web/PWA demo; fully offline, no account.
- 67 unit/widget tests; CI (analyze/test/web/APK), Pages demo and
  tagged releases with SHA256 checksums.
