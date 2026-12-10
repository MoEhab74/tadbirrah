class ShoppingItemModel {
  final String ingredientId;
  final String nameAr;
  final String category;
  final double quantity;
  final String unit;
  final int estimatedCostEgp;
  final bool isChecked;

  const ShoppingItemModel({
    required this.ingredientId,
    required this.nameAr,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.estimatedCostEgp,
    this.isChecked = false,
  });

  /// Formats quantity cleanly (e.g. 1.0 -> "1 كيلو", 0.5 -> "0.5 كيلو").
  String get formattedQuantity {
    final rounded = (quantity * 4).round() / 4;
    final qtyStr = rounded == rounded.roundToDouble()
        ? rounded.toInt().toString()
        : rounded.toString();
    return '$qtyStr $unit';
  }

  ShoppingItemModel copyWith({
    double? quantity,
    int? estimatedCostEgp,
    bool? isChecked,
  }) {
    return ShoppingItemModel(
      ingredientId: ingredientId,
      nameAr: nameAr,
      category: category,
      quantity: quantity ?? this.quantity,
      unit: unit,
      estimatedCostEgp: estimatedCostEgp ?? this.estimatedCostEgp,
      isChecked: isChecked ?? this.isChecked,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ingredient_id': ingredientId,
      'name_ar': nameAr,
      'category': category,
      'quantity': quantity,
      'unit': unit,
      'estimated_cost_egp': estimatedCostEgp,
      'is_checked': isChecked,
    };
  }

  factory ShoppingItemModel.fromJson(Map<String, dynamic> json) {
    return ShoppingItemModel(
      ingredientId: json['ingredient_id'] as String? ?? '',
      nameAr: json['name_ar'] as String? ?? '',
      category: json['category'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 1,
      unit: json['unit'] as String? ?? '',
      estimatedCostEgp: (json['estimated_cost_egp'] as num?)?.toInt() ?? 0,
      isChecked: json['is_checked'] as bool? ?? false,
    );
  }
}
