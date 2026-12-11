import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:tadbirrah/core/shared/household/data/models/household_model.dart';
import 'package:tadbirrah/core/shared/household/data/repos/household_repo.dart';
import 'package:tadbirrah/features/favorites/data/repos/favorites_repo.dart';
import 'package:tadbirrah/features/home/data/models/recommended_recipe_model.dart';
import 'package:tadbirrah/features/home/data/services/recipe_recommendation_engine.dart';
import 'package:tadbirrah/features/kitchen/data/repos/kitchen_repo.dart';
import 'package:tadbirrah/features/recipe_details/data/repos/recipe_details_repo.dart';

part 'favorites_state.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  final FavoritesRepo favoritesRepo;
  final KitchenRepo kitchenRepo;
  final HouseholdRepo householdRepo;
  final RecipeDetailsRepo recipeDetailsRepo;
  final RecipeRecommendationEngine recommendationEngine;
  late final StreamSubscription<FavoriteChangeEvent> _favoritesSub;
  late final StreamSubscription<void> _pantrySub;
  late final StreamSubscription<HouseholdModel> _householdSub;
  late final StreamSubscription<void> _notesSub;

  FavoritesCubit({
    required this.favoritesRepo,
    required this.kitchenRepo,
    required this.householdRepo,
    required this.recipeDetailsRepo,
    required this.recommendationEngine,
  }) : super(const FavoritesState()) {
    _favoritesSub = favoritesRepo.onFavoritesChanged.listen(_onFavoriteChanged);
    _pantrySub = kitchenRepo.onPantryChanged.listen((_) => _refreshPantry());
    _householdSub =
        householdRepo.onHouseholdChanged.listen(_onHouseholdChanged);
    _notesSub = recipeDetailsRepo.onNotesChanged.listen((_) => _refreshNotes());
  }

  Future<void> _refreshNotes() async {
    if (isClosed) return;
    final res = await recipeDetailsRepo.getRecipeIdsWithNotes();
    if (isClosed) return;
    res.fold(
      (_) {},
      (ids) => emit(state.copyWith(recipeIdsWithNotes: ids)),
    );
  }

  Future<void> _onHouseholdChanged(HouseholdModel updatedHousehold) async {
    if (isClosed) return;
    if (state.favorites.isEmpty) {
      emit(state.copyWith(household: updatedHousehold));
      return;
    }
    final pantryResult = await kitchenRepo.getPantryItems();
    if (isClosed) return;
    final pantryItems = pantryResult.getOrElse(() => const []);
    final recipes = state.favorites.map((e) => e.recipe).toList();
    final evaluated = recommendationEngine.evaluateRecipes(
      recipes: recipes,
      household: updatedHousehold,
      pantryItems: pantryItems,
    );
    emit(state.copyWith(household: updatedHousehold, favorites: evaluated));
  }

  Future<void> _refreshPantry() async {
    if (isClosed || state.favorites.isEmpty) return;
    final pantryResult = await kitchenRepo.getPantryItems();
    if (isClosed) return;

    pantryResult.fold(
      (_) {},
      (pantryItems) {
        final household = state.household ?? const HouseholdModel(id: '');
        final recipes = state.favorites.map((e) => e.recipe).toList();
        final evaluated = recommendationEngine.evaluateRecipes(
          recipes: recipes,
          household: household,
          pantryItems: pantryItems,
        );
        emit(state.copyWith(favorites: evaluated));
      },
    );
  }

  void _onFavoriteChanged(FavoriteChangeEvent event) {
    if (isClosed) return;
    if (event.isFavorite) {
      loadFavorites(showLoading: false);
    } else {
      final updated = state.favorites
          .where((item) => item.recipe.id != event.recipeId)
          .toList();
      final hasCategory = state.selectedCategory == 'الكل' ||
          updated.any((item) => item.recipe.category == state.selectedCategory);
      emit(
        state.copyWith(
          favorites: updated,
          selectedCategory: hasCategory ? state.selectedCategory : 'الكل',
        ),
      );
    }
  }

  Future<void> loadFavorites({bool showLoading = true}) async {
    if (showLoading) {
      emit(state.copyWith(status: FavoritesStatus.loading));
    }

    final householdFuture = householdRepo.getHousehold();
    final pantryFuture = kitchenRepo.getPantryItems();
    final favoritesFuture = favoritesRepo.getFavoriteRecipes();
    final notesFuture = recipeDetailsRepo.getRecipeIdsWithNotes();

    final householdResult = await householdFuture;
    final pantryResult = await pantryFuture;
    final favoritesResult = await favoritesFuture;
    final notesResult = await notesFuture;
    if (isClosed) return;

    final noteIds = notesResult.getOrElse(() => state.recipeIdsWithNotes);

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
            recipeIdsWithNotes: noteIds,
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

  /// Restores a recently removed favorite (used for Undo SnackBar)
  Future<void> restoreFavorite(RecommendedRecipeModel item) async {
    final alreadyExists =
        state.favorites.any((e) => e.recipe.id == item.recipe.id);
    if (!alreadyExists) {
      emit(state.copyWith(favorites: [item, ...state.favorites]));
    }

    await favoritesRepo.toggleFavorite(
      recipeId: item.recipe.id,
      isCurrentlyFavorite: false,
      recipe: item.recipe,
    );
  }

  @override
  Future<void> close() {
    _favoritesSub.cancel();
    _pantrySub.cancel();
    _householdSub.cancel();
    _notesSub.cancel();
    return super.close();
  }
}
