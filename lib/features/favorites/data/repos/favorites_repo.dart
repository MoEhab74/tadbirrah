import 'package:dartz/dartz.dart';
import 'package:tadbirrah/core/errors/errors/error_model.dart';
import 'package:tadbirrah/features/home/data/models/recipe_model.dart';

typedef FavoriteChangeEvent = ({String recipeId, bool isFavorite});

abstract class FavoritesRepo {
  Stream<FavoriteChangeEvent> get onFavoritesChanged;

  Future<Either<ErrorModel, Set<String>>> getFavoriteRecipeIds();

  Future<Either<ErrorModel, List<RecipeModel>>> getFavoriteRecipes();

  Future<Either<ErrorModel, void>> toggleFavorite({
    required String recipeId,
    required bool isCurrentlyFavorite,
    RecipeModel? recipe,
  });
}
