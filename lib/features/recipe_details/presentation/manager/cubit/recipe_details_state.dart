part of 'recipe_details_cubit.dart';

class RecipeDetailsState {
  final RecipeModel? recipe;
  final int servings;
  final Map<String, List<PantryItemModel>> pantryByIngredient;
  final Set<String> shoppingItemIds;
  final bool isFavorite;
  final bool isCookedToday;
  final List<CookingNoteModel> notes;
  final bool isLoading;
  final bool isSavingNote;
  final bool isLoggingMeal;
  final String? feedbackMessage;
  final String? errorMessage;

  const RecipeDetailsState({
    this.recipe,
    this.servings = 4,
    this.pantryByIngredient = const {},
    this.shoppingItemIds = const {},
    this.isFavorite = false,
    this.isCookedToday = false,
    this.notes = const [],
    this.isLoading = true,
    this.isSavingNote = false,
    this.isLoggingMeal = false,
    this.feedbackMessage,
    this.errorMessage,
  });

  // Scaling ratio based on chosen servings vs recipe's base servings
  double get scaleFactor {
    final base = recipe?.baseServings ?? 4;
    return servings / (base > 0 ? base : 4);
  }

  /// Total quantity of this ingredient currently available in the user's pantry,
  /// converted into the recipe ingredient's unit.
  double pantryQuantity(RecipeIngredientModel ing) {
    return availablePantryQuantity(
      pantryByIngredient: pantryByIngredient,
      ingredientId: ing.ingredientId,
      targetUnit: ing.unit,
    );
  }

  /// Required quantity for this recipe after scaling by [servings].
  double scaledQuantity(RecipeIngredientModel ing) {
    return ing.quantity * scaleFactor;
  }

  /// How much more of this ingredient is needed (0 if pantry has enough).
  double missingQuantity(RecipeIngredientModel ing) {
    final diff = scaledQuantity(ing) - pantryQuantity(ing);
    return diff > 0.001 ? diff : 0;
  }

  /// True only if the pantry has at least the required scaled quantity.
  bool isIngredientAvailable(RecipeIngredientModel ing) {
    return missingQuantity(ing) == 0;
  }

  /// Cost of ONLY the missing portion of this ingredient.
  int missingIngredientCostEgp(RecipeIngredientModel ing) {
    return (missingQuantity(ing) * ing.avgPricePerUnit).round();
  }

  List<RecipeIngredientModel> get requiredIngredients {
    return (recipe?.ingredients ?? const [])
        .where((ing) => !ing.isOptional)
        .toList();
  }

  int get totalRequiredCount => requiredIngredients.length;

  int get availableRequiredCount {
    return requiredIngredients.where(isIngredientAvailable).length;
  }

  int get matchPercent {
    if (totalRequiredCount == 0) return 0;
    return ((availableRequiredCount / totalRequiredCount) * 100).round();
  }

  int get missingCostEgp {
    double total = 0;
    for (final ing in requiredIngredients) {
      total += missingQuantity(ing) * ing.avgPricePerUnit;
    }
    return total.round();
  }

  int get savedCostEgp {
    double total = 0;
    for (final ing in requiredIngredients) {
      final needed = scaledQuantity(ing);
      final have = pantryQuantity(ing);
      final covered = have < needed ? have : needed;
      total += covered * ing.avgPricePerUnit;
    }
    return total.round();
  }

  int get missingCount => totalRequiredCount - availableRequiredCount;

  /// True when every missing required ingredient is already in the shopping list.
  bool get areMissingItemsInShopping {
    final missing = requiredIngredients
        .where((ing) => !isIngredientAvailable(ing))
        .toList();
    if (missing.isEmpty) return false;
    return missing.every((ing) => shoppingItemIds.contains(ing.ingredientId));
  }

  RecipeDetailsState copyWith({
    RecipeModel? recipe,
    int? servings,
    Map<String, List<PantryItemModel>>? pantryByIngredient,
    Set<String>? shoppingItemIds,
    bool? isFavorite,
    bool? isCookedToday,
    List<CookingNoteModel>? notes,
    bool? isLoading,
    bool? isSavingNote,
    bool? isLoggingMeal,
    String? feedbackMessage,
    bool clearFeedback = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RecipeDetailsState(
      recipe: recipe ?? this.recipe,
      servings: servings ?? this.servings,
      pantryByIngredient: pantryByIngredient ?? this.pantryByIngredient,
      shoppingItemIds: shoppingItemIds ?? this.shoppingItemIds,
      isFavorite: isFavorite ?? this.isFavorite,
      isCookedToday: isCookedToday ?? this.isCookedToday,
      notes: notes ?? this.notes,
      isLoading: isLoading ?? this.isLoading,
      isSavingNote: isSavingNote ?? this.isSavingNote,
      isLoggingMeal: isLoggingMeal ?? this.isLoggingMeal,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
