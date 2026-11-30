import 'package:tadbirrah/core/shared/household/data/models/household_model.dart';
import 'package:tadbirrah/features/home/data/models/recipe_model.dart';
import 'package:tadbirrah/features/home/data/models/recommended_recipe_model.dart';
import 'package:tadbirrah/features/kitchen/data/models/pantry_item_model.dart';

class RecipeRecommendationEngine {
  List<RecommendedRecipeModel> recommend({
    required List<RecipeModel> allRecipes,
    required HouseholdModel household,
    required List<PantryItemModel> pantryItems,
    required Set<String> recentMealLogRecipeIds,
    double? budgetOverride,
  }) {
    final effectiveBudget = budgetOverride ?? household.dailyBudget;
    final dislikedIds = household.dislikedIngredientIds.toSet();
    final preferredCategories = household.preferredCategories.toSet();

    final availablePantryIds = pantryItems
        .where((item) => item.ingredientId != null && item.quantity > 0)
        .map((item) => item.ingredientId!)
        .toSet();

    final List<RecommendedRecipeModel> evaluated = [];

    for (final recipe in allRecipes) {
      // Stage 1: Hard Filter — skip any recipe containing a disliked ingredient
      final hasDisliked = recipe.ingredients
          .any((ing) => dislikedIds.contains(ing.ingredientId));
      if (hasDisliked) continue;

      // Stage 2: Cost & Pantry Match Calculation
      final scaleFactor = household.familySize /
          (recipe.baseServings > 0 ? recipe.baseServings : 4);

      final requiredIngredients =
          recipe.ingredients.where((ing) => !ing.isOptional).toList();

      int availableCount = 0;
      double missingCost = 0;

      for (final ing in requiredIngredients) {
        if (availablePantryIds.contains(ing.ingredientId)) {
          availableCount++;
        } else {
          missingCost += ing.quantity * scaleFactor * ing.avgPricePerUnit;
        }
      }

      final totalRequired = requiredIngredients.length;
      final matchPercent = totalRequired == 0
          ? 0
          : ((availableCount / totalRequired) * 100).round();
      final missingCostEgp = missingCost.round();

      // Stage 4 (pre-compute): Scoring
      double score = matchPercent * 0.5;
      if (preferredCategories.contains(recipe.category)) score += 20;
      if (missingCostEgp == 0) score += 15;
      if (recentMealLogRecipeIds.contains(recipe.id)) score -= 40;

      evaluated.add(
        RecommendedRecipeModel(
          recipe: recipe,
          availableCount: availableCount,
          totalRequiredCount: totalRequired,
          matchPercent: matchPercent,
          missingCostEgp: missingCostEgp,
          score: score,
        ),
      );
    }

    // Stage 3: Budget Filter (+ Smart Fallback if nothing fits budget)
    final withinBudget = evaluated
        .where((item) => item.missingCostEgp <= effectiveBudget)
        .toList();

    if (withinBudget.isNotEmpty) {
      withinBudget.sort((a, b) => b.score.compareTo(a.score));
      return withinBudget;
    }

    // Fallback: return cheapest options so the screen is never empty
    evaluated.sort((a, b) => a.missingCostEgp.compareTo(b.missingCostEgp));
    return evaluated;
  }
}
