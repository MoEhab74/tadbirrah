import 'package:tadbirrah/features/home/data/models/recipe_ingredient_model.dart';
import 'package:tadbirrah/features/kitchen/data/models/pantry_item_model.dart';

/// Represents a planned deduction for a single pantry item after cooking.
/// When [newQuantity] is `null`, the item was depleted and should be deleted.
class PantryDeductionPlanItem {
  final String pantryItemId;
  final double? newQuantity;

  const PantryDeductionPlanItem({
    required this.pantryItemId,
    required this.newQuantity,
  });

  bool get shouldDelete => newQuantity == null;
}

/// Converts [quantity] from [fromUnit] into [toUnit] for common Egyptian
/// metric kitchen units (`جم`/`جرام` <-> `كيلو`/`كجم`, `مل`/`مللي` <-> `لتر`).
/// Returns [quantity] unchanged if units already match or are incompatible.
double convertPantryQuantity(
  double quantity, {
  required String fromUnit,
  required String toUnit,
}) {
  final from = _canonicalUnit(fromUnit);
  final to = _canonicalUnit(toUnit);
  if (from == to) return quantity;

  if (from == 'g' && to == 'kg') return quantity / 1000.0;
  if (from == 'kg' && to == 'g') return quantity * 1000.0;
  if (from == 'ml' && to == 'l') return quantity / 1000.0;
  if (from == 'l' && to == 'ml') return quantity * 1000.0;

  return quantity;
}

/// Groups non-empty pantry items by their catalog `ingredientId`.
Map<String, List<PantryItemModel>> groupPantryByIngredientId(
  List<PantryItemModel> pantryItems,
) {
  final grouped = <String, List<PantryItemModel>>{};
  for (final item in pantryItems) {
    final id = item.ingredientId;
    if (id != null && id.isNotEmpty && item.quantity > 0) {
      grouped.putIfAbsent(id, () => []).add(item);
    }
  }
  return grouped;
}

/// Returns total available quantity of [ingredientId] converted into [targetUnit].
double availablePantryQuantity({
  required Map<String, List<PantryItemModel>> pantryByIngredient,
  required String ingredientId,
  required String targetUnit,
}) {
  final items = pantryByIngredient[ingredientId];
  if (items == null || items.isEmpty) return 0;

  double total = 0;
  for (final item in items) {
    total += convertPantryQuantity(
      item.quantity,
      fromUnit: item.unit,
      toUnit: targetUnit,
    );
  }
  return total;
}

/// Computes which pantry items should be reduced or removed after cooking
/// [recipeIngredients] for [servings] (scaled from [baseServings]).
/// Handles metric unit conversion (`جم`<->`كيلو`, `مل`<->`لتر`).
List<PantryDeductionPlanItem> computePantryDeductions({
  required List<PantryItemModel> pantryItems,
  required List<RecipeIngredientModel> recipeIngredients,
  required int baseServings,
  required int servings,
  double depletionThreshold = 0.05,
}) {
  final safeBase = baseServings > 0 ? baseServings : 4;
  final scaleFactor = servings / safeBase;
  if (scaleFactor <= 0 || pantryItems.isEmpty || recipeIngredients.isEmpty) {
    return const [];
  }

  final grouped = groupPantryByIngredientId(pantryItems);
  final remainingById = <String, double>{
    for (final item in pantryItems) item.id: item.quantity,
  };
  final touchedIds = <String>[];

  for (final recipeIng in recipeIngredients) {
    final matchingItems = grouped[recipeIng.ingredientId];
    if (matchingItems == null || matchingItems.isEmpty) continue;

    double neededInRecipeUnit = recipeIng.quantity * scaleFactor;
    if (neededInRecipeUnit <= 0) continue;

    for (final pantryItem in matchingItems) {
      if (neededInRecipeUnit <= 0) break;
      final currentQty = remainingById[pantryItem.id] ?? 0;
      if (currentQty <= 0) continue;

      final neededInPantryUnit = convertPantryQuantity(
        neededInRecipeUnit,
        fromUnit: recipeIng.unit,
        toUnit: pantryItem.unit,
      );

      if (!touchedIds.contains(pantryItem.id)) {
        touchedIds.add(pantryItem.id);
      }

      if (currentQty - neededInPantryUnit <= depletionThreshold) {
        final consumedInRecipeUnit = convertPantryQuantity(
          currentQty,
          fromUnit: pantryItem.unit,
          toUnit: recipeIng.unit,
        );
        neededInRecipeUnit -= consumedInRecipeUnit;
        remainingById[pantryItem.id] = 0;
      } else {
        final left = double.parse(
          (currentQty - neededInPantryUnit).toStringAsFixed(2),
        );
        remainingById[pantryItem.id] = left;
        neededInRecipeUnit = 0;
      }
    }
  }

  return touchedIds.map((id) {
    final left = remainingById[id] ?? 0;
    return PantryDeductionPlanItem(
      pantryItemId: id,
      newQuantity: left <= depletionThreshold ? null : left,
    );
  }).toList();
}

String _canonicalUnit(String unit) {
  final normalized = unit.trim().toLowerCase();
  if (normalized == 'جم' || normalized == 'جرام' || normalized == 'g') {
    return 'g';
  }
  if (normalized == 'كيلو' || normalized == 'كجم' || normalized == 'kg') {
    return 'kg';
  }
  if (normalized == 'مل' || normalized == 'مللي' || normalized == 'ml') {
    return 'ml';
  }
  if (normalized == 'لتر' || normalized == 'l') {
    return 'l';
  }
  return normalized;
}
