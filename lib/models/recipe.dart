/// Core data models for Simmerly. Pure Dart so every rule is unit-testable.
library;

enum Difficulty { easy, medium, hard }

enum MealSlot { breakfast, lunch, dinner, snack }

extension MealSlotLabel on MealSlot {
  String get label => switch (this) {
    MealSlot.breakfast => 'Breakfast',
    MealSlot.lunch => 'Lunch',
    MealSlot.dinner => 'Dinner',
    MealSlot.snack => 'Snack',
  };
}

/// One ingredient line. [quantity] may be null for "to taste" items.
class Ingredient {
  const Ingredient({
    required this.name,
    this.quantity,
    this.unit = '',
    this.note = '',
    this.category = 'Other',
  });

  final String name;
  final double? quantity;
  final String unit;
  final String note;

  /// Shopping aisle, e.g. Produce, Dairy, Meat, Pantry, Spices, Frozen, Other.
  final String category;

  Ingredient copyWith({double? quantity, String? unit, String? name}) {
    return Ingredient(
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      note: note,
      category: category,
    );
  }

  Map<String, Object?> toJson() => {
    'name': name,
    'quantity': quantity,
    'unit': unit,
    'note': note,
    'category': category,
  };

  factory Ingredient.fromJson(Map<String, Object?> json) => Ingredient(
    name: (json['name'] as String? ?? '').trim(),
    quantity: (json['quantity'] as num?)?.toDouble(),
    unit: json['unit'] as String? ?? '',
    note: json['note'] as String? ?? '',
    category: json['category'] as String? ?? 'Other',
  );
}

/// Estimated nutrition for one serving. Values are estimates, not medical data.
class Nutrition {
  const Nutrition({
    this.calories = 0,
    this.proteinG = 0,
    this.carbsG = 0,
    this.fatG = 0,
    this.fiberG = 0,
  });

  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;

  Nutrition operator +(Nutrition other) => Nutrition(
    calories: calories + other.calories,
    proteinG: proteinG + other.proteinG,
    carbsG: carbsG + other.carbsG,
    fatG: fatG + other.fatG,
    fiberG: fiberG + other.fiberG,
  );

  Nutrition scale(double factor) => Nutrition(
    calories: calories * factor,
    proteinG: proteinG * factor,
    carbsG: carbsG * factor,
    fatG: fatG * factor,
    fiberG: fiberG * factor,
  );

  Map<String, Object?> toJson() => {
    'calories': calories,
    'proteinG': proteinG,
    'carbsG': carbsG,
    'fatG': fatG,
    'fiberG': fiberG,
  };

  factory Nutrition.fromJson(Map<String, Object?> json) => Nutrition(
    calories: (json['calories'] as num? ?? 0).toDouble(),
    proteinG: (json['proteinG'] as num? ?? 0).toDouble(),
    carbsG: (json['carbsG'] as num? ?? 0).toDouble(),
    fatG: (json['fatG'] as num? ?? 0).toDouble(),
    fiberG: (json['fiberG'] as num? ?? 0).toDouble(),
  );
}

