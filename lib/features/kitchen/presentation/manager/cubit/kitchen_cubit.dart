import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:tadbirrah/core/functions/normalize_arabic.dart';
import 'package:tadbirrah/core/shared/household/data/models/ingredient_model.dart';
import 'package:tadbirrah/core/shared/household/data/repos/household_repo.dart';
import 'package:tadbirrah/features/kitchen/data/models/pantry_item_model.dart';
import 'package:tadbirrah/features/kitchen/data/repos/kitchen_repo.dart';

part 'kitchen_state.dart';

class KitchenCubit extends Cubit<KitchenState> {
  final KitchenRepo kitchenRepo;
  final HouseholdRepo householdRepo;
  Timer? _searchDebounce;

  KitchenCubit({
    required this.kitchenRepo,
    required this.householdRepo,
  }) : super(const KitchenState());

  Future<void> loadKitchenData() async {
    emit(state.copyWith(status: KitchenStatus.loading));

    final pantryFuture = kitchenRepo.getPantryItems();
    final catalogFuture = householdRepo.getAllIngredients();

    final pantryResult = await pantryFuture;
    final catalogResult = await catalogFuture;
    final catalog = catalogResult.getOrElse(() => state.catalogIngredients);

    pantryResult.fold(
      (error) => emit(
        state.copyWith(
          status: KitchenStatus.failure,
          catalogIngredients: catalog,
          errorMessage: error.errorMessage,
        ),
      ),
      (pantryItems) {
        emit(
          state.copyWith(
            status: KitchenStatus.success,
            pantryItems: pantryItems,
            catalogIngredients: catalog,
          ),
        );
      },
    );
  }

  void updateSearch(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!isClosed) {
        emit(state.copyWith(searchQuery: query));
      }
    });
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }

  void selectCategory(String category) {
    emit(state.copyWith(selectedCategory: category));
  }

  /// Smart Add / Merge: updates existing row if ingredient is already in pantry
  Future<bool> addOrMergeIngredient({
    required IngredientModel ingredient,
    required double quantity,
    required String unit,
    required String storageLocation,
    DateTime? expiryDate,
  }) async {
    emit(state.copyWith(isSubmitting: true));

    final existing = state.findExistingByIngredientId(ingredient.id);

    if (existing != null) {
      final merged = _mergeQuantities(
        oldQty: existing.quantity,
        oldUnit: existing.unit,
        addQty: quantity,
        addUnit: unit,
      );

      final result = await kitchenRepo.updatePantryItem(
        id: existing.id,
        quantity: merged.quantity,
        unit: merged.unit,
        storageLocation: storageLocation,
        expiryDate: expiryDate,
      );

      return result.fold(
        (error) {
          emit(state.copyWith(
            isSubmitting: false,
            errorMessage: error.errorMessage,
          ));
          return false;
        },
        (updatedItem) {
          final updatedList = state.pantryItems
              .map((item) => item.id == updatedItem.id ? updatedItem : item)
              .toList();
          emit(state.copyWith(
            isSubmitting: false,
            pantryItems: updatedList,
          ));
          return true;
        },
      );
    } else {
      final result = await kitchenRepo.addPantryItem(
        ingredientId: ingredient.id,
        quantity: quantity,
        unit: unit,
        storageLocation: storageLocation,
        expiryDate: expiryDate,
      );

      return result.fold(
        (error) {
          emit(state.copyWith(
            isSubmitting: false,
            errorMessage: error.errorMessage,
          ));
          return false;
        },
        (newItem) {
          emit(state.copyWith(
            isSubmitting: false,
            pantryItems: [newItem, ...state.pantryItems],
          ));
          return true;
        },
      );
    }
  }

  Future<void> incrementQuantity(PantryItemModel item) async {
    final step = _stepForUnit(item.unit);
    await _changeQuantity(item, item.quantity + step);
  }

  Future<void> decrementQuantity(PantryItemModel item) async {
    final step = _stepForUnit(item.unit);
    final newQty = item.quantity - step;
    if (newQty <= 0) {
      await deleteItem(item.id);
    } else {
      await _changeQuantity(item, newQty);
    }
  }

  Future<void> _changeQuantity(PantryItemModel item, double newQty) async {
    final result = await kitchenRepo.updatePantryItem(
      id: item.id,
      quantity: newQty,
    );

    result.fold(
      (error) => emit(state.copyWith(errorMessage: error.errorMessage)),
      (updatedItem) {
        final updatedList = state.pantryItems
            .map((e) => e.id == updatedItem.id ? updatedItem : e)
            .toList();
        emit(state.copyWith(pantryItems: updatedList));
      },
    );
  }

  Future<void> deleteItem(String id) async {
    final result = await kitchenRepo.deletePantryItem(id);

    result.fold(
      (error) => emit(state.copyWith(errorMessage: error.errorMessage)),
      (_) {
        final updatedList =
            state.pantryItems.where((item) => item.id != id).toList();
        final validCategory = state.selectedCategory == 'الكل' ||
            updatedList.any((e) => e.category == state.selectedCategory);
        emit(state.copyWith(
          pantryItems: updatedList,
          selectedCategory: validCategory ? state.selectedCategory : 'الكل',
        ));
      },
    );
  }

  /// Restores a recently deleted pantry item (used for Undo SnackBar)
  Future<void> restoreDeletedItem(PantryItemModel item) async {
    final ingredientId = item.ingredientId;
    if (ingredientId == null) return;

    final result = await kitchenRepo.addPantryItem(
      ingredientId: ingredientId,
      quantity: item.quantity,
      unit: item.unit,
      storageLocation: item.storageLocation,
      expiryDate: item.expiryDate,
    );

    result.fold(
      (error) => emit(state.copyWith(errorMessage: error.errorMessage)),
      (restoredItem) {
        emit(state.copyWith(pantryItems: [restoredItem, ...state.pantryItems]));
      },
    );
  }

  double _stepForUnit(String unit) {
    if (unit == 'جم') return 100;
    if (unit == 'قطعة' || unit == 'علبة' || unit == 'حزمة' || unit == 'باكو') {
      return 1;
    }
    return 0.5;
  }

  ({double quantity, String unit}) _mergeQuantities({
    required double oldQty,
    required String oldUnit,
    required double addQty,
    required String addUnit,
  }) {
    if (oldUnit == 'جم' && (addUnit == 'كيلو' || addUnit == 'كجم')) {
      return (quantity: (oldQty / 1000) + addQty, unit: addUnit);
    }
    if ((oldUnit == 'كيلو' || oldUnit == 'كجم') && addUnit == 'جم') {
      return (quantity: oldQty + (addQty / 1000), unit: oldUnit);
    }
    return (quantity: oldQty + addQty, unit: oldUnit);
  }
}
