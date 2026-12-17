import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/recipe.dart';
import '../services/kitchen_math.dart';
import '../services/library.dart';
import '../state/app_state.dart';
import '../widgets/recipe_card.dart';

class ShoppingScreen extends StatefulWidget {
  const ShoppingScreen({super.key, required this.state});
  final AppState state;

  @override
  State<ShoppingScreen> createState() => _ShoppingScreenState();
}

class _ShoppingScreenState extends State<ShoppingScreen> {
  final _manualController = TextEditingController();

  AppState get state => widget.state;

  @override
  void dispose() {
    _manualController.dispose();
    super.dispose();
  }

  String _line(ShoppingItem item) {
    if (item.quantity == null) return item.name;
    final (value, unit) = friendlyUnit(
      item.quantity!,
      item.unit,
      state.unitSystem,
    );
    final unitPart = unit.isEmpty || unit == 'pc' ? '' : ' $unit';
    return '${formatQuantity(value)}$unitPart ${item.name}';
  }

  Future<void> _copyList() async {
    final buffer = StringBuffer('Shopping list (Simmerly)\n');
    String? currentAisle;
    for (final item in state.shopping.where((s) => !s.checked)) {
      if (item.category != currentAisle) {
        currentAisle = item.category;
        buffer.writeln('\n$currentAisle');
      }
      buffer.writeln('- ${_line(item)}');
    }
    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Shopping list copied')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = [...state.shopping]
      ..sort((a, b) {
        if (a.checked != b.checked) return a.checked ? 1 : -1;
        final aisle = aisleOrder
            .indexOf(a.category)
            .compareTo(aisleOrder.indexOf(b.category));
        return aisle != 0
            ? aisle
            : a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    final remaining = items.where((s) => !s.checked).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Shopping',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24),
        ),
        actions: [
          IconButton(
            tooltip: 'Copy list as text',
            icon: const Icon(Icons.copy_outlined),
            onPressed: items.isEmpty ? null : _copyList,
          ),
          IconButton(
            tooltip: 'Clear checked items',
            icon: const Icon(Icons.cleaning_services_outlined),
            onPressed: items.any((s) => s.checked)
                ? state.clearCheckedShopping
                : null,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _manualController,
                        decoration: const InputDecoration(
                          hintText: 'Add an item, e.g. 2 kg potatoes',
                          prefixIcon: Icon(Icons.add_shopping_cart),
                        ),
                        onSubmitted: (_) => _addManual(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: _addManual,
                      child: const Text('Add'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          state.generateShoppingFromWeek(DateTime.now());
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Rebuilt from this week\'s meal plan',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Rebuild from meal plan'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text('$remaining to buy'),
                  ],
                ),
                if (state.pantry.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Pantry (excluded from generated lists): ${state.pantry.join(', ')}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const EmptyState(
                    emoji: '🧺',
                    title: 'Your basket is empty',
                    message: 'Plan some meals, then rebuild the list — quantities from every recipe are merged for you.',
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    children: _grouped(items),
                  ),
          ),
        ],
      ),
    );
  }

  void _addManual() {
    final parsed = parseIngredientLine(_manualController.text);
    if (parsed.name.isEmpty) return;
    state.addManualShoppingItem(
      parsed.name,
      quantity: parsed.quantity,
      unit: parsed.unit,
    );
    _manualController.clear();
  }

  List<Widget> _grouped(List<ShoppingItem> items) {
    final widgets = <Widget>[];
    String? aisle;
    var checkedHeaderShown = false;
    for (final item in items) {
      if (item.checked && !checkedHeaderShown) {
        checkedHeaderShown = true;
        aisle = null;
        widgets.add(const SectionTitle('In the basket ✓'));
      }
      if (!item.checked && item.category != aisle) {
        aisle = item.category;
        widgets.add(SectionTitle(aisle));
      }
      widgets.add(
        Card(
          child: CheckboxListTile(
            value: item.checked,
            onChanged: (_) => state.toggleShoppingChecked(item.id),
            title: Text(
              _line(item),
              style: TextStyle(
                decoration: item.checked ? TextDecoration.lineThrough : null,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: item.fromRecipes.isEmpty
                ? (item.manual ? const Text('Added by you') : null)
                : Text('for ${item.fromRecipes.join(', ')}'),
            secondary: IconButton(
              tooltip: 'Remove item',
              icon: const Icon(Icons.close, size: 20),
              onPressed: () => state.removeShoppingItem(item.id),
            ),
          ),
        ),
      );
    }
    return widgets;
  }
}
