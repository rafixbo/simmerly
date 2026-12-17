# Simmerly user guide

## First launch
Simmerly opens with a 12-recipe starter library and a few meals already
planned for this week, so every tab has something in it. Delete or edit
anything — it is your library now. **Reset to starter library** lives in
the Kitchen tab if you ever want a clean slate.

## Recipes tab
- **Search** matches title, description, tags, collection and ingredient
  names. Multiple words must all match (`egg rice`).
- **Filter chips**: favorites, maximum total time, collections, tags.
- **Sort** (top-right): recently added, title, quickest, most cooked,
  top rated.
- **🎲 Surprise me** picks a random recipe, avoiding anything you cooked
  in the last 7 days.
- **New recipe** opens the editor (see below).

## Recipe page
- **Servings stepper** rescales every ingredient live, with kitchen
  fractions (`1½ cup`).
- **Metric / Imperial** toggle converts all quantities.
- Tick ingredients off as you gather them; tap the **fridge icon** to
  mark "I already have this" — pantry items are left out of generated
  shopping lists.
- **Cooking mode** walks step by step with a progress bar. If a step
  mentions a time ("simmer for 25 minutes"), a timer is offered.
- Star-rating, **I cooked this** log, duplicate, copy-as-text, add to
  meal plan and delete are all on this page.

## Adding a recipe
Ingredients are one per line, written naturally:

```
2 cups rice
500g chicken
1/2 tsp salt
2 large onions
coriander leaves to taste
```

Simmerly parses quantity, unit and name automatically, guesses the
shopping aisle, and scaling/conversion/merging then work for free.
Method steps are also one per line; mention times in steps to get
cooking-mode timers.

## Plan tab
A Monday–Sunday grid with breakfast, lunch, dinner and snack slots.
Tap **Add recipe**, choose how many people you are cooking for, done.
Each day shows an estimated calorie total for the planned meals.
**Build shopping list from this week** turns the whole week into one
merged list.

## Shopping tab
- Generated items are merged across recipes and units and grouped by
  aisle, with the source recipes shown underneath.
- Add your own items in the same natural format (`2 kg potatoes`).
- Tick items into the basket, clear checked items, or **copy the list
  as text** to send to whoever is going to the market.
- Manual items survive when you rebuild from the meal plan.

## Kitchen tab
Library statistics (recipes, favorites, times cooked, most cooked, top
tags), collections, pantry staples, dark mode, unit preference, and
**backup export/import**.

## Backup & moving phones
Kitchen → **Export backup** copies a JSON backup to your clipboard;
paste it into a note or file. On the new phone, Kitchen → **Import
backup** and paste it back. No account is involved at any point.

## FAQ
**Does Simmerly need internet?** No. It makes no network requests.
**Where is my data?** On your device only (browser storage for the web
demo). Export a backup before clearing app/browser data.
**Are nutrition numbers accurate?** They are estimates per serving —
useful for planning, not medical advice.
**Can I use my own units like "pinch" or "can"?** Yes; unknown units are
kept exactly as written and are not converted.
