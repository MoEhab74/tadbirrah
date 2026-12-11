part of 'meal_history_cubit.dart';

enum MealHistoryStatus { initial, loading, loaded, failure }

class MealHistoryState {
  final MealHistoryStatus status;
  final List<MealLogModel> logs;
  final Set<String> recipeIdsWithNotes;
  final int familySize;
  final double dailyBudget;
  final String? errorMessage;

  const MealHistoryState({
    this.status = MealHistoryStatus.initial,
    this.logs = const [],
    this.recipeIdsWithNotes = const {},
    this.familySize = 4,
    this.dailyBudget = 150,
    this.errorMessage,
  });

  int get weeklyTotalSpentEgp {
    int total = 0;
    for (final log in logs) {
      total += log.estimatedCostEgp(familySize);
    }
    return total;
  }

  int get averageMealCostEgp {
    if (logs.isEmpty) return 0;
    return (weeklyTotalSpentEgp / logs.length).round();
  }

  /// Percentage of meals that stayed within the household's daily budget
  /// (or overall budget efficiency capped at 100%).
  int get budgetCompliancePercent {
    if (logs.isEmpty || dailyBudget <= 0) return 0;
    final budgetTarget = dailyBudget * logs.length;
    if (weeklyTotalSpentEgp <= budgetTarget) {
      return 100;
    }
    return ((budgetTarget / weeklyTotalSpentEgp) * 100).round().clamp(0, 100);
  }

  bool get isWithinBudget =>
      logs.isEmpty || averageMealCostEgp <= dailyBudget;

  MealHistoryState copyWith({
    MealHistoryStatus? status,
    List<MealLogModel>? logs,
    Set<String>? recipeIdsWithNotes,
    int? familySize,
    double? dailyBudget,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MealHistoryState(
      status: status ?? this.status,
      logs: logs ?? this.logs,
      recipeIdsWithNotes: recipeIdsWithNotes ?? this.recipeIdsWithNotes,
      familySize: familySize ?? this.familySize,
      dailyBudget: dailyBudget ?? this.dailyBudget,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
