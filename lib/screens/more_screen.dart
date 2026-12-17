import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/kitchen_math.dart';
import '../services/library.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/recipe_card.dart';

/// Stats, collections overview, pantry, settings and backup.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final stats = computeStats(state.recipes);
    final collections = allCollections(state.recipes);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Kitchen',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _StatCard('📖', '${stats.recipeCount}', 'recipes saved'),
              _StatCard('♥', '${stats.favoriteCount}', 'favorites'),
              _StatCard('🍳', '${stats.totalCooked}', 'times cooked'),
              _StatCard(
                '⏱',
                '${stats.averageMinutes.round()} min',
                'average recipe',
              ),
              _StatCard('📁', '${stats.collectionCount}', 'collections'),
              _StatCard('🌱', '${stats.neverCooked}', 'not cooked yet'),
            ],
          ),
          if (stats.mostCooked != null) ...[
            const SectionTitle('Most cooked'),
            Card(
              child: ListTile(
                leading: Text(
                  stats.mostCooked!.emoji,
                  style: const TextStyle(fontSize: 30),
                ),
                title: Text(stats.mostCooked!.title),
                subtitle: Text('Cooked ${stats.mostCooked!.cookedCount} times'),
              ),
            ),
          ],
          if (stats.topTags.isNotEmpty) ...[
            const SectionTitle('Top tags'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (tag, count) in stats.topTags)
                  Chip(label: Text('#$tag · $count')),
              ],
            ),
          ],
          if (collections.isNotEmpty) ...[
            const SectionTitle('Collections'),
            for (final collection in collections)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: Text(collection),
                  trailing: Text(
                    '${state.recipes.where((r) => r.collection == collection).length} recipes',
                  ),
                ),
              ),
          ],
          const SectionTitle('Pantry — things you always have'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pantry items are left out when a shopping list is generated from your meal plan.',
                  ),
                  const SizedBox(height: 12),
                  if (state.pantry.isEmpty)
                    const Text(
                      'Nothing yet — tap the fridge icon on any '
                      'ingredient, or add staples below.',
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final item in state.pantry.toList()..sort())
                          InputChip(
                            label: Text(item),
                            onDeleted: () => state.togglePantry(item),
                          ),
                      ],
                    ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final staple in [
                        'salt',
                        'sugar',
                        'oil',
                        'rice',
                        'flour',
                        'tea',
                      ])
                        if (!state.pantry.contains(staple))
                          ActionChip(
                            avatar: const Icon(Icons.add, size: 16),
                            label: Text(staple),
                            onPressed: () => state.togglePantry(staple),
                          ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SectionTitle('Settings'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Dark mode'),
                  subtitle: const Text('Easy on the eyes at night'),
                  value: state.darkMode,
                  onChanged: state.setDarkMode,
                ),
                ListTile(
                  title: const Text('Units'),
                  subtitle: Text(
                    state.unitSystem == UnitSystem.metric
                        ? 'Metric (g, kg, ml, l)'
                        : 'Imperial (oz, lb, cup)',
                  ),
                  trailing: SegmentedButton<UnitSystem>(
                    segments: const [
                      ButtonSegment(
                        value: UnitSystem.metric,
                        label: Text('Metric'),
                      ),
                      ButtonSegment(
                        value: UnitSystem.imperial,
                        label: Text('Imperial'),
                      ),
                    ],
                    selected: {state.unitSystem},
                    onSelectionChanged: (s) => state.setUnitSystem(s.first),
                    showSelectedIcon: false,
                  ),
                ),
              ],
            ),
          ),
          const SectionTitle('Backup & restore'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your library lives only on this device. Export a JSON backup before switching phones — no account needed, ever.',
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: state.exportBackup()),
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Backup copied — paste it somewhere safe',
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.upload_outlined),
                        label: const Text('Export backup'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _import(context),
                        icon: const Icon(Icons.download_outlined),
                        label: const Text('Import backup'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SectionTitle('About'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Simmerly 1.0.0',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'A free, open-source, local-first recipe vault, meal planner and smart shopping list. No account, no subscription, no ads — your recipes stay yours.',
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _reset(context),
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('Reset to starter library'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _import(BuildContext context) async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import backup'),
        content: TextField(
          controller: controller,
          maxLines: 8,
          decoration: const InputDecoration(
            hintText: 'Paste your Simmerly backup JSON here',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Replace library'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      final skipped = state.importBackup(controller.text);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            skipped == 0
                ? 'Backup imported'
                : 'Backup imported ($skipped malformed entries skipped)',
          ),
        ),
      );
    } on FormatException catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('That does not look like a Simmerly backup'),
        ),
      );
    }
  }

  Future<void> _reset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset everything?'),
        content: const Text(
          'Your recipes, plan and shopping list on this device will be replaced with the starter library. Export a backup first if unsure.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep my data'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok == true) state.resetToStarterLibrary();
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(this.emoji, this.value, this.label);
  final String emoji;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(height: 6),
              Text(
                value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: SimmerColors.tomato,
                ),
              ),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
