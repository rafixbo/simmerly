# Simmerly architecture

Simmerly is one Flutter codebase for Android and Web, built around a
pure-Dart core so every kitchen rule can be unit-tested without a device.

## Module map

```
lib/
  main.dart                  App shell: theme, 4-tab navigation, state wiring
  theme.dart                 Flat-colour palette (tomato/cream/plum/sage), cover colours
  models/
    recipe.dart              Recipe, Ingredient, Nutrition, PlannedMeal,
                             ShoppingItem, MealSlot, Difficulty, date keys
  services/
    kitchen_math.dart        Unit table + conversion, friendly-unit promotion,
                             fraction formatting, serving scaling, step-timer
                             detection, duration/clock formatting
    library.dart             Shopping-list generation + merging, aisle
                             guessing, search/filter/sort, surprise pick,
                             week planner maths, day nutrition, library
                             statistics, versioned JSON backup, ingredient
                             line parser
  data/
    seed_recipes.dart        12-recipe starter library (original recipes)
  state/
    app_state.dart           Single ChangeNotifier: recipes, plan, shopping,
                             pantry, settings; JSON persistence via
                             shared_preferences; corrupt-state fallback
  screens/
    home_screen.dart         Library grid, search, filter chips, sort, surprise
    recipe_detail_screen.dart  Scaler, ingredients checklist, nutrition,
                             method, rating, cooking mode with timers
    recipe_editor_screen.dart  Create/edit with paste-friendly ingredient entry
    planner_screen.dart      7-day × 4-slot meal planner
    shopping_screen.dart     Aisle-grouped list, manual add, copy as text
    more_screen.dart         Stats, collections, pantry, settings, backup
  widgets/
    recipe_card.dart         Recipe card, empty state, section title
test/
  kitchen_math_test.dart     Conversion, fractions, scaling, timers
  library_test.dart          Merging, search, planner, stats, backup, parser
  app_test.dart              Widget flows + persistence + backup round-trip
```

## Design decisions

### Local-first, no backend
There is no server, account, or network call anywhere in the app. State
is a single JSON document in `shared_preferences`
(`simmerly.state.v1`). This keeps the privacy promise absolute and makes
backup a plain-text export the user owns.

### Pure-Dart core
`models/` and `services/` import no Flutter code. Scaling, conversion,
merging, searching, statistics and backup are deterministic functions —
67 tests cover them plus the main widget flows.

### Units as dimensions
Every known unit maps to a dimension (mass/volume/count) and a factor to
a base unit (g/ml/pc). Conversion only happens inside a dimension;
unknown units ("pinch", "can") are preserved verbatim and only merge
with themselves. Display uses *friendly-unit promotion*: 1500 g shows as
1.5 kg, 48 tsp as 1 cup, while spoon measures stay spoons in metric mode.

### Shopping-list merging
`buildShoppingList` scales each planned recipe to its planned servings,
converts every ingredient to its base unit, and sums by
`name + dimension`. "To taste" items appear once without a quantity.
Pantry staples are excluded, manual items survive regeneration, and the
result is sorted by aisle order (Produce → … → Other), with the aisle
guessed from the ingredient name when the recipe does not specify one.

### Ingredient-line parser
The editor accepts one ingredient per line in the form people actually
write: `2 cups rice`, `500g chicken`, `1 1/2 cups flour`,
`2 large onions` (the adjective is not mistaken for a unit),
`salt to taste`. Parsing at entry time is what makes scaling, conversion
and merging work without a form full of dropdowns.

### Step timers
Cooking mode scans each step for durations (`25 minutes`, `45-50
minutes` → upper bound, `1 hour 10 minutes`, `30 seconds`) and offers a
countdown with haptic feedback on completion.

### Backup format
```json
{
  "app": "simmerly",
  "formatVersion": 1,
  "exportedAt": "2026-12-17T13:23:00.000",
  "recipes": [ ... ],
  "plan": [ ... ],
  "shopping": [ ... ],
  "pantry": ["salt", "oil"]
}
```
Import validates the envelope, rejects foreign/newer formats with a
clear message, and skips malformed entries instead of failing wholesale.

### Failure behaviour
Corrupt persisted state falls back to the starter library rather than
crashing; the user can restore from a backup. Nothing in the app can
lose data to a network error because there is no network.

## Testing

```bash
flutter analyze   # zero issues
flutter test      # 67 tests: unit + widget + persistence
```

CI runs analyze + tests + web build on every push, builds a release APK,
deploys the web demo to GitHub Pages, and attaches APK + SHA256 checksums
to tagged releases.
