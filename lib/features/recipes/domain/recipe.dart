// ── Recipe search result (from findByIngredients) ─────────────────────────────

class RecipeSearchResult {
  final int id;
  final String title;
  final String image;
  final int usedIngredientCount;
  final int missedIngredientCount;
  final List<IngredientUsage> usedIngredients;
  final List<IngredientUsage> missedIngredients;
  final double? spoonacularScore;

  const RecipeSearchResult({
    required this.id,
    required this.title,
    required this.image,
    required this.usedIngredientCount,
    required this.missedIngredientCount,
    required this.usedIngredients,
    required this.missedIngredients,
    this.spoonacularScore,
  });

  /// From the /findByIngredients endpoint
  factory RecipeSearchResult.fromJson(Map<String, dynamic> json) {
    return RecipeSearchResult(
      id: json['id'] as int,
      title: json['title'] as String,
      image: json['image'] as String? ?? '',
      usedIngredientCount: json['usedIngredientCount'] as int? ?? 0,
      missedIngredientCount: json['missedIngredientCount'] as int? ?? 0,
      usedIngredients: (json['usedIngredients'] as List<dynamic>? ?? [])
          .map((e) => IngredientUsage.fromJson(e as Map<String, dynamic>))
          .toList(),
      missedIngredients: (json['missedIngredients'] as List<dynamic>? ?? [])
          .map((e) => IngredientUsage.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// From the /complexSearch endpoint (slightly different shape)
  factory RecipeSearchResult.fromSearchJson(Map<String, dynamic> json) {
    return RecipeSearchResult(
      id: json['id'] as int,
      title: json['title'] as String,
      image: json['image'] as String? ?? '',
      usedIngredientCount: 0,
      missedIngredientCount: 0,
      usedIngredients: [],
      missedIngredients: [],
      spoonacularScore: (json['spoonacularScore'] as num?)?.toDouble(),
    );
  }

  bool get canMakeNow => missedIngredientCount == 0;
  bool get almostThere =>
      missedIngredientCount > 0 &&
      missedIngredientCount <= 3; // AppConstants.maxMissingIngredients
}

// ── Ingredient usage ──────────────────────────────────────────────────────────
class IngredientUsage {
  final int id;
  final String name;
  final String? image;
  final double amount;
  final String unit;

  const IngredientUsage({
    required this.id,
    required this.name,
    this.image,
    required this.amount,
    required this.unit,
  });

  factory IngredientUsage.fromJson(Map<String, dynamic> json) {
    return IngredientUsage(
      id: json['id'] as int,
      name: json['name'] as String,
      image: json['image'] as String?,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      unit: json['unit'] as String? ?? '',
    );
  }
}

// ── Full recipe detail ────────────────────────────────────────────────────────
class RecipeDetail {
  final int id;
  final String title;
  final String image;
  final int readyInMinutes;
  final int servings;
  final double? spoonacularScore;
  final List<ExtendedIngredient> extendedIngredients;
  final List<AnalyzedInstruction> analyzedInstructions;
  final String? sourceUrl;
  final String? sourceName;
  final List<String> dishTypes;
  final List<String> cuisines;
  final bool vegetarian;
  final bool vegan;
  final bool glutenFree;
  final bool dairyFree;
  final String summary;

  const RecipeDetail({
    required this.id,
    required this.title,
    required this.image,
    required this.readyInMinutes,
    required this.servings,
    this.spoonacularScore,
    required this.extendedIngredients,
    required this.analyzedInstructions,
    this.sourceUrl,
    this.sourceName,
    required this.dishTypes,
    required this.cuisines,
    required this.vegetarian,
    required this.vegan,
    required this.glutenFree,
    required this.dairyFree,
    required this.summary,
  });

  factory RecipeDetail.fromJson(Map<String, dynamic> json) {
    return RecipeDetail(
      id: json['id'] as int,
      title: json['title'] as String,
      image: json['image'] as String? ?? '',
      readyInMinutes: json['readyInMinutes'] as int? ?? 0,
      servings: json['servings'] as int? ?? 1,
      spoonacularScore:
          (json['spoonacularScore'] as num?)?.toDouble(),
      extendedIngredients:
          (json['extendedIngredients'] as List<dynamic>? ?? [])
              .map((e) =>
                  ExtendedIngredient.fromJson(e as Map<String, dynamic>))
              .toList(),
      analyzedInstructions:
          (json['analyzedInstructions'] as List<dynamic>? ?? [])
              .map((e) =>
                  AnalyzedInstruction.fromJson(e as Map<String, dynamic>))
              .toList(),
      sourceUrl: json['sourceUrl'] as String?,
      sourceName: json['sourceName'] as String?,
      dishTypes: List<String>.from(json['dishTypes'] as List? ?? []),
      cuisines: List<String>.from(json['cuisines'] as List? ?? []),
      vegetarian: json['vegetarian'] as bool? ?? false,
      vegan: json['vegan'] as bool? ?? false,
      glutenFree: json['glutenFree'] as bool? ?? false,
      dairyFree: json['dairyFree'] as bool? ?? false,
      summary: json['summary'] as String? ?? '',
    );
  }
}

class ExtendedIngredient {
  final int id;
  final String name;
  final String original;
  final double amount;
  final String unit;
  final String? image;

  const ExtendedIngredient({
    required this.id,
    required this.name,
    required this.original,
    required this.amount,
    required this.unit,
    this.image,
  });

  factory ExtendedIngredient.fromJson(Map<String, dynamic> json) {
    return ExtendedIngredient(
      id: json['id'] as int,
      name: json['name'] as String,
      original: json['original'] as String,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      unit: json['unit'] as String? ?? '',
      image: json['image'] as String?,
    );
  }
}

class AnalyzedInstruction {
  final String name;
  final List<InstructionStep> steps;

  const AnalyzedInstruction({required this.name, required this.steps});

  factory AnalyzedInstruction.fromJson(Map<String, dynamic> json) {
    return AnalyzedInstruction(
      name: json['name'] as String? ?? '',
      steps: (json['steps'] as List<dynamic>? ?? [])
          .map((e) => InstructionStep.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class InstructionStep {
  final int number;
  final String step;

  const InstructionStep({required this.number, required this.step});

  factory InstructionStep.fromJson(Map<String, dynamic> json) {
    return InstructionStep(
      number: json['number'] as int,
      step: json['step'] as String,
    );
  }
}

// ── Saved favourite ───────────────────────────────────────────────────────────
class SavedRecipe {
  final int id;
  final String title;
  final String image;
  final DateTime savedAt;

  const SavedRecipe({
    required this.id,
    required this.title,
    required this.image,
    required this.savedAt,
  });

  factory SavedRecipe.fromJson(Map<String, dynamic> json) => SavedRecipe(
        id: json['id'] as int,
        title: json['title'] as String,
        image: json['image'] as String,
        savedAt: DateTime.parse(json['savedAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'image': image,
        'savedAt': savedAt.toIso8601String(),
      };
}
