import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tadbirrah/core/functions/pantry_unit_converter.dart';
import 'package:tadbirrah/core/shared/household/data/repos/household_repo.dart';
import 'package:tadbirrah/features/favorites/data/repos/favorites_repo.dart';
import 'package:tadbirrah/features/home/data/models/recipe_ingredient_model.dart';
import 'package:tadbirrah/features/home/data/models/recipe_model.dart';
import 'package:tadbirrah/features/kitchen/data/models/pantry_item_model.dart';
import 'package:tadbirrah/features/kitchen/data/repos/kitchen_repo.dart';
import 'package:tadbirrah/features/recipe_details/data/models/cooking_note_model.dart';
import 'package:tadbirrah/features/recipe_details/data/repos/recipe_details_repo.dart';
import 'package:tadbirrah/features/shopping_list/data/repos/shopping_repo.dart';

part 'recipe_details_state.dart';

class RecipeDetailsCubit extends Cubit<RecipeDetailsState> {
  final RecipeDetailsRepo recipeDetailsRepo;
  final HouseholdRepo householdRepo;
  final KitchenRepo kitchenRepo;
  final FavoritesRepo favoritesRepo;
  final ShoppingRepo shoppingRepo;

  RecipeDetailsCubit({
    required this.recipeDetailsRepo,
    required this.householdRepo,
    required this.kitchenRepo,
    required this.favoritesRepo,
    required this.shoppingRepo,
  }) : super(const RecipeDetailsState());

  Future<void> loadRecipe(
    RecipeModel recipe, {
    bool preserveServings = false,
  }) async {
    emit(state.copyWith(
      recipe: recipe,
      servings: preserveServings
          ? state.servings
          : (recipe.baseServings > 0 ? recipe.baseServings : 4),
      isLoading: true,
      clearError: true,
      clearFeedback: true,
    ));

    final householdFuture = householdRepo.getHousehold();
    final pantryFuture = kitchenRepo.getPantryItems();
    final favoritesFuture = favoritesRepo.getFavoriteRecipeIds();
    final notesFuture = recipeDetailsRepo.getCookingNotes(recipe.id);
    final cookedTodayFuture = recipeDetailsRepo.isCookedToday(recipe.id);
    final shoppingFuture = shoppingRepo.getItems();

    final householdRes = await householdFuture;
    final pantryRes = await pantryFuture;
    final favoritesRes = await favoritesFuture;
    final notesRes = await notesFuture;
    final cookedTodayRes = await cookedTodayFuture;
    final shoppingRes = await shoppingFuture;

    if (isClosed) return;

    int initialServings = state.servings;
    if (!preserveServings) {
      householdRes.fold(
        (_) {},
        (household) {
          if (household.familySize > 0) {
            initialServings = household.familySize.clamp(1, 12);
          }
        },
      );
    }

    Map<String, List<PantryItemModel>> pantryByIngredient = const {};
    pantryRes.fold(
      (_) {},
      (items) {
        pantryByIngredient = groupPantryByIngredientId(items);
      },
    );

    bool isFav = false;
    favoritesRes.fold(
      (_) {},
      (favIds) => isFav = favIds.contains(recipe.id),
    );

    List<CookingNoteModel> notes = const [];
    notesRes.fold(
      (_) {},
      (list) => notes = list,
    );

    bool cookedToday = false;
    cookedTodayRes.fold(
      (_) {},
      (logged) => cookedToday = logged,
    );

    final Set<String> shoppingIds = {};
    shoppingRes.fold(
      (_) {},
      (items) {
        for (final item in items) {
          shoppingIds.add(item.ingredientId);
        }
      },
    );

    emit(state.copyWith(
      servings: initialServings,
      pantryByIngredient: pantryByIngredient,
      shoppingItemIds: shoppingIds,
      isFavorite: isFav,
      notes: notes,
      isCookedToday: cookedToday,
      isLoading: false,
    ));
  }

