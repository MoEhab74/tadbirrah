import 'package:tadbirrah/features/home/data/models/recipe_model.dart';

class RecommendedRecipeModel {
  final RecipeModel recipe;
  final int availableCount;
  final int totalRequiredCount;
  final int matchPercent;
  final int missingCostEgp;
  final List<String> missingIngredientNames;
  final double score;

  const RecommendedRecipeModel({
    required this.recipe,
    required this.availableCount,
    required this.totalRequiredCount,
    required this.matchPercent,
    required this.missingCostEgp,
    this.missingIngredientNames = const [],
    this.score = 0,
  });

  bool get isReadyFromPantry =>
      totalRequiredCount > 0 && availableCount == totalRequiredCount;
}
