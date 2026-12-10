import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:tadbirrah/core/errors/errors/error_model.dart';
import 'package:tadbirrah/features/shopping_list/data/models/shopping_item_model.dart';

abstract class ShoppingRepo {
  ValueListenable<int> get itemsCountNotifier;

  Future<Either<ErrorModel, List<ShoppingItemModel>>> getItems();

  Future<Either<ErrorModel, List<ShoppingItemModel>>> addOrMergeItems(
    List<ShoppingItemModel> newItems,
  );

  Future<Either<ErrorModel, List<ShoppingItemModel>>> toggleItemChecked(
    String ingredientId,
  );

  Future<Either<ErrorModel, List<ShoppingItemModel>>> removeItems(
    Set<String> ingredientIds,
  );

  Future<void> clearAll();
}
