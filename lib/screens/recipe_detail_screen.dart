import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/recipe.dart';
import '../services/kitchen_math.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/recipe_card.dart';
import 'recipe_editor_screen.dart';

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({
    super.key,
    required this.state,
    required this.recipeId,
  });
  final AppState state;
  final String recipeId;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  int? _servings;
  final Set<int> _checkedIngredients = {};
  final Set<int> _doneSteps = {};

  Recipe? get recipe => widget.state.recipesById[widget.recipeId];

  @override
  Widget build(BuildContext context) {
    final recipe = this.recipe;
    if (recipe == null) {
      return const Scaffold(
        body: EmptyState(
          emoji: '🫥',
          title: 'Recipe not found',
          message: 'It may have been deleted.',
        ),
      );
    }
    final servings = _servings ?? recipe.servings;
    final scaled = scaleIngredients(recipe, servings);
    final nutrition = recipe.nutritionPerServing;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: recipe.favorite ? 'Unfavorite' : 'Favorite',
            icon: Icon(
              recipe.favorite ? Icons.favorite : Icons.favorite_border,
              color: SimmerColors.tomato,
            ),
            onPressed: () => widget.state.toggleFavorite(recipe.id),
          ),
          IconButton(
            tooltip: 'Edit recipe',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    RecipeEditorScreen(state: widget.state, existing: recipe),
              ),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              switch (value) {
                case 'duplicate':
                  final copy = widget.state.duplicateRecipe(recipe);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Duplicated as "${copy.title}"')),
                    );
                  }
                case 'copy':
                  final text = _recipeAsText(recipe, servings);
                  await Clipboard.setData(ClipboardData(text: text));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Recipe copied as text')),
                    );
                  }
                case 'plan':
                  _addToPlan(recipe, servings);
                case 'delete':
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete this recipe?'),
                      content: Text(
                        '"${recipe.title}" and its planned meals will be removed from this device.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Keep'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) {
                    widget.state.deleteRecipe(recipe.id);
                    if (context.mounted) Navigator.of(context).pop();
                  }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'plan', child: Text('Add to meal plan')),
              PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
              PopupMenuItem(value: 'copy', child: Text('Copy as text')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: coverColor(recipe.id, dark),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Center(
              child: Text(recipe.emoji, style: const TextStyle(fontSize: 72)),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            recipe.title,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          if (recipe.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(recipe.description),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: const Icon(Icons.schedule, size: 16),
                label: Text(
                  '${recipe.prepMinutes} min prep · ${recipe.cookMinutes} min cook',
                ),
              ),
              Chip(
                avatar: const Icon(Icons.signal_cellular_alt, size: 16),
                label: Text(recipe.difficulty.name),
              ),
              if (recipe.collection.isNotEmpty)
                Chip(
                  avatar: const Icon(Icons.folder_outlined, size: 16),
                  label: Text(recipe.collection),
                ),
              for (final tag in recipe.tags) Chip(label: Text('#$tag')),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text('Your rating: '),
              for (var star = 1; star <= 5; star++)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    star <= recipe.rating ? Icons.star : Icons.star_border,
                    color: SimmerColors.turmeric,
                  ),
                  onPressed: () => widget.state.rateRecipe(recipe.id, star),
                ),
              const Spacer(),
              Text('Cooked ×${recipe.cookedCount}'),
            ],
          ),
          const SectionTitle('Servings'),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  IconButton.filledTonal(
                    icon: const Icon(Icons.remove),
                    onPressed: servings > 1
                        ? () => setState(() => _servings = servings - 1)
                        : null,
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          '$servings',
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        Text(
                          servings == recipe.servings
                              ? 'original recipe'
                              : 'scaled from ${recipe.servings}',
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    icon: const Icon(Icons.add),
                    onPressed: servings < 50
                        ? () => setState(() => _servings = servings + 1)
                        : null,
                  ),
                ],
              ),
            ),
          ),
          SectionTitle(
            'Ingredients',
            trailing: SegmentedButton<UnitSystem>(
              segments: const [
                ButtonSegment(value: UnitSystem.metric, label: Text('Metric')),
                ButtonSegment(
                  value: UnitSystem.imperial,
                  label: Text('Imperial'),
                ),
              ],
              selected: {widget.state.unitSystem},
              onSelectionChanged: (s) => widget.state.setUnitSystem(s.first),
              showSelectedIcon: false,
            ),
          ),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < scaled.length; i++)
                  CheckboxListTile(
                    value: _checkedIngredients.contains(i),
                    onChanged: (v) => setState(
                      () => v == true
                          ? _checkedIngredients.add(i)
                          : _checkedIngredients.remove(i),
                    ),
                    title: Text(
                      ingredientLine(scaled[i], widget.state.unitSystem),
                      style: TextStyle(
                        decoration: _checkedIngredients.contains(i)
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    subtitle: widget.state.inPantry(scaled[i].name)
                        ? const Text('Already in your pantry')
                        : null,
                    secondary: IconButton(
                      tooltip: widget.state.inPantry(scaled[i].name)
                          ? 'Remove from pantry'
                          : 'I already have this',
                      icon: Icon(
                        widget.state.inPantry(scaled[i].name)
                            ? Icons.kitchen
                            : Icons.kitchen_outlined,
                        color: SimmerColors.sage,
                      ),
                      onPressed: () =>
                          widget.state.togglePantry(scaled[i].name),
                    ),
                  ),
              ],
            ),
          ),
          const SectionTitle('Nutrition estimate (per serving)'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 24,
                runSpacing: 12,
                children: [
                  _NutritionStat('Calories', nutrition.calories.round()),
                  _NutritionStat('Protein', '${nutrition.proteinG.round()} g'),
                  _NutritionStat('Carbs', '${nutrition.carbsG.round()} g'),
                  _NutritionStat('Fat', '${nutrition.fatG.round()} g'),
                  _NutritionStat('Fiber', '${nutrition.fiberG.round()} g'),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              'Estimates only — actual values depend on ingredients and portions.',
            ),
          ),
          SectionTitle(
            'Method',
            trailing: FilledButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CookingModeScreen(
                    state: widget.state,
                    recipe: recipe,
                    servings: servings,
                  ),
                ),
              ),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Cooking mode'),
            ),
          ),
          for (var i = 0; i < recipe.steps.length; i++)
            Card(
              child: CheckboxListTile(
                value: _doneSteps.contains(i),
                onChanged: (v) => setState(
                  () => v == true ? _doneSteps.add(i) : _doneSteps.remove(i),
                ),
                title: Text(
                  'Step ${i + 1}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(recipe.steps[i]),
                secondary: stepTimer(recipe.steps[i]) == null
                    ? null
                    : Chip(
                        avatar: const Icon(Icons.timer_outlined, size: 16),
                        label: Text(
                          formatDuration(stepTimer(recipe.steps[i])!),
                        ),
                      ),
              ),
            ),
          if (recipe.notes.isNotEmpty) ...[
            const SectionTitle('Your notes'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(recipe.notes),
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () {
              widget.state.markCooked(recipe.id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Logged as cooked. Enjoy your meal!'),
                ),
              );
            },
            icon: const Icon(Icons.restaurant),
            label: const Text('I cooked this'),
          ),
        ],
      ),
    );
  }

  String _recipeAsText(Recipe recipe, int servings) {
    final buffer = StringBuffer()
      ..writeln('${recipe.emoji} ${recipe.title}')
      ..writeln(recipe.description)
      ..writeln(
        'Servings: $servings · ${recipe.totalMinutes} minutes · ${recipe.difficulty.name}',
      )
      ..writeln('\nIngredients');
    for (final ingredient in scaleIngredients(recipe, servings)) {
      buffer.writeln(
        '- ${ingredientLine(ingredient, widget.state.unitSystem)}',
      );
    }
    buffer.writeln('\nMethod');
    for (var i = 0; i < recipe.steps.length; i++) {
      buffer.writeln('${i + 1}. ${recipe.steps[i]}');
    }
    buffer.writeln('\nShared from Simmerly');
    return buffer.toString();
  }

  Future<void> _addToPlan(Recipe recipe, int servings) async {
    final now = DateTime.now();
    var slot = MealSlot.dinner;
    var dayOffset = 0;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: const Text('Add to meal plan'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  for (var d = 0; d < 7; d++)
                    ChoiceChip(
                      label: Text(
                        d == 0
                            ? 'Today'
                            : d == 1
                            ? 'Tomorrow'
                            : '${now.add(Duration(days: d)).day}/${now.add(Duration(days: d)).month}',
                      ),
                      selected: dayOffset == d,
                      onSelected: (_) => setLocal(() => dayOffset = d),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final s in MealSlot.values)
                    ChoiceChip(
                      label: Text(s.label),
                      selected: slot == s,
                      onSelected: (_) => setLocal(() => slot = s),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      widget.state.addPlannedMeal(
        PlannedMeal(
          id: widget.state.newId('meal'),
          dateKey: dateKeyOf(now.add(Duration(days: dayOffset))),
          slot: slot,
          recipeId: recipe.id,
          servings: servings,
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Added to your meal plan')),
        );
      }
    }
  }
}

