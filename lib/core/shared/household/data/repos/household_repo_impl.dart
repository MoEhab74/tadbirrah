import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tadbirrah/core/errors/errors/error_model.dart';
import 'package:tadbirrah/core/shared/household/data/models/household_model.dart';
import 'package:tadbirrah/core/shared/household/data/models/ingredient_model.dart';
import 'package:tadbirrah/core/shared/household/data/repos/household_repo.dart';

class HouseholdRepoImpl implements HouseholdRepo {
  final SupabaseClient supabaseClient;

  HouseholdRepoImpl({required this.supabaseClient});

  @override
  Future<Either<ErrorModel, HouseholdModel>> getHousehold() async {
    try {
      final userId = supabaseClient.auth.currentUser?.id;
      if (userId == null) {
        return const Left(
          ErrorModel(errorMessage: 'يرجى تسجيل الدخول أولاً.'),
        );
      }

      final response = await supabaseClient
          .from('households')
          .select()
          .eq('id', userId)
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
          errorMessage: 'تعذر تحميل بيانات البيت، تأكد من الاتصال بالإنترنت.',
        ),
      );
    }
  }

  @override
  Future<Either<ErrorModel, List<IngredientModel>>> getAllIngredients() async {
    try {
      final response = await supabaseClient
          .from('ingredients')
          .select()
          .order('name_ar', ascending: true);

      final ingredients = (response as List<dynamic>)
          .map((json) => IngredientModel.fromJson(json as Map<String, dynamic>))
          .toList();

      return Right(ingredients);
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

    return updateHousehold(household);
  }

  @override
  Future<Either<ErrorModel, HouseholdModel>> updateHousehold(
    HouseholdModel household,
  ) async {
    try {
      final userId = supabaseClient.auth.currentUser?.id;
      if (userId == null) {
        return const Left(
          ErrorModel(errorMessage: 'يرجى تسجيل الدخول أولاً.'),
        );
      }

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
