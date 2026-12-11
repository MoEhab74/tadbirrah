import 'package:tadbirrah/core/functions/pantry_unit_converter.dart';
import 'package:tadbirrah/core/shared/household/data/models/household_model.dart';
import 'package:tadbirrah/features/home/data/models/recipe_model.dart';
import 'package:tadbirrah/features/home/data/models/recommended_recipe_model.dart';
import 'package:tadbirrah/features/kitchen/data/models/pantry_item_model.dart';

class RecipeRecommendationEngine {
  /// Evaluates a list of recipes against the household's pantry & family size
  /// without filtering out disliked or over-budget recipes (ideal for Favorites).
  List<RecommendedRecipeModel> evaluateRecipes({
    required List<RecipeModel> recipes,
    required HouseholdModel household,
    required List<PantryItemModel> pantryItems,
  }) {
    final pantryByIngredient = groupPantryByIngredientId(pantryItems);
    final expiringMap = _expiringIngredientNames(pantryItems);

    return recipes
        .map(
          (recipe) => _evaluateRecipe(
            recipe: recipe,
            familySize: household.familySize,
            pantryByIngredient: pantryByIngredient,
            expiringIngredientNames: expiringMap,
          ),
        )
        .toList();
  }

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
    final pantryByIngredient = groupPantryByIngredientId(pantryItems);
    final expiringMap = _expiringIngredientNames(pantryItems);

    final List<RecommendedRecipeModel> evaluated = [];

    for (final recipe in allRecipes) {
      // Stage 1: Hard Filter — skip any recipe whose required ingredients
      // include a disliked ingredient (optional ingredients can be omitted).
      final hasDisliked = recipe.ingredients.any(
        (ing) => !ing.isOptional && dislikedIds.contains(ing.ingredientId),
      );
      if (hasDisliked) continue;

      // Stage 2: Cost & Pantry Match Calculation
      final baseEvaluation = _evaluateRecipe(
        recipe: recipe,
        familySize: household.familySize,
        pantryByIngredient: pantryByIngredient,
        expiringIngredientNames: expiringMap,
      );

      // Stage 4 (pre-compute): Scoring
      double score = baseEvaluation.matchPercent * 0.5;
      if (preferredCategories.contains(recipe.category)) score += 20;
      final isFullyReady = baseEvaluation.totalRequiredCount > 0 &&
          baseEvaluation.availableCount == baseEvaluation.totalRequiredCount;
      if (isFullyReady && baseEvaluation.missingCostEgp == 0) score += 15;
      // Rescue Boost: prioritize recipes that use pantry items expiring soon
      final rescueBoost =
          (baseEvaluation.rescuedIngredientNames.length * 25.0).clamp(0.0, 45.0);
      score += rescueBoost;
      if (recentMealLogRecipeIds.contains(recipe.id)) score -= 40;

      evaluated.add(
        RecommendedRecipeModel(
          recipe: baseEvaluation.recipe,
          availableCount: baseEvaluation.availableCount,
          totalRequiredCount: baseEvaluation.totalRequiredCount,
          matchPercent: baseEvaluation.matchPercent,
          missingCostEgp: baseEvaluation.missingCostEgp,
          missingIngredientNames: baseEvaluation.missingIngredientNames,
          rescuedIngredientNames: baseEvaluation.rescuedIngredientNames,
          score: score,
        ),
      );
    }

    // Stage 3: Budget Filter (+ Smart Fallback if nothing fits budget)
    final withinBudget = evaluated
        .where((item) => item.missingCostEgp <= effectiveBudget)
        .toList();

    if (withinBudget.isNotEmpty) {
      withinBudget.sort((a, b) {
        final byScore = b.score.compareTo(a.score);
        if (byScore != 0) return byScore;
        final byCost = a.missingCostEgp.compareTo(b.missingCostEgp);
        if (byCost != 0) return byCost;
        return a.recipe.totalTimeMin.compareTo(b.recipe.totalTimeMin);
      });
      return withinBudget;
    }