class _NutritionStat extends StatelessWidget {
  const _NutritionStat(this.label, this.value);
  final String label;
  final Object value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$value',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w900),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

/// Full-screen step-by-step cooking mode with per-step timers detected
/// from the step text ("simmer for 25 minutes").
class CookingModeScreen extends StatefulWidget {
  const CookingModeScreen({
    super.key,
    required this.state,
    required this.recipe,
    required this.servings,
  });

  final AppState state;
  final Recipe recipe;
  final int servings;

  @override
  State<CookingModeScreen> createState() => _CookingModeScreenState();
}

class _CookingModeScreenState extends State<CookingModeScreen> {
  int _step = 0;
  Timer? _timer;
  Duration _remaining = Duration.zero;
  bool _running = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer(Duration duration) {
    _timer?.cancel();
    setState(() {
      _remaining = duration;
      _running = true;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_remaining.inSeconds <= 1) {
          _remaining = Duration.zero;
          _running = false;
          timer.cancel();
          HapticFeedback.heavyImpact();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Timer done — check your pan!')),
          );
        } else {
          _remaining -= const Duration(seconds: 1);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    final steps = recipe.steps;
    final isLast = _step >= steps.length - 1;
    final timer = steps.isEmpty ? null : stepTimer(steps[_step]);
    final scaled = scaleIngredients(recipe, widget.servings);

    return Scaffold(
      appBar: AppBar(title: Text('Cooking: ${recipe.title}')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(
              value: steps.isEmpty ? 1 : (_step + 1) / steps.length,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 12),
            Text(
              'Step ${_step + 1} of ${steps.length} · ${widget.servings} servings',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      steps.isEmpty ? 'No steps written yet.' : steps[_step],
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(height: 1.35),
                    ),
                    if (timer != null) ...[
                      const SizedBox(height: 24),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Icon(Icons.timer_outlined, size: 32),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _running || _remaining > Duration.zero
                                      ? formatClock(_remaining)
                                      : 'Timer: ${formatDuration(timer)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(fontWeight: FontWeight.w900),
                                ),
                              ),
                              if (_running)
                                OutlinedButton(
                                  onPressed: () {
                                    _timer?.cancel();
                                    setState(() => _running = false);
                                  },
                                  child: const Text('Pause'),
                                )
                              else
                                FilledButton(
                                  onPressed: () => _startTimer(
                                    _remaining > Duration.zero
                                        ? _remaining
                                        : timer,
                                  ),
                                  child: Text(
                                    _remaining > Duration.zero
                                        ? 'Resume'
                                        : 'Start',
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SectionTitle('Ingredients for this cook'),
                    for (final ingredient in scaled)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Text(
                          '•  ${ingredientLine(ingredient, widget.state.unitSystem)}',
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                OutlinedButton(
                  onPressed: _step > 0
                      ? () => setState(() {
                          _step--;
                          _timer?.cancel();
                          _running = false;
                          _remaining = Duration.zero;
                        })
                      : null,
                  child: const Text('Back'),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: () {
                    if (isLast) {
                      widget.state.markCooked(recipe.id);
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Done! Logged as cooked. Enjoy!'),
                        ),
                      );
                    } else {
                      setState(() {
                        _step++;
                        _timer?.cancel();
                        _running = false;
                        _remaining = Duration.zero;
                      });
                    }
                  },
                  icon: Icon(isLast ? Icons.check : Icons.arrow_forward),
                  label: Text(isLast ? 'Finish & log' : 'Next step'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
