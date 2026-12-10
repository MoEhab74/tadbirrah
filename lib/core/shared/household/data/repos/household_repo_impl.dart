import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tadbirrah/core/database/app_database.dart';
import 'package:tadbirrah/core/errors/errors/error_model.dart';
import 'package:tadbirrah/core/shared/household/data/models/household_model.dart';
import 'package:tadbirrah/core/shared/household/data/models/ingredient_model.dart';
import 'package:tadbirrah/core/shared/household/data/repos/household_repo.dart';

class HouseholdRepoImpl implements HouseholdRepo {
  final SupabaseClient supabaseClient;
  final AppDatabase appDatabase;
  final _householdChangesController =
      StreamController<HouseholdModel>.broadcast();

  HouseholdRepoImpl({required this.supabaseClient, required this.appDatabase});

  @override
  Stream<HouseholdModel> get onHouseholdChanged =>
      _householdChangesController.stream;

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
    // 1) Get all cached ingredients from the local database first without making a network request to Supabase.
    // This is faster and works offline.
    final cached = await appDatabase.getAllCachedIngredients();
    if (cached.isNotEmpty) {
      final models = cached
          .map(
            (row) => IngredientModel(
              id: row.id,
              nameAr: row.nameAr,
              category: row.category,
              defaultUnit: row.defaultUnit,
              avgPricePerUnit: row.avgPricePerUnit,
            ),
          )
          .toList();
      return Right(models);
    }

    // 2) If no cached ingredients are found, fetch from Supabase and cache them locally for future use.
    try {
      final response = await supabaseClient
          .from('ingredients')
          .select()
          .order('name_ar', ascending: true);

      final ingredients = (response as List<dynamic>)
          .map((json) => IngredientModel.fromJson(json as Map<String, dynamic>))
          .toList();

      // Map the fetched ingredients to Drift companions and save them in the local database for offline access.
      final companions = ingredients
          .map(
            (item) => CachedIngredientsCompanion.insert(
              id: item.id,
              nameAr: item.nameAr,
              category: item.category,
              defaultUnit: item.defaultUnit,
              avgPricePerUnit: Value(item.avgPricePerUnit),
            ),
          )
          .toList();

      await appDatabase.saveIngredients(
        companions,
      );

      return Right(ingredients);
    } on PostgrestException catch (e) {
      return Left(
        ErrorModel(
          statusCode: int.tryParse(e.code ?? ''),
          errorMessage: e.message,
        ),
      );
    } catch (_) {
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

      final updated = HouseholdModel.fromJson(response);
      _householdChangesController.add(updated);
      return Right(updated);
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
