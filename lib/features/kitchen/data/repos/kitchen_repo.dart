import 'package:dartz/dartz.dart';
import 'package:tadbirrah/core/errors/errors/error_model.dart';
import 'package:tadbirrah/features/kitchen/data/models/pantry_item_model.dart';

abstract class KitchenRepo {
  Stream<void> get onPantryChanged;

  Future<Either<ErrorModel, List<PantryItemModel>>> getPantryItems();

  Future<Either<ErrorModel, PantryItemModel>> addPantryItem({
    required String ingredientId,
    required double quantity,
    required String unit,
    required String storageLocation,
    DateTime? expiryDate,
  });

  Future<Either<ErrorModel, PantryItemModel>> updatePantryItem({
    required String id,
    required double quantity,
    String? unit,
    String? storageLocation,
    DateTime? expiryDate,
  });

  Future<Either<ErrorModel, void>> deletePantryItem(String id);

  /// Returns a map of `recipeId -> Set of required ingredientIds`.
  Future<Either<ErrorModel, Map<String, Set<String>>>>
      getRecipeRequiredIngredients();
}
