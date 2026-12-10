import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:tadbirrah/core/cache/cache_helper.dart';
import 'package:tadbirrah/core/errors/errors/error_model.dart';
import 'package:tadbirrah/features/shopping_list/data/models/shopping_item_model.dart';
import 'package:tadbirrah/features/shopping_list/data/repos/shopping_repo.dart';

class ShoppingRepoImpl implements ShoppingRepo {
  static const storageKey = 'shopping_list_items';

  final ValueNotifier<int> _itemsCount = ValueNotifier<int>(0);

  ShoppingRepoImpl() {
    _itemsCount.value = _readLocal().length;
  }

  @override
  ValueListenable<int> get itemsCountNotifier => _itemsCount;

  List<ShoppingItemModel> _readLocal() {
    final raw = CacheHelper.getString(key: storageKey);
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => ShoppingItemModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveLocal(List<ShoppingItemModel> items) async {
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await CacheHelper.saveData(key: storageKey, value: encoded);
    _itemsCount.value = items.length;
  }

  @override
  Future<Either<ErrorModel, List<ShoppingItemModel>>> getItems() async {
    try {
      return Right(_readLocal());
    } catch (_) {
      return const Left(
        ErrorModel(errorMessage: 'تعذر تحميل قائمة المشتريات.'),
      );
    }
  }

  @override
  Future<Either<ErrorModel, List<ShoppingItemModel>>> addOrMergeItems(
    List<ShoppingItemModel> newItems,
  ) async {
    try {
      final current = _readLocal();

      // Smart merge: if the ingredient already exists, sum its quantity & cost.
      for (final incoming in newItems) {
        final index = current.indexWhere(
          (item) => item.ingredientId == incoming.ingredientId,
        );

        if (index == -1) {
          current.add(incoming);
        } else {
          final existing = current[index];
          current[index] = existing.copyWith(
            quantity: existing.quantity + incoming.quantity,
            estimatedCostEgp:
                existing.estimatedCostEgp + incoming.estimatedCostEgp,
            isChecked: false,
          );
        }
      }

      await _saveLocal(current);
      return Right(current);
    } catch (_) {
      return const Left(
        ErrorModel(errorMessage: 'تعذر إضافة النواقص لقائمة المشتريات.'),
      );
    }
  }

  @override
  Future<Either<ErrorModel, List<ShoppingItemModel>>> toggleItemChecked(
    String ingredientId,
  ) async {
    try {
      final current = _readLocal();
      final updated = current.map((item) {
        if (item.ingredientId == ingredientId) {
          return item.copyWith(isChecked: !item.isChecked);
        }
        return item;
      }).toList();

      await _saveLocal(updated);
      return Right(updated);
    } catch (_) {
      return const Left(
        ErrorModel(errorMessage: 'تعذر تحديث حالة الصنف.'),
      );
    }
  }

  @override
  Future<Either<ErrorModel, List<ShoppingItemModel>>> removeItems(
    Set<String> ingredientIds,
  ) async {
    try {
      final current = _readLocal();
      final remaining = current
          .where((item) => !ingredientIds.contains(item.ingredientId))
          .toList();

      await _saveLocal(remaining);
      return Right(remaining);
    } catch (_) {
      return const Left(
        ErrorModel(errorMessage: 'تعذر حذف الأصناف من قائمة المشتريات.'),
      );
    }
  }

  @override
  Future<void> clearAll() async {
    await CacheHelper.removeData(key: storageKey);
    _itemsCount.value = 0;
  }
}
