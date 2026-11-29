import 'package:bloc/bloc.dart';
import 'package:tadbirrah/core/services/household_setup_service.dart';
import 'package:tadbirrah/features/household_setup/data/models/ingredient_model.dart';
import 'package:tadbirrah/features/household_setup/data/repos/household_repo.dart';

part 'household_setup_state.dart';

class HouseholdSetupCubit extends Cubit<HouseholdSetupState> {
  final HouseholdSetupService householdSetupService;
  final HouseholdRepo householdRepo;

  HouseholdSetupCubit({
    required this.householdSetupService,
    required this.householdRepo,
  }) : super(const HouseholdSetupState());

  Future<void> loadIngredients({int previewLimit = 5}) async {
    if (state.allIngredients.isNotEmpty) return;
    emit(state.copyWith(isLoadingIngredients: true));
    final result = await householdRepo.getAllIngredients();
    result.fold(
      (error) => emit(state.copyWith(isLoadingIngredients: false)),
      (ingredients) {
        final shuffled = List<IngredientModel>.of(ingredients)..shuffle();
        emit(state.copyWith(
          allIngredients: ingredients,
          previewDislikedIngredients: shuffled.take(previewLimit).toList(),
          isLoadingIngredients: false,
        ));
      },
    );
  }

  void updateFamilyName(String name) {
    if (state.familyName == name) return;
    emit(state.copyWith(
      familyName: name,
      status: HouseholdSetupStatus.initial,
    ));
  }

  void incrementFamilySize() {
    emit(state.copyWith(
      familySize: state.familySize + 1,
      status: HouseholdSetupStatus.initial,
    ));
  }

  void decrementFamilySize() {
    if (state.familySize <= 1) return;
    emit(state.copyWith(
      familySize: state.familySize - 1,
      status: HouseholdSetupStatus.initial,
    ));
  }

  void selectBudget(int budget) {
    if (state.selectedBudget == budget) return;
    emit(state.copyWith(
      selectedBudget: budget,
      status: HouseholdSetupStatus.initial,
    ));
  }

  void toggleCategory(String categoryKey) {
    final updated = Set<String>.of(state.selectedCategories);
    if (!updated.remove(categoryKey)) {
      updated.add(categoryKey);
    }
    emit(state.copyWith(
      selectedCategories: updated,
      status: HouseholdSetupStatus.initial,
    ));
  }

  void toggleDislikedIngredient(String ingredientId) {
    final updated = Set<String>.of(state.dislikedIngredientIds);
    if (!updated.remove(ingredientId)) {
      updated.add(ingredientId);
    }
    emit(state.copyWith(
      dislikedIngredientIds: updated,
      status: HouseholdSetupStatus.initial,
    ));
  }

  Future<void> completeHouseholdSetup() async {
    if (!state.isFormComplete) {
      emit(state.copyWith(
        status: HouseholdSetupStatus.failure,
        errorMessage: 'يرجى إكمال بيانات البيت والميزانية والأكلات المفضلة أولاً.',
      ));
      return;
    }

    emit(state.copyWith(status: HouseholdSetupStatus.loading));
    final result = await householdRepo.saveHouseholdSetup(
      name: state.familyName.trim(),
      familySize: state.familySize,
      dailyBudget: state.selectedBudget!.toDouble(),
      preferredCategories: state.selectedCategories.toList(),
      dislikedIngredientIds: state.dislikedIngredientIds.toList(),
    );
    await result.fold(
      (error) async {
        emit(state.copyWith(
          status: HouseholdSetupStatus.failure,
          errorMessage: error.errorMessage,
        ));
      },
      (_) async {
        await householdSetupService.setHouseholdSetupScreenSeen();
        emit(state.copyWith(status: HouseholdSetupStatus.success));
      },
    );
  }
}
