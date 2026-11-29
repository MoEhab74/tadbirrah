class HouseholdModel {
  final String id;
  final String name;
  final int familySize;
  final double dailyBudget;
  final List<String> preferredCategories;
  final List<String> dislikedIngredientIds;
  final bool onboardingCompleted;
  final bool notificationsEnabled;
  final String reminderTime;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const HouseholdModel({
    required this.id,
    this.name = 'بيتنا',
    this.familySize = 4,
    this.dailyBudget = 150,
    this.preferredCategories = const [],
    this.dislikedIngredientIds = const [],
    this.onboardingCompleted = false,
    this.notificationsEnabled = true,
    this.reminderTime = '11:00:00',
    this.createdAt,
    this.updatedAt,
  });

  factory HouseholdModel.fromJson(Map<String, dynamic> json) {
    return HouseholdModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'بيتنا',
      familySize: (json['family_size'] as num?)?.toInt() ?? 4,
      dailyBudget: (json['daily_budget'] as num?)?.toDouble() ?? 150,
      preferredCategories: (json['preferred_categories'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      dislikedIngredientIds: (json['disliked_ingredient_ids'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      onboardingCompleted: json['onboarding_completed'] as bool? ?? false,
      notificationsEnabled: json['notifications_enabled'] as bool? ?? true,
      reminderTime: json['reminder_time'] as String? ?? '11:00:00',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'family_size': familySize,
      'daily_budget': dailyBudget,
      'preferred_categories': preferredCategories,
      'disliked_ingredient_ids': dislikedIngredientIds,
      'onboarding_completed': onboardingCompleted,
      'notifications_enabled': notificationsEnabled,
      'reminder_time': reminderTime,
      if (createdAt != null) 'created_at': createdAt!.toUtc().toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toUtc().toIso8601String(),
    };
  }

  /// Payload for updating an existing row in `public.households`
  /// without touching immutable columns (`id`, `created_at`).
  Map<String, dynamic> toUpdateJson() {
    return {
      'name': name.trim(),
      'family_size': familySize,
      'daily_budget': dailyBudget,
      'preferred_categories': preferredCategories,
      'disliked_ingredient_ids': dislikedIngredientIds,
      'onboarding_completed': onboardingCompleted,
      'notifications_enabled': notificationsEnabled,
      'reminder_time': reminderTime,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
  }

  HouseholdModel copyWith({
    String? id,
    String? name,
    int? familySize,
    double? dailyBudget,
    List<String>? preferredCategories,
    List<String>? dislikedIngredientIds,
    bool? onboardingCompleted,
    bool? notificationsEnabled,
    String? reminderTime,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return HouseholdModel(
      id: id ?? this.id,
      name: name ?? this.name,
      familySize: familySize ?? this.familySize,
      dailyBudget: dailyBudget ?? this.dailyBudget,
      preferredCategories: preferredCategories ?? this.preferredCategories,
      dislikedIngredientIds:
          dislikedIngredientIds ?? this.dislikedIngredientIds,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
