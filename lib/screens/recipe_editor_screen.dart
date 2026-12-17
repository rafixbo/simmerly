import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/library.dart';
import '../state/app_state.dart';
import '../widgets/recipe_card.dart';

const _emojiChoices = [
  '🍲',
  '🍗',
  '🍚',
  '🍝',
  '🥞',
  '🍳',
  '🥗',
  '🍰',
  '🐟',
  '🌿',
  '🥣',
  '🍅',
];

class RecipeEditorScreen extends StatefulWidget {
  const RecipeEditorScreen({super.key, required this.state, this.existing});
  final AppState state;
  final Recipe? existing;

  @override
  State<RecipeEditorScreen> createState() => _RecipeEditorScreenState();
}

class _RecipeEditorScreenState extends State<RecipeEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _collection;
  late final TextEditingController _tags;
  late final TextEditingController _ingredients;
  late final TextEditingController _steps;
  late final TextEditingController _notes;
  late final TextEditingController _calories;
  late final TextEditingController _protein;
  int _servings = 4;
  int _prep = 10;
  int _cook = 20;
  Difficulty _difficulty = Difficulty.easy;
  String _emoji = '🍲';

  @override
  void initState() {
    super.initState();
    final r = widget.existing;
    _title = TextEditingController(text: r?.title ?? '');
    _description = TextEditingController(text: r?.description ?? '');
    _collection = TextEditingController(text: r?.collection ?? '');
    _tags = TextEditingController(text: r?.tags.join(', ') ?? '');
    _ingredients = TextEditingController(
      text: r == null
          ? ''
          : r.ingredients
                .map(
                  (i) => i.quantity == null
                      ? '${i.name}${i.note.isEmpty ? '' : ' ${i.note}'}'
                      : '${_trimNumber(i.quantity!)} ${i.unit} ${i.name}'
                            .trim(),
                )
                .join('\n'),
    );
    _steps = TextEditingController(text: r?.steps.join('\n') ?? '');
    _notes = TextEditingController(text: r?.notes ?? '');
    _calories = TextEditingController(
      text: r == null || r.nutritionPerServing.calories == 0
          ? ''
          : r.nutritionPerServing.calories.round().toString(),
    );
    _protein = TextEditingController(
      text: r == null || r.nutritionPerServing.proteinG == 0
          ? ''
          : r.nutritionPerServing.proteinG.round().toString(),
    );
    if (r != null) {
      _servings = r.servings;
      _prep = r.prepMinutes;
      _cook = r.cookMinutes;
      _difficulty = r.difficulty;
      _emoji = r.emoji;
    }
  }

  String _trimNumber(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toString();

  @override
  void dispose() {
    for (final c in [
      _title,
      _description,
      _collection,
      _tags,
      _ingredients,
      _steps,
      _notes,
      _calories,
      _protein,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final existing = widget.existing;
    final ingredients = _ingredients.text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .map(parseIngredientLine)
        .toList();
    final steps = _steps.text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    final recipe = Recipe(
      id: existing?.id ?? widget.state.newId('recipe'),
      title: _title.text.trim(),
      description: _description.text.trim(),
      servings: _servings,
      prepMinutes: _prep,
      cookMinutes: _cook,
      difficulty: _difficulty,
      tags: _tags.text
          .split(',')
          .map((t) => t.trim().toLowerCase())
          .where((t) => t.isNotEmpty)
          .toList(),
      collection: _collection.text.trim(),
      ingredients: ingredients,
      steps: steps,
      nutritionPerServing: Nutrition(
        calories: double.tryParse(_calories.text) ?? 0,
        proteinG: double.tryParse(_protein.text) ?? 0,
        carbsG: existing?.nutritionPerServing.carbsG ?? 0,
        fatG: existing?.nutritionPerServing.fatG ?? 0,
        fiberG: existing?.nutritionPerServing.fiberG ?? 0,
      ),
      favorite: existing?.favorite ?? false,
      rating: existing?.rating ?? 0,
      notes: _notes.text.trim(),
      cookedCount: existing?.cookedCount ?? 0,
      lastCookedAt: existing?.lastCookedAt,
      createdAt: existing?.createdAt ?? DateTime.now(),
      emoji: _emoji,
    );
    widget.state.upsertRecipe(recipe);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Saved "${recipe.title}"')));
  }

  Widget _numberStepper(
    String label,
    int value,
    ValueChanged<int> onChanged, {
    int min = 0,
    int max = 600,
  }) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        IconButton(
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: value > min ? () => onChanged(value - 1) : null,
        ),
        SizedBox(
          width: 44,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.add_circle_outline),
          onPressed: value < max ? () => onChanged(value + 1) : null,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'New recipe' : 'Edit recipe'),
        actions: [TextButton(onPressed: _save, child: const Text('Save'))],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final emoji in _emojiChoices)
                  ChoiceChip(
                    label: Text(emoji, style: const TextStyle(fontSize: 20)),
                    selected: _emoji == emoji,
                    onSelected: (_) => setState(() => _emoji = emoji),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Title *'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Give it a title' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _collection,
                    decoration: const InputDecoration(labelText: 'Collection'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _tags,
                    decoration: const InputDecoration(
                      labelText: 'Tags (comma separated)',
                    ),
                  ),
                ),
              ],
            ),
            const SectionTitle('Time & servings'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    _numberStepper(
                      'Servings',
                      _servings,
                      (v) => setState(() => _servings = v),
                      min: 1,
                      max: 50,
                    ),
                    _numberStepper(
                      'Prep minutes',
                      _prep,
                      (v) => setState(() => _prep = v),
                      max: 300,
                    ),
                    _numberStepper(
                      'Cook minutes',
                      _cook,
                      (v) => setState(() => _cook = v),
                      max: 600,
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<Difficulty>(
                      segments: const [
                        ButtonSegment(
                          value: Difficulty.easy,
                          label: Text('Easy'),
                        ),
                        ButtonSegment(
                          value: Difficulty.medium,
                          label: Text('Medium'),
                        ),
                        ButtonSegment(
                          value: Difficulty.hard,
                          label: Text('Hard'),
                        ),
                      ],
                      selected: {_difficulty},
                      onSelectionChanged: (s) =>
                          setState(() => _difficulty = s.first),
                    ),
                  ],
                ),
              ),
            ),
            const SectionTitle('Ingredients — one per line'),
            TextFormField(
              controller: _ingredients,
              maxLines: 10,
              decoration: const InputDecoration(
                hintText: '2 cups rice\n500 g chicken\n1/2 tsp salt\ncoriander leaves to taste',
                alignLabelWithHint: true,
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Add at least one ingredient'
                  : null,
            ),
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Quantities are parsed automatically, so serving scaling, unit conversion and the shopping list just work.',
              ),
            ),
            const SectionTitle('Method — one step per line'),
            TextFormField(
              controller: _steps,
              maxLines: 10,
              decoration: const InputDecoration(
                hintText: 'Heat the oil and fry the onion for 6 minutes.\nAdd spices and simmer for 20 minutes.',
                alignLabelWithHint: true,
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Add at least one step'
                  : null,
            ),
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Mention a time in a step ("simmer for 20 minutes") and cooking mode offers a timer for it.',
              ),
            ),
            const SectionTitle('Nutrition estimate per serving (optional)'),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _calories,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Calories'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _protein,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Protein (g)'),
                  ),
                ),
              ],
            ),
            const SectionTitle('Your notes'),
            TextFormField(
              controller: _notes,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Less chili next time. Kids loved it.',
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save recipe'),
            ),
          ],
        ),
      ),
    );
  }
}
