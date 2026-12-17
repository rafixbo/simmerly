<p align="center">
  <img src="assets/banner.png" alt="Simmerly — your recipes, your phone, no subscription" width="100%">
</p>

<p align="center">
  <a href="https://github.com/rafixbo/simmerly/actions/workflows/ci.yml"><img src="https://github.com/rafixbo/simmerly/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <a href="https://github.com/rafixbo/simmerly/releases"><img src="https://img.shields.io/github/v/release/rafixbo/simmerly" alt="Release"></a>
  <img src="https://img.shields.io/badge/platform-Android%20%7C%20Web-blue" alt="Platforms">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B" alt="Flutter">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-green" alt="MIT License"></a>
  <img src="https://img.shields.io/badge/account-not%20required-success" alt="No account required">
</p>

# Simmerly 🍲

**A free, open-source, local-first recipe vault, meal planner and smart
shopping list.** Your recipes live on your device — no account, no
subscription, no ads, no server to self-host. It works fully offline, in
the kitchen, with flour on your hands.

**▶ Try the live demo:** https://rafixbo.github.io/simmerly/
**⬇ Android APK:** see [Releases](https://github.com/rafixbo/simmerly/releases)

## Why Simmerly?

Recipe apps used to be buy-once tools you owned. The market leader
recently moved to a yearly subscription with a recipe cap on the free
tier, and most new launches are cloud/AI freemium with the same caps.
The open-source alternatives (Mealie, Tandoor, KitchenOwl, Grocy) are
excellent — but they ask you to run a Docker server before you can save
your first recipe. Simmerly is the missing middle: **install the app,
start cooking.** Full market research: [docs/RESEARCH.md](docs/RESEARCH.md).

## Features

| | Feature | What it does |
|---|---|---|
| 📖 | **Recipe vault** | Unlimited recipes with title, description, cover emoji, difficulty, prep/cook time, tags, collections, notes |
| ⚖️ | **Serving scaler** | Tap +/− and every quantity rescales, formatted the way cooks write: `1½ cup`, `¼ tsp` |
| 🔁 | **Unit conversion** | One tap between metric (g/kg/ml/l) and imperial (oz/lb/cup/tbsp), with kitchen-friendly unit promotion (`1500 g → 1.5 kg`) |
| 👩‍🍳 | **Cooking mode** | Full-screen step-by-step view with progress; timers are detected from step text ("simmer for 25 minutes") |
| 🗓️ | **Meal planner** | 7-day × breakfast/lunch/dinner/snack grid, per-meal serving counts, daily calorie estimate |
| 🧺 | **Smart shopping list** | Builds itself from the week's plan: same ingredient merged across recipes *and units* (`300 g + 0.2 kg rice = 500 g`), grouped by aisle |
| 🧂 | **Pantry staples** | Mark salt/oil/rice once; they're excluded from generated lists |
| 🔎 | **Search & filter** | Multi-word search across title/tags/ingredients, favorites, ≤15/30/45 min, collections, 5 sort orders |
| 🎲 | **Surprise me** | Random pick that avoids whatever you cooked in the last 7 days |
| ⭐ | **Ratings & cook log** | Star ratings, cooked counter, last-cooked date, most-cooked stats |
| 🥗 | **Nutrition estimates** | Per-serving calories/protein/carbs/fat/fiber, summed per planned day |
| ✍️ | **Fast recipe entry** | Paste ingredients one per line — `2 cups rice`, `500g chicken`, `1/2 tsp salt`, `salt to taste` are parsed automatically |
| 💾 | **Backup & restore** | Versioned JSON export/import via clipboard; malformed entries are skipped, never fatal |
| 🌙 | **Dark mode** | Warm dark theme for night cooking |
| 📴 | **Fully offline** | No network calls at all; data stored on-device as JSON |
| 🌱 | **Starter library** | 12 complete recipes on first launch (khichuri, chicken curry, mustard fish, pancakes…) |

## Screenshots & demo

The fastest way to see Simmerly is the **[live web demo](https://rafixbo.github.io/simmerly/)**
— it is the real app, with the starter library and a seeded meal plan.
Your demo data stays in your browser.

<p align="center">
  <img src="assets/logo.png" alt="Simmerly logo" width="140">
  <img src="assets/social-preview.png" alt="Simmerly social preview" width="520">
</p>

## Install

### Android (APK)
Download `simmerly-v1.0.0.apk` from
[Releases](https://github.com/rafixbo/simmerly/releases) and install it
(you may need to allow installs from your browser/files app). Verify with
the published `SHA256SUMS.txt`. The release APK is signed with the
standard Flutter debug key for sideloading; it is not on the Play Store.

### Web
Open https://rafixbo.github.io/simmerly/ — installable as a PWA from
your browser menu.

### Build from source
Requirements: Flutter 3.x (stable) with Dart 3.

```bash
git clone https://github.com/rafixbo/simmerly.git
cd simmerly
flutter pub get
flutter run                 # Android device/emulator or desktop
flutter run -d chrome       # web
flutter test                # 67 tests
flutter build apk --release
flutter build web --release --base-href /simmerly/
```

## How it works

Simmerly is a single Flutter codebase (Android + Web) with a pure-Dart
core: models, kitchen maths (scaling/conversion/fractions), shopping-list
merging, search, statistics and backup are all framework-free modules
with unit tests. State lives in one `ChangeNotifier` persisted as JSON
via `shared_preferences`. Architecture deep-dive:
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) ·
User guide: [docs/USER_GUIDE.md](docs/USER_GUIDE.md) ·
Research: [docs/RESEARCH.md](docs/RESEARCH.md)

## Privacy

- No account, no analytics, no ads, no tracking, no network requests.
- Your recipes, plan and shopping list never leave your device unless
  you export a backup yourself.
- Nutrition values are rough estimates, not medical advice.

## Roadmap

- [ ] Import recipes from a URL (schema.org JSON-LD) — on-device parsing
- [ ] Photo covers from the device gallery
- [ ] Optional encrypted sync (bring your own storage)
- [ ] iOS build + share-sheet import
- [ ] Ingredient substitution hints
- [ ] Bangla and Hindi UI translations

## Contributing

Bug reports, recipes for the starter library, translations and code are
all welcome — see [CONTRIBUTING.md](CONTRIBUTING.md). Please keep the
local-first promise: no feature may require an account or a server.

## License

[MIT](LICENSE) © 2026 Rafi (rafixbo)
