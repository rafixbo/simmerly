/// Serving scaling, unit conversion and friendly quantity formatting.
library;

import '../models/recipe.dart';

enum UnitSystem { metric, imperial }

/// Canonical unit table: unit -> (dimension, factor to base unit).
/// Base units: gram (mass), millilitre (volume), piece (count).
const Map<String, (String, double)> _units = {
  'g': ('mass', 1),
  'kg': ('mass', 1000),
  'oz': ('mass', 28.349523125),
  'lb': ('mass', 453.59237),
  'ml': ('volume', 1),
  'l': ('volume', 1000),
  'tsp': ('volume', 4.92892159375),
  'tbsp': ('volume', 14.78676478125),
  'cup': ('volume', 236.5882365),
  'floz': ('volume', 29.5735295625),
  'pc': ('count', 1),
  '': ('count', 1),
};

String normalizeUnit(String unit) {
  final u = unit.trim().toLowerCase().replaceAll('.', '');
  return switch (u) {
    'gram' || 'grams' || 'gm' => 'g',
    'kilogram' || 'kilograms' => 'kg',
    'ounce' || 'ounces' => 'oz',
    'pound' || 'pounds' || 'lbs' => 'lb',
    'millilitre' || 'milliliter' || 'millilitres' || 'milliliters' => 'ml',
    'litre' || 'liter' || 'litres' || 'liters' => 'l',
    'teaspoon' || 'teaspoons' || 'tsps' => 'tsp',
    'tablespoon' || 'tablespoons' || 'tbsps' || 'tbs' => 'tbsp',
    'cups' => 'cup',
    'fl oz' || 'fluid ounce' || 'fluid ounces' => 'floz',
    'piece' || 'pieces' || 'pcs' || 'whole' => 'pc',
    _ => u,
  };
}

String? dimensionOf(String unit) => _units[normalizeUnit(unit)]?.$1;

/// Converts [quantity] between compatible units; null when incompatible
/// or either unit is unknown (e.g. "pinch", "can" stay as written).
double? convertQuantity(double quantity, String from, String to) {
  final f = _units[normalizeUnit(from)];
  final t = _units[normalizeUnit(to)];
  if (f == null || t == null || f.$1 != t.$1) return null;
  return quantity * f.$2 / t.$2;
}

/// Picks a kitchen-friendly display unit for [quantity] in [unit] under
/// [system]: 1500 g -> 1.5 kg, 0.5 l stays 500 ml, 48 tsp -> 1 cup, etc.
(double, String) friendlyUnit(double quantity, String unit, UnitSystem system) {
  final u = normalizeUnit(unit);
  final info = _units[u];
  if (info == null || quantity <= 0) return (quantity, unit);
  final base = quantity * info.$2;
  if (info.$1 == 'mass') {
    if (system == UnitSystem.metric) {
      return base >= 1000 ? (base / 1000, 'kg') : (base, 'g');
    }
    return base >= 453.59237
        ? (base / 453.59237, 'lb')
        : (base / 28.349523125, 'oz');
  }
  if (info.$1 == 'volume') {
    if (system == UnitSystem.metric) {
      // Keep spoon/cup measures in spoons when the author used them.
      if (u == 'tsp' || u == 'tbsp' || u == 'cup') {
        if (base >= 236.5882365 / 2) return (base / 236.5882365, 'cup');
        if (base >= 14.78676478125) return (base / 14.78676478125, 'tbsp');
        return (base / 4.92892159375, 'tsp');
      }
      return base >= 1000 ? (base / 1000, 'l') : (base, 'ml');
    }
    if (base >= 236.5882365 / 2) return (base / 236.5882365, 'cup');
    if (base >= 14.78676478125) return (base / 14.78676478125, 'tbsp');
    if (base >= 4.92892159375) return (base / 4.92892159375, 'tsp');
    return (base / 29.5735295625, 'floz');
  }
  return (quantity, unit);
}