    // Fallback: return cheapest options first, breaking ties by highest score
    evaluated.sort((a, b) {
      final byCost = a.missingCostEgp.compareTo(b.missingCostEgp);
      if (byCost != 0) return byCost;
      return b.score.compareTo(a.score);
    });
    return evaluated;
  }

  /// Finds the best recipe that uses a specific expiring [ingredientId]
  /// (prefers recipes where it is a required ingredient, highest match & lowest cost).
  /// Ready for expiry notifications & Notification Center.
  RecommendedRecipeModel? findBestRescueRecipeForIngredient({
    required String ingredientId,
    required List<RecipeModel> allRecipes,
    required HouseholdModel household,
    required List<PantryItemModel> pantryItems,
    Set<String> recentMealLogRecipeIds = const {},
  }) {
    final matchingRequired = allRecipes
        .where((r) => r.ingredients
            .any((ing) => !ing.isOptional && ing.ingredientId == ingredientId))
        .toList();

    final pool = matchingRequired.isNotEmpty
        ? matchingRequired
        : allRecipes
            .where((r) =>
                r.ingredients.any((ing) => ing.ingredientId == ingredientId))
            .toList();

    if (pool.isEmpty) return null;

    final ranked = recommend(
      allRecipes: pool,
      household: household,
      pantryItems: pantryItems,
      recentMealLogRecipeIds: recentMealLogRecipeIds,
    );
    return ranked.isNotEmpty ? ranked.first : null;
  }

  Map<String, String> _expiringIngredientNames(
    List<PantryItemModel> pantryItems,
  ) {
    final map = <String, String>{};
    for (final item in pantryItems) {
      final id = item.ingredientId;
      if (id != null &&
          id.isNotEmpty &&
          item.quantity > 0 &&
          item.isExpiringSoon()) {
        map[id] = item.displayName;
      }
    }
    return map;
  }

  RecommendedRecipeModel _evaluateRecipe({
    required RecipeModel recipe,
    required int familySize,
    required Map<String, List<PantryItemModel>> pantryByIngredient,
    Map<String, String> expiringIngredientNames = const {},
  }) {
    final safeFamilySize = familySize > 0 ? familySize : 4;
    final scaleFactor =
        safeFamilySize / (recipe.baseServings > 0 ? recipe.baseServings : 4);

    final requiredIngredients =
        recipe.ingredients.where((ing) => !ing.isOptional).toList();

    int availableCount = 0;
    double missingCost = 0;
    final List<String> missingNames = [];
    final List<String> rescuedNames = [];

    for (final ing in recipe.ingredients) {
      final rescuedName = expiringIngredientNames[ing.ingredientId];
      if (rescuedName != null &&
          rescuedName.isNotEmpty &&
          !rescuedNames.contains(rescuedName)) {
        rescuedNames.add(rescuedName);
      }
    }

    for (final ing in requiredIngredients) {
      final needed = ing.quantity * scaleFactor;
      final have = availablePantryQuantity(
        pantryByIngredient: pantryByIngredient,
        ingredientId: ing.ingredientId,
        targetUnit: ing.unit,
      );
      final missing = (needed - have) > 0.001 ? (needed - have) : 0.0;

      if (missing == 0) {
        availableCount++;
      } else {
        missingCost += missing * ing.avgPricePerUnit;
        final name = ing.ingredient?.nameAr;
        if (name != null && name.isNotEmpty) {
          missingNames.add(name);
        }
      }
    }

    final totalRequired = requiredIngredients.length;
    final matchPercent = totalRequired == 0
        ? 0
        : ((availableCount / totalRequired) * 100).round();

    return RecommendedRecipeModel(
      recipe: recipe,
      availableCount: availableCount,
      totalRequiredCount: totalRequired,
      matchPercent: matchPercent,
      missingCostEgp: missingCost.round(),
      missingIngredientNames: missingNames,
      rescuedIngredientNames: rescuedNames,
    );
  }
}
