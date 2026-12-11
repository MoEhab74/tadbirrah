part of 'favorites_cubit.dart';

enum FavoritesStatus { initial, loading, success, failure }

class FavoritesState {
  final FavoritesStatus status;
  final HouseholdModel? household;
  final List<RecommendedRecipeModel> favorites;
  final Set<String> recipeIdsWithNotes;
  final String selectedCategory;
  final String? errorMessage;

  const FavoritesState({
    this.status = FavoritesStatus.initial,
    this.household,
    this.favorites = const [],
    this.recipeIdsWithNotes = const {},
    this.selectedCategory = 'الكل',
    this.errorMessage,
  });

  String get familyName => household?.name ?? 'بيتنا';

  int get totalCount => favorites.length;

  /// Number of favorited recipes whose required ingredients are all in pantry
  int get readyToCookCount =>
      favorites.where((item) => item.isReadyFromPantry).length;

  /// Percentage of favorited recipes ready to cook right now
  int get readinessPercent => favorites.isEmpty
      ? 0
      : ((readyToCookCount / favorites.length) * 100).round();

  /// Category filter chips with counts (only categories present in favorites)
  Map<String, int> get categoryCounts {
    final counts = <String, int>{'الكل': favorites.length};
    for (final item in favorites) {
      final category = item.recipe.category;
      if (category.isNotEmpty) {
        counts[category] = (counts[category] ?? 0) + 1;
      }
    }
    return counts;
  }

  /// Favorites filtered by the active category chip
  List<RecommendedRecipeModel> get filteredFavorites {
    if (selectedCategory == 'الكل') return favorites;
    return favorites
        .where((item) => item.recipe.category == selectedCategory)
        .toList();
  }

  // Factory constructor for creating a new FavoritesState instance with updated values
  FavoritesState copyWith({
    FavoritesStatus? status,
    HouseholdModel? household,
    List<RecommendedRecipeModel>? favorites,
    Set<String>? recipeIdsWithNotes,
    String? selectedCategory,
    String? errorMessage,
  }) {
    return FavoritesState(
      status: status ?? this.status,
      household: household ?? this.household,
      favorites: favorites ?? this.favorites,
      recipeIdsWithNotes: recipeIdsWithNotes ?? this.recipeIdsWithNotes,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      errorMessage: errorMessage,
    );
  }
}
