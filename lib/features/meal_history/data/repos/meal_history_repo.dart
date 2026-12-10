import 'package:dartz/dartz.dart';
import 'package:tadbirrah/core/errors/errors/error_model.dart';
import 'package:tadbirrah/features/meal_history/data/models/meal_log_model.dart';

abstract class MealHistoryRepo {
  Future<Either<ErrorModel, List<MealLogModel>>> getRecentMealLogs({
    int days = 7,
  });

  Future<Either<ErrorModel, void>> deleteMealLog(String logId);
}
