import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tadbirrah/features/kitchen/data/repos/kitchen_repo.dart';
import 'package:tadbirrah/features/shopping_list/data/models/shopping_item_model.dart';
import 'package:tadbirrah/features/shopping_list/data/repos/shopping_repo.dart';

part 'shopping_state.dart';

class ShoppingCubit extends Cubit<ShoppingState> {
  final ShoppingRepo shoppingRepo;
  final KitchenRepo kitchenRepo;

  ShoppingCubit({
    required this.shoppingRepo,
    required this.kitchenRepo,
  }) : super(const ShoppingState());

  Future<void> loadItems() async {
    final result = await shoppingRepo.getItems();
    if (isClosed) return;

    result.fold(
      (err) => emit(state.copyWith(errorMessage: err.errorMessage)),
      (items) => emit(state.copyWith(items: items, clearError: true)),
    );
  }

  Future<void> toggleItem(String ingredientId) async {
    final result = await shoppingRepo.toggleItemChecked(ingredientId);
    if (isClosed) return;

    result.fold(
      (err) => emit(state.copyWith(errorMessage: err.errorMessage)),
      (items) => emit(
        state.copyWith(
          items: items,
          clearError: true,
          clearFeedback: true,
        ),
      ),
    );
  }

  Future<void> removeItem(String ingredientId) async {
    final result = await shoppingRepo.removeItems({ingredientId});
    if (isClosed) return;

    result.fold(
      (err) => emit(state.copyWith(errorMessage: err.errorMessage)),
      (items) => emit(
        state.copyWith(
          items: items,
          clearError: true,
          clearFeedback: true,
        ),
      ),
    );
  }

  Future<void> moveCheckedToPantry({
    required String emptySelectionMessage,
    required String Function(int count) successMessageBuilder,
  }) async {
    final checkedItems = state.items.where((i) => i.isChecked).toList();
    if (checkedItems.isEmpty) {
      emit(state.copyWith(
        errorMessage: emptySelectionMessage,
        clearFeedback: true,
      ));
      return;
    }

    emit(state.copyWith(
      isMovingToPantry: true,
      clearError: true,
      clearFeedback: true,
    ));

    final Set<String> movedIds = {};
    for (final item in checkedItems) {
      final res = await kitchenRepo.addPantryItem(
        ingredientId: item.ingredientId,
        quantity: item.quantity,
        unit: item.unit,
        storageLocation: _defaultStorageLocation(item.category),
      );
      res.fold((_) {}, (_) => movedIds.add(item.ingredientId));
    }

    if (isClosed) return;

    if (movedIds.isEmpty) {
      emit(state.copyWith(
        isMovingToPantry: false,
        errorMessage: 'تعذر نقل الأصناف إلى مطبخي، حاول مرة أخرى.',
      ));
      return;
    }

    final removeRes = await shoppingRepo.removeItems(movedIds);
    if (isClosed) return;

    removeRes.fold(
      (err) => emit(state.copyWith(
        isMovingToPantry: false,
        errorMessage: err.errorMessage,
      )),
      (remaining) => emit(state.copyWith(
        items: remaining,
        isMovingToPantry: false,
        feedbackMessage: successMessageBuilder(movedIds.length),
      )),
    );
  }

  /// Picks a sensible default kitchen location based on the ingredient category.
  String _defaultStorageLocation(String category) {
    switch (category) {
      case 'لحوم':
      case 'دواجن':
      case 'أسماك':
        return 'الفريزر';
      case 'أساسيات وبقوليات':
      case 'زيوت وصلصات':
      case 'توابل':
        return 'دولاب الخزين';
      default:
        return 'درج الثلاجة';
    }
  }
}
