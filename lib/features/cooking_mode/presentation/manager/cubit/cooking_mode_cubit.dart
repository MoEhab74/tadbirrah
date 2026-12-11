import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tadbirrah/core/functions/pantry_unit_converter.dart';
import 'package:tadbirrah/features/home/data/models/recipe_model.dart';
import 'package:tadbirrah/features/kitchen/data/repos/kitchen_repo.dart';
import 'package:tadbirrah/features/recipe_details/data/repos/recipe_details_repo.dart';

part 'cooking_mode_state.dart';

class CookingModeCubit extends Cubit<CookingModeState> {
  final RecipeDetailsRepo recipeDetailsRepo;
  final KitchenRepo kitchenRepo;
  Timer? _timer;

  CookingModeCubit({
    required this.recipeDetailsRepo,
    required this.kitchenRepo,
  }) : super(const CookingModeState());

  void startCooking({
    required RecipeModel recipe,
    required int servings,
  }) {
    _stopTimer();
    final firstSeconds = _extractSecondsForStep(recipe, 0);
    emit(CookingModeState(
      recipe: recipe,
      servings: servings,
      currentStepIndex: 0,
      stepTotalSeconds: firstSeconds,
      remainingSeconds: firstSeconds,
    ));
    unawaited(_loadLatestNote(recipe.id));
  }

  Future<void> _loadLatestNote(String recipeId) async {
    final res = await recipeDetailsRepo.getCookingNotes(recipeId);
    if (isClosed) return;
    res.fold(
      (_) {},
      (notes) {
        if (notes.isNotEmpty) {
          emit(state.copyWith(latestNote: notes.first.content));
        }
      },
    );
  }

  void goToStep(int index) {
    final recipe = state.recipe;
    if (recipe == null || index < 0 || index >= state.totalSteps) return;

    _stopTimer();
    final stepSeconds = _extractSecondsForStep(recipe, index);
    emit(state.copyWith(
      currentStepIndex: index,
      stepTotalSeconds: stepSeconds,
      remainingSeconds: stepSeconds,
      isTimerRunning: false,
      clearFeedback: true,
      clearError: true,
    ));
  }

  void nextStep() {
    if (!state.isLastStep) {
      goToStep(state.currentStepIndex + 1);
    }
  }

  void previousStep() {
    if (!state.isFirstStep) {
      goToStep(state.currentStepIndex - 1);
    }
  }

  void toggleTimer({required String timerFinishedMessage}) {
    if (state.isTimerRunning) {
      _stopTimer();
      emit(state.copyWith(isTimerRunning: false));
      return;
    }

    // If timer already reached 0, reset it before starting again.
    if (state.remainingSeconds <= 0) {
      emit(state.copyWith(remainingSeconds: state.stepTotalSeconds));
    }

    emit(state.copyWith(isTimerRunning: true, clearFeedback: true));

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (isClosed) {
        _stopTimer();
        return;
      }
      if (state.remainingSeconds > 1) {
        emit(state.copyWith(remainingSeconds: state.remainingSeconds - 1));
      } else {
        _stopTimer();
        emit(state.copyWith(
          remainingSeconds: 0,
          isTimerRunning: false,
          feedbackMessage: timerFinishedMessage,
        ));
      }
    });
  }

  void resetTimer() {
    _stopTimer();
    emit(state.copyWith(
      remainingSeconds: state.stepTotalSeconds,
      isTimerRunning: false,
      clearFeedback: true,
    ));
  }

  /// Logs today's meal in Supabase (if not already logged today) and marks complete.
  Future<void> finishCooking({required String successMessage}) async {
    final recipe = state.recipe;
    if (recipe == null || state.isCompleting) return;

    _stopTimer();
    emit(state.copyWith(
      isTimerRunning: false,
      isCompleting: true,
      clearError: true,
      clearFeedback: true,
    ));

    final alreadyLoggedRes = await recipeDetailsRepo.isCookedToday(recipe.id);
    if (isClosed) return;

    final alreadyLogged = alreadyLoggedRes.fold((_) => false, (v) => v);
    if (alreadyLogged) {
      emit(state.copyWith(
        isCompleting: false,
        isCompleted: true,
        feedbackMessage: successMessage,
      ));
      return;
    }

    final logRes = await recipeDetailsRepo.logMealCookedToday(recipe.id);
    if (isClosed) return;

    logRes.fold(
      (err) => emit(state.copyWith(
        isCompleting: false,
        errorMessage: err.errorMessage,
      )),
      (_) => emit(state.copyWith(
        isCompleting: false,
        isCompleted: true,
        feedbackMessage: successMessage,
      )),
    );
  }

  /// Checks whether any ingredient of the current recipe exists in the pantry.
  Future<bool> hasPantryIngredientsForRecipe() async {
    final recipe = state.recipe;
    if (recipe == null) return false;
    final pantryRes = await kitchenRepo.getPantryItems();
    return pantryRes.fold(
      (_) => false,
      (items) => computePantryDeductions(
        pantryItems: items,
        recipeIngredients: recipe.ingredients,
        baseServings: recipe.baseServings,
        servings: state.servings,
      ).isNotEmpty,
    );
  }

  /// Deducts scaled recipe ingredients from the user's pantry.
  Future<int> deductUsedIngredientsFromPantry() async {
    final recipe = state.recipe;
    if (recipe == null) return 0;
    final res = await kitchenRepo.deductRecipeIngredients(
      recipe: recipe,
      servings: state.servings,
    );
    return res.fold((_) => 0, (count) => count);
  }

  /// Saves a quick personal note for this recipe after finishing cooking.
  Future<bool> saveQuickNote(String content) async {
    final recipe = state.recipe;
    final trimmed = content.trim();
    if (recipe == null || trimmed.isEmpty) return false;
    final res = await recipeDetailsRepo.addCookingNote(
      recipeId: recipe.id,
      content: trimmed,
    );
    return res.fold((_) => false, (_) => true);
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  /// Smartly extracts duration in seconds from the Arabic step text
  /// (e.g. "25 دقيقة" -> 25 min, "نص ساعة" -> 30 min, "ربع ساعة" -> 15 min).
  int _extractSecondsForStep(RecipeModel recipe, int index) {
    if (index < 0 || index >= recipe.steps.length) return 300;
    final text = recipe.steps[index];

    final numMatch = RegExp(r'(\d+)\s*(دقيق|دقايق|دقائق)').firstMatch(text);
    if (numMatch != null) {
      final mins = int.tryParse(numMatch.group(1) ?? '');
      if (mins != null && mins > 0) return mins * 60;
    }

    if (text.contains('ساعة وربع')) return 75 * 60;
    if (text.contains('نص ساعة')) return 30 * 60;
    if (text.contains('ربع ساعة')) return 15 * 60;
    if (text.contains('دقيقتين')) return 2 * 60;
    if (text.contains('دقيقة واحدة')) return 60;

    final avg = recipe.steps.isNotEmpty
        ? (recipe.totalTimeMin / recipe.steps.length).round().clamp(3, 10)
        : 5;
    return avg * 60;
  }

  @override
  Future<void> close() {
    _stopTimer();
    return super.close();
  }
}
