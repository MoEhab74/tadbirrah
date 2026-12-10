import 'package:tadbirrah/features/home/data/models/recipe_model.dart';

class MealLogModel {
  final String id;
  final DateTime cookedAt;
  final RecipeModel recipe;

  const MealLogModel({
    required this.id,
    required this.cookedAt,
    required this.recipe,
  });

  /// Estimated total cost of this meal for the household's [familySize].
  int estimatedCostEgp(int familySize) {
    final base = recipe.baseServings > 0 ? recipe.baseServings : 4;
    final scale = familySize / base;
    double total = 0;

    for (final ing in recipe.ingredients) {
      if (!ing.isOptional) {
        total += ing.quantity * scale * ing.avgPricePerUnit;
      }
    }
    return total.round();
  }

  factory MealLogModel.fromJson(Map<String, dynamic> json) {
    final recipeJson = json['recipes'] as Map<String, dynamic>? ?? const {};
    return MealLogModel(
      id: json['id'] as String? ?? '',
      cookedAt:
          DateTime.tryParse(json['cooked_at'] as String? ?? '') ??
              DateTime.now(),
      recipe: RecipeModel.fromJson(recipeJson),
    );
  }
}
