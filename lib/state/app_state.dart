/// Application state: library, plan, shopping list, pantry and settings.
/// Everything is stored on-device as JSON in SharedPreferences — no
/// account, no server, works fully offline.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/seed_recipes.dart';
import '../models/recipe.dart';
import '../services/kitchen_math.dart';
import '../services/library.dart';

class AppState extends ChangeNotifier {
  AppState({this._prefs});

  SharedPreferences? _prefs;
  bool loaded = false;

  List<Recipe> recipes = [];
  List<PlannedMeal> plan = [];
  List<ShoppingItem> shopping = [];
  Set<String> pantry = {};
  UnitSystem unitSystem = UnitSystem.metric;
  bool darkMode = false;

  static const _key = 'simmerly.state.v1';

  Map<String, Recipe> get recipesById => {for (final r in recipes) r.id: r};

  Future<void> load() async {
    _prefs ??= await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_key);
    if (raw == null) {
      recipes = List.of(seedRecipes);
      _seedPlan();
    } else {
      try {
        final map = (jsonDecode(raw) as Map).cast<String, Object?>();
        recipes = ((map['recipes'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => Recipe.fromJson(e.cast<String, Object?>()))
            .toList();
        plan = ((map['plan'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => PlannedMeal.fromJson(e.cast<String, Object?>()))
            .toList();
        shopping = ((map['shopping'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => ShoppingItem.fromJson(e.cast<String, Object?>()))
            .toList();
        pantry = ((map['pantry'] as List?) ?? const [])
            .map((e) => e.toString().toLowerCase())
            .toSet();
        unitSystem = map['unitSystem'] == 'imperial'
            ? UnitSystem.imperial
            : UnitSystem.metric;
        darkMode = map['darkMode'] as bool? ?? false;
      } catch (_) {
        // Corrupt state should never brick the app: fall back to the
        // starter library and let the user restore from a backup.
        recipes = List.of(seedRecipes);
        plan = [];
        shopping = [];
        pantry = {};
      }
    }
    loaded = true;
    notifyListeners();
    await _save();
  }

  void _seedPlan() {
    final today = DateTime.now();
    final keys = weekKeys(today);
    final todayKey = dateKeyOf(today);
    final idx = keys.indexOf(todayKey);
    PlannedMeal meal(int dayOffset, MealSlot slot, String recipeId, int s) {
      final day = keys[(idx + dayOffset).clamp(0, 6)];
      return PlannedMeal(
        id: 'seed-plan-$dayOffset-${slot.name}',
        dateKey: day,
        slot: slot,
        recipeId: recipeId,
        servings: s,
      );
    }

    plan = [
      meal(0, MealSlot.dinner, 'seed-khichuri', 4),
      meal(1, MealSlot.breakfast, 'seed-oats', 2),
      meal(1, MealSlot.dinner, 'seed-chicken-curry', 4),
      meal(2, MealSlot.dinner, 'seed-egg-fried-rice', 2),
    ];
  }

  Future<void> _save() async {
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setString(
      _key,
      jsonEncode({
        'recipes': recipes.map((r) => r.toJson()).toList(),
        'plan': plan.map((m) => m.toJson()).toList(),
        'shopping': shopping.map((s) => s.toJson()).toList(),
        'pantry': pantry.toList(),
        'unitSystem': unitSystem.name,
        'darkMode': darkMode,
      }),
    );
  }

  void _commit() {
    notifyListeners();
    _save();
  }

  String newId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}';

  // --- Recipes -----------------------------------------------------------
  void upsertRecipe(Recipe recipe) {
    final i = recipes.indexWhere((r) => r.id == recipe.id);
    if (i >= 0) {
      recipes[i] = recipe;
    } else {
      recipes = [recipe, ...recipes];
    }
    _commit();
  }

  void deleteRecipe(String id) {
    recipes = recipes.where((r) => r.id != id).toList();
    plan = plan.where((m) => m.recipeId != id).toList();
    _commit();
  }

  Recipe duplicateRecipe(Recipe recipe) {
    final copy = recipe.copyWith(
      id: newId('recipe'),
      title: '${recipe.title} (copy)',
      cookedCount: 0,
    );
    upsertRecipe(copy);
    return copy;
  }

  void toggleFavorite(String id) {
    recipes = recipes
        .map((r) => r.id == id ? r.copyWith(favorite: !r.favorite) : r)
        .toList();
    _commit();
  }

  void rateRecipe(String id, int rating) {
    recipes = recipes
        .map((r) => r.id == id ? r.copyWith(rating: rating) : r)
        .toList();
    _commit();
  }

  void markCooked(String id) {
    recipes = recipes
        .map(
          (r) => r.id == id
              ? r.copyWith(
                  cookedCount: r.cookedCount + 1,
                  lastCookedAt: DateTime.now(),
                )
              : r,
        )
        .toList();
    _commit();
  }

  // --- Planner -----------------------------------------------------------
  void addPlannedMeal(PlannedMeal meal) {
    plan = [...plan, meal];
    _commit();
  }

  void removePlannedMeal(String id) {
    plan = plan.where((m) => m.id != id).toList();
    _commit();
  }

  List<PlannedMeal> mealsOn(String dateKey) =>
      plan.where((m) => m.dateKey == dateKey).toList()
        ..sort((a, b) => a.slot.index.compareTo(b.slot.index));

  // --- Shopping ----------------------------------------------------------
  /// Regenerates the generated part of the list from the current week's
  /// plan, keeping manual items and checked state where names still match.
  void generateShoppingFromWeek(DateTime weekStart) {
    final byId = recipesById;
    final pairs = <(Recipe, int)>[];
    for (final meal in mealsForWeek(plan, weekStart)) {
      final recipe = byId[meal.recipeId];
      if (recipe != null) pairs.add((recipe, meal.servings));
    }
    final manual = shopping.where((s) => s.manual).toList();
    final checkedNames = shopping
        .where((s) => s.checked)
        .map((s) => s.id)
        .toSet();
    shopping = buildShoppingList(pairs, pantry: pantry, existingManual: manual)
        .map((s) => checkedNames.contains(s.id) ? s.copyWith(checked: true) : s)
        .toList();
    _commit();
  }

  void addManualShoppingItem(
    String name, {
    double? quantity,
    String unit = '',
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    shopping = [
      ...shopping,
      ShoppingItem(
        id: newId('manual'),
        name: trimmed,
        quantity: quantity,
        unit: unit,
        category: guessCategory(trimmed),
        manual: true,
      ),
    ];
    _commit();
  }

  void toggleShoppingChecked(String id) {
    shopping = shopping
        .map((s) => s.id == id ? s.copyWith(checked: !s.checked) : s)
        .toList();
    _commit();
  }

  void removeShoppingItem(String id) {
    shopping = shopping.where((s) => s.id != id).toList();
    _commit();
  }

  void clearCheckedShopping() {
    shopping = shopping.where((s) => !s.checked).toList();
    _commit();
  }

  // --- Pantry ------------------------------------------------------------
  void togglePantry(String name) {
    final key = name.trim().toLowerCase();
    if (key.isEmpty) return;
    pantry = {...pantry};
    if (!pantry.remove(key)) pantry.add(key);
    _commit();
  }

  bool inPantry(String name) => pantry.contains(name.trim().toLowerCase());

  // --- Settings / backup -------------------------------------------------
  void setUnitSystem(UnitSystem system) {
    unitSystem = system;
    _commit();
  }

  void setDarkMode(bool value) {
    darkMode = value;
    _commit();
  }

  String exportBackup() => Backup.export(
    recipes: recipes,
    plan: plan,
    shopping: shopping,
    pantry: pantry,
  );

  int importBackup(String text, {bool replace = true}) {
    final data = Backup.import(text);
    if (replace) {
      recipes = data.recipes;
      plan = data.plan;
      shopping = data.shopping;
      pantry = data.pantry;
    } else {
      final existing = recipesById;
      recipes = [
        ...recipes,
        ...data.recipes.where((r) => !existing.containsKey(r.id)),
      ];
    }
    _commit();
    return data.skipped;
  }

  void resetToStarterLibrary() {
    recipes = List.of(seedRecipes);
    plan = [];
    shopping = [];
    pantry = {};
    _seedPlan();
    _commit();
  }
}
