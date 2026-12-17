import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/library.dart';
import '../state/app_state.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';

const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key, required this.state});
  final AppState state;

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  DateTime _weekStart = DateTime.now();

  AppState get state => widget.state;

  Future<void> _addMeal(String dateKey, MealSlot slot) async {
    final recipe = await showModalBottomSheet<Recipe>(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        builder: (context, controller) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Choose a recipe for ${slot.label.toLowerCase()}',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: controller,
                itemCount: state.recipes.length,
                itemBuilder: (context, i) {
                  final r = state.recipes[i];
                  return ListTile(
                    leading: Text(
                      r.emoji,
                      style: const TextStyle(fontSize: 26),
                    ),
                    title: Text(r.title),
                    subtitle: Text(
                      '${r.totalMinutes} min · ${r.servings} servings',
                    ),
                    trailing: r.favorite
                        ? const Icon(Icons.favorite, size: 18)
                        : null,
                    onTap: () => Navigator.pop(context, r),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    if (recipe == null || !mounted) return;
    var servings = recipe.servings;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text(recipe.title),
          content: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Cook for '),
              IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: servings > 1
                    ? () => setLocal(() => servings--)
                    : null,
              ),
              Text(
                '$servings',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () => setLocal(() => servings++),
              ),
              const Text(' people'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Add to plan'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      state.addPlannedMeal(
        PlannedMeal(
          id: state.newId('meal'),
          dateKey: dateKey,
          slot: slot,
          recipeId: recipe.id,
          servings: servings,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final keys = weekKeys(_weekStart);
    final monday = dateFromKey(keys.first)!;
    final sunday = dateFromKey(keys.last)!;
    final todayKey = dateKeyOf(DateTime.now());
    final byId = state.recipesById;
    final weekMeals = mealsForWeek(state.plan, _weekStart);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Meal plan',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24),
        ),
        actions: [
          IconButton(
            tooltip: 'Previous week',
            icon: const Icon(Icons.chevron_left),
            onPressed: () => setState(
              () => _weekStart = _weekStart.subtract(const Duration(days: 7)),
            ),
          ),
          IconButton(
            tooltip: 'This week',
            icon: const Icon(Icons.today_outlined),
            onPressed: () => setState(() => _weekStart = DateTime.now()),
          ),
          IconButton(
            tooltip: 'Next week',
            icon: const Icon(Icons.chevron_right),
            onPressed: () => setState(
              () => _weekStart = _weekStart.add(const Duration(days: 7)),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            '${monday.day} ${_monthNames[monday.month - 1]} – ${sunday.day} ${_monthNames[sunday.month - 1]} · ${weekMeals.length} meals planned',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: weekMeals.isEmpty
                ? null
                : () {
                    state.generateShoppingFromWeek(_weekStart);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Shopping list built from this week — check the Shopping tab',
                        ),
                      ),
                    );
                  },
            icon: const Icon(Icons.shopping_cart_outlined),
            label: const Text('Build shopping list from this week'),
          ),
          for (var d = 0; d < 7; d++) ...[
            SectionTitle(
              '${_dayNames[d]} ${dateFromKey(keys[d])!.day} ${_monthNames[dateFromKey(keys[d])!.month - 1]}${keys[d] == todayKey ? ' · Today' : ''}',
              trailing: Builder(
                builder: (context) {
                  final nutrition = dayNutrition(state.mealsOn(keys[d]), byId);
                  return nutrition.calories > 0
                      ? Text(
                          '≈ ${nutrition.calories.round()} kcal planned',
                          style: Theme.of(context).textTheme.bodySmall,
                        )
                      : const SizedBox.shrink();
                },
              ),
            ),
            Card(
              child: Column(
                children: [
                  for (final slot in MealSlot.values) ...[
                    _SlotRow(
                      slot: slot,
                      meals: state
                          .mealsOn(keys[d])
                          .where((m) => m.slot == slot)
                          .toList(),
                      byId: byId,
                      onAdd: () => _addMeal(keys[d], slot),
                      onRemove: state.removePlannedMeal,
                      onOpen: (recipe) => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => RecipeDetailScreen(
                            state: state,
                            recipeId: recipe.id,
                          ),
                        ),
                      ),
                    ),
                    if (slot != MealSlot.values.last)
                      const Divider(height: 1, indent: 16, endIndent: 16),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SlotRow extends StatelessWidget {
  const _SlotRow({
    required this.slot,
    required this.meals,
    required this.byId,
    required this.onAdd,
    required this.onRemove,
    required this.onOpen,
  });

  final MealSlot slot;
  final List<PlannedMeal> meals;
  final Map<String, Recipe> byId;
  final VoidCallback onAdd;
  final ValueChanged<String> onRemove;
  final ValueChanged<Recipe> onOpen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                slot.label,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          Expanded(
            child: meals.isEmpty
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: onAdd,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add recipe'),
                    ),
                  )
                : Column(
                    children: [
                      for (final meal in meals)
                        if (byId[meal.recipeId] != null)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            leading: Text(
                              byId[meal.recipeId]!.emoji,
                              style: const TextStyle(fontSize: 24),
                            ),
                            title: Text(byId[meal.recipeId]!.title),
                            subtitle: Text(
                              'for ${meal.servings} · ${byId[meal.recipeId]!.totalMinutes} min',
                            ),
                            trailing: IconButton(
                              tooltip: 'Remove from plan',
                              icon: const Icon(Icons.close, size: 20),
                              onPressed: () => onRemove(meal.id),
                            ),
                            onTap: () => onOpen(byId[meal.recipeId]!),
                          ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: onAdd,
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Add another'),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
