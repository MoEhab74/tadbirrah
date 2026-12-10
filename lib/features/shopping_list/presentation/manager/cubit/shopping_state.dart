part of 'shopping_cubit.dart';

class ShoppingState {
  final List<ShoppingItemModel> items;
  final bool isMovingToPantry;
  final String? feedbackMessage;
  final String? errorMessage;

  const ShoppingState({
    this.items = const [],
    this.isMovingToPantry = false,
    this.feedbackMessage,
    this.errorMessage,
  });

  int get totalCount => items.length;

  int get checkedCount => items.where((item) => item.isChecked).length;

  int get remainingCostEgp {
    int total = 0;
    for (final item in items) {
      if (!item.isChecked) total += item.estimatedCostEgp;
    }
    return total;
  }

  ShoppingState copyWith({
    List<ShoppingItemModel>? items,
    bool? isMovingToPantry,
    String? feedbackMessage,
    bool clearFeedback = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ShoppingState(
      items: items ?? this.items,
      isMovingToPantry: isMovingToPantry ?? this.isMovingToPantry,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
