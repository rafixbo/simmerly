import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/library.dart';
import '../state/app_state.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';
import 'recipe_editor_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.state});
  final AppState state;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';
  String? _tag;
  String? _collection;
  bool _favoritesOnly = false;
  int? _maxMinutes;
  RecipeSort _sort = RecipeSort.recentlyAdded;

  AppState get state => widget.state;

  void _open(Recipe recipe) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RecipeDetailScreen(state: state, recipeId: recipe.id),
      ),
    );
  }

  Future<void> _surprise() async {
    final pool = filterRecipes(
      state.recipes,
      RecipeFilter(
        query: _query,
        tag: _tag,
        collection: _collection,
        favoritesOnly: _favoritesOnly,
        maxMinutes: _maxMinutes,
      ),
    );
    final pick = surprisePick(pool);
    if (pick == null) return;
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${pick.emoji}  ${pick.title}'),
        content: Text(
          '${pick.description}\n\n${pick.totalMinutes} minutes · ${pick.servings} servings',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Not today'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cook this'),
          ),
        ],
      ),
    );
    if (go == true && mounted) _open(pick);
  }

  @override
  Widget build(BuildContext context) {
    final recipes = filterRecipes(
      state.recipes,
      RecipeFilter(
        query: _query,
        tag: _tag,
        collection: _collection,
        favoritesOnly: _favoritesOnly,
        maxMinutes: _maxMinutes,
        sort: _sort,
      ),
    );
    final tags = allTags(state.recipes);
    final collections = allCollections(state.recipes);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Simmerly',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24),
        ),
        actions: [
          IconButton(
            tooltip: 'Surprise me',
            icon: const Icon(Icons.casino_outlined),
            onPressed: _surprise,
          ),
          PopupMenuButton<RecipeSort>(
            tooltip: 'Sort recipes',
            icon: const Icon(Icons.sort),
            initialValue: _sort,
            onSelected: (v) => setState(() => _sort = v),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: RecipeSort.recentlyAdded,
                child: Text('Recently added'),
              ),
              PopupMenuItem(
                value: RecipeSort.titleAsc,
                child: Text('Title A–Z'),
              ),
              PopupMenuItem(
                value: RecipeSort.quickest,
                child: Text('Quickest'),
              ),
              PopupMenuItem(
                value: RecipeSort.mostCooked,
                child: Text('Most cooked'),
              ),
              PopupMenuItem(
                value: RecipeSort.topRated,
                child: Text('Top rated'),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => RecipeEditorScreen(state: state)),
        ),
        icon: const Icon(Icons.add),
        label: const Text('New recipe'),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search title, tag or ingredient…',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        FilterChip(
                          label: const Text('♥ Favorites'),
                          selected: _favoritesOnly,
                          onSelected: (v) => setState(() => _favoritesOnly = v),
                        ),
                        const SizedBox(width: 8),
                        for (final minutes in [15, 30, 45])
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text('≤ $minutes min'),
                              selected: _maxMinutes == minutes,
                              onSelected: (v) => setState(
                                () => _maxMinutes = v ? minutes : null,
                              ),
                            ),
                          ),
                        for (final collection in collections)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text('📁 $collection'),
                              selected: _collection == collection,
                              onSelected: (v) => setState(
                                () => _collection = v ? collection : null,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (tags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final tag in tags)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text('#$tag'),
                                selected: _tag == tag,
                                onSelected: (v) =>
                                    setState(() => _tag = v ? tag : null),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    '${recipes.length} of ${state.recipes.length} recipes · stored only on this device',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          if (recipes.isEmpty)
            const SliverFillRemaining(
              child: EmptyState(
                emoji: '🍳',
                title: 'Nothing matches yet',
                message: 'Try clearing a filter, or add the recipe you were looking for.',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 260,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.68,
                ),
                itemCount: recipes.length,
                itemBuilder: (context, i) {
                  final recipe = recipes[i];
                  return RecipeCard(
                    recipe: recipe,
                    onTap: () => _open(recipe),
                    onFavorite: () => state.toggleFavorite(recipe.id),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
