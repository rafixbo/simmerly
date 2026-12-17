/// Shopping-list generation, library search/filter/sort, planner queries,
/// statistics and JSON backup. Pure Dart, fully unit-tested.
library;

import 'dart:convert';
import 'dart:math';

import '../models/recipe.dart';
import 'kitchen_math.dart';

const aisleOrder = [
  'Produce',
  'Meat & Fish',
  'Dairy & Eggs',
  'Bakery',
  'Pantry',
  'Spices',
  'Frozen',
  'Drinks',
  'Other',
];

String guessCategory(String name) {
  final n = name.toLowerCase();
  bool has(List<String> words) => words.any(n.contains);
  if (has([
    'chicken',
    'beef',
    'mutton',
    'lamb',
    'fish',
    'prawn',
    'shrimp',
    'egg',
    'meat',
    'sausage',
    'bacon',
    'ham',
    'tuna',
    'salmon',
    'hilsha',
    'rui',
    'katla',
  ])) {
    return n.contains('egg') ? 'Dairy & Eggs' : 'Meat & Fish';
  }
  if (has([
    'milk',
    'yogurt',
    'yoghurt',
    'cheese',
    'butter',
    'cream',
    'ghee',
    'paneer',
    'curd',
  ])) {
    return 'Dairy & Eggs';
  }
  if (has([
    'onion',
    'garlic',
    'ginger',
    'tomato',
    'potato',
    'chili',
    'chilli',
    'lemon',
    'lime',
    'coriander',
    'parsley',
    'mint',
    'carrot',
    'cucumber',
    'spinach',
    'vegetable',
    'apple',
    'banana',
    'mango',
    'pepper',
    'cabbage',
    'cauliflower',
    'beans',
    'peas',
    'mushroom',
    'herb',
    'leaf',
    'leaves',
  ])) {
    return 'Produce';
  }
  if (has(['bread', 'bun', 'tortilla', 'pita', 'naan', 'roti', 'paratha'])) {
    return 'Bakery';
  }
  if (has([
    'cumin',
    'turmeric',
    'paprika',
    'masala',
    'cinnamon',
    'cardamom',
    'clove',
    'bay',
    'spice',
    'curry powder',
    'mustard seed',
    'fenugreek',
    'nutmeg',
    'saffron',
    'oregano',
    'basil',
    'thyme',
    'rosemary',
  ])) {
    return 'Spices';
  }
  if (has([
    'rice',
    'flour',
    'lentil',
    'dal',
    'oil',
    'sugar',
    'salt',
    'pasta',
    'noodle',
    'oats',
    'honey',
    'vinegar',
    'sauce',
    'mustard oil',
    'atta',
    'semolina',
    'chickpea',
    'bean',
    'nut',
    'almond',
    'cashew',
    'raisin',
    'tea',
    'coffee',
    'cocoa',
    'baking',
  ])) {
    return 'Pantry';
  }
  if (has(['frozen', 'ice cream'])) return 'Frozen';
  if (has(['juice', 'soda', 'cola', 'drink'])) return 'Drinks';
  return 'Other';
}

String _mergeKey(String name, String unit) {
  final dimension = dimensionOf(unit);
  // Mass/volume/count merge across units of the same dimension; unknown
  // units (pinch, can) only merge with the identical unit.
  final unitPart = dimension ?? 'unit:${normalizeUnit(unit)}';
  return '${name.trim().toLowerCase()}|$unitPart';
}

