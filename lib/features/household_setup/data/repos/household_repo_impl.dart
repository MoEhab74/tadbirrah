import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tadbirrah/core/errors/errors/error_model.dart';
import 'package:tadbirrah/features/household_setup/data/models/household_model.dart';
import 'package:tadbirrah/features/household_setup/data/models/ingredient_model.dart';
import 'package:tadbirrah/features/household_setup/data/repos/household_repo.dart';

class HouseholdRepoImpl implements HouseholdRepo {
  final SupabaseClient supabaseClient;

  HouseholdRepoImpl({required this.supabaseClient});

  @override
  Future<Either<ErrorModel, List<IngredientModel>>>
      getPreviewDislikedIngredients({int limit = 5}) async {
    try {
      final response = await supabaseClient.from('ingredients').select();

      final ingredients = (response as List<dynamic>)
          .map((json) => IngredientModel.fromJson(json as Map<String, dynamic>))
          .toList()
        ..shuffle();

      return Right(ingredients.take(limit).toList());
    } on PostgrestException catch (e) {
      return Left(
        ErrorModel(
          statusCode: int.tryParse(e.code ?? ''),
          errorMessage: e.message,
        ),
      );
    } catch (e) {
      return const Left(
        ErrorModel(
          errorMessage: 'تعذر تحميل المكونات، تأكد من الاتصال بالإنترنت.',
        ),
      );
    }
  }

  @override
  Future<Either<ErrorModel, HouseholdModel>> saveHouseholdSetup({
    required String name,
    required int familySize,
    required double dailyBudget,
    required List<String> preferredCategories,
    required List<String> dislikedIngredientIds,
  }) async {
    try {
      final userId = supabaseClient.auth.currentUser?.id;
      if (userId == null) {
        return const Left(
          ErrorModel(errorMessage: 'يرجى تسجيل الدخول أولاً.'),
        );
      }

      final household = HouseholdModel(
        id: userId,
        name: name.trim(),
        familySize: familySize,
        dailyBudget: dailyBudget,
        preferredCategories: preferredCategories,
        dislikedIngredientIds: dislikedIngredientIds,
        onboardingCompleted: true,
      );

      final response = await supabaseClient
          .from('households')
          .update(household.toUpdateJson())
          .eq('id', userId)
          .select()
          .single();

      return Right(HouseholdModel.fromJson(response));
    } on PostgrestException catch (e) {
      return Left(
        ErrorModel(
          statusCode: int.tryParse(e.code ?? ''),
          errorMessage: e.message,
        ),
      );
    } catch (e) {
      return const Left(
        ErrorModel(
          errorMessage: 'تعذر حفظ إعدادات البيت، تأكد من الاتصال بالإنترنت.',
        ),
      );
    }
  }
}
