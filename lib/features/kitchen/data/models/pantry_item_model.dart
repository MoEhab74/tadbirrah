import 'package:tadbirrah/core/shared/household/data/models/ingredient_model.dart';

class PantryItemModel {
  final String id;
  final String householdId;
  final String? ingredientId;
  final String? customName;
  final double quantity;
  final String unit;
  final String storageLocation;
  final DateTime? expiryDate;
  final IngredientModel? ingredient;

  const PantryItemModel({
    required this.id,
    required this.householdId,
    this.ingredientId,
    this.customName,
    required this.quantity,
    required this.unit,
    this.storageLocation = 'درج الثلاجة',
    this.expiryDate,
    this.ingredient,
  });

  String get displayName => ingredient?.nameAr ?? customName ?? '';
  String get category => ingredient?.category ?? 'أخرى';

  /// Whole-day difference from today (0 = today, 1 = tomorrow, <0 = expired).
  int? daysUntilExpiry([DateTime? reference]) {
    if (expiryDate == null) return null;
    final now = reference ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final exp = DateTime(expiryDate!.year, expiryDate!.month, expiryDate!.day);
    return exp.difference(today).inDays;
  }

  bool get isExpired {
    final days = daysUntilExpiry();
    return days != null && days < 0;
  }

  bool get isExpiringToday {
    final days = daysUntilExpiry();
    return days != null && days == 0;
  }

  /// True when the item expires today or within the next [thresholdDays] days
  /// (and is not already expired).
  bool isExpiringSoon({int thresholdDays = 3, DateTime? reference}) {
    final days = daysUntilExpiry(reference);
    return days != null && days >= 0 && days <= thresholdDays;
  }

  String get formattedQuantity {
    final isWhole = quantity == quantity.roundToDouble();
    final numStr = isWhole
        ? quantity.toInt().toString()
        : quantity.toStringAsFixed(1);
    return '$numStr $unit';
  }

  factory PantryItemModel.fromJson(Map<String, dynamic> json) {
    final ingredientJson = json['ingredients'] as Map<String, dynamic>?;
    return PantryItemModel(
      id: json['id'] as String? ?? '',
      householdId: json['household_id'] as String? ?? '',
      ingredientId: json['ingredient_id'] as String?,
      customName: json['custom_name'] as String?,
      quantity: (json['quantity'] as num?)?.toDouble() ?? 1,
      unit: json['unit'] as String? ?? '',
      storageLocation: json['storage_location'] as String? ?? 'درج الثلاجة',
      expiryDate: json['expiry_date'] != null
          ? DateTime.tryParse(json['expiry_date'] as String)
          : null,
      ingredient: ingredientJson != null
          ? IngredientModel.fromJson(ingredientJson)
          : null,
    );
  }

  PantryItemModel copyWith({
    double? quantity,
    String? unit,
    String? storageLocation,
    DateTime? expiryDate,
  }) {
    return PantryItemModel(
      id: id,
      householdId: householdId,
      ingredientId: ingredientId,
      customName: customName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      storageLocation: storageLocation ?? this.storageLocation,
      expiryDate: expiryDate ?? this.expiryDate,
      ingredient: ingredient,
    );
  }
}