class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    this.description = '',
    this.servings = 4,
    this.prepMinutes = 10,
    this.cookMinutes = 20,
    this.difficulty = Difficulty.easy,
    this.tags = const [],
    this.collection = '',
    this.ingredients = const [],
    this.steps = const [],
    this.nutritionPerServing = const Nutrition(),
    this.favorite = false,
    this.rating = 0,
    this.notes = '',
    this.cookedCount = 0,
    this.lastCookedAt,
    this.createdAt,
    this.emoji = '🍲',
  });

  final String id;
  final String title;
  final String description;
  final int servings;
  final int prepMinutes;
  final int cookMinutes;
  final Difficulty difficulty;
  final List<String> tags;
  final String collection;
  final List<Ingredient> ingredients;
  final List<String> steps;
  final Nutrition nutritionPerServing;
  final bool favorite;

  /// 0 = unrated, otherwise 1..5.
  final int rating;
  final String notes;
  final int cookedCount;
  final DateTime? lastCookedAt;
  final DateTime? createdAt;

  /// Cover glyph chosen by the user (no external images, works offline).
  final String emoji;

  int get totalMinutes => prepMinutes + cookMinutes;

  Recipe copyWith({
    String? id,
    String? title,
    String? description,
    int? servings,
    int? prepMinutes,
    int? cookMinutes,
    Difficulty? difficulty,
    List<String>? tags,
    String? collection,
    List<Ingredient>? ingredients,
    List<String>? steps,
    Nutrition? nutritionPerServing,
    bool? favorite,
    int? rating,
    String? notes,
    int? cookedCount,
    DateTime? lastCookedAt,
    String? emoji,
  }) {
    return Recipe(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      servings: servings ?? this.servings,
      prepMinutes: prepMinutes ?? this.prepMinutes,
      cookMinutes: cookMinutes ?? this.cookMinutes,
      difficulty: difficulty ?? this.difficulty,
      tags: tags ?? this.tags,
      collection: collection ?? this.collection,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      nutritionPerServing: nutritionPerServing ?? this.nutritionPerServing,
      favorite: favorite ?? this.favorite,
      rating: rating ?? this.rating,
      notes: notes ?? this.notes,
      cookedCount: cookedCount ?? this.cookedCount,
      lastCookedAt: lastCookedAt ?? this.lastCookedAt,
      createdAt: createdAt,
      emoji: emoji ?? this.emoji,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'servings': servings,
    'prepMinutes': prepMinutes,
    'cookMinutes': cookMinutes,
    'difficulty': difficulty.name,
    'tags': tags,
    'collection': collection,
    'ingredients': ingredients.map((i) => i.toJson()).toList(),
    'steps': steps,
    'nutritionPerServing': nutritionPerServing.toJson(),
    'favorite': favorite,
    'rating': rating,
    'notes': notes,
    'cookedCount': cookedCount,
    'lastCookedAt': lastCookedAt?.toIso8601String(),
    'createdAt': createdAt?.toIso8601String(),
    'emoji': emoji,
  };

  factory Recipe.fromJson(Map<String, Object?> json) {
    DateTime? parseDate(Object? v) => v is String ? DateTime.tryParse(v) : null;
    return Recipe(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled recipe',
      description: json['description'] as String? ?? '',
      servings: (json['servings'] as num? ?? 4).toInt().clamp(1, 100),
      prepMinutes: (json['prepMinutes'] as num? ?? 0).toInt(),
      cookMinutes: (json['cookMinutes'] as num? ?? 0).toInt(),
      difficulty: Difficulty.values.firstWhere(
        (d) => d.name == json['difficulty'],
        orElse: () => Difficulty.easy,
      ),
      tags: ((json['tags'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      collection: json['collection'] as String? ?? '',
      ingredients: ((json['ingredients'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => Ingredient.fromJson(e.cast<String, Object?>()))
          .toList(),
      steps: ((json['steps'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      nutritionPerServing: json['nutritionPerServing'] is Map
          ? Nutrition.fromJson(
              (json['nutritionPerServing'] as Map).cast<String, Object?>(),
            )
          : const Nutrition(),
      favorite: json['favorite'] as bool? ?? false,
      rating: (json['rating'] as num? ?? 0).toInt().clamp(0, 5),
      notes: json['notes'] as String? ?? '',
      cookedCount: (json['cookedCount'] as num? ?? 0).toInt(),
      lastCookedAt: parseDate(json['lastCookedAt']),
      createdAt: parseDate(json['createdAt']),
      emoji: json['emoji'] as String? ?? '🍲',
    );
  }
}

/// One planned meal: a recipe placed on a date + slot, cooked for [servings].
class PlannedMeal {
  const PlannedMeal({
    required this.id,
    required this.dateKey,
    required this.slot,
    required this.recipeId,
    this.servings = 4,
  });

  final String id;

  /// yyyy-MM-dd in local time.
  final String dateKey;
  final MealSlot slot;
  final String recipeId;
  final int servings;

  Map<String, Object?> toJson() => {
    'id': id,
    'dateKey': dateKey,
    'slot': slot.name,
    'recipeId': recipeId,
    'servings': servings,
  };

  factory PlannedMeal.fromJson(Map<String, Object?> json) => PlannedMeal(
    id: json['id'] as String? ?? '',
    dateKey: json['dateKey'] as String? ?? '',
    slot: MealSlot.values.firstWhere(
      (s) => s.name == json['slot'],
      orElse: () => MealSlot.dinner,
    ),
    recipeId: json['recipeId'] as String? ?? '',
    servings: (json['servings'] as num? ?? 4).toInt().clamp(1, 100),
  );
}

class ShoppingItem {
  const ShoppingItem({
    required this.id,
    required this.name,
    this.quantity,
    this.unit = '',
    this.category = 'Other',
    this.checked = false,
    this.fromRecipes = const [],
    this.manual = false,
  });

  final String id;
  final String name;
  final double? quantity;
  final String unit;
  final String category;
  final bool checked;
  final List<String> fromRecipes;
  final bool manual;

  ShoppingItem copyWith({
    double? quantity,
    bool? checked,
    List<String>? fromRecipes,
    String? category,
  }) {
    return ShoppingItem(
      id: id,
      name: name,
      quantity: quantity ?? this.quantity,
      unit: unit,
      category: category ?? this.category,
      checked: checked ?? this.checked,
      fromRecipes: fromRecipes ?? this.fromRecipes,
      manual: manual,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'quantity': quantity,
    'unit': unit,
    'category': category,
    'checked': checked,
    'fromRecipes': fromRecipes,
    'manual': manual,
  };

  factory ShoppingItem.fromJson(Map<String, Object?> json) => ShoppingItem(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    quantity: (json['quantity'] as num?)?.toDouble(),
    unit: json['unit'] as String? ?? '',
    category: json['category'] as String? ?? 'Other',
    checked: json['checked'] as bool? ?? false,
    fromRecipes: ((json['fromRecipes'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList(),
    manual: json['manual'] as bool? ?? false,
  );
}

/// yyyy-MM-dd key for a local [DateTime].
String dateKeyOf(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime? dateFromKey(String key) => DateTime.tryParse(key);
