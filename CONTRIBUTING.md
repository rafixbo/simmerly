# Contributing to Simmerly

Thanks for helping keep recipes free and local-first.

## Ground rules
- **Local-first is non-negotiable.** No feature may require an account,
  a server, analytics or a network call. Optional sync must be
  bring-your-own-storage and off by default.
- English only in code, comments and docs.
- No secrets, API keys or personal data in commits.

## Development
```bash
flutter pub get
flutter analyze   # must stay at zero issues
flutter test      # must stay green; add tests for new logic
flutter run -d chrome
```

## Where things live
- Pure logic (scaling, conversion, merging, search, backup) goes in
  `lib/services/` with unit tests in `test/`.
- UI goes in `lib/screens/` and `lib/widgets/`.
- Starter-library recipes go in `lib/data/seed_recipes.dart` — original
  recipes only, with ingredients, steps and a nutrition estimate.

## Pull requests
Keep PRs focused, describe what changed and how you tested it, and run
`flutter analyze && flutter test` before pushing. Recipe, translation
and documentation contributions are just as welcome as code.
