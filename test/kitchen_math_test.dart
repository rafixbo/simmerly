import 'package:flutter_test/flutter_test.dart';
import 'package:simmerly/models/recipe.dart';
import 'package:simmerly/services/kitchen_math.dart';

void main() {
  group('normalizeUnit', () {
    test('expands long forms', () {
      expect(normalizeUnit('Grams'), 'g');
      expect(normalizeUnit('tablespoons'), 'tbsp');
      expect(normalizeUnit('Cups'), 'cup');
      expect(normalizeUnit('lbs'), 'lb');
    });
    test('leaves unknown units alone', () {
      expect(normalizeUnit('pinch'), 'pinch');
      expect(normalizeUnit('can'), 'can');
    });
  });

  group('convertQuantity', () {
    test('mass conversions', () {
      expect(convertQuantity(1, 'kg', 'g'), 1000);
      expect(convertQuantity(500, 'g', 'kg'), 0.5);
      expect(convertQuantity(1, 'lb', 'oz'), closeTo(16, 0.001));
    });
    test('volume conversions', () {
      expect(convertQuantity(1, 'cup', 'tbsp'), closeTo(16, 0.01));
      expect(convertQuantity(3, 'tsp', 'tbsp'), closeTo(1, 0.01));
      expect(convertQuantity(1, 'l', 'ml'), 1000);
    });
    test('incompatible dimensions return null', () {
      expect(convertQuantity(100, 'g', 'ml'), isNull);
      expect(convertQuantity(2, 'pinch', 'g'), isNull);
    });
  });

  group('friendlyUnit', () {
    test('metric mass promotes to kg', () {
      final (value, unit) = friendlyUnit(1500, 'g', UnitSystem.metric);
      expect(unit, 'kg');
      expect(value, 1.5);
    });
    test('metric mass stays grams under 1 kg', () {
      final (value, unit) = friendlyUnit(300, 'g', UnitSystem.metric);
      expect(unit, 'g');
      expect(value, 300);
    });
    test('imperial mass uses lb then oz', () {
      expect(friendlyUnit(1000, 'g', UnitSystem.imperial).$2, 'lb');
      expect(friendlyUnit(100, 'g', UnitSystem.imperial).$2, 'oz');
    });
    test('spoon measures stay spoons in metric', () {
      expect(friendlyUnit(2, 'tbsp', UnitSystem.metric).$2, 'tbsp');
      expect(friendlyUnit(1, 'tsp', UnitSystem.metric).$2, 'tsp');
      expect(friendlyUnit(48, 'tsp', UnitSystem.metric).$2, 'cup');
    });
    test('metric volume promotes to litres', () {
      final (value, unit) = friendlyUnit(1200, 'ml', UnitSystem.metric);
      expect(unit, 'l');
      expect(value, 1.2);
    });
    test('unknown units pass through', () {
      expect(friendlyUnit(2, 'can', UnitSystem.metric), (2.0, 'can'));
    });
  });

  group('formatQuantity', () {
    test('whole numbers', () {
      expect(formatQuantity(2), '2');
      expect(formatQuantity(12), '12');
    });
    test('kitchen fractions', () {
      expect(formatQuantity(0.5), '½');
      expect(formatQuantity(1.5), '1½');
      expect(formatQuantity(0.25), '¼');
      expect(formatQuantity(2.75), '2¾');
      expect(formatQuantity(1 / 3), '⅓');
    });
    test('large numbers round', () {
      expect(formatQuantity(123.4), '123');
      expect(formatQuantity(499.6), '500');
    });
    test('one decimal otherwise', () {
      expect(formatQuantity(1.2), '1.2');
    });
    test('near-whole snaps', () {
      expect(formatQuantity(1.98), '2');
      expect(formatQuantity(1.02), '1');
    });
  });

  group('scaleIngredients', () {
    final recipe = Recipe(
      id: 'r1',
      title: 'Test',
      servings: 4,
      ingredients: const [
        Ingredient(name: 'rice', quantity: 300, unit: 'g'),
        Ingredient(name: 'salt', note: 'to taste'),
      ],
    );
    test('doubling servings doubles quantities', () {
      final scaled = scaleIngredients(recipe, 8);
      expect(scaled[0].quantity, 600);
    });
    test('halving servings halves quantities', () {
      final scaled = scaleIngredients(recipe, 2);
      expect(scaled[0].quantity, 150);
    });
    test('to-taste ingredients are untouched', () {
      final scaled = scaleIngredients(recipe, 12);
      expect(scaled[1].quantity, isNull);
    });
  });

  group('ingredientLine', () {
    test('formats amount, unit and name', () {
      const i = Ingredient(name: 'rice', quantity: 1.5, unit: 'cup');
      expect(ingredientLine(i, UnitSystem.metric), '1½ cup rice');
    });
    test('hides piece unit', () {
      const i = Ingredient(name: 'egg', quantity: 3, unit: 'pc');
      expect(ingredientLine(i, UnitSystem.metric), '3 egg');
    });
    test('to taste shows note', () {
      const i = Ingredient(name: 'salt', note: 'to taste');
      expect(ingredientLine(i, UnitSystem.metric), 'salt (to taste)');
    });
    test('converts to imperial on request', () {
      const i = Ingredient(name: 'chicken', quantity: 500, unit: 'g');
      expect(ingredientLine(i, UnitSystem.imperial), contains('lb'));
    });
  });

  group('stepTimer', () {
    test('finds minutes', () {
      expect(stepTimer('Simmer for 25 minutes.'), const Duration(minutes: 25));
    });
    test('range uses upper bound', () {
      expect(
        stepTimer('Bake 45-50 minutes until golden'),
        const Duration(minutes: 50),
      );
    });
    test('hours and minutes combine', () {
      expect(stepTimer('Rest 1 hour 10 minutes'), const Duration(minutes: 70));
    });
    test('seconds when no minutes', () {
      expect(
        stepTimer('Fry spices for 30 seconds'),
        const Duration(seconds: 30),
      );
    });
    test('no time mentioned', () {
      expect(stepTimer('Season and serve.'), isNull);
    });
  });

  group('format helpers', () {
    test('formatDuration', () {
      expect(formatDuration(const Duration(minutes: 90)), '1 h 30 min');
      expect(formatDuration(const Duration(minutes: 25)), '25 min');
      expect(formatDuration(const Duration(seconds: 45)), '45 sec');
    });
    test('formatClock', () {
      expect(formatClock(const Duration(minutes: 5, seconds: 3)), '05:03');
      expect(
        formatClock(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '1:02:03',
      );
    });
  });
}
