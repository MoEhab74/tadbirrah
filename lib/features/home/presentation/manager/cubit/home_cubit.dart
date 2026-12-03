import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:tadbirrah/core/shared/household/data/models/household_model.dart';
import 'package:tadbirrah/core/shared/household/data/repos/household_repo.dart';
import 'package:tadbirrah/features/favorites/data/repos/favorites_repo.dart';
import 'package:tadbirrah/features/home/data/models/recipe_model.dart';
import 'package:tadbirrah/features/home/data/models/recommended_recipe_model.dart';
import 'package:tadbirrah/features/home/data/repos/home_repo.dart';
import 'package:tadbirrah/features/home/data/services/recipe_recommendation_engine.dart';
import 'package:tadbirrah/features/kitchen/data/models/pantry_item_model.dart';
import 'package:tadbirrah/features/kitchen/data/repos/kitchen_repo.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final HomeRepo homeRepo;
  final KitchenRepo kitchenRepo;
  final HouseholdRepo householdRepo;
  final FavoritesRepo favoritesRepo;
  final RecipeRecommendationEngine recommendationEngine;
  late final StreamSubscription<FavoriteChangeEvent> _favoritesSub;
  late final StreamSubscription<void> _pantrySub;

  HomeCubit({
    required this.homeRepo,
    required this.kitchenRepo,
    required this.householdRepo,
    required this.favoritesRepo,
    required this.recommendationEngine,
  }) : super(const HomeState()) {
    _favoritesSub = favoritesRepo.onFavoritesChanged.listen(_onFavoriteChanged);
    _pantrySub = kitchenRepo.onPantryChanged.listen((_) => _refreshPantry());
  }

  Future<void> _refreshPantry() async {
    if (isClosed || state.allRecipes.isEmpty) return;
    final pantryResult = await kitchenRepo.getPantryItems();
    if (isClosed) return;

    pantryResult.fold(
      (_) {},
      (pantryItems) {
        final household = state.household ?? const HouseholdModel(id: '');
        final recommendations = recommendationEngine.recommend(
          allRecipes: state.allRecipes,
          household: household,
          pantryItems: pantryItems,
          recentMealLogRecipeIds: state.recentMealLogIds,
          budgetOverride: state.activeBudget,
        );

        emit(
          state.copyWith(
            pantryItems: pantryItems,
            recommendedRecipes: recommendations,
            currentOffset: 0,
          ),
        );
      },
    );
  }

  void _onFavoriteChanged(FavoriteChangeEvent event) {
    if (isClosed) return;
    final updated = Set<String>.of(state.favoriteRecipeIds);
    if (event.isFavorite) {
      updated.add(event.recipeId);
    } else {
      updated.remove(event.recipeId);
    }
    emit(state.copyWith(favoriteRecipeIds: updated));
  }

  Future<void> loadHomeData() async {
    emit(state.copyWith(status: HomeStatus.loading));

    // Fetch all 5 data sources in parallel
    final householdFuture = householdRepo.getHousehold();
    final pantryFuture = kitchenRepo.getPantryItems();
    final recipesFuture = homeRepo.getAllRecipesWithIngredients();
    final mealLogsFuture = homeRepo.getRecentMealLogIds();
    final favoritesFuture = favoritesRepo.getFavoriteRecipeIds();

    final householdResult = await householdFuture;
    final pantryResult = await pantryFuture;
    final recipesResult = await recipesFuture;
    final mealLogsResult = await mealLogsFuture;
    final favoritesResult = await favoritesFuture;

    recipesResult.fold(
      (error) => emit(
        state.copyWith(
          status: HomeStatus.failure,
          errorMessage: error.errorMessage,
        ),
      ),
      (allRecipes) {
        final household = householdResult.fold(
          (_) => state.household ?? const HouseholdModel(id: ''),
          (h) => h,
        );
        final pantryItems = pantryResult.getOrElse(() => const []);
        final recentMealLogs = mealLogsResult.getOrElse(() => const {});
        final favoriteIds = favoritesResult.getOrElse(() => const {});

        final recommendations = recommendationEngine.recommend(
          allRecipes: allRecipes,
          household: household,
          pantryItems: pantryItems,
          recentMealLogRecipeIds: recentMealLogs,
        );

        emit(
          state.copyWith(
            status: HomeStatus.success,
            household: household,
            allRecipes: allRecipes,
            recommendedRecipes: recommendations,
            pantryItems: pantryItems,
            recentMealLogIds: recentMealLogs,
            favoriteRecipeIds: favoriteIds,
            currentOffset: 0,
            activeBudget: household.dailyBudget,
          ),
        );
      },
    );
  }

  /// Show the next 3 eligible recipes without calling Supabase again
  void shuffleSuggestions() {
    if (state.recommendedRecipes.length <= 3) return;
    final nextOffset =
        (state.currentOffset + 3) % state.recommendedRecipes.length;
    emit(state.copyWith(currentOffset: nextOffset));
  }

  /// Optimistic favorite toggle with rollback if Supabase fails
  Future<void> toggleFavorite(String recipeId) async {
    final previousFavs = state.favoriteRecipeIds;
    final isCurrentlyFav = previousFavs.contains(recipeId);
    final updatedFavs = Set<String>.of(previousFavs);

    if (isCurrentlyFav) {
      updatedFavs.remove(recipeId);
    } else {
      updatedFavs.add(recipeId);
    }

    emit(state.copyWith(favoriteRecipeIds: updatedFavs));

    final result = await favoritesRepo.toggleFavorite(
      recipeId: recipeId,
      isCurrentlyFavorite: isCurrentlyFav,
    );

    result.fold(
      (error) {
        emit(
          state.copyWith(
            favoriteRecipeIds: previousFavs,
            errorMessage: error.errorMessage,
          ),
        );
      },
      (_) {},
    );
  }

  /// Quickly adjust today's budget and re-rank suggestions immediately
  Future<void> updateDailyBudget(double newBudget) async {
    final household = state.household;
    if (household == null) return;

    final updatedHousehold = household.copyWith(dailyBudget: newBudget);
    final newRecommendations = recommendationEngine.recommend(
      allRecipes: state.allRecipes,
      household: updatedHousehold,
      pantryItems: state.pantryItems,
      recentMealLogRecipeIds: state.recentMealLogIds,
      budgetOverride: newBudget,
    );

    emit(
      state.copyWith(
        household: updatedHousehold,
        activeBudget: newBudget,
        recommendedRecipes: newRecommendations,
        currentOffset: 0,
      ),
    );

    await householdRepo.updateHousehold(updatedHousehold);
  }

  @override
  Future<void> close() {
    _favoritesSub.cancel();
    _pantrySub.cancel();
    return super.close();
  }
}
