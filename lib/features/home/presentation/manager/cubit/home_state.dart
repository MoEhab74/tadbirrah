part of 'home_cubit.dart';

enum HomeStatus { initial, loading, success, failure }

class HomeState {
  final HomeStatus status;
  final HouseholdModel? household;
  final List<RecipeModel> allRecipes;
  final List<RecommendedRecipeModel> recommendedRecipes;
  final List<PantryItemModel> pantryItems;
  final Set<String> favoriteRecipeIds;
  final Set<String> recentMealLogIds;
  final int currentOffset;
  final double? activeBudget;
  final String? errorMessage;

  const HomeState({
    this.status = HomeStatus.initial,
    this.household,
    this.allRecipes = const [],
    this.recommendedRecipes = const [],
    this.pantryItems = const [],
    this.favoriteRecipeIds = const {},
    this.recentMealLogIds = const {},
    this.currentOffset = 0,
    this.activeBudget,
    this.errorMessage,
  });

  int get effectiveBudget =>
      (activeBudget ?? household?.dailyBudget ?? 150).round();

  int get familySize => household?.familySize ?? 4;

  String get familyName => household?.name ?? 'بيتنا';

  /// Current batch of up to 3 suggestions shown in the carousel
  List<RecommendedRecipeModel> get visibleSuggestions {
    if (recommendedRecipes.isEmpty) return const [];
    final total = recommendedRecipes.length;
    final count = total < 3 ? total : 3;
    return List.generate(
      count,
      (i) => recommendedRecipes[(currentOffset + i) % total],
    );
  }

  /// First 4 pantry items formatted for the "مطبخك فيه إيه؟" card
  List<String> get previewPantryLabels {
    return pantryItems
        .take(4)
        .map((item) => '${item.displayName} (${item.formattedQuantity})')
        .toList();
  }

  HomeState copyWith({
    HomeStatus? status,
    HouseholdModel? household,
    List<RecipeModel>? allRecipes,
    List<RecommendedRecipeModel>? recommendedRecipes,
    List<PantryItemModel>? pantryItems,
    Set<String>? favoriteRecipeIds,
    Set<String>? recentMealLogIds,
    int? currentOffset,
    double? activeBudget,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      household: household ?? this.household,
      allRecipes: allRecipes ?? this.allRecipes,
      recommendedRecipes: recommendedRecipes ?? this.recommendedRecipes,
      pantryItems: pantryItems ?? this.pantryItems,
      favoriteRecipeIds: favoriteRecipeIds ?? this.favoriteRecipeIds,
      recentMealLogIds: recentMealLogIds ?? this.recentMealLogIds,
      currentOffset: currentOffset ?? this.currentOffset,
      activeBudget: activeBudget ?? this.activeBudget,
      errorMessage: errorMessage,
    );
  }
}
