import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tadbirrah/core/errors/errors/error_model.dart';
import 'package:tadbirrah/features/meal_history/data/models/meal_log_model.dart';
import 'package:tadbirrah/features/meal_history/data/repos/meal_history_repo.dart';

class MealHistoryRepoImpl implements MealHistoryRepo {
  final SupabaseClient supabaseClient;

  MealHistoryRepoImpl({required this.supabaseClient});

  String? get _userId => supabaseClient.auth.currentUser?.id;

  @override
  Future<Either<ErrorModel, List<MealLogModel>>> getRecentMealLogs({
    int days = 7,
  }) async {
    try {
      final userId = _userId;
      if (userId == null) return const Right([]);

      final cutoff = DateTime.now()
          .subtract(Duration(days: days))
          .toIso8601String()
          .split('T')
          .first;

      final response = await supabaseClient
          .from('meal_logs')
          .select(
            'id, cooked_at, created_at, recipes(*, recipe_ingredients(*, ingredients(*)))',
          )
          .eq('household_id', userId)
          .gte('cooked_at', cutoff)
          .order('cooked_at', ascending: false)
          .order('created_at', ascending: false);

      final logs = (response as List<dynamic>)
          .map((e) => MealLogModel.fromJson(e as Map<String, dynamic>))
          .toList();

      return Right(logs);
    } on PostgrestException catch (e) {
      return Left(ErrorModel(errorMessage: e.message));
    } catch (_) {
      return const Left(
        ErrorModel(
          errorMessage: 'تعذر تحميل سجل الأكلات، تأكد من الاتصال بالإنترنت.',
        ),
      );
    }
  }

  @override
  Future<Either<ErrorModel, void>> deleteMealLog(String logId) async {
    try {
      final userId = _userId;
      if (userId == null) return const Right(null);

      await supabaseClient
          .from('meal_logs')
          .delete()
          .eq('id', logId)
          .eq('household_id', userId);

      return const Right(null);
    } on PostgrestException catch (e) {
      return Left(ErrorModel(errorMessage: e.message));
    } catch (_) {
      return const Left(
        ErrorModel(errorMessage: 'تعذر حذف السجل، حاول مرة أخرى.'),
      );
    }
  }
}
