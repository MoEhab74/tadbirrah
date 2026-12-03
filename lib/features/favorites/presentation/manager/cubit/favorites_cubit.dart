import 'package:bloc/bloc.dart';
import 'package:tadbirrah/core/shared/household/data/models/household_model.dart';
import 'package:tadbirrah/core/shared/household/data/repos/household_repo.dart';
import 'package:tadbirrah/features/favorites/data/repos/favorites_repo.dart';
import 'package:tadbirrah/features/home/data/models/recommended_recipe_model.dart';
import 'package:tadbirrah/features/home/data/services/recipe_recommendation_engine.dart';
import 'package:tadbirrah/features/kitchen/data/repos/kitchen_repo.dart';

part 'favorites_state.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  final FavoritesRepo favoritesRepo;
  final KitchenRepo kitchenRepo;
  final HouseholdRepo householdRepo;
  final RecipeRecommendationEngine recommendationEngine;

  FavoritesCubit({
    required this.favoritesRepo,
    required this.kitchenRepo,
    required this.householdRepo,
    required this.recommendationEngine,
  }) : super(const FavoritesState());

  Future<void> loadFavorites() async {
    emit(state.copyWith(status: FavoritesStatus.loading));

    final householdFuture = householdRepo.getHousehold();
    final pantryFuture = kitchenRepo.getPantryItems();
    final favoritesFuture = favoritesRepo.getFavoriteRecipes();

    final householdResult = await householdFuture;
    final pantryResult = await pantryFuture;
    final favoritesResult = await favoritesFuture;

    favoritesResult.fold(
      (error) => emit(
        state.copyWith(
          status: FavoritesStatus.failure,
          errorMessage: error.errorMessage,
        ),
      ),
      (recipes) {
        final household = householdResult.fold(
          (_) => state.household ?? const HouseholdModel(id: ''),
          (h) => h,
        );
        final pantryItems = pantryResult.getOrElse(() => const []);

        final evaluated = recommendationEngine.evaluateRecipes(
          recipes: recipes,
          household: household,
          pantryItems: pantryItems,
        );

        final hasSelectedCategory = state.selectedCategory == 'الكل' ||
            evaluated.any((e) => e.recipe.category == state.selectedCategory);

        emit(
          state.copyWith(
            status: FavoritesStatus.success,
            household: household,
            favorites: evaluated,
            selectedCategory:
                hasSelectedCategory ? state.selectedCategory : 'الكل',
          ),
        );
      },
    );
  }

  void selectCategory(String category) {
    emit(state.copyWith(selectedCategory: category));
  }

  /// Optimistically removes a recipe from favorites with rollback on failure
  Future<void> removeFavorite(String recipeId) async {
    final previousFavorites = state.favorites;
    final previousCategory = state.selectedCategory;

    final updatedFavorites = previousFavorites
        .where((item) => item.recipe.id != recipeId)
        .toList();

    final hasCategory = previousCategory == 'الكل' ||
        updatedFavorites.any((item) => item.recipe.category == previousCategory);

    emit(
      state.copyWith(
        favorites: updatedFavorites,
        selectedCategory: hasCategory ? previousCategory : 'الكل',
      ),
    );

    final result = await favoritesRepo.toggleFavorite(
      recipeId: recipeId,
      isCurrentlyFavorite: true,
    );

    result.fold(
      (error) => emit(
        state.copyWith(
          favorites: previousFavorites,
          selectedCategory: previousCategory,
          errorMessage: error.errorMessage,
        ),
      ),
      (_) {},
    );
  }
}
