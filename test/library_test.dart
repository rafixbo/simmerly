import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:simmerly/data/seed_recipes.dart';
import 'package:simmerly/models/recipe.dart';
import 'package:simmerly/services/library.dart';

Recipe makeRecipe(
  String id,
  String title, {
  List<Ingredient> ingredients = const [],
  int servings = 4,
  List<String> tags = const [],
  String collection = '',
  bool favorite = false,
  int prep = 5,
  int cook = 10,
  int cooked = 0,
  int rating = 0,
  DateTime? createdAt,
  DateTime? lastCookedAt,
}) {
  return Recipe(
    id: id,
    title: title,
    servings: servings,
    ingredients: ingredients,
    tags: tags,
    collection: collection,
    favorite: favorite,
    prepMinutes: prep,
    cookMinutes: cook,
    cookedCount: cooked,
    rating: rating,
    createdAt: createdAt,
    lastCookedAt: lastCookedAt,
    steps: const ['Cook it.'],
  );
}

void main() {
  group('guessCategory', () {
    test('common ingredients land in the right aisle', () {
      expect(guessCategory('chicken'), 'Meat & Fish');
      expect(guessCategory('egg'), 'Dairy & Eggs');
      expect(guessCategory('milk'), 'Dairy & Eggs');
      expect(guessCategory('onion'), 'Produce');
      expect(guessCategory('rice'), 'Pantry');
      expect(guessCategory('turmeric powder'), 'Spices');
      expect(guessCategory('mystery thing'), 'Other');
    });
  });

  group('buildShoppingList', () {
    final curry = makeRecipe(
      'a',
      'Curry',
      ingredients: const [
        Ingredient(name: 'onion', quantity: 2, unit: 'pc'),
        Ingredient(name: 'rice', quantity: 300, unit: 'g'),
        Ingredient(name: 'salt', note: 'to taste'),
      ],
    );
    final friedRice = makeRecipe(
      'b',
      'Fried Rice',
      servings: 2,
      ingredients: const [
        Ingredient(name: 'rice', quantity: 0.2, unit: 'kg'),
        Ingredient(name: 'onion', quantity: 1, unit: 'pc'),
        Ingredient(name: 'egg', quantity: 3, unit: 'pc'),
      ],
    );

    test('merges same ingredient across recipes and units', () {
      final list = buildShoppingList([(curry, 4), (friedRice, 2)]);
      final rice = list.firstWhere((i) => i.name == 'rice');
      expect(rice.quantity, 500); // 300 g + 0.2 kg
      expect(rice.unit, 'g');
      expect(rice.fromRecipes, containsAll(['Curry', 'Fried Rice']));
      final onion = list.firstWhere((i) => i.name == 'onion');
      expect(onion.quantity, 3);
    });

    test('scales by planned servings', () {
      final list = buildShoppingList([(curry, 8)]);
      expect(list.firstWhere((i) => i.name == 'rice').quantity, 600);
    });

    test('pantry items are excluded', () {
      final list = buildShoppingList([(curry, 4)], pantry: {'rice', 'salt'});
      expect(list.map((i) => i.name), ['onion']);
    });

    test('to-taste items appear once without quantity', () {
      final list = buildShoppingList([(curry, 4), (curry, 4)]);
      final salt = list.where((i) => i.name == 'salt').toList();
      expect(salt, hasLength(1));
      expect(salt.single.quantity, isNull);
    });

    test('manual items are kept and list is aisle-sorted', () {
      const manual = ShoppingItem(
        id: 'm1',
        name: 'dish soap',
        category: 'Other',
        manual: true,
      );
      final list = buildShoppingList(
        [(curry, 4)],
        existingManual: const [manual],
      );
      expect(list.last.name, 'dish soap');
      final aisles = list.map((i) => aisleOrder.indexOf(i.category)).toList();
      expect(aisles, orderedEquals([...aisles]..sort()));
    });
  });

  group('filterRecipes', () {
    final recipes = [
      makeRecipe(
        '1',
        'Chicken Curry',
        tags: ['spicy'],
        collection: 'Weekend',
        prep: 10,
        cook: 40,
        ingredients: const [Ingredient(name: 'chicken')],
      ),
      makeRecipe(
        '2',
        'Egg Fried Rice',
        tags: ['quick'],
        collection: 'Weeknight',
        favorite: true,
        prep: 5,
        cook: 10,
        ingredients: const [Ingredient(name: 'egg')],
      ),
      makeRecipe(
        '3',
        'Tomato Soup',
        tags: ['vegetarian'],
        collection: 'Weeknight',
        prep: 10,
        cook: 35,
      ),
    ];

    test('search matches title, tag and ingredient', () {
      expect(
        filterRecipes(recipes, const RecipeFilter(query: 'chicken')).single.id,
        '1',
      );
      expect(
        filterRecipes(recipes, const RecipeFilter(query: 'quick')).single.id,
        '2',
      );
      expect(
        filterRecipes(recipes, const RecipeFilter(query: 'egg')).single.id,
        '2',
      );
    });
    test('multi-word search requires all words', () {
      expect(
        filterRecipes(recipes, const RecipeFilter(query: 'egg rice')),
        hasLength(1),
      );
      expect(
        filterRecipes(recipes, const RecipeFilter(query: 'egg curry')),
        isEmpty,
      );
    });
    test('favorites, time, tag and collection filters combine', () {
      expect(
        filterRecipes(
          recipes,
          const RecipeFilter(favoritesOnly: true),
        ).single.id,
        '2',
      );
      expect(
        filterRecipes(recipes, const RecipeFilter(maxMinutes: 20)).single.id,
        '2',
      );
      expect(
        filterRecipes(
          recipes,
          const RecipeFilter(collection: 'Weeknight'),
        ).length,
        2,
      );
    });
    test('sorts', () {
      final byTime = filterRecipes(
        recipes,
        const RecipeFilter(sort: RecipeSort.quickest),
      );
      expect(byTime.first.id, '2');
      final byTitle = filterRecipes(
        recipes,
        const RecipeFilter(sort: RecipeSort.titleAsc),
      );
      expect(byTitle.first.title, 'Chicken Curry');
    });
  });

  group('tags and collections', () {
    test('collects unique sorted values', () {
      final recipes = [
        makeRecipe('1', 'A', tags: ['b', 'a'], collection: 'X'),
        makeRecipe('2', 'B', tags: ['a'], collection: 'Y'),
      ];
      expect(allTags(recipes), ['a', 'b']);
      expect(allCollections(recipes), ['X', 'Y']);
    });
  });

  group('surprisePick', () {
    test('empty library returns null', () {
      expect(surprisePick([]), isNull);
    });
    test('prefers recipes not cooked recently', () {
      final now = DateTime(2026, 12, 17);
      final recipes = [
        makeRecipe('recent', 'Recent', lastCookedAt: now),
        makeRecipe(
          'old',
          'Old',
          lastCookedAt: now.subtract(const Duration(days: 30)),
        ),
      ];
      for (var seed = 0; seed < 20; seed++) {
        expect(
          surprisePick(recipes, random: Random(seed), now: now)!.id,
          'old',
        );
      }
    });
  });

  group('planner helpers', () {
    test('weekKeys starts on Monday', () {
      // 2026-12-17 is a Thursday.
      final keys = weekKeys(DateTime(2026, 12, 17));
      expect(keys.first, '2026-12-14');
      expect(keys.last, '2026-12-20');
      expect(keys, hasLength(7));
    });
    test('dayNutrition sums planned servings', () {
      final recipe = Recipe(
        id: 'r',
        title: 'R',
        nutritionPerServing: const Nutrition(calories: 500, proteinG: 20),
      );
      final meals = [
        const PlannedMeal(
          id: 'm1',
          dateKey: '2026-12-17',
          slot: MealSlot.dinner,
          recipeId: 'r',
          servings: 4,
        ),
      ];
      final total = dayNutrition(meals, {'r': recipe});
      expect(total.calories, 2000);
      expect(total.proteinG, 80);
    });
  });

  group('computeStats', () {
    test('aggregates the library', () {
      final recipes = [
        makeRecipe(
          '1',
          'A',
          tags: ['x'],
          favorite: true,
          cooked: 3,
          collection: 'C',
        ),
        makeRecipe('2', 'B', tags: ['x', 'y'], cooked: 1),
        makeRecipe('3', 'C'),
      ];
      final stats = computeStats(recipes);
      expect(stats.recipeCount, 3);
      expect(stats.favoriteCount, 1);
      expect(stats.totalCooked, 4);
      expect(stats.mostCooked!.id, '1');
      expect(stats.neverCooked, 1);
      expect(stats.topTags.first, ('x', 2));
    });
    test('empty library is safe', () {
      final stats = computeStats([]);
      expect(stats.recipeCount, 0);
      expect(stats.mostCooked, isNull);
      expect(stats.averageMinutes, 0);
    });
  });

  group('Backup', () {
    test('export/import round-trips everything', () {
      final recipes = [
        makeRecipe('1', 'Curry', tags: ['spicy']),
      ];
      final text = Backup.export(
        recipes: recipes,
        plan: const [
          PlannedMeal(
            id: 'm',
            dateKey: '2026-12-17',
            slot: MealSlot.dinner,
            recipeId: '1',
            servings: 2,
          ),
        ],
        shopping: const [ShoppingItem(id: 's', name: 'rice')],
        pantry: {'salt'},
      );
      final data = Backup.import(text);
      expect(data.recipes.single.title, 'Curry');
      expect(data.plan.single.servings, 2);
      expect(data.shopping.single.name, 'rice');
      expect(data.pantry, {'salt'});
      expect(data.skipped, 0);
    });
    test('rejects foreign JSON', () {
      expect(
        () => Backup.import('{"app":"other"}'),
        throwsA(isA<FormatException>()),
      );
    });
    test('rejects newer format versions', () {
      expect(
        () => Backup.import('{"app":"simmerly","formatVersion":99}'),
        throwsA(isA<FormatException>()),
      );
    });
    test('skips malformed entries instead of failing', () {
      final data = Backup.import(
        '{"app":"simmerly","formatVersion":1,"recipes":[{"id":"1","title":"Ok"},42]}',
      );
      expect(data.recipes, hasLength(1));
      expect(data.skipped, 1);
    });
  });

  group('parseIngredientLine', () {
    test('quantity, unit and name', () {
      final i = parseIngredientLine('2 cups rice');
      expect(i.quantity, 2);
      expect(i.unit, 'cup');
      expect(i.name, 'rice');
    });
    test('attached unit', () {
      final i = parseIngredientLine('500g chicken');
      expect(i.quantity, 500);
      expect(i.unit, 'g');
      expect(i.name, 'chicken');
    });
    test('fractions', () {
      expect(parseIngredientLine('1/2 tsp salt').quantity, 0.5);
      expect(parseIngredientLine('1 1/2 cups flour').quantity, 1.5);
    });
    test('count without unit', () {
      final i = parseIngredientLine('3 eggs');
      expect(i.quantity, 3);
      expect(i.unit, '');
      expect(i.name, 'eggs');
    });
    test('adjective is not mistaken for a unit', () {
      final i = parseIngredientLine('2 large onions');
      expect(i.quantity, 2);
      expect(i.name, 'large onions');
    });
    test('to taste', () {
      final i = parseIngredientLine('salt to taste');
      expect(i.quantity, isNull);
      expect(i.name, 'salt');
      expect(i.note, 'to taste');
    });
  });

  group('seed library', () {
    test('ships 12 complete recipes', () {
      expect(seedRecipes, hasLength(12));
      for (final recipe in seedRecipes) {
        expect(recipe.ingredients, isNotEmpty, reason: recipe.title);
        expect(recipe.steps, isNotEmpty, reason: recipe.title);
        expect(
          recipe.nutritionPerServing.calories,
          greaterThan(0),
          reason: recipe.title,
        );
      }
    });
    test('seed ids are unique', () {
      expect(
        seedRecipes.map((r) => r.id).toSet(),
        hasLength(seedRecipes.length),
      );
    });
  });

  group('model JSON', () {
    test('recipe round-trips', () {
      final original = seedRecipes.first;
      final restored = Recipe.fromJson(original.toJson());
      expect(restored.title, original.title);
      expect(restored.ingredients.length, original.ingredients.length);
      expect(
        restored.ingredients.first.quantity,
        original.ingredients.first.quantity,
      );
      expect(restored.tags, original.tags);
    });
  });
}
