import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:tadbirrah/core/services/local_notification_service.dart';
import 'package:tadbirrah/core/services/notification_scheduler_service.dart';
import 'package:tadbirrah/core/shared/household/data/models/household_model.dart';
import 'package:tadbirrah/core/shared/household/data/repos/household_repo.dart';
import 'package:tadbirrah/features/favorites/data/repos/favorites_repo.dart';
import 'package:tadbirrah/features/home/data/models/recipe_model.dart';
import 'package:tadbirrah/features/home/data/models/recommended_recipe_model.dart';
import 'package:tadbirrah/features/home/data/repos/home_repo.dart';
import 'package:tadbirrah/features/home/data/services/recipe_recommendation_engine.dart';
import 'package:tadbirrah/features/kitchen/data/models/pantry_item_model.dart';
import 'package:tadbirrah/features/kitchen/data/repos/kitchen_repo.dart';
import 'package:tadbirrah/features/recipe_details/data/repos/recipe_details_repo.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final HomeRepo homeRepo;
  final KitchenRepo kitchenRepo;
  final HouseholdRepo householdRepo;
  final FavoritesRepo favoritesRepo;
  final RecipeDetailsRepo recipeDetailsRepo;
  final RecipeRecommendationEngine recommendationEngine;
  late final StreamSubscription<FavoriteChangeEvent> _favoritesSub;
  late final StreamSubscription<void> _pantrySub;
  late final StreamSubscription<HouseholdModel> _householdSub;
  late final StreamSubscription<String> _mealLoggedSub;
  final NotificationSchedulerService notificationScheduler;
  final LocalNotificationService localNotifications;

  HomeCubit({
    required this.homeRepo,
    required this.kitchenRepo,
    required this.householdRepo,
    required this.favoritesRepo,
    required this.recipeDetailsRepo,
    required this.recommendationEngine,
    required this.notificationScheduler,
    required this.localNotifications,
  }) : super(const HomeState()) {
    _favoritesSub = favoritesRepo.onFavoritesChanged.listen(_onFavoriteChanged);
    _pantrySub = kitchenRepo.onPantryChanged.listen((_) => _refreshPantry());
    _householdSub =
        householdRepo.onHouseholdChanged.listen(_onHouseholdChanged);
    _mealLoggedSub = recipeDetailsRepo.onMealLogged.listen(_onMealLogged);
  }

  void _onHouseholdChanged(HouseholdModel updatedHousehold) {
    if (isClosed) return;
    if (state.allRecipes.isEmpty) {
      emit(state.copyWith(
        household: updatedHousehold,
        activeBudget: updatedHousehold.dailyBudget,
      ));
      return;
    }

    final recommendations = recommendationEngine.recommend(
      allRecipes: state.allRecipes,
      household: updatedHousehold,
      pantryItems: state.pantryItems,
      recentMealLogRecipeIds: state.recentMealLogIds,
      budgetOverride: updatedHousehold.dailyBudget,
    );

    emit(state.copyWith(
      household: updatedHousehold,
      activeBudget: updatedHousehold.dailyBudget,
      recommendedRecipes: recommendations,
      currentOffset: 0,
    ));
    _syncNotifications(
      household: updatedHousehold,
      allRecipes: state.allRecipes,
      pantryItems: state.pantryItems,
      recentMealLogRecipeIds: state.recentMealLogIds,
    );
  }

  void _onMealLogged(String recipeId) {
    if (isClosed) return;
    final updatedMealIds = Set<String>.of(state.recentMealLogIds)
      ..add(recipeId);
    if (state.allRecipes.isEmpty) {
      emit(state.copyWith(recentMealLogIds: updatedMealIds));
      return;
    }

    final household = state.household ?? const HouseholdModel(id: '');
    final recommendations = recommendationEngine.recommend(
      allRecipes: state.allRecipes,
      household: household,
      pantryItems: state.pantryItems,
      recentMealLogRecipeIds: updatedMealIds,
      budgetOverride: state.activeBudget,
    );

    emit(state.copyWith(
      recentMealLogIds: updatedMealIds,
      recommendedRecipes: recommendations,
      currentOffset: 0,
    ));

    final cookedRecipe = state.allRecipes
        .where((r) => r.id == recipeId)
        .cast<RecipeModel?>()
        .firstOrNull;
    unawaited(() async {
      if (cookedRecipe != null) {
        await notificationScheduler.markRecipeCooked(cookedRecipe);
      }
      await notificationScheduler.syncAll(
        household: household,
        allRecipes: state.allRecipes,
        pantryItems: state.pantryItems,
        recentMealLogRecipeIds: updatedMealIds,
      );
    }());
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

        _syncNotifications(
          household: household,
          allRecipes: state.allRecipes,
          pantryItems: pantryItems,
          recentMealLogRecipeIds: state.recentMealLogIds,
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
    if (isClosed) return;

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

        _syncNotifications(
          household: household,
          allRecipes: allRecipes,
          pantryItems: pantryItems,
          recentMealLogRecipeIds: recentMealLogs,
          requestPermissionIfEnabled: true,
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

    final recipe = state.allRecipes
        .where((r) => r.id == recipeId)
        .cast<RecipeModel?>()
        .firstOrNull;

    final result = await favoritesRepo.toggleFavorite(
      recipeId: recipeId,
      isCurrentlyFavorite: isCurrentlyFav,
      recipe: recipe,
    );
    if (isClosed) return;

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

  /// بتعيد جدولة الإشعارات في الخلفية بدون ما تعطل الـ UI
  void _syncNotifications({
    required HouseholdModel household,
    required List<RecipeModel> allRecipes,
    required List<PantryItemModel> pantryItems,
    required Set<String> recentMealLogRecipeIds,
    bool requestPermissionIfEnabled = false,
  }) {
    if (allRecipes.isEmpty) return;
    // Run in a separate microtask to avoid blocking the UI so that we use unawaited()
    unawaited(() async {
      if (requestPermissionIfEnabled && household.notificationsEnabled) {
        await localNotifications.requestPermissions();
      }
      await notificationScheduler.syncAll(
        household: household,
        allRecipes: allRecipes,
        pantryItems: pantryItems,
        recentMealLogRecipeIds: recentMealLogRecipeIds,
      );
    }());
  }

  @override
  Future<void> close() {
    _favoritesSub.cancel();
    _pantrySub.cancel();
    _householdSub.cancel();
    _mealLoggedSub.cancel();
    return super.close();
  }
}
