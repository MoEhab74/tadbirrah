part of 'kitchen_cubit.dart';

enum KitchenStatus { initial, loading, success, failure }

class KitchenState {
  final KitchenStatus status;
  final bool isSubmitting;
  final List<PantryItemModel> pantryItems;
  final List<IngredientModel> catalogIngredients;
  final String searchQuery;
  final String selectedCategory;
  final String? errorMessage;

  const KitchenState({
    this.status = KitchenStatus.initial,
    this.isSubmitting = false,
    this.pantryItems = const [],
    this.catalogIngredients = const [],
    this.searchQuery = '',
    this.selectedCategory = 'الكل',
    this.errorMessage,
  });

  /// 1) Filtered list based on selected category & search query
  List<PantryItemModel> get filteredItems {
    final query = normalizeArabic(searchQuery);
    return pantryItems.where((item) {
      final matchesCategory =
          selectedCategory == 'الكل' || item.category == selectedCategory;
      final matchesSearch = query.isEmpty ||
          normalizeArabic(item.displayName).contains(query) ||
          normalizeArabic(item.category).contains(query) ||
          normalizeArabic(item.storageLocation).contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  /// 2) Counts for category filter chips
  Map<String, int> get categoryCounts {
    final counts = <String, int>{'الكل': pantryItems.length};
    for (final item in pantryItems) {
      counts[item.category] = (counts[item.category] ?? 0) + 1;
    }
    return counts;
  }

  /// Helper for Smart Merge preview in Bottom Sheet
  PantryItemModel? findExistingByIngredientId(String ingredientId) {
    for (final item in pantryItems) {
      if (item.ingredientId == ingredientId) return item;
    }
    return null;
  }

  KitchenState copyWith({
    KitchenStatus? status,
    bool? isSubmitting,
    List<PantryItemModel>? pantryItems,
    List<IngredientModel>? catalogIngredients,
    String? searchQuery,
    String? selectedCategory,
    String? errorMessage,
  }) {
    return KitchenState(
      status: status ?? this.status,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      pantryItems: pantryItems ?? this.pantryItems,
      catalogIngredients: catalogIngredients ?? this.catalogIngredients,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      errorMessage: errorMessage,
    );
  }
}
