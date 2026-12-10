import 'package:tadbirrah/features/home/data/models/recipe_ingredient_model.dart';

class RecipeModel {
  final String id;
  final String nameAr;
  final String? descriptionAr;
  final String? imageUrl;
  final String category;
  final int prepTimeMin;
  final int cookTimeMin;
  final String difficulty;
  final int baseServings;
  final List<String> steps;
  final List<RecipeIngredientModel> ingredients;

  const RecipeModel({
    required this.id,
    required this.nameAr,
    this.descriptionAr,
    this.imageUrl,
    required this.category,
    this.prepTimeMin = 15,
    this.cookTimeMin = 30,
    this.difficulty = 'easy',
    this.baseServings = 4,
    this.steps = const [],
    this.ingredients = const [],
  });

  int get totalTimeMin => prepTimeMin + cookTimeMin;

  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    final rawSteps = json['steps'] as List<dynamic>? ?? const [];
    final rawIngredients =
        json['recipe_ingredients'] as List<dynamic>? ?? const [];

    return RecipeModel(
      id: json['id'] as String? ?? '',
      nameAr: json['name_ar'] as String? ?? '',
      descriptionAr: json['description_ar'] as String?,
      imageUrl: json['image_url'] as String?,
      category: json['category'] as String? ?? '',
      prepTimeMin: (json['prep_time_min'] as num?)?.toInt() ?? 15,
      cookTimeMin: (json['cook_time_min'] as num?)?.toInt() ?? 30,
      difficulty: json['difficulty'] as String? ?? 'easy',
      baseServings: (json['base_servings'] as num?)?.toInt() ?? 4,
      steps: rawSteps.map((e) => e.toString()).toList(),
      ingredients: rawIngredients
          .map(
            (e) => RecipeIngredientModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_ar': nameAr,
      if (descriptionAr != null) 'description_ar': descriptionAr,
      if (imageUrl != null) 'image_url': imageUrl,
      'category': category,
      'prep_time_min': prepTimeMin,
      'cook_time_min': cookTimeMin,
      'difficulty': difficulty,
      'base_servings': baseServings,
      'steps': steps,
      'recipe_ingredients': ingredients.map((e) => e.toJson()).toList(),
    };
  }
}
