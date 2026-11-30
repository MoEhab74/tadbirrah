import 'package:dartz/dartz.dart';
import 'package:tadbirrah/core/errors/errors/error_model.dart';
import 'package:tadbirrah/features/home/data/models/recipe_model.dart';

abstract class HomeRepo {
  Future<Either<ErrorModel, List<RecipeModel>>> getAllRecipesWithIngredients();

  Future<Either<ErrorModel, Set<String>>> getRecentMealLogIds({int days = 7});

  Future<Either<ErrorModel, Set<String>>> getFavoriteRecipeIds();

  Future<Either<ErrorModel, void>> toggleFavorite({
    required String recipeId,
    required bool isCurrentlyFavorite,
  });
}
