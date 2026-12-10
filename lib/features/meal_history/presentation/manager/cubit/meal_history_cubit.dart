import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tadbirrah/core/shared/household/data/repos/household_repo.dart';
import 'package:tadbirrah/features/meal_history/data/models/meal_log_model.dart';
import 'package:tadbirrah/features/meal_history/data/repos/meal_history_repo.dart';

part 'meal_history_state.dart';

class MealHistoryCubit extends Cubit<MealHistoryState> {
  final MealHistoryRepo mealHistoryRepo;
  final HouseholdRepo householdRepo;

  MealHistoryCubit({
    required this.mealHistoryRepo,
    required this.householdRepo,
  }) : super(const MealHistoryState());

  Future<void> loadMealHistory() async {
    emit(state.copyWith(
      status: MealHistoryStatus.loading,
      clearError: true,
    ));

    final logsFuture = mealHistoryRepo.getRecentMealLogs(days: 7);
    final householdFuture = householdRepo.getHousehold();

    final logsRes = await logsFuture;
    final householdRes = await householdFuture;

    if (isClosed) return;

    int familySize = state.familySize;
    double dailyBudget = state.dailyBudget;
    householdRes.fold(
      (_) {},
      (household) {
        if (household.familySize > 0) familySize = household.familySize;
        if (household.dailyBudget > 0) dailyBudget = household.dailyBudget;
      },
    );

    logsRes.fold(
      (err) => emit(state.copyWith(
        status: MealHistoryStatus.failure,
        familySize: familySize,
        dailyBudget: dailyBudget,
        errorMessage: err.errorMessage,
      )),
      (logs) => emit(state.copyWith(
        status: MealHistoryStatus.loaded,
        logs: logs,
        familySize: familySize,
        dailyBudget: dailyBudget,
        clearError: true,
      )),
    );
  }

  Future<void> deleteMealLog(String logId) async {
    final previousLogs = state.logs;
    emit(state.copyWith(
      logs: previousLogs.where((log) => log.id != logId).toList(),
      clearError: true,
    ));

    final result = await mealHistoryRepo.deleteMealLog(logId);
    if (isClosed) return;

    result.fold(
      (err) => emit(state.copyWith(
        logs: previousLogs,
        errorMessage: err.errorMessage,
      )),
      (_) {},
    );
  }
}
