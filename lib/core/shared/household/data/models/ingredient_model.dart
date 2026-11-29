class IngredientModel {
  final String id;
  final String nameAr;
  final String category;
  final String defaultUnit;
  final double avgPricePerUnit;
  final DateTime? createdAt;

  const IngredientModel({
    required this.id,
    required this.nameAr,
    required this.category,
    required this.defaultUnit,
    this.avgPricePerUnit = 0,
    this.createdAt,
  });

  factory IngredientModel.fromJson(Map<String, dynamic> json) {
    return IngredientModel(
      id: json['id'] as String? ?? '',
      nameAr: json['name_ar'] as String? ?? '',
      category: json['category'] as String? ?? '',
      defaultUnit: json['default_unit'] as String? ?? '',
      avgPricePerUnit: (json['avg_price_per_unit'] as num?)?.toDouble() ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_ar': nameAr,
      'category': category,
      'default_unit': defaultUnit,
      'avg_price_per_unit': avgPricePerUnit,
      if (createdAt != null) 'created_at': createdAt!.toUtc().toIso8601String(),
    };
  }

  IngredientModel copyWith({
    String? id,
    String? nameAr,
    String? category,
    String? defaultUnit,
    double? avgPricePerUnit,
    DateTime? createdAt,
  }) {
    return IngredientModel(
      id: id ?? this.id,
      nameAr: nameAr ?? this.nameAr,
      category: category ?? this.category,
      defaultUnit: defaultUnit ?? this.defaultUnit,
      avgPricePerUnit: avgPricePerUnit ?? this.avgPricePerUnit,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