/// Builds a merged shopping list from planned (recipe, servings) pairs.
/// Same ingredient in compatible units is summed in the base unit
/// (g / ml / pc); "to taste" items appear once without a quantity.
/// [pantry] names (lowercase) the user already has are excluded.
List<ShoppingItem> buildShoppingList(
  List<(Recipe, int)> planned, {
  Set<String> pantry = const {},
  List<ShoppingItem> existingManual = const [],
}) {
  final merged = <String, ShoppingItem>{};
  final baseQuantities = <String, double>{};

  for (final (recipe, servings) in planned) {
    for (final ingredient in scaleIngredients(recipe, servings)) {
      final name = ingredient.name.trim();
      if (name.isEmpty) continue;
      if (pantry.contains(name.toLowerCase())) continue;
      final key = _mergeKey(name, ingredient.unit);
      final dimension = dimensionOf(ingredient.unit);
      final existing = merged[key];
      if (ingredient.quantity == null) {
        if (existing == null) {
          merged[key] = ShoppingItem(
            id: 'shop-$key',
            name: name,
            category: ingredient.category == 'Other'
                ? guessCategory(name)
                : ingredient.category,
            fromRecipes: [recipe.title],
          );
        } else if (!existing.fromRecipes.contains(recipe.title)) {
          merged[key] = existing.copyWith(
            fromRecipes: [...existing.fromRecipes, recipe.title],
          );
        }
        continue;
      }
      final base = dimension == null
          ? ingredient.quantity!
          : convertQuantity(
              ingredient.quantity!,
              ingredient.unit,
              dimension == 'mass'
                  ? 'g'
                  : dimension == 'volume'
                  ? 'ml'
                  : 'pc',
            )!;
      baseQuantities[key] = (baseQuantities[key] ?? 0) + base;
      final displayUnit = dimension == 'mass'
          ? 'g'
          : dimension == 'volume'
          ? 'ml'
          : dimension == 'count'
          ? 'pc'
          : normalizeUnit(ingredient.unit);
      if (existing == null) {
        merged[key] = ShoppingItem(
          id: 'shop-$key',
          name: name,
          quantity: baseQuantities[key],
          unit: displayUnit,
          category: ingredient.category == 'Other'
              ? guessCategory(name)
              : ingredient.category,
          fromRecipes: [recipe.title],
        );
      } else {
        merged[key] = existing.copyWith(
          quantity: baseQuantities[key],
          fromRecipes: existing.fromRecipes.contains(recipe.title)
              ? existing.fromRecipes
              : [...existing.fromRecipes, recipe.title],
        );
      }
    }
  }

  final items = [...merged.values, ...existingManual];
  items.sort((a, b) {
    final aisle = aisleOrder
        .indexOf(a.category)
        .compareTo(aisleOrder.indexOf(b.category));
    return aisle != 0
        ? aisle
        : a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return items;
}

enum RecipeSort { recentlyAdded, titleAsc, quickest, mostCooked, topRated }

class RecipeFilter {
  const RecipeFilter({
    this.query = '',
    this.tag,
    this.collection,
    this.favoritesOnly = false,
    this.maxMinutes,
    this.difficulty,
    this.sort = RecipeSort.recentlyAdded,
  });

  final String query;
  final String? tag;
  final String? collection;
  final bool favoritesOnly;
  final int? maxMinutes;
  final Difficulty? difficulty;
  final RecipeSort sort;
}

bool _matchesQuery(Recipe r, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  final haystacks = [
    r.title,
    r.description,
    r.collection,
    ...r.tags,
    ...r.ingredients.map((i) => i.name),
  ];
  return q
      .split(RegExp(r'\s+'))
      .every((word) => haystacks.any((h) => h.toLowerCase().contains(word)));
}

List<Recipe> filterRecipes(List<Recipe> recipes, RecipeFilter filter) {
  final result = recipes.where((r) {
    if (!_matchesQuery(r, filter.query)) return false;
    if (filter.tag != null &&
        !r.tags
            .map((t) => t.toLowerCase())
            .contains(filter.tag!.toLowerCase())) {
      return false;
    }
    if (filter.collection != null && r.collection != filter.collection) {
      return false;
    }
    if (filter.favoritesOnly && !r.favorite) return false;
    if (filter.maxMinutes != null && r.totalMinutes > filter.maxMinutes!) {
      return false;
    }
    if (filter.difficulty != null && r.difficulty != filter.difficulty) {
      return false;
    }
    return true;
  }).toList();

  switch (filter.sort) {
    case RecipeSort.titleAsc:
      result.sort(
        (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
    case RecipeSort.quickest:
      result.sort((a, b) => a.totalMinutes.compareTo(b.totalMinutes));
    case RecipeSort.mostCooked:
      result.sort((a, b) => b.cookedCount.compareTo(a.cookedCount));
    case RecipeSort.topRated:
      result.sort((a, b) => b.rating.compareTo(a.rating));
    case RecipeSort.recentlyAdded:
      result.sort(
        (a, b) => (b.createdAt ?? DateTime(2000)).compareTo(
          a.createdAt ?? DateTime(2000),
        ),
      );
  }
  return result;
}

List<String> allTags(List<Recipe> recipes) {
  final tags = <String>{};
  for (final r in recipes) {
    tags.addAll(r.tags);
  }
  return tags.toList()..sort();
}

List<String> allCollections(List<Recipe> recipes) {
  final collections = <String>{};
  for (final r in recipes) {
    if (r.collection.isNotEmpty) collections.add(r.collection);
  }
  return collections.toList()..sort();
}

/// Picks a random recipe, preferring ones not cooked in the last [avoidDays].
Recipe? surprisePick(List<Recipe> recipes, {Random? random, DateTime? now}) {
  if (recipes.isEmpty) return null;
  final rng = random ?? Random();
  final today = now ?? DateTime.now();
  final fresh = recipes.where((r) {
    final last = r.lastCookedAt;
    return last == null || today.difference(last).inDays >= 7;
  }).toList();
  final pool = fresh.isEmpty ? recipes : fresh;
  return pool[rng.nextInt(pool.length)];
}

/// The 7 date keys of the week starting at [start] (normalised to Monday).
List<String> weekKeys(DateTime start) {
  final monday = DateTime(
    start.year,
    start.month,
    start.day,
  ).subtract(Duration(days: start.weekday - 1));
  return List.generate(7, (i) => dateKeyOf(monday.add(Duration(days: i))));
}

List<PlannedMeal> mealsForWeek(List<PlannedMeal> plan, DateTime start) {
  final keys = weekKeys(start).toSet();
  return plan.where((m) => keys.contains(m.dateKey)).toList();
}

/// Total estimated nutrition for one day of planned meals (per planned
/// serving count, i.e. what the household will actually eat).
Nutrition dayNutrition(
  List<PlannedMeal> meals,
  Map<String, Recipe> recipesById,
) {
  var total = const Nutrition();
  for (final meal in meals) {
    final recipe = recipesById[meal.recipeId];
    if (recipe == null) continue;
    total = total + recipe.nutritionPerServing.scale(meal.servings.toDouble());
  }
  return total;
}

class LibraryStats {
  const LibraryStats({
    required this.recipeCount,
    required this.favoriteCount,
    required this.collectionCount,
    required this.totalCooked,
    required this.averageMinutes,
    required this.topTags,
    required this.mostCooked,
    required this.neverCooked,
  });

  final int recipeCount;
  final int favoriteCount;
  final int collectionCount;
  final int totalCooked;
  final double averageMinutes;
  final List<(String, int)> topTags;
  final Recipe? mostCooked;
  final int neverCooked;
}

LibraryStats computeStats(List<Recipe> recipes) {
  final tagCounts = <String, int>{};
  for (final r in recipes) {
    for (final tag in r.tags) {
      tagCounts[tag] = (tagCounts[tag] ?? 0) + 1;
    }
  }
  final topTags = tagCounts.entries.map((e) => (e.key, e.value)).toList()
    ..sort((a, b) => b.$2.compareTo(a.$2));
  Recipe? mostCooked;
  for (final r in recipes) {
    if (r.cookedCount > 0 &&
        (mostCooked == null || r.cookedCount > mostCooked.cookedCount)) {
      mostCooked = r;
    }
  }
  return LibraryStats(
    recipeCount: recipes.length,
    favoriteCount: recipes.where((r) => r.favorite).length,
    collectionCount: allCollections(recipes).length,
    totalCooked: recipes.fold(0, (sum, r) => sum + r.cookedCount),
    averageMinutes: recipes.isEmpty
        ? 0
        : recipes.fold(0, (sum, r) => sum + r.totalMinutes) / recipes.length,
    topTags: topTags.take(8).toList(),
    mostCooked: mostCooked,
    neverCooked: recipes.where((r) => r.cookedCount == 0).length,
  );
}

/// Versioned JSON backup of the whole library. Import validates the
/// envelope and skips malformed entries instead of failing wholesale.
class Backup {
  static const formatVersion = 1;

  static String export({
    required List<Recipe> recipes,
    required List<PlannedMeal> plan,
    required List<ShoppingItem> shopping,
    required Set<String> pantry,
  }) {
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'simmerly',
      'formatVersion': formatVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'recipes': recipes.map((r) => r.toJson()).toList(),
      'plan': plan.map((m) => m.toJson()).toList(),
      'shopping': shopping.map((s) => s.toJson()).toList(),
      'pantry': pantry.toList(),
    });
  }

  static ({
    List<Recipe> recipes,
    List<PlannedMeal> plan,
    List<ShoppingItem> shopping,
    Set<String> pantry,
    int skipped,
  })
  import(String text) {
    final decoded = jsonDecode(text);
    if (decoded is! Map) {
      throw const FormatException('Backup must be a JSON object.');
    }
    final map = decoded.cast<String, Object?>();
    if (map['app'] != 'simmerly') {
      throw const FormatException('This file is not a Simmerly backup.');
    }
    final version = (map['formatVersion'] as num? ?? 0).toInt();
    if (version > formatVersion) {
      throw FormatException(
        'Backup format v$version is newer than this app understands (v$formatVersion). Update Simmerly first.',
      );
    }
    var skipped = 0;
    List<T> parseList<T>(
      String key,
      T Function(Map<String, Object?>) fromJson,
    ) {
      final raw = map[key];
      if (raw is! List) return [];
      final out = <T>[];
      for (final entry in raw) {
        if (entry is Map) {
          try {
            out.add(fromJson(entry.cast<String, Object?>()));
          } catch (_) {
            skipped++;
          }
        } else {
          skipped++;
        }
      }
      return out;
    }

    final recipes = parseList(
      'recipes',
      Recipe.fromJson,
    ).where((r) => r.id.isNotEmpty && r.title.isNotEmpty).toList();
    return (
      recipes: recipes,
      plan: parseList('plan', PlannedMeal.fromJson),
      shopping: parseList('shopping', ShoppingItem.fromJson),
      pantry: ((map['pantry'] as List?) ?? const [])
          .map((e) => e.toString().toLowerCase())
          .toSet(),
      skipped: skipped,
    );
  }
}

/// Parses a pasted ingredient line like "2 cups rice", "500g chicken",
/// "1/2 tsp salt", "salt to taste" into an [Ingredient].
Ingredient parseIngredientLine(String line) {
  final text = line.trim();
  final match = RegExp(
    r'^(\d+(?:\.\d+)?(?:\s+\d+/\d+)?|\d+/\d+)\s*([a-zA-Z ]{0,12}?)?\s+(.+)$',
  ).firstMatch(text);
  if (match == null) {
    final toTaste = text.toLowerCase().endsWith('to taste');
    final name = toTaste
        ? text.substring(0, text.length - 'to taste'.length).trim()
        : text;
    return Ingredient(
      name: name,
      note: toTaste ? 'to taste' : '',
      category: guessCategory(name),
    );
  }
  final qtyText = match.group(1)!;
  double quantity;
  if (qtyText.contains(' ')) {
    final parts = qtyText.split(RegExp(r'\s+'));
    final frac = parts[1].split('/');
    quantity =
        double.parse(parts[0]) + double.parse(frac[0]) / double.parse(frac[1]);
  } else if (qtyText.contains('/')) {
    final frac = qtyText.split('/');
    quantity = double.parse(frac[0]) / double.parse(frac[1]);
  } else {
    quantity = double.parse(qtyText);
  }
  var unit = (match.group(2) ?? '').trim();
  var name = match.group(3)!.trim();
  // "500g chicken" arrives as quantity 500, unit "g", name "chicken";
  // "2 eggs" arrives as unit "" name "eggs". If the captured unit is not a
  // known unit, it is really part of the name ("2 large eggs").
  if (unit.isNotEmpty && dimensionOf(unit) == null) {
    name = '$unit $name';
    unit = '';
  }
  return Ingredient(
    name: name,
    quantity: quantity,
    unit: normalizeUnit(unit),
    category: guessCategory(name),
  );
}
