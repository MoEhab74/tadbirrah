import 'package:tadbirrah/core/shared/household/data/models/ingredient_model.dart';

class RecipeIngredientModel {
  final String id;
  final String recipeId;
  final String ingredientId;
  final double quantity;
  final String unit;
  final bool isOptional;
  final String? substituteNote;
  final IngredientModel? ingredient;

  const RecipeIngredientModel({
    required this.id,
    required this.recipeId,
    required this.ingredientId,
    required this.quantity,
    required this.unit,
    this.isOptional = false,
    this.substituteNote,
    this.ingredient,
  });

  double get avgPricePerUnit => ingredient?.avgPricePerUnit ?? 0;

  factory RecipeIngredientModel.fromJson(Map<String, dynamic> json) {
    final ingredientJson = json['ingredients'] as Map<String, dynamic>?;
    return RecipeIngredientModel(
      id: json['id'] as String? ?? '',
      recipeId: json['recipe_id'] as String? ?? '',
      ingredientId: json['ingredient_id'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      unit: json['unit'] as String? ?? '',
      isOptional: json['is_optional'] as bool? ?? false,
      substituteNote: json['substitute_note'] as String?,
      ingredient: ingredientJson != null
          ? IngredientModel.fromJson(ingredientJson)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'recipe_id': recipeId,
      'ingredient_id': ingredientId,
      'quantity': quantity,
      'unit': unit,
      'is_optional': isOptional,
      if (substituteNote != null) 'substitute_note': substituteNote,
      if (ingredient != null) 'ingredients': ingredient!.toJson(),
    };
  }
}
