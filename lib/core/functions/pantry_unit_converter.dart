import 'package:tadbirrah/features/kitchen/data/models/pantry_item_model.dart';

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