const _fractions = <(double, String)>[
  (0.125, '⅛'),
  (0.25, '¼'),
  (1 / 3, '⅓'),
  (0.375, '⅜'),
  (0.5, '½'),
  (0.625, '⅝'),
  (2 / 3, '⅔'),
  (0.75, '¾'),
  (0.875, '⅞'),
];

/// Formats a quantity the way cooks write it: 1.5 -> "1½", 0.25 -> "¼",
/// 2.0 -> "2", 123.456 -> "123", 12.34 -> "12.3".
String formatQuantity(double quantity) {
  if (quantity.isNaN || quantity.isInfinite) return '—';
  if (quantity <= 0) return '0';
  if (quantity >= 100) return quantity.round().toString();
  final whole = quantity.floor();
  final frac = quantity - whole;
  for (final (value, glyph) in _fractions) {
    if ((frac - value).abs() < 0.04) {
      return whole == 0 ? glyph : '$whole$glyph';
    }
  }
  if (frac < 0.04) return whole.toString();
  if (frac > 0.96) return (whole + 1).toString();
  final rounded = (quantity * 10).round() / 10;
  return rounded == rounded.roundToDouble()
      ? rounded.round().toString()
      : rounded.toStringAsFixed(1);
}

/// Scales every ingredient of [recipe] from its base servings to [servings].
List<Ingredient> scaleIngredients(Recipe recipe, int servings) {
  final factor = servings / recipe.servings;
  return recipe.ingredients
      .map(
        (i) =>
            i.quantity == null ? i : i.copyWith(quantity: i.quantity! * factor),
      )
      .toList();
}

/// Display line for one ingredient at a serving count, e.g. "1½ cup rice".
String ingredientLine(Ingredient ingredient, UnitSystem system) {
  final q = ingredient.quantity;
  if (q == null) {
    return ingredient.note.isEmpty
        ? ingredient.name
        : '${ingredient.name} (${ingredient.note})';
  }
  final (value, unit) = friendlyUnit(q, ingredient.unit, system);
  final amount = formatQuantity(value);
  final unitPart = unit.isEmpty || unit == 'pc' ? '' : ' $unit';
  final notePart = ingredient.note.isEmpty ? '' : ' (${ingredient.note})';
  return '$amount$unitPart ${ingredient.name}$notePart';
}

/// Finds a timer duration mentioned in a cooking step, e.g.
/// "Simmer for 25 minutes" -> 25 min, "rest 1 hour 10 minutes" -> 70 min,
/// "bake 45-50 minutes" -> 50 min (upper bound). Null when none mentioned.
Duration? stepTimer(String step) {
  final text = step.toLowerCase();
  var total = Duration.zero;
  var found = false;
  final hourRe = RegExp(r'(\d+(?:\.\d+)?)\s*(?:hours?|hrs?)\b');
  final minRe = RegExp(
    r'(\d+(?:\.\d+)?)(?:\s*[-–]\s*(\d+(?:\.\d+)?))?\s*(?:minutes?|mins?)\b',
  );
  final secRe = RegExp(r'(\d+)\s*(?:seconds?|secs?)\b');
  for (final m in hourRe.allMatches(text)) {
    total += Duration(minutes: (double.parse(m.group(1)!) * 60).round());
    found = true;
  }
  for (final m in minRe.allMatches(text)) {
    final value = double.parse(m.group(2) ?? m.group(1)!);
    total += Duration(seconds: (value * 60).round());
    found = true;
  }
  if (!found) {
    for (final m in secRe.allMatches(text)) {
      total += Duration(seconds: int.parse(m.group(1)!));
      found = true;
    }
  }
  return found && total > Duration.zero ? total : null;
}

String formatDuration(Duration d) {
  if (d.inHours > 0) {
    final m = d.inMinutes % 60;
    return m == 0 ? '${d.inHours} h' : '${d.inHours} h $m min';
  }
  if (d.inMinutes > 0) return '${d.inMinutes} min';
  return '${d.inSeconds} sec';
}

String formatClock(Duration d) {
  final h = d.inHours;
  final m = (d.inMinutes % 60).toString().padLeft(2, '0');
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:$m:$s' : '$m:$s';
}