  /// Temporary per-recipe servings change (does not modify household profile).
  void changeServings(int delta) {
    final next = (state.servings + delta).clamp(1, 12);
    if (next == state.servings) return;
    emit(state.copyWith(
      servings: next,
      clearFeedback: true,
      clearError: true,
    ));
  }

  Future<void> toggleFavorite() async {
    final recipe = state.recipe;
    if (recipe == null) return;

    final previous = state.isFavorite;
    emit(state.copyWith(
      isFavorite: !previous,
      clearError: true,
      clearFeedback: true,
    ));

    final result = await favoritesRepo.toggleFavorite(
      recipeId: recipe.id,
      isCurrentlyFavorite: previous,
      recipe: recipe,
    );

    if (isClosed) return;

    result.fold(
      (err) => emit(state.copyWith(
        isFavorite: previous,
        errorMessage: err.errorMessage,
      )),
      (_) {},
    );
  }

  Future<void> addNote(String content) async {
    final recipe = state.recipe;
    final trimmed = content.trim();
    if (recipe == null || trimmed.isEmpty) return;

    emit(state.copyWith(
      isSavingNote: true,
      clearError: true,
      clearFeedback: true,
    ));

    final result = await recipeDetailsRepo.addCookingNote(
      recipeId: recipe.id,
      content: trimmed,
    );

    if (isClosed) return;

    result.fold(
      (err) => emit(state.copyWith(
        isSavingNote: false,
        errorMessage: err.errorMessage,
      )),
      (newNote) => emit(state.copyWith(
        isSavingNote: false,
        notes: [newNote, ...state.notes],
      )),
    );
  }

  Future<void> deleteNote(String noteId) async {
    final previousNotes = state.notes;
    emit(state.copyWith(
      notes: previousNotes.where((n) => n.id != noteId).toList(),
      clearError: true,
      clearFeedback: true,
    ));

    final result = await recipeDetailsRepo.deleteCookingNote(noteId);
    if (isClosed) return;

    result.fold(
      (err) => emit(state.copyWith(
        notes: previousNotes,
        errorMessage: err.errorMessage,
      )),
      (_) {},
    );
  }

  bool get hasPantryIngredientsForRecipe {
    final recipe = state.recipe;
    if (recipe == null) return false;
    return recipe.ingredients.any(
      (ing) =>
          (state.pantryByIngredient[ing.ingredientId] ?? const []).isNotEmpty,
    );
  }

  Future<bool> markCookedToday({required String successMessage}) async {
    final recipe = state.recipe;
    if (recipe == null || state.isLoggingMeal || state.isCookedToday) {
      return false;
    }

    emit(state.copyWith(
      isLoggingMeal: true,
      clearError: true,
      clearFeedback: true,
    ));

    final result = await recipeDetailsRepo.logMealCookedToday(recipe.id);
    if (isClosed) return false;

    return result.fold(
      (err) {
        emit(state.copyWith(
          isLoggingMeal: false,
          errorMessage: err.errorMessage,
        ));
        return false;
      },
      (_) {
        emit(state.copyWith(
          isLoggingMeal: false,
          isCookedToday: true,
          feedbackMessage: successMessage,
        ));
        return true;
      },
    );
  }

  /// Deducts scaled recipe ingredients from the pantry and refreshes the
  /// displayed availability state on the details screen.
  Future<int> deductUsedIngredientsFromPantry() async {
    final recipe = state.recipe;
    if (recipe == null) return 0;

    final deductRes = await kitchenRepo.deductRecipeIngredients(
      recipe: recipe,
      servings: state.servings,
    );
    if (isClosed) return 0;

    final deductedCount = deductRes.fold((_) => 0, (count) => count);
    if (deductedCount > 0) {
      final pantryRes = await kitchenRepo.getPantryItems();
      if (isClosed) return deductedCount;
      pantryRes.fold(
        (_) {},
        (items) => emit(state.copyWith(
          pantryByIngredient: groupPantryByIngredientId(items),
        )),
      );
    }
    return deductedCount;
  }
}
