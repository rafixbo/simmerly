import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simmerly/data/seed_recipes.dart';
import 'package:simmerly/main.dart';
import 'package:simmerly/state/app_state.dart';

Future<AppState> loadedState() async {
  SharedPreferences.setMockInitialValues({});
  final state = AppState();
  await state.load();
  return state;
}

void main() {
  testWidgets('first launch seeds the starter library and tabs', (
    tester,
  ) async {
    final state = await loadedState();
    expect(state.recipes, hasLength(seedRecipes.length));
    expect(state.plan, isNotEmpty);

    await tester.pumpWidget(SimmerlyApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('Simmerly'), findsOneWidget);
    expect(find.text('Recipes'), findsOneWidget);
    expect(find.text('Plan'), findsOneWidget);
    expect(find.text('Shopping'), findsOneWidget);
    expect(find.text('Kitchen'), findsOneWidget);
  });

  testWidgets('search filters the library', (tester) async {
    final state = await loadedState();
    await tester.pumpWidget(SimmerlyApp(state: state));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'khichuri');
    await tester.pumpAndSettle();
    expect(find.textContaining('Khichuri'), findsWidgets);
    expect(find.textContaining('Pancakes'), findsNothing);
  });

  testWidgets('opening a recipe shows scaled ingredients and cooking mode', (
    tester,
  ) async {
    final state = await loadedState();
    await tester.pumpWidget(SimmerlyApp(state: state));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'khichuri');
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Khichuri').first);
    await tester.pumpAndSettle();

    // Scale 4 -> 5 servings (stepper is above the fold).
    await tester.scrollUntilVisible(find.byIcon(Icons.add).first, 120);
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();
    expect(find.text('5'), findsWidgets);
    expect(find.textContaining('scaled from 4'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Ingredients'), 200);
    expect(find.text('Ingredients'), findsOneWidget);
    await tester.scrollUntilVisible(
        find.textContaining('basmati rice'), 120);
    expect(find.textContaining('basmati rice'), findsOneWidget);
  });

  testWidgets('planner tab builds a shopping list', (tester) async {
    final state = await loadedState();
    await tester.pumpWidget(SimmerlyApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
    expect(find.text('Meal plan'), findsOneWidget);

    await tester.tap(find.text('Build shopping list from this week'));
    await tester.pumpAndSettle();
    expect(state.shopping, isNotEmpty);

    await tester.tap(find.text('Shopping'));
    await tester.pumpAndSettle();
    expect(find.text('to buy', findRichText: false), findsNothing);
    expect(find.byType(CheckboxListTile), findsWidgets);
  });

  testWidgets('kitchen tab shows stats and backup', (tester) async {
    final state = await loadedState();
    await tester.pumpWidget(SimmerlyApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kitchen'));
    await tester.pumpAndSettle();
    expect(find.text('recipes saved'), findsOneWidget);
    expect(find.text('12'), findsWidgets);
  });

  test('state persists and reloads', () async {
    final state = await loadedState();
    state.toggleFavorite(state.recipes.first.id);
    state.addManualShoppingItem('coffee', quantity: 250, unit: 'g');
    state.togglePantry('Salt');
    await Future<void>.delayed(Duration.zero);

    final reloaded = AppState();
    await reloaded.load();
    expect(reloaded.recipes.first.favorite, isNot(seedRecipes.first.favorite));
    expect(reloaded.shopping.any((s) => s.name == 'coffee'), isTrue);
    expect(reloaded.pantry, contains('salt'));
  });

  test('backup export/import through state', () async {
    final state = await loadedState();
    final backup = state.exportBackup();
    state.deleteRecipe(state.recipes.first.id);
    expect(state.recipes, hasLength(seedRecipes.length - 1));
    state.importBackup(backup);
    expect(state.recipes, hasLength(seedRecipes.length));
  });
}
