part of 'household_setup_cubit.dart';

enum HouseholdSetupStatus { initial, loading, success, failure }

class HouseholdSetupState {
  final String familyName;
  final int familySize;
  final int? selectedBudget;
  final Set<String> selectedCategories;
  final Set<String> dislikedIngredientIds;
  final List<IngredientModel> previewDislikedIngredients;
  final bool isLoadingIngredients;
  final HouseholdSetupStatus status;
  final String? errorMessage;

  const HouseholdSetupState({
    this.familyName = '',
    this.familySize = 4,
    this.selectedBudget,
    this.selectedCategories = const {},
    this.dislikedIngredientIds = const {},
    this.previewDislikedIngredients = const [],
    this.isLoadingIngredients = false,
    this.status = HouseholdSetupStatus.initial,
    this.errorMessage,
  });

  int get completedSteps {
    int steps = 0;
    if (familyName.trim().isNotEmpty && familySize > 0) steps++;
    if (selectedBudget != null) steps++;
    if (selectedCategories.isNotEmpty) steps++;
    return steps;
  }

  bool get isFormComplete => completedSteps == 3;

  HouseholdSetupState copyWith({
    String? familyName,
    int? familySize,
    int? selectedBudget,
    Set<String>? selectedCategories,
    Set<String>? dislikedIngredientIds,
    List<IngredientModel>? previewDislikedIngredients,
    bool? isLoadingIngredients,
    HouseholdSetupStatus? status,
    String? errorMessage,
  }) {
    return HouseholdSetupState(
      familyName: familyName ?? this.familyName,
      familySize: familySize ?? this.familySize,
      selectedBudget: selectedBudget ?? this.selectedBudget,
      selectedCategories: selectedCategories ?? this.selectedCategories,
      dislikedIngredientIds:
          dislikedIngredientIds ?? this.dislikedIngredientIds,
      previewDislikedIngredients:
          previewDislikedIngredients ?? this.previewDislikedIngredients,
      isLoadingIngredients: isLoadingIngredients ?? this.isLoadingIngredients,
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }
}
